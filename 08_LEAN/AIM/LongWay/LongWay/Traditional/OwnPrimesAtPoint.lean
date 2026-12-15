-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Traditional.ZetaIsSource
public import LongWay.Traditional.EntropyComplexTie

/-!
# Traditional: the source's own-primes member, read at a point

The abstract source presents its own primes: every count within the budget is the join of exactly
one record of atoms (`IIDParticleSource.ownPrimes`, the class's member, computed from the budget).
This file reads that member at a point of the plane, for any instance of the source.

* `term_through_member`: for every count within the budget, the ONE record the member gives is the
  record over whose atoms the count's term is the product of the atoms' terms, at every rate.
* `recordOf`, `recordOf_join`, `budget_sum_records`: the budget's records are the records whose
  join is within the budget, one for each count within the budget and no other; the budget's own
  sum is the sum over those records. No record of a budget joins beyond the budget.
* `EntropyComplex.term_parts_through_member`: at the point a top-form object reads as, the real
  part (the share) acts on the count as a whole, and the imaginary part acts on it atom by atom
  through the one record the member gives.

Nothing here is a statement about the zeros of `riemannZeta`, and nothing here states or proves
`RiemannHypothesis`. Mathlib's complex powers are used; statements print `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Traditional
namespace OwnPrimesAtPoint

open EntropyNat

/-- **THE MEMBER READ AT A RATE**: on any instance of the source of budget `2^t`, for every count
within the budget there is exactly one record with that count as its join (the class's member),
and the count read at the rate `s` is the product, over that record's atoms, of each atom read at
the rate `s` -/
theorem term_through_member (α : Type) (t : ℕ) [inst : IIDParticleSource α t]
    (m : {m : PosEntropyNat // EntropyNat.toNat m.1 ≤ 2 ^ t}) (s : ℂ) :
    ∃! L : SourceRecord, EntropyNat.joinRecord L.1 = m.1.1 ∧
      ((EntropyNat.toNat m.1.1 : ℕ) : ℂ) ^ s
        = (L.1.map fun a => ((EntropyNat.toNat a : ℕ) : ℂ) ^ s).prod := by
  obtain ⟨L, hL, hu⟩ := @IIDParticleSource.ownPrimes α t inst m
  refine ⟨L, ⟨hL, ?_⟩, fun L' h => hu L' h.1⟩
  have h : EntropyNat.toNat m.1.1 = (L.1.map EntropyNat.toNat).prod := by
    rw [← toNat_joinRecord, hL]
  rw [h, ZetaIsSource.natCast_list_prod_cpow, List.map_map]
  rfl

/-- a count of `k` units, `1 ≤ k ≤ 2^t`, as a count within the budget -/
def withinBudget (t : ℕ) (k : {k : ℕ // k ∈ Finset.Icc 1 (2 ^ t)}) :
    {m : PosEntropyNat // EntropyNat.toNat m.1 ≤ 2 ^ t} :=
  ⟨⟨EntropyNat.ofNat k.1, by rw [ofNat_toNat]; exact (Finset.mem_Icc.1 k.2).1⟩, by
    show EntropyNat.toNat (EntropyNat.ofNat k.1) ≤ 2 ^ t
    rw [ofNat_toNat]; exact (Finset.mem_Icc.1 k.2).2⟩

/-- THE RECORD THE MEMBER GIVES: for a count within the budget, the one record the instance's
own-primes member says exists -/
noncomputable def recordOf (α : Type) (t : ℕ) [inst : IIDParticleSource α t]
    (m : {m : PosEntropyNat // EntropyNat.toNat m.1 ≤ 2 ^ t}) : SourceRecord :=
  (@IIDParticleSource.ownPrimes α t inst m).exists.choose

/-- the record the member gives joins to the count -/
theorem recordOf_join (α : Type) (t : ℕ) [inst : IIDParticleSource α t]
    (m : {m : PosEntropyNat // EntropyNat.toNat m.1 ≤ 2 ^ t}) :
    EntropyNat.joinRecord (recordOf α t m).1 = m.1.1 :=
  (@IIDParticleSource.ownPrimes α t inst m).exists.choose_spec

/-- **THE BUDGET'S OWN SUM IS THE SUM OVER ITS RECORDS**: the records of a budget are the records
whose join is within the budget, one for each count within the budget and no other (the class's
member). The budget's own sum, each count read at the rate `−s`, is the sum over those records of
the product of the atoms' terms. The same `2^t` things, counted once -/
theorem budget_sum_records (α : Type) (t : ℕ) [inst : IIDParticleSource α t] (s : ℂ) :
    ∑ k ∈ Finset.Icc 1 (2 ^ t), ((k : ℕ) : ℂ) ^ (-s)
      = ∑ k ∈ (Finset.Icc 1 (2 ^ t)).attach,
          ((recordOf α t (withinBudget t k)).1.map fun a =>
            ((EntropyNat.toNat a : ℕ) : ℂ) ^ (-s)).prod := by
  rw [← Finset.sum_attach]
  refine Finset.sum_congr rfl fun k _ => ?_
  have h : k.1 = ((recordOf α t (withinBudget t k)).1.map EntropyNat.toNat).prod := by
    rw [← toNat_joinRecord, recordOf_join]
    show k.1 = EntropyNat.toNat (EntropyNat.ofNat k.1)
    rw [ofNat_toNat]
  refine (congrArg (fun n : ℕ => (n : ℂ) ^ (-s)) h).trans ?_
  show (((((recordOf α t (withinBudget t k)).1.map EntropyNat.toNat).prod : ℕ) : ℂ)) ^ (-s) = _
  rw [ZetaIsSource.natCast_list_prod_cpow, List.map_map]
  rfl

end OwnPrimesAtPoint
end Traditional

open Traditional in
/-- **THE TWO PARTS AT THE OBJECT'S POINT, THROUGH THE MEMBER**: on an instance at the top form of
budget `2^t`, for every count within the budget and every object `z`, the count's term at the
point `z` reads as is the count read at the share (the real part, acting on the count as a whole)
times the product, over the atoms of the one record the member gives, of each atom read at the
imaginary part -/
theorem EntropyComplex.term_parts_through_member (t : ℕ) [inst : IIDParticleSource EntropyComplex t]
    (m : {m : PosEntropyNat // EntropyNat.toNat m.1 ≤ 2 ^ t}) (z : EntropyComplex) :
    ∃! L : SourceRecord, EntropyNat.joinRecord L.1 = m.1.1 ∧
      ((EntropyNat.toNat m.1.1 : ℕ) : ℂ) ^ (-z.plane)
        = ((EntropyNat.toNat m.1.1 : ℕ) : ℂ) ^ (-(z.plane.re : ℂ))
          * (L.1.map fun a =>
              ((EntropyNat.toNat a : ℕ) : ℂ) ^ (-((z.plane.im : ℂ) * Complex.I))).prod := by
  obtain ⟨L, ⟨hL, hterm⟩, hu⟩ := OwnPrimesAtPoint.term_through_member EntropyComplex t m
    (-((z.plane.im : ℂ) * Complex.I))
  refine ⟨L, ⟨hL, ?_⟩, fun L' h => ?_⟩
  · have hm : ((EntropyNat.toNat m.1.1 : ℕ) : ℂ) ≠ 0 :=
      Nat.cast_ne_zero.mpr (Nat.pos_iff_ne_zero.mp m.1.2)
    rw [← hterm, ← Complex.cpow_add _ _ hm]
    congr 1
    conv_lhs => rw [← Complex.re_add_im z.plane]
    ring
  · obtain ⟨L0, _, hu0⟩ := @IIDParticleSource.ownPrimes EntropyComplex t inst m
    rw [hu0 L' h.1, hu0 L hL]

end InformationTheory
