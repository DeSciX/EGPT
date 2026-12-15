-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.Window
public import LongWay.Gravity.ClosedWindow
-- `head_on_after` uses the core file's private `Window.coin_record_of`.
import all LongWay.Fluid.Window

/-!
# The walled window: the grid's wall on placed units is the ring's rotation

A window of `m + 1` cells on axis `b`, from the cell `x` (`Window.run b (m + 1) x`), with first
coordinate `lo = x b` and last `hi = x b + m` on `b`. ONE STEP OF THE WALLED WINDOW (`wallStep`): a
unit at `hi` hopping forward on `b`, or at `lo` hopping back on `b`, keeps its cell and has its hop
reversed; every other unit moves by its hop. This is the wall under which a turned unit stays in its
cell for the tick, the convention of `ClosedWindow.closedStep`.

* (V1) `wallUnit`, `wallStep`: the step on placed units. `wallStep_inside`: a population inside the
  slab `lo ≤ y b ≤ hi` stays inside it (walls on `b` only; hops on the other axes move freely and
  leave the coordinate on `b` alone). `wallStep_fwd`, `wallStep_bwd`: the two channels on `b` after
  the step, at every cell, for every population.
* (V2) `wallStep_records`: when no unit outside is about to step into the window (the forward
  channel before `x` and the back channel after the last cell are empty, which holds for a
  population inside the slab, `feeds_empty`), the window's two records after the step are
  `closedStep` of its two records before it. `wallStep_ring`: the ring of the stepped population is
  one `unshift` of the ring of the population. `wallStepN_records`, `wallStepN_ring`: for `k` steps,
  `stepN k` and `unshiftN k`.
* (V3) The state of the window is its own placed units, the restriction of a field `φ` to the
  window (`FieldLevel.placed`), which lies inside the slab (`placed_inside`) and keeps exclusion
  by channel through every walled step (a theorem: `FieldLevel.restrict_channels` at the start,
  then the step). `walled_count`: the window's count on the axis is
  kept. `walled_drift`: the drift changes by `−2 ×` the units turned at the far wall `+ 2 ×` those
  turned at the near wall. `head_on_after`: twice the head-on pairs of the window after `k` steps are
  the coincidences of the ring, rotated `k` times, with its own reverse. `walled_ring`: the ring of
  the window is a record of `(m + 1) + (m + 1)` cells whose mass is the window's count, and `k`
  steps are `unshiftN k` of it; `ClosedWindow.closed_law` and `closed_shifted_total` are statements
  about such records.
* (V4) `new_wall_keeps`: a forward and a back unit at the far cell of a window go, through
  `wallStep`, to two channels, one unit in each.

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace WalledWindow

open TwoReadings MassShell Stress LocalBalance LatticeEquation Channels Window ClosedWindow
open FieldLevel (Field placed restrict_channels mem_placed)

/-! ## (V1) The step on placed units -/

/-- the unit is at `hi` hopping forward on `b`: it would cross the far wall -/
def atFar (b : Fin 3) (hi : ℤ) (p : Placed) : Bool := decide (p.2 = (b, true)) && decide (p.1 b = hi)

/-- the unit is at `lo` hopping back on `b`: it would cross the near wall -/
def atNear (b : Fin 3) (lo : ℤ) (p : Placed) : Bool := decide (p.2 = (b, false)) && decide (p.1 b = lo)

/-- (V1) ONE UNIT THROUGH THE WALLED STEP. A unit that would cross a wall keeps its cell and has its
hop reversed; every other unit moves by its hop. -/
def wallUnit (b : Fin 3) (lo hi : ℤ) (p : Placed) : Placed :=
  cond (atFar b hi p) (p.1, (b, false)) (cond (atNear b lo p) (p.1, (b, true)) (moved p, p.2))

/-- (V1) THE WALLED STEP on a population -/
def wallStep (b : Fin 3) (lo hi : ℤ) (s : List Placed) : List Placed := s.map (wallUnit b lo hi)

/-- `k` walled steps -/
def wallStepN (b : Fin 3) (lo hi : ℤ) : ℕ → List Placed → List Placed
  | 0, s => s
  | k + 1, s => wallStep b lo hi (wallStepN b lo hi k s)

theorem hop_tf (b : Fin 3) : ((b, true) : Hop) ≠ (b, false) :=
  fun h => Bool.noConfusion (congrArg Prod.snd h : true = false)

theorem hop_ft (b : Fin 3) : ((b, false) : Hop) ≠ (b, true) :=
  fun h => Bool.noConfusion (congrArg Prod.snd h : false = true)

theorem hop_off {b c : Fin 3} (hc : c ≠ b) (e f : Bool) : ((c, e) : Hop) ≠ (b, f) :=
  fun h => hc (congrArg Prod.fst h)

theorem atFar_fwd (b : Fin 3) (hi : ℤ) (z : Fin 3 → ℤ) : atFar b hi (z, (b, true)) = decide (z b = hi) := by
  show (decide (((b, true) : Hop) = (b, true)) && decide (z b = hi)) = decide (z b = hi)
  rw [decide_eq_true (rfl : ((b, true) : Hop) = (b, true))]
  rfl

theorem atFar_bwd (b : Fin 3) (hi : ℤ) (z : Fin 3 → ℤ) : atFar b hi (z, (b, false)) = false := by
  show (decide (((b, false) : Hop) = (b, true)) && decide (z b = hi)) = false
  rw [decide_eq_false (hop_ft b)]
  rfl

theorem atFar_off {b c : Fin 3} (hc : c ≠ b) (e : Bool) (hi : ℤ) (z : Fin 3 → ℤ) :
    atFar b hi (z, (c, e)) = false := by
  show (decide (((c, e) : Hop) = (b, true)) && decide (z b = hi)) = false
  rw [decide_eq_false (hop_off hc e true)]
  rfl

theorem atNear_bwd (b : Fin 3) (lo : ℤ) (z : Fin 3 → ℤ) : atNear b lo (z, (b, false)) = decide (z b = lo) := by
  show (decide (((b, false) : Hop) = (b, false)) && decide (z b = lo)) = decide (z b = lo)
  rw [decide_eq_true (rfl : ((b, false) : Hop) = (b, false))]
  rfl

theorem atNear_fwd (b : Fin 3) (lo : ℤ) (z : Fin 3 → ℤ) : atNear b lo (z, (b, true)) = false := by
  show (decide (((b, true) : Hop) = (b, false)) && decide (z b = lo)) = false
  rw [decide_eq_false (hop_tf b)]
  rfl

theorem atNear_off {b c : Fin 3} (hc : c ≠ b) (e : Bool) (lo : ℤ) (z : Fin 3 → ℤ) :
    atNear b lo (z, (c, e)) = false := by
  show (decide (((c, e) : Hop) = (b, false)) && decide (z b = lo)) = false
  rw [decide_eq_false (hop_off hc e false)]
  rfl

theorem wallUnit_far (b : Fin 3) (lo hi : ℤ) (z : Fin 3 → ℤ) (h : Hop) (hF : atFar b hi (z, h) = true) :
    wallUnit b lo hi (z, h) = (z, (b, false)) := by
  unfold wallUnit; rw [hF]; rfl

theorem wallUnit_near (b : Fin 3) (lo hi : ℤ) (z : Fin 3 → ℤ) (h : Hop) (hF : atFar b hi (z, h) = false)
    (hN : atNear b lo (z, h) = true) : wallUnit b lo hi (z, h) = (z, (b, true)) := by
  unfold wallUnit; rw [hF, hN]; rfl

theorem wallUnit_free (b : Fin 3) (lo hi : ℤ) (z : Fin 3 → ℤ) (h : Hop) (hF : atFar b hi (z, h) = false)
    (hN : atNear b lo (z, h) = false) : wallUnit b lo hi (z, h) = (moved (z, h), h) := by
  unfold wallUnit; rw [hF, hN]; rfl

theorem comp_off {b c : Fin 3} (hc : c ≠ b) (e : Bool) : comp b ((c, e) : Hop) = 0 := by
  show (if c = b then (if e then 1 else -1) else 0) = (0 : ℤ)
  exact if_neg hc

/-- (V1) THE WALLED STEP KEEPS A POPULATION INSIDE THE SLAB `x b ≤ y b ≤ x b + m`. Walls stand on
`b` only: a unit hopping on another axis moves freely and keeps its coordinate on `b`. -/
theorem wallStep_inside (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (s : List Placed)
    (inside : ∀ p ∈ s, x b ≤ p.1 b ∧ p.1 b ≤ x b + m) :
    ∀ q ∈ wallStep b (x b) (x b + m) s, x b ≤ q.1 b ∧ q.1 b ≤ x b + m := by
  intro q hq
  obtain ⟨⟨z, c, e⟩, hp, hpq⟩ := List.mem_map.mp hq
  rw [← hpq]
  have i1 : x b ≤ z b := (inside _ hp).1
  have i2 : z b ≤ x b + m := (inside _ hp).2
  cases hF : atFar b (x b + m) (z, (c, e))
  · cases hN : atNear b (x b) (z, (c, e))
    · rw [wallUnit_free b _ _ z (c, e) hF hN]
      show x b ≤ z b + comp b (c, e) ∧ z b + comp b (c, e) ≤ x b + m
      rcases Decidable.em (c = b) with hc | hc
      · rw [hc] at hF hN ⊢
        cases e
        · rw [atNear_bwd] at hN
          have hz := of_decide_eq_false hN
          rw [comp_bwd]
          exact ⟨by omega, by omega⟩
        · rw [atFar_fwd] at hF
          have hz := of_decide_eq_false hF
          rw [comp_fwd]
          exact ⟨by omega, by omega⟩
      · rw [comp_off hc]
        exact ⟨by omega, by omega⟩
    · rw [wallUnit_near b _ _ z (c, e) hF hN]
      exact ⟨i1, i2⟩
  · rw [wallUnit_far b _ _ z (c, e) hF]
    exact ⟨i1, i2⟩

/-! ## The two channels on `b` after the walled step -/

theorem atHop_self (h : Hop) (z : Fin 3 → ℤ) : (atHop h ((z, h) : Placed) : ℤ) = 1 := if_pos rfl

theorem atHop_ne {h k : Hop} (z : Fin 3 → ℤ) (hk : k ≠ h) : (atHop h ((z, k) : Placed) : ℤ) = 0 := if_neg hk

theorem cond_zero (D : Bool) : cond D (0 : ℤ) 0 = 0 := by cases D <;> rfl

theorem cond_cell_zero (D : Bool) (w z : Fin 3 → ℤ) (h : onCell w z = true → D = true) :
    cond D 0 (cellInd w z) = 0 := by
  cases hc : onCell w z
  · rw [cellInd_off w z hc]; exact cond_zero D
  · rw [h hc]; rfl

theorem cond_cell_keep (D : Bool) (w z : Fin 3 → ℤ) (h : onCell w z = true → D = false) :
    cond D 0 (cellInd w z) = cellInd w z := by
  cases hc : onCell w z
  · rw [cellInd_off w z hc]; exact cond_zero D
  · rw [h hc]; rfl

theorem cond2_cell_zero (D : Bool) (w z : Fin 3 → ℤ) (h : onCell w z = true → D = false) :
    cond D (cellInd w z) 0 = 0 := by
  cases hc : onCell w z
  · rw [cellInd_off w z hc]; exact cond_zero D
  · rw [h hc]; rfl

theorem cond2_cell_keep (D : Bool) (w z : Fin 3 → ℤ) (h : onCell w z = true → D = true) :
    cond D (cellInd w z) 0 = cellInd w z := by
  cases hc : onCell w z
  · rw [cellInd_off w z hc]; exact cond_zero D
  · rw [h hc]; rfl

/-- one unit's share of the forward channel at `y` after the walled step -/
theorem wall_fwd_unit (b : Fin 3) (lo hi : ℤ) (y : Fin 3 → ℤ) (p : Placed) :
    atHop (b, true) (wallUnit b lo hi p) * cellInd y (wallUnit b lo hi p).1
      = cond (decide (y b = hi + 1)) 0 (atHop (b, true) p * cellInd (below b y) p.1)
        + cond (decide (y b = lo)) (atHop (b, false) p * cellInd y p.1) 0 := by
  obtain ⟨z, c, e⟩ := p
  dsimp only
  rcases Decidable.em (c = b) with hc | hc
  · rw [hc]
    cases e
    · -- a unit hopping back
      rw [atHop_ne z (hop_ft b), zero_mul, cond_zero, atHop_self, one_mul, zero_add]
      rcases Decidable.em (z b = lo) with hz | hz
      · rw [wallUnit_near b lo hi z _ (atFar_bwd b hi z) (by rw [atNear_bwd]; exact decide_eq_true hz),
          atHop_self, one_mul]
        exact (cond2_cell_keep _ y z (fun h => decide_eq_true ((onCell_coord b y z h).symm.trans hz))).symm
      · rw [wallUnit_free b lo hi z _ (atFar_bwd b hi z) (by rw [atNear_bwd]; exact decide_eq_false hz),
          atHop_ne _ (hop_ft b), zero_mul]
        exact (cond2_cell_zero _ y z (fun h => decide_eq_false (fun e => hz ((onCell_coord b y z h).trans e)))).symm
    · -- a unit hopping forward
      rw [atHop_ne z (hop_tf b), zero_mul, cond_zero, atHop_self, one_mul, add_zero]
      rcases Decidable.em (z b = hi) with hz | hz
      · rw [wallUnit_far b lo hi z _ (by rw [atFar_fwd]; exact decide_eq_true hz), atHop_ne _ (hop_ft b),
          zero_mul]
        refine (cond_cell_zero _ (below b y) z (fun h => decide_eq_true ?_)).symm
        have e1 := onCell_coord b (below b y) z h
        rw [below_coord] at e1
        omega
      · rw [wallUnit_free b lo hi z _ (by rw [atFar_fwd]; exact decide_eq_false hz) (atNear_fwd b lo z),
          atHop_self, one_mul, cellInd_moved]
        refine (cond_cell_keep _ (below b y) z (fun h => decide_eq_false (fun e => hz ?_))).symm
        have e1 := onCell_coord b (below b y) z h
        rw [below_coord] at e1
        omega
  · rw [wallUnit_free b lo hi z _ (atFar_off hc e hi z) (atNear_off hc e lo z),
      atHop_ne _ (hop_off hc e true), atHop_ne _ (hop_off hc e true), atHop_ne _ (hop_off hc e false),
      zero_mul, zero_mul, zero_mul, cond_zero, cond_zero]
    exact (add_zero 0).symm

/-- one unit's share of the back channel at `y` after the walled step -/
theorem wall_bwd_unit (b : Fin 3) (lo hi : ℤ) (y : Fin 3 → ℤ) (p : Placed) :
    atHop (b, false) (wallUnit b lo hi p) * cellInd y (wallUnit b lo hi p).1
      = cond (decide (y b = lo - 1)) 0 (atHop (b, false) p * cellInd (above b y) p.1)
        + cond (decide (y b = hi)) (atHop (b, true) p * cellInd y p.1) 0 := by
  obtain ⟨z, c, e⟩ := p
  dsimp only
  rcases Decidable.em (c = b) with hc | hc
  · rw [hc]
    cases e
    · -- a unit hopping back
      rw [atHop_self, one_mul, atHop_ne z (hop_ft b), zero_mul, cond_zero, add_zero]
      rcases Decidable.em (z b = lo) with hz | hz
      · rw [wallUnit_near b lo hi z _ (atFar_bwd b hi z) (by rw [atNear_bwd]; exact decide_eq_true hz),
          atHop_ne _ (hop_tf b), zero_mul]
        refine (cond_cell_zero _ (above b y) z (fun h => decide_eq_true ?_)).symm
        have e1 := onCell_coord b (above b y) z h
        rw [above_coord] at e1
        omega
      · rw [wallUnit_free b lo hi z _ (atFar_bwd b hi z) (by rw [atNear_bwd]; exact decide_eq_false hz),
          atHop_self, one_mul, cellInd_moved]
        refine (cond_cell_keep _ (above b y) z (fun h => decide_eq_false (fun e => hz ?_))).symm
        have e1 := onCell_coord b (above b y) z h
        rw [above_coord] at e1
        omega
    · -- a unit hopping forward
      rw [atHop_ne z (hop_tf b), zero_mul, cond_zero, zero_add, atHop_self, one_mul]
      rcases Decidable.em (z b = hi) with hz | hz
      · rw [wallUnit_far b lo hi z _ (by rw [atFar_fwd]; exact decide_eq_true hz), atHop_self, one_mul]
        exact (cond2_cell_keep _ y z (fun h => decide_eq_true ((onCell_coord b y z h).symm.trans hz))).symm
      · rw [wallUnit_free b lo hi z _ (by rw [atFar_fwd]; exact decide_eq_false hz) (atNear_fwd b lo z),
          atHop_ne _ (hop_tf b), zero_mul]
        exact (cond2_cell_zero _ y z (fun h => decide_eq_false (fun e => hz ((onCell_coord b y z h).trans e)))).symm
  · rw [wallUnit_free b lo hi z _ (atFar_off hc e hi z) (atNear_off hc e lo z),
      atHop_ne _ (hop_off hc e false), atHop_ne _ (hop_off hc e false), atHop_ne _ (hop_off hc e true),
      zero_mul, zero_mul, zero_mul, cond_zero, cond_zero]
    exact (add_zero 0).symm

/-- (V1) THE FORWARD CHANNEL AFTER THE WALLED STEP, at every cell, for every population:
`ρ₊′(y) = [y b ≠ hi + 1]·ρ₊(y − e_b) + [y b = lo]·ρ₋(y)`. -/
theorem wallStep_fwd (b : Fin 3) (lo hi : ℤ) (y : Fin 3 → ℤ) (s : List Placed) :
    fwd b y (wallStep b lo hi s)
      = cond (decide (y b = hi + 1)) 0 (fwd b (below b y) s) + cond (decide (y b = lo)) (bwd b y s) 0 := by
  show TwoReadings.sum (fun p : Placed => atHop (b, true) p * cellInd y p.1) (s.map (wallUnit b lo hi)) = _
  rw [sum_map, sum_ext (wall_fwd_unit b lo hi y) s, sum_cond2]
  rfl

/-- (V1) THE BACK CHANNEL AFTER THE WALLED STEP:
`ρ₋′(y) = [y b ≠ lo − 1]·ρ₋(y + e_b) + [y b = hi]·ρ₊(y)`. -/
theorem wallStep_bwd (b : Fin 3) (lo hi : ℤ) (y : Fin 3 → ℤ) (s : List Placed) :
    bwd b y (wallStep b lo hi s)
      = cond (decide (y b = lo - 1)) 0 (bwd b (above b y) s) + cond (decide (y b = hi)) (fwd b y s) 0 := by
  show TwoReadings.sum (fun p : Placed => atHop (b, false) p * cellInd y p.1) (s.map (wallUnit b lo hi)) = _
  rw [sum_map, sum_ext (wall_bwd_unit b lo hi y) s, sum_cond2]
  rfl

theorem fwd_inner (b : Fin 3) (lo hi : ℤ) (y : Fin 3 → ℤ) (s : List Placed) (h1 : y b ≠ hi + 1)
    (h2 : y b ≠ lo) : fwd b y (wallStep b lo hi s) = fwd b (below b y) s := by
  rw [wallStep_fwd, decide_eq_false h1, decide_eq_false h2]
  exact add_zero _

theorem fwd_near (b : Fin 3) (lo hi : ℤ) (y : Fin 3 → ℤ) (s : List Placed) (h1 : y b ≠ hi + 1)
    (h2 : y b = lo) : fwd b y (wallStep b lo hi s) = fwd b (below b y) s + bwd b y s := by
  rw [wallStep_fwd, decide_eq_false h1, decide_eq_true h2]
  rfl

theorem bwd_inner (b : Fin 3) (lo hi : ℤ) (y : Fin 3 → ℤ) (s : List Placed) (h1 : y b ≠ lo - 1)
    (h2 : y b ≠ hi) : bwd b y (wallStep b lo hi s) = bwd b (above b y) s := by
  rw [wallStep_bwd, decide_eq_false h1, decide_eq_false h2]
  exact add_zero _

theorem bwd_far (b : Fin 3) (lo hi : ℤ) (y : Fin 3 → ℤ) (s : List Placed) (h1 : y b ≠ lo - 1)
    (h2 : y b = hi) : bwd b y (wallStep b lo hi s) = bwd b (above b y) s + fwd b y s := by
  rw [wallStep_bwd, decide_eq_false h1, decide_eq_true h2]
  rfl

/-- a hop on another axis is carried by the walled step as by the tick:
`ρ_h′(y) = ρ_h(y − e_h)` -/
theorem wallStep_off (b : Fin 3) (lo hi : ℤ) (k : Hop) (hk : k.1 ≠ b) (y : Fin 3 → ℤ) (s : List Placed) :
    hopDensity k y (wallStep b lo hi s) = hopDensity k (back k y) s := by
  obtain ⟨c, e⟩ := k
  have hc : c ≠ b := hk
  show TwoReadings.sum (fun p : Placed => atHop (c, e) p * cellInd y p.1) (s.map (wallUnit b lo hi)) = _
  rw [sum_map]
  refine sum_ext (fun p => ?_) s
  obtain ⟨z, h⟩ := p
  dsimp only
  rcases Decidable.em (h = (c, e)) with hp | hp
  · rw [hp, wallUnit_free b lo hi z _ (atFar_off hc e hi z) (atNear_off hc e lo z), atHop_self, atHop_self,
      cellInd_moved]
  · rw [atHop_ne z hp, zero_mul]
    cases hF : atFar b hi (z, h)
    · cases hN : atNear b lo (z, h)
      · rw [wallUnit_free b lo hi z h hF hN, atHop_ne _ hp, zero_mul]
      · rw [wallUnit_near b lo hi z h hF hN, atHop_ne _ (fun e' => hc (congrArg Prod.fst e').symm), zero_mul]
    · rw [wallUnit_far b lo hi z h hF, atHop_ne _ (fun e' => hc (congrArg Prod.fst e').symm), zero_mul]

/-! ## (V2) The records of the walled window are the ring's step -/

theorem length_run (b : Fin 3) : ∀ (n : ℕ) (x : Fin 3 → ℤ), (run b n x).length = n
  | 0, _ => rfl
  | n + 1, x => by show (run b n (above b x)).length + 1 = n + 1; rw [length_run b n (above b x)]

theorem map_run_shift {β : Type} (b : Fin 3) (f g : (Fin 3 → ℤ) → β) : ∀ (m : ℕ) (x : Fin 3 → ℤ),
    (∀ k, k < m → f (walk b (k + 1) x) = g (walk b k x)) → (run b m (above b x)).map f = (run b m x).map g
  | 0, _, _ => rfl
  | m + 1, x, h => by
      show f (above b x) :: (run b m (above b (above b x))).map f = g x :: (run b m (above b x)).map g
      rw [map_run_shift b f g m (above b x) (fun k hk => h (k + 1) (Nat.succ_lt_succ hk)),
        show f (above b x) = g x from h 0 (Nat.succ_pos m)]

theorem sum_run_shift (b : Fin 3) (f g : (Fin 3 → ℤ) → ℤ) : ∀ (m : ℕ) (x : Fin 3 → ℤ),
    (∀ k, k < m → f (walk b (k + 1) x) = g (walk b k x)) →
      TwoReadings.sum f (run b m (above b x)) = TwoReadings.sum g (run b m x)
  | 0, _, _ => rfl
  | m + 1, x, h => by
      show f (above b x) + TwoReadings.sum f (run b m (above b (above b x)))
        = g x + TwoReadings.sum g (run b m (above b x))
      rw [sum_run_shift b f g m (above b x) (fun k hk => h (k + 1) (Nat.succ_lt_succ hk)),
        show f (above b x) = g x from h 0 (Nat.succ_pos m)]

theorem sum_run_snoc (b : Fin 3) (F : (Fin 3 → ℤ) → ℤ) (m : ℕ) (x : Fin 3 → ℤ) :
    TwoReadings.sum F (run b (m + 1) x) = TwoReadings.sum F (run b m x) + F (walk b m x) := by
  rw [run_succ_last, sum_append]
  show _ + (F (walk b m x) + 0) = _
  rw [add_zero]

theorem record_snoc (h : Hop) (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (S : List Placed) :
    record h (run b (m + 1) x) S = record h (run b m x) S ++ [decide (hopDensity h (walk b m x) S = 1)] := by
  unfold record; rw [run_succ_last, List.map_append]; rfl

theorem record_shift (h h' : Hop) (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (S S' : List Placed)
    (hyp : ∀ k, k < m → hopDensity h (walk b (k + 1) x) S = hopDensity h' (walk b k x) S') :
    record h (run b m (above b x)) S = record h' (run b m x) S' :=
  map_run_shift b _ _ m x (fun k hk => by
    show decide (hopDensity h (walk b (k + 1) x) S = 1) = decide (hopDensity h' (walk b k x) S' = 1)
    rw [hyp k hk])

theorem streamIn_snoc' : ∀ (a : Bool) (L : List Bool) (z : Bool), streamIn a (L ++ [z]) = (a :: L, z)
  | _, [], _ => rfl
  | a, c :: L, z => by
      show (a :: (streamIn c (L ++ [z])).1, (streamIn c (L ++ [z])).2) = (a :: c :: L, z)
      rw [streamIn_snoc' c L z]

theorem closedStep_cons (fw : List Bool) (a : Bool) (bk : List Bool) :
    closedStep fw (a :: bk) = ((streamIn a fw).1, bk ++ [(streamIn a fw).2]) := rfl

/-- The records of a window after any step whose channels on `b` obey the four cell identities of
the walled step are `closedStep` of the records before it. -/
theorem records_of_cells (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (S S' : List Placed)
    (f0 : fwd b x S' = bwd b x S)
    (fk : ∀ k, k < m → fwd b (walk b (k + 1) x) S' = fwd b (walk b k x) S)
    (bk : ∀ k, k < m → bwd b (walk b k x) S' = bwd b (walk b (k + 1) x) S)
    (bm : bwd b (walk b m x) S' = fwd b (walk b m x) S) :
    (record (b, true) (run b (m + 1) x) S', record (b, false) (run b (m + 1) x) S')
      = closedStep (record (b, true) (run b (m + 1) x) S) (record (b, false) (run b (m + 1) x) S) := by
  have hbk0 : record (b, false) (run b (m + 1) x) S
      = decide (hopDensity (b, false) x S = 1) :: record (b, false) (run b m (above b x)) S := rfl
  rw [hbk0, closedStep_cons, record_snoc (b, true) b m x S, streamIn_snoc']
  have f0' : hopDensity (b, true) x S' = hopDensity (b, false) x S := f0
  have h1 : record (b, true) (run b (m + 1) x) S'
      = decide (hopDensity (b, false) x S = 1) :: record (b, true) (run b m x) S := by
    show decide (hopDensity (b, true) x S' = 1) :: record (b, true) (run b m (above b x)) S' = _
    rw [f0', record_shift (b, true) (b, true) b m x S' S fk]
  have bm' : hopDensity (b, false) (walk b m x) S' = hopDensity (b, true) (walk b m x) S := bm
  have h2 : record (b, false) (run b (m + 1) x) S'
      = record (b, false) (run b m (above b x)) S ++ [decide (hopDensity (b, true) (walk b m x) S = 1)] := by
    rw [record_snoc (b, false) b m x S', bm',
      record_shift (b, false) (b, false) b m x S S' (fun k hk => (bk k hk).symm)]
  rw [h1, h2]

/-- the two channels feeding the window from outside are empty when the population is inside the
slab -/
theorem empty_cell (b : Fin 3) (h : Hop) (w : Fin 3 → ℤ) :
    ∀ s : List Placed, (∀ p ∈ s, p.1 b ≠ w b) → hopDensity h w s = 0
  | [], _ => rfl
  | p :: s, hs => by
      show atHop h p * cellInd w p.1 + hopDensity h w s = 0
      have c0 : cellInd w p.1 = 0 := by
        cases hc : onCell w p.1
        · exact cellInd_off w p.1 hc
        · exact absurd (onCell_coord b w p.1 hc) (hs p (List.Mem.head s))
      rw [c0, empty_cell b h w s (fun q hq => hs q (List.Mem.tail p hq)), mul_zero, add_zero]

theorem feeds_empty (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (s : List Placed)
    (inside : ∀ p ∈ s, x b ≤ p.1 b ∧ p.1 b ≤ x b + m) :
    fwd b (below b x) s = 0 ∧ bwd b (walk b (m + 1) x) s = 0 := by
  refine ⟨empty_cell b _ _ s (fun p hp => ?_), empty_cell b _ _ s (fun p hp => ?_)⟩
  · rw [below_coord]; have i1 := (inside p hp).1; intro e; omega
  · rw [walk_coord]; have i2 := (inside p hp).2; intro e; omega

/-- the four cell identities of the walled step on the window `run b (m + 1) x` -/
theorem wallStep_cells (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (s : List Placed)
    (near : fwd b (below b x) s = 0) (far : bwd b (walk b (m + 1) x) s = 0) :
    fwd b x (wallStep b (x b) (x b + m) s) = bwd b x s
    ∧ (∀ k, k < m → fwd b (walk b (k + 1) x) (wallStep b (x b) (x b + m) s) = fwd b (walk b k x) s)
    ∧ (∀ k, k < m → bwd b (walk b k x) (wallStep b (x b) (x b + m) s) = bwd b (walk b (k + 1) x) s)
    ∧ bwd b (walk b m x) (wallStep b (x b) (x b + m) s) = fwd b (walk b m x) s := by
  refine ⟨?_, fun k hk => ?_, fun k hk => ?_, ?_⟩
  · rw [fwd_near b _ _ x s (fun e => by omega) rfl, near, zero_add]
  · rw [fwd_inner b _ _ (walk b (k + 1) x) s (by rw [walk_coord]; intro e; omega)
      (by rw [walk_coord]; intro e; omega), walk_succ, below_above]
  · rw [bwd_inner b _ _ (walk b k x) s (by rw [walk_coord]; intro e; omega)
      (by rw [walk_coord]; intro e; omega), ← walk_succ]
  · rw [bwd_far b _ _ (walk b m x) s (by rw [walk_coord]; intro e; omega) (walk_coord b m x), ← walk_succ,
      far, zero_add]

/-- (V2) THE PLACED-UNIT STEP IS THE RECORDS' STEP. When no unit outside the window is about to
step into it, the window's records after the walled step are `closedStep` of its records. -/
theorem wallStep_records (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (s : List Placed)
    (near : fwd b (below b x) s = 0) (far : bwd b (walk b (m + 1) x) s = 0) :
    (record (b, true) (run b (m + 1) x) (wallStep b (x b) (x b + m) s),
      record (b, false) (run b (m + 1) x) (wallStep b (x b) (x b + m) s))
      = closedStep (record (b, true) (run b (m + 1) x) s) (record (b, false) (run b (m + 1) x) s) := by
  obtain ⟨f0, fk, bk, bm⟩ := wallStep_cells b m x s near far
  exact records_of_cells b m x s _ f0 fk bk bm

/-- (V2) THE JOIN: the ring of the stepped population is one `unshift` of the ring of the
population. -/
theorem wallStep_ring (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (s : List Placed)
    (near : fwd b (below b x) s = 0) (far : bwd b (walk b (m + 1) x) s = 0) :
    ring (record (b, true) (run b (m + 1) x) (wallStep b (x b) (x b + m) s))
        (record (b, false) (run b (m + 1) x) (wallStep b (x b) (x b + m) s))
      = InverseSquare.unshift
          (ring (record (b, true) (run b (m + 1) x) s) (record (b, false) (run b (m + 1) x) s)) := by
  rw [← step_is_unshift _ _ (by rw [length_record, length_record])]
  exact congrArg (fun q : List Bool × List Bool => ring q.1 q.2) (wallStep_records b m x s near far)

/-- a population inside the slab stays inside it through `k` walled steps -/
theorem wallStepN_inside (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (s : List Placed)
    (inside : ∀ p ∈ s, x b ≤ p.1 b ∧ p.1 b ≤ x b + m) :
    ∀ k : ℕ, ∀ p ∈ wallStepN b (x b) (x b + m) k s, x b ≤ p.1 b ∧ p.1 b ≤ x b + m
  | 0 => inside
  | k + 1 => wallStep_inside b m x _ (wallStepN_inside b m x s inside k)

/-- (V2) `k` walled steps of a population inside the window are `stepN k` of its records -/
theorem wallStepN_records (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (s : List Placed)
    (inside : ∀ p ∈ s, x b ≤ p.1 b ∧ p.1 b ≤ x b + m) : ∀ k : ℕ,
    (record (b, true) (run b (m + 1) x) (wallStepN b (x b) (x b + m) k s),
      record (b, false) (run b (m + 1) x) (wallStepN b (x b) (x b + m) k s))
      = stepN k (record (b, true) (run b (m + 1) x) s, record (b, false) (run b (m + 1) x) s)
  | 0 => rfl
  | k + 1 => by
      obtain ⟨n0, f0⟩ := feeds_empty b m x _ (wallStepN_inside b m x s inside k)
      show (record (b, true) (run b (m + 1) x) (wallStep b (x b) (x b + m) (wallStepN b (x b) (x b + m) k s)),
          record (b, false) (run b (m + 1) x) (wallStep b (x b) (x b + m) (wallStepN b (x b) (x b + m) k s)))
        = closedStep (stepN k (record (b, true) (run b (m + 1) x) s, record (b, false) (run b (m + 1) x) s)).1
            (stepN k (record (b, true) (run b (m + 1) x) s, record (b, false) (run b (m + 1) x) s)).2
      rw [wallStep_records b m x _ n0 f0, ← wallStepN_records b m x s inside k]

/-- (V2) `k` walled steps are `k` rotations of the ring -/
theorem wallStepN_ring (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (s : List Placed)
    (inside : ∀ p ∈ s, x b ≤ p.1 b ∧ p.1 b ≤ x b + m) (k : ℕ) :
    ring (record (b, true) (run b (m + 1) x) (wallStepN b (x b) (x b + m) k s))
        (record (b, false) (run b (m + 1) x) (wallStepN b (x b) (x b + m) k s))
      = unshiftN k (ring (record (b, true) (run b (m + 1) x) s) (record (b, false) (run b (m + 1) x) s)) := by
  rw [← (stepN_is_unshiftN _ _ (by rw [length_record, length_record]) k).1]
  exact congrArg (fun q : List Bool × List Bool => ring q.1 q.2) (wallStepN_records b m x s inside k)

/-! ## (V3) What follows on the population -/

/-- channel exclusion is kept by the walled step, for a population inside the slab -/
private theorem wallStep_excl (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (s : List Placed)
    (inside : ∀ p ∈ s, x b ≤ p.1 b ∧ p.1 b ≤ x b + m)
    (excl : ∀ h y, hopDensity h y s * hopDensity h y s = hopDensity h y s) :
    ∀ h y, hopDensity h y (wallStep b (x b) (x b + m) s) * hopDensity h y (wallStep b (x b) (x b + m) s)
      = hopDensity h y (wallStep b (x b) (x b + m) s) := by
  intro h y
  obtain ⟨c, e⟩ := h
  rcases Decidable.em (c = b) with hc | hc
  · rw [hc]
    cases e
    · show bwd b y (wallStep b (x b) (x b + m) s) * bwd b y (wallStep b (x b) (x b + m) s)
        = bwd b y (wallStep b (x b) (x b + m) s)
      rw [wallStep_bwd]
      cases h1 : decide (y b = x b - 1) <;> cases h2 : decide (y b = x b + m)
      · show (bwd b (above b y) s + 0) * (bwd b (above b y) s + 0) = bwd b (above b y) s + 0
        rw [add_zero]; exact excl _ _
      · have e2 := of_decide_eq_true h2
        have z0 : bwd b (above b y) s = 0 := empty_cell b _ _ s (fun p hp => by
          rw [above_coord]; have i2 := (inside p hp).2; intro e; omega)
        show (bwd b (above b y) s + fwd b y s) * (bwd b (above b y) s + fwd b y s)
          = bwd b (above b y) s + fwd b y s
        rw [z0, zero_add]; exact excl _ _
      · show ((0 : ℤ) + 0) * (0 + 0) = 0 + 0
        rfl
      · have e1 := of_decide_eq_true h1
        have e2 := of_decide_eq_true h2
        exact absurd (e1.symm.trans e2) (fun e => by omega)
    · show fwd b y (wallStep b (x b) (x b + m) s) * fwd b y (wallStep b (x b) (x b + m) s)
        = fwd b y (wallStep b (x b) (x b + m) s)
      rw [wallStep_fwd]
      cases h1 : decide (y b = x b + m + 1) <;> cases h2 : decide (y b = x b)
      · show (fwd b (below b y) s + 0) * (fwd b (below b y) s + 0) = fwd b (below b y) s + 0
        rw [add_zero]; exact excl _ _
      · have e2 := of_decide_eq_true h2
        have z0 : fwd b (below b y) s = 0 := empty_cell b _ _ s (fun p hp => by
          rw [below_coord]; have i1 := (inside p hp).1; intro e; omega)
        show (fwd b (below b y) s + bwd b y s) * (fwd b (below b y) s + bwd b y s)
          = fwd b (below b y) s + bwd b y s
        rw [z0, zero_add]; exact excl _ _
      · show ((0 : ℤ) + 0) * (0 + 0) = 0 + 0
        rfl
      · have e1 := of_decide_eq_true h1
        have e2 := of_decide_eq_true h2
        exact absurd (e1.symm.trans e2) (fun e => by omega)
  · rw [wallStep_off b _ _ (c, e) hc]
    exact excl _ _

private theorem wallStepN_excl (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (s : List Placed)
    (inside : ∀ p ∈ s, x b ≤ p.1 b ∧ p.1 b ≤ x b + m)
    (excl : ∀ h y, hopDensity h y s * hopDensity h y s = hopDensity h y s) : ∀ k : ℕ,
    ∀ h y, hopDensity h y (wallStepN b (x b) (x b + m) k s) * hopDensity h y (wallStepN b (x b) (x b + m) k s)
      = hopDensity h y (wallStepN b (x b) (x b + m) k s)
  | 0 => excl
  | k + 1 => wallStep_excl b m x _ (wallStepN_inside b m x s inside k) (wallStepN_excl b m x s inside excl k)

theorem flux_split (b : Fin 3) (w : List (Fin 3 → ℤ)) (S : List Placed) :
    windowFlux b w S = TwoReadings.sum (fun y => fwd b y S) w + TwoReadings.sum (fun y => bwd b y S) w := by
  unfold windowFlux; rw [← sum_add]; exact sum_ext (fun y => flux_axis b y S) w

theorem drift_split (b : Fin 3) (w : List (Fin 3 → ℤ)) (S : List Placed) :
    windowDrift b w S = TwoReadings.sum (fun y => fwd b y S) w - TwoReadings.sum (fun y => bwd b y S) w := by
  unfold windowDrift; rw [← TwoReadings.sum_sub]; exact sum_ext (fun y => momentum_axis b y S) w

/-- the window's two channel sums after the walled step -/
theorem walled_sums (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (s : List Placed)
    (near : fwd b (below b x) s = 0) (far : bwd b (walk b (m + 1) x) s = 0) :
    TwoReadings.sum (fun y => fwd b y (wallStep b (x b) (x b + m) s)) (run b (m + 1) x)
        = bwd b x s + TwoReadings.sum (fun y => fwd b y s) (run b m x)
    ∧ TwoReadings.sum (fun y => bwd b y (wallStep b (x b) (x b + m) s)) (run b (m + 1) x)
        = TwoReadings.sum (fun y => bwd b y s) (run b m (above b x)) + fwd b (walk b m x) s := by
  obtain ⟨f0, fk, bk, bm⟩ := wallStep_cells b m x s near far
  refine ⟨?_, ?_⟩
  · show fwd b x (wallStep b (x b) (x b + m) s)
        + TwoReadings.sum (fun y => fwd b y (wallStep b (x b) (x b + m) s)) (run b m (above b x)) = _
    rw [f0, sum_run_shift b _ (fun y => fwd b y s) m x fk]
  · rw [sum_run_snoc, bm, sum_run_shift b (fun y => bwd b y s) (fun y => bwd b y (wallStep b (x b) (x b + m) s))
      m x (fun k hk => (bk k hk).symm)]

/-- (V3) THE WINDOW'S COUNT ON THE AXIS IS KEPT by the walled step -/
theorem walled_count (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (s : List Placed)
    (near : fwd b (below b x) s = 0) (far : bwd b (walk b (m + 1) x) s = 0) :
    windowFlux b (run b (m + 1) x) (wallStep b (x b) (x b + m) s) = windowFlux b (run b (m + 1) x) s := by
  obtain ⟨c1, c2⟩ := walled_sums b m x s near far
  rw [flux_split, flux_split, c1, c2, sum_run_snoc b (fun y => fwd b y s)]
  show _ = _ + (bwd b x s + TwoReadings.sum (fun y => bwd b y s) (run b m (above b x)))
  ring

/-- (V3) THE IMPULSE ON THE WALLS. Through the walled step the window's drift on `b` changes by
`−2 ×` the units turned at the far wall (the forward units at the last cell) `+ 2 ×` those turned
at the near wall (the back units at the first cell). -/
theorem walled_drift (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (s : List Placed)
    (near : fwd b (below b x) s = 0) (far : bwd b (walk b (m + 1) x) s = 0) :
    windowDrift b (run b (m + 1) x) (wallStep b (x b) (x b + m) s) - windowDrift b (run b (m + 1) x) s
      = -2 * fwd b (walk b m x) s + 2 * bwd b x s := by
  obtain ⟨c1, c2⟩ := walled_sums b m x s near far
  rw [drift_split, drift_split, c1, c2, sum_run_snoc b (fun y => fwd b y s)]
  show _ - (_ - (bwd b x s + TwoReadings.sum (fun y => bwd b y s) (run b m (above b x)))) = _
  ring

/-- the window's own placed units lie inside its slab -/
theorem placed_inside (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (φ : Field) :
    ∀ p ∈ placed φ (run b (m + 1) x), x b ≤ p.1 b ∧ p.1 b ≤ x b + m := by
  intro p hp
  have h := mem_run_coord b (m + 1) x p.1 (mem_placed φ _ p hp)
  push_cast at h
  exact ⟨h.1, by omega⟩

/-- (V3) THE HEAD-ON PAIRS AFTER `k` STEPS ARE THE RING'S SELF-COINCIDENCES AFTER `k` ROTATIONS.
For the window's own placed units, the restriction of a field `φ` to the window, twice the head-on
pairs of the window after `k` walled steps are the coincidences of the ring, rotated `k` times,
with its own reverse. -/
theorem head_on_after (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (φ : Field) (k : ℕ) :
    2 * TwoReadings.sum (fun y => fwd b y (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x)))
          * bwd b y (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x))))
        (run b (m + 1) x)
      = (InverseSquare.coin
          (unshiftN k (ring (record (b, true) (run b (m + 1) x) (placed φ (run b (m + 1) x)))
            (record (b, false) (run b (m + 1) x) (placed φ (run b (m + 1) x)))))
          (unshiftN k (ring (record (b, true) (run b (m + 1) x) (placed φ (run b (m + 1) x)))
            (record (b, false) (run b (m + 1) x) (placed φ (run b (m + 1) x))))).reverse
          : ℤ) := by
  rw [← wallStepN_ring b m x _ (placed_inside b m x φ) k,
    ring_head_on _ _ (by rw [length_record, length_record]), Nat.cast_mul,
    coin_record_of b _ (wallStepN_excl b m x _ (placed_inside b m x φ)
      (restrict_channels φ _ (run_nodup b (m + 1) x)) k) (run b (m + 1) x)]
  rfl

/-- (V3) THE CLOSED WINDOW'S LAW IS ABOUT PLACED UNITS. For the window's own placed units, the
restriction of a field `φ` to the window: its ring is a record of `(m + 1) + (m + 1)` cells whose
mass is the window's count on the axis, and `k` walled steps are `unshiftN k` of it. So
`ClosedWindow.closed_law` and `closed_shifted_total` (over the records of that length and mass)
read on walled windows of placed units. -/
theorem walled_ring (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (φ : Field) (k : ℕ) :
    ring (record (b, true) (run b (m + 1) x) (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x))))
        (record (b, false) (run b (m + 1) x) (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x))))
      = unshiftN k (ring (record (b, true) (run b (m + 1) x) (placed φ (run b (m + 1) x)))
          (record (b, false) (run b (m + 1) x) (placed φ (run b (m + 1) x))))
    ∧ (ring (record (b, true) (run b (m + 1) x) (placed φ (run b (m + 1) x)))
        (record (b, false) (run b (m + 1) x) (placed φ (run b (m + 1) x)))).length
      = (m + 1) + (m + 1)
    ∧ (numOnes (ring (record (b, true) (run b (m + 1) x) (placed φ (run b (m + 1) x)))
        (record (b, false) (run b (m + 1) x) (placed φ (run b (m + 1) x)))) : ℤ)
      = windowFlux b (run b (m + 1) x) (placed φ (run b (m + 1) x)) := by
  refine ⟨wallStepN_ring b m x _ (placed_inside b m x φ) k, ?_, ?_⟩
  · rw [ring, List.length_append, List.length_reverse, length_record, length_record, length_run]
  · rw [ring_mass, Nat.cast_add, numOnes_record _ φ _ (run_nodup b (m + 1) x),
      numOnes_record _ φ _ (run_nodup b (m + 1) x), flux_split]
    rfl

/-! ## (V4) The grid's wall keeps one unit to a channel -/

/-- (V4) THE GRID'S WALL KEEPS ONE UNIT TO A CHANNEL. A forward and a back unit at the far cell of a
window go, through the walled step, to two channels, one unit in each: the forward unit turned in
its cell, the back unit one cell back. -/
theorem new_wall_keeps (b : Fin 3) (n : ℕ) (x : Fin 3 → ℤ) :
    bwd b (walk b (n + 1) x) (wallStep b (x b) (x b + ((n + 1 : ℕ) : ℤ))
        [(walk b (n + 1) x, (b, true)), (walk b (n + 1) x, (b, false))]) = 1
    ∧ bwd b (walk b n x) (wallStep b (x b) (x b + ((n + 1 : ℕ) : ℤ))
        [(walk b (n + 1) x, (b, true)), (walk b (n + 1) x, (b, false))]) = 1 := by
  have hf : fwd b (walk b (n + 1) x) [(walk b (n + 1) x, (b, true)), (walk b (n + 1) x, (b, false))] = 1 := by
    show atHop (b, true) ((walk b (n + 1) x, (b, true)) : Placed) * cellInd (walk b (n + 1) x) (walk b (n + 1) x)
        + (atHop (b, true) ((walk b (n + 1) x, (b, false)) : Placed) * cellInd (walk b (n + 1) x) (walk b (n + 1) x)
          + 0) = 1
    rw [atHop_self, atHop_ne _ (hop_ft b), cellInd_self]
    rfl
  have hb : bwd b (walk b (n + 1) x) [(walk b (n + 1) x, (b, true)), (walk b (n + 1) x, (b, false))] = 1 := by
    show atHop (b, false) ((walk b (n + 1) x, (b, true)) : Placed) * cellInd (walk b (n + 1) x) (walk b (n + 1) x)
        + (atHop (b, false) ((walk b (n + 1) x, (b, false)) : Placed) * cellInd (walk b (n + 1) x) (walk b (n + 1) x)
          + 0) = 1
    rw [atHop_self, atHop_ne _ (hop_tf b), cellInd_self]
    rfl
  have inside : ∀ p ∈ [(walk b (n + 1) x, (b, true)), (walk b (n + 1) x, (b, false))],
      x b ≤ p.1 b ∧ p.1 b ≤ x b + ((n + 1 : ℕ) : ℤ) := by
    intro p hp
    have e : p.1 = walk b (n + 1) x := by
      rcases List.mem_cons.mp hp with h | h
      · rw [h]
      · rcases List.mem_cons.mp h with h' | h'
        · rw [h']
        · exact absurd h' List.not_mem_nil
    rw [e, walk_coord]
    exact ⟨by omega, by omega⟩
  obtain ⟨_, far⟩ := feeds_empty b (n + 1) x _ inside
  obtain ⟨_, _, bk, bm⟩ := wallStep_cells b (n + 1) x _ (feeds_empty b (n + 1) x _ inside).1 far
  refine ⟨?_, ?_⟩
  · rw [bm, hf]
  · rw [bk n (Nat.lt_succ_self n), hb]

end WalledWindow
end Physics
end InformationTheory
