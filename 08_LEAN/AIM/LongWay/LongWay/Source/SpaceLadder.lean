-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Further.FieldConstructible

/-!
# The ladder: a packed segment, two of them, its square, and the square again

The number hierarchy read as space, each rung an Equiv, by induction on finite segments.

* A SEGMENT of `n` flips is a packed row of `2^n` cells (`Segment n`).
* THE LINE IS TWO HALF LINES: two segments of `n` flips are the segment of `n + 1` flips
  (`twoSegments`); on the entropy numbers, `lineEquivTwoHalves : EntropyInt ≃ EntropyNat ⊕
  EntropyNat` (the sign picks the copy).
* A ROW OF ROWS IS A ROW (`prodSegment : Segment m × Segment n ≃ Segment (m + n)`). THE PLANE IS
  THE SQUARE OF A SEGMENT, the segment of twice the flips (`squareSegment`); THE CUBE IS THE
  SEGMENT CUBED, the segment of three times the flips (`cubeSegment`). Each is one row again, so
  the step repeats: by induction, the square taken `k` times is the segment of `2^k × n` flips
  (`Sq`, `sqSegment`).
* A NEW LEVEL TURNS CELLS INTO FOLDS: a mark on every one of `m` cells is a cell of the row of `m`
  folds (`marksSegment`), so a mark on every cell of the row of `n` folds is a cell of the row of
  `2^n` folds (`levelSegment`); one more fold is one more carry (`halveSegment`).
* A NEW DIMENSION ADDS FOLDS: `d` directions of the row of `n` folds are the row of `d × n` folds
  (`powSegment`).
* A BIT STREAM IS A COHERENT FAMILY OF MARKED ROWS (`onSegment`,
  `coherent_add`, `streamEquivSegments`).
* THE WINDOW on the entropy numbers is the line squared (`Window := EntropyInt × EntropyInt`).
* DIMENSIONS: the cells of the grid in one, two and three dimensions are the line, the window and
  the line cubed (`cellsOne`, `cellsTwo`, `cellsThree`); a mark on every cell, in each dimension,
  is a number of level one (`marksOne`, `marksTwo`, `marksThree`).
* THE NEXT LEVEL is a mark on every object of the level below (`next_level`, by `rfl`).

Every map is written from the library's Equivs. No statement here uses `Classical.choice`; no
statement about cardinals is made.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace SpaceLadder

open FieldConstructible

/-! ## Segments, by induction -/

/-- A SEGMENT of `n` flips: a packed row of `2^n` cells -/
abbrev Segment (n : ℕ) : Type := Fin (2 ^ n)

/-- TWO SEGMENTS ARE THE SEGMENT ONE FLIP ON -/
def twoSegments (n : ℕ) : Segment n ⊕ Segment n ≃ Segment (n + 1) :=
  finSumFinEquiv.trans (finCongr (by rw [Nat.pow_succ]; omega))

/-- A ROW OF ROWS IS A ROW: the product of two segments is the segment of the flips added. The
cell at row `a`, column `b` is cell `a × 2^n + b` -/
def prodSegment (m n : ℕ) : Segment m × Segment n ≃ Segment (m + n) where
  toFun p := ⟨p.1.1 * 2 ^ n + p.2.1, by
    have h1 := p.1.2
    have h2 := p.2.2
    rw [Nat.pow_add]
    calc p.1.1 * 2 ^ n + p.2.1 < p.1.1 * 2 ^ n + 2 ^ n := Nat.add_lt_add_left h2 _
      _ = (p.1.1 + 1) * 2 ^ n := (Nat.succ_mul _ _).symm
      _ ≤ 2 ^ m * 2 ^ n := Nat.mul_le_mul_right _ h1⟩
  invFun x := (⟨x.1 / 2 ^ n, by
      exact Nat.lt_of_not_le (fun hle => Nat.lt_irrefl _
        (Nat.lt_of_lt_of_le (Nat.lt_of_lt_of_eq x.2 (Nat.pow_add 2 m n))
          (Nat.le_trans (Nat.mul_le_mul_right _ hle) (Nat.div_mul_le_self _ _))))⟩,
    ⟨x.1 % 2 ^ n, Nat.mod_lt _ (Nat.two_pow_pos n)⟩)
  left_inv p := by
    obtain ⟨⟨a, ha⟩, ⟨b, hb⟩⟩ := p
    apply Prod.ext <;> apply Fin.ext
    · show (a * 2 ^ n + b) / 2 ^ n = a
      rw [Nat.add_comm, Nat.add_mul_div_right _ _ (Nat.two_pow_pos n), Nat.div_eq_of_lt hb,
        Nat.zero_add]
    · show (a * 2 ^ n + b) % 2 ^ n = b
      rw [Nat.add_comm, Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt hb]
  right_inv x := Fin.ext (Nat.div_add_mod' x.1 (2 ^ n))

/-- **THE PLANE IS THE SQUARE OF A SEGMENT, AND IT IS THE SEGMENT OF TWICE THE FLIPS** -/
def squareSegment (n : ℕ) : Segment n × Segment n ≃ Segment (n + n) := prodSegment n n

/-- **THE CUBE IS THE SEGMENT CUBED, AND IT IS THE SEGMENT OF THREE TIMES THE FLIPS** -/
def cubeSegment (n : ℕ) : Segment n × Segment n × Segment n ≃ Segment (n + (n + n)) :=
  (Equiv.prodCongr (Equiv.refl (Segment n)) (squareSegment n)).trans (prodSegment n (n + n))

/-- the square taken `k` times -/
def Sq : ℕ → Type → Type
  | 0, α => α
  | k + 1, α => Sq k α × Sq k α

/-- **BY INDUCTION: the square of a segment, taken `k` times, is the segment of `2^k × n` flips** -/
def sqSegment : ∀ k n : ℕ, Sq k (Segment n) ≃ Segment (2 ^ k * n)
  | 0, n => finCongr (by rw [Nat.pow_zero, Nat.one_mul])
  | k + 1, n =>
    (Equiv.prodCongr (sqSegment k n) (sqSegment k n)).trans
      ((squareSegment (2 ^ k * n)).trans
        (finCongr (by rw [Nat.pow_succ, Nat.mul_assoc, Nat.two_mul, Nat.mul_add])))

/-! ## A new level turns cells into folds; a new dimension adds folds -/

/-- no cells: one marking, one arrangement -/
def emptyArrow (α : Type) : (Fin 0 → α) ≃ Segment 0 where
  toFun _ := ⟨0, Nat.two_pow_pos 0⟩
  invFun _ := fun i => i.elim0
  left_inv f := by
    funext i
    exact i.elim0
  right_inv x := Fin.ext (Nat.lt_one_iff.mp x.2).symm

/-- **A MARK ON EVERY ONE OF `m` CELLS IS A CELL OF THE ROW OF `m` FOLDS**: a cell's address is its
record of halvings. By induction: one more cell is one more fold -/
def marksSegment : ∀ m : ℕ, (Fin m → Bool) ≃ Segment m
  | 0 => emptyArrow Bool
  | m + 1 =>
    (Fin.consEquiv (fun _ : Fin (m + 1) => Bool)).symm.trans
      ((Equiv.prodCongr (Equiv.refl Bool) (marksSegment m)).trans
        ((Equiv.boolProdEquivSum (Segment m)).trans (twoSegments m)))

/-- **A NEW LEVEL TURNS CELLS INTO FOLDS**: a mark on every cell of the row of `n` folds is a cell
of the row of `2^n` folds -/
def levelSegment (n : ℕ) : (Segment n → Bool) ≃ Segment (2 ^ n) := marksSegment (2 ^ n)

/-- ONE MORE FOLD IS ONE MORE CARRY -/
def halveSegment (n : ℕ) : Segment (n + 1) ≃ Segment n × Bool :=
  (twoSegments n).symm.trans
    ((Equiv.boolProdEquivSum (Segment n)).symm.trans (Equiv.prodComm Bool (Segment n)))

/-- **A NEW DIMENSION ADDS FOLDS**: `d` directions of the row of `n` folds are the row of `d × n`
folds. By induction on `d` from `prodSegment` -/
def powSegment : ∀ d n : ℕ, (Fin d → Segment n) ≃ Segment (d * n)
  | 0, n => (emptyArrow (Segment n)).trans (finCongr (by rw [Nat.zero_mul]))
  | d + 1, n =>
    (Fin.consEquiv (fun _ : Fin (d + 1) => Segment n)).symm.trans
      ((Equiv.prodCongr (Equiv.refl (Segment n)) (powSegment d n)).trans
        ((prodSegment n (d * n)).trans (finCongr (by rw [Nat.succ_mul, Nat.add_comm]))))

/-! ## A bit stream is a coherent family of marked rows -/

/-- the row of `n` folds is the first half of the row of `n + 1` folds -/
def firstHalf (n : ℕ) (i : Segment n) : Segment (n + 1) :=
  ⟨i.1, Nat.lt_of_lt_of_le i.2 (Nat.pow_le_pow_right (by decide) (Nat.le_succ n))⟩

/-- a stream marks the row of `n` folds: its first `2^n` counts -/
def onSegment (x : EntropyReal) (n : ℕ) : Segment n → Bool := fun i => x (EntropyNat.ofNat i.1)

/-- the marking of the longer row agrees with the shorter one on its first half -/
theorem onSegment_coherent (x : EntropyReal) (n : ℕ) (i : Segment n) :
    onSegment x (n + 1) (firstHalf n i) = onSegment x n i := rfl

/-- a coherent family agrees at a cell on a row and on the row `k` folds longer -/
theorem coherent_add {f : ∀ n : ℕ, Segment n → Bool}
    (hf : ∀ n (i : Segment n), f (n + 1) (firstHalf n i) = f n i) :
    ∀ (k n : ℕ) (x : Segment n) (y : Segment (n + k)), y.1 = x.1 → f (n + k) y = f n x
  | 0, n, x, y, h => by
    have e : y = x := Fin.ext h
    rw [e]
    rfl
  | k + 1, n, x, y, h => by
    let z : Segment (n + k) :=
      ⟨x.1, Nat.lt_of_lt_of_le x.2 (Nat.pow_le_pow_right (by decide) (Nat.le_add_right n k))⟩
    have e : y = firstHalf (n + k) z := Fin.ext h
    rw [e]
    exact (hf (n + k) z).trans (coherent_add hf k n x z rfl)

/-- the same, with the longer row named -/
theorem coherent_eq {f : ∀ n : ℕ, Segment n → Bool}
    (hf : ∀ n (i : Segment n), f (n + 1) (firstHalf n i) = f n i) {a b k : ℕ} (hab : b = a + k)
    (x : Segment a) (y : Segment b) (h : y.1 = x.1) : f b y = f a x := by
  subst hab
  exact coherent_add hf k a x y h

/-- **A BIT STREAM IS A COHERENT FAMILY OF MARKED ROWS**: the stream is its markings of the rows
it has paid for, each longer row agreeing with the shorter -/
def streamEquivSegments : EntropyReal ≃ {f : ∀ n : ℕ, Segment n → Bool //
      ∀ n (i : Segment n), f (n + 1) (firstHalf n i) = f n i} where
  toFun x := ⟨onSegment x, onSegment_coherent x⟩
  invFun f := fun e => f.1 (EntropyNat.toNat e) ⟨EntropyNat.toNat e, Nat.lt_two_pow_self⟩
  left_inv x := by
    funext e
    show x (EntropyNat.ofNat (EntropyNat.toNat e)) = x e
    rw [EntropyNat.toNat_ofNat]
  right_inv f := by
    apply Subtype.ext
    funext n i
    show f.1 (EntropyNat.toNat (EntropyNat.ofNat i.1))
      ⟨EntropyNat.toNat (EntropyNat.ofNat i.1), Nat.lt_two_pow_self⟩ = f.1 n i
    have key : ∀ (j : ℕ) (hj : j = i.1),
        f.1 j ⟨j, Nat.lt_two_pow_self⟩ = f.1 n i := by
      intro j hj
      subst hj
      rcases Nat.le_total n i.1 with h | h
      · obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le h
        exact coherent_eq f.2 hk i ⟨i.1, Nat.lt_two_pow_self⟩ rfl
      · obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le h
        exact (coherent_eq f.2 hk ⟨i.1, Nat.lt_two_pow_self⟩ i rfl).symm
    have e := EntropyNat.ofNat_toNat i.1
    exact key _ e

/-! ## The entropy numbers -/


/-- THE LINE IS TWO HALF LINES: the sign picks the copy -/
def lineEquivTwoHalves : EntropyInt ≃ EntropyNat ⊕ EntropyNat where
  toFun x := if (show EntropyNat × Bool from x).2 then Sum.inr (show EntropyNat × Bool from x).1
    else Sum.inl (show EntropyNat × Bool from x).1
  invFun s := match s with
    | Sum.inl n => (show EntropyInt from (n, false))
    | Sum.inr n => (show EntropyInt from (n, true))
  left_inv x := by
    obtain ⟨n, b⟩ := (show EntropyNat × Bool from x)
    cases b <;> rfl
  right_inv s := by
    cases s <;> rfl

/-- the line and the half line, one to one -/
def lineEquivNat : EntropyInt ≃ EntropyNat :=
  entropyIntEquivInt.trans (Equiv.intEquivNat.trans entropyNatEquivNat.symm)

/-- THE WINDOW: the line squared -/
abbrev Window : Type := EntropyInt × EntropyInt

/-- the window and the half line, one to one, by the library's pairing -/
def windowEquivNat : Window ≃ EntropyNat :=
  (Equiv.prodCongr (lineEquivNat.trans entropyNatEquivNat)
    (lineEquivNat.trans entropyNatEquivNat)).trans (pairEquiv.trans entropyNatEquivNat.symm)

/-- A MARK ON EVERY POINT of anything paired one to one with the half line is a number of level
one: precomposition, written by hand -/
def marksEquivLevelOne {α : Type} (e : α ≃ EntropyNat) : (α → Bool) ≃ Nat_L 1 :=
  show (α → Bool) ≃ (EntropyNat → Bool) from
  { toFun := fun f => fun n : EntropyNat => f (e.symm n)
    invFun := fun g => fun a => g (e a)
    left_inv := fun f => by
      funext a
      show f (e.symm (e a)) = f a
      rw [Equiv.symm_apply_apply]
    right_inv := fun g => by
      funext n
      show g (e (e.symm n)) = g n
      rw [Equiv.apply_symm_apply] }

/-- a number of level one is a bit stream, by definition -/
theorem levelOne_is_real : Nat_L 1 = EntropyReal := rfl

/-! ## Dimensions -/

/-- the cells in one dimension are the line -/
def cellsOne : (Fin 1 → EntropyInt) ≃ EntropyInt where
  toFun f := f 0
  invFun x := fun _ => x
  left_inv f := by
    funext i
    have h : i = 0 := Subsingleton.elim i 0
    rw [h]
  right_inv _ := rfl

/-- the cells in two dimensions are the window -/
def cellsTwo : (Fin 2 → EntropyInt) ≃ Window := finTwoArrowEquiv EntropyInt

/-- the cells in three dimensions are the line cubed -/
def cellsThree : (Fin 3 → EntropyInt) ≃ EntropyInt × EntropyInt × EntropyInt :=
  (Fin.consEquiv (fun _ : Fin 3 => EntropyInt)).symm.trans
    (Equiv.prodCongr (Equiv.refl EntropyInt) (finTwoArrowEquiv EntropyInt))

/-- the cells in three dimensions and the half line, one to one -/
def cellsThreeEquivNat : (Fin 3 → EntropyInt) ≃ EntropyNat :=
  cellsThree.trans ((Equiv.prodCongr (Equiv.refl EntropyInt) windowEquivNat).trans
    ((Equiv.prodCongr (lineEquivNat.trans entropyNatEquivNat) entropyNatEquivNat).trans
      (pairEquiv.trans entropyNatEquivNat.symm)))

/-- a mark on every cell of the line is a number of level one -/
def marksOne : ((Fin 1 → EntropyInt) → Bool) ≃ Nat_L 1 :=
  marksEquivLevelOne (cellsOne.trans lineEquivNat)

/-- a mark on every cell of the window is a number of level one -/
def marksTwo : ((Fin 2 → EntropyInt) → Bool) ≃ Nat_L 1 :=
  marksEquivLevelOne (cellsTwo.trans windowEquivNat)

/-- a mark on every cell of the three-dimensional grid is a number of level one -/
def marksThree : ((Fin 3 → EntropyInt) → Bool) ≃ Nat_L 1 :=
  marksEquivLevelOne cellsThreeEquivNat

/-- THE NEXT LEVEL is a mark on every object of the level below, by definition -/
theorem next_level (n : ℕ) : Nat_L (n + 1) = (Nat_L n → Bool) := rfl

/-! ## The spaces of the ladder, their scale, and the Equiv that the scale pins -/

/-- **A SPACE OF THE LADDER**: a packed row, two copies of a space, the product of two spaces, `d`
directions of a space, or a mark on every cell of a space -/
inductive Space : Type
  | row (n : ℕ)
  | two (a : Space)
  | prod (a b : Space)
  | pow (d : ℕ) (a : Space)
  | level (a : Space)

namespace Space

/-- **THE SCALE** of a space, in folds: two copies are one fold more, a product adds, `d`
directions multiply, and a new level turns cells into folds -/
def scale : Space → ℕ
  | row n => n
  | two a => a.scale + 1
  | prod a b => a.scale + b.scale
  | pow d a => d * a.scale
  | level a => 2 ^ a.scale

/-- the things of a space -/
def Carrier : Space → Type
  | row n => Segment n
  | two a => a.Carrier ⊕ a.Carrier
  | prod a b => a.Carrier × b.Carrier
  | pow d a => Fin d → a.Carrier
  | level a => a.Carrier → Bool

/-- the directions of a space, carried by an Equiv of its things; written by hand -/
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

/-- **EVERY SPACE IS THE ROW OF ITS SCALE**: its things, sent through the folds, are the cells of
the packed row of `scale` folds -/
def toSegment : ∀ s : Space, s.Carrier ≃ Segment s.scale
  | row _ => Equiv.refl _
  | two a => (Equiv.sumCongr a.toSegment a.toSegment).trans (twoSegments a.scale)
  | prod a b => (Equiv.prodCongr a.toSegment b.toSegment).trans (prodSegment a.scale b.scale)
  | pow d a => (arrowRight a.toSegment).trans (powSegment d a.scale)
  | level a => (arrowLeft a.toSegment).trans (levelSegment a.scale)

/-- **THE STRONG EQUIV**: two spaces of the same scale are one row, and their things correspond
cell for cell -/
def sameEntropyEquiv (a b : Space) (h : a.scale = b.scale) : a.Carrier ≃ b.Carrier :=
  a.toSegment.trans ((finCongr (congrArg (fun n => 2 ^ n) h)).trans b.toSegment.symm)

/-- the strong Equiv keeps the cell: a thing and its transport sit at the same cell of the row -/
theorem sameEntropyEquiv_cell (a b : Space) (h : a.scale = b.scale) (x : a.Carrier) :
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

end SpaceLadder
end Physics
end InformationTheory
