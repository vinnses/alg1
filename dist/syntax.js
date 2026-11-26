"use strict";

function createAlgSyntax() {
  function problem(category, at, message) {
    return Object.assign(new Error(message), {category, at});
  }

  const cFeatures = new Set(["char", "short", "long", "unsigned", "signed", "float", "double", "struct", "union", "enum", "typedef", "static", "extern", "switch", "goto", "sizeof", "do"]);
  const pasFeatures = new Set(["uses", "real", "string", "char", "record", "set", "file", "case", "with", "goto", "packed", "forward", "external"]);
  const cReserved = new Set(["int", "void", "const", "return", "if", "else", "while", "for", "break", "continue", ...cFeatures]);
  const pasReserved = new Set(["program", "const", "type", "var", "function", "procedure", "begin", "end", "integer", "longint", "boolean", "true", "false", "array", "of", "if", "then", "else", "while", "do", "for", "to", "downto", "repeat", "until", "and", "or", "not", "div", "mod", ...pasFeatures]);

  function tokenize(source, pascal) {
    const tokens = [];
    const defines = [];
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

      const closing = pascal
        ? rest.startsWith("{") ? "}" : rest.startsWith("(*") ? "*)" : ""
        : rest.startsWith("/*") ? "*/" : "";
      if (closing) {
        const openingLength = closing === "}" ? 1 : 2;
        const end = rest.indexOf(closing, openingLength);
        if (end < 0) throw problem("syntax", at, "Comentário sem fechamento.");
        if (pascal && rest[openingLength] === "$") {
          const directive = rest.slice(openingLength + 1, end).trim().toLowerCase();
          if (!/^(mode\s+objfpc|r\+|q\+|b-)$/.test(directive)) {
            throw problem("unsupported", at, "Diretiva de Pascal fora do perfil de simulação: " + directive + ".");
          }
        }
        take(end + closing.length);
        continue;
      }

      if (!pascal && rest[0] === "#") {
        const directive = /^[^\n]*/.exec(rest)[0];
        const define = /^#\s*define\s+([A-Za-z_]\w*)\s+(-?(?:0|[1-9][0-9]*))\s*(?:\/\/.*)?$/.exec(directive);
        if (define) {
          defines.push({name: define[1], label: define[1], value: {kind: "literal", value: Number(define[2]), at}, at});
        } else if (!/^#\s*include\s*<stdio\.h>\s*(?:\/\/.*)?$/.test(directive)) {
          throw problem("unsupported", at, "O simulador aceita #include <stdio.h> e macros #define com um inteiro decimal.");
        }
        take(directive.length);
        continue;
      }

      const word = /^[A-Za-z_]\w*/.exec(rest);
      if (word) {
        const raw = take(word[0].length);
        tokens.push({kind: "word", value: pascal ? raw.toLowerCase() : raw, raw, at: {...at, endCol: col}});
        continue;
      }
      const number = /^\d+/.exec(rest);
      if (number) {
        const raw = take(number[0].length);
        if (source[pos] === "." && source[pos + 1] !== ".") throw problem("unsupported", at, "Esta versão aceita números inteiros.");
        if (!pascal && raw.length > 1 && raw[0] === "0") throw problem("unsupported", at, "Use inteiros decimais em C.");
        tokens.push({kind: "number", value: Number(raw), at: {...at, endCol: col}});
        continue;
      }

      if (rest[0] === (pascal ? "'" : '"')) {
        const quote = take(1);
        let value = "";
        let closed = false;
        while (pos < source.length && source[pos] !== "\n") {
          const char = take(1);
          if (char === quote) {
            if (pascal && source[pos] === quote) value += take(1);
            else {
              closed = true;
              break;
            }
          } else if (!pascal && char === "\\") {
            const escape = take(1);
            const escapes = {n: "\n", t: "\t", r: "\r", '"': '"', "\\": "\\"};
            if (!Object.hasOwn(escapes, escape)) throw problem("unsupported", at, "Sequência de escape fora do recorte.");
            value += escapes[escape];
          } else value += char;
        }
        if (!closed) throw problem("syntax", at, "Texto sem aspas de fechamento.");
        tokens.push({kind: "string", value, at: {...at, endCol: col}});
        continue;
      }

      const symbols = pascal ? [":=", "<>", "<=", ">=", ".."] : ["++", "--", "+=", "-=", "*=", "/=", "%=", "==", "!=", "<=", ">=", "&&", "||"];
      const symbol = symbols.find(item => rest.startsWith(item)) ?? rest[0];
      if (!"+-*/%<>=!&|^~.,;:()[]{}".includes(symbol[0])) {
        if (symbol === "'" && !pascal) throw problem("unsupported", at, "Literais de caractere em C estão fora do recorte.");
        throw problem("syntax", at, "Caractere inesperado: " + symbol + ".");
      }
      take(symbol.length);
      tokens.push({kind: "symbol", value: symbol, at: {...at, endCol: col}});
    }
    tokens.push({kind: "eof", value: "<fim>", at: {line, col}});
    return {tokens, defines};
  }

  function parse(source, language) {
    const pascal = language === "pascal";
    const {tokens, defines} = tokenize(source, pascal);
    let cursor = 0;
    let depth = 0;
    const features = pascal ? pasFeatures : cFeatures;
    const reserved = pascal ? pasReserved : cReserved;
    const binary = pascal
      ? {"=": 1, "<>": 1, "<": 1, ">": 1, "<=": 1, ">=": 1, "+": 2, "-": 2, or: 2, "*": 3, div: 3, mod: 3, and: 3}
      : {"||": 1, "&&": 2, "==": 3, "!=": 3, "<": 4, ">": 4, "<=": 4, ">=": 4, "+": 5, "-": 5, "*": 6, "/": 6, "%": 6};

    const peek = () => tokens[cursor];
    const is = value => peek().kind !== "string" && peek().value === value;
    const pop = () => tokens[cursor++];
    const match = value => is(value) ? pop() : null;
    const fail = (category, at, message) => { throw problem(category, at, message); };
    function expected(description) {
      const token = peek();
      if (token.kind === "word" && features.has(token.value)) {
        fail("unsupported", token.at, "Recurso fora do recorte: " + token.raw + ".");
      }
      fail("syntax", token.at, "Esperava " + description + " e encontrei " + (token.kind === "eof" ? "o fim do código" : JSON.stringify(token.raw ?? token.value)) + ".");
    }
    function need(value) {
      return match(value) ?? expected(JSON.stringify(value));
    }
    function name() {
      const token = peek();
      if (token.kind !== "word" || reserved.has(token.value)) expected("um identificador");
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
      if (token.kind === "number" || token.kind === "string" || (pascal && (is("true") || is("false")))) {
        pop();
        const value = pascal && token.kind === "word" ? token.value === "true" : token.value;
        return {kind: "literal", value, at: token.at};
      }
      const item = name();
      if (match("(")) {
        const args = is(")") ? [] : list(() => expression(), ",");
        need(")");
        return {kind: "call", ...item, args};
      }
      return {kind: "ref", ...item, indices: []};
    }

    function prefix() {
      const operators = pascal ? ["+", "-", "not"] : ["+", "-", "!", "&"];
      if (operators.some(is)) {
        const op = pop();
        return {kind: "unary", op: op.value, value: nested(prefix), at: op.at};
      }
      const node = primary();
      while (match("[")) {
        if (node.kind !== "ref") fail("unsupported", node.at, "Indexe uma variável de vetor ou matriz.");
        node.indices.push(...(pascal ? list(() => expression(), ",") : [expression()]));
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
      for (const type of ["integer", "longint", "boolean"]) {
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
        } while (peek().kind === "word" && !reserved.has(peek().value) && !is("uses"));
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
        if (node.kind === "ref" && !node.indices.length) {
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
      const declarations = pasDeclarations();
      const routines = [];
      while (is("function") || is("procedure")) routines.push(pasRoutine());
      if (!is("begin")) expected('"begin"');
      const body = pasStatement();
      need(".");
      return {declarations, routines, body};
    }

    function cVariable(item, base, parameter, readonly = false) {
      if (is("*")) fail("unsupported", peek().at, "Ponteiros estão fora do recorte.");
      const bounds = [];
      while (match("[")) {
        const size = parameter && bounds.length === 0 && is("]") ? null : expression();
        bounds.push({size});
        need("]");
      }
      const type = bounds.length ? {kind: "array", bounds, item: base, at: item.at} : base;
      const init = !parameter && match("=") ? cInitializer() : null;
      return {kind: "declare", ...item, type, init, readonly, reference: parameter && bounds.length > 0};
    }

    function cInitializer() {
      if (!match("{")) return expression();
      const at = tokens[cursor - 1].at;
      return nested(() => {
        const items = [];
        while (!is("}")) {
          items.push(cInitializer());
          if (!match(",")) break;
        }
        need("}");
        return {kind: "initializers", items, at};
      });
    }

    function cBase(allowVoid = false) {
      if (match("int")) return scalar("integer");
      if (allowVoid && match("void")) return scalar("void");
      return expected('"int"');
    }

    function cName() {
      if (is("*")) fail("unsupported", peek().at, "Ponteiros estão fora do recorte.");
      return name();
    }

    function cVariables(first, base, readonly) {
      const declarations = [cVariable(first, base, false, readonly)];
      while (match(",")) declarations.push(cVariable(cName(), base, false, readonly));
      return declarations;
    }

    function cDeclStatement() {
      const at = peek().at;
      const readonly = Boolean(match("const"));
      const base = cBase();
      return {kind: "declarations", entries: cVariables(cName(), base, readonly), at};
    }

    function cEffect() {
      const before = match("++") ?? match("--");
      const target = expression();
      const at = before?.at ?? target.at;
      const after = match("++") ?? match("--");
      const increment = before ?? after;
      if (increment) {
        if (target.kind !== "ref" || (before && after)) fail("syntax", at, "O incremento precisa de uma variável ou elemento.");
        return {kind: "assign", target, op: increment.value === "++" ? "+=" : "-=", value: {kind: "literal", value: 1, at}, at};
      }
      const assignment = ["=", "+=", "-=", "*=", "/=", "%="].find(is);
      if (assignment) {
        pop();
        if (target.kind !== "ref") fail("syntax", at, "O lado esquerdo da atribuição precisa ser uma variável ou elemento.");
        return {kind: "assign", target, op: assignment, value: expression(), at};
      }
      return {kind: "evaluate", expr: target, at};
    }

    function cStatement() {
      return nested(() => {
        const at = peek().at;
        if (match("{")) {
          const body = [];
          while (!is("}")) body.push(cStatement());
          need("}");
          return {kind: "block", body, at};
        }
        if (match(";")) return {kind: "block", body: [], at};
        if (match("if") || match("while")) {
          const kind = tokens[cursor - 1].value;
          need("(");
          const test = expression();
          need(")");
          const body = cStatement();
          return kind === "if"
            ? {kind, test, yes: body, no: match("else") ? cStatement() : null, at}
            : {kind, test, body, at};
        }
        if (match("for")) {
          need("(");
          const init = is(";") ? null : is("int") || is("const") ? cDeclStatement() : cEffect();
          need(";");
          const test = is(";") ? null : expression();
          need(";");
          const step = is(")") ? null : cEffect();
          need(")");
          return {kind: "cFor", init, test, step, body: cStatement(), at};
        }
        if (match("return")) {
          const value = is(";") ? null : expression();
          need(";");
          return {kind: "return", value, at};
        }
        if (match("break") || match("continue")) {
          const kind = tokens[cursor - 1].value;
          need(";");
          return {kind, at};
        }
        const result = is("int") || is("const") ? cDeclStatement() : cEffect();
        need(";");
        return result;
      });
    }

    function cProgram() {
      const declarations = defines.map(item => ({kind: "constant", ...item}));
      const routines = [];
      while (peek().kind !== "eof") {
        const readonly = Boolean(match("const"));
        const base = cBase(true);
        const item = cName();
        if (!match("(")) {
          if (base.name === "void") fail("syntax", item.at, "Variável de tipo void.");
          declarations.push(...cVariables(item, base, readonly));
          need(";");
          continue;
        }
        if (readonly) fail("unsupported", item.at, "Qualificadores em retornos de funções estão fora do recorte.");
        let params = [];
        if (!is(")") && !match("void")) {
          params = list(() => {
            const qualified = Boolean(match("const"));
            return cVariable(cNameAfterType(), scalar("integer"), true, qualified);
          }, ",");
        }
        need(")");
        if (is(";")) fail("unsupported", item.at, "Cole a definição completa da função, com seu corpo.");
        if (!is("{")) expected('"{"');
        routines.push({...item, params, returns: base, declarations: [], body: cStatement()});
      }
      const main = routines.find(item => item.name === "main");
      if (!main) fail("syntax", peek().at, "Inclua uma função int main(void) ou int main().");
      if (main.params.length || main.returns.name !== "integer") fail("unsupported", main.at, "Use int main(void) ou int main(), com os dados no campo de entrada.");
      return {declarations, routines, main};
    }

    function cNameAfterType() {
      cBase();
      return cName();
    }

    const program = pascal ? pasProgram() : cProgram();
    if (peek().kind !== "eof") expected("o fim do código");
    return program;
  }

  return {parse, problem};
}
