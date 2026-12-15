// Build the showcase page from the manifest. Run: node /abs/path/build.mjs
// The manifest's sections and slots are the page. Each slot's state is computed (`src/slots.mjs`);
// every Lean declaration shown is cut from its source file by name; the port is copied beside the
// page unchanged. A declaration the prose cites that is not found fails the build, naming it. A
// declaration a slot names that is not found leaves the slot OPEN, with only the manifest's words.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { readAll, cut, report, R, JS, ROOT, WT, MANIFEST, RECORD } from './src/slots.mjs';
import crypto from 'node:crypto';
import { sections as sectionContent, INSTRUMENTS, instrument, KERNEL_SENTENCE } from './src/content.mjs';
import { frontHtml, backgroundHtml } from './src/front.mjs';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const SRC = path.join(HERE, 'src');
const OUT = path.join(HERE, 'dist');
const PAPER = `${WT}/content/Papers/Without_Attraction_There_Is_Nothing/Without_Attraction_There_Is_Nothing.tex`;
const PLAYBOOK = `${R}/PLAYBOOK.md`;

const all = await readAll();
const { manifest, record, laws, port, slots, totals } = all;

// ---- text helpers
const esc = (s) => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
/** a line of the manifest or of a library document: escaped, `code` and **strong** kept */
const md = (s) => esc(s).replace(/`([^`]+)`/g, '<code>$1</code>').replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>');
const anchor = (id) => `slot-${id.replace(/[^A-Za-z0-9_-]/g, '-')}`;

// ---- Lean, cut from source
const cutsShown = [];
function leanBlock(d) {
  cutsShown.push(`${d.module}:${d.name}`);
  return `<details class="lean"><summary><code>${esc(d.name)}</code><span class="src">${esc(d.file)}, line ${d.line} · ${esc(d.kind)}</span></summary><pre>${esc(d.text)}</pre></details>`;
}
function mustCut(module, name) {
  const d = cut(module, name);
  if (!d.found) throw new Error(`the page cites the Lean declaration ${name} in Rosetta/${module}.lean: ${d.why}`);
  return d;
}
/** a name of the port, checked: the build fails when the port does not have it */
function portName(dotted) {
  let v = port;
  for (const part of dotted.split('.')) { v = v?.[part]; if (v === undefined) throw new Error(`the page names ${dotted} in the port, and the port does not export it`); }
  return dotted;
}

// ---- the documents quoted: each cut from its source, none retyped
function paperList() {
  const tex = fs.readFileSync(PAPER, 'utf8');
  const at = tex.indexOf('\\subsection*{A Blackbody Thought Experiment: The Blackbody Bus Station}');
  if (at < 0) throw new Error('the paper has no section "A Blackbody Thought Experiment: The Blackbody Bus Station"');
  const from = tex.indexOf('In summary:', at);
  const a = tex.indexOf('\\begin{itemize}', from), b = tex.indexOf('\\end{itemize}', a);
  if (from < 0 || a < 0 || b < 0) throw new Error('the paper\'s list of correspondences was not found');
  const items = tex.slice(a + '\\begin{itemize}'.length, b).split('\\item').map((s) => s.trim()).filter(Boolean).map((s) => {
    const m = /^\\textbf\{([^}]*)\}\s*([\s\S]*)$/.exec(s);
    if (!m) throw new Error(`an item of the paper's list is not of the form \\textbf{…} text: ${s.slice(0, 40)}`);
    if (/[\\{}$]/.test(m[1] + m[2])) throw new Error(`an item of the paper's list holds TeX this build does not set: ${s.slice(0, 60)}`);
    return `<li><strong>${esc(m[1])}</strong> ${esc(m[2].replace(/\s+/g, ' '))}</li>`;
  });
  if (!items.length) throw new Error('the paper\'s list of correspondences is empty');
  return `<ul>${items.join('')}</ul>`;
}
function mdTable(rows, cls = '') {
  const cells = (l) => l.replace(/^\|/, '').replace(/\|\s*$/, '').split('|').map((c) => c.trim());
  const body = rows.filter((l) => !/^\|\s*-+/.test(l));
  if (body.length < 2) throw new Error('a table cut from a library document has no rows');
  const [head, ...rest] = body.map(cells);
  return `<div class="tablebox"><table class="${cls}"><thead><tr>${head.map((c) => `<th>${md(c)}</th>`).join('')}</tr></thead><tbody>${rest.map((r) => `<tr>${r.map((c) => `<td>${md(c)}</td>`).join('')}</tr>`).join('')}</tbody></table></div>`;
}
function playbookTable() {
  const lines = fs.readFileSync(PLAYBOOK, 'utf8').split('\n');
  const at = lines.findIndex((l) => l.trim() === '## Starting from the equation');
  if (at < 0) throw new Error('PLAYBOOK.md has no section "Starting from the equation"');
  const a = lines.findIndex((l, i) => i > at && l.startsWith('|'));
  let b = a; while (lines[b]?.startsWith('|')) b++;
  if (!/^\| In the equation \| As types \| What it is \|/.test(lines[a] ?? '')) throw new Error('the playbook\'s table "In the equation / As types / What it is" was not found');
  return mdTable(lines.slice(a, b), 'wide');
}
function carryTable() {
  const lines = fs.readFileSync(path.join(R, 'Rosetta/Tests/CarryBit.lean'), 'utf8').split('\n');
  const a = lines.findIndex((l) => /^\| form \| Equiv \(the erasure\) \| part left off \|/.test(l));
  if (a < 0) throw new Error('Tests/CarryBit.lean has no table "form / Equiv (the erasure) / part left off"');
  let b = a; while (lines[b]?.startsWith('|')) b++;
  return mdTable(lines.slice(a, b).map((l) => l.replace(/\s*-\/\s*$/, '')), 'wide');
}

// ---- the kernel check: its files beside the page, every one the record's own bytes
const KC = record.kernelCheck;
if (!KC) throw new Error('RECORD.json has no `kernelCheck`: run sh tools/kernel_check.sh (after sh tools/build.sh) in the Rosetta folder');
const kcFiles = [KC.wasm, KC.glue, ...KC.exports, KC.control];
for (const f of kcFiles) {
  const p = path.join(HERE, f.file);
  if (!fs.existsSync(p)) throw new Error(`the kernel check's file ${f.file} is not in ${path.join(HERE, 'kernel')}: run sh tools/kernel_check.sh`);
  const sha = crypto.createHash('sha256').update(fs.readFileSync(p)).digest('hex');
  if (sha !== f.sha256) throw new Error(`${f.file} has sha256 ${sha}; RECORD.json kernelCheck says ${f.sha256}`);
}
const kcOne = KC.exports.find((e) => e.name === 'oneLaw'), kcWhole = KC.exports.find((e) => e.name === 'whole');
if (!kcOne || !kcWhole) throw new Error('RECORD.json kernelCheck lacks the `oneLaw` or the `whole` export');
const kcData = {
  wasm: KC.wasm.file,
  runs: {
    oneLaw: { file: kcOne.file, sha256: kcOne.sha256, title: `One law: ${kcOne.selection}` },
    whole: { file: kcWhole.file, sha256: kcWhole.sha256, title: `The whole library: ${kcWhole.selection}` },
    control: { file: KC.control.file, sha256: KC.control.sha256, title: `The falsified copy of the one-law export (${KC.control.kind} at ${KC.control.target})`, change: KC.control.change },
  },
};
const mb = (b) => `${(b / 1e6).toFixed(1)} MB`;
const kcExportRow = (e) => `<p class="record">${esc(e.name === 'whole' ? 'The whole library' : 'One law')} (${esc(e.selection)}): <code>${esc(e.file)}</code>, ${esc(e.bytes.toLocaleString('en-US'))} bytes, sha256 <code class="hash">${esc(e.sha256)}</code>; ${esc(e.declarationsChecked.toLocaleString('en-US'))} declarations checked natively in ${esc(e.nativeMs)} ms; axioms ${e.axioms.map((a) => `<code>${esc(a)}</code>`).join(', ')}.</p>`;
const kernelInstrument = `<figure class="instrument kernel" id="inst-kernel" data-kernel="${esc(JSON.stringify(kcData))}">
<figcaption>Check the proofs here</figcaption>
<p class="kc-what">${esc(KERNEL_SENTENCE)}</p>
<div class="controls"><div class="ctl kc-buttons" role="group" aria-label="Which export to check">
<button type="button" class="kc-main" data-run="oneLaw" disabled>Check one law (${mb(kcOne.bytes)})</button>
<button type="button" data-run="whole" disabled>Check the whole library (${mb(kcWhole.bytes)})</button>
<button type="button" data-run="control" disabled>Check the falsified copy</button>
</div></div>
<div class="kc-out" data-kc-out="oneLaw"></div><div class="kc-out" data-kc-out="whole"></div><div class="kc-out" data-kc-out="control"></div>
<p class="waiting" data-kc-wait>This instrument has not run. It needs the script files and the kernel folder that sit beside this page, served together with it.</p>
<details class="lean kc-record" open><summary>What is checked, from the compiler's record</summary>
<p class="record">From <code>RECORD.json</code> <code>kernelCheck</code>, written by <code>${esc(KC.script)}</code> on ${esc(KC.date)}: commit <code>${esc(KC.commit)}</code>; Lean ${esc(KC.lean.version)} (githash <code>${esc(KC.lean.githash)}</code>); exporter ${esc(KC.exporter.name)} ${esc(KC.exporter.version)} (commit <code>${esc(KC.exporter.commit)}</code>); checker ${esc(KC.checker.name)} ${esc(KC.checker.version)} (commit <code>${esc(KC.checker.commit)}</code>), axioms permitted: ${KC.checker.permittedAxioms.map((a) => `<code>${esc(a)}</code>`).join(', ')}, any other a hard error.</p>
<p class="record">The checker for this page: <code>${esc(KC.wasm.file)}</code>, ${esc(KC.wasm.bytes.toLocaleString('en-US'))} bytes, sha256 <code class="hash">${esc(KC.wasm.sha256)}</code>; its glue <code>${esc(KC.glue.file)}</code>, ${esc(KC.glue.bytes.toLocaleString('en-US'))} bytes, sha256 <code class="hash">${esc(KC.glue.sha256)}</code>.</p>
${kcExportRow(kcOne)}
${kcExportRow(kcWhole)}
<p class="record">The control: <code>${esc(KC.control.file)}</code>, ${esc(KC.control.bytes.toLocaleString('en-US'))} bytes, sha256 <code class="hash">${esc(KC.control.sha256)}</code>. ${esc(KC.control.change)}. Refused by the native checker: ${KC.control.refused ? 'yes' : 'NO'}, at <code>${esc(KC.control.declaration)}</code>.</p>
</details>
</figure>`;

const h = {
  kernel: kernelInstrument,
  lean: (module, name) => leanBlock(mustCut(module, name)),
  name: (module, name, shown) => { mustCut(module, name); return `<code>${esc(shown ?? name)}</code>`; },
  js: (dotted, shown) => { portName(dotted); return `<code>${esc(shown ?? dotted)}</code>`; },
  cite: (list, more) => `<div class="cite"><span>Rests on</span>${list.map(([m, n]) => leanBlock(mustCut(m, n))).join('')}${more ? `<p>${more}</p>` : ''}</div>`,
  paperList: paperList(),
  bridge: esc(manifest.front?.bridge ?? (() => { throw new Error('the manifest has no `front.bridge`'); })()),
  playbookTable: playbookTable(),
  carryTable: carryTable(),
};

// ---- the compiler's record, as RECORD.json gives it
const recordLine = `<p class="record">The compiler's record (<code>RECORD.json</code>, ${esc(record.date)}): ${esc(record.library)}, branch <code>${esc(record.branch)}</code>, commit <code>${esc(record.commit)}</code> (Lean at <code>${esc(record.leanCommit)}</code>); gate <code>${esc(record.gate)}</code> exit ${esc(record.gateExit)}; ${esc(record.declarationsAudited)} declarations audited; axioms allowed: ${record.axiomsAllowed.map((a) => `<code>${esc(a)}</code>`).join(', ')}; declarations outside those: ${esc(record.declarationsOutsideAllowed)}; <code>sorry</code>: ${esc(record.sorry)}. Recompiled by ${esc(record.recompiledBy)}.</p>`;

function checkRecord(s) {
  if (s.check.kind === 'js-conformance') return `<p class="record">The record (<code>RECORD.json</code>, ${esc(record.date)}): <code>${esc(record.jsTests.command)}</code>: ${esc(record.jsTests.tests)} tests, ${esc(record.jsTests.pass)} pass, ${esc(record.jsTests.fail)} fail. Run by ${esc(record.jsTests.runBy)}, at commit <code>${esc(record.commit)}</code>.</p>`;
  if (s.check.kind === 'web-copy') return `<p class="record">The record (<code>RECORD.json</code>, ${esc(record.date)}): the web copy, ${esc(record.webCopy.files)} files; ${esc(record.webCopy.declarationsAudited)} declarations audited; outside the allowed axioms: ${esc(record.webCopy.outsideAllowed)}. Gate <code>${esc(record.gate)}</code> exit ${esc(record.gateExit)}, at commit <code>${esc(record.commit)}</code>.</p>`;
  return `<p class="record">${esc(s.check.detail)}</p>`;
}

// ---- a slot, in its place
function namesList(s) {
  const li = [];
  for (const d of s.lean) li.push(`<li><span class="${d.found ? 'yes' : 'no'}">${d.found ? 'found' : 'not found'}</span><code>${esc(d.name)}</code><span class="why">${esc(d.file)}${d.found ? `, line ${d.line}` : `: ${esc(d.why)}`}</span></li>`);
  if (s.law) li.push(`<li><span class="${s.law.typed ? 'yes' : 'no'}">${s.law.typed ? 'found' : 'not found'}</span>the law <code>${esc(s.law.name)}</code><span class="why">in the typed line of the law check</span></li>`);
  for (const j of s.js) li.push(`<li><span class="${j.found ? 'yes' : 'no'}">${j.found ? 'found' : 'not found'}</span><code>${esc(j.name)}</code><span class="why">in the JavaScript port${j.found ? '' : `: ${esc(j.why)}`}</span></li>`);
  if (s.check) li.push(`<li><span class="${s.check.ok ? 'yes' : 'no'}">${s.check.ok ? 'met' : 'not met'}</span>the check <code>${esc(s.check.kind)}</code><span class="why">${esc(s.check.detail)}</span></li>`);
  return `<ul class="names">${li.join('')}</ul>`;
}
function slotBlock(s) {
  const m = s.slot;
  const head = `<div class="tag"><span class="state">${s.state}</span><span>${esc(m.id)}</span></div><h3>${md(m.title)}</h3><p class="plain">${md(m.plain)}</p><p class="need">${md(m.need)}</p>`;
  const accept = `<ul>${m.accept.map((a) => `<li>${md(a)}</li>`).join('')}</ul>`;
  if (s.state === 'OPEN') {
    return `<article class="slot OPEN" id="${anchor(m.id)}" aria-label="Open slot ${esc(m.id)}">${head}
${m.intended ? `<h4>Intended; not compiled</h4><p class="intended">${md(m.intended)}</p>` : ''}
<h4>The library must supply</h4>${namesList(s)}
<h4>Will be accepted when</h4>${accept}</article>`;
  }
  const body = [];
  if (s.lean.length) body.push(s.lean.map(leanBlock).join('\n'));
  if (s.law) body.push(`<p class="record">The law check (<code>${esc(path.relative(ROOT, laws.file))}</code>) lists <code>${esc(s.law.name)}</code> among its ${laws.typed.length} typed laws.</p>`);
  if (s.js.length) body.push(`<p class="record">The JavaScript port exports ${s.js.map((j) => `<code>${esc(j.name)}</code>`).join(', ')}.</p>`);
  body.push(s.check ? checkRecord(s) : recordLine);
  const acc = s.state === 'ACCEPTED'
    ? `<h4>Accepted at <code>${esc(m.acceptedAt)}</code>, against</h4>${accept}`
    : `<h4>Its acceptance lines (filled; not yet accepted)</h4>${accept}`;
  return `<article class="slot ${s.state}" id="${anchor(m.id)}" aria-label="${s.state === 'ACCEPTED' ? 'Accepted' : 'Filled'} slot ${esc(m.id)}">${head}\n${body.join('\n')}\n${acc}</article>`;
}

// ---- the sections, in the manifest's order, each slot in its place
const content = sectionContent(h);
const byId = Object.fromEntries(slots.map((s) => [s.slot.id, s]));
const sectionHtml = manifest.sections.map((sec, i) => {
  const items = content[sec.id];
  if (!items) throw new Error(`no content for the manifest's section ${sec.id}`);
  const want = slots.filter((s) => s.slot.section === sec.id).map((s) => s.slot.id);
  const have = items.filter((x) => typeof x !== 'string').map((x) => x.slot);
  if (want.join('|') !== have.join('|')) throw new Error(`section ${sec.id}: the page places the slots [${have.join(', ')}], the manifest has [${want.join(', ')}]`);
  return `<section id="${esc(sec.id)}"><h2><span class="n">${i + 1}</span>${md(sec.title)}</h2>\n${items.map((x) => (typeof x === 'string' ? x : slotBlock(byId[x.slot]))).join('\n')}\n</section>`;
});
for (const id of Object.keys(content)) if (!manifest.sections.some((s) => s.id === id)) throw new Error(`the page has content for a section the manifest does not have: ${id}`);
for (const s of slots) if (!manifest.sections.some((sec) => sec.id === s.slot.section)) throw new Error(`slot ${s.slot.id} names a section the manifest does not have`);

// ---- the top: the counts, the strip, the framework
const leanInPage = byId['web.lean']?.state !== 'OPEN';
if (!manifest.front) throw new Error('the manifest has no `front`');
const front = frontHtml({
  front: manifest.front, byId, anchor,
  instrument: instrument('inst-station', 'Try it · a budget and one bus', 'N p', true),
});
const top = `<header>
<p class="kicker">A private showcase · record of ${esc(record.date)}</p>
<h1>${esc(manifest.title)}</h1>
<!--front-start-->
${front.head}
<div class="status" id="status">
<p class="counts"><span><b>${totals.ACCEPTED}</b>accepted</span><span><b>${totals.FILLED}</b>filled</span><span><b>${totals.OPEN}</b>open</span><span>of ${slots.length} lines</span></p>
<div class="strip">${slots.map((s) => `<a class="${s.state}" href="#${anchor(s.slot.id)}" title="${s.state.toLowerCase()}: ${esc(s.slot.title)}" aria-label="${s.state.toLowerCase()}: ${esc(s.slot.title)}"></a>`).join('')}</div>
<p class="keyline">One mark for each line of <a href="#checklist">the checklist</a>: what must be shown, and how much of it is done.</p>
</div>
<nav class="tabs" role="tablist" aria-label="Views of this page">
<a role="tab" id="tab-paper" href="#paper" aria-controls="view-paper" aria-selected="true">The paper</a>
<a role="tab" id="tab-checklist" href="#checklist" aria-controls="view-checklist" aria-selected="false">The checklist</a>
<a role="tab" id="tab-acceptance" href="#acceptance" aria-controls="view-acceptance" aria-selected="false">The acceptance test</a>
<a role="tab" id="tab-background" href="#background" aria-controls="view-background" aria-selected="false">${esc(manifest.background.title)}</a>
</nav>
</header>`;
const paperLead = `${front.body}
<!--front-end-->
<div class="divider" id="in-full">
<h2 class="plainhead">The checklist, in full: what must be shown</h2>
<p>Each block below is one line of the checklist with the computer-checked statement, or with what is still to be built.</p>
<ol class="toc">${manifest.sections.map((s) => `<li><a href="#${esc(s.id)}">${md(s.title)}</a></li>`).join('')}<li><a href="#account">What is proved, what is evaluated</a></li></ol>
</div>`;

// ---- the checklist: one row for each slot, in the manifest's order, grouped by its sections.
// Only the manifest's words: the title, `plain`, `frame`; the state and the names are computed.
const COLS = ['No.', 'State', 'In plain terms', 'In the framework', 'Lean'];
let lineNo = 0;
const checklistRows = manifest.sections.map((sec) => {
  const rows = slots.filter((s) => s.slot.section === sec.id).map((s) => {
    const m = s.slot;
    for (const k of ['plain', 'frame']) if (typeof m[k] !== 'string' || m[k].trim() === '') throw new Error(`slot ${m.id} has no \`${k}\` in the manifest`);
    lineNo++;
    return `<tr class="line ${s.state}" data-slot="${esc(m.id)}"><td class="c-no" data-label="${COLS[0]}">${lineNo}</td><td class="c-state" data-label="${COLS[1]}"><span class="mark ${s.state}"></span>${s.state}</td><td class="c-plain" data-label="${COLS[2]}"><a class="line-title" href="#${anchor(m.id)}">${md(m.title)}</a><span class="line-text">${md(m.plain)}</span></td><td class="c-frame" data-label="${COLS[3]}">${md(m.frame)}</td><td class="c-lean" data-label="${COLS[4]}">${namesList(s)}</td></tr>`;
  });
  return `<tr class="group"><th colspan="${COLS.length}" scope="colgroup">${md(sec.title)}</th></tr>\n${rows.join('\n')}`;
});
if (lineNo !== slots.length) throw new Error(`the checklist has ${lineNo} rows and the manifest has ${slots.length} slots`);
const checklist = `<p>The showcase is complete when every line below is accepted. Each line is one thing the reader must be able to see, said twice: once in the station's words, once in the framework's. The state of a line is computed from the library; nobody types it.</p>
<div class="tablebox checkbox"><table class="checklist" id="checklist-table">
<thead><tr>${COLS.map((c) => `<th scope="col">${c}</th>`).join('')}</tr></thead>
<tbody>
${checklistRows.join('\n')}
</tbody></table></div>
<h3>How a line must be filled</h3>
<p class="small">${md(manifest.about)}</p>
<ol>${manifest.framework.map((f) => `<li>${md(f)}</li>`).join('')}</ol>
<p class="counts"><span><b>${totals.ACCEPTED}</b>accepted</span><span><b>${totals.FILLED}</b>filled</span><span><b>${totals.OPEN}</b>open</span></p>
<details class="lean framework-readers"><summary>For framework readers: how an equation reads as types</summary>
${h.playbookTable}
<p class="small">The table is the library's own, cut from <code>PLAYBOOK.md</code>, “Starting from the equation”.</p>
</details>`;

// ---- the acceptance test: the reviews a law built this way must pass. The figures are the
// record's and the library's reviewed list (LEVELS.json), read here; the tells are cut from the
// playbook. Nobody types a figure.
const LEVEL_KINDS = [
  ['index', 'the plus one counts the parts of ONE budget; there is no second budget'],
  ['transport', 'the framework\'s own transport, stated once for every level'],
  ['construction', 'a statement about one budget whose construction walks; kept and flagged'],
  ['crossing', 'a real crossing a law still depends on; kept and flagged'],
  ['pending', 'not yet reviewed by the author; kept until reviewed, flagged'],
];
const levels = JSON.parse(fs.readFileSync(path.join(R, 'LEVELS.json'), 'utf8'));
const levelRows = Object.entries(levels);
for (const [name, e] of levelRows) if (!LEVEL_KINDS.some(([k]) => k === e.kind) || !e.reason) throw new Error(`LEVELS.json: ${name} has no reviewed kind or no reason`);
const levelCount = (k) => levelRows.filter(([, e]) => e.kind === k).length;
function playbookTells() {
  const lines = fs.readFileSync(PLAYBOOK, 'utf8').split('\n');
  const at = lines.findIndex((l) => l.trim() === '## Tells that a build has gone from the ground up');
  if (at < 0) throw new Error('PLAYBOOK.md has no section "Tells that a build has gone from the ground up"');
  let b = at + 1; while (b < lines.length && !lines[b].startsWith('## ')) b++;
  const items = lines.slice(at + 1, b).join('\n').split(/\n- /).map((x) => x.replace(/^- /, '').replace(/\s+/g, ' ').trim()).filter(Boolean);
  if (items.length < 3) throw new Error('the playbook\'s tells were not found');
  return items;
}
const memberUse = JSON.parse(fs.readFileSync(path.join(R, 'MEMBERUSE.json'), 'utf8'));
const addsup = fs.readdirSync(path.join(path.dirname(MANIFEST), 'addsup')).filter((f) => f.endsWith('.mjs')).sort();
if (!addsup.length) throw new Error('no design script under addsup/');
const n = (x) => Number(x).toLocaleString('en-US');
if (record.commit !== KC.commit) throw new Error(`RECORD.json commit ${record.commit} is not the kernel check's ${KC.commit}`);
const MACHINE = [
  ['Layers and imports', 'a result borrowed from outside Lean\'s core, or a file reaching above its layer', '', 'passed'],
  ['The level scan', 'a statement that crosses from one budget to the next without a review: a budget named with that budget plus one, a match on a successor, a comment that speaks of the next level', 'a planted step law; a stale entry in the reviewed list', `${levelRows.length} candidates, each reviewed: ${LEVEL_KINDS.map(([k]) => `${levelCount(k)} ${k}`).join(', ')}`],
  ['The member-use check', 'a law at the top of a path that counts for itself what the source already carries: each listed law must draw the source\'s fields named for it', 'the full law as it stood when its density was counted on a cube; a field the source does not have', `${Object.keys(memberUse).length} laws listed: ${Object.entries(memberUse).map(([k, v]) => `<code>${esc(k.split(':')[1])}</code> draws ${v.map((x) => `<code>${esc(x)}</code>`).join(', ')}`).join('; ')}`],
  ['The build and the axiom audit', 'a <code>sorry</code>, or any axiom other than ' + record.axiomsAllowed.map((a) => `<code>${esc(a)}</code>`).join(' and '), 'every declaration is audited, not a chosen list', `${n(record.declarationsAudited)} declarations, ${record.declarationsOutsideAllowed} outside, ${record.sorry} <code>sorry</code>`],
  ['Conformance', 'a required property missing from the source, or a field of the source with no member', 'the build stops when a field is removed', 'passed'],
  ['The law check', 'a law that is not typed, or one that discards a source it needs', '', `${record.lawCheck.typed} typed, ${record.lawCheck.notYetTyped} not yet typed, ${record.lawCheck.discardASourceTheyNeed} discarding a source`],
  ['The web copy', 'a generated file out of step with its source, or one whose source is gone', 'the files a removal left behind', `${record.webCopy.files} files, ${n(record.webCopy.declarationsAudited)} declarations, ${record.webCopy.outsideAllowed} outside`],
  ['The kernel check', 'a proof term an independent checker does not accept', `a falsified copy (${esc(KC.control.kind)} at <code>${esc(KC.control.target)}</code>): ${KC.control.refused ? 'refused' : 'NOT refused'}`, `${n(kcWhole.declarationsChecked)} declarations of the whole library accepted; ${n(kcOne.declarationsChecked)} of one law`],
];
if (!KC.control.refused) throw new Error('the kernel check\'s control was not refused');
const acceptance = `<p class="draft">Draft, for the author's correction</p>
<p>A law built with this approach is accepted when every review below passes. The first group is run by a machine in one command, <code>${esc(record.gate)}</code> and then <code>${esc(KC.script)}</code>, at commit <code>${esc(record.commit)}</code> (exit ${esc(record.gateExit)}). The second group is read by a person. The figures are the record's and the library's own reviewed list, read when this page was built.</p>
<h3>Run by a machine</h3>
<div class="tablebox"><table class="wide" id="acceptance-machine">
<thead><tr><th scope="col">Review</th><th scope="col">What it refuses</th><th scope="col">Shown to fail on</th><th scope="col">At this commit</th></tr></thead>
<tbody>
${MACHINE.map(([a, b, c, d]) => `<tr><td>${a}</td><td>${b}</td><td>${c}</td><td>${d}</td></tr>`).join('\n')}
</tbody></table></div>
<h3>Read by a person</h3>
<ol id="acceptance-person">
<li><b>The whole budget, never a step between budgets.</b> A statement that relates one budget to the next is built from the ground up even when each step is exact. The level scan finds the candidates; a person gives each a kind and a reason, and the list is the library's <code>LEVELS.json</code>.
<div class="tablebox"><table class="wide"><thead><tr><th scope="col">Kind</th><th scope="col">What it means</th><th scope="col">Entries</th></tr></thead><tbody>
${LEVEL_KINDS.map(([k, w]) => `<tr><td>${k}</td><td>${esc(w)}</td><td>${levelCount(k)}</td></tr>`).join('\n')}
</tbody></table></div>
<details class="lean"><summary>The reviewed list, entry by entry</summary>
<div class="tablebox"><table class="wide" id="acceptance-levels"><thead><tr><th scope="col">Declaration</th><th scope="col">Kind</th><th scope="col">Reason</th></tr></thead><tbody>
${levelRows.map(([name, e]) => `<tr data-kind="${esc(e.kind)}"><td><code>${esc(name)}</code></td><td>${esc(e.kind)}</td><td>${md(e.reason)}</td></tr>`).join('\n')}
</tbody></table></div></details></li>
<li><b>One build and one check at the top.</b> The library's own list of tells that a build has gone from the ground up, cut from <code>PLAYBOOK.md</code>:
<ul>${playbookTells().map((t) => `<li>${md(t)}</li>`).join('')}</ul></li>
<li><b>The count adds up before any Lean.</b> Exact whole-number scripts say which identity to state; they support no claim. Here: ${addsup.map((f) => `<code>addsup/${esc(f)}</code>`).join(', ')}.</li>
<li><b>The textbook form is produced, or the line is open.</b> A line is filled when the textbook's form is one side of a compiled Equiv, with the part it leaves off as a counted object. A form that is nearly the textbook's is not that.</li>
<li><b>The author accepts each line.</b> Nobody else marks a line accepted. Today: ${totals.ACCEPTED} accepted, ${totals.FILLED} filled, ${totals.OPEN} open, of ${slots.length} lines.</li>
</ol>`;

// ---- the two views, routed on the hash: `#checklist` is the checklist; no hash or any other hash
// is the paper, and an anchor of the paper is scrolled to once the paper is shown
const router = `<script>
(function () {
  var names = ['paper', 'checklist', 'acceptance', 'background'];
  var paper = document.getElementById('view-paper');
  function route() {
    var hash = location.hash, show = hash === '#checklist' ? 'checklist' : hash === '#acceptance' ? 'acceptance' : hash === '#background' ? 'background' : 'paper';
    for (var i = 0; i < names.length; i++) {
      document.getElementById('view-' + names[i]).hidden = names[i] !== show;
      document.getElementById('tab-' + names[i]).setAttribute('aria-selected', String(names[i] === show));
    }
    if (show === 'paper' && hash.length > 1) {
      var id = hash.slice(1), target = null;
      try { target = document.getElementById(decodeURIComponent(id)); } catch (e) { target = document.getElementById(id); }
      if (target && paper.contains(target)) target.scrollIntoView();
    }
  }
  window.addEventListener('hashchange', route);
  route();
})();
</script>`;

// ---- the closing account
const proved = slots.filter((s) => s.state !== 'OPEN' && s.lean.length);
const account = `<section id="account"><h2><span class="n">${manifest.sections.length + 1}</span>What is proved, what is evaluated</h2>
<h3>Proved in Lean</h3>
<p>The declarations of the accepted and the filled slots, each cut from its source file above.</p>
${recordLine}
<ul>${proved.map((s) => `<li><a href="#${anchor(s.slot.id)}">${md(s.slot.title)}</a> <span class="small">(${s.state.toLowerCase()})</span>: ${s.lean.map((d) => `<code>${esc(d.name)}</code>`).join(', ')}</li>`).join('')}</ul>
<h3>Evaluated in this page</h3>
<p>The instruments, at the reader's arguments, in exact whole numbers. Each runs the JavaScript port copied beside the page.</p>
<ul>${INSTRUMENTS.map(([t, calls]) => `<li>${esc(t)}: ${calls.split(', ').map((c) => `<code>${esc(portName(c))}</code>`).join(', ')}</li>`).join('')}</ul>
<div class="standing">
${leanInPage ? '' : '<p>Lean does not run in this page.</p>'}
<p>Mathlib's <code>RiemannHypothesis</code> is not compiled, and nothing here is about it.</p>
</div>
</section>`;

const built = new Date().toISOString().slice(0, 16).replace('T', ' ');
const foot = `<p class="foot">Generated by <code>build.mjs</code> on ${built} UTC from <code>${esc(path.relative(ROOT, MANIFEST))}</code>, <code>${esc(path.relative(ROOT, RECORD))}</code> and the files under <code>${esc(path.relative(ROOT, R))}</code>. Nobody typed a slot's state or a line of Lean on this page.</p>`;

if (!manifest.background) throw new Error('the manifest has no `background`');
const background = backgroundHtml(manifest.background);
const css = fs.readFileSync(path.join(SRC, 'style.css'), 'utf8');
const html = `<meta name="claude:viewport-fit-sides" content="cover">
<title>${esc(manifest.title)}</title>
<style>
${css}</style>
<div class="page">
<div class="col">
${top}
</div>
<div class="col view" id="view-paper" role="tabpanel" aria-labelledby="tab-paper">
${paperLead}
${sectionHtml.join('\n')}
${account}
</div>
<div class="col wide view" id="view-checklist" role="tabpanel" aria-labelledby="tab-checklist" hidden>
${checklist}
</div>
<div class="col wide view" id="view-acceptance" role="tabpanel" aria-labelledby="tab-acceptance" hidden>
${acceptance}
</div>
<div class="col view" id="view-background" role="tabpanel" aria-labelledby="tab-background" hidden>
${background.html}
</div>
<div class="col">
${foot}
</div>
</div>
${router}
<script type="module" src="app.js"></script>
<script type="module" src="kernel.js"></script>
`;
if (/<!DOCTYPE|<html[\s>]|<head[\s>]|<body[\s>]/i.test(html)) throw new Error('the page content holds a document tag it must not');

// ---- write: the page, its two scripts, and the port beside them, unchanged
fs.rmSync(OUT, { recursive: true, force: true });
fs.mkdirSync(path.join(OUT, 'js', 'Laws'), { recursive: true });
fs.writeFileSync(path.join(OUT, 'index.html'), html);
fs.copyFileSync(path.join(SRC, 'app.js'), path.join(OUT, 'app.js'));
fs.copyFileSync(path.join(SRC, 'compute.js'), path.join(OUT, 'compute.js'));
for (const f of ['kernel.js', 'kernel-worker.js']) fs.copyFileSync(path.join(SRC, f), path.join(OUT, f));
fs.mkdirSync(path.join(OUT, 'kernel'));
for (const f of kcFiles) {
  fs.copyFileSync(path.join(HERE, f.file), path.join(OUT, f.file));
  const sha = crypto.createHash('sha256').update(fs.readFileSync(path.join(OUT, f.file))).digest('hex');
  if (sha !== f.sha256) throw new Error(`dist/${f.file} has sha256 ${sha}; RECORD.json kernelCheck says ${f.sha256}`);
}
fs.writeFileSync(path.join(OUT, 'package.json'), `${JSON.stringify({ private: true, type: 'module' }, null, 2)}\n`);
const portFiles = [
  ...fs.readdirSync(JS).filter((f) => f.endsWith('.js') || f === 'package.json'),
  ...fs.readdirSync(path.join(JS, 'Laws')).filter((f) => f.endsWith('.js')).map((f) => `Laws/${f}`),
];
for (const f of portFiles) fs.copyFileSync(path.join(JS, f), path.join(OUT, 'js', f));

console.log(`built ${path.join(OUT, 'index.html')} (${Buffer.byteLength(html)} bytes), app.js, compute.js, package.json, and ${portFiles.length} port files under js/`);
console.log(`kernel/: ${kcFiles.map((f) => `${f.file.slice(7)} ${f.bytes}`).join(', ')} (each sha256 equal to RECORD.json kernelCheck); kernel.js, kernel-worker.js`);
console.log(`slots: accepted ${totals.ACCEPTED}, filled ${totals.FILLED}, open ${totals.OPEN}`);
console.log(`Lean declarations cut and shown: ${cutsShown.length} (${new Set(cutsShown).size} distinct)`);
console.log([...new Set(cutsShown)].join('\n'));
console.log('---');
console.log(report(all).join('\n'));
