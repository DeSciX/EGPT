-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.ThermalJoin
public import LongWay.RH.BoardCovariance
public import LongWay.Common.Records

/-!
# Planck's law on a finite cavity, in whole numbers

The seven steps of the derivation of Planck's law, each as an exact whole-number statement on one
finite cavity: `N + 1` boxes, `M` units, the records of `N + M` flips with `M` heads.

(C1) THE COUNT is a listing: `(arrangements N M).length = C(N + M, M)` (`count_listing`).
(C2) THE ENTROPY is the count read under a cost `c` that adds on products (`entropy_read`), and
`c((N + M)!) = c(W) + c(N!) + c(M!)` (`entropy_factorials`).
(C3) THE STEP stands where the derivation uses Stirling's approximation and the derivative: one unit
changes the entropy by exactly `c(N + M + 1) − c(M + 1)` (`entropy_step`, `entropy_change`). The
ratio `(N + M)/M` is the exact step into the `M`-th unit (`ThermalJoin.planck_step` at `M − 1`); it
and the step out of it, `(N + M + 1)/(M + 1)`, differ cleared by exactly `N` (`cross_difference`).
(C4) THE STEP'S RATIO is a pair of whole numbers (`stepRatio`), the same number as the ratio of the
counts for every `N` and `M` (`step_same`). The equation `N + M + 1 = w (M + 1)` and the equation
`N = (w − 1)(M + 1)` are one equation in two forms (`loading_rule`, algebra). A step that is not a
whole number stays the pair; nothing is rounded.
(C5) `μ = hf` is a label: the energy of a mode is its label times its rides. Nothing is built for it;
it enters (C7) as a product.
(C6) THE DENSITY OF STATES is a count: the modes of a cubic cavity of side `L` are listed triples;
the shell at squared frequency `q` is a filter of that list, its count `r(q, L)`; the counts add up
to `L³` (`shell_books`) and the shell is symmetric under permuting the axes (`shell_symmetric`).
The continuum area `4πf²` is not a statement about `r` in this file; the count is the object.
(C7) THE LAW on the finite cavity is stated in `Further/OneBudget.lean`, from one budget shared by
all the modes: every occupancy there is read from the population of the cavity's arrangements.
The continuum form, with an area for the count and an integral for the sum, lives under
`Traditional/` (`Traditional.PlanckSphere.sphere_sum`).
No limit, no real number. No statement here uses `Classical.choice`.

## Main statements
* `PlanckLaw.count_listing`, `count_multichoose` — (C1).
* `PlanckLaw.entropy_read`, `entropy_factorials` — (C2).
* `PlanckLaw.count_step`, `entropy_step`, `entropy_change`, `cross_difference` — (C3).
* `PlanckLaw.stepRatio`, `step_same`, `step_read`, `loading_rule` — (C4).
* `PlanckLaw.cavity_length`, `books`, `shell_books`, `shell_symmetric` — (C6).
* (C7): `Further/OneBudget.lean`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace PlanckLaw

/-! ## C1. The count, as a listing (the paper's step 1, lines 587 to 597) -/

theorem length_keep (m : ℕ) :
    ∀ L : List RandomWalkPath, (Records.keep m L).length = Records.countWith m L
  | [] => rfl
  | p :: L => by
      cases h : Nat.beq (numOnes p) m
      · simp only [Records.keep, Records.countWith, h, Bool.cond_false, Nat.zero_add, length_keep m L]
      · simp only [Records.keep, Records.countWith, h, Bool.cond_true, List.length_cons,
          length_keep m L, Nat.add_comm]

/-- the arrangements of `M` units in `N + 1` boxes: the records of `N + M` flips with `M` heads
(a head is a unit, a tail closes a box; the last box is closed by the record's end) -/
def arrangements (N M : ℕ) : List RandomWalkPath := Records.swarm (N + M) M

/-- THE COUNT AS A LISTING. The arrangements of `M` units in `N + 1` boxes number
`C(N + M, M)`: the length of a list, by recursion through Pascal's rule. -/
theorem count_listing (N M : ℕ) : (arrangements N M).length = (N + M).choose M := by
  rw [arrangements, Records.swarm, length_keep, Records.records_choose]

theorem mem_arrangements_iff (N M : ℕ) (p : List Bool) :
    p ∈ arrangements N M ↔ p.length = N + M ∧ numOnes p = M :=
  Records.mem_swarm_iff _ _ _

/-- the same count in `Nat.multichoose`: any number of units per box -/
theorem count_multichoose (N M : ℕ) : (arrangements N M).length = (N + 1).multichoose M := by
  rw [count_listing, Nat.multichoose_eq,
    show N + 1 + M - 1 = N + M by rw [Nat.add_right_comm, Nat.add_sub_cancel]]

/-! ## C2. Entropy as a cost that adds (the paper's step 2, lines 599 to 614) -/

/-- the count `C(N + M, M)` as a positive whole number -/
def count (N M : ℕ) : PNat :=
  ⟨(N + M).choose M, LogRatio.choose_pos_C (N + M) M (Nat.le_add_left M N)⟩

/-- `n!` as a positive whole number -/
def factP (n : ℕ) : PNat := ⟨n.factorial, Nat.factorial_pos n⟩

/-- the whole number `n + 1`, positive -/
def pn (n : ℕ) : PNat := ⟨n + 1, Nat.succ_pos n⟩

theorem count_val (N M : ℕ) : ((count N M : PNat) : ℕ) = (arrangements N M).length :=
  (count_listing N M).symm

/-- the count with the orders of the boxes and of the units put back is the full order -/
theorem factorial_split (N : ℕ) :
    ∀ M, (N + M).choose M * Nat.factorial N * Nat.factorial M = Nat.factorial (N + M)
  | 0 => by rw [Nat.add_zero, Nat.choose_zero_right, Nat.factorial_zero, Nat.one_mul, Nat.mul_one]
  | M + 1 => by
      have ih := factorial_split N M
      have hs := ThermalJoin.planck_step N M
      show (N + M + 1).choose (M + 1) * Nat.factorial N * Nat.factorial (M + 1)
        = Nat.factorial (N + M + 1)
      rw [Nat.factorial_succ (N + M), Nat.factorial_succ M, ← ih]
      calc (N + M + 1).choose (M + 1) * Nat.factorial N * ((M + 1) * Nat.factorial M)
          = ((N + M + 1).choose (M + 1) * (M + 1)) * Nat.factorial N * Nat.factorial M := by ring
        _ = ((N + M).choose M * (N + M + 1)) * Nat.factorial N * Nat.factorial M := by rw [hs]
        _ = (N + M + 1) * ((N + M).choose M * Nat.factorial N * Nat.factorial M) := by ring

/-- ENTROPY IN FACTORIALS, EXACT. For every cost `c` that adds on products,
`c((N + M)!) = c(W) + c(N!) + c(M!)`: the paper's line 613, cross-added, with `N + 1` boxes. -/
theorem entropy_factorials {R : Type} [AddCommMonoid R] (c : PNat → R)
    (hc : ∀ a b, c (a * b) = c a + c b) (N M : ℕ) :
    c (factP (N + M)) = c (count N M) + c (factP N) + c (factP M) := by
  have h : factP (N + M) = count N M * factP N * factP M :=
    PNat.eq (factorial_split N M).symm
  rw [h, hc, hc]

/-- the entropy of the count is its reading under the cost: `S = c(W)` -/
theorem entropy_read {R : Type} [CommRing R] (c : PNat → R)
    (hc : ∀ a b, c (a * b) = c a + c b) (N M : ℕ) :
    LogRatio.read c (LogRatio.quantum (count N M)) = c (count N M) :=
  LogRatio.read_quantum c hc _

/-! ## C3. The step in place of Stirling and the derivative (the paper's steps 3 and 4,
lines 616 to 722) -/

/-- PLANCK'S STEP on the count: `W(M + 1) · (M + 1) = W(M) · (N + M + 1)`. -/
theorem count_step (N M : ℕ) : count N (M + 1) * pn M = count N M * pn (N + M) :=
  PNat.eq (ThermalJoin.planck_step N M)

/-- THE ENTROPY'S CHANGE FOR ONE UNIT, EXACT, for every cost that adds, cross-added:
`c(W(M + 1)) + c(M + 1) = c(W(M)) + c(N + M + 1)`. -/
theorem entropy_step {R : Type} [AddCommMonoid R] (c : PNat → R)
    (hc : ∀ a b, c (a * b) = c a + c b) (N M : ℕ) :
    c (count N (M + 1)) + c (pn M) = c (count N M) + c (pn (N + M)) := by
  rw [← hc, ← hc, count_step]

/-- THE CROSS-DIFFERENCE. The paper's ratio `(N + M)/M` (its line 716) is the step that brought
in the `M`-th unit (`ThermalJoin.planck_step` at `M − 1`). That step into the `M`-th unit, against
the step out of it, `(N + M + 1)/(M + 1)`, cleared of denominators: they differ by exactly `N`. -/
theorem cross_difference (N M : ℕ) : (N + M) * (M + 1) = (N + M + 1) * M + N := by
  ring

/-- the step's ratio `(N + M + 1)/(M + 1)` as a `LogRatio`: a pair of whole numbers -/
def stepRatio (N M : ℕ) : LogRatio := ⟨LogRatio.log (pn (N + M)), LogRatio.log (pn M)⟩

/-- the ratio of the counts is the step's ratio, as the same number -/
theorem step_same (N M : ℕ) :
    LogRatio.Same
      (LogRatio.sub (LogRatio.quantum (count N (M + 1))) (LogRatio.quantum (count N M)))
      (stepRatio N M) := by
  show (LogRatio.log (count N (M + 1))).src * (LogRatio.log 1).src * (LogRatio.log (pn M)).src
    = (LogRatio.log (pn (N + M))).src * ((LogRatio.log 1).src * (LogRatio.log (count N M)).src)
  rw [LogRatio.log_src, LogRatio.log_src, LogRatio.log_src, LogRatio.log_src, LogRatio.log_src,
    mul_one, one_mul, count_step, mul_comm]

theorem step_read {R : Type} [CommRing R] (c : PNat → R) (N M : ℕ) :
    LogRatio.read c (stepRatio N M) = c (pn (N + M)) - c (pn M) := by
  show c (LogRatio.log (pn (N + M))).src - c (LogRatio.log (pn M)).src = _
  rw [LogRatio.log_src, LogRatio.log_src]

/-- the entropy's change for one unit, read under any cost that adds:
`c(W(M + 1)) − c(W(M)) = c(N + M + 1) − c(M + 1)`. -/
theorem entropy_change {R : Type} [CommRing R] (c : PNat → R)
    (hc : ∀ a b, c (a * b) = c a + c b) (N M : ℕ) :
    LogRatio.read c
        (LogRatio.sub (LogRatio.quantum (count N (M + 1))) (LogRatio.quantum (count N M)))
      = c (pn (N + M)) - c (pn M) := by
  rw [LogRatio.read_same c hc (step_same N M), step_read]

/-! ## C4. The paper's step 5 (lines 724 to 751): two forms of one equation -/

/-- Two forms of one equation, by algebra: `N + M + 1 = w (M + 1)` exactly when
`N = (w − 1)(M + 1)` (`ThermalJoin.step_eq_spacing_iff`). -/
theorem loading_rule (N M : ℕ) (w : ℤ) :
    ((N : ℤ) + M + 1 = w * ((M : ℤ) + 1)) ↔ ((N : ℤ) = (w - 1) * ((M : ℤ) + 1)) := by
  have h := ThermalJoin.step_eq_spacing_iff ((N : ℤ) + 1) ((M : ℤ) + 1) w
  rw [show (N : ℤ) + 1 + ((M : ℤ) + 1) - 1 = (N : ℤ) + M + 1 by ring,
    show (N : ℤ) + 1 - 1 = (N : ℤ) by ring] at h
  exact h

/-! ## C6. The density of states, exact (the paper's step 7, lines 766 to 781) -/

/-- a mode of a cubic cavity: a triple of whole numbers -/
abbrev Mode := ℕ × ℕ × ℕ

/-- the squared frequency of a mode, `n₁² + n₂² + n₃²` -/
def normSq (t : Mode) : ℕ := t.1 * t.1 + t.2.1 * t.2.1 + t.2.2 * t.2.2

/-- the modes of a cubic cavity of side `L`: the triples with each entry below `L`, listed -/
def cavity (L : ℕ) : List Mode :=
  (List.range L).flatMap fun a => (List.range L).flatMap fun b => (List.range L).map fun c => (a, b, c)

/-- the shell at squared frequency `q`: the listed modes with `n₁² + n₂² + n₃² = q` -/
def shell (L q : ℕ) : List Mode := (cavity L).filter fun t => Nat.beq (normSq t) q

/-- the count `r(q, L)` of the shell -/
def shellCount (L q : ℕ) : ℕ := (shell L q).length

/-- one more than the largest squared frequency the cavity can hold -/
def bound (L : ℕ) : ℕ := 3 * (L * L) + 1

section Sums
variable {α : Type} {M : Type} [AddCommMonoid M]

open TwoReadings (sum sum_filter_cons)

/-- `f 0 + ⋯ + f (Q − 1)`, by recursion -/
def sumBelow (f : ℕ → M) : ℕ → M
  | 0 => 0
  | Q + 1 => sumBelow f Q + f Q

theorem sumBelow_add (f g : ℕ → M) :
    ∀ Q, sumBelow (fun q => f q + g q) Q = sumBelow f Q + sumBelow g Q
  | 0 => (add_zero 0).symm
  | Q + 1 => by
      show sumBelow (fun q => f q + g q) Q + (f Q + g Q) = sumBelow f Q + f Q + (sumBelow g Q + g Q)
      rw [sumBelow_add f g Q]; exact add_add_add_comm _ _ _ _

theorem sumBelow_zero : ∀ Q, sumBelow (fun _ => (0 : M)) Q = 0
  | 0 => rfl
  | Q + 1 => by
      show sumBelow (fun _ => (0 : M)) Q + 0 = 0
      rw [sumBelow_zero Q, add_zero]

theorem single_below (n : ℕ) (e : M) :
    ∀ Q, Q ≤ n → sumBelow (fun q => cond (Nat.beq n q) e 0) Q = 0
  | 0, _ => rfl
  | Q + 1, h => by
      have hb : Nat.beq n Q = false := by
        cases hb : Nat.beq n Q
        · rfl
        · exact absurd (Nat.eq_of_beq_eq_true hb) (Nat.ne_of_lt h).symm
      show sumBelow (fun q => cond (Nat.beq n q) e 0) Q + cond (Nat.beq n Q) e 0 = 0
      rw [single_below n e Q (Nat.le_of_succ_le h), hb]
      exact add_zero 0

theorem single_at (n : ℕ) (e : M) :
    ∀ k, sumBelow (fun q => cond (Nat.beq n q) e 0) (n + k + 1) = e
  | 0 => by
      show sumBelow (fun q => cond (Nat.beq n q) e 0) n + cond (Nat.beq n n) e 0 = e
      rw [single_below n e n (Nat.le_refl n), Nat.beq_refl]
      exact zero_add e
  | k + 1 => by
      have hb : Nat.beq n (n + k + 1) = false := by
        cases hb : Nat.beq n (n + k + 1)
        · rfl
        · exact absurd (Nat.eq_of_beq_eq_true hb)
            (Nat.ne_of_lt (Nat.lt_succ_of_le (Nat.le_add_right n k)))
      show sumBelow (fun q => cond (Nat.beq n q) e 0) (n + k + 1)
          + cond (Nat.beq n (n + k + 1)) e 0 = e
      rw [single_at n e k, hb]
      exact add_zero e

theorem single_lt (n Q : ℕ) (h : n < Q) (e : M) :
    sumBelow (fun q => cond (Nat.beq n q) e 0) Q = e := by
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_lt h
  exact single_at n e k

/-- THE BOOKS. Every member of a list is in exactly one class of a whole-number reading:
the classes' totals add up to the list's total. -/
theorem books (r : α → ℕ) (E : α → M) (Q : ℕ) :
    ∀ T : List α, (∀ t ∈ T, r t < Q) →
      sumBelow (fun q => sum E (T.filter fun t => Nat.beq (r t) q)) Q = sum E T
  | [], _ => sumBelow_zero Q
  | t :: T, hT => by
      have ih := books r E Q T (fun x hx => hT x (List.Mem.tail t hx))
      have hfun : (fun q => sum E ((t :: T).filter fun x => Nat.beq (r x) q))
          = fun q => cond (Nat.beq (r t) q) (E t) 0 + sum E (T.filter fun x => Nat.beq (r x) q) :=
        funext fun q => sum_filter_cons E (fun x => Nat.beq (r x) q) t T
      calc sumBelow (fun q => sum E ((t :: T).filter fun x => Nat.beq (r x) q)) Q
          = sumBelow (fun q => cond (Nat.beq (r t) q) (E t) 0
              + sum E (T.filter fun x => Nat.beq (r x) q)) Q := by rw [hfun]
        _ = sumBelow (fun q => cond (Nat.beq (r t) q) (E t) 0) Q
              + sumBelow (fun q => sum E (T.filter fun x => Nat.beq (r x) q)) Q :=
            sumBelow_add _ _ Q
        _ = E t + sum E T := by rw [single_lt (r t) Q (hT t (List.Mem.head T)) (E t), ih]

end Sums

theorem length_flatMap_const {α β : Type} (f : α → List β) (k : ℕ) (hf : ∀ x, (f x).length = k) :
    ∀ l : List α, (l.flatMap f).length = l.length * k
  | [] => by rw [List.flatMap_nil, List.length_nil, List.length_nil, Nat.zero_mul]
  | x :: l => by
      rw [List.flatMap_cons, List.length_append, hf x, length_flatMap_const f k hf l,
        List.length_cons, Nat.succ_mul, Nat.add_comm]

theorem cavity_length (L : ℕ) : (cavity L).length = L * L * L := by
  rw [cavity, length_flatMap_const _ (L * L), List.length_range, Nat.mul_assoc]
  intro a
  rw [length_flatMap_const _ L, List.length_range]
  intro b
  rw [List.length_map, List.length_range]

theorem mem_cavity (L a b c : ℕ) : (a, b, c) ∈ cavity L ↔ a < L ∧ b < L ∧ c < L := by
  simp only [cavity, List.mem_flatMap, List.mem_map, List.mem_range, Prod.mk.injEq]
  constructor
  · rintro ⟨a', ha, b', hb, c', hc, rfl, rfl, rfl⟩
    exact ⟨ha, hb, hc⟩
  · rintro ⟨ha, hb, hc⟩
    exact ⟨a, ha, b, hb, c, hc, rfl, rfl, rfl⟩

theorem normSq_lt_bound (L : ℕ) : ∀ t ∈ cavity L, normSq t < bound L := by
  rintro ⟨a, b, c⟩ ht
  obtain ⟨ha, hb, hc⟩ := (mem_cavity L a b c).1 ht
  have h : a * a + b * b + c * c ≤ L * L + L * L + L * L :=
    Nat.add_le_add (Nat.add_le_add (Nat.mul_le_mul (Nat.le_of_lt ha) (Nat.le_of_lt ha))
      (Nat.mul_le_mul (Nat.le_of_lt hb) (Nat.le_of_lt hb)))
      (Nat.mul_le_mul (Nat.le_of_lt hc) (Nat.le_of_lt hc))
  show a * a + b * b + c * c < 3 * (L * L) + 1
  rw [show 3 * (L * L) = L * L + L * L + L * L by ring]
  exact Nat.lt_succ_of_le h

/-- THE BOOKS OF THE CAVITY: `Σ_q r(q, L) = L³`. -/
theorem shell_books (L : ℕ) : sumBelow (fun q => shellCount L q) (bound L) = L * L * L := by
  have h := books normSq (fun _ => (1 : ℕ)) (bound L) (cavity L) (normSq_lt_bound L)
  have one : ∀ T : List Mode, TwoReadings.sum (fun _ => (1 : ℕ)) T = T.length := fun T =>
    (TwoReadings.cnt_eq_sum T).symm.trans (TwoReadings.cnt_eq_length T)
  have hfun : (fun q => shellCount L q) = fun q => TwoReadings.sum (fun _ => (1 : ℕ)) (shell L q) :=
    funext fun q => (one _).symm
  rw [hfun, ← cavity_length, ← one]
  exact h

theorem mem_shell (L q : ℕ) (t : Mode) : t ∈ shell L q ↔ t ∈ cavity L ∧ normSq t = q := by
  rw [shell, List.mem_filter]
  constructor
  · rintro ⟨h1, h2⟩; exact ⟨h1, Nat.eq_of_beq_eq_true h2⟩
  · rintro ⟨h1, h2⟩; exact ⟨h1, h2 ▸ Nat.beq_refl _⟩

def swap12 (t : Mode) : Mode := (t.2.1, t.1, t.2.2)
def rotate (t : Mode) : Mode := (t.2.1, t.2.2, t.1)

theorem normSq_swap12 (t : Mode) : normSq (swap12 t) = normSq t := by
  show t.2.1 * t.2.1 + t.1 * t.1 + t.2.2 * t.2.2 = t.1 * t.1 + t.2.1 * t.2.1 + t.2.2 * t.2.2
  rw [Nat.add_comm (t.2.1 * t.2.1)]

theorem normSq_rotate (t : Mode) : normSq (rotate t) = normSq t := by
  show t.2.1 * t.2.1 + t.2.2 * t.2.2 + t.1 * t.1 = t.1 * t.1 + t.2.1 * t.2.1 + t.2.2 * t.2.2
  rw [Nat.add_comm _ (t.1 * t.1), Nat.add_assoc]

theorem swap12_swap12 (t : Mode) : swap12 (swap12 t) = t := rfl
theorem rotate_three (t : Mode) : rotate (rotate (rotate t)) = t := rfl

theorem cavity_swap12 (L : ℕ) (t : Mode) (h : t ∈ cavity L) : swap12 t ∈ cavity L := by
  obtain ⟨a, b, c⟩ := t
  obtain ⟨ha, hb, hc⟩ := (mem_cavity L a b c).1 h
  exact (mem_cavity L b a c).2 ⟨hb, ha, hc⟩

theorem cavity_rotate (L : ℕ) (t : Mode) (h : t ∈ cavity L) : rotate t ∈ cavity L := by
  obtain ⟨a, b, c⟩ := t
  obtain ⟨ha, hb, hc⟩ := (mem_cavity L a b c).1 h
  exact (mem_cavity L b c a).2 ⟨hb, hc, ha⟩

theorem filter_perm_count (σ : Mode → Mode) (hσ : ∀ t, normSq (σ t) = normSq t) (L q : ℕ) :
    (((cavity L).map σ).filter fun t => Nat.beq (normSq t) q).length = shellCount L q := by
  rw [List.filter_map, List.length_map]
  have hp : ((fun t => Nat.beq (normSq t) q) ∘ σ) = fun t => Nat.beq (normSq t) q :=
    funext fun t => by show Nat.beq (normSq (σ t)) q = _; rw [hσ]
  rw [hp]; rfl

/-- THE SHELL IS SYMMETRIC under permuting the axes (a swap and a rotation generate them): each
carries the shell into itself, and the count read on the permuted listing is `r(q, L)`. -/
theorem shell_symmetric (L q : ℕ) :
    (∀ t ∈ shell L q, swap12 t ∈ shell L q) ∧ (∀ t ∈ shell L q, rotate t ∈ shell L q)
      ∧ (((cavity L).map swap12).filter fun t => Nat.beq (normSq t) q).length = shellCount L q
      ∧ (((cavity L).map rotate).filter fun t => Nat.beq (normSq t) q).length = shellCount L q := by
  refine ⟨?_, ?_, filter_perm_count swap12 normSq_swap12 L q, filter_perm_count rotate normSq_rotate L q⟩
  · intro t ht
    obtain ⟨h1, h2⟩ := (mem_shell L q t).1 ht
    exact (mem_shell L q _).2 ⟨cavity_swap12 L t h1, (normSq_swap12 t).trans h2⟩
  · intro t ht
    obtain ⟨h1, h2⟩ := (mem_shell L q t).1 ht
    exact (mem_shell L q _).2 ⟨cavity_rotate L t h1, (normSq_rotate t).trans h2⟩

end PlanckLaw
end Physics
end InformationTheory
