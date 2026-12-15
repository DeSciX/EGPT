// E = mc² in the Black-Body Bus Station: the same conservation law as Planck's, in other units.
// A student's walk through the library's statements, built on bus-station.js.
//
// THE QUESTION. One population: the hops of one tick. The grid allows one occupant to a channel (a cell
// over one tick) and one unit step to a tick, so a body of N occupants makes exactly N hops each tick.
// That count is its energy.
// Each hop is read two ways: as part of where the body goes, and as part of what stays inside it.
// How do the two readings share the one budget?
//
// THE METHOD. As in whole-number-rh.js: every line is an identity in symbols, its two sides expanded
// to one normal form, so it holds for every body and every unit. No line is supported by trying values.
//
// The symbols:
//   N   the occupants (the hops of one tick)        f, g  the hops forward and the hops back on one axis
//   D   f − g, the drift                            K     f × g, the opposite pairs
//   C   the speed: one pixel a tick                 h     the tick
//   μ   the unit of momentum                        I     the mass, read from a push
//   D′  the drift after the push (same N hops)      x     one occupant's hop on an axis
//   X, S  Σ x and Σ x·x over the occupants
export function massEnergy(B, { N = 24, forward = 15 } = {}) {
  const A = B.algebra, s = A.sym, n = A.num, add = A.add, sub = A.sub, mul = A.mul;
  const [f, g, Ns, D, Dp, C, mu, h, I, X, S] = ['f', 'g', 'N', 'D', 'D′', 'C', 'μ', 'h', 'I', 'X', 'S'].map(s);
  const line = o => ({ ...o, leftForm: A.text(o.left), rightForm: A.text(o.right), same: A.same(o.left, o.right) });

  const derivation = [
    // ── R. A body at rest ─────────────────────────────────────────────────────────────────
    line({ id: 'exchange', group: 'R', step: 'R1',
      planck: 'On the Planck side: the charge c(2), the exchange between a flip and its writing.',
      because: 'a tick is the time of a one-pixel move, so the pixel is C × h; the unit of energy ε is one count a tick, ε × h = κ, and the unit of momentum μ is one count a pixel, μ × (C × h) = κ',
      therefore: 'ε × h = (C × μ) × h, so ε = C × μ: the unit of energy is C times the unit of momentum',
      leftText: 'μ × (C × h)', rightText: '(C × μ) × h', left: mul(mu, mul(C, h)), right: mul(mul(C, mu), h),
      lean: ['MassShell.energy_unit'] }),
    line({ id: 'response', group: 'R', step: 'R2',
      planck: 'On the Planck side: nothing is named before it is counted.',
      because: 'a push is a second record of the same body with the same N hops and its own drift: D before, D′ after, and the momentum is P = μ × D. A velocity is C × drift ÷ hops, so the response I × (v′ − v) = P′ − P is stated cleared of N × N and of C. Read the coefficient as I × C = μ × N',
      therefore: 'the response holds on every push, with nothing assumed: (μ × N) × (C × D′ × N − C × D × N) = C × (N × N × (μ × D′ − μ × D)). On an axis where the drift changes, any coefficient that fits it is forced to be this one',
      leftText: '(μ × N) × (C × D′ × N − C × D × N)', rightText: 'C × (N × N × (μ × D′ − μ × D))',
      left: mul(mul(mu, Ns), sub(mul(mul(C, Dp), Ns), mul(mul(C, D), Ns))), right: mul(C, mul(mul(Ns, Ns), sub(mul(mu, Dp), mul(mu, D)))),
      lean: ['RestResponse.response_holds', 'RestResponse.coefficient_forced'] }),
    line({ id: 'push', group: 'R', step: 'R3',
      planck: 'On the Planck side: nothing is named before it is counted.',
      because: 'a body at rest has drift zero while its occupants keep hopping. Push it: the coefficient that fits is forced, I × C = μ × N (R2). Its energy counted from the hops is E = μ × C × N = C × (μ × N). On the grid the push is the wall’s: a walled step keeps the hops and changes the drift by the wall term, read from the field’s own flips',
      therefore: 'E = C × (I × C) = C² × I: the energy counted from the hops is C² times the mass measured by the push. The equation was not assumed and the mass was not named in advance',
      leftText: 'C × (I × C)', rightText: 'C × C × I', left: mul(C, mul(I, C)), right: mul(mul(C, C), I),
      lean: ['RestResponse.coefficient_forced', 'RestResponse.rest_energy', 'WallPush.wall_mass', 'WallPush.rest_fixture'] }),
    // ── M. A body in motion ───────────────────────────────────────────────────────────────
    line({ id: 'pairs', group: 'M', step: 'M1',
      planck: 'On the Planck side: q + m = b on every unit. Here it is the same theorem, not a likeness: each hop is a box with forward reading 1 or 0 at a budget of one hop, and the board’s conservation and covariance theorems give this line.',
      because: 'on one axis every occupant hops forward or back, so N = f + g, and the drift is D = f − g',
      therefore: 'N × N − D × D = 4 × f × g. The budget squared is the drift squared plus four times the opposite pairs, K = f × g: what goes somewhere, and what cancels inside',
      leftText: '(f + g) × (f + g) − (f − g) × (f − g)', rightText: '4 × f × g', left: sub(mul(add(f, g), add(f, g)), mul(sub(f, g), sub(f, g))), right: mul(n(4), mul(f, g)),
      lean: ['TickBudget.tick_conservation', 'TickBudget.pairs_are_the_spread', 'TickBudget.budget_sq'] }),
    line({ id: 'spread', group: 'M', step: 'M2',
      planck: 'On the Planck side: N × QQ − Q × Q, the quanta’s spread times N². The same form.',
      because: 'on any axis, measure each occupant’s hop x from the body’s mean, cleared of division: N × x − X. Squared and added over the N occupants this is N × N × S − 2 × N × X × X + N × X × X',
      therefore: 'N² × (the part within) = N × (N × S − X × X). The part within is the spread of the hops, and with unit hops S adds to N over the three axes: within = N × N − |D|², on every record',
      leftText: 'N × N × S − 2 × N × (X × X) + N × (X × X)', rightText: 'N × (N × S − X × X)',
      left: add(sub(mul(mul(Ns, Ns), S), mul(n(2), mul(Ns, mul(X, X)))), mul(Ns, mul(X, X))), right: mul(Ns, sub(mul(Ns, S), mul(X, X))),
      lean: ['MassShell.one_step_a_tick', 'MassShell.within_eq', 'MassShell.within_is_minus_covariance', 'MassShell.within_append', 'MassShell.within_flatten'] }),
    line({ id: 'shell', group: 'M', step: 'M3',
      planck: 'On the Planck side: N² × covariance = − N² × variance. The size of the budget drops out there; here the drift does.',
      because: 'E = μ × C × N and P = μ × D (R1), and the rest energy read by the push is the part within: (m₀ × C²)² = μ × μ × C × C × (N × N − D × D)',
      therefore: 'E² − C² × P² = m₀² × C⁴. In motion the energy and the momentum both change, and this combination is the mass read by the push, from the records alone; two pushes of one body read one mass',
      leftText: '(μ × C × N) × (μ × C × N) − C × C × (μ × D) × (μ × D)', rightText: 'μ × μ × C × C × (N × N − D × D)',
      left: sub(mul(mul(mu, mul(C, Ns)), mul(mu, mul(C, Ns))), mul(mul(C, C), mul(mul(mu, D), mul(mu, D)))), right: mul(mul(mul(mu, mu), mul(C, C)), sub(mul(Ns, Ns), mul(D, D))),
      lean: ['MassShell.mass_shell', 'RestResponse.moving_mass', 'RestResponse.probe_independent'] }),
  ];

  // ── One record on one axis, in whole numbers: N occupants, `forward` of them hopping forward ──
  const M = B.math, W = B.whole, back = N - forward, drift = Math.abs(forward - back);
  const times = (a, b) => (a === 0 || b === 0 ? W(0) : M.multiply(W(a), W(b)));   // a product with a zero factor is zero
  const budgetSq = times(N, N), betweenSq = times(drift, drift);
  const pairs = times(forward, back), withinSq = forward * back === 0 ? W(0) : M.multiply(W(4), pairs);
  const example = {
    N, forward, back, drift: forward - back, pairs: pairs.toMathString(),
    budgetSq: budgetSq.toMathString(), betweenSq: betweenSq.toMathString(), withinSq: withinSq.toMathString(),
    atRest: forward === back, holds: M.equals(budgetSq, M.add(betweenSq, withinSq)),
  };
  return { derivation, example, holds: derivation.every(x => x.same) && example.holds };
}
