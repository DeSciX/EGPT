-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.EntropyNumber.ContinuumHypothesis
public import InformationTheory.Transport.EntropyNumber.Real
public import Mathlib.Basic.Complex.Basic

/-!
# Traditional: the complex numbers are a constructible type, at the level of the reals

What is stated, exactly:

* (A1) `real_constructible : TypeTheoryConstructible ℝ`: `.powerset .base` is
  `TypeTheoryConstructible EntropyReal` (`EntropyReal` is `EntropyNat → Bool`, which is `Nat_L 1`),
  then `.equiv` across the library's `entropyRealEquivReal`.
* (A2) `complex_constructible : TypeTheoryConstructible ℂ`: `.prod` of two reals, then `.equiv` across
  `Complex.equivRealProd.symm`.
* (A3) `complexEquivLevelOne : ℂ ≃ Nat_L 1`: `ℂ ≃ ℝ × ℝ` (`Complex.equivRealProd`), each real a
  level-one number (`entropyRealEquivReal.symm`), and two Bool-valued readings on the base are one
  reading on the base doubled: `sumNatEquivNat : ℕ ⊕ ℕ ≃ ℕ` (`inl n ↦ 2·n`, `inr n ↦ 2·n + 1`, written
  here), `sumBaseEquivBase : EntropyNat ⊕ EntropyNat ≃ EntropyNat`, and
  `levelOneProdEquiv : Nat_L 1 × Nat_L 1 ≃ Nat_L 1`, written by hand.
* (A4) `complex_arrow_constructible : TypeTheoryConstructible (ℂ → ℂ)`: `.arrow`; the type
  `riemannZeta` lives in is on the staircase.

The pieces `sumNatEquivNat`, `sumBaseEquivBase` and `levelOneProdEquiv` use no `Classical.choice`.
`entropyRealEquivReal` is built from an equality of cardinals by `Classical.choice`, so (A1), (A2),
(A3) and (A4) print `Classical.choice`; this file is in the standard dress (`Traditional/`), outside
the core.
-/

@[expose] public section

namespace InformationTheory
namespace Traditional
namespace ComplexConstructible

/-! ## (A1) The reals -/

/-- (A1) THE REALS ARE CONSTRUCTIBLE: one `powerset` step above the base, then the library's Equiv -/
theorem real_constructible : TypeTheoryConstructible ℝ :=
  TypeTheoryConstructible.equiv (TypeTheoryConstructible.powerset TypeTheoryConstructible.base)
    entropyRealEquivReal

/-! ## (A2) The complex numbers -/

/-- (A2) THE COMPLEX NUMBERS ARE A CONSTRUCTIBLE TYPE, AT THE LEVEL OF THE REALS: a pair of reals,
then `Complex.equivRealProd.symm` -/
theorem complex_constructible : TypeTheoryConstructible ℂ :=
  TypeTheoryConstructible.equiv
    (TypeTheoryConstructible.prod real_constructible real_constructible)
    Complex.equivRealProd.symm

/-! ## (A3) The plane is a number of level one -/

/-- reading a tagged whole number: `inl n ↦ 2·n`, `inr n ↦ 2·n + 1` -/
def sumToNat : ℕ ⊕ ℕ → ℕ
  | Sum.inl n => 2 * n
  | Sum.inr n => 2 * n + 1

/-- the parity reading back: even `m` is `inl (m / 2)`, odd `m` is `inr (m / 2)` -/
def natToSum (m : ℕ) : ℕ ⊕ ℕ :=
  if m % 2 = 0 then Sum.inl (m / 2) else Sum.inr (m / 2)

theorem natToSum_sumToNat : ∀ x : ℕ ⊕ ℕ, natToSum (sumToNat x) = x
  | Sum.inl n => by
      have h1 : 2 * n % 2 = 0 := by omega
      have h2 : 2 * n / 2 = n := by omega
      show (if 2 * n % 2 = 0 then Sum.inl (2 * n / 2) else Sum.inr (2 * n / 2)) = Sum.inl n
      simp only [h1, h2, ↓reduceIte]
  | Sum.inr n => by
      have h1 : ¬ (2 * n + 1) % 2 = 0 := by omega
      have h2 : (2 * n + 1) / 2 = n := by omega
      show (if (2 * n + 1) % 2 = 0 then Sum.inl ((2 * n + 1) / 2)
        else Sum.inr ((2 * n + 1) / 2)) = Sum.inr n
      simp only [h1, h2, ↓reduceIte]

theorem sumToNat_natToSum (m : ℕ) : sumToNat (natToSum m) = m := by
  unfold natToSum
  by_cases h : m % 2 = 0
  · simp only [h, ↓reduceIte]
    show 2 * (m / 2) = m
    omega
  · simp only [h, ↓reduceIte]
    show 2 * (m / 2) + 1 = m
    omega

/-- two copies of `ℕ` are one `ℕ`, by parity, written without choice -/
def sumNatEquivNat : ℕ ⊕ ℕ ≃ ℕ where
  toFun := sumToNat
  invFun := natToSum
  left_inv := natToSum_sumToNat
  right_inv := sumToNat_natToSum

/-- two copies of the base are the base -/
def sumBaseEquivBase : EntropyNat ⊕ EntropyNat ≃ EntropyNat :=
  (Equiv.sumCongr entropyNatEquivNat entropyNatEquivNat).trans
    (sumNatEquivNat.trans entropyNatEquivNat.symm)

/-- the two readings, on the two copies of the base -/
def pairReading (f g : EntropyNat → Bool) : EntropyNat ⊕ EntropyNat → Bool
  | Sum.inl a => f a
  | Sum.inr b => g b

theorem pairReading_split (h : EntropyNat ⊕ EntropyNat → Bool) :
    pairReading (fun a => h (Sum.inl a)) (fun b => h (Sum.inr b)) = h := by
  funext x
  cases x with
  | inl a => rfl
  | inr b => rfl

/-- (A3) TWO READINGS ON THE BASE ARE ONE READING ON THE BASE DOUBLED: `Nat_L 1 × Nat_L 1 ≃ Nat_L 1` -/
def levelOneProdEquiv : Nat_L 1 × Nat_L 1 ≃ Nat_L 1 where
  toFun p := fun e => pairReading p.1 p.2 (sumBaseEquivBase.symm e)
  invFun h := (fun a => h (sumBaseEquivBase (Sum.inl a)), fun b => h (sumBaseEquivBase (Sum.inr b)))
  left_inv p := by
    obtain ⟨f, g⟩ := p
    show ((fun a => pairReading f g (sumBaseEquivBase.symm (sumBaseEquivBase (Sum.inl a)))),
        (fun b => pairReading f g (sumBaseEquivBase.symm (sumBaseEquivBase (Sum.inr b))))) = (f, g)
    simp only [Equiv.symm_apply_apply]
    rfl
  right_inv h := by
    show (fun e => pairReading (fun a => h (sumBaseEquivBase (Sum.inl a)))
        (fun b => h (sumBaseEquivBase (Sum.inr b))) (sumBaseEquivBase.symm e)) = h
    have e1 := pairReading_split (fun x => h (sumBaseEquivBase x))
    funext e
    have e2 := congrFun e1 (sumBaseEquivBase.symm e)
    simp only [Equiv.apply_symm_apply] at e2
    exact e2

/-- (A3) THE PLANE IS A NUMBER OF LEVEL ONE: `ℂ ≃ Nat_L 1` -/
noncomputable def complexEquivLevelOne : ℂ ≃ Nat_L 1 :=
  Complex.equivRealProd.trans
    ((Equiv.prodCongr entropyRealEquivReal.symm entropyRealEquivReal.symm).trans levelOneProdEquiv)

/-- the plane is constructible as the `powerset` step over the base, across (A3) -/
theorem complex_constructible_of_level_one : TypeTheoryConstructible ℂ :=
  TypeTheoryConstructible.equiv (TypeTheoryConstructible.powerset TypeTheoryConstructible.base)
    complexEquivLevelOne.symm

/-! ## (A4) Functions on the plane -/

/-- (A4) FUNCTIONS ON THE PLANE ARE CONSTRUCTIBLE: the type `riemannZeta` lives in -/
theorem complex_arrow_constructible : TypeTheoryConstructible (ℂ → ℂ) :=
  TypeTheoryConstructible.arrow complex_constructible complex_constructible

end ComplexConstructible
end Traditional
end InformationTheory
