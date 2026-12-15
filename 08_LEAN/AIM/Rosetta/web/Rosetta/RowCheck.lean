import Rosetta.Source

/-!
# Check the implementation and its inherited distribution at build time

`checkRowCall` checks each contract of `Implementation.lean::Source.implementation`
for a direct Foundation theorem call. The independent indexed-list expression in
`checkRowBoard` guards `Foundation/Board.lean::ofRow` against replacing a prime class
index by its weight. The examples check that a caller can read the covariance at
the total and cast the distribution's sum using the inherited contracts.
Declares: `checkRowCall`, `checkRowBoard`.
-/
