"use strict";

function createAlgSyntax() {
  function problem(category, at, message) {
    return Object.assign(new Error(message), {category, at});
  }

  const pasFeatures = new Set(["set", "file", "goto", "packed", "forward", "external"]);
  const pasReserved = new Set(["program", "const", "type", "var", "function", "procedure", "begin", "end", "integer", "longint", "int64", "qword", "real", "record", "boolean", "string", "char", "true", "false", "array", "of", "if", "then", "else", "while", "do", "for", "to", "downto", "repeat", "until", "and", "or", "not", "div", "mod", "uses", "case", "with", ...pasFeatures]);

  function tokenize(source) {
    const tokens = [];
    let line = 1;
    let col = 1;
    let pos = 0;
    function take(length) {
      const value = source.slice(pos, pos + length);
      const lines = value.split("\n");
      if (lines.length > 1) {
        line += lines.length - 1;
        col = lines.at(-1).length + 1;
      } else col += length;
      pos += length;
      return value;
    }

    while (pos < source.length) {
      const at = {line, col};
      const rest = source.slice(pos);
      const space = /^\s+/.exec(rest);
      if (space) {
        take(space[0].length);
        continue;
      }
      if (rest.startsWith("//")) {
        take(rest.indexOf("\n") === -1 ? rest.length : rest.indexOf("\n"));
        continue;
      }

      const closing = rest.startsWith("{") ? "}" : rest.startsWith("(*") ? "*)" : "";
      if (closing) {
        const openingLength = closing === "}" ? 1 : 2;
        const end = rest.indexOf(closing, openingLength);
        if (end < 0) throw problem("syntax", at, "Comentário sem fechamento.");
        if (rest[openingLength] === "$") {
          const directive = rest.slice(openingLength + 1, end).trim().toLowerCase();
          if (!/^(mode\s+objfpc|r\+|q\+|b-)$/.test(directive)) {
            throw problem("unsupported", at, "Diretiva de Pascal fora do perfil de simulação: " + directive + ".");
          }
        }
        take(end + closing.length);
        continue;
      }

      const word = /^[A-Za-z_]\w*/.exec(rest);
      if (word) {
        const raw = take(word[0].length);
        tokens.push({kind: "word", value: raw.toLowerCase(), raw, at: {...at, endCol: col}});
        continue;
      }
      const number = /^\d+(?:\.\d+)?(?:[Ee][+-]?\d+)?/.exec(rest);
      if (number) {
        const raw = take(number[0].length);
        tokens.push({kind: "number", value: Number(raw), raw, real: /[.Ee]/.test(raw), at: {...at, endCol: col}});
        continue;
      }

      if (rest[0] === "'") {
        const quote = take(1);
        let value = "";
        let closed = false;
        while (pos < source.length && source[pos] !== "\n") {
          const char = take(1);
          if (char === quote) {
            if (source[pos] === quote) value += take(1);
            else {
              closed = true;
              break;
            }
          } else value += char;
        }
        if (!closed) throw problem("syntax", at, "Texto sem aspas de fechamento.");
        tokens.push({kind: "string", value, at: {...at, endCol: col}});
        continue;
      }

      const symbols = [":=", "<>", "<=", ">=", ".."];
      const symbol = symbols.find(item => rest.startsWith(item)) ?? rest[0];
      if (!"+-*/<>=.,;:()[]".includes(symbol[0])) {
        throw problem("syntax", at, "Caractere inesperado: " + symbol + ".");
      }
      take(symbol.length);
      tokens.push({kind: "symbol", value: symbol, at: {...at, endCol: col}});
    }
    tokens.push({kind: "eof", value: "<fim>", at: {line, col}});
    return tokens;
  }

  function parse(source) {
    const tokens = tokenize(source);
    let cursor = 0;
    let depth = 0;
    const binary = {"=": 1, "<>": 1, "<": 1, ">": 1, "<=": 1, ">=": 1, "+": 2, "-": 2, or: 2, "*": 3, "/": 3, div: 3, mod: 3, and: 3};

    const peek = () => tokens[cursor];
    const is = value => peek().kind !== "string" && peek().value === value;
    const pop = () => tokens[cursor++];
    const match = value => is(value) ? pop() : null;
    const fail = (category, at, message) => { throw problem(category, at, message); };
    function expected(description) {
      const token = peek();
      if (token.kind === "word" && pasFeatures.has(token.value)) {
        fail("unsupported", token.at, "Recurso fora do recorte: " + token.raw + ".");
      }
      fail("syntax", token.at, "Esperava " + description + " e encontrei " + (token.kind === "eof" ? "o fim do código" : JSON.stringify(token.raw ?? token.value)) + ".");
    }
    function need(value) {
      return match(value) ?? expected(JSON.stringify(value));
    }
    function name() {
      const token = peek();
      if (token.kind !== "word" || pasReserved.has(token.value)) expected("um identificador");
      pop();
      return {name: token.value, label: token.raw, at: token.at};
    }
    function list(read, separator) {
      const items = [read()];
      while (match(separator)) items.push(read());
      return items;
    }
    function nested(read) {
      depth++;
      if (depth > 150) fail("limit", peek().at, "Limite de aninhamento do código atingido.");
      try {
        return read();
      } finally {
        depth--;
      }
    }

    function primary() {
      const token = peek();
      if (match("(")) {
        const inner = expression();
        need(")");
        return inner;
      }
      if (token.kind === "number" || token.kind === "string" || is("true") || is("false")) {
        pop();
        const value = token.kind === "word" ? token.value === "true" : token.value;
        return {kind: "literal", value, raw: token.raw, real: token.real, at: token.at};
      }
      const item = name();
      if (match("(")) {
        const args = is(")") ? [] : list(() => {
          const value = expression();
          if ((item.name === "write" || item.name === "writeln") && match(":")) {
            const width = expression();
            const decimals = match(":") ? expression() : null;
            return {kind: "format", value, width, decimals, at: value.at};
          }
          return value;
        }, ",");
        need(")");
        return {kind: "call", ...item, args};
      }
      return {kind: "ref", ...item, indices: [], path: []};
    }

    function prefix() {
      const operators = ["+", "-", "not"];
      if (operators.some(is)) {
        const op = pop();
        return {kind: "unary", op: op.value, value: nested(prefix), at: op.at};
      }
      const node = primary();
      while (is("[") || (node.kind === "ref" && is(".") && tokens[cursor + 1]?.kind === "word")) {
        if (match(".")) {
          const field = name();
          node.path.push({field, at: field.at});
          continue;
        }
        need("[");
        if (node.kind !== "ref") fail("unsupported", node.at, "Indexe uma variável de vetor ou matriz.");
        const indices = list(() => expression(), ",");
        node.indices.push(...indices);
        const previous = node.path.at(-1);
        if (previous?.indices) previous.indices.push(...indices);
        else node.path.push({indices: [...indices], at: indices[0].at});
        need("]");
      }
      return node;
    }

    function expression(min = 1) {
      return nested(() => {
        let left = prefix();
        while (peek().kind !== "string" && Object.hasOwn(binary, peek().value) && binary[peek().value] >= min) {
          const op = pop();
          left = {kind: "binary", op: op.value, left, right: expression(binary[op.value] + 1), at: op.at};
        }
        return left;
      });
    }

    function scalar(name) {
      return {kind: "scalar", name};
    }

    function pasType() {
      if (match("record")) {
        const at = tokens[cursor - 1].at;
        const fields = [];
        while (!is("end")) {
          const names = list(name, ",");
          need(":");
          const type = nested(pasType);
          fields.push(...names.map(field => ({...field, type})));
          if (!match(";") && !is("end")) expected('";" ou "end"');
        }
        need("end");
        return {kind: "record", fields, at};
      }
      if (match("array")) {
        const at = tokens[cursor - 1].at;
        if (!match("[")) fail("unsupported", at, "Declare os limites do vetor ou da matriz entre colchetes.");
        const bounds = list(() => {
          const from = expression();
          need("..");
          return {from, to: expression()};
        }, ",");
        need("]");
        need("of");
        return {kind: "array", bounds, item: nested(pasType), at};
      }
      if (match("string")) {
        const capacity = match("[") ? expression() : null;
        if (capacity) need("]");
        return {...scalar("string"), capacity};
      }
      for (const type of ["integer", "longint", "int64", "qword", "real", "boolean", "char"]) {
        if (match(type)) return scalar(type === "longint" ? "integer" : type);
      }
      return {kind: "named", ...name()};
    }

    function pasDeclarations() {
      const declarations = [];
      while (is("const") || is("type") || is("var")) {
        const section = pop().value;
        do {
          if (section === "var") {
            const names = list(name, ",");
            need(":");
            const type = pasType();
            const init = match("=") ? expression() : null;
            for (const item of names) declarations.push({kind: "declare", ...item, type, init});
          } else {
            const item = name();
            need("=");
            declarations.push(section === "type"
              ? {kind: "type", ...item, type: pasType()}
              : {kind: "constant", ...item, value: expression()});
          }
          need(";");
        } while (peek().kind === "word" && !pasReserved.has(peek().value) && !is("uses"));
      }
      return declarations;
    }

    function pasRoutine() {
      const kind = pop();
      const item = name();
      const params = [];
      if (match("(")) {
        if (!is(")")) {
          const groups = list(() => {
            const reference = Boolean(match("var"));
            const readonly = !reference && Boolean(match("const"));
            const names = list(name, ",");
            need(":");
            const type = pasType();
            return names.map(param => ({...param, type, reference, readonly}));
          }, ";");
          params.push(...groups.flat());
        }
        need(")");
      }
      const returns = kind.value === "function" ? (need(":"), pasType()) : scalar("void");
      need(";");
      const declarations = pasDeclarations();
      const body = pasStatement();
      if (body.kind !== "block") fail("syntax", body.at, "O corpo da rotina deve começar com begin.");
      need(";");
      return {...item, params, returns, declarations, body};
    }

    function pasSequence(until) {
      const body = [];
      while (!is(until)) {
        if (match(";")) continue;
        body.push(pasStatement());
        if (!is(until)) need(";");
      }
      return body;
    }

    function pasStatement() {
      return nested(() => {
        const at = peek().at;
        if (match("begin")) {
          const body = pasSequence("end");
          need("end");
          return {kind: "block", body, at};
        }
        if (match("if")) {
          const test = expression();
          need("then");
          const yes = pasStatement();
          return {kind: "if", test, yes, no: match("else") ? pasStatement() : null, at};
        }
        if (match("with")) {
          const records = list(prefix, ",");
          need("do");
          return {kind: "with", records, body: pasStatement(), at};
        }
        if (match("case")) {
          const selector = expression();
          need("of");
          const branches = [];
          while (!is("end") && !is("else") && !is("otherwise")) {
            const labels = list(() => {
              const lo = expression();
              const hi = match("..") ? expression() : null;
              return {lo, hi};
            }, ",");
            need(":");
            branches.push({labels, body: pasStatement()});
            if (!is("end") && !is("else") && !is("otherwise")) need(";");
            else match(";");
          }
          const fallback = match("else") || match("otherwise") ? pasSequence("end") : [];
          need("end");
          return {kind: "case", selector, branches, fallback, at};
        }
        if (match("while")) {
          const test = expression();
          need("do");
          return {kind: "while", test, body: pasStatement(), at};
        }
        if (match("repeat")) {
          const body = pasSequence("until");
          need("until");
          return {kind: "repeat", test: expression(), body: {kind: "block", body, at}, at};
        }
        if (match("for")) {
          const target = {kind: "ref", ...name(), indices: []};
          need(":=");
          const from = expression();
          const descending = !match("to");
          if (descending) need("downto");
          const to = expression();
          need("do");
          return {kind: "pasFor", target, from, to, descending, body: pasStatement(), at};
        }
        if (match("exit")) {
          let value = null;
          if (match("(")) {
            if (!is(")")) value = expression();
            need(")");
          }
          return {kind: "return", value, at};
        }
        if (match("break") || match("continue")) return {kind: tokens[cursor - 1].value, at};
        const node = prefix();
        if (match(":=")) {
          if (node.kind !== "ref") fail("syntax", at, "O lado esquerdo de := precisa ser uma variável ou elemento.");
          return {kind: "assign", target: node, op: "=", value: expression(), at};
        }
        if (node.kind === "call") return {kind: "evaluate", expr: node, at};
        if (node.kind === "ref" && !node.path?.length && !node.indices.length) {
          return {kind: "evaluate", expr: {...node, kind: "call", args: []}, at};
        }
        fail("syntax", at, "Esperava uma atribuição ou chamada de rotina.");
      });
    }

    function pasProgram() {
      if (match("program")) {
        name();
        need(";");
      }
      const units = match("uses") ? list(name, ",") : [];
      if (units.length) need(";");
      const declarations = pasDeclarations();
      const routines = [];
      while (is("function") || is("procedure")) routines.push(pasRoutine());
      if (!is("begin")) expected('"begin"');
      const body = pasStatement();
      need(".");
      return {declarations, routines, body, units};
    }

    const program = pasProgram();
    if (peek().kind !== "eof") expected("o fim do código");
    return program;
  }

  return {parse, problem};
}
