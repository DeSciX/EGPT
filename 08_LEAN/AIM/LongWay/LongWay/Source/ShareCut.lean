-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Source.ComplexCut
public import LongWay.Source.Order

/-!
# The share read at every budget: the cut of a top-form object, level by level

The real part of an `EntropyComplex` is the share of the budget's information (`EntropyShare`). It
is one level-one object, and as a stream (`EntropyShare.stream`) its fractional digits are the
carries of the halving: the budget of
`2^(m+1)` units is two budgets of `2^m`, and what the station holds of it is twice what it holds
of `2^m`, plus one whole unit when the digit is set. That reading is the abstract source's
(`IIDParticleSource.ownShare`, and the member `shareHalving`). Each part of a top-form object is
a level-one stream, the whole of the level below given one fair choice each, and so is its own
source (`EntropyReal.source`): the object's parts consume the class's members on their own streams
(`heldAt`, `heldAt_succ`, `heldAt_lt`).

So the one object gives a cut at every budget (`cutAt`): of the `2^m` units, `heldAt z m` are held
and the rest are left, and the two parts hold the budget (`cutAt_budget`). Each such cut is an
`EntropyComplex.ofParts`, so the zero, the offset and the mirror of `ComplexCut` apply to it.

The cut is at the centre at every budget (a zero at every level) exactly when the share's carries
are one whole unit at the first halving and none after (`centred_iff_record`).

## Main statements
* `EntropyComplex.heldAt`, `heldAt_zero`, `heldAt_succ`, `heldAt_lt` (from the instance's member).
* `EntropyComplex.cutAt`, `cutAt_budget`, `isZero_cutAt`.
* `EntropyComplex.heldAt_of_centred`, `centred_iff_record`.
* `EntropyComplex.re_eq_half_of_centred`, `half_centred`, `ZeroLine`, `zeroLineEquiv`: the line is
  the half share with any imaginary part.
* `EntropyComplex.instancesAt`, `classAt`, `instancesAt_succ`, `classAt_succ`: the imaginary
  part's two parts at every budget, from the instance's members.

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace EntropyComplex

open EntropyOrder Cut

/-- WHAT THE STATION HOLDS OF THE BUDGET OF `2^m` UNITS: the share's first `m` fractional digits,
spelled as a whole number -/
def heldAt (z : EntropyComplex) (m : ℕ) : ℕ := @IIDParticleSource.ownShare m (z.re.stream.source m)

/-- of the budget of one unit nothing is held: the unit is the carry -/
theorem heldAt_zero (z : EntropyComplex) : heldAt z 0 = 0 := rfl

/-- THE HALVING WITH ITS CARRY: of the budget of `2^(m+1)` units the station holds twice what it
holds of `2^m`, plus one whole unit when the digit is set -/
theorem heldAt_succ (z : EntropyComplex) (m : ℕ) :
    heldAt z (m + 1) = 2 * heldAt z m + (bits z.re.stream (2 * m + 1)).toNat :=
  (@IIDParticleSource.shareHalving Bool m (z.re.stream.source m) z.re.stream).2

/-- what is held is within the budget (the instance's member) -/
theorem heldAt_lt (z : EntropyComplex) (m : ℕ) : heldAt z m < 2 ^ m :=
  (@IIDParticleSource.shareHalving Bool m (z.re.stream.source m) z.re.stream).1

/-- THE CUT AT THE BUDGET OF `2^m` UNITS: what the station holds, and the rest left -/
def cutAt (z : EntropyComplex) (m : ℕ) : Cut :=
  ofParts (heldAt z m) (2 ^ m - heldAt z m)

/-- THE PARTS HOLD THE BUDGET: held and left are the `2^m` units -/
theorem cutAt_budget (z : EntropyComplex) (m : ℕ) : heldAt z m + (2 ^ m - heldAt z m) = 2 ^ m :=
  Nat.add_sub_of_le (Nat.le_of_lt (heldAt_lt z m))

/-- THE ZERO AT ONE BUDGET: the cut of `2^(m+1)` units is a zero exactly when the station holds
`2^m` of them -/
theorem isZero_cutAt (z : EntropyComplex) (m : ℕ) :
    (cutAt z (m + 1)).IsZero ↔ heldAt z (m + 1) = 2 ^ m := by
  have hlt := heldAt_lt z (m + 1)
  have hp : 2 ^ (m + 1) = 2 ^ m * 2 := Nat.pow_succ 2 m
  constructor
  · intro hz
    have e : heldAt z (m + 1) = 2 ^ (m + 1) - heldAt z (m + 1) := (isZero_ofParts _ _).1 hz
    omega
  · intro e
    refine (isZero_ofParts _ _).2 ?_
    omega

/-- a set digit is one whole unit -/
theorem eq_true_of_toNat {b : Bool} (h : b.toNat = 1) : b = true := by
  cases b
  · exact absurd h (by decide)
  · rfl

/-- an unset digit carries nothing -/
theorem eq_false_of_toNat {b : Bool} (h : b.toNat = 0) : b = false := by
  cases b
  · rfl
  · exact absurd h (by decide)

/-- with one whole unit at the first halving and none after, the station holds `2^m` of the
budget of `2^(m+1)` units, at every budget -/
theorem heldAt_of_centred (z : EntropyComplex) (h1 : bits z.re.stream 1 = true)
    (h0 : ∀ m, bits z.re.stream (2 * (m + 1) + 1) = false) : ∀ m, heldAt z (m + 1) = 2 ^ m
  | 0 => by
    have e : heldAt z 1 = 2 * 0 + (bits z.re.stream 1).toNat := heldAt_succ z 0
    rw [e, h1]
    rfl
  | m + 1 => by
    rw [heldAt_succ, heldAt_of_centred z h1 h0 m, h0 m, Nat.pow_succ]
    show 2 * 2 ^ m + 0 = 2 ^ m * 2
    omega

/-- THE CENTRE AT EVERY BUDGET IS ONE RECORD OF CARRIES: the cut is a zero at every budget exactly
when the share's carries are one whole unit at the first halving and none after -/
theorem centred_iff_record (z : EntropyComplex) :
    (∀ m, (cutAt z (m + 1)).IsZero) ↔
      (bits z.re.stream 1 = true ∧ ∀ m, bits z.re.stream (2 * (m + 1) + 1) = false) := by
  constructor
  · intro hc
    have hh : ∀ m, heldAt z (m + 1) = 2 ^ m := fun m => (isZero_cutAt z m).1 (hc m)
    refine ⟨?_, fun m => ?_⟩
    · have e : heldAt z 1 = 2 * 0 + (bits z.re.stream 1).toNat := heldAt_succ z 0
      have e1 : heldAt z 1 = 1 := hh 0
      exact eq_true_of_toNat (by omega)
    · have e := heldAt_succ z (m + 1)
      have e1 := hh (m + 1)
      have e2 := hh m
      have hp : 2 ^ (m + 1) = 2 ^ m * 2 := Nat.pow_succ 2 m
      exact eq_false_of_toNat (by omega)
  · intro hr m
    exact (isZero_cutAt z m).2 (heldAt_of_centred z hr.1 hr.2 m)

/-! ## The imaginary part's two parts, at every budget

The imaginary part of the top form is one stream, and a stream holds two parts at every budget:
the whole count its whole digits spell, and the fraction its fractional digits spell. Read on the
imaginary part these are THE INSTANCES (whole counts) and THE CLASS (the fraction within one unit),
both from the instance's members. -/

/-- THE INSTANCES AT THE BUDGET of `2^m` units: the whole count the imaginary part's whole digits
spell -/
def instancesAt (z : EntropyComplex) (m : ℕ) : ℕ := @IIDParticleSource.ownWhole m (z.im.source m)

/-- THE CLASS AT THE BUDGET of `2^m` units: the fraction the imaginary part's fractional digits
spell, as a whole number of `2^m`-ths -/
def classAt (z : EntropyComplex) (m : ℕ) : ℕ := @IIDParticleSource.ownShare m (z.im.source m)

/-- the instances are within the budget, and one level on they are the same plus `2^m` when the
next whole digit is set (the instance's member) -/
theorem instancesAt_succ (z : EntropyComplex) (m : ℕ) :
    instancesAt z m < 2 ^ m ∧
    instancesAt z (m + 1) = instancesAt z m + 2 ^ m * (bits z.im (2 * (m + 1))).toNat :=
  @IIDParticleSource.wholeDoubling Bool m (z.im.source m) z.im

/-- the class is within the budget, and one level on it is twice itself plus the carry (the
instance's member) -/
theorem classAt_succ (z : EntropyComplex) (m : ℕ) :
    classAt z m < 2 ^ m ∧
    classAt z (m + 1) = 2 * classAt z m + (bits z.im (2 * m + 1)).toNat :=
  @IIDParticleSource.shareHalving Bool m (z.im.source m) z.im

/-! ## The line

The objects whose cut is a zero at every budget. Their real part is one share, the half; their
imaginary part is any stream. -/

/-- the centre at every budget is the half share -/
theorem re_eq_half_of_centred (z : EntropyComplex) (hc : ∀ m, (cutAt z (m + 1)).IsZero) :
    z.re = EntropyShare.half := by
  obtain ⟨h1, h0⟩ := (centred_iff_record z).1 hc
  have key : ∀ e : EntropyNat, z.re.carry e = decide (EntropyNat.toNat e = 0) := by
    intro e
    have hb := EntropyShare.bits_stream_frac z.re (EntropyNat.toNat e)
    rw [EntropyNat.toNat_ofNat] at hb
    rw [← hb]
    generalize EntropyNat.toNat e = n
    cases n with
    | zero => exact h1
    | succ k => exact h0 k
  calc z.re = ⟨z.re.carry⟩ := rfl
    _ = EntropyShare.half := congrArg EntropyShare.mk (funext key)

/-- the half share with any imaginary part is at the centre at every budget -/
theorem half_centred (i : EntropyReal) (m : ℕ) :
    (cutAt ⟨EntropyShare.half, i⟩ (m + 1)).IsZero := by
  refine (centred_iff_record _).2 ⟨?_, fun k => ?_⟩ m
  · exact (EntropyShare.bits_stream_frac EntropyShare.half 0).trans rfl
  · refine (EntropyShare.bits_stream_frac EntropyShare.half (k + 1)).trans ?_
    show decide (EntropyNat.toNat (EntropyNat.ofNat (k + 1)) = 0) = false
    rw [EntropyNat.ofNat_toNat]
    rfl

/-- THE LINE: the objects whose cut is a zero at every budget -/
def ZeroLine : Type := {z : EntropyComplex // ∀ m, (cutAt z (m + 1)).IsZero}

/-- **THE LINE IS ONE REAL PART AND ANY IMAGINARY PART**: an object on the line is its imaginary
part, the real part being the half share -/
def zeroLineEquiv : ZeroLine ≃ EntropyReal where
  toFun z := z.1.im
  invFun i := ⟨⟨EntropyShare.half, i⟩, half_centred i⟩
  left_inv z := by
    obtain ⟨⟨r, i⟩, h⟩ := z
    have e : r = EntropyShare.half := re_eq_half_of_centred ⟨r, i⟩ h
    subst e
    rfl
  right_inv _ := rfl

/-- on the line the real part is the half share, read back by `rfl` -/
theorem zeroLineEquiv_symm_re (i : EntropyReal) : (zeroLineEquiv.symm i).1.re = EntropyShare.half :=
  rfl

/-- THE MIRROR KEEPS THE REAL PART'S SHARE at every budget -/
theorem heldAt_mirror (z : EntropyComplex) (m : ℕ) : heldAt z.mirror m = heldAt z m := rfl

end EntropyComplex
end InformationTheory
