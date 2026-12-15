import Rosetta.Foundation.Ladder

/-!
# The objects written from the flip, and the kinds of number as objects

AN OBJECT (`Obj`), A FAMILY of objects (`Family`) and A DIMENSION a family runs along (`Dim`)
are declared together; the cases of the three types are listed, from their docstrings here, in
`GUIDE.md`, "The cases".
THE OBJECT AT A BUDGET OF `f` FOLDS is a space of the ladder (`Obj.space`), computed by the
ladder's joins; its folds are the space's own scale (`Space.scale`).
EACH KIND OF NUMBER (`NumberKind`) is an object (`Obj.ofKind`), and the kind's space at `t` folds
is that object's space, `(Obj.ofKind k).space t`: the one writing. The folds of four kinds, from
the folds of the counts, are `scaleOfKind`.
Declares: `NumberKind`, `Obj`, `Family`, `Dim`, `Obj.space`, `Family.space`, `Dim.over`,
`Obj.budget`, `Obj.ofKind`, `scaleOfKind`.
-/

namespace Rosetta

/-- THE KINDS OF NUMBER of the hierarchy, each read at a number of folds -/
inductive NumberKind : Type
  /-- a count -/
  | nat
  /-- a signed count -/
  | int
  /-- a ratio -/
  | rat
  /-- a level-one stream -/
  | real
  /-- the top form -/
  | complex

mutual
/-- **AN OBJECT, AS ITS AUTHOR WRITES IT** -/
inductive Obj : Type
  /-- one flip: the row of one fold -/
  | flip
  /-- THE JOIN of a family of objects -/
  | join (family : Family)
/-- **A FAMILY OF OBJECTS** -/
inductive Family : Type
  /-- two objects side by side -/
  | pair (a b : Obj)
  /-- one object `a` along a dimension `d`: a copy of `a` at each place of `d` -/
  | along (d : Dim) (a : Obj)
/-- **A DIMENSION** a family runs along -/
inductive Dim : Type
  /-- the budget's folds: one place for each fold -/
  | folds
  /-- the things of another object `b`: one place for each thing of `b` -/
  | things (b : Obj)
end

deriving instance DecidableEq for Obj, Family, Dim

mutual
/-- **THE OBJECT AT A BUDGET OF `f` FOLDS**: the flip is the row of one fold; a join is its
family's space. The author does not write this -/
def Obj.space (f : ℕ) : Obj → Space
  | .flip => .row 1
  | .join family => family.space f
/-- the join of a family: a pair is `Space.prod`; an object along a dimension is the dimension's
join over the object's space -/
def Family.space (f : ℕ) : Family → Space
  | .pair a b => .prod (a.space f) (b.space f)
  | .along d a => d.over f (a.space f)
/-- a dimension's join over a space: along the folds, `Space.pow` at the budget's folds; along
the things of an object, `Space.level` over that object's space -/
def Dim.over (f : ℕ) : Dim → Space → Space
  | .folds => .pow f
  | .things b => .level (b.space f)
end

/-- **THE BUDGET**: the flip, along the budget's folds -/
def Obj.budget : Obj := .join (.along .folds .flip)

/-- **EACH KIND OF NUMBER, AS AN OBJECT WRITTEN FROM THE FLIP**. A count: the budget. A signed
count: a count beside one flip. A ratio: two signed counts side by side. A level-one stream: a
flip at each thing of the count. The top form: a count beside a level-one stream -/
def Obj.ofKind : NumberKind → Obj
  | .nat => .budget
  | .int => .join (.pair .budget .flip)
  | .rat => .join (.pair (.join (.pair .budget .flip)) (.join (.pair .budget .flip)))
  | .real => .join (.along (.things .budget) .flip)
  | .complex => .join (.pair .budget (.join (.along (.things .budget) .flip)))

/-- the folds of four kinds' objects at `t` folds, from the folds `t` of the counts: a signed
count one fold more; a ratio a signed count twice; a level-one stream a fold at every count; the
top form a count's folds and a stream's (`Nat.mul_one`: one flip is one fold) -/
theorem scaleOfKind (t : ℕ) :
    ((Obj.ofKind .int).space t).scale = t + 1
      ∧ ((Obj.ofKind .rat).space t).scale = (t + 1) + (t + 1)
      ∧ ((Obj.ofKind .real).space t).scale = 2 ^ t
      ∧ ((Obj.ofKind .complex).space t).scale = t + 2 ^ t := by
  show t * 1 + 1 = t + 1 ∧ (t * 1 + 1) + (t * 1 + 1) = (t + 1) + (t + 1)
    ∧ 2 ^ (t * 1) * 1 = 2 ^ t ∧ t * 1 + 2 ^ (t * 1) * 1 = t + 2 ^ t
  rw [Nat.mul_one, Nat.mul_one]
  exact ⟨rfl, rfl, rfl, rfl⟩

end Rosetta
