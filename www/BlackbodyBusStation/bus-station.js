// Blackbody Bus Station — the arithmetic behind the page, on @descix/egpt-math-sdk.
// Every value is an exact EGPTReal; nothing here is floating point, and no fractional
// exponent, square root or transcendental is called.
// Each function carries the name of the Lean statement it mirrors:
//   InformationTheory/EntropyNumber/LogRatio.lean      (LogRatio.*)
//   InformationTheory/Entropy/Conservation.lean        (Conservation.*)
//   InformationTheory/Entropy/BoardCovariance.lean     (LogRatio.read, Conservation.board)
//   InformationTheory/EntropyNumber/LFTA.lean          (boseEquivC, lfta_C)
//   InformationTheory/Entropy/WholeNumberRH.lean       (cost_by_prime_record, RiemannHypothesisWN)
export function createBusStation(sdk) {
  const R = sdk.EGPTReal, M = sdk.EGPTMath;
  const I = n => R.fromBigInt(BigInt(n));
  const ZERO = R.ZERO, ONE = R.ONE;
  const sum = (L, f) => L.reduce((a, x) => M.add(a, f(x)), ZERO);

  // ── the board ────────────────────────────────────────────────────────────
  // C(t,k) by Pascal's rule, the same recursion as LogRatio.choose_pos_C.
  function pascalRow(t) {
    let row = [ONE];
    for (let i = 0; i < t; i++) {
      const next = [ONE];
      for (let k = 1; k <= i; k++) next.push(M.add(row[k - 1], row[k]));
      next.push(ONE);
      row = next;
    }
    return row;
  }
  const boardUnits = t => M.pow(I(2), BigInt(t));          // LogRatio.boardUnits: 2^t units
  const boxUnits = (t, k) => pascalRow(t)[k];              // LogRatio.boxUnits: C(t,k) of them
  // The same count without writing the rows above it, for a budget far too large to list:
  // C(t,k) = t × (t−1) × … × (t−k+1) ÷ (1 × 2 × … × k), each division exact.
  function boxUnitsAt(t, k) {
    let c = ONE;
    for (let i = 0; i < k; i++) c = M.divide(M.multiply(c, I(t - i)), I(i + 1));
    return c;
  }

  // ── Planck's law for one bus ─────────────────────────────────────────────
  // (p − 1) × rides + leftovers = N, exactly.
  // rides = N÷p + N÷p² + … (one term per departure); leftovers = the digits of N in base p, added.
  // In Lean: RideCost.bus_law (the law), bus_levels (the rides by level), bus_digits (the leftovers).
  function planckOneBus(N, p) {
    const n0 = I(N), P = I(p);
    const departures = [], digits = [];
    let rides = ZERO, leftovers = ZERO, at = P;
    for (let n = n0; M.compare(n, ZERO) > 0;) {
      const digit = M.mod(n, P), whole = M.divide(M.subtract(n, digit), P);   // n = whole × p + digit
      digits.unshift(digit); leftovers = M.add(leftovers, digit);
      if (M.compare(whole, ZERO) > 0) { departures.push({ at, rides: whole }); rides = M.add(rides, whole); at = M.multiply(at, P); }
      n = whole;
    }
    const total = M.add(M.multiply(M.subtract(P, ONE), rides), leftovers);
    return { N: n0, p: P, departures, rides, digits, leftovers, total, holds: M.equals(total, n0) };
  }

  // ── modes are prime families ─────────────────────────────────────────────
  // The prime record of a whole number: each family with its rides (boseEquivC).
  const primeRecord = n => n.toPrimeAtoms().factors.map(f => ({ family: f.prime, rides: f.exponent }));
  const primeRecordOfBox = (t, k) => primeRecord(boxUnits(t, k));
  // The record read back as a whole number (boseEquivC, the other direction).
  const numberOfRecord = rec => R.fromAtomVec({ sign: 1, factors: rec.map(e => ({ prime: e.family, exponent: e.rides })) });
  // The prime families on the board of t levels: read from the budget and the boxes themselves,
  // never typed in. Sorted, each once.
  function familiesOnBoard(t) {
    const seen = new Set([2]);
    for (const w of pascalRow(t)) for (const e of primeRecord(w)) seen.add(Number(e.family));
    return [...seen].sort((x, y) => x - y);
  }
  function primesUpTo(n) { const out = []; for (let m = 2; m <= n; m++) if (out.every(p => m % p !== 0)) out.push(m); return out; }

  // ── a cost that adds on products ─────────────────────────────────────────
  // By the prime record, such a cost is fixed by its value on each family:
  //   c(n) = Σ rides × value(family).           c(a·b) = c(a) + c(b) follows.
  const costOfRecord = (rec, value) => sum(rec, e => M.multiply(I(e.rides), I(value(Number(e.family)))));

  // ── LogRatio: a difference of two logarithms, kept as a pair of whole numbers ──
  const ofLog = n => ({ up: n, down: ONE });                                              // LogRatio.ofLog
  const add = (a, b) => ({ up: M.multiply(a.up, b.up), down: M.multiply(a.down, b.down) }); // LogRatio.add (log_add on each side)
  const neg = a => ({ up: a.down, down: a.up });                                          // LogRatio.neg
  const sub = (a, b) => add(a, neg(b));                                                   // LogRatio.sub
  const same = (a, b) => M.equals(M.multiply(a.up, b.down), M.multiply(b.up, a.down));    // LogRatio.Same (cross-multiplied)
  const quantum = Q => ofLog(Q);                                                          // LogRatio.quantum
  const mode = (B, Q) => sub(ofLog(B), ofLog(Q));                                         // LogRatio.mode
  const budget = B => ofLog(B);                                                           // LogRatio.budget
  // LogRatio.unit_conservation: quantum + mode is the same number as the budget.
  function unitConservation(B, Q) {
    const lhs = add(quantum(Q), mode(B, Q)), rhs = budget(B);
    return { lhs, rhs, crossLeft: M.multiply(lhs.up, rhs.down), crossRight: M.multiply(rhs.up, lhs.down), holds: same(lhs, rhs) };
  }

  // ── Conservation: sums over a board of (weight, quantum's information) ───
  const units = L => sum(L, ([w]) => w);                                                  // Conservation.units
  const quanta = L => sum(L, ([w, q]) => M.multiply(w, q));                               // Conservation.quanta
  const quantaSq = L => sum(L, ([w, q]) => M.multiply(M.multiply(w, q), q));              // Conservation.quantaSq
  const modes = (B, L) => sum(L, ([w, q]) => M.multiply(w, M.subtract(B, q)));            // Conservation.modes
  const quantaModes = (B, L) => sum(L, ([w, q]) => M.multiply(M.multiply(w, q), M.subtract(B, q)));          // Conservation.quantaModes
  const modesSq = (B, L) => sum(L, ([w, q]) => M.multiply(M.multiply(w, M.subtract(B, q)), M.subtract(B, q))); // Conservation.modesSq

  // Conservation.board: box k weighs C(t,k); its quantum's information is the cost of C(t,k).
  const board = (value, t) => pascalRow(t).map(w => [w, costOfRecord(primeRecord(w), value)]);
  // Conservation.read_board_budget: the budget's information is t × the cost of one flip.
  const budgetInformation = (value, t) => M.multiply(I(t), I(value(2)));

  // The three statements, each side computed separately so the page can show both.
  function statements(value, t) {
    const L = board(value, t), B = budgetInformation(value, t);
    const N = units(L), Q = quanta(L), Mo = modes(B, L), QM = quantaModes(B, L), QQ = quantaSq(L), MM = modesSq(B, L);
    const conservation = { left: M.add(Q, Mo), right: M.multiply(B, N) };                 // Conservation.conservation
    const covariance = M.subtract(M.multiply(N, QM), M.multiply(Q, Mo));                  // N² × covariance(quanta, modes)
    const variance = M.subtract(M.multiply(N, QQ), M.multiply(Q, Q));                     // N² × variance(quanta)
    const modesVariance = M.subtract(M.multiply(N, MM), M.multiply(Mo, Mo));              // N² × variance(modes)
    return {
      L, B, N, Q, M: Mo, QM, QQ, MM, conservation, covariance, variance, modesVariance,
      conservationHolds: M.equals(conservation.left, conservation.right),
      covarianceIsMinusVariance: M.equals(covariance, M.subtract(ZERO, variance)),        // Conservation.covariance_is_minus_variance
      equalSpreads: M.equals(modesVariance, variance),                                    // Conservation.equal_spreads
    };
  }

  // ── algebra: expressions in named symbols, with exact whole-number coefficients ──────────
  // An identity is decided by expanding both sides to one normal form. It then holds for every value
  // of the symbols at once: every budget, every box, every price. Nothing is evaluated at chosen numbers.
  const keyOf = syms => syms.join('\u00b7');
  function mk(pairs) {
    const m = new Map();
    for (const [syms, coef] of pairs) {
      const sorted = [...syms].sort(), key = keyOf(sorted), had = m.get(key);
      const c = had ? M.add(had.coef, coef) : coef;
      if (M.equals(c, ZERO)) m.delete(key); else m.set(key, { syms: sorted, coef: c });
    }
    return m;
  }
  const list = p => [...p.values()].map(e => [e.syms, e.coef]);
  const sup = n => String(n).split('').map(d => '\u2070\u00b9\u00b2\u00b3\u2074\u2075\u2076\u2077\u2078\u2079'[d]).join('');
  const algebra = {
    sym: name => mk([[[name], ONE]]),
    num: n => mk([[[], I(n)]]),
    add: (a, b) => mk([...list(a), ...list(b)]),
    neg: a => mk(list(a).map(([s, c]) => [s, M.subtract(ZERO, c)])),
    sub: (a, b) => algebra.add(a, algebra.neg(b)),
    mul: (a, b) => mk(list(a).flatMap(([s1, c1]) => list(b).map(([s2, c2]) => [[...s1, ...s2], M.multiply(c1, c2)]))),
    same: (a, b) => algebra.sub(a, b).size === 0,
    // the normal form, written out: terms by degree then by name, like symbols gathered into powers
    text(p) {
      const terms = [...p.entries()].sort((x, y) => y[1].syms.length - x[1].syms.length || x[0].localeCompare(y[0], 'en', { numeric: true }));
      if (!terms.length) return '0';
      return terms.map(([, e], i) => {
        const minus = M.compare(e.coef, ZERO) < 0, mag = minus ? M.subtract(ZERO, e.coef) : e.coef;
        const counts = new Map(); for (const s of e.syms) counts.set(s, (counts.get(s) || 0) + 1);
        const mono = [...counts].map(([s, n]) => n > 1 ? s + sup(n) : s).join('\u00b7');
        const body = !mono ? mag.toMathString() : M.equals(mag, ONE) ? mono : mag.toMathString() + '\u00b7' + mono;
        return (i ? (minus ? ' \u2212 ' : ' + ') : (minus ? '\u2212' : '')) + body;
      }).join('');
    },
  };

  return {
    whole: I, math: M, familiesOnBoard, boxUnitsAt, algebra,
    equals: M.equals, pascalRow, boardUnits, boxUnits, planckOneBus, primesUpTo, primeRecord, primeRecordOfBox,
    numberOfRecord, costOfRecord, ofLog, add, neg, sub, same, quantum, mode, budget, unitConservation,
    units, quanta, quantaSq, modes, quantaModes, modesSq, board, budgetInformation, statements,
  };
}
