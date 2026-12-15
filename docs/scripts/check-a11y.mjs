// SPDX-FileCopyrightText: 2026 The TalkOver contributors
// SPDX-License-Identifier: Apache-2.0
// Serves the built site from dist/, runs axe in Chrome on every page, and exits 1 on any violation.
import { createServer } from 'node:http';
import { readdir, readFile, stat } from 'node:fs/promises';
import { constants } from 'node:os';
import { extname, join, resolve, sep } from 'node:path';
import { fileURLToPath } from 'node:url';
import { chromium } from 'playwright-core';
import { AxeBuilder } from '@axe-core/playwright';

const dist = resolve(fileURLToPath(new URL('../dist', import.meta.url)));
const base = '/talkover/';
// WCAG 2.2 A and AA; axe-core has no wcag22a tag, as no rule tests a new 2.2 A criterion.
const tags = ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa'];
const types = {
  '.html': 'text/html; charset=utf-8',
  '.css': 'text/css',
  '.js': 'text/javascript',
  '.mjs': 'text/javascript',
  '.json': 'application/json',
  '.svg': 'image/svg+xml',
  '.png': 'image/png',
  '.webp': 'image/webp',
  '.woff2': 'font/woff2',
  '.wasm': 'application/wasm',
  '.xml': 'application/xml',
};

let server;
let browser;

async function stop() {
  await browser?.close().catch(() => {});
  server?.closeAllConnections();
  server?.close();
}

for (const signal of ['SIGINT', 'SIGTERM', 'SIGHUP']) {
  process.on(signal, async () => {
    await stop();
    process.exit(128 + constants.signals[signal]);
  });
}

async function send(response, file, status = 200) {
  const body = await readFile(file);
  response.writeHead(status, { 'content-type': types[extname(file)] ?? 'application/octet-stream' });
  response.end(body);
}

async function handle(request, response) {
  const path = decodeURIComponent(new URL(request.url, 'http://localhost').pathname);
  let file = path.startsWith(base) ? join(dist, path.slice(base.length)) : null;
  if (file && file !== dist && !file.startsWith(dist + sep)) file = null;
  if (file && (await stat(file).catch(() => null))?.isDirectory()) file = join(file, 'index.html');
  try {
    await send(response, file ?? join(dist, '404.html'), file ? 200 : 404);
  } catch {
    await send(response, join(dist, '404.html'), 404).catch(() => response.writeHead(404).end());
  }
}

async function main() {
  if (!(await stat(join(dist, 'index.html')).catch(() => null))) {
    console.error('No built site in dist/. Run `npm run build` first.');
    return 1;
  }
  const pages = (await readdir(dist, { recursive: true }))
    .filter((file) => file.endsWith('.html'))
    .map((file) => file.split(sep).join('/').replace(/(^|\/)index\.html$/, '$1'))
    .sort();

  server = createServer((request, response) => {
    handle(request, response).catch(() => response.writeHead(500).end());
  });
  await new Promise((done) => server.listen(0, '127.0.0.1', done));
  const origin = `http://127.0.0.1:${server.address().port}`;
  browser = await chromium.launch({ channel: 'chrome' });
  const context = await browser.newContext();

  let total = 0;
  for (const page of pages) {
    const tab = await context.newPage();
    const response = await tab.goto(origin + base + page);
    const loaded = response && (response.ok() || page === '404.html');
    const { violations } = loaded
      ? await new AxeBuilder({ page: tab }).withTags(tags).analyze()
      : { violations: [{ id: 'not-loaded', impact: 'critical', help: `HTTP ${response?.status()}`, nodes: [] }] };
    await tab.close();
    total += violations.length;
    console.log(`${base}${page}  ${violations.length} violations`);
    for (const violation of violations) {
      console.log(`  ${violation.id} (${violation.impact}): ${violation.help}`);
      for (const node of violation.nodes) console.log(`    ${node.target.join(' ')}`);
    }
  }
  console.log(`${pages.length} pages, ${total} violations (axe tags: ${tags.join(', ')})`);
  return total ? 1 : 0;
}

let code = 1;
try {
  code = await main();
} catch (error) {
  console.error(error);
} finally {
  await stop();
}
process.exit(code);
