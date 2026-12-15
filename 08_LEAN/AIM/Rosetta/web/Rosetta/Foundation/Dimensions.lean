import Rosetta.Foundation.Ladder
import Rosetta.Foundation.Part
import Rosetta.Foundation.Boxes

/-!
# The dimensions: `C` totals joined are one board; the central limit, exact

The lemma of the contract `dimensions` of `Interface.lean::Source.Interface` is `central_limit`.
Each declaration carries its own statement in its comment.
Declares: `tableRows`, `headsByRow`, `box_table`, `Tables`, `total`, `joined`, `joined_keeps`,
`total_sum`, `central_limit`.
-/
namespace Rosetta
open Boxes

namespace Dimensions
/-- **THE FLIPS OF `C * t` PLACES ARE A TABLE OF `C` ROWS OF `t` FLIPS**: the long list of flips split by its places,
built from the places' own product, no count read -/
def tableRows (t C : ℕ) : (Fin (C * t) → Bool) ≃ (Fin C → (Fin t → Bool)) :=
  (Space.arrowLeft (finProdFinEquiv (m := C) (n := t)).symm).trans (Space.arrowCurry _ _ _)
/-- **THE HEADS PARTED BY ROW, ONE EQUIV**: a head of the long list of flips is a row with a head of that
row's list -/
def headsByRow (t C : ℕ) (f : Fin (C * t) → Bool) :
    Heads f ≃ ((i : Fin C) × Heads (tableRows t C f i)) :=
  (partCongr (finProdFinEquiv (m := C) (n := t)).symm
      (Q := fun p => tableRows t C f p.1 p.2 = true) fun k => iff_of_eq
        (congrArg (fun x => f x = true) (finProdFinEquiv.apply_symm_apply k).symm)).trans
    (partOfProd fun i j => tableRows t C f i j = true)
/-- **THE WEIGHT OF A TABLE IS ITS ROWS' WEIGHTS ADDED**: the count of `headsByRow` -/
theorem box_table (t C : ℕ) (f : Fin (C * t) → Bool) :
    box f = ((List.finRange C).map fun i => box (tableRows t C f i)).sum :=
  (fin_count ((headsRow f).symm.trans ((headsByRow t C f).trans
    ((sigmaCongrRight fun i => headsRow (tableRows t C f i)).trans
      (Cells.overFin fun i => box (tableRows t C f i)).2)))).trans (Cells.overFin_length _)
/-- `C` totals of `t` folds joined: a table of `C` lists of `t` flips -/
abbrev Tables (t C : ℕ) : Type := Fin C → (Fin t → Bool)
/-- the total weight of a table, as a weight of the board of `C * t` flips -/
def total (t C : ℕ) (x : Tables t C) : Fin (C * t + 1) :=
  weight ((tableRows t C).symm x)
/-- **`C` TOTALS JOINED**, parted by total weight, are the boxes of the board of `C * t` folds.
`tableRows` back, then the lists of flips by weight (`Boxes.byWeight`) -/
def joined (t C : ℕ) : Tables t C ≃ (s : Fin (C * t + 1)) × Box (C * t) s.1 :=
  (tableRows t C).symm.trans (byWeight (C * t))
/-- it keeps the part: the total weight -/
theorem joined_keeps (t C : ℕ) (x : Tables t C) : (joined t C x).1 = total t C x := rfl
/-- the total weight is the rows' weights added (`box_table`) -/
theorem total_sum (t C : ℕ) (x : Tables t C) :
    (total t C x).1 = ((List.finRange C).map fun i => box (x i)).sum :=
  (box_table t C _).trans
    (congrArg (fun y : Tables t C => ((List.finRange C).map fun i => box (y i)).sum)
      ((tableRows t C).apply_symm_apply x))
/-- **THE CENTRAL LIMIT, EXACT**: `C` totals of `t` folds joined, parted by total weight, are the
boxes of the board of `C * t` folds, and the total is the rows' weights added -/
theorem central_limit (t C : ℕ) :
    ∃ e : Tables t C ≃ ((s : Fin (C * t + 1)) × Boxes.Box (C * t) s.1),
      ∀ x, ((e x).1 : ℕ) = ((List.finRange C).map fun i => Boxes.box (x i)).sum :=
  ⟨joined t C, fun x => (congrArg Fin.val (joined_keeps t C x)).trans (total_sum t C x)⟩
end Dimensions
end Rosetta
