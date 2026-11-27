"use strict";

function createAlgRuntime(syntax) {
  const EVENT_LIMIT = 24000;
  const UNSET = null;

  function run({source, language, input = ""}, onEvent) {
    const pascal = language === "pascal";
    const events = [];
    const globals = new Map();
    const scopes = [{symbols: globals, bindings: []}];
    const routines = new Map();
    const activeCounters = new Set();
    let frame = 0;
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
    const format = value => typeof value === "boolean" ? (value ? "TRUE" : "FALSE") : String(value);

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
      if (typeof value === "boolean" && !pascal) return Number(value);
      if (!Number.isInteger(value)) runtime(at, "A operação requer um inteiro.");
      if (value < -2147483648 || value > 2147483647) runtime(at, "O valor está fora da faixa dos inteiros de 32 bits.");
      return value === 0 ? 0 : value;
    }

    function cast(type, value, at) {
      if (type === "integer") return integer(value, at);
      if (type === "boolean" && typeof value === "boolean") return value;
      runtime(at, "O valor é incompatível com o tipo " + type + ".");
    }

    function condition(value, at) {
      if (!pascal) return integer(value, at) !== 0;
      if (typeof value === "boolean") return value;
      runtime(at, "A condição em Pascal precisa de um Boolean.");
    }

    function arithmetic(op, a, b, at) {
      if (["=", "==", "<>", "!=", "<", "<=", ">", ">="].includes(op)) {
        if (typeof a !== typeof b || !["number", "boolean"].includes(typeof a)) runtime(at, "Os operandos da comparação são incompatíveis.");
        const compare = {"=": () => a === b, "==": () => a === b, "<>": () => a !== b, "!=": () => a !== b, "<": () => a < b, "<=": () => a <= b, ">": () => a > b, ">=": () => a >= b};
        const value = compare[op]();
        emit("compare", at, format(a) + " " + op + " " + format(b) + " → " + (value ? "verdadeiro" : "falso") + ".");
        return pascal ? value : Number(value);
      }
      a = integer(a, at);
      b = integer(b, at);
      let result;
      if (op === "+" || op === "-" || op === "*") {
        result = integer(op === "+" ? a + b : op === "-" ? a - b : a * b, at);
      } else {
        if (!b) runtime(at, "Divisão por zero.");
        if (a === -2147483648 && b === -1) runtime(at, "O quociente está fora da faixa dos inteiros de 32 bits.");
        result = integer(op === "%" || op === "mod" ? a % b : Math.trunc(a / b), at);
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
        return typeof node.value === "number" ? integer(node.value, node.at) : node.value;
      }
      if (node.kind === "ref" && !node.indices.length) {
        const symbol = find(node.name);
        if (symbol?.kind === "constant") return symbol.value;
      }
      if (node.kind === "unary" && (node.op === "+" || node.op === "-")) {
        const sign = node.op === "-" ? -1 : 1;
        const value = node.value.kind === "literal" ? node.value.value : constValue(node.value);
        return integer(sign * value, node.at);
      }
      if (node.kind === "binary" && ["+", "-", "*", "div", "mod", "/", "%"].includes(node.op)) {
        return arithmetic(node.op, constValue(node.left), constValue(node.right), node.at);
      }
      unsupported(node.at, "Use uma constante ou expressão aritmética constante nesta declaração.");
    }

    function resolve(type, at, parameter = false) {
      if (type.kind === "scalar") return type;
      if (type.kind === "named") {
        const symbol = find(type.name);
        if (symbol?.kind !== "type") fail("syntax", type.at, "Tipo desconhecido: " + type.label + ".");
        return symbol.type;
      }
      const item = resolve(type.item, at, parameter);
      const bounds = type.bounds.map(bound => {
        if (pascal) return {lo: integer(constValue(bound.from), at), hi: integer(constValue(bound.to), at)};
        if (!bound.size && parameter) return {lo: 0, hi: null};
        return {lo: 0, hi: integer(constValue(bound.size), at) - 1};
      });
      const dimensions = [...bounds, ...(item.bounds ?? [])];
      if (dimensions.length > 2) unsupported(at, "O simulador aceita vetores e matrizes de até duas dimensões.");
      if (dimensions.some(({lo, hi}) => hi !== null && hi < lo)) runtime(at, "Cada dimensão da estrutura deve conter pelo menos um elemento.");
      return {kind: "array", item: item.kind === "array" ? item.item : item, bounds: dimensions};
    }

    function allocate(type, at, values) {
      const count = type.kind === "scalar" ? 1 : type.bounds.reduce((total, {lo, hi}) => total * (hi - lo + 1), 1);
      allocated += count;
      if (count > 1024 || allocated > 100000) fail("limit", at, "Limite de células do simulador atingido.");
      return {id: ++serial, type, value: type.kind === "scalar" ? values[0] : Array.from({length: count}, (_, index) => values[index] ?? UNSET)};
    }

    function describe(symbol) {
      const {storage, offset, id, name, label, type, frame: origin} = symbol;
      return {id, name, label, frame: origin, type, storage: storage.id, offset};
    }

    function bind(entry, type, storage, offset = null, owns = true, readonly = false) {
      const symbol = {...entry, kind: "variable", id: ++serial, frame, type, storage, offset, readonly};
      declare(symbol);
      scopes.at(-1).bindings.push(symbol.id);
      const changes = [];
      if (owns) changes.push({op: "storage", id: storage.id, value: Array.isArray(storage.value) ? storage.value.slice() : storage.value});
      changes.push({op: "bind", binding: describe(symbol)});
      emit("declare", entry.at, entry.label + (owns ? " declarado." : " associado ao argumento."), {changes});
      return symbol;
    }

    function slot(node) {
      const symbol = find(node.name);
      if (!symbol) fail("syntax", node.at, "Identificador não declarado: " + node.label + ".");
      if (symbol.kind !== "variable") {
        if (symbol.kind === "constant" && !node.indices.length) return {constant: true, value: symbol.value, label: symbol.label};
        fail("syntax", node.at, "Esperava uma variável: " + node.label + ".");
      }
      const {storage, type} = symbol;
      const params = {symbol, storage, offset: symbol.offset, type, label: symbol.label, at: node.at};
      if (!node.indices.length) return params;
      if (type.kind !== "array" || node.indices.length !== type.bounds.length) {
        unsupported(node.at, "Informe um índice por dimensão em " + symbol.label + ".");
      }
      const indices = [];
      const indexSources = [];
      let offset = 0;
      for (let index = 0; index < node.indices.length; index++) {
        const expr = node.indices[index];
        const value = integer(evaluate(expr), expr.at);
        indices.push(value);
        const source = expr.kind === "ref" && !expr.indices.length ? find(expr.name) : null;
        indexSources.push(source?.kind === "variable" && source.offset === null ? source.storage.id : null);
        const {lo, hi} = type.bounds[index];
        if (value < lo || value > hi) {
          const target = {binding: symbol.id, storage: storage.id, indices, indexSources, invalid: true};
          throw Object.assign(syntax.problem("bounds", node.at, symbol.label + "[" + indices.join(", ") + "] acessa o índice " + value + " fora de " + lo + "…" + hi + "."), {target});
        }
        offset = offset * (hi - lo + 1) + (value - lo);
      }
      return {...params, offset, type: type.item, indices, indexSources, label: symbol.label + "[" + indices.join(", ") + "]"};
    }

    function location(ref) {
      if (ref.offset === null) return null;
      return {binding: ref.symbol.id, storage: ref.storage.id, offset: ref.offset, indices: ref.indices, indexSources: ref.indexSources};
    }

    function read(ref, at) {
      if (ref.constant) return ref.value;
      if (ref.type.kind === "array") unsupported(at, "Use a estrutura como argumento ou informe seus índices.");
      const value = ref.offset === null ? ref.storage.value : ref.storage.value[ref.offset];
      if (value === UNSET) {
        throw Object.assign(syntax.problem("runtime", at, ref.label + " foi lido antes de receber um valor definido."), {target: location(ref)});
      }
      if (ref.offset !== null) emit("read", at, "Leitura de " + ref.label + " → " + format(value) + ".", {target: location(ref)});
      return value;
    }

    function write(ref, value, at, internal = false) {
      if (ref.constant || ref.symbol.readonly) fail("syntax", at, ref.label + " é somente leitura.");
      if (!internal && activeCounters.has(ref.storage.id)) fail("syntax", at, "O contador do for em Pascal é controlado pelo próprio laço.");
      if (ref.type.kind === "array") unsupported(at, "Atribua elementos individuais do vetor ou da matriz.");
      value = value === UNSET ? value : cast(ref.type.name, value, at);
      const previous = ref.offset === null ? ref.storage.value : ref.storage.value[ref.offset];
      const change = {op: "set", id: ref.storage.id, offset: ref.offset, value};
      emit("write", at, ref.label + " ← " + (value === UNSET ? "indefinido" : format(value)) + ".", {changes: [change], target: location(ref), previous});
      if (ref.offset === null) ref.storage.value = value;
      else ref.storage.value[ref.offset] = value;
    }

    function evaluate(node) {
      evaluationDepth++;
      if (evaluationDepth > 220) fail("limit", node.at, "Limite de avaliação da expressão atingido.");
      try {
        switch (node.kind) {
          case "literal":
            return typeof node.value === "number" ? integer(node.value, node.at) : node.value;
          case "ref":
            if (pascal && !node.indices.length && !find(node.name) && routines.get(node.name)?.params.length === 0) {
              return call({...node, args: []});
            }
            return read(slot(node), node.at);
          case "call":
            return call(node);
          case "unary": {
            if (node.op === "&") unsupported(node.at, "Use & somente para indicar o destino de scanf.");
            if (node.op === "-" && typeof node.value.value === "number" && node.value.kind === "literal") return integer(-node.value.value, node.at);
            const value = evaluate(node.value);
            if (node.op === "!" || node.op === "not") {
              const result = !condition(value, node.at);
              return pascal ? result : Number(result);
            }
            return integer(node.op === "-" ? -integer(value, node.at) : value, node.at);
          }
          case "binary": {
            const left = evaluate(node.left);
            if (["&&", "||", "and", "or"].includes(node.op)) {
              const first = condition(left, node.left.at);
              const conjunction = node.op === "&&" || node.op === "and";
              const result = first === conjunction ? condition(evaluate(node.right), node.right.at) : first;
              return pascal ? result : Number(result);
            }
            return arithmetic(node.op, left, evaluate(node.right), node.at);
          }
        }
      } finally {
        evaluationDepth--;
      }
    }

    function initArray(initializer, type, at) {
      if (initializer.kind !== "initializers") unsupported(at, "Use listas entre chaves para inicializar vetores e matrizes em C.");
      const values = [];
      const width = type.bounds.at(-1).hi + 1;
      const rows = type.bounds[0].hi + 1;
      if (initializer.items.length > rows) runtime(at, "Há mais valores na inicialização do que na declaração.");
      if (type.bounds.length === 1) {
        for (const item of initializer.items) {
          if (item.kind === "initializers") unsupported(item.at, "Use uma lista de inteiros para inicializar o vetor.");
          values.push(integer(evaluate(item), item.at));
        }
      } else {
        for (const row of initializer.items) {
          if (row.kind !== "initializers") unsupported(row.at, "Inicialize cada linha da matriz com uma lista entre chaves.");
          if (row.items.length > width) runtime(row.at, "Há mais valores na linha do que na declaração.");
          for (let column = 0; column < width; column++) {
            const item = row.items[column];
            if (item?.kind === "initializers") unsupported(item.at, "Use inteiros para inicializar a matriz.");
            values.push(item ? integer(evaluate(item), item.at) : 0);
          }
        }
      }
      return values;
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
      const zero = type.item?.name === "boolean" || type.name === "boolean" ? false : 0;
      const count = type.bounds?.reduce((total, range) => total * (range.hi - range.lo + 1), 1) ?? 1;
      if (count > 1024) fail("limit", entry.at, "O limite é de 1.024 células por estrutura.");
      let values = Array(count).fill(global || entry.init ? zero : UNSET);
      if (entry.init) {
        if (type.kind === "array") {
          if (pascal) unsupported(entry.at, "Inicialize os elementos da matriz no corpo do programa.");
          const initialized = initArray(entry.init, type, entry.at);
          values.splice(0, initialized.length, ...initialized);
        } else {
          if (entry.init.kind === "initializers") unsupported(entry.at, "Use uma expressão escalar nesta inicialização.");
          values = [cast(type.name, evaluate(entry.init), entry.at)];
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

    function takeInteger() {
      const rest = input.slice(cursor);
      const spaces = /^\s*/.exec(rest)[0];
      cursor += spaces.length;
      if (cursor >= input.length) return {status: "eof"};
      const match = /^[+-]?\d+/.exec(input.slice(cursor));
      if (!match) return {status: "invalid"};
      cursor += match[0].length;
      return {status: "value", value: Number(match[0])};
    }

    function append(text, at) {
      outputLength += text.length;
      if (outputLength > 16000) fail("limit", at, "A saída atingiu o limite de tamanho.");
      emit("output", at, text ? "Escreveu na saída." : "Escrita de texto vazio.", {output: text});
      return new TextEncoder().encode(text).length;
    }

    function printC(node) {
      const [pattern, ...args] = node.args;
      if (pattern?.kind !== "literal" || typeof pattern.value !== "string") unsupported(node.at, "Use um texto literal como formato de printf.");
      let arg = 0;
      const values = args.map(evaluate);
      const text = pattern.value.replace(/%(?:%|0?\d*[di])|%/g, placeholder => {
        if (placeholder === "%%") return "%";
        if (placeholder === "%") unsupported(pattern.at, "O printf do simulador aceita %d, %i e %%.");
        if (arg >= values.length) runtime(node.at, "Faltam argumentos para o formato de printf.");
        const value = String(integer(values[arg++], node.at));
        const width = Number(placeholder.slice(1, -1));
        if (width > 120) fail("limit", pattern.at, "A largura do campo de saída excedeu 120.");
        if (!placeholder.startsWith("%0")) return value.padStart(width);
        return value.startsWith("-") ? "-" + value.slice(1).padStart(width - 1, "0") : value.padStart(width, "0");
      });
      return append(text, node.at);
    }

    function scanC(node) {
      const [pattern, ...args] = node.args;
      if (pattern?.kind !== "literal" || typeof pattern.value !== "string" || !/^(?:\s|%d)*$/.test(pattern.value)) {
        unsupported(node.at, "Use um formato de scanf com %d e espaços.");
      }
      const directives = pattern.value.match(/%d|\s+/g) ?? [];
      const count = directives.filter(part => part === "%d").length;
      if (count !== args.length) runtime(node.at, "O número de destinos do scanf difere do formato.");
      const refs = args.map(arg => {
        if (arg.kind !== "unary" || arg.op !== "&" || arg.value.kind !== "ref") unsupported(arg.at, "Passe &variável ou &matriz[i][j] a scanf.");
        return slot(arg.value);
      });
      let index = 0;
      for (const directive of directives) {
        if (directive !== "%d") {
          cursor += /^\s*/.exec(input.slice(cursor))[0].length;
          continue;
        }
        const item = takeInteger();
        if (item.status !== "value") {
          emit("input", node.at, item.status === "eof" ? "scanf chegou ao fim da entrada." : "scanf encontrou texto onde esperava um inteiro.");
          return item.status === "eof" && index === 0 ? -1 : index;
        }
        const ref = refs[index++];
        emit("input", node.at, "Leu " + item.value + " da entrada.");
        write(ref, item.value, node.at);
      }
      return index;
    }

    function readPas(node) {
      for (const arg of node.args) {
        if (arg.kind !== "ref") fail("syntax", arg.at, "read e readln precisam de destinos atribuíveis.");
        const ref = slot(arg);
        const item = takeInteger();
        if (item.status !== "value") runtime(arg.at, item.status === "eof" ? "A entrada acabou enquanto o programa esperava um inteiro." : "A entrada contém texto onde o programa esperava um inteiro.");
        emit("input", node.at, "Leu " + item.value + " da entrada.");
        write(ref, item.value, node.at);
      }
      if (node.name === "readln") {
        const next = input.indexOf("\n", cursor);
        cursor = next === -1 ? input.length : next + 1;
      }
    }

    function call(node) {
      if (pascal && (node.name === "write" || node.name === "writeln")) {
        append(node.args.map(arg => format(evaluate(arg))).join("") + (node.name === "writeln" ? "\n" : ""), node.at);
        return;
      }
      if (pascal && (node.name === "read" || node.name === "readln")) return readPas(node);
      if (!pascal && node.name === "printf") return printC(node);
      if (!pascal && node.name === "scanf") return scanC(node);
      const routine = routines.get(node.name);
      if (!routine) fail("syntax", node.at, "Rotina desconhecida: " + node.label + ".");
      if (node.args.length !== routine.params.length) fail("syntax", node.at, "Número de argumentos incompatível com " + routine.label + ".");
      return invoke(routine, node.args, node.at);
    }

    function compatible(expected, actual) {
      if (expected.kind !== actual.kind) return false;
      if (expected.kind === "scalar") return expected.name === actual.name;
      return expected.item.name === actual.item.name && expected.bounds.length === actual.bounds.length
        && expected.bounds.every(({lo, hi}, i) => lo === actual.bounds[i].lo && (hi === actual.bounds[i].hi || (!pascal && i === 0)));
    }

    function candidateRegion(routine, arguments_) {
      if (!routine.window) return null;
      const [array, top, left, side] = routine.window.map(name => arguments_.find(arg => arg.param.name === name));
      const ref = array?.ref;
      const row = top?.values?.[0];
      const column = left?.values?.[0];
      const size = side?.values?.[0];
      if (!array?.param.reference || ref?.type.bounds?.length !== 2 ||
          ![row, column, size].every(Number.isInteger) || size < 1) return null;
      const [rows, columns] = ref.type.bounds;
      if (row < rows.lo || column < columns.lo || row + size - 1 > rows.hi || column + size - 1 > columns.hi) return null;
      return {id: frame, storage: ref.storage.id, row, column, size, status: "checking"};
    }

    function invoke(routine, args, at, entryPoint = false) {
      if (++calls > 45) fail("limit", at, "Limite de chamadas aninhadas atingido.");
      const resolved = routine.signature;
      const arguments_ = args.map((arg, index) => {
        const param = resolved[index];
        if (param.reference || param.type.kind === "array") {
          if (arg.kind !== "ref") fail("syntax", arg.at, "Passe uma variável ou elemento a " + param.label + ".");
          const ref = slot(arg);
          if (ref.constant || !compatible(param.type, ref.type) || (param.reference && ref.symbol.readonly && !param.readonly)) fail("syntax", arg.at, "Argumento incompatível com " + param.label + ".");
          return {param, ref, at: arg.at};
        }
        return {param, values: [cast(param.type.name, evaluate(arg), arg.at)], at: arg.at};
      });
      const parent = frame;
      frame = ++serial;
      const region = candidateRegion(routine, arguments_);
      emit("call", at, "Entrou em " + routine.label + ".", {internal: entryPoint, region});
      const local = {symbols: new Map(), bindings: [], base: true};
      scopes.push(local);
      let bodyResult;
      try {
        bodyResult = (() => {
          const returnType = routine.returnType;
          let result = null;
          if (pascal && returnType.name !== "void") {
            const entry = {name: "result", label: "Result", at: routine.at};
            result = bind(entry, returnType, allocate(returnType, at, [UNSET]));
            local.symbols.set(routine.name, result);
          }
          for (const {param, ref, values, at: argAt} of arguments_) {
            if (ref && param.reference) bind(param, ref.type, ref.storage, ref.offset, false, param.readonly);
            else {
              const data = ref ? ref.storage.value : values;
              bind(param, param.type, allocate(param.type, argAt, data), null, true, param.readonly);
            }
          }
          for (const entry of routine.declarations) declaration(entry);
          const signal = statement(routine.body, true);
          if (signal?.kind === "break" || signal?.kind === "continue") fail("syntax", signal.at, signal.kind + " precisa estar dentro de um laço.");
          if (returnType.name === "void") {
            if (signal?.hasValue) fail("syntax", signal.at, "Esta rotina não devolve um valor.");
            return;
          }
          if (signal?.hasValue) return cast(returnType.name, signal.value, signal.at);
          if (result) return read({symbol: result, storage: result.storage, type: result.type, offset: null, label: result.label}, at);
          if (routine.name === "main" && !signal) return 0;
          runtime(at, "A função " + routine.label + " terminou sem devolver um valor.");
        })();
      } finally {
        scopes.pop();
      }
      if (!entryPoint) frame = parent;
      calls--;
      emit("return", at, "Retornou de " + routine.label + (bodyResult === undefined ? "." : " → " + format(bodyResult) + "."), {
        internal: entryPoint,
        region: region ? {...region, status: bodyResult === 1 ? "valid" : bodyResult === 0 ? "invalid" : "checked"} : null,
        changes: entryPoint ? [] : local.bindings.map(id => ({op: "remove", id}))
      });
      return bodyResult;
    }

    function branch(expr, at) {
      const value = expr ? condition(evaluate(expr), expr.at) : true;
      emit("branch", at, "Condição " + (value ? "verdadeira." : "falsa."));
      return value;
    }

    function statement(node, outermost = false) {
      const parent = activity;
      const loop = ["while", "repeat", "cFor", "pasFor"].includes(node.kind);
      activity = {id: ++activitySequence, at: node.at, loop};
      try {
        return performStatement(node, outermost);
      } finally {
        activity = parent;
      }
    }

    function performStatement(node, outermost) {
      switch (node.kind) {
        case "block": {
          const body = () => {
            for (const child of node.body) {
              const signal = statement(child);
              if (signal) return signal;
            }
          };
          return pascal || outermost ? body() : scopedStatement(body, node.at);
        }
        case "declarations":
          for (const entry of node.entries) declaration(entry);
          return;
        case "assign": {
          const ref = slot(node.target);
          const value = node.op === "=" ? evaluate(node.value) : arithmetic(node.op[0], read(ref, node.at), evaluate(node.value), node.at);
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
        case "cFor":
          return scopedStatement(() => {
            if (node.init) performStatement(node.init);
            while (branch(node.test, node.at)) {
              const signal = statement(node.body);
              if (signal?.kind === "return") return signal;
              if (signal?.kind === "break") break;
              if (node.step) performStatement(node.step);
            }
          }, node.at);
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
      const program = syntax.parse(source, language);
      emit("start", {line: 1, col: 1}, "Início da simulação.");
      const lines = pascal ? [] : source.split("\n");
      for (const routine of program.routines) {
        const annotation = /^\s*\/\/\s*@janela\s+(\w+)\s+(\w+)\s+(\w+)\s+(\w+)\s*$/.exec(lines[routine.at.line - 2] ?? "");
        if (annotation) routine.window = annotation.slice(1);
        if (routines.has(routine.name)) fail("syntax", routine.at, "Rotina duplicada: " + routine.label + ".");
        routines.set(routine.name, routine);
      }
      for (const entry of program.declarations) declaration(entry, true);
      for (const routine of program.routines) {
        routine.signature = routine.params.map(param => ({...param, type: resolve(param.type, param.at, true)}));
        routine.returnType = resolve(routine.returns, routine.at);
        if (routine.returnType.kind !== "scalar") unsupported(routine.at, "A rotina pode devolver um valor escalar.");
      }
      if (pascal) {
        const signal = statement(program.body);
        if (signal && (signal.kind !== "return" || signal.hasValue)) fail("syntax", signal.at, "Controle de fluxo inválido no programa principal.");
      } else invoke(program.main, [], program.main.at, true);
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
