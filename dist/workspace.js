"use strict";

function loadLegacyDrafts() {
  return new Promise((resolve, reject) => {
    const request = indexedDB.open("laboratorio-alg1");
    request.onupgradeneeded = () => request.transaction.abort();
    request.onerror = () => reject(request.error);
    request.onsuccess = () => {
      const db = request.result;
      if (!db.objectStoreNames.contains("drafts")) {
        db.close();
        resolve([]);
        return;
      }
      const transaction = db.transaction("drafts", "readonly");
      const store = transaction.objectStore("drafts");
      const keys = store.getAllKeys();
      const drafts = store.getAll();
      transaction.oncomplete = () => {
        db.close();
        resolve(keys.result.map((key, index) => [key, drafts.result[index]]));
      };
      transaction.onabort = () => {
        db.close();
        reject(transaction.error);
      };
    };
  });
}

function checkOutput(actual, expected, byTokens = false) {
  if (byTokens) {
    const tokens = value => value.trim().split(/\s+/).filter(Boolean).join(" ");
    return tokens(actual) === tokens(expected);
  }
  const normalize = value => value.replaceAll("\r\n", "\n").replace(/\n$/, "");
  return normalize(actual) === normalize(expected);
}

async function fetchActivityData(name, signal) {
  const response = await fetch("conteudo/" + encodeURIComponent(name) + ".json", {signal});
  if (!response.ok) throw new Error("Conteúdo indisponível.");
  return response.json();
}

function studentPascalSource(source) {
  return source.replace(/^\s*\{\$mode objfpc\}\s*\{\$R\+\}[^\S\n]*\n/gim, "");
}
