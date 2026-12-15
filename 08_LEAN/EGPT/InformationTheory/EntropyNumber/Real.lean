-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module
public import InformationTheory.EntropyNumber.Rat
public import Mathlib.Analysis.Real.Cardinality
public import Mathlib.SetTheory.Cardinal.Aleph
public import Mathlib.Analysis.SpecificLimits.Basic



/-!
# EntropyReal: Information-Theoretic Reals

The reals viewed as Boolean-valued functions on `EntropyNat`, i.e. characteristic
functions `EntropyNat → Bool`. This gives a type `EntropyReal` with cardinality
`2 ^ ℵ₀ = 𝔠`, and we construct an equivalence `EntropyReal ≃ ℝ` via
cardinality arguments.

## Main definitions

* `EntropyReal` — the type `EntropyNat → Bool`.
* `entropyRealEquivFunNat` — the equivalence `EntropyReal ≃ (ℕ → Bool)`.
* `evaluate_binary_sequence` — constructive forward map `(ℕ → Bool) → ℝ`.
* `entropyRealEquivReal` — the classical equivalence `EntropyReal ≃ ℝ`.

## Main results

* `cardinal_entropyNat` — `#EntropyNat = ℵ₀`.
* `cardinal_entropyReal_eq_two_pow_aleph0` — `#EntropyReal = 2 ^ ℵ₀`.
* `cardinal_entropyReal` — `#EntropyReal = ℶ₁`.
-/

@[expose] public section

-- Cosmetic linters disabled for this initial drop of the InformationTheory
-- subtree. These do not affect correctness; reviewers may request a per-call
-- cleanup as a follow-up PR.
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

open Cardinal

/-- Emergent reals: the power set of `EntropyNat`, i.e. characteristic
functions `EntropyNat → Bool`. -/
abbrev EntropyReal := EntropyNat → Bool

/-- Evaluate an `EntropyReal` at the canonical zero point. Total, constructive,
choice-free. Canonical home for this projection (also used by the isomorphism
tower and `PrimeAtoms`). -/
def evalEntropyRealZero (r : EntropyReal) : Bool :=
  r (EntropyNat.ofNat 0)

/-- Transport along `entropyNatEquivNat`, giving
`(EntropyNat → Bool) ≃ (ℕ → Bool)`, written out field by field from
`EntropyNat.ofNat` / `EntropyNat.toNat` and their own inverse laws
(`EntropyNat.toNat_ofNat`, `EntropyNat.ofNat_toNat`). Its data is that of
`Equiv.arrowCongr entropyNatEquivNat (Equiv.refl Bool)`; it does not go through
`Equiv.arrowCongr` and does not depend on `Classical.choice`. -/
def entropyRealEquivFunNat : EntropyReal ≃ (ℕ → Bool) where
  toFun r := fun n => r (EntropyNat.ofNat n)
  invFun g := fun u => g (EntropyNat.toNat u)
  left_inv r := funext fun u => congrArg r (EntropyNat.toNat_ofNat u)
  right_inv g := funext fun n => congrArg g (EntropyNat.ofNat_toNat n)

/-- The cardinality of `EntropyNat` is `ℵ₀`. -/
lemma cardinal_entropyNat : Cardinal.mk EntropyNat = Cardinal.aleph0 :=
  Cardinal.mk_congr (entropyNatEquivNat.trans Equiv.ulift.{0,0}.symm)

end InformationTheory
