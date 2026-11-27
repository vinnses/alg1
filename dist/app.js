"use strict";

const canLoadWorkerFile = Boolean(document.currentScript?.src) && location.protocol !== "file:";
const ui = Object.fromEntries([...document.querySelectorAll("[id]")].map(element => [element.id, element]));
const eventLabels = {
  start: "Início", finish: "Fim", declare: "Declaração", read: "Leitura", write: "Atribuição",
  window: "Janela", compare: "Comparação", compute: "Cálculo", branch: "Controle", call: "Chamada", return: "Retorno",
  scope: "Escopo", input: "Entrada", output: "Saída", statement: "Instrução"
};
const diagnostics = {
  syntax: "Código inválido", bounds: "Fora dos limites", runtime: "Falha de execução",
  unsupported: "Fora do recorte", limit: "Limite atingido", cancelled: "Interrompido",
  internal: "Falha do simulador"
};
const cKeywords = new Set("int void const if else for while break continue return".split(" "));
const pasKeywords = new Set("program const type var integer longint boolean array of begin end if then else for to downto do while repeat until break continue exit function procedure and or not div mod true false".split(" "));

let events = [];
let steps = [];
let checkpoints = new Map();
let position = -1;
let executionStatus = "idle";
let worker = null;
let workerUrl = null;
let workerTimeout = null;
let playback = null;
let activeLine = -1;
let activeFault = null;
let selectedStorage = null;
let highlightedMatrix = null;
let mirror = [];
let activeLanguage = "c";
let fileRequest = 0;
const drafts = new Map();

function node(tag, className, content) {
  const element = document.createElement(tag);
  if (className) element.className = className;
  if (content !== undefined) element.textContent = content;
  return element;
}

function textValue(value) {
  if (value === null || value === undefined) return "·";
  return typeof value === "boolean" ? (value ? "true" : "false") : String(value);
}

function sourceTokens(line, language) {
  const pascal = language === "pascal";
  const pattern = pascal
    ? /\/\/.*|\{[^}]*\}|\(\*.*?\*\)|'(?:''|[^'])*'|\b\d+\b|\b[A-Za-z_]\w*\b/g
    : /\/\/.*|\/\*.*?\*\/|"(?:\\.|[^"\\])*"|^\s*#\s*\w+|\b\d+\b|\b[A-Za-z_]\w*\b/g;
  const keywords = pascal ? pasKeywords : cKeywords;
  return [...line.matchAll(pattern)].map(match => {
    const word = match[0];
    const kind = word.startsWith("//") || word.startsWith("/*") || word.startsWith("{") || word.startsWith("(*") ? "comment"
      : word.startsWith("'") || word.startsWith('"') ? "string"
      : /^\d/.test(word) ? "number"
      : keywords.has(pascal ? word.toLowerCase() : word) || word.trimStart().startsWith("#") ? "keyword" : null;
    return {start: match.index, end: match.index + word.length, kind};
  });
}

function fillLine(element, text, fault) {
  const ranges = sourceTokens(text, ui.language.value).filter(token => token.kind);
  const start = fault ? fault.col - 1 : -1;
  const end = fault ? Math.max(start + 1, (fault.endCol ?? fault.col + 1) - 1) : -1;
  const points = [...new Set([0, text.length, ...ranges.flatMap(range => [range.start, range.end]), ...(start >= 0 && start < text.length ? [start, Math.min(end, text.length)] : [])])].sort((a, b) => a - b);
  const parts = [];
  let range = 0;
  for (let index = 0; index + 1 < points.length; index++) {
    const from = points[index];
    const to = points[index + 1];
    while (ranges[range]?.end <= from) range++;
    const kind = ranges[range]?.start <= from ? ranges[range].kind : null;
    const errorClass = from >= start && from < end ? "code-span" : "";
    const classes = [kind ? "token-" + kind : "", errorClass].filter(Boolean).join(" ");
    const chunk = text.slice(from, to);
    parts.push(classes ? node("span", classes, chunk) : document.createTextNode(chunk));
  }
  element.replaceChildren(...parts);
}

function syncScroll() {
  ui["code-mirror"].scrollTop = ui.source.scrollTop;
  ui["code-mirror"].scrollLeft = ui.source.scrollLeft;
}

function colorCode() {
  const fragment = document.createDocumentFragment();
  mirror = ui.source.value.split("\n").map((line, index) => {
    const row = node("div", "code-row");
    const code = node("span", "code-line");
    fillLine(code, line);
    row.append(node("span", "code-number", index + 1), code);
    fragment.append(row);
    return {row, code, text: line};
  });
  ui["code-mirror"].replaceChildren(fragment);
  activeLine = -1;
  activeFault = null;
  syncScroll();
}

function markLine(at, fault) {
  const index = (at?.line ?? 0) - 1;
  if (index === activeLine && fault === activeFault) return;
  const previous = mirror[activeLine];
  if (previous) {
    previous.row.classList.remove("active", "fault");
    if (activeFault) fillLine(previous.code, previous.text);
  }
  activeLine = index;
  activeFault = fault;
  const selected = mirror[index];
  if (!selected) return;
  selected.row.classList.add(fault ? "fault" : "active");
  if (fault) fillLine(selected.code, selected.text, at);
  const y = selected.row.offsetTop;
  const end = y + selected.row.offsetHeight;
  const height = ui.source.clientHeight;
  if (y < ui.source.scrollTop + 5 || end > ui.source.scrollTop + height - 5) {
    ui.source.scrollTop = Math.max(0, y - height * .38);
  }
  if (fault && at.col > 1) {
    const prefix = selected.text.slice(0, at.col - 1).replaceAll("\t", "    ");
    const charWidth = selected.row.clientWidth > 0 ? parseFloat(getComputedStyle(ui.source).fontSize) * .6 : 0;
    const x = prefix.length * charWidth;
    if (x > ui.source.clientWidth - 60) ui.source.scrollLeft = Math.max(0, x - ui.source.clientWidth * .5);
  }
  syncScroll();
}

function blankState() {
  return {bindings: new Map(), stores: new Map(), traversal: new Map(), regions: new Map(), bestRegions: new Map(), output: ""};
}

function cloneState(state) {
  return {bindings: new Map(state.bindings), stores: new Map(state.stores), traversal: new Map(state.traversal), regions: new Map(state.regions), bestRegions: new Map(state.bestRegions), output: state.output};
}

function applyEvent(state, event) {
  for (const change of event.changes ?? []) {
    if (change.op === "bind") state.bindings.set(change.binding.id, change.binding);
    if (change.op === "storage") state.stores.set(change.id, change.value);
    if (change.op === "remove") {
      const binding = state.bindings.get(change.id);
      state.bindings.delete(change.id);
      if (binding && ![...state.bindings.values()].some(item => item.storage === binding.storage)) {
        state.stores.delete(binding.storage);
        state.traversal.delete(binding.storage);
        state.regions.delete(binding.storage);
        state.bestRegions.delete(binding.storage);
      }
    }
    if (change.op === "set") {
      if (change.offset === null) state.stores.set(change.id, change.value);
      else {
        const values = state.stores.get(change.id).slice();
        values[change.offset] = change.value;
        state.stores.set(change.id, values);
      }
    }
  }
  if (event.target && !event.target.invalid) {
    state.traversal.delete(event.target.storage);
    state.traversal.set(event.target.storage, {target: event.target, frame: event.frame, kind: event.kind});
  }
  if (event.region) {
    const region = event.region;
    state.regions.set(region.storage, region);
    const best = state.bestRegions.get(region.storage);
    if (region.status === "valid" && (!best || region.size > best.size)) state.bestRegions.set(region.storage, region);
  }
  state.output += event.output ?? "";
}

const checkpointInterval = 80;
function indexHistory() {
  const state = blankState();
  checkpoints = new Map([[-1, blankState()]]);
  events.forEach((event, index) => {
    applyEvent(state, event);
    if ((index + 1) % checkpointInterval === 0) checkpoints.set(index, cloneState(state));
  });
}

function stateAt(index) {
  const checkpoint = Math.floor((index + 1) / checkpointInterval) * checkpointInterval - 1;
  const state = cloneState(checkpoints.get(checkpoint) ?? blankState());
  for (let step = checkpoint + 1; step <= index; step++) applyEvent(state, events[step]);
  return state;
}

function renderStructureOptions(structures, event, manual) {
  if (!manual && event?.target && structures.some(item => item.storage === event.target.storage)) {
    selectedStorage = event.target.storage;
  }
  const chosen = structures.find(item => item.storage === selectedStorage) ?? structures[0];
  const select = ui.structure;
  const options = structures.map(item => item.storage + ":" + item.label).join("|");
  if (select.dataset.options !== options) {
    select.replaceChildren(...(structures.length
      ? structures.map(item => new Option(item.label, String(item.storage)))
      : [new Option("Estrutura", "")]));
    select.dataset.options = options;
  }
  selectedStorage = chosen?.storage ?? null;
  select.disabled = structures.length === 0;
  select.value = chosen ? String(chosen.storage) : "";
  return chosen;
}

function matrixAxes(item, state, step, current) {
  const bounds = item.type.bounds;
  if (bounds.length !== 2) return [];
  const previous = state.traversal.get(item.storage);
  const tracked = current ?? previous?.target;
  if (!tracked) return [];
  const width = bounds[1].hi - bounds[1].lo + 1;
  const indices = tracked.indices ?? [
    bounds[0].lo + Math.floor(tracked.offset / width),
    bounds[1].lo + tracked.offset % width
  ];
  return bounds.map(({lo, hi}, axis) => {
    const source = !current && previous.frame === step?.frame && tracked.indexSources?.[axis];
    const index = source ? state.stores.get(source) : indices[axis];
    return Number.isInteger(index) && index >= lo && index <= hi ? index - lo : -1;
  });
}

function markMatrixAxes(matrix, row, column, width) {
  if (row === matrix.row && column === matrix.column) return;
  for (const cell of matrix.rowCells) cell.classList.remove("axis-row");
  for (const cell of matrix.columnCells) cell.classList.remove("axis-column");
  for (const header of matrix.axisHeaders) {
    header.classList.remove("axis-active");
    header.removeAttribute("aria-current");
  }

  matrix.row = row;
  matrix.column = column;
  matrix.rowCells = row >= 0 ? matrix.cells.slice(row * width, (row + 1) * width) : [];
  matrix.columnCells = column >= 0 ? matrix.cells.filter((_, index) => index % width === column) : [];
  matrix.axisHeaders = [matrix.leftHeaders[row], matrix.topHeaders[column]].filter(Boolean);
  for (const cell of matrix.rowCells) cell.classList.add("axis-row");
  for (const cell of matrix.columnCells) cell.classList.add("axis-column");
  for (const header of matrix.axisHeaders) {
    header.classList.add("axis-active");
    header.setAttribute("aria-current", "true");
  }
}

function markRegion(grid, region, bounds, width) {
  for (const cell of grid.regionCells) delete cell.dataset.window;
  grid.regionCells = [];
  const caption = ui["matrix-region"];
  caption.hidden = !region;
  if (!region) return;
  const {row, column, size, status} = region;
  const rowOffset = row - bounds[0].lo;
  const columnOffset = column - bounds[1].lo;
  for (let r = 0; r < size; r++) {
    for (let c = 0; c < size; c++) {
      const cell = grid.cells[(rowOffset + r) * width + columnOffset + c];
      cell.dataset.window = status;
      grid.regionCells.push(cell);
    }
  }
  const label = {checking: "Em verificação", valid: "Válida", invalid: "Inválida", checked: "Verificada", best: "Maior janela válida"};
  caption.dataset.status = status;
  caption.textContent = label[status] + " · " + size + " × " + size +
    " · (" + row + ", " + column + ") a (" + (row + size - 1) + ", " + (column + size - 1) + ")";
}

function renderMatrix(item, state, step) {
  ui["matrix-empty"].hidden = Boolean(item);
  ui["matrix-wrap"].hidden = !item;
  if (!item) {
    ui.matrix.replaceChildren();
    highlightedMatrix = null;
    return;
  }
  const values = state.stores.get(item.storage);
  const {bounds} = item.type;
  const matrix = bounds.length === 2;
  const width = bounds.at(-1).hi - bounds.at(-1).lo + 1;
  const height = matrix ? bounds[0].hi - bounds[0].lo + 1 : 1;
  const title = item.label + " · " + (matrix ? height + " × " + width : width + (width === 1 ? " célula" : " células"));
  const tableName = title + (matrix ? ", matriz" : ", vetor");
  const accesses = step?.targets.filter(event => event.target.storage === item.storage) ?? [];
  const latest = accesses.at(-1);
  const lastAccess = state.traversal.get(item.storage);
  const invalid = latest?.target.invalid;
  const best = matrix && step?.kind === "finish" ? state.bestRegions.get(item.storage) : null;
  const region = matrix ? (best ? {...best, status: "best"} : state.regions.get(item.storage)) : null;
  ui["matrix-caption"].textContent = title;
  ui["matrix-note"].hidden = !invalid;
  if (invalid) ui["matrix-note"].textContent = "Tentativa de acesso ao índice " + latest.target.indices.join(", ") + ".";
  const key = item.storage + "|" + tableName + "|" + bounds.map(bound => bound.lo + ":" + bound.hi).join(";");
  if (highlightedMatrix?.key !== key) {
    const table = node("table", "matrix");
    table.setAttribute("aria-label", tableName);
    const header = table.createTHead().insertRow();
    const leftHeaders = [];
    const topHeaders = [];
    const cells = [];
    if (matrix) header.append(node("td", "matrix-corner"));
    for (let column = 0; column < width; column++) {
      const label = node("th", null, bounds.at(-1).lo + column);
      label.scope = "col";
      header.append(label);
      topHeaders.push(label);
    }
    const body = table.createTBody();
    for (let row = 0; row < height; row++) {
      const tableRow = body.insertRow();
      if (matrix) {
        const label = node("th", null, bounds[0].lo + row);
        label.scope = "row";
        tableRow.append(label);
        leftHeaders.push(label);
      }
      for (let column = 0; column < width; column++) cells.push(tableRow.insertCell());
    }
    ui.matrix.replaceChildren(table);
    highlightedMatrix = {
      key, cells, leftHeaders, topHeaders, values: null, active: [], regionCells: [],
      row: -1, column: -1, rowCells: [], columnCells: [], axisHeaders: []
    };
  }
  markRegion(highlightedMatrix, region, bounds, width);
  const [rowAxis = -1, columnAxis = -1] = best ? [] : matrixAxes(item, state, step, latest?.target);
  markMatrixAxes(highlightedMatrix, rowAxis, columnAxis, width);
  const {cells, leftHeaders, topHeaders, active} = highlightedMatrix;
  for (const element of active) {
    element.classList.remove("is-read", "is-write", "is-error", "header-error");
    element.removeAttribute("aria-label");
  }
  active.length = 0;
  if (values !== highlightedMatrix.values) {
    cells.forEach((cell, index) => {
      const value = values[index];
      cell.textContent = textValue(value);
      cell.classList.toggle("undefined", value === null);
    });
    highlightedMatrix.values = values;
  }
  const focus = step?.focus.filter(event => event.target.storage === item.storage) ?? [];
  const marked = new Map();
  for (const access of best ? [] : focus.length ? focus : lastAccess ? [lastAccess] : []) {
    const offset = access.target.offset;
    if (offset === undefined) continue;
    const operation = access.kind === "diagnostic" ? "error" : access.kind === "write" ? "write" : "read";
    if (!marked.has(offset) || operation !== "read") marked.set(offset, operation);
  }
  for (const [offset, operation] of marked) {
    const cell = cells[offset];
    if (!cell) continue;
    cell.classList.add("is-" + operation);
    cell.setAttribute("aria-label", textValue(values[offset]) + ", " + ({read: "leitura", write: "escrita", error: "falha"})[operation]);
    active.push(cell);
  }

  const focused = cells[latest?.target.offset];
  if (focused) {
    const viewport = ui.matrix;
    const left = focused.offsetLeft;
    if (left < viewport.scrollLeft || left + focused.offsetWidth > viewport.scrollLeft + viewport.clientWidth) {
      viewport.scrollLeft = left - viewport.clientWidth / 2;
    }
  }
  if (invalid) {
    const indices = latest.target.indices;
    const row = indices[0] - bounds[0].lo;
    const column = indices.at(-1) - bounds.at(-1).lo;
    const headers = [
      indices.length === bounds.length ? topHeaders[column] : null,
      matrix ? leftHeaders[row] : null
    ].filter(Boolean);
    for (const element of headers) element.classList.add("header-error");
    active.push(...headers);
  }
}

function visibleBindings(state, event) {
  const visible = new Map();
  for (const item of state.bindings.values()) {
    if (item.frame === 0 || item.frame === event?.frame) visible.set(item.name, item);
  }
  return [...visible.values()];
}

function setText(id, content) {
  const element = ui[id];
  if (element.textContent !== content) element.textContent = content;
}

function normalizedOutput(value) {
  return value.replaceAll("\r\n", "\n").replace(/\n$/, "");
}

function renderState(event, manual) {
  const state = stateAt(event?.end ?? -1);
  const bindings = visibleBindings(state, event);
  const arrays = new Map();
  for (const item of bindings) if (item.type.kind === "array") arrays.set(item.storage, item);
  const recentStorage = [...state.traversal.keys()].at(-1);
  if (recentStorage && !arrays.has(recentStorage)) {
    const suspended = [...state.bindings.values()].find(item => item.storage === recentStorage && item.type.kind === "array");
    if (suspended) arrays.set(suspended.storage, suspended);
  }
  const selected = renderStructureOptions([...arrays.values()], event, manual);
  renderMatrix(selected, state, event);

  const scalars = bindings.filter(item => item.type.kind === "scalar");
  ui["vars-empty"].hidden = scalars.length > 0;
  ui.variables.replaceChildren(...scalars.map(item => {
    const stored = state.stores.get(item.storage);
    const value = item.offset === null ? stored : stored?.[item.offset];
    const field = node("div", "variable");
    field.append(node("dt", null, item.label), node("dd", null, textValue(value)));
    return field;
  }));
  ui["output-empty"].hidden = Boolean(state.output);
  ui.output.hidden = !state.output;
  setText("output", state.output);
  const compare = ui["compare-output"].checked && executionStatus === "complete" && position === steps.length - 1;
  ui.comparison.hidden = !compare;
  if (compare) {
    const expected = normalizedOutput(ui.expected.value);
    const equal = normalizedOutput(state.output) === expected;
    ui.comparison.classList.toggle("mismatch", !equal);
    setText("comparison", equal ? "Igual à saída esperada." : "Difere da saída esperada: " + (expected || "(vazia)"));
  }
}

function renderControls() {
  const busy = executionStatus === "running";
  const completed = executionStatus === "complete";
  const fault = Boolean(diagnostics[executionStatus]);
  ui.status.dataset.tone = busy ? "running" : completed ? "success" : fault ? "error" : "idle";
  setText("status", busy ? "Executando" : completed ? "Concluído" : fault ? diagnostics[executionStatus] : executionStatus === "changed" ? "Código ou entrada alterados" : "Pronto");
  ui["jump-error"].hidden = !fault || position === steps.length - 1;
  ui.run.hidden = busy;
  ui.cancel.hidden = !busy;
  ui.language.disabled = busy;
  ui["open-file"].disabled = busy;
  ui.source.readOnly = busy;
  ui.input.readOnly = busy;
  ui.previous.disabled = busy || position < 1;
  ui.next.disabled = busy || position >= steps.length - 1;
  ui.play.disabled = busy || steps.length < 2;
  ui["timeline-range"].disabled = busy || steps.length < 2;
  ui["timeline-range"].max = Math.max(0, steps.length - 1);
  ui["timeline-range"].value = Math.max(0, position);
  setText("step-count", Math.max(0, position + 1) + " / " + steps.length);
  ui.play.classList.toggle("is-playing", playback !== null);
  setText("play-label", playback === null ? "Reproduzir" : "Pausar");
}

function render(manual = false) {
  const event = steps[position];
  const fault = event?.kind === "diagnostic";
  markLine(event?.at, fault);
  renderState(event, manual);
  renderControls();
  setText("event-kind", fault ? diagnostics[event.category] : eventLabels[event?.kind] ?? "Evento");
  const detail = event?.message ?? (executionStatus === "running" ? "Registrando os passos." : "Execute o código para explorar os passos.");
  const location = fault && event.at ? "Linha " + event.at.line + ", coluna " + event.at.col + ". " : "";
  setText("event-message", location + detail);
  ui["event-detail"].classList.toggle("fault", fault);
  const details = event?.details ?? [];
  const showDetails = details.length > 1 && details.join(" ") !== event?.message;
  ui["step-details"].hidden = !showDetails;
  ui["step-operations"].replaceChildren();
  if (showDetails) {
    const concise = details.length > 20 ? [...details.slice(0, 8), "… " + (details.length - 20) + " operações intermediárias …", ...details.slice(-12)] : details;
    ui["step-operations"].replaceChildren(...concise.map(message => node("li", null, message)));
  }
}

function stopPlayback() {
  clearInterval(playback);
  playback = null;
}

function seek(next) {
  position = Math.max(0, Math.min(steps.length - 1, next));
  render();
}

function startPlayback() {
  if (steps.length < 2) return;
  if (position === steps.length - 1) seek(0);
  playback = window.setInterval(() => {
    if (position + 1 >= steps.length - 1) stopPlayback();
    seek(position + 1);
  }, 620 / Number(ui.speed.value));
  renderControls();
}

function closeWorker() {
  worker?.terminate();
  if (workerUrl) URL.revokeObjectURL(workerUrl);
  clearTimeout(workerTimeout);
  worker = null;
  workerUrl = null;
  workerTimeout = null;
}

function clearRun(status = "idle") {
  stopPlayback();
  closeWorker();
  executionStatus = status;
  events = [];
  steps = [];
  position = -1;
  selectedStorage = null;
  checkpoints = new Map();
}

function finishRun(status, preview) {
  closeWorker();
  executionStatus = status;
  indexHistory();
  steps = buildPlaybackSteps(events);
  const active = preview && status === "complete" ? steps.findIndex(step => step.targets.length) : -1;
  position = status === "complete" ? Math.max(0, active) : steps.length - 1;
  render();
}

function stopRun(category, message) {
  if (!worker && executionStatus !== "running") return;
  const last = events.at(-1);
  events.push({kind: "diagnostic", at: last?.at, frame: last?.frame ?? 0, category, message});
  finishRun(category, false);
}

function runCode(preview = false) {
  clearRun("running");
  render();
  try {
    if (canLoadWorkerFile) {
      worker = new Worker("worker.js");
    } else {
      const script = createAlgSyntax.toString() + "\n" + createAlgRuntime.toString()
        + "\ncreateAlgRuntime(createAlgSyntax()).runWorker();";
      workerUrl = URL.createObjectURL(new Blob([script], {type: "text/javascript"}));
      worker = new Worker(workerUrl);
    }
    worker.onmessage = ({data}) => {
      if (data.events) events.push(...data.events);
      if (data.status) finishRun(data.status, preview);
    };
    worker.onerror = () => stopRun("internal", "O navegador interrompeu o processo de simulação.");
    workerTimeout = setTimeout(() => stopRun("limit", "A simulação atingiu o limite de tempo."), 8000);
    worker.postMessage({source: ui.source.value, input: ui.input.value, language: ui.language.value});
  } catch {
    stopRun("internal", "O navegador não conseguiu iniciar o processo de simulação.");
  }
}

function saveDraft() {
  const draft = drafts.get(activeLanguage);
  Object.assign(draft, {source: ui.source.value, input: ui.input.value, expected: ui.expected.value, compare: ui["compare-output"].checked, io: ui.io.open});
}

function showFileStatus(message, error = false) {
  ui["file-status"].hidden = !message;
  ui["file-status"].classList.toggle("error", error);
  setText("file-status", message);
}

function activateDraft(language) {
  clearRun();
  const fresh = !drafts.has(language);
  if (fresh) {
    drafts.set(language, {source: defaultPrograms[language], savedSource: defaultPrograms[language], name: "", input: "", expected: "", compare: false, io: false});
  }
  const draft = drafts.get(language);
  activeLanguage = language;
  ui.language.value = language;
  ui.source.value = draft.source;
  ui.input.value = draft.input;
  ui.expected.value = draft.expected;
  ui["compare-output"].checked = draft.compare;
  ui.expected.hidden = !draft.compare;
  ui.io.open = draft.io;
  ui.source.scrollTop = 0;
  ui.source.scrollLeft = 0;
  showFileStatus(draft.name);
  colorCode();
  render();
  if (fresh) runCode(true);
}

function onProgramChange(refreshCode) {
  clearRun("changed");
  saveDraft();
  if (refreshCode) colorCode();
  render();
}

async function openSourceFile(file) {
  const request = ++fileRequest;
  const extension = /\.(c|pas|pp|p)$/i.exec(file.name);
  if (!extension) {
    showFileStatus("Escolha um arquivo .c, .pas, .pp ou .p.", true);
    return;
  }
  if (file.size > 160000) {
    showFileStatus("O arquivo excede o limite de 40.000 caracteres.", true);
    return;
  }
  let source;
  try {
    source = (await file.text()).replace(/\r\n?/g, "\n");
  } catch {
    if (request === fileRequest) showFileStatus("O navegador não conseguiu ler esse arquivo.", true);
    return;
  }
  if (request !== fileRequest) return;
  if (source.length > 40000 || source.includes("\0")) {
    showFileStatus("Escolha um arquivo de texto com até 40.000 caracteres.", true);
    return;
  }
  saveDraft();
  const language = extension[1].toLowerCase() === "c" ? "c" : "pascal";
  const draft = drafts.get(language);
  if (draft && draft.source !== draft.savedSource && draft.source !== source) {
    const label = language === "c" ? "C" : "Pascal";
    if (!window.confirm("Substituir o código em " + label + " que tem alterações pendentes?")) return;
  }
  drafts.set(language, {source, savedSource: source, name: file.name, input: "", expected: "", compare: false, io: false});
  activateDraft(language);
  ui.source.focus();
}

function downloadSourceFile() {
  saveDraft();
  const draft = drafts.get(activeLanguage);
  const filename = draft.name || (activeLanguage === "c" ? "matriz.c" : "matriz.pas");
  const url = URL.createObjectURL(new Blob([draft.source], {type: "text/plain;charset=utf-8"}));
  const link = node("a");
  link.href = url;
  link.download = filename;
  document.body.append(link);
  link.click();
  link.remove();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
  draft.name = filename;
  draft.savedSource = draft.source;
  showFileStatus("Download iniciado: " + filename);
}

ui.run.addEventListener("click", () => runCode());
ui.cancel.addEventListener("click", () => stopRun("cancelled", "Execução interrompida. Os passos já recebidos continuam disponíveis."));
ui.language.addEventListener("change", () => {
  saveDraft();
  activateDraft(ui.language.value);
});
ui["open-file"].addEventListener("click", () => ui["source-file"].click());
ui["source-file"].addEventListener("change", () => {
  const [file] = ui["source-file"].files;
  ui["source-file"].value = "";
  if (file) openSourceFile(file);
});
ui["save-file"].addEventListener("click", downloadSourceFile);
ui.source.addEventListener("input", () => onProgramChange(true));
ui.source.addEventListener("scroll", syncScroll);
ui.input.addEventListener("input", () => onProgramChange(false));
ui["compare-output"].addEventListener("change", () => {
  ui.expected.hidden = !ui["compare-output"].checked;
  saveDraft();
  render();
});
ui.expected.addEventListener("input", () => {
  saveDraft();
  render();
});
ui.structure.addEventListener("change", () => {
  selectedStorage = Number(ui.structure.value);
  render(true);
});
ui["timeline-range"].addEventListener("input", () => {
  stopPlayback();
  seek(Number(ui["timeline-range"].value));
});
ui.previous.addEventListener("click", () => {
  stopPlayback();
  seek(position - 1);
});
ui.next.addEventListener("click", () => {
  stopPlayback();
  seek(position + 1);
});
ui.play.addEventListener("click", () => {
  if (playback === null) startPlayback();
  else {
    stopPlayback();
    renderControls();
  }
});
ui.speed.addEventListener("change", () => {
  if (playback === null) return;
  stopPlayback();
  startPlayback();
});
ui["jump-error"].addEventListener("click", () => {
  stopPlayback();
  seek(steps.length - 1);
});
ui.coverage.addEventListener("click", () => ui.guide.showModal());
document.addEventListener("keydown", event => {
  if (event.key === "Enter" && (event.ctrlKey || event.metaKey) && !ui.guide.open && !worker) {
    event.preventDefault();
    runCode();
  }
});

activateDraft(activeLanguage);
