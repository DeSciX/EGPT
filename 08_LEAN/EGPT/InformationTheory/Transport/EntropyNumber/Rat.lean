-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.EntropyNumber.Rat

/-!
# Transport of `InformationTheory.EntropyNumber.Rat`

This file holds the readings of `InformationTheory.EntropyNumber.Rat` in Mathlib's rationals: the declarations of that
file that depend on `Classical.choice`, moved here unchanged. The core file is free of choice.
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
/-- Decodes the abstract mathematical value `p/q` from its canonical
`List Bool` representation. -/
noncomputable def EntropyRat.toRat (r : EntropyRat) : ℚ :=
  let s := EntropyRat.sign r
  let p := EntropyRat.num r
  let q := EntropyRat.den r
  let num_int : ℤ := if s then p else -p
  mkRat num_int q

set_option linter.flexible false in
/-- The canonical equivalence `EntropyRat ≃ ℚ`. -/
noncomputable def entropyRatEquivRat : EntropyRat ≃ ℚ :=
{ toFun    := EntropyRat.toRat,
  invFun   := EntropyRat.ofRat,
  left_inv := by
    intro r
    apply Subtype.ext
    rcases r.property with ⟨s, p, q, h_struct, h_q_pos, h_coprime,
      h_zero_sign⟩
    have h_toRat_r_eq_mkRat :
        EntropyRat.toRat r = mkRat (if s then p else -p) q := by
      dsimp [EntropyRat.toRat]
      have h_s_loc : EntropyRat.sign r = s := by
        dsimp [EntropyRat.sign]; simp [h_struct]
      have h_p_loc : EntropyRat.num r = p := by
        dsimp [EntropyRat.num]; rw [h_struct, List.singleton_append]
        simp [List.tail_cons, List.count_append,
              List.count_replicate, add_zero]
      have h_q_loc : EntropyRat.den r = q := by
        dsimp [EntropyRat.den]; rw [h_struct, List.singleton_append]
        simp [List.tail_cons, List.count_append,
              List.count_replicate, zero_add]
      rw [h_s_loc, h_p_loc, h_q_loc]
    dsimp [EntropyRat.ofRat]
    rw [h_toRat_r_eq_mkRat]
    have h_num_den :
      (mkRat (if s then (↑p : ℤ) else -(↑p : ℤ)) q).num =
        (if s then (↑p : ℤ) else -(↑p : ℤ)) ∧
      (mkRat (if s then (↑p : ℤ) else -(↑p : ℤ)) q).den = q := by
      let v : ℤ := if s then ↑p else -↑p
      have hq_pos_int : (0 : ℤ) < (q : ℤ) := by exact_mod_cast h_q_pos
      have h_coprime_int :
        (Int.natAbs v).Coprime (Int.natAbs (q : ℤ)) := by
        dsimp only [v]
        rw [Int.natAbs_natCast q]
        split_ifs with hs_cond
        · simp only [Int.natAbs_natCast]; exact h_coprime
        · simp only [Int.natAbs_neg, Int.natAbs_natCast]
          exact h_coprime
      constructor
      · rw [Rat.mkRat_eq_divInt v q, Rat.divInt_eq_div v ↑q]
        exact Rat.num_div_eq_of_coprime hq_pos_int h_coprime_int
      · rw [Rat.mkRat_eq_divInt v q, Rat.divInt_eq_div v ↑q]
        have h_den := Rat.den_div_eq_of_coprime hq_pos_int h_coprime_int
        exact_mod_cast h_den
    rw [h_num_den.1, h_num_den.2, h_struct]
    simp
    constructor
    · by_cases hs : s
      · simp [hs]
      · simp [hs]
        have hp_ne_zero : p ≠ 0 := by
          intro hp_is_zero
          exact hs (h_zero_sign hp_is_zero)
        omega
    · omega,
  right_inv := by
    intro q_in
    show EntropyRat.toRat (EntropyRat.ofRat q_in) = q_in
    simp (config := { decide := true }) [EntropyRat.toRat, EntropyRat.ofRat,
      EntropyRat.num, EntropyRat.sign, EntropyRat.den,
      List.head_cons, List.tail_cons, List.count_append,
      List.count_replicate_self, List.count_replicate]
    by_cases h_nonneg : (0 : ℚ) ≤ q_in
    · -- Goal: mkRat (↑q_in.num.natAbs) q_in.den = q_in
      have h_num_nn : 0 ≤ q_in.num := Rat.num_nonneg.2 h_nonneg
      rw [Int.natAbs_of_nonneg h_num_nn]
      simp only [h_nonneg, ite_true]
      exact Rat.mkRat_self q_in
    · -- Goal: mkRat (-↑q_in.num.natAbs) q_in.den = q_in
      have h_lt : q_in < 0 := lt_of_not_ge h_nonneg
      have h_num_neg : q_in.num < 0 := Rat.num_neg.mpr h_lt
      simp only [h_nonneg, ite_false]
      have h_abs : (↑q_in.num.natAbs : ℤ) = -q_in.num := by omega
      rw [h_abs, neg_neg]
      exact Rat.mkRat_self q_in }

end InformationTheory
