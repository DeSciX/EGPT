-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Entropy.Program
public import InformationTheory.Entropy.Shannon

/-!
# Transport of `InformationTheory.Entropy.Program`

This file holds the readings of `InformationTheory.Entropy.Program` in Mathlib's reals: the declarations of that
file that depend on `Classical.choice`, moved here unchanged. The core file is free of choice.

## Declarations

The RECT / IRECT bridge between programs and entropy, in Mathlib's reals.

* `InformationContentR` — type alias.
* `programToEntropy` — IRECT: a program has an information content.
* `exists_program_of_entropy` — RECT: any entropy value has a
  corresponding program.
* `program_entropy_inverse` — RECT/IRECT round-trip: complexity and
  entropy agree.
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

open Finset Real

namespace InformationTheory

/-- `InformationContentR` is the measure of uncertainty or information
in a real-valued system, quantified in bits. -/
abbrev InformationContentR := ℝ

/-- **RECT (Rota's Entropy & Computability Theorem):**
`InformationContentR` implies a `Program`. For any amount of
information `H`, there exists a program whose complexity (tape
length) is `⌈H⌉`. -/
theorem exists_program_of_entropy (H : InformationContentR) :
    ∃ (prog : ComputationalDescription),
      prog.complexity = Nat.ceil H := by
  let L := Nat.ceil H
  use { current_state := 0, tape := List.replicate L true }
  simp [Program.complexity]
  exact List.length_replicate

/-- **IRECT (Inverse RECT):** A `Program` has an equivalent
`InformationContentR`. Any program of complexity `L` represents a
single choice from `2^L` equiprobable states, with information
content `L` bits. -/
noncomputable def programToEntropy
    (prog : ComputationalDescription) : InformationContentR :=
  (prog.complexity : ℝ)

/-- The inverse relationship between IRECT and RECT. -/
theorem program_entropy_inverse (L : ℕ) :
    ∃ (prog : ComputationalDescription),
      programToEntropy prog = (L : ℝ) ∧
        prog.complexity = L := by
  use { current_state := 0, tape := List.replicate L true }
  simp [programToEntropy, Program.complexity]
  exact List.length_replicate

end InformationTheory
