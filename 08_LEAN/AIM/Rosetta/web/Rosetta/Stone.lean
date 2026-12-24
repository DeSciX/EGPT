import Rosetta.Text

/-!
# The stone's own terms, slots and texts

THE STONE'S TERMS (`Stone.Term`) are the three readings of the entropy id, and THE SLOTS
(`Stone.Slot`) are the stone's own names; `PLAYBOOK.md` lists both, from their docstrings here
(its block `stone`). THE STONE'S TEXT FOR EACH TERM (`Stone.form`) is written once, here; the
forms made of it are `Forms.lean::Stone.forms`. The build stops when a term is no name of the
source's interface (`TermCheck.lean::termCheck`), and when a text meets a clause of
`FormCheck.lean::formCheck` (the clauses are listed in that file's header).
Declares: `Term`, `Slot`, `form`.
-/
namespace Rosetta

namespace Stone
/-- **THE STONE'S TERMS**: the three readings of the entropy id -/
inductive Term : Type
  /-- the total, in units: the flip's two values to the stone's folds -/
  | iidEventsTotal
  /-- the total in flips: the stone's folds times the depth-cost of one flip -/
  | binaryTreeDepth
  /-- the total's prime factors: the sum, over its prime classes, of the factors on each class -/
  | primeFactors
/-- **THE SLOTS OF THE STONE'S FORMS**: the stone's own names -/
inductive Slot : Type
  /-- the additive cost of a count: the cost the member `binaryTreeDepth` is generic in -/
  | binaryTreeDepthOf
  /-- the sum over the total's prime classes -/
  | sumOver
  /-- the factors on a class: an entry of the source's list of that name -/
  | primeFactorsPerClass
open Tex in
/-- **THE STONE'S TEXT FOR EACH TERM**, written once, on the stone, for every lexicon -/
def form : Term → Tex Term Slot
  | .iidEventsTotal => eq (ref .iidEventsTotal) (pow (num .flip) (num .folds))
  | .binaryTreeDepth => eq (ref .binaryTreeDepth) (mul (num .folds) (call .binaryTreeDepthOf (num .flip)))
  | .primeFactors => eq (ref .primeFactors) (call .sumOver (var .primeFactorsPerClass))
end Stone

end Rosetta
