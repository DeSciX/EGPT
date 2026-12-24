-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module
public import InformationTheory.EntropyNumber.Basic
public import Mathlib.Logic.Equiv.Nat



/-!
# EntropyInt: Information-Theoretic Integers

The integers viewed as charged particle paths. An `EntropyInt` is a pair `EntropyNat × Bool`
where the `EntropyNat` component encodes the magnitude and the `Bool` encodes the sign
(the initial direction of the particle). This gives a bijection `EntropyInt ≃ ℤ`.

## Main definitions

* `EntropyInt` — the type `EntropyNat × Bool`.
* `intEquivNatProdBool` — a helper equivalence `ℤ ≃ ℕ × Bool`.
* `entropyIntEquivInt` — the bundled equivalence `EntropyInt ≃ ℤ`.
* `ParticlePosition` — a particle position, an `EntropyInt`.
* `calcParticlePosition`, `randomWalkFromPosition` — the position after a walk; a position as a walk.

## Main results

(No standalone theorems; the key result is the construction of the
equivalence `entropyIntEquivInt : EntropyInt ≃ ℤ`.)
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

/-- An `EntropyInt` is a pair of an `EntropyNat` (magnitude) and a `Bool` (sign/charge). -/
def EntropyInt : Type := EntropyNat × Bool

/-- Helper equivalence between `ℤ` and `ℕ × Bool`, built from `Equiv.intEquivNatSumNat`
and `Equiv.boolProdEquivSum`. -/
def intEquivNatProdBool : ℤ ≃ ℕ × Bool :=
  Equiv.intEquivNatSumNat.trans ((Equiv.boolProdEquivSum ℕ).symm.trans (Equiv.prodComm Bool ℕ))

/-- The canonical equivalence `EntropyInt ≃ ℤ`. -/
def entropyIntEquivInt : EntropyInt ≃ ℤ :=
  (Equiv.prodCongr entropyNatEquivNat (Equiv.refl Bool)).trans intEquivNatProdBool.symm

/-! ### The position of a particle

A position is an `EntropyInt`: a count with its sign bit. The walk's arithmetic is done in `ℤ`
through `entropyIntEquivInt`, and the result is the `EntropyInt` of that integer. -/

/-- A particle position: an `EntropyInt`. -/
abbrev ParticlePosition := EntropyInt

/-- The position of a particle after walking a path from an initial position: the ones step up,
the zeros step down, from the initial position's integer. -/
def calcParticlePosition (initial_pos : ParticlePosition) (p_path : RandomWalkPath) :
    ParticlePosition :=
  let z := entropyIntEquivInt initial_pos
  let ones := numOnes p_path
  let path_len := p_path.length
  let zeros := path_len - ones
  let mag_initial := Int.natAbs z
  let (ones', zeros') :=
    if z >= 0 then
      (ones + mag_initial, zeros)
    else
      (ones, zeros + mag_initial)
  entropyIntEquivInt.symm ((ones' : ℤ) - (zeros' : ℤ))

/-- The random-walk encoding of a particle position: its sign bit, then its magnitude in unary. -/
def randomWalkFromPosition (pos : ParticlePosition) : RandomWalkPath :=
  let z := entropyIntEquivInt pos
  let sign_bit := decide (z >= 0)
  let magnitude := Int.natAbs z
  List.append [sign_bit] (List.replicate magnitude true)

end InformationTheory
