-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module
public import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
public import Mathlib.Algebra.BigOperators.Fin
public import Mathlib.Data.Fin.Basic
public import Mathlib.Data.Fintype.Fin
public import Mathlib.Algebra.GroupWithZero.Units.Basic
public import Mathlib.Data.Nat.Basic
public import Mathlib.Data.Multiset.Bind
public import Mathlib.Data.Multiset.Basic
public import Mathlib.Algebra.BigOperators.Group.Finset.Basic
public import InformationTheory.EntropyNumber.Basic



/-!
# Physics: Common Definitions

This file defines `SymFin`, the type of microstates shared by the three canonical
statistical-mechanics distributions (Bose--Einstein, Fermi--Dirac, Maxwell--Boltzmann).

## Main definitions

* `SymFin` -- multisets of size M over `Fin N`.

## The transport side

The declarations that read this file in Mathlib's types and depend on `Classical.choice` are in
`InformationTheory.Transport.Physics.Common`, which lists them. This file is free of choice.

## Tags

physics, statistical mechanics, entropy, uniform distribution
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


namespace InformationTheory.Physics.Common

open InformationTheory

/-- Multisets of size `M` over `Fin N`, via `Sym`. -/
@[reducible] def SymFin (N M : ℕ) := Sym (Fin N) M

-- This axiom states that the true entropy of physical systems
-- behaves according to Rota's postulates.

end InformationTheory.Physics.Common
