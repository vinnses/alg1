import {readFile, writeFile} from "node:fs/promises";
import {runInNewContext} from "node:vm";

const read = file => readFile(new URL(file, import.meta.url), "utf8");
const syntax = await read("../dist/syntax.js");
const runtime = await read("../dist/runtime.js");
const engine = runInNewContext(syntax + runtime + "\ncreateAlgRuntime(createAlgSyntax())", {TextEncoder});
const indexPath = new URL("../content/livro.json", import.meta.url);
const index = JSON.parse(await read(indexPath));
const counts = {browser: 0, native: 0, reference: 0};
for (const item of index.exemplos) {
  const path = new URL("../content/exemplos/" + item.id + ".json", import.meta.url);
  const example = JSON.parse(await read(path));
  if (!example.demo) {
    example.execucao = "reference";
  } else {
    const result = engine.run({language: "pascal", source: example.demo, input: example.entrada, randomSeed: 0});
    example.execucao = result.status === "complete" ? "browser" : "native";
    example.observacao = result.status === "complete" ? null : result.events.at(-1).message;
  }
  item.execucao = example.execucao;
  counts[example.execucao]++;
  await writeFile(path, JSON.stringify(example, null, 2) + "\n");
}
await writeFile(indexPath, JSON.stringify(index, null, 2) + "\n");
console.log(counts);
