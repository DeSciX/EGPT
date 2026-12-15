import Rosetta.Forms

/-!
# The scripts

A SCRIPT (`Script`) is a VOCABULARY for the forms of one law (`Forms.lean::Forms`), which are in
its type: a symbol for every word and a name for every slot. For each word it says one thing
(`Said`; its cases are listed, from their docstrings here, in `GUIDE.md`, "The cases"), and
`Script.isTyped` reads which. A LEXICON is a `Script` of a `Forms`.
TRANSLATION (`Script.translate`): two scripts' texts for one word of the law.
PRINTING is a function of a script: `Script.say` prints a script's text for a word at a budget
of `f` folds.
Declares: `Said`, `Script`, `text`, `isTyped`, `owed`, `say`, `translate`.
-/
namespace Rosetta

/-- **HOW A SCRIPT SAYS A WORD** -/
inductive Said (K V : Type) : Type
  /-- produced from the law's form in the script's vocabulary: the exact text -/
  | produced
  /-- a hand-written text, typed, for which nothing is claimed -/
  | typed (a : Tex K V)

/-- **A SCRIPT**: a vocabulary for the forms of one law. Its name, its symbol for every word, its
name for every slot, and how it says each word -/
structure Script {K V : Type} (L : Forms K V) where
  name : String
  symbol : K → String
  slot : V → String
  says : K → Said K V

namespace Script
variable {K V : Type} {L : Forms K V}
/-- a script's text for a word: the law's form when produced, its own text otherwise -/
def text (S : Script L) (k : K) : Tex K V :=
  match S.says k with
  | .produced => L.form k
  | .typed a => a
/-- is the script's text for the word typed by hand with nothing claimed for it? -/
def isTyped (S : Script L) (k : K) : Bool :=
  match S.says k with
  | .typed _ => true
  | .produced => false
/-- the constants a script's text for a word has not allocated -/
def owed (S : Script L) (k : K) : List String := (S.text k).owes
/-- a script's text for a word, printed at a budget of `t` folds -/
def say (S : Script L) (t : ℕ) (k : K) : String := (S.text k).render S.symbol S.slot t
/-- **TRANSLATION**: two scripts' texts for one word of the law. The law is one, in the type -/
def translate (A B : Script L) (k : K) : Tex K V × Tex K V := (A.text k, B.text k)
end Script

end Rosetta
