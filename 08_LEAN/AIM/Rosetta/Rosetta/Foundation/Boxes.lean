import Rosetta.Foundation.Part
/-!
# Flip lists by weight, equivalences for boxes and row addresses, and the row total

`rowBox` identifies each box with the corresponding entry of `Basics.lean::multichooseRow`.
`rowAddresses` retains the index and the address within the entry. Reading this equivalence
with `Rows.lean::fin_count` gives `rowTotal`.
Declares: `heads`, `heads_map`, `Heads`, `headList`, `box`, `box_headList`, `headsRow`, `Box`,
`box_le`, `weight`, `byWeight`, `zeroBox`, `splitBox`, `rowBox`, `rowAddresses`, `rowTotal`.
-/
namespace Rosetta
namespace Boxes
/-- the weight of a list of flips: its heads -/
def heads : List Bool → ℕ
  | [] => 0
  | b :: p => (if b then 1 else 0) + heads p
/-- the heads of a row read off a listing are the listing's part at heads -/
theorem heads_map {α : Type} (f : α → Bool) : ∀ l : List α, heads (l.map f) = (l.filter f).length
  | [] => rfl
  | a :: l => by
    show (if f a = true then 1 else 0) + heads (l.map f) = _
    rw [heads_map f l]
    by_cases h : f a = true
    · rw [if_pos h, List.filter_cons_of_pos h, List.length_cons, Nat.add_comm]
    · rw [if_neg h, List.filter_cons_of_neg h, Nat.zero_add]
/-- the heads of a list of flips: a part of its places -/
abbrev Heads {n : ℕ} (f : Fin n → Bool) : Type := {i : Fin n // f i = true}
/-- the places a list of flips holds heads at, in the row's order -/
def headList {n : ℕ} (f : Fin n → Bool) : List (Fin n) := (List.finRange n).filter f
/-- **THE BOX OF A LIST OF FLIPS**: its heads, the row read off in its order (`heads`, the one
head count of the library) -/
def box {n : ℕ} (f : Fin n → Bool) : ℕ := heads (List.ofFn f)
/-- the box is the length of the listing of the heads (`heads_map` on the row's places) -/
theorem box_headList {n : ℕ} (f : Fin n → Bool) : box f = (headList f).length :=
  (congrArg heads (List.map_ofFn (f := fun i => i) (g := f)).symm).trans
    (heads_map f _)
/-- a list's heads are the row of its box (`Part.lean::listRow`) -/
def headsRow {n : ℕ} (f : Fin n → Bool) : Heads f ≃ Fin (box f) :=
  ((⟨fun i => ⟨i.1, List.mem_filter.2 ⟨List.mem_finRange _, i.2⟩⟩,
    fun i => ⟨i.1, (List.mem_filter.1 i.2).2⟩, fun _ => rfl, fun _ => rfl⟩ :
      Heads f ≃ {i : Fin n // i ∈ headList f}).trans
    (listRow (headList f) ((List.nodup_finRange n).filter _))).trans (finCongr (box_headList f).symm)
/-- **THE BOX** of `M` heads among the lists of `n` flips -/
abbrev Box (n M : ℕ) : Type := {f : Fin n → Bool // box f = M}
/-- **NO BOX PAST THE ROW**: a list's heads are places of its row (`headsRow` back, `fin_le`) -/
theorem box_le {n : ℕ} (f : Fin n → Bool) : box f ≤ n :=
  fin_le (fun k => ((headsRow f).symm k).1) fun _ _ h => (headsRow f).symm.injective (Subtype.ext h)
/-- a list's weight, as a weight of its row: none up to `t` -/
def weight {t : ℕ} (f : Fin t → Bool) : Fin (t + 1) := ⟨box f, Nat.lt_succ_of_le (box_le f)⟩
/-- **THE LISTS OF FLIPS BY WEIGHT, ONE EQUIV**: a list of flips is its weight with itself in that weight's box.
The fibre regrouping of `weight` -/
def byWeight (n : ℕ) : (Fin n → Bool) ≃ ((s : Fin (n + 1)) × Box n s.1) :=
  (sigmaUnit (Fin n → Bool)).symm.trans
    ((sigmaFibre (weight (t := n)) fun _ => Unit).trans
      (sigmaCongrRight fun _ => ⟨fun p => ⟨p.1.1, congrArg Fin.val p.1.2⟩,
        fun x => (⟨x.1, Fin.ext x.2⟩, ()), fun _ => rfl, fun _ => rfl⟩))

/-- The empty choice of heads has exactly the all-false address. -/
def zeroBox (y : ℕ) : Box y 0 ≃ Fin 1 where
  toFun _ := 0
  invFun _ := ⟨fun _ => false, by
    rw [box_headList]
    unfold headList
    suffices ∀ l : List (Fin y), (l.filter (fun _ => false)).length = 0 from this _
    intro l
    induction l with
    | nil => rfl
    | cons a l ih => exact ih⟩
  left_inv x := by
    apply Subtype.ext
    funext i
    have e : headList x.val = [] := List.eq_nil_of_length_eq_zero
      ((box_headList x.val).symm.trans x.property)
    change false = x.val i
    cases h : x.val i with
    | false => rfl
    | true =>
      have m : i ∈ headList x.val := List.mem_filter.mpr ⟨List.mem_finRange _, h⟩
      rw [e] at m
      exact (List.not_mem_nil m).elim
  right_inv i := Fin.ext (Nat.lt_one_iff.mp i.isLt).symm

/-- Dropping the first flip partitions the box into the two summands of multichoose.
The sum tag puts that flip back. -/
def splitBox (y b : ℕ) : Box (y+1) (b+1) ≃ (Box y (b+1) ⊕ Box y b) := by
  let Q : Bool → (Fin y → Bool) → Prop
    | false, f => box f = b+1
    | true, f => box f = b
  let e := (Fin.consEquiv (fun _ : Fin (y+1) => Bool)).symm
  refine (partCongr e (Q := fun p => Q p.1 p.2) ?_).trans
    ((partOfProd Q).trans ?_)
  · intro f
    change box f = b+1 ↔ Q (f 0) (fun i => f i.succ)
    unfold box
    rw [List.ofFn_succ, heads]
    cases f 0
    · change (0 + box (fun i : Fin y => f i.succ) = b + 1) ↔ _
      rw [Nat.zero_add]
    · change (1 + box (fun i : Fin y => f i.succ) = b + 1) ↔ _
      rw [Nat.one_add]
      exact Nat.succ_inj
  · exact ⟨fun | ⟨false,x⟩ => .inl x | ⟨true,x⟩ => .inr x,
      fun | .inl x => ⟨false,x⟩ | .inr x => ⟨true,x⟩,
      by rintro ⟨(_|_),_⟩ <;> rfl, by intro s; cases s <;> rfl⟩

/-- A weight-b address with y positions is one cell of entry b. -/
def rowBox : ∀ (y b : ℕ), b ≤ y → Box y b ≃ Fin (multichoose (y-b+1) b)
  | y, 0, _ => by rw [multichoose]; exact zeroBox y
  | 0, b+1, h => False.elim (Nat.not_succ_le_zero b h)
  | y+1, b+1, h => by
    have hb := Nat.le_of_succ_le_succ h
    have left : Box y (b+1) ≃ Fin (multichoose (y-b) (b+1)) := by
      by_cases ht : b+1 ≤ y
      · exact (rowBox y (b+1) ht).trans (finCongr (by rw [show y-(b+1)+1 = y-b by omega]))
      · rw [show y-b = 0 by omega, multichoose]
        have empty (x : Box y (b+1)) : False := ht (x.property ▸ box_le x.val)
        exact ⟨fun x => (empty x).elim, fun i => i.elim0,
          fun x => (empty x).elim, fun i => i.elim0⟩
    rw [Nat.succ_sub_succ, multichoose]
    exact (splitBox y b).trans ((Equiv.sumCongr left (rowBox y b hb)).trans finSumFinEquiv)

/-- Keep the weight as the index and the address within that weight as its cell. -/
def rowAddresses (y : ℕ) : (Fin y → Bool) ≃
    ((i : Fin (multichooseRow y).length) × Fin (multichooseRow y)[i.val]) := by
  have len : (multichooseRow y).length = y+1 := by simp [multichooseRow]
  refine (byWeight y).trans ((sigmaCongrLeft (finCongr len) (fun i => Box y i.val)).symm.trans
    (sigmaCongrRight fun i => ?_))
  change Box y i.val ≃ _
  exact (rowBox y i.val (by have := i.isLt; omega)).trans
    (finCongr (by simp [multichooseRow]))

/-- Flatten the very same fibres and compare their length to the binary address. -/
theorem rowTotal (y : ℕ) : (multichooseRow y).sum = 2 ^ y := by
  let row := multichooseRow y
  let cells := Cells.over id row
  have len : cells.1 = row.sum := by simpa using Cells.over_length id row
  exact len.symm.trans (fin_count (cells.2.symm.trans ((rowAddresses y).symm.trans (marksSegment y))))
end Boxes
end Rosetta
