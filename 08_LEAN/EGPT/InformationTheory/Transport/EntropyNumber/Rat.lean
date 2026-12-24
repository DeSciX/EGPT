-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.EntropyNumber.Rat

/-!
# Transport of `InformationTheory.EntropyNumber.Rat`

`EntropyRat.toRat` and `entropyRatEquivRat` are declared in the core file and are free of
`Classical.choice`. This file holds the one reading of them that is not: the decoded rational
written with Lean's normalising `mkRat`, which depends on `Classical.choice`.

## Declarations

* `EntropyRat.toRat_eq_mkRat` — `r.toRat = mkRat (± r.num) r.den`.
-/

@[expose] public section

set_option linter.unusedSimpArgs false
set_option linter.unnecessarySimpa false
set_option linter.unnecessarySeqFocus false
set_option linter.style.emptyLine false
set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.style.longFile 0
set_option linter.style.show false
set_option linter.style.whitespace false
set_option linter.style.lambdaSyntax false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedVariables false
set_option linter.unusedFintypeInType false
set_option linter.unusedDecidableInType false

namespace InformationTheory

/-- The decoded rational, written with `mkRat`: normalising a canonical form changes nothing. -/
theorem EntropyRat.toRat_eq_mkRat (r : EntropyRat) :
    r.toRat = mkRat (if r.sign then (r.num : ℤ) else -(r.num : ℤ)) r.den :=
  (Rat.mkRat_self r.toRat).symm

end InformationTheory
