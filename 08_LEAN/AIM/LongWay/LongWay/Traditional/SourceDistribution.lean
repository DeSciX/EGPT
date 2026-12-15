-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Source.ShareCut
public import InformationTheory.Entropy.Uniqueness
public import InformationTheory.Traditional.RiemannZeta.Tie
public import Mathlib.Analysis.SpecialFunctions.BinaryEntropy

/-!
# Traditional: every instance of the source is a distribution

An instance of the abstract source is identified by its budget of `2^t` flips. The budget's units
are a distribution: `2^t` outcomes, each of weight `1 / 2^t`, summing to one
(`IIDParticleSource.distribution`, `distribution_sum`). It is computed from the budget alone, so it
is the same at every form of the chain, the top form included (`complexSource`).

* `distribution_pos`: no outcome of an instance has weight zero.
* `distribution_zeroInvariant`: for every entropy function with the entropy theorem's properties
  (`EntropyFunction`), an outcome of weight zero appended to an instance's distribution leaves its
  entropy unchanged (`IsEntropyZeroInvariant`, the owner).

* `event_zero_iff_empty`: an event of an instance (a set of the budget's units) has weight zero
  exactly when it is the empty event.
* `betweenCutAndMirror`, `between_empty_iff_isZero`, `isZero_iff_probability_zero`: at the budget
  of `2^m` units, the units between an object's cut and its mirror are an event of the top form's
  instance; the cut is a zero (`EntropyComplex.IsZero`) exactly when that event is empty, exactly
  when it has probability zero.

* `halving_entropy`, `cut_entropy_max_iff`, `stationShare_entropy_iff`: the halving cut of an
  instance's budget carries exactly one fair flip; only the equal cut does (the equality case of
  the maximum at uniformity, Mathlib's `Real.binEntropy_eq_log_two` as the transport); and the
  station and shadow shares at a point carry one flip exactly when the real part is one half.

Nothing here is about the zeros of `riemannZeta`. Mathlib's nonnegative reals are used; statements
print `Classical.choice`. Not core.
-/

@[expose] public section

namespace InformationTheory
namespace IIDParticleSource

open Finset

/-- THE INSTANCE'S DISTRIBUTION: the budget's `2^t` units, each of weight `1 / 2^t` -/
@[nolint unusedArguments]
noncomputable def distribution (α : Type) (t : ℕ) [IIDParticleSource α t] : Fin (2 ^ t) → NNReal :=
  canonicalUniformDist (2 ^ t) (Nat.pow_pos (by decide))

/-- AN INSTANCE IS A DISTRIBUTION: its weights sum to one -/
theorem distribution_sum (α : Type) (t : ℕ) [IIDParticleSource α t] :
    ∑ i, distribution α t i = 1 :=
  sum_canonicalUniformDist (2 ^ t) (Nat.pow_pos (by decide))

/-- NO OUTCOME OF AN INSTANCE HAS WEIGHT ZERO -/
theorem distribution_pos (α : Type) (t : ℕ) [IIDParticleSource α t] (i : Fin (2 ^ t)) :
    0 < distribution α t i := by
  show 0 < ((Fintype.card (Fin (2 ^ t)) : NNReal))⁻¹
  rw [Fintype.card_fin]
  positivity

/-- AN OUTCOME OF WEIGHT ZERO CHANGES NOTHING: for every entropy function with the entropy
theorem's properties, appending an outcome of weight zero to an instance's distribution leaves its
entropy unchanged -/
theorem distribution_zeroInvariant (ef : EntropyFunction) (α : Type) (t : ℕ)
    [IIDParticleSource α t] :
    ef.H_func (fun i : Fin (2 ^ t + 1) =>
        if h : i.val < 2 ^ t then distribution α t (Fin.castLT i h) else 0)
      = ef.H_func (distribution α t) :=
  ef.props.zero_invariance (distribution α t) (distribution_sum α t)

/-- the top form's instance is a distribution with that property -/
theorem complex_zeroInvariant (ef : EntropyFunction) (t : ℕ) :
    ef.H_func (fun i : Fin (2 ^ t + 1) =>
        if h : i.val < 2 ^ t then distribution EntropyComplex t (Fin.castLT i h) else 0)
      = ef.H_func (distribution EntropyComplex t) :=
  distribution_zeroInvariant ef EntropyComplex t

/-- AN EVENT OF WEIGHT ZERO IS THE EMPTY EVENT: a set of the budget's units has weight zero exactly
when it holds no unit -/
theorem event_zero_iff_empty (α : Type) (t : ℕ) [IIDParticleSource α t]
    (S : Finset (Fin (2 ^ t))) : ∑ i ∈ S, distribution α t i = 0 ↔ S = ∅ := by
  constructor
  · intro h
    by_contra hne
    obtain ⟨i, hi⟩ := Finset.nonempty_iff_ne_empty.2 hne
    have h0 := (Finset.sum_eq_zero_iff.1 h) i hi
    exact (distribution_pos α t i).ne' h0
  · rintro rfl
    exact Finset.sum_empty

/-- **THE HALVING CUT CARRIES ONE FLIP**: on an instance, the budget of `2^(t+1)` units cut into
its two halves of `2^t` has the entropy of one fair flip, the maximum a two-part cut can carry -/
@[nolint unusedArguments]
theorem halving_entropy (α : Type) (t : ℕ) [IIDParticleSource α t] :
    Real.binEntropy (((2 ^ t : ℕ) : ℝ) / ((2 ^ (t + 1) : ℕ) : ℝ)) = Real.log 2 := by
  have h : ((2 ^ t : ℕ) : ℝ) / ((2 ^ (t + 1) : ℕ) : ℝ) = 2⁻¹ := by
    push_cast
    rw [pow_succ]
    field_simp
  rw [h, Real.binEntropy_two_inv]

/-- **ONLY THE EQUAL CUT CARRIES ONE FLIP** (the equality case of the maximum at uniformity): a
budget of `h + l` units cut into `h` held and `l` left has the entropy of one fair flip exactly
when the two parts are equal -/
theorem cut_entropy_max_iff (h l : ℕ) (hb : 0 < h + l) :
    Real.binEntropy ((h : ℝ) / ((h : ℝ) + l)) = Real.log 2 ↔ h = l := by
  have hb' : ((h : ℝ) + l) ≠ 0 := by exact_mod_cast hb.ne'
  rw [Real.binEntropy_eq_log_two, div_eq_iff hb']
  constructor
  · intro e
    have e' : (h : ℝ) = l := by linarith
    exact_mod_cast e'
  · rintro rfl
    ring

end IIDParticleSource

/-- **THE STATION'S SHARE CARRIES ONE FLIP EXACTLY AT ONE HALF**: the station and shadow cut of the
weight's information at `s` (shares `re s` and `1 − re s`, `Tie.stationShare_eq_re`) has the
entropy of one fair flip exactly when the real part is one half. Nothing here is about zeros -/
theorem stationShare_entropy_iff (s : ℂ) {u : ℝ} (hu : u ≠ 0) :
    Real.binEntropy (Traditional.Tie.stationShare s u) = Real.log 2 ↔ s.re = 1 / 2 := by
  rw [Traditional.Tie.stationShare_eq_re s hu, Real.binEntropy_eq_log_two]
  constructor <;> intro h <;> rw [h] <;> norm_num

namespace EntropyComplex

/-- THE UNITS BETWEEN THE CUT AND ITS MIRROR, at the budget of `2^m` units: an event of the
instance -/
def betweenCutAndMirror (z : EntropyComplex) (m : ℕ) : Finset (Fin (2 ^ m)) :=
  Finset.univ.filter fun i =>
    min (heldAt z m) (2 ^ m - heldAt z m) ≤ i.val ∧ i.val < max (heldAt z m) (2 ^ m - heldAt z m)

/-- THE ZERO IS THE EMPTY EVENT: the cut at the budget is a zero exactly when no unit lies between
the cut and its mirror -/
theorem between_empty_iff_isZero (z : EntropyComplex) (m : ℕ) :
    betweenCutAndMirror z m = ∅ ↔ (cutAt z m).IsZero := by
  have hlt := heldAt_lt z m
  have hmem := (complexSource m).zeroEvent (heldAt z m) (2 ^ m - heldAt z m) (cutAt_budget z m)
  rw [cutAt, isZero_ofParts, ← hmem]
  constructor
  · intro h i hi
    have hi2 := hi.2
    have hi' : (⟨i, by omega⟩ : Fin (2 ^ m)) ∈ betweenCutAndMirror z m := by
      simp only [betweenCutAndMirror, Finset.mem_filter, Finset.mem_univ, true_and]
      exact hi
    rw [h] at hi'
    exact absurd hi' (Finset.notMem_empty _)
  · intro h
    ext i
    simp only [betweenCutAndMirror, Finset.mem_filter, Finset.mem_univ, true_and,
      Finset.notMem_empty, iff_false]
    exact h i.val

/-- THE ZERO IS THE EVENT OF PROBABILITY ZERO: the cut at the budget of `2^m` units is a zero
exactly when the units between the cut and its mirror have probability zero on the top form's
instance -/
theorem isZero_iff_probability_zero (z : EntropyComplex) (m : ℕ) :
    (cutAt z m).IsZero ↔
      ∑ i ∈ betweenCutAndMirror z m, IIDParticleSource.distribution EntropyComplex m i = 0 := by
  rw [IIDParticleSource.event_zero_iff_empty, between_empty_iff_isZero]

end EntropyComplex
end InformationTheory
