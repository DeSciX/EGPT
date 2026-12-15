-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.WalledWindow

/-!
# The window's record is one of the counted arrangements

`TwoStages.allAddr A` lists the records of `A` flips by recursion; `Records.swarm A m` keeps those
with `m` trues. The population of `InverseSquare.law` and `ClosedWindow.closed_law` is that list.
The listing is complete (`Records.records_complete`), and a record is a member of `swarm A m`
exactly when its length is `A` and its mass is `m` (`Records.mem_swarm_iff`). This file shows that
the ring read off a walled window of placed units is a member of the population the law counts.

* `walled_ring_counted`: for a walled window of `m + 1` cells on axis `b` whose state is its own
  placed units (the restriction of a field to the window), the ring after any number `k` of
  walled steps is a member of
  `swarm ((m + 1) + (m + 1)) M`, `M` the window's count on the axis (`windowFlux`).
* `walled_law`: that membership beside `ClosedWindow.closed_law` and
  `ClosedWindow.closed_shifted_total` for the same ring length and mass: the total with walls is a
  statement over a population that contains the placed-unit ring.

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace Counted

open Records ThermalTick TwoReadings InverseSquare ClosedWindow Window WalledWindow LatticeEquation
  LocalBalance Stress
open FieldLevel (Field placed)

/-! ## The listing of the records is complete -/

/-! ## The walled window's ring is in the population -/

theorem numOnes_unshift (p : List Bool) : numOnes (unshift p) = numOnes p := by
  rw [← numOnes_shift (unshift p), shift_unshift]

theorem numOnes_unshiftN : ∀ (k : ℕ) (p : List Bool), numOnes (unshiftN k p) = numOnes p
  | 0, _ => rfl
  | k + 1, p => by
      show numOnes (unshift (unshiftN k p)) = _
      rw [numOnes_unshift, numOnes_unshiftN k p]

/-- THE WINDOW'S RING IS ONE OF THE COUNTED ARRANGEMENTS. For the walled window of `m + 1` cells
on axis `b` from `x`, its state the window's own placed units (the restriction of a field `φ` to
the window), with `M` the window's count on the axis: the ring after `k` walled steps is a member
of `swarm ((m + 1) + (m + 1)) M`. -/
theorem walled_ring_counted (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (φ : Field)
    (M : ℕ) (hM : (M : ℤ) = windowFlux b (run b (m + 1) x) (placed φ (run b (m + 1) x))) (k : ℕ) :
    ring (record (b, true) (run b (m + 1) x) (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x))))
        (record (b, false) (run b (m + 1) x) (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x))))
      ∈ swarm ((m + 1) + (m + 1)) M := by
  obtain ⟨e, hl, hn⟩ := walled_ring b m x φ k
  rw [e]
  apply mem_swarm
  · rw [length_unshiftN, hl]
  · rw [numOnes_unshiftN]
    exact Int.ofNat.inj (hn.trans hM.symm)

/-- THE LAW WITH WALLS, OVER A POPULATION THAT CONTAINS THE PLACED-UNIT RING. For the walled window
of `m + 1` cells, its state the restriction of a field `φ` to the window, with count `M` on the
axis: its ring after `k` walled steps is a member of `swarm ((m + 1) + (m + 1)) M`; over every pair
of members of that swarm and of `swarm ((m + 1) + (m + 1)) m₂`,
`((m + 1) + (m + 1)) × total = M × m₂ × W₁ × W₂`; and the rings after any `k₁`, `k₂` steps total
the same. -/
theorem walled_law (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (φ : Field)
    (M : ℕ) (hM : (M : ℤ) = windowFlux b (run b (m + 1) x) (placed φ (run b (m + 1) x))) (k m₂ k₁ k₂ : ℕ) :
    ring (record (b, true) (run b (m + 1) x) (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x))))
        (record (b, false) (run b (m + 1) x) (wallStepN b (x b) (x b + m) k (placed φ (run b (m + 1) x))))
      ∈ swarm ((m + 1) + (m + 1)) M
    ∧ (((m + 1) + (m + 1) : ℕ) : ℤ) * total ((m + 1) + (m + 1)) M m₂
      = (M : ℤ) * m₂ * (((m + 1) + (m + 1)).choose M : ℤ) * (((m + 1) + (m + 1)).choose m₂ : ℤ)
    ∧ TwoReadings.sum (fun p => TwoReadings.sum (fun q => (coin (unshiftN k₁ p) (unshiftN k₂ q) : ℤ))
        (swarm ((m + 1) + (m + 1)) m₂)) (swarm ((m + 1) + (m + 1)) M)
      = total ((m + 1) + (m + 1)) M m₂ :=
  ⟨walled_ring_counted b m x φ M hM k, closed_law (m + 1) M m₂,
    closed_shifted_total (m + 1) M m₂ k₁ k₂⟩

end Counted
end Physics
end InformationTheory
