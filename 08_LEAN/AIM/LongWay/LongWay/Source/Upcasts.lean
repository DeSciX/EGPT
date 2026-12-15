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

/-- the upcast read across the library's `entropyIntEquivInt`: the owner's
`TicketMirror.entropyIntEquivInt_false` at the count -/
theorem EntropyNat.entropyIntEquivInt_toInt (n : EntropyNat) :
    entropyIntEquivInt (EntropyNat.toInt n) = (EntropyNat.toNat n : ℤ) :=
  TicketMirror.entropyIntEquivInt_false n

/-! ## (U2) A signed count to a ratio -/

/-- `EntropyRat.mk` at denominator 1: the list is the sign (forced `true` at zero), the numerator's
trues, one false (the gcd with 1 is 1) -/
theorem EntropyRat.mk_den_one_val (s : Bool) (m : ℕ) :
    (EntropyRat.mk s m 1).val =
      [if m = 0 then true else s] ++ List.replicate m true ++ List.replicate 1 false := by
  show [if (if Nat.gcd m 1 = 0 then 0 else m / Nat.gcd m 1) = 0 then true else s]
        ++ List.replicate (if Nat.gcd m 1 = 0 then 0 else m / Nat.gcd m 1) true
        ++ List.replicate (if (if Nat.gcd m 1 = 0 then 1 else 1 / Nat.gcd m 1) = 0 then 1
              else (if Nat.gcd m 1 = 0 then 1 else 1 / Nat.gcd m 1)) false = _
  have h10 : ¬ (1 : ℕ) = 0 := Nat.one_ne_zero
  rw [Nat.gcd_one_right, Nat.div_one, Nat.div_one, if_neg h10, if_neg h10, if_neg h10]

theorem EntropyRat.mk_den_one_num (s : Bool) (m : ℕ) : EntropyRat.num (EntropyRat.mk s m 1) = m := by
  unfold EntropyRat.num
  rw [EntropyRat.mk_den_one_val]
  show List.count true (List.replicate m true ++ List.replicate 1 false) = m
  rw [List.count_append, List.count_replicate_self, List.count_replicate]
  rfl

theorem EntropyRat.mk_den_one_den (s : Bool) (m : ℕ) : EntropyRat.den (EntropyRat.mk s m 1) = 1 := by
  unfold EntropyRat.den
  rw [EntropyRat.mk_den_one_val]
  show List.count false (List.replicate m true ++ List.replicate 1 false) = 1
  rw [List.count_append, List.count_replicate_self, List.count_replicate]
  rfl

theorem EntropyRat.mk_den_one_sign (s : Bool) (m : ℕ) :
    EntropyRat.sign (EntropyRat.mk s m 1) = if m = 0 then true else s := by
  unfold EntropyRat.sign
  simp only [EntropyRat.mk_den_one_val]
  rfl

/-- (U2) THE UPCAST OF A SIGNED COUNT: the ratio at denominator 1. Side `false` is the magnitude
`n`; side `true` is `−(n + 1)` (the library's convention) -/
def EntropyInt.toRatE (x : EntropyInt) : EntropyRat :=
  match x with
  | (n, false) => EntropyRat.mk true (EntropyNat.toNat n) 1
  | (n, true) => EntropyRat.mk false (EntropyNat.toNat n + 1) 1

/-- the numerator of a signed count's ratio: the magnitude on side `false`, the magnitude plus
one on side `true` -/
theorem EntropyInt.toRatE_num (n : EntropyNat) (b : Bool) :
    EntropyRat.num (EntropyInt.toRatE (n, b)) =
      if b then EntropyNat.toNat n + 1 else EntropyNat.toNat n := by
  cases b
  · exact EntropyRat.mk_den_one_num true (EntropyNat.toNat n)
  · exact EntropyRat.mk_den_one_num false (EntropyNat.toNat n + 1)

/-- the denominator of every signed count's ratio is 1 -/
theorem EntropyInt.toRatE_den (n : EntropyNat) (b : Bool) :
    EntropyRat.den (EntropyInt.toRatE (n, b)) = 1 := by
  cases b
  · exact EntropyRat.mk_den_one_den true (EntropyNat.toNat n)
  · exact EntropyRat.mk_den_one_den false (EntropyNat.toNat n + 1)

/-- the sign of a signed count's ratio is the negation of its side -/
theorem EntropyInt.toRatE_sign (n : EntropyNat) (b : Bool) :
    EntropyRat.sign (EntropyInt.toRatE (n, b)) = !b := by
  cases b
  · show EntropyRat.sign (EntropyRat.mk true (EntropyNat.toNat n) 1) = true
    rw [EntropyRat.mk_den_one_sign]
    split <;> rfl
  · show EntropyRat.sign (EntropyRat.mk false (EntropyNat.toNat n + 1) 1) = false
    rw [EntropyRat.mk_den_one_sign, if_neg (Nat.succ_ne_zero _)]

/-- THE NUMERATOR OF A COUNT'S RATIO IS THE COUNT -/
theorem EntropyNat.toRatE_toInt_num (n : EntropyNat) :
    EntropyRat.num (EntropyInt.toRatE (EntropyNat.toInt n)) = EntropyNat.toNat n :=
  EntropyInt.toRatE_num n false

/-- the denominator of a count's ratio is 1 -/
theorem EntropyNat.toRatE_toInt_den (n : EntropyNat) :
    EntropyRat.den (EntropyInt.toRatE (EntropyNat.toInt n)) = 1 :=
  EntropyInt.toRatE_den n false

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

/-- the sign bit of a ratio's stream -/
theorem EntropyRat.toRealE_sign (r : EntropyRat) : bits (EntropyRat.toRealE r) 0 = EntropyRat.sign r := by
  unfold bits EntropyRat.toRealE
  rw [EntropyNat.ofNat_toNat, if_pos rfl]

/-- the integer bits of a ratio's stream: position `2(j+1)` is bit `j` of `num / den` -/
theorem EntropyRat.toRealE_int (r : EntropyRat) (j : ℕ) :
    bits (EntropyRat.toRealE r) (2 * (j + 1)) =
      ((EntropyRat.num r / EntropyRat.den r / 2 ^ j) % 2 == 1) := by
  unfold bits EntropyRat.toRealE
  rw [EntropyNat.ofNat_toNat]
  have h0 : ¬ 2 * (j + 1) = 0 := by omega
  have h1 : 2 * (j + 1) % 2 = 0 := by omega
  have h2 : 2 * (j + 1) / 2 - 1 = j := by omega
  rw [if_neg h0, if_pos h1, h2]

/-- the fractional bits of a ratio's stream: position `2i+1` is bit `i` of the fraction -/
theorem EntropyRat.toRealE_frac (r : EntropyRat) (i : ℕ) :
    bits (EntropyRat.toRealE r) (2 * i + 1) =
      (((EntropyRat.num r % EntropyRat.den r) * 2 ^ (i + 1) / EntropyRat.den r) % 2 == 1) := by
  unfold bits EntropyRat.toRealE
  rw [EntropyNat.ofNat_toNat]
  have h0 : ¬ 2 * i + 1 = 0 := by omega
  have h1 : ¬ (2 * i + 1) % 2 = 0 := by omega
  have h2 : (2 * i + 1) / 2 = i := by omega
  rw [if_neg h0, if_neg h1, h2]

/-- FOR A COUNT'S RATIO THE FRACTION IS EMPTY: every odd bit is `false` -/
theorem EntropyNat.toRealE_count_frac (n : EntropyNat) (i : ℕ) :
    bits (EntropyRat.toRealE (EntropyInt.toRatE (EntropyNat.toInt n))) (2 * i + 1) = false := by
  rw [EntropyRat.toRealE_frac, EntropyNat.toRatE_toInt_den, Nat.mod_one, Nat.zero_mul,
    Nat.zero_div]
  rfl

/-- for a count's ratio the integer bits are the bits of the count -/
theorem EntropyNat.toRealE_count_int (n : EntropyNat) (j : ℕ) :
    bits (EntropyRat.toRealE (EntropyInt.toRatE (EntropyNat.toInt n))) (2 * (j + 1)) =
      ((EntropyNat.toNat n / 2 ^ j) % 2 == 1) := by
  rw [EntropyRat.toRealE_int, EntropyNat.toRatE_toInt_den, EntropyNat.toRatE_toInt_num,
    Nat.div_one]

/-- the sign bit of a count's stream is `true` -/
theorem EntropyNat.toRealE_count_sign (n : EntropyNat) :
    bits (EntropyRat.toRealE (EntropyInt.toRatE (EntropyNat.toInt n))) 0 = true := by
  rw [EntropyRat.toRealE_sign]
  exact EntropyInt.toRatE_sign n false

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
