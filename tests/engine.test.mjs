import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import test from "node:test";
import vm from "node:vm";

const sources = ["../dist/syntax.js", "../dist/runtime.js", "../dist/playback.js", "../dist/workspace.js", "./fixtures.js"].map(path => readFileSync(new URL(path, import.meta.url), "utf8"));
const {engine, defaultProgram, examples, buildPlaybackSteps, checkOutput} = vm.runInNewContext(sources.join("\n") + "\n({engine: createAlgRuntime(createAlgSyntax()), defaultProgram, examples, buildPlaybackSteps, checkOutput})", {TextEncoder});
const output = result => result.events.map(event => event.output ?? "").join("");
const run = (source, language, input = "") => engine.run({source, language, input});

for (const [id, example] of Object.entries(examples)) {
  test("Pascal · " + example.label, () => {
    const result = run(example.pascal, "pascal", example.pascalInput ?? example.input);
    if (id === "bounds") {
      assert.equal(result.status, "bounds");
      assert.equal(result.events.at(-1).target.indices[0], 4);
      assert.ok(result.events.some(event => event.kind === "read"));
      assert.equal(output(result), "");
    } else {
      assert.equal(result.status, "complete", result.events.at(-1).message);
      assert.equal(output(result), example.expected);
      assert.ok(result.events.some(event => event.kind === "read"));
    }
  });
}

test("copies Pascal value arrays and aliases var parameters", () => {
  const result = run(`program P;
type T = array[-2..0] of Integer;
var v: T; x: Integer;
procedure Copiar(a: T);
begin a[-2] := 9 end;
procedure Alterar(var a: T; var n: Integer);
begin a[-2] := 8; n := -3 end;
begin
  v[-2] := 1;
  Copiar(v);
  write(v[-2]);
  Alterar(v, x);
  write(v[-2], x)
end.`, "pascal");
  assert.equal(result.status, "complete", result.events.at(-1).message);
  assert.equal(output(result), "18-3");
});

test("tracks Pascal main and nested output scopes without needing a print step", () => {
  const result = run(`program P;
var g: Integer;
procedure Interna;
begin write('I') end;
procedure Externa;
var local: Integer;
begin local := 2; write('E'); Interna end;
begin g := 1; Externa; write('P') end.`, "pascal");
  assert.equal(result.status, "complete", result.events.at(-1).message);
  const [main, outer, inner] = result.events.filter(event => event.callFrame).map(event => event.callFrame);
  assert.equal(main.parent, 0);
  assert.equal(outer.parent, main.id);
  assert.equal(inner.parent, outer.id);
  const writes = result.events.filter(event => event.kind === "output");
  assert.deepEqual(Array.from(writes, event => [event.output, event.frame]), [["E", outer.id], ["I", inner.id], ["P", main.id]]);
  const steps = buildPlaybackSteps(result.events);
  assert.ok(steps.some(step => step.frame === inner.id && step.kind === "call"));
  assert.ok(steps.some(step => step.frame === outer.id && step.kind === "return"));
  assert.ok(steps.every(step => step.kind !== "output"));
});

test("runs Pascal strings, characters, real fields and function-name return", () => {
  const result = run(`program Boletim;
type TAluno = record
  nome: String[4];
  nota: Real
end;
var aluno: TAluno; inicial: Char;
function Media(n: Real): Real;
begin Media := n / 2 end;
begin
  readln(aluno.nome);
  readln(aluno.nota);
  inicial := aluno.nome[1];
  aluno.nome[1] := 'a';
  if aluno.nome = 'anda' then
    writeln(inicial + ':', Length(aluno.nome), ' ', Media(aluno.nota):0:1)
end.`, "pascal", "Andar\r\n9.5\r\n");
  assert.equal(result.status, "complete", result.events.at(-1).message);
  assert.equal(output(result), "A:4 4.8\n");
  assert.ok(result.events.some(event => event.changes?.some(change => change.binding?.label === "Media")));
});

test("preserves short-circuit and Pascal signed division", () => {
  const result = run("begin if false and (1 div 0 > 1) then exit; write(-7 div 3, ' ', -7 mod 3) end.", "pascal");
  assert.equal(result.status, "complete");
  assert.equal(output(result), "-2 -1");
});

test("keeps syntax, unsupported constructs and resource limits distinguishable", () => {
  const syntax = run("program P begin end.", "pascal");
  assert.equal(syntax.status, "syntax");
  assert.equal(syntax.events.length, 1);
  assert.equal(syntax.events[0].started, false);
  const unsupported = run("uses sysutils; begin end.", "pascal");
  assert.equal(unsupported.status, "unsupported");
  const limited = run("begin while true do begin end end.", "pascal");
  assert.equal(limited.status, "limit");
  assert.equal(limited.events.length, 24001);
});

test("honors Pascal readln line boundaries", () => {
  const result = run("var x, y: Integer; begin readln(x); read(y); write(x, ' ', y) end.", "pascal", "4 5\n6");
  assert.equal(result.status, "complete");
  assert.equal(output(result), "4 6");
});

test("default programs traverse all matrix cells and trace the index variables", () => {
  for (const [language, source] of Object.entries({pascal: defaultProgram})) {
    const result = run(source, language);
    assert.equal(result.status, "complete", result.events.at(-1).message);
    const reads = result.events.filter(event => event.kind === "read");
    assert.deepEqual(Array.from(reads, event => event.target.offset), Array.from({length: 12}, (_, index) => index));
    const [row, column] = reads[0].target.indexSources;
    assert.notEqual(row, column);
    const bindings = result.events.flatMap(event => event.changes ?? []).filter(change => change.op === "bind");
    assert.equal(bindings.find(change => change.binding.storage === row).binding.name, "linha");
    assert.equal(bindings.find(change => change.binding.storage === column).binding.name, "coluna");
    assert.equal(output(result), "1 2 3 4 \n5 6 7 8 \n9 10 11 12 \n");
  }
});

test("playback combines loop checks and display output with one visit per matrix cell", () => {
  for (const [language, source] of Object.entries({pascal: defaultProgram})) {
    const {events} = run(source, language);
    const steps = buildPlaybackSteps(events);
    assert.equal(steps.length, 15);
    assert.equal(steps[0].from, 0);
    assert.equal(steps.at(-1).end, events.length - 1);
    assert.ok(steps.slice(1).every((step, index) => step.from === steps[index].end + 1));
    const visits = steps.filter(step => step.targets.length);
    assert.deepEqual(Array.from(visits, step => step.target.offset), Array.from({length: 12}, (_, index) => index));
    assert.ok(visits[0].details.some(message => message.includes("coluna")));
    assert.ok(visits[0].end > visits[0].from);
  }
});

test("a calculation marks its operands and destination and maintains focus inside a callee", () => {
  const {events} = run(`program Soma;
var a: array[0..2] of Integer;
function soma(x,y: Integer): Integer;
begin Exit(x + y) end;
begin
  a[0] := 4; a[1] := 7;
  a[2] := a[0] + a[1];
  if a[2] > 10 then a[2] := soma(a[0], a[1]);
  write('pronto')
end.`, "pascal");
  const steps = buildPlaybackSteps(events);
  const assignment = steps.find(step => step.targets.length === 3);
  assert.deepEqual(Array.from(assignment.targets, event => [event.kind, event.target.offset]), [
    ["read", 0], ["read", 1], ["write", 2]
  ]);
  assert.match(assignment.message, /4 \+ 7 → 11/);
  const comparison = steps.find(step => step.kind === "branch");
  assert.match(comparison.message, /11 > 10 → verdadeiro/);
  assert.equal(comparison.target.offset, 2);
  const call = steps.find(step => step.kind === "call");
  const calculation = steps.find((step, index) => index > steps.indexOf(call) && step.kind === "compute");
  assert.ok(calculation);
  assert.deepEqual(Array.from(calculation.focus, event => event.target.offset), [0, 1]);
  assert.ok(steps.every(step => step.kind !== "output"));
  assert.equal(steps.at(-1).kind, "finish");
});

test("playback keeps the final diagnostic and the last valid location", () => {
  const {events} = run("var v: array[0..1] of Integer; n: Integer; begin v[0] := 3; v[1] := 9; n := v[1]; n := v[2] end.", "pascal");
  const steps = buildPlaybackSteps(events);
  const terminal = steps.at(-1);
  assert.equal(terminal.kind, "diagnostic");
  assert.equal(terminal.category, "bounds");
  assert.equal(terminal.target.indices[0], 2);
  assert.equal(terminal.focus.at(-1).target.offset, 1);
  assert.equal(terminal.end, events.length - 1);
});

test("call records identify parent, parameter references and return value", () => {
  const {events} = run(`program Pilha;
var original: Integer;
function Interna(var destino: Integer; inc: Integer): Integer;
begin destino := destino + inc; Exit(destino) end;
procedure Externa;
begin writeln(Interna(original, 2)) end;
begin original := 5; Externa end.`, "pascal");
  const outer = events.find(event => event.callFrame?.name === "Externa").callFrame;
  const inner = events.find(event => event.callFrame?.name === "Interna").callFrame;
  assert.equal(inner.parent, outer.id);
  const params = events.flatMap(event => event.changes ?? []).filter(change => change.binding?.parameter);
  assert.equal(params[0].binding.parameter.origin, "original");
  assert.equal(params[0].binding.parameter.mode, "referência");
  assert.equal(params[1].binding.parameter.mode, "valor");
  const returned = events.find(event => event.returnFrame?.id === inner.id).returnFrame;
  assert.equal(returned.value, 7);
});

test("activity correction compares tokens and keeps exact playground spacing", () => {
  assert.equal(checkOutput("2  \n", "2", true), true);
  assert.equal(checkOutput("2  \n", "2"), false);
  assert.equal(checkOutput("2 3", "23", true), false);
  assert.equal(checkOutput("", "0", true), false);
});

test("Pascal numeric routines handle halves, wide integers and invalid roots", () => {
  const numbers = run(`program Math;
var large: Int64;
begin
  large := 9007199254740993;
  writeln(round(2.5), ' ', round(3.5), ' ', round(-3.5), ' ', trunc(-3.9));
  writeln(trunc(large), ' ', sqrt(2.25):0:2)
end.`, "pascal");
  assert.equal(numbers.status, "complete", numbers.events.at(-1).message);
  assert.equal(output(numbers), "2 4 -4 -3\n9007199254740993 1.50\n");
  const invalid = run("program P; begin writeln(sqrt(-1)) end.", "pascal");
  assert.equal(invalid.status, "runtime");
  assert.match(invalid.events.at(-1).message, /Raiz quadrada/);
});
