import Rosetta.Stone
import Rosetta.Built

/-!
# The forms

THIS FILE'S ONE JOB IS THE FORMS: their type (`Forms`), and the two values this file makes
with the type's constructor, the stone's (`Stone.forms`) and a built law's (`Built.forms`).
THE FORMS OF A LAW (`Forms`): its words `K` and its slots `V`; for every word its FORM, in
words, slots and allocations (the field `formsAreForms`); and the word that names the budget
(the field `budgetWord`).
The constructor is private to this file (the line `private mk ::` below). The controls of a
package that writes forms of its own are rows of `PLAYBOOK.md`, the block `controls`.
Declares: `Forms`, `Stone.forms`, `Built.forms`.
-/
namespace Rosetta

/-- **THE FORMS OF A LAW**: for every word its form, in the law's own words and slots, and the
word that names the budget -/
structure Forms (K V : Type) where
  private mk ::
  form : K → Tex K V
  budgetWord : K
  formsAreForms : ∀ k : K, (form k).isForm = true

/-- **THE STONE'S FORMS**: the stone's own texts for its three terms (`Stone.form`); the
budget's word is the term `iidEventsTotal` -/
def Stone.forms : Forms Stone.Term Stone.Slot :=
  ⟨Stone.form, .iidEventsTotal, by intro k; cases k <;> rfl⟩

/-- **THE FORMS OF A BUILT LAW**: the produced ones (`Built.form`); the budget's word is the
law's. That each produced form is a form is checked where this is called, by computing it -/
def Built.forms {K : Type} (B : Built K)
    (h : ∀ k : K, (B.form k).isForm = true := by intro k; cases k <;> rfl) : Forms K Empty :=
  ⟨B.form, B.budgetWord, h⟩

end Rosetta
