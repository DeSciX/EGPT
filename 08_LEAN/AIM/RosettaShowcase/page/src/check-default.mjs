// The default view's numbers, asserted without a browser: the built page's own computation layer
// (`dist/compute.js`, with the port copied beside it) is imported and run in Node.
// Run after build.mjs:  node /abs/path/src/check-default.mjs
import assert from 'node:assert/strict';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const dist = path.join(path.dirname(fileURLToPath(import.meta.url)), '..', 'dist');
const C = await import(pathToFileURL(path.join(dist, 'compute.js')).href);

const lines = [];
// every check is run and printed; a check that does not hold is printed as FAIL and the exit is 1
let failed = 0;
const ok = (what, cond, shown) => { if (!cond) failed++; lines.push(`${cond ? 'ok  ' : 'FAIL'} ${what}${shown === undefined ? '' : `: ${shown}`}`); };

ok('the default arguments are N = 50, p = 5', C.N_DEFAULT === 50n && C.P_DEFAULT === 5n, `${C.N_DEFAULT}, ${C.P_DEFAULT}`);

const s = C.station(C.N_DEFAULT, C.P_DEFAULT);
ok('rides = 12', s.rides === 12n, s.rides);
ok('p − 1 = 4', s.mode === 4n, s.mode);
ok('left = 2', s.left === 2n, s.left);
ok('N = rides × (p − 1) + left, both sides computed', s.lhs === 50n && s.rhs === 50n && s.equal === true, `${s.lhs} = ${s.rides} × ${s.mode} + ${s.left} = ${s.rhs}`);
ok('the walk passes: the port walked the Equiv over every cell of both rows', s.walked === true, s.by);
ok('every unit comes back to itself through stationOwn', s.back === true && s.units.length === 50);
ok('the cells drawn: 48 sent to a ride, 2 left', s.ridesDrawn === 48n && s.leftDrawn === 2n, `${s.ridesDrawn} + ${s.leftDrawn}`);
ok('the control: 4 × 12 is not 50', s.control.product === 48n && s.control.differs === true, `${s.mode} × ${s.rides} = ${s.control.product} ≠ ${s.N}`);
ok('with the left, 4 × 12 + 2 is 50', s.control.withLeft === true);

const r = C.records(C.N_DEFAULT, C.P_DEFAULT);
ok('the records: 12 instances of 5 in the stops 1..50, each back through instStep', r.instances.length === 12 && r.instances.every((i) => i.back), r.instances.length);
ok('the step on the records: 12 = 10 + 2, walked', r.step.lhs === 12n && r.step.rhs === 12n && r.above === 10n && r.step.walked === true, `${r.step.lhs} = ${r.above} + ${r.step.rhs - r.above}`);
ok('the rides are the instances: 12 + 0 = 12, walked', r.ridesOwn.equal && r.ridesOwn.rides === 12n && r.ridesOwn.walked === true, `${r.ridesOwn.rides} + ${r.ridesOwn.above} = ${r.ridesOwn.rhs}`);

const c = C.carry(C.N_DEFAULT, C.P_DEFAULT);
ok('the textbook form with the left dropped: 48 against 50, not equal', c.textbook.lhs === 48n && c.textbook.equal === false, `${c.textbook.lhs} against ${c.textbook.rhs}`);
ok('the part between: 2 named cells, both left', c.between.length === 2 && c.between.every((u) => u.kind === 'left'), c.between.map((u) => `unit ${u.unit} (level ${u.level})`).join(', '));

const f = C.fold(C.P_DEFAULT);
ok('the exact form at a power: 5^3 = 31 × 4 + 1, walked', f.lhs === 125n && f.rhs === 125n && f.rides === 31n && f.mode === 4n && f.walked === true, `${f.power} = ${f.rides} × ${f.mode} + 1`);
ok('with the one unit dropped: 124 is not 125', f.textbook.lhs === 124n && f.textbook.equal === false);
ok('the same count at the station of 125', f.atStation.equal === true && f.atStation.lhs === 125n);

const sp = C.spectrum(C.N_DEFAULT, 'entries');
ok('the spectrum: 108 entries, every one out and back, atom and stop kept', sp.entries === 108n && sp.back && sp.keeps, sp.entries);
ok('the energy sum for the cost "entries": 108 = 108', sp.lhs === 108n && sp.rhs === 108n && sp.equal, `${sp.lhs} = ${sp.rhs}`);
ok('15 modes (the atoms up to 50); the mode 5 holds 12', sp.modes.length === 15 && sp.modes.find((m) => m.atom === 5n).instances === 12n);

const big = C.station(C.N_MAX, 2n);
ok(`the cap: N = ${C.N_MAX}, p = 2 is walked`, big.equal && big.walked && big.back, `${big.lhs} = ${big.rides} × ${big.mode} + ${big.left}`);
assert.throws(() => C.station(C.N_MAX + 1n, 2n), RangeError);
lines.push(`ok  N = ${C.N_MAX + 1n} is refused`);
assert.throws(() => C.station(50n, 4n), RangeError);
lines.push('ok  p = 4 is refused');

const isFloat = (v) => typeof v === 'number' && !Number.isInteger(v);
const noFloat = (v) => (Array.isArray(v) ? v.every(noFloat) : v !== null && typeof v === 'object' ? Object.values(v).every(noFloat) : !isFloat(v));
ok('no figure in the default view is a float', [s, r, c, f, sp].every(noFloat));

// ---- the checklist tab: the manifest's two readings of every slot, and one row per slot
const fs = await import('node:fs');
const { MANIFEST } = await import('./slots.mjs');
const manifest = JSON.parse(fs.readFileSync(MANIFEST, 'utf8'));
const filled = (v) => typeof v === 'string' && v.trim() !== '';
const bare = manifest.slots.filter((m) => !filled(m.plain) || !filled(m.frame)).map((m) => m.id);
ok('30 slots, and every slot has a non-empty `plain` and `frame`', manifest.slots.length === 30 && bare.length === 0, `${manifest.slots.length} slots${bare.length ? `; without: ${bare.join(', ')}` : ''}`);
const page = fs.readFileSync(path.join(dist, 'index.html'), 'utf8');
const a = page.indexOf('<table class="checklist"'), b = page.indexOf('</table>', a);
ok('the built page has the checklist table', a >= 0 && b > a);
const rows = [...page.slice(a, b).matchAll(/<tr class="line [A-Z]+" data-slot="([^"]+)">/g)].map((m) => m[1]);
ok('the checklist has exactly one row per slot, in the manifest\'s order', rows.join('|') === manifest.slots.map((m) => m.id).join('|'), `${rows.length} rows, ${manifest.slots.length} slots`);
ok('one group header row per section', (page.slice(a, b).match(/<tr class="group">/g) ?? []).length === manifest.sections.length, manifest.sections.length);
ok('four tabs; at no hash the built page shows the paper and hides the other three views', /id="tab-acceptance"[^>]*aria-selected="false"/.test(page) && /id="view-acceptance"[^>]*\shidden>/.test(page) && /id="tab-paper"[^>]*aria-selected="true"/.test(page) && /id="tab-checklist"[^>]*aria-selected="false"/.test(page) && /id="tab-background"[^>]*aria-selected="false"/.test(page)
  && /id="view-checklist"[^>]*\shidden>/.test(page) && /id="view-background"[^>]*\shidden>/.test(page) && !/id="view-paper"[^>]*\shidden/.test(page));

// ---- the front for a new reader: the manifest's words are on the page as written
const norm = (t) => t.replace(/\s+/g, ' ').trim();
const text = (h) => norm(h.replace(/<(script|style)[\s\S]*?<\/\1>/g, ' ').replace(/<br\s*\/?>/g, ' / ').replace(/<[^>]+>/g, '')
  .replace(/&nbsp;/g, ' ').replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&quot;/g, '"').replace(/&amp;/g, '&'));
const fa = page.indexOf('<!--front-start-->'), fb = page.indexOf('<!--front-end-->'), cl = page.indexOf('id="view-checklist"');
ok('the built page marks its front, before the checklist view', fa >= 0 && fb > fa && cl > fb);
const frontHtml = page.slice(fa, fb);
const frontText = text(frontHtml);
const F = manifest.front;
for (const key of ['lede', 'method', 'counted', 'nature', 'landauer']) {
  const missing = F[key].filter((para) => !frontText.includes(norm(para)));
  ok(`every \`front.${key}\` paragraph is on the front, word for word`, missing.length === 0, `${F[key].length} paragraphs${missing.length ? `; missing: ${missing.map((m) => m.slice(0, 40)).join(' | ')}` : ''}`);
}
const lostQuotes = F.names.filter((n) => !frontText.includes(`“${norm(n.quote)}”`)).map((n) => n.who);
ok('every `front.names[].quote` is on the front, word for word, in quotation marks', lostQuotes.length === 0, `${F.names.length} quotations${lostQuotes.length ? `; missing: ${lostQuotes.join(', ')}` : ''}`);
ok('the question is the standfirst', frontText.includes(norm(F.question)));
ok('the chain table has one row per `front.chain` entry', (frontHtml.match(/<tr class="chain-row">/g) ?? []).length === F.chain.length, F.chain.length);
ok('the method table has one row per `front.method_table` row, and every step is on the front', (frontHtml.match(/<tr class="method-row">/g) ?? []).length === F.method_table.rows.length && F.method_steps.every((x) => frontText.includes(norm(x.name)) && frontText.includes(norm(x.text))), `${F.method_table.rows.length} rows, ${F.method_steps.length} steps`);
ok('the method comes before what is counted', frontHtml.indexOf('id="method"') >= 0 && frontHtml.indexOf('id="method"') < frontHtml.indexOf('id="counted"'));
ok('the formula is set with fraction bars and a superscript, and is no image', /class="math display"[\s\S]*?class="frac"[\s\S]*?<sup>/.test(frontHtml) && !/<img|<svg|<canvas/.test(frontHtml));
ok('the old table header "As types" is not in the paper view', !page.slice(0, cl).includes('As types') && page.slice(cl).includes('As types'));
const plainFront = text(frontHtml.replace(/<details class="prog"[\s\S]*?<\/details>/g, ' '));
const banned = [/Equiv/, /typed law/i, /partition/i, /\bslots?\b/i].filter((re) => re.test(plainFront)).map(String);
ok('none of the words Equiv, typed law, partition, slot is in the front\'s text', banned.length === 0, banned.join(' ') || undefined);
ok('no code font on the front', !/<code|<pre/.test(frontHtml.replace(/<details class="prog"[\s\S]*?<\/details>/g, ' ')));
ok('every block in the paper view leads with its line in plain terms', manifest.slots.every((m) => text(page.slice(fb, cl)).includes(norm(m.plain.replace(/`/g, '')))));

// ---- the plain-words line of the first instrument: the budget's story up the line, computed
const tell = (st) => st.story.map((t) => `${t.units} units, ${t.rides} tickets, ${t.left} left`).join('; ');
ok('the story at N = 50, p = 5: 10 tickets and 0 left, then 2 and 0, then 0 and 2', tell(s) === '50 units, 10 tickets, 0 left; 10 units, 2 tickets, 0 left; 2 units, 0 tickets, 2 left', tell(s));
const s3 = C.station(100n, 3n);
ok('the story at N = 100, p = 3', tell(s3) === '100 units, 33 tickets, 1 left; 33 units, 11 tickets, 0 left; 11 units, 3 tickets, 2 left; 3 units, 1 tickets, 0 left; 1 units, 0 tickets, 1 left', tell(s3));
for (const st of [s, s3, big]) {
  ok(`the story at N = ${st.N}, p = ${st.p} keeps the books at every leg, and adds up to the count line`,
    st.story.every((t) => t.units === t.rides * st.p + t.left) && st.story.reduce((n, t) => n + t.rides, 0n) === st.rides && st.story.reduce((n, t) => n + t.left, 0n) === st.left);
}

// ---- the page's own script, run against a stand-in DOM: what the first instrument writes
const { standIn } = await import('./dom-stub.mjs');
const dom = standIn(['inst-station', 'inst-records', 'inst-fold', 'inst-carry', 'inst-spectrum']);
globalThis.document = dom.document;
await import(pathToFileURL(path.join(dist, 'app.js')).href);
const instText = norm(dom.text('inst-station'));
const instPlain = norm(dom.text('inst-station', true));
const LINE = 'With a budget of 50 and bus 5: 50 units make 10 tickets and pass 10 units up, 0 left over; then those 10 units make 2 tickets and pass 2 up, 0 left over; then those 2 units make 0 tickets, 2 left over.';
ok('the computed line at N = 50, p = 5, as the page writes it', instPlain.includes(LINE), LINE);
ok('the first instrument keeps its honesty line and its headline', instText.includes('evaluated at N = 50, p = 5 · walked: every unit out and back') && instText.includes('50 = 12 × 4 + 2'));
const dts = dom.figs['inst-station'].querySelectorAll('dt').map((d) => d.textContent);
ok('the readout has the label "tickets", and the bus picker is labelled "bus"', dts.includes('tickets') && !dts.includes('passengers') && !dts.includes('rides')
  && dom.figs['inst-station'].querySelectorAll('span').some((x) => x.className === 'ctl-name' && x.textContent === 'bus'), dts.join(' | '));
ok('the count line and the control line read as set', instPlain.includes('N = tickets × (p − 1) + left: 50 on one side') && instPlain.includes('Drop the left-over units and it fails: 12 × 4 = 48, which is not 50. With them, 48 + 2 = 50.'));
ok('"For programmers" says what the library calls a ticket in use, a passenger, a journey and a bus', instText.includes('In the Lean library and its port a ticket in use is called a ride (Planck.Rides) or an instance (EntropyNat.Inst), a passenger is a stop, its journey is its record (ownRecord), and a bus is a mode.'));
const hover = dom.figs['inst-station'].querySelectorAll('span').map((x) => x.attrs.title).filter(Boolean);
ok('the hover text of a ticket cell and of a left cell read as set', hover.includes('unit 5 of the budget: belongs to a ticket for bus 5, unit 1 of 4. That ticket is appearance 2 of bus 5 in the journey of passenger 25') && hover.includes('unit 0 of the budget: left over, 2 levels up'));

// ---- the mapping's words: a bus is a prime, a ticket in use is a quantum, a passenger is a whole number
const wrong = ['route', 'bus line', 'rides', ' ride ', 'N passengers'];
// where in the manifest's `front` a phrase comes from, if it does
const inManifest = (w, v = F, at = 'front') => (typeof v === 'string' ? (v.includes(w) ? [at] : [])
  : Array.isArray(v) ? v.flatMap((x, i) => inManifest(w, x, `${at}[${i}]`)) : v && typeof v === 'object' ? Object.entries(v).flatMap(([k, x]) => inManifest(w, x, `${at}.${k}`)) : []);
const inst = wrong.filter((w) => ` ${instPlain} `.includes(w));
ok('the first instrument, outside "For programmers" and code font, has none of: route, bus line, rides, ride, N passengers', inst.length === 0, inst.join(', ') || undefined);
// the front's text with every string of the manifest's `front` taken out: what the builder wrote
const strings = (v) => (typeof v === 'string' ? [norm(v)] : v && typeof v === 'object' ? Object.values(v).flatMap(strings) : []);
let builderText = plainFront;
for (const str of strings(F).sort((x, y) => y.length - x.length)) builderText = builderText.split(str).join(' ');
const mine = wrong.filter((w) => ` ${builderText} `.includes(w));
ok('no builder-written sentence or label of the front has any of those', mine.length === 0, mine.join(', ') || undefined);
// a sentence of the manifest that has one of them is reported, not failed: the manifest is not the builder's
for (const w of wrong) for (const at of inManifest(w)) lines.push(`NOTE the manifest's own words have "${w.trim()}" at ${at}; set as written, for the coordinator`);
const others = ['inst-records', 'inst-fold', 'inst-carry', 'inst-spectrum'];
ok('no other instrument refused or differed at the default view', others.every((id) => { const x = dom.text(id); return x.length > 40 && !/refused|DIFFER|DID NOT|LOST/.test(x); }));
const otherHits = others.flatMap((id) => wrong.filter((w) => ` ${norm(dom.text(id, true))} `.includes(w)).map((w) => `${id}: "${w.trim()}"`));
ok('the other instruments, outside "For programmers" and code font, have none of those words either', otherHits.length === 0, otherHits.join(', ') || undefined);

// ---- the passengers and their journeys
const chip = (n) => dom.figs['inst-records'].querySelectorAll('span[data-passenger]').find((x) => x.dataset.passenger === String(n));
const tickets = (n) => chip(n).querySelectorAll('span').filter((x) => x.className.startsWith('entry') && !x.className.includes('none'));
const journeyOf = (n) => tickets(n).map((x) => x.textContent).join(' · ');
ok('the journeys view: passenger 1 has no ticket, passenger 4 has two tickets for bus 2, passenger 12 is 2 · 2 · 3', journeyOf(1) === '' && journeyOf(4) === '2 · 2' && journeyOf(12) === '2 · 2 · 3' && dom.figs['inst-records'].querySelectorAll('span[data-passenger]').length === 50, `4 → ${journeyOf(4)}; 12 → ${journeyOf(12)}`);
ok('at bus 5, passenger 25 has two marked tickets and passenger 4 none', tickets(25).every((x) => x.className === 'entry mark') && tickets(25).length === 2 && tickets(4).every((x) => x.className === 'entry'));
ok('its sentence starts "The marks are the tickets:" with the computed counts', norm(dom.text('inst-records', true)).includes('The marks are the tickets: tickets counted level by level + tickets above the last level = 12 + 0 = 12; tickets for bus 5 in the journeys = 12. Equal.'));
dom.figs['inst-records'].querySelectorAll('button[data-p]').find((b) => b.dataset.p === '2').listeners.click();
ok('at bus 2, both tickets of passenger 4 are marked, and passenger 1 still has none', tickets(4).length === 2 && tickets(4).every((x) => x.className === 'entry mark') && tickets(1).length === 0);
const barLabels = dom.figs['inst-spectrum'].querySelectorAll('span').filter((x) => x.className === 'bar-label').map((x) => x.textContent);
ok('the bars are labelled by bus', barLabels.length === 15 && barLabels[0] === 'bus 2' && barLabels.every((l) => /^bus \d+$/.test(l)), barLabels.slice(0, 4).join(', '));

// ---- the bridge: one plain sentence straight after the paper's quoted list, outside the quotation
const q0 = page.indexOf('<blockquote><ul><li><strong>Bus Station:</strong>'), q1 = page.indexOf('</blockquote>', q0);
ok('`front.bridge` is on the page word for word, straight after the quoted list and outside it',
  q0 >= 0 && norm(text(page.slice(q1, q1 + 600))).startsWith(norm(F.bridge)) && !text(page.slice(q0, q1)).includes(norm(F.bridge)));
ok('the correspondence table has the final mapping, with the row for a passenger after the quantum',
  ['<td>the station</td>', '<td>the budget</td>', '<td>a bus: a prime</td>', '<td>a ticket in use: one passenger riding one leg</td>', '<td>a passenger</td><td>a whole number</td>', '<td>a passenger\'s journey</td>', '<td>units left over</td>', '<td>the whole timetable</td>'].every((c) => page.includes(c)));

// ---- the Background view: the manifest's items, and a link only where an item has a url
const bg = manifest.background, bgItems = bg.groups.flatMap((g) => g.items);
const ba = page.indexOf('id="view-background"'), bb = page.indexOf('<p class="foot"');
const bgHtml = page.slice(ba, bb), bgText = text(bgHtml);
ok('the Background view has one item per manifest item', (bgHtml.match(/<li class="bg-item">/g) ?? []).length === bgItems.length, bgItems.length);
const withUrl = bgItems.filter((it) => it.url !== undefined);
const links = [...bgHtml.matchAll(/<a href="([^"]+)" target="_blank" rel="noopener">/g)].map((m) => m[1]);
ok('the Background view has exactly the links of the items with a url', (bgHtml.match(/<a /g) ?? []).length === withUrl.length && links.join('|') === withUrl.map((it) => it.url).join('|'), `${links.length} of ${bgItems.length} items`);
ok('every background cite and note is there word for word', bgItems.every((it) => bgText.includes(norm(it.cite)) && bgText.includes(norm(it.note))) && bgText.includes(norm(bg.intro)) && bg.groups.every((g) => bgText.includes(norm(g.title))));

// ---- the router, run on a stand-in document
const routerSrc = /<script>\n([\s\S]*?)<\/script>/.exec(page)[1];
const fake = {}; let scrolled = null, onHash = null;
const paperIds = new Set([...page.slice(page.indexOf('id="view-paper"'), cl).matchAll(/ id="([^"]+)"/g)].map((m) => m[1]));
const getEl = (id) => (fake[id] ??= (/^(view|tab)-(paper|checklist|acceptance|background)$/.test(id) || paperIds.has(id))
  ? { id, hidden: false, attrs: {}, setAttribute(k, v) { this.attrs[k] = v; }, contains: (x) => id === 'view-paper' && paperIds.has(x.id), scrollIntoView() { scrolled = id; } } : null);
const loc = { hash: '' };
new Function('document', 'window', 'location', routerSrc)({ getElementById: getEl }, { addEventListener: (_t, f) => { onHash = f; } }, loc);
const shown = () => ['paper', 'checklist', 'acceptance', 'background'].filter((n) => !fake[`view-${n}`].hidden && fake[`tab-${n}`].attrs['aria-selected'] === 'true').join('+')
  + ['paper', 'checklist', 'acceptance', 'background'].filter((n) => fake[`view-${n}`].hidden !== (fake[`tab-${n}`].attrs['aria-selected'] === 'false')).map(() => ' (a tab and its view disagree)').join('');
const go = (hsh) => { scrolled = null; loc.hash = hsh; onHash(); return `${shown()}${scrolled ? `, scrolled to ${scrolled}` : ''}`; };
const routes = [`no hash: ${shown()}`, `#checklist: ${go('#checklist')}`, `#acceptance: ${go('#acceptance')}`, `#background: ${go('#background')}`, `#slot-station-law: ${go('#slot-station-law')}`, `#nature: ${go('#nature')}`, `unknown: ${go('#zzz')}`];
ok('the router: only the paper at no hash; #checklist, #acceptance and #background each show one view; an anchor returns to the paper',
  routes.join(' | ') === 'no hash: paper | #checklist: checklist | #acceptance: acceptance | #background: background | #slot-station-law: paper, scrolled to slot-station-law | #nature: paper, scrolled to nature | unknown: paper', routes.join(' | '));

// ---- the acceptance test: the reviewed list entry for entry, the record's figures
{
  const { R } = await import('./slots.mjs');
  const lv = JSON.parse(fs.readFileSync(path.join(R, 'LEVELS.json'), 'utf8'));
  const va = page.indexOf('id="view-acceptance"'), vb = page.indexOf('id="view-background"');
  const acc = page.slice(va, vb);
  const got = [...acc.matchAll(/<tr data-kind="([^"]+)"><td><code>([^<]+)<\/code>/g)].map((m) => `${m[2]}=${m[1]}`);
  ok('the acceptance view lists every entry of LEVELS.json with its kind', va > 0 && got.join('|') === Object.entries(lv).map(([k, e]) => `${k}=${e.kind}`).join('|'), `${got.length} of ${Object.keys(lv).length}`);
  const rec = JSON.parse(fs.readFileSync((await import('./slots.mjs')).RECORD, 'utf8'));
  ok('the acceptance view shows the record\'s audited count, typed count and commit', acc.includes(`${Number(rec.declarationsAudited).toLocaleString('en-US')} declarations, ${rec.declarationsOutsideAllowed} outside`) && acc.includes(`${rec.lawCheck.typed} typed`) && acc.includes(`<code>${rec.commit}</code>`));
  ok('eight machine reviews, each with what it refuses', (acc.slice(acc.indexOf('id="acceptance-machine"'), acc.indexOf('id="acceptance-person"')).match(/<tr><td>/g) ?? []).length === 8);
  const fu = JSON.parse(fs.readFileSync(path.join(R, 'MEMBERUSE.json'), 'utf8'));
  ok('the acceptance view names every law of MEMBERUSE.json with the fields it draws', Object.entries(fu).every(([k, v]) => acc.includes(`<code>${k.split(':')[1]}</code> draws ${v.map((x) => `<code>${x}</code>`).join(', ')}`)), Object.keys(fu).length);
}

// ---- the kernel check: the instrument, its sentence, its files beside the page
const { KERNEL_SENTENCE } = await import('./content.mjs');
const { RECORD } = await import('./slots.mjs');
const KC = JSON.parse(fs.readFileSync(RECORD, 'utf8')).kernelCheck;
const ka = page.indexOf('<figure class="instrument kernel" id="inst-kernel"'), kb = page.indexOf('</figure>', ka);
const kHtml = ka >= 0 ? page.slice(ka, kb) : '';
ok('the instrument "Check the proofs here" is on the page, in the paper view', ka > page.indexOf('id="view-paper"') && ka < cl && /<figcaption>Check the proofs here<\/figcaption>/.test(kHtml));
const runs = [...kHtml.matchAll(/<button type="button"[^>]*data-run="([^"]+)"/g)].map((m) => m[1]);
ok('three buttons: the one-law export first, the whole export, the falsified copy', runs.join('|') === 'oneLaw|whole|control', runs.join(', '));
ok('the page loads kernel.js, and kernel.js starts the worker kernel-worker.js', /<script type="module" src="kernel.js"><\/script>/.test(page) && fs.readFileSync(path.join(dist, 'kernel.js'), 'utf8').includes("new Worker('kernel-worker.js', { type: 'module' })"));
ok('the plain sentence of what this is, word for word, in the instrument', text(kHtml).includes(KERNEL_SENTENCE), KERNEL_SENTENCE);
const kdata = /data-kernel="([^"]*)"/.exec(kHtml);
const kd = kdata ? JSON.parse(kdata[1].replace(/&quot;/g, '"').replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&amp;/g, '&')) : null;
ok('the instrument\'s files and hashes are RECORD.json kernelCheck\'s', kd && KC && kd.wasm === KC.wasm.file
  && kd.runs.oneLaw.sha256 === KC.exports.find((e) => e.name === 'oneLaw').sha256 && kd.runs.whole.sha256 === KC.exports.find((e) => e.name === 'whole').sha256
  && kd.runs.control.sha256 === KC.control.sha256);
const crypto = await import('node:crypto');
const kfiles = KC ? [KC.wasm, KC.glue, ...KC.exports, KC.control] : [];
const kbad = kfiles.filter((f) => !fs.existsSync(path.join(dist, f.file)) || crypto.createHash('sha256').update(fs.readFileSync(path.join(dist, f.file))).digest('hex') !== f.sha256).map((f) => f.file);
ok('dist/kernel/ holds the five files, each with the record\'s sha256', kfiles.length === 5 && kbad.length === 0, kbad.join(', ') || kfiles.map((f) => f.file).join(', '));
ok('the commit, Lean version and checker commit shown are the record\'s', KC && kHtml.includes(`commit <code>${KC.commit}</code>`) && kHtml.includes(`Lean ${KC.lean.version} (githash <code>${KC.lean.githash}</code>)`) && kHtml.includes(`${KC.checker.name} ${KC.checker.version} (commit <code>${KC.checker.commit}</code>)`));

console.log(lines.join('\n'));
const checks =lines.filter((l) => !l.startsWith('NOTE')).length;
console.log(`${checks - failed} of ${checks} checks passed${failed ? `, ${failed} FAILED` : ''}; the page was not opened in a browser`);
process.exitCode = failed ? 1 : 0;
