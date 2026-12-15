-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Source.EntropyComplex
public import LongWay.Source.ComplexCut
public import LongWay.Source.ShareCut
public import InformationTheory.Traditional.EntropyNumber.Complex
public import InformationTheory.Traditional.RiemannZeta.Tie
public import LongWay.Transport.RealReading

/-!
# Traditional: `EntropyComplex` and Mathlib's complex numbers

The standard dress of the core module `Source/EntropyComplex.lean`. Nothing here is about
the zeros of `riemannZeta`, and nothing here states or proves `RiemannHypothesis`.

* `EntropyComplex.toLevelOne : EntropyComplex ≃ Nat_L 1`: the pair form followed by
  `ComplexConstructible.levelOneProdEquiv`; an `EntropyComplex` is a level-one object.
* `EntropyComplex.plane`, `ofComplex`, `plane_ofComplex`, `plane_ofComplex_strip`: THE CROSSING. A
  top-form object reads as a point of Mathlib's plane, real part the share read within one flip
  and imaginary part the height; every point of the strip (real part from 0 up to 1) is the
  reading of its own digits. `EntropyShare.readReal_stream`, `fracRead_ofStream`: a share has no
  whole part.
* `EntropyComplex.plane_stationShare`: the station's share of the information in the whole weight,
  at the point an object reads as, is the object's real part read, at every scale.

* `EntropyComplex.isZero_ofParts_iff_share`: a cut of a budget is a zero exactly when the held
  part's share of the budget is one half (the share read in Mathlib's rationals).

THE PLANE IS THE ONE READING. Each part is a level-one stream read whole; the real part's whole
digits and its fractional digits, the share within one flip, are its two parts (`plane_re_parts`,
`plane_im_parts`).

* `fracRead_step`, `fracRead_budget`, `EntropyComplex.share_budget`, `share_offset_budget`: at
  every budget of `2^m` units, the share times the budget is what the object's own source holds
  plus what is carried, the digits not yet read. An identity at every budget.
* `EntropyComplex.share_of_centred`: an object whose cut is a zero at every budget has the share
  one half within the flip.

Mathlib's reals and complex numbers are used; this file is outside the core.
-/

@[expose] public section

namespace InformationTheory

open Traditional.ComplexConstructible

/-- AN `EntropyComplex` IS A LEVEL-ONE OBJECT: the pair form on the base doubled -/
def EntropyComplex.toLevelOne : EntropyComplex ≃ Nat_L 1 :=
  EntropyComplex.pairEquiv.trans
    ((Equiv.prodCongr EntropyShare.levelOne (Equiv.refl EntropyReal)).trans
      (show Nat_L 1 × Nat_L 1 ≃ Nat_L 1 from levelOneProdEquiv))

/-- **THE PLANE**: the reading of a top-form object as a point of Mathlib's plane. The real part is
the share, read within one flip; the imaginary part is the height. Each part is read by the
library's own reader of a stream -/
noncomputable def EntropyComplex.plane (z : EntropyComplex) : ℂ :=
  ⟨z.re.stream.readReal, z.im.readReal⟩

theorem EntropyComplex.plane_re (z : EntropyComplex) : z.plane.re = z.re.stream.readReal := rfl

theorem EntropyComplex.plane_im (z : EntropyComplex) : z.plane.im = z.im.readReal := rfl

/-- a share's stream reads as its fractional digits read: a share has no whole part -/
theorem EntropyShare.readReal_stream (s : EntropyShare) :
    s.stream.readReal = fracRead (EntropyOrder.bits s.stream) := by
  show ((wholeRead (EntropyOrder.bits s.stream) : ℤ) : ℝ) + fracRead (EntropyOrder.bits s.stream) = _
  have h : wholeRead (EntropyOrder.bits s.stream) = 0 := by
    unfold wholeRead
    have e : ∀ n : ℕ,
        (if EntropyOrder.bits s.stream (2 * (n + 1)) then (1 : ℤ) else 0) * (2 ^ n : ℤ) = 0 := by
      intro n
      rw [EntropyShare.bits_stream_whole]
      simp
    simp only [e, tsum_zero, mul_zero]
  rw [h, Int.cast_zero, zero_add]

/-- the share of a stream reads as the stream's fractional digits read -/
theorem EntropyShare.fracRead_ofStream (x : EntropyReal) :
    fracRead (EntropyOrder.bits (EntropyShare.ofStream x).stream) = fracRead (EntropyOrder.bits x) := by
  unfold fracRead
  refine tsum_congr fun n => ?_
  rw [EntropyShare.bits_stream_frac]
  show (if x (EntropyNat.ofNat (2 * EntropyNat.toNat (EntropyNat.ofNat n) + 1)) then (1 : ℝ) else 0)
    / _ = _
  rw [EntropyNat.ofNat_toNat]
  rfl

/-- the top-form object of a point of the plane: the share of its real part's digits, and its
imaginary part's digits -/
noncomputable def EntropyComplex.ofComplex (s : ℂ) : EntropyComplex :=
  ⟨EntropyShare.ofStream (EntropyReal.ofReal s.re), EntropyReal.ofReal s.im⟩

/-- the object of a point reads with the share of the point's real part within one flip -/
theorem EntropyComplex.plane_ofComplex (s : ℂ) :
    (EntropyComplex.ofComplex s).plane = ⟨Int.fract s.re, s.im⟩ := by
  refine Complex.ext ?_ (EntropyReal.readReal_ofReal s.im)
  show (EntropyShare.ofStream (EntropyReal.ofReal s.re)).stream.readReal = Int.fract s.re
  rw [EntropyShare.readReal_stream, EntropyShare.fracRead_ofStream]
  show fracRead (entropyRealEquivFunNat (entropyRealEquivFunNat.symm (digitsOf s.re))) = _
  rw [Equiv.apply_symm_apply]
  exact fracRead_digitsOf s.re

/-- **EVERY POINT OF THE STRIP IS THE READING OF ITS OWN DIGITS**: real part from 0 up to 1 -/
theorem EntropyComplex.plane_ofComplex_strip (s : ℂ) (h0 : 0 ≤ s.re) (h1 : s.re < 1) :
    (EntropyComplex.ofComplex s).plane = s :=
  (EntropyComplex.plane_ofComplex s).trans (Complex.ext (Int.fract_eq_self.2 ⟨h0, h1⟩) rfl)

/-- THE REAL PART IS THE STATION'S SHARE: at the point an object reads as, the station's share of
the information in the whole weight `e^u` is the object's real part read, at every scale `u`
(`Tie.stationShare_eq_re`, the owner) -/
theorem EntropyComplex.plane_stationShare (z : EntropyComplex) {u : ℝ} (hu : u ≠ 0) :
    Traditional.Tie.stationShare z.plane u = z.re.stream.readReal :=
  Traditional.Tie.stationShare_eq_re _ hu

/-- THE ZERO IS THE HALF SHARE: a cut of a budget of `h + l` units is a zero exactly when the held
part's share of the budget is one half -/
theorem EntropyComplex.isZero_ofParts_iff_share (h l : ℕ) (hb : 0 < h + l) :
    (EntropyComplex.ofParts h l).IsZero ↔ (h : ℚ) / ((h : ℚ) + l) = 1 / 2 := by
  have hb' : ((h : ℚ) + l) ≠ 0 := by exact_mod_cast hb.ne'
  rw [EntropyComplex.isZero_ofParts, div_eq_iff hb']
  constructor
  · rintro rfl
    ring
  · intro e
    have e' : (h : ℚ) = l := by linarith
    exact_mod_cast e'

/-! ## The reading crossing -/

open EntropyOrder

/-- THE PLANE'S REAL PART, IN ITS TWO PARTS: the whole digits read, plus the share within one flip
(the fractional digits read) -/
theorem EntropyComplex.plane_re_parts (z : EntropyComplex) :
    z.plane.re = (wholeRead (bits z.re.stream) : ℝ) + fracRead (bits z.re.stream) := rfl

/-- THE PLANE'S IMAGINARY PART, IN ITS TWO PARTS: the whole digits read, plus the fractional digits
read -/
theorem EntropyComplex.plane_im_parts (z : EntropyComplex) :
    z.plane.im = (wholeRead (bits z.im) : ℝ) + fracRead (bits z.im) := rfl

/-- the digits of a stream from the budget of `2^m` units on -/
def digitsFrom (s : ℕ → Bool) (m : ℕ) : ℕ → Bool := fun i => s (i + 2 * m)

theorem fracRead_summable (s : ℕ → Bool) :
    Summable fun n : ℕ => (if s (2 * n + 1) then (1 : ℝ) else 0) / (2 ^ (n + 1) : ℝ) := by
  refine Summable.of_nonneg_of_le (fun n => ?_) (fun n => ?_)
    (summable_geometric_two.mul_left (1 / 2 : ℝ))
  · positivity
  · have h2 : (0 : ℝ) < 2 ^ (n + 1) := by positivity
    have e : (1 / 2 : ℝ) * (1 / 2) ^ n = 1 / 2 ^ (n + 1) := by
      rw [one_div_pow, pow_succ]; field_simp
    rw [e]
    split_ifs
    · exact le_refl _
    · rw [zero_div]; positivity

/-- ONE LEVEL IS THE NEXT AT HALF WEIGHT, PLUS THE CARRY: the digits from the budget of `2^m` on
read as half the carry plus half of what the digits from `2^(m+1)` on read -/
theorem fracRead_step (s : ℕ → Bool) (m : ℕ) :
    fracRead (digitsFrom s m)
      = ((s (2 * m + 1)).toNat : ℝ) / 2 + fracRead (digitsFrom s (m + 1)) / 2 := by
  unfold fracRead
  rw [(fracRead_summable (digitsFrom s m)).tsum_eq_zero_add, ← tsum_div_const]
  congr 1
  · have e : digitsFrom s m (2 * 0 + 1) = s (2 * m + 1) := by
      show s (2 * 0 + 1 + 2 * m) = s (2 * m + 1)
      congr 1; ring
    rw [e]
    cases s (2 * m + 1) <;> simp
  · refine tsum_congr fun n => ?_
    have e : digitsFrom s m (2 * (n + 1) + 1) = digitsFrom s (m + 1) (2 * n + 1) := by
      show s (2 * (n + 1) + 1 + 2 * m) = s (2 * n + 1 + 2 * (m + 1))
      congr 1; ring
    rw [e, pow_succ (2 : ℝ) (n + 1), div_div]

/-- THE SHARE TIMES THE BUDGET IS WHAT IS HELD PLUS WHAT IS CARRIED: at every budget of `2^m`
units, the share read, times the budget, is the first `m` digits spelled as a whole number plus
what the digits not yet read read -/
theorem fracRead_budget (s : ℕ → Bool) :
    ∀ m : ℕ, fracRead s * 2 ^ m = (fracSpell s m : ℝ) + fracRead (digitsFrom s m)
  | 0 => by
    have e : digitsFrom s 0 = s := rfl
    rw [e, pow_zero, mul_one]
    show fracRead s = ((0 : ℕ) : ℝ) + fracRead s
    rw [Nat.cast_zero, zero_add]
  | m + 1 => by
    have ih := fracRead_budget s m
    have st := fracRead_step s m
    have e : fracSpell s (m + 1) = 2 * fracSpell s m + (s (2 * m + 1)).toNat := rfl
    rw [e, pow_succ, ← mul_assoc, ih, st]
    push_cast
    ring

/-- at every budget of `2^m` units, the object's share times the budget is what the station holds
plus what is carried -/
theorem EntropyComplex.share_budget (z : EntropyComplex) (m : ℕ) :
    fracRead (bits z.re.stream) * 2 ^ m = (z.heldAt m : ℝ) + fracRead (digitsFrom (bits z.re.stream) m) :=
  fracRead_budget (bits z.re.stream) m

/-- THE OFFSET FROM THE CENTRE, AT EVERY BUDGET: the share's offset from one half, doubled, times
the budget, is the held count less the left count, plus twice what is carried -/
theorem EntropyComplex.share_offset_budget (z : EntropyComplex) (m : ℕ) :
    (2 * fracRead (bits z.re.stream) - 1) * 2 ^ m
      = (2 * (z.heldAt m : ℝ) - 2 ^ m) + 2 * fracRead (digitsFrom (bits z.re.stream) m) := by
  have h := z.share_budget m
  linear_combination 2 * h

/-- THE CENTRE AT EVERY BUDGET READS ONE HALF: an object whose cut is a zero at every budget reads
with real part one half -/
theorem EntropyComplex.share_of_centred (z : EntropyComplex)
    (hc : ∀ m, (z.cutAt (m + 1)).IsZero) : fracRead (bits z.re.stream) = 1 / 2 := by
  obtain ⟨h1, h0⟩ := (EntropyComplex.centred_iff_record z).1 hc
  unfold fracRead
  rw [tsum_eq_single 0]
  · rw [show bits z.re.stream (2 * 0 + 1) = true from h1]
    norm_num
  · intro n hn
    obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hn
    rw [show bits z.re.stream (2 * (k + 1) + 1) = false from h0 k]
    simp

end InformationTheory
