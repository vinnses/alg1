import {readFile, writeFile} from "node:fs/promises";

const read = name => readFile(new URL("dist/" + name, import.meta.url), "utf8");
const [template, ...assets] = await Promise.all(["index.html", "styles.css", "syntax.js", "runtime.js", "defaults.js", "app.js"].map(read));
const files = ["syntax.js", "runtime.js", "defaults.js", "app.js"];
let html = template.replace('<link rel="stylesheet" href="styles.css">', () => "<style>\n" + assets[0] + "</style>");
html = html.replace(/^.*<p id="offline-link".*\n/m, "");
for (const [index, file] of files.entries()) {
  const source = assets[index + 1].replace(/<\/script/gi, "<\\/script");
  html = html.replace('<script defer src="' + file + '"></script>', "");
  // Inline scripts run in their original order after the document is parsed.
  html = html.replace("</body>", () => "<script>\n" + source + "</script>\n</body>");
}
await writeFile(new URL("dist/laboratorio-offline.html", import.meta.url), html);
