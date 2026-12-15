-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.StationScale

/-!
# The push that changes the relative drift, and the response of the stress to it

Every unit of a tick carries a position and a hop (`Stress.Placed`). A push `A` (a 3 × 3 table
of whole numbers) adds to each unit's drift on axis `b` the amount `Σ_c A c b × (its position
on c)` (`pushed`). The covariance is linear in each reading, so the stress of the pushed drifts
is, on every population and with nothing assumed,

  `cov(r'_a, r'_b) = stress a b + firstOrder A a b + secondOrder A a b`,

where the first-order part is the virial table (`Stress.virial`) contracted with the push and
the second-order part is the position table (`position`) contracted with the push twice. The
second-order part is carried as an exact object.

On two bodies the push changes the relative drift by `Σ_c A c b × (relative position on c)`,
and the part between them changes by (relative position on `a`) × that (`push_between`). At a
level of equal bodies the same contraction runs on the covariance of the bodies' totals
(`push_virial_level`).

On the cubic sample (`CubicSample.sample`), each unit `h :: u` is placed at the drift of `u`
and carries the hop `h` (`placed`); one tick (`Stress.advance`) moves it to the drift of
`h :: u` (`placedAfter`). After the tick the virial and position tables are multiples of `δ`,
so the first-order response is `cubicForm v 0 0` with `v = 12·N²` (`N = 6^t`): `η = v`,
`ζ = 0`, `κ = 0`. Before the tick the virial is zero and the first-order response is zero.
The reweighting push of `CubicSample.tilt` is a different push, and there `κ = S2`
(`two_pushes` states both).
No statement here uses `Classical.choice`.

## Main statements
* `PushResponse.push_stress` — identity (1), every population.
* `PushResponse.push_stress_symm`, `firstOrder_symm`, `secondOrder_symm` — symmetry in `a`, `b`.
* `PushResponse.push_virial` — the pushed virial: the virial plus the position table contracted.
* `PushResponse.betweenOf_coefficient`, `push_between` — identity (2), two bodies.
* `PushResponse.push_virial_level` — identity (2) at a level of equal bodies.
* `PushResponse.position_advance` — the position table through a tick.
* `PushResponse.virial_placed`, `stress_placed`, `position_placed` — the sample before the tick.
* `PushResponse.virial_after`, `position_after` — the sample after the tick.
* `PushResponse.first_order_after`, `push_coefficients`, `push_newtonian` — identity (3).
* `PushResponse.first_order_placed` — before the tick the first-order response is zero.
* `PushResponse.second_order_after`, `push_stress_after` — the second-order term, carried.
* `PushResponse.two_pushes` — the two pushes side by side.
* `PushResponse.three_pushCoeff`, `position_rate`, `push_on_station` — the rate and the station.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace PushResponse

open TwoReadings MassShell ViscousResponse Stress

/-! ## The push and identity (1) -/

/-- the drift on axis `b` after the push `A`: the unit's hop on `b`, plus
`Σ_c A c b × (its position on c)` -/
def pushed (A : Fin 3 → Fin 3 → ℤ) (b : Fin 3) : Placed → ℤ :=
  fun p => comp b p.2 + (A 0 b * p.1 0 + (A 1 b * p.1 1 + A 2 b * p.1 2))

theorem pushed_eq (A : Fin 3 → Fin 3 → ℤ) (b : Fin 3) :
    pushed A b = fun p => comp b p.2 + (A 0 b * p.1 0 + (A 1 b * p.1 1 + A 2 b * p.1 2)) := rfl

/-- the stress of the pushed drifts, `N² ×` their covariance -/
def pushedStress (A : Fin 3 → Fin 3 → ℤ) (a b : Fin 3) (s : List Placed) : ℤ :=
  cov (pushed A a) (pushed A b) s

/-- the position table: `N² ×` the covariance of the positions on axes `c` and `d` -/
def position (c d : Fin 3) (s : List Placed) : ℤ :=
  cov (fun p : Placed => p.1 c) (fun p : Placed => p.1 d) s

/-- the virial table contracted with the push: `Σ_c A c b · cov(r_a, x_c) + Σ_c A c a · cov(x_c, r_b)` -/
def firstOrder (A : Fin 3 → Fin 3 → ℤ) (a b : Fin 3) (s : List Placed) : ℤ :=
  (A 0 b * virial 0 a s + A 1 b * virial 1 a s + A 2 b * virial 2 a s)
    + (A 0 a * virial 0 b s + A 1 a * virial 1 b s + A 2 a * virial 2 b s)

/-- the position table contracted with the push twice: `Σ_c Σ_d A c a · A d b · cov(x_c, x_d)` -/
def secondOrder (A : Fin 3 → Fin 3 → ℤ) (a b : Fin 3) (s : List Placed) : ℤ :=
  A 0 a * A 0 b * position 0 0 s + A 0 a * A 1 b * position 0 1 s + A 0 a * A 2 b * position 0 2 s
  + A 1 a * A 0 b * position 1 0 s + A 1 a * A 1 b * position 1 1 s + A 1 a * A 2 b * position 1 2 s
  + A 2 a * A 0 b * position 2 0 s + A 2 a * A 1 b * position 2 1 s + A 2 a * A 2 b * position 2 2 s

theorem stress_hops (a b : Fin 3) (s : List Placed) :
    stress a b (Stress.hops s) = cov (fun p : Placed => comp a p.2) (fun p : Placed => comp b p.2) s := by
  simp only [stress, Stress.hops, cov_map]

theorem fold_stress (a b : Fin 3) (s : List Placed) :
    cov (fun p : Placed => comp a p.2) (fun p : Placed => comp b p.2) s = stress a b (Stress.hops s) :=
  (stress_hops a b s).symm

theorem fold_virial (c b : Fin 3) (s : List Placed) :
    cov (fun p : Placed => p.1 c) (fun p : Placed => comp b p.2) s = virial c b s := rfl

theorem fold_virial_symm (a c : Fin 3) (s : List Placed) :
    cov (fun p : Placed => comp a p.2) (fun p : Placed => p.1 c) s = virial c a s :=
  cov_symm _ _ s

theorem fold_position (c d : Fin 3) (s : List Placed) :
    cov (fun p : Placed => p.1 c) (fun p : Placed => p.1 d) s = position c d s := rfl

/-- IDENTITY (1). On every population, the stress of the pushed drifts is the stress, plus the
virial table contracted with the push, plus the position table contracted with it twice. -/
theorem push_stress (A : Fin 3 → Fin 3 → ℤ) (a b : Fin 3) (s : List Placed) :
    pushedStress A a b s = stress a b (Stress.hops s) + firstOrder A a b s + secondOrder A a b s := by
  simp only [pushedStress, pushed_eq, cov_add_left, cov_add_right, cov_smul_left, cov_smul_right, fold_stress,
    fold_virial, fold_virial_symm, fold_position, firstOrder, secondOrder]
  ring

theorem position_symm (c d : Fin 3) (s : List Placed) : position c d s = position d c s :=
  cov_symm _ _ s

theorem push_stress_symm (A : Fin 3 → Fin 3 → ℤ) (a b : Fin 3) (s : List Placed) :
    pushedStress A a b s = pushedStress A b a s := cov_symm _ _ s

theorem firstOrder_symm (A : Fin 3 → Fin 3 → ℤ) (a b : Fin 3) (s : List Placed) :
    firstOrder A a b s = firstOrder A b a s := by
  simp only [firstOrder]; ring

theorem secondOrder_symm (A : Fin 3 → Fin 3 → ℤ) (a b : Fin 3) (s : List Placed) :
    secondOrder A a b s = secondOrder A b a s := by
  simp only [secondOrder]
  rw [position_symm 0 1, position_symm 0 2, position_symm 1 2]; ring

/-- the virial of the position with the pushed drift -/
def pushedVirial (A : Fin 3 → Fin 3 → ℤ) (a b : Fin 3) (s : List Placed) : ℤ :=
  cov (fun p : Placed => p.1 a) (pushed A b) s

/-- The pushed virial is the virial plus the position table contracted with the push. -/
theorem push_virial (A : Fin 3 → Fin 3 → ℤ) (a b : Fin 3) (s : List Placed) :
    pushedVirial A a b s
      = virial a b s + (A 0 b * position a 0 s + A 1 b * position a 1 s + A 2 b * position a 2 s) := by
  simp only [pushedVirial, pushed_eq, cov_add_right, cov_smul_right, fold_virial, fold_position]
  ring

/-! ## Identity (2): two bodies, and a level -/

/-- the part between two bodies of the virial of position on `a` with any drift reading `r`;
`ViscousResponse.between` is the case `r = comp b` -/
def betweenOf (r : Placed → ℤ) (a : Fin 3) (s u : List Placed) : ℤ :=
  (cnt s : ℤ) * cnt u * cov (fun p : Placed => p.1 a) r (s ++ u)
    - (cnt s + cnt u) * (cnt u * cov (fun p : Placed => p.1 a) r s
        + cnt s * cov (fun p : Placed => p.1 a) r u)

/-- the relative value of a reading `r` between two bodies, cleared of denominators;
`ViscousResponse.relDrift` is the case `r = comp b` -/
def relOf (r : Placed → ℤ) (s u : List Placed) : ℤ :=
  cnt s * TwoReadings.sum r u - cnt u * TwoReadings.sum r s

/-- `ViscousResponse.between_coefficient` for any drift reading. -/
theorem betweenOf_coefficient (r : Placed → ℤ) (a : Fin 3) (s u : List Placed) :
    betweenOf r a s u = relPosition a s u * relOf r s u := by
  simp only [betweenOf, relPosition, relOf, cov_append]; ring

theorem between_is_betweenOf (a b : Fin 3) (s u : List Placed) :
    between a b s u = betweenOf (fun p => comp b p.2) a s u := rfl

/-- The push changes the relative drift by `Σ_c A c b × (relative position on c)`. -/
theorem relOf_pushed (A : Fin 3 → Fin 3 → ℤ) (b : Fin 3) (s u : List Placed) :
    relOf (pushed A b) s u
      = relDrift b s u
        + (A 0 b * relPosition 0 s u + A 1 b * relPosition 1 s u + A 2 b * relPosition 2 s u) := by
  simp only [relOf, pushed_eq, relDrift, relPosition, TwoReadings.sum_add, TwoReadings.sum_mul_left]; ring

/-- IDENTITY (2). The change of the part between two bodies under the push is (relative position
on `a`) × `Σ_c A c b × (relative position on c)`. -/
theorem push_between (A : Fin 3 → Fin 3 → ℤ) (a b : Fin 3) (s u : List Placed) :
    betweenOf (pushed A b) a s u - between a b s u
      = relPosition a s u
        * (A 0 b * relPosition 0 s u + A 1 b * relPosition 1 s u + A 2 b * relPosition 2 s u) := by
  rw [betweenOf_coefficient, relOf_pushed, between_coefficient]; ring

/-- the total of a reading over a body -/
abbrev total (r : Placed → ℤ) (s : List Placed) : ℤ := TwoReadings.sum r s

/-- IDENTITY (2) AT A LEVEL. A population of bodies of equal count: the pushed virial is the
count of bodies times the bodies' pushed virials added, plus the covariance of the bodies'
position totals with their drift totals, plus the push contracted with the covariance of the
bodies' position totals. -/
theorem push_virial_level (A : Fin 3 → Fin 3 → ℤ) (a b : Fin 3) (m : ℤ)
    (bodies : List (List Placed)) (equal : ∀ s ∈ bodies, (cnt s : ℤ) = m) :
    pushedVirial A a b bodies.flatten
      = cnt bodies * TwoReadings.sum (fun s => pushedVirial A a b s) bodies
        + (cov (total fun p => p.1 a) (total fun p => comp b p.2) bodies
          + (A 0 b * cov (total fun p => p.1 a) (total fun p => p.1 0) bodies
            + A 1 b * cov (total fun p => p.1 a) (total fun p => p.1 1) bodies
            + A 2 b * cov (total fun p => p.1 a) (total fun p => p.1 2) bodies)) := by
  have h := cov_flatten_equal (fun p : Placed => p.1 a) (pushed A b) m bodies equal
  have e : (fun s : List Placed => TwoReadings.sum (pushed A b) s)
      = fun s => total (fun p => comp b p.2) s
        + (A 0 b * total (fun p => p.1 0) s
          + (A 1 b * total (fun p => p.1 1) s + A 2 b * total (fun p => p.1 2) s)) := by
    funext s; simp only [pushed_eq, total, TwoReadings.sum_add, TwoReadings.sum_mul_left]
  rw [e] at h
  simp only [cov_add_right, cov_smul_right] at h
  simp only [pushedVirial]
  rw [h]; ring

/-! ## The position table through a tick -/

theorem hops_advance (s : List Placed) : Stress.hops (advance s) = Stress.hops s := by
  simp only [Stress.hops, advance, List.map_map]; rfl

/-- One tick of free motion: the position table grows by the virial, its transpose, and the
stress. -/
theorem position_advance (c d : Fin 3) (s : List Placed) :
    position c d (advance s) = position c d s + virial c d s + virial d c s + stress c d (Stress.hops s) := by
  show cov (fun p : Placed => p.1 c) (fun p : Placed => p.1 d) (advance s) = _
  simp only [advance, cov_map, cov_add_left, cov_add_right, fold_stress, fold_virial,
    fold_virial_symm, fold_position]
  ring

/-! ## The cubic sample placed -/

/-- The cubic sample placed before its last tick: the unit `h :: u` stands at the drift of `u`
and carries the hop `h`. -/
def placed (t : ℕ) : List Placed :=
  (CubicSample.hops.map fun h => (CubicSample.sample t).map fun u => ((fun c => drift c u), h)).flatten

/-- The cubic sample after its last tick: `advance` moves the unit `h :: u` to the drift of
`h :: u` (`placedAfter_eq`); it still carries `h`. -/
def placedAfter (t : ℕ) : List Placed := advance (placed t)

theorem placedAfter_eq (t : ℕ) :
    placedAfter t
      = (CubicSample.hops.map fun h =>
          (CubicSample.sample t).map fun u => ((fun c => drift c (h :: u)), h)).flatten := by
  simp only [placedAfter, advance, placed, List.map_flatten, List.map_map]
  congr 1
  congr 1
  funext h
  simp only [Function.comp_apply, List.map_map]
  congr 1
  funext u
  simp only [Function.comp_apply, drift_cons]
  congr 1
  funext c
  ring

theorem sum_placed {R : Type} [CommRing R] (f : Placed → R) (t : ℕ) :
    TwoReadings.sum f (placed t)
      = TwoReadings.sum (fun u => TwoReadings.sum (fun h => f ((fun c => drift c u), h))
          CubicSample.hops) (CubicSample.sample t) := by
  rw [placed, sum_flatten, sum_map]
  simp only [sum_map]
  exact TwoReadings.sum_comm (fun h u => f ((fun c => drift c u), h)) (CubicSample.sample t)
    CubicSample.hops

theorem cnt_placed (t : ℕ) : (cnt (placed t) : ℤ) = 6 * CubicSample.count t := by
  rw [TwoReadings.cnt_eq_sum, sum_placed]
  simp only [TwoReadings.sum_const, CubicSample.cnt_hops, CubicSample.count]; ring

theorem sum_pos (c : Fin 3) (t : ℕ) : TwoReadings.sum (fun p : Placed => p.1 c) (placed t) = 0 := by
  rw [sum_placed]
  simp only [TwoReadings.sum_const, CubicSample.cnt_hops, sum_mul_right]
  have h := CubicSample.m1_zero c t
  simp only [CubicSample.m1] at h
  rw [h]; ring

theorem sum_hop (a : Fin 3) (t : ℕ) : TwoReadings.sum (fun p : Placed => comp a p.2) (placed t) = 0 := by
  rw [sum_placed]
  simp only [CubicSample.hop1, TwoReadings.sum_zero]

theorem sum_pos_hop (c a : Fin 3) (t : ℕ) :
    TwoReadings.sum (fun p : Placed => p.1 c * comp a p.2) (placed t) = 0 := by
  rw [sum_placed]
  simp only [TwoReadings.sum_mul_left, CubicSample.hop1, mul_zero, TwoReadings.sum_zero]

theorem sum_hop_hop (a b : Fin 3) (t : ℕ) :
    TwoReadings.sum (fun p : Placed => comp a p.2 * comp b p.2) (placed t)
      = 2 * CubicSample.δ a b * CubicSample.count t := by
  rw [sum_placed]
  simp only [CubicSample.hop2, TwoReadings.sum_const, CubicSample.count]

theorem sum_pos_pos (c d : Fin 3) (t : ℕ) :
    TwoReadings.sum (fun p : Placed => p.1 c * p.1 d) (placed t) = 6 * CubicSample.m2 c d t := by
  rw [sum_placed]
  simp only [TwoReadings.sum_const, CubicSample.cnt_hops, sum_mul_right, CubicSample.m2]; ring

/-- Before the tick the virial of the sample is zero. -/
theorem virial_placed (c a : Fin 3) (t : ℕ) : virial c a (placed t) = 0 := by
  simp only [virial, cov, sum_pos_hop, sum_pos, sum_hop]; ring

/-- the coefficient `v = 12·N²` -/
def pushCoeff (t : ℕ) : ℤ := 12 * CubicSample.count t * CubicSample.count t

/-- The stress of the sample's hops is `v·δ`. -/
theorem stress_placed (a b : Fin 3) (t : ℕ) :
    stress a b (Stress.hops (placed t)) = pushCoeff t * CubicSample.δ a b := by
  rw [stress_hops]
  simp only [cov, cnt_placed, sum_hop_hop, sum_hop, pushCoeff]; ring

/-- Before the tick the position table is `36·N·m2`. -/
theorem position_placed (c d : Fin 3) (t : ℕ) :
    position c d (placed t) = 36 * CubicSample.count t * CubicSample.m2 c d t := by
  simp only [position, cov, cnt_placed, sum_pos_pos, sum_pos]; ring

/-- After the tick the virial is `v·δ` (`Stress.virial_advance`). -/
theorem virial_after (c a : Fin 3) (t : ℕ) : virial c a (placedAfter t) = pushCoeff t * CubicSample.δ c a := by
  rw [placedAfter, virial_advance, virial_placed, stress_placed]; ring

theorem stress_after (a b : Fin 3) (t : ℕ) :
    stress a b (Stress.hops (placedAfter t)) = pushCoeff t * CubicSample.δ a b := by
  rw [placedAfter, hops_advance, stress_placed]

/-- After the tick the position table is `(t + 1)·v·δ`. -/
theorem position_after (c d : Fin 3) (t : ℕ) :
    position c d (placedAfter t) = ((t : ℤ) + 1) * pushCoeff t * CubicSample.δ c d := by
  rw [placedAfter, position_advance, position_placed, virial_placed, virial_placed, stress_placed,
    show 36 * CubicSample.count t * CubicSample.m2 c d t
      = 12 * CubicSample.count t * (3 * CubicSample.m2 c d t) by ring,
    CubicSample.m2_closed]
  simp only [pushCoeff]; ring

/-! ## Identity (3): the coefficients read -/

/-- IDENTITY (3). After the tick the first-order response of the sample is `cubicForm v 0 0`. -/
theorem first_order_after (t : ℕ) (A : Fin 3 → Fin 3 → ℤ) (a b : Fin 3) :
    firstOrder A a b (placedAfter t) = cubicForm (pushCoeff t) 0 0 A a b := by
  have key : ∀ a b : Fin 3, firstOrder A a b (placedAfter t) = cubicForm (pushCoeff t) 0 0 A a b := by
    apply CubicSample.fin3_cases <;> apply CubicSample.fin3_cases <;>
      (simp only [firstOrder, virial_after, CubicSample.δ, cubicForm]; simp; ring)
  exact key a b

/-- Before the tick the first-order response is zero: `cubicForm 0 0 0`. -/
theorem first_order_placed (t : ℕ) (A : Fin 3 → Fin 3 → ℤ) (a b : Fin 3) :
    firstOrder A a b (placed t) = cubicForm 0 0 0 A a b := by
  simp [firstOrder, virial_placed, cubicForm]

/-- The response read from the push fixes its coefficients: `η = v`, `ζ = 0`, `κ = 0`. -/
theorem push_coefficients (t : ℕ) (η ζ κ : ℤ)
    (fits : ∀ A a b, firstOrder A a b (placedAfter t) = cubicForm η ζ κ A a b) :
    η = pushCoeff t ∧ ζ = 0 ∧ κ = 0 := by
  have h := coefficients_unique (pushCoeff t) 0 0 η ζ κ
    (fun A a b => (first_order_after t A a b).symm.trans (fits A a b))
  exact ⟨h.1.symm, h.2.1.symm, h.2.2.symm⟩

/-- A cubic coefficient `κ` fits this push exactly when it is zero (`newtonian_iff`). -/
theorem push_newtonian (t : ℕ) (κ : ℤ) :
    (∀ A a b, firstOrder A a b (placedAfter t) = cubicForm (pushCoeff t) 0 κ A a b) ↔ κ = 0 := by
  constructor
  · intro h; exact (push_coefficients t _ _ κ h).2.2
  · intro h; subst h; exact first_order_after t

/-- The second-order term on the sample, carried: `(t + 1)·v·(AᵀA) a b`. -/
theorem second_order_after (t : ℕ) (A : Fin 3 → Fin 3 → ℤ) (a b : Fin 3) :
    secondOrder A a b (placedAfter t)
      = ((t : ℤ) + 1) * pushCoeff t * (A 0 a * A 0 b + A 1 a * A 1 b + A 2 a * A 2 b) := by
  simp only [secondOrder, position_after, CubicSample.δ]
  simp
  ring

/-- The stress of the pushed sample, in full: `v·δ + cubicForm v 0 0 A + (t + 1)·v·(AᵀA)`. -/
theorem push_stress_after (t : ℕ) (A : Fin 3 → Fin 3 → ℤ) (a b : Fin 3) :
    pushedStress A a b (placedAfter t)
      = pushCoeff t * CubicSample.δ a b + cubicForm (pushCoeff t) 0 0 A a b
        + ((t : ℤ) + 1) * pushCoeff t * (A 0 a * A 0 b + A 1 a * A 1 b + A 2 a * A 2 b) := by
  rw [push_stress, stress_after, first_order_after, second_order_after]

/-! ## The two pushes, the rate, the station -/

/-- The two pushes on the same sample. This push (the drift changed by `Σ_c A c b · x_c`, the
sample placed after its tick) reads `(η, ζ, κ) = (v, 0, 0)`; the reweighting push of
`CubicSample.tilt` reads `(S22, S22, S2)`, with `(t − 1)·S2 = 3·S22`. -/
theorem two_pushes (t : ℕ) :
    (∀ (A : Fin 3 → Fin 3 → ℤ) a b, firstOrder A a b (placedAfter t) = cubicForm (pushCoeff t) 0 0 A a b)
    ∧ (∀ (A : Fin 3 → Fin 3 → ℤ) a b, CubicSample.response t A a b
        = cubicForm (CubicSample.S22 t) (CubicSample.S22 t) (CubicSample.S2 t) A a b)
    ∧ ((t : ℤ) - 1) * CubicSample.S2 t = 3 * CubicSample.S22 t := by
  refine ⟨first_order_after t, fun A a b => ?_, ?_⟩
  · rw [CubicSample.response_cubic, CubicSample.kappa_eq_S2]; simp only [Int.cast_id]
  · rw [← CubicSample.kappa_eq_S2]; exact CubicSample.rate t

theorem cnt_placedAfter (t : ℕ) : (cnt (placedAfter t) : ℤ) = CubicSample.count (t + 1) := by
  rw [placedAfter, advance, cnt_map, cnt_placed, CubicSample.count_succ]

/-- The rate: `3·v = M²`, `M` the count of the placed sample, at every tick count. -/
theorem three_pushCoeff (t : ℕ) :
    3 * pushCoeff t = (cnt (placedAfter t) : ℤ) * cnt (placedAfter t) := by
  rw [cnt_placedAfter, CubicSample.count_succ]; simp only [pushCoeff]; ring

/-- The position table against the tick count: `3·position = (t + 1)·M²`. -/
theorem position_rate (c : Fin 3) (t : ℕ) :
    3 * position c c (placedAfter t) = ((t : ℤ) + 1) * ((cnt (placedAfter t) : ℤ) * cnt (placedAfter t)) := by
  rw [position_after, CubicSample.δ_self, ← three_pushCoeff]; ring

/-- When the tick count is `h²`, the position table of the placed sample is `h²·M²/3` (cleared,
computed); and, an exchange of units in the chosen units `κ`, `L`, `τ₀`, `ℓ` tied by `2h = κL` and
`ℓ·L = 1`, the tick `τ₀ℓ²` times `h²` is the level-free `κ²τ₀/4` (`StationScale.station_tick`). -/
theorem push_on_station {R : Type} [CommRing R] (κ L τ₀ ℓ : R) (h : ℕ) (hh : 2 * (h : R) = κ * L)
    (hℓ : ℓ * L = 1) (t : ℕ) (ht : t + 1 = h ^ 2) (c : Fin 3) :
    3 * position c c (placedAfter t) = ((h ^ 2 : ℕ) : ℤ) * ((cnt (placedAfter t) : ℤ) * cnt (placedAfter t))
      ∧ 4 * ((τ₀ * ℓ ^ 2) * ((h ^ 2 : ℕ) : R)) = κ ^ 2 * τ₀ := by
  refine ⟨?_, (StationScale.station_tick κ L τ₀ ℓ h hh hℓ c).1⟩
  rw [position_rate, ← ht]; push_cast; ring

/-- A fixture beside the general statements: at one tick, `v = 432` and the virial reads it. -/
theorem fixture_one : pushCoeff 1 = 432 ∧ virial 0 0 (placedAfter 1) = 432 ∧ position 1 1 (placedAfter 1) = 864 := by
  decide

end PushResponse
end Physics
end InformationTheory
