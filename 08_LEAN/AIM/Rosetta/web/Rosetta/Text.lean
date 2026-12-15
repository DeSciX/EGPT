import Rosetta.Foundation.ShortestCode

/-!
# The text of a formula

AN ALLOCATION (`Alloc`) is a whole number a text may print: a numeral is an allocation, and
`Alloc.count` reads it at the budget's folds. THE TEXT (`Tex`) is the shapes of a formula over a
law's words and slots. The cases of both types are listed, from their docstrings here, in
`GUIDE.md`, "The cases". A text is a label: data (`Tex` is an inductive type).
Declares: `Alloc`, `Alloc.count`, `Tex`, `render`, `isForm`, `owes`.
-/
namespace Rosetta

/-- **AN ALLOCATION**: a whole number a text may print, drawn from the stone's inputs -/
inductive Alloc : Type
  /-- one cell: the total at no folds -/
  | unit
  /-- the two values of one flip: the total at one fold -/
  | flip
  /-- the budget's folds -/
  | folds

/-- an allocation's count, at a budget of `f` folds. One cell and the flip's two values are the
total at no folds and at one fold, as the member `iidEventsTotal` writes the total
(`ShortestCode.allAddr`) -/
def Alloc.count (f : ℕ) : Alloc → ℕ
  | .unit => (ShortestCode.allAddr 0).length
  | .flip => (ShortestCode.allAddr 1).length
  | .folds => f

/-- **TEXT**: the shapes of a formula over the words `K` and the slots `V` of a law. A label -/
inductive Tex (K V : Type) : Type
  /-- a word of the law: it prints as the script's symbol for it -/
  | ref (k : K)
  /-- a slot of the law's form: it prints as the script's name for it -/
  | var (v : V)
  /-- a slot applied to a text -/
  | call (v : V) (a : Tex K V)
  /-- a numeral: an allocation, read at the budget's folds -/
  | num (a : Alloc)
  /-- a free name, for hand-written text: `Tex.isForm` is false of it -/
  | sym (s : String)
  /-- a constant written and not allocated, for hand-written text: `Tex.isForm` is false of it,
  and `Tex.owes` reads it back -/
  | owed (s : String)
  /-- a product -/
  | mul (a b : Tex K V)
  /-- a quotient -/
  | div (a b : Tex K V)
  /-- a power -/
  | pow (a b : Tex K V)
  /-- a difference -/
  | sub (a b : Tex K V)
  /-- an equation -/
  | eq (a b : Tex K V)

namespace Tex
variable {K V : Type}
/-- print a text, with a script's symbols for the words and names for the slots, at a budget of
`t` folds -/
def render (symbol : K → String) (slot : V → String) (t : ℕ) : Tex K V → String
  | .ref k => symbol k
  | .var v => slot v
  | .call v a => slot v ++ "(" ++ a.render symbol slot t ++ ")"
  | .num a => toString (a.count t)
  | .sym s => s
  | .owed s => s
  | .mul a b => a.render symbol slot t ++ " " ++ b.render symbol slot t
  | .div a b => "(" ++ a.render symbol slot t ++ ")/(" ++ b.render symbol slot t ++ ")"
  | .pow a b => a.render symbol slot t ++ "^{" ++ b.render symbol slot t ++ "}"
  | .sub a b => "(" ++ a.render symbol slot t ++ " − " ++ b.render symbol slot t ++ ")"
  | .eq a b => a.render symbol slot t ++ " = " ++ b.render symbol slot t

/-- is the text built only from the law's words, its slots, allocations and shapes? False of a
free name and of a constant owed -/
def isForm : Tex K V → Bool
  | .ref _ => true
  | .var _ => true
  | .call _ a => a.isForm
  | .num _ => true
  | .sym _ => false
  | .owed _ => false
  | .mul a b => a.isForm && b.isForm
  | .div a b => a.isForm && b.isForm
  | .pow a b => a.isForm && b.isForm
  | .sub a b => a.isForm && b.isForm
  | .eq a b => a.isForm && b.isForm

/-- the constants a text writes and has not allocated, in the order written -/
def owes : Tex K V → List String
  | .ref _ => []
  | .var _ => []
  | .call _ a => a.owes
  | .num _ => []
  | .sym _ => []
  | .owed s => [s]
  | .mul a b => a.owes ++ b.owes
  | .div a b => a.owes ++ b.owes
  | .pow a b => a.owes ++ b.owes
  | .sub a b => a.owes ++ b.owes
  | .eq a b => a.owes ++ b.owes

end Tex

end Rosetta
