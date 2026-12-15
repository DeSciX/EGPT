-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Common.TicketMirror
public import LongWay.RH.UniquenessWhole
public import LongWay.RH.LogRatio

/-!
# Two stages: the population of pairs of atomic stages, taken whole

A budget of depth `t` is `2^t` units, each told apart by `t` binary digits (an `Addr t`). Telling
a unit apart in two stages, first `p` digits then `q`, is telling it apart at once: the addresses
of depth `p + q` are the pairs of addresses (`split`, an Equiv), the listing of depth `p + q` is
the two-stage listing (`allAddr_two_stages`), and every cost that adds on products prices the
budget `2^(p+q)` as the sum of the stages' prices (`cost_two_stages`, `logRatio_two_stages`).
This is step B of the entropy proof. A stage is atomic when its depth is prime (`pr`, read by
`TicketCuts.prime_iff_inside_parts`). The population is every ordered pair of stages with total
depth at most `T` (`pop T`); box `m` is the cuts of `m`, holding `r m` pairs of atomic stages.

Nothing divided; no `Finset` sums; no statement here uses `Classical.choice`.

## Main statements
* E1 TWO STAGES: `split`, `allAddr_length`, `allAddr_two_stages`, `two_stage_count`,
  `cost_two_stages`, `cost_depth`, `logRatio_two_stages`.
* E2 THE BOOKS OF THE WHOLE POPULATION: `mem_pop`, `pop_boxes`, `books_whole`
  (`Σ_{m ≤ T} r(m) = Σ_{a ≤ T} pr(a) · π(T − a)`).
* E3 THE ODD BOXES: `odd_cut_term`, `sum_e2_first`, `r_one`, `r_odd` (`r(2j + 3) = 2·pr(2j + 1)`),
  `box_parity_split`, `even_boxes_books`, `piBelow_parity`, `even_boxes_by_pi`.
* E4 THE EQUAL PARTITION AND THE SWAP: `centre_is_equal_partition`, `swap_conserves`,
  `move_conserves`, `walk_books`, `walk_books_centre`.
* E5 THE COST THAT ADDS: `omega_two_stages`, `omega_floor`, `atomic_iff_omega_two`,
  `omega_box_books`, `omega_walk_books`.
* Part F: `scale_mem`, `omega_scale`, `scaled_atomic_iff`, `scale_books`, `cost_scale`,
  `omega_adds`, `omega_not_monotone` (F1); `join_halves`, `half_cov`, `r_odd_centre`,
  `halves_join_books` (F2); `box_books_upper`, `box_le_pi`, `pop_slack` (F3).
-/

@[expose] public section

namespace InformationTheory
namespace TwoStages

open TwoReadings TicketCuts TicketMirror

/-! ## E1. TWO STAGES -/

abbrev Addr (t : ℕ) : Type := {l : List Bool // l.length = t}

/-- E1. TWO STAGES (step B of the entropy proof). An address of depth `p + q` is a pair of addresses, the first `p` digits and the last `q`: telling a unit apart in two stages is telling it apart at once. -/
def split (p q : ℕ) : Addr (p + q) ≃ Addr p × Addr q where
  toFun l := (⟨l.1.take p, by rw [List.length_take, l.2]; omega⟩,
    ⟨l.1.drop p, by rw [List.length_drop, l.2]; omega⟩)
  invFun x := ⟨x.1.1 ++ x.2.1, by rw [List.length_append, x.1.2, x.2.2]⟩
  left_inv l := Subtype.ext (List.take_append_drop p l.1)
  right_inv x := by
    obtain ⟨⟨a, ha⟩, ⟨b, hb⟩⟩ := x
    refine Prod.ext (Subtype.ext ?_) (Subtype.ext ?_)
    · exact List.take_left' ha
    · exact List.drop_left' ha

/-- the addresses of depth `t`, listed: the budget `2^t` taken whole -/
def allAddr : ℕ → List (List Bool)
  | 0 => [[]]
  | t + 1 => (allAddr t).map (List.cons true) ++ (allAddr t).map (List.cons false)

/-- the listing of depth `t` holds `2^t` addresses -/
theorem allAddr_length : ∀ t : ℕ, (allAddr t).length = 2 ^ t
  | 0 => rfl
  | t + 1 => by
      rw [allAddr, List.length_append, List.length_map, List.length_map, allAddr_length t,
        Nat.pow_succ]; omega

/-- the two-stage listing: every first-stage address followed by every second-stage address -/
def stages (A B : List (List Bool)) : List (List Bool) := A.flatMap (fun a => B.map (fun b => a ++ b))

theorem stages_length (B : List (List Bool)) : ∀ A : List (List Bool),
    (stages A B).length = A.length * B.length
  | [] => by show 0 = 0 * B.length; rw [Nat.zero_mul]
  | a :: A => by
      unfold stages
      rw [List.flatMap_cons, List.length_append, List.length_map]
      have := stages_length B A
      unfold stages at this
      rw [this, List.length_cons, Nat.succ_mul]; omega

theorem stages_cons (B : List (List Bool)) (x : Bool) : ∀ A : List (List Bool),
    stages (A.map (List.cons x)) B = (stages A B).map (List.cons x)
  | [] => rfl
  | a :: A => by
      unfold stages
      rw [List.map_cons, List.flatMap_cons, List.flatMap_cons, List.map_append, List.map_map]
      have := stages_cons B x A
      unfold stages at this
      rw [this]
      rfl

/-- E1. The listing of depth `p + q` IS the two-stage listing of depths `p` and `q`. -/
theorem allAddr_two_stages (q : ℕ) : ∀ p : ℕ, allAddr (p + q) = stages (allAddr p) (allAddr q)
  | 0 => by
      rw [Nat.zero_add]
      show allAddr q = (allAddr q).map (fun b => [] ++ b) ++ []
      rw [List.append_nil]
      exact (List.map_id' (allAddr q)).symm
  | p + 1 => by
      rw [show p + 1 + q = (p + q) + 1 by omega]
      show (allAddr (p + q)).map (List.cons true) ++ (allAddr (p + q)).map (List.cons false)
        = stages ((allAddr p).map (List.cons true) ++ (allAddr p).map (List.cons false)) (allAddr q)
      unfold stages
      rw [List.flatMap_append]
      have h1 := stages_cons (allAddr q) true (allAddr p)
      have h2 := stages_cons (allAddr q) false (allAddr p)
      unfold stages at h1 h2
      rw [h1, h2, allAddr_two_stages q p]
      rfl

/-- E1, the count: `2^(p+q) = 2^p · 2^q`, read off the listings -/
theorem two_stage_count (p q : ℕ) : (allAddr (p + q)).length = (allAddr p).length * (allAddr q).length := by
  rw [allAddr_two_stages, stages_length]

/-- E1, the price: every cost that adds on products prices the budget `2^(p+q)` as the sum of the stages' prices -/
theorem cost_two_stages {M : Type} [AddCommMonoid M] (c : ℕ+ → M)
    (add : ∀ a b, c (a * b) = c a + c b) (p q : ℕ) :
    c (2 ^ (p + q)) = c (2 ^ p) + c (2 ^ q) := by
  rw [pow_add, add]

/-- the price of a budget of depth `t` is `t · c(2)` (`RotaWhole.cost_pow`): one exchange rate -/
theorem cost_depth {R : Type} [CommRing R] (c : ℕ+ → R) (add : ∀ a b, c (a * b) = c a + c b)
    (t : ℕ) : c (2 ^ t) = (t : R) * c 2 :=
  RotaWhole.cost_pow c add 2 t

/-- E1 in the constructive logarithm: log `2^p` + log `2^q` is log `2^(p+q)`, cross-multiplied -/
theorem logRatio_two_stages (p q : ℕ) :
    LogRatio.Same (LogRatio.add (LogRatio.budget (2 ^ p)) (LogRatio.budget (2 ^ q)))
      (LogRatio.budget (2 ^ (p + q))) := by
  show ((2 : ℕ+) ^ p * 2 ^ q) * 1 = 2 ^ (p + q) * (1 * 1)
  rw [pow_add, one_mul]

/-! ## E2. THE BOOKS OF THE WHOLE POPULATION -/

def piBelow : ℕ → ℤ
  | 0 => 0
  | b + 1 => piBelow b + pr b

/-- the population: every ordered pair of stages `(a, b)`, `a, b ≥ 1`, of total depth at most `T`, listed box by box -/
def pop : ℕ → List (ℕ × ℕ)
  | 0 => cuts 0
  | T + 1 => pop T ++ cuts (T + 1)

/-- the books of the boxes: `Σ_{m ≤ T} r(m)` -/
def boxTotal : ℕ → ℤ
  | 0 => r 0
  | T + 1 => boxTotal T + r (T + 1)

/-- every pair of stages of total depth at most `T` is in the population; its box is its total -/
theorem mem_pop : ∀ (T : ℕ) (c : ℕ × ℕ), c ∈ pop T ↔ 1 ≤ c.1 ∧ 1 ≤ c.2 ∧ c.1 + c.2 ≤ T
  | 0, c => by
      show c ∈ cuts 0 ↔ _
      rw [mem_cuts]
      constructor
      · rintro ⟨h1, h2, h3⟩; exact ⟨h1, h2, by omega⟩
      · rintro ⟨h1, h2, h3⟩; exact ⟨h1, h2, by omega⟩
  | T + 1, c => by
      show c ∈ pop T ++ cuts (T + 1) ↔ _
      rw [List.mem_append, mem_pop T c, mem_cuts]
      constructor
      · rintro (⟨h1, h2, h3⟩ | ⟨h1, h2, h3⟩)
        · exact ⟨h1, h2, by omega⟩
        · exact ⟨h1, h2, by omega⟩
      · rintro ⟨h1, h2, h3⟩
        rcases Nat.lt_or_ge (c.1 + c.2) (T + 1) with h | h
        · exact Or.inl ⟨h1, h2, by omega⟩
        · exact Or.inr ⟨h1, h2, by omega⟩

/-- the population's good pairs are the boxes' totals: nothing lost -/
theorem pop_boxes : ∀ T : ℕ, sum (fun c => f c * g c) (pop T) = boxTotal T
  | 0 => rfl
  | T + 1 => by
      show sum (fun c => f c * g c) (pop T ++ cuts (T + 1)) = boxTotal T + r (T + 1)
      rw [sum_append, pop_boxes T]; rfl

theorem pr_zero : pr 0 = 0 := rfl

/-- E2. THE BOOKS OF THE WHOLE POPULATION. `Σ_{m ≤ T} r(m) = Σ_{a ≤ T} pr(a) · π(T − a)`: on the cuts `(a, b)` of `T + 1`, `piBelow b = π(T − a)`. -/
theorem books_whole : ∀ T : ℕ,
    boxTotal T = sum (fun c => pr c.1 * piBelow c.2) (cuts (T + 1))
  | 0 => rfl
  | T + 1 => by
      show boxTotal T + r (T + 1) = _
      rw [sum_step_one, books_whole T]
      show _ = sum (fun c => pr c.1 * (piBelow c.2 + pr c.2)) (cuts (T + 1)) + pr (T + 1) * (0 + pr 0)
      rw [pr_zero]
      have h : sum (fun c => pr c.1 * (piBelow c.2 + pr c.2)) (cuts (T + 1))
          = sum (fun c => pr c.1 * piBelow c.2) (cuts (T + 1)) + sum (fun c => f c * g c) (cuts (T + 1)) := by
        rw [← sum_add]; apply sum_congr_mem; intro c _; unfold f g; ring
      rw [h]; unfold r; ring

/-! ## E3. THE ODD BOXES -/

def e2 (k : ℕ) : ℤ := pr k * (1 - par k)

theorem e2_one : e2 1 = 0 := rfl
theorem e2_two : e2 2 = 1 := rfl

theorem e2_big {k : ℕ} (hk : 3 ≤ k) : e2 k = 0 := by
  unfold e2
  rcases pr_cases k with h | h
  · rw [h]; ring
  · have hp := (pr_eq_one_iff k).mp h
    have ho := odd_of_prime_ne_two hp (by omega)
    unfold par; rw [ho]; push_cast; ring

/-- on a cut of odd total one stage is even, so a good pair has a stage of depth `2` -/
theorem odd_cut_term {a b : ℕ} (h : (a + b) % 2 = 1) :
    pr a * pr b = e2 a * pr b + e2 b * pr a := by
  unfold e2 par
  rcases Nat.mod_two_eq_zero_or_one a with ha | ha
  · rw [ha, show b % 2 = 1 by omega]; push_cast; ring
  · rw [ha, show b % 2 = 0 by omega]; push_cast; ring

/-- the mirror on the cuts, for any reading of the pair -/
theorem sum_swap (F : ℕ × ℕ → ℤ) (m : ℕ) :
    sum (fun c => F c.swap) (cuts m) = sum F (cuts m) := by
  have h : sum (fun c => F c.swap) (cuts m) = sum F ((cuts m).map Prod.swap) := by
    rw [sum_map]
  rw [h]; unfold cuts; rw [cuts_swap, sum_reverse]

/-- the cuts of `b + 3` whose first stage has depth `2` and whose second stage is atomic -/
theorem sum_e2_first (b : ℕ) : sum (fun c => e2 c.1 * pr c.2) (cuts (b + 3)) = pr (b + 1) := by
  rw [cuts_step_centre]
  show e2 1 * pr (b + 2) + (e2 2 * pr (b + 1)
    + sum (fun c => e2 c.1 * pr c.2) ((cuts (b + 1)).map (fun c => (c.1 + 2, c.2)))) = _
  rw [sum_map]
  have h0 : sum (fun y => e2 (y.1 + 2) * pr y.2) (cuts (b + 1)) = 0 := by
    apply sum_zero_mem
    intro c hc
    have := (mem_cuts _ c).mp hc
    show e2 (c.1 + 2) * pr c.2 = 0
    rw [e2_big (by omega)]; ring
  rw [h0, e2_one, e2_two]; ring

/-- the small case: box `1` is empty -/
theorem r_one : r 1 = 0 := rfl

/-- E3. THE ODD BOXES ARE DETERMINED: `r(2j + 3) = 2·pr(2j + 1)` (with `j = k − 1`, `r(2k + 1) = 2·pr(2k − 1)` for `k ≥ 1`). -/
theorem r_odd (j : ℕ) : r (2 * j + 3) = 2 * pr (2 * j + 1) := by
  unfold r
  have h1 : sum (fun c => f c * g c) (cuts (2 * j + 3))
      = sum (fun c => e2 c.1 * pr c.2) (cuts (2 * j + 3))
        + sum (fun c => e2 c.2 * pr c.1) (cuts (2 * j + 3)) := by
    rw [← sum_add]; apply sum_congr_mem; intro c hc
    have := ((mem_cuts _ c).mp hc).2.2
    unfold f g; exact odd_cut_term (by omega)
  have hs : sum (fun c => e2 c.2 * pr c.1) (cuts (2 * j + 3))
      = sum (fun c => e2 c.1 * pr c.2) (cuts (2 * j + 3)) :=
    sum_swap (fun d : ℕ × ℕ => e2 d.1 * pr d.2) (2 * j + 3)
  rw [h1, hs, sum_e2_first]; ring

/-- the even boxes' total: `Σ_{n ≤ N} r(2n)` -/
def evenBoxes : ℕ → ℤ
  | 0 => r 0
  | N + 1 => evenBoxes N + r (2 * N + 2)

/-- the odd atomic depths below `2N`: `pr 1 + pr 3 + … + pr (2N − 1)` -/
def oddPi : ℕ → ℤ
  | 0 => 0
  | N + 1 => oddPi N + pr (2 * N + 1)

/-- the books split by parity: the odd boxes carry `2·oddPi` -/
theorem box_parity_split : ∀ N : ℕ, boxTotal (2 * N + 1) = evenBoxes N + 2 * oddPi N
  | 0 => by
      show r 0 + r 1 = r 0 + 2 * 0
      rw [r_one]; ring
  | N + 1 => by
      show boxTotal (2 * N + 1) + r (2 * N + 1 + 1) + r (2 * N + 1 + 1 + 1)
        = evenBoxes N + r (2 * N + 2) + 2 * (oddPi N + pr (2 * N + 1))
      rw [box_parity_split N, show 2 * N + 1 + 1 + 1 = 2 * N + 3 from rfl, r_odd,
        show 2 * N + 1 + 1 = 2 * N + 2 from rfl]
      ring

/-- E3. The even boxes' total is E2 less the odd boxes, an exact whole number in `pr` and `π`. -/
theorem even_boxes_books (N : ℕ) :
    evenBoxes N = sum (fun c => pr c.1 * piBelow c.2) (cuts (2 * N + 2)) - 2 * oddPi N := by
  have h := box_parity_split N
  rw [books_whole] at h
  rw [show 2 * N + 2 = 2 * N + 1 + 1 from rfl, h]; ring

/-- the atomic depths below `2N + 4`: the odd ones and depth `2` -/
theorem piBelow_parity : ∀ N : ℕ, piBelow (2 * N + 4) = oddPi (N + 2) + 1
  | 0 => rfl
  | N + 1 => by
      show piBelow (2 * N + 4) + pr (2 * N + 4) + pr (2 * N + 5) = oddPi (N + 2) + pr (2 * N + 5) + 1
      rw [piBelow_parity N, pr_step_station]; ring

/-- E3 in `π` alone: `Σ_{n ≤ N + 2} r(2n) = Σ_{a} pr(a)·π(2N + 5 − a) − 2·(π(2N + 3) − 1)` -/
theorem even_boxes_by_pi (N : ℕ) :
    evenBoxes (N + 2) = sum (fun c => pr c.1 * piBelow c.2) (cuts (2 * N + 6))
      - 2 * (piBelow (2 * N + 4) - 1) := by
  rw [even_boxes_books, piBelow_parity, show 2 * (N + 2) + 2 = 2 * N + 6 by ring]
  ring

/-! ## E4. THE EQUAL PARTITION AND THE SWAP -/

theorem centre_is_equal_partition (k : ℕ) : place (k + 1) (0, true) = (k + 1, k + 1) := rfl

/-- E4. THE SWAP CONSERVES THE BUDGET: every signed offset from the centre prices as the equal partition `(n, n)`. -/
theorem swap_conserves {M : Type} [AddCommMonoid M] (c : ℕ+ → M)
    (add : ∀ a b, c (a * b) = c a + c b) (n : ℕ) (x : ℕ × Bool) (hx : x.1 ≤ n) :
    c (2 ^ (place n x).1) + c (2 ^ (place n x).2) = c (2 ^ n) + c (2 ^ n) := by
  rw [← cost_two_stages c add, ← cost_two_stages c add, place_budget n x hx, two_mul]

/-- E4. Moving `d` rounds from one stage to the other leaves the price unchanged. -/
theorem move_conserves {M : Type} [AddCommMonoid M] (c : ℕ+ → M)
    (add : ∀ a b, c (a * b) = c a + c b) (p q d : ℕ) :
    c (2 ^ p) + c (2 ^ (q + d)) = c (2 ^ (p + d)) + c (2 ^ q) := by
  rw [← cost_two_stages c add, ← cost_two_stages c add, show p + (q + d) = p + d + q by omega]

/-- E4. THE BOOKS OF THE WALK: every two-stage description of depth `m` costs `c(2^m)`. -/
theorem walk_books {R : Type} [CommRing R] (c : ℕ+ → R) (add : ∀ a b, c (a * b) = c a + c b)
    (m : ℕ) :
    sum (fun x => c (2 ^ x.1) + c (2 ^ x.2)) (cuts m) = cnt (cuts m) * c (2 ^ m) := by
  rw [mul_comm (cnt (cuts m) : R) (c (2 ^ m)), ← sum_const]
  apply sum_congr_mem
  intro x hx
  rw [← cost_two_stages c add, ((mem_cuts m x).mp hx).2.2]

/-- E4 read from the centre: over the signed offsets of `2n`, every description costs what the
equal partition `(n, n)` costs. Here `n = k + 1`. -/
theorem walk_books_centre {R : Type} [CommRing R] (c : ℕ+ → R)
    (add : ∀ a b, c (a * b) = c a + c b) (k : ℕ) :
    sum (fun x => c (2 ^ (place (k + 1) x).1) + c (2 ^ (place (k + 1) x).2)) (offsets (k + 1))
      = cnt (offsets (k + 1)) * (c (2 ^ (k + 1)) + c (2 ^ (k + 1))) := by
  have h := walk_books c add (2 * (k + 1))
  rw [cuts_by_offsets, sum_map, cnt_map, two_mul, cost_two_stages c add] at h
  exact h

/-! ## E5. THE COST THAT ADDS: the prime record's length -/

theorem omega_two_stages {p q : ℕ} (hp : 0 < p) (hq : 0 < q) : rlen (p * q) = rlen p + rlen q :=
  rlen_mul hp hq

/-- E5. with both stages at least `2` the reading is at least `2` -/
theorem omega_floor {p q : ℕ} (hp : 2 ≤ p) (hq : 2 ≤ q) : 2 ≤ rlen (p * q) := by
  rw [rlen_mul (by omega) (by omega)]
  have := rlen_pos hp; have := rlen_pos hq; omega

/-- E5. a two-stage description is good exactly at the least value `2` -/
theorem atomic_iff_omega_two {p q : ℕ} (hp : 2 ≤ p) (hq : 2 ≤ q) :
    (Nat.Prime p ∧ Nat.Prime q) ↔ rlen (p * q) = 2 :=
  good_iff_rlen_two hp hq

/-- E5. the books of `Ω` over the box `b + 1`: `Σ (Ω(a) + Ω(b)) = 2·Ω(b!)` -/
theorem omega_box_books (b : ℕ) :
    sum (fun c => (rlen c.1 : ℤ) + rlen c.2) (cuts (b + 1)) = 2 * (rlen (Nat.factorial b) : ℤ) := by
  rw [sum_add, sum_snd_eq_sum_fst (fun k => (rlen k : ℤ)), rlen_row]; ring

/-- E5. THE BOOKS OF `Ω` OVER THE WALK FROM THE CENTRE of `2n` (`n = k + 1`): `Σ_e (Ω(n − e) + Ω(n + e)) + Ω(n) = Ω((2n − 1)!)`. -/
theorem omega_walk_books (k : ℕ) :
    sum (fun c => (rlen c.1 : ℤ) + rlen (c.2 + (k + 1))) (cuts (k + 1)) + (rlen (k + 1) : ℤ)
      = (rlen (Nat.factorial (2 * k + 1)) : ℤ) := by
  rw [← within_record_total]
  have h : sum (fun c => (rlen c.1 : ℤ) + rlen (c.2 + (k + 1))) (cuts (k + 1))
      = sum (fun c => (rlen (c.1 * (c.2 + (k + 1))) : ℤ)) (cuts (k + 1)) := by
    apply sum_congr_mem
    intro c hc
    have := (mem_cuts _ c).mp hc
    rw [rlen_mul (by omega) (by omega)]; push_cast; rfl
  rw [h]

/-! ## F1. SCALES -/

theorem scale_mem {k m : ℕ} (hk : 0 < k) {c : ℕ × ℕ} (hc : c ∈ cuts m) :
    (k * c.1, k * c.2) ∈ cuts (k * m) := by
  obtain ⟨h1, h2, h3⟩ := (mem_cuts m c).mp hc
  refine (mem_cuts _ _).mpr ⟨?_, ?_, ?_⟩
  · show 1 ≤ k * c.1; exact Nat.mul_pos hk h1
  · show 1 ≤ k * c.2; exact Nat.mul_pos hk h2
  · show k * c.1 + k * c.2 = k * m; rw [← Nat.mul_add, h3]

/-- F1. at scale `k` the reading shifts by the constant `2·Ω(k)` -/
theorem omega_scale {k a b : ℕ} (hk : 0 < k) (ha : 0 < a) (hb : 0 < b) :
    rlen (k * a) + rlen (k * b) = 2 * rlen k + (rlen a + rlen b) := by
  rw [rlen_mul hk ha, rlen_mul hk hb]; omega

/-- F1. the scaled copy of a good pair sits at the least value `2·Ω(k) + 2` -/
theorem scaled_atomic_iff {k a b : ℕ} (hk : 0 < k) (ha : 2 ≤ a) (hb : 2 ≤ b) :
    (Nat.Prime a ∧ Nat.Prime b) ↔ rlen (k * a) + rlen (k * b) = 2 * rlen k + 2 := by
  rw [omega_scale hk (by omega) (by omega), ← rlen_mul (by omega) (by omega)]
  rw [good_iff_rlen_two ha hb]
  constructor
  · intro h; rw [h]
  · intro h; omega

/-- F1. THE BOOKS AT SCALE `k`: the scaled box carries its own books plus `2·Ω(k)` per pair; the excess over the least value is the same at every scale. -/
theorem scale_books {k : ℕ} (hk : 0 < k) (b : ℕ) :
    sum (fun c => (rlen (k * c.1) : ℤ) + rlen (k * c.2)) (cuts (b + 1))
      = 2 * (rlen k : ℤ) * b + 2 * (rlen (Nat.factorial b) : ℤ) := by
  have h : sum (fun c => (rlen (k * c.1) : ℤ) + rlen (k * c.2)) (cuts (b + 1))
      = sum (fun c => (fun _ => 2 * (rlen k : ℤ)) c + ((rlen c.1 : ℤ) + rlen c.2)) (cuts (b + 1)) := by
    apply sum_congr_mem
    intro c hc
    have := (mem_cuts _ c).mp hc
    have e := omega_scale hk (show 0 < c.1 by omega) (show 0 < c.2 by omega)
    show (rlen (k * c.1) : ℤ) + rlen (k * c.2) = 2 * (rlen k : ℤ) + ((rlen c.1 : ℤ) + rlen c.2)
    rw [← Nat.cast_add, e]; push_cast; ring
  rw [h, sum_add, sum_const, omega_box_books, cnt_cuts, Nat.add_sub_cancel]

/-- F1. the budget's price at scale `k` is `k` times the price at scale `1` -/
theorem cost_scale {R : Type} [CommRing R] (c : ℕ+ → R) (add : ∀ a b, c (a * b) = c a + c b)
    (k p q : ℕ) :
    c (2 ^ (k * p)) + c (2 ^ (k * q)) = (k : R) * (c (2 ^ p) + c (2 ^ q)) := by
  rw [Nat.mul_comm k p, Nat.mul_comm k q, pow_mul, pow_mul, RotaWhole.cost_pow c add (2 ^ p) k,
    RotaWhole.cost_pow c add (2 ^ q) k]; ring

theorem rlen_four : rlen 4 = 2 := by
  rw [show (4 : ℕ) = 2 * 2 from rfl, rlen_mul (by decide) (by decide),
    rlen_prime ((pr_eq_one_iff 2).mp rfl)]

theorem rlen_five : rlen 5 = 1 := rlen_prime ((pr_eq_one_iff 5).mp rfl)

/-- F1. `Ω` read as a cost on `ℕ+` adds on products -/
theorem omega_adds (a b : ℕ+) : rlen ((a * b : ℕ+) : ℕ) = rlen a + rlen b := by
  rw [PNat.mul_coe]; exact rlen_mul a.pos b.pos

/-- F1. `Ω` is not monotone (`Ω(5) < Ω(4)`), so the trapping's hypothesis `mono` fails for it -/
theorem omega_not_monotone : ¬ ∀ a b : ℕ+, a ≤ b → rlen a ≤ rlen b := by
  intro h
  have := h 4 5 (by decide)
  rw [show ((4 : ℕ+) : ℕ) = 4 from rfl, show ((5 : ℕ+) : ℕ) = 5 from rfl, rlen_four, rlen_five] at this
  omega

/-! ## F2. HALVES AND JOINS -/

/-- F2. THE JOIN OF THE TWO HALVES OF ONE BOX (centre cut aside): the whole's covariance is four times the half's, less the square of the halves' relative drift. -/
theorem join_halves (k : ℕ) :
    cov f g (half (k + 1) ++ ((half (k + 1)).map Prod.swap).reverse)
      = 4 * cov f g (half (k + 1))
        - (sum g (half (k + 1)) - sum f (half (k + 1))) * (sum g (half (k + 1)) - sum f (half (k + 1))) := by
  have hc : (cnt (((half (k + 1)).map Prod.swap).reverse) : ℤ) = cnt (half (k + 1)) := by
    rw [cnt_eq_sum, cnt_eq_sum, sum_reverse, sum_map]
  have hfg : sum (fun c => f c * g c) (((half (k + 1)).map Prod.swap).reverse)
      = sum (fun c => f c * g c) (half (k + 1)) := by
    rw [sum_reverse, sum_map]; exact sum_congr_mem _ _ _ (fun c _ => fg_swap c)
  have hf : sum f (((half (k + 1)).map Prod.swap).reverse) = sum g (half (k + 1)) := by
    rw [sum_reverse, sum_map]; rfl
  have hg : sum g (((half (k + 1)).map Prod.swap).reverse) = sum f (half (k + 1)) := by
    rw [sum_reverse, sum_map]; rfl
  unfold cov
  rw [cnt_append, sum_append, sum_append, sum_append, hc, hfg, hf, hg]
  ring

/-- F2. the half's covariance holds `h(n)`: `cov = (n − 1)·h(n) − Σf · Σg` -/
theorem half_cov (k : ℕ) :
    cov f g (half (k + 1)) = (k : ℤ) * halfR (k + 1) - sum f (half (k + 1)) * sum g (half (k + 1)) := by
  have hc : (cnt (half (k + 1)) : ℤ) = k := by
    unfold half; rw [cnt_map, cnt_cuts, Nat.add_sub_cancel]
  have hh : sum (fun c => f c * g c) (half (k + 1)) = halfR (k + 1) := by
    unfold half halfR; rw [sum_map]; rfl
  unfold cov; rw [hc, hh]

/-! ## F3. ONE BOX AGAINST ITS BUDGET -/

theorem box_books_upper (m : ℕ) :
    piC m = r m + sum (fun c => f c * (1 - g c)) (cuts m) := by
  unfold piC r; rw [← sum_add]; apply sum_congr_mem; intro c _; ring

theorem f_one_sub_g_nonneg : ∀ L : List (ℕ × ℕ), 0 ≤ sum (fun c => f c * (1 - g c)) L
  | [] => le_refl _
  | x :: L => by
      show 0 ≤ f x * (1 - g x) + sum (fun c => f c * (1 - g c)) L
      have := f_one_sub_g_nonneg L
      have hx : 0 ≤ f x * (1 - g x) := by
        unfold f g
        rcases pr_cases x.1 with h1 | h1 <;> rcases pr_cases x.2 with h2 | h2 <;> rw [h1, h2] <;> decide
      omega

/-- F3. a box never holds more than the atomic first stages of its cuts -/
theorem box_le_pi (m : ℕ) : r m ≤ piC m := by
  rw [box_books_upper m]; have := f_one_sub_g_nonneg (cuts m); omega

/-- F3 on the whole population: the pairs whose first stage is atomic are the good pairs plus the
pairs whose second stage is not atomic (the slack of the boxes' upper bounds). -/
theorem pop_slack (T : ℕ) :
    sum f (pop T) = boxTotal T + sum (fun c => f c * (1 - g c)) (pop T) := by
  rw [← pop_boxes, ← sum_add]; apply sum_congr_mem; intro c _; ring

/-- the odd box read from its centre: `r(2M + 1) = 2 · Σ_{(a,b) ∈ cuts (M + 1)} pr a · pr (b + M)` -/
theorem r_odd_centre (M : ℕ) :
    r (2 * M + 1) = 2 * sum (fun c => pr c.1 * pr (c.2 + M)) (cuts (M + 1)) := by
  have hturn := cutsFrom_turn M M
  have hsplit : cuts (2 * M + 1) = (cutsFrom 1 M).map (fun x => (x.1, x.2 + M)) ++ cutsFrom (1 + M) M := by
    show cutsFrom 1 (2 * M + 1 - 1) = _
    rw [show 2 * M + 1 - 1 = M + M by omega, cutsFrom_add M 1 M]
  have hsecond : sum (fun c => f c * g c) (cutsFrom (1 + M) M)
      = sum (fun c => f c * g c) ((cutsFrom 1 M).map (fun x => (x.1, x.2 + M))) := by
    rw [← hturn, sum_reverse, sum_map, show 1 + M = M + 1 by omega]
    exact (sum_congr_mem _ _ _ (fun c _ => fg_swap c)).symm
  unfold r
  rw [hsplit, sum_append, hsecond, sum_map]
  show sum (fun y => pr y.1 * pr (y.2 + M)) (cutsFrom 1 M) + sum (fun y => pr y.1 * pr (y.2 + M)) (cutsFrom 1 M)
    = 2 * sum (fun c => pr c.1 * pr (c.2 + M)) (cutsFrom 1 M)
  ring

/-- F2. THE JOIN OF TWO HALVES, on the whole population: the pairs of total depth at most `2M`,
plus the square of the half's count `π(M)·π(M)` (both stages at most `M`), are twice the pairs
whose first stage is at most `M`. -/
theorem halves_join_books : ∀ M : ℕ,
    boxTotal (2 * M) + piBelow (M + 1) * piBelow (M + 1)
      = 2 * sum (fun c => pr c.1 * piBelow (c.2 + M)) (cuts (M + 1))
  | 0 => rfl
  | M + 1 => by
      have ih := eq_sub_of_add_eq (halves_join_books M)
      have ho := r_odd_centre M
      have he := r_centre M
      have hA : sum (fun c => pr c.1 * piBelow (c.2 + (M + 1))) (cuts (M + 2))
          = sum (fun c => pr c.1 * piBelow (c.2 + M)) (cuts (M + 1))
            + sum (fun c => pr c.1 * pr (c.2 + M)) (cuts (M + 1))
            + halfR (M + 1) + pr (M + 1) * (piBelow (M + 1) + pr (M + 1)) := by
        rw [sum_step_one]
        have h1 : sum (fun c => pr (c.1, c.2 + 1).1 * piBelow ((c.1, c.2 + 1).2 + (M + 1))) (cuts (M + 1))
            = sum (fun c => pr c.1 * piBelow (c.2 + M)) (cuts (M + 1))
              + sum (fun c => pr c.1 * pr (c.2 + M)) (cuts (M + 1)) + halfR (M + 1) := by
          unfold halfR
          rw [← sum_add, ← sum_add]
          apply sum_congr_mem
          intro c _
          show pr c.1 * piBelow (c.2 + 1 + (M + 1)) = _
          rw [show c.2 + 1 + (M + 1) = c.2 + M + 1 + 1 by omega]
          show pr c.1 * (piBelow (c.2 + M) + pr (c.2 + M) + pr (c.2 + M + 1)) = _
          rw [show c.2 + M + 1 = c.2 + (M + 1) by omega]; ring
        have hlast : pr (M + 1, 1).1 * piBelow ((M + 1, 1).2 + (M + 1))
            = pr (M + 1) * (piBelow (M + 1) + pr (M + 1)) := by
          show pr (M + 1) * piBelow (1 + (M + 1)) = _
          rw [show 1 + (M + 1) = M + 1 + 1 by omega]; rfl
        rw [h1, hlast]
      show boxTotal (2 * M) + r (2 * M + 1) + r (2 * M + 1 + 1)
          + (piBelow (M + 1) + pr (M + 1)) * (piBelow (M + 1) + pr (M + 1))
          = 2 * sum (fun c => pr c.1 * piBelow (c.2 + (M + 1))) (cuts (M + 2))
      rw [hA, show 2 * M + 1 + 1 = 2 * (M + 1) by ring, he, ho, ih]
      ring

end TwoStages
end InformationTheory
