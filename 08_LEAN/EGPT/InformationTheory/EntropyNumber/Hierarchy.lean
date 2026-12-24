-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.


module

public import InformationTheory.EntropyNumber.Real



/-!
# The Information-Theoretic Number Hierarchy Generator

This file formalizes the "restarting hierarchy" of information-theoretic
number analogues. The mutual dependency between level definitions is
resolved by defining `Nat_L` via direct recursion, and then defining
the other types as aliases (`abbrev`) of `Nat_L`.

1.  A **Recursive Type Generator**: `Nat_L` is the core recursive
    definition. `Real_L n` is simply an alias for `Nat_L (n+1)`.

2.  A **Generalized Proof**: a single theorem, proven by induction,
    that the cardinalities of these generated types match the
    Beth sequence (ℶₙ, ℶₙ, ℶₙ₊₁) for any level `n`. It is stated in Mathlib's
    cardinals and is in the transport file (`cardinal_of_level`).

## Main definitions

* `Nat_L` — level-dependent "natural number" type.
* `Real_L` — level-dependent "real number" type (`Nat_L (n+1)`).
* `Rat_L` — level-dependent "rational number" type (`Nat_L n × Nat_L n`).
* `InterLevelOperator` — functions between real spaces of two levels.

## The transport side

The declarations that read this file in Mathlib's types and depend on `Classical.choice` are in
`InformationTheory.Transport.EntropyNumber.Hierarchy`, which lists them. This file is free of choice.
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


namespace InformationTheory

open Cardinal

/-- The information-theoretic "Natural Number" analogue at level `n`.
This is the core of the recursive hierarchy.

- **Base Case (n=0):** The fundamental objects are discrete,
  countable `EntropyNat`s, with cardinality ℵ₀ = ℶ₀.
- **Inductive Step (n+1):** The fundamental objects of the next
  level are functions from the current level's objects to `Bool`.
  This is equivalent to the power set, generating the next Beth
  number. -/
def Nat_L : ℕ → Type
  | 0   => EntropyNat
  | n+1 => (Nat_L n) → Bool

/-- The information-theoretic "Real Number" analogue at level `n`.

This is the power set of the "Naturals" of that level. With our
definition of `Nat_L`, this is simply an alias for `Nat_L (n+1)`. -/
abbrev Real_L (n : ℕ) : Type := Nat_L (n + 1)

/-- The information-theoretic "Rational Number" analogue at level `n`.
It represents a ratio or relationship between the fundamental
objects of that level. -/
abbrev Rat_L (n : ℕ) : Type := Nat_L n × Nat_L n

/-- A higher-order type representing a function between the "Real"
spaces of two (potentially different) levels. -/
abbrev InterLevelOperator (n m : ℕ) := Real_L n → Real_L m

/-! ## Example Dimensions

Per the physical observations of Hawking Radiation and the
resultant Holographic Principle we see that mathematical dimensions
are lossy compressions (operations on "coarser" partitions) of the
underlying particle universe. `Nat_L 0` is the finest partition of
the particle universe (particles are discrete and countable).
`Nat_L 1` is the next coarser partition consisting of functions as
the new fundamental objects -- that is, functions at L1 are
manipulated in the same way as particles at L0. Etc. -/

end InformationTheory
