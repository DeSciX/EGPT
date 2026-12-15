// The librarian persona: assets/system_instructions.md is the render of templates/assets/system_instructions.md.tmpl,
// its data sections come from the site data, and it names nothing private.
//
//   node --test scripts/test/librarian-persona.test.js
'use strict';
const test = require('node:test');
const assert = require('node:assert');
const fs = require('fs');
const os = require('os');
const path = require('path');
const persona = require('../lib/librarian-persona');
const V = require('../lib/viewer-address');
const { FOLDER } = require('../../site-src/site-assets/address.js');

const ROOT = path.resolve(__dirname, '..', '..');
const TEMPLATE = path.join(ROOT, 'templates', 'assets', 'system_instructions.md.tmpl');
const RENDERED = path.join(ROOT, 'assets', 'system_instructions.md');
const read = f => fs.readFileSync(f, 'utf8');

// What a public persona may not carry: a private repository, an owner's or the author's private name, a local path.
const PRIVATE = [
  [/eabadir\//, 'a private GitHub home (eabadir/…)'],
  [/\bUnkamon\b/, 'the private Unkamon repository'],
  [/EGPT-research|egpt_research/, 'the private research repository'],
  [/\b(?:godsworld|egpt-frqtl|DeSciXCore|daita-beast|egpt-site-theme|daita-economy)-dev\b/, 'a private twin repository'],
  [/\bCEO\b/, 'a CEO reference'],
  [/\bSam\b/, 'a private first name'],
  [/\/Users\/|\/home\/|file:\/\/|(?:^|\s)~\//m, 'a local path'],
];
const privateHits = text => PRIVATE.filter(([re]) => re.test(text)).map(([, what]) => what);

test('the committed persona is the render of its template, byte for byte', () => {
  const tmpl = read(TEMPLATE);
  const tokens = [...tmpl.matchAll(/\{\{\s*([A-Z0-9_]+)\s*\}\}/g)].map(m => m[1]);
  // Only persona placeholders: then persona.fill IS what scripts/render.mjs does to this template.
  assert.deepStrictEqual(tokens.filter(t => !persona.PLACEHOLDERS.includes(t)), []);
  assert.strictEqual(persona.fill(tmpl, ROOT), read(RENDERED),
    'assets/system_instructions.md is stale or hand-edited: run DESCIX_ORIGIN=https://descix.net node scripts/render.mjs');
});

test('every placeholder the module fills is used by the template, and every cross-reference names a section', () => {
  const tmpl = read(TEMPLATE);
  for (const k of persona.PLACEHOLDERS) assert.ok(tmpl.includes(`{{${k}}}`), `template never uses {{${k}}}`);
  const headings = new Set(tmpl.split('\n'));
  for (const [list, heads] of Object.entries(persona.SEE_ALSO))
    for (const h of heads) assert.ok(headings.has(h), `SEE_ALSO.${list} names "${h}", which is not a heading of the persona`);
});

test('the persona names no private repository, no CEO, no private name and no local path', () => {
  assert.deepStrictEqual(privateHits(read(RENDERED)), []);
  assert.deepStrictEqual(privateHits(read(TEMPLATE)), []);
});

test('negative control: the hygiene check catches each kind it lists', () => {
  for (const s of ['see eabadir/x', 'in Unkamon', 'EGPT-research', 'godsworld-dev', 'the CEO said', 'ask Sam',
    'open /Users/x/y', 'file:///tmp/a', 'read ~/notes'])
    assert.ok(privateHits(s).length, `not caught: ${s}`);
});

// A copy of exactly the files the persona reads, so a fixture edit cannot touch the repository.
function fixtureRoot() {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'librarian-persona-'));
  const copy = rel => {
    fs.mkdirSync(path.dirname(path.join(dir, rel)), { recursive: true });
    fs.copyFileSync(path.join(ROOT, rel), path.join(dir, rel));
  };
  for (const rel of ['site-src/shelves.json', 'site-src/_meta.json', 'site-src/spine.json']) copy(rel);
  for (const f of fs.readdirSync(path.join(ROOT, 'site-src', 'issues'))) copy(`site-src/issues/${f}`);
  for (const issue of fs.readdirSync(path.join(ROOT, 'journal')))
    for (const f of fs.readdirSync(path.join(ROOT, 'journal', issue)).filter(f => f.endsWith('.md'))) copy(`journal/${issue}/${f}`);
  return dir;
}

test('negative control: a site-data edit changes the render, so the copy cannot drift from its owner', () => {
  const dir = fixtureRoot();
  try {
    const tmpl = read(TEMPLATE);
    assert.strictEqual(persona.fill(tmpl, dir), read(RENDERED), 'the fixture copy does not reproduce the persona');
    const shelvesFile = path.join(dir, 'site-src', 'shelves.json');
    const doc = JSON.parse(read(shelvesFile));
    doc.shelves.push({ id: 'x', title: 'A fourteenth shelf', line: 'Planted.', folders: ['16_X'] });
    fs.writeFileSync(shelvesFile, JSON.stringify(doc));
    const out = persona.fill(tmpl, dir);
    assert.notStrictEqual(out, read(RENDERED));
    assert.match(out, /The library is about fourteen subjects\./);
    assert.match(out, /^- A fourteenth shelf \(https:\/\/egpt\.descix\.net\/#shelf:x\) — "Planted\." Folder 16_X\.$/m);
  } finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
});

test('negative control: a missing field fails loud, naming the file and the field', () => {
  const dir = fixtureRoot();
  try {
    const metaFile = path.join(dir, 'site-src', '_meta.json');
    const meta = JSON.parse(read(metaFile));
    delete meta.modules[0].line;
    fs.writeFileSync(metaFile, JSON.stringify(meta));
    assert.throws(() => persona.fill(read(TEMPLATE), dir), /site-src\/_meta\.json module "guide" has no "line"/);
  } finally {
    fs.rmSync(dir, { recursive: true, force: true });
  }
});

// Every address the persona hands a reader lands: it resolves at HEAD (scripts/lib/viewer-address.js). An address with
// a <placeholder> is grammar the persona teaches, not a link; there must be some of each, or the check reads nothing.
test('every viewer address printed in the persona resolves at HEAD', () => {
  const found = V.extractAddresses(read(RENDERED)), lib = V.loadLibrary();
  const links = found.filter(a => !a.placeholder), grammar = found.filter(a => a.placeholder);
  assert.ok(links.length >= 5, `only ${links.length} addresses found in the persona`);
  assert.ok(grammar.length >= 1, 'no address grammar found in the persona');
  const bad = [];
  for (const a of links) try { V.resolve(a.address, lib); } catch (e) { bad.push(e.message); }
  assert.deepStrictEqual(bad, []);
});

// The paths the persona writes out in prose are what the librarian builds its addresses from, so each must be a whole
// path that resolves: a file path (one with an extension) anywhere in the prose, and every entry of THE KEY DOCUMENTS
// ("- <path> — …", spaces and all). A path carrying a <placeholder> is grammar, not a path.
// the top-level directories a prose path starts in: the viewer grammar's folders (site-src/site-assets/address.js FOLDER)
// and the journal
const DIR = `(?:journal|${FOLDER})`;
const PROSE_PATH_RE = new RegExp(`(?<![\\w/#.%<-])${DIR}\\/[^\\s,;()"'\`<>*]*\\.[A-Za-z0-9]{1,6}`, 'g');
function prosePaths(text) {
  const prose = text.replace(/https?:\/\/\S+/g, ' ');
  const out = new Set([...prose.matchAll(PROSE_PATH_RE)].map(m => m[0].replace(/[.:]+$/, '')));
  // an entry may name two documents ("- a.md and b.md — …"); a top-level folder alone ("- 04_ROTA/ — …", THE FOLDERS) is
  // a folder's name, not an address
  for (const m of prose.matchAll(new RegExp(`^- (${DIR}\\/[^\\n]*?) — `, 'gm')))
    for (const p of m[1].split(' and ')) if (!new RegExp(`^${DIR}\\/$`).test(p)) out.add(p);
  // pieces of a path joined with " / " are one (broken) path, never two
  for (const m of prose.matchAll(new RegExp(`${DIR}\\/[^\\s,;()"'\`<>*]*\\s+\\/\\s+[^\\s,;()"'\`<>*]+`, 'g'))) out.add(m[0].replace(/[.:]+$/, ''));
  return [...out].filter(p => !/<[^>]*>/.test(p));
}
function unresolvedPaths(text, lib) {
  const bad = [];
  for (const p of prosePaths(text)) try { V.resolve('#' + p.split(' ').join('%20'), lib); } catch (e) { bad.push(`${p}: ${e.message}`); }
  return bad;
}
test('every library path the persona writes out resolves at HEAD', () => {
  const paths = prosePaths(read(RENDERED));
  assert.ok(paths.length >= 40, `only ${paths.length} paths found in the persona`);
  assert.deepStrictEqual(unresolvedPaths(read(RENDERED), V.loadLibrary()), []);
});
test('negative control: a bare-filename path, a space-joined path and a folder without a README fail the path check', () => {
  const lib = V.loadLibrary();
  const planted = read(RENDERED) + '\nThe file is 08_LEAN/Tableau.lean, beside 09_DEBATE/course_materials/sessions/ / exchange_live_34.json.\n'
    + '- 10_PAPERS/Address_Is_The_Map/ — planted.\n';
  const bad = unresolvedPaths(planted, lib).join('\n');
  assert.match(bad, /no file 08_LEAN\/Tableau\.lean/);
  assert.match(bad, /no file 10_PAPERS\/Address_Is_The_Map\//);
  assert.match(bad, /exchange_live_34\.json/);
});

// The persona shows the librarian the form of an address by its own example: every address it prints sits inside a
// sentence, never alone on a line, after a label or a colon (a bulleted "- **Label:** …" included), or in bold.
function loneAddresses(text) {
  return V.extractAddresses(text).filter(a => !a.placeholder && V.placementMiss(text, a)).map(a => a.address);
}
test('every address the persona prints sits inside a sentence', () => {
  assert.deepStrictEqual(loneAddresses(read(RENDERED)), []);
});
test('negative control: an address alone on a line, after a label or in bold fails the sentence check', () => {
  const lone = 'https://egpt.descix.net/#URLS.md';
  for (const s of [`Here it is:\n${lone}\n`, `Viewer link: ${lone}`, `The record is **${lone}**`, `- **List:** Not held (${lone})`, `- **Where it is listed:** The list of works (${lone})`])
    assert.deepStrictEqual(loneAddresses(s), [lone], JSON.stringify(s));
  assert.deepStrictEqual(loneAddresses(`The list is URLS.md (${lone}).`), []);
});

test('negative control: a persona address the library does not hold fails the check', () => {
  const planted = read(RENDERED) + '\nRead it at https://egpt.descix.net/#04_ROTA/Planted_Not_Held.md now.\n';
  const lib = V.loadLibrary(), bad = [];
  for (const a of V.extractAddresses(planted).filter(x => !x.placeholder)) try { V.resolve(a.address, lib); } catch (e) { bad.push(e.message); }
  assert.ok(bad.some(m => /no file 04_ROTA\/Planted_Not_Held\.md/.test(m)), JSON.stringify(bad));
});
