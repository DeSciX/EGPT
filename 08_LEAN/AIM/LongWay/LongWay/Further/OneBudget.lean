-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.PlanckLaw

/-!
# The cavity's law from one budget

THE RULE OF THIS FILE. The only data of a statement are the cavity, a list `C` of mode labels
(whole numbers, the energy of one ride on the mode), and ONE budget `E` of energy units shared by
all its modes. No statement takes an occupancy, a step, a spacing, a temperature or a loading as an
argument or a hypothesis: each is a definition computed from `(C, E)`, so a statement that does not
use the budget cannot be written. The hypotheses that occur are the positivity of the labels (a
fact about the cavity), the position `i < C.length` of a mode, and, in `weight_geometric` only, a
condition on the count `Ω(C, ·)` itself.

THE POPULATION. The arrangements of the cavity at budget `E` are the lists of rides
`(k₁, …, k_r)` with `Σ kᵢ·fᵢ = E`; each counts once. `states C E` lists them; `Omega C E` is the
listing's length.

(T1) THE LISTING and its books: every listed arrangement has one ride count per mode and spends
exactly `E` (`states_books`); every such list is listed (`states_complete`); none is listed twice
(`states_nodup`).
(T2) THE COUNT'S RECURSION: `Ω(f :: rest, E) = Σ_{k·f ≤ E} Ω(rest, E − k·f)` (`omega_cons`), and
the step form `Ω(f :: rest, E + f) = Ω(f :: rest, E) + Ω(rest, E + f)` (`omega_step`).
(T3) THE OCCUPANCY IS READ FROM THE POPULATION: the rides on a mode of label `f`, added over all
arrangements at `E`, are `Σ_{k ≥ 1, k·f ≤ E} Ω(C, E − k·f)`: for the first mode (`rides_first`)
and for any mode (`rides_any`). Cleared of `Ω(C, E)`, this is the place of
`1/(e^(hf/kT) − 1) = Σ_k e^(−k·hf/kT)`, with `Ω(C, E − k·f)` against `Ω(C, E)` in the place of
`e^(−k·hf/kT)`; nothing is approximated and nothing is divided.
(T4) THE ONE TEMPERATURE: every mode's rides are sums over the SAME count `Ω(C, ·)` of the one
budget, stepped by the mode's own label (`one_temperature`). The weight of `n` units is the product
of `n` one-unit steps of that one count (`weight_steps`); where the step is the same over the
range, it is the base step to the power `n` (`weight_geometric`).
(T5) THE BOOKS OF ENERGY: `Σ_i fᵢ × (rides on mode i) = E × Ω(C, E)` (`energy_books`).
(T6) THE ONE-LABEL CAVITY: `Ω(N + 1 modes of label 1, M) = C(N + M, M)` (`omega_replicate`), and
the rides on a mode there are `Σ_{k = 1..M} C(N + M − k, M − k)` (`rides_replicate`).
(T7) THE CUBIC CAVITY of `PlanckLaw`: its modes of label `normSq ≥ 1` (`cavityModes`), with (T3) to
(T5) for it (`cavity_rides`, `cavity_one_temperature`, `cavity_books`). The mode `(0,0,0)` has
label `0`; it takes any number of rides at no cost and is not in the listing.
(T8) THE OCCUPANCY IN THE LEVEL'S OWN STEPS: for each ride `k`, `Ω(E − k·f)` times the up-steps
from `E − k·f` to `E` is `Ω(E)` times the down-steps over the same stretch (`ride_steps`); the rides
times the up-steps from `0` to `E` are `Ω(E)` times the sum of those stretches (`rides_steps`);
where the steps on the stretch of the `K` rides are all the budget's own step (a relation between
counts), the finite geometric sum closes with its carry `Ω(E)·(Ω(E − 1)^f)^(K+1)`
(`rides_equal_steps`). With a mode of label `1` every count is positive (`omega_pos_of_one`).
No limit, no real number, no division. No statement here uses `Classical.choice`.

## Main statements
* `OneBudget.states_books`, `states_complete` — (T1).
* `OneBudget.omega_cons`, `omega_step`, `omega_zero` — (T2).
* `OneBudget.rides_first`, `rides_any`, `rides_any_plus_count` — (T3).
* `OneBudget.one_temperature`, `weight_steps`, `weight_geometric` — (T4).
* `OneBudget.energy_books` — (T5).
* `OneBudget.omega_replicate`, `rides_replicate` — (T6).
* `OneBudget.states_nodup` — (T1); `ride_steps`, `rides_steps`, `stretch_steps`, `rides_equal_steps`,
  `omega_pos_of_ride`, `omega_pos_of_one` — (T8).
* `OneBudget.cavity_rides`, `cavity_one_temperature`, `cavity_books` — (T7).
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace OneBudget

open PlanckLaw (sumBelow sumBelow_zero)
open TwoReadings (sum sum_append sum_map sum_flatMap sum_congr_mem sum_ext sum_add sum_mul_left
  sum_const sum_zero_mem cnt_eq_sum cnt_eq_length)

/-! ## Sums below a position (over ℕ, on `PlanckLaw.sumBelow` and `TwoReadings.sum`) -/

section Sums
variable {α β : Type}

/-- the sum over positions below `n` and the sum over a list commute -/
theorem sumBelow_sum (F : α → ℕ → ℕ) (L : List α) :
    ∀ n, sumBelow (fun i => sum (fun s => F s i) L) n = sum (fun s => sumBelow (F s) n) L
  | 0 => (sum_zero_mem _ L (fun _ _ => rfl)).symm
  | n + 1 => by
      show sumBelow (fun i => sum (fun s => F s i) L) n + sum (fun s => F s n) L
        = sum (fun s => sumBelow (F s) n + F s n) L
      rw [sumBelow_sum F L n, sum_add]

theorem sumBelow_shift (F : ℕ → ℕ) : ∀ n, sumBelow F (n + 1) = F 0 + sumBelow (fun i => F (i + 1)) n
  | 0 => Nat.zero_add _
  | n + 1 => by
      show sumBelow F (n + 1) + F (n + 1) = F 0 + (sumBelow (fun i => F (i + 1)) n + F (n + 1))
      rw [sumBelow_shift F n, Nat.add_assoc]

end Sums

/-! ## The rides one mode can take at a budget -/

/-- `Nat.ble` is unchanged when both sides grow by the same amount -/
theorem ble_shift (a E : ℕ) : ∀ f, Nat.ble (a + f) (E + f) = Nat.ble a E
  | 0 => rfl
  | f + 1 => ble_shift a E f

theorem ble_false_of_lt {a E : ℕ} (h : E < a) : Nat.ble a E = false := by
  cases hb : Nat.ble a E
  · rfl
  · exact absurd (Nat.le_of_ble_eq_true hb) (Nat.not_le_of_lt h)

theorem filter_nil_of {α : Type} (p : α → Bool) : ∀ l : List α, (∀ x, p x = false) → l.filter p = []
  | [], _ => rfl
  | x :: l, h => by
      rw [List.filter_cons_of_neg (by rw [h x]; exact Bool.false_ne_true), filter_nil_of p l h]

/-- the rides `k ≥ 1` a mode of label `f` can take at budget `E`: the `k` in `1..E` with `k·f ≤ E` -/
def posRides (f E : ℕ) : List ℕ := ((List.range E).map Nat.succ).filter fun k => Nat.ble (k * f) E

/-- the rides `k ≥ 0` a mode of label `f` can take at budget `E`: none, or one of `posRides` -/
def firstRides (f E : ℕ) : List ℕ := 0 :: posRides f E

theorem mem_firstRides_le {f E k : ℕ} (h : k ∈ firstRides f E) : k * f ≤ E := by
  cases h with
  | head => rw [Nat.zero_mul]; exact Nat.zero_le E
  | tail _ h => exact Nat.le_of_ble_eq_true (List.mem_filter.1 h).2

theorem posRides_below {f E : ℕ} (hE : E < f) : posRides f E = [] := by
  rw [posRides, List.filter_map, filter_nil_of _ (List.range E) ?_]
  · rfl
  intro j
  show Nat.ble ((j + 1) * f) E = false
  refine ble_false_of_lt (Nat.lt_of_lt_of_le hE ?_)
  rw [Nat.succ_mul]; exact Nat.le_add_left f (j * f)

theorem firstRides_below {f E : ℕ} (hE : E < f) : firstRides f E = [0] := by
  rw [firstRides, posRides_below hE]

/-- the extra entries of a longer range take no ride -/
theorem filter_range_extend (f E : ℕ) (hf : 1 ≤ f) :
    (List.range (E + f)).filter (fun k => Nat.ble (k * f) E)
      = (List.range (E + 1)).filter (fun k => Nat.ble (k * f) E) := by
  obtain ⟨g, rfl⟩ := Nat.exists_eq_add_of_le' hf
  rw [show E + (g + 1) = (E + 1) + g by rw [Nat.add_comm g 1, Nat.add_assoc], List.range_add,
    List.filter_append, List.filter_map,
    filter_nil_of _ (List.range g) (fun j => ?_), List.map_nil, List.append_nil]
  show Nat.ble ((E + 1 + j) * (g + 1)) E = false
  refine ble_false_of_lt (Nat.lt_of_lt_of_le (Nat.lt_succ_self E) ?_)
  rw [Nat.mul_succ]
  exact Nat.le_trans (Nat.le_add_right (E + 1) j) (Nat.le_add_left _ _)

/-- ONE MORE RIDE: at budget `E + f` the rides `k ≥ 1` are the rides `k ≥ 0` at `E`, plus one -/
theorem posRides_step {f : ℕ} (hf : 1 ≤ f) (E : ℕ) :
    posRides f (E + f) = (firstRides f E).map Nat.succ := by
  rw [posRides, List.filter_map]
  have hp : ((fun k => Nat.ble (k * f) (E + f)) ∘ Nat.succ) = fun k => Nat.ble (k * f) E :=
    funext fun k => by
      show Nat.ble ((k + 1) * f) (E + f) = Nat.ble (k * f) E
      rw [Nat.succ_mul, ble_shift]
  rw [hp, filter_range_extend f E hf, List.range_succ_eq_map,
    List.filter_cons_of_pos (by rw [Nat.zero_mul]; exact Nat.ble_eq_true_of_le (Nat.zero_le E))]
  rfl

theorem firstRides_step {f : ℕ} (hf : 1 ≤ f) (E : ℕ) :
    firstRides f (E + f) = 0 :: (firstRides f E).map Nat.succ := by
  rw [firstRides, posRides_step hf]

/-! ## Sums over the rides of one mode (the operators the count obeys) -/

/-- `Σ_{k ≥ 1, k·f ≤ E} h(E − k·f)` -/
def aboveSum (f : ℕ) (h : ℕ → ℕ) (E : ℕ) : ℕ := sum (fun k => h (E - k * f)) (posRides f E)

/-- `Σ_{k ≥ 0, k·f ≤ E} h(E − k·f)` -/
def rideSum (g : ℕ) (h : ℕ → ℕ) (E : ℕ) : ℕ := sum (fun k => h (E - k * g)) (firstRides g E)

theorem rideSum_eq (g : ℕ) (h : ℕ → ℕ) (E : ℕ) : rideSum g h E = h E + aboveSum g h E := by
  show h (E - 0 * g) + _ = _
  rw [Nat.zero_mul, Nat.sub_zero]; rfl

theorem aboveSum_below {f : ℕ} (h : ℕ → ℕ) {E : ℕ} (hE : E < f) :
    aboveSum f h E = 0 := by
  rw [aboveSum, posRides_below hE]; rfl

theorem aboveSum_step {f : ℕ} (hf : 1 ≤ f) (h : ℕ → ℕ) (E : ℕ) :
    aboveSum f h (E + f) = h E + aboveSum f h E := by
  rw [aboveSum, posRides_step hf, sum_map, ← rideSum_eq]
  refine sum_ext (fun k => ?_) _
  show h (E + f - (k + 1) * f) = h (E - k * f)
  rw [Nat.succ_mul, Nat.add_sub_add_right]

theorem rideSum_below {g : ℕ} (h : ℕ → ℕ) {E : ℕ} (hE : E < g) :
    rideSum g h E = h E := by
  rw [rideSum_eq, aboveSum_below h hE, Nat.add_zero]

theorem rideSum_step {g : ℕ} (hg : 1 ≤ g) (h : ℕ → ℕ) (E : ℕ) :
    rideSum g h (E + g) = h (E + g) + rideSum g h E := by
  rw [rideSum_eq, aboveSum_step hg, rideSum_eq]

/-- a reading that vanishes below `f` and grows by `h E` when the budget grows by `f` is
`aboveSum f h` -/
theorem eq_aboveSum {f : ℕ} (hf : 1 ≤ f) (h X : ℕ → ℕ) (h0 : ∀ E, E < f → X E = 0)
    (hs : ∀ E, X (E + f) = h E + X E) : ∀ E, X E = aboveSum f h E := by
  suffices H : ∀ n E, E < n → X E = aboveSum f h E from fun E => H (E + 1) E (Nat.lt_succ_self E)
  intro n
  induction n with
  | zero => intro E hE; exact absurd hE (Nat.not_lt_zero E)
  | succ n ih =>
      intro E hE
      cases Nat.lt_or_ge E f with
      | inl hlt => rw [h0 E hlt, aboveSum_below h hlt]
      | inr hge =>
          obtain ⟨e, rfl⟩ := Nat.exists_eq_add_of_le' hge
          have he : e < n := by omega
          rw [hs e, ih e he, aboveSum_step hf]

theorem rideSum_zero_below {f g : ℕ} (h : ℕ → ℕ) {E : ℕ} (hE : E < f) :
    rideSum g (aboveSum f h) E = 0 :=
  sum_zero_mem _ _ (fun k _ => aboveSum_below h (Nat.lt_of_le_of_lt (Nat.sub_le E (k * g)) hE))

/-- THE TWO MODES' SUMS COMMUTE: summing over the rides of a mode `g` and over the rides
`k ≥ 1` of a mode `f` may be done in either order. -/
theorem rideSum_aboveSum {f g : ℕ} (hf : 1 ≤ f) (hg : 1 ≤ g) (h : ℕ → ℕ) :
    ∀ E, rideSum g (aboveSum f h) E = aboveSum f (rideSum g h) E := by
  apply eq_aboveSum hf
  · intro E hE; exact rideSum_zero_below h hE
  · intro E
    induction E using Nat.strong_induction_on with
    | _ E ih =>
      cases Nat.lt_or_ge E g with
      | inl hEg =>
          cases Nat.lt_or_ge (E + f) g with
          | inl hfg =>
              rw [rideSum_below _ hfg, aboveSum_step hf, rideSum_below _ hEg,
                rideSum_below _ hEg]
          | inr hfg =>
              obtain ⟨e, he⟩ := Nat.exists_eq_add_of_le' hfg
              have hef : e < f := by omega
              rw [he, rideSum_step hg, rideSum_zero_below h hef, Nat.add_zero, ← he,
                aboveSum_step hf, rideSum_below _ hEg, rideSum_below _ hEg]
      | inr hEg =>
          obtain ⟨e, rfl⟩ := Nat.exists_eq_add_of_le' hEg
          have ihe := ih e (by omega)
          rw [show e + g + f = (e + f) + g by omega, rideSum_step hg, ihe,
            show e + f + g = (e + g) + f by omega, aboveSum_step hf,
            rideSum_step hg h, rideSum_step hg (aboveSum f h)]
          omega

/-! ## T1. The listing of the cavity's arrangements at one budget -/

/-- THE ARRANGEMENTS of a cavity with mode labels `C` at budget `E`: the lists of rides
`(k₁, …, k_r)` with `Σ kᵢ·fᵢ = E`. For the first mode, each ride count `k` with `k·f ≤ E`,
then the arrangements of the rest at `E − k·f`. -/
def states : List ℕ → ℕ → List (List ℕ)
  | [], 0 => [[]]
  | [], _ + 1 => []
  | f :: rest, E => (firstRides f E).flatMap fun k => (states rest (E - k * f)).map (List.cons k)

/-- `Ω(C, E)`: the number of arrangements, a listing's length -/
def Omega (C : List ℕ) (E : ℕ) : ℕ := (states C E).length

/-- the total rides on the mode at position `i`, added over every arrangement at budget `E` -/
def ridesOn (i : ℕ) (C : List ℕ) (E : ℕ) : ℕ := sum (fun s => s.getD i 0) (states C E)

/-- the energy an arrangement spends: `Σ kᵢ·fᵢ` -/
def spend : List ℕ → List ℕ → ℕ
  | f :: C, k :: s => k * f + spend C s
  | _, _ => 0

/-- THE BOOKS OF EACH ARRANGEMENT: every listed arrangement has one ride count per mode and
spends exactly the budget. -/
theorem states_books : ∀ (C : List ℕ) (E : ℕ) (s : List ℕ), s ∈ states C E →
    s.length = C.length ∧ spend C s = E
  | [], 0, s, hs => by
      cases hs with
      | head => exact ⟨rfl, rfl⟩
      | tail _ h => cases h
  | [], _ + 1, _, hs => by cases hs
  | f :: rest, E, s, hs => by
      obtain ⟨k, hk, hs⟩ := List.mem_flatMap.1 hs
      obtain ⟨s', hs', rfl⟩ := List.mem_map.1 hs
      obtain ⟨h1, h2⟩ := states_books rest (E - k * f) s' hs'
      refine ⟨by rw [List.length_cons, List.length_cons, h1], ?_⟩
      show k * f + spend rest s' = E
      rw [h2]; exact Nat.add_sub_cancel' (mem_firstRides_le hk)

/-- every ride count with `k·f ≤ E` is listed, for a mode of label `f ≥ 1` -/
theorem mem_firstRides {f E k : ℕ} (hf : 1 ≤ f) (h : k * f ≤ E) : k ∈ firstRides f E := by
  cases k with
  | zero => exact List.Mem.head _
  | succ j =>
      refine List.Mem.tail _ (List.mem_filter.2 ⟨List.mem_map.2 ⟨j, List.mem_range.2 ?_, rfl⟩,
        Nat.ble_eq_true_of_le h⟩)
      exact Nat.lt_of_lt_of_le (Nat.lt_succ_self j)
        (Nat.le_trans (Nat.le_mul_of_pos_right (j + 1) hf) h)

/-- COMPLETENESS: every list of ride counts, one per mode, spending exactly the budget, is listed
(labels `≥ 1`). -/
theorem states_complete : ∀ (C : List ℕ), (∀ f ∈ C, 1 ≤ f) → ∀ (E : ℕ) (s : List ℕ),
    s.length = C.length → spend C s = E → s ∈ states C E
  | [], _, E, s, hl, hE => by
      rw [List.length_nil, List.length_eq_zero_iff] at hl
      subst hl
      rw [← hE]; exact List.Mem.head _
  | f :: rest, hpos, E, s, hl, hE => by
      cases s with
      | nil => cases hl
      | cons k s' =>
          have hl' : s'.length = rest.length := Nat.succ.inj hl
          have hE' : k * f + spend rest s' = E := hE
          refine List.mem_flatMap.2 ⟨k, mem_firstRides (hpos f (List.Mem.head _)) ?_, ?_⟩
          · rw [← hE']; exact Nat.le_add_right _ _
          · refine List.mem_map.2 ⟨s', states_complete rest
              (fun x hx => hpos x (List.Mem.tail f hx)) (E - k * f) s' hl' ?_, rfl⟩
            rw [← hE', Nat.add_sub_cancel_left]

/-! ## The listing has no repeats -/

/-- the positions below `n` in increasing order -/
theorem range_lt : ∀ n : ℕ, (List.range n).Pairwise (· < ·)
  | 0 => List.Pairwise.nil
  | n + 1 => by
      rw [List.range_succ_eq_map]
      refine List.Pairwise.cons (fun x hx => ?_)
        (List.Pairwise.map Nat.succ (fun _ _ h => Nat.succ_lt_succ h) (range_lt n))
      obtain ⟨j, _, rfl⟩ := List.mem_map.1 hx
      exact Nat.succ_pos j

/-- the rides a mode can take, in increasing order -/
theorem firstRides_lt (f E : ℕ) : (firstRides f E).Pairwise (· < ·) := by
  refine List.Pairwise.cons (fun x hx => ?_)
    (List.Pairwise.filter _ (List.Pairwise.map Nat.succ (fun _ _ h => Nat.succ_lt_succ h) (range_lt E)))
  obtain ⟨j, _, rfl⟩ := List.mem_map.1 (List.mem_filter.1 hx).1
  exact Nat.succ_pos j

/-- NO REPEATS: each arrangement of the cavity at budget `E` is listed once -/
theorem states_nodup : ∀ (C : List ℕ) (E : ℕ), (states C E).Nodup
  | [], 0 => List.nodup_singleton _
  | [], _ + 1 => List.Pairwise.nil
  | f :: rest, E => by
      show ((firstRides f E).flatMap fun k => (states rest (E - k * f)).map (List.cons k)).Nodup
      refine List.nodup_flatMap.2 ⟨fun k _ => (states_nodup rest _).map List.cons_injective, ?_⟩
      refine (firstRides_lt f E).imp (fun {a b} hab => ?_)
      intro s ha hb
      obtain ⟨x, _, rfl⟩ := List.mem_map.1 ha
      obtain ⟨y, _, e⟩ := List.mem_map.1 hb
      exact Nat.ne_of_lt hab (List.head_eq_of_cons_eq e).symm

/-! ## T2. The recursion of the count -/

theorem sum_states_cons (φ : List ℕ → ℕ) (g : ℕ) (rest : List ℕ) (E : ℕ) :
    sum φ (states (g :: rest) E)
      = sum (fun k => sum (fun s => φ (k :: s)) (states rest (E - k * g))) (firstRides g E) := by
  show sum φ ((firstRides g E).flatMap _) = _
  rw [sum_flatMap]
  exact sum_ext (fun k => sum_map φ (List.cons k) _) _

/-- THE COUNT'S RECURSION: `Ω(f :: rest, E) = Σ_{k, k·f ≤ E} Ω(rest, E − k·f)`. -/
theorem omega_cons (f : ℕ) (rest : List ℕ) (E : ℕ) :
    Omega (f :: rest) E = sum (fun k => Omega rest (E - k * f)) (firstRides f E) := by
  have one : ∀ T : List (List ℕ), sum (fun _ => (1 : ℕ)) T = T.length := fun T =>
    (cnt_eq_sum T).symm.trans (cnt_eq_length T)
  rw [Omega, ← one, sum_states_cons]
  exact sum_ext (fun k => one _) _

theorem omega_rideSum (f : ℕ) (rest : List ℕ) (E : ℕ) :
    Omega (f :: rest) E = rideSum f (Omega rest) E := omega_cons f rest E

/-- THE STEP FORM: one more ride on the first mode, or none:
`Ω(f :: rest, E + f) = Ω(f :: rest, E) + Ω(rest, E + f)`. -/
theorem omega_step (f : ℕ) (rest : List ℕ) (hf : 1 ≤ f) (E : ℕ) :
    Omega (f :: rest) (E + f) = Omega (f :: rest) E + Omega rest (E + f) := by
  rw [omega_rideSum, omega_rideSum, rideSum_step hf, Nat.add_comm]

theorem omega_zero : ∀ C : List ℕ, Omega C 0 = 1
  | [] => rfl
  | f :: rest => by
      rw [omega_cons]
      show Omega rest (0 - 0 * f) + 0 = 1
      rw [Nat.zero_sub, omega_zero rest]

/-! ## T3. The occupancy read from the population -/

theorem ridesOn_zero_cons (f : ℕ) (rest : List ℕ) (E : ℕ) :
    ridesOn 0 (f :: rest) E = sum (fun k => k * Omega rest (E - k * f)) (firstRides f E) := by
  rw [ridesOn, sum_states_cons]
  exact sum_ext (fun k => (sum_const k _).trans (congrArg (k * ·) (cnt_eq_length _))) _

theorem ridesOn_succ_cons (i g : ℕ) (rest : List ℕ) (E : ℕ) :
    ridesOn (i + 1) (g :: rest) E = rideSum g (ridesOn i rest) E := by
  rw [ridesOn, sum_states_cons]; rfl

/-- THE OCCUPANCY OF THE FIRST MODE, read from the population: the total rides on the mode over
all arrangements at `E` is `Σ_{k ≥ 1, k·f ≤ E} Ω(f :: rest, E − k·f)`. -/
theorem rides_first (f : ℕ) (rest : List ℕ) (hf : 1 ≤ f) (E : ℕ) :
    ridesOn 0 (f :: rest) E = sum (fun k => Omega (f :: rest) (E - k * f)) (posRides f E) := by
  refine eq_aboveSum hf (Omega (f :: rest)) (ridesOn 0 (f :: rest)) ?_ ?_ E
  · intro e he
    rw [ridesOn_zero_cons, firstRides_below he]
    show 0 * _ + 0 = 0
    rw [Nat.zero_mul]
    rfl
  · intro e
    rw [ridesOn_zero_cons, firstRides_step hf, omega_cons, ridesOn_zero_cons]
    show 0 * _ + sum _ ((firstRides f e).map Nat.succ) = _
    rw [Nat.zero_mul, Nat.zero_add, sum_map, ← sum_add]
    refine sum_ext (fun k => ?_) _
    show (k + 1) * Omega rest (e + f - (k + 1) * f)
      = Omega rest (e - k * f) + k * Omega rest (e - k * f)
    rw [Nat.succ_mul k f, Nat.add_sub_add_right, Nat.succ_mul, Nat.add_comm]

theorem getD_mem : ∀ (C : List ℕ) (i : ℕ), i < C.length → C.getD i 0 ∈ C
  | [], _, h => absurd h (Nat.not_lt_zero _)
  | _ :: _, 0, _ => List.Mem.head _
  | g :: C, i + 1, h => List.Mem.tail g (getD_mem C i (Nat.lt_of_succ_lt_succ h))

/-- THE OCCUPANCY OF ANY MODE, read from the population: for the mode at position `i`, of label
`f = C[i]`, the total rides over all arrangements at `E` is `Σ_{k ≥ 1, k·f ≤ E} Ω(C, E − k·f)`. -/
theorem rides_any : ∀ (C : List ℕ), (∀ f ∈ C, 1 ≤ f) → ∀ (i : ℕ), i < C.length → ∀ E,
    ridesOn i C E = sum (fun k => Omega C (E - k * C.getD i 0)) (posRides (C.getD i 0) E)
  | [], _, _, h, _ => absurd h (Nat.not_lt_zero _)
  | f :: rest, hpos, 0, _, E => rides_first f rest (hpos f (List.Mem.head _)) E
  | g :: rest, hpos, i + 1, hi, E => by
      have hpos' : ∀ x ∈ rest, 1 ≤ x := fun x hx => hpos x (List.Mem.tail g hx)
      have hi' : i < rest.length := Nat.lt_of_succ_lt_succ hi
      have hf : 1 ≤ rest.getD i 0 := hpos' _ (getD_mem rest i hi')
      have ih : ridesOn i rest = aboveSum (rest.getD i 0) (Omega rest) :=
        funext fun e => rides_any rest hpos' i hi' e
      have hom : rideSum g (Omega rest) = Omega (g :: rest) :=
        funext fun e => (omega_rideSum g rest e).symm
      rw [ridesOn_succ_cons, ih, rideSum_aboveSum hf (hpos g (List.Mem.head _)), hom]
      rfl

/-- the same with the arrangements with no ride on the mode counted in: `Σ_{k ≥ 0}` -/
theorem rides_any_plus_count (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (i : ℕ) (hi : i < C.length)
    (E : ℕ) :
    ridesOn i C E + Omega C E
      = sum (fun k => Omega C (E - k * C.getD i 0)) (firstRides (C.getD i 0) E) := by
  rw [rides_any C hpos i hi E, Nat.add_comm]
  exact (rideSum_eq _ (Omega C) E).symm

/-! ## T5. The books of energy -/

theorem sumBelow_getD_nil (C : List ℕ) (n : ℕ) :
    sumBelow (fun i => C.getD i 0 * ([] : List ℕ).getD i 0) n = 0 := by
  have h : (fun i => C.getD i 0 * ([] : List ℕ).getD i 0) = fun _ => (0 : ℕ) :=
    funext fun i => by rw [List.getD_nil, Nat.mul_zero]
  rw [h]; exact sumBelow_zero n

theorem spend_eq : ∀ (C s : List ℕ),
    spend C s = sumBelow (fun i => C.getD i 0 * s.getD i 0) C.length
  | [], _ => rfl
  | f :: C, [] => by
      rw [List.length_cons, sumBelow_shift]
      show 0 = f * 0 + sumBelow (fun i => C.getD i 0 * ([] : List ℕ).getD i 0) C.length
      rw [Nat.mul_zero, Nat.zero_add]
      exact (sumBelow_getD_nil C C.length).symm
  | f :: C, k :: s => by
      rw [List.length_cons, sumBelow_shift]
      show k * f + spend C s = f * k + sumBelow (fun i => C.getD i 0 * s.getD i 0) C.length
      rw [spend_eq C s, Nat.mul_comm]

/-- THE BOOKS OF ENERGY: `Σ_i fᵢ × (total rides on mode i) = E × Ω(C, E)`. -/
theorem energy_books (C : List ℕ) (E : ℕ) :
    sumBelow (fun i => C.getD i 0 * ridesOn i C E) C.length = E * Omega C E := by
  have h1 : (fun i => C.getD i 0 * ridesOn i C E)
      = fun i => sum (fun s => C.getD i 0 * s.getD i 0) (states C E) :=
    funext fun i => (sum_mul_left _ _ _).symm
  rw [h1, sumBelow_sum (fun s i => C.getD i 0 * s.getD i 0) (states C E) C.length, Omega,
    show E * (states C E).length = sum (fun _ => E) (states C E) from
      ((sum_const E _).trans (congrArg (E * ·) (cnt_eq_length _))).symm]
  refine sum_congr_mem _ _ _ (fun s hs => ?_)
  rw [← spend_eq]; exact (states_books C E s hs).2

/-! ## T4. The one temperature -/

/-- THE ONE TEMPERATURE: any two modes' total rides are sums over the SAME count `Ω(C, ·)` of the
one budget, at arguments stepped by each mode's own label. -/
theorem one_temperature (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (i j : ℕ) (hi : i < C.length)
    (hj : j < C.length) (E : ℕ) :
    ridesOn i C E = sum (fun k => Omega C (E - k * C.getD i 0)) (posRides (C.getD i 0) E)
      ∧ ridesOn j C E = sum (fun k => Omega C (E - k * C.getD j 0)) (posRides (C.getD j 0) E) :=
  ⟨rides_any C hpos i hi E, rides_any C hpos j hj E⟩

/-- the product `Π_{j < n} Ω(C, e + j + 1)` -/
def upSteps (C : List ℕ) (e : ℕ) : ℕ → ℕ
  | 0 => 1
  | n + 1 => upSteps C e n * Omega C (e + n + 1)

/-- the product `Π_{j < n} Ω(C, e + j)` -/
def downSteps (C : List ℕ) (e : ℕ) : ℕ → ℕ
  | 0 => 1
  | n + 1 => downSteps C e n * Omega C (e + n)

/-- THE WEIGHT OF `n` UNITS is the product of `n` one-unit steps of the one count:
`Ω(C, e) · Π Ω(C, e + j + 1) = Ω(C, e + n) · Π Ω(C, e + j)`. For a ride of label `f`, `n = k·f`. -/
theorem weight_steps (C : List ℕ) (e : ℕ) :
    ∀ n, Omega C e * upSteps C e n = Omega C (e + n) * downSteps C e n
  | 0 => by rw [Nat.add_zero]; rfl
  | n + 1 => by
      show Omega C e * (upSteps C e n * Omega C (e + n + 1))
        = Omega C (e + n + 1) * (downSteps C e n * Omega C (e + n))
      rw [← Nat.mul_assoc, weight_steps C e n]
      rw [Nat.mul_comm (Omega C (e + n)) (downSteps C e n), Nat.mul_comm]

/-- where the count's one-unit step is the same on the whole range, as at the bottom
(`Ω(e + 1)·Ω(0) = Ω(e)·Ω(1)`, a condition on `Ω(C, ·)`), the ride's weight is the base step
raised to the units it spends: `Ω(C, E − n)·Ω(C,1)^n = Ω(C, E)·Ω(C,0)^n`. -/
theorem weight_geometric (C : List ℕ) (E : ℕ)
    (hgeo : ∀ e, e < E → Omega C (e + 1) * Omega C 0 = Omega C e * Omega C 1) :
    ∀ n, n ≤ E → Omega C (E - n) * Omega C 1 ^ n = Omega C E * Omega C 0 ^ n
  | 0, _ => by rw [Nat.sub_zero, Nat.pow_zero, Nat.pow_zero]
  | n + 1, hn => by
      have ih := weight_geometric C E hgeo n (Nat.le_of_succ_le hn)
      have hs := hgeo (E - (n + 1)) (by omega)
      rw [show E - (n + 1) + 1 = E - n by omega] at hs
      rw [Nat.pow_succ, Nat.pow_succ, ← Nat.mul_assoc, ← Nat.mul_assoc, ← ih, Nat.mul_right_comm,
        ← hs, Nat.mul_right_comm]

/-! ## T8. The occupancy read in the level's own steps -/

/-- a listed term is at most the sum -/
theorem le_sum_mem (g : ℕ → ℕ) : ∀ (L : List ℕ) {x : ℕ}, x ∈ L → g x ≤ sum g L
  | [], _, h => absurd h List.not_mem_nil
  | y :: L, x, h => by
      show g x ≤ g y + sum g L
      rcases List.mem_cons.1 h with rfl | h'
      · exact Nat.le_add_right _ _
      · exact Nat.le_trans (le_sum_mem g L h') (Nat.le_add_left _ _)

/-- a ride `k ≥ 1` the budget allows spends at most the budget -/
theorem mem_posRides_le {f E k : ℕ} (h : k ∈ posRides f E) : k * f ≤ E :=
  mem_firstRides_le (List.Mem.tail 0 h)

/-- the rides `k ≥ 1` the budget allows are `1, …, K` for one `K` -/
theorem posRides_shape {f : ℕ} (hf : 1 ≤ f) (E : ℕ) :
    ∃ K, posRides f E = (List.range K).map Nat.succ := by
  induction E using Nat.strong_induction_on with
  | _ E ih =>
    cases Nat.lt_or_ge E f with
    | inl h => exact ⟨0, posRides_below h⟩
    | inr h =>
      obtain ⟨e, rfl⟩ := Nat.exists_eq_add_of_le' h
      obtain ⟨K, hK⟩ := ih e (by omega)
      refine ⟨K + 1, ?_⟩
      rw [posRides_step hf, firstRides, hK, List.range_succ_eq_map]

/-- the rides `k ≥ 1` the budget allows are `1, …, K`, `K` their number -/
theorem posRides_range {f : ℕ} (hf : 1 ≤ f) (E : ℕ) :
    posRides f E = (List.range (posRides f E).length).map Nat.succ := by
  obtain ⟨K, hK⟩ := posRides_shape hf E
  rw [hK, List.length_map, List.length_range]

/-- the up-steps from `0` to `e + n` are those to `e`, then those from `e` to `e + n` -/
theorem upSteps_split (C : List ℕ) (e : ℕ) :
    ∀ n, upSteps C 0 (e + n) = upSteps C 0 e * upSteps C e n
  | 0 => (Nat.mul_one _).symm
  | n + 1 => by
      show upSteps C 0 (e + n) * Omega C (0 + (e + n) + 1)
        = upSteps C 0 e * (upSteps C e n * Omega C (e + n + 1))
      rw [upSteps_split C e n, Nat.zero_add, Nat.mul_assoc]

/-- (J2) ONE RIDE IN STEPS: for a ride `k` of the mode at `i` (label `f`), the count left at
`E − k·f` times the up-steps from there to `E` is the count at `E` times the down-steps over the
same stretch: `Ω(E − k·f) · Π_{j<k·f} Ω(E − k·f + j + 1) = Ω(E) · Π_{j<k·f} Ω(E − k·f + j)` -/
theorem ride_steps (C : List ℕ) (i E k : ℕ) (hk : k ∈ posRides (C.getD i 0) E) :
    Omega C (E - k * C.getD i 0) * upSteps C (E - k * C.getD i 0) (k * C.getD i 0)
      = Omega C E * downSteps C (E - k * C.getD i 0) (k * C.getD i 0) := by
  have h := weight_steps C (E - k * C.getD i 0) (k * C.getD i 0)
  rwa [Nat.sub_add_cancel (mem_posRides_le hk)] at h

/-- (J2) THE OCCUPANCY IN STEPS, nothing divided: the rides on the mode at `i`, times the
up-steps from `0` to `E`, are `Ω(E)` times the sum over the rides `k` of the down-steps over the
stretch `[E − k·f, E)` and the up-steps from `0` to `E − k·f` -/
theorem rides_steps (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (i : ℕ) (hi : i < C.length) (E : ℕ) :
    ridesOn i C E * upSteps C 0 E
      = Omega C E * sum (fun k => downSteps C (E - k * C.getD i 0) (k * C.getD i 0)
          * upSteps C 0 (E - k * C.getD i 0)) (posRides (C.getD i 0) E) := by
  rw [rides_any C hpos i hi E, ← TwoReadings.sum_mul_right, ← sum_mul_left]
  refine sum_congr_mem _ _ _ (fun k hk => ?_)
  have hs : upSteps C 0 E = upSteps C 0 (E - k * C.getD i 0)
      * upSteps C (E - k * C.getD i 0) (k * C.getD i 0) := by
    have h := upSteps_split C (E - k * C.getD i 0) (k * C.getD i 0)
    rwa [Nat.sub_add_cancel (mem_posRides_le hk)] at h
  show Omega C (E - k * C.getD i 0) * upSteps C 0 E = Omega C E * (downSteps C (E - k * C.getD i 0)
    (k * C.getD i 0) * upSteps C 0 (E - k * C.getD i 0))
  rw [hs, Nat.mul_left_comm, ride_steps C i E k hk, Nat.mul_left_comm, Nat.mul_comm (upSteps C 0 _)]

/-- EQUAL STEPS ON A STRETCH: where every one-unit step of the count on `[E − n, E)` is the
budget's own step (`Ω(e + 1)·Ω(E − 1) = Ω(e)·Ω(E)`, a relation between counts), the weight of `n`
units is the own step to the power `n`: `Ω(E − n)·Ω(E)^n = Ω(E)·Ω(E − 1)^n` -/
theorem stretch_steps (C : List ℕ) (E : ℕ) : ∀ n, n ≤ E →
    (∀ e, E - n ≤ e → e < E → Omega C (e + 1) * Omega C (E - 1) = Omega C e * Omega C E) →
    Omega C (E - n) * Omega C E ^ n = Omega C E * Omega C (E - 1) ^ n
  | 0, _, _ => by rw [Nat.sub_zero, Nat.pow_zero, Nat.pow_zero]
  | n + 1, hn, h => by
      have ih := stretch_steps C E n (Nat.le_of_succ_le hn) (fun e h1 h2 => h e (by omega) h2)
      have hs := h (E - (n + 1)) (Nat.le_refl _) (by omega)
      rw [show E - (n + 1) + 1 = E - n by omega] at hs
      rw [Nat.pow_succ, Nat.pow_succ, ← Nat.mul_assoc, ← Nat.mul_assoc, ← ih, Nat.mul_right_comm,
        ← hs, Nat.mul_right_comm]

/-- the finite geometric sum over `1, …, K` closed with its carry, cleared of
denominators: from `t(k)·B^k = X·A^k`, `S·B^K·B + X·A^(K+1) = S·B^K·A + X·A·B^K` with `S = Σ t(k)` -/
theorem geometric_carry (t : ℕ → ℕ) (X A B : ℕ) : ∀ K : ℕ,
    (∀ k, k < K → t (k + 1) * B ^ (k + 1) = X * A ^ (k + 1)) →
    sum t ((List.range K).map Nat.succ) * B ^ K * B + X * A ^ (K + 1)
      = sum t ((List.range K).map Nat.succ) * B ^ K * A + X * A * B ^ K
  | 0, _ => by
      show 0 * 1 * B + X * A ^ 1 = 0 * 1 * A + X * A * 1
      rw [Nat.pow_one, Nat.zero_mul, Nat.zero_mul, Nat.mul_one]
  | K + 1, h => by
      have ih := geometric_carry t X A B K (fun k hk => h k (Nat.lt_succ_of_lt hk))
      have ht := h K (Nat.lt_succ_self K)
      rw [List.range_succ, List.map_append, sum_append]
      show (sum t ((List.range K).map Nat.succ) + (t (K + 1) + 0)) * B ^ (K + 1) * B
          + X * A ^ (K + 1 + 1)
        = (sum t ((List.range K).map Nat.succ) + (t (K + 1) + 0)) * B ^ (K + 1) * A
          + X * A * B ^ (K + 1)
      rw [Nat.add_zero]
      generalize sum t ((List.range K).map Nat.succ) = S at ih ⊢
      generalize t (K + 1) = T at ht ⊢
      apply Nat.add_right_cancel (m := X * A ^ (K + 1) * B)
      calc (S + T) * B ^ (K + 1) * B + X * A ^ (K + 1 + 1) + X * A ^ (K + 1) * B
          = (S * B ^ K * B + X * A ^ (K + 1)) * B + T * B ^ (K + 1) * B + X * A ^ (K + 1) * A := by
            ring
        _ = (S * B ^ K * A + X * A * B ^ K) * B + X * A ^ (K + 1) * B + T * B ^ (K + 1) * A := by
            rw [ih, ht]
        _ = (S + T) * B ^ (K + 1) * A + X * A * B ^ (K + 1) + X * A ^ (K + 1) * B := by ring

/-- (J2) THE CASE OF EQUAL STEPS IN COUNTS. With `a = Ω(E − 1)` and `b = Ω(E)` the two counts
that make the budget's own step, `K` the number of rides the budget allows the mode at `i` (label
`f`), and every step on the stretch of the `K` rides equal to the own step:
`rides · (b^f)^K · b^f + Ω(E) · (a^f)^(K+1) = rides · (b^f)^K · a^f + Ω(E) · a^f · (b^f)^K`, that is
`rides · (b^f)^K · (b^f − a^f) = Ω(E) · a^f · ((b^f)^K − (a^f)^K)` with nothing subtracted. The term
`Ω(E)·(a^f)^(K+1)` is the carry: the budget ran out after `K` rides. -/
theorem rides_equal_steps (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (i : ℕ) (hi : i < C.length) (E : ℕ)
    (heq : ∀ e, E - (posRides (C.getD i 0) E).length * C.getD i 0 ≤ e → e < E →
      Omega C (e + 1) * Omega C (E - 1) = Omega C e * Omega C E) :
    ridesOn i C E * (Omega C E ^ C.getD i 0) ^ (posRides (C.getD i 0) E).length
          * Omega C E ^ C.getD i 0
        + Omega C E * (Omega C (E - 1) ^ C.getD i 0) ^ ((posRides (C.getD i 0) E).length + 1)
      = ridesOn i C E * (Omega C E ^ C.getD i 0) ^ (posRides (C.getD i 0) E).length
          * Omega C (E - 1) ^ C.getD i 0
        + Omega C E * Omega C (E - 1) ^ C.getD i 0
          * (Omega C E ^ C.getD i 0) ^ (posRides (C.getD i 0) E).length := by
  have hf : 1 ≤ C.getD i 0 := hpos _ (getD_mem C i hi)
  have hR := posRides_range hf E
  rw [rides_any C hpos i hi E]
  generalize hK : (posRides (C.getD i 0) E).length = K at hR heq ⊢
  rw [hR]
  refine geometric_carry _ _ _ _ K (fun k hk => ?_)
  have hmem : k + 1 ∈ posRides (C.getD i 0) E := by
    rw [hR]; exact List.mem_map.2 ⟨k, List.mem_range.2 hk, rfl⟩
  have hle := mem_posRides_le hmem
  have hKf : (k + 1) * C.getD i 0 ≤ K * C.getD i 0 := Nat.mul_le_mul_right _ hk
  have hg := stretch_steps C E ((k + 1) * C.getD i 0) hle
    (fun e h1 h2 => heq e (Nat.le_trans (Nat.sub_le_sub_left hKf E) h1) h2)
  rw [← Nat.pow_mul, ← Nat.pow_mul, Nat.mul_comm (C.getD i 0)]
  exact hg

/-- a positive count left after a ride makes the count at the budget positive -/
theorem omega_pos_of_ride (C : List ℕ) (hpos : ∀ f ∈ C, 1 ≤ f) (i : ℕ) (hi : i < C.length)
    (E k : ℕ) (hk : k ∈ posRides (C.getD i 0) E) (h : 0 < Omega C (E - k * C.getD i 0)) :
    0 < Omega C E := by
  cases e : Omega C E with
  | succ m => exact Nat.succ_pos m
  | zero =>
    have hnil : states C E = [] := List.eq_nil_of_length_eq_zero e
    have h1 : ridesOn i C E = 0 := by rw [ridesOn, hnil]; rfl
    rw [rides_any C hpos i hi E] at h1
    have := le_sum_mem (fun k => Omega C (E - k * C.getD i 0)) _ hk
    omega

/-- with a mode of label `1`, every budget has an arrangement -/
theorem omega_pos_of_one : ∀ (C : List ℕ), 1 ∈ C → ∀ e, 0 < Omega C e
  | [], h, _ => absurd h List.not_mem_nil
  | f :: rest, h, e => by
      rw [omega_cons]
      rcases List.mem_cons.1 h with hf | hr
      · subst hf
        have hm : e ∈ firstRides 1 e :=
          mem_firstRides (Nat.le_refl 1) (by rw [Nat.mul_one])
        refine Nat.lt_of_lt_of_le ?_ (le_sum_mem _ _ hm)
        show 0 < Omega rest (e - e * 1)
        rw [Nat.mul_one, Nat.sub_self, omega_zero]; exact Nat.one_pos
      · refine Nat.lt_of_lt_of_le ?_ (le_sum_mem _ _ (List.Mem.head _ : 0 ∈ firstRides f e))
        show 0 < Omega rest (e - 0 * f)
        rw [Nat.zero_mul, Nat.sub_zero]; exact omega_pos_of_one rest hr e

/-! ## T6. The one-label cavity is the paper's count -/

/-- `C(n, k + n + 1) = 0`, by Pascal's rule (Mathlib's `Nat.choose_self` prints `Classical.choice`) -/
theorem choose_above : ∀ n k : ℕ, n.choose (k + n + 1) = 0
  | 0, _ => rfl
  | n + 1, k => by
      rw [show k + (n + 1) + 1 = (k + n + 1) + 1 by omega, Nat.choose_succ_succ',
        choose_above n k, show k + n + 1 + 1 = (k + 1) + n + 1 by omega, choose_above n (k + 1)]

/-- `C(n, n) = 1`, by Pascal's rule -/
theorem choose_self_one : ∀ n : ℕ, n.choose n = 1
  | 0 => rfl
  | n + 1 => by
      have h := choose_above n 0
      rw [Nat.zero_add] at h
      rw [Nat.choose_succ_succ', choose_self_one n, h]

theorem omega_one (M : ℕ) : Omega [1] M = 1 := by
  induction M with
  | zero => exact omega_zero [1]
  | succ M ih => rw [omega_step 1 [] (Nat.le_refl 1) M, ih]; rfl

/-- THE ONE-LABEL CAVITY: `N + 1` modes of label `1` at budget `M` have `C(N + M, M)`
arrangements. -/
theorem omega_replicate : ∀ N M : ℕ, Omega (List.replicate (N + 1) 1) M = (N + M).choose M
  | 0, M => by
      show Omega [1] M = _
      rw [omega_one M, Nat.zero_add, choose_self_one]
  | N + 1, 0 => by rw [omega_zero, Nat.choose_zero_right]
  | N + 1, M + 1 => by
      have h1 : Omega (1 :: List.replicate (N + 1) 1) M = (N + 1 + M).choose M :=
        omega_replicate (N + 1) M
      show Omega (1 :: List.replicate (N + 1) 1) (M + 1) = _
      rw [omega_step 1 _ (Nat.le_refl 1) M, h1, omega_replicate N (M + 1),
        show N + 1 + (M + 1) = (N + 1 + M) + 1 by omega, Nat.choose_succ_succ',
        show N + (M + 1) = N + 1 + M by omega]

theorem filter_self_of {α : Type} (p : α → Bool) :
    ∀ l : List α, (∀ x ∈ l, p x = true) → l.filter p = l
  | [], _ => rfl
  | x :: l, h => by
      rw [List.filter_cons_of_pos (h x (List.Mem.head l)),
        filter_self_of p l (fun y hy => h y (List.Mem.tail x hy))]

theorem posRides_one (M : ℕ) : posRides 1 M = (List.range M).map Nat.succ := by
  rw [posRides]
  refine filter_self_of _ _ (fun k hk => ?_)
  obtain ⟨j, hj, rfl⟩ := List.mem_map.1 hk
  rw [Nat.mul_one]
  exact Nat.ble_eq_true_of_le (List.mem_range.1 hj)

/-- THE OCCUPANCY IN THE ONE-LABEL CAVITY: the total rides on the first mode is
`Σ_{k = 1..M} C(N + M − k, M − k)`. -/
theorem rides_replicate (N M : ℕ) :
    ridesOn 0 (List.replicate (N + 1) 1) M
      = sum (fun k => (N + (M - k)).choose (M - k)) ((List.range M).map Nat.succ) := by
  rw [show List.replicate (N + 1) 1 = 1 :: List.replicate N 1 from rfl,
    rides_first 1 _ (Nat.le_refl 1) M, posRides_one]
  refine sum_ext (fun k => ?_) _
  rw [Nat.mul_one, show 1 :: List.replicate N 1 = List.replicate (N + 1) 1 from rfl,
    omega_replicate]

/-! ## T7. The cubic cavity of `PlanckLaw` -/

/-- the labels `normSq` of the modes of `PlanckLaw.cavity L` with label `≥ 1` -/
def cavityModes (L : ℕ) : List ℕ :=
  ((PlanckLaw.cavity L).map PlanckLaw.normSq).filter fun q => Nat.ble 1 q

theorem cavityModes_pos (L : ℕ) : ∀ q ∈ cavityModes L, 1 ≤ q :=
  fun _ hq => Nat.le_of_ble_eq_true (List.mem_filter.1 hq).2

theorem cavity_rides (L : ℕ) (i : ℕ) (hi : i < (cavityModes L).length) (E : ℕ) :
    ridesOn i (cavityModes L) E
      = sum (fun k => Omega (cavityModes L) (E - k * (cavityModes L).getD i 0))
          (posRides ((cavityModes L).getD i 0) E) :=
  rides_any _ (cavityModes_pos L) i hi E

theorem cavity_one_temperature (L : ℕ) (i j : ℕ) (hi : i < (cavityModes L).length)
    (hj : j < (cavityModes L).length) (E : ℕ) :
    ridesOn i (cavityModes L) E
        = sum (fun k => Omega (cavityModes L) (E - k * (cavityModes L).getD i 0))
            (posRides ((cavityModes L).getD i 0) E)
      ∧ ridesOn j (cavityModes L) E
        = sum (fun k => Omega (cavityModes L) (E - k * (cavityModes L).getD j 0))
            (posRides ((cavityModes L).getD j 0) E) :=
  one_temperature _ (cavityModes_pos L) i j hi hj E

theorem cavity_books (L E : ℕ) :
    sumBelow (fun i => (cavityModes L).getD i 0 * ridesOn i (cavityModes L) E)
        (cavityModes L).length = E * Omega (cavityModes L) E :=
  energy_books _ E

end OneBudget
end Physics
end InformationTheory

