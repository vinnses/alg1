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
const pasKeywords = new Set("program const type var integer longint int64 qword boolean real char string record array begin end if then else for to downto do while repeat until uses with case of break continue exit function procedure and or not div mod true false".split(" "));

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
const matrixView = {viewport: ui.matrix, caption: ui["matrix-caption"], region: ui["matrix-region"], note: ui["matrix-note"]};
const structureViews = new Map();
let mirror = [];
let playgroundExample = null;
let activity = null;
let catalog = null;
let studyMode = "exercicios";
let studyPreview = null;
let contentRequest = null;
const stackCards = new Map();
let previousStackTop = null;
let runCheck = null;
let renderedOutput = null;
let expectedOutput = null;
let visualZoom = 100;
const frameNumbers = new Map();
const crtColors = ["", "#263d9e", "#207941", "#247c82", "#9a2929", "#7b307c", "#8b561f", "#b9c0cc", "#585e6f", "#7291ed", "#7bdc94", "#72d9e1", "#f18888", "#e283ea", "#f5dc78", "#f0f4fd"];
let fileName = "";
let savedSource = "";
let fileRequest = 0;
let stepListPosition = -1;

function node(tag, className, content) {
  const element = document.createElement(tag);
  if (className) element.className = className;
  if (content !== undefined) element.textContent = content;
  return element;
}

function textValue(value) {
  if (value === null || value === undefined) return "·";
  if (value?.fields) return value.fields.map(([name, item]) => name + ": " + textValue(item)).join(" · ");
  return typeof value === "boolean" ? (value ? "true" : "false") : String(value);
}

function recordDiagram(value) {
  const list = node("dl", "record-diagram");
  for (const [name, item] of value.fields) {
    const line = node("div", "record-field");
    const field = node("dd");
    field.append(item?.fields ? recordDiagram(item) : textValue(item));
    line.append(node("dt", null, name), field);
    list.append(line);
  }
  return list;
}

function sourceTokens(line) {
  const pattern = /\/\/.*|\{[^}]*\}|\(\*.*?\*\)|'(?:''|[^'])*'|\b\d+\b|\b[A-Za-z_]\w*\b/g;
  return [...line.matchAll(pattern)].map(match => {
    const word = match[0];
    const kind = word.startsWith("//") || word.startsWith("{") || word.startsWith("(*") ? "comment"
      : word.startsWith("'") ? "string"
      : /^\d/.test(word) ? "number"
      : pasKeywords.has(word.toLowerCase()) ? "keyword" : null;
    return {start: match.index, end: match.index + word.length, kind};
  });
}

function fillLine(element, text, fault) {
  const ranges = sourceTokens(text).filter(token => token.kind);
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
  return {bindings: new Map(), stores: new Map(), traversal: new Map(), regions: new Map(), bestRegions: new Map(), frames: new Map(), returned: new Map(), mainFrame: null, frameOutputs: new Map(), outputRoot: null, output: ""};
}

function cloneState(state) {
  return {bindings: new Map(state.bindings), stores: new Map(state.stores), traversal: new Map(state.traversal), regions: new Map(state.regions), bestRegions: new Map(state.bestRegions), frames: new Map(state.frames), returned: new Map(state.returned), mainFrame: state.mainFrame, frameOutputs: new Map(state.frameOutputs), outputRoot: state.outputRoot, output: state.output};
}

function bindingValue(binding, state) {
  const value = state.stores.get(binding.storage);
  return binding.offset === null ? value : value?.[binding.offset];
}

function applyEvent(state, event) {
  if (event.returnFrame) {
    const {id, value} = event.returnFrame;
    const frame = state.frames.get(id);
    if (frame) {
      const bindings = [...state.bindings.values()].filter(item => item.frame === id || (frame.entryPoint && item.frame === 0));
      const values = bindings.map(binding => ({binding, value: bindingValue(binding, state)}));
      state.returned.set(id, {...frame, values, result: value, returnedAt: event});
      state.frames.delete(id);
    }
  }
  for (const change of event.changes ?? []) {
    if (change.op === "bind") state.bindings.set(change.binding.id, change.binding);
    if (change.op === "storage" || (change.op === "replace" && state.stores.has(change.id))) {
      state.stores.set(change.id, change.value);
    }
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
      if (!state.stores.has(change.id)) continue;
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
  if (event.callFrame) {
    const callFrame = event.callFrame.entryPoint ? {...event.callFrame, name: "Programa principal"} : event.callFrame;
    state.frames.set(callFrame.id, callFrame);
    if (callFrame.entryPoint) state.mainFrame = callFrame;
  }
  if (event.outputReset) {
    state.output = "";
    state.outputRoot = null;
  }
  if (event.output) {
    state.output += event.output;
    state.outputRoot = {event, previous: state.outputRoot};
    state.frameOutputs.set(event.frame, {event, previous: state.frameOutputs.get(event.frame)});
  }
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

function markRegion(grid, region, bounds, width, caption) {
  for (const cell of grid.regionCells) delete cell.dataset.window;
  grid.regionCells = [];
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

function renderMatrix(item, values, state, step, view) {
  let grid = view.grid;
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
  view.caption.textContent = title;
  view.note.hidden = !invalid;
  if (invalid) view.note.textContent = "Tentativa de acesso ao índice " + latest.target.indices.join(", ") + ".";
  const key = item.storage + "|" + tableName + "|" + bounds.map(bound => bound.lo + ":" + bound.hi).join(";");
  if (grid?.key !== key) {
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
    view.viewport.replaceChildren(table);
    view.grid = grid = {
      key, cells, leftHeaders, topHeaders, values: null, active: [], regionCells: [],
      row: -1, column: -1, rowCells: [], columnCells: [], axisHeaders: []
    };
  }
  markRegion(grid, region, bounds, width, view.region);
  const [rowAxis = -1, columnAxis = -1] = best ? [] : matrixAxes(item, state, step, latest?.target);
  markMatrixAxes(grid, rowAxis, columnAxis, width);
  const {cells, leftHeaders, topHeaders, active} = grid;
  for (const element of active) {
    element.classList.remove("is-read", "is-write", "is-error", "header-error");
    element.removeAttribute("aria-label");
  }
  active.length = 0;
  if (values !== grid.values) {
    cells.forEach((cell, index) => {
      const value = values[index];
      if (value?.fields) {
        cell.classList.add("record-cell");
        cell.replaceChildren(recordDiagram(value));
      } else cell.textContent = textValue(value);
      cell.classList.toggle("undefined", value === null);
    });
    grid.values = values;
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
    const {viewport} = view;
    const left = focused.offsetLeft;
    if (left < viewport.scrollLeft || left + focused.offsetWidth > viewport.scrollLeft + viewport.clientWidth) {
      viewport.scrollLeft = left - viewport.clientWidth / 2;
    }
    const top = focused.offsetTop;
    if (top < viewport.scrollTop || top + focused.offsetHeight > viewport.scrollTop + viewport.clientHeight) {
      viewport.scrollTop = top - viewport.clientHeight / 2;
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

function setText(id, content) {
  const element = ui[id];
  if (element.textContent !== content) element.textContent = content;
}

function outputContent(output) {
  const chunks = [];
  for (let chunk = output; chunk; chunk = chunk.previous) chunks.push(chunk.event);
  const fragment = document.createDocumentFragment();
  for (const event of chunks.reverse()) {
    if (event.background) {
      const span = node("span", "terminal-color", event.output);
      span.style.backgroundColor = crtColors[event.background];
      if (event.background > 6) span.classList.add("terminal-color-light");
      fragment.append(span);
    } else fragment.append(event.output);
  }
  return fragment;
}

function stackValues(values, expanded) {
  const list = node("dl", "variables");
  const records = new Map();
  for (const {binding, value} of values) {
    if (binding.type.kind === "scalar" && binding.label.includes(".")) {
      const [name, ...path] = binding.label.split(".");
      if (!records.has(name)) records.set(name, {fields: []});
      records.get(name).fields.push([path.join("."), value]);
      continue;
    }
    const field = node("div", "variable");
    const sizes = binding.type.bounds?.map(({lo, hi}) => hi - lo + 1);
    const displayed = sizes ? (sizes.length === 1 ? sizes[0] + " células" : sizes.join(" × ")) : textValue(value);
    const origin = binding.parameter?.origin;
    const description = displayed + (origin ? " · ref. " + origin : "");
    const cell = node("dd");
    if (sizes && Array.isArray(value)) {
      const details = node("details", "frame-array");
      details.dataset.array = binding.id;
      details.append(node("summary", null, description));
      const fill = () => {
        if (!details.open || details.lastElementChild.tagName === "PRE") return;
        const width = sizes.at(-1);
        const rows = [];
        for (let offset = 0; offset < value.length; offset += width) {
          rows.push(value.slice(offset, offset + width).map(textValue).join("  "));
        }
        details.append(node("pre", null, rows.join("\n")));
      };
      details.open = expanded.has(String(binding.id));
      fill();
      details.addEventListener("toggle", fill);
      cell.append(details);
    } else cell.textContent = description;
    field.append(node("dt", null, binding.label), cell);
    list.append(field);
  }
  for (const [name, record] of records) {
    const field = node("div", "variable variable-record");
    const cell = node("dd");
    cell.append(recordDiagram(record));
    field.append(node("dt", null, name), cell);
    list.append(field);
  }
  return list;
}

function renderStack(state) {
  const active = [...state.frames.values()].reverse();
  const history = [...state.returned.values()].reverse();
  const live = new Map();
  for (const binding of state.bindings.values()) {
    const frame = binding.frame || state.mainFrame?.id;
    if (!live.has(frame)) live.set(frame, []);
    live.get(frame).push({binding, value: bindingValue(binding, state)});
  }
  const keep = new Set([...active, ...history].map(frame => frame.id));
  for (const [id, card] of stackCards) {
    if (keep.has(id)) continue;
    card.element.remove();
    stackCards.delete(id);
  }
  const top = active[0]?.id ?? null;
  const list = ui["stack-frames"];
  ui["stack-empty"].hidden = keep.size > 0;
  [...active, ...history].forEach((frame, index) => {
    let card = stackCards.get(frame.id);
    if (!card) {
      const element = node("li", "stack-card");
      element.dataset.frame = frame.id;
      const details = node("details");
      details.open = true;
      const summary = node("summary", "stack-frame");
      const badge = node("span", "stack-meta");
      summary.append(node("span", "stack-name", frame.name), node("span", "call-number", frameNumbers.has(frame.id) ? "Chamada " + frameNumbers.get(frame.id) : ""), badge);
      const body = node("div", "stack-values");
      details.append(summary, body);
      element.append(details);
      card = {element, body, badge};
      stackCards.set(frame.id, card);
    }
    const status = frame.returnedAt ? "returned" : frame.id === top ? "active" : "stacked";
    card.element.dataset.state = status;
    card.badge.textContent = status === "returned" ? "Encerrado" : status === "active" ? "Em execução" : "Aguardando retorno";
    if (list.children[index] !== card.element) list.insertBefore(card.element, list.children[index] ?? null);
    if (status !== "returned" || card.returnedAt !== frame.returnedAt) {
      const values = frame.values ?? live.get(frame.id) ?? [];
      const expanded = new Set([...card.body.querySelectorAll(".frame-array[open]")].map(element => element.dataset.array));
      const previousOpen = card.body.querySelector(".stack-frame-output")?.scrollTop ?? 0;
      const body = stackValues(values, expanded);
      const output = state.frameOutputs.get(frame.id);
      const content = [body];
      if (frame.result !== undefined) content.push(node("p", "stack-result", "Retorno · " + textValue(frame.result)));
      if (output) {
        const pre = node("pre", "output stack-frame-output");
        pre.setAttribute("aria-label", "Saída de " + frame.name);
        pre.append(outputContent(output));
        content.push(node("h3", "stack-output-label", "Saída"), pre);
      }
      if (!values.length && !output && frame.result === undefined) content.push(node("p", "empty", "Sem valores neste quadro."));
      card.body.replaceChildren(...content);
      const transcript = card.body.querySelector(".stack-frame-output");
      if (transcript) transcript.scrollTop = previousOpen;
      card.returnedAt = frame.returnedAt;
    }
  });
  if (top !== null && previousStackTop !== top) {
    list.scrollTop = 0;
    if (!matchMedia("(prefers-reduced-motion: reduce)").matches) {
      stackCards.get(top)?.element.animate([{transform: "translateY(-4px)"}, {transform: "translateY(0)"}], {duration: 140});
    }
  }
  previousStackTop = top;
  const output = state.outputRoot;
  ui.output.hidden = !output;
  ui["output-empty"].hidden = Boolean(output);
  if (renderedOutput !== output?.event) {
    renderedOutput = output?.event;
    ui.output.replaceChildren(outputContent(output));
  }
}

function renderAllStructures(structures, state, step) {
  for (const [storage, view] of structureViews) {
    if (structures.has(storage)) continue;
    view.card.remove();
    structureViews.delete(storage);
  }
  for (const [storage, {binding, value, owner}] of structures) {
    let view = structureViews.get(storage);
    if (!view) {
      const card = node("article", "structure-card");
      const caption = node("h3", "matrix-caption");
      const viewport = node("div", "structure-grid");
      const region = node("p", "matrix-region");
      const note = node("p", "matrix-note");
      card.append(caption, viewport, region, note);
      view = {card, caption, viewport, region, note};
      structureViews.set(storage, view);
      ui["all-structures"].append(card);
    }
    renderMatrix(owner ? {...binding, label: owner + " · " + binding.label} : binding, value, state, step, view);
  }
}

function renderState(event, manual) {
  const state = stateAt(event?.end ?? -1);
  renderStack(state);
  const arrays = new Map();
  for (const binding of state.bindings.values()) {
    if (binding.type.kind === "array" && !arrays.has(binding.storage)) {
      arrays.set(binding.storage, {binding, value: bindingValue(binding, state)});
    }
  }
  const selected = renderStructureOptions([...arrays.values()].map(item => item.binding), event, manual);
  const fullscreen = ui.fullscreen.open;
  const showAll = fullscreen && (arrays.size > 0 || state.returned.size > 0);
  if (showAll) {
    for (const frame of state.returned.values()) {
      for (const item of frame.values) {
        if (item.binding.type.kind === "array" && !arrays.has(item.binding.storage)) {
          arrays.set(item.binding.storage, {...item, owner: frame.name});
        }
      }
    }
  }
  const all = showAll && arrays.size > 0;
  ui["all-structures"].hidden = !all;
  ui["matrix-viewport"].hidden = all;
  ui["matrix-empty"].hidden = Boolean(selected);
  ui["matrix-wrap"].hidden = !selected;
  if (all) renderAllStructures(arrays, state, event);
  else if (selected) renderMatrix(selected, arrays.get(selected.storage).value, state, event, matrixView);
  const finished = executionStatus === "complete" && position === steps.length - 1;
  ui["output-panel"].hidden = fullscreen && (!finished || !state.output);
  const compare = runCheck && finished;
  ui.comparison.hidden = !compare;
  if (compare) {
    const equal = checkOutput(state.output, runCheck.expected, true);
    ui.comparison.classList.toggle("mismatch", !equal);
    setText("comparison", equal ? "Passou no caso testado." : "A saída diverge neste caso. Revise a entrada e os passos da execução.");
  }
}

function renderControls() {
  const busy = executionStatus === "running";
  const completed = executionStatus === "complete";
  const fault = Boolean(diagnostics[executionStatus]);
  ui.status.dataset.tone = busy ? "running" : completed ? "success" : fault ? "error" : "idle";
  setText("status", busy ? "Executando" : completed ? "Concluído" : fault ? diagnostics[executionStatus] : executionStatus === "changed" ? "Código ou entrada alterados" : "Pronto");
  ui["jump-error"].hidden = !fault || position === steps.length - 1;
  const awaiting = Boolean(contentRequest);
  const canExecute = !busy && !awaiting && Boolean(ui.source.value.trim());
  ui["run-all"].disabled = !canExecute;
  ui["run-all"].hidden = busy;
  ui["clear-code"].disabled = busy || awaiting;
  const customInput = activity?.caso && ui.input.value !== activity.caso.entrada;
  ui["restore-input"].hidden = !customInput;
  ui["restore-input"].disabled = busy;
  ui.cancel.hidden = !busy;
  const hosted = location.protocol !== "file:";
  for (const id of ["book-open", "exercise-open", "exam-open"]) {
    ui[id].hidden = !hosted;
    ui[id].disabled = busy;
  }
  ui["playground-open"].disabled = busy;
  setText("file-name", fileName);
  setText("book-current", activity ? "Solução · " + activity.titulo : playgroundExample ? "Exemplo do livro · " + playgroundExample.titulo : "");
  ui["open-file"].disabled = busy || awaiting;
  ui["save-file"].disabled = awaiting || !ui.source.value;
  ui.source.readOnly = busy || awaiting;
  ui.input.readOnly = busy || awaiting;
  ui.previous.disabled = busy || position < 1;
  ui.next.disabled = busy || position >= steps.length - 1;
  ui.play.disabled = !canExecute || (steps.length === 1);
  ui["timeline-range"].disabled = busy || steps.length < 2;
  ui["timeline-range"].max = Math.max(0, steps.length - 1);
  ui["timeline-range"].value = Math.max(0, position);
  setText("step-count", Math.max(0, position + 1) + " / " + steps.length);
  ui.play.classList.toggle("is-playing", playback !== null);
  setText("play-label", playback === null ? "Reproduzir" : "Pausar");
  ui["all-steps"].hidden = steps.length === 0;
  ui["expected-panel"].hidden = expectedOutput === null;
  ui.expected.value = expectedOutput ?? "";
  renderStepList();
}

function render(manual = false) {
  const event = steps[position];
  const fault = event?.kind === "diagnostic";
  markLine(event?.at, fault);
  renderState(event, manual);
  renderControls();
  setText("event-kind", fault ? diagnostics[event.category] : eventLabels[event?.kind] ?? "");
  const detail = event?.message ?? (executionStatus === "running" ? "Registrando os passos." : "Carregue um código e selecione Reproduzir.");
  const location = event?.at ? "Linha " + event.at.line + (fault ? ", coluna " + event.at.col : "") + " · " : "";
  setText("step-headline", event ? "Passo " + (position + 1) + " · " + (event.headline ?? event.message) : detail);
  setText("current-title", event ? "Passo atual · " + (position + 1) : "Passo atual");
  setText("event-message", location + detail);
  ui["event-detail"].classList.toggle("fault", fault);
  const details = event?.details ?? [];
  const distinct = [...new Set(details.filter(message => message !== detail))];
  ui["step-operations"].replaceChildren(...distinct.slice(0, 24).map(message => node("li", null, message)));
  ui["step-operations"].hidden = distinct.length === 0;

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
  if (steps.length < 2 || playback !== null) return;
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
  runCheck = null;
  events = [];
  steps = [];
  position = -1;
  selectedStorage = null;
  frameNumbers.clear();
  ui["step-list"].replaceChildren();
  stepListPosition = -1;
  checkpoints = new Map();
}

function finishRun(status, action) {
  closeWorker();
  executionStatus = status;
  indexHistory();
  const counts = new Map();
  const calls = [];
  for (const {callFrame} of events) {
    if (!callFrame || callFrame.entryPoint) continue;
    const count = (counts.get(callFrame.name) ?? 0) + 1;
    counts.set(callFrame.name, count);
    calls.push({callFrame, count});
  }
  for (const {callFrame, count} of calls) {
    if (counts.get(callFrame.name) > 1) frameNumbers.set(callFrame.id, count);
  }
  steps = buildPlaybackSteps(events);
  position = action === "play" && steps.length ? 0 : steps.length - 1;
  render();
  if (action === "play") startPlayback();
}

function stopRun(category, message) {
  if (!worker && executionStatus !== "running") return;
  const last = events.at(-1);
  events.push({kind: "diagnostic", at: last?.at, frame: last?.frame ?? 0, category, message});
  finishRun(category, "all");
}

function runCode(action = "play") {
  if (contentRequest || worker || !ui.source.value.trim()) return;
  clearRun("running");
  if (activity?.caso && ui.input.value === activity.caso.entrada) {
    runCheck = {expected: activity.caso.saida};
  }
  render();
  if (!ui.fullscreen.open) ui["visual-panel"].scrollIntoView({block: "center", behavior: matchMedia("(prefers-reduced-motion: reduce)").matches ? "instant" : "smooth"});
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
      if (data.status) finishRun(data.status, action);
    };
    worker.onerror = () => stopRun("internal", "O navegador interrompeu o processo de simulação.");
    workerTimeout = setTimeout(() => stopRun("limit", "A simulação atingiu o limite de tempo."), 8000);
    worker.postMessage({source: ui.source.value, input: ui.input.value, language: "pascal"});
  } catch {
    stopRun("internal", "O navegador não conseguiu iniciar o processo de simulação.");
  }
}

function renderStepList() {
  if (!ui["all-steps"].open || !steps.length) return;
  const list = ui["step-list"];
  if (!list.childElementCount) {
    const rows = document.createDocumentFragment();
    steps.forEach((step, index) => {
      const item = node("li");
      const label = (step.at?.line ? "Linha " + step.at.line + " · " : "") + step.message;
      const button = node("button", "step-link", label);
      button.type = "button";
      button.dataset.step = index;
      item.append(button);
      rows.append(item);
    });
    list.append(rows);
  }
  list.children[stepListPosition]?.firstChild.removeAttribute("aria-current");
  list.children[position]?.firstChild.setAttribute("aria-current", "step");
  stepListPosition = position;
}

function showFileStatus(message, error = false) {
  ui["file-status"].classList.toggle("error", error);
  setText("file-status", message);
}

function loadCode(source = "", input = "", name = "", expected = null) {
  clearRun();
  fileName = name;
  savedSource = source;
  ui.source.value = source;
  ui.input.value = input;
  expectedOutput = expected;
  ui.io.open = Boolean(input) || expected !== null;
  ui.source.scrollTop = 0;
  ui.source.scrollLeft = 0;
  showFileStatus("");
  colorCode();
  render();
}

function downloadFile(source, name) {
  const url = URL.createObjectURL(new Blob([source], {type: "text/plain;charset=utf-8"}));
  const link = node("a");
  link.href = url;
  link.download = name;
  document.body.append(link);
  link.click();
  link.remove();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
}

function downloadSourceFile() {
  if (!ui.source.value) return;
  fileName ||= "programa.pas";
  downloadFile(ui.source.value, fileName);
  savedSource = ui.source.value;
  setText("file-name", fileName);
}

function confirmReplacement(action) {
  if (!ui.source.value || ui.source.value === savedSource) return true;
  const dialog = ui["replace-code"];
  if (dialog.open) return false;
  stopPlayback();
  renderControls();
  setText("replace-question", "Deseja salvar o código antes de " + action + "?");
  return new Promise(resolve => {
    const controller = new AbortController();
    const {signal} = controller;
    function close(choice) {
      controller.abort();
      dialog.close();
      if (choice === "save") downloadSourceFile();
      resolve(choice === "save" || choice === "discard");
    }
    dialog.addEventListener("submit", event => {
      event.preventDefault();
      close(event.submitter?.value);
    }, {signal});
    dialog.addEventListener("cancel", event => {
      event.preventDefault();
      close("cancel");
    }, {signal});
    dialog.showModal();
  });
}

function leaveActivity() {
  contentRequest?.abort();
  contentRequest = null;
  activity = null;
  playgroundExample = null;
}

async function openPlayground() {
  if (!await confirmReplacement("abrir o Playground vazio")) return;
  leaveActivity();
  loadCode();
}

function listStudyItems() {
  const term = ui["study-search"].value.trim().toLowerCase();
  const verified = ui["study-verified"].checked;
  const items = catalog?.atividades.filter(item =>
    item.modo === studyMode && (!verified || item.solucao || item.questoes) &&
    (item.titulo + " " + item.id).toLowerCase().includes(term)
  ) ?? [];
  setText("study-count", items.length + (items.length === 1 ? " atividade" : " atividades"));
  const fragment = document.createDocumentFragment();
  for (const {id, titulo, solucao, questoes, aviso} of items) {
    const row = node("li");
    const button = node("button", null);
    button.type = "button";
    button.dataset.id = id;
    button.setAttribute("aria-pressed", String(studyPreview?.id === id));
    button.append(node("span", null, titulo), node("span", "empty", solucao ? "Solução verificada" : questoes ? (aviso ? "Soluções parciais" : "Soluções por questão") : "Enunciado"));
    row.append(button);
    fragment.append(row);
  }
  ui["study-list"].replaceChildren(fragment);
}

async function openStudy(nextMode) {
  studyMode = nextMode;
  studyPreview = null;
  ui["study-preview"].hidden = true;
  ui["study-search"].value = "";
  ui["study-list"].replaceChildren();
  setText("study-count", "");
  setText("study-title", nextMode === "prova" ? "Provas" : "Exercícios");
  setText("study-status", "Carregando catálogo…");
  ui.study.showModal();
  try {
    catalog ??= await fetchActivityData("catalogo");
    if (!ui.study.open || studyMode !== nextMode) return;
    listStudyItems();
    setText("study-status", "Escolha uma atividade.");
  } catch {
    setText("study-status", "O catálogo não pôde ser carregado.");
  }
}

async function previewStudy(id) {
  contentRequest?.abort();
  const request = new AbortController();
  contentRequest = request;
  studyPreview = null;
  ui["study-preview"].hidden = true;
  setText("study-status", "Carregando enunciado…");
  try {
    const data = await fetchActivityData(id, request.signal);
    if (request.signal.aborted || !ui.study.open) return;
    studyPreview = data;
    setText("study-status", "");
    setText("study-name", data.titulo);
    setText("study-reference", data.referencia);
    setText("study-statement", data.enunciado);
    const questions = (data.questoes ?? []).map((question, index) => {
      const button = node("button", "button button-primary", "Abrir questão " + (index + 1));
      button.type = "button";
      button.addEventListener("click", () => previewStudy(question));
      return button;
    });
    ui["study-questions"].replaceChildren(...questions);
    ui["study-questions"].hidden = questions.length === 0;
    setText("study-solution-status", data.aviso ?? (data.solucao || questions.length ? "" :
      "Enunciado para consulta. Solução verificada indisponível."));
    ui["study-import"].hidden = !data.solucao;
    ui["study-preview"].hidden = false;
    ui["study-source"].hidden = !data.fonteUrl;
    if (data.fonteUrl) ui["study-source"].href = data.fonteUrl;
    for (const button of ui["study-list"].querySelectorAll("button")) {
      button.setAttribute("aria-pressed", String(button.dataset.id === id));
    }
  } catch {
    if (!request.signal.aborted) setText("study-status", "O enunciado não pôde ser carregado.");
  } finally {
    if (contentRequest === request) contentRequest = null;
  }
}

async function fetchStudySolution(selected, signal) {
  const response = await fetch("conteudo/" + selected.solucao, {signal});
  if (!response.ok) throw new Error("Código indisponível");
  return response.text();
}

function showStudySolution(selected, source) {
  leaveActivity();
  activity = selected;
  loadCode(source, selected.caso?.entrada ?? "", selected.id + ".pas", selected.caso?.saida ?? null);
}

async function loadLinkedExam() {
  const exam = new URLSearchParams(location.search).get("prova");
  if (location.protocol === "file:" || !/^\d{4}\.\d\.\d$/.test(exam ?? "")) return;
  const request = new AbortController();
  contentRequest = request;
  renderControls();
  try {
    const selected = await fetchActivityData("prova-" + exam.replaceAll(".", "-"), request.signal);
    if (!selected.solucao) throw new Error("Sem solução cadastrada");
    const source = await fetchStudySolution(selected, request.signal);
    if (!request.signal.aborted && contentRequest === request) {
      contentRequest = null;
      showStudySolution(selected, source);
    }
  } catch {
    if (!request.signal.aborted) showFileStatus("A solução da prova não pôde ser carregada.", true);
  } finally {
    if (contentRequest === request) {
      contentRequest = null;
      renderControls();
    }
  }
}

async function importStudySolution() {
  const selected = studyPreview;
  if (!selected?.solucao || !await confirmReplacement("abrir a solução")) return;
  const request = new AbortController();
  contentRequest?.abort();
  contentRequest = request;
  ui["study-import"].disabled = true;
  try {
    const source = await fetchStudySolution(selected, request.signal);
    if (!ui.study.open || studyPreview !== selected || request.signal.aborted) return;
    contentRequest = null;
    showStudySolution(selected, source);
    ui.study.close();
    ui.source.focus();
  } catch {
    if (!request.signal.aborted) setText("study-status", "A solução não pôde ser carregada.");
  } finally {
    if (contentRequest === request) contentRequest = null;
    ui["study-import"].disabled = false;
  }
}

function onProgramChange(refreshCode) {
  clearRun("changed");
  if (refreshCode) colorCode();
  render();
}

async function openSourceFile(file) {
  const request = ++fileRequest;
  const extension = /\.(pas|pp|p)$/i.exec(file.name);
  if (!extension) {
    showFileStatus("Escolha um arquivo Pascal (.pas, .pp ou .p).", true);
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
  if (request !== fileRequest || worker || contentRequest) return;
  if (source.length > 40000 || source.includes("\0")) {
    showFileStatus("Escolha um arquivo de texto com até 40.000 caracteres.", true);
    return;
  }
  if (!await confirmReplacement("substituir")) return;
  playgroundExample = null;
  loadCode(source, activity ? ui.input.value : "", file.name, activity?.caso?.saida ?? null);
  ui.source.focus();
}

installBookCatalog(ui, async example => {
  if (worker || !await confirmReplacement("substituir")) return false;
  leaveActivity();
  playgroundExample = example;
  loadCode(studentPascalSource(example.demo), example.entrada, example.id + ".pas", example.criterio ?? example.saida ?? null);
  return true;
});
function changeZoom(value) {
  visualZoom = Math.max(50, Math.min(175, value));
  ui["visual-panel"].style.setProperty("--matrix-zoom", String(visualZoom / 100));
  setText("zoom-reset", visualZoom + "%");
  ui["zoom-out"].disabled = visualZoom === 50;
  ui["zoom-in"].disabled = visualZoom === 175;
}
ui["zoom-out"].addEventListener("click", () => changeZoom(visualZoom - 25));
ui["zoom-in"].addEventListener("click", () => changeZoom(visualZoom + 25));
ui["zoom-reset"].addEventListener("click", () => changeZoom(100));
ui["menu-toggle"].addEventListener("click", () => {
  const toggle = ui["menu-toggle"];
  toggle.setAttribute("aria-expanded", String(toggle.getAttribute("aria-expanded") !== "true"));
});
ui["main-menu"].addEventListener("click", event => {
  if (event.target.closest("button")) ui["menu-toggle"].setAttribute("aria-expanded", "false");
});
ui["fullscreen-open"].addEventListener("click", () => {
  ui["fullscreen-transport"].append(ui["timeline-controls"]);
  ui["visual-heading"].prepend(ui["step-headline"]);
  ui["fullscreen-body"].append(ui["visual-panel"], ui["output-panel"]);
  ui["fullscreen-close"].hidden = false;
  ui.fullscreen.showModal();
  render(true);
});
ui["fullscreen-close"].addEventListener("click", () => ui.fullscreen.close());
ui.fullscreen.addEventListener("close", () => {
  ui["timeline-panel"].append(ui["timeline-controls"], ui["step-headline"]);
  ui["view-column"].append(ui["visual-panel"], ui["output-panel"]);
  ui["fullscreen-close"].hidden = true;
  ui["all-structures"].replaceChildren();
  structureViews.clear();
  render(true);
  ui["fullscreen-open"].focus({preventScroll: true});
});
ui["playground-open"].addEventListener("click", openPlayground);
ui["exercise-open"].addEventListener("click", () => openStudy("exercicios"));
ui["exam-open"].addEventListener("click", () => openStudy("prova"));
ui["study-search"].addEventListener("input", listStudyItems);
ui["study-verified"].addEventListener("change", listStudyItems);
ui["study-list"].addEventListener("click", event => {
  const button = event.target.closest("[data-id]");
  if (button) previewStudy(button.dataset.id);
});
ui["study-import"].addEventListener("click", importStudySolution);
ui.study.addEventListener("close", () => {
  if (ui.study.open) return;
  contentRequest?.abort();
  contentRequest = null;
});
ui["run-all"].addEventListener("click", () => {
  if (steps.length) {
    stopPlayback();
    seek(steps.length - 1);
  } else runCode("all");
});
ui["clear-code"].addEventListener("click", async () => {
  if (!await confirmReplacement("limpar")) return;
  playgroundExample = null;
  leaveActivity();
  loadCode();
  ui.source.focus();
});
ui["restore-input"].addEventListener("click", () => {
  if (!activity?.caso) return;
  ui.input.value = activity.caso.entrada;
  onProgramChange(false);
  ui.input.focus();
});
ui.cancel.addEventListener("click", () => stopRun("cancelled", "Execução interrompida. Os passos já recebidos continuam disponíveis."));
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
ui["all-steps"].addEventListener("toggle", renderStepList);
ui["step-list"].addEventListener("click", event => {
  const button = event.target.closest("[data-step]");
  if (!button) return;
  stopPlayback();
  seek(Number(button.dataset.step));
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
  if (!steps.length) runCode();
  else if (playback === null) startPlayback();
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
  if (event.key === "Enter" && (event.ctrlKey || event.metaKey) && !document.querySelector("dialog[open]") && !worker) {
    event.preventDefault();
    runCode();
  }
});

async function installLegacyExports() {
  const drafts = await loadLegacyDrafts().catch(() => []);
  for (const [key, draft] of drafts) {
    if (typeof draft?.source !== "string" || !draft.source.trim() || key.endsWith("/c") || /\.c$/i.test(draft.name ?? "")) continue;
    const name = draft.name || key.replaceAll("/", "-") + ".pas";
    const button = node("button", "button", "Baixar " + name);
    button.type = "button";
    button.addEventListener("click", () => downloadFile(draft.source, name));
    const item = node("li");
    item.append(button);
    ui["legacy-list"].append(item);
  }
  ui["legacy-drafts"].hidden = !ui["legacy-list"].childElementCount;
}

loadCode();
loadLinkedExam();
installLegacyExports();
