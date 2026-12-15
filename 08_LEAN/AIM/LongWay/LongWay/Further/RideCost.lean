-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Further.StationInstances
public import LongWay.Further.StationMirror

/-!
# A ride on a mode is a factoring of its cost: the cavity's population regrouped by cost

THE RULE OF THIS FILE (as in `OneBudget`). The only data of a statement are the cavity, a list `C`
of mode labels, and ONE budget `E` (and, in (D3), a number `n` with its own prime families). The
multiplicity and the cost at a cost `n` are definitions computed from `C`: the pairs (mode, ride)
that land on `n`, counted. No statement takes a count, an occupancy or a multiplicity as an
argument.

THE POPULATION. A unit of the cavity's population at budget `E` is a pair `(i, k)`: a mode `i`
(label `fᵢ ≥ 1`) and a ride `k ∈ posRides fᵢ E` (`k ≥ 1`, `k·fᵢ ≤ E`). What the pair takes from the
budget is its COST `k·fᵢ`, a whole number in `1..E`. Telling the pairs apart at once by their cost
is telling them apart in two stages (first the mode, then the ride) read at once.

(D1) THE REGROUPING. `landing f n` is the number of rides of the mode of label `f`, at the budget
`n`, that spend all of `n`: the pairs of that mode landing on the cost `n`. For every target
`F` in an additive commutative monoid, the double sum over the pairs is the sum over the costs
`1..E`, each with its fibre: `regroup_label` (the summand may also read the mode's label) and
`regroup_cost` (`Σ_i Σ_k F(k·fᵢ) = Σ_{n=1..E} waysC C n • F n`, `waysC C n` the pairs on `n`). The
fibre of one mode over `n` does not depend on the budget once `n ≤ E` (`fibre_budget`); it is one
exactly when the remainder of `n` by `f` is zero (`landing_eq`), so `waysC C n` is the number of
modes whose label divides `n` (`waysC_eq`) and `costC C n` their labels' sum (`costC_eq`).

(D2) OCCUPANCY AND ENERGY BY COST. With `OneBudget.rides_any`:
`Σ_i ridesOn i C E = Σ_{n=1..E} waysC C n × Ω(C, E − n)` (`occupancy_by_cost`). With
`OneBudget.energy_books`: `E × Ω(C, E) = Σ_{n=1..E} costC C n × Ω(C, E − n)` (`energy_by_cost`).

(D3) THE WHOLE CAVITY. For the labels `1..E`, each once, and `1 ≤ n ≤ E`: `waysC` at `n` is the
number of divisors of `n` and `costC` their sum (`whole_ways`, `whole_cost`, the divisors listed
as `divisorsC n`). The divisors of `n` are exactly the products of the atoms occupied by the
records over `n`'s prime atoms, one level up in `Station.number n` (`divisors_station`), and the
list of them has no repeats (`divisorsC_nodup`): the multiplicity at the cost `n` is the number of
distinct occupied products (`whole_station`).

(D4) THE LEFTOVER ON THE PLATFORM. A mode of label `f ≥ 1` offered the budget `E` takes `E / f`
rides (`rides_length`) and leaves `E % f`: `f × rides + leftover = E` (`one_mode`). Every mode of
the cavity is offered the whole budget, so the cost books plus the leftovers are the modes times
the budget: `Σ_{n=1..E} costC C n + Σ_{f ∈ C} E % f = |C| × E` (`population_books`); for the labels
`1..E`, the divisor sums plus the leftovers are the budget squared (`whole_books`).

(D6) ONE BUS AT EVERY LEVEL. A bus of size `p ≥ 2` offered the budget `N` takes `N / p` rides and
leaves `N % p`; the rides are a budget offered to the same bus one level up, and so on until the
rides run out. `busRides p N` adds the rides of every level and `busLeft p N` the leftovers of
every level, both computed from `N` and `p` by recursion on the budget (each is `0` at `N = 0`; the
recursion runs while `1 < p`). THE LAW: `(p − 1) × busRides p N + busLeft p N = N` (`bus_law`; the
subtraction does not truncate, `p ≥ 2`): the leftover law `one_mode` read at every level of one bus.
THE LEVELS: the rides of every level are the rides the budget allows at the labels `p, p², …`, each
`(posRides (p^j) N).length = N / p^j` (`bus_levels`, through `bus_levels_below` for any number of
levels past which the budget is spent). THE DIGITS: the leftovers, listed level by level, are the
base-`p` digits of `N` (`busDigits`, each below `p`: `digits_below`), and `busLeft p N` is their sum
(`bus_digits`).

(D7) THE BIN OF ONE BUS. Every ticket `n` in `1..N` puts into the bin of a prime `p` one ball for
each time `p` rides in its prime record `factorListC n`. A ball is a (ticket, level) pair. By level,
the bin is the cavity of the labels `p, p², …, p^N` (`busLabels`) at the budget `N`, and its pairs
are the one-bus rides (`bin_by_level`, the regrouping at the summand one). By ticket, the pairs
landing on `n` are the levels `j ≥ 1` with `p^j` dividing `n`, which are as many as the times `p`
occurs in `n`'s record (`waysC_record`, through `pow_dvd_record`: over a list of primes `p^j` divides
the product exactly when `j` is at most the count of `p`). So the bin holds the one-bus rides
(`bin_rides`) and `(p − 1) × bin + busLeft p N = N` (`bin_law`). The bus of two at the budget `2^t`
leaves one passenger (`busLeft_two_pow`), so its bin plus one is `2^t` (`bin_two_pow`).

No limit, no real number, no division of quantities. No statement here uses `Classical.choice`.

## Main statements
* `RideCost.regroup`, `mode_regroup`, `regroup_label`, `regroup_cost` — (D1).
* `RideCost.fibre_budget`, `landing_eq`, `waysC_eq`, `costC_eq` — (D1), the fibre read.
* `RideCost.occupancy_by_cost`, `energy_by_cost` — (D2).
* `RideCost.whole_ways`, `whole_cost`, `dvd_record`, `divisors_station`, `divisorsC_nodup`,
  `whole_station` — (D3).
* `RideCost.rides_length`, `one_mode`, `population_books`, `whole_books` — (D4).
* `RideCost.busRides`, `busLeft`, `busDigits`, `bus_law`, `bus_levels_below`, `bus_levels`,
  `bus_digits`, `digits_below` — (D6).
* `RideCost.busLabels`, `bin_by_level`, `pow_dvd_record`, `waysC_record`, `bin_rides`, `bin_law`,
  `busLeft_two_pow`, `bin_two_pow` — (D7).
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace RideCost

open TwoReadings (sum sum_add sum_map sum_comm sum_congr_mem sum_ext sum_zero_mem sum_mul_left
  sum_mul_right sum_filter_cons)
open OneBudget (posRides Omega ridesOn rides_any energy_books range_lt filter_nil_of
  mem_posRides_le)
open PlanckLaw (sumBelow)
open Station (occ number sum_range map_getD_range filter_nil_of_all occ_sublist number_record)

/-! ## The costs `1..E` -/

/-- the costs `1, …, E` have no repeats -/
theorem costs_nodup (E : ℕ) : ((List.range E).map Nat.succ).Nodup :=
  (List.Pairwise.map Nat.succ (fun _ _ h => Nat.succ_lt_succ h) (range_lt E)).imp Nat.ne_of_lt

theorem mem_costs {n E : ℕ} (h1 : 1 ≤ n) (h2 : n ≤ E) : n ∈ (List.range E).map Nat.succ :=
  List.mem_map.2 ⟨n - 1, List.mem_range.2 (by omega), by show n - 1 + 1 = n; omega⟩

theorem costs_mem {n E : ℕ} (h : n ∈ (List.range E).map Nat.succ) : 1 ≤ n ∧ n ≤ E := by
  obtain ⟨j, hj, rfl⟩ := List.mem_map.1 h
  exact ⟨Nat.succ_pos j, List.mem_range.1 hj⟩

/-- the costs above `n` add nothing to a reading that vanishes there -/
theorem costs_extend (n d : ℕ) (p : ℕ → Bool) (h : ∀ j, p (n + j + 1) = false) :
    ((List.range (n + d)).map Nat.succ).filter p = ((List.range n).map Nat.succ).filter p := by
  have hnil : (((List.range d).map (n + ·)).map Nat.succ).filter p = [] :=
    filter_nil_of_all p _ (fun x hx => by
      obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
      obtain ⟨j, _, rfl⟩ := List.mem_map.1 hy
      exact h j)
  rw [List.range_add, List.map_append, List.filter_append, hnil, List.append_nil]

/-- a ride `k ≥ 1` -/
theorem posRides_pos {f E k : ℕ} (h : k ∈ posRides f E) : 1 ≤ k := by
  obtain ⟨j, _, rfl⟩ := List.mem_map.1 (List.mem_filter.1 h).1
  exact Nat.succ_pos j

/-! ## (D1) The regrouping of a list by a whole-number key -/

section Regroup
variable {α : Type} {M : Type} [AddCommMonoid M]

theorem length_filter_cons (p : α → Bool) (x : α) (L : List α) :
    ((x :: L).filter p).length = cond (p x) 1 0 + (L.filter p).length := by
  cases h : p x
  · rw [List.filter_cons_of_neg (by rw [h]; exact Bool.false_ne_true)]
    exact (Nat.zero_add _).symm
  · rw [List.filter_cons_of_pos h, List.length_cons]
    exact Nat.add_comm _ _

/-- a sum of multiples of one element -/
theorem sum_smul_const (a : α → ℕ) (y : M) : ∀ L : List α,
    sum (fun x => a x • y) L = sum a L • y
  | [] => (zero_nsmul y).symm
  | x :: L => by
      show a x • y + sum (fun x => a x • y) L = (a x + sum a L) • y
      rw [sum_smul_const a y L, add_nsmul]

/-- ONE HIT: over a list of costs with no repeats, the reading that is one at the cost `m` and
zero elsewhere picks out the term at `m` -/
theorem sum_hit (H : ℕ → M) (m : ℕ) : ∀ N : List ℕ, N.Nodup → m ∈ N →
    sum (fun n => cond (Nat.beq m n) 1 0 • H n) N = H m
  | [], _, h => absurd h List.not_mem_nil
  | y :: N, hN, hm => by
      have hy : y ∉ N := (List.nodup_cons.1 hN).1
      have hN' : N.Nodup := (List.nodup_cons.1 hN).2
      show cond (Nat.beq m y) 1 0 • H y + sum (fun n => cond (Nat.beq m n) 1 0 • H n) N = H m
      cases e : Nat.beq m y
      · have hm' : m ∈ N := by
          rcases List.mem_cons.1 hm with h | h
          · exact absurd h (Nat.ne_of_beq_eq_false e)
          · exact h
        rw [sum_hit H m N hN' hm']
        show (0 : ℕ) • H y + H m = H m
        rw [zero_nsmul, zero_add]
      · have hmy : m = y := Nat.eq_of_beq_eq_true e
        rw [← hmy] at hy
        rw [← hmy, sum_zero_mem _ N (fun n hn => ?_)]
        · show (1 : ℕ) • H m + 0 = H m
          rw [one_nsmul, add_zero]
        · cases e2 : Nat.beq m n
          · show (0 : ℕ) • H n = 0
            exact zero_nsmul (H n)
          · rw [← Nat.eq_of_beq_eq_true e2] at hn
            exact absurd hn hy

/-- THE REGROUPING OF A LIST BY A KEY: when every key lies in a list of costs with no repeats,
the sum over the list is the sum over the costs, each with the number of members on it -/
theorem regroup (c : α → ℕ) (H : ℕ → M) (N : List ℕ) (hN : N.Nodup) :
    ∀ L : List α, (∀ x ∈ L, c x ∈ N) →
      sum (fun x => H (c x)) L = sum (fun n => (L.filter fun x => Nat.beq (c x) n).length • H n) N
  | [], _ => (sum_zero_mem _ N (fun n _ => zero_nsmul (H n))).symm
  | x :: L, hL => by
      have ih := regroup c H N hN L (fun y hy => hL y (List.mem_cons_of_mem x hy))
      show H (c x) + sum (fun x => H (c x)) L = _
      rw [ih]
      have hs : (fun n => ((x :: L).filter fun x => Nat.beq (c x) n).length • H n)
          = fun n => cond (Nat.beq (c x) n) 1 0 • H n
              + (L.filter fun x => Nat.beq (c x) n).length • H n :=
        funext fun n => by rw [length_filter_cons, add_nsmul]
      rw [hs, sum_add, sum_hit H (c x) N hN (hL x (List.mem_cons_self ..))]

end Regroup

/-! ## The fibre of one mode -/

/-- THE FIBRE OF ONE MODE OVER A COST: the rides of the mode of label `f`, at the budget `n`,
that spend all of `n` -/
def landing (f n : ℕ) : ℕ := ((posRides f n).filter fun k => Nat.beq (k * f) n).length

/-- THE MULTIPLICITY AT A COST: the (mode, ride) pairs of the cavity that land on the cost `n` -/
def waysC (C : List ℕ) (n : ℕ) : ℕ := sum (fun f => landing f n) C

/-- THE COST BOOKS AT A COST: each pair landing on `n` brings its mode's label -/
def costC (C : List ℕ) (n : ℕ) : ℕ := sum (fun f => landing f n * f) C

/-- the rides on `n` among the rides a budget `E` allows are those among `1..E` -/
theorem posRides_filter_cost (f E n : ℕ) (hn : n ≤ E) :
    (posRides f E).filter (fun k => Nat.beq (k * f) n)
      = ((List.range E).map Nat.succ).filter (fun k => Nat.beq (k * f) n) := by
  rw [posRides, List.filter_filter]
  refine List.filter_congr (fun k _ => ?_)
  show (Nat.beq (k * f) n && Nat.ble (k * f) E) = Nat.beq (k * f) n
  cases h : Nat.beq (k * f) n
  · rfl
  · show (true && Nat.ble (k * f) E) = true
    rw [Nat.ble_eq_true_of_le (by rw [Nat.eq_of_beq_eq_true h]; exact hn)]
    rfl

/-- THE FIBRE DOES NOT DEPEND ON THE BUDGET: once `n ≤ E`, the rides of the mode of label `f` that
land on `n` at the budget `E` are as many as at the budget `n` -/
theorem fibre_budget (f E n : ℕ) (hf : 1 ≤ f) (hn : n ≤ E) :
    ((posRides f E).filter fun k => Nat.beq (k * f) n).length = landing f n := by
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hn
  rw [landing, posRides_filter_cost f (n + d) n hn, posRides_filter_cost f n n (Nat.le_refl n),
    costs_extend n d _ (fun j => ?_)]
  show Nat.beq ((n + j + 1) * f) n = false
  cases h : Nat.beq ((n + j + 1) * f) n
  · rfl
  · have h2 := Nat.le_mul_of_pos_right (n + j + 1) hf
    rw [Nat.eq_of_beq_eq_true h] at h2
    omega

/-- two `Nat.beq` readings agree when their equalities do -/
theorem beq_congr {a b c d : ℕ} (h : a = b ↔ c = d) : Nat.beq a b = Nat.beq c d := by
  cases h1 : Nat.beq a b <;> cases h2 : Nat.beq c d
  · rfl
  · exact absurd (h.2 (Nat.eq_of_beq_eq_true h2)) (Nat.ne_of_beq_eq_false h1)
  · exact absurd (h.1 (Nat.eq_of_beq_eq_true h1)) (Nat.ne_of_beq_eq_false h2)
  · rfl

/-- one member of a list with no repeats is met once -/
theorem length_filter_hit (m : ℕ) : ∀ N : List ℕ, N.Nodup → m ∈ N →
    (N.filter fun k => Nat.beq k m).length = 1
  | [], _, h => absurd h List.not_mem_nil
  | y :: N, hN, hm => by
      have hy : y ∉ N := (List.nodup_cons.1 hN).1
      have hN' : N.Nodup := (List.nodup_cons.1 hN).2
      rw [length_filter_cons]
      cases e : Nat.beq y m
      · have hm' : m ∈ N := by
          rcases List.mem_cons.1 hm with h | h
          · exact absurd h.symm (Nat.ne_of_beq_eq_false e)
          · exact h
        rw [length_filter_hit m N hN' hm']
        rfl
      · have hmy : y = m := Nat.eq_of_beq_eq_true e
        rw [hmy] at hy
        rw [filter_nil_of_all _ N (fun n hn => ?_)]
        · rfl
        · show Nat.beq n m = false
          cases e2 : Nat.beq n m
          · rfl
          · rw [Nat.eq_of_beq_eq_true e2] at hn
            exact absurd hn hy

/-- THE FIBRE IS THE REMAINDER: for a label `f ≥ 1` and a cost `n ≥ 1`, one pair of the mode lands
on `n` when the remainder of `n` by `f` is zero, and none otherwise -/
theorem landing_eq (f n : ℕ) (hf : 1 ≤ f) (hn : 1 ≤ n) :
    landing f n = cond (Nat.beq (n % f) 0) 1 0 := by
  rw [landing, posRides_filter_cost f n n (Nat.le_refl n)]
  cases e : Nat.beq (n % f) 0
  · have hr : n % f ≠ 0 := Nat.ne_of_beq_eq_false e
    rw [filter_nil_of _ _ (fun k => ?_)]
    · rfl
    · show Nat.beq (k * f) n = false
      cases h : Nat.beq (k * f) n
      · rfl
      · have h0 : n % f = 0 := by
          rw [← Nat.eq_of_beq_eq_true h]
          exact Nat.mod_eq_zero_of_dvd (Nat.dvd_mul_left f k)
        exact absurd h0 hr
  · have hr : n % f = 0 := Nat.eq_of_beq_eq_true e
    have hmf : n / f * f = n := Nat.div_mul_cancel (Nat.dvd_of_mod_eq_zero hr)
    have hm1 : 1 ≤ n / f := Nat.pos_of_ne_zero (fun h0 => by rw [h0, Nat.zero_mul] at hmf; omega)
    have hmn : n / f ≤ n := Nat.le_trans (Nat.le_mul_of_pos_right (n / f) hf) (Nat.le_of_eq hmf)
    have hp : (fun k => Nat.beq (k * f) n) = fun k => Nat.beq k (n / f) :=
      funext fun k => beq_congr ⟨fun h => Nat.eq_of_mul_eq_mul_right hf (h.trans hmf.symm),
        fun h => by rw [h, hmf]⟩
    rw [hp]
    exact length_filter_hit (n / f) _ (costs_nodup n) (mem_costs hm1 hmn)

/-- the multiplicity at a cost `n ≥ 1` is the number of modes whose label divides `n` -/
theorem waysC_eq (n : ℕ) (hn : 1 ≤ n) : ∀ (C : List ℕ), (∀ f ∈ C, 1 ≤ f) →
    waysC C n = (C.filter fun f => Nat.beq (n % f) 0).length
  | [], _ => rfl
  | f :: C, hpos => by
      show landing f n + waysC C n = _
      rw [landing_eq f n (hpos f (List.mem_cons_self ..)) hn,
        waysC_eq n hn C (fun g hg => hpos g (List.mem_cons_of_mem f hg)), length_filter_cons]

/-- the cost books at a cost `n ≥ 1` are the sum of the labels that divide `n` -/
theorem costC_eq (n : ℕ) (hn : 1 ≤ n) : ∀ (C : List ℕ), (∀ f ∈ C, 1 ≤ f) →
    costC C n = sum (fun f => f) (C.filter fun f => Nat.beq (n % f) 0)
  | [], _ => rfl
  | f :: C, hpos => by
      show landing f n * f + costC C n = _
      rw [landing_eq f n (hpos f (List.mem_cons_self ..)) hn,
        costC_eq n hn C (fun g hg => hpos g (List.mem_cons_of_mem f hg)),
        sum_filter_cons (fun g => g) (fun g => Nat.beq (n % g) 0) f C]
      show cond (Nat.beq (n % f) 0) 1 0 * f + _ = cond (Nat.beq (n % f) 0) f 0 + _
      cases Nat.beq (n % f) 0
      · show 0 * f + _ = 0 + _
        rw [Nat.zero_mul]
      · show 1 * f + _ = f + _
        rw [Nat.one_mul]

/-! ## (D1) The cavity's population regrouped by cost -/

section Population
variable {M : Type} [AddCommMonoid M]

/-- ONE MODE: its rides at the budget `E`, regrouped by cost -/
theorem mode_regroup (f E : ℕ) (hf : 1 ≤ f) (G : ℕ → M) :
    sum (fun k => G (k * f)) (posRides f E)
      = sum (fun n => landing f n • G n) ((List.range E).map Nat.succ) := by
  refine (regroup (fun k => k * f) G _ (costs_nodup E) (posRides f E) (fun k hk => mem_costs
    (Nat.le_trans (posRides_pos hk) (Nat.le_mul_of_pos_right k hf)) (mem_posRides_le hk))).trans
    (sum_congr_mem _ _ _ (fun n hn => ?_))
  exact congrArg (fun w => w • G n) (fibre_budget f E n hf (costs_mem hn).2)

/-- (D1) THE REGROUPING, the summand reading the mode's label too: the sum over all (mode, ride)
pairs of the budget is the sum over the costs `1..E`, each with the pairs that land on it -/
theorem regroup_label (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (E : ℕ) (F : ℕ → ℕ → M) :
    sum (fun i => sum (fun k => F (C.getD i 0) (k * C.getD i 0)) (posRides (C.getD i 0) E))
        (List.range C.length)
      = sum (fun n => sum (fun f => landing f n • F f n) C) ((List.range E).map Nat.succ) := by
  refine (sum_map (fun f => sum (fun k => F f (k * f)) (posRides f E)) (fun i => C.getD i 0)
    (List.range C.length)).symm.trans ?_
  rw [map_getD_range C]
  rw [sum_congr_mem _ (fun f => sum (fun n => landing f n • F f n) ((List.range E).map Nat.succ))
    C (fun f hf => mode_regroup f E (hpos f hf) (F f))]
  exact sum_comm (fun f n => landing f n • F f n) _ C

/-- (D1) THE REGROUPING: for every target `F`,
`Σ_{i < |C|} Σ_{k ∈ posRides fᵢ E} F(k·fᵢ) = Σ_{n = 1..E} waysC C n • F n` -/
theorem regroup_cost (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (E : ℕ) (F : ℕ → M) :
    sum (fun i => sum (fun k => F (k * C.getD i 0)) (posRides (C.getD i 0) E))
        (List.range C.length)
      = sum (fun n => waysC C n • F n) ((List.range E).map Nat.succ) :=
  (regroup_label C hpos E (fun _ n => F n)).trans
    (sum_ext (fun n => sum_smul_const (fun f => landing f n) (F n) C) _)

end Population

/-! ## (D2) Occupancy and energy by cost -/

/-- (D2) THE OCCUPANCY BY COST: the rides of all modes, added over every arrangement at `E`, are
`Σ_{n=1..E} waysC C n × Ω(C, E − n)` -/
theorem occupancy_by_cost (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (E : ℕ) :
    sumBelow (fun i => ridesOn i C E) C.length
      = sum (fun n => waysC C n * Omega C (E - n)) ((List.range E).map Nat.succ) := by
  rw [← sum_range]
  refine (sum_congr_mem (fun i => ridesOn i C E)
    (fun i => sum (fun k => Omega C (E - k * C.getD i 0)) (posRides (C.getD i 0) E)) _
    (fun i hi => rides_any C hpos i (List.mem_range.1 hi) E)).trans ?_
  exact (regroup_cost C hpos E (fun n => Omega C (E - n))).trans
    (sum_ext (fun n => smul_eq_mul _ _) _)

/-- (D2) THE BOOKS OF ENERGY BY COST: `E × Ω(C, E) = Σ_{n=1..E} costC C n × Ω(C, E − n)` -/
theorem energy_by_cost (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (E : ℕ) :
    E * Omega C E
      = sum (fun n => costC C n * Omega C (E - n)) ((List.range E).map Nat.succ) := by
  rw [← energy_books C E, ← sum_range]
  refine (sum_congr_mem (fun i => C.getD i 0 * ridesOn i C E)
    (fun i => sum (fun k => C.getD i 0 * Omega C (E - k * C.getD i 0)) (posRides (C.getD i 0) E))
    _ (fun i hi => by
      rw [rides_any C hpos i (List.mem_range.1 hi) E]
      exact (sum_mul_left _ _ _).symm)).trans ?_
  refine (regroup_label C hpos E (fun f m => f * Omega C (E - m))).trans
    (sum_ext (fun n => ?_) _)
  show sum (fun f => landing f n • (f * Omega C (E - n))) C
    = sum (fun f => landing f n * f) C * Omega C (E - n)
  rw [← sum_mul_right]
  refine sum_ext (fun f => ?_) C
  show landing f n * (f * Omega C (E - n)) = landing f n * f * Omega C (E - n)
  rw [Nat.mul_assoc]

/-! ## (D3) The whole cavity -/

/-- the divisors of `n`, read by remainder over `1..n` -/
def divisorsC (n : ℕ) : List ℕ := ((List.range n).map Nat.succ).filter fun d => Nat.beq (n % d) 0

theorem whole_pos (E : ℕ) : ∀ f ∈ (List.range E).map Nat.succ, 1 ≤ f :=
  fun _ hf => (costs_mem hf).1

/-- the labels `1..E` that divide `n ≤ E` are the divisors of `n` -/
theorem whole_filter (E n : ℕ) (hn : 1 ≤ n) (hnE : n ≤ E) :
    ((List.range E).map Nat.succ).filter (fun f => Nat.beq (n % f) 0) = divisorsC n := by
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hnE
  refine costs_extend n d _ (fun j => ?_)
  show Nat.beq (n % (n + j + 1)) 0 = false
  rw [Nat.mod_eq_of_lt (by omega)]
  cases n with
  | zero => exact absurd hn (Nat.not_succ_le_zero 0)
  | succ m => rfl

/-- (D3) THE WHOLE CAVITY, MULTIPLICITY: for the labels `1..E` and `1 ≤ n ≤ E`, the pairs landing
on `n` are as many as the divisors of `n` -/
theorem whole_ways (E n : ℕ) (hn : 1 ≤ n) (hnE : n ≤ E) :
    waysC ((List.range E).map Nat.succ) n = (divisorsC n).length := by
  rw [waysC_eq n hn _ (whole_pos E), whole_filter E n hn hnE]

/-- (D3) THE WHOLE CAVITY, COST: for the labels `1..E` and `1 ≤ n ≤ E`, the labels the pairs on
`n` bring add to the sum of the divisors of `n` -/
theorem whole_cost (E n : ℕ) (hn : 1 ≤ n) (hnE : n ≤ E) :
    costC ((List.range E).map Nat.succ) n = sum (fun d => d) (divisorsC n) := by
  rw [costC_eq n hn _ (whole_pos E), whole_filter E n hn hnE]

theorem divisorsC_nodup (n : ℕ) : (divisorsC n).Nodup :=
  List.Pairwise.filter _ (costs_nodup n)

/-- the product of a sublist divides the product -/
theorem sublist_prod_dvd {l₁ l₂ : List ℕ} (h : l₁.Sublist l₂) : l₁.prod ∣ l₂.prod := by
  induction h with
  | slnil => exact Nat.dvd_refl _
  | cons a _ ih =>
      rw [List.prod_cons]
      exact Nat.dvd_trans ih (Nat.dvd_mul_left _ a)
  | cons_cons a _ ih =>
      rw [List.prod_cons, List.prod_cons]
      exact Nat.mul_dvd_mul_left a ih

/-- A DIVISOR IS AN OCCUPIED PRODUCT: every divisor of the product of a list of primes is the
product of the atoms some record over the list occupies (each atom taken when it still divides
what is left) -/
theorem dvd_record : ∀ (L : List ℕ), (∀ q ∈ L, Nat.Prime q) → ∀ d, d ∣ L.prod →
    ∃ p : List Bool, p.length = L.length ∧ (occ L p).prod = d
  | [], _, d, h => ⟨[], rfl, (Nat.dvd_one.1 h).symm⟩
  | q :: L, hL, d, h => by
      have hq : Nat.Prime q := hL q (List.mem_cons_self ..)
      have hL' : ∀ r ∈ L, Nat.Prime r := fun r hr => hL r (List.mem_cons_of_mem q hr)
      rw [List.prod_cons] at h
      cases e : Nat.beq (d % q) 0
      · have hd : d % q ≠ 0 := Nat.ne_of_beq_eq_false e
        have hg : Nat.gcd d q = 1 := by
          rcases hq.eq_one_or_self_of_dvd _ (Nat.gcd_dvd_right d q) with h1 | h1
          · exact h1
          · exact absurd (Nat.mod_eq_zero_of_dvd (h1 ▸ Nat.gcd_dvd_left d q)) hd
        obtain ⟨p, hp, hpd⟩ := dvd_record L hL' d (Nat.Coprime.dvd_of_dvd_mul_left hg h)
        exact ⟨false :: p, by rw [List.length_cons, List.length_cons, hp], hpd⟩
      · have hd : d % q = 0 := Nat.eq_of_beq_eq_true e
        obtain ⟨d', rfl⟩ := Nat.dvd_of_mod_eq_zero hd
        obtain ⟨p, hp, hpd⟩ := dvd_record L hL' d' (Nat.dvd_of_mul_dvd_mul_left hq.pos h)
        refine ⟨true :: p, by rw [List.length_cons, List.length_cons, hp], ?_⟩
        show (q :: occ L p).prod = q * d'
        rw [List.prod_cons, hpd]

/-- (D3) THE DIVISORS ARE READ ONE LEVEL UP: `d` divides `n` exactly when `d` is the product of the
prime atoms occupied by some record of the lifted station of `n`'s prime families -/
theorem divisors_station {M : Type} [AddCommMonoid M] (n : ℕ+) (c : ℕ → M) (d : ℕ) :
    d ∈ divisorsC n ↔ ∃ p ∈ (number n c).lift.window, (occ (number n c).window p).prod = d := by
  have hprod : (factorListC (n : ℕ)).prod = n := factorListC_prod n.pos
  constructor
  · intro hd
    obtain ⟨hmem, hr⟩ := List.mem_filter.1 hd
    have hdvd : d ∣ (factorListC (n : ℕ)).prod := by
      rw [hprod]; exact Nat.dvd_of_mod_eq_zero (Nat.eq_of_beq_eq_true hr)
    obtain ⟨p, hp, hpd⟩ := dvd_record _ (factorListC_primes n) d hdvd
    exact ⟨p, Records.records_complete_of_length _ p hp, hpd⟩
  · rintro ⟨p, _, rfl⟩
    have hdvd : (occ (number n c).window p).prod ∣ n :=
      Nat.dvd_trans (sublist_prod_dvd (occ_sublist (number n c).window p))
        (by rw [show (number n c).window = factorListC (n : ℕ) from rfl, hprod])
    have hpos : 0 < (occ (number n c).window p).prod :=
      prod_pos_of_primes _ (number_record n c p).1
    refine List.mem_filter.2 ⟨mem_costs hpos (Nat.le_of_dvd n.pos hdvd), ?_⟩
    show Nat.beq ((n : ℕ) % (occ (number n c).window p).prod) 0 = true
    rw [Nat.mod_eq_zero_of_dvd hdvd]
    rfl

/-- (D3) THE MULTIPLICITY AT A COST, READ FROM THE NUMBER'S OWN PRIME FAMILIES: for the labels
`1..E` and a cost `1 ≤ n ≤ E`, the pairs landing on `n` are as many as the entries of a list with
no repeats whose members are exactly the distinct products occupied by the records one level up
over `n`'s prime atoms -/
theorem whole_station {M : Type} [AddCommMonoid M] (E : ℕ) (n : ℕ+) (c : ℕ → M)
    (hnE : (n : ℕ) ≤ E) :
    waysC ((List.range E).map Nat.succ) n = (divisorsC n).length
      ∧ (divisorsC n).Nodup
      ∧ ∀ d, d ∈ divisorsC n ↔ ∃ p ∈ (number n c).lift.window, (occ (number n c).window p).prod = d :=
  ⟨whole_ways E n n.pos hnE, divisorsC_nodup n, divisors_station n c⟩


/-- (D3) THE DIVISORS WITH THEIR COSTS, ONE LEVEL UP: in the station of `n`'s prime atoms weighed
in their constructive logarithms, `d` divides `n` exactly when some record occupies atoms whose
product is `d`, and that record weighs the constructive logarithm of `d` -/
theorem divisors_log (n : ℕ+) (d : ℕ) :
    d ∈ divisorsC n ↔ ∃ p ∈ (number n fun q => LogRatio.log q.toPNat').lift.window,
      (occ (number n fun q => LogRatio.log q.toPNat').window p).prod = d
        ∧ (number n fun q => LogRatio.log q.toPNat').lift.weight p = LogRatio.log d.toPNat' := by
  rw [divisors_station n (fun q => LogRatio.log q.toPNat') d]
  constructor
  · rintro ⟨p, hp, hd⟩
    exact ⟨p, hp, hd, by
      rw [Station.number_weight n _ Station.logCost_atom_add p, hd]⟩
  · rintro ⟨p, hp, hd, _⟩
    exact ⟨p, hp, hd⟩

/-! ## (D4) The leftover on the platform -/

section Leftover
open TwoReadings (sum_const cnt_eq_length)
open OneBudget (firstRides posRides_below posRides_step)

/-- (D4) THE RIDES ARE THE QUOTIENT: a mode of label `f ≥ 1` offered the budget `E` takes `E / f`
rides -/
theorem rides_length {f : ℕ} (hf : 1 ≤ f) (E : ℕ) : (posRides f E).length = E / f := by
  induction E using Nat.strong_induction_on with
  | _ E ih =>
    cases Nat.lt_or_ge E f with
    | inl h => rw [posRides_below h, Nat.div_eq_of_lt h]; rfl
    | inr h =>
      obtain ⟨e, rfl⟩ := Nat.exists_eq_add_of_le' h
      rw [posRides_step hf, List.length_map, firstRides, List.length_cons, ih e (by omega),
        Nat.add_div_right e (by omega)]

/-- (D4) ONE MODE: offered the whole budget `E`, a mode of label `f ≥ 1` takes its rides and
leaves `E % f` on the platform: `f × rides + leftover = E` -/
theorem one_mode {f : ℕ} (hf : 1 ≤ f) (E : ℕ) : f * (posRides f E).length + E % f = E := by
  rw [rides_length hf E]
  exact Nat.div_add_mod E f

/-- (D4) THE POPULATION: every mode is offered the whole budget; the cost books over `1..E` plus
the modes' leftovers are the modes times the budget:
`Σ_{n=1..E} costC C n + Σ_{f ∈ C} E % f = |C| × E` -/
theorem population_books (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (E : ℕ) :
    sum (fun n => costC C n) ((List.range E).map Nat.succ) + sum (fun f => E % f) C
      = C.length * E := by
  have hreg := regroup_label C hpos E (fun f _ => f)
  rw [← sum_map (fun f => sum (fun k => f) (posRides f E)) (fun i => C.getD i 0)
    (List.range C.length), map_getD_range C] at hreg
  have hcost : sum (fun n => costC C n) ((List.range E).map Nat.succ)
      = sum (fun f => sum (fun _ => f) (posRides f E)) C := by
    rw [hreg]
    exact sum_ext (fun n => sum_ext (fun f => (smul_eq_mul _ _).symm) C) _
  rw [hcost, ← sum_add, sum_congr_mem _ (fun _ => E) C (fun f hf => by
    show sum (fun _ => f) (posRides f E) + E % f = E
    rw [sum_const, cnt_eq_length, Nat.cast_id]
    exact one_mode (hpos f hf) E), sum_const, cnt_eq_length, Nat.cast_id, Nat.mul_comm]

/-- (D4) THE WHOLE CAVITY: for the labels `1..E`, the divisor sums of the costs `1..E` plus the
leftovers of the budget against every label are the budget squared:
`Σ_{n=1..E} σ(n) + Σ_{f=1..E} E % f = E × E` -/
theorem whole_books (E : ℕ) :
    sum (fun n => sum (fun d => d) (divisorsC n)) ((List.range E).map Nat.succ)
      + sum (fun f => E % f) ((List.range E).map Nat.succ) = E * E := by
  have h := population_books ((List.range E).map Nat.succ) (whole_pos E) E
  rw [List.length_map, List.length_range,
    sum_congr_mem _ _ _ (fun n hn => whole_cost E n (costs_mem hn).1 (costs_mem hn).2)] at h
  exact h

end Leftover

/-! ## (D5) The mirror on a number's station: a divisor against its co-divisor -/

section Mirror
open Station (mirror occ_split weight_mirror number_weight sum_cost mirror_covariance
  logCost_atom_add)
open TwoReadings (cov var cov_congr_mem)

/-- (D5) a record's occupied product times its mirror's occupied product is the number -/
theorem mirror_prod {M : Type} [AddCommMonoid M] (n : ℕ+) (c : ℕ → M) (p : List Bool)
    (hp : p ∈ (number n c).lift.window) :
    (occ (number n c).window p).prod * (occ (number n c).window (mirror p)).prod = n := by
  rw [← List.prod_append, (occ_split _ p (Records.mem_records _ p hp)).prod_eq]
  exact factorListC_prod n.pos

/-- (D5) THE CO-DIVISOR IS THE MIRROR: the mirror of a record occupying the divisor `d` occupies
`n / d` -/
theorem mirror_codivisor {M : Type} [AddCommMonoid M] (n : ℕ+) (c : ℕ → M) (p : List Bool)
    (hp : p ∈ (number n c).lift.window) :
    (occ (number n c).window (mirror p)).prod = n / (occ (number n c).window p).prod :=
  (Nat.div_eq_of_eq_mul_right (prod_pos_of_primes _ (number_record n c p).1)
    (mirror_prod n c p hp).symm).symm

/-- (D5) ONE UNIT: for a cost that adds on products, the cost of a record's occupied product plus
the cost of its co-divisor is the cost of the number -/
theorem number_mirror {M : Type} [AddCancelCommMonoid M] (n : ℕ+) (c : ℕ → M)
    (hc : ∀ a b, 0 < a → 0 < b → c (a * b) = c a + c b) (p : List Bool)
    (hp : p ∈ (number n c).lift.window) :
    c (occ (number n c).window p).prod + c (n / (occ (number n c).window p).prod) = c n := by
  rw [← mirror_codivisor n c p hp, ← number_weight n c hc p, ← number_weight n c hc (mirror p),
    weight_mirror _ p hp]
  show sum c (factorListC n) = c n
  rw [sum_cost c hc _ (factorListC_primes n), factorListC_prod n.pos]

/-- (D5) EVERY DIVISOR AGAINST ITS CO-DIVISOR: a divisor `d` of `n` is occupied by a record one level
up whose mirror occupies `n / d`, and their costs add to the cost of `n` -/
theorem divisor_mirror {M : Type} [AddCancelCommMonoid M] (n : ℕ+) (c : ℕ → M)
    (hc : ∀ a b, 0 < a → 0 < b → c (a * b) = c a + c b) (d : ℕ) (hd : d ∈ divisorsC n) :
    ∃ p ∈ (number n c).lift.window, (occ (number n c).window p).prod = d
      ∧ (occ (number n c).window (mirror p)).prod = n / d ∧ c d + c (n / d) = c n := by
  obtain ⟨p, hp, hpd⟩ := (divisors_station n c d).1 hd
  refine ⟨p, hp, hpd, ?_, ?_⟩
  · rw [← hpd]; exact mirror_codivisor n c p hp
  · rw [← hpd]; exact number_mirror n c hc p hp

/-- (D5) THE ONE-UNIT LINE IN THE CONSTRUCTIVE LOGARITHM: for every divisor `d` of `n`,
`log d + log (n / d) = log n` -/
theorem divisor_log_mirror (n : ℕ+) (d : ℕ) (hd : d ∈ divisorsC n) :
    LogRatio.log d.toPNat' + LogRatio.log (n / d : ℕ).toPNat' = LogRatio.log n := by
  obtain ⟨_, _, _, _, h⟩ := divisor_mirror n (fun q => LogRatio.log q.toPNat') logCost_atom_add d hd
  exact h.trans (congrArg LogRatio.log (PNat.coe_toPNat' n))

/-- (D5) THE POPULATION OF A NUMBER'S DIVISORS: over all the records one level up (each record
once, so a divisor occupied by several records is counted once for each), for a ring-valued cost
that adds on products, `N² × covariance(cost d, cost (n / d)) = −N² × variance(cost d)` -/
theorem divisor_covariance {R : Type} [CommRing R] (n : ℕ+) (c : ℕ → R)
    (hc : ∀ a b, 0 < a → 0 < b → c (a * b) = c a + c b) :
    cov (fun p => c (occ (number n c).window p).prod)
        (fun p => c (n / (occ (number n c).window p).prod)) (number n c).lift.window
      = -var (fun p => c (occ (number n c).window p).prod) (number n c).lift.window := by
  have h1 : ∀ p ∈ (number n c).lift.window,
      c (occ (number n c).window p).prod = (number n c).lift.weight p :=
    fun p _ => (number_weight n c hc p).symm
  have h2 : ∀ p ∈ (number n c).lift.window,
      c (n / (occ (number n c).window p).prod) = (number n c).lift.weight (mirror p) := by
    intro p hp
    rw [← mirror_codivisor n c p hp]
    exact (number_weight n c hc (mirror p)).symm
  have hv : var (fun p => c (occ (number n c).window p).prod) (number n c).lift.window
      = var (number n c).lift.weight (number n c).lift.window :=
    cov_congr_mem _ _ _ _ _ h1 h1
  rw [cov_congr_mem _ _ _ _ _ h1 h2, hv]
  exact mirror_covariance _

end Mirror

/-! ## (D6) One bus at every level -/

section OneBus

/-- (D6) THE RIDES OF ONE BUS AT EVERY LEVEL: a bus of size `p` offered the budget `N` takes `N / p`
rides; those rides are the budget offered to the same bus one level up -/
def busRides (p N : ℕ) : ℕ :=
  if _h : 1 < p ∧ 0 < N then N / p + busRides p (N / p) else 0
termination_by N
decreasing_by exact Nat.div_lt_self _h.2 _h.1

/-- (D6) THE LEFTOVERS OF ONE BUS AT EVERY LEVEL: each level leaves `N % p` of its budget `N` on the
platform -/
def busLeft (p N : ℕ) : ℕ :=
  if _h : 1 < p ∧ 0 < N then N % p + busLeft p (N / p) else 0
termination_by N
decreasing_by exact Nat.div_lt_self _h.2 _h.1

/-- (D6) THE LEFTOVERS LISTED LEVEL BY LEVEL: the base-`p` digits of `N`, lowest first -/
def busDigits (p N : ℕ) : List ℕ :=
  if _h : 1 < p ∧ 0 < N then N % p :: busDigits p (N / p) else []
termination_by N
decreasing_by exact Nat.div_lt_self _h.2 _h.1

theorem busRides_zero (p : ℕ) : busRides p 0 = 0 := by
  rw [busRides, dite_eq_right (fun h => Nat.lt_irrefl 0 h.2)]

theorem busLeft_zero (p : ℕ) : busLeft p 0 = 0 := by
  rw [busLeft, dite_eq_right (fun h => Nat.lt_irrefl 0 h.2)]

theorem busDigits_zero (p : ℕ) : busDigits p 0 = [] := by
  rw [busDigits, dite_eq_right (fun h => Nat.lt_irrefl 0 h.2)]

/-- one level: the rides at `N` are `N / p` and the rides at the budget `N / p` -/
theorem busRides_step {p : ℕ} (hp : 2 ≤ p) (N : ℕ) :
    busRides p N = N / p + busRides p (N / p) := by
  cases N with
  | zero => rw [Nat.zero_div, busRides_zero]
  | succ n => rw [busRides, dite_eq_left ⟨hp, Nat.succ_pos n⟩]

/-- one level: the leftovers at `N` are `N % p` and the leftovers at the budget `N / p` -/
theorem busLeft_step {p : ℕ} (hp : 2 ≤ p) (N : ℕ) :
    busLeft p N = N % p + busLeft p (N / p) := by
  cases N with
  | zero => rw [Nat.zero_div, Nat.zero_mod, busLeft_zero]
  | succ n => rw [busLeft, dite_eq_left ⟨hp, Nat.succ_pos n⟩]

theorem busDigits_step {p N : ℕ} (hp : 2 ≤ p) (hN : 0 < N) :
    busDigits p N = N % p :: busDigits p (N / p) := by
  rw [busDigits, dite_eq_left ⟨hp, hN⟩]

/-- (D6) THE ONE-BUS LAW: for a bus `p ≥ 2` and every budget `N`,
`(p − 1) × (the rides at every level) + (the leftovers at every level) = N`. One level is
`one_mode`; the induction is on the budget, with the law at `N / p` -/
theorem bus_law {p : ℕ} (hp : 2 ≤ p) (N : ℕ) : (p - 1) * busRides p N + busLeft p N = N := by
  induction N using Nat.strong_induction_on with
  | _ N ih =>
    cases N with
    | zero => rw [busRides_zero, busLeft_zero, Nat.mul_zero]
    | succ n =>
      have ih' := ih ((n + 1) / p) (Nat.div_lt_self (Nat.succ_pos n) hp)
      have hq : p = p - 1 + 1 := by omega
      have hone := one_mode (Nat.le_trans (by decide : 1 ≤ 2) hp) (n + 1)
      rw [rides_length (Nat.le_trans (by decide : 1 ≤ 2) hp)] at hone
      rw [busRides_step hp, busLeft_step hp]
      calc (p - 1) * ((n + 1) / p + busRides p ((n + 1) / p))
            + ((n + 1) % p + busLeft p ((n + 1) / p))
          = (p - 1) * ((n + 1) / p) + ((p - 1) * busRides p ((n + 1) / p) + busLeft p ((n + 1) / p))
              + (n + 1) % p := by ring
        _ = (p - 1 + 1) * ((n + 1) / p) + (n + 1) % p := by rw [ih']; ring
        _ = n + 1 := by rw [← hq]; exact hone

/-- (D6) THE LEVELS, for any number `K` of levels past which the budget is spent (`N < p^K`): the
rides at every level are the rides the budget allows at the labels `p^1, …, p^K` -/
theorem bus_levels_below {p : ℕ} (hp : 2 ≤ p) : ∀ (K N : ℕ), N < p ^ K →
    busRides p N = sum (fun j => (posRides (p ^ (j + 1)) N).length) (List.range K)
  | 0, N, hK => by
      rw [Nat.pow_zero] at hK
      rw [Nat.lt_one_iff.1 hK, busRides_zero]; rfl
  | K + 1, N, hK => by
      have hpos : 0 < p := by omega
      have hK' : N / p < p ^ K := (Nat.div_lt_iff_lt_mul hpos).2 (by rw [← Nat.pow_succ]; exact hK)
      rw [busRides_step hp, bus_levels_below hp K (N / p) hK', List.range_succ_eq_map]
      show N / p + _ = (posRides (p ^ (0 + 1)) N).length
        + sum (fun j => (posRides (p ^ (j + 1)) N).length) ((List.range K).map Nat.succ)
      rw [sum_map]
      rw [rides_length (Nat.pow_pos hpos), Nat.pow_one]
      congr 1
      refine sum_ext (fun j => ?_) _
      show (posRides (p ^ (j + 1)) (N / p)).length = (posRides (p ^ (j + 1 + 1)) N).length
      rw [rides_length (Nat.pow_pos hpos), rides_length (Nat.pow_pos hpos), Nat.div_div_eq_div_mul,
        ← Nat.pow_succ']

/-- (D6) THE LEVELS: the rides of one bus at every level are the sum, over the labels
`p^1, …, p^N`, of the rides the budget allows at each (`(posRides (p^j) N).length = N / p^j`) -/
theorem bus_levels {p : ℕ} (hp : 2 ≤ p) (N : ℕ) :
    busRides p N = sum (fun j => (posRides (p ^ (j + 1)) N).length) (List.range N) :=
  bus_levels_below hp N N (Nat.lt_pow_self hp)

/-- (D6) THE DIGITS: the leftovers at every level are the sum of the base-`p` digits of `N` -/
theorem bus_digits {p : ℕ} (hp : 2 ≤ p) (N : ℕ) :
    busLeft p N = sum (fun d => d) (busDigits p N) := by
  induction N using Nat.strong_induction_on with
  | _ N ih =>
    cases N with
    | zero => rw [busLeft_zero, busDigits_zero]; rfl
    | succ n =>
      rw [busLeft_step hp, busDigits_step hp (Nat.succ_pos n),
        ih ((n + 1) / p) (Nat.div_lt_self (Nat.succ_pos n) hp)]
      rfl

/-- (D6) each leftover is whole passengers, fewer than one bus: every digit is below `p` -/
theorem digits_below {p : ℕ} (hp : 2 ≤ p) (N : ℕ) : ∀ d ∈ busDigits p N, d < p := by
  induction N using Nat.strong_induction_on with
  | _ N ih =>
    cases N with
    | zero => rw [busDigits_zero]; intro d hd; exact absurd hd List.not_mem_nil
    | succ n =>
      rw [busDigits_step hp (Nat.succ_pos n)]
      intro d hd
      rcases List.mem_cons.1 hd with h | h
      · rw [h]; exact Nat.mod_lt _ (by omega)
      · exact ih _ (Nat.div_lt_self (Nat.succ_pos n) hp) d h

end OneBus

/-! ## (D7) The bin of one bus -/

section Bin
open TwoReadings (sum_const_nsmul)

/-- (D7) THE LABELS OF ONE BUS: the powers `p, p², …, p^N` -/
def busLabels (p N : ℕ) : List ℕ := (List.range N).map fun j => p ^ (j + 1)

theorem busLabels_pos {p : ℕ} (hp : 2 ≤ p) (N : ℕ) : ∀ f ∈ busLabels p N, 1 ≤ f := by
  intro f hf
  obtain ⟨j, _, rfl⟩ := List.mem_map.1 hf
  exact Nat.pow_pos (by omega)

/-- (D7) THE BIN BY LEVEL IS THE CAVITY OF POWERS: the one-bus rides at the budget `N` are the
(mode, ride) pairs of the cavity of labels `p, …, p^N`, regrouped by cost -/
theorem bin_by_level {p : ℕ} (hp : 2 ≤ p) (N : ℕ) :
    busRides p N = sum (fun n => waysC (busLabels p N) n) ((List.range N).map Nat.succ) := by
  have h := regroup_cost (busLabels p N) (busLabels_pos hp N) N (fun _ => (1 : ℕ))
  rw [← sum_map (fun f => sum (fun _ => (1 : ℕ)) (posRides f N)) (fun i => (busLabels p N).getD i 0)
    (List.range (busLabels p N).length), map_getD_range, busLabels, sum_map] at h
  rw [bus_levels hp N]
  refine ((sum_ext (fun j => ?_) _).trans h).trans (sum_ext (fun n => ?_) _)
  · show (posRides (p ^ (j + 1)) N).length = sum (fun _ => (1 : ℕ)) (posRides (p ^ (j + 1)) N)
    rw [sum_const_nsmul, smul_eq_mul, Nat.mul_one]
  · show waysC (busLabels p N) n • (1 : ℕ) = waysC (busLabels p N) n
    rw [smul_eq_mul, Nat.mul_one]

/-- two distinct primes share no factor -/
theorem coprime_of_ne {p q : ℕ} (hp : Nat.Prime p) (hq : Nat.Prime q) (h : q ≠ p) :
    Nat.Coprime p q := by
  rcases hp.eq_one_or_self_of_dvd _ (Nat.gcd_dvd_left p q) with h1 | h1
  · exact h1
  · exact absurd ((Nat.prime_dvd_prime_iff_eq hp hq).1 (h1 ▸ Nat.gcd_dvd_right p q)).symm h

/-- THE POWER IN A RECORD: over a list of primes, `p^j` divides the product exactly when `j` is at
most the number of times `p` occurs -/
theorem pow_dvd_record {p : ℕ} (hp : Nat.Prime p) : ∀ (L : List ℕ), (∀ q ∈ L, Nat.Prime q) →
    ∀ j, p ^ j ∣ L.prod ↔ j ≤ L.count p
  | [], _, j => by
      rw [List.prod_nil, List.count_nil]
      constructor
      · intro h
        cases j with
        | zero => exact Nat.le_refl 0
        | succ j =>
            have h1 : p ∣ 1 := Nat.dvd_trans (by rw [Nat.pow_succ]; exact Nat.dvd_mul_left p _) h
            have h2 := hp.two_le
            rw [Nat.dvd_one.1 h1] at h2
            exact absurd h2 (by decide)
      · intro h
        rw [Nat.le_zero.1 h, Nat.pow_zero]
  | q :: L, hL, j => by
      have hq : Nat.Prime q := hL q (List.mem_cons_self ..)
      have hL' : ∀ r ∈ L, Nat.Prime r := fun r hr => hL r (List.mem_cons_of_mem q hr)
      rw [List.prod_cons]
      cases Nat.decEq q p with
      | isTrue h =>
          subst h
          rw [List.count_cons, show (q == q) = true from decide_eq_true rfl]
          cases j with
          | zero => exact ⟨fun _ => Nat.zero_le _, fun _ => Nat.one_dvd _⟩
          | succ j =>
              show q ^ (j + 1) ∣ q * L.prod ↔ j + 1 ≤ List.count q L + 1
              rw [Nat.pow_succ', Nat.mul_dvd_mul_iff_left hp.pos, pow_dvd_record hp L hL' j]
              exact ⟨Nat.succ_le_succ, Nat.le_of_succ_le_succ⟩
      | isFalse h =>
          rw [List.count_cons, show (q == p) = false from decide_eq_false h]
          show p ^ j ∣ q * L.prod ↔ j ≤ List.count p L + 0
          rw [Nat.add_zero, ← pow_dvd_record hp L hL' j]
          exact ⟨fun hd => Nat.Coprime.dvd_of_dvd_mul_left
              (Nat.Coprime.pow_left j (coprime_of_ne hp hq h)) hd,
            fun hd => Nat.dvd_trans hd (Nat.dvd_mul_left _ q)⟩

/-- the levels below `K` that lie below `c` are `min K c` of them -/
theorem levels_below (c : ℕ) : ∀ K : ℕ,
    ((List.range K).filter fun j => decide (j < c)).length = min K c
  | 0 => by rw [List.range_zero, List.filter_nil, List.length_nil, Nat.zero_min]
  | K + 1 => by
      rw [List.range_succ, List.filter_append, List.length_append, levels_below c K]
      cases h : decide (K < c)
      · simp only [List.filter, h, List.length_nil]
        have := of_decide_eq_false h
        omega
      · simp only [List.filter, h, List.length_singleton]
        have := of_decide_eq_true h
        omega

/-- (D7) THE MULTIPLICITY IS THE RIDES OF `p` IN `n`: for a prime `p` and a ticket
`1 ≤ n ≤ N`, the pairs of the cavity of powers landing on `n` are the times `p` rides in `n`'s
prime record -/
theorem waysC_record {p : ℕ} (hp : Nat.Prime p) (N n : ℕ) (hn : 1 ≤ n) (hnN : n ≤ N) :
    waysC (busLabels p N) n = (factorListC n).count p := by
  have hprod : (factorListC n).prod = n := factorListC_prod hn
  have hdvd : ∀ j, p ^ j ∣ n ↔ j ≤ (factorListC n).count p := fun j => by
    rw [← pow_dvd_record hp _ (factorListC_primes n) j, hprod]
  have hc : (factorListC n).count p ≤ N := by
    have h1 := Nat.le_of_dvd hn ((hdvd _).2 (Nat.le_refl _))
    have h2 := Nat.lt_pow_self (n := (factorListC n).count p) hp.one_lt
    omega
  rw [waysC_eq n hn _ (busLabels_pos hp.two_le N), busLabels, List.filter_map, List.length_map]
  rw [List.filter_congr (q := fun j => decide (j < (factorListC n).count p)) (fun j _ => ?_),
    levels_below, Nat.min_eq_right hc]
  show Nat.beq (n % p ^ (j + 1)) 0 = decide (j < (factorListC n).count p)
  cases e : Nat.beq (n % p ^ (j + 1)) 0
  · refine (decide_eq_false fun hj => Nat.ne_of_beq_eq_false e ?_).symm
    exact Nat.mod_eq_zero_of_dvd ((hdvd (j + 1)).2 hj)
  · exact (decide_eq_true ((hdvd (j + 1)).1
      (Nat.dvd_of_mod_eq_zero (Nat.eq_of_beq_eq_true e)))).symm

/-- (D7) THE BIN: over the tickets `1..N`, the rides of a prime `p` in their prime records add
to the one-bus rides -/
theorem bin_rides {p : ℕ} (hp : Nat.Prime p) (N : ℕ) :
    sum (fun n => (factorListC n).count p) ((List.range N).map Nat.succ) = busRides p N := by
  rw [bin_by_level hp.two_le N]
  exact sum_congr_mem _ _ _ (fun n hn =>
    (waysC_record hp N n (costs_mem hn).1 (costs_mem hn).2).symm)

/-- (D7) THE BIN'S LAW: `(p − 1) × (the bin of p over the tickets 1..N) + busLeft p N = N` -/
theorem bin_law {p : ℕ} (hp : Nat.Prime p) (N : ℕ) :
    (p - 1) * sum (fun n => (factorListC n).count p) ((List.range N).map Nat.succ)
      + busLeft p N = N := by
  rw [bin_rides hp N]
  exact bus_law hp.two_le N

/-- the leftovers of the bus of two at the budget `2^t` are one passenger -/
theorem busLeft_two_pow : ∀ t : ℕ, busLeft 2 (2 ^ t) = 1
  | 0 => by
      rw [Nat.pow_zero, busLeft_step (Nat.le_refl 2), busLeft_zero]
  | t + 1 => by
      rw [busLeft_step (Nat.le_refl 2), Nat.pow_succ, Nat.mul_mod_left,
        Nat.mul_div_cancel _ (by decide : 0 < 2), busLeft_two_pow t]

/-- (D7) THE BUS OF TWO AT `2^t`: the bin of two over the tickets `1..2^t`, plus one, is `2^t` -/
theorem bin_two_pow (t : ℕ) :
    sum (fun n => (factorListC n).count 2) ((List.range (2 ^ t)).map Nat.succ) + 1 = 2 ^ t := by
  have h := bin_law prime_two_C (2 ^ t)
  rw [busLeft_two_pow t, show (2 - 1 : ℕ) = 1 from rfl, Nat.one_mul] at h
  exact h

end Bin

end RideCost
end Physics
end InformationTheory
