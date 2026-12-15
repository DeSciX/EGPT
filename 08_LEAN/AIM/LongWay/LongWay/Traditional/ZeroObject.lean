-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Traditional.SourceRate
public import LongWay.Traditional.EntropyComplexTie
public import LongWay.Traditional.LeftoverStrip
public import InformationTheory.Traditional.RiemannZeta.ModesInStrip
public import InformationTheory.Traditional.RiemannZeta.PlanckIntegral

/-!
# Traditional: a point of the plane as one object against the budget

A point `s` is one complex number. Read against an instance's budget of `2^t` flips it is the one
object `s` times the budget's information (`budget_object`, from the class's `covariance` member:
the budget's information is `t` times one flip's, for every cost that adds on products).

* THE TWO PARTS, AGAINST THE SAME BUDGET (`budget_object_parts`): the real part is the share of
  the budget's information; the imaginary part is the height times the budget's information.
* THE SHADOW AS A WHOLE NUMBER (`shadow_object_parts`, `station_shadow_whole`): the shadow point
  `1 − s` read against the same budget has the complementary share and the SAME height REVERSED;
  station and shadow together are the budget's whole information, a real number.
* THE SHADOW IS THE STATION REVERSED EXACTLY AT ONE HALF (`shadow_is_reversed_iff`,
  `shadow_object_reversed_iff`): the shadow is the station with its oscillation run the other way
  (the conjugate) exactly when the real part is one half.
* THE IMAGINARY PART ACTS BY TURNS (`turns`, `turns_adds`, `oscillation_turns`): the height times a
  count's cost, in whole turns, adds when counts multiply; a count's oscillation reads only the
  fraction of a turn; the whole turns do not enter it.
* AT A ZERO (`zeta_conj_strip`, `zero_shadow_reversed`, `shadow_reversed_parts`): right of 0 zeta
  commutes with reversing the oscillation; so at a zero of the strip the shadow reversed,
  `1 − conj s`, is a zero too, with the same height and the complementary share.
* `riemannHypothesis_iff_one_zero_per_height`: RESTATEMENT, closes nothing: Mathlib's type holds
  exactly when a height carries at most one zero of the strip.

Nothing here proves `RiemannHypothesis`. Mathlib's complex numbers are used; statements print `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace IIDParticleSource

open Traditional Complex

/-- **THE POINT AS ONE OBJECT AGAINST THE BUDGET**: the budget of `2^t` flips read at the point
`s` is `s` times the budget's information, by the class's covariance member -/
theorem budget_object (α : Type) (t : ℕ) [inst : IIDParticleSource α t] (s : ℂ) :
    LogRatio.read (Reflection.costAt s) (LogRatio.budget (LogRatio.boardUnits t))
      = s * (((t : ℝ) * Reflection.realCost 2 : ℝ) : ℂ) := by
  rw [(@IIDParticleSource.covariance α t inst ℂ _ (Reflection.costAt s)
    (Reflection.costAt_adds s)).1]
  unfold Reflection.costAt
  push_cast
  ring

/-- THE TWO PARTS, AGAINST THE SAME BUDGET: the real part is the share times the budget's
information, the imaginary part the height times the budget's information -/
theorem budget_object_parts (α : Type) (t : ℕ) [inst : IIDParticleSource α t] (s : ℂ) :
    (LogRatio.read (Reflection.costAt s) (LogRatio.budget (LogRatio.boardUnits t))).re
        = s.re * ((t : ℝ) * Reflection.realCost 2) ∧
    (LogRatio.read (Reflection.costAt s) (LogRatio.budget (LogRatio.boardUnits t))).im
        = s.im * ((t : ℝ) * Reflection.realCost 2) := by
  rw [budget_object α t s]
  exact ⟨Complex.re_mul_ofReal _ _, Complex.im_mul_ofReal _ _⟩

/-- THE SHADOW AS A WHOLE NUMBER: the shadow point read against the same budget has the
complementary share and the same height reversed -/
theorem shadow_object_parts (α : Type) (t : ℕ) [inst : IIDParticleSource α t] (s : ℂ) :
    (LogRatio.read (Reflection.costAt (1 - s)) (LogRatio.budget (LogRatio.boardUnits t))).re
        = (1 - s.re) * ((t : ℝ) * Reflection.realCost 2) ∧
    (LogRatio.read (Reflection.costAt (1 - s)) (LogRatio.budget (LogRatio.boardUnits t))).im
        = -(s.im * ((t : ℝ) * Reflection.realCost 2)) := by
  obtain ⟨h1, h2⟩ := budget_object_parts α t (1 - s)
  rw [h1, h2]
  constructor
  · simp
  · simp

/-- STATION AND SHADOW TOGETHER ARE THE BUDGET'S WHOLE INFORMATION, a real number: the two heights
cancel and the two shares add to the whole -/
theorem station_shadow_whole (α : Type) (t : ℕ) [inst : IIDParticleSource α t] (s : ℂ) :
    LogRatio.read (Reflection.costAt s) (LogRatio.budget (LogRatio.boardUnits t))
      + LogRatio.read (Reflection.costAt (1 - s)) (LogRatio.budget (LogRatio.boardUnits t))
      = (((t : ℝ) * Reflection.realCost 2 : ℝ) : ℂ) := by
  rw [budget_object α t s, budget_object α t (1 - s)]
  ring

/-- **THE SHADOW IS THE STATION REVERSED EXACTLY AT ONE HALF**, as points: `1 − s` is the conjugate
of `s` exactly when the real part is one half -/
theorem shadow_is_reversed_iff (s : ℂ) : 1 - s = (starRingEnd ℂ) s ↔ s.re = 1 / 2 := by
  rw [Complex.ext_iff]
  simp only [Complex.sub_re, Complex.one_re, Complex.conj_re, Complex.sub_im, Complex.one_im,
    Complex.conj_im, zero_sub, and_true]
  constructor <;> intro h <;> linarith

/-- **THE SHADOW'S OBJECT IS THE STATION'S REVERSED EXACTLY AT ONE HALF**, against any budget of at
least one flip: the same heights reversed always; the same share exactly at one half -/
theorem shadow_object_reversed_iff (α : Type) (t : ℕ) [inst : IIDParticleSource α t] (s : ℂ) (ht : 0 < t) :
    LogRatio.read (Reflection.costAt (1 - s)) (LogRatio.budget (LogRatio.boardUnits t))
        = (starRingEnd ℂ)
          (LogRatio.read (Reflection.costAt s) (LogRatio.budget (LogRatio.boardUnits t)))
      ↔ s.re = 1 / 2 := by
  have hb : 0 < (t : ℝ) * Reflection.realCost 2 :=
    mul_pos (by exact_mod_cast ht) realCost_two_pos
  obtain ⟨a1, a2⟩ := budget_object_parts α t s
  obtain ⟨b1, b2⟩ := shadow_object_parts α t s
  rw [Complex.ext_iff, Complex.conj_re, Complex.conj_im, a1, a2, b1, b2]
  constructor
  · rintro ⟨h, _⟩
    have := mul_right_cancel₀ hb.ne' h
    linarith
  · intro h
    exact ⟨by rw [h]; norm_num, rfl⟩

end IIDParticleSource

open Traditional in
/-- THE TURNS of a count at a height: the height times the count's cost, in whole turns -/
noncomputable def turns (τ : ℝ) (n : ℕ+) : ℝ := τ * Reflection.realCost n / (2 * Real.pi)

open Traditional in
/-- the turns add when counts multiply -/
theorem turns_adds (τ : ℝ) (a b : ℕ+) : turns τ (a * b) = turns τ a + turns τ b := by
  unfold turns
  rw [Reflection.realCost_adds]
  ring

open Traditional in
/-- **THE IMAGINARY PART ACTS BY THE FRACTION OF A TURN**: a count's oscillation at a height reads
only the fractional part of its turns; the whole turns do not enter it -/
theorem oscillation_turns (τ : ℝ) (n : ℕ+) :
    (((n : ℕ) : ℂ)) ^ (-((τ : ℂ) * Complex.I))
      = Complex.exp (-(((2 * Real.pi * Int.fract (turns τ n) : ℝ) : ℂ)) * Complex.I) := by
  have hn : (((n : ℕ) : ℂ)) ≠ 0 := Nat.cast_ne_zero.mpr n.ne_zero
  have hT : τ * Reflection.realCost n = 2 * Real.pi * turns τ n := by
    unfold turns
    field_simp
  have hsplit : turns τ n = (⌊turns τ n⌋ : ℝ) + Int.fract (turns τ n) :=
    (Int.floor_add_fract _).symm
  have key : -(((τ * Reflection.realCost n : ℝ) : ℂ)) * Complex.I
      = -(((2 * Real.pi * Int.fract (turns τ n) : ℝ) : ℂ)) * Complex.I
        + ((-⌊turns τ n⌋ : ℤ) : ℂ) * (2 * Real.pi * Complex.I) := by
    rw [hT]
    conv_lhs => rw [hsplit]
    push_cast
    ring
  rw [Complex.cpow_def_of_ne_zero hn, ← Complex.natCast_log]
  have e : ((Real.log ((n : ℕ) : ℝ) : ℝ) : ℂ) * -((τ : ℂ) * Complex.I)
      = -(((τ * Reflection.realCost n : ℝ) : ℂ)) * Complex.I := by
    unfold Reflection.realCost
    push_cast
    ring
  rw [e, key, Complex.exp_add, Complex.exp_int_mul_two_pi_mul_I, mul_one]

/-! ## At a zero: the shadow reversed is a zero of the same height -/

open MeasureTheory Set in
/-- **ZETA COMMUTES WITH REVERSING THE OSCILLATION**, right of 0: zeta at the conjugate point is the
conjugate of zeta, from the library's strip formula (the leftover's weights are real) -/
theorem zeta_conj_strip (s : ℂ) (hs : 0 < s.re) (hs1 : s ≠ 1) :
    riemannZeta ((starRingEnd ℂ) s) = (starRingEnd ℂ) (riemannZeta s) := by
  have hc : 0 < ((starRingEnd ℂ) s).re := by rw [Complex.conj_re]; exact hs
  have hc1 : (starRingEnd ℂ) s ≠ 1 := by
    intro h
    apply hs1
    have := congrArg (starRingEnd ℂ) h
    simpa using this
  have hI : (∫ x in Ioi (1 : ℝ), ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-(starRingEnd ℂ) s - 1))
      = (starRingEnd ℂ) (∫ x in Ioi (1 : ℝ), ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1)) := by
    rw [← integral_conj]
    refine setIntegral_congr_fun measurableSet_Ioi (fun x hx => ?_)
    have hx0 : (0 : ℝ) < x := lt_trans one_pos hx
    have harg : ((x : ℂ)).arg ≠ Real.pi := by
      rw [Complex.arg_ofReal_of_nonneg hx0.le]; exact Real.pi_ne_zero.symm
    have h := Complex.cpow_conj (x : ℂ) (-s - 1) harg
    rw [Complex.conj_ofReal] at h
    have hexp : (starRingEnd ℂ) (-s - 1) = -(starRingEnd ℂ) s - 1 := by
      rw [map_sub, map_neg, map_one]
    show ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-(starRingEnd ℂ) s - 1)
      = (starRingEnd ℂ) (((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1))
    rw [map_mul, Complex.conj_ofReal, ← hexp, h]
  rw [Traditional.LeftoverStrip.zeta_strip _ hc hc1, Traditional.LeftoverStrip.zeta_strip s hs hs1,
    hI, map_sub, map_div₀, map_sub, map_one, map_mul]

/-- **AT A ZERO, THE SHADOW REVERSED IS A ZERO**: in the strip, if zeta vanishes at `s` it vanishes
at `1 − conj s`, the point with the SAME height and the complementary share -/
theorem zero_shadow_reversed (s : ℂ) (h0 : 0 < s.re) (h1 : s.re < 1) (hz : riemannZeta s = 0) :
    riemannZeta (1 - (starRingEnd ℂ) s) = 0 := by
  have hs1 : s ≠ 1 := by intro e; rw [e] at h1; simp at h1
  have hconj : riemannZeta ((starRingEnd ℂ) s) = 0 := by
    rw [zeta_conj_strip s h0 hs1, hz, map_zero]
  have hc0 : 0 < ((starRingEnd ℂ) s).re := by rw [Complex.conj_re]; exact h0
  have hm0 : 0 < (1 - (starRingEnd ℂ) s).re := by
    rw [Complex.sub_re, Complex.one_re, Complex.conj_re]; linarith
  rw [Traditional.Reflection.zeta_zero_iff_completed hm0, Traditional.Reflection.completed_reflection,
    ← Traditional.Reflection.zeta_zero_iff_completed hc0]
  exact hconj

/-- the shadow reversed has the same height and the complementary share -/
theorem shadow_reversed_parts (s : ℂ) :
    (1 - (starRingEnd ℂ) s).im = s.im ∧ (1 - (starRingEnd ℂ) s).re = 1 - s.re := by
  constructor <;> simp

/-- RESTATEMENT, closes nothing: `RiemannHypothesis` holds exactly when a height carries at most one
zero of the strip: two zeros of the strip with the same imaginary part are the same point. The
uniqueness of the object at a height is the whole statement -/
theorem riemannHypothesis_iff_one_zero_per_height :
    RiemannHypothesis ↔
      ∀ a b : ℂ, 0 < a.re → a.re < 1 → 0 < b.re → b.re < 1 →
        riemannZeta a = 0 → riemannZeta b = 0 → a.im = b.im → a = b := by
  constructor
  · intro hRH a b ha0 ha1 hb0 hb1 hza hzb him
    have hra := hRH a hza (Traditional.PlanckIntegral.not_trivial_of_re_pos ha0)
      (fun e => by rw [e] at ha1; simp at ha1)
    have hrb := hRH b hzb (Traditional.PlanckIntegral.not_trivial_of_re_pos hb0)
      (fun e => by rw [e] at hb1; simp at hb1)
    exact Complex.ext (hra.trans hrb.symm) him
  · intro hU
    rw [Traditional.ModesInStrip.rh_iff_no_zero_right]
    intro s h12 h1 hz
    have h0 : 0 < s.re := by linarith
    obtain ⟨him, hre⟩ := shadow_reversed_parts s
    have e := hU s (1 - (starRingEnd ℂ) s) h0 h1 (by rw [hre]; linarith) (by rw [hre]; linarith) hz
      (zero_shadow_reversed s h0 h1 hz) him.symm
    have hr := congrArg Complex.re e
    rw [hre] at hr
    linarith

end InformationTheory
