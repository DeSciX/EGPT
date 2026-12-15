-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Common.TwoReadings
public import InformationTheory.EntropyNumber.LFTA
public import InformationTheory.Complexity.CNF.Prime
public import Mathlib.Data.Nat.Choose.Basic

/-!
# Cutting a ticket into two tickets

A ticket is a count of steps (`EntropyNat`, an all-true list; its length is the number). Joining
two tickets adds their lengths, and a ticket of length `t` is also the depth of a budget of `2^t`
units whose board is row `t` of Pascal's triangle. A CUT of a ticket of length `m` is a pair
`(a, b)` with `a, b ≥ 1` and `a + b = m`; it carries two readings, `f` (is the first part's
length prime) and its mirror `g` (is the second part's length prime). Primality is read by the
library's choice-free trial-division test `isPrimeBool`, proved correct by
`isPrimeBool_eq_true_iff`; at `k ≥ 2` it agrees with "`k` is its own least divisor"
(`prime_iff_own_ld`). Nothing divided; no `Finset` sums (the board's combination is `conv`, by
recursion).

## Main statements
* JOIN: `toNat_join`, `join_eq_add`, `budget_join`, `row_join` (Vandermonde, by recursion).
* MIRROR: `choose_self_C`, `mirror`, `row_mirror`, `cuts_swap`, `sum_g_eq_sum_f`, `fg_swap`.
* PRIME DEPTH: `prime_parts` (a prime depth parts every inside box), its converse
  `prime_of_inside_parts`, and `prime_iff_inside_parts`.
* THE COUNT OF GOOD CUTS AS A COVARIANCE: `good_cuts_cov`, `no_good_cut_cov`,
  `pos_r_iff_good_cut`.
* ODD LENGTH: `odd_from_even`.
* Part B, the experiment: `count_books` (cuts + good = 2π + neither), `cov_by_neither`,
  `budget_gap`, `cov_budget_split`; `row_join_first`, `part_read_from_row`,
  `prime_part_iff_row`, `good_cut_iff_row` (a cut's goodness read box by box from row `p + q`
  against rows `p` and `q`); `centre_holds_upper_prime`; `rotation_box`; the step
  `m → m + 2` and `m → m + 1`: `r_step_two`, `r_step_one`, `cov_step_two`, `cov_grown`,
  `row_step_two`.
-/

@[expose] public section

namespace InformationTheory
namespace TicketCuts

open TwoReadings

/-! ## A1. JOIN -/

/-- join two tickets: append their steps -/
def join (a b : EntropyNat) : EntropyNat :=
  ⟨a.val ++ b.val, fun x hx => by
    rcases List.mem_append.mp hx with h | h
    · exact a.property x h
    · exact b.property x h⟩

/-- joining tickets adds lengths -/
theorem toNat_join (a b : EntropyNat) :
    EntropyNat.toNat (join a b) = EntropyNat.toNat a + EntropyNat.toNat b :=
  List.length_append

/-- the join by lists is the library's addition of tickets -/
theorem join_eq_add (a b : EntropyNat) : join a b = EntropyNat.add a b := by
  apply Subtype.ext
  show a.val ++ b.val = List.replicate (a.val.length + b.val.length) true
  rw [List.replicate_add, ← List.eq_replicate_of_mem a.property,
    ← List.eq_replicate_of_mem b.property]

/-- joining depths multiplies budgets -/
theorem budget_join (p q : ℕ) : 2 ^ (p + q) = 2 ^ p * 2 ^ q := Nat.pow_add 2 p q

/-- the combination of two boards: `conv a b k = Σ_{j ≤ k} a j · b (k − j)`, by recursion on `k`,
the first board shifted at each step (no subtraction, no `Finset`) -/
def conv (a b : ℕ → ℕ) : ℕ → ℕ
  | 0 => a 0 * b 0
  | k + 1 => a 0 * b (k + 1) + conv (fun j => a (j + 1)) b k

/-- a board moved up one box -/
def sh (a : ℕ → ℕ) : ℕ → ℕ
  | 0 => 0
  | j + 1 => a j

theorem conv_add_left (b : ℕ → ℕ) : ∀ (k : ℕ) (a c : ℕ → ℕ),
    conv (fun j => a j + c j) b k = conv a b k + conv c b k
  | 0, a, c => by simp only [conv]; ring
  | k + 1, a, c => by
      simp only [conv]
      rw [conv_add_left b k (fun j => a (j + 1)) (fun j => c (j + 1))]; ring

theorem conv_zero_left (b : ℕ → ℕ) : ∀ k : ℕ, conv (fun _ => 0) b k = 0
  | 0 => by simp only [conv]; ring
  | k + 1 => by simp only [conv]; rw [conv_zero_left b k]; ring

theorem conv_sh_zero (a b : ℕ → ℕ) : conv (sh a) b 0 = 0 := by
  show 0 * b 0 = 0; exact Nat.zero_mul _

theorem conv_sh_succ (a b : ℕ → ℕ) (k : ℕ) : conv (sh a) b (k + 1) = conv a b k := by
  show 0 * b (k + 1) + conv (fun j => a j) b k = conv a b k
  rw [Nat.zero_mul, Nat.zero_add]

theorem choose_succ_fun (p : ℕ) : Nat.choose (p + 1) = fun j => Nat.choose p j + sh (Nat.choose p) j := by
  funext j
  cases j with
  | zero => show Nat.choose (p + 1) 0 = Nat.choose p 0 + 0; rw [Nat.choose_zero_right, Nat.choose_zero_right]
  | succ j => show Nat.choose (p + 1) (j + 1) = Nat.choose p (j + 1) + Nat.choose p j
              rw [Nat.choose_succ_succ', Nat.add_comm]

theorem conv_choose_zero (b : ℕ → ℕ) : ∀ k, conv (Nat.choose 0) b k = b k
  | 0 => by show 1 * b 0 = b 0; exact Nat.one_mul _
  | k + 1 => by
      show 1 * b (k + 1) + conv (fun j => Nat.choose 0 (j + 1)) b k = b (k + 1)
      have h : (fun j => Nat.choose 0 (j + 1)) = fun _ => 0 := funext fun j => rfl
      rw [h, conv_zero_left, Nat.one_mul, Nat.add_zero]

/-- THE BOARD OF A JOIN. Row `p + q` is rows `p` and `q` combined (Vandermonde, by recursion). -/
theorem row_join : ∀ (p q k : ℕ), Nat.choose (p + q) k = conv (Nat.choose p) (Nat.choose q) k
  | 0, q, k => by rw [Nat.zero_add, conv_choose_zero]
  | p + 1, q, k => by
      rw [choose_succ_fun p, conv_add_left]
      cases k with
      | zero => rw [conv_sh_zero, ← row_join p q 0, Nat.choose_zero_right, Nat.choose_zero_right]
      | succ k =>
          rw [conv_sh_succ, ← row_join p q (k + 1), ← row_join p q k,
            show p + 1 + q = (p + q) + 1 by omega, Nat.choose_succ_succ', Nat.add_comm]

/-! ## A2. MIRROR -/

/-- the end box holds one unit (re-proved: Mathlib's `Nat.choose_self` prints choice here) -/
theorem choose_self_C : ∀ n : ℕ, Nat.choose n n = 1
  | 0 => rfl
  | n + 1 => by
      rw [Nat.choose_succ_succ', choose_self_C n, Nat.choose_eq_zero_of_lt (Nat.lt_succ_self n)]

/-- the row is the same read from either end -/
theorem mirror (a : ℕ) : ∀ b : ℕ, Nat.choose (a + b) a = Nat.choose (a + b) b := by
  induction a with
  | zero => intro b; rw [Nat.zero_add, Nat.choose_zero_right, choose_self_C]
  | succ a iha =>
      intro b
      induction b with
      | zero => rw [Nat.add_zero, choose_self_C, Nat.choose_zero_right]
      | succ b ihb =>
          have h1 := iha (b + 1)
          have h2 := ihb
          rw [show a + (b + 1) = a + b + 1 by omega] at h1
          rw [show a + 1 + b = a + b + 1 by omega] at h2
          rw [show a + 1 + (b + 1) = (a + b + 1) + 1 by omega, Nat.choose_succ_succ' (a + b + 1) a,
            Nat.choose_succ_succ' (a + b + 1) b, h1, h2, Nat.add_comm]

/-- `C(2n, k) = C(2n, 2n − k)`, written without subtraction -/
theorem row_mirror (n k j : ℕ) (h : k + j = 2 * n) : Nat.choose (2 * n) k = Nat.choose (2 * n) j := by
  rw [← h]; exact mirror k j

/-! ## A3. PRIME DEPTH -/

/-- A prime depth parts every inside box into `p` equal masses: `p ∣ C(p, k)` for `0 < k < p`. -/
theorem prime_parts {p k : ℕ} (hp : Nat.Prime p) (hk0 : 0 < k) (hkp : k < p) :
    p ∣ Nat.choose p k := by
  obtain ⟨m, rfl⟩ : ∃ m, p = m + 1 := ⟨p - 1, by have := hp.two_le; omega⟩
  obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
  have h : m + 1 ∣ Nat.choose (m + 1) (j + 1) * (j + 1) :=
    ⟨Nat.choose m j, (Nat.add_one_mul_choose_eq m j).symm⟩
  rcases prime_dvd_mul_C hp h with h | h
  · exact h
  · exact absurd (Nat.le_of_dvd (by omega) h) (by omega)

/-- Below a prime factor `q` of `m + 1`, no box of row `m` is parted by `q`. -/
theorem not_dvd_below {q m : ℕ} (hq : Nat.Prime q) (hqm : q ∣ m + 1) :
    ∀ i, i < q → ¬ q ∣ Nat.choose m i
  | 0, _, h => by
      rw [Nat.choose_zero_right] at h
      exact absurd (Nat.le_of_dvd Nat.one_pos h) (by have := hq.two_le; omega)
  | i + 1, hi, h => by
      have hqle : q ≤ m + 1 := Nat.le_of_dvd (by omega) hqm
      have hstep : Nat.choose m (i + 1) * (i + 1) = Nat.choose m i * (m - i) :=
        Nat.choose_succ_right_eq m i
      have h' : q ∣ Nat.choose m i * (m - i) := by
        rw [← hstep]; exact Nat.dvd_trans h (Nat.dvd_mul_right _ _)
      rcases prime_dvd_mul_C hq h' with h'' | h''
      · exact not_dvd_below hq hqm i (by omega) h''
      · have e : m + 1 = (m - i) + (i + 1) := by omega
        rw [e] at hqm
        have : q ∣ i + 1 := (Nat.dvd_add_right h'').mp hqm
        exact absurd (Nat.le_of_dvd (by omega) this) (by omega)

/-- THE CONVERSE. A depth `n ≥ 2` that parts every inside box into `n` equal masses is prime:
otherwise its least divisor `q < n` leaves box `q` unparted. -/
theorem prime_of_inside_parts {n : ℕ} (hn : 2 ≤ n)
    (h : ∀ k, 0 < k → k < n → n ∣ Nat.choose n k) : Nat.Prime n := by
  have hq := ld_prime n hn
  have hqd := ld_dvd n hn
  have hq2 := ld_two_le n hn
  have hqle : ld n hn ≤ n := Nat.le_of_dvd (by omega) hqd
  match Nat.decEq (ld n hn) n with
  | isTrue he => exact he ▸ hq
  | isFalse hne =>
      have hlt : ld n hn < n := Nat.lt_of_le_of_ne hqle hne
      obtain ⟨m, hm⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
      obtain ⟨j, hj⟩ : ∃ j, ld n hn = j + 1 := ⟨ld n hn - 1, by omega⟩
      have hdiv := h (ld n hn) (by omega) hlt
      rw [hj, hm] at hdiv
      obtain ⟨c, hc⟩ := hdiv
      have key : (m + 1) * Nat.choose m j = (m + 1) * (c * (j + 1)) := by
        rw [Nat.add_one_mul_choose_eq, hc, Nat.mul_assoc]
      have hcj : Nat.choose m j = c * (j + 1) := Nat.eq_of_mul_eq_mul_left (by omega) key
      have hdvd : ld n hn ∣ Nat.choose m j := hj ▸ ⟨c, by rw [hcj, Nat.mul_comm]⟩
      exact absurd hdvd (not_dvd_below hq (hm ▸ hqd) j (by omega))

theorem prime_iff_inside_parts {n : ℕ} (hn : 2 ≤ n) :
    Nat.Prime n ↔ ∀ k, 0 < k → k < n → n ∣ Nat.choose n k :=
  ⟨fun hp _ hk0 hkn => prime_parts hp hk0 hkn, prime_of_inside_parts hn⟩

/-! ## The prime reading -/

/-- the reading: `1` when the count of `k` units is an atom, else `0`, computed by the test
`isPrimeBool`, an evaluator of `EntropyNat.Atom` (`EntropyNat.pr_eq_one_iff_atom`) -/
def pr (k : ℕ) : ℤ := if isPrimeBool k = true then 1 else 0

theorem pr_eq_one_iff (k : ℕ) : pr k = 1 ↔ Nat.Prime k := by
  rw [← isPrimeBool_eq_true_iff]
  unfold pr
  cases isPrimeBool k <;> decide

theorem pr_cases (k : ℕ) : pr k = 0 ∨ pr k = 1 := by
  unfold pr; cases isPrimeBool k <;> decide

theorem pr_mul_self (k : ℕ) : pr k * pr k = pr k := by
  rcases pr_cases k with h | h <;> rw [h] <;> rfl

/-- a length `k ≥ 2` is prime exactly when it is its own least divisor -/
theorem prime_iff_own_ld {k : ℕ} (hk : 2 ≤ k) : Nat.Prime k ↔ ld k hk = k := by
  constructor
  · intro hp
    rcases Nat.Prime.eq_one_or_self_of_dvd hp _ (ld_dvd k hk) with h | h
    · have := ld_two_le k hk; omega
    · exact h
  · intro h; exact h ▸ ld_prime k hk

/-! ## The cuts of a ticket -/

/-- the cuts `(a, b), (a + 1, b − 1), …, (a + b − 1, 1)` -/
def cutsFrom : ℕ → ℕ → List (ℕ × ℕ)
  | _, 0 => []
  | a, b + 1 => (a, b + 1) :: cutsFrom (a + 1) b

/-- the cuts of a ticket of length `m`: `(1, m − 1), …, (m − 1, 1)` -/
def cuts (m : ℕ) : List (ℕ × ℕ) := cutsFrom 1 (m - 1)

theorem mem_cutsFrom : ∀ (b a : ℕ) (c : ℕ × ℕ),
    c ∈ cutsFrom a b ↔ a ≤ c.1 ∧ 1 ≤ c.2 ∧ c.1 + c.2 = a + b
  | 0, a, c => by
      simp only [cutsFrom, List.not_mem_nil, false_iff]
      rintro ⟨h1, h2, h3⟩; omega
  | b + 1, a, (x, y) => by
      simp only [cutsFrom, List.mem_cons, Prod.mk.injEq, mem_cutsFrom b (a + 1)]
      constructor
      · rintro (⟨h1, h2⟩ | ⟨h1, h2, h3⟩)
        · exact ⟨by omega, by omega, by omega⟩
        · exact ⟨by omega, h2, by omega⟩
      · rintro ⟨h1, h2, h3⟩
        match Nat.decEq x a with
        | isTrue hx => exact Or.inl ⟨hx, by omega⟩
        | isFalse hx => exact Or.inr ⟨by omega, h2, by omega⟩

theorem mem_cuts (m : ℕ) (c : ℕ × ℕ) : c ∈ cuts m ↔ 1 ≤ c.1 ∧ 1 ≤ c.2 ∧ c.1 + c.2 = m := by
  unfold cuts; rw [mem_cutsFrom]
  constructor
  · rintro ⟨h1, h2, h3⟩; exact ⟨h1, h2, by omega⟩
  · rintro ⟨h1, h2, h3⟩; exact ⟨h1, h2, by omega⟩

theorem cnt_cutsFrom : ∀ (b a : ℕ), (cnt (cutsFrom a b) : ℤ) = b
  | 0, _ => rfl
  | b + 1, a => by
      show 1 + cnt (cutsFrom (a + 1) b) = ((b + 1 : ℕ) : ℤ)
      rw [cnt_cutsFrom b (a + 1)]; push_cast; ring

theorem cnt_cuts (m : ℕ) : (cnt (cuts m) : ℤ) = ((m - 1 : ℕ) : ℤ) := cnt_cutsFrom _ _

theorem cutsFrom_succ_left : ∀ (b a : ℕ),
    cutsFrom (a + 1) b = (cutsFrom a b).map (fun c => (c.1 + 1, c.2))
  | 0, _ => rfl
  | b + 1, a => by
      simp only [cutsFrom, List.map_cons, cutsFrom_succ_left b (a + 1)]

theorem cutsFrom_snoc : ∀ (b a : ℕ),
    cutsFrom a (b + 1) = (cutsFrom a b).map (fun c => (c.1, c.2 + 1)) ++ [(a + b, 1)]
  | 0, a => by simp [cutsFrom]
  | b + 1, a => by
      rw [show cutsFrom a (b + 1 + 1) = (a, b + 1 + 1) :: cutsFrom (a + 1) (b + 1) from rfl,
        cutsFrom_snoc b (a + 1)]
      simp only [cutsFrom, List.map_cons, List.cons_append]
      rw [show a + 1 + b = a + (b + 1) by omega]

/-- A2 on the cuts: the mirror of the list of cuts is the list read from the other end. -/
theorem cuts_swap : ∀ b : ℕ, (cutsFrom 1 b).map Prod.swap = (cutsFrom 1 b).reverse
  | 0 => rfl
  | b + 1 => by
      rw [show (cutsFrom 1 (b + 1)).reverse = ((1, b + 1) :: cutsFrom (1 + 1) b).reverse from rfl,
        cutsFrom_snoc b 1, cutsFrom_succ_left b 1]
      rw [List.reverse_cons, List.map_append, List.map_map, ← List.map_reverse, ← cuts_swap b,
        List.map_map]
      simp only [List.map_cons, List.map_nil, Prod.swap, Function.comp_def]
      rw [show 1 + b = b + 1 by omega]

/-- the first reading: is the first part's length prime -/
def f (c : ℕ × ℕ) : ℤ := pr c.1
/-- the mirror reading: is the second part's length prime -/
def g (c : ℕ × ℕ) : ℤ := pr c.2

/-- A2: the total of `f` over the cuts equals the total of `g` -/
theorem sum_g_eq_sum_f (m : ℕ) : sum g (cuts m) = sum f (cuts m) := by
  have h : sum g (cuts m) = sum f ((cuts m).map Prod.swap) := by
    rw [sum_map]; rfl
  rw [h]; unfold cuts; rw [cuts_swap, sum_reverse]

/-- A2: `f · g` is symmetric under the mirror -/
theorem fg_swap (c : ℕ × ℕ) : f c.swap * g c.swap = f c * g c := Int.mul_comm _ _

/-! ## A4. THE COUNT OF GOOD CUTS AS A COVARIANCE -/

/-- `r`: the cuts with both lengths prime (each unordered pair twice unless `a = b`) -/
def r (m : ℕ) : ℤ := sum (fun c => f c * g c) (cuts m)
/-- `π`: the cuts whose first length is prime -/
def piC (m : ℕ) : ℤ := sum f (cuts m)

/-- `cov f g cuts = cnt · r − π · π` -/
theorem good_cuts_cov (m : ℕ) : cov f g (cuts m) = cnt (cuts m) * r m - piC m * piC m := by
  unfold cov r piC; rw [sum_g_eq_sum_f]

theorem fg_eq_one_iff (c : ℕ × ℕ) : f c * g c = 1 ↔ Nat.Prime c.1 ∧ Nat.Prime c.2 := by
  unfold f g
  rw [← pr_eq_one_iff, ← pr_eq_one_iff]
  rcases pr_cases c.1 with h1 | h1 <;> rcases pr_cases c.2 with h2 | h2 <;> rw [h1, h2] <;> decide

theorem fg_cases (c : ℕ × ℕ) : f c * g c = 0 ∨ f c * g c = 1 := by
  unfold f g
  rcases pr_cases c.1 with h1 | h1 <;> rcases pr_cases c.2 with h2 | h2 <;> rw [h1, h2] <;> decide

theorem sum_fg_nonneg : ∀ L : List (ℕ × ℕ), 0 ≤ sum (fun c => f c * g c) L
  | [] => le_refl _
  | x :: L => by
      show 0 ≤ f x * g x + sum (fun c => f c * g c) L
      have := sum_fg_nonneg L
      rcases fg_cases x with h | h <;> rw [h] <;> omega

/-- the count is positive exactly when some cut has both lengths prime -/
theorem pos_sum_iff : ∀ L : List (ℕ × ℕ),
    0 < sum (fun c => f c * g c) L ↔ ∃ c ∈ L, Nat.Prime c.1 ∧ Nat.Prime c.2
  | [] => by simp [sum]
  | x :: L => by
      show 0 < f x * g x + sum (fun c => f c * g c) L ↔ _
      have ih := pos_sum_iff L
      have hn := sum_fg_nonneg L
      simp only [List.mem_cons, exists_eq_or_imp]
      rw [← fg_eq_one_iff, ← ih]
      rcases fg_cases x with h | h <;> rw [h]
      · rw [Int.zero_add]
        exact ⟨Or.inr, fun h' => h'.elim (fun e => absurd e (by decide)) id⟩
      · exact ⟨fun _ => Or.inl rfl, fun _ => by omega⟩

theorem pos_r_iff_good_cut (m : ℕ) : 0 < r m ↔ ∃ c ∈ cuts m, Nat.Prime c.1 ∧ Nat.Prime c.2 :=
  pos_sum_iff (cuts m)

theorem sum_fg_zero_of : ∀ L : List (ℕ × ℕ), (∀ c ∈ L, ¬ (Nat.Prime c.1 ∧ Nat.Prime c.2)) →
    sum (fun c => f c * g c) L = 0
  | [], _ => rfl
  | x :: L, h => by
      show f x * g x + sum (fun c => f c * g c) L = 0
      rw [sum_fg_zero_of L (fun c hc => h c (List.mem_cons_of_mem _ hc))]
      rcases fg_cases x with hx | hx
      · rw [hx]; rfl
      · exact absurd ((fg_eq_one_iff x).mp hx) (h x (List.mem_cons_self ..))

/-- no good cut: then `cov = −π²` -/
theorem no_good_cut_cov (m : ℕ) (none : ∀ c ∈ cuts m, ¬ (Nat.Prime c.1 ∧ Nat.Prime c.2)) :
    cov f g (cuts m) = -(piC m * piC m) := by
  rw [good_cuts_cov]
  have : r m = 0 := sum_fg_zero_of _ none
  rw [this]; ring

/-- the good cuts of length `m` are the pairs of primes adding to `m` -/
theorem good_cut_iff_pair (m : ℕ) :
    (∃ c ∈ cuts m, Nat.Prime c.1 ∧ Nat.Prime c.2) ↔
      ∃ a b, Nat.Prime a ∧ Nat.Prime b ∧ a + b = m := by
  constructor
  · rintro ⟨c, hc, h1, h2⟩
    exact ⟨c.1, c.2, h1, h2, ((mem_cuts m c).mp hc).2.2⟩
  · rintro ⟨a, b, ha, hb, hab⟩
    refine ⟨(a, b), (mem_cuts m (a, b)).mpr ⟨?_, ?_, hab⟩, ha, hb⟩
    · have := ha.two_le; show 1 ≤ a; omega
    · have := hb.two_le; show 1 ≤ b; omega

/-! ## A5. ODD LENGTH -/

theorem prime_three : Nat.Prime 3 := (isPrimeBool_eq_true_iff 3).mp rfl

/-- If every even length from 4 up has a good cut, every odd length from 7 up is three prime
lengths (cut off a ticket of length 3). The hypothesis is stated inline. -/
theorem odd_from_even (H : ∀ n, 2 ≤ n → 0 < r (2 * n)) (m : ℕ) (hm : 3 ≤ m) :
    ∃ a b c, Nat.Prime a ∧ Nat.Prime b ∧ Nat.Prime c ∧ a + b + c = 2 * m + 1 := by
  obtain ⟨a, b, ha, hb, hab⟩ := (good_cut_iff_pair _).mp ((pos_r_iff_good_cut _).mp (H (m - 1) (by omega)))
  exact ⟨a, b, 3, ha, hb, prime_three, by omega⟩

/-! ## Part B. B3: how far "no good cut" is from the budget law -/

/-- `d`: neither length prime -/
def d (c : ℕ × ℕ) : ℤ := (1 - f c) * (1 - g c)
/-- `D`: the cuts where neither length is prime -/
def D (m : ℕ) : ℤ := sum d (cuts m)

/-- one cut's books: `1 = f + g − f·g + d` -/
theorem unit_books (c : ℕ × ℕ) : 1 = f c + g c - f c * g c + d c := by unfold d; ring

theorem books_list : ∀ L : List (ℕ × ℕ),
    (cnt L : ℤ) + sum (fun c => f c * g c) L = sum f L + sum g L + sum d L
  | [] => by simp [cnt, sum]
  | x :: L => by
      show 1 + cnt L + (f x * g x + sum (fun c => f c * g c) L)
        = (f x + sum f L) + (g x + sum g L) + (d x + sum d L)
      have ih := eq_sub_of_add_eq (books_list L)
      have hx := unit_books x
      rw [ih, hx]; ring

/-- THE BOOKS OF THE CUTS. cuts + good = 2π + neither, exactly. -/
theorem count_books (m : ℕ) : cnt (cuts m) + r m = 2 * piC m + D m := by
  have h := books_list (cuts m)
  rw [sum_g_eq_sum_f] at h
  unfold r piC D; rw [h]; ring

/-- The covariance written by the count of neither-prime cuts. -/
theorem cov_by_neither (m : ℕ) :
    cov f g (cuts m) = cnt (cuts m) * (2 * piC m + D m - cnt (cuts m)) - piC m * piC m := by
  rw [good_cuts_cov, eq_sub_of_add_eq' (count_books m)]

/-- the mirror reading is what the budget `1` leaves of `f`, less the neither-prime cuts, plus
the good cuts: `g = (1 − f) − d + f·g`, on every cut -/
theorem budget_gap (c : ℕ × ℕ) : g c = (1 - f c) - d c + f c * g c := by unfold d; ring

theorem sum_ff : ∀ L : List (ℕ × ℕ), sum (fun c => f c * f c) L = sum f L
  | [] => rfl
  | x :: L => by
      show f x * f x + sum (fun c => f c * f c) L = f x + sum f L
      rw [sum_ff L]; unfold f; rw [pr_mul_self]

/-- THE BUDGET LAW AND ITS GAP. `cov f g = − var f + π · D + (cnt · r − π · r)` on the cuts:
the budget law's `− var f`, the neither-prime cuts carried as `π · D`, the good cuts as the last
term. -/
theorem cov_budget_split (m : ℕ) :
    cov f g (cuts m) = -var f (cuts m) + piC m * D m
      + (cnt (cuts m) * r m - piC m * r m) := by
  have hb := count_books m
  have hv : var f (cuts m) = cnt (cuts m) * piC m - piC m * piC m := by
    unfold var cov piC; rw [sum_ff]
  rw [good_cuts_cov, hv]
  have hD : D m = cnt (cuts m) + r m - 2 * piC m := eq_sub_of_add_eq' hb.symm
  rw [hD]; ring

/-! ## Part B. B1: the good cut read box by box from row `p + q` -/

/-- row `p + q`, box `k + 1`: row `q`'s box plus what the inside of row `p` brings -/
theorem row_join_first (p q k : ℕ) :
    Nat.choose (p + q) (k + 1)
      = Nat.choose q (k + 1) + conv (fun j => Nat.choose p (j + 1)) (Nat.choose q) k := by
  rw [row_join]
  show Nat.choose p 0 * Nat.choose q (k + 1) + _ = _
  rw [Nat.choose_zero_right, Nat.one_mul]

theorem conv_dvd (d : ℕ) (b : ℕ → ℕ) : ∀ (k : ℕ) (a : ℕ → ℕ), (∀ j, j ≤ k → d ∣ a j) →
    d ∣ conv a b k
  | 0, a, h => Nat.dvd_trans (h 0 (Nat.le_refl 0)) (Nat.dvd_mul_right _ _)
  | k + 1, a, h => by
      show d ∣ a 0 * b (k + 1) + conv (fun j => a (j + 1)) b k
      exact Nat.dvd_add (Nat.dvd_trans (h 0 (Nat.zero_le _)) (Nat.dvd_mul_right _ _))
        (conv_dvd d b k _ (fun j hj => h (j + 1) (by omega)))

theorem conv_last : ∀ (k : ℕ) (a b : ℕ → ℕ),
    conv a b (k + 1) = conv a (fun i => b (i + 1)) k + a (k + 1) * b 0
  | 0, a, b => by simp only [conv]
  | k + 1, a, b => by
      show a 0 * b (k + 1 + 1) + conv (fun j => a (j + 1)) b (k + 1) = _
      rw [conv_last k (fun j => a (j + 1)) b]
      show _ = a 0 * b (k + 1 + 1) + conv (fun j => a (j + 1)) (fun i => b (i + 1)) k + _
      ring

theorem conv_dvd_iff (d : ℕ) (a b : ℕ → ℕ) (k : ℕ) (below : ∀ j, j < k → d ∣ a j) :
    d ∣ conv a b k ↔ d ∣ a k * b 0 := by
  cases k with
  | zero => exact Iff.rfl
  | succ k =>
      rw [conv_last]
      exact Nat.dvd_add_right (conv_dvd d _ k a (fun j hj => below j (by omega)))

/-- With the inside boxes of row `p` below `k + 1` parted by `p`, row `p + q` minus row `q` at box
`k + 1` is parted by `p` exactly when box `k + 1` of row `p` is. -/
theorem part_read_from_row (p q k : ℕ) (below : ∀ j, j < k → p ∣ Nat.choose p (j + 1)) :
    p ∣ conv (fun j => Nat.choose p (j + 1)) (Nat.choose q) k ↔ p ∣ Nat.choose p (k + 1) := by
  rw [conv_dvd_iff p _ _ k below, Nat.choose_zero_right, Nat.mul_one]

/-- A part `p ≥ 2` of a cut `p + q` is prime exactly when, at every box `k + 1 < p`, row `p + q`
less row `q` (the term `conv … k` of `row_join_first`) is parted by `p`. -/
theorem prime_part_iff_row (p q : ℕ) (hp : 2 ≤ p) :
    Nat.Prime p ↔
      ∀ k, k + 1 < p → p ∣ conv (fun j => Nat.choose p (j + 1)) (Nat.choose q) k := by
  constructor
  · intro hpr k hk
    exact (part_read_from_row p q k (fun j hj => prime_parts hpr (by omega) (by omega))).mpr
      (prime_parts hpr (by omega) hk)
  · intro H
    have all : ∀ k, k + 1 < p → ∀ j, j ≤ k → p ∣ Nat.choose p (j + 1) := by
      intro k
      induction k with
      | zero => intro hk j hj
                have hj0 : j = 0 := by omega
                subst hj0
                exact (part_read_from_row p q 0 (fun _ h => absurd h (by omega))).mp (H 0 hk)
      | succ k ih => intro hk j hj
                     rcases Nat.lt_or_ge j (k + 1) with hlt | hge
                     · exact ih (by omega) j (by omega)
                     · have hj : j = k + 1 := by omega
                       subst hj
                       exact (part_read_from_row p q (k + 1)
                         (fun i hi => ih (by omega) i (by omega))).mp (H (k + 1) hk)
    refine prime_of_inside_parts hp (fun k hk0 hkp => ?_)
    obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
    exact all j hkp j (Nat.le_refl j)

/-- A cut `(a, b)` with both parts at least 2 is good exactly when row `a + b` carries both
readings: less row `b` parted by `a` below box `a`, and less row `a` parted by `b` below box `b`. -/
theorem good_cut_iff_row (a b : ℕ) (ha : 2 ≤ a) (hb : 2 ≤ b) :
    (Nat.Prime a ∧ Nat.Prime b) ↔
      (∀ k, k + 1 < a → a ∣ conv (fun j => Nat.choose a (j + 1)) (Nat.choose b) k) ∧
      (∀ k, k + 1 < b → b ∣ conv (fun j => Nat.choose b (j + 1)) (Nat.choose a) k) := by
  rw [prime_part_iff_row a b ha, prime_part_iff_row b a hb]

/-! ## Part B. B2: the centre box -/

/-- A prime `q` with `n < q ≤ 2n` parts the centre box `C(2n, n)`: B1 at box `n`, where the
mirror row `2n − q` is empty. -/
theorem centre_holds_upper_prime (n q p : ℕ) (hq : Nat.Prime q) (hsum : q + p = 2 * n)
    (hn : n < q) : q ∣ Nat.choose (2 * n) n := by
  obtain ⟨k, rfl⟩ : ∃ k, n = k + 1 := ⟨n - 1, by omega⟩
  rw [← hsum, row_join_first, Nat.choose_eq_zero_of_lt (by omega : p < k + 1), Nat.zero_add]
  exact (prime_part_iff_row q p hq.two_le).mp hq k hn

/-! ## Part B. B4: the two rotations together, at box `p` -/

theorem conv_mul_dvd (d e : ℕ) : ∀ (k : ℕ) (a b : ℕ → ℕ), (∀ j, j ≤ k → d ∣ a j) →
    (∀ i, i ≤ k → e ∣ b i) → d * e ∣ conv a b k
  | 0, a, b, ha, hb => Nat.mul_dvd_mul (ha 0 (Nat.le_refl 0)) (hb 0 (Nat.le_refl 0))
  | k + 1, a, b, ha, hb => by
      show d * e ∣ a 0 * b (k + 1) + conv (fun j => a (j + 1)) b k
      exact Nat.dvd_add (Nat.mul_dvd_mul (ha 0 (Nat.zero_le _)) (hb (k + 1) (Nat.le_refl _)))
        (conv_mul_dvd d e k _ b (fun j hj => ha (j + 1) (by omega)) (fun i hi => hb i (by omega)))

/-- For a cut `p + q` with both parts prime and `p ≤ q`, box `p` of row `p + q` is row `q`'s box
`p`, plus one, plus full orbits of `p · q`: the inside boxes of both rows are parted together. -/
theorem rotation_box (p q : ℕ) (hp : Nat.Prime p) (hq : Nat.Prime q) (hpq : p ≤ q) :
    ∃ M, Nat.choose (p + q) p = Nat.choose q p + 1 + p * q * M := by
  obtain ⟨k, rfl⟩ : ∃ k, p = k + 2 := ⟨p - 2, by have := hp.two_le; omega⟩
  have hrow := row_join_first (k + 2) q (k + 1)
  rw [conv_last] at hrow
  have hpp : Nat.choose (k + 2) (k + 1 + 1) = 1 := choose_self_C _
  rw [hpp, Nat.choose_zero_right, Nat.one_mul] at hrow
  obtain ⟨M, hM⟩ := conv_mul_dvd (k + 2) q k (fun j => Nat.choose (k + 2) (j + 1))
    (fun i => Nat.choose q (i + 1))
    (fun j hj => prime_parts hp (by omega) (by omega))
    (fun i hi => prime_parts hq (by omega) (by omega))
  refine ⟨M, ?_⟩
  show Nat.choose (k + 2 + q) (k + 1 + 1) = Nat.choose q (k + 1 + 1) + 1 + (k + 2) * q * M
  rw [hrow, hM]; ring

/-! ## Part B. B6: the step `m → m + 2` (and `m → m + 1`), the swap next to the cut -/

/-- the cuts of `b + 3` are the cuts of `b + 1` with the second part grown by two, and two new
cuts at the end -/
theorem cutsFrom_two (b : ℕ) : cutsFrom 1 (b + 2)
    = (cutsFrom 1 b).map (fun c => (c.1, c.2 + 2)) ++ [(b + 1, 2), (b + 2, 1)] := by
  rw [cutsFrom_snoc (b + 1) 1, cutsFrom_snoc b 1, List.map_append, List.map_map]
  simp only [List.map_cons, List.map_nil, List.append_assoc, List.cons_append, List.nil_append]
  rw [show 1 + (b + 1) = b + 2 by omega, show 1 + b = b + 1 by omega]
  rfl

theorem sum_step_two (h : ℕ × ℕ → ℤ) (b : ℕ) :
    sum h (cuts (b + 3))
      = sum (fun c => h (c.1, c.2 + 2)) (cuts (b + 1)) + h (b + 1, 2) + h (b + 2, 1) := by
  show sum h (cutsFrom 1 (b + 2)) = sum (fun c => h (c.1, c.2 + 2)) (cutsFrom 1 b) + _ + _
  rw [cutsFrom_two, sum_append, sum_map]
  show _ + (h (b + 1, 2) + (h (b + 2, 1) + 0)) = _
  ring

theorem sum_step_one (h : ℕ × ℕ → ℤ) (b : ℕ) :
    sum h (cuts (b + 2)) = sum (fun c => h (c.1, c.2 + 1)) (cuts (b + 1)) + h (b + 1, 1) := by
  show sum h (cutsFrom 1 (b + 1)) = sum (fun c => h (c.1, c.2 + 1)) (cutsFrom 1 b) + _
  rw [cutsFrom_snoc b 1, sum_append, sum_map, show 1 + b = b + 1 by omega]
  show _ + (h (b + 1, 1) + 0) = _
  ring

theorem pr_one : pr 1 = 0 := rfl
theorem pr_two : pr 2 = 1 := rfl

/-- THE STEP BY TWO. `r(m + 2) = r(m) + Σ_{cuts of m} f · (pr(b + 2) − pr(b)) + pr(m)`: the
good cuts of `m + 2` are those of `m`, plus the change carried by the second parts that grow by
two, plus the new cut `(m, 2)` (good exactly when `m` is prime). Here `m = b + 1`. -/
theorem r_step_two (b : ℕ) :
    r (b + 3) = r (b + 1) + sum (fun c => f c * (pr (c.2 + 2) - pr c.2)) (cuts (b + 1))
      + pr (b + 1) := by
  unfold r
  rw [sum_step_two]
  have hs : sum (fun c => f (c.1, c.2 + 2) * g (c.1, c.2 + 2)) (cuts (b + 1))
      = sum (fun c => f c * g c) (cuts (b + 1))
        + sum (fun c => f c * (pr (c.2 + 2) - pr c.2)) (cuts (b + 1)) := by
    rw [← sum_add]
    have : (fun c : ℕ × ℕ => f (c.1, c.2 + 2) * g (c.1, c.2 + 2))
        = fun c => f c * g c + f c * (pr (c.2 + 2) - pr c.2) := by
      funext c; unfold f g; ring
    rw [this]
  rw [hs]
  have h2 : f (b + 1, 2) * g (b + 1, 2) = pr (b + 1) := by
    show pr (b + 1) * pr 2 = pr (b + 1); rw [pr_two, Int.mul_one]
  have h1 : f (b + 2, 1) * g (b + 2, 1) = 0 := by
    show pr (b + 2) * pr 1 = 0; rw [pr_one, Int.mul_zero]
  rw [h2, h1]; ring

/-- THE STEP BY ONE (the odd case): `r(m + 1) = r(m) + Σ_{cuts of m} f · (pr(b + 1) − pr(b))`;
the new cut `(m, 1)` is never good. Here `m = b + 1`. -/
theorem r_step_one (b : ℕ) :
    r (b + 2) = r (b + 1) + sum (fun c => f c * (pr (c.2 + 1) - pr c.2)) (cuts (b + 1)) := by
  unfold r
  rw [sum_step_one]
  have hs : sum (fun c => f (c.1, c.2 + 1) * g (c.1, c.2 + 1)) (cuts (b + 1))
      = sum (fun c => f c * g c) (cuts (b + 1))
        + sum (fun c => f c * (pr (c.2 + 1) - pr c.2)) (cuts (b + 1)) := by
    rw [← sum_add]
    have : (fun c : ℕ × ℕ => f (c.1, c.2 + 1) * g (c.1, c.2 + 1))
        = fun c => f c * g c + f c * (pr (c.2 + 1) - pr c.2) := by
      funext c; unfold f g; ring
    rw [this]
  rw [hs]
  have h1 : f (b + 1, 1) * g (b + 1, 1) = 0 := by
    show pr (b + 1) * pr 1 = 0; rw [pr_one, Int.mul_zero]
  rw [h1]; ring

/-- THE STEP AS A JOIN (the scale law across the step). The cuts of `b + 3` are the grown cuts
of `b + 1` (`t`) joined with the two new cuts (`u`); `cov_append` gives the whole's covariance
from the parts' and ONE extra term, the product of the two relative drifts of `f` and `g`. -/
theorem cov_step_two (b : ℕ) :
    let t := (cuts (b + 1)).map (fun c => (c.1, c.2 + 2))
    let u : List (ℕ × ℕ) := [(b + 1, 2), (b + 2, 1)]
    cnt t * cnt u * cov f g (cuts (b + 3))
      = (cnt t + cnt u) * (cnt u * cov f g t + cnt t * cov f g u)
        + (cnt t * sum f u - cnt u * sum f t) * (cnt t * sum g u - cnt u * sum g t) := by
  intro t u
  rw [show cuts (b + 3) = t ++ u from cutsFrom_two b]
  exact cov_append f g t u

/-- the grown part of the step: `f` unchanged, the mirror read two further on -/
theorem cov_grown (b : ℕ) :
    cov f g ((cuts (b + 1)).map (fun c => (c.1, c.2 + 2)))
      = cov f (fun c => pr (c.2 + 2)) (cuts (b + 1)) := cov_map f g _ _

/-- row `m + 2` is row `m` joined with row `2` -/
theorem row_step_two (m k : ℕ) :
    Nat.choose (m + 2) (k + 2) = Nat.choose m (k + 2) + 2 * Nat.choose m (k + 1) + Nat.choose m k := by
  rw [show m + 2 = (m + 1) + 1 from rfl, Nat.choose_succ_succ' (m + 1) (k + 1),
    Nat.choose_succ_succ' m k, show k + 2 = (k + 1) + 1 from rfl, Nat.choose_succ_succ' m (k + 1)]
  ring

end TicketCuts
end InformationTheory
