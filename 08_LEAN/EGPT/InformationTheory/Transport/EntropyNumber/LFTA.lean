-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.EntropyNumber.LFTA
public import InformationTheory.EntropyNumber.RotaEntropy

/-!
# Transport of `InformationTheory.EntropyNumber.LFTA`

This file holds the readings of `InformationTheory.EntropyNumber.LFTA` in Mathlib's reals and finitely supported functions: the declarations of that
file that depend on `Classical.choice`, moved here unchanged. The core file is free of choice.

## Declarations

* `factorListC_perm`, `factorListC_count_eq` — the constructive list against Mathlib's.
* `lfta_real`, `fta_via_information` — `log n = Σ_p v_p(n) log p` in `Real.log` and in `Real.logb 2`.
* `recordEquivFactorization` — `PrimeRecord ≃ {f : ℕ →₀ ℕ // ∀ p ∈ f.support, Nat.Prime p}`.
* `boseEquivC_trans_eq` — the `Equiv` back to Mathlib's fundamental theorem of arithmetic.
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

/-- **The seam to Mathlib:** the constructive list is a permutation of `Nat.primeFactorsList`. -/
theorem factorListC_perm {n : ℕ} (hn : n ≠ 0) : List.Perm (factorListC n) n.primeFactorsList :=
  Nat.primeFactorsList_unique (factorListC_prod (Nat.pos_of_ne_zero hn)) (factorListC_primes n)

/-! ### The record as Mathlib's exponent function -/

/-- A prime record read as a finitely supported exponent function: the sorted list as a
multiset, then `Multiset.toFinsupp`; back by `Finsupp.toMultiset` and `Multiset.sort`.
Classical where Mathlib forces it: `Multiset.toFinsupp` is noncomputable. -/
noncomputable def recordEquivFactorization :
    PrimeRecord ≃ { f : ℕ →₀ ℕ // ∀ p ∈ f.support, Nat.Prime p } where
  toFun L := ⟨Multiset.toFinsupp (L.1 : Multiset ℕ), fun p hp => by
    rw [Multiset.toFinsupp_support, Multiset.mem_toFinset, Multiset.mem_coe] at hp
    exact L.2.1 p hp⟩
  invFun f := ⟨Multiset.sort (Multiset.toFinsupp.symm f.1),
    fun p hp => by
      rw [Multiset.mem_sort, Multiset.toFinsupp_symm_apply, Finsupp.mem_toMultiset] at hp
      exact f.2 p hp,
    Multiset.pairwise_sort _ _⟩
  left_inv L := by
    apply Subtype.ext
    show Multiset.sort (Multiset.toFinsupp.symm (Multiset.toFinsupp (L.1 : Multiset ℕ))) = L.1
    rw [AddEquiv.symm_apply_apply]
    exact List.Perm.eq_of_pairwise' (Multiset.pairwise_sort _ _) L.2.2
      (Multiset.coe_eq_coe.1 (Multiset.sort_eq _ _))
  right_inv f := by
    apply Subtype.ext
    show Multiset.toFinsupp (↑(Multiset.sort (Multiset.toFinsupp.symm f.1)) : Multiset ℕ) = f.1
    rw [Multiset.sort_eq, AddEquiv.apply_symm_apply]

/-! ### The Equiv back to the fundamental theorem of arithmetic -/

/-- The multiplicity of `p` in the constructive list is Mathlib's `n.factorization p`. -/
theorem factorListC_count_eq (n : ℕ) (hn : n ≠ 0) (p : ℕ) :
    (factorListC n).count p = n.factorization p := by
  rw [(factorListC_perm hn).count_eq, Nat.primeFactorsList_count_eq]

/-- **The constructive factorisation IS Mathlib's:** the Bose step followed by the record
reading is `Nat.factorizationEquiv`, as an equality of `Equiv`s. -/
theorem boseEquivC_trans_eq :
    boseEquivC.trans recordEquivFactorization = Nat.factorizationEquiv := by
  apply Equiv.ext
  rintro ⟨n, hn⟩
  apply Subtype.ext
  apply Finsupp.ext
  intro p
  show Multiset.toFinsupp (↑(factorListC n) : Multiset ℕ) p = n.factorization p
  rw [Multiset.toFinsupp_apply, Multiset.coe_count, factorListC_count_eq n hn.ne' p]

/-! ### The classical readings -/

/-- `log n = Σ_p v_p(n) log p` in `Real.log`. -/
theorem lfta_real (n : ℕ) (hn : 0 < n) :
    Real.log n = ∑ p ∈ n.primeFactors, (n.factorization p : ℝ) * Real.log p := by
  rw [Real.log_nat_eq_sum_factorization]
  rfl

/-!
Main statement (bits form): Fundamental Theorem of Information
Arithmetic. We state it purely in logarithmic terms; the entropy
version follows by the uniform-entropy bridge.
-/
theorem fta_via_information (n : ℕ) (hn : 1 < n) :
    Real.logb 2 n =
      ∑ p ∈ n.factorization.support,
        (n.factorization p : ℝ)
          * Real.logb 2 p :=
  logb_two_factorization n
    (Nat.lt_trans (Nat.succ_pos 0) hn)

end InformationTheory

#print axioms InformationTheory.factorListC_perm
#print axioms InformationTheory.recordEquivFactorization
#print axioms InformationTheory.boseEquivC_trans_eq
#print axioms InformationTheory.factorListC_count_eq
#print axioms InformationTheory.lfta_real
#print axioms InformationTheory.fta_via_information

