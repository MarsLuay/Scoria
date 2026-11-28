// Search over canvases (Parity gate day 1, D14): what of a `.canvas` the
// Search pane matches, the text its match rows show, how a canvas adds to
// the result count, and what `file:`, `path:`, `line:`, `section:`, `tag:`,
// a regex and Match case do with one.
//
// Fixtures: `Board.canvas` with three text cards (one of several lines, a
// heading and a tag), a group with a label, a file card, a link card and a
// labelled edge, all saying `needle`; `Needle board.canvas` whose name alone
// matches; `Empty.canvas` (`{}`); `Plain.md`, a note to compare with.
//
//   s00  context: version
//   s01  one query after another; for each: the count text, every row's
//        title, flair and match rows, and the result DOM's own fields (the
//        text the matches were found in and their ranges)
//
// ONLY_STEPS=<regex> narrows the run. Phases: fixtures | run
import fs from 'node:fs';
import path from 'node:path';
import { connect, sleep } from './cdp.mjs';

const phase = process.argv[2];
const VAULT = process.env.VAULT;
const RESULTS = process.env.RESULTS;
const ONLY = process.env.ONLY_STEPS ? new RegExp(process.env.ONLY_STEPS) : null;
if (!VAULT || !RESULTS) { console.error('VAULT and RESULTS env vars are required'); process.exit(2); }
if (!['fixtures', 'run'].includes(phase)) { console.error('phase must be fixtures|run'); process.exit(2); }
const vp = (rel) => path.join(VAULT, rel);

const BOARD = {
  nodes: [
    { id: 'a1', type: 'text', text: 'First needle card.\n\nSecond line with needle and needle.\n\n## Heading needle\n\nUnder the heading #cardtag', x: 0, y: 0, width: 300, height: 200 },
    { id: 'a2', type: 'text', text: 'card two, nothing', x: 400, y: 0, width: 250, height: 60 },
    { id: 'a3', type: 'text', text: 'third Needle card', x: 0, y: 300, width: 250, height: 60 },
    { id: 'g1', type: 'group', label: 'needle group', x: -50, y: -50, width: 800, height: 500 },
    { id: 'f1', type: 'file', file: 'Plain.md', x: 800, y: 0, width: 250, height: 60 },
    { id: 'l1', type: 'link', url: 'https://example.com/needle', x: 800, y: 300, width: 250, height: 60 },
  ],
  edges: [{ id: 'e1', fromNode: 'a1', fromSide: 'bottom', toNode: 'a3', toSide: 'top', label: 'needle edge' }],
};
const FILES = {
  'Plain.md': 'A needle in a note.\n',
  'Board.canvas': JSON.stringify(BOARD, null, '\t'),
  'Needle board.canvas': JSON.stringify({ nodes: [{ id: 'b1', type: 'text', text: 'nothing here', x: 0, y: 0, width: 250, height: 60 }], edges: [] }, null, '\t'),
  'Empty.canvas': '{}',
};

if (phase === 'fixtures') {
  for (const [rel, text] of Object.entries(FILES)) {
    fs.mkdirSync(path.dirname(vp(rel)), { recursive: true });
    fs.writeFileSync(vp(rel), text);
  }
  process.exit(0);
}

const T0 = Date.now();
const all = (() => { try { return JSON.parse(fs.readFileSync(RESULTS, 'utf8')); } catch { return {}; } })();
const out = { startedAt: new Date().toISOString(), steps: {}, order: [] };
all[phase] = out;
const save = () => { out.elapsedMs = Date.now() - T0; fs.writeFileSync(RESULTS, JSON.stringify(all, null, 1)); };
save();

async function step(name, fn, ms = 300000) {
  if (ONLY && !ONLY.test(name)) return null;
  out.order.push(name);
  const t = Date.now();
  let timer;
  const timeout = new Promise((_, rej) => { timer = setTimeout(() => rej(new Error('step timeout')), ms); });
  try { const v = await Promise.race([fn(), timeout]); out.steps[name] = { ok: true, ms: Date.now() - t, ...(v && typeof v === 'object' ? v : { value: v }) }; }
  catch (e) { out.steps[name] = { ok: false, ms: Date.now() - t, error: String(e && e.stack ? e.stack : e) }; }
  finally { clearTimeout(timer); }
  save();
  console.error(`[canvas-search] ${name}: ${out.steps[name].ok ? 'ok' : 'FAILED ' + out.steps[name].error.split('\n')[0]}`);
  return out.steps[name];
}

const c = await connect();
const want = VAULT.replace(/\/+$/, '');
const got = (await c.vaultPath()).replace(/\/+$/, '');
if (got !== want) { console.error(`wrong vault: ${got}`); process.exit(3); }

const VIEW = `
  const leaf = app.workspace.getLeavesOfType('search')[0];
  if (leaf && leaf.isDeferred && typeof leaf.loadIfDeferred === 'function') { try { await leaf.loadIfDeferred(); } catch (e) {} }
  const v = leaf && leaf.view; if (!v) throw new Error('no search view');
  const dom = v.dom;`;

// Runs `q` with Match case `caseOn`, waits until the view is idle, and reads
// the rows (expanded) and the result DOM's own fields.
const run = (q, caseOn) => c.evaluate(`
  app.workspace.detachLeavesOfType('markdown');
  app.internalPlugins.getPluginById('global-search').instance.openGlobalSearch(${JSON.stringify(q)});
  ${VIEW}
  v.setMatchingCase && v.setMatchingCase(${caseOn ? 'true' : 'false'});
  if (v.matchingCase !== undefined && v.matchingCase !== ${caseOn ? 'true' : 'false'}) { v.matchingCase = ${caseOn ? 'true' : 'false'}; }
  v.setCollapseAll && v.setCollapseAll(false);
  v.startSearch && v.startSearch();
  for (let i = 0; i < 60; i++) { await new Promise(r => setTimeout(r, 150)); if (!dom.working) break; }
  await new Promise(r => setTimeout(r, 1200));
  const byEl = new Map(); const internals = [];
  dom.resultDomLookup.forEach((d, f) => {
    byEl.set(d.el, f.path);
    let result = null; try { result = JSON.parse(JSON.stringify(d.result)); } catch (e) { result = 'unserialisable'; }
    internals.push({ path: f.path, keys: Object.keys(d), content: typeof d.content === 'string' ? d.content : null, result,
      vChildren: (() => { try { const vc = d.vChildren; const arr = (vc && (vc.children || vc._children)) || []; return Array.from(arr).map(m => ({ start: m.start, end: m.end, matches: m.matches, text: m.el ? m.el.textContent : null, cls: m.el ? m.el.className : null })); } catch (e) { return 'err ' + e.message; } })() });
  });
  const rows = Array.from(v.containerEl.querySelectorAll('.search-result')).map(el => {
    const title = el.querySelector('.search-result-file-title');
    const inner = title && title.querySelector('.tree-item-inner');
    const flair = title && title.querySelector('.tree-item-flair');
    const titleMarks = inner ? Array.from(inner.querySelectorAll('.search-result-file-matched-text')).map(m => m.textContent) : [];
    const matches = Array.from(el.querySelectorAll('.search-result-file-match')).map(m => ({
      text: m.textContent, marks: Array.from(m.querySelectorAll('.search-result-file-matched-text')).map(x => x.textContent) }));
    return { title: inner ? inner.textContent : null, titleMarks, flair: flair ? flair.textContent.trim() : null, path: byEl.get(el) || null, matches };
  });
  const countEl = v.containerEl.querySelector('.search-results-result-count');
  const empty = v.containerEl.querySelector('.search-empty-state');
  return { query: ${JSON.stringify(q)}, matchingCase: v.matchingCase, count: countEl ? countEl.textContent.trim() : null,
    empty: empty ? empty.textContent.trim() : null, rows, internals };`);

await step('s00-context', async () => c.evaluate(`
  return { version: (window.electron && electron.ipcRenderer.sendSync('version')) || null, apiVersion: (window.require ? require('obsidian').apiVersion : null),
    files: app.vault.getFiles().map(f => f.path).sort() };`));

const QUERIES = [
  ['needle', false],
  ['Needle', true],
  ['"second line"', false],
  ['card', false],
  ['line:(second needle)', false],
  ['section:(heading needle)', false],
  ['block:(needle card)', false],
  ['/need\\w+/', false],
  ['tag:#cardtag', false],
  ['#cardtag', false],
  ['file:board', false],
  ['file:needle', false],
  ['path:board', false],
  ['example.com', false],
  ['edge', false],
  ['group', false],
  ['Plain', false],
  ['nodes', false],
  ['a1', false],
  // across cards: is a query evaluated per card, or over the canvas whole?
  ['needle two', false],
  ['needle OR two', false],
  ['-needle', false],
  ['nothing -needle', false],
  ['file:board two', false],
  ['task:needle', false],
];
await step('s01-queries', async () => {
  const r = {};
  for (const [q, cs] of QUERIES) {
    try { r[(cs ? 'case:' : '') + q] = await run(q, cs); } catch (e) { r[(cs ? 'case:' : '') + q] = { error: String(e) }; }
    save();
  }
  return { queries: r };
});

c.close();
process.exit(0);
