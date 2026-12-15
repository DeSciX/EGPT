-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Source.Upcasts

/-!
# EntropyComplex: the top form of the chain, an instance of the abstract source

The top of the chain `EntropyNat → EntropyInt → EntropyRat → EntropyReal → EntropyComplex`. An
`EntropyComplex` is two level-one objects elaborated on one object:

* `re`, the real part: a SHARE of the budget's information (`EntropyShare`): the carries of the
  halving, one to a level, and nothing else. A share has no whole digits and no sign. It is a
  property of the whole encoding, of every prime family at once, and not the identifier of one of
  them;
* `im`, the imaginary part: the object's own primes read against the budget, the modes and their
  quanta (the atoms' prices are the frequencies, the height is the time).

`complexSource t` is the instance of the abstract source (`IIDParticleSource`) of budget `2^t` at
this form: the bit streams' source, upcast into the imaginary part. It supplies only its stream;
its own primes and its covariance are the source's, computed from the budget.

A CUT (`EntropyComplex.Cut`) is a budget's units with some of them marked. HELD and LEFT are the
units of the budget, cut by the mark: every unit is one or the other (`Cut.partsBudget`). The
mirror keeps the units and swaps the cut. The zero (`Cut.IsZero`) is held equal to left by an
Equiv: the two shares are one state, with no sum taken.

## Main statements
* `EntropyShare`, `EntropyShare.stream`, `ofStream`, `bits_stream_frac`, `bits_stream_whole`,
  `ofStream_stream`, `levelOne`, `half`, `empty`.
* `EntropyComplex`, `EntropyComplex.pairEquiv`, `EntropyReal.toComplexE`, `complexSource`,
  `EntropyComplex.mirror`, `mirror_re`, `mirror_mirror`.
* `EntropyComplex.Cut`, `Cut.held`, `Cut.left`, `Cut.partsBudget`, `Cut.mirror`, `mirror_units`,
  `mirror_mirror`, `mirror_held`, `mirror_left`, `Cut.IsZero`, `isZero_mirror`,
  `isZero_iff_mirror`.

No statement here uses `Classical.choice`; nothing is `noncomputable`.
-/

@[expose] public section

namespace InformationTheory

open EntropyOrder

/-- A SHARE of a budget's information: the carries of the halving, one to a level, and nothing
else (no whole digits, no sign). A level-one object -/
structure EntropyShare where
  /-- the carry at each level of the halving -/
  carry : EntropyNat → Bool

namespace EntropyShare

/-- a share is a level-one object -/
def levelOne : EntropyShare ≃ EntropyReal where
  toFun s := s.carry
  invFun c := ⟨c⟩
  left_inv _ := rfl
  right_inv _ := rfl

/-- THE SHARE AS A STREAM: its carries at the stream's fractional digits, every other digit unset -/
def stream (s : EntropyShare) : EntropyReal := fun e =>
  decide (EntropyNat.toNat e % 2 = 1) && s.carry (EntropyNat.ofNat (EntropyNat.toNat e / 2))

/-- THE SHARE OF A STREAM: its fractional digits -/
def ofStream (x : EntropyReal) : EntropyShare :=
  ⟨fun e => x (EntropyNat.ofNat (2 * EntropyNat.toNat e + 1))⟩

/-- the stream's fractional digits are the share's carries -/
theorem bits_stream_frac (s : EntropyShare) (i : ℕ) :
    bits s.stream (2 * i + 1) = s.carry (EntropyNat.ofNat i) := by
  show (decide (EntropyNat.toNat (EntropyNat.ofNat (2 * i + 1)) % 2 = 1) &&
    s.carry (EntropyNat.ofNat (EntropyNat.toNat (EntropyNat.ofNat (2 * i + 1)) / 2))) = _
  rw [EntropyNat.ofNat_toNat]
  have h1 : (2 * i + 1) % 2 = 1 := by omega
  have h2 : (2 * i + 1) / 2 = i := by omega
  rw [h1, h2]
  rfl

/-- the stream has no sign and no whole digit -/
theorem bits_stream_whole (s : EntropyShare) (i : ℕ) : bits s.stream (2 * i) = false := by
  show (decide (EntropyNat.toNat (EntropyNat.ofNat (2 * i)) % 2 = 1) &&
    s.carry (EntropyNat.ofNat (EntropyNat.toNat (EntropyNat.ofNat (2 * i)) / 2))) = false
  rw [EntropyNat.ofNat_toNat]
  have h1 : (2 * i) % 2 = 0 := by omega
  rw [h1]
  rfl

/-- the share of a share's stream is the share -/
theorem ofStream_stream (s : EntropyShare) : ofStream s.stream = s := by
  cases s with
  | mk c =>
    show EntropyShare.mk _ = EntropyShare.mk c
    congr 1
    funext e
    have h := bits_stream_frac ⟨c⟩ (EntropyNat.toNat e)
    rw [EntropyNat.toNat_ofNat] at h
    exact h

/-- THE HALF: one whole unit carried at the first halving and none after -/
def half : EntropyShare := ⟨fun e => decide (EntropyNat.toNat e = 0)⟩

/-- THE EMPTY SHARE: nothing carried -/
def empty : EntropyShare := ⟨fun _ => false⟩

end EntropyShare

/-- THE TOP FORM: a real part, the share, and an imaginary part, each a level-one object -/
structure EntropyComplex where
  /-- the real part: the share of the budget's information, a property of the whole encoding -/
  re : EntropyShare
  /-- the imaginary part: the object's own primes read against the budget (modes and quanta) -/
  im : EntropyReal

/-- THE UPCAST OF A BIT STREAM: the real part is the empty share; the stream is the imaginary part -/
def EntropyReal.toComplexE (x : EntropyReal) : EntropyComplex := ⟨EntropyShare.empty, x⟩

/-- the imaginary part of the upcast is the stream -/
theorem EntropyReal.toComplexE_im (x : EntropyReal) : (EntropyReal.toComplexE x).im = x := rfl

/-- THE SOURCE AT THE TOP FORM of budget `2^t`: the bit streams' source, upcast. Its own primes and
its covariance are the source's, computed from the budget -/
instance complexSource (t : ℕ) : IIDParticleSource EntropyComplex t where
  stream n := EntropyReal.toComplexE
    (EntropyRat.toRealE (EntropyInt.toRatE (EntropyInt.place n)))

namespace EntropyComplex

/-- THE PAIR FORM: the object is its two level-one parts -/
def pairEquiv : EntropyComplex ≃ EntropyShare × EntropyReal where
  toFun z := (z.re, z.im)
  invFun p := ⟨p.1, p.2⟩
  left_inv _ := rfl
  right_inv _ := rfl

/-- THE MIRROR: the same real part, the imaginary part's marks swapped -/
def mirror (z : EntropyComplex) : EntropyComplex := ⟨z.re, fun e => !z.im e⟩

/-- the mirror keeps the real part -/
theorem mirror_re (z : EntropyComplex) : z.mirror.re = z.re := rfl

/-- the mirror of the mirror is the object -/
theorem mirror_mirror (z : EntropyComplex) : z.mirror.mirror = z := by
  cases z with
  | mk r i =>
    show EntropyComplex.mk r (fun e => !!i e) = EntropyComplex.mk r i
    congr 1
    funext e
    exact Bool.not_not (i e)

/-- A CUT: a budget's units, and the ones of them that are marked -/
structure Cut where
  /-- the budget's units -/
  units : EntropyReal
  /-- the mark that cuts them -/
  mark : EntropyReal

namespace Cut

/-! ## Held and left -/

/-- the budget's units that are marked: what is HELD -/
def held (z : Cut) : Type := {e : EntropyNat // z.units e = true ∧ z.mark e = true}

/-- the budget's units that are not marked: what is LEFT -/
def left (z : Cut) : Type := {e : EntropyNat // z.units e = true ∧ z.mark e = false}

/-- THE PARTS HOLD THE BUDGET: every unit of the budget is held or left, and not both -/
def partsBudget (z : Cut) : {e : EntropyNat // z.units e = true} ≃ held z ⊕ left z where
  toFun u := if h : z.mark u.1 = true then Sum.inl ⟨u.1, u.2, h⟩
    else Sum.inr ⟨u.1, u.2, Bool.eq_false_iff.mpr h⟩
  invFun s := match s with
    | Sum.inl x => ⟨x.1, x.2.1⟩
    | Sum.inr x => ⟨x.1, x.2.1⟩
  left_inv u := by
    by_cases h : z.mark u.1 = true
    · simp only [dif_pos h]
    · simp only [dif_neg h]
  right_inv s := by
    match s with
    | Sum.inl ⟨e, hr, h⟩ => simp only [dif_pos h]
    | Sum.inr ⟨e, hr, h⟩ =>
        have h' : ¬ z.mark e = true := Bool.eq_false_iff.mp h
        simp only [dif_neg h']

/-! ## The mirror -/

/-- THE MIRROR: the same units, the cut swapped -/
def mirror (z : Cut) : Cut := ⟨z.units, fun e => !z.mark e⟩

/-- the mirror keeps the budget's units -/
theorem mirror_units (z : Cut) : z.mirror.units = z.units := rfl

/-- the mirror of the mirror is the cut -/
theorem mirror_mirror (z : Cut) : z.mirror.mirror = z := by
  cases z with
  | mk r i =>
    show Cut.mk r (fun e => !!i e) = Cut.mk r i
    congr 1
    funext e
    exact Bool.not_not (i e)

/-- what the mirror holds is what the cut leaves -/
def mirror_held (z : Cut) : held z.mirror ≃ left z :=
  Equiv.subtypeEquivRight (fun e =>
    show (z.units e = true ∧ (!z.mark e) = true) ↔ (z.units e = true ∧ z.mark e = false) from
      and_congr_right (fun _ => Iff.of_eq (Bool.not_eq_true' (z.mark e))))

/-- what the mirror leaves is what the cut holds -/
def mirror_left (z : Cut) : left z.mirror ≃ held z :=
  Equiv.subtypeEquivRight (fun e =>
    show (z.units e = true ∧ (!z.mark e) = false) ↔ (z.units e = true ∧ z.mark e = true) from
      and_congr_right (fun _ => Iff.of_eq (Bool.not_eq_false' (b := z.mark e))))

/-! ## The zero -/

/-- THE ZERO: a standing wave that cancels at its pairs; held equals left, by an Equiv: the two
shares are one state (no sum taken) -/
def IsZero (z : Cut) : Prop := Nonempty (held z ≃ left z)

/-- a zero's mirror is a zero -/
theorem isZero_mirror (z : Cut) (h : z.IsZero) : z.mirror.IsZero := by
  obtain ⟨f⟩ := h
  exact ⟨(mirror_held z).trans (f.symm.trans (mirror_left z).symm)⟩

/-- a zero is one whose held part and its mirror's held part are one state -/
theorem isZero_iff_mirror (z : Cut) : z.IsZero ↔ Nonempty (held z ≃ held z.mirror) := by
  constructor
  · intro h
    obtain ⟨f⟩ := h
    exact ⟨f.trans (mirror_held z).symm⟩
  · intro h
    obtain ⟨g⟩ := h
    exact ⟨g.trans (mirror_held z)⟩

end Cut
end EntropyComplex
end InformationTheory
