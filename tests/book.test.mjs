import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import test from "node:test";
import {runInNewContext} from "node:vm";

const read = path => readFileSync(new URL(path, import.meta.url), "utf8");
const engine = runInNewContext(read("../dist/syntax.js") + read("../dist/runtime.js") +
  "\ncreateAlgRuntime(createAlgSyntax())", {TextEncoder});
const index = JSON.parse(read("../content/livro.json"));

const nativeOutput = JSON.parse(read("./book-output.json"));
const screen = records => records.reduce((text, event) => event.outputReset ? "" : text + (event.output ?? ""), "");
const variableWrites = (events, name) => {
  const binding = events.flatMap(event => event.changes ?? []).find(change => change.binding?.label === name)?.binding;
  return events.flatMap(event => event.changes ?? []).filter(change => change.op === "set" && change.id === binding?.storage);
};

test("the book index covers part II and every description resolves to its attributed source", () => {
  assert.deepEqual([...new Set(index.exemplos.map(item => item.capitulo))], [9, 10, 11, 12, 13]);
  assert.equal(index.autores.length, 3);
  assert.equal(new Set(index.exemplos.map(item => item.id)).size, index.exemplos.length);
  for (const item of index.exemplos) {
    const entry = JSON.parse(read("../content/exemplos/" + item.id + ".json"));
    assert.equal(entry.id, item.id);
    assert.equal(entry.execucao, item.execucao);
    assert.ok(entry.paginaPdf > entry.pagina);
    assert.ok(entry.fonte.trim());
    assert.equal(entry.execucao, "browser");
    assert.match(entry.demo, /\bend\.\s*$/i, entry.id);
    for (const author of index.autores) assert.ok(entry.demo.includes(author));
  }
});

test("book demonstrations match Free Pascal sample output or their randomized invariants", () => {
  for (const {id} of index.exemplos) {
    const entry = JSON.parse(read("../content/exemplos/" + id + ".json"));
    const random = /\brandomize\s*;/i.test(entry.demo);
    for (const randomSeed of random ? [0, 17, 12345, 0xdeadbeef] : [0]) {
      const result = engine.run({language: "pascal", source: entry.demo, input: entry.entrada, randomSeed});
      assert.equal(result.status, "complete", id + " " + result.events.at(-1).message);
      const actual = screen(result.events);
      if (Object.hasOwn(nativeOutput, id)) {
        assert.equal(actual, nativeOutput[id], id);
      } else if (/^figura-9-(29|30|31|32)$/.test(id)) {
        assert.deepEqual(actual.trim().split(/\s+/).map(Number).sort(), [1, 2, 3, 4], id);
      } else if (id === "figura-13-19") {
        assert.match(actual, /^[1-3]\n$/, id);
      } else if (id === "figura-13-1") {
        assert.equal(actual, " 1 \n +--\n1| @ \nVoce perdeu...\n", id);
      } else if (id === "figura-13-17") {
        assert.equal(actual, "2/5\n\n3 3 \n3 3 \nParabens voce ganhou\n", id);
        assert.ok(result.events.some(event => event.background === 3));
      } else {
        assert.fail("Sem verificação de resultado para " + id);
      }
      if (/^figura-9-[123]$/.test(id)) {
        const writes = variableWrites(result.events, "v");
        assert.equal(writes.length, 10, id);
        assert.equal(writes[0].value, 8.5, id);
        assert.equal(writes[9].value, 7, id);
      }
      if (id === "figura-10-1") {
        const writes = variableWrites(result.events, "w");
        assert.equal(writes.length, 500);
        assert.equal(writes.at(-1).value, (499 * 7) % 31);
      }
      if (id === "figura-9-13" || id === "figura-10-13") {
        const vector = id === "figura-9-13";
        const writes = variableWrites(result.events, vector ? "w" : "m");
        assert.equal(writes.length, vector ? 10 : 100, id);
        assert.equal(writes[0].value, 2, id);
        assert.equal(writes.at(-1).value, 8, id);
      }
      if (id === "figura-13-8") {
        const writes = result.events.filter(event => event.kind === "write" && event.message.endsWith(".info ← -1."));
        assert.equal(writes.length, 2, id); // One setup write and one mine placed by the routine.
        assert.equal(writes.at(-1).target.indices.length, 2);
      }
    }
  }
});

test("record fields share the original matrix cell through var parameters and with", () => {
  const result = engine.run({language: "pascal", source: `program Registros;
type Celula = record codigo: QWord end;
     Grade = array[1..2,1..2] of Celula;
var g, copia: Grade;
procedure Marca(var c: Celula);
begin with c do codigo := 18446744073709551615 end;
begin
  Marca(g[2,1]);
  copia := g;
  with copia[2,1] do writeln(codigo);
  g[2,1].codigo := 7;
  writeln(copia[2,1].codigo)
end.`});
  assert.equal(result.status, "complete", result.events.at(-1).message);
  assert.equal(screen(result.events), "18446744073709551615\n18446744073709551615\n");
  const fieldWrite = result.events.find(event => event.kind === "write" && event.message.includes("18446744073709551615"));
  assert.deepEqual(Array.from(fieldWrite.target.indices), [2, 1]);
  assert.ok(fieldWrite.changes.some(change => change.op === "set" && change.value?.fields?.[0]?.[0] === "codigo" && change.value.fields[0][1] === 18446744073709551615n));
});

test("Pascal record value and reference parameters keep their proper storage", () => {
  const result = engine.run({language: "pascal", source: `program Registros;
type caixa = record dado: array[1..2] of Real; n: Integer end;
var a, b: caixa;
function muda(c: caixa): caixa;
begin c.dado[1] := 1.25; muda := c end;
procedure avancar(var c: caixa);
begin c.n := c.n + 1 end;
begin
  a.dado[1] := 3.5;
  a.n := 2;
  b := muda(a);
  avancar(b);
  writeln(a.dado[1]:0:2, ' ', a.n);
  writeln(b.dado[1]:0:2, ' ', b.n)
end.`});
  assert.equal(result.status, "complete", result.events.at(-1).message);
  assert.equal(result.events.map(event => event.output ?? "").join(""), "3.50 2\n1.25 3\n");
});
