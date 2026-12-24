import Rosetta

/-!
# Sample: whole-number RH, the stone's own statement

WHAT THIS SAMPLE SHOWS, by the steps of the playbook (`Lean/AIM/Rosetta/PLAYBOOK.md`, "Form the stone;
write no other code"): step 1, one budget (`WholeNumbers C t`); step 2, each word aligned to a term
of the stone (`wholeNumbers`); step 3, every word produced; step 4, nothing proved twice (the
capstone below is one call); step 5, a second lexicon on the same terms (`riemannZeta`). To write
your own: copy this file and change the two lexicons.

Whole-number RH is three members of the source read together at one total (`iidEventsTotal`)
(`RosettaSamples/WholeNumberRH.lean::law`, `../Rosetta/Rosetta/Source.lean::Source.Member.stmt`):
the one rate (`binaryTreeDepth`), the distribution of the prime factors over the prime classes, one
list, the multichoose's row (`primeFactorsPerClass`), and the covariance of the prime class index and its
complement in the total’s binary tree depth (`primeClassAndFactorCovariance`).
A flip address translates to the prime class and one of the prime factors on that prime class
(`../Rosetta/Rosetta/Foundation/Boxes.lean::rowAddresses`). The distribution is the
multichoose row and sums to the total
(`../Rosetta/Rosetta/Interface.lean::Source.Interface.primeFactorsPerClass_spec`,
`../Rosetta/Rosetta/Interface.lean::Source.Interface.primeFactorsPerClass_units`).
The weight at index `i` is the number of prime factors on that prime class
(`../Rosetta/Rosetta/Foundation/Board.lean::ofRow`). The readings are `i` and its
complement in the total's binary tree depth
(`../Rosetta/Rosetta/Interface.lean::Source.Interface.primeClassAndFactorCovariance`).
The algebra applies to every board
(`../Rosetta/Rosetta/Foundation/Board.lean::covariance_is_minus_variance`).
THE LAW (`law`) is the list of those three members.
THE STATEMENT (`RiemannHypothesisWN`) is the three members' statements at every total
(`Source.Law.MembersStmt`), and its proof (`riemannHypothesisWN_proved`) is one call.
THE LEXICON (`wholeNumbers`): a `Script` of the stone's forms (`Stone.forms`). `N` for
`iidEventsTotal`, `b` for `binaryTreeDepth`, `F` for `primeFactors`; `c` for the slot
`binaryTreeDepthOf`, `\sum` for `sumOver`, `f` for `primeFactorsPerClass`. Every term is produced
(its field `says`).
A SECOND LEXICON (`riemannZeta`): the same three terms in the zeta function's symbols, with its
class and its one object (`riemannZetaStone`). Its symbols `\mathcal{F}` and `\kappa`, for the
total's prime factors and for the factors on a class, are this sample's own choice.
The Riemann hypothesis as Lean's mathematics library states it is another statement; this file
imports `Rosetta` (its first line).
-/
namespace RosettaSamples.WholeNumberRH
open Rosetta Rosetta.Stone Rosetta.Source

/-- **WHOLE-NUMBER RH, AS A LAW**: the members it draws, `binaryTreeDepth`, `primeFactorsPerClass`,
`primeClassAndFactorCovariance` -/
def law : Source.Law where
  members := [.binaryTreeDepth, .primeFactorsPerClass, .primeClassAndFactorCovariance]

/-- **Whole-number RH.** At every total, the statements of the law's three members, together
(`Source.Law.MembersStmt`), each read at the total's folds. `binaryTreeDepth`: the total's folds, and
a cost that adds on products reads the total as its `binaryTreeDepth` times one flip's.
`primeFactorsPerClass`: the list of the prime factors on the prime classes is the multichoose's
row and its sum is the total.
`primeClassAndFactorCovariance`: the covariance of the prime class index `i` and
the total's binary tree depth minus `i` is minus the variance of `i`, cleared of denominators
(`../Rosetta/Rosetta/Interface.lean::Source.Interface.primeClassAndFactorCovariance`) -/
def RiemannHypothesisWN : Prop := ∀ t : ℕ, law.MembersStmt t

/-- **THE STATEMENT'S LEXICON**: the symbols whole-number RH is read in. `N` for the term
`iidEventsTotal`, `b` for `binaryTreeDepth`, `F` for `primeFactors`; `c` for the slot
`binaryTreeDepthOf`, `\sum` for `sumOver`, `f` for `primeFactorsPerClass`. Every term is produced -/
def wholeNumbers : Script Stone.forms where
  name := "Whole-number RH"
  symbol
    | .iidEventsTotal => "N" | .binaryTreeDepth => "b" | .primeFactors => "F"
  slot
    | .binaryTreeDepthOf => "c" | .sumOver => "\\sum" | .primeFactorsPerClass => "f"
  says _ := .produced

/-- **THE STATEMENT'S STONE, DERIVED FROM THE STONE**: the class binds the script to
`wholeNumbers`. An object is the source at `C * t` folds (the dimensions `C`, the folds `t`) -/
structure WholeNumbers (C t : ℕ) : Prop extends RosettaStone wholeNumbers C t
/-- the statement's stone at the dimensions `C` and the folds `t` -/
theorem wholeNumbersStone (C t : ℕ) : WholeNumbers C t := {}

/-- **THE ZETA FUNCTION'S LEXICON**: the same three terms in the textbook's symbols for the Riemann
zeta function. `N` for the term `iidEventsTotal`, `\\log N` for `binaryTreeDepth`, `\\mathcal{F}`
for `primeFactors`; `\\log` for the slot `binaryTreeDepthOf`, `\\sum` for `sumOver`, `\\kappa` for
`primeFactorsPerClass`. `\\mathcal{F}` and `\\kappa` are this sample's own choice. Every term is
produced -/
def riemannZeta : Script Stone.forms where
  name := "The Riemann zeta function"
  symbol
    | .iidEventsTotal => "N" | .binaryTreeDepth => "\\log N" | .primeFactors => "\\mathcal{F}"
  slot
    | .binaryTreeDepthOf => "\\log" | .sumOver => "\\sum" | .primeFactorsPerClass => "\\kappa"
  says _ := .produced

/-- **THE ZETA FUNCTION'S STONE, DERIVED FROM THE STONE**: the class binds the script to
`riemannZeta`. An object is the source at `C * t` folds (the dimensions `C`, the folds `t`) -/
structure RiemannZeta (C t : ℕ) : Prop extends RosettaStone riemannZeta C t
/-- the zeta function's stone at the dimensions `C` and the folds `t` -/
theorem riemannZetaStone (C t : ℕ) : RiemannZeta C t := {}
/-- **Whole-number RH is proved**: at every total, by the source at that total -/
theorem riemannHypothesisWN_proved : RiemannHypothesisWN :=
  fun t => @Source.Law.membersHold law t {}

end RosettaSamples.WholeNumberRH
