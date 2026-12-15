-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.RH.OwnPrimes
public import LongWay.Common.TicketCuts
public import LongWay.Fluid.PlanckLaw

/-!
# The older readings of a count's primes are evaluators of the owner

The owner of a count's primes is `EntropyNat.givesItsOwnPrimes : PosEntropyNat ≃ SourceRecord`
(`RH/OwnPrimes.lean`): a count gives its own record, its one arrangement over its own
atoms. Two older objects compute the same fact off the source, and each is here an EVALUATOR of
the owner, proved from it.

1. **The trial-division list** (`factorListC_eq_ownRecord`): for `n ≥ 1`, `factorListC n` is the
   lengths of the record of the count of `n` units, read in non-decreasing order. From it,
   `boseEquivC` agrees with the owner across `entropyNatEquivNat`
   (`boseEquivC_eq_givesItsOwnPrimes`).
2. **The prime test** (`isPrimeBool_iff_atom`): `isPrimeBool k = true` exactly when the count of
   `k` units is an atom; the reading `TicketCuts.pr` through it (`pr_eq_one_iff_atom`).
3. **The count of the owner's space** (`count_space`): the assignments of `space L n` whose rides
   add to `M` number `Nat.multichoose L.length M` when `M ≤ n`, by the space's own recursion
   (leave the first label, or ride it once more) against `Nat.multichoose`'s. The tie to the
   cavity's listing (`count_space_cavity`): the same count as `PlanckLaw.arrangements N M` when
   there are `N + 1` labels, from `PlanckLaw.count_multichoose`. No second listing is built.
The type test of the owner's two types is in `EntropyNumber/OwnPrimesTypeTest.lean`.

No definition here uses fuel, a clock, a sieve, a search in turn, a remainder or a division.
-/

@[expose] public section

set_option linter.unusedSimpArgs false
set_option linter.unnecessarySimpa false
set_option linter.unnecessarySeqFocus false
set_option linter.style.emptyLine false
set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.style.longFile 0
set_option linter.style.show false
set_option linter.style.whitespace false
set_option linter.style.lambdaSyntax false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedVariables false
set_option linter.unusedFintypeInType false
set_option linter.unusedDecidableInType false

namespace InformationTheory

namespace EntropyNat

/-! ### (A1) The trial-division list is the owner's record -/

/-- the product of a reversed list of whole numbers (choice-free form) -/
theorem prod_reverse_C : ∀ (l : List ℕ), l.reverse.prod = l.prod
  | [] => rfl
  | x :: l => by
    rw [List.reverse_cons, List.prod_append, prod_reverse_C l, List.prod_cons, List.prod_cons,
      List.prod_nil, Nat.mul_one, Nat.mul_comm]

/-- **THE EVALUATOR IS THE OWNER'S RECORD.** For a count of `n ≥ 1` units, the trial-division
list `factorListC n` is the lengths of the count's own record, in non-decreasing order. -/
theorem factorListC_eq_ownRecord (n : ℕ) (hn : 0 < n) :
    factorListC n = ((ownRecord (ofNat n)).map toNat).reverse := by
  have hm : 0 < toNat (ofNat n) := by rw [ofNat_toNat]; exact hn
  apply sorted_primes_unique _ _ (factorListC_primes n) ?_ (factorListC_sorted n) ?_ ?_
  · intro p hp
    rw [List.mem_reverse] at hp
    obtain ⟨a, ha, rfl⟩ := List.mem_map.1 hp
    exact (atom_iff_prime a).1 (ownRecord_atoms _ a ha)
  · rw [List.pairwise_reverse, List.pairwise_map]
    exact ownRecord_sorted _
  · rw [factorListC_prod hn, prod_reverse_C, ← toNat_joinRecord, joinRecord_ownRecord _ hm,
      ofNat_toNat]

/-- **`boseEquivC` IS AN EVALUATOR OF THE OWNER**: across `entropyNatEquivNat`, its record of a
positive count is the owner's record of that count, read in non-decreasing order. -/
theorem boseEquivC_eq_givesItsOwnPrimes (m : PosEntropyNat) :
    (boseEquivC ⟨entropyNatEquivNat m.1, m.2⟩).1 =
      ((givesItsOwnPrimes m).1.map entropyNatEquivNat).reverse := by
  show factorListC (toNat m.1) = ((ownRecord m.1).map toNat).reverse
  rw [factorListC_eq_ownRecord (toNat m.1) m.2, toNat_ofNat]

/-! ### (A2) The prime test is the atom -/

/-- **THE PRIME TEST IS AN EVALUATOR OF THE ATOM.** -/
theorem isPrimeBool_iff_atom (k : ℕ) : isPrimeBool k = true ↔ Atom (ofNat k) := by
  rw [isPrimeBool_eq_true_iff, atom_iff_prime, ofNat_toNat]

/-- the reading `TicketCuts.pr`, through the test: `1` exactly on an atom -/
theorem pr_eq_one_iff_atom (k : ℕ) : TicketCuts.pr k = 1 ↔ Atom (ofNat k) := by
  rw [← isPrimeBool_iff_atom]
  unfold TicketCuts.pr
  cases isPrimeBool k <;> decide

/-! ### (A3) The multichoose count on the owner's space -/

/-- the assignments over `a :: L` with rides adding to `M`, by the first label's rides -/
theorem length_space_cons (a : EntropyNat) (L : List EntropyNat) (n M : ℕ) :
    ((space (a :: L) n).filter (fun rs => decide (rs.sum = M))).length =
      ((List.range (n + 1)).map
        (fun r => ((space L n).filter (fun rs => decide (r + rs.sum = M))).length)).sum := by
  show (List.filter _ ((List.range (n + 1)).flatMap (fun r => (space L n).map (r :: ·)))).length = _
  rw [List.filter_flatMap, List.length_flatMap]
  congr 1
  apply List.map_congr_left
  intro r _
  rw [List.filter_map, List.length_map]
  rfl

theorem rides_zero (L : List EntropyNat) (n M : ℕ) :
    ((space L n).filter (fun rs => decide (0 + rs.sum = M))).length =
      ((space L n).filter (fun rs => decide (rs.sum = M))).length := by
  congr 1
  apply List.filter_congr
  intro rs _
  rw [Nat.zero_add]

theorem rides_succ (L : List EntropyNat) (n M r : ℕ) :
    ((space L n).filter (fun rs => decide (r + 1 + rs.sum = M + 1))).length =
      ((space L n).filter (fun rs => decide (r + rs.sum = M))).length := by
  congr 1
  apply List.filter_congr
  intro rs _
  apply decide_eq_decide.2
  rw [Nat.add_right_comm r 1 rs.sum]
  exact ⟨Nat.succ.inj, fun h => h ▸ rfl⟩

theorem rides_over (L : List EntropyNat) (n M r : ℕ) (h : M < r) :
    ((space L n).filter (fun rs => decide (r + rs.sum = M))).length = 0 := by
  rw [filter_eq_nil_of _ _ (fun rs _ hrs => ?_)]
  · rfl
  rw [decide_eq_true_iff] at hrs
  omega

/-- no units: only the assignment that rides nothing on the first label -/
theorem space_step_zero (a : EntropyNat) (L : List EntropyNat) (n : ℕ) :
    ((space (a :: L) n).filter (fun rs => decide (rs.sum = 0))).length =
      ((space L n).filter (fun rs => decide (rs.sum = 0))).length := by
  rw [length_space_cons, List.range_succ_eq_map, List.map_cons, List.sum_cons, rides_zero,
    List.map_map]
  have : ((List.range n).map ((fun r => ((space L n).filter
      (fun rs => decide (r + rs.sum = 0))).length) ∘ Nat.succ)).sum = 0 := by
    apply List.sum_eq_zero
    intro x hx
    obtain ⟨r, _, rfl⟩ := List.mem_map.1 hx
    exact rides_over L n 0 (r + 1) (Nat.succ_pos r)
  rw [this, Nat.add_zero]

/-- **THE STEP OF THE SPACE**: the assignments over `a :: L` with rides adding to `M + 1` either
leave `a` (rides adding to `M + 1` over `L`) or ride `a` once more (rides adding to `M` over
`a :: L`). -/
theorem space_step_succ (a : EntropyNat) (L : List EntropyNat) (n M : ℕ) (h : M + 1 ≤ n) :
    ((space (a :: L) n).filter (fun rs => decide (rs.sum = M + 1))).length =
      ((space L n).filter (fun rs => decide (rs.sum = M + 1))).length +
        ((space (a :: L) n).filter (fun rs => decide (rs.sum = M))).length := by
  have e1 : ((List.range (n + 1)).map (fun r => ((space L n).filter
        (fun rs => decide (r + rs.sum = M + 1))).length)).sum =
      ((space L n).filter (fun rs => decide (0 + rs.sum = M + 1))).length +
        ((List.range n).map (fun r => ((space L n).filter
          (fun rs => decide (r + 1 + rs.sum = M + 1))).length)).sum := by
    rw [List.range_succ_eq_map, List.map_cons, List.sum_cons, List.map_map]
    rfl
  have e2 : ((List.range (n + 1)).map (fun r => ((space L n).filter
        (fun rs => decide (r + rs.sum = M))).length)).sum =
      ((List.range n).map (fun r => ((space L n).filter
        (fun rs => decide (r + rs.sum = M))).length)).sum +
        ((space L n).filter (fun rs => decide (n + rs.sum = M))).length := by
    rw [List.range_succ, List.map_append, List.sum_append, List.map_singleton, List.sum_singleton]
  rw [length_space_cons, length_space_cons, e1, e2, rides_zero, rides_over L n M n h,
    Nat.add_zero]
  congr 1
  apply congrArg List.sum
  apply List.map_congr_left
  intro r _
  exact rides_succ L n M r

/-- **THE MULTICHOOSE COUNT ON THE OWNER'S SPACE.** The assignments of `space L n` whose rides
add to `M` number `Nat.multichoose L.length M`, when `M ≤ n`. -/
theorem count_space : ∀ (L : List EntropyNat) (n M : ℕ), M ≤ n →
    ((space L n).filter (fun rs => decide (rs.sum = M))).length = Nat.multichoose L.length M
  | [], n, 0, _ => by
    show (List.filter (fun rs => decide (rs.sum = 0)) [[]]).length = Nat.multichoose 0 0
    rw [Nat.multichoose_zero_right]
    rfl
  | [], n, M + 1, _ => by
    show (List.filter (fun rs => decide (rs.sum = M + 1)) [[]]).length = Nat.multichoose 0 (M + 1)
    rw [Nat.multichoose_zero_succ,
      List.filter_cons_of_neg (by rw [decide_eq_true_iff]; intro h; exact Nat.succ_ne_zero M h.symm)]
    rfl
  | a :: L, n, M, h => by
    induction M with
    | zero =>
      rw [space_step_zero, count_space L n 0 (Nat.zero_le n)]
      rw [Nat.multichoose_zero_right, Nat.multichoose_zero_right]
    | succ M ih =>
      rw [space_step_succ a L n M h, count_space L n (M + 1) h, ih (Nat.le_of_succ_le h), List.length_cons,
        Nat.multichoose_succ_succ]

/-- **THE TIE TO THE CAVITY'S LISTING.** Over `N + 1` labels, the assignments of the space whose
rides add to `M` number the cavity's arrangements of `M` units in `N + 1` boxes
(`PlanckLaw.count_multichoose`). -/
theorem count_space_cavity (L : List EntropyNat) (N n M : ℕ) (hL : L.length = N + 1)
    (h : M ≤ n) :
    ((space L n).filter (fun rs => decide (rs.sum = M))).length =
      (Physics.PlanckLaw.arrangements N M).length := by
  rw [count_space L n M h, Physics.PlanckLaw.count_multichoose, hL]

end EntropyNat

end InformationTheory
