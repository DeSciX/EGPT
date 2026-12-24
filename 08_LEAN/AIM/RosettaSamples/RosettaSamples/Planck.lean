import Rosetta

/-!
# Sample: Planck's law, two lexicons aligned to the stone's three terms

WHAT THIS SAMPLE SHOWS, by the steps of the playbook (`Lean/AIM/Rosetta/PLAYBOOK.md`, "Form the stone;
write no other code"): step 2, two lexicons on the stone's three terms; step 3, a script that
produces every term (`station`) beside a script whose three lines are still typed (`textbook`),
each typed text and each constant owed listed on `OWED.txt`; step 5, the same terms in plain
words. To write your own: copy this file and change the lexicons.

A lexicon is a `Script` of the stone's forms (`Stone.forms`): it gives each term its word.
THE STATION IS A FORMATTER OF THE STONE (`station`): `temperature` for the term
`iidEventsTotal`, `entropy` for `binaryTreeDepth`, `quanta in the station` for `primeFactors`;
`price` for the slot `binaryTreeDepthOf`, `sum over the bus lines` for `sumOver`, `tickets on a bus
line` for `primeFactorsPerClass`. Every term is PRODUCED (its field `says`).
THE TEXTBOOK'S LEXICON (`textbook`): `T` for `iidEventsTotal`, `S` for `binaryTreeDepth`, `N` for
`primeFactors`; `ln` for `binaryTreeDepthOf`. Its typed lines print neither the slot `sumOver` nor
`primeFactorsPerClass`, and it gives them no name (the empty string). Its three lines are TYPED
as the textbook prints them: `1/T = dS/dU`,
`S = k ln W` and `1/(e^(h f/(k T)) − 1)`. Their shapes are other than the stone's forms, and the
gate lists them with the constants `k`, `h`, `e` they owe (`OWED.txt`).
TWO CLASSES, each derived from `RosettaStone` at the dimensions `C` and the folds `t`: `Textbook`
and `BlackbodyStation`, each with its one object (`textbookStone`, `blackbodyStationStone`).
-/
namespace RosettaSamples.Planck
open Rosetta Rosetta.Stone

open Tex in
/-- **THE TEXTBOOK'S LEXICON**: its symbols for the stone's three terms and for the one slot its
lines print, `binaryTreeDepthOf`. Its three lines are typed as the textbook prints them, and the
gate lists them. `k`, `h` and `e` are
constants written and owed (`Tex.owed`); `f`, `W`, `dS` and `dU` are the textbook's free names -/
def textbook : Script Stone.forms where
  name := "Planck's law, the textbook"
  symbol
    | .iidEventsTotal => "T" | .binaryTreeDepth => "S" | .primeFactors => "N"
  slot
    | .binaryTreeDepthOf => "ln" | .sumOver => "" | .primeFactorsPerClass => ""
  says
    | .iidEventsTotal => .typed (eq (div (num .unit) (ref .iidEventsTotal)) (div (sym "dS") (sym "dU")))
    | .binaryTreeDepth => .typed (eq (ref .binaryTreeDepth) (mul (owed "k") (call .binaryTreeDepthOf (sym "W"))))
    | .primeFactors => .typed (div (num .unit) (sub (pow (owed "e") (div (mul (owed "h") (sym "f"))
        (mul (owed "k") (ref .iidEventsTotal)))) (num .unit)))
/-- **THE STATION'S LEXICON**: the Blackbody Bus Station is a formatter of the stone. Its word for
the term `iidEventsTotal` is the temperature, for `binaryTreeDepth` the entropy, for `primeFactors`
the quanta in the station; for the slot `binaryTreeDepthOf` the price, for `sumOver` the sum over the
bus lines, for `primeFactorsPerClass` the tickets on a bus line. Every term is produced -/
def station : Script Stone.forms where
  name := "The blackbody bus station"
  symbol
    | .iidEventsTotal => "temperature" | .binaryTreeDepth => "entropy"
    | .primeFactors => "quanta in the station"
  slot
    | .binaryTreeDepthOf => "price" | .sumOver => "sum over the bus lines"
    | .primeFactorsPerClass => "tickets on a bus line"
  says _ := .produced

/-- **THE TEXTBOOK'S STONE, DERIVED FROM THE STONE**: the class binds the stone's script to
`textbook`. An object is the source at `C * t` folds (the dimensions `C`, the folds `t`) -/
structure Textbook (C t : ℕ) : Prop extends RosettaStone textbook C t
/-- **THE STATION'S STONE, DERIVED FROM THE STONE**: the class binds the script to `station`, at the
same dimensions and folds -/
structure BlackbodyStation (C t : ℕ) : Prop extends RosettaStone station C t

/-- the textbook's stone at the dimensions `C` and the folds `t` -/
theorem textbookStone (C t : ℕ) : Textbook C t := {}
/-- the station's stone at the dimensions `C` and the folds `t` -/
theorem blackbodyStationStone (C t : ℕ) : BlackbodyStation C t := {}

end RosettaSamples.Planck
