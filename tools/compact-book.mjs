import {readFile, writeFile} from "node:fs/promises";
import vm from "node:vm";

const read = async file => readFile(new URL(file, import.meta.url), "utf8");
const runtime = await read("../dist/syntax.js") + await read("../dist/runtime.js");
const engine = vm.runInNewContext(runtime + "\ncreateAlgRuntime(createAlgSyntax())", {TextEncoder});
const {exemplos} = JSON.parse(await read("../content/livro.json"));
const outputs = JSON.parse(await read("../tests/book-output.json"));
const declarations = /\barray\s*\[\s*(-?\d+\s*\.\.\s*-?\d+(?:\s*,\s*-?\d+\s*\.\.\s*-?\d+)?)\s*\]/gi;
const signature = bounds => bounds.map(({lo, hi}) => lo + ".." + hi).join(",");
const screen = events => events.reduce((out, event) => event.outputReset ? "" : out + (event.output ?? ""), "");
const semantics = result => JSON.stringify([
  result.status, screen(result.events),
  result.events.filter(e => e.target).map(e => [e.kind, e.target.indices, e.message])
]);

let resized = 0;
for (const {id} of exemplos) {
  const path = new URL("../content/exemplos/" + id + ".json", import.meta.url);
  const example = JSON.parse(await readFile(path, "utf8"));
  const seeds = /\brandomize\s*;/i.test(example.demo) ? [0, 17, 12345, 0xdeadbeef] : [0];
  const run = (source, randomSeed) => engine.run({language: "pascal", source, input: example.entrada, randomSeed});
  const before = seeds.map(seed => run(example.demo, seed));
  const limits = new Map();
  for (const result of before) {
    const storages = new Map();
    for (const event of result.events) {
      for (const {binding} of event.changes ?? []) {
        if (binding?.type.kind === "array") storages.set(binding.storage, binding.type.bounds);
      }
      if (!event.target || !storages.has(event.target.storage)) continue;
      const bounds = storages.get(event.target.storage);
      const key = signature(bounds);
      const high = limits.get(key) ?? bounds.map(({lo}) => lo);
      event.target.indices.forEach((index, dimension) => { high[dimension] = Math.max(high[dimension], index); });
      limits.set(key, high);
    }
  }
  const candidate = example.demo.replaceAll(declarations, (original, dimensions, offset, source) => {
    if (/^\s*\{ No livro:/.test(source.slice(offset + original.length))) return original;
    const bounds = dimensions.split(",").map(pair => {
      const [lo, hi] = pair.split("..").map(Number);
      return {lo, hi};
    });
    const high = limits.get(signature(bounds));
    if (!high || !bounds.some(({hi}, index) => hi - high[index] >= 3)) return original;
    const compact = bounds.map(({lo}, index) => lo + ".." + high[index]).join(", ");
    return "array[" + compact + "] { No livro: " + dimensions.trim() + ". Reduzido para a amostra. }";
  });
  if (candidate !== example.demo && before.every((result, index) => result.status === "complete" && semantics(result) === semantics(run(candidate, seeds[index])))) {
    example.demo = candidate;
    example.integral = false;
    if (!example.notas.includes("As dimensões indicadas no código foram reduzidas para os dados desta demonstração.")) {
      example.notas.push("As dimensões indicadas no código foram reduzidas para os dados desta demonstração.");
    }
    resized++;
  }
  example.saida = Object.hasOwn(outputs, id) ? outputs[id] : null;
  if (/^figura-9-(29|30|31|32)$/.test(id)) example.criterio = "A execução imprime uma permutação de 1 a 4. A ordem varia.";
  if (id === "figura-13-19") example.criterio = "A execução imprime um valor de 1 a 3. O valor pode variar.";
  await writeFile(path, JSON.stringify(example, null, 2) + "\n");
}
console.log(resized + " demonstrações compactadas e conferidas pelos acessos observados.");
