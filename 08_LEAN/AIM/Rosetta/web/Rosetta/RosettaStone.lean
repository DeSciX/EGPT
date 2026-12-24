import Rosetta.Source
import Rosetta.Script

/-!
# The Rosetta stone: one source, many syntaxes

A STONE (`RosettaStone`) is the source at a budget, in a syntax. Its type takes ONE SCRIPT
(`Script.lean::Script`), THE DIMENSIONS `C` and THE FOLDS `t`. THE STONE'S BUDGET is `C * t`
folds: the structure extends `Source (C * t)`, and a member of the source is read on a stone at
`C * t` folds by `RosettaStone.holds`. A class derived from it binds the script. Its `C * t`
folds are `C` totals of `t` folds (`RosettaStone.dimensions`, a function of `C` and `t`).
Declares: `RosettaStone`, `holds`, `inDimension`, `RosettaStone.dimensions`.
-/
namespace Rosetta

/-- **THE ROSETTA STONE**: the source at `C * t` folds, in the syntax `S`. The stone's budget is
`C * t` folds, and the total (`iidEventsTotal`) is `2 ^ (C * t)`. The script, the dimensions and
the folds are in the stone's type: a class derived from the stone binds the script. A stone IS
its budget -/
structure RosettaStone {K V : Type} {L : Forms K V} (S : Script L) (C : ℕ) (t : ℕ) : Prop
    extends Source (C * t)

namespace RosettaStone
variable {K V : Type} {L : Forms K V} {S : Script L} {C t : ℕ}

/-- **THE IDENTITY NEVER CHANGES**: every member of the source holds on every stone at its
budget, because the stone is a source -/
theorem holds (A : RosettaStone S C t) : (k : Source.Member) → match k with
    | .onlyOneEquiv => Source.Member.stmt .onlyOneEquiv
    | .infoTransportIsIdentity => Source.Member.stmt .infoTransportIsIdentity
    | .iidEventsTotal => Source.Member.stmt .iidEventsTotal (C * t)
    | .binaryTreeDepth => Source.Member.stmt .binaryTreeDepth (C * t)
    | .primeFactorsPerClass => Source.Member.stmt .primeFactorsPerClass (C * t)
    | .primeClassAndFactorCovariance => Source.Member.stmt .primeClassAndFactorCovariance (C * t)
    | .entropyInFolds => Source.Member.stmt .entropyInFolds (C * t)
    | .binaryAddress => Source.Member.stmt .binaryAddress (C * t)
    | .noShorterCode => Source.Member.stmt .noShorterCode (C * t)
    | .dimensions => Source.Member.stmt .dimensions (C * t)
  | .iidEventsTotal => @Source.Member.holds .iidEventsTotal (C * t) A.toSource
  | .binaryTreeDepth => @Source.Member.holds .binaryTreeDepth (C * t) A.toSource
  | .primeFactorsPerClass => @Source.Member.holds .primeFactorsPerClass (C * t) A.toSource
  | .primeClassAndFactorCovariance => @Source.Member.holds .primeClassAndFactorCovariance (C * t) A.toSource
  | .entropyInFolds => @Source.Member.holds .entropyInFolds (C * t) A.toSource
  | .binaryAddress => @Source.Member.holds .binaryAddress (C * t) A.toSource
  | .infoTransportIsIdentity => Source.Member.holds .infoTransportIsIdentity
  | .noShorterCode => @Source.Member.holds .noShorterCode (C * t) A.toSource
  | .onlyOneEquiv => Source.Member.holds .onlyOneEquiv
  | .dimensions => @Source.Member.holds .dimensions (C * t) A.toSource

variable (S) in
/-- **THE SAME LAW IN ANOTHER DIMENSION**: the stone of a script at any dimensions `C` and folds
`t`. Nothing is supplied and nothing is proved: a stone is its budget. A function of the script,
the dimensions and the folds -/
theorem inDimension (C t : ℕ) : RosettaStone S C t := {}

end RosettaStone

/-- **`C * t` FOLDS ARE `C` TOTALS OF `t` FOLDS**: the member `dimensions` at `t` folds, read at
`C`. A function of the dimensions and the folds of a stone's type; the statement is the call's
own type -/
theorem RosettaStone.dimensions (C t : ℕ) : type_of% (@Source.Member.holds .dimensions t {} C) :=
  @Source.Member.holds .dimensions t {} C

end Rosetta
