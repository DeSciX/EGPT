-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.EntropyNumber.LogarithmBijective
public import InformationTheory.EntropyNumber.Real
public import Mathlib.Analysis.SpecialFunctions.Log.Deriv
public import Mathlib.Analysis.SpecialFunctions.Log.Base
public import Mathlib.Analysis.SpecificLimits.Basic

/-!
# The change of base: the layout of the constructive log's bits

`logb_C_seq n` interleaves the whole bits and the fractional bits of the constructive base-2
logarithm of a count. This file holds the choice-free fact about that layout.

## Main results

* `logb_C_seq_odd` — the odd positions of `logb_C_seq` are the fractional bits (`logb_frac_bit`).

## The transport side

The readings of the constructive log in Mathlib's reals (`logb_C_read`, `lnEquiv`, `ln2_hasSum`)
depend on `Classical.choice` and are in `InformationTheory.Transport.EntropyNumber.ChangeOfBase`,
which lists them. This file is free of choice.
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

open Finset

/-- The odd positions of `logb_C_seq` are the fractional bits. -/
theorem logb_C_seq_odd (n k : ℕ) : logb_C_seq n (2 * k + 1) = logb_frac_bit n k := by
  have h1 : (2 * k + 1) % 2 = 1 := by omega
  have h2 : (2 * k + 1) / 2 = k := by omega
  simp [logb_C_seq, h1, h2]

end InformationTheory
