// The page's instruments: DOM only. Every figure comes from `compute.js`, which calls the port
// beside the page. Whole numbers only; nothing here is a proof.
import * as C from './compute.js';

const state = { N: C.N_DEFAULT, p: C.P_DEFAULT, cost: 'entries' };
const $ = (sel, root = document) => root.querySelector(sel);
const $$ = (sel, root = document) => [...root.querySelectorAll(sel)];
const DRAWN_MAX = 60;

function el(tag, attrs = {}, ...kids) {
  const n = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs)) {
    if (k === 'class') n.className = v;
    else if (k === 'text') n.textContent = v;
    else if (k.startsWith('on')) n.addEventListener(k.slice(2), v);
    else if (v !== false && v !== null && v !== undefined) n.setAttribute(k, v === true ? '' : v);
  }
  for (const kid of kids.flat()) if (kid !== null && kid !== undefined && kid !== false) n.append(kid.nodeType ? kid : document.createTextNode(String(kid)));
  return n;
}
const code = (t) => el('code', { text: t });
const prog = (...kids) => el('details', { class: 'prog' }, el('summary', { text: 'For programmers' }), el('p', { class: 'calls' }, ...kids));
const num = (v, cls = '') => el('span', { class: `num ${cls}`.trim(), text: String(v) });

// ---- the controls, one set of arguments for every instrument
function setN(raw) {
  const s = String(raw).trim();
  if (!/^\d+$/.test(s)) return;
  let v = BigInt(s);
  if (v < C.N_MIN) v = C.N_MIN;
  if (v > C.N_MAX) v = C.N_MAX;
  state.N = v;
  renderAll();
}
function controls(box) {
  if (box.dataset.built) {
    $$('input', box).forEach((i) => { i.value = String(state.N); });
    $$('button[data-p]', box).forEach((b) => b.setAttribute('aria-pressed', String(b.dataset.p === String(state.p))));
    $$('button[data-cost]', box).forEach((b) => b.setAttribute('aria-pressed', String(b.dataset.cost === state.cost)));
    return;
  }
  box.dataset.built = '1';
  const wants = (box.dataset.controls ?? 'N p').split(' ');
  if (wants.includes('N')) {
    const input = el('input', { type: 'number', inputmode: 'numeric', min: String(C.N_MIN), max: String(C.N_MAX), step: '1', value: String(state.N), 'aria-label': 'N, the budget', onchange: (e) => setN(e.target.value) });
    box.append(el('label', { class: 'ctl' }, el('span', { class: 'ctl-name', text: 'N' }),
      el('button', { type: 'button', class: 'step', 'aria-label': 'one unit fewer', onclick: () => setN(state.N - 1n) }, '−'),
      input,
      el('button', { type: 'button', class: 'step', 'aria-label': 'one unit more', onclick: () => setN(state.N + 1n) }, '+'),
      el('span', { class: 'ctl-note', text: `${C.N_MIN} to ${C.N_MAX}` })));
  }
  if (wants.includes('p')) {
    box.append(el('div', { class: 'ctl', role: 'group', 'aria-label': 'the bus: a prime, p' }, el('span', { class: 'ctl-name', text: 'bus' }),
      C.P_CHOICES.map((p) => el('button', { type: 'button', class: 'pick', 'data-p': String(p), 'aria-pressed': String(p === state.p), onclick: () => { state.p = p; renderAll(); } }, String(p)))));
  }
  if (wants.includes('cost')) {
    box.append(el('div', { class: 'ctl', role: 'group', 'aria-label': 'the named cost' }, el('span', { class: 'ctl-name', text: 'cost' }),
      Object.keys(C.COSTS).map((k) => el('button', { type: 'button', class: 'pick wide', 'data-cost': k, 'aria-pressed': String(k === state.cost), onclick: () => { state.cost = k; renderAll(); } }, k === 'entries' ? 'one for every ticket' : 'a table on buses'))));
  }
}

const resultLine = (r, what) => el('p', { class: 'result' },
  `evaluated at N = ${r.N}, p = ${r.p}`, ' · ',
  r.walked ? `walked: every ${what} out and back` : 'not walked: too large to list');

function guard(id, fn) {
  const fig = document.getElementById(id);
  if (!fig) return;
  const out = $('[data-out]', fig);
  try { out.replaceChildren(...fn(fig).flat().filter(Boolean)); } catch (e) {
    out.replaceChildren(el('p', { class: 'refused', text: `These arguments were refused: ${e?.message ?? e}` }));
  }
}

// ---- instrument 1: the station offered a mode
function drawStation() {
  const s = C.station(state.N, state.p);
  const cells = el('div', { class: 'cells', role: 'img', 'aria-label': `${s.N} units of the budget: ${s.ridesDrawn} belong to tickets, ${s.leftDrawn} left over` },
    s.units.map((u) => (u.kind === 'ride'
      ? el('span', { class: 'cell ride', style: `--k:${Number(40n + (60n * u.symbol) / s.mode)}%`, title: `unit ${u.unit} of the budget: belongs to a ticket for bus ${s.p}, unit ${u.symbol} of ${s.mode}. That ticket is appearance ${u.place + 1n} of bus ${s.p} in the journey of passenger ${u.stop}` }, String(u.symbol))
      : el('span', { class: 'cell left', title: `unit ${u.unit} of the budget: left over, ${u.level} ${u.level === 1n ? 'level' : 'levels'} up` }, `L${u.level}`))));
  const plural = (n, one, many) => `${n} ${n === 1n ? one : many}`;
  const told = s.story.map((t, i) => `${i === 0 ? plural(t.units, 'unit', 'units') : `those ${plural(t.units, 'unit', 'units')}`} ${t.units === 1n ? 'makes' : 'make'} ${plural(t.rides, 'ticket', 'tickets')}${
    t.rides === 0n ? '' : ` and ${t.units === 1n ? 'passes' : 'pass'} ${i === 0 ? plural(t.rides, 'unit', 'units') : t.rides} up`}, ${t.left} left over`);
  return [
    el('p', { class: 'eq' }, num(s.N), ' = ', num(s.rides, 'ride'), ' × ', num(s.mode), ' + ', num(s.left, 'left')),
    el('p', { class: 'story' }, `With a budget of ${s.N} and bus ${s.p}: ${told.join('; then ')}.`),
    el('dl', { class: 'readout' },
      el('div', {}, el('dt', { text: 'tickets' }), el('dd', {}, num(s.rides, 'ride'))),
      el('div', {}, el('dt', { text: 'p − 1' }), el('dd', {}, num(s.mode))),
      el('div', {}, el('dt', { text: 'left' }), el('dd', {}, num(s.left, 'left'))),
      el('div', {}, el('dt', { text: 'N' }), el('dd', {}, num(s.lhs))),
      el('div', {}, el('dt', { text: 'tickets × (p − 1) + left' }), el('dd', {}, num(s.rhs)))),
    el('div', { class: 'cellbox' }, cells),
    el('p', { class: 'legend' },
      el('span', { class: 'cell ride key', style: '--k:100%' }, 's'), ' a unit that belongs to a ticket for the bus; the figure numbers the units that stay with that leg, 1 to p − 1 ',
      el('span', { class: 'cell left key' }, 'Lk'), ' a unit left over, k levels up. One cell for each of the N units of the budget.'),
    el('p', { class: 'line' }, 'N = tickets × (p − 1) + left: ', num(s.lhs), ' on one side, ', num(s.rides), ' × ', num(s.mode), ' + ', num(s.left), ' = ', num(s.rhs), ' on the other. ',
      s.equal ? 'The two sides are equal.' : 'THE TWO SIDES DIFFER.',
      s.back ? ` Each of the ${s.N} units was followed out and back to where it started.` : ' A UNIT DID NOT COME BACK TO WHERE IT STARTED.'),
    el('p', { class: 'line' }, 'Drop the left-over units and it fails: ', num(s.rides), ' × ', num(s.mode), ' = ', num(s.control.product), s.control.differs ? `, which is not ${s.N}` : `, which is ${s.N}: at this budget nothing is left over`, '. With them, ', num(s.control.product), ' + ', num(s.left, 'left'), ' = ', num(s.control.product + s.left), '.'),
    resultLine(s, 'unit'),
    prog('Port: ', code('Planck.stationOwn(p, 0, N)'), ', ', code('Planck.own_count(p, 0, 1, N)'), '. A cell marked Lk is a unit the Equiv sends to the left at level k (the digit of p', el('sup', { text: 'k' }), ' in N); the figure on a ticket’s cell is its symbol, a value of the mode that is not the first. In the Lean library and its port a ticket in use is called a ride (', code('Planck.Rides'), ') or an instance (', code('EntropyNat.Inst'), '), a passenger is a stop, its journey is its record (', code('ownRecord'), '), and a bus is a mode.'),
  ];
}

// ---- instrument 2: the passengers and their journeys, and the step on the journeys
function drawRecords() {
  const r = C.records(state.N, state.p);
  // a journey is the passenger's prime factors, set from the smallest bus up
  const journey = (s) => [...s.record].sort((x, y) => (x < y ? -1 : x > y ? 1 : 0));
  const passenger = (s) => el('span', { class: `stop${s.marks > 0n ? ' has' : ''}`, 'data-passenger': String(s.stop), title: `passenger ${s.stop}: ${s.marks} of its tickets are for bus ${r.p}` },
    el('b', { text: String(s.stop) }), ' ',
    s.record.length ? journey(s).map((b) => el('span', { class: b === r.p ? 'entry mark' : 'entry', text: String(b) })) : el('span', { class: 'entry none', text: '·' }));
  const nth = (i) => `passenger ${i.stop}, appearance ${i.place + 1n} of bus ${r.p}`;
  const where = (i) => (i.to.kind === 'stop'
    ? `passenger ${i.to.stop}, one level up (a budget of ${r.above})`
    : `the ticket of ${nth({ stop: i.to.stop, place: i.to.place })}, one level up (a budget of ${r.above})`);
  const shown = r.instances.slice(0, DRAWN_MAX);
  const allBack = r.instances.every((i) => i.back);
  return [
    el('div', { class: 'stops' }, r.stops.map(passenger)),
    el('p', { class: 'legend' }, 'Passengers 1 to N, each with its journey: its prime factors, one ticket for each. A ticket for bus ', num(r.p, 'ride'), ' is marked. Passenger 1 has no ticket.'),
    el('p', { class: 'line' }, 'The marks are the tickets: tickets counted level by level + tickets above the last level = ', num(r.ridesOwn.rides, 'ride'), ' + ', num(r.ridesOwn.above), ' = ', num(r.ridesOwn.lhs), '; tickets for bus ', num(r.p), ' in the journeys = ', num(r.ridesOwn.rhs), '. ', r.ridesOwn.equal ? 'Equal.' : 'THEY DIFFER.'),
    el('p', { class: 'line' }, 'The step on the journeys: tickets at a budget of ', num(r.N), ' = ', num(r.step.lhs), '; passengers one level up + tickets there = ', num(r.above), ' + ', num(r.step.rhs - r.above), ' = ', num(r.step.rhs), '. ', r.step.equal ? 'Equal.' : 'THEY DIFFER.'),
    r.instances.length ? el('div', { class: 'tablebox' }, el('table', { class: 'small' },
      el('thead', {}, el('tr', {}, el('th', { text: 'a ticket for the bus' }), el('th', { text: 'the step sends it to' }))),
      el('tbody', {}, shown.map((i) => el('tr', {}, el('td', { text: nth(i) }), el('td', { text: where(i) })))))) : el('p', { class: 'line', text: `No passenger up to ${r.N} holds a ticket for bus ${r.p}.` }),
    r.instances.length > DRAWN_MAX ? el('p', { class: 'legend', text: `${shown.length} of the ${r.instances.length} tickets are listed here; the counts above are of all of them.` }) : null,
    el('p', { class: 'result' }, `evaluated at N = ${r.N}, p = ${r.p}`, ' · ',
      r.step.walked && r.ridesOwn.walked ? `walked: every ticket out and back${allBack ? '' : ' (A TICKET DID NOT COME BACK)'}` : 'not walked: too large to list'),
    prog('Port: ', code('Foundation.recordOfStop(n)'), ', ', code('Foundation.Atoms.instStep(p, N)'), ', ', code('Planck.instances_step(p, N)'), ', ', code('Planck.rides_own(p, N, N)'), '. The port keeps a record from the largest atom down; the page sets a journey from the smallest bus up.'),
  ];
}

// ---- the exact form at a power of the mode
function drawFold() {
  const f = C.fold(state.p);
  return [
    el('p', { class: 'eq small' }, num(f.p), el('sup', { text: String(f.C) }), ' = ', num(f.power), ' = ', num(f.rides, 'ride'), ' × ', num(f.mode), ' + ', num(1, 'left')),
    el('p', { class: 'line' }, 'The exact form: ', num(f.lhs), ' on one side, ', num(f.rides), ' × ', num(f.mode), ' + 1 = ', num(f.rhs), ' on the other. ', f.equal ? 'Equal.' : 'THEY DIFFER.',
      ' The form with the one unit dropped: ', num(f.rides), ' × ', num(f.mode), ' = ', num(f.textbook.lhs), f.textbook.equal ? '' : `, which is not ${f.power}`, '.'),
    el('p', { class: 'line' }, 'Read at a budget of ', num(f.power), ' units: ', num(f.atStation.lhs), ' = ', num(f.atStation.rhs), '. ', f.atStation.equal ? 'Equal.' : 'THEY DIFFER.'),
    el('p', { class: 'result' }, `evaluated at p = ${f.p}, C = ${f.C}`, ' · ', f.walked ? 'walked: every table out and back' : 'not walked: too large to list'),
    prog('Port: ', code('PlanckFold.fold_count(Planck.Mode(p), 0, 1, C − 1)'), ', ', code('Planck.fold_is_station(Planck.Mode(p), 0, 1, C − 1)'), '.'),
  ];
}

// ---- instrument 3: the textbook form, and the unit it rounds away
function drawCarry() {
  const c = C.carry(state.N, state.p);
  return [
    el('div', { class: 'tablebox' }, el('table', { class: 'three' }, el('tbody', {},
      el('tr', {}, el('th', { text: 'The textbook’s form, the left dropped' }),
        el('td', {}, 'tickets × (p − 1) = ', num(c.rides, 'ride'), ' × ', num(c.mode), ' = ', num(c.textbook.lhs), ' against N = ', num(c.N), c.textbook.equal ? ': equal, nothing is left over at this budget' : ': not equal')),
      el('tr', {}, el('th', { text: 'The exact form' }),
        el('td', {}, 'N = tickets × (p − 1) + left: ', num(c.exact.lhs), ' = ', num(c.rides, 'ride'), ' × ', num(c.mode), ' + ', num(c.left, 'left'), ' = ', num(c.exact.rhs), c.exact.equal ? '' : ' (THE SIDES DIFFER)')),
      el('tr', { class: 'between' }, el('th', { text: 'The part between them' }),
        el('td', {}, num(c.left, 'left'), c.left === 1n ? ' unit: ' : ' units: ',
          c.between.length ? el('span', { class: 'named' }, c.between.map((u) => el('span', { class: 'cell left', title: `unit ${u.unit}: left, at level ${u.level} (cell ${u.cell})` }, `L${u.level}`))) : 'no cell',
          c.between.length ? el('span', { class: 'names' }, ' ', c.between.slice(0, DRAWN_MAX).map((u) => `unit ${u.unit}`).join(', '), c.between.length > DRAWN_MAX ? ', …' : '') : null))))),
    resultLine({ N: c.N, p: c.p, walked: c.exact.walked }, 'unit'),
    prog('Port: the same ', code('Planck.stationOwn'), ' and ', code('Planck.own_count'), ' as the first instrument; the named cells are the cells that instrument draws as left.'),
  ];
}

// ---- instrument 4: every bus at once
function drawSpectrum() {
  const s = C.spectrum(state.N, state.cost);
  const max = s.modes.reduce((m, x) => (x.instances > m ? x.instances : m), 1n);
  return [
    s.modes.length ? el('div', { class: 'bars', role: 'list', 'aria-label': 'the tickets collected by each bus' },
      s.modes.map((m) => el('div', { class: 'bar-row', role: 'listitem' },
        el('span', { class: 'bar-label', text: `bus ${m.atom}` }),
        el('span', { class: 'bar-track' }, el('span', { class: 'bar', style: `width:${Number((m.instances * 100n) / max)}%` })),
        el('span', { class: 'bar-num' }, num(m.instances, 'ride'), el('span', { class: 'bar-cost', text: ` × ${m.cost}` })))))
      : el('p', { class: 'line', text: 'A budget of one unit has no bus to draw.' }),
    el('p', { class: 'legend' }, 'One bar for each bus up to N: the tickets collected by that bus, its appearances in the journeys of passengers 1 to N, a whole number. After the × is the bus’s cost in the cost chosen above. No curve is fitted and none is drawn through the bars.'),
    el('p', { class: 'line' }, 'The energy sum, for the cost chosen above: the cost of the station (its passengers joined) = ', num(s.lhs), '; the sum over the buses of tickets × the bus’s cost = ', num(s.rhs), '. ', s.equal ? 'Equal.' : 'THEY DIFFER.'),
    el('p', { class: 'line' }, 'Every ticket in every journey, ', num(s.entries), ' of them, is sent to its bus with its place among that bus’s tickets. ',
      s.keeps ? 'Each kept its bus and its passenger. ' : 'A TICKET LOST ITS BUS OR ITS PASSENGER. ', 'The tickets over all the buses: ', num(s.occupancyTotal), '.'),
    el('p', { class: 'result' }, `evaluated at N = ${s.N}, for one named cost`, ' · ', s.back ? 'walked: every ticket out and back' : 'walked: A TICKET DID NOT COME BACK'),
    prog('Port: ', code('PlanckSpectrum.spectrum(N)'), ', ', code('PlanckSpectrum.energy_sum(c, N)'), ' with ', code(state.cost === 'entries' ? 'Foundation.Cost.entries' : 'Foundation.defaultCost'), `. The cost, as the port names it: “${s.costLabel}”. A bus is an atom, a ticket in use an instance, a journey a record.`),
  ];
}

function renderAll() {
  $$('[data-controls]').forEach(controls);
  guard('inst-station', drawStation);
  guard('inst-records', drawRecords);
  guard('inst-fold', drawFold);
  guard('inst-carry', drawCarry);
  guard('inst-spectrum', drawSpectrum);
}

if (typeof document !== 'undefined') renderAll();
