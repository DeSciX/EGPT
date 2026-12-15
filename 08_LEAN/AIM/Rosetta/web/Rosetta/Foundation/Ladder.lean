import Rosetta.Foundation.Basics

/-!
# The ladder

A packed row of `n` folds is `Segment n`, `2^n` cells. Two rows side by side are the row of the
folds added (`prodSegment`); `d` dimensions of a row multiply its folds (`powSegment`); a mark on
every one of `m` cells is a cell of the row of `m` folds (`marksSegment`). A space of the ladder
is built from these joins, its scale is its folds, every space is the row of its scale
(`Space.toSegment`), and two spaces of one scale correspond cell for cell. A map of every row to
itself that respects the halving at every fold moves no cell. By induction, written by hand.
Declares: `Segment`, `twoSegments`, `prodSegment`, `emptyArrow`, `marksSegment`,
`marksSegment_nonempty`, `halveSegment`, `powSegment`, `Space`, `scale`, `Carrier`, `arrowRight`,
`arrowLeft`, `arrowCurry`, `toSegment`, `sameEntropyEquiv`, `infoTransportIsIdentity`,
`onlyEquivRespectingFolds`.
-/

namespace Rosetta

/-! ## Segments, by induction -/

/-- A SEGMENT of `n` flips: a packed row of `2^n` cells -/
abbrev Segment (n : ℕ) : Type := Fin (2 ^ n)

/-- TWO SEGMENTS ARE THE SEGMENT ONE FLIP ON -/
def twoSegments (n : ℕ) : Segment n ⊕ Segment n ≃ Segment (n + 1) :=
  finSumFinEquiv.trans (finCongr (by rw [Nat.pow_succ]; omega))

/-- A ROW OF ROWS IS A ROW: the product of two segments is the segment of the flips added. The
cell at row `a`, column `b` is cell `a × 2^n + b` -/
def prodSegment (m n : ℕ) : Segment m × Segment n ≃ Segment (m + n) :=
  finProdFinEquiv.trans (finCongr (Nat.pow_add 2 m n).symm)

/-! ## A mark on every cell; a new dimension multiplies the folds -/

/-- no cells: one marking, one arrangement -/
def emptyArrow (α : Type) : (Fin 0 → α) ≃ Segment 0 where
  toFun _ := ⟨0, Nat.two_pow_pos 0⟩
  invFun _ := fun i => i.elim0
  left_inv f := by
    funext i
    exact i.elim0
  right_inv x := Fin.ext (Nat.lt_one_iff.mp x.2).symm

/-- **A MARK ON EVERY ONE OF `m` CELLS IS A CELL OF THE ROW OF `m` FOLDS**: a cell's address is the
list of its halvings. By induction: one more cell is one more fold -/
def marksSegment : ∀ m : ℕ, (Fin m → Bool) ≃ Segment m
  | 0 => emptyArrow Bool
  | m + 1 =>
    (Fin.consEquiv (fun _ : Fin (m + 1) => Bool)).symm.trans
      ((Equiv.prodCongr (Equiv.refl Bool) (marksSegment m)).trans
        ((Equiv.boolProdEquivSum (Segment m)).trans (twoSegments m)))

/-- the lists of `m` flips and the cells of the row of `m` folds correspond, one for one
(`marksSegment`) -/
theorem marksSegment_nonempty (m : ℕ) : Nonempty ((Fin m → Bool) ≃ Fin (2 ^ m)) := ⟨marksSegment m⟩

/-- ONE MORE FOLD IS ONE MORE CARRY -/
def halveSegment (n : ℕ) : Segment (n + 1) ≃ Segment n × Bool :=
  (twoSegments n).symm.trans
    ((Equiv.boolProdEquivSum (Segment n)).symm.trans (Equiv.prodComm Bool (Segment n)))

/-- **A NEW DIMENSION ADDS FOLDS**: `d` dimensions of the row of `n` folds are the row of `d × n`
folds. By induction on `d` from `prodSegment` -/
def powSegment : ∀ d n : ℕ, (Fin d → Segment n) ≃ Segment (d * n)
  | 0, n => (emptyArrow (Segment n)).trans (finCongr (by rw [Nat.zero_mul]))
  | d + 1, n =>
    (Fin.consEquiv (fun _ : Fin (d + 1) => Segment n)).symm.trans
      ((Equiv.prodCongr (Equiv.refl (Segment n)) (powSegment d n)).trans
        ((prodSegment n (d * n)).trans (finCongr (by rw [Nat.succ_mul, Nat.add_comm]))))

/-! ## The spaces of the ladder, their scale, and the Equiv that the scale pins -/

/-- **A SPACE OF THE LADDER**: a packed row, or a join of spaces -/
inductive Space : Type
  /-- the packed row of `n` folds -/
  | row (n : ℕ)
  /-- two spaces side by side: the folds add -/
  | prod (a b : Space)
  /-- `d` dimensions of a space: the folds multiply by `d` -/
  | pow (d : ℕ) (a : Space)
  /-- a thing of `a` at every thing of `b`, a new level over `b`: the folds of `a` multiply by
  the things of `b` -/
  | level (b a : Space)

namespace Space

/-- **THE SCALE** of a space, in folds: side by side the folds add, `d` dimensions multiply them,
and a new level over `b` multiplies them by the things of `b` -/
def scale : Space → ℕ
  | row n => n
  | prod a b => a.scale + b.scale
  | pow d a => d * a.scale
  | level b a => 2 ^ b.scale * a.scale

/-- the things of a space -/
def Carrier : Space → Type
  | row n => Segment n
  | prod a b => a.Carrier × b.Carrier
  | pow d a => Fin d → a.Carrier
  | level b a => b.Carrier → a.Carrier

/-- the dimensions of a space, carried by an Equiv of its things; written by hand -/
def arrowRight {α β γ : Type} (e : β ≃ γ) : (α → β) ≃ (α → γ) where
  toFun f := fun i => e (f i)
  invFun g := fun i => e.symm (g i)
  left_inv f := funext fun i => e.symm_apply_apply (f i)
  right_inv g := funext fun i => e.apply_symm_apply (g i)

/-- the marks on a space, carried by an Equiv of its cells; written by hand -/
def arrowLeft {α γ β : Type} (e : α ≃ γ) : (α → β) ≃ (γ → β) where
  toFun f := fun c => f (e.symm c)
  invFun g := fun a => g (e a)
  left_inv f := funext fun a => congrArg f (e.symm_apply_apply a)
  right_inv g := funext fun c => congrArg g (e.apply_symm_apply c)

/-- a mark on a row with a place in it is a table of marks: read one argument at a time -/
def arrowCurry (α β γ : Type) : (α × β → γ) ≃ (α → β → γ) :=
  ⟨fun f a b => f (a, b), fun g p => g p.1 p.2, fun _ => rfl, fun _ => rfl⟩

/-- **EVERY SPACE IS THE ROW OF ITS SCALE**: its things, sent through the folds, are the cells of
the packed row of `scale` folds -/
def toSegment : ∀ s : Space, s.Carrier ≃ Segment s.scale
  | row _ => Equiv.refl _
  | prod a b => (Equiv.prodCongr a.toSegment b.toSegment).trans (prodSegment a.scale b.scale)
  | pow d a => (arrowRight a.toSegment).trans (powSegment d a.scale)
  | level b a =>
    (arrowLeft b.toSegment).trans ((arrowRight a.toSegment).trans (powSegment (2 ^ b.scale) a.scale))

/-- **THE STRONG EQUIV**: two spaces of the same scale are one row, and their things correspond
cell for cell -/
def sameEntropyEquiv (a b : Space) (h : a.scale = b.scale) : a.Carrier ≃ b.Carrier :=
  a.toSegment.trans ((finCongr (congrArg (fun n => 2 ^ n) h)).trans b.toSegment.symm)

/-- the strong Equiv keeps the cell: a thing and its transport sit at the same cell of the row -/
theorem infoTransportIsIdentity (a b : Space) (h : a.scale = b.scale) (x : a.Carrier) :
    (b.toSegment (sameEntropyEquiv a b h x)).1 = (a.toSegment x).1 := by
  show (b.toSegment (b.toSegment.symm (finCongr (congrArg (fun n => 2 ^ n) h) (a.toSegment x)))).1
    = (a.toSegment x).1
  rw [Equiv.apply_symm_apply]
  rfl

/-- **THE STRONG EQUIV IS THE ONLY ONE THAT RESPECTS THE FOLDS**: a map of every row to itself
that sends each half to the matching half, with the same carry, at every fold, moves no cell -/
theorem onlyEquivRespectingFolds (e : ∀ n : ℕ, Segment n → Segment n)
    (h : ∀ n (x : Segment (n + 1)),
      halveSegment n (e (n + 1) x) = (e n (halveSegment n x).1, (halveSegment n x).2)) :
    ∀ n (x : Segment n), e n x = x
  | 0, x => Fin.ext (by
      have h1 := (e 0 x).2
      have h2 := x.2
      simp only [Nat.pow_zero] at h1 h2
      omega)
  | n + 1, x => (halveSegment n).injective (by
      rw [h n x, onlyEquivRespectingFolds e h n])

end Space
end Rosetta
