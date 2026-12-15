-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Common.TwoReadings
public import LongWay.Emc2.MassShell

/-!
# The stress of a tick: the hops read on two axes

The population is the hops of one tick. Read on axes `a` and `b`, their covariance (cleared of
denominators) is the stress `stress a b`. The momentum flux of the tick then parts exactly as
(drift on `a`) × (drift on `b`) + stress: the part carried by the body's motion and the part
inside it. On the diagonal the stress is the spread of `MassShell`, and its trace is `within`:
the rest energy is the trace of the stress.

With positions as the second reading, `virial a b` is the covariance of position on `a` with hop
on `b`. One tick adds exactly the stress to it. Joining bodies adds one term, (relative
position) × (relative drift).
No statement here uses `Classical.choice`.

## Main statements
* `Stress.flux_split` — `N × Σ hop_a·hop_b = drift_a × drift_b + stress a b`.
* `Stress.stress_trace` — the trace of the stress is `MassShell.within`.
* `Stress.one_cell_shear` — one unit step a tick: off the diagonal, `stress a b = −drift_a × drift_b`.
* `Stress.stress_append`, `stress_flatten_equal` — the scale law and the level law for the stress.
* `Stress.virial_advance` — one tick: the virial grows by exactly the stress.
* `Stress.virial_append` — joining bodies: the term between is (relative position) × (relative drift).
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace Stress

open TwoReadings MassShell

/-- the stress of a tick on axes `a`, `b`: `N² ×` the covariance of the hops' two readings -/
def stress (a b : Fin 3) (t : List Hop) : ℤ := cov (comp a) (comp b) t

theorem sum_comp (a : Fin 3) (t : List Hop) : TwoReadings.sum (comp a) t = drift a t :=
  (quanta_board (comp a) t).symm

theorem sum_comp_sq (a : Fin 3) (t : List Hop) :
    TwoReadings.sum (fun h => comp a h * comp a h) t = steps a t :=
  (quantaSq_board (comp a) t).symm

/-- a hop is on one axis: its readings on two different axes multiply to zero -/
theorem comp_mul_comp (a b : Fin 3) (hab : a ≠ b) (h : Hop) : comp a h * comp b h = 0 := by
  obtain ⟨c, s⟩ := h
  revert a b c s; decide

theorem sum_comp_mul (a b : Fin 3) (hab : a ≠ b) : ∀ t : List Hop,
    TwoReadings.sum (fun h => comp a h * comp b h) t = 0
  | [] => rfl
  | h :: t => by
      have ih := sum_comp_mul a b hab t
      simp only [TwoReadings.sum, comp_mul_comp a b hab h, ih]; ring

/-- The momentum flux parts in two: what the body's motion carries, and the stress. -/
theorem flux_split (a b : Fin 3) (t : List Hop) :
    (t.length : ℤ) * TwoReadings.sum (fun h => comp a h * comp b h) t
      = drift a t * drift b t + stress a b t := by
  simp only [stress, cov, cnt_eq_length, sum_comp]; ring

theorem stress_symm (a b : Fin 3) (t : List Hop) : stress a b t = stress b a t :=
  cov_symm _ _ t

/-- on the diagonal the stress is the spread of the hops on that axis -/
theorem stress_diag (a : Fin 3) (t : List Hop) : stress a a t = spread a t :=
  var_eq_board (comp a) t

/-- The rest energy is the trace of the stress. -/
theorem stress_trace (t : List Hop) : stress 0 0 t + stress 1 1 t + stress 2 2 t = within t := by
  simp only [stress_diag, within]

/-- One unit step a tick: inside one body there is no shear of its own; off the diagonal the
stress is minus the product of the drifts. Shear is carried between bodies. -/
theorem one_cell_shear (a b : Fin 3) (hab : a ≠ b) (t : List Hop) :
    stress a b t = -(drift a t * drift b t) := by
  simp only [stress, cov, sum_comp_mul a b hab t, sum_comp]; ring

/-- The scale law for the stress: joining two bodies adds the product of their relative drifts. -/
theorem stress_append (a b : Fin 3) (t u : List Hop) :
    (t.length : ℤ) * u.length * stress a b (t ++ u)
      = ((t.length : ℤ) + u.length) * (u.length * stress a b t + t.length * stress a b u)
        + ((t.length : ℤ) * drift a u - u.length * drift a t)
          * ((t.length : ℤ) * drift b u - u.length * drift b t) := by
  have h := cov_append (comp a) (comp b) t u
  simp only [cnt_eq_length, sum_comp] at h
  exact h

/-- The level law for the stress: a body of `r` bodies of equal count carries `r ×` their
stresses added, plus the covariance of their drifts, one level up. -/
theorem stress_flatten_equal (a b : Fin 3) (m : ℤ) (bodies : List (List Hop))
    (equal : ∀ t ∈ bodies, (t.length : ℤ) = m) :
    stress a b bodies.flatten
      = cnt bodies * TwoReadings.sum (fun t => stress a b t) bodies
        + cov (fun t => drift a t) (fun t => drift b t) bodies := by
  have h := cov_flatten_equal (comp a) (comp b) m bodies
    (fun t ht => by rw [cnt_eq_length]; exact equal t ht)
  simp only [sum_comp] at h
  exact h

/-! ## Positions: the virial -/

/-- an occupant: its cell on each axis, and its hop this tick -/
abbrev Placed := (Fin 3 → ℤ) × Hop

/-- the covariance of position on axis `a` with hop on axis `b`, cleared of denominators -/
def virial (a b : Fin 3) (s : List Placed) : ℤ := cov (fun p => p.1 a) (fun p => comp b p.2) s

/-- one tick of free motion: every occupant moves by its own hop -/
def advance (s : List Placed) : List Placed := s.map fun p => (fun i => p.1 i + comp i p.2, p.2)

/-- the hops of the occupants -/
def hops (s : List Placed) : List Hop := s.map Prod.snd

/-- THE TICK LAW for a body: one tick of free motion adds exactly the stress to the virial. -/
theorem virial_advance (a b : Fin 3) (s : List Placed) :
    virial a b (advance s) = virial a b s + stress a b (hops s) := by
  simp only [virial, advance, stress, hops, cov_map]
  exact cov_add_left (fun p : Placed => p.1 a) (fun p => comp a p.2) (fun p => comp b p.2) s

/-- THE SCALE LAW for the virial: joining two bodies adds (relative position) × (relative
drift), both cleared of denominators. This term is linear in the relative drift. -/
theorem virial_append (a b : Fin 3) (s u : List Placed) :
    (cnt s : ℤ) * cnt u * virial a b (s ++ u)
      = (cnt s + cnt u) * (cnt u * virial a b s + cnt s * virial a b u)
        + (cnt s * TwoReadings.sum (fun p : Placed => p.1 a) u
            - cnt u * TwoReadings.sum (fun p : Placed => p.1 a) s)
          * (cnt s * TwoReadings.sum (fun p : Placed => comp b p.2) u
            - cnt u * TwoReadings.sum (fun p : Placed => comp b p.2) s) :=
  cov_append _ _ s u

end Stress
end Physics
end InformationTheory
