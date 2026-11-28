#!/usr/bin/env node
/**
 * Local preview server for worksheets/.
 *
 * Usage (from repo root):
 *   node tools/worksheets/serve.mjs
 *
 * Opens http://localhost:4173 with an index of every worksheet folder.
 */
import fs from "node:fs";
import http from "node:http";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { execFile } from "node:child_process";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "../..");
const WORKSHEETS = path.join(ROOT, "worksheets");
const PORT = Number(process.env.WORKSHEETS_PORT || 4173);
const HOST = "127.0.0.1";

const MIME = {
  ".html": "text/html; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".js": "text/javascript; charset=utf-8",
  ".mjs": "text/javascript; charset=utf-8",
  ".json": "application/json; charset=utf-8",
  ".png": "image/png",
  ".svg": "image/svg+xml",
  ".md": "text/markdown; charset=utf-8",
};

function listWorksheets() {
  if (!fs.existsSync(WORKSHEETS)) return [];
  return fs
    .readdirSync(WORKSHEETS, { withFileTypes: true })
    .filter((d) => d.isDirectory() && !d.name.startsWith("."))
    .map((d) => {
      const dir = path.join(WORKSHEETS, d.name);
      const practice = fs.existsSync(path.join(dir, "practice.html"));
      const answers = fs.existsSync(path.join(dir, "answers.html"));
      return {
        id: d.name,
        title: d.name
          .split("-")
          .map((w) => w.charAt(0).toUpperCase() + w.slice(1))
          .join(" "),
        practice,
        answers,
      };
    })
    .filter((w) => w.practice || w.answers)
    .sort((a, b) => a.id.localeCompare(b.id));
}

function indexHtml() {
  const sheets = listWorksheets();
  const items =
    sheets.length === 0
      ? `<p class="empty">No worksheets yet. Run a generator, e.g. <code>node tools/worksheets/generate_noun_sheets.mjs</code></p>`
      : sheets
          .map((w) => {
            const links = [];
            if (w.practice) {
              links.push(
                `<a href="/${w.id}/practice.html">Practice</a>`
              );
            }
            if (w.answers) {
              links.push(`<a href="/${w.id}/answers.html">Answer key</a>`);
            }
            return `<li>
              <strong>${escapeHtml(w.title)}</strong>
              <span class="id">${escapeHtml(w.id)}</span>
              <div class="links">${links.join(" · ")}</div>
            </li>`;
          })
          .join("\n");

  return `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>GermanApp Worksheets</title>
  <style>
    :root { color-scheme: light dark; }
    body {
      font-family: system-ui, -apple-system, sans-serif;
      max-width: 40rem;
      margin: 2rem auto;
      padding: 0 1.25rem;
      line-height: 1.45;
    }
    h1 { font-size: 1.4rem; margin-bottom: 0.25rem; }
    .hint { color: #666; font-size: 0.9rem; margin-bottom: 1.5rem; }
    ul { list-style: none; padding: 0; margin: 0; }
    li {
      padding: 0.85rem 0;
      border-bottom: 1px solid color-mix(in srgb, CanvasText 12%, transparent);
    }
    .id { display: block; font-size: 0.75rem; color: #888; margin-top: 0.15rem; }
    .links { margin-top: 0.35rem; }
    a { color: #0b57d0; }
    code { font-size: 0.85em; }
    .empty { color: #666; }
  </style>
</head>
<body>
  <h1>Worksheets</h1>
  <p class="hint">Local preview — open a sheet, then use the browser Print dialog for PDF. Server: <code>http://${HOST}:${PORT}</code></p>
  <ul>
${items}
  </ul>
</body>
</html>`;
}

function escapeHtml(s) {
  return String(s)
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

function safeJoin(root, urlPath) {
  const decoded = decodeURIComponent(urlPath.split("?")[0]);
  const cleaned = path.normalize(decoded).replace(/^(\.\.[/\\])+/, "");
  const full = path.join(root, cleaned);
  if (!full.startsWith(root)) return null;
  return full;
}

function send(res, status, body, type) {
  res.writeHead(status, {
    "Content-Type": type,
    "Cache-Control": "no-store",
  });
  res.end(body);
}

const server = http.createServer((req, res) => {
  const url = req.url || "/";
  if (url === "/" || url === "/index.html") {
    send(res, 200, indexHtml(), "text/html; charset=utf-8");
    return;
  }

  const filePath = safeJoin(WORKSHEETS, url);
  if (!filePath) {
    send(res, 403, "Forbidden", "text/plain; charset=utf-8");
    return;
  }

  fs.stat(filePath, (err, stat) => {
    if (err || !stat.isFile()) {
      send(res, 404, "Not found", "text/plain; charset=utf-8");
      return;
    }
    const ext = path.extname(filePath).toLowerCase();
    const type = MIME[ext] || "application/octet-stream";
    fs.readFile(filePath, (readErr, data) => {
      if (readErr) {
        send(res, 500, "Error", "text/plain; charset=utf-8");
        return;
      }
      send(res, 200, data, type);
    });
  });
});

server.listen(PORT, HOST, () => {
  const url = `http://${HOST}:${PORT}/`;
  console.log(`Worksheets preview: ${url}`);
  console.log("Press Ctrl+C to stop.");

  const openCmd =
    process.platform === "darwin"
      ? "open"
      : process.platform === "win32"
        ? "cmd"
        : "xdg-open";
  const args =
    process.platform === "win32" ? ["/c", "start", "", url] : [url];
  execFile(openCmd, args, () => {});
});
