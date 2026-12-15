-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.FieldLevel
public import InformationTheory.EntropyNumber.ContinuumHypothesis

/-!
# A field over all the cells is one powerset step above the base

The channels of the whole grid, `(Fin 3 → ℤ) × Hop` (a cell with a hop), are the base of the
number system, `EntropyNat`, in other dress; a field `FieldLevel.Field` is a Bool-valued reading on
them, so it is the `powerset` step over the base, the level `Nat_L 1`.

* (C1) `channelsEquiv : (Fin 3 → ℤ) × Hop ≃ EntropyNat`, composed of: `ℤ ≃ ℕ`
  (`Equiv.intEquivNat`), a pairing `pairEquiv : ℕ × ℕ ≃ ℕ` written here (the diagonal
  enumeration: `pair (a, b) = tri (a + b) + a`, its inverse `unpair` the walk along the diagonals
  by `next`), `Fin 3 → ℤ ≃ ℤ × ℤ × ℤ` (`cellsEquivTriple`), `Bool × ℕ ≃ ℕ`
  (`Equiv.boolProdNatEquivNat`), `Fin 3 × ℕ ≃ ℕ` (`fin3ProdNatEquiv`, `(i, n) ↦ 3·n + i`), and
  `entropyNatEquivNat`.
* (C2) `field_constructible : TypeTheoryConstructible Field`: `.base`, `.equiv` across
  `channelsEquiv.symm`, `.powerset`, `.equiv` across the curry.
* (C3) `fieldEquivLevelOne : Field ≃ Nat_L 1`: `Nat_L 1` is `EntropyNat → Bool` by definition;
  the Equiv is the curry followed by precomposition with `channelsEquiv.symm`, written by hand.
  No statement about cardinals is made here.

No statement here uses `Classical.choice` (Mathlib's `Nat.pairEquiv` and `Equiv.arrowCongr` do,
so neither is used).
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace FieldConstructible

open MassShell FieldLevel

/-! ## (C1) The channels are the base -/

/-- the triangular numbers, by recursion: `tri s = 0 + 1 + … + s` -/
def tri : ℕ → ℕ
  | 0 => 0
  | s + 1 => tri s + s + 1

/-- the place of `(a, b)` in the walk along the diagonals -/
def pair (p : ℕ × ℕ) : ℕ := tri (p.1 + p.2) + p.1

/-- one step along the diagonals: `(a, 0) ↦ (0, a + 1)`, `(a, b + 1) ↦ (a + 1, b)` -/
def next : ℕ × ℕ → ℕ × ℕ
  | (a, 0) => (0, a + 1)
  | (a, b + 1) => (a + 1, b)

/-- the walk along the diagonals, `n` steps from `(0, 0)` -/
def unpair : ℕ → ℕ × ℕ
  | 0 => (0, 0)
  | n + 1 => next (unpair n)

theorem pair_next : ∀ p : ℕ × ℕ, pair (next p) = pair p + 1
  | (a, 0) => by
      show tri (0 + (a + 1)) + 0 = tri (a + 0) + a + 1
      rw [Nat.zero_add, Nat.add_zero]
      show tri a + a + 1 + 0 = tri a + a + 1
      rfl
  | (a, b + 1) => by
      show tri (a + 1 + b) + (a + 1) = tri (a + (b + 1)) + a + 1
      rw [Nat.add_right_comm a 1 b, Nat.add_assoc a b 1]
      rfl

theorem pair_unpair : ∀ n : ℕ, pair (unpair n) = n
  | 0 => rfl
  | n + 1 => by
      show pair (next (unpair n)) = n + 1
      rw [pair_next, pair_unpair n]

theorem unpair_succ (n : ℕ) : unpair (n + 1) = next (unpair n) := rfl

theorem unpair_pair_sum : ∀ s : ℕ, ∀ a b : ℕ, a + b = s → unpair (pair (a, b)) = (a, b)
  | 0, a, b, h => by
      have ha : a = 0 := by omega
      have hb : b = 0 := by omega
      subst ha; subst hb; rfl
  | s + 1, a, b, h => by
      induction a generalizing b with
      | zero =>
        match b, h with
        | b' + 1, h =>
          have e : pair (0, b' + 1) = pair (b', 0) + 1 := by
            rw [← pair_next]; rfl
          rw [e, unpair_succ, unpair_pair_sum s b' 0 (by omega)]
          rfl
      | succ a ih =>
        have e : pair (a + 1, b) = pair (a, b + 1) + 1 := by
          rw [← pair_next]; rfl
        rw [e, unpair_succ, ih (b + 1) (by omega)]
        rfl

theorem unpair_pair (p : ℕ × ℕ) : unpair (pair p) = p :=
  unpair_pair_sum (p.1 + p.2) p.1 p.2 rfl

/-- the pairing of `ℕ` with itself, the diagonal walk, written without choice -/
def pairEquiv : ℕ × ℕ ≃ ℕ where
  toFun := pair
  invFun := unpair
  left_inv := unpair_pair
  right_inv := pair_unpair

/-- a cell is three integers -/
def cellsEquivTriple : (Fin 3 → ℤ) ≃ ℤ × ℤ × ℤ :=
  (Fin.consEquiv (fun _ : Fin 3 => ℤ)).symm.trans
    (Equiv.prodCongr (Equiv.refl ℤ) (finTwoArrowEquiv ℤ))

/-- a cell is one whole number -/
def cellsEquivNat : (Fin 3 → ℤ) ≃ ℕ :=
  cellsEquivTriple.trans
    ((Equiv.prodCongr Equiv.intEquivNat (Equiv.prodCongr Equiv.intEquivNat Equiv.intEquivNat)).trans
      ((Equiv.prodCongr (Equiv.refl ℕ) pairEquiv).trans pairEquiv))

/-- an axis with a whole number is a whole number: `(i, n) ↦ 3·n + i` -/
def fin3ProdNatEquiv : Fin 3 × ℕ ≃ ℕ where
  toFun p := 3 * p.2 + p.1.val
  invFun m := (⟨m % 3, Nat.mod_lt m (by decide)⟩, m / 3)
  left_inv p := by
    obtain ⟨⟨i, hi⟩, n⟩ := p
    have h1 : (3 * n + i) % 3 = i := by omega
    have h2 : (3 * n + i) / 3 = n := by omega
    exact Prod.ext (Fin.ext h1) h2
  right_inv m := by
    show 3 * (m / 3) + m % 3 = m
    omega

/-- a whole number with a hop is a whole number -/
def natHopEquivNat : ℕ × Hop ≃ ℕ :=
  (Equiv.prodComm ℕ Hop).trans
    ((Equiv.prodAssoc (Fin 3) Bool ℕ).trans
      ((Equiv.prodCongr (Equiv.refl (Fin 3)) Equiv.boolProdNatEquivNat).trans fin3ProdNatEquiv))

/-- (C1) THE CHANNELS ARE THE BASE -/
def channelsEquiv : (Fin 3 → ℤ) × Hop ≃ EntropyNat :=
  (Equiv.prodCongr cellsEquivNat (Equiv.refl Hop)).trans
    (natHopEquivNat.trans entropyNatEquivNat.symm)

/-! ## (C2) The field is constructible -/

/-- the curry: a reading on the channels is a field -/
def channelReadingEquivField : ((Fin 3 → ℤ) × Hop → Bool) ≃ Field :=
  Equiv.curry (Fin 3 → ℤ) Hop Bool

/-- (C2) THE FIELD IS CONSTRUCTIBLE: one `powerset` step above the base -/
theorem field_constructible : TypeTheoryConstructible Field :=
  TypeTheoryConstructible.equiv
    (TypeTheoryConstructible.powerset
      (TypeTheoryConstructible.equiv TypeTheoryConstructible.base channelsEquiv.symm))
    channelReadingEquivField

/-- the channels themselves are constructible (the base in other dress) -/
theorem channels_constructible : TypeTheoryConstructible ((Fin 3 → ℤ) × Hop) :=
  TypeTheoryConstructible.equiv TypeTheoryConstructible.base channelsEquiv.symm

/-! ## (C3) Its level -/

/-- `Nat_L 1` is the powerset of the base, by definition -/
theorem level_one_def : Nat_L 1 = (EntropyNat → Bool) := rfl

/-- (C3) ITS LEVEL: a field is a number of level one -/
def fieldEquivLevelOne : Field ≃ Nat_L 1 where
  toFun φ := fun e => channelReadingEquivField.symm φ (channelsEquiv.symm e)
  invFun g := channelReadingEquivField (fun c => g (channelsEquiv c))
  left_inv φ := by
    show channelReadingEquivField (fun c => channelReadingEquivField.symm φ
        (channelsEquiv.symm (channelsEquiv c))) = φ
    simp only [Equiv.symm_apply_apply, Equiv.apply_symm_apply]
  right_inv g := by
    show (fun e => channelReadingEquivField.symm (channelReadingEquivField (fun c => g (channelsEquiv c)))
        (channelsEquiv.symm e)) = g
    simp only [Equiv.symm_apply_apply, Equiv.apply_symm_apply]

/-- the level-one number of a field reads the field at the channel the base names -/
theorem fieldEquivLevelOne_apply (φ : Field) (e : EntropyNat) :
    fieldEquivLevelOne φ e = φ (channelsEquiv.symm e).1 (channelsEquiv.symm e).2 := rfl

end FieldConstructible
end Physics
end InformationTheory
