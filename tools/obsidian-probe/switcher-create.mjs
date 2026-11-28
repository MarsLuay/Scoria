// The quick switcher's Shift+Enter on a name that already exists (Parity
// gate day 1, D13): Obsidian made `Gate D1 Obsidian switched 2.md` for one
// existing name and `Untitled.md` for another, so this reads what it creates
// and opens for each kind of collision, and the notices it raises.
//
// Fixtures: `Alpha.md`, `Gamma.md` and `Gamma 1.md`, `Tech.md` and
// `Tech Stack.md`, `Sub/Alpha.md`, `Two 2.md`.
//
//   s00  context
//   s01  for each query (`Alp` first: a match that is not the name, the
//        control that Shift is held): Ctrl+O, type it, Shift+Enter; the files created,
//        the file then active, the notices, whether the modal stayed open
//
// Phases: fixtures | run
import fs from 'node:fs';
import path from 'node:path';
import { connect, sleep } from './cdp.mjs';

const phase = process.argv[2];
const VAULT = process.env.VAULT;
const RESULTS = process.env.RESULTS;
if (!VAULT || !RESULTS) { console.error('VAULT and RESULTS env vars are required'); process.exit(2); }
const vp = (rel) => path.join(VAULT, rel);
const FILES = {
  'Alpha.md': 'alpha\n',
  'Gamma.md': 'gamma\n',
  'Gamma 1.md': 'gamma one\n',
  'Tech.md': 'tech\n',
  'Tech Stack.md': 'stack\n',
  'Sub/Alpha.md': 'sub alpha\n',
  'Two 2.md': 'two two\n',
};
if (phase === 'fixtures') {
  for (const [rel, text] of Object.entries(FILES)) {
    fs.mkdirSync(path.dirname(vp(rel)), { recursive: true });
    fs.writeFileSync(vp(rel), text);
  }
  process.exit(0);
}

const all = (() => { try { return JSON.parse(fs.readFileSync(RESULTS, 'utf8')); } catch { return {}; } })();
const out = { startedAt: new Date().toISOString(), steps: {} };
all[phase] = out;
const save = () => fs.writeFileSync(RESULTS, JSON.stringify(all, null, 1));

const c = await connect();
const files = () => c.evaluate(`return app.vault.getFiles().map(f => f.path).sort();`);

out.steps.s00 = await c.evaluate(`return { newFileLocation: app.vault.getConfig('newFileLocation') ?? null, files: app.vault.getFiles().map(f => f.path).sort() };`);
save();

const QUERIES = ['Alp', 'Alpha', 'Alpha', 'alpha', 'Gamma', 'Tech', 'Sub/Alpha', 'Two 2', 'Brand new', 'Brand new'];
const runs = [];
for (const q of QUERIES) {
  const r = { query: q };
  try {
    await c.evaluate(`document.querySelectorAll('.notice').forEach(n => n.remove()); app.workspace.detachLeavesOfType('markdown'); return true;`);
    const before = await files();
    await c.evaluate(`app.commands.executeCommandById('switcher:open'); return true;`);
    await sleep(600);
    await c.typeText(q);
    await sleep(600);
    r.rows = await c.evaluate(`return [...document.querySelectorAll('.prompt .suggestion-item')].map(e => e.textContent.trim());`);
    await c.pressKey('Enter', { shift: true });
    await sleep(1500);
    const after = await files();
    r.created = after.filter((f) => !before.includes(f));
    r.active = await c.evaluate(`const f = app.workspace.getActiveFile(); return f ? f.path : null;`);
    r.notices = await c.evaluate(`return [...document.querySelectorAll('.notice')].map(n => n.textContent.trim());`);
    r.modalOpen = await c.evaluate(`return !!document.querySelector('.modal-container .prompt');`);
    if (r.modalOpen) { await c.pressKey('Escape'); await sleep(300); }
  } catch (e) { r.error = String(e); }
  runs.push(r);
  out.steps.s01 = { runs };
  save();
  console.error(`[switcher-create] ${q}: ${JSON.stringify(r.created)} active=${r.active}`);
}
c.close();
process.exit(0);
