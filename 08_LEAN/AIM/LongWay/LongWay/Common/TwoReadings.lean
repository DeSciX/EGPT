-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.RH.Conservation
public import Mathlib.Tactic.Ring

/-!
# One population, two readings: the budget, tick, scale and level laws

A population is a list of units. A reading gives every unit a value in a commutative ring.
For two readings `f` and `g`, `cov f g L` is `N² ×` their covariance over the population,
cleared of denominators: `N × Σ f·g − Σ f × Σ g`. No statement here uses `Classical.choice`.

## Main statements
* `TwoReadings.cov_left` — THE BUDGET LAW. If one reading is what a budget leaves of the other,
  covariance = − variance. It is `Conservation.covariance_is_minus_variance` at unit weights.
* `TwoReadings.cov_add_left`, `cov_step` — THE TICK LAW. Covariance adds in a reading; when a
  position is moved on by a hop, its covariance with the hop grows by the hops' variance.
* `TwoReadings.cov_append` — THE SCALE LAW. Join two populations. The whole's covariance is the
  parts' covariances, each weighed by the other part's count, plus one term: the product of the
  two relative drifts.
* `TwoReadings.cov_flatten_equal` — THE LEVEL LAW. For `r` bodies of equal count, the whole's
  covariance is `r ×` the bodies' covariances added, plus the covariance of the bodies' totals.

This module is the one owner of the general helpers on a population and its readings: sums
(`sum` and its additive facts over any commutative additive monoid, the whole numbers included:
`sum_append`, `sum_map`, `sum_add`, `sum_congr_mem`, `sum_ext`, `sum_zero`, `sum_zero_mem`,
`sum_comm`, `sum_single`, `sum_reverse`, `sum_perm`, `sum_flatten`, `sum_flatMap`,
`sum_filter_cons`, `sum_const_nsmul`; over any commutative semiring: `cnt`, `sum_const`, `sum_mul_left`,
`sum_mul_right`; over a ring: `sum_sub`, `sum_cond_split`, `sum_cond2`), counts (`cnt_eq_sum`, `cnt_eq_length`, `cnt_perm`, `cnt_zip`), two
populations side by side (`take_zip`, `drop_zip`, `zip_append`, `zip_flatten`, `map_fix`), the
whole-number order facts (`cnt_nonneg`, `sum_nonneg`, `sum_zero_each`), and the covariance linear
in each reading (`cov_add_right`, `cov_smul_left`, `cov_smul_right`, `cov_congr_mem`, `cov_perm`).
-/

@[expose] public section

namespace InformationTheory
namespace TwoReadings

variable {α β : Type}

/-! ## Sums of a reading over the population

A sum needs only addition and zero: these statements hold in every commutative additive monoid,
the whole numbers included. -/

section Sum

variable {R : Type} [AddCommMonoid R]

/-- a reading added over the population -/
def sum (f : α → R) : List α → R
  | [] => 0
  | x :: L => f x + sum f L

theorem sum_append (f : α → R) : ∀ t u : List α, sum f (t ++ u) = sum f t + sum f u
  | [], u => (zero_add _).symm
  | _ :: t, u => by simp only [List.cons_append, sum, sum_append f t u]; exact (add_assoc _ _ _).symm

theorem sum_map (f : α → R) (φ : β → α) : ∀ L : List β, sum f (L.map φ) = sum (fun y => f (φ y)) L
  | [] => rfl
  | _ :: L => by simp only [List.map_cons, sum, sum_map f φ L]

theorem sum_add (f h : α → R) : ∀ L : List α, sum (fun x => f x + h x) L = sum f L + sum h L
  | [] => (add_zero 0).symm
  | _ :: L => by simp only [sum, sum_add f h L]; exact add_add_add_comm _ _ _ _

/-- two readings that agree on the population have the same sum -/
theorem sum_congr_mem (f g : α → R) : ∀ L : List α, (∀ x ∈ L, f x = g x) → sum f L = sum g L
  | [], _ => rfl
  | x :: L, h => by
      show f x + sum f L = g x + sum g L
      rw [h x (List.mem_cons_self ..), sum_congr_mem f g L (fun y hy => h y (List.mem_cons_of_mem _ hy))]

/-- two readings that agree everywhere have the same sum -/
theorem sum_ext {f g : α → R} (h : ∀ x, f x = g x) (L : List α) : sum f L = sum g L := by
  rw [show f = g from funext h]

theorem sum_zero : ∀ L : List α, sum (fun _ => (0 : R)) L = 0
  | [] => rfl
  | _ :: L => by simp only [sum, sum_zero L]; exact add_zero 0

/-- a reading zero on the population sums to zero -/
theorem sum_zero_mem (f : α → R) : ∀ L : List α, (∀ x ∈ L, f x = 0) → sum f L = 0
  | [], _ => rfl
  | x :: L, H => by
      show f x + sum f L = 0
      rw [H x (List.mem_cons_self ..), sum_zero_mem f L (fun c hc => H c (List.mem_cons_of_mem _ hc))]
      exact add_zero 0

/-- the order of a double sum is immaterial -/
theorem sum_comm (F : α → β → R) (L₂ : List β) : ∀ L₁ : List α,
    sum (fun a => sum (fun b => F a b) L₂) L₁ = sum (fun b => sum (fun a => F a b) L₁) L₂
  | [] => (sum_zero L₂).symm
  | a :: L₁ => by
      show sum (fun b => F a b) L₂ + sum (fun a => sum (fun b => F a b) L₂) L₁
        = sum (fun b => F a b + sum (fun a => F a b) L₁) L₂
      rw [sum_comm F L₂ L₁, sum_add]

theorem sum_single (f : α → R) (x : α) : sum f [x] = f x := add_zero (f x)

theorem sum_reverse (h : α → R) : ∀ L : List α, sum h L.reverse = sum h L
  | [] => rfl
  | x :: L => by
      rw [List.reverse_cons, sum_append, sum_reverse h L]
      show sum h L + (h x + 0) = h x + sum h L
      rw [add_zero]; exact add_comm _ _

/-- A reading added over the population does not depend on the order of the units. -/
theorem sum_perm (f : α → R) {L L' : List α} (h : L.Perm L') : sum f L = sum f L' := by
  induction h with
  | nil => rfl
  | cons x _ ih => simp only [sum, ih]
  | swap x y L => simp only [sum]; exact add_left_comm _ _ _
  | trans _ _ ih1 ih2 => exact ih1.trans ih2

theorem sum_flatten (f : α → R) : ∀ bs : List (List α), sum f bs.flatten = sum (fun b => sum f b) bs
  | [] => rfl
  | b :: bs => by simp only [List.flatten_cons, sum_append, sum, sum_flatten f bs]

theorem sum_flatMap (f : β → R) (F : α → List β) :
    ∀ l : List α, sum f (l.flatMap F) = sum (fun a => sum f (F a)) l
  | [] => rfl
  | x :: l => by
      rw [List.flatMap_cons, sum_append, sum_flatMap f F l]; rfl

/-- the sum over the members of a filter, one member at a time -/
theorem sum_filter_cons (E : α → R) (p : α → Bool) (t : α) (T : List α) :
    sum E ((t :: T).filter p) = cond (p t) (E t) 0 + sum E (T.filter p) := by
  cases h : p t
  · rw [List.filter_cons_of_neg (p := p) (a := t) (l := T) (by rw [h]; exact Bool.false_ne_true)]
    exact (zero_add _).symm
  · rw [List.filter_cons_of_pos (p := p) (a := t) (l := T) h]
    rfl

/-- a constant reading added over a list is the list's length times the constant -/
theorem sum_const_nsmul (y : R) : ∀ L : List β, sum (fun _ => y) L = L.length • y
  | [] => (zero_nsmul y).symm
  | _ :: L => by
      show y + sum (fun _ => y) L = (L.length + 1) • y
      rw [sum_const_nsmul y L, succ_nsmul']

end Sum

/-! ## Counts, and sums against a product

These need multiplication and one: they hold in every commutative semiring, the whole numbers
included. -/

section Count

variable {R : Type} [CommSemiring R]

/-- the units, counted in the ring -/
def cnt : List α → R
  | [] => 0
  | _ :: L => 1 + cnt L

theorem cnt_append : ∀ t u : List α, (cnt (t ++ u) : R) = cnt t + cnt u
  | [], u => by simp [cnt]
  | _ :: t, u => by simp only [List.cons_append, cnt, cnt_append t u]; ring

theorem cnt_map (φ : β → α) : ∀ L : List β, (cnt (L.map φ) : R) = cnt L
  | [] => rfl
  | _ :: L => by simp only [List.map_cons, cnt, cnt_map φ L]

theorem sum_const (c : R) : ∀ L : List α, sum (fun _ => c) L = c * cnt L
  | [] => by show (0 : R) = c * 0; rw [mul_zero]
  | _ :: L => by
      show c + sum (fun _ => c) L = c * (1 + cnt L)
      rw [sum_const c L]; ring

theorem sum_mul_left (c : R) (f : α → R) : ∀ L : List α, sum (fun x => c * f x) L = c * sum f L
  | [] => by show (0 : R) = c * 0; rw [mul_zero]
  | x :: L => by
      show c * f x + sum (fun x => c * f x) L = c * (f x + sum f L)
      rw [sum_mul_left c f L]; ring

theorem sum_mul_right (c : R) (f : α → R) : ∀ L : List α, sum (fun x => f x * c) L = sum f L * c
  | [] => by show (0 : R) = 0 * c; rw [zero_mul]
  | x :: L => by
      show f x * c + sum (fun x => f x * c) L = (f x + sum f L) * c
      rw [sum_mul_right c f L]; ring

/-- the count is the sum of ones -/
theorem cnt_eq_sum : ∀ L : List α, (cnt L : R) = sum (fun _ => (1 : R)) L
  | [] => rfl
  | _ :: L => by simp only [cnt, sum, cnt_eq_sum L]

/-- the count in the ring is the length -/
theorem cnt_eq_length : ∀ L : List α, (cnt L : R) = (L.length : R)
  | [] => by show (0 : R) = ((0 : ℕ) : R); rw [Nat.cast_zero]
  | _ :: L => by
      show 1 + (cnt L : R) = ((L.length + 1 : ℕ) : R)
      rw [cnt_eq_length L, Nat.cast_succ]; ring

/-- The count does not depend on the order of the units. -/
theorem cnt_perm {L L' : List α} (h : L.Perm L') : (cnt L : R) = cnt L' := by
  induction h with
  | nil => rfl
  | cons x _ ih => simp only [cnt, ih]
  | swap x y L => rfl
  | trans _ _ ih1 ih2 => exact ih1.trans ih2

end Count

variable {R : Type} [CommRing R]

/-- `N² ×` the covariance of two readings -/
def cov (f g : α → R) (L : List α) : R :=
  cnt L * sum (fun x => f x * g x) L - sum f L * sum g L

/-- `N² ×` the variance of a reading -/
def var (g : α → R) (L : List α) : R := cov g g L

theorem sum_add_mul (f h g : α → R) : ∀ L : List α,
    sum (fun x => (f x + h x) * g x) L = sum (fun x => f x * g x) L + sum (fun x => h x * g x) L
  | [] => by simp [sum]
  | _ :: L => by simp only [sum, sum_add_mul f h g L]; ring

theorem sum_left (B : R) (g : α → R) : ∀ L : List α, sum (fun x => B - g x) L = B * cnt L - sum g L
  | [] => by simp [sum, cnt]
  | _ :: L => by simp only [sum, cnt, sum_left B g L]; ring

theorem sum_sub (f g : α → R) : ∀ L : List α, sum (fun x => f x - g x) L = sum f L - sum g L
  | [] => by show (0 : R) = 0 - 0; rw [sub_zero]
  | x :: L => by
      show f x - g x + sum (fun x => f x - g x) L = (f x + sum f L) - (g x + sum g L)
      rw [sum_sub f g L]; ring

/-- `cond`-weighted sums: each reading kept or dropped by its flag -/
theorem sum_cond_split (f g : Bool) (A B : α → R) (c : α → R) (s : List α) :
    sum (fun p => (cond f 0 (A p) + cond g (B p) 0) * c p) s
      = cond f 0 (sum (fun p => A p * c p) s) + cond g (sum (fun p => B p * c p) s) 0 := by
  cases f <;> cases g
  · show sum (fun p => (A p + 0) * c p) s = sum (fun p => A p * c p) s + 0
    rw [add_zero]; exact sum_ext (fun p => by ring) s
  · show sum (fun p => (A p + B p) * c p) s
      = sum (fun p => A p * c p) s + sum (fun p => B p * c p) s
    rw [← sum_add]; exact sum_ext (fun p => by ring) s
  · show sum (fun p => ((0 : R) + 0) * c p) s = 0 + 0
    rw [sum_ext (g := fun _ => (0 : R)) (fun p => by ring) s, sum_zero]
    exact (add_zero 0).symm
  · show sum (fun p => ((0 : R) + B p) * c p) s = 0 + sum (fun p => B p * c p) s
    rw [zero_add]; exact sum_ext (fun p => by ring) s

/-- the same, unweighted -/
theorem sum_cond2 (f g : Bool) (A B : α → R) (s : List α) :
    sum (fun p => cond f 0 (A p) + cond g (B p) 0) s
      = cond f 0 (sum A s) + cond g (sum B s) 0 := by
  cases f <;> cases g
  · show sum (fun p => A p + 0) s = sum A s + 0
    rw [add_zero]; exact sum_ext (fun p => add_zero (A p)) s
  · show sum (fun p => A p + B p) s = sum A s + sum B s
    exact sum_add A B s
  · show sum (fun _ => (0 : R) + 0) s = 0 + 0
    rw [sum_ext (g := fun _ => (0 : R)) (fun _ => add_zero 0) s, sum_zero]
    exact (add_zero 0).symm
  · show sum (fun p => (0 : R) + B p) s = 0 + sum B s
    rw [zero_add]; exact sum_ext (fun p => zero_add (B p)) s

/-! ## Two populations side by side -/

/-- two lists of one length, zipped, count as either -/
theorem cnt_zip : ∀ (p : List α) (q : List β), p.length = q.length →
    (cnt (List.zip p q) : R) = p.length
  | [], [], _ => by show (0 : R) = ((0 : ℕ) : R); rw [Nat.cast_zero]
  | [], _ :: _, h => absurd h (Nat.succ_ne_zero _).symm
  | _ :: _, [], h => absurd h (Nat.succ_ne_zero _)
  | _ :: p, _ :: q, h => by
      show 1 + (cnt (List.zip p q) : R) = ((p.length + 1 : ℕ) : R)
      rw [cnt_zip p q (Nat.succ.inj h), Nat.cast_succ]; ring

theorem take_zip : ∀ (n : ℕ) (p : List α) (q : List β),
    (List.zip p q).take n = List.zip (p.take n) (q.take n)
  | 0, _, _ => rfl
  | _ + 1, [], _ => rfl
  | _ + 1, _ :: _, [] => rfl
  | n + 1, a :: p, b :: q => by
      show (a, b) :: (List.zip p q).take n = (a, b) :: List.zip (p.take n) (q.take n)
      rw [take_zip n p q]

theorem drop_zip : ∀ (n : ℕ) (p : List α) (q : List β),
    (List.zip p q).drop n = List.zip (p.drop n) (q.drop n)
  | 0, _, _ => rfl
  | _ + 1, [], _ => rfl
  | n + 1, _ :: p, [] => by
      show ([] : List (α × β)) = List.zip (p.drop n) []
      cases p.drop n <;> rfl
  | n + 1, _ :: p, _ :: q => by
      show (List.zip p q).drop n = List.zip (p.drop n) (q.drop n)
      rw [drop_zip n p q]

theorem zip_append : ∀ (p : List α) (q : List β) (p' : List α) (q' : List β), p.length = q.length →
    List.zip (p ++ p') (q ++ q') = List.zip p q ++ List.zip p' q'
  | [], [], _, _, _ => rfl
  | [], _ :: _, _, _, h => absurd h (Nat.succ_ne_zero _).symm
  | _ :: _, [], _, _, h => absurd h (Nat.succ_ne_zero _)
  | a :: p, b :: q, p', q', h => by
      show (a, b) :: List.zip (p ++ p') (q ++ q') = (a, b) :: (List.zip p q ++ List.zip p' q')
      rw [zip_append p q p' q' (Nat.succ.inj h)]

theorem zip_flatten : ∀ ws : List (List α × List β), (∀ w ∈ ws, w.1.length = w.2.length) →
    List.zip (ws.map Prod.fst).flatten (ws.map Prod.snd).flatten
      = (ws.map fun w => List.zip w.1 w.2).flatten
  | [], _ => rfl
  | w :: ws, h => by
      rw [List.map_cons, List.map_cons, List.map_cons, List.flatten_cons, List.flatten_cons,
        List.flatten_cons, zip_append _ _ _ _ (h w (List.mem_cons_self ..)),
        zip_flatten ws (fun v hv => h v (List.mem_cons_of_mem w hv))]

/-- a map fixing every unit of the population leaves the population as it is -/
theorem map_fix (f : α → α) : ∀ L : List α, (∀ p ∈ L, f p = p) → L.map f = L
  | [], _ => rfl
  | q :: L, h => by
      rw [List.map_cons, h q List.mem_cons_self, map_fix f L (fun p hp => h p (List.mem_cons_of_mem q hp))]

/-! ## Counts and sums in the whole numbers -/

theorem cnt_nonneg : ∀ L : List α, (0 : ℤ) ≤ cnt L
  | [] => Int.le_refl 0
  | _ :: L => Int.add_nonneg (by decide) (cnt_nonneg L)

theorem sum_nonneg (F : α → ℤ) (hF : ∀ p, 0 ≤ F p) : ∀ L : List α, 0 ≤ sum F L
  | [] => Int.le_refl 0
  | p :: L => Int.add_nonneg (hF p) (sum_nonneg F hF L)

/-- a sum of non-negative readings is zero only if every reading is -/
theorem sum_zero_each (F : α → ℤ) (hF : ∀ p, 0 ≤ F p) :
    ∀ L : List α, sum F L = 0 → ∀ p ∈ L, F p = 0
  | [], _, p, hp => absurd hp List.not_mem_nil
  | q :: L, h, p, hp => by
      have hq := hF q
      have hL := sum_nonneg F hF L
      have h' : F q + sum F L = 0 := h
      have e1 : F q = 0 := by omega
      have e2 : sum F L = 0 := by omega
      rcases List.mem_cons.mp hp with e | e
      · rw [e]; exact e1
      · exact sum_zero_each F hF L e2 p e

theorem cov_map (f g : α → R) (φ : β → α) (L : List β) :
    cov f g (L.map φ) = cov (fun y => f (φ y)) (fun y => g (φ y)) L := by
  simp only [cov, cnt_map, sum_map]

theorem cov_symm (f g : α → R) (L : List α) : cov f g L = cov g f L := by
  have h : (fun x => f x * g x) = (fun x => g x * f x) := funext fun x => mul_comm _ _
  simp only [cov, h]; ring

/-- THE SCALE LAW. -/
theorem cov_append (f g : α → R) (t u : List α) :
    cnt t * cnt u * cov f g (t ++ u)
      = (cnt t + cnt u) * (cnt u * cov f g t + cnt t * cov f g u)
        + (cnt t * sum f u - cnt u * sum f t) * (cnt t * sum g u - cnt u * sum g t) := by
  simp only [cov, cnt_append, sum_append]; ring

/-- Covariance adds in a reading. -/
theorem cov_add_left (f h g : α → R) (L : List α) :
    cov (fun x => f x + h x) g L = cov f g L + cov h g L := by
  simp only [cov, sum_add, sum_add_mul]; ring

/-- THE TICK LAW. Move a position on by its own hop: its covariance with the hop grows by
exactly the variance of the hops. -/
theorem cov_step (q r : α → R) (L : List α) :
    cov (fun x => q x + r x) r L = cov q r L + var r L :=
  cov_add_left q r r L

/-- Covariance adds in the right reading. -/
theorem cov_add_right (f g h : α → R) (L : List α) :
    cov f (fun x => g x + h x) L = cov f g L + cov f h L := by
  rw [cov_symm f, cov_add_left g h f L, cov_symm g f L, cov_symm h f L]

/-- A factor on the left reading comes out of the covariance. -/
theorem cov_smul_left (k : R) (f g : α → R) (L : List α) :
    cov (fun x => k * f x) g L = k * cov f g L := by
  have e : (fun x => k * f x * g x) = fun x => k * (f x * g x) := funext fun x => by ring
  simp only [cov, e, sum_mul_left]; ring

/-- A factor on the right reading comes out of the covariance. -/
theorem cov_smul_right (k : R) (f g : α → R) (L : List α) :
    cov f (fun x => k * g x) L = k * cov f g L := by
  rw [cov_symm f, cov_smul_left, cov_symm g f L]

/-- two pairs of readings that agree on the population have the same covariance -/
theorem cov_congr_mem (f f' g g' : α → R) (L : List α)
    (hf : ∀ x, x ∈ L → f x = f' x) (hg : ∀ x, x ∈ L → g x = g' x) :
    cov f g L = cov f' g' L := by
  unfold cov
  rw [sum_congr_mem f f' L hf, sum_congr_mem g g' L hg,
    sum_congr_mem (fun x => f x * g x) (fun x => f' x * g' x) L (fun x hx => by rw [hf x hx, hg x hx])]

/-- The covariance does not depend on the order of the units. -/
theorem cov_perm (f g : α → R) {L L' : List α} (h : L.Perm L') : cov f g L = cov f g L' := by
  simp only [cov, cnt_perm h, sum_perm _ h]

/-! ## The level law: equal refinement -/

theorem cnt_flatten : ∀ bs : List (List α), (cnt bs.flatten : R) = sum (fun b => (cnt b : R)) bs
  | [] => rfl
  | b :: bs => by simp only [List.flatten_cons, cnt_append, sum, cnt_flatten bs]

theorem sum_cnt_equal (m : R) : ∀ bs : List (List α), (∀ b ∈ bs, (cnt b : R) = m) →
    sum (fun b => (cnt b : R)) bs = m * cnt bs
  | [], _ => by simp [sum, cnt]
  | b :: bs, h => by
      have hb : (cnt b : R) = m := h b (List.mem_cons_self ..)
      have ih := sum_cnt_equal m bs (fun c hc => h c (List.mem_cons_of_mem _ hc))
      simp only [sum, cnt, hb, ih]; ring

theorem sum_cov_equal (f g : α → R) (m : R) : ∀ bs : List (List α), (∀ b ∈ bs, (cnt b : R) = m) →
    sum (fun b => cov f g b) bs
      = m * sum (fun b => sum (fun x => f x * g x) b) bs - sum (fun b => sum f b * sum g b) bs
  | [], _ => by simp [sum]
  | b :: bs, h => by
      have hb : (cnt b : R) = m := h b (List.mem_cons_self ..)
      have ih := sum_cov_equal f g m bs (fun c hc => h c (List.mem_cons_of_mem _ hc))
      rw [show sum (fun b => cov f g b) (b :: bs) = cov f g b + sum (fun b => cov f g b) bs from rfl, ih]
      simp only [sum, cov, hb]; ring

/-- THE LEVEL LAW. A population made of `r` bodies of equal count. Its covariance is `r` times
the bodies' covariances added, plus the covariance, one level up, of the bodies' own totals.
The same statement at every level: the part within is multiplied by the refinement factor, and
what is left over is carried as the part between. -/
theorem cov_flatten_equal (f g : α → R) (m : R) (bs : List (List α))
    (equal : ∀ b ∈ bs, (cnt b : R) = m) :
    cov f g bs.flatten
      = cnt bs * sum (fun b => cov f g b) bs + cov (fun b => sum f b) (fun b => sum g b) bs := by
  rw [sum_cov_equal f g m bs equal]
  simp only [cov, cnt_flatten, sum_flatten, sum_cnt_equal m bs equal]
  ring

/-! ## The budget law is the board's theorem -/

open Conservation

/-- the population as a board: every unit weighs one, its information is its reading -/
def board (g : α → R) (L : List α) : List (R × R) := L.map fun x => (1, g x)

theorem units_board (g : α → R) : ∀ L : List α, units (board g L) = cnt L
  | [] => rfl
  | _ :: L => by
      have ih := units_board g L
      simp only [board, List.map_cons, units, cnt] at ih ⊢; rw [ih]
theorem quanta_board (g : α → R) : ∀ L : List α, quanta (board g L) = sum g L
  | [] => rfl
  | _ :: L => by
      have ih := quanta_board g L
      simp only [board, List.map_cons, quanta, sum] at ih ⊢; rw [ih]; ring
theorem quantaSq_board (g : α → R) : ∀ L : List α,
    quantaSq (board g L) = sum (fun x => g x * g x) L
  | [] => rfl
  | _ :: L => by
      have ih := quantaSq_board g L
      simp only [board, List.map_cons, quantaSq, sum] at ih ⊢; rw [ih]; ring
theorem modes_board (B : R) (g : α → R) : ∀ L : List α,
    modes B (board g L) = sum (fun x => B - g x) L
  | [] => rfl
  | _ :: L => by
      have ih := modes_board B g L
      simp only [board, List.map_cons, modes, sum] at ih ⊢; rw [ih]; ring
theorem quantaModes_board (B : R) (g : α → R) : ∀ L : List α,
    quantaModes B (board g L) = sum (fun x => (B - g x) * g x) L
  | [] => rfl
  | _ :: L => by
      have ih := quantaModes_board B g L
      simp only [board, List.map_cons, quantaModes, sum] at ih ⊢; rw [ih]; ring

/-- the variance of a reading is the board's spread -/
theorem var_eq_board (g : α → R) (L : List α) :
    var g L = units (board g L) * quantaSq (board g L) - quanta (board g L) * quanta (board g L) := by
  simp only [var, cov, units_board, quanta_board, quantaSq_board]

/-- THE BUDGET LAW. If one reading is what a budget `B` leaves of the other, covariance is
minus variance: `Conservation.covariance_is_minus_variance` on the population as a board. -/
theorem cov_left (B : R) (g : α → R) (L : List α) : cov (fun x => B - g x) g L = -var g L := by
  have h := covariance_is_minus_variance B (board g L)
  rw [units_board, quanta_board, quantaSq_board, modes_board, quantaModes_board] at h
  simp only [var, cov]
  rw [← h]; ring

end TwoReadings
end InformationTheory
