import Rosetta.Foundation.Objects
import Rosetta.Text

/-!
# A law declared by its constructions

A BUILT LAW (`Built`): the words, the object of each (`Foundation/Objects.lean::Obj`, written
from the flip by the join), and the word that is the budget.
THE FORM OF A WORD IS PRODUCED (`Built.form`) from the one place a join's shape is written
(`Built.familyShape`, `Built.dimShape`): a part that is a word prints as that word. The forms
made of it are `Forms.lean::Built.forms`, with no slot (`Forms K Empty`).
Declares: `Built`, `name`, `part`, `shape`, `familyShape`, `dimShape`, `form`.
-/
namespace Rosetta

/-- **A LAW DECLARED BY ITS CONSTRUCTIONS**: its words, the object of each, and the word that is
the budget itself -/
structure Built (K : Type) where
  words : List K
  obj : K → Obj
  budgetWord : K
  budgetIsBudget : obj budgetWord = .budget := by rfl

namespace Built
variable {K : Type}

/-- the word of an object, when the law has one for it -/
def name (B : Built K) (o : Obj) : Option K := B.words.find? fun w => B.obj w == o
/-- a part's text: its word when the law has one for it, the text given otherwise -/
def part (B : Built K) (o : Obj) (own : Tex K Empty) : Tex K Empty := (B.name o).elim own .ref

mutual
/-- an object's own shape: the flip prints as its two values, a join as its family's shape -/
def shape (B : Built K) : Obj → Tex K Empty
  | .flip => .num .flip
  | .join family => B.familyShape family
/-- **THE SHAPE OF A JOIN**, written once: two objects side by side are their product; an object
along a dimension is that object to the dimension -/
def familyShape (B : Built K) : Family → Tex K Empty
  | .pair a b => .mul (B.part a (B.shape a)) (B.part b (B.shape b))
  | .along d a => .pow (B.part a (B.shape a)) (B.dimShape d)
/-- a dimension's shape: the budget's folds, allocated; or the object whose things it runs over -/
def dimShape (B : Built K) : Dim → Tex K Empty
  | .folds => .num .folds
  | .things b => B.part b (B.shape b)
end

/-- **THE FORM OF A WORD IS PRODUCED** from the word's object: the word is its object's shape -/
def form (B : Built K) (k : K) : Tex K Empty := .eq (.ref k) (B.shape (B.obj k))

end Built
end Rosetta
