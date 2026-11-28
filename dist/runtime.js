"use strict";

function createAlgRuntime(syntax) {
  const EVENT_LIMIT = 24000;
  const UNSET = null;

  function run({source, input = "", randomSeed}, onEvent) {
    input = input.replace(/\r\n?/g, "\n");
    const events = [];
    const globals = new Map();
    const scopes = [{symbols: globals, bindings: []}];
    const routines = new Map();
    const activeCounters = new Set();
    let frame = 0;
    let crt = false;
    let background = 0;
    let randomState = 0;
    const wideTypes = {
      int64: {lo: -(1n << 63n), hi: (1n << 63n) - 1n},
      qword: {lo: 0n, hi: (1n << 64n) - 1n}
    };
    let serial = 0;
    let cursor = 0;
    let outputLength = 0;
    let allocated = 0;
    let calls = 0;
    let evaluationDepth = 0;
    let activity = null;
    let activitySequence = 0;
    let lastAt = {line: 1, col: 1};

    const fail = (category, at, message) => { throw syntax.problem(category, at, message); };
    const runtime = (at, message) => fail("runtime", at, message);
    const unsupported = (at, message) => fail("unsupported", at, message);
    const isReal = value => value !== null && typeof value === "object" && Object.hasOwn(value, "real");
    const scalarValue = value => isReal(value) ? value.real : value;
    const format = value => typeof value === "boolean" ? (value ? "TRUE" : "FALSE") : value?.recordType ? "registro" : String(scalarValue(value));

    function emit(kind, at, message, options = {}) {
      if (events.length >= EVENT_LIMIT && kind !== "diagnostic") {
        fail("limit", at, "A execução atingiu o limite de " + EVENT_LIMIT.toLocaleString("pt-BR") + " registros.");
      }
      lastAt = at ?? lastAt;
      const event = {kind, at, message, frame, activity, ...options};
      events.push(event);
      onEvent?.(event);
    }

    function integer(value, at) {
      if (!Number.isInteger(value)) runtime(at, "A operação requer um inteiro.");
      if (value < -2147483648 || value > 2147483647) runtime(at, "O valor está fora da faixa dos inteiros de 32 bits.");
      return value === 0 ? 0 : value;
    }

    function real(value, at) {
      const number = typeof value === "bigint" ? Number(value) : scalarValue(value);
      if (!Number.isFinite(number)) runtime(at, "A operação requer um real finito.");
      return {real: number};
    }

    function wideInteger(type, value, at) {
      if (typeof value !== "bigint" && !Number.isSafeInteger(value)) runtime(at, "A operação requer um inteiro.");
      const number = BigInt(value);
      const {lo, hi} = wideTypes[type];
      if (number < lo || number > hi) runtime(at, "O valor está fora da faixa de " + (type === "qword" ? "QWord" : "Int64") + ".");
      return number;
    }

    function numberLiteral(node, sign = 1) {
      if (node.real) return real(sign * node.value, node.at);
      const value = sign * node.value;
      if (value >= -2147483648 && value <= 2147483647) return integer(value, node.at);
      const exact = BigInt(sign) * BigInt(node.raw);
      return wideInteger(exact > wideTypes.int64.hi ? "qword" : "int64", exact, node.at);
    }

    function cast(type, value, at) {
      if (type.name === "real") return real(value, at);
      if (Object.hasOwn(wideTypes, type.name)) return wideInteger(type.name, value, at);
      if (type.name === "integer") {
        const number = typeof value === "bigint" ? Number(value) : value;
        return integer(number, at);
      }
      if (type.name === "boolean" && typeof value === "boolean") return value;
      if (type.name === "string" && typeof value === "string") return value.slice(0, type.capacity);
      if (type.name === "char" && typeof value === "string" && value.length === 1) return value;
      runtime(at, "O valor é incompatível com o tipo " + type.name + ".");
    }

    function condition(value, at) {
      if (typeof value === "boolean") return value;
      runtime(at, "A condição em Pascal precisa de um Boolean.");
    }

    function arithmetic(op, a, b, at) {
      const realOperation = isReal(a) || isReal(b) || op === "/";
      if (["=", "<>", "<", "<=", ">", ">="].includes(op)) {
        a = scalarValue(a);
        b = scalarValue(b);
        const numeric = value => typeof value === "number" || typeof value === "bigint";
        const compatibleScalars = typeof a === typeof b && (typeof a === "boolean" || typeof a === "string");
        if (!(numeric(a) && numeric(b)) && !compatibleScalars) runtime(at, "Os operandos da comparação são incompatíveis.");
        const equal = a === b || (numeric(a) && numeric(b) && typeof a !== typeof b && a <= b && a >= b);
        const compare = {"=": () => equal, "<>": () => !equal, "<": () => a < b, "<=": () => a <= b, ">": () => a > b, ">=": () => a >= b};
        const value = compare[op]();
        emit("compare", at, format(a) + " " + op + " " + format(b) + " → " + (value ? "verdadeiro" : "falso") + ".");
        return value;
      }
      if (op === "+" && typeof a === "string" && typeof b === "string") return (a + b).slice(0, 255);
      if (realOperation) {
        if (!["+", "-", "*", "/"].includes(op)) runtime(at, "Esta operação requer operandos inteiros.");
        a = real(a, at).real;
        b = real(b, at).real;
        if (op === "/" && !b) runtime(at, "Divisão por zero.");
        const result = real(op === "+" ? a + b : op === "-" ? a - b : op === "*" ? a * b : a / b, at);
        if (activity) emit("compute", at, format(a) + " " + op + " " + format(b) + " → " + format(result) + ".");
        return result;
      }
      if (typeof a === "bigint" || typeof b === "bigint") {
        const type = a > wideTypes.int64.hi || b > wideTypes.int64.hi ? "qword" : "int64";
        a = wideInteger(type, a, at);
        b = wideInteger(type, b, at);
        if (["div", "mod"].includes(op) && !b) runtime(at, "Divisão por zero.");
        const value = op === "+" ? a + b : op === "-" ? a - b : op === "*" ? a * b : op === "div" ? a / b : a % b;
        const result = wideInteger(type, value, at);
        if (activity) emit("compute", at, format(a) + " " + op + " " + format(b) + " → " + format(result) + ".");
        return result;
      }
      a = integer(a, at);
      b = integer(b, at);
      let result;
      if (op === "+" || op === "-" || op === "*") {
        result = integer(op === "+" ? a + b : op === "-" ? a - b : a * b, at);
      } else {
        if (!b) runtime(at, "Divisão por zero.");
        if (a === -2147483648 && b === -1) runtime(at, "O quociente está fora da faixa dos inteiros de 32 bits.");
        result = integer(op === "mod" ? a % b : Math.trunc(a / b), at);
      }
      if (activity) emit("compute", at, format(a) + " " + op + " " + format(b) + " → " + format(result) + ".");
      return result;
    }

    function find(name) {
      for (let i = scopes.length - 1; i >= 0; i--) {
        const scope = scopes[i];
        if (scope.symbols.has(name)) return scope.symbols.get(name);
        if (scope.base) break;
      }
      return globals.get(name);
    }

    function declare(symbol) {
      const scope = scopes.at(-1);
      if (scope.symbols.has(symbol.name)) fail("syntax", symbol.at, "Identificador já declarado neste escopo: " + symbol.label + ".");
      scope.symbols.set(symbol.name, symbol);
    }

    function constValue(node) {
      if (node.kind === "literal") {
        return typeof node.value === "number" ? numberLiteral(node) : node.value;
      }
      if (node.kind === "ref" && !node.path?.length && !node.indices.length) {
        const symbol = find(node.name);
        if (symbol?.kind === "constant") return symbol.value;
      }
      if (node.kind === "unary" && (node.op === "+" || node.op === "-")) {
        const sign = node.op === "-" ? -1 : 1;
        if (node.value.kind === "literal" && typeof node.value.value === "number") return numberLiteral(node.value, sign);
        const value = constValue(node.value);
        if (typeof value === "bigint") return sign === 1 ? value : wideInteger("int64", -value, node.at);
        return isReal(value) ? real(sign * value.real, node.at) : integer(sign * value, node.at);
      }
      if (node.kind === "binary" && ["+", "-", "*", "div", "mod", "/", "%"].includes(node.op)) {
        return arithmetic(node.op, constValue(node.left), constValue(node.right), node.at);
      }
      unsupported(node.at, "Use uma constante ou expressão aritmética constante nesta declaração.");
    }

    function resolve(type, at) {
      if (type.kind === "scalar") {
        if (type.name !== "string") return type;
        const capacity = type.capacity ? integer(constValue(type.capacity), at) : 255;
        if (capacity < 1 || capacity > 255) fail("syntax", at, "O tamanho de String deve estar entre 1 e 255.");
        return {...type, capacity};
      }
      if (type.kind === "named") {
        const symbol = find(type.name);
        if (symbol?.kind !== "type") fail("syntax", type.at, "Tipo desconhecido: " + type.label + ".");
        return symbol.type;
      }
      if (type.kind === "record") {
        const fields = new Map();
        for (const field of type.fields) {
          if (fields.has(field.name)) fail("syntax", field.at, "Campo duplicado: " + field.label + ".");
          const fieldType = resolve(field.type, field.at);
          fields.set(field.name, {...field, type: fieldType});
        }
        return {kind: "record", fields};
      }
      const item = resolve(type.item, at);
      const bounds = type.bounds.map(bound => ({
        lo: integer(constValue(bound.from), at), hi: integer(constValue(bound.to), at)
      }));
      const dimensions = [...bounds, ...(item.bounds ?? [])];
      if (dimensions.length > 2) unsupported(at, "O simulador aceita vetores e matrizes de até duas dimensões.");
      if (dimensions.some(({lo, hi}) => hi < lo)) runtime(at, "Cada dimensão da estrutura deve conter pelo menos um elemento.");
      return {kind: "array", item: item.kind === "array" ? item.item : item, bounds: dimensions};
    }

    function initialValue(type, at, global) {
      if (!global) return UNSET;
      const kind = type.item?.name ?? type.name;
      if (kind && Object.hasOwn(wideTypes, kind)) return 0n;
      if (kind === "string") return "";
      if (kind === "char") return "\0";
      return kind === "boolean" ? false : kind === "real" ? real(0, at) : 0;
    }

    function allocate(type, at, values, global = false) {
      if (type.kind === "record") {
        const fields = new Map();
        for (const [name, field] of type.fields) {
          fields.set(name, allocate(field.type, at, values?.fields.get(name), global));
        }
        return {id: ++serial, type, fields};
      }
      const count = type.kind === "scalar" ? 1 : type.bounds.reduce((total, {lo, hi}) => total * (hi - lo + 1), 1);
      allocated += count;
      if (count > 1024 || allocated > 100000) fail("limit", at, "Limite de células do simulador atingido.");
      if (type.item?.kind === "record") {
        const elements = Array.from({length: count}, (_, index) => allocate(type.item, at, values?.[index], global));
        return {id: ++serial, type, elements};
      }
      const fallback = initialValue(type, at, global);
      return {id: ++serial, type, value: type.kind === "scalar"
        ? values ? values[0] : fallback
        : Array.from({length: count}, (_, index) => values ? values[index] ?? UNSET : fallback)};
    }

    function snapshot(storage) {
      if (storage.fields) {
        return {recordType: storage.type, fields: new Map([...storage.fields].map(([name, field]) => [name, snapshot(field)]))};
      }
      if (storage.elements) return storage.elements.map(snapshot);
      return Array.isArray(storage.value) ? storage.value.slice() : [storage.value];
    }

    function recordCell(storage) {
      const fields = [...storage.type.fields].map(([name, field]) => {
        const child = storage.fields.get(name);
        const value = child.fields ? recordCell(child) : child.type.kind === "array" ? "Vetor ou matriz" : scalarValue(child.value);
        return [field.label, value];
      });
      return {fields};
    }

    function traceValue(storage) {
      if (storage.elements) return storage.elements.map(recordCell);
      return Array.isArray(storage.value) ? storage.value.map(scalarValue) : scalarValue(storage.value);
    }

    function restore(storage, values, changes) {
      if (storage.fields) {
        for (const [name, field] of storage.fields) restore(field, values.fields.get(name), changes);
        return;
      }
      if (storage.elements) {
        storage.elements.forEach((element, index) => restore(element, values[index]));
      } else {
        storage.value = storage.type.kind === "array" ? values.slice() : values[0];
      }
      if (changes) changes.push({op: "replace", id: storage.id, value: traceValue(storage)});
    }

    function expectRecord(type, value, at) {
      if (value?.recordType !== type) runtime(at, "O valor precisa ter o mesmo tipo de registro.");
      return value;
    }

    function describe(symbol) {
      const {storage, offset, id, name, label, type, frame: origin, parameter} = symbol;
      return {id, name, label, frame: origin, type, storage: storage.id, offset, parameter};
    }

    function bind(entry, type, storage, offset = null, owns = true, readonly = false, reference) {
      const symbol = {...entry, kind: "variable", id: ++serial, frame, type, storage, offset, readonly, anchor: reference?.anchor, target: reference?.target};
      declare(symbol);
      const scope = scopes.at(-1);
      const changes = [];
      function publish(field) {
        if (field.type.kind === "record") {
          field.fields = new Map();
          for (const [name, definition] of field.type.fields) {
            const child = {...field, id: ++serial,
              name: field.name + "." + name, label: field.label + "." + definition.label,
              storage: field.storage.fields.get(name), type: definition.type};
            if (field.parameter?.origin) {
              child.parameter = {...field.parameter, origin: field.parameter.origin + "." + definition.label};
            }
            field.fields.set(name, child);
            publish(child);
          }
          return;
        }
        scope.bindings.push(field.id);
        if (owns || field.anchor) changes.push({op: "storage", id: field.storage.id, value: traceValue(field.storage)});
        changes.push({op: "bind", binding: describe(field)});
      }
      publish(symbol);
      emit("declare", entry.at, entry.label + (owns ? " declarado." : " associado ao argumento."), {changes});
      return symbol;
    }

    function fieldSlot(ref, field) {
      const stored = ref.storage.fields?.get(field.name);
      if (!stored) fail("syntax", field.at, "Campo desconhecido: " + field.label + ".");
      const symbol = ref.symbol.fields?.get(field.name) ?? ref.symbol;
      return {...ref, symbol, storage: stored, type: stored.type, label: ref.label + "." + ref.type.fields.get(field.name).label};
    }

    function indexedSlot(ref, expressions, at) {
      const {storage, type, label, symbol} = ref;
      if (type.name === "string" && expressions.length === 1) {
        const expr = expressions[0];
        const index = integer(evaluate(expr), expr.at);
        const value = read(ref, at);
        if (index < 1 || index > value.length) fail("bounds", expr.at, "O índice de " + label + " precisa estar entre 1 e " + value.length + ".");
        return {...ref, type: {kind: "scalar", name: "char"}, textIndex: index - 1, label: label + "[" + index + "]"};
      }
      if (type.kind !== "array" || expressions.length !== type.bounds.length) {
        unsupported(at, "Informe um índice por dimensão em " + label + ".");
      }
      const indices = [];
      const indexSources = [];
      let offset = 0;
      for (let index = 0; index < expressions.length; index++) {
        const expr = expressions[index];
        const value = integer(evaluate(expr), expr.at);
        indices.push(value);
        const source = expr.kind === "ref" && !expr.path?.length && !expr.indices.length ? find(expr.name) : null;
        indexSources.push(source?.kind === "variable" && source.offset === null ? source.storage.id : null);
        const {lo, hi} = type.bounds[index];
        if (value < lo || value > hi) {
          const target = {binding: symbol.id, storage: storage.id, indices, indexSources, invalid: true};
          throw Object.assign(syntax.problem("bounds", at, label + "[" + indices.join(", ") + "] acessa o índice " + value + " fora de " + lo + "…" + hi + "."), {target});
        }
        offset = offset * (hi - lo + 1) + (value - lo);
      }
      const target = {binding: symbol.id, storage: storage.id, offset, indices, indexSources};
      const labelAt = label + "[" + indices.join(", ") + "]";
      if (storage.elements) {
        const anchor = ref.anchor ?? {storage, offset, target};
        return {...ref, storage: storage.elements[offset], type: type.item, offset: null, anchor, label: labelAt};
      }
      return {...ref, type: type.item, offset, target, label: labelAt};
    }

    function slot(node) {
      let symbol = find(node.name);
      if (!symbol && crt && node.name === "black") symbol = {kind: "constant", value: 0, label: node.label};
      if (!symbol) fail("syntax", node.at, "Identificador não declarado: " + node.label + ".");
      if (symbol.kind === "constant" && !node.path?.length && !node.indices.length) return {constant: true, value: symbol.value, label: symbol.label};
      let ref = symbol.kind === "fieldAlias" ? symbol.ref : {symbol, storage: symbol.storage, offset: symbol.offset, anchor: symbol.anchor,
        target: symbol.target, type: symbol.type, label: symbol.label};
      if (symbol.kind !== "variable" && symbol.kind !== "fieldAlias") fail("syntax", node.at, "Esperava uma variável: " + node.label + ".");
      const path = node.path ?? [];
      for (const part of path) ref = part.field ? fieldSlot(ref, part.field) : indexedSlot(ref, part.indices, part.at);
      return ref;
    }

    function location(ref) {
      return ref.anchor?.target ?? ref.target ?? null;
    }

    function refreshAnchor(ref, changes) {
      const anchor = ref.anchor;
      if (anchor) changes.push({op: "set", id: anchor.storage.id, offset: anchor.offset, value: recordCell(anchor.storage.elements[anchor.offset])});
    }

    function read(ref, at) {
      if (ref.constant) return ref.value;
      if (ref.type.kind === "record") {
        if (ref.anchor) emit("read", at, "Leitura de " + ref.label + ".", {target: location(ref)});
        return snapshot(ref.storage);
      }
      if (ref.type.kind === "array") unsupported(at, "Use a estrutura como argumento ou informe seus índices.");
      const value = ref.offset === null ? ref.storage.value : ref.storage.value[ref.offset];
      if (value === UNSET) {
        throw Object.assign(syntax.problem("runtime", at, ref.label + " foi lido antes de receber um valor definido."), {target: location(ref)});
      }
      if (ref.textIndex !== undefined) return value[ref.textIndex];
      if (location(ref)) emit("read", at, "Leitura de " + ref.label + " → " + format(value) + ".", {target: location(ref)});
      return value;
    }

    function write(ref, value, at, internal = false) {
      if (ref.constant || ref.symbol.readonly) fail("syntax", at, ref.label + " é somente leitura.");
      if (!internal && activeCounters.has(ref.storage.id)) fail("syntax", at, "O contador do for em Pascal é controlado pelo próprio laço.");
      if (ref.type.kind === "record") {
        const data = expectRecord(ref.type, value, at);
        const changes = [];
        restore(ref.storage, data, changes);
        refreshAnchor(ref, changes);
        emit("write", at, ref.label + " recebe uma cópia do registro.", {changes, target: location(ref)});
        return;
      }
      if (ref.type.kind === "array") unsupported(at, "Atribua elementos individuais do vetor ou da matriz.");
      value = value === UNSET ? value : cast(ref.type, value, at);
      const previous = ref.offset === null ? ref.storage.value : ref.storage.value[ref.offset];
      const stored = ref.textIndex === undefined ? value : previous.slice(0, ref.textIndex) + value + previous.slice(ref.textIndex + 1);
      if (ref.offset === null) ref.storage.value = stored;
      else ref.storage.value[ref.offset] = stored;
      const changes = [{op: "set", id: ref.storage.id, offset: ref.offset, value: scalarValue(stored)}];
      refreshAnchor(ref, changes);
      emit("write", at, ref.label + " ← " + (value === UNSET ? "indefinido" : format(value)) + ".", {changes, target: location(ref), previous: scalarValue(previous)});

    }

    function evaluate(node) {
      evaluationDepth++;
      if (evaluationDepth > 220) fail("limit", node.at, "Limite de avaliação da expressão atingido.");
      try {
        switch (node.kind) {
          case "literal":
            return typeof node.value === "number" ? numberLiteral(node) : node.value;
          case "ref":
            if (!node.path?.length && !node.indices.length && !find(node.name) && (routines.get(node.name)?.params.length === 0 || node.name === "random")) {
              return call({...node, args: []});
            }
            return read(slot(node), node.at);
          case "call":
            return call(node);
          case "unary": {
            if (node.op === "-" && node.value.kind === "literal" && typeof node.value.value === "number") return numberLiteral(node.value, -1);
            const value = evaluate(node.value);
            if (node.op === "not") return !condition(value, node.at);
            if (typeof value === "bigint") return node.op === "-" ? wideInteger("int64", -value, node.at) : value;
            if (isReal(value)) return real(node.op === "-" ? -value.real : value.real, node.at);
            return integer(node.op === "-" ? -integer(value, node.at) : value, node.at);
          }
          case "binary": {
            const left = evaluate(node.left);
            if (node.op === "and" || node.op === "or") {
              const first = condition(left, node.left.at);
              const conjunction = node.op === "and";
              const result = first === conjunction ? condition(evaluate(node.right), node.right.at) : first;
              return result;
            }
            return arithmetic(node.op, left, evaluate(node.right), node.at);
          }
        }
      } finally {
        evaluationDepth--;
      }
    }

    function declaration(entry, global = false) {
      if (entry.kind === "type") {
        declare({...entry, type: resolve(entry.type, entry.at)});
        return;
      }
      if (entry.kind === "constant") {
        declare({...entry, value: constValue(entry.value)});
        return;
      }
      const type = resolve(entry.type, entry.at);
      if (type.kind === "record" || type.item?.kind === "record") {
        if (entry.init) unsupported(entry.at, "Inicialize a estrutura no corpo do programa.");
        bind(entry, type, allocate(type, entry.at, null, global), null, true, entry.readonly);
        return;
      }
      const zero = initialValue(type, entry.at, true);
      const count = type.bounds?.reduce((total, range) => total * (range.hi - range.lo + 1), 1) ?? 1;
      if (count > 1024) fail("limit", entry.at, "O limite é de 1.024 células por estrutura.");
      let values = Array(count).fill(global || entry.init ? zero : UNSET);
      if (entry.init) {
        if (type.kind === "array") {
          unsupported(entry.at, "Inicialize os elementos da matriz no corpo do programa.");
        } else {
            values = [cast(type, evaluate(entry.init), entry.at)];
        }
      }
      bind(entry, type, allocate(type, entry.at, values), null, true, entry.readonly);
    }

    function scopedStatement(body, at) {
      const bindings = [];
      const context = {symbols: new Map(), bindings};
      scopes.push(context);
      let result;
      try {
        result = body();
      } finally {
        scopes.pop();
      }
      if (bindings.length) emit("scope", at, "Fim do escopo local.", {changes: bindings.map(id => ({op: "remove", id}))});
      return result;
    }

    function takeNumber(decimal = false, wide = false) {
      const rest = input.slice(cursor);
      const spaces = /^\s*/.exec(rest)[0];
      cursor += spaces.length;
      if (cursor >= input.length) return {status: "eof"};
      const match = (decimal ? /^[+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[Ee][+-]?\d+)?/ : /^[+-]?\d+/).exec(input.slice(cursor));
      if (!match) return {status: "invalid"};
      cursor += match[0].length;
      return {status: "value", value: wide ? BigInt(match[0]) : Number(match[0])};
    }

    function append(text, at) {
      outputLength += text.length;
      if (outputLength > 16000) fail("limit", at, "A saída atingiu o limite de tamanho.");
      emit("output", at, text ? "Escreveu na saída." : "Escrita de texto vazio.", {output: text, background: crt ? background : 0});
    }

    function readPas(node) {
      for (const arg of node.args) {
        if (arg.kind !== "ref") fail("syntax", arg.at, "read e readln precisam de destinos atribuíveis.");
        const ref = slot(arg);
        let value;
        if (ref.type.name === "string") {
          const next = input.indexOf("\n", cursor);
          const end = next === -1 ? input.length : next;
          const limit = Math.min(end, cursor + ref.type.capacity);
          value = input.slice(cursor, limit);
          cursor = limit;
        } else if (ref.type.name === "char") {
          value = cursor < input.length ? input[cursor++] : "\0";
        } else {
          const item = takeNumber(ref.type.name === "real", Object.hasOwn(wideTypes, ref.type.name));
          if (item.status !== "value") runtime(arg.at, item.status === "eof" ? "A entrada acabou enquanto o programa esperava um número." : "A entrada contém texto onde o programa esperava um número.");
          value = item.value;
        }
        emit("input", node.at, "Leu " + value + " da entrada.");
        write(ref, value, node.at);
      }
      if (node.name === "readln") {
        const next = input.indexOf("\n", cursor);
        cursor = next === -1 ? input.length : next + 1;
      }
    }

    function printPas(arg) {
      const formatting = arg.kind === "format";
      const value = evaluate(formatting ? arg.value : arg);
      const width = formatting ? integer(evaluate(arg.width), arg.at) : 0;
      const decimals = formatting && arg.decimals ? integer(evaluate(arg.decimals), arg.at) : null;
      if (width < 0 || width > 120 || (decimals !== null && (decimals < 0 || decimals > 20))) {
        fail("limit", arg.at, "A formatação excede os limites de largura ou casas decimais.");
      }
      if (decimals !== null && !isReal(value)) runtime(arg.at, "Casas decimais requerem um valor real.");
      let text = format(value);
      if (isReal(value) && decimals !== null) text = value.real.toFixed(decimals);
      if (isReal(value) && decimals === null) {
        const digits = formatting ? Math.max(1, Math.min(20, width - 8)) : 16;
        const [mantissa, exponent] = Math.abs(value.real).toExponential(digits).split("e");
        const power = Number(exponent);
        text = (value.real < 0 ? "-" : " ") + mantissa + "E" +
          (power < 0 ? "-" : "+") + String(Math.abs(power)).padStart(3, "0");
      }
      return text.padStart(width);
    }

    function random(node) {
      if (node.name === "randomize") {
        if (node.args.length) fail("syntax", node.at, "Randomize não recebe argumentos.");
        randomState = (randomSeed ?? (Date.now() ^ Math.floor(Math.random() * 4294967296))) >>> 0;
        return;
      }
      if (node.args.length > 1) fail("syntax", node.at, "Random recebe até um argumento.");
      const bound = node.args.length ? integer(evaluate(node.args[0]), node.at) : null;
      if (bound !== null && bound < 0) runtime(node.at, "O limite de Random precisa ser não negativo.");
      randomState = (Math.imul(1664525, randomState) + 1013904223) >>> 0;
      const fraction = randomState / 4294967296;
      return bound === null ? real(fraction, node.at) : Math.floor(fraction * bound);
    }

    function call(node) {
      if ((node.name === "random" || node.name === "randomize") && !routines.has(node.name)) return random(node);
      if (crt && node.name === "clrscr" && !routines.has(node.name)) {
        if (node.args.length) fail("syntax", node.at, "ClrScr não recebe argumentos.");
        emit("output", node.at, "Limpou a saída.", {outputReset: true});
        return;
      }
      if (crt && node.name === "textbackground" && !routines.has(node.name)) {
        if (node.args.length !== 1) fail("syntax", node.at, "TextBackground recebe uma cor.");
        const color = integer(evaluate(node.args[0]), node.at);
        if (color < 0 || color > 15) runtime(node.at, "A cor de TextBackground precisa estar entre 0 e 15.");
        background = color;
        return;
      }
      if ((node.name === "write" || node.name === "writeln")) {
        append(node.args.map(printPas).join("") + (node.name === "writeln" ? "\n" : ""), node.at);
        return;
      }
      if ((node.name === "read" || node.name === "readln")) return readPas(node);
      if (node.name === "length" && !routines.has(node.name)) {
        if (node.args.length !== 1) fail("syntax", node.at, "Length recebe um argumento.");
        const value = evaluate(node.args[0]);
        if (typeof value !== "string") unsupported(node.at, "Use Length com um texto. Para vetores e matrizes, use os limites declarados.");
        return value.length;
      }
      if (node.name === "abs" && !routines.has(node.name)) {
        if (node.args.length !== 1) fail("syntax", node.at, "Abs recebe um argumento.");
        const value = evaluate(node.args[0]);
        if (typeof value === "bigint") return value < 0 ? wideInteger("int64", -value, node.at) : value;
        return isReal(value) ? real(Math.abs(value.real), node.at) : integer(Math.abs(integer(value, node.at)), node.at);
      }
      if (["sqrt", "round", "trunc"].includes(node.name) && !routines.has(node.name)) {
        if (node.args.length !== 1) fail("syntax", node.at, node.label + " recebe um argumento.");
        const argument = evaluate(node.args[0]);
        if (node.name !== "sqrt" && typeof argument === "bigint") {
          return wideInteger("int64", argument, node.at);
        }
        const value = real(argument, node.at).real;
        if (node.name === "sqrt") {
          if (value < 0) runtime(node.at, "Raiz quadrada de um número negativo.");
          return real(Math.sqrt(value), node.at);
        }
        if (node.name === "trunc") return wideInteger("int64", BigInt(Math.trunc(value)), node.at);
        const lower = Math.floor(value);
        const fraction = value - lower;
        const rounded = fraction > 0.5 || (fraction === 0.5 && lower % 2 !== 0) ? lower + 1 : lower;
        return wideInteger("int64", BigInt(rounded), node.at);
      }
      const routine = routines.get(node.name);
      if (!routine) fail("syntax", node.at, "Rotina desconhecida: " + node.label + ".");
      if (node.args.length !== routine.params.length) fail("syntax", node.at, "Número de argumentos incompatível com " + routine.label + ".");
      return invoke(routine, node.args, node.at);
    }

    function compatible(expected, actual) {
      if (!actual || expected.kind !== actual.kind) return false;
      if (expected.kind === "record") return expected === actual;
      if (expected.kind === "scalar") return expected.name === actual.name && expected.capacity === actual.capacity;
      return compatible(expected.item, actual.item) && expected.bounds.length === actual.bounds.length
        && expected.bounds.every(({lo, hi}, i) => lo === actual.bounds[i].lo && hi === actual.bounds[i].hi);
    }

    function squareRegion(routine, args, id) {
      if (routine.returnType.name !== "boolean" || args.length !== 4) return null;
      const [matrix, rowArg, columnArg, sizeArg] = args;
      const ref = matrix.ref;
      if (!matrix.param.reference || ref?.type.bounds?.length !== 2) return null;
      if (!/^(linha|lin|topo|row)$/.test(rowArg.param.name) ||
          !/^(coluna|col|esquerda|column)$/.test(columnArg.param.name) ||
          !/^(lado|tam|tamanho|size)$/.test(sizeArg.param.name)) return null;
      const [row, column, size] = [rowArg, columnArg, sizeArg].map(arg => arg.values?.[0]);
      if (![row, column, size].every(Number.isInteger) || size < 1) return null;
      const [rows, columns] = ref.type.bounds;
      if (row < rows.lo || row + size - 1 > rows.hi ||
          column < columns.lo || column + size - 1 > columns.hi) return null;
      return {id, storage: ref.storage.id, row, column, size, status: "checking"};
    }

    function invoke(routine, args, at) {
      if (++calls > 45) fail("limit", at, "Limite de chamadas aninhadas atingido.");
      const resolved = routine.signature;
      const arguments_ = args.map((arg, index) => {
        const param = resolved[index];
        if (param.reference || param.type.kind === "array") {
          if (arg.kind !== "ref") fail("syntax", arg.at, "Passe uma variável ou elemento a " + param.label + ".");
          const ref = slot(arg);
          if (ref.textIndex !== undefined) unsupported(arg.at, "Passe uma variável Char para um parâmetro var.");
          if (ref.constant || !compatible(param.type, ref.type) || (param.reference && ref.symbol.readonly && !param.readonly)) fail("syntax", arg.at, "Argumento incompatível com " + param.label + ".");
          return {param, ref, at: arg.at};
        }
        const value = evaluate(arg);
        const values = param.type.kind === "record" ? expectRecord(param.type, value, arg.at) : [cast(param.type, value, arg.at)];
        return {param, values, at: arg.at};
      });
      const parent = frame;
      frame = ++serial;
      const region = squareRegion(routine, arguments_, frame);
      emit("call", at, "Entrou em " + routine.label + ".", {callFrame: {id: frame, parent, name: routine.label}, region});
      const local = {symbols: new Map(), bindings: [], base: true};
      scopes.push(local);
      let bodyResult;
      try {
        bodyResult = (() => {
          const returnType = routine.returnType;
          let result = null;
          if (returnType.name !== "void") {
            const entry = {name: "result", label: routine.label, at: routine.at};
            result = bind(entry, returnType, allocate(returnType, at, null));
            local.symbols.set(routine.name, result);
          }
          for (const {param, ref, values, at: argAt} of arguments_) {
            const entry = {...param, parameter: param.reference
              ? {mode: "referência", origin: ref.label}
              : {mode: "valor"}};
            if (ref && param.reference) bind(entry, ref.type, ref.storage, ref.offset, false, param.readonly, ref);
            else {
              const data = ref ? snapshot(ref.storage) : values;
              bind(entry, param.type, allocate(param.type, argAt, data), null, true, param.readonly);
            }
          }
          for (const entry of routine.declarations) declaration(entry);
          const signal = statement(routine.body);
          if (signal?.kind === "break" || signal?.kind === "continue") fail("syntax", signal.at, signal.kind + " precisa estar dentro de um laço.");
          if (returnType.name === "void") {
            if (signal?.hasValue) fail("syntax", signal.at, "Esta rotina não devolve um valor.");
            return;
          }
          if (signal?.hasValue) {
            return returnType.kind === "record" ? expectRecord(returnType, signal.value, signal.at) : cast(returnType, signal.value, signal.at);
          }
          if (result) return read({symbol: result, storage: result.storage, type: result.type, offset: null, label: result.label}, at);
          runtime(at, "A função " + routine.label + " terminou sem devolver um valor.");
        })();
      } finally {
        scopes.pop();
      }
      const leaving = frame;
      frame = parent;
      calls--;
      emit("return", at, "Retornou de " + routine.label + (bodyResult === undefined ? "." : " → " + format(bodyResult) + "."), {
        returnFrame: {id: leaving, name: routine.label, value: bodyResult?.recordType ? "registro" : scalarValue(bodyResult)},
        region: region && {...region, status: bodyResult ? "valid" : "invalid"},
        changes: local.bindings.map(id => ({op: "remove", id}))
      });
      return bodyResult;
    }

    function branch(expr, at) {
      const value = expr ? condition(evaluate(expr), expr.at) : true;
      emit("branch", at, "Condição " + (value ? "verdadeira." : "falsa."));
      return value;
    }

    function statement(node) {
      const parent = activity;
      const loop = ["while", "repeat", "pasFor"].includes(node.kind);
      activity = {id: ++activitySequence, at: node.at, loop};
      try {
        return performStatement(node);
      } finally {
        activity = parent;
      }
    }

    function performStatement(node) {
      switch (node.kind) {
        case "block":
          for (const child of node.body) {
            const signal = statement(child);
            if (signal) return signal;
          }
          return;
        case "assign": {
          const ref = slot(node.target);
          if (ref.type?.kind === "array" && node.value.kind === "ref") {
            const original = slot(node.value);
            if (ref.symbol.readonly || !original.type || !compatible(ref.type, original.type)) runtime(node.at, "Os tipos dos arrays são incompatíveis para cópia.");
            const changes = [];
            restore(ref.storage, snapshot(original.storage), changes);
            refreshAnchor(ref, changes);
            emit("write", node.at, ref.label + " recebe uma cópia de " + original.label + ".", {changes, target: location(ref)});
            return;
          }
          const value = evaluate(node.value);
          write(ref, value, node.at);
          return;
        }
        case "evaluate":
          if (node.expr.kind === "call") call(node.expr);
          else {
            evaluate(node.expr);
            emit("statement", node.at, "Expressão avaliada.");
          }
          return;
        case "if":
          if (branch(node.test, node.at)) return statement(node.yes);
          if (node.no) return statement(node.no);
          return;
        case "with":
          return scopedStatement(() => {
            for (const record of node.records) {
              if (record.kind !== "ref") unsupported(record.at, "Use uma variável de registro com with.");
              const ref = slot(record);
              if (ref.type?.kind !== "record") runtime(record.at, "With requer um registro.");
              for (const [name, field] of ref.type.fields) {
                scopes.at(-1).symbols.set(name, {kind: "fieldAlias", ref: fieldSlot(ref, field)});
              }
            }
            return statement(node.body);
          }, node.at);
        case "case": {
          const value = evaluate(node.selector);
          for (const branch of node.branches) {
            for (const {lo, hi} of branch.labels) {
              const lower = constValue(lo);
              if (hi ? value >= lower && value <= constValue(hi) : value === lower || typeof value === "bigint" && Number.isSafeInteger(lower) && value === BigInt(lower)) {
                emit("branch", node.at, "Caso selecionado: " + format(value) + ".");
                return statement(branch.body);
              }
            }
          }
          emit("branch", node.at, "Nenhum caso correspondeu a " + format(value) + ".");
          for (const fallback of node.fallback) {
            const signal = statement(fallback);
            if (signal) return signal;
          }
          return;
        }
        case "while":
          while (branch(node.test, node.at)) {
            const signal = statement(node.body);
            if (signal?.kind === "return") return signal;
            if (signal?.kind === "break") break;
          }
          return;
        case "repeat":
          do {
            emit("branch", node.at, "Início da iteração de repeat.");
            const signal = statement(node.body);
            if (signal?.kind === "return") return signal;
            if (signal?.kind === "break") break;
          } while (!branch(node.test, node.test.at));
          return;
        case "pasFor": {
          const ref = slot(node.target);
          if (ref.type.name !== "integer") unsupported(node.at, "Use um contador inteiro no for.");
          const to = integer(evaluate(node.to), node.to.at);
          const from = integer(evaluate(node.from), node.from.at);
          const step = node.descending ? -1 : 1;
          if (activeCounters.has(ref.storage.id)) fail("syntax", node.at, "O contador já pertence a um laço ativo.");
          activeCounters.add(ref.storage.id);
          for (let value = from; step * value <= step * to; value += step) {
            write(ref, value, node.at, true);
            emit("branch", node.at, "Iteração com " + ref.label + " = " + value + ".");
            const signal = statement(node.body);
            if (signal?.kind === "return") {
              activeCounters.delete(ref.storage.id);
              return signal;
            }
            if (signal?.kind === "break") {
              activeCounters.delete(ref.storage.id);
              return;
            }
          }
          activeCounters.delete(ref.storage.id);
          emit("branch", node.at, "O for atingiu o fim da faixa.");
          write(ref, UNSET, node.at, true);
          return;
        }
        case "return":
          return {kind: "return", hasValue: Boolean(node.value), value: node.value ? evaluate(node.value) : undefined, at: node.at};
        case "break":
        case "continue":
          emit("branch", node.at, node.kind === "break" ? "Saiu do laço." : "Avançou para a próxima iteração.");
          return node;
      }
    }

    try {
      if (source.length > 40000 || input.length > 16000) fail("limit", lastAt, "O código ou a entrada excedeu o limite de tamanho.");
      const program = syntax.parse(source);
      for (const unit of program.units ?? []) {
        if (unit.name !== "crt") unsupported(unit.at, "Unidade fora do recorte: " + unit.label + ".");
        crt = true;
      }
      emit("start", {line: 1, col: 1}, "Início da simulação.");
      for (const routine of program.routines) {
        if (routines.has(routine.name)) fail("syntax", routine.at, "Rotina duplicada: " + routine.label + ".");
        routines.set(routine.name, routine);
      }
      frame = ++serial;
      emit("call", program.body.at, "Entrou no programa principal.", {
        internal: true, callFrame: {id: frame, parent: 0, name: "Programa principal", entryPoint: true}
      });
      for (const entry of program.declarations) declaration(entry, true);
      for (const routine of program.routines) {
        routine.signature = routine.params.map(param => ({...param, type: resolve(param.type, param.at)}));
        routine.returnType = resolve(routine.returns, routine.at);
        if (routine.returnType.kind === "array") unsupported(routine.at, "A rotina pode devolver um valor escalar ou um registro.");
      }
      const signal = statement(program.body);
      if (signal && (signal.kind !== "return" || signal.hasValue)) fail("syntax", signal.at, "Controle de fluxo inválido no programa principal.");
      emit("return", lastAt, "Saiu do programa principal.", {
        internal: true, returnFrame: {id: frame, name: "Programa principal"}
      });
      emit("finish", lastAt, "Execução concluída.");
      return {status: "complete", events};
    } catch (error) {
      const category = error.category ?? "internal";
      const at = error.at ?? lastAt;
      const message = error.category ? error.message : "O simulador encontrou uma falha interna.";
      emit("diagnostic", at, message, {category, target: error.target, started: events.length > 0});
      return {status: category, events};
    }
  }

  function runWorker() {
    self.onmessage = ({data}) => {
      let batch = [];
      const flush = () => {
        if (batch.length) self.postMessage({events: batch.splice(0)});
      };
      const result = run(data, event => {
        batch.push(event);
        if (batch.length >= 96) flush();
      });
      flush();
      self.postMessage({status: result.status});
    };
  }

  return {run, runWorker};
}
