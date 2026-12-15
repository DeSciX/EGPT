// The instruments' computation layer: no DOM here. Every figure is a whole number (`BigInt`),
// computed by the port beside the page (`./js`, the Rosetta library in JavaScript). The port
// computes both sides of a Lean statement at the arguments given and walks an Equiv out and back
// over every thing. Nothing here is a proof: the proofs are the Lean files.
import { Foundation, Planck, PlanckFold, PlanckSpectrum } from './js/index.js';

export const P_CHOICES = [2n, 3n, 5n, 7n];
export const N_DEFAULT = 50n;
export const P_DEFAULT = 5n;
export const N_MIN = 1n;
/** `Planck.stationOwn` is built level by level up to `Planck.DEPTH_MAX` levels: the port's own cap */
export const N_MAX = Planck.DEPTH_MAX;
/** the spectrum instrument takes the same stations */
export const N_SPECTRUM_MAX = N_MAX;
/** the fold is evaluated at this many levels: tables of C symbols, p^C of them */
export const FOLD_LEVELS = 3n;
/** the first value of the mode, set apart, and a cell the mode holds beside it */
export const Z = 0n;
export const S0 = 1n;

const B = (x) => (typeof x === 'bigint' ? x : BigInt(x));

export function checkArgs(N, p) {
  N = B(N); p = B(p);
  if (!P_CHOICES.includes(p)) throw new RangeError(`p is one of ${P_CHOICES.join(', ')}`);
  if (N < N_MIN || N > N_MAX) throw new RangeError(`N is a whole number from ${N_MIN} to ${N_MAX}`);
  return { N, p };
}

/** where the left's thing sits: the level whose leftover it is (the digit of p^level), and its cell */
function leftOf(thing) {
  let level = 0n, t = thing;
  while (t !== null && typeof t === 'object' && !t.inr) { t = t.x; level++; }
  return { level, cell: typeof t === 'bigint' ? t : t.x };
}

/** THE STORY UP THE LINE, read off where `stationOwn` sent the units of the budget, nothing divided
 *  here: at the leg k levels up, a ride is one whose place among p's entries is k (p − 1 units are
 *  spent on it), and the left are the units left at level k. What reaches a leg is the budget N at
 *  the first, and after it the tickets carried forward, one from each ride of the leg before. The
 *  last leg listed makes no ride. */
function story(N, units, mode) {
  const groupsAt = new Map(), leftAt = new Map();
  for (const u of units) {
    if (u.kind === 'ride') groupsAt.set(u.place, (groupsAt.get(u.place) ?? 0n) + 1n);
    else leftAt.set(u.level, (leftAt.get(u.level) ?? 0n) + 1n);
  }
  const out = [];
  let reaching = N;
  for (let k = 0n; ; k++) {
    const spent = groupsAt.get(k) ?? 0n;
    if (spent % mode !== 0n) throw new Error(`the units spent at level ${k} are not whole rides`);
    const rides = spent / mode, left = leftAt.get(k) ?? 0n;
    out.push({ level: k, units: reaching, rides, left });
    if (rides === 0n) break;
    reaching = rides;
  }
  return out;
}

/** THE LAW AT THE STATION. `Planck.stationOwn(p, z, N)` sends every unit to a ride with a symbol
 *  that is not the first value, or to the left; `Planck.own_count` walks it and gives the count
 *  line N = rides × (p − 1) + left. */
export function station(N, p) {
  ({ N, p } = checkArgs(N, p));
  const e = Planck.stationOwn(p, Z, N);
  const units = [];
  let back = true;
  for (let u = 0n; u < N; u++) {
    const y = e.toFun(u);
    if (e.invFun(y) !== u) back = false;
    if (!y.inr) units.push({ unit: u, kind: 'ride', stop: y.x[0][0] + 1n, place: y.x[0][1], symbol: y.x[1] });
    else units.push({ unit: u, kind: 'left', ...leftOf(y.x) });
  }
  const c = Planck.own_count(p, Z, S0, N);
  const rides = c.instances, mode = c.mode, left = c.digits;
  return {
    N, p, rides, mode, left,
    story: story(N, units, mode),
    lhs: c.lhs, rhs: c.rhs, equal: c.equal, walked: c.walked, by: c.by, back,
    units,
    ridesDrawn: BigInt(units.filter((x) => x.kind === 'ride').length),
    leftDrawn: BigInt(units.filter((x) => x.kind === 'left').length),
    // the refused control: the textbook's form, the left dropped
    control: { product: rides * mode, differs: rides * mode !== N, withLeft: rides * mode + left === N },
  };
}

/** THE STOPS' OWN RECORDS, the entries of p marked, and the step on the records
 *  (`Foundation.Atoms.instStep`, count `Planck.instances_step`); the rides are those marks
 *  (`Planck.ridesInst`, count `Planck.rides_own`). */
export function records(N, p) {
  ({ N, p } = checkArgs(N, p));
  const stops = [];
  for (let n = 1n; n <= N; n++) stops.push({ stop: n, record: Foundation.recordOfStop(n), marks: Foundation.recordCount(n, p) });
  const e = Foundation.Atoms.instStep(p, N);
  const instances = Planck.instCells(p, N).things.map((x) => {
    const y = e.toFun(x);
    const b = e.invFun(y);
    return {
      stop: x[0] + 1n, place: x[1], back: b[0] === x[0] && b[1] === x[1],
      to: y.inr ? { kind: 'instance', stop: y.x[0] + 1n, place: y.x[1] } : { kind: 'stop', stop: y.x + 1n },
    };
  });
  return {
    N, p, stops, instances, above: N / p,
    step: Planck.instances_step(p, N),          // instances p N = N / p + instances p (N / p)
    ridesOwn: Planck.rides_own(p, N, N),        // rides + instances above the last level = instances
  };
}

/** THE TEXTBOOK FORM AGAINST THE EXACT FORM, at the station: the textbook's form with the left
 *  dropped, rides × (p − 1), against N; the exact form; and the part between them, the named cells. */
export function carry(N, p) {
  const s = station(N, p);
  return {
    N: s.N, p: s.p, rides: s.rides, mode: s.mode, left: s.left,
    textbook: { lhs: s.rides * s.mode, rhs: s.N, equal: s.rides * s.mode === s.N },
    exact: { lhs: s.N, rhs: s.rides * s.mode + s.left, equal: s.equal, walked: s.walked },
    between: s.units.filter((x) => x.kind === 'left'),
  };
}

/** THE EXACT FORM AT A POWER OF THE MODE: p^C = rides × (p − 1) + 1 (`PlanckFold.fold_count`, the
 *  fold walked over every table), and the same count read at the station (`Planck.fold_is_station`). */
export function fold(p, C = FOLD_LEVELS) {
  p = B(p); C = B(C);
  if (!P_CHOICES.includes(p)) throw new RangeError(`p is one of ${P_CHOICES.join(', ')}`);
  const S = Planck.Mode(p);
  const f = PlanckFold.fold_count(S, Z, S0, C - 1n);
  const t = Planck.fold_is_station(S, Z, S0, C - 1n);
  return {
    p, C, power: p ** C, rides: f.rides, mode: f.mode,
    lhs: f.lhs, rhs: f.rhs, equal: f.equal, walked: f.walked,
    textbook: { lhs: f.rides * f.mode, rhs: p ** C, equal: f.rides * f.mode === p ** C },
    atStation: { lhs: t.lhs, rhs: t.rhs, equal: t.equal, walked: t.walked },
  };
}

/** the named costs the port has for the energy sum; each adds on products */
export const COSTS = {
  entries: Foundation.Cost.entries,
  weighted: Foundation.defaultCost,
};

/** EVERY FAMILY AT ONCE. `PlanckSpectrum.spectrum(N)` is walked over every entry of every stop's
 *  record, out and back; `PlanckSpectrum.energy_sum(c, N)` is evaluated for one named cost. */
export function spectrum(N, cost = 'entries') {
  N = B(N);
  if (N < N_MIN || N > N_SPECTRUM_MAX) throw new RangeError(`N is a whole number from ${N_MIN} to ${N_SPECTRUM_MAX}`);
  const c = COSTS[cost];
  if (c === undefined) throw new RangeError(`no cost named ${cost}`);
  const e = PlanckSpectrum.spectrum(N);
  let entries = 0n, back = true, keeps = true;
  for (let n = 0n; n < N; n++) {
    const rec = Foundation.recordOfStop(n + 1n);
    for (let k = 0n; k < BigInt(rec.length); k++) {
      const y = e.toFun([n, k]);
      const x = e.invFun(y);
      if (x[0] !== n || x[1] !== k) back = false;
      if (y[0] !== rec[Number(k)] || y[1][0] !== n) keeps = false;
      entries++;
    }
  }
  const sum = PlanckSpectrum.energy_sum(c, N);
  const modes = [...sum.modes].sort((a, b) => (a.atom < b.atom ? -1 : 1));
  return {
    N, cost, costLabel: c.label, entries, back, keeps,
    modes,                                   // { atom, instances, cost } for every atom up to N
    occupancyTotal: modes.reduce((t, m) => t + m.instances, 0n),
    lhs: sum.lhs, rhs: sum.rhs, equal: sum.equal,
  };
}
