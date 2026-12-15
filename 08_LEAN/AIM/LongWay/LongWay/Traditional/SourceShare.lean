-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Traditional.ZeroObject
public import LongWay.Source.RateStream

/-!
# Traditional: the real part of the top-form zero, inherited from the source's covariance

The abstract source carries the covariance on its budget's board, and from it the equal spreads
(`IIDParticleSource.equalSpreads`, the class's member): the modes' spread equals the quanta's.

This file consumes that member on an instance, with the count's cost in Mathlib's reals:
* `spreadQ`, `spreadM`: the two spreads on the instance's board, computed from the board;
* `spreads_equal`: they are equal, by the instance's member;
* `share`: the quanta's share of the two spreads, computed as their ratio (it is not typed in);
* `share_eq_half`: the share is one half whenever the board has spread, by the member;
* `EntropyComplex.zeroPoint`: the point of the plane a top-form object gives when its real part is
  the share its own real part, a level-one stream and so its own source, inherits from the class,
  and its imaginary part is the object's own;
  `zeroPoint_re`: that point has real part one half;
* `ownRate`, `ownRate_eq_half_iff`: a source's rate read on its own stream at its budget (the
  stream is the board), and that it is one half exactly for the unbiased source;
* `EntropyReal.rateStream_rate`, `share_is_rate_with_leftover`: the share a stream's digits read
  is the ratio of its rate stream to the budget, exactly at every budget, with the digits beyond
  the budget as the leftover; `fair_rate`, `fair_max`: the fair stream has rate one half and
  carries the most its budget allows;
* `EntropyRat.fair_is_unit`: among the ratios, the form of every biased source, the only one with
  equal parts is one to one;
* `EntropyComplex.zeroPoint_eq_plane_iff`: the plane is read with any rate; the zeros are the
  points whose rate is the inherited share.

Nothing here is a statement about the zeros of `riemannZeta`, and nothing here states or proves
`RiemannHypothesis`. Statements print `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace IIDParticleSource

open Traditional

/-- the quanta's spread on the instance's board, at the count's cost -/
noncomputable def spreadQ (α : Type) (t : ℕ) [IIDParticleSource α t] : ℝ :=
  Conservation.units (Conservation.board Reflection.realCost t)
      * Conservation.quantaSq (Conservation.board Reflection.realCost t)
    - Conservation.quanta (Conservation.board Reflection.realCost t)
      * Conservation.quanta (Conservation.board Reflection.realCost t)

/-- the modes' spread on the instance's board, at the count's cost -/
noncomputable def spreadM (α : Type) (t : ℕ) [IIDParticleSource α t] : ℝ :=
  Conservation.units (Conservation.board Reflection.realCost t)
      * Conservation.modesSq
          (LogRatio.read Reflection.realCost (LogRatio.budget (LogRatio.boardUnits t)))
          (Conservation.board Reflection.realCost t)
    - Conservation.modes
          (LogRatio.read Reflection.realCost (LogRatio.budget (LogRatio.boardUnits t)))
          (Conservation.board Reflection.realCost t)
      * Conservation.modes
          (LogRatio.read Reflection.realCost (LogRatio.budget (LogRatio.boardUnits t)))
          (Conservation.board Reflection.realCost t)

/-- **THE TWO SPREADS ARE EQUAL**, by the instance's member -/
theorem spreads_equal (α : Type) (t : ℕ) [inst : IIDParticleSource α t] :
    spreadM α t = spreadQ α t :=
  @IIDParticleSource.equalSpreads α t inst ℝ _ Reflection.realCost Reflection.realCost_adds

/-- THE SHARE: the quanta's share of the two spreads, computed from the instance's board -/
noncomputable def share (α : Type) (t : ℕ) [IIDParticleSource α t] : ℝ :=
  spreadQ α t / (spreadQ α t + spreadM α t)

/-- **THE INHERITED SHARE IS ONE HALF**, whenever the board has spread, by the instance's member -/
theorem share_eq_half (α : Type) (t : ℕ) [IIDParticleSource α t] (h : spreadQ α t ≠ 0) :
    share α t = 1 / 2 := by
  unfold share
  rw [spreads_equal α t, ← two_mul, div_eq_iff (mul_ne_zero two_ne_zero h)]
  ring

open Physics.TickBudget in
/-- THE RATE OF A SOURCE AT ITS BUDGET, read on its own stream: what its own record holds, over the
budget -/
noncomputable def ownRate (t : ℕ) [IIDParticleSource Bool t] : ℝ :=
  (forward (record t) : ℝ) / 2 ^ t

open Physics.TickBudget in
/-- **THE RATE IS ONE HALF EXACTLY FOR THE UNBIASED SOURCE**: at its budget a source's rate, read on
its own stream, is one half exactly when its record's drift is zero -/
theorem ownRate_eq_half_iff (t : ℕ) [IIDParticleSource Bool t] :
    ownRate t = 1 / 2 ↔ drift (record t) = 0 := by
  have hc := own_conservation t
  have h2 : (0 : ℝ) < 2 ^ t := by positivity
  unfold ownRate drift
  rw [div_eq_iff h2.ne']
  have hc' : (forward (record t) : ℝ) + (back (record t) : ℝ) = 2 ^ t := by
    have := congrArg (fun z : ℤ => (z : ℝ)) hc
    push_cast at this
    exact this
  constructor
  · intro e
    have : (forward (record t) : ℝ) = (back (record t) : ℝ) := by linarith
    have h' : forward (record t) = back (record t) := by exact_mod_cast this
    omega
  · intro e
    have h' : (forward (record t) : ℝ) = (back (record t) : ℝ) := by
      have : forward (record t) = back (record t) := by omega
      exact_mod_cast this
    linarith

open Physics.TickBudget in
/-- **MAXIMUM AT UNIFORMITY GIVES THE RATE ONE HALF**: a source whose own record carries the most
its budget allows (four times its held-and-left pairs is the budget squared) has rate one half.
From the class's statements on the stream as the board; nothing is supplied -/
theorem max_gives_half (t : ℕ) [IIDParticleSource Bool t]
    (h : 4 * pairs (record t) = ((2 ^ t : ℕ) : ℤ) * ((2 ^ t : ℕ) : ℤ)) : ownRate t = 1 / 2 :=
  (ownRate_eq_half_iff t).2 ((unbiased_iff_pairs_max t).2 h)

open Physics.TickBudget in
/-- and conversely: a source of rate one half carries the most its budget allows -/
theorem half_gives_max (t : ℕ) [IIDParticleSource Bool t] (h : ownRate t = 1 / 2) :
    4 * pairs (record t) = ((2 ^ t : ℕ) : ℤ) * ((2 ^ t : ℕ) : ℤ) :=
  (unbiased_iff_pairs_max t).1 ((ownRate_eq_half_iff t).1 h)

end IIDParticleSource

open Physics.TickBudget EntropyOrder in
/-- **THE RATIO OF THE RATE STREAM TO THE BUDGET**, at every budget: the rate stream's rate, read
on its own choices, is the count the share's digits spell over the budget -/
theorem EntropyReal.rateStream_rate (x : EntropyReal) (t : ℕ) :
    @IIDParticleSource.ownRate t (x.rateStream.source t)
      = (fracSpell (bits x) t : ℝ) / 2 ^ t := by
  unfold IIDParticleSource.ownRate
  rw [EntropyReal.rate_record_holds, EntropyReal.source_ownShare]
  push_cast
  rfl

open Physics.TickBudget EntropyOrder in
/-- **THE SHARE, EXACTLY, AT EVERY BUDGET, WITH ITS LEFTOVER**: the share a stream's digits read,
times the budget, is what the rate stream's own board holds, plus what the digits beyond the
budget read. No limit is taken -/
theorem EntropyReal.share_is_rate_with_leftover (x : EntropyReal) (t : ℕ) :
    fracRead (bits x) * 2 ^ t
      = (forward (@IIDParticleSource.record t (x.rateStream.source t)) : ℝ)
        + fracRead (digitsFrom (bits x) t) := by
  rw [fracRead_budget, EntropyReal.rate_record_holds, EntropyReal.source_ownShare]
  push_cast
  rfl

/-- THE FAIR STREAM HAS RATE ONE HALF at every budget of at least two units -/
theorem fair_rate (t : ℕ) :
    @IIDParticleSource.ownRate (t + 1) (fairStream.source (t + 1)) = 1 / 2 :=
  (@IIDParticleSource.ownRate_eq_half_iff (t + 1) (fairStream.source (t + 1))).2 (fair_unbiased t)

open Physics.TickBudget in
/-- THE FAIR STREAM CARRIES THE MOST ITS BUDGET ALLOWS, at every budget of at least two units -/
theorem fair_max (t : ℕ) :
    4 * pairs (@IIDParticleSource.record (t + 1) (fairStream.source (t + 1)))
      = ((2 ^ (t + 1) : ℕ) : ℤ) * ((2 ^ (t + 1) : ℕ) : ℤ) :=
  (@IIDParticleSource.unbiased_iff_pairs_max (t + 1) (fairStream.source (t + 1))).1 (fair_unbiased t)

/-- **A RATIO WITH EQUAL PARTS IS THE UNIT RATIO**: an `EntropyRat` is a budget of `p` held and `q`
left in lowest terms, the form of every biased source; the only one with equal parts is one to
one. So among the ratios the fair budget is the unit alone, and every other ratio is biased -/
theorem EntropyRat.fair_is_unit (r : EntropyRat) (h : r.num = r.den) : r.num = 1 ∧ r.den = 1 := by
  rcases r.property with ⟨sgn, p, q, h_struct, hq, hcop, _⟩
  have hnum : r.num = p := by
    dsimp [EntropyRat.num]
    simp [h_struct, List.singleton_append, List.cons_append, List.tail_cons, List.count_append,
      List.count_replicate]
  have hden : r.den = q := by
    dsimp [EntropyRat.den]
    simp [h_struct, List.singleton_append, List.cons_append, List.tail_cons, List.count_append,
      List.count_replicate]
  rw [hnum, hden] at h ⊢
  subst h
  have h1 : p = 1 := (Nat.coprime_self p).1 hcop
  exact ⟨h1, h1⟩

/-- THE POINT OF THE TOP-FORM ZERO: its real part is the share its own real part, as a source of
the budget `2^t`, inherits from the class; its imaginary part is the object's own, read -/
noncomputable def EntropyComplex.zeroPoint (t : ℕ) (z : EntropyComplex) : ℂ :=
  ⟨@IIDParticleSource.share Bool t (z.re.stream.source t), z.plane.im⟩

/-- the top-form zero's point has real part one half, inherited by its own source from the class -/
theorem EntropyComplex.zeroPoint_re (t : ℕ) (z : EntropyComplex)
    (h : @IIDParticleSource.spreadQ Bool t (z.re.stream.source t) ≠ 0) :
    (EntropyComplex.zeroPoint t z).re = 1 / 2 :=
  @IIDParticleSource.share_eq_half Bool t (z.re.stream.source t) h

/-- the top-form zero's point keeps the object's own imaginary part -/
theorem EntropyComplex.zeroPoint_im (t : ℕ) (z : EntropyComplex) :
    (EntropyComplex.zeroPoint t z).im = z.plane.im := rfl

/-- **THE ZEROS ARE THE POINTS OF THE PLANE AT THE FAIR SOURCE'S RATE**: an object's point of the
plane is its top-form zero's point exactly when its rate, the real part read, is the share its own
source inherits -/
theorem EntropyComplex.zeroPoint_eq_plane_iff (t : ℕ) (z : EntropyComplex) :
    EntropyComplex.zeroPoint t z = z.plane
      ↔ z.plane.re = @IIDParticleSource.share Bool t (z.re.stream.source t) := by
  rw [Complex.ext_iff]
  constructor
  · rintro ⟨h, _⟩
    exact h.symm
  · intro h
    exact ⟨h.symm, rfl⟩

end InformationTheory
