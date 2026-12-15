import Rosetta.Foundation.Rows

/-!
# A listing as a row

A listing with no repeat is the row of its length: a thing is its place, and back (`listRow`).
The rows over the places of a row, end to end, are counted on the row's own listing of its places
(`Cells.overFin`).
Declares: `listRow`, `Cells.overFin`, `Cells.overFin_length`.
-/

namespace Rosetta

/-- a listing with no repeat is the row of its length: a thing is its place, and back -/
def listRow {α : Type} [DecidableEq α] (L : List α) (h : L.Nodup) :
    {a : α // a ∈ L} ≃ Fin L.length where
  toFun a := ⟨L.idxOf a.1, List.idxOf_lt_length_of_mem a.2⟩
  invFun k := ⟨L[k.1], List.getElem_mem k.2⟩
  left_inv a := Subtype.ext (List.getElem_idxOf (List.idxOf_lt_length_of_mem a.2))
  right_inv k := Fin.ext (h.idxOf_getElem k.1 k.2)

/-- the rows over the places of a row, end to end: `Cells.over` on the row's own listing of its
places (`List.finRange`), a place read as its entry of that listing (`listRow`) -/
def Cells.overFin {C : ℕ} (g : Fin C → ℕ) : Cells ((i : Fin C) × Fin (g i)) :=
  ⟨_, (sigmaCongrLeft (⟨fun i => ⟨i, List.mem_finRange i⟩, fun l => l.1, fun _ => rfl, fun _ => rfl⟩ :
        Fin C ≃ {i : Fin C // i ∈ List.finRange C}) fun l => Fin (g l.1)).trans
    ((sigmaCongrLeft (listRow _ (List.nodup_finRange C)).symm fun l => Fin (g l.1)).symm.trans
      (Cells.over g (List.finRange C)).2)⟩
/-- its length is the rows' lengths added over the places -/
theorem Cells.overFin_length {C : ℕ} (g : Fin C → ℕ) :
    (Cells.overFin g).1 = ((List.finRange C).map g).sum := Cells.over_length _ _
end Rosetta
