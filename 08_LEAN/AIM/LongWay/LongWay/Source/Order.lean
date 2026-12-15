-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.RH.UniquenessWhole
public import Mathlib.Order.Basic
public import Mathlib.Algebra.Order.Monoid.Defs

/-!
# The order on the logarithms and on `EntropyReal`, and the logarithm as a cost

The logarithms `ConstructibleLog` carry the order of `ℕ+` across `logEquivPNat`, and `log_add`
with whole-number scaling makes them an ordered cancellative additive commutative monoid. The
logarithm itself is then a cost that adds on products and is monotone, and at it the trapping's
cost side IS its count side. On all bit streams an order by scales compares the whole numbers
their first `m` digits spell, from some scale on; on logarithms it is the order above. A
fractional bit of `logb_C n` is the parity of the trapping's whole number at a dyadic scale.
No statement here uses `Classical.choice`.

## Main statements
* `EntropyOrder.logLinearOrder`, `EntropyOrder.logAddCancelCommMonoid`,
  `EntropyOrder.logIsOrderedCancelAddMonoid` — the order and the instances on `ConstructibleLog`.
* `RotaWhole.log_trapping`, `RotaWhole.cost_side_is_count_side` — the trapping at the logarithm,
  and its cost side and count side as one statement (`Iff.rfl`).
* `EntropyOrder.ScaleLE`, `EntropyOrder.scaleLE_refl`, `EntropyOrder.scaleLE_trans`,
  `EntropyOrder.log_le_iff_scaleLE` — the order by scales on `EntropyReal`, agreeing on logarithms.
* `RotaWhole.frac_bit_is_scale` — a fractional bit is a parity at a dyadic scale.
-/

@[expose] public section

namespace InformationTheory.EntropyOrder
open InformationTheory

/-! ## A. The order on the logarithms, transported across `logEquivPNat` -/

/-- two logarithms with the same source are the same logarithm -/
theorem log_ext {a b : ConstructibleLog} (h : a.src = b.src) : a = b := by
  cases a with
  | mk va sa pa =>
    cases b with
    | mk vb sb pb =>
      change sa = sb at h
      subst h; subst pa; subst pb; rfl

theorem log_src_injective : Function.Injective (fun a : ConstructibleLog => a.src) :=
  fun _ _ h => log_ext h

/-- **The order on `ConstructibleLog`**: `a ≤ b ↔ a.src ≤ b.src`, a decidable linear order,
the order of `ℕ+` transported across `logEquivPNat`. -/
instance logLinearOrder : LinearOrder ConstructibleLog :=
  LinearOrder.lift' (fun a : ConstructibleLog => a.src) log_src_injective

theorem log_le_iff (a b : ConstructibleLog) : a ≤ b ↔ a.src ≤ b.src := Iff.rfl
theorem log_lt_iff (a b : ConstructibleLog) : a < b ↔ a.src < b.src := Iff.rfl

/-- the logarithm of 1, the zero of `log_add` -/
def logOne : ConstructibleLog := logEquivPNat.symm 1

/-- whole-number scaling: `k • a` is the logarithm of `a.src ^ k` -/
def logNsmul (k : ℕ) (a : ConstructibleLog) : ConstructibleLog := logEquivPNat.symm (a.src ^ k)

theorem log_add_src (a b : ConstructibleLog) : (log_add a b).src = a.src * b.src := rfl
theorem logNsmul_src (k : ℕ) (a : ConstructibleLog) : (logNsmul k a).src = a.src ^ k := rfl

theorem log_add_comm (a b : ConstructibleLog) : log_add a b = log_add b a :=
  log_ext (mul_comm a.src b.src)

theorem log_add_assoc (a b c : ConstructibleLog) :
    log_add (log_add a b) c = log_add a (log_add b c) :=
  log_ext (mul_assoc a.src b.src c.src)

theorem log_zero_add (a : ConstructibleLog) : log_add logOne a = a :=
  log_ext (one_mul a.src)

theorem log_add_zero (a : ConstructibleLog) : log_add a logOne = a :=
  log_ext (mul_one a.src)

theorem log_add_left_cancel {a b c : ConstructibleLog} (h : log_add a b = log_add a c) : b = c := by
  have h1 : a.src * b.src = a.src * c.src := congrArg ConstructibleLog.src h
  have h2 : (a.src : ℕ) * b.src = a.src * c.src := by
    rw [← PNat.mul_coe, ← PNat.mul_coe, h1]
  exact log_ext (PNat.eq (Nat.eq_of_mul_eq_mul_left a.src.pos h2))

theorem logNsmul_zero (a : ConstructibleLog) : logNsmul 0 a = logOne :=
  log_ext (pow_zero a.src)

theorem logNsmul_succ (k : ℕ) (a : ConstructibleLog) :
    logNsmul (k + 1) a = log_add (logNsmul k a) a :=
  log_ext (pow_succ a.src k)

/-- `log_add` respects the order -/
theorem log_add_le_add_right {a b : ConstructibleLog} (h : a ≤ b) (c : ConstructibleLog) :
    log_add a c ≤ log_add b c := by
  show a.src * c.src ≤ b.src * c.src
  rw [← PNat.coe_le_coe, PNat.mul_coe, PNat.mul_coe]
  exact Nat.mul_le_mul_right _ ((PNat.coe_le_coe _ _).mpr h)

/-- `log_add` respects the order strictly -/
theorem log_add_lt_add_right {a b : ConstructibleLog} (h : a < b) (c : ConstructibleLog) :
    log_add a c < log_add b c := by
  show a.src * c.src < b.src * c.src
  rw [← PNat.coe_lt_coe, PNat.mul_coe, PNat.mul_coe]
  exact Nat.mul_lt_mul_of_pos_right ((PNat.coe_lt_coe _ _).mpr h) c.src.pos

/-- the order reflects through `log_add` -/
theorem log_le_of_add_le_add_left {a b c : ConstructibleLog} (h : log_add a b ≤ log_add a c) :
    b ≤ c := by
  have h1 : a.src * b.src ≤ a.src * c.src := h
  rw [← PNat.coe_le_coe, PNat.mul_coe, PNat.mul_coe] at h1
  exact (PNat.coe_le_coe _ _).mp (Nat.le_of_mul_le_mul_left h1 a.src.pos)

/-- scaling is monotone in the logarithm -/
theorem logNsmul_mono (k : ℕ) {a b : ConstructibleLog} (h : a ≤ b) : logNsmul k a ≤ logNsmul k b := by
  show a.src ^ k ≤ b.src ^ k
  rw [← PNat.coe_le_coe, PNat.pow_coe, PNat.pow_coe]
  exact Nat.pow_le_pow_left ((PNat.coe_le_coe _ _).mpr h) k

/-- scaling adds over whole numbers -/
theorem logNsmul_add (j k : ℕ) (a : ConstructibleLog) :
    logNsmul (j + k) a = log_add (logNsmul j a) (logNsmul k a) :=
  log_ext (pow_add a.src j k)

/-- **The Mathlib instance**: `ConstructibleLog` is an additive commutative cancellative monoid
under `log_add`, with `logOne` as zero and `logNsmul` as its whole-number scaling. -/
instance logAddCancelCommMonoid : AddCancelCommMonoid ConstructibleLog where
  add := log_add
  zero := logOne
  nsmul := logNsmul
  add_assoc := log_add_assoc
  zero_add := log_zero_add
  add_zero := log_add_zero
  nsmul_zero := logNsmul_zero
  nsmul_succ := logNsmul_succ
  add_comm := log_add_comm
  add_left_cancel := fun _ _ _ h => log_add_left_cancel h

/-- **The ordered instance**: an ordered cancellative additive commutative monoid. -/
instance logIsOrderedCancelAddMonoid : IsOrderedCancelAddMonoid ConstructibleLog where
  add_le_add_left := fun _ _ h c => log_add_le_add_right h c
  le_of_add_le_add_left := fun _ _ _ h => log_le_of_add_le_add_left h


end InformationTheory.EntropyOrder

namespace InformationTheory.RotaWhole
open InformationTheory InformationTheory.EntropyOrder

/-! ## C. The instance: the logarithm itself as the cost -/


theorem logCost_add (a b : ℕ+) : LogRatio.log (a * b) = LogRatio.log a + LogRatio.log b := rfl

theorem logCost_mono (a b : ℕ+) (h : a ≤ b) : LogRatio.log a ≤ LogRatio.log b := h

/-- **The trapping at the logarithm** (`trapping_mon` instantiated). -/
theorem log_trapping (n : ℕ+) (k : ℕ) :
    Nat.log 2 ((n : ℕ) ^ k) • LogRatio.log 2 ≤ k • LogRatio.log n ∧
    k • LogRatio.log n ≤ (Nat.log 2 ((n : ℕ) ^ k) + 1) • LogRatio.log 2 :=
  trapping_mon LogRatio.log logCost_add logCost_mono n k

/-- **One statement in two dresses**: at the logarithm, the cost side of the trapping IS the
count side `2^b ≤ n^k ≤ 2^(b+1)`, for every whole number `b`. -/
theorem cost_side_is_count_side (n : ℕ+) (k b : ℕ) :
    (b • LogRatio.log 2 ≤ k • LogRatio.log n ∧ k • LogRatio.log n ≤ (b + 1) • LogRatio.log 2) ↔
    (2 ^ b ≤ (n : ℕ) ^ k ∧ (n : ℕ) ^ k ≤ 2 ^ (b + 1)) := Iff.rfl

/-! ## E. The tie of a fractional bit to the trapping's whole number at a dyadic scale -/

/-- `Nat.log2` (the library's) is `Nat.log 2` (the source's), choice-free. -/
theorem log2_eq_log (m : ℕ) : Nat.log2 m = Nat.log 2 m := by
  rcases Nat.eq_zero_or_pos m with h0 | hm
  · subst h0; rfl
  · have hm' : m ≠ 0 := Nat.ne_of_gt hm
    obtain ⟨lo, hi⟩ := log2_squeeze hm'
    exact Nat.le_antisymm (Nat.le_of_lt_succ ((Nat.log2_lt hm').mpr hi))
      ((Nat.le_log2 hm').mpr lo)

/-- **A fractional bit is a parity at a dyadic scale**: bit `i` of the fractional part of
`log₂ n` is set iff the trapping's whole number at scale `2^(i+1)`, less `2^(i+1)` times its
whole number at scale 1, is odd. -/
theorem frac_bit_is_scale (n i : ℕ) :
    logb_frac_bit n i = true ↔
      (Nat.log 2 (n ^ 2 ^ (i + 1)) - 2 ^ (i + 1) * Nat.log 2 (n ^ 1)) % 2 = 1 := by
  show ((Nat.log2 (n ^ (2 ^ (i + 1))) - (2 ^ (i + 1)) * Nat.log2 n) % 2 == 1) = true ↔ _
  rw [log2_eq_log, log2_eq_log, Nat.pow_one]
  generalize Nat.log 2 (n ^ 2 ^ (i + 1)) - 2 ^ (i + 1) * Nat.log 2 n = V
  rcases Nat.mod_two_eq_zero_or_one V with h | h <;> rw [h] <;> decide

/-- `2 · m^j ≤ (m+1)^j` once `m ≤ j` -/
theorem count_gap_scale {m j : ℕ} (hm : 0 < m) (hj : m ≤ j) : 2 * m ^ j ≤ (m + 1) ^ j := by
  have hb := binom_two_terms m j
  have h2 : m ^ j * (2 * m) ≤ m ^ j * (m + j) :=
    Nat.mul_le_mul_left _ (by rw [Nat.two_mul]; exact Nat.add_le_add_left hj m)
  have e : m ^ j * (2 * m) = 2 * m ^ j * m := by ring
  rw [e] at h2
  exact Nat.le_of_mul_le_mul_right (Nat.le_trans h2 hb) hm


end InformationTheory.RotaWhole

namespace InformationTheory.EntropyOrder
open InformationTheory InformationTheory.RotaWhole

/-! ## D. An order on `EntropyReal` by scales

Layout (`logb_C_seq`, `evaluate_binary_sequence`): bit `0` is the sign, bit `2(j+1)` is binary
digit `j` of the integer part (least significant first), bit `2i+1` is fractional digit `i`
(most significant first); the value is `±I + F`. At scale `m` a stream spells the whole number
`±I_m · 2^m + F_m`, with `I_m` the integer part read from its first `m` digits and `F_m` the
first `m` fractional digits: the floor of `2^m` times the value, integer digits truncated at `m`.
Two streams compare at scale `m` by these integers; `x ≤ y` when they compare at every scale
from some scale on. -/

/-- the stream read as `ℕ → Bool` -/
def bits (x : EntropyReal) (i : ℕ) : Bool := x (EntropyNat.ofNat i)

/-- the integer part spelled by the first `m` integer digits -/
def intSpell (s : ℕ → Bool) : ℕ → ℕ
  | 0 => 0
  | m + 1 => intSpell s m + 2 ^ m * (s (2 * (m + 1))).toNat

/-- the first `m` fractional digits spelled as a whole number -/
def fracSpell (s : ℕ → Bool) : ℕ → ℕ
  | 0 => 0
  | m + 1 => 2 * fracSpell s m + (s (2 * m + 1)).toNat

/-- the whole number a stream spells at scale `m`: `±I_m · 2^m + F_m` -/
def scaleNum (x : EntropyReal) (m : ℕ) : ℤ :=
  if bits x 0 = true then ((intSpell (bits x) m * 2 ^ m + fracSpell (bits x) m : ℕ) : ℤ)
  else (fracSpell (bits x) m : ℤ) - ((intSpell (bits x) m * 2 ^ m : ℕ) : ℤ)

/-- **The order by scales**: from some scale on, every scale compares `x` below `y`. -/
def ScaleLE (x y : EntropyReal) : Prop := ∃ M : ℕ, ∀ m, M ≤ m → scaleNum x m ≤ scaleNum y m

theorem scaleLE_refl (x : EntropyReal) : ScaleLE x x := ⟨0, fun _ _ => Int.le_refl _⟩

theorem scaleLE_trans {x y z : EntropyReal} (h1 : ScaleLE x y) (h2 : ScaleLE y z) : ScaleLE x z := by
  obtain ⟨M1, h1⟩ := h1
  obtain ⟨M2, h2⟩ := h2
  exact ⟨M1 + M2, fun m hm =>
    Int.le_trans (h1 m (Nat.le_trans (Nat.le_add_right M1 M2) hm))
      (h2 m (Nat.le_trans (Nat.le_add_left M2 M1) hm))⟩

/-! ### The bits of a logarithm -/

theorem bits_log (n i : ℕ) : bits (logb_C n) i = logb_C_seq n i := by
  show logb_C_seq n (EntropyNat.toNat (EntropyNat.ofNat i)) = logb_C_seq n i
  rw [EntropyNat.ofNat_toNat]

theorem bits_log_sign (n : ℕ) : bits (logb_C n) 0 = true := by
  rw [bits_log]; rfl

theorem bits_log_int (n m : ℕ) :
    bits (logb_C n) (2 * (m + 1)) = ((Nat.log2 n / 2 ^ m) % 2 == 1) := by
  rw [bits_log]
  have h1 : (2 * (m + 1) % 2 == 0) = true := by rw [Nat.mul_mod_right]; rfl
  have h2 : 2 * (m + 1) / 2 = m + 1 := Nat.mul_div_cancel_left (m + 1) (by decide)
  unfold logb_C_seq
  rw [if_pos h1, h2]
  unfold logb_int_bit
  rw [if_neg (Nat.succ_ne_zero m), Nat.add_sub_cancel]

theorem bits_log_frac (n m : ℕ) : bits (logb_C n) (2 * m + 1) = logb_frac_bit n m := by
  rw [bits_log]
  have h0 : (2 * m + 1) % 2 = 1 := by
    rw [Nat.add_mod, Nat.mul_mod_right]
  have h1 : ¬ ((2 * m + 1) % 2 == 0) = true := by rw [h0]; decide
  have h2 : (2 * m + 1) / 2 = m := by
    rw [Nat.add_comm, Nat.add_mul_div_left 1 m (by decide : 0 < 2),
      show (1 : ℕ) / 2 = 0 from rfl, Nat.zero_add]
  unfold logb_C_seq
  rw [if_neg h1, h2]

theorem toNat_parity (k : ℕ) : (k % 2 == 1).toNat = k % 2 := by
  rcases Nat.mod_two_eq_zero_or_one k with h | h <;> rw [h] <;> rfl

/-- `x % 2^(m+1) = x % 2^m + 2^m · ((x / 2^m) % 2)`, from division alone. -/
theorem mod_two_pow_succ' (x m : ℕ) :
    x % 2 ^ (m + 1) = x % 2 ^ m + 2 ^ m * ((x / 2 ^ m) % 2) := by
  have hp : 0 < 2 ^ m := Nat.pow_pos (by decide)
  have hx : x = 2 ^ (m + 1) * (x / 2 ^ m / 2) + (x % 2 ^ m + 2 ^ m * ((x / 2 ^ m) % 2)) := by
    have e1 := (Nat.div_add_mod x (2 ^ m)).symm
    have e2 := (Nat.div_add_mod (x / 2 ^ m) 2).symm
    calc x = 2 ^ m * (x / 2 ^ m) + x % 2 ^ m := e1
      _ = 2 ^ m * (2 * (x / 2 ^ m / 2) + (x / 2 ^ m) % 2) + x % 2 ^ m := by rw [← e2]
      _ = _ := by rw [Nat.pow_succ]; ring
  have hlt : x % 2 ^ m + 2 ^ m * ((x / 2 ^ m) % 2) < 2 ^ (m + 1) := by
    have a1 : x % 2 ^ m < 2 ^ m := Nat.mod_lt x hp
    have a2 : (x / 2 ^ m) % 2 ≤ 1 := Nat.le_of_lt_succ (Nat.mod_lt _ (by decide))
    have a3 : 2 ^ m * ((x / 2 ^ m) % 2) ≤ 2 ^ m := by
      have := Nat.mul_le_mul_left (2 ^ m) a2; rw [Nat.mul_one] at this; exact this
    rw [Nat.pow_succ, Nat.mul_two]
    exact Nat.add_lt_add_of_lt_of_le a1 a3
  conv => lhs; rw [hx]
  rw [Nat.mul_add_mod, Nat.mod_eq_of_lt hlt]

/-- the integer part a logarithm spells at scale `m` is `Nat.log2 n mod 2^m` -/
theorem intSpell_log (n : ℕ) : ∀ m, intSpell (bits (logb_C n)) m = Nat.log2 n % 2 ^ m
  | 0 => by show 0 = Nat.log2 n % 1; rw [Nat.mod_one]
  | m + 1 => by
    show intSpell (bits (logb_C n)) m + 2 ^ m * (bits (logb_C n) (2 * (m + 1))).toNat = _
    rw [intSpell_log n m, bits_log_int, toNat_parity, mod_two_pow_succ']

/-- the trapping's whole number at the dyadic scale `2^m`, in the library's `Nat.log2` -/
def L (n m : ℕ) : ℕ := Nat.log2 (n ^ 2 ^ m)

theorem L_lower {n : ℕ} (hn : n ≠ 0) (m : ℕ) : 2 ^ m * Nat.log2 n ≤ L n m := by
  have hN : n ^ 2 ^ m ≠ 0 := Nat.ne_of_gt (Nat.pow_pos (Nat.pos_of_ne_zero hn))
  apply (Nat.le_log2 hN).mpr
  rw [Nat.mul_comm, Nat.pow_mul]
  exact Nat.pow_le_pow_left (Nat.log2_self_le hn) _

/-- squaring the count doubles the whole number, plus at most one -/
theorem L_succ {n : ℕ} (hn : n ≠ 0) (m : ℕ) :
    2 * L n m ≤ L n (m + 1) ∧ L n (m + 1) ≤ 2 * L n m + 1 := by
  have hN : n ^ 2 ^ m ≠ 0 := Nat.ne_of_gt (Nat.pow_pos (Nat.pos_of_ne_zero hn))
  have hsq : n ^ 2 ^ (m + 1) = n ^ 2 ^ m * n ^ 2 ^ m := by
    rw [Nat.pow_succ, Nat.pow_mul, Nat.pow_two]
  have hN2 : n ^ 2 ^ (m + 1) ≠ 0 := Nat.ne_of_gt (Nat.pow_pos (Nat.pos_of_ne_zero hn))
  have lo := Nat.log2_self_le hN
  have hi := @Nat.lt_log2_self (n ^ 2 ^ m)
  unfold L
  constructor
  · apply (Nat.le_log2 hN2).mpr
    rw [hsq, Nat.two_mul, Nat.pow_add]
    exact Nat.mul_le_mul lo lo
  · apply Nat.le_of_lt_succ
    apply (Nat.log2_lt hN2).mpr
    rw [hsq]
    have e : 2 ^ (2 * Nat.log2 (n ^ 2 ^ m) + 1 + 1)
        = 2 ^ (Nat.log2 (n ^ 2 ^ m) + 1) * 2 ^ (Nat.log2 (n ^ 2 ^ m) + 1) := by
      rw [← Nat.pow_add]; congr 1; ring
    rw [e]
    exact Nat.mul_lt_mul_of_lt_of_lt hi hi

/-- the fractional digits a logarithm spells at scale `m` are `L n m − 2^m · log₂ n` -/
theorem fracSpell_log {n : ℕ} (hn : n ≠ 0) :
    ∀ m, fracSpell (bits (logb_C n)) m = L n m - 2 ^ m * Nat.log2 n
  | 0 => by
    show 0 = Nat.log2 (n ^ 2 ^ 0) - 2 ^ 0 * Nat.log2 n
    rw [Nat.pow_zero, Nat.pow_one, Nat.one_mul, Nat.sub_self]
  | m + 1 => by
    show 2 * fracSpell (bits (logb_C n)) m + (bits (logb_C n) (2 * m + 1)).toNat = _
    rw [fracSpell_log hn m, bits_log_frac]
    show 2 * (L n m - 2 ^ m * Nat.log2 n)
        + ((Nat.log2 (n ^ (2 ^ (m + 1))) - (2 ^ (m + 1)) * Nat.log2 n) % 2 == 1).toNat = _
    rw [toNat_parity]
    have hl := L_lower hn m
    obtain ⟨s1, s2⟩ := L_succ hn m
    unfold L at hl s1 s2 ⊢
    have e : 2 ^ (m + 1) * Nat.log2 n = 2 * (2 ^ m * Nat.log2 n) := by rw [Nat.pow_succ]; ring
    omega

/-- at a scale past the integer part, a logarithm spells exactly the trapping's whole number -/
theorem scaleNum_log {n : ℕ} (hn : n ≠ 0) {m : ℕ} (hm : Nat.log2 n < 2 ^ m) :
    scaleNum (logb_C n) m = (L n m : ℤ) := by
  unfold scaleNum
  rw [if_pos (bits_log_sign n), intSpell_log, fracSpell_log hn, Nat.mod_eq_of_lt hm]
  have hl := L_lower hn m
  congr 1
  rw [Nat.mul_comm]
  exact Nat.add_sub_of_le hl

theorem log2_mono {a b : ℕ} (ha : a ≠ 0) (h : a ≤ b) : Nat.log2 a ≤ Nat.log2 b :=
  (Nat.le_log2 (Nat.ne_of_gt (Nat.lt_of_lt_of_le (Nat.pos_of_ne_zero ha) h))).mpr
    (Nat.le_trans (Nat.log2_self_le ha) h)

theorem L_mono {a b : ℕ} (ha : a ≠ 0) (h : a ≤ b) (m : ℕ) : L a m ≤ L b m :=
  log2_mono (Nat.ne_of_gt (Nat.pow_pos (Nat.pos_of_ne_zero ha))) (Nat.pow_le_pow_left h _)

/-- a larger count has a larger whole number at every scale past it -/
theorem L_strict {a b : ℕ} (ha : 0 < a) (h : a < b) {m : ℕ} (hm : a ≤ 2 ^ m) : L a m < L b m := by
  have hA : a ^ 2 ^ m ≠ 0 := Nat.ne_of_gt (Nat.pow_pos ha)
  have hB : b ^ 2 ^ m ≠ 0 := Nat.ne_of_gt (Nat.pow_pos (Nat.lt_trans ha h))
  have g := count_gap_scale ha hm
  have g2 : 2 * a ^ 2 ^ m ≤ b ^ 2 ^ m := Nat.le_trans g (Nat.pow_le_pow_left h _)
  apply Nat.lt_of_succ_le
  apply (Nat.le_log2 hB).mpr
  rw [Nat.pow_succ, Nat.mul_comm]
  exact Nat.le_trans (Nat.mul_le_mul_left 2 (Nat.log2_self_le hA)) g2

/-- **The scale order agrees with A on logarithms**: `a ≤ b ↔ ScaleLE a.val b.val`. -/
theorem log_le_iff_scaleLE (a b : ConstructibleLog) : a ≤ b ↔ ScaleLE a.val b.val := by
  rw [← a.prop, ← b.prop]
  have ha : (a.src : ℕ) ≠ 0 := Nat.ne_of_gt a.src.pos
  have hb : (b.src : ℕ) ≠ 0 := Nat.ne_of_gt b.src.pos
  constructor
  · intro h
    have h' : (a.src : ℕ) ≤ b.src := (PNat.coe_le_coe _ _).mpr h
    have hI : Nat.log2 a.src ≤ Nat.log2 b.src := log2_mono ha h'
    refine ⟨Nat.log2 b.src, fun m hm => ?_⟩
    have hbm : Nat.log2 b.src < 2 ^ m :=
      Nat.lt_of_lt_of_le Nat.lt_two_pow_self (Nat.pow_le_pow_right (by decide) hm)
    rw [scaleNum_log ha (Nat.lt_of_le_of_lt hI hbm), scaleNum_log hb hbm]
    exact Int.ofNat_le.mpr (L_mono ha h' m)
  · intro ⟨M, hM⟩
    rcases Nat.lt_or_ge (b.src : ℕ) a.src with hlt | hge
    · exfalso
      let m := M + (b.src : ℕ) + Nat.log2 a.src + Nat.log2 b.src
      have hm1 : M ≤ m := by omega
      have hpow : m < 2 ^ m := Nat.lt_two_pow_self
      have hIa : Nat.log2 a.src < 2 ^ m := by omega
      have hIb : Nat.log2 b.src < 2 ^ m := by omega
      have hbm : (b.src : ℕ) ≤ 2 ^ m := by omega
      have h1 := hM m hm1
      rw [scaleNum_log ha hIa, scaleNum_log hb hIb] at h1
      have h2 := L_strict b.src.pos hlt hbm
      exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h2 (Int.ofNat_le.mp h1))
    · exact (PNat.coe_le_coe _ _).mp hge

end InformationTheory.EntropyOrder
