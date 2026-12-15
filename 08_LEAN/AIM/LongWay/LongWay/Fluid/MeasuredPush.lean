-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.LocalBalance

/-!
# The push a population carries is measured, as the mass is

`PushResponse` applies a push `A` to a population by definition. Here the push is READ from the
population: it is the coefficient `A` that fits

  `virial c b = Σ_d position c d · A d b`

(the virial table is the push applied to the position table), cross-multiplied, nothing divided
(`applied`). On one axis pair with the position table diagonal this is the one equation
`position c c · A = virial c b`, and one coefficient fits where the position entry cancels
(`MeasuredPush.pair_unique`; between two bodies the coefficient so read is their relative
position, `ViscousResponse.between_coefficient`). On the full table
one push fits where the table's determinant cancels (`fit_unique`).

One tick moves the tables by `Stress.virial_advance` and `PushResponse.position_advance`; that
is the law of how the tick changes the push (`fits_advance`). Applying a push `A'` adds `A'`
to the push the population carries (`fits_pushed`).

On the cubic sample: before its tick it carries `t·v·A = 0` (`fits_placed`), and after its tick
the push the dynamics itself produces is the pure dilation with `(t + 1)·A = identity`, read
uniquely (`fits_after`, `after_unique`). The first-order response of the sample to the push it
carries, times `t + 1`, is its response to the identity push, `2·v·δ`, with the coefficients read
`(v, 0, 0)` (`self_push_response`).

The split of the stress into what the push carries and what is within, on one axis pair
(Lagrange's identity for the three tables, cleared):
`P · (P · S) = P · (V · V) + var(P·r_b − V·x_c)`, with `P = position c c`, `V = virial c b`,
`S = stress b b`, and the remainder the spread of the residual reading (`lagrange_split`). On
the sample after its tick the remainder is `t·(t+1)·v³` (`lagrange_after`).
No statement here uses `Classical.choice`.

## Main statements
* `MeasuredPush.pair_unique`, `fit_unique` — the measured push is unique.
* `MeasuredPush.fits_advance` — the tick's law for the push.
* `MeasuredPush.fits_pushed` — a push applied adds to the push carried.
* `MeasuredPush.fits_placed`, `fits_after`, `after_unique` — the sample: `0` before, `(t+1)·A = I` after.
* `MeasuredPush.self_push_response` — the response to the push the sample carries.
* `MeasuredPush.lagrange_split`, `lagrange_after` — the split of the stress.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace MeasuredPush

open TwoReadings MassShell Stress ViscousResponse PushResponse

section Fit
variable {R : Type} [CommRing R]

/-- the push `A` applied to the position table: `Σ_d position c d · A d b` -/
def applied (A : Fin 3 → Fin 3 → R) (c b : Fin 3) (s : List Placed) : R :=
  (position c 0 s : R) * A 0 b + (position c 1 s : R) * A 1 b + (position c 2 s : R) * A 2 b

/-- the determinant of the position table -/
def posDet (s : List Placed) : R :=
  (position 0 0 s : R) * ((position 1 1 s : R) * (position 2 2 s : R) - (position 1 2 s : R) * (position 2 1 s : R))
  - (position 0 1 s : R) * ((position 1 0 s : R) * (position 2 2 s : R) - (position 1 2 s : R) * (position 2 0 s : R))
  + (position 0 2 s : R) * ((position 1 0 s : R) * (position 2 1 s : R) - (position 1 1 s : R) * (position 2 0 s : R))

/-- One axis pair: the coefficient that fits `position c c · A = virial c b` is unique where the
position entry cancels. -/
theorem pair_unique [IsCancelMulZero R] (c b : Fin 3) (s : List Placed) (A A' : R)
    (hP : (position c c s : R) ≠ 0)
    (fit : (position c c s : R) * A = (virial c b s : R))
    (fit' : (position c c s : R) * A' = (virial c b s : R)) : A = A' :=
  mul_left_cancel₀ hP (fit.trans fit'.symm)

/-- the cofactor step: three rows that kill a column `w` make the determinant kill each entry -/
theorem cofactor_kill (p00 p01 p02 p10 p11 p12 p20 p21 p22 w0 w1 w2 : R)
    (r0 : p00 * w0 + p01 * w1 + p02 * w2 = 0) (r1 : p10 * w0 + p11 * w1 + p12 * w2 = 0)
    (r2 : p20 * w0 + p21 * w1 + p22 * w2 = 0) :
    let d := p00 * (p11 * p22 - p12 * p21) - p01 * (p10 * p22 - p12 * p20) + p02 * (p10 * p21 - p11 * p20)
    d * w0 = 0 ∧ d * w1 = 0 ∧ d * w2 = 0 := by
  intro d
  refine ⟨?_, ?_, ?_⟩
  · have e : d * w0 = (p11 * p22 - p12 * p21) * (p00 * w0 + p01 * w1 + p02 * w2)
        - (p01 * p22 - p02 * p21) * (p10 * w0 + p11 * w1 + p12 * w2)
        + (p01 * p12 - p02 * p11) * (p20 * w0 + p21 * w1 + p22 * w2) := by simp only [d]; ring
    rw [e, r0, r1, r2]; ring
  · have e : d * w1 = -(p10 * p22 - p12 * p20) * (p00 * w0 + p01 * w1 + p02 * w2)
        + (p00 * p22 - p02 * p20) * (p10 * w0 + p11 * w1 + p12 * w2)
        - (p00 * p12 - p02 * p10) * (p20 * w0 + p21 * w1 + p22 * w2) := by simp only [d]; ring
    rw [e, r0, r1, r2]; ring
  · have e : d * w2 = (p10 * p21 - p11 * p20) * (p00 * w0 + p01 * w1 + p02 * w2)
        - (p00 * p21 - p01 * p20) * (p10 * w0 + p11 * w1 + p12 * w2)
        + (p00 * p11 - p01 * p10) * (p20 * w0 + p21 * w1 + p22 * w2) := by simp only [d]; ring
    rw [e, r0, r1, r2]; ring

/-- THE MEASURED PUSH IS UNIQUE. Two pushes that fit the same population's virial table agree
where the determinant of its position table cancels. -/
theorem fit_unique [IsCancelMulZero R] (s : List Placed) (A A' : Fin 3 → Fin 3 → R)
    (hdet : (posDet s : R) ≠ 0)
    (fit : ∀ c b, (virial c b s : R) = applied A c b s)
    (fit' : ∀ c b, (virial c b s : R) = applied A' c b s) : A = A' := by
  funext d b
  have row : ∀ c, (position c 0 s : R) * (A 0 b - A' 0 b) + (position c 1 s : R) * (A 1 b - A' 1 b)
      + (position c 2 s : R) * (A 2 b - A' 2 b) = 0 := by
    intro c
    have h := (fit c b).symm.trans (fit' c b)
    simp only [applied] at h
    rw [show (position c 0 s : R) * (A 0 b - A' 0 b) + (position c 1 s : R) * (A 1 b - A' 1 b)
        + (position c 2 s : R) * (A 2 b - A' 2 b)
        = ((position c 0 s : R) * A 0 b + (position c 1 s : R) * A 1 b + (position c 2 s : R) * A 2 b)
          - ((position c 0 s : R) * A' 0 b + (position c 1 s : R) * A' 1 b + (position c 2 s : R) * A' 2 b)
        by ring, h, sub_self]
  have k := cofactor_kill _ _ _ _ _ _ _ _ _ _ _ _ (row 0) (row 1) (row 2)
  have kd : ∀ d, (posDet s : R) * (A d b - A' d b) = 0 :=
    CubicSample.fin3_cases _ k.1 k.2.1 k.2.2
  have e := kd d
  rw [← mul_zero (posDet s : R)] at e
  exact sub_eq_zero.mp (mul_left_cancel₀ hdet e)

/-- THE TICK'S LAW FOR THE PUSH. `A'` fits the population after one tick exactly when it fits
the tables moved by the tick: the virial grows by the stress, the position table by the virial,
its transpose and the stress. -/
theorem fits_advance (s : List Placed) (A' : Fin 3 → Fin 3 → R) :
    (∀ c b, (virial c b (advance s) : R) = applied A' c b (advance s))
      ↔ ∀ c b, ((virial c b s + stress c b (Stress.hops s) : ℤ) : R)
          = ((position c 0 s + virial c 0 s + virial 0 c s + stress c 0 (Stress.hops s) : ℤ) : R) * A' 0 b
            + ((position c 1 s + virial c 1 s + virial 1 c s + stress c 1 (Stress.hops s) : ℤ) : R) * A' 1 b
            + ((position c 2 s + virial c 2 s + virial 2 c s + stress c 2 (Stress.hops s) : ℤ) : R) * A' 2 b := by
  simp only [applied, virial_advance, position_advance]

/-- Applying a push `A'` (`PushResponse.pushed`) adds `A'` to the push the population carries. -/
theorem fits_pushed (s : List Placed) (A A' : Fin 3 → Fin 3 → ℤ)
    (fit : ∀ c b, virial c b s = applied A c b s) (c b : Fin 3) :
    pushedVirial A' c b s = applied (fun d e => A d e + A' d e) c b s := by
  rw [push_virial, fit]
  simp only [applied, Int.cast_id]; ring

end Fit

/-! ## The sample: the push the dynamics produces -/

section Sample
variable {R : Type} [CommRing R]

theorem applied_after (t : ℕ) (A : Fin 3 → Fin 3 → R) (c b : Fin 3) :
    applied A c b (placedAfter t) = ((((t : ℤ) + 1) * pushCoeff t : ℤ) : R) * A c b := by
  revert c
  apply CubicSample.fin3_cases <;>
    simp [applied, position_after, CubicSample.δ]

/-- `3 m2 = δ·t·N` read on the position table before the tick: `position c d = t·v·δ`. -/
theorem position_placed_eq (c d : Fin 3) (t : ℕ) :
    position c d (placed t) = (t : ℤ) * pushCoeff t * CubicSample.δ c d := by
  rw [position_placed, show 36 * CubicSample.count t * CubicSample.m2 c d t
      = 12 * CubicSample.count t * (3 * CubicSample.m2 c d t) by ring, CubicSample.m2_closed]
  simp only [pushCoeff]; ring

theorem applied_placed (t : ℕ) (A : Fin 3 → Fin 3 → R) (c b : Fin 3) :
    applied A c b (placed t) = (((t : ℤ) * pushCoeff t : ℤ) : R) * A c b := by
  revert c
  apply CubicSample.fin3_cases <;>
    simp [applied, position_placed_eq, CubicSample.δ]

/-- Before its tick the sample carries the push `A` with `t·v·A = 0`. -/
theorem fits_placed (t : ℕ) (A : Fin 3 → Fin 3 → R) :
    (∀ c b, (virial c b (placed t) : R) = applied A c b (placed t))
      ↔ ∀ c b, (((t : ℤ) * pushCoeff t : ℤ) : R) * A c b = 0 := by
  simp only [virial_placed, applied_placed, Int.cast_zero]
  exact ⟨fun h c b => (h c b).symm, fun h c b => (h c b).symm⟩

/-- AFTER ITS TICK the push the sample carries is the pure dilation: `A` fits exactly when
`(t + 1)·A = identity`, wherever `v` cancels. -/
theorem fits_after [IsCancelMulZero R] (t : ℕ) (A : Fin 3 → Fin 3 → R) (hv : (pushCoeff t : R) ≠ 0) :
    (∀ c b, (virial c b (placedAfter t) : R) = applied A c b (placedAfter t))
      ↔ ∀ c b, ((((t : ℤ) + 1 : ℤ)) : R) * A c b = (CubicSample.δ c b : R) := by
  simp only [virial_after, applied_after, Int.cast_mul]
  constructor
  · intro h c b
    apply mul_left_cancel₀ hv
    rw [h c b]; ring
  · intro h c b
    rw [← h c b]; ring

/-- The push read after the tick is unique: `(t + 1)·A = (t + 1)·A'` cancels where `t + 1` does. -/
theorem after_unique [IsCancelMulZero R] (t : ℕ) (A A' : Fin 3 → Fin 3 → R)
    (ht : ((((t : ℤ) + 1 : ℤ)) : R) ≠ 0)
    (h : ∀ c b, ((((t : ℤ) + 1 : ℤ)) : R) * A c b = (CubicSample.δ c b : R))
    (h' : ∀ c b, ((((t : ℤ) + 1 : ℤ)) : R) * A' c b = (CubicSample.δ c b : R)) : A = A' := by
  funext c b
  exact mul_left_cancel₀ ht ((h c b).trans (h' c b).symm)

/-- The sample's count does not vanish: `count (t + 1) = 6 · count t`, `count 0 = 1`. -/
theorem count_ne_zero : ∀ t : ℕ, CubicSample.count t ≠ 0
  | 0 => by decide
  | t + 1 => by rw [CubicSample.count_succ]; exact Int.mul_ne_zero (by decide) (count_ne_zero t)

/-- `v` does not vanish in `ℤ`. -/
theorem pushCoeff_ne_zero (t : ℕ) : pushCoeff t ≠ 0 :=
  Int.mul_ne_zero (Int.mul_ne_zero (by decide) (count_ne_zero t)) (count_ne_zero t)

/-- THE RESPONSE TO THE PUSH THE SAMPLE CARRIES. If `A` is the push read after the tick,
`(t + 1)·A = identity`, then `t + 1` times the sample's first-order response `cubicForm v 0 0` to
`A` is its first-order response to the identity push, which is `2·v·δ`; and the coefficients that
response reads are `(v, 0, 0)` (`PushResponse.push_coefficients`). -/
theorem self_push_response (t : ℕ) (A : Fin 3 → Fin 3 → R)
    (h : ∀ c b, ((((t : ℤ) + 1 : ℤ)) : R) * A c b = (CubicSample.δ c b : R)) (a b : Fin 3) :
    ((((t : ℤ) + 1 : ℤ)) : R) * cubicForm (pushCoeff t : R) 0 0 A a b
        = ((firstOrder (fun c d => CubicSample.δ c d) a b (placedAfter t) : ℤ) : R)
      ∧ firstOrder (fun c d => CubicSample.δ c d) a b (placedAfter t) = 2 * pushCoeff t * CubicSample.δ a b
      ∧ ∀ η ζ κ : ℤ, (∀ A' a' b', firstOrder A' a' b' (placedAfter t) = cubicForm η ζ κ A' a' b') →
          η = pushCoeff t ∧ ζ = 0 ∧ κ = 0 := by
  have hI : firstOrder (fun c d => CubicSample.δ c d) a b (placedAfter t) = 2 * pushCoeff t * CubicSample.δ a b := by
    rw [first_order_after]
    simp only [cubicForm, CubicSample.δ]
    by_cases hab : a = b
    · subst hab; simp; ring
    · simp [hab, Ne.symm hab]
  refine ⟨?_, hI, fun η ζ κ fits => push_coefficients t η ζ κ fits⟩
  rw [hI]
  have e1 := h a b
  have e2 := h b a
  simp only [cubicForm, zero_mul, add_zero, ite_self]
  have hsym : (CubicSample.δ b a : R) = (CubicSample.δ a b : R) := by
    simp only [CubicSample.δ, eq_comm]
  rw [show ((((t : ℤ) + 1 : ℤ)) : R) * ((pushCoeff t : R) * (A a b + A b a))
      = (pushCoeff t : R) * (((((t : ℤ) + 1 : ℤ)) : R) * A a b + ((((t : ℤ) + 1 : ℤ)) : R) * A b a) by ring,
    e1, e2, hsym]
  push_cast; ring

end Sample

/-! ## The split of the stress: what the push carries and what is within -/

/-- the residual reading on axis pair `c`, `b`: the drift less the part the push carries,
cleared: `P·r_b − V·x_c` -/
def residual (c b : Fin 3) (s : List Placed) : Placed → ℤ :=
  fun p => position c c s * comp b p.2 + (-virial c b s) * p.1 c

/-- LAGRANGE'S SPLIT. On one axis pair, position × (position × stress) = position × (virial ×
virial) + the spread of the residual reading: the stress parts exactly into what the push
carries and what is within. -/
theorem lagrange_split (c b : Fin 3) (s : List Placed) :
    position c c s * (position c c s * stress b b (Stress.hops s))
      = position c c s * (virial c b s * virial c b s) + var (residual c b s) s := by
  rw [var, show residual c b s
      = fun p : Placed => position c c s * comp b p.2 + (-virial c b s) * p.1 c from rfl]
  simp only [cov_add_left, cov_add_right, cov_smul_left, cov_smul_right, fold_stress, fold_virial,
    fold_virial_symm, fold_position]
  ring

/-- On the sample after its tick the remainder of the split on the diagonal is `t·(t+1)·v³`. -/
theorem lagrange_after (c : Fin 3) (t : ℕ) :
    var (residual c c (placedAfter t)) (placedAfter t)
      = (t : ℤ) * ((t : ℤ) + 1) * (pushCoeff t * pushCoeff t * pushCoeff t) := by
  have h := lagrange_split c c (placedAfter t)
  rw [eq_comm, ← eq_sub_iff_add_eq'] at h
  rw [h, position_after, virial_after, stress_after, CubicSample.δ_self]; ring

/-- A fixture beside the general statements: at one tick, `v = 432` and the remainder is
`2·432³`. -/
theorem fixture_lagrange : var (residual 0 0 (placedAfter 1)) (placedAfter 1) = 2 * 432 * 432 * 432 := by
  rw [lagrange_after]; decide

end MeasuredPush
end Physics
end InformationTheory
