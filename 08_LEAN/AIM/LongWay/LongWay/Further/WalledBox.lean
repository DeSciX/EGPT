-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.WalledWindow
public import LongWay.Further.Box
-- `box_excl` uses the core file's private `WalledWindow.wallStep_excl`.
import all LongWay.Fluid.WalledWindow

/-!
# The box walled on all three axes: one tick, parted by the axis of each hop

The population is one list of placed units. Every hop names exactly one axis (one unit step a
tick), so the population parts into three classes by the axis of the hop (`axisPart`). The box
has corner `lo` and `m c + 1` cells on axis `c`: walls at `lo c` and `lo c + m c`.

* (K3a) `boxUnit`, `boxStep`: a unit hopping on axis `c` takes `WalledWindow.wallUnit c (lo c)
  (lo c + m c)`; the step on a population is the map. No new rule: on each axis it is the wall
  already built.
* (K3b) `boxUnit_axis`, `axisPart_boxStep`: a walled unit keeps its hop's axis, so the box step
  keeps the classes. `boxStep_axisPart`: on class `c` the box step IS `wallStep c`.
  `sum_parts`, `box_sum_parts`: any reading that adds over the population is the sum of its values
  on the three stepped classes. `only_class`, `box_reading`: a reading that is zero off axis `c`
  sees only class `c`; `box_hop`, `box_momentum`, `box_flux`: `hopDensity (c, e)`, `momentumDensity
  c`, `fluxDensity c c` of the box step are those of `wallStep c` on class `c`; `box_density`:
  the count at a cell is the three classes' fluxes, each through its own wall.
* (K3c) `box_excl` (exclusion kept, for the restriction of a field to a window), `box_ring` (the ring of a run along `c` after the box step is
  the ring rotated once), `box_drift` (the run's drift changes by the two wall terms),
  `box_run_count` (the run's count on its axis is kept), `box_count` (the box's count is kept).
  The box needs, on each axis `c`, only that the units hopping on `c` lie between the walls on `c`
  (`inside`); the units hopping on another axis are not constrained on `c`.

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace WalledBox

open TwoReadings MassShell Stress LocalBalance LatticeEquation Channels Window ClosedWindow
  WalledWindow Box
open FieldLevel (Field placed restrict_channels)

/-! ## (K3a) The box step -/

/-- (K3a) ONE UNIT THROUGH THE BOX STEP: the wall of its hop's axis -/
def boxUnit (lo : Fin 3 → ℤ) (m : Fin 3 → ℕ) (p : Placed) : Placed :=
  wallUnit p.2.1 (lo p.2.1) (lo p.2.1 + (m p.2.1 : ℤ)) p

/-- (K3a) THE BOX STEP on a population -/
def boxStep (lo : Fin 3 → ℤ) (m : Fin 3 → ℕ) (s : List Placed) : List Placed := s.map (boxUnit lo m)

/-- the units of `s` hopping on axis `c`, in order -/
def axisPart (c : Fin 3) : List Placed → List Placed
  | [] => []
  | p :: s => cond (decide (p.2.1 = c)) (p :: axisPart c s) (axisPart c s)

/-! ## (K3b) The partition by axis -/

/-- a walled unit keeps its hop's axis -/
theorem wallUnit_axis (b : Fin 3) (lo hi : ℤ) (p : Placed) : (wallUnit b lo hi p).2.1 = p.2.1 := by
  obtain ⟨z, h⟩ := p
  cases hF : atFar b hi (z, h)
  · cases hN : atNear b lo (z, h)
    · rw [wallUnit_free b lo hi z h hF hN]
    · rw [wallUnit_near b lo hi z h hF hN]
      have e : h = (b, false) := of_decide_eq_true ((Bool.and_eq_true _ _).mp hN).1
      rw [e]
  · rw [wallUnit_far b lo hi z h hF]
    have e : h = (b, true) := of_decide_eq_true ((Bool.and_eq_true _ _).mp hF).1
    rw [e]

theorem boxUnit_axis (lo : Fin 3 → ℤ) (m : Fin 3 → ℕ) (p : Placed) : (boxUnit lo m p).2.1 = p.2.1 :=
  wallUnit_axis _ _ _ p

/-- (K3b) the box step keeps the classes -/
theorem axisPart_boxStep (lo : Fin 3 → ℤ) (m : Fin 3 → ℕ) (c : Fin 3) :
    ∀ s : List Placed, axisPart c (boxStep lo m s) = boxStep lo m (axisPart c s)
  | [] => rfl
  | p :: s => by
      show cond (decide ((boxUnit lo m p).2.1 = c)) (boxUnit lo m p :: axisPart c (boxStep lo m s))
          (axisPart c (boxStep lo m s))
        = boxStep lo m (cond (decide (p.2.1 = c)) (p :: axisPart c s) (axisPart c s))
      rw [boxUnit_axis, axisPart_boxStep lo m c s]
      cases decide (p.2.1 = c) <;> rfl

/-- (K3b) on class `c` the box step is the one-axis wall on `c` -/
theorem boxStep_axisPart (lo : Fin 3 → ℤ) (m : Fin 3 → ℕ) (c : Fin 3) :
    ∀ s : List Placed, boxStep lo m (axisPart c s) = wallStep c (lo c) (lo c + (m c : ℤ)) (axisPart c s)
  | [] => rfl
  | p :: s => by
      cases h : decide (p.2.1 = c)
      · show boxStep lo m (cond (decide (p.2.1 = c)) (p :: axisPart c s) (axisPart c s))
          = wallStep c (lo c) (lo c + (m c : ℤ)) (cond (decide (p.2.1 = c)) (p :: axisPart c s) (axisPart c s))
        rw [h]
        exact boxStep_axisPart lo m c s
      · show boxStep lo m (cond (decide (p.2.1 = c)) (p :: axisPart c s) (axisPart c s))
          = wallStep c (lo c) (lo c + (m c : ℤ)) (cond (decide (p.2.1 = c)) (p :: axisPart c s) (axisPart c s))
        rw [h]
        show boxUnit lo m p :: boxStep lo m (axisPart c s)
          = wallUnit c (lo c) (lo c + (m c : ℤ)) p :: wallStep c (lo c) (lo c + (m c : ℤ)) (axisPart c s)
        rw [boxStep_axisPart lo m c s]
        have e : p.2.1 = c := of_decide_eq_true h
        show wallUnit p.2.1 (lo p.2.1) (lo p.2.1 + (m p.2.1 : ℤ)) p :: _ = _
        rw [e]

/-- a reading added over class `c` is the reading kept on the units hopping on `c` -/
theorem sum_axisPart (f : Placed → ℤ) (c : Fin 3) : ∀ s : List Placed,
    TwoReadings.sum f (axisPart c s) = TwoReadings.sum (fun p => cond (decide (p.2.1 = c)) (f p) 0) s
  | [] => rfl
  | p :: s => by
      show TwoReadings.sum f (cond (decide (p.2.1 = c)) (p :: axisPart c s) (axisPart c s))
        = cond (decide (p.2.1 = c)) (f p) 0 + TwoReadings.sum (fun p => cond (decide (p.2.1 = c)) (f p) 0) s
      rw [← sum_axisPart f c s]
      cases decide (p.2.1 = c)
      · show TwoReadings.sum f (axisPart c s) = 0 + TwoReadings.sum f (axisPart c s)
        ring
      · rfl

/-- one unit: its axis is exactly one of the three -/
theorem unit_parts : ∀ (a : Fin 3) (v : ℤ),
    v = cond (decide (a = 0)) v 0 + cond (decide (a = 1)) v 0 + cond (decide (a = 2)) v 0 := by
  apply CubicSample.fin3_cases
  · intro v
    rw [decide_eq_true (rfl : (0 : Fin 3) = 0), decide_eq_false (show (0 : Fin 3) ≠ 1 by decide),
      decide_eq_false (show (0 : Fin 3) ≠ 2 by decide)]
    show v = v + 0 + 0
    ring
  · intro v
    rw [decide_eq_false (show (1 : Fin 3) ≠ 0 by decide), decide_eq_true (rfl : (1 : Fin 3) = 1),
      decide_eq_false (show (1 : Fin 3) ≠ 2 by decide)]
    show v = 0 + v + 0
    ring
  · intro v
    rw [decide_eq_false (show (2 : Fin 3) ≠ 0 by decide), decide_eq_false (show (2 : Fin 3) ≠ 1 by decide),
      decide_eq_true (rfl : (2 : Fin 3) = 2)]
    show v = 0 + 0 + v
    ring

/-- (K3b) a reading that adds over the population is its three classes' readings added -/
theorem sum_parts (f : Placed → ℤ) (s : List Placed) :
    TwoReadings.sum f s
      = TwoReadings.sum f (axisPart 0 s) + TwoReadings.sum f (axisPart 1 s) + TwoReadings.sum f (axisPart 2 s) := by
  rw [sum_axisPart, sum_axisPart, sum_axisPart, ← sum_add, ← sum_add]
  exact sum_ext (fun p => unit_parts p.2.1 (f p)) s

/-- (K3b) THE BOX STEP, CLASS BY CLASS. Any reading that adds over the population, read after the
box step, is the sum of its readings on the three classes, each stepped by its own axis's wall. -/
theorem box_sum_parts (lo : Fin 3 → ℤ) (m : Fin 3 → ℕ) (f : Placed → ℤ) (s : List Placed) :
    TwoReadings.sum f (boxStep lo m s)
      = TwoReadings.sum f (wallStep 0 (lo 0) (lo 0 + (m 0 : ℤ)) (axisPart 0 s))
        + TwoReadings.sum f (wallStep 1 (lo 1) (lo 1 + (m 1 : ℤ)) (axisPart 1 s))
        + TwoReadings.sum f (wallStep 2 (lo 2) (lo 2 + (m 2 : ℤ)) (axisPart 2 s)) := by
  rw [sum_parts f (boxStep lo m s), axisPart_boxStep, axisPart_boxStep, axisPart_boxStep,
    boxStep_axisPart, boxStep_axisPart, boxStep_axisPart]

/-- (K3b) a reading that is zero off axis `c` sees only class `c` -/
theorem only_class (c : Fin 3) (f : Placed → ℤ) (hf : ∀ p : Placed, p.2.1 ≠ c → f p = 0)
    (S : List Placed) : TwoReadings.sum f S = TwoReadings.sum f (axisPart c S) := by
  rw [sum_axisPart]
  apply sum_ext
  intro p
  show f p = cond (decide (p.2.1 = c)) (f p) 0
  cases h : decide (p.2.1 = c)
  · exact hf p (of_decide_eq_false h)
  · rfl

/-- (K3b) such a reading of the box step is that of the one-axis wall on class `c` -/
theorem box_reading (lo : Fin 3 → ℤ) (m : Fin 3 → ℕ) (c : Fin 3) (f : Placed → ℤ)
    (hf : ∀ p : Placed, p.2.1 ≠ c → f p = 0) (s : List Placed) :
    TwoReadings.sum f (boxStep lo m s)
      = TwoReadings.sum f (wallStep c (lo c) (lo c + (m c : ℤ)) (axisPart c s)) := by
  rw [only_class c f hf (boxStep lo m s), axisPart_boxStep, boxStep_axisPart]

theorem hop_off_zero (c : Fin 3) (e : Bool) (z : Fin 3 → ℤ) (p : Placed) (hp : p.2.1 ≠ c) :
    (atHop (c, e) p : ℤ) * cellInd z p.1 = 0 := by
  rw [show (atHop (c, e) p : ℤ) = 0 from ite_eq_right (fun h => hp (congrArg Prod.fst h)), zero_mul]

theorem comp_off_zero (c : Fin 3) (p : Placed) (hp : p.2.1 ≠ c) : comp c p.2 = 0 := ite_eq_right hp

/-- (K3b) a channel on axis `c` after the box step is that channel after `wallStep c` on class `c` -/
theorem box_hop (lo : Fin 3 → ℤ) (m : Fin 3 → ℕ) (c : Fin 3) (e : Bool) (z : Fin 3 → ℤ) (s : List Placed) :
    hopDensity (c, e) z (boxStep lo m s)
      = hopDensity (c, e) z (wallStep c (lo c) (lo c + (m c : ℤ)) (axisPart c s)) :=
  box_reading lo m c _ (fun p hp => hop_off_zero c e z p hp) s

/-- (K3b) a channel on axis `c` sees only class `c` -/
theorem class_hop (c : Fin 3) (e : Bool) (z : Fin 3 → ℤ) (s : List Placed) :
    hopDensity (c, e) z (axisPart c s) = hopDensity (c, e) z s :=
  (only_class c _ (fun p hp => hop_off_zero c e z p hp) s).symm

/-- (K3b) a channel on another axis is empty in class `c` -/
theorem off_class_hop {c d : Fin 3} (hd : d ≠ c) (e : Bool) (z : Fin 3 → ℤ) :
    ∀ s : List Placed, hopDensity (d, e) z (axisPart c s) = 0
  | [] => rfl
  | p :: s => by
      show TwoReadings.sum (fun p : Placed => (atHop (d, e) p : ℤ) * cellInd z p.1)
          (cond (decide (p.2.1 = c)) (p :: axisPart c s) (axisPart c s)) = 0
      cases h : decide (p.2.1 = c)
      · exact off_class_hop hd e z s
      · show (atHop (d, e) p : ℤ) * cellInd z p.1 + hopDensity (d, e) z (axisPart c s) = 0
        have hp : p.2.1 = c := of_decide_eq_true h
        rw [hop_off_zero d e z p (fun h' => hd (h'.symm.trans hp)), off_class_hop hd e z s, add_zero]

/-- (K3b) the drift on axis `c` after the box step -/
theorem box_momentum (lo : Fin 3 → ℤ) (m : Fin 3 → ℕ) (c : Fin 3) (z : Fin 3 → ℤ) (s : List Placed) :
    momentumDensity c z (boxStep lo m s)
      = momentumDensity c z (wallStep c (lo c) (lo c + (m c : ℤ)) (axisPart c s)) :=
  box_reading lo m c _ (fun p hp => by
    show comp c p.2 * cellInd z p.1 = 0
    rw [comp_off_zero c p hp, zero_mul]) s

theorem class_momentum (c : Fin 3) (z : Fin 3 → ℤ) (s : List Placed) :
    momentumDensity c z (axisPart c s) = momentumDensity c z s :=
  (only_class c _ (fun p hp => by
    show comp c p.2 * cellInd z p.1 = 0
    rw [comp_off_zero c p hp, zero_mul]) s).symm

/-- (K3b) the flux on axis `c` after the box step -/
theorem box_flux (lo : Fin 3 → ℤ) (m : Fin 3 → ℕ) (c : Fin 3) (z : Fin 3 → ℤ) (s : List Placed) :
    fluxDensity c c z (boxStep lo m s)
      = fluxDensity c c z (wallStep c (lo c) (lo c + (m c : ℤ)) (axisPart c s)) :=
  box_reading lo m c _ (fun p hp => by
    show comp c p.2 * comp c p.2 * cellInd z p.1 = 0
    rw [comp_off_zero c p hp, zero_mul, zero_mul]) s

theorem class_flux (c : Fin 3) (z : Fin 3 → ℤ) (s : List Placed) :
    fluxDensity c c z (axisPart c s) = fluxDensity c c z s :=
  (only_class c _ (fun p hp => by
    show comp c p.2 * comp c p.2 * cellInd z p.1 = 0
    rw [comp_off_zero c p hp, zero_mul, zero_mul]) s).symm

/-- (K3b) the count at a cell after the box step: the three classes' fluxes, each through its own
axis's wall (`density_is_trace`) -/
theorem box_density (lo : Fin 3 → ℤ) (m : Fin 3 → ℕ) (z : Fin 3 → ℤ) (s : List Placed) :
    density z (boxStep lo m s)
      = fluxDensity 0 0 z (wallStep 0 (lo 0) (lo 0 + (m 0 : ℤ)) (axisPart 0 s))
        + fluxDensity 1 1 z (wallStep 1 (lo 1) (lo 1 + (m 1 : ℤ)) (axisPart 1 s))
        + fluxDensity 2 2 z (wallStep 2 (lo 2) (lo 2 + (m 2 : ℤ)) (axisPart 2 s)) := by
  rw [density_is_trace, box_flux, box_flux, box_flux]

/-! ## (K3c) The laws -/

/-- (K3c) CHANNEL EXCLUSION IS KEPT by the box step. The state is the restriction of a field `φ`
to a window `w` of distinct cells, and on each axis `c` its units hopping on `c` lie between the
walls on `c`. -/
theorem box_excl (lo : Fin 3 → ℤ) (m : Fin 3 → ℕ) (φ : Field) (w : List (Fin 3 → ℤ)) (hw : w.Nodup)
    (inside : ∀ c : Fin 3, ∀ p ∈ axisPart c (placed φ w), lo c ≤ p.1 c ∧ p.1 c ≤ lo c + (m c : ℤ)) :
    ∀ h y, hopDensity h y (boxStep lo m (placed φ w)) * hopDensity h y (boxStep lo m (placed φ w))
      = hopDensity h y (boxStep lo m (placed φ w)) := by
  intro h y
  obtain ⟨c, e⟩ := h
  have exclc : ∀ h y, hopDensity h y (axisPart c (placed φ w)) * hopDensity h y (axisPart c (placed φ w))
      = hopDensity h y (axisPart c (placed φ w)) := by
    intro h' y'
    obtain ⟨d, e'⟩ := h'
    rcases Decidable.em (d = c) with hd | hd
    · rw [hd, class_hop]
      exact restrict_channels φ w hw _ _
    · rw [off_class_hop hd]
      ring
  rw [box_hop]
  exact wallStep_excl c (m c) lo (axisPart c (placed φ w)) (inside c) exclc (c, e) y

/-- the record of a channel on axis `c` read off two populations whose channels agree -/
theorem record_congr (h : Hop) (w : List (Fin 3 → ℤ)) (S S' : List Placed)
    (e : ∀ z, hopDensity h z S = hopDensity h z S') : record h w S = record h w S' :=
  congrArg (fun F => w.map F) (funext fun z => congrArg (fun v : ℤ => decide (v = 1)) (e z))

/-- (K3c) THE RING OF A RUN ALONG `c` IS ROTATED ONCE by the box step. For the run of the box along
`c` from a cell `y` on the near wall (`y c = lo c`), when the units hopping on `c` lie between the
walls on `c`. -/
theorem box_ring (lo : Fin 3 → ℤ) (m : Fin 3 → ℕ) (c : Fin 3) (y : Fin 3 → ℤ) (hy : y c = lo c)
    (s : List Placed) (inside : ∀ p ∈ axisPart c s, lo c ≤ p.1 c ∧ p.1 c ≤ lo c + (m c : ℤ)) :
    ring (record (c, true) (run c (m c + 1) y) (boxStep lo m s))
        (record (c, false) (run c (m c + 1) y) (boxStep lo m s))
      = InverseSquare.unshift
          (ring (record (c, true) (run c (m c + 1) y) s) (record (c, false) (run c (m c + 1) y) s)) := by
  have ins : ∀ p ∈ axisPart c s, y c ≤ p.1 c ∧ p.1 c ≤ y c + (m c : ℤ) := by rw [hy]; exact inside
  obtain ⟨near, far⟩ := feeds_empty c (m c) y _ ins
  have r := wallStep_ring c (m c) y (axisPart c s) near far
  rw [hy] at r
  rw [record_congr _ _ _ _ (box_hop lo m c true · s), record_congr _ _ _ _ (box_hop lo m c false · s), r,
    record_congr _ _ _ _ (class_hop c true · s), record_congr _ _ _ _ (class_hop c false · s)]

/-- (K3c) THE IMPULSE ON THE TWO WALLS OF A RUN. Through the box step, the drift on `c` of the run
along `c` from `y` (`y c = lo c`) changes by `−2 ×` the units turned at the far wall `+ 2 ×` those
turned at the near wall. -/
theorem box_drift (lo : Fin 3 → ℤ) (m : Fin 3 → ℕ) (c : Fin 3) (y : Fin 3 → ℤ) (hy : y c = lo c)
    (s : List Placed) (inside : ∀ p ∈ axisPart c s, lo c ≤ p.1 c ∧ p.1 c ≤ lo c + (m c : ℤ)) :
    windowDrift c (run c (m c + 1) y) (boxStep lo m s) - windowDrift c (run c (m c + 1) y) s
      = -2 * fwd c (walk c (m c) y) s + 2 * bwd c y s := by
  have ins : ∀ p ∈ axisPart c s, y c ≤ p.1 c ∧ p.1 c ≤ y c + (m c : ℤ) := by rw [hy]; exact inside
  obtain ⟨near, far⟩ := feeds_empty c (m c) y _ ins
  have d := walled_drift c (m c) y (axisPart c s) near far
  rw [hy] at d
  have e1 : windowDrift c (run c (m c + 1) y) (boxStep lo m s)
      = windowDrift c (run c (m c + 1) y) (wallStep c (lo c) (lo c + (m c : ℤ)) (axisPart c s)) :=
    sum_ext (fun z => box_momentum lo m c z s) _
  have e2 : windowDrift c (run c (m c + 1) y) (axisPart c s) = windowDrift c (run c (m c + 1) y) s :=
    sum_ext (fun z => class_momentum c z s) _
  have e3 : fwd c (walk c (m c) y) (axisPart c s) = fwd c (walk c (m c) y) s := class_hop c true _ s
  have e4 : bwd c y (axisPart c s) = bwd c y s := class_hop c false _ s
  rw [e1, ← e2, ← e3, ← e4]
  exact d

/-- (K3c) THE RUN'S COUNT ON ITS AXIS IS KEPT by the box step -/
theorem box_run_count (lo : Fin 3 → ℤ) (m : Fin 3 → ℕ) (c : Fin 3) (y : Fin 3 → ℤ) (hy : y c = lo c)
    (s : List Placed) (inside : ∀ p ∈ axisPart c s, lo c ≤ p.1 c ∧ p.1 c ≤ lo c + (m c : ℤ)) :
    windowFlux c (run c (m c + 1) y) (boxStep lo m s) = windowFlux c (run c (m c + 1) y) s := by
  have ins : ∀ p ∈ axisPart c s, y c ≤ p.1 c ∧ p.1 c ≤ y c + (m c : ℤ) := by rw [hy]; exact inside
  obtain ⟨near, far⟩ := feeds_empty c (m c) y _ ins
  have d := walled_count c (m c) y (axisPart c s) near far
  rw [hy] at d
  have e1 : windowFlux c (run c (m c + 1) y) (boxStep lo m s)
      = windowFlux c (run c (m c + 1) y) (wallStep c (lo c) (lo c + (m c : ℤ)) (axisPart c s)) :=
    sum_ext (fun z => box_flux lo m c z s) _
  have e2 : windowFlux c (run c (m c + 1) y) (axisPart c s) = windowFlux c (run c (m c + 1) y) s :=
    sum_ext (fun z => class_flux c z s) _
  rw [e1, d, e2]

/-- a walk on another axis keeps the coordinate on `c` -/
theorem walk_off {c d : Fin 3} (h : d ≠ c) : ∀ (k : ℕ) (y : Fin 3 → ℤ), walk d k y c = y c
  | 0, _ => rfl
  | k + 1, y => by
      show walk d k (above d y) c = y c
      rw [walk_off h k (above d y)]
      show y c - comp c (d, false) = y c
      rw [comp_off h false, sub_zero]

/-- (K3c) THE BOX'S COUNT IS KEPT by the box step: the count is the three fluxes
(`Box.count_is_flux`), each the sum over a face of the runs' counts along its axis, each kept by
its axis's wall. -/
theorem box_count (lo : Fin 3 → ℤ) (m : Fin 3 → ℕ) (s : List Placed)
    (inside : ∀ c : Fin 3, ∀ p ∈ axisPart c s, lo c ≤ p.1 c ∧ p.1 c ≤ lo c + (m c : ℤ)) :
    boxSum (fun y => density y (boxStep lo m s)) (m 0 + 1) (m 1 + 1) (m 2 + 1) lo
      = boxSum (fun y => density y s) (m 0 + 1) (m 1 + 1) (m 2 + 1) lo := by
  rw [count_is_flux, count_is_flux]
  have f0 : boxSum (fun y => fluxDensity 0 0 y (boxStep lo m s)) (m 0 + 1) (m 1 + 1) (m 2 + 1) lo
      = boxSum (fun y => fluxDensity 0 0 y s) (m 0 + 1) (m 1 + 1) (m 2 + 1) lo := by
    rw [box_axis0, box_axis0]
    apply sum_ext; intro k
    apply sum_ext; intro j
    exact box_run_count lo m 0 _
      (by rw [walk_off (show (1 : Fin 3) ≠ 0 by decide), walk_off (show (2 : Fin 3) ≠ 0 by decide)])
      s (inside 0)
  have f1 : boxSum (fun y => fluxDensity 1 1 y (boxStep lo m s)) (m 0 + 1) (m 1 + 1) (m 2 + 1) lo
      = boxSum (fun y => fluxDensity 1 1 y s) (m 0 + 1) (m 1 + 1) (m 2 + 1) lo := by
    rw [box_axis1, box_axis1]
    apply sum_ext; intro k
    apply sum_ext; intro i
    exact box_run_count lo m 1 _
      (by rw [walk_off (show (0 : Fin 3) ≠ 1 by decide), walk_off (show (2 : Fin 3) ≠ 1 by decide)])
      s (inside 1)
  have f2 : boxSum (fun y => fluxDensity 2 2 y (boxStep lo m s)) (m 0 + 1) (m 1 + 1) (m 2 + 1) lo
      = boxSum (fun y => fluxDensity 2 2 y s) (m 0 + 1) (m 1 + 1) (m 2 + 1) lo := by
    rw [box_axis2, box_axis2]
    apply sum_ext; intro j
    apply sum_ext; intro i
    exact box_run_count lo m 2 _
      (by rw [walk_off (show (0 : Fin 3) ≠ 2 by decide), walk_off (show (1 : Fin 3) ≠ 2 by decide)])
      s (inside 2)
  rw [f0, f1, f2]

end WalledBox
end Physics
end InformationTheory
