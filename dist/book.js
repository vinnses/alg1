"use strict";

function installBookCatalog(ui, importExample) {
  let index;
  let selected;
  let current;
  let request;
  const fold = text => String(text).normalize("NFD").replace(/\p{Diacritic}/gu, "").toLowerCase();
  const print = (id, text) => { ui[id].textContent = text; };
  const labels = {
    browser: "Executável no simulador",
    native: "Executável no Free Pascal",
    reference: "Trecho para consulta"
  };

  async function fetchBook(path, signal) {
    const response = await fetch("conteudo/" + path, {signal});
    if (!response.ok) throw new Error("Catálogo indisponível.");
    return response.json();
  }

  async function showExample(id) {
    request?.abort();
    request = new AbortController();
    const {signal} = request;
    selected = id;
    current = null;
    ui["book-example-content"].hidden = true;
    ui["book-loading"].hidden = false;
    print("book-loading", "Carregando o exemplo…");
    for (const button of ui["book-list"].querySelectorAll("button")) {
      button.setAttribute("aria-pressed", String(button.dataset.id === id));
    }
    try {
      const example = await fetchBook("exemplos/" + encodeURIComponent(id) + ".json", signal);
      if (signal.aborted) return;
      if (example.id !== id || typeof example.fonte !== "string") throw new Error("Exemplo inválido.");
      current = example;
      print("book-example-title", example.titulo);
      print("book-example-location", "Seção " + example.secao + " · p. " + example.pagina + (example.figura ? " · Figura " + example.figura : ""));
      print("book-example-status", labels[example.execucao] + (example.observacao ? " — " + example.observacao : ""));
      print("book-example-credit", index.titulo + " · " + index.autores.join(", ") + " · edição " + index.edicao);
      print("book-source", example.fonte);
      print("book-demo", studentPascalSource(example.demo ?? ""));
      print("book-demo-notes", example.notas.join(" "));
      print("book-input", example.entrada ?? "");
      print("book-expected", example.criterio || (example.saida === "" ? "Sem saída textual" : example.saida ?? "Sem saída de referência cadastrada."));
      ui["book-demo-section"].hidden = !example.demo;
      ui["book-demo"].hidden = example.integral;
      ui["book-demo-section"].open = example.integral && Boolean(example.entrada);
      ui["book-input-section"].hidden = !example.entrada || ui["book-demo-section"].hidden;
      ui["book-actions"].hidden = !example.demo;
      ui["book-import"].hidden = example.execucao !== "browser";
      ui["book-download"].hidden = !example.demo;
      ui["book-page"].href = index.pdf + "#page=" + example.paginaPdf;
      ui["book-license"].href = index.licenca;
      ui["book-example-content"].hidden = false;
      ui["book-loading"].hidden = true;
    } catch {
      if (!signal.aborted) print("book-loading", "Não foi possível carregar este exemplo.");
    }
  }

  function listExamples() {
    if (!index) return;
    const chapter = ui["book-chapter"].value;
    const words = fold(ui["book-search"].value).trim().split(/\s+/).filter(Boolean);
    const examples = index.exemplos.filter(item => {
      if (chapter && Number(chapter) !== item.capitulo) return false;
      const name = fold([item.titulo, item.figura, item.secao, ...item.nomes, ...item.tipos].join(" "));
      return words.every(word => name.includes(word));
    });
    print("book-count", examples.length === 1 ? "1 exemplo" : examples.length + " exemplos");
    ui["book-list"].replaceChildren(...examples.map(example => {
      const li = document.createElement("li");
      const button = document.createElement("button");
      const name = document.createElement("span");
      const meta = document.createElement("span");
      button.type = "button";
      button.dataset.id = example.id;
      button.setAttribute("aria-pressed", String(example.id === selected));
      name.textContent = example.titulo;
      meta.className = "empty";
      meta.textContent = (example.figura ? "Figura " + example.figura + " · " : "") + labels[example.execucao];
      button.append(name, meta);
      li.append(button);
      return li;
    }));
    if (!examples.some(example => example.id === selected)) {
      request?.abort();
      current = null;
      selected = null;
      ui["book-example-content"].hidden = true;
      ui["book-loading"].hidden = false;
      print("book-loading", examples.length ? "Escolha um exemplo no catálogo." : "Nenhum exemplo corresponde a essa busca.");
    } else if (!current) {
      showExample(selected);
    }
  }

  ui["book-open"].addEventListener("click", async () => {
    ui.book.showModal();
    if (index) return;
    print("book-count", "Carregando catálogo…");
    try {
      index = await fetchBook("livro.json");
      listExamples();
    } catch {
      print("book-count", "Catálogo indisponível.");
      print("book-loading", "Reabra o catálogo para tentar novamente.");
    }
  });
  ui["book-chapter"].addEventListener("change", listExamples);
  ui["book-search"].addEventListener("input", listExamples);
  ui["book-list"].addEventListener("click", event => {
    const button = event.target.closest("[data-id]");
    if (button) showExample(button.dataset.id);
  });
  ui["book-import"].addEventListener("click", async () => {
    if (current?.execucao === "browser" && await importExample(current)) ui.book.close();
  });
  ui["book-download"].addEventListener("click", () => {
    if (!current?.demo) return;
    const url = URL.createObjectURL(new Blob([current.demo], {type: "text/plain;charset=utf-8"}));
    const link = document.createElement("a");
    link.href = url;
    link.download = current.id + ".pas";
    link.click();
    setTimeout(() => URL.revokeObjectURL(url), 1000);
  });
}
