-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.Stress

/-!
# The viscous response is measured by a push, and the cubic term is carried

As the mass of a body is the coefficient read from a push (`RestResponse`), the viscous
coefficient between two bodies is the coefficient read when their relative drift is changed.
The scale law (`Stress.virial_append`) says what it is on every record: the term between two
bodies is (relative position) × (relative drift), so the coefficient is the relative position,
and nothing else fits.

On a grid a response of stress to a push `A` (a 3 × 3 table: the change of drift on axis `b`
per step on axis `a`) need not be the same in every direction. The family here has three
coefficients: `η` on the symmetric part, `ζ` on the trace, and `κ` on the diagonal, which is
the cubic term. Three pushes read the three coefficients, and the response has the Newtonian
form exactly when the cubic coefficient read is zero. Nothing here says that it is zero: it is
carried as an object.
No statement here uses `Classical.choice`.

## Main statements
* `ViscousResponse.between_coefficient` — on two bodies it is the relative position.
* `ViscousResponse.read_shear`, `read_dilation`, `read_extension`, `read_cubic` — the pushes.
* `ViscousResponse.coefficients_unique` — the response fixes `η`, `ζ`, `κ`.
* `ViscousResponse.newtonian_iff` — Newtonian form ↔ the cubic coefficient is zero.
* `ViscousResponse.rotation_no_stress` — a rigid rotation draws no response.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace ViscousResponse

open TwoReadings Stress MassShell

variable {R : Type} [CommRing R]

/-! ## The coefficient between two bodies -/

/-- the part of the virial of two joined bodies that is between them -/
def between (a b : Fin 3) (s u : List Placed) : ℤ :=
  (cnt s : ℤ) * cnt u * virial a b (s ++ u)
    - (cnt s + cnt u) * (cnt u * virial a b s + cnt s * virial a b u)

/-- the relative position of two bodies on axis `a`, cleared of denominators -/
def relPosition (a : Fin 3) (s u : List Placed) : ℤ :=
  cnt s * TwoReadings.sum (fun p : Placed => p.1 a) u - cnt u * TwoReadings.sum (fun p : Placed => p.1 a) s

/-- the relative drift of two bodies on axis `b`, cleared of denominators -/
def relDrift (b : Fin 3) (s u : List Placed) : ℤ :=
  cnt s * TwoReadings.sum (fun p : Placed => comp b p.2) u
    - cnt u * TwoReadings.sum (fun p : Placed => comp b p.2) s

/-- On every record the part between two bodies is (relative position) × (relative drift):
linear in the relative drift, with the relative position as its coefficient. -/
theorem between_coefficient (a b : Fin 3) (s u : List Placed) :
    between a b s u = relPosition a s u * relDrift b s u := by
  simp only [between, relPosition, relDrift, virial_append]; ring

/-! ## The response on a grid: three coefficients -/

/-- the trace of a push -/
def tr (A : Fin 3 → Fin 3 → R) : R := A 0 0 + A 1 1 + A 2 2

/-- the response with coefficient `η` on the symmetric part, `ζ` on the trace and `κ` on the
diagonal (the cubic term) -/
def cubicForm (η ζ κ : R) (A : Fin 3 → Fin 3 → R) (a b : Fin 3) : R :=
  η * (A a b + A b a) + (if a = b then ζ * tr A + κ * A a a else 0)

/-- a shear push: drift on axis 1 changing along axis 0 -/
def shearPush : Fin 3 → Fin 3 → R := fun a b => if a = 0 ∧ b = 1 then 1 else 0
/-- an extension push along axis 0 -/
def extensionPush : Fin 3 → Fin 3 → R := fun a b => if a = 0 ∧ b = 0 then 1 else 0

/-- the shear push reads `η` -/
theorem read_shear (η ζ κ : R) : cubicForm η ζ κ shearPush 0 1 = η := by
  simp [cubicForm, shearPush]
/-- the extension push, read across it, gives `ζ` -/
theorem read_dilation (η ζ κ : R) : cubicForm η ζ κ extensionPush 1 1 = ζ := by
  simp [cubicForm, extensionPush, tr]
/-- the extension push, read along it, gives `2η + ζ + κ` -/
theorem read_extension (η ζ κ : R) : cubicForm η ζ κ extensionPush 0 0 = 2 * η + ζ + κ := by
  simp [cubicForm, extensionPush, tr]; ring
/-- The cubic coefficient is a reading: extension along, less twice the shear, less the
extension across. -/
theorem read_cubic (η ζ κ : R) :
    cubicForm η ζ κ extensionPush 0 0 - 2 * cubicForm η ζ κ shearPush 0 1
      - cubicForm η ζ κ extensionPush 1 1 = κ := by
  rw [read_extension, read_shear, read_dilation]; ring

/-- The response fixes its three coefficients. -/
theorem coefficients_unique (η ζ κ η' ζ' κ' : R)
    (same : ∀ A a b, cubicForm η ζ κ A a b = cubicForm η' ζ' κ' A a b) :
    η = η' ∧ ζ = ζ' ∧ κ = κ' := by
  have h1 := same shearPush 0 1
  have h2 := same extensionPush 1 1
  have h3 := same extensionPush 0 0
  rw [read_shear, read_shear] at h1
  rw [read_dilation, read_dilation] at h2
  rw [read_extension, read_extension, h1, h2] at h3
  exact ⟨h1, h2, add_left_cancel h3⟩

/-- The response has the Newtonian form (no term on the diagonal alone) exactly when the cubic
coefficient is zero. -/
theorem newtonian_iff (η ζ κ : R) :
    (∀ A a b, cubicForm η ζ κ A a b = cubicForm η ζ 0 A a b) ↔ κ = 0 :=
  ⟨fun h => (coefficients_unique η ζ κ η ζ 0 h).2.2, fun h => by intro A a b; rw [h]⟩

/-- A rigid rotation (an antisymmetric push with nothing on the diagonal) draws no response. -/
theorem rotation_no_stress (η ζ κ : R) (A : Fin 3 → Fin 3 → R)
    (anti : ∀ a b, A a b + A b a = 0) (diag : ∀ a, A a a = 0) (a b : Fin 3) :
    cubicForm η ζ κ A a b = 0 := by
  simp [cubicForm, anti a b, tr, diag]

end ViscousResponse
end Physics
end InformationTheory
