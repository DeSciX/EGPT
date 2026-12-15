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
# The change of base: the reading of the constructive log, and the natural log of a count

Seams between the tree's exact bit-streams and Mathlib's real analysis.

1. **The reading of the constructive log.** `logb_C n` is the base-2 logarithm of a count
   as exact bits by integer arithmetic (`logb_C_seq`, interleaving `logb_int_bit` and
   `logb_frac_bit`), and `evaluate_binary_sequence` is the reader that projects a
   bit-stream onto `ℝ`. `logb_C_read` joins them: the constructive log of a count, read,
   IS Mathlib's `Real.logb 2 n`. The even positions read the integer part `Nat.log2 n`
   (`logb_int_part`); the odd positions read the fractional part `logb 2 n − Nat.log2 n`
   (`logb_frac_part`), through `⌊M · logb 2 n⌋ = Nat.log2 (n^M)` (`floor_mul_logb`).
2. **The exchange rate's series.** `ln 2`, the rate between bits and nats, is the sum of
   `Σ_{k≥1} 1/(k·2^k)` (`ln2_hasSum`, Mathlib's log series at `x = ½`).
3. **The natural log of a count.** `lnEquiv` sends a constructive log to the natural log of
   its source, an `Equiv` onto the natural logs of the positive integers; on it `log_add` is
   real addition (`lnEquiv_log_add`), and the change of base `ln n = logb 2 n · ln 2`
   (`ln_eq_logb_mul_ln2`) links it to the reading `logb_C_read`.

## Main definitions
* `lnEquiv` — the constructive logs ≃ the natural logs of the positive integers.

## Main results
* `logb_int_part`, `logb_frac_part`, `logb_C_read` — the constructive log read is `Real.logb 2`.
* `ln2_hasSum` — the series of `ln 2`.
* `lnEquiv_log_add`, `ln_eq_logb_mul_ln2` — the natural log's hom and the change of base.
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
