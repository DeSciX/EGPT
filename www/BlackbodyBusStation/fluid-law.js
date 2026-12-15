// The fluid law in the Black-Body Bus Station: the same conservation law with a position on every unit.
// A student's walk through the library's statements, built on bus-station.js.
//
// THE QUESTION. One population: the units of one tick, each with a cell and a hop. One occupant's hop
// is one unit step on one axis. What do the count and the drift at a cell obey from one tick to the next?
//
// THE METHOD. As in whole-number-rh.js and mass-energy.js: every line is an identity in symbols, its
// two sides expanded to one normal form, so it holds for every arrangement. No line is supported by
// trying values. The row of cells at the end is a picture of one arrangement, not evidence.
//
// The symbols, on one axis:
//   p, m     the units at a cell hopping forward and back        g = p − m   the drift at the cell
//   Π = p + m  the flux on the axis at the cell                   ρ           the count at the cell
//   …B, …A   the same at the cell behind and the cell ahead
//   N        the units                 R, X, RR, RX, XX   Σ r, Σ x, Σ r·r, Σ r·x, Σ x·x  (r a drift, x a position)
//   a        the push: the drift added per step of position
//   t        the ticks of the cubic sample
export function fluidLaw(B, { forward = [1, 1, 0, 1, 0, 0, 1, 1, 1, 0, 0, 1], back = [0, 1, 1, 0, 0, 1, 0, 1, 0, 0, 1, 0] } = {}) {
  const A = B.algebra, s = A.sym, n = A.num, add = A.add, sub = A.sub, mul = A.mul;
  const [p, m, pB, mB, pA, mA, rho, rhoB, rhoA, PiB, PiA] = ['p', 'm', 'pB', 'mB', 'pA', 'mA', 'ρ', 'ρB', 'ρA', 'ΠB', 'ΠA'].map(s);
  const [N, R, X, RR, RX, XX, a, t] = ['N', 'R', 'X', 'RR', 'RX', 'XX', 'a', 't'].map(s);
  const [P0, P1, P2, g0, g1, g2] = ['Π₀', 'Π₁', 'Π₂', 'g₀', 'g₁', 'g₂'].map(s);
  const [W1, W2, r1, r2, T] = ['W₁', 'W₂', 'r₁', 'r₂', 'T'].map(s);
  const [Ar, c1, c2] = ['A', 'c₁', 'c₂'].map(s);
  const sq = x => mul(x, x), sum = (...xs) => xs.reduce(add);
  const line = o => ({ ...o, leftForm: A.text(o.left), rightForm: A.text(o.right), same: A.same(o.left, o.right) });

  const derivation = [
    // ── E. The equation of the grid ───────────────────────────────────────────────────────
    line({ id: 'classes', group: 'E', step: 'F1',
      other: 'On the mass-energy side: forward + back = N on one axis. Here the same split, cell by cell.',
      because: 'a hop lies on one axis, forward or back, so at a cell the drift is g = p − m and the flux is Π = p + m',
      therefore: 'Π + g = 2 × p and Π − g = 2 × m: the flux and the drift at a cell say how many units leave it each way',
      leftText: '(p + m) + (p − m)', rightText: '2 × p', left: add(add(p, m), sub(p, m)), right: mul(n(2), p),
      lean: ['LatticeEquation.momentum_axis', 'LatticeEquation.flux_axis', 'LatticeEquation.flux_off_axis', 'LatticeEquation.density_is_trace'] }),
    line({ id: 'drift', group: 'E', step: 'F2',
      other: 'This is the fluid law of the grid for the drift. It is exact, and it is the only form the library states.',
      because: 'after one tick the units at a cell are those that hopped forward from the cell behind and those that hopped back from the cell ahead, so the new drift is pB − mA',
      therefore: '2 × (new drift − drift) = (flux behind − flux ahead) + (drift behind − 2 × drift + drift ahead). The first bracket is pressure and advection. The second is the second difference of the streaming',
      leftText: '2 × ((pB − mA) − (p − m))', rightText: '((pB + mB) − (pA + mA)) + ((pB − mB) − 2 × (p − m) + (pA − mA))',
      left: mul(n(2), sub(sub(pB, mA), sub(p, m))),
      right: add(sub(add(pB, mB), add(pA, mA)), add(sub(sub(pB, mB), mul(n(2), sub(p, m))), sub(pA, mA))),
      lean: ['LatticeEquation.momentum_equation', 'LatticeEquation.momentum_tick_axis', 'LocalBalance.momentum_balance'] }),
    line({ id: 'flux', group: 'E', step: 'F2b',
      other: 'The flux has its own law of the same form, so the pair (drift, flux) is carried by the tick as a closed system.',
      because: 'the new flux at a cell is pB + mA, by the same sentence as F2',
      therefore: '2 × (new flux − flux) = (drift behind − drift ahead) + (flux behind − 2 × flux + flux ahead). The new drift and the new flux at a cell are given by the old drift and flux at its two neighbours alone',
      leftText: '2 × ((pB + mA) − (p + m))', rightText: '((pB − mB) − (pA − mA)) + ((pB + mB) − 2 × (p + m) + (pA + mA))',
      left: mul(n(2), sub(add(pB, mA), add(p, m))),
      right: add(sub(sub(pB, mB), sub(pA, mA)), add(sub(add(pB, mB), mul(n(2), add(p, m))), add(pA, mA))),
      lean: ['Channels.flux_equation', 'Channels.closure', 'Channels.count_is_flux_sum'] }),
    line({ id: 'count', group: 'E', step: 'F3',
      other: 'The matching law for the count, on one axis. The library adds the three axes.',
      because: 'the new count at a cell is pB + mA, and the count the axis held there was p + m',
      therefore: '2 × (new count − count) = (drift behind − drift ahead) + (flux behind − 2 × flux + flux ahead)',
      leftText: '2 × ((pB + mA) − (p + m))', rightText: '((pB − mB) − (pA − mA)) + ((pB + mB) − 2 × (p + m) + (pA + mA))',
      left: mul(n(2), sub(add(pB, mA), add(p, m))),
      right: add(sub(sub(pB, mB), sub(pA, mA)), add(sub(add(pB, mB), mul(n(2), add(p, m))), add(pA, mA))),
      lean: ['LatticeEquation.count_equation', 'LatticeEquation.density_tick_axes', 'LocalBalance.density_balance'] }),
    line({ id: 'third', group: 'E', step: 'F4',
      other: 'On the Planck side: the pressure is the budget shared over three axes, a third each.',
      because: 'write the flux on an axis as a third of the count plus what is left over: 3 × Π = ρ + dev',
      therefore: '3 × (flux behind − flux ahead) = (count behind − count ahead) + (dev behind − dev ahead): the pressure is a third of the count, and the rest is carried as the deviation',
      leftText: '3 × (ΠB − ΠA)', rightText: '(ρB − ρA) + ((3 × ΠB − ρB) − (3 × ΠA − ρA))',
      left: mul(n(3), sub(PiB, PiA)), right: add(sub(rhoB, rhoA), sub(sub(mul(n(3), PiB), rhoB), sub(mul(n(3), PiA), rhoA))),
      lean: ['LatticeEquation.momentum_equation_dev', 'ThermalJoin.radiation_eos'] }),
    // ── X. Exclusion ──────────────────────────────────────────────────────────────────────
    line({ id: 'exclusion', group: 'X', step: 'F4b',
      other: 'The grid’s one rule: one occupant to a channel, a cell over one tick. At a cell on one axis the forward channel and the back channel each hold one unit or none, so each of p and m is its own square.',
      because: 'with one occupant to a channel, at a cell on one axis at most one unit hops forward and at most one hops back, so p × p = p and m × m = m, and the flux p + m is p × p + m × m',
      therefore: 'the flux is the drift squared plus twice the head-on pairs: p × p + m × m = (p − m)² + 2 × p × m. A head-on pair is a forward and a back unit at one cell on one axis: a coincidence, and it is counted',
      leftText: '(p − m) × (p − m) + 2 × p × m', rightText: 'p × p + m × m',
      left: add(sq(sub(p, m)), mul(n(2), mul(p, m))), right: add(sq(p), sq(m)),
      lean: ['Channels.channels_tick', 'Channels.next_sq', 'CellBoard.flux_line', 'CellBoard.count_line', 'HeadOnCount.flux_is_drift_sq_and_pairs'] }),
    // ── C. Head-on pairs, counted ─────────────────────────────────────────────────────────
    line({ id: 'pressure', group: 'C', step: 'F5',
      other: 'On the mass-energy side: the part within is N × N − |D|². It is the same object: the pressure is the rest energy.',
      because: 'at a cell the stress on an axis is ρ × Π − g × g, and the three fluxes add to the count, ρ = Π₀ + Π₁ + Π₂',
      therefore: 'the three stresses add to ρ × ρ − (g₀² + g₁² + g₂²). That holds only the count and the drift, so it is the same for every state in one box of the cell’s board, where the states are sorted by count and drift',
      leftText: '(ρ × Π₀ − g₀²) + (ρ × Π₁ − g₁²) + (ρ × Π₂ − g₂²), with ρ = Π₀ + Π₁ + Π₂', rightText: 'ρ × ρ − (g₀² + g₁² + g₂²)',
      left: sum(sub(mul(sum(P0, P1, P2), P0), sq(g0)), sub(mul(sum(P0, P1, P2), P1), sq(g1)), sub(mul(sum(P0, P1, P2), P2), sq(g2))),
      right: sub(sq(sum(P0, P1, P2)), sum(sq(g0), sq(g1), sq(g2))),
      lean: ['LocalBalance.trace_cell', 'Stress.stress_trace', 'CellBoard.trace_line', 'CellBoard.box_fixed', 'FluidLaw.pressure_rest_energy'] }),
    line({ id: 'headon', group: 'C', step: 'F6',
      other: 'The head-on turn on the board of one cell. It is a relabelling of states inside one box, not a step of the dynamics: there is no collision step.',
      because: 'take a state of one cell with a head-on pair on one axis and no units on another, and exchange the channels of the two axes. One flux falls by 2 and the other rises by 2',
      therefore: 'the count is unchanged, and so is every drift: the turned state is in the same box. Only the stress moves, from one axis to the other',
      leftText: '(Π₀ − 2) + (Π₁ + 2) + Π₂', rightText: 'Π₀ + Π₁ + Π₂', left: sum(sub(P0, n(2)), add(P1, n(2)), P2), right: sum(P0, P1, P2),
      lean: ['CellBoard.head_on_turn', 'CellBoard.turn_turn', 'CellBoard.box_size', 'CellBoard.books'] }),
    line({ id: 'counted', group: 'C', step: 'F6b',
      other: 'On the gravity side: the same count gives the inverse-square form. Head-on pairs are counted over the whole state space, not followed one by one.',
      because: 'take every arrangement of the forward units and of the back units on A cells. Each cell is occupied in c₁ of the first and c₂ of the second, the same at every cell, so the head-on pairs over all of them number T = A × c₁ × c₂',
      therefore: 'A × T = (A × c₁) × (A × c₂), and A × c is (units) × (arrangements). So the head-on pairs stand to the product of the two counts as one stands to the area. With A = (2 × r)² this is the inverse-square form, exact at every size',
      leftText: 'A × (A × c₁ × c₂)', rightText: '(A × c₁) × (A × c₂)', left: mul(Ar, mul(Ar, mul(c1, c2))), right: mul(mul(Ar, c1), mul(Ar, c2)),
      lean: ['InverseSquare.per_cell', 'InverseSquare.law', 'InverseSquare.inverse_square', 'InverseSquare.law_in_information', 'HeadOnCount.head_on_total', 'HeadOnCount.flux_is_drift_sq_and_pairs'] }),
    // ── V. The viscous response ───────────────────────────────────────────────────────────
    line({ id: 'push', group: 'V', step: 'F7',
      other: 'On the mass-energy side: the mass is read from a push. Here the velocity gradient is a push, and the response is read the same way.',
      because: 'a push adds to every unit’s drift the amount a × (its position). The stress is N × Σ(drift²) − (Σ drift)², so after the push it is N × Σ(r + a × x)² − (Σ(r + a × x))²',
      therefore: 'the new stress is the old stress, plus 2 × a × (the virial), plus a × a × (the position table). Nothing is dropped: the second-order part is carried exactly',
      leftText: 'N × (RR + 2 × a × RX + a × a × XX) − (R + a × X) × (R + a × X)', rightText: '(N × RR − R × R) + 2 × a × (N × RX − R × X) + a × a × (N × XX − X × X)',
      left: sub(mul(N, sum(RR, mul(n(2), mul(a, RX)), mul(mul(a, a), XX))), sq(add(R, mul(a, X)))),
      right: sum(sub(mul(N, RR), sq(R)), mul(mul(n(2), a), sub(mul(N, RX), mul(R, X))), mul(mul(a, a), sub(mul(N, XX), sq(X)))),
      lean: ['PushResponse.push_stress', 'PushResponse.push_between', 'PushResponse.push_coefficients', 'MeasuredPush.fit_unique', 'MeasuredPush.fits_after'] }),
    line({ id: 'cubic', group: 'V', step: 'F8',
      other: 'A grid is not round, and this line says by exactly how much.',
      because: 'on the cubic sample of t ticks (N units), three times the cubic reading is t × N and nine times the Newtonian reading is t × (t − 1) × N',
      therefore: '(t − 1) × (cubic reading) = 3 × (Newtonian reading), exactly, at every t. This is for the push that reweights the units; for the push that changes the drift the cubic coefficient is zero. The library states both',
      leftText: '3 × (t − 1) × (t × N)', rightText: '3 × (t × (t − 1) × N)',
      left: mul(n(3), mul(sub(t, n(1)), mul(t, N))), right: mul(n(3), mul(mul(t, sub(t, n(1))), N)),
      lean: ['CubicSample.three_S2', 'CubicSample.nine_S22', 'CubicSample.cubic_eq_S2', 'CubicSample.rate', 'PushResponse.two_pushes'] }),
    // ── D. Where the organized motion goes ────────────────────────────────────────────────
    line({ id: 'dissipation', group: 'D', step: 'F9',
      other: 'On the Planck side: the level law. One number, read at two groupings.',
      because: 'cut one population into equal bodies two ways. Each way, the total stress T is (bodies) × (the stress within them) + (the stress between them): T = r₁ × W₁ + B₁ = r₂ × W₂ + B₂',
      therefore: 'r₂ × W₂ − r₁ × W₁ = B₁ − B₂: what the motion between bodies loses, the motion within them gains',
      leftText: 'r₂ × W₂ − r₁ × W₁', rightText: '(T − r₁ × W₁) − (T − r₂ × W₂)',
      left: sub(mul(r2, W2), mul(r1, W1)), right: sub(sub(T, mul(r1, W1)), sub(T, mul(r2, W2))),
      lean: ['Dissipation.level_two_cuts', 'Dissipation.within_gains_what_between_loses', 'Dissipation.dissipation_tick', 'TwoReadings.cov_flatten_equal'] }),
  ];

  // ── One population on a ring of cells, in whole numbers: forward[i] and back[i] units at cell i ──
  // Pure streaming: forward units arrive from behind, back units from ahead. No collision rule is applied.
  // The starting data is a field of the grid: each channel holds one unit or none (every entry 0 or 1).
  // Streaming carries each channel to the next cell, so it stays a field at every tick (Channels.channels_tick).
  const M = B.math, W = B.whole, L = forward.length, at = (arr, i) => arr[((i % L) + L) % L];
  const int = k => (k >= 0 ? W(k) : M.subtract(W(0), W(-k)));
  const cells = forward.map((_, i) => {
    const g = forward[i] - back[i], flux = forward[i] + back[i];
    const gB = at(forward, i - 1) - at(back, i - 1), gA = at(forward, i + 1) - at(back, i + 1);
    const fluxB = at(forward, i - 1) + at(back, i - 1), fluxA = at(forward, i + 1) + at(back, i + 1);
    const gNew = at(forward, i - 1) - at(back, i + 1), countNew = at(forward, i - 1) + at(back, i + 1);
    const lhs = M.multiply(W(2), int(gNew - g)), pressure = int(fluxB - fluxA), viscous = int(gB - 2 * g + gA);
    return { i, forward: forward[i], back: back[i], drift: g, flux, driftNew: gNew, countNew,
      lhs: lhs.toMathString(), pressure: pressure.toMathString(), viscous: viscous.toMathString(),
      holds: M.equals(lhs, M.add(pressure, viscous)) };
  });
  const total = arr => arr.reduce((x, y) => x + y, 0);
  const example = {
    cells, units: total(forward) + total(back), unitsNew: total(cells.map(c => c.countNew)),
    drift: total(forward) - total(back), driftNew: total(cells.map(c => c.driftNew)),
    // one tick: the forward hops arrive from behind, the back hops from ahead
    next: { forward: forward.map((_, i) => at(forward, i - 1)), back: back.map((_, i) => at(back, i + 1)) },
  };
  example.holds = cells.every(c => c.holds) && example.units === example.unitsNew && example.drift === example.driftNew;
  return { derivation, example, holds: derivation.every(x => x.same) && example.holds };
}
