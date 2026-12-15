-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Isomorphisms.Polynomial.RealPolynomialSystemAsReal
-- `densePolyRealListParse_suffix` uses the core file's private `decodeEncBits_suffix`.
import all InformationTheory.Isomorphisms.Polynomial.RealPolynomialSystemAsReal

/-!
# Transport of `InformationTheory.Isomorphisms.Polynomial.RealPolynomialSystemAsReal`

This file holds the readings of `InformationTheory.Isomorphisms.Polynomial.RealPolynomialSystemAsReal` in Mathlib's ordered-monoid lemmas (reached through `simp`/`omega` on lengths): the declarations of that
file that depend on `Classical.choice`, moved here unchanged. The core file is free of choice.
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
set_option linter.style.lambdaSyntax false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedVariables false

namespace InformationTheory

theorem length_le_densePolyRealListToList (P : List DensePolyReal) :
    P.length ≤ (densePolyRealListToList P).length := by
  induction P with
  | nil => decide
  | cons p ps ih =>
    simp [densePolyRealListToList, List.length_append]
    omega

theorem densePolyRealListFromList_toList (P : List DensePolyReal) :
    densePolyRealListFromList (densePolyRealListToList P) = canonicalizeList P := by
  unfold densePolyRealListFromList
  apply densePolyRealListParse_toList P ((densePolyRealListToList P).length + 1)
  have := length_le_densePolyRealListToList P
  omega

theorem densePolyRealListFromEntropyRealFuel_toList (P : List DensePolyReal) :
    densePolyRealListFromEntropyRealFuel (densePolyRealListEncFuel P)
      (densePolyRealListToEntropyReal P)
      = canonicalizeList P := by
  unfold densePolyRealListFromEntropyRealFuel
  rw [listBoolFromEntropyReal_densePolyRealListToList]
  exact densePolyRealListFromList_toList P

private theorem densePolyRealListParse_suffix (P : List DensePolyReal) (k : ℕ) (fuel : ℕ)
    (hf : P.length < fuel) :
    densePolyRealListParse (fuel + k)
      (densePolyRealListToList P ++ List.replicate k false)
      = densePolyRealListParse fuel (densePolyRealListToList P) := by
  induction P generalizing fuel k with
  | nil =>
    cases fuel with
    | zero => exact absurd hf (Nat.not_lt_zero _)
    | succ fuel =>
      cases k with
      | zero => simp [densePolyRealListToList, densePolyRealListParse]
      | succ k => simp [densePolyRealListToList, densePolyRealListParse, List.replicate]
  | cons p ps ih =>
    cases fuel with
    | zero => exact absurd hf (Nat.not_lt_zero _)
    | succ fuel =>
      have h_ps : ps.length < fuel := by
        rw [List.length_cons] at hf
        exact Nat.lt_of_succ_lt_succ hf
      have h_lhs :
          densePolyRealListParse (fuel + 1 + k)
              ([true] ++ DensePolyReal.encBits p ++ densePolyRealListToList ps ++
                List.replicate k false)
            = DensePolyReal.canonicalize p ::
                densePolyRealListParse (fuel + k)
                  (densePolyRealListToList ps ++ List.replicate k false) := by
        have hfuel' : fuel + 1 + k = Nat.succ (fuel + k) := by omega
        rw [hfuel']
        dsimp [densePolyRealListParse]
        simp only [List.append_assoc]
        obtain ⟨hp, htail⟩ :=
          decodeEncBits_suffix p (densePolyRealListToList ps ++ List.replicate k false)
        rw [hp, htail]
      have h_rhs :
          densePolyRealListParse (fuel + 1)
              ([true] ++ DensePolyReal.encBits p ++ densePolyRealListToList ps)
            = DensePolyReal.canonicalize p ::
                densePolyRealListParse fuel (densePolyRealListToList ps) := by
        dsimp [densePolyRealListParse]
        obtain ⟨hp, htail⟩ := decodeEncBits_suffix p (densePolyRealListToList ps)
        rw [hp, htail]
      have htol :
          densePolyRealListToList (p :: ps) ++ List.replicate k false
            = [true] ++ DensePolyReal.encBits p ++ densePolyRealListToList ps ++
                List.replicate k false := by
        simp [densePolyRealListToList, List.append_assoc]
      rw [htol, h_lhs, ih k fuel h_ps]
      simpa [densePolyRealListToList, List.append_assoc] using h_rhs.symm

theorem densePolyRealListFromList_suffix (P : List DensePolyReal) (k : ℕ) :
    densePolyRealListFromList (densePolyRealListToList P ++ List.replicate k false)
      = densePolyRealListFromList (densePolyRealListToList P) := by
  unfold densePolyRealListFromList
  rw [List.length_append, List.length_replicate]
  have hfuel :
      (densePolyRealListToList P).length + k + 1
        = (densePolyRealListToList P).length + 1 + k := by
    omega
  rw [hfuel]
  exact densePolyRealListParse_suffix P k ((densePolyRealListToList P).length + 1)
    (Nat.lt_succ_of_le (length_le_densePolyRealListToList P))

theorem densePolyRealListFromEntropyRealFuel_ge_toList (P : List DensePolyReal) (fuel : ℕ)
    (h : densePolyRealListEncFuel P ≤ fuel) :
    densePolyRealListFromEntropyRealFuel fuel (densePolyRealListToEntropyReal P)
      = canonicalizeList P := by
  unfold densePolyRealListFromEntropyRealFuel
  rw [listBoolFromEntropyReal_densePolyRealListToList_ge P fuel h,
      densePolyRealListFromList_suffix P (fuel - densePolyRealListEncFuel P),
      densePolyRealListFromList_toList]

theorem densePolyRealListFromEntropyReal_toCanonicalList (P : List DensePolyReal)
    (h : densePolyRealListEncFuel P ≤ densePolyRealListDecodeReadCap) :
    densePolyRealListFromEntropyReal (densePolyRealListToEntropyReal P) = canonicalizeList P := by
  unfold densePolyRealListFromEntropyReal
  exact densePolyRealListFromEntropyRealFuel_ge_toList P densePolyRealListDecodeReadCap h

theorem densePolyRealListToEntropyReal_ofFuel (P : List DensePolyReal) :
    densePolyRealListToEntropyReal
      (densePolyRealListFromEntropyRealFuel (densePolyRealListEncFuel P)
        (densePolyRealListToEntropyReal P))
      = densePolyRealListToEntropyReal P := by
  rw [densePolyRealListFromEntropyRealFuel_toList, toEntropyReal_canonicalizeList]

theorem append_eq_appendEntropyRealAtFuel (P Q : List DensePolyReal) :
    densePolyRealListToEntropyReal (P ++ Q)
      = appendEntropyRealAtFuel
          (densePolyRealListEncFuel P) (densePolyRealListEncFuel Q)
          (densePolyRealListToEntropyReal P) (densePolyRealListToEntropyReal Q) := by
  rw [densePolyRealListToEntropyReal_append]
  unfold appendEntropyRealAtFuel
  rw [densePolyRealListFromEntropyRealFuel_toList P,
      densePolyRealListFromEntropyRealFuel_toList Q]

theorem cons_eq_consEntropyRealAtFuel (p : DensePolyReal) (rest : List DensePolyReal) :
    densePolyRealListToEntropyReal (p :: rest)
      = consEntropyRealAtFuel
          (DensePolyReal.encFuel p) (densePolyRealListEncFuel rest)
          (DensePolyReal.toEntropyReal p) (densePolyRealListToEntropyReal rest) := by
  rw [densePolyRealListToEntropyReal_cons]
  unfold consEntropyRealAtFuel
  rw [DensePolyReal.ofEntropyRealFuel_toCanonical,
      densePolyRealListFromEntropyRealFuel_toList rest]

end InformationTheory
