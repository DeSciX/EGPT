-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Isomorphisms.Polynomial.PolynomialValueRep
public import InformationTheory.Transport.EntropyNumber.Rat
public import Mathlib.LinearAlgebra.Lagrange
public import Mathlib.Data.List.GetD
public import Mathlib.Data.Nat.Cast.Field

/-!
# The polynomial round trip: coefficients ↔ values at the nodes `2^j`

The general round-trip theorem for the value representation of `DensePolyRat`,
and the coefficient–value crossing as Mathlib's `Equiv`.

1. **`EntropyRat → ℚ` is a ring embedding.** `toQ` (the tree's `EntropyRat.toRat`)
   is injective and commutes with the tree's constructive `add`, `mul`, `neg`, `sub`,
   `inv` and `div` (`toQ_add`, `toQ_mul`, `toQ_div`, …).
2. **Horner is `Polynomial.eval`.** `toPoly : DensePolyRat → ℚ[X]` reads a coefficient
   list as a Mathlib polynomial, and `toQ_eval` says the tree's Horner evaluation is
   `Polynomial.eval` of `toPoly`. `toPoly` is injective on lists of one length and a
   ring homomorphism on the tree's `add` and `mul`.
3. **The crossing.** `crossing D : degreeLT ℚ (D+1) ≃ₗ[ℚ] (range (D+1) → ℚ)` is
   Mathlib's `Lagrange.funEquivDegreeLT` at the nodes `nodes j = 2^j`, the values of the
   tree's `samplePoint j`.
4. **Newton divided differences compute the interpolant.** Over any injective node
   sequence, the Newton form `newton x f i n` takes the value `f` at every node
   (`eval_newton_node`), and the tree's `ddStepRec`, `newtonCoeffsAux` and
   `newtonToMonomialAux` compute exactly that Newton form (`ddStepRec_spec`,
   `newtonCoeffsAux_spec`, `newtonToMonomialAux_spec`).
5. **The round trip.** At the polynomial level it is exact for every list, `[]` included
   (`toPoly_fromValueRep_toValueRep`). At the list level `DensePolyRat` is a bare
   `List EntropyRat` with no normal form, and the statement is list equality:

   * `fromValueRep_toValueRep (p) (hp : p ≠ []) : fromValueRep (toValueRep p) = p`
     — same length, same entries; trailing zeros of `p` are reproduced, not dropped.
   * `fromValueRep_toValueRep_nil : fromValueRep (toValueRep []) = [EntropyRat.zero]`
     — the one exception: the tree samples `[]` as `[0]` and returns `[0]`.
   * `fromValueRep_toValueRep_eq (p) : fromValueRep (toValueRep p) = if p = [] then [EntropyRat.zero] else p`
     — the exact equality the tree's maps satisfy, for every `p`.

## Main definitions
* `toQ`, `toPoly` — the readings of `EntropyRat` and `DensePolyRat` in `ℚ` and `ℚ[X]`.
* `nodes`, `crossing` — the sampling nodes `2^j` and the coefficient–value `LinearEquiv`.
* `dd`, `omega`, `newton` — divided differences, the Newton basis, the Newton form over `ℚ`.

## Main results
* `toQ_eval`
* `eval_newton_node`
* `toPoly_fromValueRep_toValueRep`, `fromValueRep_toValueRep`, `fromValueRep_toValueRep_nil`,
  `fromValueRep_toValueRep_eq`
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

open Polynomial Finset

namespace InformationTheory

namespace RoundTrip

/-! ## §0 — `EntropyRat → ℚ` is a ring embedding on the tree's operations -/

/-- The tree's decoding `EntropyRat → ℚ` (`InformationTheory.EntropyRat.toRat`). -/
noncomputable def toQ (r : EntropyRat) : ℚ := EntropyRat.toRat r

theorem toQ_injective : Function.Injective toQ := fun a b h =>
  entropyRatEquivRat.injective h

/-- Read the three projections off a canonical list. -/
theorem proj_of_val (r : EntropyRat) (s : Bool) (p q : ℕ)
    (h : r.val = [s] ++ List.replicate p true ++ List.replicate q false) :
    EntropyRat.sign r = s ∧ EntropyRat.num r = p ∧ EntropyRat.den r = q := by
  obtain ⟨l, hl⟩ := r
  change l = _ at h
  subst h
  refine ⟨rfl, ?_, ?_⟩
  · show (([s] ++ List.replicate p true ++ List.replicate q false).tail).count true = p
    simp [List.count_append, List.count_replicate]
  · show (([s] ++ List.replicate p true ++ List.replicate q false).tail).count false = q
    simp [List.count_append, List.count_replicate]

theorem den_pos (r : EntropyRat) : 0 < EntropyRat.den r := by
  rcases r.property with ⟨s, p, q, h, hq, -, -⟩
  obtain ⟨-, -, hd⟩ := proj_of_val r s p q h
  omega

theorem toQ_eq (r : EntropyRat) :
    toQ r = (if EntropyRat.sign r then (EntropyRat.num r : ℚ) else -(EntropyRat.num r : ℚ))
      / (EntropyRat.den r : ℚ) := by
  rw [toQ, EntropyRat.toRat_eq_mkRat, Rat.mkRat_eq_div]
  split_ifs <;> push_cast <;> rfl

theorem mk_val (s : Bool) (n d : ℕ) :
    (EntropyRat.mk s n d).val =
      [if (if Nat.gcd n d = 0 then 0 else n / Nat.gcd n d) = 0 then true else s]
        ++ List.replicate (if Nat.gcd n d = 0 then 0 else n / Nat.gcd n d) true
        ++ List.replicate
            (if (if Nat.gcd n d = 0 then 1 else d / Nat.gcd n d) = 0 then 1
              else (if Nat.gcd n d = 0 then 1 else d / Nat.gcd n d)) false := rfl

theorem toQ_mk (s : Bool) (n d : ℕ) (hd : 0 < d) :
    toQ (EntropyRat.mk s n d) = (if s then (n : ℚ) else -(n : ℚ)) / (d : ℚ) := by
  have hg : 0 < Nat.gcd n d := Nat.gcd_pos_of_pos_right n hd
  have hg0 : Nat.gcd n d ≠ 0 := hg.ne'
  have hq : 0 < d / Nat.gcd n d := Nat.div_pos (Nat.gcd_le_right n hd) hg
  have hq0 : d / Nat.gcd n d ≠ 0 := hq.ne'
  have hval : (EntropyRat.mk s n d).val =
      [if n / Nat.gcd n d = 0 then true else s] ++ List.replicate (n / Nat.gcd n d) true
        ++ List.replicate (d / Nat.gcd n d) false := by
    rw [mk_val]; simp [hg0, hq0]
  obtain ⟨hs, hn, hdn⟩ := proj_of_val _ _ _ _ hval
  rw [toQ_eq, hs, hn, hdn]
  have hgq : (Nat.gcd n d : ℚ) ≠ 0 := by exact_mod_cast hg0
  have hgn : ((n / Nat.gcd n d : ℕ) : ℚ) = (n : ℚ) / (Nat.gcd n d : ℚ) :=
    Nat.cast_div (Nat.gcd_dvd_left n d) hgq
  have hgd : ((d / Nat.gcd n d : ℕ) : ℚ) = (d : ℚ) / (Nat.gcd n d : ℚ) :=
    Nat.cast_div (Nat.gcd_dvd_right n d) hgq
  by_cases hp : n / Nat.gcd n d = 0
  · have hn0 : n = 0 := by
      rcases Nat.div_eq_zero_iff.mp hp with h | h
      · omega
      · exact Nat.eq_zero_of_dvd_of_lt (Nat.gcd_dvd_left n d) h
    subst hn0
    simp
  · simp only [hp, ite_false]
    rw [hgn, hgd]
    have hdq : (d : ℚ) ≠ 0 := by exact_mod_cast hd.ne'
    split_ifs
    · rw [div_div_div_cancel_right₀ hgq]
    · rw [neg_div, div_div_div_cancel_right₀ hgq, neg_div]

/-- The projections of `EntropyRat.mk` on coprime counts with a positive denominator, read off
the canonical list (no division in `ℚ`). -/
theorem mk_proj_coprime (s : Bool) (n d : ℕ) (hd : 0 < d) (hc : Nat.Coprime n d) :
    (EntropyRat.mk s n d).sign = (if n = 0 then true else s) ∧
      (EntropyRat.mk s n d).num = n ∧ (EntropyRat.mk s n d).den = d := by
  have hg : Nat.gcd n d = 1 := hc
  have hd0 : d ≠ 0 := Nat.pos_iff_ne_zero.mp hd
  have hval : (EntropyRat.mk s n d).val =
      [if n = 0 then true else s] ++ List.replicate n true ++ List.replicate d false := by
    rw [mk_val]; simp only [hg, Nat.one_ne_zero, if_false, Nat.div_one, hd0]
  exact proj_of_val _ _ _ _ hval

theorem toQ_zero : toQ EntropyRat.zero = 0 := by
  obtain ⟨hs, hn, hd⟩ := mk_proj_coprime true 0 1 Nat.one_pos rfl
  apply Rat.ext
  · show (if EntropyRat.sign (EntropyRat.mk true 0 1)
        then (EntropyRat.num (EntropyRat.mk true 0 1) : ℤ)
        else -(EntropyRat.num (EntropyRat.mk true 0 1) : ℤ)) = _
    rw [hs, hn]; rfl
  · show EntropyRat.den (EntropyRat.mk true 0 1) = _
    rw [hd]; rfl

theorem toQ_one : toQ EntropyRat.one = 1 := by
  obtain ⟨hs, hn, hd⟩ := mk_proj_coprime true 1 1 Nat.one_pos rfl
  apply Rat.ext
  · show (if EntropyRat.sign (EntropyRat.mk true 1 1)
        then (EntropyRat.num (EntropyRat.mk true 1 1) : ℤ)
        else -(EntropyRat.num (EntropyRat.mk true 1 1) : ℤ)) = _
    rw [hs, hn]; rfl
  · show EntropyRat.den (EntropyRat.mk true 1 1) = _
    rw [hd]; rfl

theorem toQ_ofNat (n : ℕ) : toQ (EntropyRat.ofNat n) = n := by
  obtain ⟨hs, hn, hd⟩ := mk_proj_coprime true n 1 Nat.one_pos (Nat.gcd_one_right n)
  apply Rat.ext
  · show (if EntropyRat.sign (EntropyRat.mk true n 1)
        then (EntropyRat.num (EntropyRat.mk true n 1) : ℤ)
        else -(EntropyRat.num (EntropyRat.mk true n 1) : ℤ)) = _
    rw [hs, hn, ite_self, if_pos rfl]; rfl
  · show EntropyRat.den (EntropyRat.mk true n 1) = _
    rw [hd]; rfl

theorem toQ_neg (r : EntropyRat) : toQ (EntropyRat.neg r) = - toQ r := by
  obtain ⟨-, hq, hc, hz⟩ := r.parts
  obtain ⟨hs, hn, hd⟩ := mk_proj_coprime (!r.sign) r.num r.den hq hc
  apply Rat.ext
  · show (if EntropyRat.sign (EntropyRat.mk (!r.sign) r.num r.den)
        then (EntropyRat.num (EntropyRat.mk (!r.sign) r.num r.den) : ℤ)
        else -(EntropyRat.num (EntropyRat.mk (!r.sign) r.num r.den) : ℤ)) =
      -(if r.sign then (r.num : ℤ) else -(r.num : ℤ))
    rw [hs, hn]
    by_cases h0 : r.num = 0
    · rw [if_pos h0, if_pos rfl, hz h0, if_pos rfl, h0]; rfl
    · rw [if_neg h0]
      cases r.sign
      · exact (Int.neg_neg _).symm
      · rfl
  · show EntropyRat.den (EntropyRat.mk (!r.sign) r.num r.den) = r.den
    exact hd

theorem signed_natAbs (c : ℤ) :
    (if decide (0 ≤ c) then ((c.natAbs : ℕ) : ℚ) else -((c.natAbs : ℕ) : ℚ)) = (c : ℚ) := by
  -- the sign test reduces on each constructor; the casts are Rat's own
  cases c with
  | ofNat n => exact (Rat.intCast_natCast n).symm
  | negSucc n =>
    show -((n + 1 : ℕ) : ℚ) = _
    rw [show Int.negSucc n = -(((n + 1 : ℕ)) : ℤ) from rfl, Rat.intCast_neg, Rat.intCast_natCast]

theorem toQ_add (a b : EntropyRat) : toQ (EntropyRat.add a b) = toQ a + toQ b := by
  have ha := den_pos a
  have hb := den_pos b
  show toQ (EntropyRat.mk
      (decide (0 ≤ (if EntropyRat.sign a then (EntropyRat.num a : ℤ) else -(EntropyRat.num a : ℤ)) * (EntropyRat.den b : ℤ)
          + (if EntropyRat.sign b then (EntropyRat.num b : ℤ) else -(EntropyRat.num b : ℤ)) * (EntropyRat.den a : ℤ)))
      ((if EntropyRat.sign a then (EntropyRat.num a : ℤ) else -(EntropyRat.num a : ℤ)) * (EntropyRat.den b : ℤ)
          + (if EntropyRat.sign b then (EntropyRat.num b : ℤ) else -(EntropyRat.num b : ℤ)) * (EntropyRat.den a : ℤ)).natAbs
      (EntropyRat.den a * EntropyRat.den b)) = _
  rw [toQ_mk _ _ _ (Nat.mul_pos ha hb), signed_natAbs, toQ_eq a, toQ_eq b]
  have hqa : (EntropyRat.den a : ℚ) ≠ 0 := by exact_mod_cast ha.ne'
  have hqb : (EntropyRat.den b : ℚ) ≠ 0 := by exact_mod_cast hb.ne'
  rw [div_add_div _ _ hqa hqb]
  push_cast
  cases EntropyRat.sign a <;> cases EntropyRat.sign b <;> simp <;> ring

theorem toQ_mul (a b : EntropyRat) : toQ (EntropyRat.mul a b) = toQ a * toQ b := by
  have ha := den_pos a
  have hb := den_pos b
  show toQ (EntropyRat.mk (EntropyRat.sign a == EntropyRat.sign b)
      (EntropyRat.num a * EntropyRat.num b) (EntropyRat.den a * EntropyRat.den b)) = _
  rw [toQ_mk _ _ _ (Nat.mul_pos ha hb), toQ_eq a, toQ_eq b, div_mul_div_comm]
  push_cast
  cases EntropyRat.sign a <;> cases EntropyRat.sign b <;> simp

theorem toQ_sub (a b : EntropyRat) : toQ (EntropyRat.sub a b) = toQ a - toQ b := by
  rw [EntropyRat.sub, toQ_add, toQ_neg, sub_eq_add_neg]

theorem num_pos_of_toQ_ne_zero (r : EntropyRat) (h : toQ r ≠ 0) : 0 < EntropyRat.num r := by
  rcases Nat.eq_zero_or_pos (EntropyRat.num r) with h0 | hpos
  · exfalso; apply h
    obtain ⟨-, -, hc, hz⟩ := r.parts
    have hd1 : r.den = 1 := by
      have := hc; unfold Nat.Coprime at this; rw [h0, Nat.gcd_zero_left] at this; exact this
    apply Rat.ext
    · show (if r.sign then (r.num : ℤ) else -(r.num : ℤ)) = 0
      rw [hz h0, if_pos rfl, h0]; rfl
    · show r.den = 1
      exact hd1
  · exact hpos

theorem toQ_inv (r : EntropyRat) (h : toQ r ≠ 0) : toQ (EntropyRat.inv r) = (toQ r)⁻¹ := by
  have hn := num_pos_of_toQ_ne_zero r h
  obtain ⟨-, hq, hc, -⟩ := r.parts
  obtain ⟨hs, hn', hd'⟩ := mk_proj_coprime r.sign r.den r.num hn (Nat.Coprime.symm hc)
  rw [if_neg (Nat.pos_iff_ne_zero.mp hq)] at hs
  show EntropyRat.toRat (EntropyRat.mk r.sign r.den r.num) = Rat.inv (EntropyRat.toRat r)
  unfold Rat.inv
  cases hsr : r.sign <;> rw [hsr] at hs hn' hd'
  · have hlt : (EntropyRat.toRat r).num < 0 := by
      show (if r.sign then (r.num : ℤ) else -(r.num : ℤ)) < 0
      rw [hsr, if_neg Bool.false_ne_true]
      exact Int.neg_neg_of_pos (Int.natCast_pos.mpr hn)
    rw [dif_pos hlt]
    apply Rat.ext
    · show (if EntropyRat.sign (EntropyRat.mk false r.den r.num)
          then (EntropyRat.num (EntropyRat.mk false r.den r.num) : ℤ)
          else -(EntropyRat.num (EntropyRat.mk false r.den r.num) : ℤ)) = -((r.den : ℕ) : ℤ)
      rw [hs, hn']; rfl
    · show EntropyRat.den (EntropyRat.mk false r.den r.num) =
        (if r.sign then (r.num : ℤ) else -(r.num : ℤ)).natAbs
      rw [hd', hsr, if_neg Bool.false_ne_true, Int.natAbs_neg, Int.natAbs_natCast]
  · have hnlt : ¬ (EntropyRat.toRat r).num < 0 := by
      show ¬ (if r.sign then (r.num : ℤ) else -(r.num : ℤ)) < 0
      rw [hsr, if_pos rfl]
      exact Int.not_lt.mpr (Int.natCast_nonneg _)
    have hgt : (EntropyRat.toRat r).num > 0 := by
      show (if r.sign then (r.num : ℤ) else -(r.num : ℤ)) > 0
      rw [hsr, if_pos rfl]
      exact Int.natCast_pos.mpr hn
    rw [dif_neg hnlt, dif_pos hgt]
    apply Rat.ext
    · show (if EntropyRat.sign (EntropyRat.mk true r.den r.num)
          then (EntropyRat.num (EntropyRat.mk true r.den r.num) : ℤ)
          else -(EntropyRat.num (EntropyRat.mk true r.den r.num) : ℤ)) = ((r.den : ℕ) : ℤ)
      rw [hs, hn']; rfl
    · show EntropyRat.den (EntropyRat.mk true r.den r.num) =
        (if r.sign then (r.num : ℤ) else -(r.num : ℤ)).natAbs
      rw [hd', hsr, if_pos rfl, Int.natAbs_natCast]

theorem toQ_div (a b : EntropyRat) (h : toQ b ≠ 0) :
    toQ (EntropyRat.div a b) = toQ a / toQ b := by
  rw [EntropyRat.div, toQ_mul, toQ_inv b h, div_eq_mul_inv]

theorem toQ_samplePoint (k : ℕ) : toQ (DensePolyRat.samplePoint k) = (2 : ℚ) ^ k := by
  rw [DensePolyRat.samplePoint, toQ_ofNat]; push_cast; rfl

/-! ## §1 — `toPoly : DensePolyRat → ℚ[X]`; Horner is `Polynomial.eval` -/

/-- Transport of a coefficient list to a Mathlib polynomial, Horner-shaped:
`toPoly (a :: as) = C a + X * toPoly as`. -/
noncomputable def toPoly : DensePolyRat → ℚ[X]
  | [] => 0
  | a :: as => C (toQ a) + X * toPoly as

@[simp] theorem toPoly_nil : toPoly [] = 0 := rfl
@[simp] theorem toPoly_cons (a : EntropyRat) (as : DensePolyRat) :
    toPoly (a :: as) = C (toQ a) + X * toPoly as := rfl

/-- Horner evaluation in the tree is `Polynomial.eval` of `toPoly`. -/
theorem toQ_eval (p : DensePolyRat) (x : EntropyRat) :
    toQ (DensePolyRat.eval p x) = (toPoly p).eval (toQ x) := by
  induction p with
  | nil => simp [DensePolyRat.eval, toQ_zero]
  | cons a as ih =>
    show toQ (EntropyRat.add a (EntropyRat.mul x (DensePolyRat.eval as x))) = _
    rw [toQ_add, toQ_mul, ih, toPoly_cons, eval_add, eval_mul, eval_C, eval_X]

theorem coeff_toPoly (p : DensePolyRat) (i : ℕ) :
    (toPoly p).coeff i = toQ (p.getD i EntropyRat.zero) := by
  induction p generalizing i with
  | nil => simp [toQ_zero]
  | cons a as ih =>
    cases i with
    | zero => simp [coeff_C_zero]
    | succ i => simp [coeff_X_mul, ih]

theorem toPoly_inj_of_length (p q : DensePolyRat) (hl : p.length = q.length)
    (h : toPoly p = toPoly q) : p = q := by
  apply List.ext_getElem hl
  intro i h1 h2
  have hc : (toPoly p).coeff i = (toPoly q).coeff i := by rw [h]
  rw [coeff_toPoly, coeff_toPoly] at hc
  have := toQ_injective hc
  rwa [List.getD_eq_getElem (hn := h1), List.getD_eq_getElem (hn := h2)] at this

theorem degree_toPoly_lt (p : DensePolyRat) (M : ℕ) (hM : p.length ≤ M) :
    (toPoly p).degree < M := by
  rw [degree_lt_iff_coeff_zero]
  intro m hm
  rw [coeff_toPoly, List.getD_eq_default (hn := by omega), toQ_zero]

theorem toPoly_add (p q : DensePolyRat) :
    toPoly (DensePolyRat.add p q) = toPoly p + toPoly q := by
  induction p generalizing q with
  | nil => simp [DensePolyRat.add]
  | cons a as ih =>
    cases q with
    | nil => simp [DensePolyRat.add]
    | cons b bs =>
      show toPoly (EntropyRat.add a b :: DensePolyRat.add as bs) = _
      rw [toPoly_cons, ih, toQ_add, toPoly_cons, toPoly_cons, C_add]; ring

theorem toPoly_map_mul (c : EntropyRat) (p : DensePolyRat) :
    toPoly (p.map (fun b => EntropyRat.mul c b)) = C (toQ c) * toPoly p := by
  induction p with
  | nil => simp
  | cons a as ih => rw [List.map_cons, toPoly_cons, ih, toQ_mul, toPoly_cons, C_mul]; ring

theorem toPoly_mul (p q : DensePolyRat) :
    toPoly (DensePolyRat.mul p q) = toPoly p * toPoly q := by
  induction p with
  | nil => simp [DensePolyRat.mul]
  | cons a as ih =>
    show toPoly (DensePolyRat.add (q.map (fun b => EntropyRat.mul a b))
        (EntropyRat.zero :: DensePolyRat.mul as q)) = _
    rw [toPoly_add, toPoly_map_mul, toPoly_cons, ih, toQ_zero, toPoly_cons, C_0]; ring

theorem length_add (p q : DensePolyRat) :
    (DensePolyRat.add p q).length = max p.length q.length := by
  induction p generalizing q with
  | nil => exact (Nat.zero_max _).symm
  | cons a as ih =>
    cases q with
    | nil => exact (Nat.max_zero _).symm
    | cons b bs =>
      show (EntropyRat.add a b :: DensePolyRat.add as bs).length = _
      rw [List.length_cons, ih, List.length_cons, List.length_cons]
      exact (Nat.succ_max_succ _ _).symm

theorem length_mul_cons (a : EntropyRat) (as q : DensePolyRat) (hq : q ≠ []) :
    (DensePolyRat.mul (a :: as) q).length = as.length + q.length := by
  induction as generalizing a with
  | nil =>
    cases q with
    | nil => exact absurd rfl hq
    | cons b bs =>
      show (DensePolyRat.add ((b :: bs).map _)
        (EntropyRat.zero :: DensePolyRat.mul [] (b :: bs))).length = _
      -- `mul [] _ = []`, so the sum has length `max (|bs| + 1) 1 = |bs| + 1`
      rw [length_add, List.length_map]
      show max (bs.length + 1) (0 + 1) = 0 + (bs.length + 1)
      rw [Nat.zero_add, Nat.zero_add]
      exact Nat.max_eq_left (Nat.succ_le_succ (Nat.zero_le _))
  | cons a' as' ih =>
    show (DensePolyRat.add (q.map _) (EntropyRat.zero :: DensePolyRat.mul (a' :: as') q)).length = _
    rw [length_add, List.length_cons, ih a', List.length_map, List.length_cons]
    -- `max |q| (|as'| + |q| + 1) = |as'| + |q| + 1`
    rw [Nat.max_eq_right (by omega)]
    omega

/-! ## §2 — The crossing: Mathlib's coefficient–value Equiv at the nodes `2^j` -/

/-- The sampling nodes: `nodes j = 2^j`, the value of the tree's `samplePoint j`. -/
noncomputable def nodes (j : ℕ) : ℚ := (2 : ℚ) ^ j

theorem nodes_injective : Function.Injective nodes :=
  pow_right_injective₀ (by norm_num) (by norm_num)

theorem nodes_injOn (N : ℕ) : Set.InjOn nodes (range N) := nodes_injective.injOn

theorem toQ_samplePoint' (k : ℕ) : toQ (DensePolyRat.samplePoint k) = nodes k := toQ_samplePoint k

/-- **The crossing at depth `D`.** Mathlib's `Lagrange.funEquivDegreeLT` at the nodes
`2^0, …, 2^D`: polynomials of degree `< D+1` ≃ their values at the `D+1` nodes. -/
noncomputable def crossing (D : ℕ) :
    degreeLT ℚ (D + 1) ≃ₗ[ℚ] ((range (D + 1)) → ℚ) :=
  (LinearEquiv.ofEq _ _ (by rw [card_range])).trans (Lagrange.funEquivDegreeLT (nodes_injOn (D + 1)))

theorem length_toValueRep (p : DensePolyRat) :
    (DensePolyRat.toValueRep p).length = max p.length 1 := by
  simp [DensePolyRat.toValueRep]

theorem toValueRep_getD (p : DensePolyRat) (k : ℕ) (hk : k < max p.length 1) :
    toQ ((DensePolyRat.toValueRep p).getD k EntropyRat.zero) = (toPoly p).eval (nodes k) := by
  rw [List.getD_eq_getElem (hn := by rw [length_toValueRep]; exact hk)]
  simp [DensePolyRat.toValueRep, toQ_eval, toQ_samplePoint']

/-! ## §3 — Newton divided differences over ℚ -/

section Newton

variable (x f : ℕ → ℚ)

/-- `dd d i = f[x_i, …, x_{i+d}]`, the consecutive divided difference. -/
def dd : ℕ → ℕ → ℚ
  | 0, i => f i
  | d + 1, i => (dd d (i + 1) - dd d i) / (x (i + d + 1) - x i)

/-- `omega i d = ∏_{j<d} (X - x_{i+j})`, the Newton basis polynomial. -/
noncomputable def omega (i d : ℕ) : ℚ[X] := ∏ j ∈ range d, (X - C (x (i + j)))

/-- The Newton form on the nodes `x_i, …, x_{i+n}`. -/
noncomputable def newton (i n : ℕ) : ℚ[X] :=
  ∑ d ∈ range (n + 1), C (dd x f d i) * omega x i d

theorem omega_zero (i : ℕ) : omega x i 0 = 1 := by simp [omega]

theorem omega_succ' (i d : ℕ) :
    omega x i (d + 1) = (X - C (x i)) * omega x (i + 1) d := by
  rw [omega, prod_range_succ', omega, mul_comm, Nat.add_zero]
  congr 1
  apply prod_congr rfl
  intro j _
  rw [show i + (j + 1) = i + 1 + j by omega]

theorem omega_monic (i d : ℕ) : (omega x i d).Monic :=
  monic_prod_of_monic _ _ (fun j _ => monic_X_sub_C _)

theorem natDegree_omega (i d : ℕ) : (omega x i d).natDegree = d := by
  rw [omega, natDegree_prod_of_monic _ _ (fun j _ => monic_X_sub_C _)]
  simp

theorem coeff_omega_self (i d : ℕ) : (omega x i d).coeff d = 1 := by
  have := (omega_monic x i d).coeff_natDegree
  rwa [natDegree_omega] at this

theorem eval_omega_node (i k d : ℕ) (hk : k < d) : (omega x i d).eval (x (i + k)) = 0 := by
  rw [omega, eval_prod]
  exact prod_eq_zero (mem_range.2 hk) (by simp)

theorem newton_zero (i : ℕ) : newton x f i 0 = C (f i) := by
  simp [newton, omega_zero, dd]

theorem newton_succ (i n : ℕ) :
    newton x f i (n + 1) = newton x f i n + C (dd x f (n + 1) i) * omega x i (n + 1) := by
  simp only [newton, sum_range_succ]

theorem natDegree_newton_le (i n : ℕ) : (newton x f i n).natDegree ≤ n := by
  apply natDegree_sum_le_of_forall_le
  intro d hd
  calc (C (dd x f d i) * omega x i d).natDegree ≤ (omega x i d).natDegree := natDegree_C_mul_le _ _
    _ = d := natDegree_omega x i d
    _ ≤ n := by have := mem_range.1 hd; omega

theorem degree_newton_lt (i n : ℕ) : (newton x f i n).degree < ((n + 1 : ℕ) : WithBot ℕ) := by
  rw [degree_lt_iff_coeff_zero]
  intro m hm
  exact coeff_eq_zero_of_natDegree_lt (lt_of_le_of_lt (natDegree_newton_le x f i n) (by omega))

theorem coeff_newton_top (i n : ℕ) : (newton x f i n).coeff n = dd x f n i := by
  rw [newton, finsetSum_coeff, sum_range_succ]
  simp only [coeff_C_mul]
  rw [sum_eq_zero, zero_add, coeff_omega_self, mul_one]
  intro d hd
  rw [coeff_eq_zero_of_natDegree_lt, mul_zero]
  rw [natDegree_omega]; exact mem_range.1 hd

/-- **Newton interpolation.** On injective nodes the Newton form takes the value `f` at every
node `x_i, …, x_{i+n}`. -/
theorem eval_newton_node (hx : Function.Injective x) :
    ∀ n i k, k ≤ n → (newton x f i n).eval (x (i + k)) = f (i + k) := by
  intro n
  induction n with
  | zero =>
    intro i k hk
    have hk0 : k = 0 := Nat.le_zero.mp hk
    subst hk0
    simp [newton_zero]
  | succ n ih =>
    intro i k hk
    -- The two depth-`n` forms differ by `(f[x_{i+1}..x_{i+n+1}] - f[x_i..x_{i+n}]) · ω_{i+1,n}`.
    have hBA : newton x f (i + 1) n - newton x f i n
        = C (dd x f n (i + 1) - dd x f n i) * omega x (i + 1) n := by
      rw [← sub_eq_zero]
      apply Polynomial.eq_zero_of_degree_lt_of_eval_index_eq_zero (range n)
        (v := fun j => x (i + 1 + j))
      · intro a _ b _ hab
        have := hx hab
        omega
      · rw [card_range, degree_lt_iff_coeff_zero]
        intro m hm
        rcases Nat.eq_or_lt_of_le hm with hm' | hlt
        · subst hm'
          simp only [coeff_sub, coeff_C_mul, coeff_newton_top, coeff_omega_self]
          ring
        · apply coeff_eq_zero_of_natDegree_lt
          have hA := natDegree_newton_le x f i n
          have hB := natDegree_newton_le x f (i + 1) n
          have hC : (C (dd x f n (i + 1) - dd x f n i) * omega x (i + 1) n).natDegree ≤ n := by
            calc _ ≤ (omega x (i + 1) n).natDegree := natDegree_C_mul_le _ _
              _ = n := natDegree_omega x (i + 1) n
          have h1 := natDegree_sub_le (newton x f (i + 1) n) (newton x f i n)
          have h2 := natDegree_sub_le (newton x f (i + 1) n - newton x f i n)
            (C (dd x f n (i + 1) - dd x f n i) * omega x (i + 1) n)
          omega
      · intro j hj
        have hj' := mem_range.1 hj
        simp only [eval_sub, eval_mul, eval_C]
        rw [ih (i + 1) j hj'.le, eval_omega_node x (i + 1) j n hj', mul_zero, sub_zero,
          show i + 1 + j = i + (j + 1) by omega, ih i (j + 1) (by omega), sub_self]
    rw [newton_succ]
    rcases Nat.lt_or_ge k (n + 1) with hlt | hge
    · simp only [eval_add, eval_mul, eval_C]
      rw [ih i k (by omega), eval_omega_node x i k (n + 1) hlt, mul_zero, add_zero]
    · have hk' : k = n + 1 := by omega
      subst hk'
      have hBval : (newton x f (i + 1) n).eval (x (i + (n + 1))) = f (i + (n + 1)) := by
        have := ih (i + 1) n le_rfl
        rwa [show i + 1 + n = i + (n + 1) by omega] at this
      have hdiff := congrArg (fun P => Polynomial.eval (x (i + (n + 1))) P) hBA
      simp only [eval_sub, eval_mul, eval_C] at hdiff
      rw [eval_add, eval_mul, eval_C, omega_succ', eval_mul, eval_sub, eval_X, eval_C]
      have hne : x (i + (n + 1)) - x i ≠ 0 := by
        intro h
        have := hx (sub_eq_zero.mp h)
        omega
      have hdd : dd x f (n + 1) i * (x (i + (n + 1)) - x i) = dd x f n (i + 1) - dd x f n i := by
        show (dd x f n (i + 1) - dd x f n i) / (x (i + n + 1) - x i) * (x (i + (n + 1)) - x i) = _
        rw [show i + n + 1 = i + (n + 1) by omega]
        exact div_mul_cancel₀ _ hne
      rw [← mul_assoc, hdd, ← hdiff, hBval]
      ring

end Newton

/-! ## §4 — The tree's Newton machinery computes the Newton form -/

section Bridge

variable (x f : ℕ → ℚ)

/-- `ddStepRec` on a row of depth-`d` divided differences (shifted by `s`) is the row of
depth-`d+1` divided differences. -/
theorem ddStepRec_spec (hx : Function.Injective x) (d : ℕ) :
    ∀ (row xL xR : List EntropyRat) (s : ℕ),
      row.length ≤ xL.length + 1 → row.length ≤ xR.length + 1 →
      (∀ j, j + 1 < row.length → toQ (xL.getD j EntropyRat.zero) = x (j + s)) →
      (∀ j, j + 1 < row.length → toQ (xR.getD j EntropyRat.zero) = x (j + s + d + 1)) →
      (∀ j, j < row.length → toQ (row.getD j EntropyRat.zero) = dd x f d (j + s)) →
      (DensePolyRat.ddStepRec xL xR row).length = row.length - 1 ∧
      ∀ j, j < row.length - 1 →
        toQ ((DensePolyRat.ddStepRec xL xR row).getD j EntropyRat.zero) = dd x f (d + 1) (j + s) := by
  intro row
  induction row with
  | nil =>
    intro xL xR s _ _ _ _ _
    cases xL <;> cases xR <;> simp [DensePolyRat.ddStepRec]
  | cons a tail ih =>
    intro xL xR s hL hR hxL hxR hrow
    cases tail with
    | nil => cases xL <;> cases xR <;> simp [DensePolyRat.ddStepRec]
    | cons b rest =>
      cases xL with
      | nil => simp at hL
      | cons xl xLrest =>
        cases xR with
        | nil => simp at hR
        | cons xr xRrest =>
          have ih' := ih xLrest xRrest (s + 1)
            (by simp at hL ⊢; omega) (by simp at hR ⊢; omega)
            (fun j hj => by
              have := hxL (j + 1) (by simp at hj ⊢; omega)
              rw [List.getD_cons_succ] at this
              rw [this]; congr 1; omega)
            (fun j hj => by
              have := hxR (j + 1) (by simp at hj ⊢; omega)
              rw [List.getD_cons_succ] at this
              rw [this]; congr 1; omega)
            (fun j hj => by
              have := hrow (j + 1) (by simp at hj ⊢; omega)
              rw [List.getD_cons_succ] at this
              rw [this]; congr 1; omega)
          obtain ⟨ihlen, ihval⟩ := ih'
          refine ⟨?_, ?_⟩
          · show (_ :: DensePolyRat.ddStepRec xLrest xRrest (b :: rest)).length = _
            rw [List.length_cons, ihlen]; simp
          · intro j hj
            cases j with
            | zero =>
              show toQ (EntropyRat.div (EntropyRat.sub b a) (EntropyRat.sub xr xl)) = _
              have h0 := hrow 0 (by simp)
              have h1 := hrow 1 (by simp)
              have hl0 := hxL 0 (by simp)
              have hr0 := hxR 0 (by simp)
              simp only [List.getD_cons_zero, List.getD_cons_succ] at h0 h1 hl0 hr0
              have hne : toQ xr - toQ xl ≠ 0 := by
                rw [hl0, hr0]
                intro h
                have := hx (sub_eq_zero.mp h)
                omega
              rw [toQ_div _ _ (by rwa [toQ_sub]), toQ_sub, toQ_sub, h0, h1, hl0, hr0]
              show _ = (dd x f d (0 + s + 1) - dd x f d (0 + s)) / (x (0 + s + d + 1) - x (0 + s))
              simp only [zero_add]
              rw [Nat.add_comm 1 s]
            | succ j =>
              show toQ ((DensePolyRat.ddStepRec xLrest xRrest (b :: rest)).getD j EntropyRat.zero) = _
              rw [ihval j (by simp at hj ⊢; omega)]
              congr 1; omega

/-- `newtonCoeffsAux` returns the leading entries of the successive divided-difference rows:
entry `j` is `f[x_0, …, x_{depth+j}]`. -/
theorem newtonCoeffsAux_spec (hx : Function.Injective x) (xs : List EntropyRat) (N : ℕ)
    (hlen : xs.length = N)
    (hxs : ∀ j, j < N → toQ (xs.getD j EntropyRat.zero) = x j) :
    ∀ (fuel : ℕ) (row : List EntropyRat) (depth : ℕ),
      row.length = fuel → fuel + depth ≤ N →
      (∀ j, j < row.length → toQ (row.getD j EntropyRat.zero) = dd x f depth j) →
      (DensePolyRat.newtonCoeffsAux fuel xs row depth).length = fuel ∧
      ∀ j, j < fuel →
        toQ ((DensePolyRat.newtonCoeffsAux fuel xs row depth).getD j EntropyRat.zero)
          = dd x f (depth + j) 0 := by
  intro fuel
  induction fuel with
  | zero =>
    intro row depth _ _ _
    simp [DensePolyRat.newtonCoeffsAux]
  | succ fuel ih =>
    intro row depth hrowlen hN hrow
    cases row with
    | nil => simp at hrowlen
    | cons s ss =>
      have hss : ss.length = fuel := by simpa using hrowlen
      have hstep := ddStepRec_spec x f hx depth (s :: ss) xs (xs.drop (depth + 1)) 0
        (by simp [hlen]; omega) (by simp [hlen]; omega)
        (fun j hj => by rw [hxs j (by simp at hj; omega)]; simp)
        (fun j hj => by
          rw [List.getD_eq_getElem?_getD, List.getElem?_drop, ← List.getD_eq_getElem?_getD,
            hxs (depth + 1 + j) (by simp at hj; omega)]
          congr 1; omega)
        (fun j hj => by rw [hrow j hj]; simp)
      obtain ⟨hslen, hsval⟩ := hstep
      have ih' := ih (DensePolyRat.ddStep xs (depth + 1) (s :: ss)) (depth + 1)
        (by show (DensePolyRat.ddStepRec xs (xs.drop (depth + 1)) (s :: ss)).length = fuel
            rw [hslen]; simp at hrowlen ⊢; omega)
        (by omega)
        (fun j hj => by
          have hj' : j < (s :: ss).length - 1 := by
            have : (DensePolyRat.ddStep xs (depth + 1) (s :: ss)).length = (s :: ss).length - 1 := hslen
            omega
          have := hsval j hj'
          rw [Nat.add_zero] at this
          exact this)
      obtain ⟨ihlen, ihval⟩ := ih'
      refine ⟨?_, ?_⟩
      · show (s :: DensePolyRat.newtonCoeffsAux fuel xs
            (DensePolyRat.ddStep xs (depth + 1) (s :: ss)) (depth + 1)).length = fuel + 1
        rw [List.length_cons, ihlen]
      · intro j hj
        cases j with
        | zero =>
          show toQ s = dd x f (depth + 0) 0
          have := hrow 0 (by simp)
          rw [List.getD_cons_zero] at this
          rw [this, Nat.add_zero]
        | succ j =>
          show toQ ((DensePolyRat.newtonCoeffsAux fuel xs
            (DensePolyRat.ddStep xs (depth + 1) (s :: ss)) (depth + 1)).getD j EntropyRat.zero) = _
          rw [ihval j (by omega)]
          congr 1; omega

/-- `newtonToMonomialAux` accumulates `result + basis · Σ_d c_d ∏_{j<d} (X - x_j)`. -/
theorem newtonToMonomialAux_spec :
    ∀ (cs xs : List EntropyRat) (basis result : DensePolyRat) (y : ℕ → ℚ),
      cs.length ≤ xs.length + 1 →
      (∀ j, j + 1 < cs.length → toQ (xs.getD j EntropyRat.zero) = y j) →
      toPoly (DensePolyRat.newtonToMonomialAux xs basis cs result) =
        toPoly result + toPoly basis *
          ∑ d ∈ range cs.length, C (toQ (cs.getD d EntropyRat.zero)) * ∏ j ∈ range d, (X - C (y j)) := by
  intro cs
  induction cs with
  | nil =>
    intro xs basis result y _ _
    simp [DensePolyRat.newtonToMonomialAux]
  | cons c tail ih =>
    intro xs basis result y hlen hy
    cases tail with
    | nil =>
      rw [DensePolyRat.newtonToMonomialAux, toPoly_add, toPoly_map_mul]
      simp [mul_comm]
    | cons c' rest =>
      cases xs with
      | nil => simp at hlen
      | cons xi xsRest =>
        have hunfold : DensePolyRat.newtonToMonomialAux (xi :: xsRest) basis (c :: c' :: rest) result
            = DensePolyRat.newtonToMonomialAux xsRest
                (DensePolyRat.mul basis [EntropyRat.neg xi, EntropyRat.one]) (c' :: rest)
                (DensePolyRat.add result (basis.map (fun b => EntropyRat.mul c b))) := by
          rw [DensePolyRat.newtonToMonomialAux]
        rw [hunfold, ih xsRest _ _ (fun j => y (j + 1)) (by simp at hlen ⊢; omega)
          (fun j hj => by
            have := hy (j + 1) (by simp at hj ⊢; omega)
            rwa [List.getD_cons_succ] at this)]
        have hy0 : toQ xi = y 0 := by
          have := hy 0 (by simp)
          rwa [List.getD_cons_zero] at this
        -- RHS: peel the `d = 0` term and shift the rest by one node
        have hS : ∑ d ∈ range (c :: c' :: rest).length,
              C (toQ ((c :: c' :: rest).getD d EntropyRat.zero)) * ∏ j ∈ range d, (X - C (y j))
            = C (toQ c) + (X - C (y 0)) * ∑ d ∈ range (c' :: rest).length,
                C (toQ ((c' :: rest).getD d EntropyRat.zero)) * ∏ j ∈ range d, (X - C (y (j + 1))) := by
          rw [show (c :: c' :: rest).length = (c' :: rest).length + 1 from rfl, sum_range_succ',
            mul_sum, List.getD_cons_zero, prod_range_zero, mul_one, add_comm]
          congr 1
          apply sum_congr rfl
          intro d _
          rw [List.getD_cons_succ, prod_range_succ']
          ring
        rw [toPoly_add, toPoly_map_mul, toPoly_mul, toPoly_cons, toPoly_cons, toPoly_nil,
          toQ_neg, toQ_one, hy0, hS, C_neg, C_1]
        ring

theorem toPoly_newtonToMonomial (cs xs : List EntropyRat) (y : ℕ → ℚ)
    (hlen : cs.length ≤ xs.length + 1)
    (hy : ∀ j, j + 1 < cs.length → toQ (xs.getD j EntropyRat.zero) = y j) :
    toPoly (DensePolyRat.newtonToMonomial cs xs) =
      ∑ d ∈ range cs.length, C (toQ (cs.getD d EntropyRat.zero)) * ∏ j ∈ range d, (X - C (y j)) := by
  rw [DensePolyRat.newtonToMonomial, newtonToMonomialAux_spec cs xs _ _ y hlen hy]
  simp [toQ_one]

/-- Output length of `newtonToMonomialAux`. -/
theorem length_newtonToMonomialAux :
    ∀ (cs xs : List EntropyRat) (basis result : DensePolyRat),
      cs ≠ [] → basis ≠ [] → cs.length ≤ xs.length + 1 →
      (DensePolyRat.newtonToMonomialAux xs basis cs result).length
        = max result.length (basis.length + cs.length - 1) := by
  intro cs
  induction cs with
  | nil => intro _ _ _ h; exact absurd rfl h
  | cons c tail ih =>
    intro xs basis result _ hb hlen
    cases tail with
    | nil =>
      rw [DensePolyRat.newtonToMonomialAux, length_add, List.length_map]
      show max result.length basis.length = max result.length (basis.length + 1 - 1)
      rw [Nat.add_sub_cancel]
    | cons c' rest =>
      cases xs with
      | nil => exact absurd hlen (by show ¬ (rest.length + 1 + 1 ≤ 0 + 1); omega)
      | cons xi xsRest =>
        have hunfold : DensePolyRat.newtonToMonomialAux (xi :: xsRest) basis (c :: c' :: rest) result
            = DensePolyRat.newtonToMonomialAux xsRest
                (DensePolyRat.mul basis [EntropyRat.neg xi, EntropyRat.one]) (c' :: rest)
                (DensePolyRat.add result (basis.map (fun b => EntropyRat.mul c b))) := by
          rw [DensePolyRat.newtonToMonomialAux]
        rw [hunfold]
        cases basis with
        | nil => exact absurd rfl hb
        | cons b0 bs =>
          -- the new basis `mul (b0 :: bs) [-xi, 1]` has length `|bs| + 2`, so it is not empty
          have hbasis : DensePolyRat.mul (b0 :: bs) [EntropyRat.neg xi, EntropyRat.one] ≠ [] :=
            fun h => by
              have hl := congrArg List.length h
              rw [length_mul_cons _ _ _ (List.cons_ne_nil _ _)] at hl
              exact absurd hl (by show ¬ (bs.length + 2 = 0); omega)
          have hlen' : (c' :: rest).length ≤ xsRest.length + 1 := by
            have h2 : rest.length + 1 + 1 ≤ xsRest.length + 1 + 1 := hlen
            show rest.length + 1 ≤ xsRest.length + 1
            omega
          rw [ih xsRest _ _ (List.cons_ne_nil _ _) hbasis hlen']
          rw [length_add, List.length_map, length_mul_cons _ _ _ (List.cons_ne_nil _ _)]
          show max (max result.length (bs.length + 1)) (bs.length + 2 + (rest.length + 1) - 1)
            = max result.length (bs.length + 1 + (rest.length + 1 + 1) - 1)
          omega

end Bridge

/-! ## §5 — The round trip -/

/-- The nodes list of `fromValueRep`: `toQ` of entry `j` is `nodes j`. -/
theorem nodesList_getD (N j : ℕ) (hj : j < N) :
    toQ (((List.range N).map DensePolyRat.samplePoint).getD j EntropyRat.zero) = nodes j := by
  rw [List.getD_eq_getElem (hn := by simpa using hj)]
  simp [toQ_samplePoint']

/-- `toPoly` of the tree's `fromValueRep` is the Newton form on the value list. -/
theorem toPoly_fromValueRep (samples : List EntropyRat) (h1 : 1 ≤ samples.length) :
    toPoly (DensePolyRat.fromValueRep samples)
      = newton nodes (fun j => toQ (samples.getD j EntropyRat.zero)) 0 (samples.length - 1) := by
  have hxsl : ((List.range samples.length).map DensePolyRat.samplePoint).length = samples.length := by
    simp
  obtain ⟨hnclen, hncval⟩ := newtonCoeffsAux_spec nodes (fun j => toQ (samples.getD j EntropyRat.zero))
    nodes_injective _ _ hxsl (fun j hj => nodesList_getD samples.length j hj)
    samples.length samples 0 rfl (by omega) (fun j _ => rfl)
  show toPoly (DensePolyRat.newtonToMonomial
    (DensePolyRat.newtonCoeffsAux samples.length ((List.range samples.length).map DensePolyRat.samplePoint) samples 0)
    ((List.range samples.length).map DensePolyRat.samplePoint)) = _
  rw [toPoly_newtonToMonomial _ _ nodes (by omega)
    (fun j hj => nodesList_getD samples.length j (by omega))]
  rw [hnclen, newton, show samples.length - 1 + 1 = samples.length by omega]
  apply sum_congr rfl
  intro d hd
  rw [hncval d (mem_range.1 hd), Nat.zero_add, omega]
  congr 1
  apply prod_congr rfl
  intro j _
  rw [Nat.zero_add]

/-- At the `toPoly` level the round trip is exact for every `p` (including `[]`). -/
theorem toPoly_fromValueRep_toValueRep (p : DensePolyRat) :
    toPoly (DensePolyRat.fromValueRep (DensePolyRat.toValueRep p)) = toPoly p := by
  have hN1 : 1 ≤ max p.length 1 := le_max_right _ _
  have hsl : (DensePolyRat.toValueRep p).length = max p.length 1 := length_toValueRep p
  rw [toPoly_fromValueRep _ (by omega), hsl]
  apply Polynomial.eq_of_degrees_lt_of_eval_index_eq (range (max p.length 1)) (nodes_injOn _)
  · rw [card_range]
    have := degree_newton_lt nodes (fun j => toQ ((DensePolyRat.toValueRep p).getD j EntropyRat.zero))
      0 (max p.length 1 - 1)
    rwa [show max p.length 1 - 1 + 1 = max p.length 1 by omega] at this
  · rw [card_range]
    exact degree_toPoly_lt p _ (le_max_left _ _)
  · intro k hk
    have hk' := mem_range.1 hk
    have := eval_newton_node nodes (fun j => toQ ((DensePolyRat.toValueRep p).getD j EntropyRat.zero))
      nodes_injective (max p.length 1 - 1) 0 k (by omega)
    rw [Nat.zero_add] at this
    rw [this]
    exact toValueRep_getD p k hk'

theorem length_fromValueRep (samples : List EntropyRat) (h : samples ≠ []) :
    (DensePolyRat.fromValueRep samples).length = samples.length := by
  have hpos : 0 < samples.length := List.length_pos_iff_ne_nil.mpr h
  have hxsl : ((List.range samples.length).map DensePolyRat.samplePoint).length = samples.length := by
    simp
  obtain ⟨hnclen, -⟩ := newtonCoeffsAux_spec nodes (fun j => toQ (samples.getD j EntropyRat.zero))
    nodes_injective _ _ hxsl (fun j hj => nodesList_getD samples.length j hj)
    samples.length samples 0 rfl (by omega) (fun j _ => rfl)
  show (DensePolyRat.newtonToMonomial
    (DensePolyRat.newtonCoeffsAux samples.length ((List.range samples.length).map DensePolyRat.samplePoint) samples 0)
    ((List.range samples.length).map DensePolyRat.samplePoint)).length = _
  rw [DensePolyRat.newtonToMonomial, length_newtonToMonomialAux _ _ _ _
    (by rw [← List.length_pos_iff_ne_nil, hnclen]; exact hpos) (by simp) (by rw [hnclen]; omega)]
  rw [hnclen]
  simp only [List.length_nil, List.length_singleton]
  omega

/-- **The round trip.** For a nonempty coefficient list the tree's Newton-DD inverse recovers
the list exactly (same length, same entries). -/
theorem fromValueRep_toValueRep (p : DensePolyRat) (hp : p ≠ []) :
    DensePolyRat.fromValueRep (DensePolyRat.toValueRep p) = p := by
  apply toPoly_inj_of_length _ _ _ (toPoly_fromValueRep_toValueRep p)
  have hpos : 0 < p.length := List.length_pos_iff_ne_nil.mpr hp
  rw [length_fromValueRep _ (by rw [← List.length_pos_iff_ne_nil, length_toValueRep]; omega),
    length_toValueRep]
  omega

set_option maxRecDepth 4000 in
/-- The empty list is the one exception: the tree samples it as `[0]` and returns `[0]`. -/
theorem fromValueRep_toValueRep_nil :
    DensePolyRat.fromValueRep (DensePolyRat.toValueRep []) = [EntropyRat.zero] := by
  decide

/-- The exact equality the tree's maps satisfy, for every `p`. -/
theorem fromValueRep_toValueRep_eq (p : DensePolyRat) :
    DensePolyRat.fromValueRep (DensePolyRat.toValueRep p) =
      if p = [] then [EntropyRat.zero] else p := by
  split_ifs with h
  · subst h; exact fromValueRep_toValueRep_nil
  · exact fromValueRep_toValueRep p h

end RoundTrip

end InformationTheory
