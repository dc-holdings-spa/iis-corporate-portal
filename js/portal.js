"use strict";

(function () {
  const links = document.querySelectorAll("nav a");
  const sections = document.querySelectorAll("main > section");
  const result = document.getElementById("result");
  const rows = Array.from(document.querySelectorAll("tbody tr"));
  const yard = document.getElementById("yard");
  const sync = document.getElementById("sync");
  const batch = document.getElementById("batch");
  const languages = document.querySelectorAll(".languages button");
  const labels = document.querySelectorAll("[data-es]");

  function showSection() {
    const selected =
      document.getElementById("view-" + location.hash.slice(1)) || sections[0];
    for (const section of sections) {
      section.hidden = section !== selected;
    }
    for (const link of links) {
      if (selected.id === "view-" + link.hash.slice(1)) {
        link.setAttribute("aria-current", "page");
      } else {
        link.removeAttribute("aria-current");
      }
    }
  }

  function setLanguage(lang) {
    document.documentElement.lang = lang;
    for (const label of labels) label.textContent = label.dataset[lang];
    for (const button of languages)
      button.setAttribute("aria-pressed", button.lang === lang);
  }

  function syncState(row) {
    const status = row.cells[5].textContent;
    return status === "CLEARED" || status === "ARCHIVED_RO"
      ? status
      : "pending";
  }

  function filterQueue() {
    let visible = 0;
    for (const row of rows) {
      row.hidden =
        (yard.value !== "" && yard.value !== row.cells[2].textContent) ||
        (sync.value !== "" && sync.value !== syncState(row));
      if (!row.hidden) visible++;
    }
    document.getElementById("count").textContent = visible;
    document.getElementById("empty").hidden = visible !== 0;
  }

  function showBatch() {
    const cells = rows[batch.value].cells;
    document.getElementById("batch-details").textContent = [2, 4, 5, 6]
      .map((column) => cells[column].textContent)
      .join(" · ");
  }

  const yards = new Set(rows.map((row) => row.cells[2].textContent));
  for (const name of yards) yard.add(new Option(name, name));

  for (const [index, row] of rows.entries()) {
    if (syncState(row) === "pending") {
      batch.add(
        new Option(
          row.cells[0].textContent,
          index,
          false,
          row.cells[5].textContent === "PENDING_STAMP",
        ),
      );
    }
  }

  for (const label of labels) label.dataset.en = label.textContent;
  for (const button of languages) {
    button.addEventListener("click", () => {
      setLanguage(button.lang);
      localStorage.setItem("nv-language", button.lang);
    });
  }
  yard.addEventListener("change", filterQueue);
  sync.addEventListener("change", filterQueue);
  batch.addEventListener("change", showBatch);
  window.addEventListener("hashchange", showSection);

  if (result.textContent.trim()) history.replaceState(null, "", "#validator");
  showSection();
  filterQueue();
  showBatch();
  setLanguage(localStorage.getItem("nv-language") === "es" ? "es" : "en");
})();
