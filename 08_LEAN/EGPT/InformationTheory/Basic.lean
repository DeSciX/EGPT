-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.


module

public import Mathlib.Control.Random
public import Mathlib.Data.Fintype.Vector
public import InformationTheory.LawfulBEqBool



/-!
# InformationTheory.Basic: Shared Types

Core types and definitions shared across the InformationTheory library.
This file provides the binary instruction model (`ComputerInstruction`,
`ComputerTape`, `ComputerProgram`), random-walk paths, and position helpers. The abstract
source `IIDParticleSource` is declared outside this library, in
`Lean/AIM/LongWay/LongWay/Source/Source.lean`.

## Main definitions

* `ComputerInstruction` — a single binary choice (`Bool`).
* `ComputerTape` — a sequence of binary choices (`List Bool`).
* `ComputerProgram` — abbreviation for `ComputerTape`.
* `RandomWalkPath` — abbreviation for `List Bool`.
* `numOnes` — count of `true` entries in a path.

## Main results

* `ComputerProgram.append_length` — concatenation has additive length.
-/

@[expose] public section

-- Cosmetic linters disabled for this initial drop of the InformationTheory
-- subtree. These do not affect correctness; reviewers may request a per-call
-- cleanup as a follow-up PR.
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


open List

namespace InformationTheory

/-! ## ComputerInstruction / ComputerTape / ComputerProgram -/

/-- A single instruction/choice, represented by a `Bool`. -/
def ComputerInstruction := Bool

/-- A sequence of choices/instructions forming a tape. -/
def ComputerTape := List ComputerInstruction

/-- A computer program is represented as a tape of binary instructions. -/
abbrev ComputerProgram := ComputerTape

/-- Concatenating two programs yields a program with additive length. -/
theorem ComputerProgram.append_length (p q : ComputerProgram) :
    (List.append p q).length = p.length + q.length :=
  List.length_append (as := p) (bs := q)

/-! ## Paths -/

/-- A random walk path is a list of boolean steps. -/
abbrev RandomWalkPath := List Bool

/-- Count the number of `true` entries in a path. -/
def numOnes (p_path : RandomWalkPath) : ℕ :=
  p_path.count true

end InformationTheory
