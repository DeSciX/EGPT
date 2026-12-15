// Blackbody Bus Station — Planck's cavity read from the top, on @descix/egpt-math-sdk.
// One budget E is taken a level up: "the arrangements that spend exactly E". It pins the
// arrangements (level one) and, for each slot of each mode, how many arrangements hold it
// (level zero). Every count is an exact EGPTReal; nothing is floating point and nothing is divided.
// Each function carries the name of the Lean statement it mirrors:
//   InformationTheory/Physics/OneBudget.lean      (states, Omega, ridesOn, energy_books)
//   InformationTheory/Physics/CavityFromTop.lean  (pinned, heldFam, heldFam_slot, heldFam_none,
//                                                  slots_rides, energy_from_top)
export function createPlanckFromTop(sdk) {
  const R = sdk.EGPTReal, M = sdk.EGPTMath;
  const I = n => R.fromBigInt(BigInt(n));
  const ZERO = R.ZERO, ONE = R.ONE;
  const sum = (L, f) => L.reduce((a, x) => M.add(a, f(x)), ZERO);
  const checkModes = C => { if (!C.every(f => Number.isInteger(f) && f >= 1)) throw new Error('every mode label is a whole number, at least 1'); };

  // OneBudget.states: every arrangement of the budget E over the modes C, each once.
  // An arrangement is the rides on each mode, in order; it spends exactly E.
  function arrangements(C, E) {
    checkModes(C);
    if (C.length === 0) return E === 0 ? [[]] : [];
    const [f, ...rest] = C, out = [];
    for (let k = 0; k * f <= E; k++) for (const s of arrangements(rest, E - k * f)) out.push([k, ...s]);
    return out;
  }

  // OneBudget.Omega for every budget 0..E at once, without listing an arrangement:
  // adding a mode f, Ω(e) gains Ω(e − f) (OneBudget.omega_step).
  function omegaTable(C, E) {
    checkModes(C);
    let row = Array.from({ length: E + 1 }, (_, e) => (e === 0 ? ONE : ZERO));
    for (const f of C) {
      const next = row.slice();
      for (let e = f; e <= E; e++) next[e] = M.add(next[e], next[e - f]);
      row = next;
    }
    return row;
  }
  const omega = (C, E) => omegaTable(C, E)[E];

  // CavityFromTop.heldFam: the pinned arrangements that hold slot j of mode i (rides on i above j),
  // counted on the listing itself.
  const heldFam = (C, E, i, j) => sum(arrangements(C, E), s => (s[i] > j ? ONE : ZERO));

  // The whole reading. For each mode and slot: `held` is counted on the listing; `smaller` is
  // Ω at the budget less j + 1 rides (CavityFromTop.heldFam_slot), or zero when the budget does
  // not reach (heldFam_none). `rides` is OneBudget.ridesOn; `fromSlots` adds the slots
  // (CavityFromTop.slots_rides). `books`: E × Ω = Σ label × rides (CavityFromTop.energy_from_top).
  function fromTop(C, E) {
    const listing = arrangements(C, E), table = omegaTable(C, E), count = table[E];
    const modes = C.map((f, i) => {
      const slots = [];
      for (let j = 0; j < E; j++) {
        const held = sum(listing, s => (s[i] > j ? ONE : ZERO));
        const left = E - (j + 1) * f, smaller = left >= 0 ? table[left] : ZERO;
        slots.push({ slot: j, held, budgetLeft: left >= 0 ? left : null, smaller, holds: M.equals(held, smaller) });
      }
      const rides = sum(listing, s => I(s[i])), fromSlots = sum(slots, x => x.held);
      return { mode: i, label: f, slots, rides, fromSlots, holds: M.equals(rides, fromSlots) && slots.every(x => x.holds) };
    });
    const spent = M.multiply(I(E), count), carried = sum(modes, m => M.multiply(I(m.label), m.rides));
    return {
      modes: C.slice(), budget: E, arrangements: listing, omega: count,
      listed: M.equals(I(listing.length), count),
      byMode: modes,
      books: { spent, carried, holds: M.equals(spent, carried) },
      holds: M.equals(I(listing.length), count) && modes.every(m => m.holds) && M.equals(spent, carried),
    };
  }

  return { arrangements, omegaTable, omega, heldFam, fromTop, equals: (a, b) => M.equals(a, b) };
}
