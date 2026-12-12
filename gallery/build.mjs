import { createHash } from "node:crypto";
import { cp, mkdir, readFile, writeFile } from "node:fs/promises";
import { resolve } from "node:path";
import { execFileSync } from "node:child_process";

const root = resolve(import.meta.dirname, "..");
const theme = process.env.FLATPPL_THEME_DIR ?? resolve(root, "../flatppl-theme");
const output = resolve(root, "build/gallery");
const stylesheet = await readFile(resolve(import.meta.dirname, "gallery.css"));
const stylesheetRevision = createHash("sha256").update(stylesheet).digest("hex").slice(0, 12);
const sheets = (await readFile(resolve(root, "cheatsheets/sheets.txt"), "utf8")).trim().split(/\s+/);
const readme = await readFile(resolve(root, "README.md"), "utf8");
const rows = readme.matchAll(/^\| \[([^\]]+)\]\([^\s)]+\/([\w-]+)\.pdf\) \| ([^|]+) \|$/gm);
const metadata = new Map([...rows].map(([, title, id, description]) => [id, { title, description: description.trim() }]));
const topics = [
  { id: "language", title: "Core language", sheets: [
    "zero-to-hero", "beginner", "intermediate", "advanced", "distributions",
    "einstein-reductions", "metric-einstein",
  ] },
  { id: "modelling", title: "Modelling and inference", sheets: [
    "formula-api", "regression-module", "posterior-prediction", "fitting-from-python",
    "measurement", "profile-marginal", "hidden-markov",
  ] },
  { id: "applications", title: "Physics and applications", sheets: [
    "particle-physics", "hadron-physics", "neutrino-physics", "gamma-ray-response",
    "decay-ode", "two-spins",
  ] },
  { id: "tools", title: "Tools", sheets: ["python-sdk", "cli"] },
];

// The optional target is a binding in the sheet's FlatPPL program.
// The Python examples need a host, including the fit with external data.
const references = {
  "zero-to-hero": ["sec:first-example", "rate_law"],
  beginner: ["posterior-construction", "posterior"],
  intermediate: ["sec:kernelof", "posterior"],
  advanced: ["additive-superposition", "mix"],
  distributions: ["sec:distributions", "standard"],
  "einstein-reductions": ["sec:aggregate", "r_mean", "linear algebra"],
  "metric-einstein": ["sec:metricsum", "dist2", "linear algebra"],
  "formula-api": ["module-regression"],
  "regression-module": ["module-regression", "fitted", "GLM"],
  "posterior-prediction": ["mvnormal", "coefficients"],
  "fitting-from-python": ["host-language-embedding"],
  measurement: ["likelihood-construction", "at_one"],
  "profile-marginal": ["likelihoods-and-posteriors", "log_profile"],
  "hidden-markov": ["reductions", "smooth", "HMM"],
  "particle-physics": ["poisson", "expected_at_point"],
  "hadron-physics": ["module-particle-physics", "check"],
  "neutrino-physics": ["binomial", "prob_at_point"],
  "gamma-ray-response": ["poisson", "signal"],
  "decay-ode": ["sec:modules", "fitted"],
  "two-spins": ["normalization-and-mass", "correlation"],
  "python-sdk": ["host-language-embedding"],
  cli: ["sec:syntax", "posterior"],
};

const gallerySheets = topics.flatMap(topic => topic.sheets);
if ([...sheets].sort().join() !== gallerySheets.sort().join()) {
  throw new Error("Assign each entry in cheatsheets/sheets.txt to one gallery topic.");
}
for (const id of sheets) {
  if (!metadata.has(id)) throw new Error(`Missing gallery title and description for ${id} in README.md.`);
}

const escape = value => value.replace(/[&<>"]/g, char => ({
  "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;",
})[char]);
const header = (await readFile(resolve(theme, "header.html"), "utf8"))
  .replace('data-fp-nav="learn"', 'data-fp-nav="learn" aria-current="page"');
const footer = await readFile(resolve(theme, "footer.html"), "utf8");
const origin = "https://learn.flatppl.org";
const description = "One-page references for the FlatPPL language, modelling, and tools.";
const fill = (template, values) =>
  Object.entries(values).reduce((text, [name, value]) => text.replaceAll(`{{${name}}}`, value), template);
const headMeta = fill(await readFile(resolve(theme, "head-meta.html"), "utf8"), {
  title: "Cheatsheets",
  description: escape(description),
  url: `${origin}/`,
  image: `${origin}/theme/assets/og-image.png`,
}).trim().replaceAll("\n", "\n  ");
// GitHub Pages serves this for every missing URL, so its theme links are root-relative.
const notFound = fill(await readFile(resolve(theme, "404.html"), "utf8"), { active: "learn", theme: "/theme" })
  .replace("<!-- flatppl-theme:header -->", header.trim())
  .replace("<!-- flatppl-theme:footer -->", footer.trim());

// Extract the actual attachments, including generated examples and companion
// files. Index the printed text too, for names in the reference columns.
const sources = resolve(output, "sources");
await mkdir(sources, { recursive: true });
for (const id of sheets) {
  const pdf = resolve(root, "build/cheatsheets", `${id}.pdf`);
  const attachments = execFileSync("pdfdetach", ["-list", pdf], { encoding: "utf8" });
  const files = Array.from(attachments.matchAll(/^\d+: (.+)$/gm), m => m[1])
    .filter(file => file !== "EXAMPLE-LICENSE.txt");
  execFileSync("pdfdetach", ["-saveall", pdf], { cwd: sources });
  const printed = execFileSync("pdftotext", ["-raw", pdf, "-"], { encoding: "utf8" });
  const code = new Map();
  for (const file of files) code.set(file, await readFile(resolve(sources, file), "utf8"));
  const text = [printed, ...code.values()].join(" ");
  const keywords = [...new Set(text.toLowerCase().match(/[\p{L}_][\p{L}\d_]+/gu))].join(" ");
  const calls = [...new Set(Array.from(text.matchAll(/\b([a-z_]\w*)\.?\(/gi), m => m[1].toLowerCase()))].join(" ");
  Object.assign(metadata.get(id), { code, keywords, calls });
}

function renderCard(id, topic) {
  const { title, description, code, keywords, calls } = metadata.get(id);
  const [section, target, aliases = ""] = references[id];
  const label = escape(title);
  const model = id === "cli" ? "score.flatppl" : `${id}.flatppl`;
  if (target && !code.has(model)) throw new Error(`Missing Playground source: ${model}`);
  const remote = target && code.get(model).includes("load_module(");
  const play = target ? `<a class="open-model" href="https://live.flatppl.org/#/files/learn/${model}?target=${target}" aria-label="Open in Playground · ${label}">Open in Playground</a>` : "";
  const files = [...code.keys()];
  const download = (file, text) => `<a href="sources/${encodeURIComponent(file)}" download aria-label="${escape(text)} · Download ${escape(file)}">${escape(text)}</a>`;
  const source = files.length === 1 ? download(files[0], "Source")
    : `<details><summary aria-label="Sources for ${label}">Sources</summary>${files.map(file => download(file, file)).join("")}</details>`;
  const loading = topics[0].sheets.slice(0, 4).includes(id) ? "eager" : "lazy";
  return `<li data-search="${escape([topic, id, title, description, aliases, keywords].join(" ").toLowerCase())}" data-calls="${calls}">
  <a class="sheet-card" href="pdf/${id}.pdf" aria-labelledby="title-${id} format-${id}" aria-describedby="description-${id}">
    <div class="sheet-preview">
      <img src="previews/${id}.jpg" width="720" height="510" loading="${loading}" decoding="async" alt="">
    </div>
    <div class="sheet-caption">
      <div class="sheet-label">
        <h3 id="title-${id}">${label}</h3>
        <span class="sheet-format" id="format-${id}">PDF</span>
      </div>
      <p id="description-${id}">${escape(description)}.</p>
      ${remote ? "<p>Playground asks before loading remote modules.</p>" : ""}
    </div>
  </a>
  <div class="sheet-actions">
    ${play}
    <a href="https://spec.flatppl.org/#${section}" aria-label="Specification for ${label}">Spec</a>
    ${source}
  </div>
</li>`;
}

const sections = topics.map(topic => `<section class="topic" aria-labelledby="${topic.id}">
  <div class="topic-heading"><h2 id="${topic.id}">${topic.title}</h2></div>
  <ul class="sheet-grid">
    ${topic.sheets.map(id => renderCard(id, topic.title)).join("\n")}
  </ul>
</section>`).join("\n");

const page = `<!doctype html>
<html lang="en" data-fp-active="learn">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Cheatsheets · FlatPPL</title>
  ${headMeta}
  <link rel="icon" href="theme/assets/favicon.svg" type="image/svg+xml">
  <link rel="stylesheet" href="theme/tokens.css">
  <link rel="stylesheet" href="theme/components.css">
  <link rel="stylesheet" href="theme/shell.css">
  <link rel="stylesheet" href="gallery.css?v=${stylesheetRevision}">
  <script src="theme/shell.js"></script>
  <script defer src="search.js"></script>
</head>
<body class="fp-reading">
${header}
<nav id="topics" class="fp-contents topic-nav" data-fp-sections aria-label="Cheatsheet topics">
  <ul class="fp-contents-list">${topics.map(({ id, title }) => `<li><a href="#${id}">${title}</a></li>`).join("")}</ul>
</nav>
<main id="main-content" tabindex="-1">
  <div class="gallery-intro">
    <h1>Cheatsheets</h1>
    <p>${description}</p>
    <div class="sheet-search" role="search" hidden>
      <input type="search" aria-label="Search cheatsheets" placeholder="Search by topic, function or distribution">
      <button class="fp-btn" type="button" hidden>Clear</button>
      <output aria-live="polite"></output>
    </div>
  </div>
  ${sections}
  <p class="source-license"><a href="sources/EXAMPLE-LICENSE.txt">Example source license and credits</a></p>
</main>
${footer}
</body>
</html>
`;

await mkdir(resolve(output, "theme/assets"), { recursive: true });
await mkdir(resolve(output, "pdf"), { recursive: true });
await mkdir(resolve(output, "previews"), { recursive: true });
for (const file of [
  "tokens.css", "components.css", "shell.css", "shell.js", "assets/logo.svg", "assets/favicon.svg",
  "assets/favicon.ico", "assets/apple-touch-icon.png", "assets/og-image.png", "LICENSE.md", "LICENSES",
]) {
  await cp(resolve(theme, file), resolve(output, "theme", file), { recursive: true });
}
await writeFile(resolve(output, "gallery.css"), stylesheet);
await cp(resolve(import.meta.dirname, "search.js"), resolve(output, "search.js"));
for (const id of sheets) {
  const pdf = resolve(root, "build/cheatsheets", `${id}.pdf`);
  await cp(pdf, resolve(output, "pdf", `${id}.pdf`));
  execFileSync("pdftoppm", [
    "-singlefile", "-scale-to", "720", "-jpeg", "-jpegopt", "quality=85,optimize=y",
    pdf, resolve(output, "previews", id),
  ], { stdio: "inherit" });
}
await writeFile(resolve(output, "index.html"), page);
await writeFile(resolve(output, "404.html"), notFound);
await writeFile(resolve(output, "robots.txt"), `User-agent: *\nAllow: /\nSitemap: ${origin}/sitemap.xml\n`);
await writeFile(resolve(output, "sitemap.xml"), `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  <url><loc>${origin}/</loc></url>
</urlset>
`);
console.log(`Built ${sheets.length} sheets in ${output}.`);
