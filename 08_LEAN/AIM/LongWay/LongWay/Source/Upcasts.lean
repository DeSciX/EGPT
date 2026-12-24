-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.EntropyNumber.Polynomial
public import LongWay.Source.Order
public import LongWay.Common.TicketMirror
public import LongWay.Source.Source

/-!
# The upcasts along the chain: a count, a signed count, a ratio, a bit stream

The library's numbers form a chain of representations: a count (`EntropyNat`), a count with a
sign bit (`EntropyInt`), a signed ratio (`EntropyRat`), a bit stream (`EntropyReal`). This file
writes the three upcasts as named members, each with what it carries of the level below.

* (U1) `EntropyNat.toInt`: the count with side `false` (the library's convention: side `false`
  is the magnitude). The magnitude IS the count (`EntropyNat.toInt_magnitude`), so the count's own
  primes (`EntropyNat.givesItsOwnPrimes`, the owner) are the magnitude's. The reading across the
  library's `entropyIntEquivInt` is the owner's `TicketMirror.entropyIntEquivInt_false`.
* (U2) `EntropyInt.toRatE`: the ratio at denominator 1, through the library's `EntropyRat.mk`
  (side `true` is `−(magnitude + 1)`, as `TicketMirror.entropyIntEquivInt_true`). Its numerator,
  denominator and sign, for every signed count; the numerator of a count's ratio is the count.
* (U3) `EntropyRat.toRealE`: the bit stream in the layout of `logb_C_seq` (position 0 the sign,
  position `2(j+1)` bit `j` of the whole part, position `2i+1` bit `i` of the fraction), read by
  the library's `EntropyOrder.bits`. For a count's ratio the fraction is empty and the integer bits
  are the bits of the count.

* THE SOURCE AT EACH FORM: `intSource`, `ratSource`, `realSource` are instances of the abstract
  source (`IIDParticleSource`) of budget `2^t` at the signed counts, the ratios and the bit
  streams. The signed counts are placed each once (`EntropyInt.place`, both halves of the budget);
  each form above emits the form below, upcast. Each instance supplies only its stream: its own
  primes and its covariance are the source's, computed from the budget.

No statement here uses `Classical.choice`; nothing is `noncomputable`.
-/

@[expose] public section

namespace InformationTheory

open EntropyOrder

/-! ## (U1) A count to a signed count -/

/-- (U1) THE UPCAST OF A COUNT: the count on side `false` (the library's convention: side `false`
is the magnitude) -/
def EntropyNat.toInt (n : EntropyNat) : EntropyInt := (n, false)

/-- THE MAGNITUDE IS THE COUNT: so the count's own primes (`EntropyNat.givesItsOwnPrimes`) are the
magnitude's -/
theorem EntropyNat.toInt_magnitude (n : EntropyNat) : (EntropyNat.toInt n).1 = n := rfl

/-! ## (U2) A signed count to a ratio -/

/-- (U2) THE UPCAST OF A SIGNED COUNT: the ratio at denominator 1. Side `false` is the magnitude
`n`; side `true` is `−(n + 1)` (the library's convention) -/
def EntropyInt.toRatE (x : EntropyInt) : EntropyRat :=
  match x with
  | (n, false) => EntropyRat.mk true (EntropyNat.toNat n) 1
  | (n, true) => EntropyRat.mk false (EntropyNat.toNat n + 1) 1

/-! ## (U3) A ratio to a bit stream -/

/-- (U3) THE UPCAST OF A RATIO: the bit stream in the layout of `logb_C_seq`. Position 0 is the
sign; position `2j` (`j ≥ 1`) is bit `j − 1` of the whole part `num / den`; position `2i + 1` is
bit `i` of the fraction, `((num % den) * 2 ^ (i + 1) / den) % 2` -/
def EntropyRat.toRealE (r : EntropyRat) : EntropyReal := fun e =>
  if EntropyNat.toNat e = 0 then EntropyRat.sign r
  else if EntropyNat.toNat e % 2 = 0 then
    (EntropyRat.num r / EntropyRat.den r / 2 ^ (EntropyNat.toNat e / 2 - 1)) % 2 == 1
  else
    ((EntropyRat.num r % EntropyRat.den r) * 2 ^ (EntropyNat.toNat e / 2 + 1) / EntropyRat.den r)
      % 2 == 1

/-! ## The source at each form -/

/-- every signed count once: the place's low bit is the side, the rest the magnitude -/
def EntropyInt.place : ℕ ≃ EntropyInt :=
  Equiv.boolProdNatEquivNat.symm.trans
    ((Equiv.prodComm Bool ℕ).trans (Equiv.prodCongr entropyNatEquivNat.symm (Equiv.refl Bool)))

/-- THE SOURCE OF THE SIGNED COUNTS of budget `2^t`: every signed count once, both halves of the
budget. Its own primes and its covariance are the source's, computed from the budget -/
instance intSource (t : ℕ) : IIDParticleSource EntropyInt t where
  stream := EntropyInt.place

/-- THE SOURCE OF THE RATIOS of budget `2^t`: the signed counts' source, upcast -/
instance ratSource (t : ℕ) : IIDParticleSource EntropyRat t where
  stream n := EntropyInt.toRatE (EntropyInt.place n)

/-- THE SOURCE OF THE BIT STREAMS of budget `2^t`: the ratios' source, upcast -/
instance realSource (t : ℕ) : IIDParticleSource EntropyReal t where
  stream n := EntropyRat.toRealE (EntropyInt.toRatE (EntropyInt.place n))

end InformationTheory
