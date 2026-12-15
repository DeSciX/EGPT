-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.RH.WholeNumberRH
public import Mathlib.Data.Nat.Log
public import Mathlib.Data.PNat.Basic
public import Mathlib.Algebra.Order.Ring.Defs
public import Mathlib.Algebra.Order.Archimedean.Defs
public import Mathlib.Tactic.Ring

/-!
# Rota's uniqueness of the entropy function on whole-number counts

A cost `c : ℕ+ → M` prices every positive count. It adds when counts multiply (`add`) and never
falls when the count grows (`mono`). `M` is an ordered cancellative additive commutative monoid
(whole-number scaling is its `•`); an ordered commutative ring is an instance, and so are the
logarithms (`LongWay.Source.Order`). No statement here uses `Classical.choice`.

## Main statements
* `RotaWhole.squeeze_identity` — the count side, carried: `n^k = 2^b + r`, `r < 2^b`,
  `b = Nat.log 2 (n^k)`.
* `RotaWhole.trapping_mon` — `b • c 2 ≤ k • c n ≤ (b + 1) • c 2`, the same whole number `b` as the
  count; `RotaWhole.same_scale_mon` — two costs are trapped by it at every scale.
* `RotaWhole.cost_one`, `RotaWhole.cost_pow`, `RotaWhole.trapping`, `RotaWhole.same_scale` — the
  same, read off in an ordered commutative ring.
* `RotaWhole.trapping_strict` — with `0 < c 2` the right-hand side of the trapping is strict.
* `RotaWhole.unique_up_to_rate` — `c n * d 2 = d n * c 2` (Archimedean ring, `0 < c 2`,
  `0 < d 2`); nothing divided, no limit.
-/

@[expose] public section

namespace InformationTheory.RotaWhole

/-! ## The floor log's squeeze, from `Nat.log`'s own recursion
(Mathlib's `Nat.pow_log_le_self` and
`Nat.lt_pow_succ_log_self` print `Classical.choice`). -/

theorem go_spec {n : ℕ} (hn : n ≠ 0) :
    ∀ (fuel b : ℕ), 1 < b → n < b ^ fuel →
      (Nat.log.go n b fuel).1 = n / b ^ (Nat.log.go n b fuel).2 ∧
      b ^ (Nat.log.go n b fuel).2 ≤ n ∧ n < b ^ ((Nat.log.go n b fuel).2 + 1) := by
  intro fuel
  induction fuel with
  | zero =>
    intro b _ hf
    have : n < 1 := hf
    exact absurd (Nat.le_zero.mp (Nat.le_of_lt_succ this)) hn
  | succ fuel ih =>
    intro b hb hf
    by_cases hnb : n < b
    · have hgo : Nat.log.go n b (fuel + 1) = (n, 0) := by
        simp only [Nat.log.go, if_pos hnb]
      rw [hgo]
      refine ⟨?_, ?_, ?_⟩
      · show n = n / b ^ 0
        rw [Nat.pow_zero, Nat.div_one]
      · show b ^ 0 ≤ n
        rw [Nat.pow_zero]; exact Nat.pos_of_ne_zero hn
      · show n < b ^ (0 + 1)
        rw [Nat.zero_add, Nat.pow_one]; exact hnb
    · have hbb : 1 < b * b := by
        have h1 : 1 * 1 < b * b := Nat.mul_lt_mul_of_lt_of_lt hb hb
        rw [Nat.one_mul] at h1; exact h1
      have hfb : n < (b * b) ^ fuel := by
        have hsq : (b * b) ^ fuel = b ^ (2 * fuel) := by
          rw [Nat.pow_mul, Nat.pow_two]
        rw [hsq]
        have hfuel0 : fuel ≠ 0 := by
          intro h0
          rw [h0] at hf
          have : n < b := by rw [Nat.zero_add, Nat.pow_one] at hf; exact hf
          exact hnb this
        have hle : b ^ (fuel + 1) ≤ b ^ (2 * fuel) :=
          Nat.pow_le_pow_right (Nat.zero_lt_of_lt hb)
            (by rw [Nat.two_mul]; exact Nat.add_le_add_left (Nat.pos_of_ne_zero hfuel0) fuel)
        exact Nat.lt_of_lt_of_le hf hle
      obtain ⟨ih1, ih2, ih3⟩ := ih (b * b) hbb hfb
      generalize hge : Nat.log.go n (b * b) fuel = qe at ih1 ih2 ih3
      obtain ⟨q, e⟩ := qe
      simp only at ih1 ih2 ih3
      have hsq : (b * b) ^ e = b ^ (2 * e) := by rw [Nat.pow_mul, Nat.pow_two]
      have hsq1 : (b * b) ^ (e + 1) = b ^ (2 * e + 2) := by
        rw [Nat.pow_succ, hsq, Nat.pow_succ, Nat.pow_succ, Nat.mul_assoc]
      rw [hsq] at ih1 ih2
      rw [hsq1] at ih3
      have hpos : 0 < b ^ (2 * e) := Nat.pow_pos (Nat.zero_lt_of_lt hb)
      by_cases hqb : q < b
      · have hgo : Nat.log.go n b (fuel + 1) = (q, 2 * e) := by
          simp only [Nat.log.go, if_neg hnb, hge, if_pos hqb]
        rw [hgo]
        refine ⟨ih1, ih2, ?_⟩
        show n < b ^ (2 * e + 1)
        rw [ih1] at hqb
        have := (Nat.div_lt_iff_lt_mul hpos).1 hqb
        rw [Nat.pow_succ, Nat.mul_comm (b ^ (2 * e)) b]
        exact this
      · have hgo : Nat.log.go n b (fuel + 1) = (q / b, 2 * e + 1) := by
          simp only [Nat.log.go, if_neg hnb, hge, if_neg hqb]
        rw [hgo]
        refine ⟨?_, ?_, ?_⟩
        · show q / b = n / b ^ (2 * e + 1)
          rw [ih1, Nat.div_div_eq_div_mul, Nat.pow_succ]
        · show b ^ (2 * e + 1) ≤ n
          have hbq : b ≤ n / b ^ (2 * e) := by rw [← ih1]; exact Nat.le_of_not_lt hqb
          have := (Nat.le_div_iff_mul_le hpos).1 hbq
          rw [Nat.pow_succ, Nat.mul_comm]
          exact this
        · show n < b ^ (2 * e + 1 + 1)
          exact ih3

/-- `2 ^ (Nat.log 2 m) ≤ m < 2 ^ (Nat.log 2 m + 1)` for `m ≠ 0`, choice-free. -/
theorem log2_squeeze {m : ℕ} (hm : m ≠ 0) :
    2 ^ Nat.log 2 m ≤ m ∧ m < 2 ^ (Nat.log 2 m + 1) := by
  have hlog : Nat.log 2 m = (Nat.log.go m 2 m).2 := by
    simp only [Nat.log, if_neg (by decide : ¬ (2 ≤ 1))]
  rw [hlog]
  obtain ⟨_, h2, h3⟩ := go_spec hm m 2 (by decide) (Nat.lt_two_pow_self)
  exact ⟨h2, h3⟩

/-- The count side, carried: `n^k = 2^b + r` with `r < 2^b`, `b = Nat.log 2 (n^k)`
(the leading binary digit and the remainder below it). -/
theorem squeeze_identity {n : ℕ} (hn : 0 < n) (k : ℕ) :
    n ^ k = 2 ^ Nat.log 2 (n ^ k) + (n ^ k - 2 ^ Nat.log 2 (n ^ k)) ∧
    n ^ k - 2 ^ Nat.log 2 (n ^ k) < 2 ^ Nat.log 2 (n ^ k) := by
  have hnk : n ^ k ≠ 0 := Nat.ne_of_gt (Nat.pow_pos hn)
  obtain ⟨lo, hi⟩ := log2_squeeze hnk
  rw [Nat.pow_succ, Nat.mul_two] at hi
  exact ⟨(Nat.add_sub_of_le lo).symm, Nat.sub_lt_left_of_lt_add lo hi⟩

/-! ## The count side at the scale `j = m`: `2 · m^m ≤ (m+1)^m` -/

/-- `m^j · (m + j) ≤ (m+1)^j · m` (the first two binomial terms, cross-multiplied). -/
theorem binom_two_terms (m : ℕ) : ∀ j : ℕ, m ^ j * (m + j) ≤ (m + 1) ^ j * m
  | 0 => by rw [Nat.pow_zero, Nat.pow_zero, Nat.add_zero]
  | j + 1 => by
    have ih := binom_two_terms m j
    calc m ^ (j + 1) * (m + (j + 1)) = m ^ j * ((m + j) * m + m) := by ring
      _ ≤ m ^ j * ((m + j) * m + (m + j)) :=
          Nat.mul_le_mul_left _ (Nat.add_le_add_left (Nat.le_add_right m j) _)
      _ = m ^ j * (m + j) * (m + 1) := by ring
      _ ≤ (m + 1) ^ j * m * (m + 1) := Nat.mul_le_mul_right _ ih
      _ = (m + 1) ^ (j + 1) * m := by ring

/-- `2 · m^m ≤ M^m` when `0 < m < M`. -/
theorem count_gap {m M : ℕ} (hm : 0 < m) (h : m < M) : 2 * m ^ m ≤ M ^ m := by
  have hb := binom_two_terms m m
  have e : m ^ m * (m + m) = 2 * m ^ m * m := by ring
  rw [e] at hb
  exact Nat.le_trans (Nat.le_of_mul_le_mul_right hb hm) (Nat.pow_le_pow_left h m)

/-- With `0 < m < 2^(b+1)`: `(b+1)·m = F + 1` and `m^m ≤ 2^F` (one binary digit is freed). -/
theorem count_drop {m b : ℕ} (hm : 0 < m) (h : m < 2 ^ (b + 1)) :
    ∃ F : ℕ, (b + 1) * m = F + 1 ∧ m ^ m ≤ 2 ^ F := by
  have g := count_gap hm h
  obtain ⟨m', rfl⟩ : ∃ m', m = m' + 1 := ⟨m - 1, (Nat.sub_add_cancel hm).symm⟩
  have hF : (b + 1) * (m' + 1) = (b + 1) * m' + b + 1 := by
    rw [Nat.mul_add_one, ← Nat.add_assoc]
  refine ⟨(b + 1) * m' + b, hF, ?_⟩
  have e2 : 2 ^ ((b + 1) * m' + b + 1) = 2 * 2 ^ ((b + 1) * m' + b) := by
    rw [Nat.pow_succ, Nat.mul_comm]
  rw [← Nat.pow_mul, hF, e2] at g
  exact Nat.le_of_mul_le_mul_left g (by decide)

/-! ## Order facts in an ordered commutative ring, from the class's own fields
(Mathlib's instance paths `IsStrictOrderedRing → IsOrderedRing / IsOrderedAddMonoid / MulPosMono`
print `Classical.choice`; these read the fields `IsOrderedCancelAddMonoid` and `MulPosStrictMono`
directly and split cases with the `LinearOrder`'s own decidability.) -/

section OrderFacts
variable {R : Type} [CommRing R] [LinearOrder R] [IsStrictOrderedRing R]

/-- adding on the right keeps `≤` -/
theorem add_le_add_r {a b : R} (h : a ≤ b) (c : R) : a + c ≤ b + c :=
  @IsOrderedAddMonoid.add_le_add_left R _ _
    (IsStrictOrderedRing.toIsOrderedCancelAddMonoid (R := R)).toIsOrderedAddMonoid a b h c

/-- two `≤` add -/
theorem add_le_add_both {a b c d : R} (h1 : a ≤ b) (h2 : c ≤ d) : a + c ≤ b + d := by
  have A := add_le_add_r h1 c
  have B := add_le_add_r h2 b
  rw [add_comm c b, add_comm d b] at B
  exact le_trans A B

/-- `x + z ≤ y + w` gives `x - w ≤ y - z` -/
theorem sub_le_sub_of_add {x y z w : R} (h : x + z ≤ y + w) : x - w ≤ y - z := by
  have A := add_le_add_r h (-(z + w))
  have e1 : x + z + -(z + w) = x - w := by ring
  have e2 : y + w + -(z + w) = y - z := by ring
  rw [e1, e2] at A
  exact A

/-- `a + e ≤ a` gives `e ≤ 0` -/
theorem nonpos_of_add_le_self {a e : R} (h : a + e ≤ a) : e ≤ 0 := by
  have A := add_le_add_r h (-a)
  have e1 : a + e + -a = e := by ring
  have e2 : a + -a = 0 := by ring
  rw [e1, e2] at A
  exact A

/-- `x < y` gives `0 < y - x` -/
theorem sub_pos_of_lt' {x y : R} (h : x < y) : 0 < y - x := by
  have A := add_le_add_r (le_of_lt h) (-x)
  have e1 : x + -x = 0 := by ring
  have e2 : y + -x = y - x := by ring
  rw [e1, e2] at A
  refine lt_of_le_of_ne A ?_
  intro h0
  have : y = x := by
    have e3 : y = (y - x) + x := by ring
    rw [e3, ← h0, zero_add]
  exact lt_irrefl x (this ▸ h)

/-- multiplying on the right by a nonnegative element keeps `≤` -/
theorem mul_le_mul_r {a b c : R} (h : a ≤ b) (hc : 0 ≤ c) : a * c ≤ b * c := by
  rcases Decidable.lt_or_eq_of_le hc with hc' | hc'
  · rcases Decidable.lt_or_eq_of_le h with h' | h'
    · exact le_of_lt (mul_lt_mul_of_pos_right h' hc')
    · rw [h']
  · rw [← hc', mul_zero, mul_zero]

end OrderFacts

/-! ## The cost side, for a cost with values in an ordered cancellative additive commutative
monoid (whole-number scaling is the monoid's `•`). An ordered ring and the logarithms
`ConstructibleLog` are both instances; the ring statements below are read off these. -/

section CostMonoid
variable {M : Type} [AddCancelCommMonoid M] [Preorder M]
  (c : ℕ+ → M) (add : ∀ a b, c (a * b) = c a + c b) (mono : ∀ a b, a ≤ b → c a ≤ c b)
include add

omit [Preorder M] in
/-- a cost that adds on products reads 1 as nothing -/
theorem cost_one_mon : c 1 = 0 := by
  have h := add 1 1
  rw [mul_one] at h
  have h2 : c 1 + c 1 = c 1 + 0 := by rw [add_zero]; exact h.symm
  exact add_left_cancel h2

omit [Preorder M] in
/-- a cost that adds on products reads `n ^ k` as `k • c n` -/
theorem cost_pow_mon (n : ℕ+) : ∀ k : ℕ, c (n ^ k) = k • c n
  | 0 => by rw [pow_zero, cost_one_mon c add, zero_nsmul]
  | k + 1 => by rw [pow_succ, add, cost_pow_mon n k, succ_nsmul]

include mono

/-- **The trapping, monoid-valued**: `b • c 2 ≤ k • c n ≤ (b + 1) • c 2`,
`b = Nat.log 2 (n^k)`, the count's own leading binary digit. -/
theorem trapping_mon (n : ℕ+) (k : ℕ) :
    Nat.log 2 ((n : ℕ) ^ k) • c 2 ≤ k • c n ∧
    k • c n ≤ (Nat.log 2 ((n : ℕ) ^ k) + 1) • c 2 := by
  have hnk : (n : ℕ) ^ k ≠ 0 := Nat.ne_of_gt (Nat.pow_pos n.pos)
  obtain ⟨lo, hi⟩ := log2_squeeze hnk
  constructor
  · have hP : (2 : ℕ+) ^ Nat.log 2 ((n : ℕ) ^ k) ≤ n ^ k := by
      rw [← PNat.coe_le_coe, PNat.pow_coe, PNat.pow_coe]; exact lo
    have h := mono _ _ hP
    rw [cost_pow_mon c add, cost_pow_mon c add] at h
    exact h
  · have hP : n ^ k ≤ (2 : ℕ+) ^ (Nat.log 2 ((n : ℕ) ^ k) + 1) := by
      rw [← PNat.coe_le_coe, PNat.pow_coe, PNat.pow_coe]; exact Nat.le_of_lt hi
    have h := mono _ _ hP
    rw [cost_pow_mon c add, cost_pow_mon c add] at h
    exact h

end CostMonoid

/-- **Same scale, monoid-valued**: two costs are trapped by one whole number at every scale. -/
theorem same_scale_mon {M : Type} [AddCancelCommMonoid M] [Preorder M] (c d : ℕ+ → M)
    (addc : ∀ a b, c (a * b) = c a + c b) (monoc : ∀ a b, a ≤ b → c a ≤ c b)
    (addd : ∀ a b, d (a * b) = d a + d b) (mono_d : ∀ a b, a ≤ b → d a ≤ d b)
    (n : ℕ+) (k : ℕ) :
    (Nat.log 2 ((n : ℕ) ^ k) • c 2 ≤ k • c n ∧ k • c n ≤ (Nat.log 2 ((n : ℕ) ^ k) + 1) • c 2) ∧
    (Nat.log 2 ((n : ℕ) ^ k) • d 2 ≤ k • d n ∧ k • d n ≤ (Nat.log 2 ((n : ℕ) ^ k) + 1) • d 2) :=
  ⟨trapping_mon c addc monoc n k, trapping_mon d addd mono_d n k⟩

/-! ## The cost side in an ordered commutative ring (read off the monoid statements) -/

section Cost
variable {R : Type} [CommRing R] [LinearOrder R] [IsStrictOrderedRing R]
  (c : ℕ+ → R) (add : ∀ a b, c (a * b) = c a + c b) (mono : ∀ a b, a ≤ b → c a ≤ c b)
include add

omit [LinearOrder R] [IsStrictOrderedRing R] in
/-- a cost that adds on products reads 1 as nothing (`cost_one_mon` at a ring) -/
theorem cost_one : c 1 = 0 := cost_one_mon c add

omit [LinearOrder R] [IsStrictOrderedRing R] in
/-- a cost that adds on products reads `n ^ k` as `k` times `n` (`cost_pow_mon` at a ring) -/
theorem cost_pow (n : ℕ+) (k : ℕ) : c (n ^ k) = (k : R) * c n := by
  rw [cost_pow_mon c add, nsmul_eq_mul]

include mono

omit [IsStrictOrderedRing R] in
/-- **The trapping**: the cost of `n` at scale `k` sits between consecutive multiples of `c 2`,
fixed by the SAME whole number `b = Nat.log 2 (n^k)` that carries the count
(`trapping_mon` at a ring). -/
theorem trapping (n : ℕ+) (k : ℕ) :
    (Nat.log 2 ((n : ℕ) ^ k) : R) * c 2 ≤ (k : R) * c n ∧
    (k : R) * c n ≤ ((Nat.log 2 ((n : ℕ) ^ k) : R) + 1) * c 2 := by
  have h := trapping_mon c add mono n k
  rw [nsmul_eq_mul, nsmul_eq_mul, nsmul_eq_mul, Nat.cast_succ] at h
  exact h

/-- **The right side is strict** when `0 < c 2`. If `k · c n = (b+1) · c 2`, raise to the power
`j = n^k`: `2 · (n^k)^j ≤ (2^(b+1))^j` frees one binary digit, `n^(k j) ≤ 2^((b+1) j - 1)`,
and monotonicity then puts `(b+1) j · c 2` under `((b+1) j - 1) · c 2`. -/
theorem trapping_strict (hc2 : 0 < c 2) (n : ℕ+) (k : ℕ) :
    (k : R) * c n < ((Nat.log 2 ((n : ℕ) ^ k) : R) + 1) * c 2 := by
  refine lt_of_le_of_ne (trapping c add mono n k).2 ?_
  intro heq
  have hnk : (n : ℕ) ^ k ≠ 0 := Nat.ne_of_gt (Nat.pow_pos n.pos)
  obtain ⟨_, hi⟩ := log2_squeeze hnk
  obtain ⟨F, hF, hle⟩ := count_drop (Nat.pow_pos n.pos) hi
  have hP : n ^ (k * (n : ℕ) ^ k) ≤ (2 : ℕ+) ^ F := by
    rw [← PNat.coe_le_coe, PNat.pow_coe, PNat.pow_coe, Nat.pow_mul]; exact hle
  have hc := mono _ _ hP
  rw [cost_pow c add, cost_pow c add] at hc
  have hFR := congrArg (Nat.cast : ℕ → R) hF
  rw [Nat.cast_mul, Nat.cast_add, Nat.cast_add, Nat.cast_one] at hFR
  have e : ((k * (n : ℕ) ^ k : ℕ) : R) * c n = ((F : R) + 1) * c 2 := by
    rw [Nat.cast_mul, ← hFR]
    calc (k : R) * (((n : ℕ) ^ k : ℕ) : R) * c n
        = (((n : ℕ) ^ k : ℕ) : R) * ((k : R) * c n) := by ring
      _ = (((n : ℕ) ^ k : ℕ) : R) * (((Nat.log 2 ((n : ℕ) ^ k) : R) + 1) * c 2) := by rw [heq]
      _ = ((Nat.log 2 ((n : ℕ) ^ k) : R) + 1) * (((n : ℕ) ^ k : ℕ) : R) * c 2 := by ring
  rw [e, add_mul, one_mul] at hc
  exact lt_irrefl (0 : R) (lt_of_lt_of_le hc2 (nonpos_of_add_le_self hc))

end Cost

/-! ## Two costs: one scale, one rate -/

section Two
variable {R : Type} [CommRing R] [LinearOrder R] [IsStrictOrderedRing R]

omit [IsStrictOrderedRing R] in
/-- **Same scale**: two costs that add on products and are monotone are trapped, at every scale
`k`, by one and the same whole number `b = Nat.log 2 (n^k)`, the count's own leading digit. -/
theorem same_scale (c d : ℕ+ → R)
    (addc : ∀ a b, c (a * b) = c a + c b) (monoc : ∀ a b, a ≤ b → c a ≤ c b)
    (addd : ∀ a b, d (a * b) = d a + d b) (mono_d : ∀ a b, a ≤ b → d a ≤ d b)
    (n : ℕ+) (k : ℕ) :
    ((Nat.log 2 ((n : ℕ) ^ k) : R) * c 2 ≤ (k : R) * c n ∧
      (k : R) * c n ≤ ((Nat.log 2 ((n : ℕ) ^ k) : R) + 1) * c 2) ∧
    ((Nat.log 2 ((n : ℕ) ^ k) : R) * d 2 ≤ (k : R) * d n ∧
      (k : R) * d n ≤ ((Nat.log 2 ((n : ℕ) ^ k) : R) + 1) * d 2) :=
  ⟨trapping c addc monoc n k, trapping d addd mono_d n k⟩

/-- At every scale `k`, `k · (c n · d 2 − d n · c 2)` lies within `± c 2 · d 2`. -/
theorem cross_window (c d : ℕ+ → R)
    (addc : ∀ a b, c (a * b) = c a + c b) (monoc : ∀ a b, a ≤ b → c a ≤ c b)
    (addd : ∀ a b, d (a * b) = d a + d b) (mono_d : ∀ a b, a ≤ b → d a ≤ d b)
    (hc2 : 0 ≤ c 2) (hd2 : 0 ≤ d 2) (n : ℕ+) (k : ℕ) :
    (k : R) * (c n * d 2 - d n * c 2) ≤ c 2 * d 2 ∧
    (k : R) * (d n * c 2 - c n * d 2) ≤ c 2 * d 2 := by
  obtain ⟨⟨h1, h2⟩, ⟨h3, h4⟩⟩ := same_scale c d addc monoc addd mono_d n k
  constructor
  · have A := mul_le_mul_r h2 hd2
    have B := mul_le_mul_r h3 hc2
    have S := sub_le_sub_of_add (add_le_add_both A B)
    have e1 : (k : R) * (c n * d 2 - d n * c 2) = (k : R) * c n * d 2 - (k : R) * d n * c 2 := by
      ring
    have e2 : ((Nat.log 2 ((n : ℕ) ^ k) : R) + 1) * c 2 * d 2
        - (Nat.log 2 ((n : ℕ) ^ k) : R) * d 2 * c 2 = c 2 * d 2 := by ring
    rw [e1, ← e2]; exact S
  · have A := mul_le_mul_r h4 hc2
    have B := mul_le_mul_r h1 hd2
    have S := sub_le_sub_of_add (add_le_add_both A B)
    have e1 : (k : R) * (d n * c 2 - c n * d 2) = (k : R) * d n * c 2 - (k : R) * c n * d 2 := by
      ring
    have e2 : ((Nat.log 2 ((n : ℕ) ^ k) : R) + 1) * d 2 * c 2
        - (Nat.log 2 ((n : ℕ) ^ k) : R) * c 2 * d 2 = c 2 * d 2 := by ring
    rw [e1, ← e2]; exact S

/-- **Uniqueness up to the exchange rate**: two monotone costs that add on products agree after
cross-multiplying by the rate, `c n · d 2 = d n · c 2`. Nothing is divided and no limit is taken:
the Archimedean property leaves only zero inside `± c 2 · d 2` at every scale. -/
theorem unique_up_to_rate [Archimedean R] (c d : ℕ+ → R)
    (addc : ∀ a b, c (a * b) = c a + c b) (monoc : ∀ a b, a ≤ b → c a ≤ c b)
    (addd : ∀ a b, d (a * b) = d a + d b) (mono_d : ∀ a b, a ≤ b → d a ≤ d b)
    (hc2 : 0 < c 2) (hd2 : 0 < d 2) (n : ℕ+) :
    c n * d 2 = d n * c 2 := by
  have W := cross_window c d addc monoc addd mono_d (le_of_lt hc2) (le_of_lt hd2) n
  rcases lt_trichotomy (c n * d 2) (d n * c 2) with hlt | heq | hgt
  · have hE : 0 < d n * c 2 - c n * d 2 := sub_pos_of_lt' hlt
    obtain ⟨k, hk⟩ := Archimedean.arch (c 2 * d 2 + (d n * c 2 - c n * d 2)) hE
    rw [nsmul_eq_mul] at hk
    exact absurd (lt_of_lt_of_le hE (nonpos_of_add_le_self (le_trans hk (W k).2)))
      (lt_irrefl 0)
  · exact heq
  · have hE : 0 < c n * d 2 - d n * c 2 := sub_pos_of_lt' hgt
    obtain ⟨k, hk⟩ := Archimedean.arch (c 2 * d 2 + (c n * d 2 - d n * c 2)) hE
    rw [nsmul_eq_mul] at hk
    exact absurd (lt_of_lt_of_le hE (nonpos_of_add_le_self (le_trans hk (W k).1)))
      (lt_irrefl 0)

end Two

end InformationTheory.RotaWhole
