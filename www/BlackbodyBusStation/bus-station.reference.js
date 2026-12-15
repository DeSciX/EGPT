// Blackbody Bus Station — the BigInt reference for the tests (the page runs bus-station.js on egpt-math).
// Whole numbers only (BigInt). No floating point anywhere.
// Each function carries the name of the Lean statement it mirrors:
//   InformationTheory/EntropyNumber/LogRatio.lean      (LogRatio.*)
//   InformationTheory/Entropy/Conservation.lean        (Conservation.*)
//   InformationTheory/Entropy/BoardCovariance.lean     (LogRatio.read, Conservation.board)
//   InformationTheory/EntropyNumber/LFTA.lean          (boseEquivC, lfta_C)
(function (root) {
  'use strict';

  // ── the board ────────────────────────────────────────────────────────────
  // C(t,k) by Pascal's rule, the same recursion as LogRatio.choose_pos_C.
  function pascalRow(t) {
    let row = [1n];
    for (let i = 0; i < t; i++) {
      const next = [1n];
      for (let k = 1; k <= i; k++) next.push(row[k - 1] + row[k]);
      next.push(1n);
      row = next;
    }
    return row;
  }
  function choose(t, k) { return pascalRow(t)[k]; }
  // LogRatio.boardUnits: the budget of a board of t levels is 2^t units.
  function boardUnits(t) { return 2n ** BigInt(t); }
  // LogRatio.boxUnits: box k holds C(t,k) of them.
  function boxUnits(t, k) { return choose(t, k); }

  // ── Planck's law for one bus ─────────────────────────────────────────────
  // (p − 1) × rides + leftovers = N, exactly.
  // rides = N÷p + N÷p² + …  (one term per departure); leftovers = the digits of N in base p, added.
  function planckOneBus(N, p) {
    const departures = [];
    let rides = 0;
    for (let q = p; q <= N; q *= p) { const r = Math.floor(N / q); departures.push({ at: q, rides: r }); rides += r; }
    const digits = [];
    for (let n = N; n > 0; n = Math.floor(n / p)) digits.unshift(n % p);
    const leftovers = digits.reduce((a, b) => a + b, 0);
    return { N, p, departures, rides, digits, leftovers, total: (p - 1) * rides + leftovers };
  }

  // ── modes are prime families ─────────────────────────────────────────────
  function primesUpTo(n) {
    const out = [];
    for (let m = 2; m <= n; m++) { if (out.every(p => m % p !== 0)) out.push(m); }
    return out;
  }
  // rides of the bus p among the stops 1..n: the exponent of p in n!
  function ridesInFactorial(n, p) { let r = 0; for (let q = p; q <= n; q *= p) r += Math.floor(n / q); return r; }
  // The prime record of C(t,k): each family with its multiplicity.
  // C(t,k) = t! / (k! (t−k)!), so the multiplicity is rides(t) − rides(k) − rides(t−k).
  function primeRecordOfBox(t, k) {
    const rec = [];
    for (const p of primesUpTo(t)) {
      const m = ridesInFactorial(t, p) - ridesInFactorial(k, p) - ridesInFactorial(t - k, p);
      if (m > 0) rec.push({ family: p, rides: m });
    }
    return rec;
  }
  // The record read back as a whole number (boseEquivC, the other direction).
  function numberOfRecord(rec) { return rec.reduce((a, e) => a * BigInt(e.family) ** BigInt(e.rides), 1n); }
  // The prime record of 2^t is the family 2, t times.
  function primeRecordOfBudget(t) { return t > 0 ? [{ family: 2, rides: t }] : []; }

  // ── a cost that adds on products ─────────────────────────────────────────
  // By the prime record, such a cost is fixed by its value on each family:
  //   c(n) = Σ rides × value(family).           c(a·b) = c(a) + c(b) follows.
  function costOfRecord(rec, value) { return rec.reduce((a, e) => a + BigInt(e.rides) * BigInt(value(e.family)), 0n); }

  // ── LogRatio: a difference of two logarithms, kept as a pair of whole numbers ──
  const ofLog = n => ({ up: n, down: 1n });                                   // LogRatio.ofLog
  const add = (a, b) => ({ up: a.up * b.up, down: a.down * b.down });         // LogRatio.add (log_add on each side)
  const neg = a => ({ up: a.down, down: a.up });                              // LogRatio.neg
  const sub = (a, b) => add(a, neg(b));                                       // LogRatio.sub
  const same = (a, b) => a.up * b.down === b.up * a.down;                     // LogRatio.Same (cross-multiplied)
  const quantum = Q => ofLog(Q);                                              // LogRatio.quantum
  const mode = (B, Q) => sub(ofLog(B), ofLog(Q));                             // LogRatio.mode
  const budget = B => ofLog(B);                                               // LogRatio.budget
  // LogRatio.unit_conservation: quantum + mode is the same number as the budget.
  function unitConservation(B, Q) {
    const lhs = add(quantum(Q), mode(B, Q)), rhs = budget(B);
    return { lhs, rhs, crossLeft: lhs.up * rhs.down, crossRight: rhs.up * lhs.down, holds: same(lhs, rhs) };
  }

  // ── Conservation: sums over a board of (weight, quantum's information) ───
  const sum = (L, f) => L.reduce((a, b) => a + f(b), 0n);
  const units = L => sum(L, ([w]) => w);                                      // Conservation.units
  const quanta = L => sum(L, ([w, q]) => w * q);                              // Conservation.quanta
  const quantaSq = L => sum(L, ([w, q]) => w * q * q);                        // Conservation.quantaSq
  const modes = (B, L) => sum(L, ([w, q]) => w * (B - q));                    // Conservation.modes
  const quantaModes = (B, L) => sum(L, ([w, q]) => w * q * (B - q));          // Conservation.quantaModes
  const modesSq = (B, L) => sum(L, ([w, q]) => w * (B - q) * (B - q));        // Conservation.modesSq

  // Conservation.board: box k weighs C(t,k); its quantum's information is the cost of C(t,k).
  function board(value, t) {
    const row = pascalRow(t);
    return row.map((w, k) => [w, costOfRecord(primeRecordOfBox(t, k), value)]);
  }
  // Conservation.read_board_budget: the budget's information is t × the cost of one flip.
  function budgetInformation(value, t) { return BigInt(t) * BigInt(value(2)); }

  // The three statements, each side computed separately so the page can show both.
  function statements(value, t) {
    const L = board(value, t), B = budgetInformation(value, t);
    const N = units(L), Q = quanta(L), M = modes(B, L), QM = quantaModes(B, L), QQ = quantaSq(L), MM = modesSq(B, L);
    return {
      L, B, N, Q, M, QM, QQ, MM,
      conservation: { left: Q + M, right: B * N },                            // Conservation.conservation
      covariance: N * QM - Q * M,                                             // N² × covariance(quanta, modes)
      variance: N * QQ - Q * Q,                                               // N² × variance(quanta)
      modesVariance: N * MM - M * M,                                          // N² × variance(modes)
    };
  }

  const api = {
    pascalRow, choose, boardUnits, boxUnits, planckOneBus, primesUpTo, ridesInFactorial,
    primeRecordOfBox, primeRecordOfBudget, numberOfRecord, costOfRecord,
    ofLog, add, neg, sub, same, quantum, mode, budget, unitConservation,
    units, quanta, quantaSq, modes, quantaModes, modesSq, board, budgetInformation, statements,
  };
  if (typeof module !== 'undefined' && module.exports) module.exports = api; else root.BusStation = api;
})(typeof window !== 'undefined' ? window : globalThis);
