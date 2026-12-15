// The one owner of a slot's state. `build.mjs` and `check.mjs` both call `readAll()`; nobody types
// a state. A Lean declaration is CUT from the source file by name, never retyped: a name that is not
// declared in the named module is not found, and no other file is searched for it.
import fs from 'node:fs';
import path from 'node:path';
import { pathToFileURL, fileURLToPath } from 'node:url';

// Every path from this file's own place: <work tree>/Lean/AIM/RosettaShowcase/page/src/slots.mjs.
export const SHOWCASE = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
export const WT = path.resolve(SHOWCASE, '..', '..', '..');
export const ROOT = path.dirname(WT);
export const R = `${WT}/Lean/AIM/Rosetta`;
export const LEAN = `${R}/Rosetta`;
export const JS = `${R}/js`;
export const MANIFEST = `${SHOWCASE}/MANIFEST.json`;
export const RECORD = `${SHOWCASE}/RECORD.json`;
export const LAWCHECK = `${ROOT}/_build/Rosetta/lawcheck.out.txt`;

const DECL = /^(?:@\[[^\]]*\]\s*)*(?:(?:private|protected|noncomputable|unsafe|partial)\s+)*(theorem|lemma|def|abbrev|class|structure|inductive|instance|opaque|axiom)\s+([^\s:({\[]+)/;
const CONTINUES = /^(\||termination_by|decreasing_by|where\b|deriving\b)/;
const FIELD = /^ {2}([A-Za-z_][\w'!?]*)\s*(?:[:({\[]|$)/;

const parsed = new Map();

/** every declaration of a module file, with its qualified name (the namespaces it sits in, the
 *  leading `Rosetta` dropped) and the lines it occupies; the fields of a class or structure too */
export function parseModule(module) {
  if (parsed.has(module)) return parsed.get(module);
  const file = path.join(LEAN, `${module}.lean`);
  if (!fs.existsSync(file)) { parsed.set(module, null); return null; }
  const lines = fs.readFileSync(file, 'utf8').split('\n');
  const decls = [];
  const frames = [];                       // { name, parts } for `namespace`, { name } for `section`
  const ns = () => frames.flatMap((f) => f.parts ?? []);
  let comment = false;                     // inside a block comment or a doc comment
  for (let i = 0; i < lines.length; i++) {
    const l = lines[i];
    if (comment) { if (l.includes('-/')) comment = false; continue; }
    if (/^\s*\/-/.test(l)) { if (!l.slice(l.indexOf('/-') + 2).includes('-/')) comment = true; continue; }
    let m;
    if ((m = /^namespace\s+(\S+)/.exec(l))) { frames.push({ name: m[1], parts: m[1].split('.') }); continue; }
    if ((m = /^section(?:\s+(\S+))?\s*$/.exec(l))) { frames.push({ name: m[1] ?? '' }); continue; }
    if ((m = /^end(?:\s+(\S+))?\s*$/.exec(l))) {
      const name = m[1] ?? '';
      for (let k = frames.length - 1; k >= 0; k--) if (frames[k].name === name) { frames.length = k; break; }
      continue;
    }
    if (!(m = DECL.exec(l))) continue;
    const kind = m[1];
    const written = m[2];
    const fq = written.startsWith('_root_.') ? written.slice(7).split('.') : [...ns(), ...written.split('.')];
    if (fq[0] === 'Rosetta') fq.shift();
    // where it starts: the doc comment above, and an `open … in` / `omit … in` line above that
    let start = i;
    if (lines[start - 1]?.trimEnd().endsWith('-/')) {
      let s = start - 1;
      while (s > 0 && !/^\s*\/--/.test(lines[s]) && !/^\s*\/-/.test(lines[s])) s--;
      if (/^\s*\/--/.test(lines[s])) start = s;
    }
    if (/^(open|omit)\s.*\bin\s*$/.test(lines[start - 1] ?? '')) start--;
    // where it ends: the next line at the margin that does not continue it
    let end = i + 1;
    let inner = false;
    while (end < lines.length) {
      const t = lines[end];
      if (inner) { if (t.includes('-/')) inner = false; end++; continue; }
      if (t.trim() === '' || /^\s/.test(t) || CONTINUES.test(t)) {
        if (/^\s+\/-/.test(t) && !t.slice(t.indexOf('/-') + 2).includes('-/')) inner = true;
        end++; continue;
      }
      break;
    }
    while (end > i + 1 && lines[end - 1].trim() === '') end--;
    decls.push({ fq: fq.join('.'), kind, line: i + 1, text: lines.slice(start, end).join('\n') });
    if (kind === 'class' || kind === 'structure') {
      let doc = false;
      const fields = [];
      for (let k = i + 1; k < end; k++) {
        const t = lines[k];
        if (doc) { if (t.includes('-/')) doc = false; continue; }
        if (/^\s*\/-/.test(t)) { if (!t.slice(t.indexOf('/-') + 2).includes('-/')) doc = true; continue; }
        const f = FIELD.exec(t);
        if (f) fields.push({ name: f[1], at: k });
      }
      fields.forEach((f, n) => {
        let s = f.at;
        if (lines[s - 1]?.trimEnd().endsWith('-/')) { let u = s - 1; while (u > i && !/^\s*\/--/.test(lines[u])) u--; if (/^\s*\/--/.test(lines[u])) s = u; }
        let e = n + 1 < fields.length ? fields[n + 1].at : end;
        if (n + 1 < fields.length && lines[e - 1]?.trimEnd().endsWith('-/')) { let u = e - 1; while (u > f.at && !/^\s*\/--/.test(lines[u])) u--; if (/^\s*\/--/.test(lines[u])) e = u; }
        decls.push({ fq: `${fq.join('.')}.${f.name}`, kind: `field of ${kind} ${fq.join('.')}`, line: f.at + 1, text: lines.slice(s, e).join('\n') });
      });
    }
  }
  const out = { file, decls };
  parsed.set(module, out);
  return out;
}

/** cut one declaration: `[module, name]` as the manifest writes it. Found when the module file
 *  exists and declares the name: its qualified name is the name, or ends with it at a dot. */
export function cut(module, name) {
  const mod = parseModule(module);
  const rel = `Rosetta/${module}.lean`;
  if (!mod) return { module, name, found: false, file: rel, why: `no file ${rel}` };
  const hit = mod.decls.find((d) => d.fq === name || d.fq.endsWith(`.${name}`));
  if (hit) return { module, name, found: true, file: rel, line: hit.line, kind: hit.kind, declared: hit.fq, text: hit.text };
  const last = name.split('.').pop();
  const near = mod.decls.filter((d) => d.fq.split('.').pop() === last).map((d) => d.fq);
  return { module, name, found: false, file: rel, why: `not declared in ${rel}${near.length ? ` (the file declares ${near.join(', ')})` : ''}` };
}

/** the laws the law check lists as typed */
export function typedLaws() {
  if (!fs.existsSync(LAWCHECK)) return { file: LAWCHECK, typed: [], missingFile: true };
  const line = fs.readFileSync(LAWCHECK, 'utf8').split('\n').find((l) => /^law check: \d+ typed:/.test(l));
  return { file: LAWCHECK, typed: line ? line.slice(line.indexOf('typed:') + 6).split(',').map((s) => s.trim()).filter(Boolean) : [], line: line ?? null };
}

/** is `Module.name` exported by the port: a name of the module the port's index exports */
function exported(port, dotted) {
  const [mod, ...rest] = dotted.split('.');
  const name = rest.join('.');
  const m = port[mod];
  if (m === undefined) return { name: dotted, found: false, why: `the port exports no module ${mod}` };
  let at = m;
  for (const k of rest) at = at === undefined || at === null ? undefined : at[k];
  if (at !== undefined) return { name: dotted, found: true };
  const near = [];
  for (const k of Object.keys(m)) {
    const v = m[k];
    if (v !== null && (typeof v === 'object' || typeof v === 'function') && Object.prototype.hasOwnProperty.call(v, name)) near.push(`${mod}.${k}.${name}`);
  }
  return { name: dotted, found: false, why: `not an export of ${mod}${near.length ? ` (the port has ${near.join(', ')})` : ''}` };
}

const CHECKS = {
  'js-conformance': (rec) => ({ ok: rec.jsTests?.fail === 0 && rec.jsTests?.pass > 0, detail: `RECORD.json jsTests: pass ${rec.jsTests?.pass}, fail ${rec.jsTests?.fail}` }),
  'web-copy': (rec) => ({ ok: rec.webCopy?.outsideAllowed === 0, detail: `RECORD.json webCopy.outsideAllowed: ${rec.webCopy?.outsideAllowed}` }),
  'lean-in-page': (rec) => ({ ok: rec.leanRunsInThisPage === true, detail: `RECORD.json leanRunsInThisPage: ${rec.leanRunsInThisPage}` }),
  'kernel-in-page': (rec) => {
    const k = rec.kernelCheck;
    if (!k) return { ok: false, detail: 'RECORD.json has no kernelCheck (sh tools/kernel_check.sh writes it)' };
    const sameCommit = k.commit === rec.commit, refused = k.control?.refused === true;
    return { ok: sameCommit && refused, detail: `RECORD.json kernelCheck: commit ${k.commit}${sameCommit ? ', the record\'s commit' : `, the record's commit is ${rec.commit}`}; control ${refused ? `refused at ${k.control.declaration}` : 'NOT refused'}` };
  },
};

/** the manifest, the record, and every slot with its computed state */
export async function readAll() {
  const manifest = JSON.parse(fs.readFileSync(MANIFEST, 'utf8'));
  const record = JSON.parse(fs.readFileSync(RECORD, 'utf8'));
  const laws = typedLaws();
  const port = await import(pathToFileURL(path.join(JS, 'index.js')).href);
  const slots = manifest.slots.map((slot) => {
    const lean = (slot.lean ?? []).map(([module, name]) => cut(module, name));
    const law = slot.law === undefined ? null : { name: slot.law, typed: laws.typed.includes(slot.law) };
    const js = (slot.js ?? []).map((n) => exported(port, n));
    let check = null;
    if (slot.check !== undefined) {
      const fn = CHECKS[slot.check];
      check = fn ? { kind: slot.check, ...fn(record) } : { kind: slot.check, ok: false, detail: `no check named ${slot.check}` };
    }
    const missing = [
      ...lean.filter((d) => !d.found).map((d) => `lean ${d.module}:${d.name} (${d.why})`),
      ...(law && !law.typed ? [`law ${law.name} (not in the typed line of the law check)`] : []),
      ...js.filter((j) => !j.found).map((j) => `js ${j.name} (${j.why})`),
      ...(check && !check.ok ? [`check ${check.kind} (${check.detail})`] : []),
    ];
    const found = [
      ...lean.filter((d) => d.found).map((d) => `lean ${d.module}:${d.name}`),
      ...(law && law.typed ? [`law ${law.name}`] : []),
      ...js.filter((j) => j.found).map((j) => `js ${j.name}`),
      ...(check && check.ok ? [`check ${check.kind}`] : []),
    ];
    const asked = lean.length + (law ? 1 : 0) + js.length + (check ? 1 : 0);
    const filled = asked > 0 && missing.length === 0;
    const accepted = filled && typeof slot.acceptedAt === 'string' && slot.acceptedAt.trim() !== '';
    return { slot, state: accepted ? 'ACCEPTED' : filled ? 'FILLED' : 'OPEN', lean, law, js, check, missing, found };
  });
  const totals = { ACCEPTED: 0, FILLED: 0, OPEN: 0 };
  for (const s of slots) totals[s.state]++;
  return { manifest, record, laws, port, slots, totals };
}

/** the lines `check.mjs` prints */
export function report({ slots, totals }) {
  const out = slots.map((s) => `${s.state} ${s.slot.id}:${s.missing.length ? ` missing ${s.missing.join('; ')}` : ''}${s.found.length ? ` | found ${s.found.join('; ')}` : ''}`);
  out.push(`accepted ${totals.ACCEPTED}`, `filled ${totals.FILLED}`, `open ${totals.OPEN}`);
  return out;
}
