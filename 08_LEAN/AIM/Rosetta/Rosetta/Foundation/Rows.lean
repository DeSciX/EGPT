import Rosetta.Foundation.Ladder
import Rosetta.Foundation.ShortestCode

/-!
# Rows of one length; rows end to end

Rows that are one row by an Equiv have one length (`fin_count`); the rows over a listing, end to
end, are one row whose length is the rows' lengths added (`Cells.over`, `Cells.over_length`).
Declares: `fin_le`, `fin_count`, `Cells`, `Cells.over`, `Cells.over_length`.
-/

namespace Rosetta

/-! ## Rows that are one row have one length -/

/-- a row sent into a row with no two cells to one cell is no longer than it: the library's own
count of a listing with no repeat (`ShortestCode.nodup_length_le`) -/
theorem fin_le {m n : ℕ} (f : Fin m → Fin n) (hf : ∀ a b, f a = f b → a = b) : m ≤ n := by
  have h := ShortestCode.nodup_length_le ((List.finRange m).map f) (List.finRange n)
    ((List.nodup_finRange m).map f (fun _ _ h he => h (hf _ _ he))) (fun x _ => List.mem_finRange x)
  rwa [List.length_map, List.length_finRange, List.length_finRange] at h

/-- **ROWS THAT ARE ONE ROW HAVE ONE LENGTH**: the Equiv out and the Equiv back -/
theorem fin_count {m n : ℕ} (e : Fin m ≃ Fin n) : m = n :=
  Nat.le_antisymm (fin_le (fun i => e i) fun _ _ h => e.injective h)
    (fin_le (fun i => e.symm i) fun _ _ h => e.symm.injective h)

/-- a built row of any length, none included: the length, and the Equiv with the row -/
abbrev Cells (T : Type) : Type := (k : ℕ) × (T ≃ Fin k)
/-- the rows over a listing, end to end: built, an entry at a time (`sigmaCons`) -/
def Cells.over {α : Type} (g : α → ℕ) : ∀ L : List α, Cells ((i : Fin L.length) × Fin (g L[i.1]))
  | [] => ⟨0, ⟨fun x => x.1.elim0, fun k => k.elim0, fun x => x.1.elim0, fun k => k.elim0⟩⟩
  | a :: L => ⟨g a + (Cells.over g L).1, (sigmaCons g a L).trans
      ((Equiv.sumCongr (Equiv.refl _) (Cells.over g L).2).trans finSumFinEquiv)⟩
/-- their length is the rows' lengths added -/
theorem Cells.over_length {α : Type} (g : α → ℕ) : ∀ L : List α,
    (Cells.over g L).1 = (L.map g).sum
  | [] => rfl
  | a :: L => by
    show g a + (Cells.over g L).1 = _
    rw [Cells.over_length g L, List.map_cons, List.sum_cons]

end Rosetta
