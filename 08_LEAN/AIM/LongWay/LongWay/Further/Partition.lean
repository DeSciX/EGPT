-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Common.TwoReadings

/-!
# Any population, two readings, any partition, down to one unit

A population is a list `L` of units of any type, read twice into any commutative ring (as in
`TwoReadings`). Conditional additivity of `cov` over a join (`TwoReadings.cov_append`) holds at
every partition, so it is carried through the halves of a population of `2^t` units down to a
budget of one unit, the carried term one exact product per join. Nothing is divided.

## Main statements
* (P1) `Partition.cov_const_left`, `cov_const_right`, `cov_single`: a constant reading carries
  nothing; a population of one unit carries nothing.
* (P2) `Partition.cov_halves`: two parts of equal count,
  `cov (t ++ u) = 2·(cov t + cov u) + (Σf t − Σf u)·(Σg t − Σg u)`, in any commutative ring;
  `cov_append_cross`: any two parts, the join's cross term written out with nothing divided.
* (P3) `Partition.between`, `cov_eq_between`: for `2^t` units, `cov f g L = between t f g L`,
  one term per join, weighed by `2` per level; `halfGaps`, `cov_zero_of_even_left/right`: if one
  reading has equal totals in the two halves at every join, the covariance is zero.
* (P6) `Partition.var_eq_between`, `between_self_succ`: the variance is the same recursion, each
  join's term a square `(Σg left − Σg right)²`.
* (P4) `Partition.cov_sum_left`, `cov_sum_right`, `cov_sum_both`: a family of readings.
* (P5) `Partition.rep`, `cnt_rep`, `sum_rep`, `cov_rep`, `length_rep`, `rep_nil`, `rep_snoc`: a
  population joined `r` times.

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Partition

open TwoReadings

variable {R : Type} [CommRing R] {α ι κ : Type}

/-! ## (P1) A constant reading carries nothing -/

/-- (P1) a reading constant over the population has zero covariance with any reading -/
theorem cov_const_left (f g : α → R) (c : R) (L : List α) (h : ∀ x ∈ L, f x = c) :
    cov f g L = 0 := by
  have e1 : sum f L = sum (fun _ => c) L := sum_congr_mem f _ L h
  have e2 : sum (fun x => f x * g x) L = sum (fun x => c * g x) L :=
    sum_congr_mem _ _ L (fun x hx => by show f x * g x = c * g x; rw [h x hx])
  simp only [cov]
  rw [e1, e2, sum_const, sum_mul_left]; ring

/-- (P1) the mirrored form -/
theorem cov_const_right (f g : α → R) (c : R) (L : List α) (h : ∀ x ∈ L, g x = c) :
    cov f g L = 0 := by
  rw [cov_symm]; exact cov_const_left g f c L h

/-- (P1) a population of one unit carries no covariance -/
theorem cov_single (f g : α → R) (x : α) : cov f g [x] = 0 := by
  show (1 + 0) * (f x * g x + 0) - (f x + 0) * (g x + 0) = 0; ring

theorem cov_length_one (f g : α → R) : ∀ L : List α, L.length = 1 → cov f g L = 0
  | [], h => absurd h (Nat.succ_ne_zero 0).symm
  | [x], _ => cov_single f g x
  | _ :: _ :: _, h => absurd (Nat.succ.inj h) (Nat.succ_ne_zero _)

/-! ## (P2) Equal halves -/

/-- (P2) EQUAL HALVES, in any commutative ring, nothing divided: one term per join, the product
of the two readings' relative totals across the cut. -/
theorem cov_halves (f g : α → R) (t u : List α) (h : (cnt t : R) = cnt u) :
    cov f g (t ++ u)
      = 2 * (cov f g t + cov f g u) + (sum f t - sum f u) * (sum g t - sum g u) := by
  simp only [cov, cnt_append, sum_append]; rw [h]; ring

/-- (P2) ANY TWO PARTS, nothing divided: the whole's covariance is the parts' plus the join's
cross term. -/
theorem cov_append_cross (f g : α → R) (t u : List α) :
    cov f g (t ++ u)
      = cov f g t + cov f g u
        + (cnt t * sum (fun x => f x * g x) u + cnt u * sum (fun x => f x * g x) t
          - sum f t * sum g u - sum f u * sum g t) := by
  simp only [cov, cnt_append, sum_append]; ring

/-! ## (P3) Down to one unit -/

/-- THE BETWEEN TOTAL of `2^t` units cut by halves `t` times: at the top join the product of the
two readings' relative totals across the cut, and twice the between totals of the two halves. -/
def between : ℕ → (α → R) → (α → R) → List α → R
  | 0, _, _, _ => 0
  | t + 1, f, g, L =>
      2 * (between t f g (L.take (2 ^ t)) + between t f g (L.drop (2 ^ t)))
        + (sum f (L.take (2 ^ t)) - sum f (L.drop (2 ^ t)))
          * (sum g (L.take (2 ^ t)) - sum g (L.drop (2 ^ t)))

theorem length_take_half (t : ℕ) (L : List α) (hL : L.length = 2 ^ (t + 1)) :
    (L.take (2 ^ t)).length = 2 ^ t := by
  rw [List.length_take, hL, Nat.pow_succ, Nat.mul_two]
  exact Nat.min_eq_left (Nat.le_add_right _ _)

theorem length_drop_half (t : ℕ) (L : List α) (hL : L.length = 2 ^ (t + 1)) :
    (L.drop (2 ^ t)).length = 2 ^ t := by
  rw [List.length_drop, hL, Nat.pow_succ, Nat.mul_two, Nat.add_sub_cancel]

/-- (P3) DOWN TO ONE UNIT. For `2^t` units, the covariance is the between total. -/
theorem cov_eq_between (f g : α → R) :
    ∀ (t : ℕ) (L : List α), L.length = 2 ^ t → cov f g L = between t f g L
  | 0, L, h => by
      rw [cov_length_one f g L (h.trans (pow_zero 2))]; rfl
  | t + 1, L, h => by
      have lt := length_take_half t L h
      have ld := length_drop_half t L h
      have e := cov_halves f g (L.take (2 ^ t)) (L.drop (2 ^ t))
        (by rw [cnt_eq_length, cnt_eq_length, lt, ld])
      rw [List.take_append_drop] at e
      rw [between, e, cov_eq_between f g t _ lt, cov_eq_between f g t _ ld]

/-- the difference of a reading's totals across every join, listed (top join first) -/
def halfGaps : ℕ → (α → R) → List α → List R
  | 0, _, _ => []
  | t + 1, f, L => (sum f (L.take (2 ^ t)) - sum f (L.drop (2 ^ t)))
      :: (halfGaps t f (L.take (2 ^ t)) ++ halfGaps t f (L.drop (2 ^ t)))

theorem halfGaps_succ (t : ℕ) (f : α → R) (L : List α) :
    halfGaps (t + 1) f L = (sum f (L.take (2 ^ t)) - sum f (L.drop (2 ^ t)))
      :: (halfGaps t f (L.take (2 ^ t)) ++ halfGaps t f (L.drop (2 ^ t))) := rfl

theorem between_even_left (f g : α → R) :
    ∀ (t : ℕ) (L : List α), (∀ d ∈ halfGaps t f L, d = 0) → between t f g L = 0
  | 0, _, _ => rfl
  | t + 1, L, h => by
      rw [halfGaps_succ] at h
      have h0 := h _ (List.mem_cons_self ..)
      have h1 : ∀ d ∈ halfGaps t f (L.take (2 ^ t)), d = 0 :=
        fun d hd => h d (List.mem_cons_of_mem _ (List.mem_append_left _ hd))
      have h2 : ∀ d ∈ halfGaps t f (L.drop (2 ^ t)), d = 0 :=
        fun d hd => h d (List.mem_cons_of_mem _ (List.mem_append_right _ hd))
      rw [between, between_even_left f g t _ h1, between_even_left f g t _ h2, h0]; ring

theorem between_even_right (f g : α → R) :
    ∀ (t : ℕ) (L : List α), (∀ d ∈ halfGaps t g L, d = 0) → between t f g L = 0
  | 0, _, _ => rfl
  | t + 1, L, h => by
      rw [halfGaps_succ] at h
      have h0 := h _ (List.mem_cons_self ..)
      have h1 : ∀ d ∈ halfGaps t g (L.take (2 ^ t)), d = 0 :=
        fun d hd => h d (List.mem_cons_of_mem _ (List.mem_append_left _ hd))
      have h2 : ∀ d ∈ halfGaps t g (L.drop (2 ^ t)), d = 0 :=
        fun d hd => h d (List.mem_cons_of_mem _ (List.mem_append_right _ hd))
      rw [between, between_even_right f g t _ h1, between_even_right f g t _ h2, h0]; ring

/-- (P3) THE CARRY ZERO. If `f` has equal totals in the two halves at every join of `2^t`
units, it carries no covariance with any reading. -/
theorem cov_zero_of_even_left (f g : α → R) (t : ℕ) (L : List α) (hL : L.length = 2 ^ t)
    (even : ∀ d ∈ halfGaps t f L, d = 0) : cov f g L = 0 := by
  rw [cov_eq_between f g t L hL, between_even_left f g t L even]

/-- (P3) the same, when `g` has equal totals in the two halves at every join -/
theorem cov_zero_of_even_right (f g : α → R) (t : ℕ) (L : List α) (hL : L.length = 2 ^ t)
    (even : ∀ d ∈ halfGaps t g L, d = 0) : cov f g L = 0 := by
  rw [cov_eq_between f g t L hL, between_even_right f g t L even]

/-! ## (P6) Variance as squares -/

/-- (P6) for `2^t` units, the variance is the between total of the reading with itself -/
theorem var_eq_between (g : α → R) (t : ℕ) (L : List α) (hL : L.length = 2 ^ t) :
    var g L = between t g g L :=
  cov_eq_between g g t L hL

/-- (P6) each join's term of the variance is a square -/
theorem between_self_succ (g : α → R) (t : ℕ) (L : List α) :
    between (t + 1) g g L
      = 2 * (between t g g (L.take (2 ^ t)) + between t g g (L.drop (2 ^ t)))
        + (sum g (L.take (2 ^ t)) - sum g (L.drop (2 ^ t))) ^ 2 := by
  rw [between]; ring

/-! ## (P4) A family of readings -/

/-- (P4) covariance adds over a family of readings, on the left -/
theorem cov_sum_left (F : ι → α → R) (g : α → R) (L : List α) :
    ∀ I : List ι, cov (fun x => sum (fun i => F i x) I) g L = sum (fun i => cov (F i) g L) I
  | [] => cov_const_left _ g 0 L (fun _ _ => rfl)
  | i :: I => by
      show cov (fun x => F i x + sum (fun i => F i x) I) g L
        = cov (F i) g L + sum (fun i => cov (F i) g L) I
      rw [cov_add_left, cov_sum_left F g L I]

/-- (P4) on the right -/
theorem cov_sum_right (f : α → R) (G : κ → α → R) (L : List α) (J : List κ) :
    cov f (fun x => sum (fun j => G j x) J) L = sum (fun j => cov f (G j) L) J := by
  rw [cov_symm, cov_sum_left]
  exact sum_congr_mem _ _ J (fun j _ => cov_symm _ _ _)

/-- (P4) on both sides -/
theorem cov_sum_both (F : ι → α → R) (G : κ → α → R) (L : List α) (I : List ι) (J : List κ) :
    cov (fun x => sum (fun i => F i x) I) (fun x => sum (fun j => G j x) J) L
      = sum (fun i => sum (fun j => cov (F i) (G j) L) J) I := by
  rw [cov_sum_left]
  exact sum_congr_mem _ _ I (fun i _ => cov_sum_right (F i) G L J)

/-! ## (P5) Repetition -/

/-- a population joined `r` times end to end -/
def rep : ℕ → List α → List α
  | 0, _ => []
  | r + 1, L => L ++ rep r L

theorem length_rep : ∀ (r : ℕ) (L : List α), (rep r L).length = r * L.length
  | 0, _ => (Nat.zero_mul _).symm
  | r + 1, L => by
      show (L ++ rep r L).length = (r + 1) * L.length
      rw [List.length_append, length_rep r L, Nat.succ_mul, Nat.add_comm]

theorem rep_nil : ∀ r : ℕ, rep r ([] : List α) = []
  | 0 => rfl
  | r + 1 => by show [] ++ rep r ([] : List α) = []; rw [rep_nil r]; rfl

theorem rep_snoc (a : α) (q : List α) : ∀ r : ℕ, rep r (a :: q) ++ [a] = a :: rep r (q ++ [a])
  | 0 => rfl
  | r + 1 => by
      show a :: (q ++ rep r (a :: q)) ++ [a] = a :: ((q ++ [a]) ++ rep r (q ++ [a]))
      rw [List.cons_append, List.append_assoc, rep_snoc a q r, List.append_assoc]
      rfl

theorem cnt_rep : ∀ (r : ℕ) (L : List α), (cnt (rep r L) : R) = (r : R) * cnt L
  | 0, _ => by show (0 : R) = ((0 : ℕ) : R) * _; rw [Nat.cast_zero, zero_mul]
  | r + 1, L => by
      show (cnt (L ++ rep r L) : R) = _
      rw [cnt_append, cnt_rep r L, Nat.cast_succ]; ring

theorem sum_rep (f : α → R) : ∀ (r : ℕ) (L : List α), sum f (rep r L) = (r : R) * sum f L
  | 0, _ => by show (0 : R) = ((0 : ℕ) : R) * _; rw [Nat.cast_zero, zero_mul]
  | r + 1, L => by
      show sum f (L ++ rep r L) = _
      rw [sum_append, sum_rep f r L, Nat.cast_succ]; ring

/-- (P5) REPETITION. `r` copies of a population: the covariance scales by `r·r`. -/
theorem cov_rep (f g : α → R) (r : ℕ) (L : List α) :
    cov f g (rep r L) = (r : R) * r * cov f g L := by
  simp only [cov, cnt_rep, sum_rep]; ring

end Partition
end InformationTheory
