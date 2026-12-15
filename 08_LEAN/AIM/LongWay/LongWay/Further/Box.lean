-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.Window

/-!
# The box: the window's law in three dimensions

A BOX is the cells `x + i·e₀ + j·e₁ + k·e₂` for `i < n₀`, `j < n₁`, `k < n₂` (`pt`, `box`). A
reading of the box is a cell field added over its cells (`boxSum`, `sum_box`). The box is a list of
runs along each axis in turn: `box_axis0`, `box_axis1`, `box_axis2` write `boxSum` as the runs on
axis `0`, `1` or `2` added over the opposite face. The reordering is the exchange of the order of
a double sum (`TwoReadings.sum_comm`) and the commuting of the unit steps on two axes
(`walk_comm`); no list of cells is permuted.

* `box_drift0`, `box_drift1`, `box_drift2`: the box's drift on axis `b` changes in one tick by the
  wall terms (`Window.wallDrift`) on the two faces across `b`, added over the face: the window
  law `Window.window_drift_walls` on every run across the box.
* `box_flux0`, `box_flux1`, `box_flux2`: the same for the flux on `b` (`Window.wallFlux`).
* `count_is_flux`: the box's count is the sum of its three fluxes (`LatticeEquation.density_is_trace`
  at every cell).
* `box_count`: the count of the box changes in one tick by the flux wall terms over its six faces.

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace Box

open TwoReadings MassShell Stress LocalBalance LatticeEquation Channels Window

/-! ## Unit steps on two axes commute -/

theorem above_comm (a c : Fin 3) (y : Fin 3 → ℤ) : above a (above c y) = above c (above a y) := by
  funext i
  show (y i - comp i (c, false)) - comp i (a, false) = (y i - comp i (a, false)) - comp i (c, false)
  ring

theorem walk_above (a c : Fin 3) : ∀ (j : ℕ) (y : Fin 3 → ℤ), walk c j (above a y) = above a (walk c j y)
  | 0, _ => rfl
  | j + 1, y => by
      show walk c j (above c (above a y)) = above a (walk c j (above c y))
      rw [above_comm c a, walk_above a c j (above c y)]

/-- `x + i·e_a + j·e_c = x + j·e_c + i·e_a` -/
theorem walk_comm (a c : Fin 3) : ∀ (i j : ℕ) (y : Fin 3 → ℤ), walk a i (walk c j y) = walk c j (walk a i y)
  | 0, _, _ => rfl
  | i + 1, j, y => by
      show walk a i (above a (walk c j y)) = walk c j (walk a i (above a y))
      rw [← walk_above a c j y, walk_comm a c i j (above a y)]

/-! ## The box and its readings -/

/-- the cell `x + i·e₀ + j·e₁ + k·e₂` -/
def pt (x : Fin 3 → ℤ) (i j k : ℕ) : Fin 3 → ℤ := walk 0 i (walk 1 j (walk 2 k x))

/-- the cells of the box, `i < n₀`, `j < n₁`, `k < n₂` -/
def box (n₀ n₁ n₂ : ℕ) (x : Fin 3 → ℤ) : List (Fin 3 → ℤ) :=
  ((InverseSquare.cells n₂).map fun k =>
    ((InverseSquare.cells n₁).map fun j => (InverseSquare.cells n₀).map fun i => pt x i j k).flatten).flatten

/-- a cell field added over the box -/
def boxSum (F : (Fin 3 → ℤ) → ℤ) (n₀ n₁ n₂ : ℕ) (x : Fin 3 → ℤ) : ℤ :=
  TwoReadings.sum (fun k => TwoReadings.sum (fun j => TwoReadings.sum (fun i => F (pt x i j k))
    (InverseSquare.cells n₀)) (InverseSquare.cells n₁)) (InverseSquare.cells n₂)

/-- the field added over the list of the box's cells is `boxSum` -/
theorem sum_box (F : (Fin 3 → ℤ) → ℤ) (n₀ n₁ n₂ : ℕ) (x : Fin 3 → ℤ) :
    TwoReadings.sum F (box n₀ n₁ n₂ x) = boxSum F n₀ n₁ n₂ x := by
  simp only [box, boxSum, sum_flatten, sum_map]

/-- a field added over a run is added over the steps `0, …, n − 1` -/
theorem sum_run (b : Fin 3) (F : (Fin 3 → ℤ) → ℤ) : ∀ (n : ℕ) (y : Fin 3 → ℤ),
    TwoReadings.sum F (run b n y) = TwoReadings.sum (fun i => F (walk b i y)) (InverseSquare.cells n)
  | 0, _ => rfl
  | n + 1, y => by
      show F y + TwoReadings.sum F (run b n (above b y))
        = F (walk b 0 y) + TwoReadings.sum (fun i => F (walk b i y)) ((InverseSquare.cells n).map Nat.succ)
      rw [sum_run b F n (above b y), sum_map]
      rfl

/-! ## The box as runs along each axis -/

/-- the box as runs on axis `0`, added over the face `(j, k)` -/
theorem box_axis0 (F : (Fin 3 → ℤ) → ℤ) (n₀ n₁ n₂ : ℕ) (x : Fin 3 → ℤ) :
    boxSum F n₀ n₁ n₂ x
      = TwoReadings.sum (fun k => TwoReadings.sum (fun j => TwoReadings.sum F (run 0 n₀ (walk 1 j (walk 2 k x))))
          (InverseSquare.cells n₁)) (InverseSquare.cells n₂) := by
  unfold boxSum pt
  simp only [sum_run]

/-- the box as runs on axis `1`, added over the face `(i, k)` -/
theorem box_axis1 (F : (Fin 3 → ℤ) → ℤ) (n₀ n₁ n₂ : ℕ) (x : Fin 3 → ℤ) :
    boxSum F n₀ n₁ n₂ x
      = TwoReadings.sum (fun k => TwoReadings.sum (fun i => TwoReadings.sum F (run 1 n₁ (walk 0 i (walk 2 k x))))
          (InverseSquare.cells n₀)) (InverseSquare.cells n₂) := by
  unfold boxSum pt
  apply sum_ext; intro k
  show TwoReadings.sum (fun j => TwoReadings.sum (fun i => F (walk 0 i (walk 1 j (walk 2 k x)))) (InverseSquare.cells n₀))
      (InverseSquare.cells n₁)
    = TwoReadings.sum (fun i => TwoReadings.sum F (run 1 n₁ (walk 0 i (walk 2 k x)))) (InverseSquare.cells n₀)
  rw [TwoReadings.sum_comm (fun j i => F (walk 0 i (walk 1 j (walk 2 k x))))]
  apply sum_ext; intro i
  show TwoReadings.sum (fun j => F (walk 0 i (walk 1 j (walk 2 k x)))) (InverseSquare.cells n₁)
    = TwoReadings.sum F (run 1 n₁ (walk 0 i (walk 2 k x)))
  rw [sum_run]
  apply sum_ext; intro j
  show F (walk 0 i (walk 1 j (walk 2 k x))) = F (walk 1 j (walk 0 i (walk 2 k x)))
  rw [walk_comm 0 1 i j]

/-- the box as runs on axis `2`, added over the face `(i, j)` -/
theorem box_axis2 (F : (Fin 3 → ℤ) → ℤ) (n₀ n₁ n₂ : ℕ) (x : Fin 3 → ℤ) :
    boxSum F n₀ n₁ n₂ x
      = TwoReadings.sum (fun j => TwoReadings.sum (fun i => TwoReadings.sum F (run 2 n₂ (walk 0 i (walk 1 j x))))
          (InverseSquare.cells n₀)) (InverseSquare.cells n₁) := by
  unfold boxSum pt
  rw [TwoReadings.sum_comm (fun k j => TwoReadings.sum (fun i => F (walk 0 i (walk 1 j (walk 2 k x))))
    (InverseSquare.cells n₀))]
  apply sum_ext; intro j
  show TwoReadings.sum (fun k => TwoReadings.sum (fun i => F (walk 0 i (walk 1 j (walk 2 k x)))) (InverseSquare.cells n₀))
      (InverseSquare.cells n₂)
    = TwoReadings.sum (fun i => TwoReadings.sum F (run 2 n₂ (walk 0 i (walk 1 j x)))) (InverseSquare.cells n₀)
  rw [TwoReadings.sum_comm (fun k i => F (walk 0 i (walk 1 j (walk 2 k x))))]
  apply sum_ext; intro i
  show TwoReadings.sum (fun k => F (walk 0 i (walk 1 j (walk 2 k x)))) (InverseSquare.cells n₂)
    = TwoReadings.sum F (run 2 n₂ (walk 0 i (walk 1 j x)))
  rw [sum_run]
  apply sum_ext; intro k
  show F (walk 0 i (walk 1 j (walk 2 k x))) = F (walk 2 k (walk 0 i (walk 1 j x)))
  rw [walk_comm 1 2 j k x, walk_comm 0 2 i k]

/-! ## The window law added over the runs -/

theorem double_sub {α β : Type} (A B : α → β → ℤ) (L₁ : List α) (L₂ : List β) :
    TwoReadings.sum (fun a => TwoReadings.sum (fun b => A a b) L₂) L₁
        - TwoReadings.sum (fun a => TwoReadings.sum (fun b => B a b) L₂) L₁
      = TwoReadings.sum (fun a => TwoReadings.sum (fun b => A a b - B a b) L₂) L₁ := by
  rw [← TwoReadings.sum_sub]
  exact sum_ext (fun a => (TwoReadings.sum_sub (fun b => A a b) (fun b => B a b) L₂).symm) L₁

/-- a window law on every run across axis `0`, added over the face -/
theorem box_law0 (F F' W : (Fin 3 → ℤ) → ℤ) (n₀ n₁ n₂ : ℕ) (x : Fin 3 → ℤ)
    (h : ∀ y, TwoReadings.sum F' (run 0 n₀ y) - TwoReadings.sum F (run 0 n₀ y) = W y - W (walk 0 n₀ y)) :
    boxSum F' n₀ n₁ n₂ x - boxSum F n₀ n₁ n₂ x
      = TwoReadings.sum (fun k => TwoReadings.sum (fun j => W (pt x 0 j k) - W (pt x n₀ j k))
          (InverseSquare.cells n₁)) (InverseSquare.cells n₂) := by
  rw [box_axis0, box_axis0, double_sub]
  apply sum_ext; intro k
  apply sum_ext; intro j
  exact h (walk 1 j (walk 2 k x))

/-- a window law on every run across axis `1`, added over the face -/
theorem box_law1 (F F' W : (Fin 3 → ℤ) → ℤ) (n₀ n₁ n₂ : ℕ) (x : Fin 3 → ℤ)
    (h : ∀ y, TwoReadings.sum F' (run 1 n₁ y) - TwoReadings.sum F (run 1 n₁ y) = W y - W (walk 1 n₁ y)) :
    boxSum F' n₀ n₁ n₂ x - boxSum F n₀ n₁ n₂ x
      = TwoReadings.sum (fun k => TwoReadings.sum (fun i => W (pt x i 0 k) - W (pt x i n₁ k))
          (InverseSquare.cells n₀)) (InverseSquare.cells n₂) := by
  rw [box_axis1, box_axis1, double_sub]
  apply sum_ext; intro k
  apply sum_ext; intro i
  have e : pt x i n₁ k = walk 1 n₁ (walk 0 i (walk 2 k x)) := walk_comm 0 1 i n₁ _
  show TwoReadings.sum F' (run 1 n₁ (walk 0 i (walk 2 k x))) - TwoReadings.sum F (run 1 n₁ (walk 0 i (walk 2 k x)))
    = W (pt x i 0 k) - W (pt x i n₁ k)
  rw [e]
  exact h _

/-- a window law on every run across axis `2`, added over the face -/
theorem box_law2 (F F' W : (Fin 3 → ℤ) → ℤ) (n₀ n₁ n₂ : ℕ) (x : Fin 3 → ℤ)
    (h : ∀ y, TwoReadings.sum F' (run 2 n₂ y) - TwoReadings.sum F (run 2 n₂ y) = W y - W (walk 2 n₂ y)) :
    boxSum F' n₀ n₁ n₂ x - boxSum F n₀ n₁ n₂ x
      = TwoReadings.sum (fun j => TwoReadings.sum (fun i => W (pt x i j 0) - W (pt x i j n₂))
          (InverseSquare.cells n₀)) (InverseSquare.cells n₁) := by
  rw [box_axis2, box_axis2, double_sub]
  apply sum_ext; intro j
  apply sum_ext; intro i
  have e : pt x i j n₂ = walk 2 n₂ (walk 0 i (walk 1 j x)) := by
    unfold pt; rw [walk_comm 1 2 j n₂ x, walk_comm 0 2 i n₂]
  show TwoReadings.sum F' (run 2 n₂ (walk 0 i (walk 1 j x))) - TwoReadings.sum F (run 2 n₂ (walk 0 i (walk 1 j x)))
    = W (pt x i j 0) - W (pt x i j n₂)
  rw [e]
  exact h _

/-! ## The three axis laws -/

/-- (R3) THE BOX'S DRIFT ON AXIS `0` changes in one tick by the wall terms on the faces `i = 0`
and `i = n₀`, added over the face -/
theorem box_drift0 (s : List Placed) (n₀ n₁ n₂ : ℕ) (x : Fin 3 → ℤ) :
    boxSum (fun y => momentumDensity 0 y (advance s)) n₀ n₁ n₂ x - boxSum (fun y => momentumDensity 0 y s) n₀ n₁ n₂ x
      = TwoReadings.sum (fun k => TwoReadings.sum (fun j => wallDrift 0 (pt x 0 j k) s - wallDrift 0 (pt x n₀ j k) s)
          (InverseSquare.cells n₁)) (InverseSquare.cells n₂) :=
  box_law0 _ _ (fun y => wallDrift 0 y s) n₀ n₁ n₂ x (fun y => window_drift_walls 0 s n₀ y)

/-- (R3) THE BOX'S DRIFT ON AXIS `1`: the faces `j = 0` and `j = n₁` -/
theorem box_drift1 (s : List Placed) (n₀ n₁ n₂ : ℕ) (x : Fin 3 → ℤ) :
    boxSum (fun y => momentumDensity 1 y (advance s)) n₀ n₁ n₂ x - boxSum (fun y => momentumDensity 1 y s) n₀ n₁ n₂ x
      = TwoReadings.sum (fun k => TwoReadings.sum (fun i => wallDrift 1 (pt x i 0 k) s - wallDrift 1 (pt x i n₁ k) s)
          (InverseSquare.cells n₀)) (InverseSquare.cells n₂) :=
  box_law1 _ _ (fun y => wallDrift 1 y s) n₀ n₁ n₂ x (fun y => window_drift_walls 1 s n₁ y)

/-- (R3) THE BOX'S DRIFT ON AXIS `2`: the faces `k = 0` and `k = n₂` -/
theorem box_drift2 (s : List Placed) (n₀ n₁ n₂ : ℕ) (x : Fin 3 → ℤ) :
    boxSum (fun y => momentumDensity 2 y (advance s)) n₀ n₁ n₂ x - boxSum (fun y => momentumDensity 2 y s) n₀ n₁ n₂ x
      = TwoReadings.sum (fun j => TwoReadings.sum (fun i => wallDrift 2 (pt x i j 0) s - wallDrift 2 (pt x i j n₂) s)
          (InverseSquare.cells n₀)) (InverseSquare.cells n₁) :=
  box_law2 _ _ (fun y => wallDrift 2 y s) n₀ n₁ n₂ x (fun y => window_drift_walls 2 s n₂ y)

/-- (R3) THE BOX'S FLUX ON AXIS `0` changes in one tick by the wall terms on the faces `i = 0` and
`i = n₀`, added over the face -/
theorem box_flux0 (s : List Placed) (n₀ n₁ n₂ : ℕ) (x : Fin 3 → ℤ) :
    boxSum (fun y => fluxDensity 0 0 y (advance s)) n₀ n₁ n₂ x - boxSum (fun y => fluxDensity 0 0 y s) n₀ n₁ n₂ x
      = TwoReadings.sum (fun k => TwoReadings.sum (fun j => wallFlux 0 (pt x 0 j k) s - wallFlux 0 (pt x n₀ j k) s)
          (InverseSquare.cells n₁)) (InverseSquare.cells n₂) :=
  box_law0 _ _ (fun y => wallFlux 0 y s) n₀ n₁ n₂ x (fun y => window_flux_walls 0 s n₀ y)

/-- (R3) THE BOX'S FLUX ON AXIS `1` -/
theorem box_flux1 (s : List Placed) (n₀ n₁ n₂ : ℕ) (x : Fin 3 → ℤ) :
    boxSum (fun y => fluxDensity 1 1 y (advance s)) n₀ n₁ n₂ x - boxSum (fun y => fluxDensity 1 1 y s) n₀ n₁ n₂ x
      = TwoReadings.sum (fun k => TwoReadings.sum (fun i => wallFlux 1 (pt x i 0 k) s - wallFlux 1 (pt x i n₁ k) s)
          (InverseSquare.cells n₀)) (InverseSquare.cells n₂) :=
  box_law1 _ _ (fun y => wallFlux 1 y s) n₀ n₁ n₂ x (fun y => window_flux_walls 1 s n₁ y)

/-- (R3) THE BOX'S FLUX ON AXIS `2` -/
theorem box_flux2 (s : List Placed) (n₀ n₁ n₂ : ℕ) (x : Fin 3 → ℤ) :
    boxSum (fun y => fluxDensity 2 2 y (advance s)) n₀ n₁ n₂ x - boxSum (fun y => fluxDensity 2 2 y s) n₀ n₁ n₂ x
      = TwoReadings.sum (fun j => TwoReadings.sum (fun i => wallFlux 2 (pt x i j 0) s - wallFlux 2 (pt x i j n₂) s)
          (InverseSquare.cells n₀)) (InverseSquare.cells n₁) :=
  box_law2 _ _ (fun y => wallFlux 2 y s) n₀ n₁ n₂ x (fun y => window_flux_walls 2 s n₂ y)

/-! ## The count of a box -/

theorem boxSum_add (F G : (Fin 3 → ℤ) → ℤ) (n₀ n₁ n₂ : ℕ) (x : Fin 3 → ℤ) :
    boxSum (fun y => F y + G y) n₀ n₁ n₂ x = boxSum F n₀ n₁ n₂ x + boxSum G n₀ n₁ n₂ x := by
  unfold boxSum
  rw [← sum_add]
  apply sum_ext; intro k
  show TwoReadings.sum (fun j => TwoReadings.sum (fun i => F (pt x i j k) + G (pt x i j k)) (InverseSquare.cells n₀))
      (InverseSquare.cells n₁)
    = TwoReadings.sum (fun j => TwoReadings.sum (fun i => F (pt x i j k)) (InverseSquare.cells n₀)) (InverseSquare.cells n₁)
      + TwoReadings.sum (fun j => TwoReadings.sum (fun i => G (pt x i j k)) (InverseSquare.cells n₀)) (InverseSquare.cells n₁)
  rw [← sum_add]
  apply sum_ext; intro j
  exact sum_add _ _ _

/-- (R3) THE COUNT OF A BOX IS THE SUM OF ITS THREE FLUXES (`density_is_trace` at every cell) -/
theorem count_is_flux (s : List Placed) (n₀ n₁ n₂ : ℕ) (x : Fin 3 → ℤ) :
    boxSum (fun y => density y s) n₀ n₁ n₂ x
      = boxSum (fun y => fluxDensity 0 0 y s) n₀ n₁ n₂ x + boxSum (fun y => fluxDensity 1 1 y s) n₀ n₁ n₂ x
        + boxSum (fun y => fluxDensity 2 2 y s) n₀ n₁ n₂ x := by
  rw [congrArg (fun F => boxSum F n₀ n₁ n₂ x) (funext fun y => density_is_trace y s), boxSum_add, boxSum_add]

/-- (R3) THE COUNT OF A BOX changes in one tick by the flux wall terms over its six faces -/
theorem box_count (s : List Placed) (n₀ n₁ n₂ : ℕ) (x : Fin 3 → ℤ) :
    TwoReadings.sum (fun y => density y (advance s)) (box n₀ n₁ n₂ x) - TwoReadings.sum (fun y => density y s) (box n₀ n₁ n₂ x)
      = TwoReadings.sum (fun k => TwoReadings.sum (fun j => wallFlux 0 (pt x 0 j k) s - wallFlux 0 (pt x n₀ j k) s)
            (InverseSquare.cells n₁)) (InverseSquare.cells n₂)
        + TwoReadings.sum (fun k => TwoReadings.sum (fun i => wallFlux 1 (pt x i 0 k) s - wallFlux 1 (pt x i n₁ k) s)
            (InverseSquare.cells n₀)) (InverseSquare.cells n₂)
        + TwoReadings.sum (fun j => TwoReadings.sum (fun i => wallFlux 2 (pt x i j 0) s - wallFlux 2 (pt x i j n₂) s)
            (InverseSquare.cells n₀)) (InverseSquare.cells n₁) := by
  rw [sum_box, sum_box, count_is_flux (advance s), count_is_flux s, ← box_flux0 s, ← box_flux1 s, ← box_flux2 s]
  ring

end Box
end Physics
end InformationTheory
