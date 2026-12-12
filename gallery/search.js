// All PDFs and links remain accessible without JavaScript.
const search = document.querySelector(".sheet-search");
const input = search.querySelector("input");
const clear = search.querySelector("button");
const result = search.querySelector("output");
const topics = document.querySelectorAll(".topic");
const calls = new Set(Array.from(document.querySelectorAll("[data-calls]"))
  .flatMap(card => card.dataset.calls.split(" ")));

function filterSheets() {
  const terms = input.value.toLowerCase().match(/[\p{L}\d_]+/gu) ?? [];
  // An exact call such as Normal should not match normalize or LogNormal.
  const symbols = terms.filter(term => calls.has(term));
  const words = terms.filter(term => !calls.has(term));
  let count = 0;
  for (const topic of topics) {
    let matches = 0;
    for (const card of topic.querySelectorAll("[data-search]")) {
      const names = card.dataset.calls.split(" ");
      card.hidden = !symbols.every(name => names.includes(name))
        || !words.every(term => card.dataset.search.includes(term));
      if (!card.hidden) matches++;
    }
    topic.hidden = !matches;
    const id = topic.querySelector("h2").id;
    document.querySelector(`.topic-nav a[href="#${id}"]`).parentElement.hidden = !matches;
    count += matches;
  }
  result.textContent = !terms.length ? "" : count === 0 ? "No matching cheatsheets."
    : `${count} ${count === 1 ? "cheatsheet" : "cheatsheets"}`;
  clear.hidden = !input.value;
}

input.addEventListener("input", filterSheets);
clear.addEventListener("click", () => {
  input.value = "";
  filterSheets();
  input.focus();
});
window.addEventListener("pageshow", filterSheets);
search.hidden = false;
