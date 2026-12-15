// Whole-number RH in the Black-Body Bus Station: one student's hand-in, built on bus-station.js.
//
// THE QUESTION. One population: the energy units of one budget. Each unit carries two pieces of
// information, its quantum's and its mode's. How do the two vary together over the population?
//
// THE METHOD. Algebra on the whole population, in the shape of Rota's proof of the entropy theorem:
// the price of information first, then one unit, then the sums over the population. Every line is an
// identity in symbols. Its two sides are expanded to one normal form, so it holds for every budget,
// every box and every price at once. No line is supported by trying it at chosen values.
//
// The symbols:
//   t      the levels: the budget is 2^t units           b      the budget's information
//   w      the units in one box                          q      the quantum's information of a unit there
//   N      Σ w        the units                          Q      Σ w·q      the quanta's information, added
//   QQ     Σ w·q·q                                       M, QM, MM   the same sums for the modes, derived
export function wholeNumberRH(B, { t = 1000000, k = 1 } = {}) {
  const A = B.algebra, s = A.sym, n = A.num, add = A.add, sub = A.sub, mul = A.mul;
  const [b, w, q, N, Q, QQ, T, c1, c2, cp, cm] = ['b', 'w', 'q', 'N', 'Q', 'QQ', 't', 'c(1)', 'c(2)', 'c(p)', 'c(m)'].map(s);
  const line = o => ({ ...o, leftForm: A.text(o.left), rightForm: A.text(o.right), same: A.same(o.left, o.right) });

  // the modes' sums, each derived from the quanta's by one rewrite inside a box, then added over the boxes
  const M = sub(mul(b, N), Q);                                          // Σ w·(b − q)
  const QM = sub(mul(b, Q), QQ);                                        // Σ w·q·(b − q)
  const MM = add(sub(mul(mul(b, b), N), mul(n(2), mul(b, Q))), QQ);     // Σ w·(b − q)·(b − q)

  const derivation = [
    // ── A. The price of information ──────────────────────────────────────────────────────
    line({ id: 'one', group: 'A', step: 'A1',
      rota: 'Rota’s first fact: the partition with one block has entropy zero, f(1) = 0.',
      because: 'the price adds when numbers multiply, and 1 = 1 × 1, so c(1) = c(1) + c(1)',
      therefore: 'taking c(1) from both sides, one unit alone carries no information: c(1) = 0',
      leftText: '(c(1) + c(1)) − c(1)', rightText: 'c(1)', left: sub(add(c1, c1), c1), right: c1,
      lean: ['LogRatio.cost_one'] }),
    line({ id: 'halves', group: 'A', step: 'A2',
      rota: 'Rota’s refinement: split every block of a uniform partition into n equal parts, k times over, and f(nᵏ) = k · f(n). Here n = 2.',
      because: 'a budget of 2ᵗ⁺¹ units is two budgets of 2ᵗ joined, and the price adds at the join: c(2ᵗ⁺¹) = c(2) + c(2ᵗ); and suppose c(2ᵗ) = t × c(2)',
      therefore: 'c(2ᵗ⁺¹) = (t + 1) × c(2). It starts at c(2⁰) = c(1) = 0 (A1), so at every t the budget’s information is b = t × c(2)',
      leftText: 'c(2) + t × c(2)', rightText: '(t + 1) × c(2)', left: add(c2, mul(T, c2)), right: mul(add(T, n(1)), c2),
      lean: ['Conservation.read_board_budget', 'LogRatio.read_budget'] }),
    line({ id: 'families', group: 'A', step: 'A3', part: 1,
      rota: 'Not in Rota’s proof. This is the first part of whole-number RH: what the modes are.',
      because: 'every whole number is one bundle of prime families with their rides, every bundle is the bundle of exactly one number, and the price adds each time a family p is taken off: c(p × m) = c(p) + c(m)',
      therefore: 'the price of a quantum is its rides, each at its family’s charge: c(n) = Σ rides(p) × c(p). The prime families are the distinct modes, and a price is fixed by what it charges each of them',
      leftText: 'c(p) + (c(p) + c(m))', rightText: '2 × c(p) + c(m)', left: add(cp, add(cp, cm)), right: add(mul(n(2), cp), cm),
      lean: ['boseEquivC', 'lfta_C', 'cost_by_prime_record', 'cost_list_prod'] }),
    // ── B. One unit ───────────────────────────────────────────────────────────────────────
    line({ id: 'unit', group: 'B', step: 'B1',
      rota: 'Rota’s property 4 read on one unit: H(π) = H(σ) + H(π|σ). Telling a unit apart in two stages costs what telling it apart at once costs.',
      because: 'a unit in a box of a units is told apart in two stages: its box, at the mode’s information m, then the unit inside the box, at the quantum’s information q = c(a). The two stages single out one unit among all 2ᵗ, which costs b. So the mode’s information is what b leaves after q: m = b − q',
      therefore: 'on every unit of the population, q + m = b',
      leftText: 'q + (b − q)', rightText: 'b', left: add(q, sub(b, q)), right: b,
      lean: ['LogRatio.unit_conservation', 'LogRatio.board_unit_conservation', 'LogRatio.read_quantum', 'LogRatio.read_mode', 'LogRatio.read_same'] }),
    // ── C. The whole population ───────────────────────────────────────────────────────────
    line({ id: 'modes', group: 'C', step: 'C1',
      rota: 'Rota’s rational case: every block is counted in units of the common denominator N, so nothing is divided.',
      because: 'a box of w units adds w × (b − q) to the modes’ information, and a sum over the boxes is taken box by box',
      therefore: 'the modes’ information added over the population is M = b × N − Q',
      leftText: 'w × (b − q)', rightText: 'b × w − w × q', left: mul(w, sub(b, q)), right: sub(mul(b, w), mul(w, q)),
      lean: ['Conservation.modes', 'Conservation.conservation'] }),
    line({ id: 'conservation', group: 'C', step: 'C2',
      rota: 'Rota’s closing line, H(σ) = f(N) − Σ pᵢ f(aᵢ), multiplied through by N.',
      because: 'M = b × N − Q (C1)',
      therefore: 'Q + M = b × N: added over the population, the quanta’s information and the modes’ information are the budget’s, unit for unit',
      leftText: 'Q + (b × N − Q)', rightText: 'b × N', left: add(Q, M), right: mul(b, N),
      lean: ['Conservation.conservation'] }),
    line({ id: 'products', group: 'C', step: 'C3',
      rota: 'Population algebra: the sum of products, written through the same substitution.',
      because: 'a box of w units adds w × q × (b − q) to the sum of products',
      therefore: 'the sum of products over the population is QM = b × Q − QQ',
      leftText: 'w × q × (b − q)', rightText: 'b × (w × q) − w × q × q', left: mul(mul(w, q), sub(b, q)), right: sub(mul(b, mul(w, q)), mul(mul(w, q), q)),
      lean: ['Conservation.quantaModes_eq'] }),
    line({ id: 'covariance', group: 'C', step: 'C4', part: 2,
      rota: 'Population algebra: covariance is the mean of the product less the product of the means. Multiplied through by N², it is N × QM − Q × M.',
      because: 'QM = b × Q − QQ (C3) and M = b × N − Q (C1)',
      therefore: 'N² × covariance(quanta, modes) = − N² × variance(quanta). The terms in b cancel: the answer does not depend on the size of the budget',
      leftText: 'N × (b × Q − QQ) − Q × (b × N − Q)', rightText: '−(N × QQ − Q × Q)', left: sub(mul(N, QM), mul(Q, M)), right: A.neg(sub(mul(N, QQ), mul(Q, Q))),
      lean: ['Conservation.covariance_is_minus_variance', 'Conservation.board_covariance_is_minus_variance'] }),
    line({ id: 'modesSq', group: 'C', step: 'C5',
      rota: 'Population algebra: the modes’ sum of squares.',
      because: 'a box of w units adds w × (b − q) × (b − q) to the modes’ sum of squares',
      therefore: 'MM = b × b × N − 2 × b × Q + QQ',
      leftText: 'w × (b − q) × (b − q)', rightText: 'b × b × w − 2 × b × (w × q) + w × q × q',
      left: mul(mul(w, sub(b, q)), sub(b, q)), right: add(sub(mul(mul(b, b), w), mul(n(2), mul(b, mul(w, q)))), mul(mul(w, q), q)),
      lean: ['Conservation.modesSq_eq'] }),
    line({ id: 'spreads', group: 'C', step: 'C6', part: 2,
      rota: 'Population algebra: variance is the mean of the square less the square of the mean.',
      because: 'MM = b × b × N − 2 × b × Q + QQ (C5) and M = b × N − Q (C1)',
      therefore: 'N² × variance(modes) = N² × variance(quanta): the two readings have the same spread, so they move against each other one for one',
      leftText: 'N × (b × b × N − 2 × b × Q + QQ) − (b × N − Q) × (b × N − Q)', rightText: 'N × QQ − Q × Q', left: sub(mul(N, MM), mul(M, M)), right: sub(mul(N, QQ), mul(Q, Q)),
      lean: ['Conservation.equal_spreads'] }),
  ];

  // ── The example number: a budget of 2^t energy units, t = 1,000,000 unless told otherwise ──
  // Nothing is listed. The budget is held as one exact whole number, the box's count by its own formula,
  // and the informations as expressions in the families' charges c(p), which stay symbols.
  const budget = B.boardUnits(t), units = B.boxUnitsAt(t, k), record = B.primeRecord(units);
  const bForm = mul(n(t), s('c(2)'));                                           // A2 at this t
  const qForm = record.reduce((acc, e) => add(acc, mul(n(e.rides), s('c(' + e.family + ')'))), n(0));   // A3 on this box
  const mForm = sub(bForm, qForm);                                               // B1
  const asWholeNumbers = B.unitConservation(budget, units);                      // B1 as a pair of whole numbers
  const example = {
    t, k, boxes: t + 1, binaryDigits: t + 1, units, record,
    budgetInformation: A.text(bForm), quantumInformation: A.text(qForm), modeInformation: A.text(mForm),
    sum: A.text(add(qForm, mForm)), sumIsBudget: A.same(add(qForm, mForm), bForm), asWholeNumbers: asWholeNumbers.holds,
  };

  const partOne = derivation.filter(x => x.part === 1).every(x => x.same);
  const partTwo = derivation.filter(x => x.part === 2).every(x => x.same);
  return { derivation, example, partOne, partTwo, holds: derivation.every(x => x.same) && example.sumIsBudget && example.asWholeNumbers };
}
