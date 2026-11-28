import assert from "node:assert/strict";
import {readFileSync, readdirSync} from "node:fs";
import test from "node:test";
import vm from "node:vm";

const read = file => readFileSync(new URL(file, import.meta.url), "utf8");
const json = file => JSON.parse(read(file));
const {atividades} = json("../content/catalogo.json");
const runtime = vm.runInNewContext(
  [read("../dist/syntax.js"), read("../dist/runtime.js"), "createAlgRuntime(createAlgSyntax())"].join("\n")
);
const filenames = readdirSync(new URL("../content/provas/", import.meta.url));
const extraCases = json("../tools/casos-adicionais.json");
const tokens = value => value.trim().split(/\s+/).join(" ");

test("every study entry has original context and every archived exam is linked", () => {
  assert.equal(new Set(atividades.map(item => item.id)).size, atividades.length);
  assert.equal(filenames.length, 69);
  assert.equal(atividades.filter(({id}) => id.startsWith("livro-")).length, 87);
  const archived = new Set();
  for (const item of atividades) {
    const content = json("../content/" + item.id + ".json");
    assert.equal(content.modo, item.modo, item.id);
    assert.equal(content.titulo, item.titulo, item.id);
    assert.equal(content.solucao, item.solucao, item.id);
    assert.ok(content.enunciado.trim() && content.referencia.trim(), item.id);
    assert.ok(!Object.hasOwn(content, "fonteC"), item.id);
    assert.deepEqual(content.questoes, item.questoes, item.id);
    assert.equal(content.aviso, item.aviso, item.id);
    assert.ok(item.solucao || item.questoes?.length > 0, item.id);
    if (item.aviso) assert.ok(item.questoes?.length > 0, item.id);
    for (const question of item.questoes ?? []) {
      const child = json("../content/" + question + ".json");
      assert.ok(atividades.find(entry => entry.id === question)?.solucao, question);
      assert.equal(child.fonteUrl, content.fonteUrl, question);
    }
    if (item.id.startsWith("livro-")) {
      assert.match(content.fonteUrl, /^https:\/\/www\.inf\.ufpr\.br\/.*\.pdf#page=\d+$/);
      assert.match(content.referencia, /p\. \d+.*CC BY-NC-ND/);
    }
    if (item.id.startsWith("prova-")) {
      assert.match(content.fonteUrl, /^conteudo\/provas\/\d{4}\.\d\.\d\.pdf$/);
      const filename = content.fonteUrl.split("/").at(-1);
      assert.ok(filenames.includes(filename), filename);
      assert.ok(read("../content/provas/" + filename).startsWith("%PDF-"), filename);
      archived.add(filename);
    }
  }
  assert.deepEqual([...archived].sort(), filenames.sort());
});

test("every published Pascal solution completes and matches its sample", () => {
  const solutions = atividades.filter(item => item.solucao);
  const files = readdirSync(new URL("../content/solucoes/", import.meta.url))
    .filter(file => file.endsWith(".pas")).sort();
  assert.deepEqual([...new Set(solutions.map(item => item.solucao.split("/").at(-1)))].sort(), files);
  for (const id of Object.keys(extraCases)) {
    assert.ok(solutions.some(item => item.id === id), id);
  }
  for (const {id, solucao} of solutions) {
    const solutionId = solucao.split("/").at(-1).slice(0, -4);
    const {caso} = json("../content/" + id + ".json");
    const source = read("../content/" + solucao);
    if (extraCases[solutionId]) assert.deepEqual(caso, extraCases[solutionId][0], id);
    for (const [index, sample] of (extraCases[solutionId] ?? [caso]).entries()) {
      const result = runtime.run({source, input: sample.entrada});
      const label = id + " case " + (index + 1);
      assert.equal(result.status, "complete", label + " " + result.events.at(-1).message);
      assert.equal(tokens(result.events.map(event => event.output ?? "").join("")), tokens(sample.saida), label);
    }
  }
});

test("the photographed exam finds the 3 × 3 square and shows its window", () => {
  const exam = json("../content/prova-2021-1-3.json");
  const source = read("../content/" + exam.solucao);
  const original = runtime.run({source, input: exam.caso.entrada});
  const candidates = original.events.filter(event => event.kind === "return" && event.region).map(event => event.region);
  const valid = candidates.filter(region => region.status === "valid");
  assert.equal(candidates.length, 86);
  assert.deepEqual([1, 2, 3, 4].map(size => valid.filter(region => region.size === size).length), [22, 5, 1, 0]);
  const best = valid.find(region => region.size === 3);
  assert.deepEqual([best.row, best.column, best.size], [2, 2, 3]);
  const output = result => result.events.map(event => event.output ?? "").join("").trim();
  for (const [input, expected] of [
    ["2\n0 0\n0 0\n", "Sem submatriz de uns."],
    ["2\n1 0\n0 1\n", "(1,1) (1,1)"],
    ["2\n1 1\n1 1\n", "(1,1) (2,2)"],
  ]) {
    const result = runtime.run({source, input});
    assert.equal(result.status, "complete");
    assert.equal(output(result), expected);
  }
});

test("book examples publish only Pascal source", () => {
  for (const {id} of json("../content/livro.json").exemplos) {
    const entry = json("../content/exemplos/" + id + ".json");
    assert.ok(entry.demo);
    assert.ok(!Object.hasOwn(entry, "codigoC"), id);
  }
});
