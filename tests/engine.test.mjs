import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {spawnSync} from "node:child_process";
import {mkdtempSync, rmSync, writeFileSync} from "node:fs";
import {tmpdir} from "node:os";
import {join} from "node:path";
import test from "node:test";
import vm from "node:vm";

const sources = ["../dist/syntax.js", "../dist/runtime.js", "../dist/defaults.js", "../dist/playback.js", "./fixtures.js"].map(path => readFileSync(new URL(path, import.meta.url), "utf8"));
const {engine, defaultPrograms, examples, buildPlaybackSteps} = vm.runInNewContext(sources.join("\n") + "\n({engine: createAlgRuntime(createAlgSyntax()), defaultPrograms, examples, buildPlaybackSteps})", {TextEncoder});
const output = result => result.events.map(event => event.output ?? "").join("");
const run = (source, language, input = "") => engine.run({source, language, input});

for (const language of ["c", "pascal"]) {
  for (const [key, example] of Object.entries(examples)) {
    test(language + " | " + example.label, () => {
      const result = run(example[language], language, example[language + "Input"] ?? example.input);
      if (key === "bounds") {
        assert.equal(result.status, "bounds");
        const last = result.events.at(-1);
        assert.equal(last.target.indices[0], language === "c" ? 3 : 4);
        assert.ok(result.events.some(event => event.kind === "read"));
        assert.equal(output(result), "");
      } else {
        assert.equal(result.status, "complete", result.events.at(-1).message);
        assert.equal(output(result), example.expected);
        assert.ok(result.events.some(event => event.kind === "read"));
      }
    });
  }
}

test("C examples match GCC, when available", t => {
  if (spawnSync("gcc", ["--version"]).status !== 0) return t.skip("GCC indisponível");
  const directory = mkdtempSync(join(tmpdir(), "alg1-gcc-"));
  try {
    for (const key of ["matrix", "vector", "square"]) {
      const example = examples[key];
      const source = join(directory, key + ".c");
      const binary = join(directory, key);
      writeFileSync(source, example.c);
      const build = spawnSync("gcc", ["-std=c17", "-pedantic-errors", source, "-o", binary], {encoding: "utf8"});
      assert.equal(build.status, 0, build.stderr);
      const standard = spawnSync(binary, {input: example.cInput ?? example.input ?? "", encoding: "utf8"});
      assert.equal(standard.status, 0, standard.stderr);
      assert.equal(standard.stdout, output(run(example.c, "c", example.cInput ?? example.input)));
    }
  } finally {
    rmSync(directory, {recursive: true, force: true});
  }
});

test("keeps immutable data in trace and writes through aliased array parameters", () => {
  const result = run("void alterar(int a[][2]) { a[0][1] = 8; } int main(void) { int m[2][2] = {{1, 0}, {3, 4}}; alterar(m); printf(\"%d\", m[0][1]); }", "c");
  assert.equal(result.status, "complete");
  const allocation = result.events.flatMap(event => event.changes ?? []).find(change => change.op === "storage" && Array.isArray(change.value));
  assert.deepEqual([...allocation.value], [1, 0, 3, 4]);
  assert.equal(output(result), "8");
});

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

test("preserves short-circuit in both languages and Pascal signed division", () => {
  const c = run("int main(void) { int x = 0; if (x && 1 / x) { return 1; } printf(\"%d\", -7 / 3); }", "c");
  const p = run("begin if false and (1 div 0 > 1) then exit; write(-7 div 3, ' ', -7 mod 3) end.", "pascal");
  assert.equal(c.status, "complete");
  assert.equal(output(c), "-2");
  assert.equal(p.status, "complete");
  assert.equal(output(p), "-2 -1");
});

test("keeps syntax, unsupported constructs and resource limits distinguishable", () => {
  const syntax = run("int main(void) { int a = 3 }", "c");
  assert.equal(syntax.status, "syntax");
  assert.equal(syntax.events.length, 1);
  assert.equal(syntax.events[0].started, false);
  const unsupported = run("int main(void) { int *p; }", "c");
  assert.equal(unsupported.status, "unsupported");
  const limited = run("int main(void) { for (;;) {} }", "c");
  assert.equal(limited.status, "limit");
  assert.equal(limited.events.length, 24001);
});

test("returns scanf conversion results and honors Pascal readln line boundaries", () => {
  const c = run("int main(void) { int x = 7; printf(\"%d \", scanf(\"%d\", &x)); printf(\"%d\", x); }", "c", "texto");
  assert.equal(c.status, "complete");
  assert.equal(output(c), "0 7");
  const p = run("var x, y: Integer; begin readln(x); read(y); write(x, ' ', y) end.", "pascal", "4 5\n6");
  assert.equal(p.status, "complete");
  assert.equal(output(p), "4 6");
});

test("default programs traverse all matrix cells and trace the index variables", () => {
  for (const [language, source] of Object.entries({pascal: defaultPrograms.pascal})) {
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
  for (const [language, source] of Object.entries({pascal: defaultPrograms.pascal})) {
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
  const {events} = run(`int soma(int x, int y) { return x + y; }
int main(void) {
  int a[3] = {4, 7, 0};
  a[2] = a[0] + a[1];
  if (a[2] > 10) a[2] = soma(a[0], a[1]);
  printf("pronto");
}`, "c");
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
  const {events} = run("int main(void) { int v[2]={3,9}; int n=v[1]; n=v[2]; }", "c");
  const steps = buildPlaybackSteps(events);
  const terminal = steps.at(-1);
  assert.equal(terminal.kind, "diagnostic");
  assert.equal(terminal.category, "bounds");
  assert.equal(terminal.target.indices[0], 2);
  assert.equal(terminal.focus.at(-1).target.offset, 1);
  assert.equal(terminal.end, events.length - 1);
});

test("C default finds the unique largest square in the 10 × 10 exam case", () => {
  const result = run(defaultPrograms.c, "c");
  assert.equal(result.status, "complete", result.events.at(-1).message);
  assert.equal(output(result), "(4,5) (7,8)\n");
  const allocation = result.events.flatMap(event => event.changes ?? []).find(change => Array.isArray(change.value));
  assert.equal(allocation.value.length, 100);
  const candidates = [];
  for (let size = 10; size >= 4; size--) {
    for (let row = 0; row <= 10 - size; row++) {
      for (let col = 0; col <= 10 - size; col++) {
        const rows = Array.from({length: size}, (_, index) => (row + index) * 10 + col);
        if (rows.every(start => allocation.value.slice(start, start + size).every(value => value === 1))) {
          candidates.push([size, row, col]);
        }
      }
    }
  }
  assert.deepEqual(candidates, [[4, 3, 4]]);
});

test("playback shows each window in the original traversal order", () => {
  const {events} = run(defaultPrograms.c, "c");
  const regions = events.filter(event => event.kind === "return" && event.region).map(event => event.region);
  const steps = buildPlaybackSteps(events);
  const windows = steps.filter(step => step.kind === "window");
  assert.equal(windows.length, 330);
  assert.equal(regions.length, windows.length);
  assert.deepEqual(Array.from(new Set(regions.map(region => region.size))), [1, 2, 3, 4, 5]);
  const fourth = regions.find(region => region.size === 4 && region.status === "valid");
  assert.deepEqual([fourth.row, fourth.column], [3, 4]);
  assert.ok(regions.filter(region => region.size === 5).every(region => region.status === "invalid"));
  for (const step of windows) {
    assert.equal(step.targets.length, 1);
    const region = events.slice(step.from, step.end + 1).find(event => event.kind === "return" && event.region).region;
    const [row, column] = step.target.indices;
    assert.ok(row >= region.row && row < region.row + region.size);
    assert.ok(column >= region.column && column < region.column + region.size);
  }
  assert.equal(steps.at(-1).end, events.length - 1);
});
