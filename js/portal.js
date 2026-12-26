"use strict";

(function () {
  const links = document.querySelectorAll("nav a");
  const sections = document.querySelectorAll("main > section");
  const result = document.getElementById("result");
  const rows = Array.from(document.querySelectorAll("tbody tr"));
  const yard = document.getElementById("yard");
  const sync = document.getElementById("sync");
  const batch = document.getElementById("batch");
  const search = document.getElementById("search");
  const attachment = document.getElementById("attachment");
  const maxBytes = 64 * 1024 * 1024;
  const prev = document.getElementById("prev");
  const next = document.getElementById("next");
  const pageSize = 15;
  let page = 1;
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
    const text = search.value.trim().toLowerCase();
    const matching = rows.filter(
      (row) =>
        (yard.value === "" || yard.value === row.cells[2].textContent) &&
        (sync.value === "" || sync.value === syncState(row)) &&
        (text === "" || row.textContent.toLowerCase().includes(text)),
    );
    const pages = Math.max(1, Math.ceil(matching.length / pageSize));
    page = Math.min(page, pages);
    const shown = new Set(
      matching.slice((page - 1) * pageSize, page * pageSize),
    );
    for (const row of rows) row.hidden = !shown.has(row);
    document.getElementById("count").textContent = matching.length;
    document.getElementById("page").textContent = page;
    document.getElementById("pages").textContent = pages;
    document.getElementById("empty").hidden = matching.length !== 0;
    prev.disabled = page === 1;
    next.disabled = page === pages;
  }

  function restart() {
    page = 1;
    filterQueue();
  }

  function turn(step) {
    page += step;
    filterQueue();
  }

  function checkSize() {
    const file = attachment.files[0];
    const spanish = document.documentElement.lang === "es";
    attachment.setCustomValidity(
      file && file.size > maxBytes
        ? spanish
          ? "El archivo supera los 64 MB."
          : "The file is larger than 64 MB."
        : "",
    );
    attachment.reportValidity();
  }

  function showBatch() {
    const row = rows.find((item) => item.cells[0].textContent === batch.value);
    document.getElementById("batch-details").textContent = row
      ? [2, 4, 5, 6].map((column) => row.cells[column].textContent).join(" · ")
      : "";
  }

  const yards = new Set(rows.map((row) => row.cells[2].textContent));
  for (const name of yards) yard.add(new Option(name, name));

  for (const row of rows) {
    if (syncState(row) === "pending") {
      batch.add(
        new Option(
          row.cells[0].textContent,
          row.cells[0].textContent,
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
  yard.addEventListener("change", restart);
  sync.addEventListener("change", restart);
  search.addEventListener("input", restart);
  prev.addEventListener("click", () => turn(-1));
  next.addEventListener("click", () => turn(1));
  batch.addEventListener("change", showBatch);
  attachment.addEventListener("change", checkSize);
  window.addEventListener("hashchange", showSection);

  if (result.textContent.trim()) history.replaceState(null, "", "#validator");
  showSection();
  filterQueue();
  showBatch();
  setLanguage(localStorage.getItem("nv-language") === "es" ? "es" : "en");
})();
