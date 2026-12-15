-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.


module

public import InformationTheory.Complexity.CNF
public import InformationTheory.Complexity.CNF.FindC
public import Mathlib.Data.Nat.Prime.Infinite
public import Mathlib.Data.Nat.Factorial.Basic



/-!
# Prime Encoding for CNF Literals and Clauses

This file defines a prime-indexed encoding of CNF literals and clauses.
Each literal is mapped to a unique prime number via `primeIndexedAtom`,
and clauses are encoded as products of their literal primes.

## Main definitions

* `LiteralIndex` -- type alias for natural numbers representing literal indices.
* `LiteralToPrime` -- maps a literal to a positive natural number code.
* `primeIndexedAtom` -- a strictly increasing sequence of primes.
* `literalAtom` -- maps a literal to a unique prime via `primeIndexedAtom`.
* `ClauseComposite` -- type alias for the composite number encoding of a clause.
* `ClauseToComposite` -- encodes a clause as a product of literal codes.
* `clauseCompositePrime` -- encodes a clause as a product of prime-indexed atoms.
* `CNFToNumberList` / `CNFToPrimeNumberList` -- encode a CNF as a list of composites.

## Main results

* `primeIndexedAtom_prime` -- every term in the sequence is prime.
* `primeIndexedAtom_strictMono` -- the sequence is strictly increasing.
* `literalAtom_prime` -- the prime-indexed literal atom is prime.
* `literalAtom_injective` -- the prime-indexed literal atom map is injective.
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

open InformationTheory

/-- A Literal is an atom of information (a Prime). -/
abbrev LiteralIndex := ℕ -- We use Nat, but conceptually it's a Prime

/-- Map a literal to a unique atom code (prime-like factor token). -/
def LiteralToPrime {k : ℕ} (lit : Literal k) : ℕ :=
  lit.toNat + 1

/-!
## Computable Prime Sequence

Each literal must map to a unique PRIME — a vector, not a scalar.
The noncomputable `primeIndexedAtom` already does this via `Nat.find`.
Here we provide a computable version using `Nat.Prime` (which is
decidable via Mathlib) and bounded search.
-/

/-! The primality test and its decidability instance come first so that
`findPrimeFrom` and everything below it decide `Nat.Prime` choice-free. -/

/-- An EVALUATOR of the atom `EntropyNat.Atom` (owner `EntropyNat.givesItsOwnPrimes`), not
an owner: a choice-free trial-division test, `isPrimeBool k = true ↔ Atom (ofNat k)`
(`EntropyNat.isPrimeBool_iff_atom`). Uses bounded recursion; the `fuel` argument is always at least `n` so the
search reaches `√n` even in the worst case. -/
def isPrimeBool (n : ℕ) : Bool :=
  if n < 2 then false
  else
    let rec loop (d : ℕ) (fuel : ℕ) : Bool :=
      match fuel with
      | 0 => true
      | fuel + 1 =>
        if d * d > n then true
        else if n % d = 0 then false
        else loop (d + 1) fuel
    loop 2 n

/-! ### Soundness of `isPrimeBool`, and a choice-free `DecidablePred Nat.Prime`

Mathlib's `Nat.decidablePrime` carries `Classical.choice` on this pin. `isPrimeBool_eq_true_iff` is proved from `Nat.prime_def` with core `Nat`
lemmas only, and `primeDecidableC` is the resulting choice-free instance; it
is declared at high priority, so every later `[DecidablePred Nat.Prime]`
resolves to it. -/

/-- Loop invariant for `isPrimeBool.loop`: with enough fuel, the loop returns
`true` iff no `e ≥ d` with `e * e ≤ n` divides `n`. -/
theorem isPrimeBool.loop_eq_true_iff (n : ℕ) :
    ∀ (fuel d : ℕ), n < d + fuel →
      (isPrimeBool.loop n d fuel = true ↔ ∀ e, d ≤ e → e * e ≤ n → n % e ≠ 0) := by
  intro fuel
  induction fuel with
  | zero =>
    intro d hfuel
    refine iff_of_true rfl (fun e hde hee _ => ?_)
    -- n < d ≤ e ≤ e * e ≤ n
    exact Nat.lt_irrefl n
      (Nat.lt_of_lt_of_le hfuel (Nat.le_trans hde (Nat.le_trans (Nat.le_mul_self e) hee)))
  | succ fuel ih =>
    intro d hfuel
    show (if d * d > n then true else if n % d = 0 then false else isPrimeBool.loop n (d + 1) fuel)
        = true ↔ _
    split_ifs with h1 h2
    · refine iff_of_true rfl (fun e hde hee => ?_)
      exact absurd (Nat.lt_of_lt_of_le h1 (Nat.le_trans (Nat.mul_le_mul hde hde) hee))
        (Nat.lt_irrefl n)
    · refine iff_of_false (by decide) (fun H => ?_)
      exact H d (Nat.le_refl d) (Nat.not_lt.mp h1) h2
    · have hfuel' : n < d + 1 + fuel := by
        rw [Nat.add_right_comm]; exact hfuel
      rw [ih (d + 1) hfuel']
      constructor
      · intro H e hde hee
        rcases Nat.eq_or_lt_of_le hde with heq | hlt
        · rw [← heq]; exact h2
        · exact H e hlt hee
      · intro H e hde hee
        exact H e (Nat.le_trans (Nat.le_succ d) hde) hee

/-- Soundness and completeness of the choice-free trial-division test. -/
theorem isPrimeBool_eq_true_iff (n : ℕ) : isPrimeBool n = true ↔ Nat.Prime n := by
  rw [Nat.prime_def]
  show (if n < 2 then false else isPrimeBool.loop n 2 n) = true ↔ _
  split_ifs with hlt
  · exact iff_of_false (by decide) (fun h => absurd h.1 (Nat.not_le.mpr hlt))
  · have h2 : 2 ≤ n := Nat.not_lt.mp hlt
    have hn0 : n ≠ 0 := fun h => by rw [h] at h2; exact absurd h2 (by decide)
    rw [isPrimeBool.loop_eq_true_iff n n 2 (by rw [Nat.add_comm]; exact Nat.lt_succ_of_le (Nat.le_succ n))]
    constructor
    · intro H
      refine ⟨h2, fun m hm => ?_⟩
      by_cases hm1 : m = 1
      · exact Or.inl hm1
      by_cases hmn : m = n
      · exact Or.inr hmn
      exfalso
      have hm0 : m ≠ 0 := fun h => by rw [h] at hm; exact hn0 (Nat.eq_zero_of_zero_dvd hm)
      have h2m : 2 ≤ m := by
        match m, hm0, hm1 with
        | 0, h, _ => exact absurd rfl h
        | 1, _, h => exact absurd rfl h
        | m + 2, _, _ => exact Nat.le_add_left 2 m
      have hq : m * (n / m) = n := Nat.mul_div_cancel' hm
      have hq0 : n / m ≠ 0 := fun h => by rw [h, Nat.mul_zero] at hq; exact hn0 hq.symm
      have hq1 : n / m ≠ 1 := fun h => by rw [h, Nat.mul_one] at hq; exact hmn hq
      have h2q : 2 ≤ n / m := by
        match n / m, hq0, hq1 with
        | 0, h, _ => exact absurd rfl h
        | 1, _, h => exact absurd rfl h
        | q + 2, _, _ => exact Nat.le_add_left 2 q
      have hqdvd : n / m ∣ n := ⟨m, by rw [Nat.mul_comm]; exact hq.symm⟩
      rcases Nat.le_total m (n / m) with hle | hle
      · have hmm : m * m ≤ n := by
          have := Nat.mul_le_mul_left m hle
          rw [hq] at this; exact this
        exact H m h2m hmm (Nat.mod_eq_zero_of_dvd hm)
      · have hqq : n / m * (n / m) ≤ n := by
          have := Nat.mul_le_mul_left (n / m) hle
          rw [Nat.mul_comm (n / m) m, hq] at this; exact this
        exact H (n / m) h2q hqq (Nat.mod_eq_zero_of_dvd hqdvd)
    · intro ⟨_, H⟩ e h2e hee hmod
      rcases H e (Nat.dvd_of_mod_eq_zero hmod) with h | h
      · rw [h] at h2e; exact absurd h2e (by decide)
      · rw [h] at hee h2e
        have hle : n ≤ 1 :=
          Nat.le_of_mul_le_mul_left (by rw [Nat.mul_one]; exact hee)
            (Nat.lt_of_lt_of_le (by decide) h2e)
        exact Nat.lt_irrefl 1 (Nat.lt_of_lt_of_le h2e hle)

/-- A choice-free `DecidablePred Nat.Prime`, by trial division. High priority:
every later `[DecidablePred Nat.Prime]` in the tree resolves here, not to
`Nat.decidablePrime`. -/
instance (priority := high) primeDecidableC : DecidablePred Nat.Prime :=
  fun n => decidable_of_iff (isPrimeBool n = true) (isPrimeBool_eq_true_iff n)

/-- `2` is prime, choice-free (Mathlib's `Nat.prime_two` carries choice on this pin). -/
theorem prime_two_C : Nat.Prime 2 := (isPrimeBool_eq_true_iff 2).mp (by decide)

/-- Find the smallest prime ≥ `n`, searching up to `bound`.
Returns `n` as fallback if bound is exhausted (should not happen
for reasonable inputs — Bertrand's postulate guarantees a prime
between n and 2n). -/
def findPrimeFrom (n bound : ℕ) : ℕ :=
  match bound with
  | 0 => n
  | bound + 1 =>
    if Nat.Prime n then n
    else findPrimeFrom (n + 1) bound

/-- The nth prime, computably. Uses `findPrimeFrom` with a generous
bound. The sequence starts: 2, 3, 5, 7, 11, 13, ... -/
def nthPrimeComputable : ℕ → ℕ
  | 0 => 2
  | n + 1 =>
    let prev := nthPrimeComputable n
    findPrimeFrom (prev + 1) (prev + 2)

/-- The nth odd prime, computably. Equivalent to `nthPrimeComputable (n+1)`,
which skips the base case `2`. The sequence starts: 3, 5, 7, 11, 13, ...
This is the canonical variable-prime allocator for the polynomial-system
encoding of CNF (Translation 1): each variable index `v` gets the unique
odd prime `nthOddPrime v`, and the negation of a literal is realised as
the reciprocal `1 / nthOddPrime v` so that a literal and its negation
share the same prime but with opposite multiplicative orientation. -/
def nthOddPrime (n : ℕ) : ℕ := nthPrimeComputable (n + 1)

/-! ## Choice-free primality and prime allocation

The Mathlib `Nat.decidablePrime` instance pulls `Classical.choice` (via
`Nat.minFac` / `Nat.minFac_prime`, which themselves transitively depend on
`Real.log` infrastructure). The Mathlib `Nat.exists_infinite_primes` lemma
also leaks `Classical.choice`, which is why `primeIndexedAtom` above closes
to `[propext, Classical.choice, Quot.sound]`. Likewise the canonical
information-theoretic prime decompositions (`PrimeAtoms.primeAtomSum_eq_logb`,
`InformationTheory.EntropyNumber.LFTA`'s `fta_via_information` and `lfta_real`,
`factorial_information_increment`, …) all route
through `Real.logb` and inherit `Classical.choice`.

Translation 1 (`InformationTheory.Isomorphisms.CNF.CNFPolynomialSystem`) and any future
`{propext, Quot.sound}`-only consumer needs a **choice-free** prime
allocator. We therefore provide a local trial-division primality test, a
matching allocator, and the constructive monotonicity lemmas all callers
need. The contracts mirror those of `primeIndexedAtom` /
`primeIndexedAtom_strictMono` exactly — `nthPrimeC` is the choice-free peer
of `primeIndexedAtom`. -/

/-! ### `primeIndexedAtom` on `Nat.findC`

`primeIndexedAtom` carries choice twice over: `Nat.find` (via
`WellFounded.fix`) and the existence proof `Nat.exists_infinite_primes`.
`primeIndexedAtomC` is the same sequence on `Nat.findC` with a choice-free
Euclid existence (`exists_prime_ge_C`), and `primeDecidableC` as its
decidability. Same three lemmas; `primeIndexedAtom` itself is untouched. -/

/-- Choice-free Euclid: for every `n` there is a prime `p ≥ n`. The witness is
the least divisor `≥ 2` of `n! + 1`, found with `Nat.findC`. -/
theorem exists_prime_ge_C (n : ℕ) : ∃ p, n ≤ p ∧ Nat.Prime p := by
  have hN : 2 ≤ n.factorial + 1 := Nat.succ_le_succ (Nat.factorial_pos n)
  have Hex : ∃ d, 2 ≤ d ∧ d ∣ n.factorial + 1 := ⟨n.factorial + 1, hN, Nat.dvd_refl _⟩
  let d := Nat.findC Hex
  have hd : 2 ≤ d ∧ d ∣ n.factorial + 1 := Nat.findC_spec Hex
  have hmin : ∀ m, m < d → ¬ (2 ≤ m ∧ m ∣ n.factorial + 1) := fun m hm => Nat.findC_min Hex hm
  refine ⟨d, ?_, ?_⟩
  · -- n ≤ d: otherwise d ∣ n! so d ∣ 1
    rcases Nat.lt_or_ge d n with hlt | hge
    · exfalso
      have hdf : d ∣ n.factorial :=
        Nat.dvd_factorial (Nat.lt_of_lt_of_le (by decide) hd.1) (Nat.le_of_lt hlt)
      have h1 : d ∣ 1 := (Nat.dvd_add_right hdf).mp hd.2
      have := Nat.le_of_dvd (by decide) h1
      exact absurd (Nat.lt_of_lt_of_le hd.1 this) (by decide)
    · exact hge
  · rw [Nat.prime_def]
    refine ⟨hd.1, fun m hm => ?_⟩
    by_cases hm1 : m = 1
    · exact Or.inl hm1
    by_cases hmd : m = d
    · exact Or.inr hmd
    exfalso
    have hd0 : 0 < d := Nat.lt_of_lt_of_le (by decide) hd.1
    have hm0 : m ≠ 0 := fun h => by
      rw [h] at hm; exact absurd (Nat.eq_zero_of_zero_dvd hm) (Nat.pos_iff_ne_zero.mp hd0)
    have h2m : 2 ≤ m := by
      match m, hm0, hm1 with
      | 0, h, _ => exact absurd rfl h
      | 1, _, h => exact absurd rfl h
      | m + 2, _, _ => exact Nat.le_add_left 2 m
    have hmlt : m < d := Nat.lt_of_le_of_ne (Nat.le_of_dvd hd0 hm) hmd
    exact hmin m hmlt ⟨h2m, Nat.dvd_trans hm hd.2⟩

/-- `primeIndexedAtom` rebuilt on `Nat.findC` and `exists_prime_ge_C`. -/
def primeIndexedAtomC : ℕ → ℕ
  | 0 => 2
  | n + 1 => Nat.findC (p := fun q => primeIndexedAtomC n + 1 ≤ q ∧ Nat.Prime q)
      (exists_prime_ge_C (primeIndexedAtomC n + 1))

/-- Every term in `primeIndexedAtomC` is prime. -/
lemma primeIndexedAtomC_prime (n : ℕ) : Nat.Prime (primeIndexedAtomC n) := by
  cases n with
  | zero => exact prime_two_C
  | succ n => exact (Nat.findC_spec (exists_prime_ge_C (primeIndexedAtomC n + 1))).2

/-- `primeIndexedAtomC` is strictly increasing. -/
lemma primeIndexedAtomC_strictMono : StrictMono primeIndexedAtomC := by
  apply strictMono_nat_of_lt_succ
  intro n
  have hbound : primeIndexedAtomC n + 1 ≤ primeIndexedAtomC (n + 1) :=
    (Nat.findC_spec (exists_prime_ge_C (primeIndexedAtomC n + 1))).1
  exact Nat.lt_of_lt_of_le (Nat.lt_succ_self (primeIndexedAtomC n)) hbound

/-- `primeIndexedAtomC` is injective. -/
lemma primeIndexedAtomC_injective : Function.Injective primeIndexedAtomC :=
  primeIndexedAtomC_strictMono.injective

/-- Find the smallest prime `≥ n` (per `isPrimeBool`), searching up to
`bound` steps. The fallback returns `n` if the bound is exhausted; with a
generous bound this branch is unreachable for reasonable inputs. -/
def findPrimeFromC (n bound : ℕ) : ℕ :=
  match bound with
  | 0 => n
  | bound + 1 =>
    if isPrimeBool n then n
    else findPrimeFromC (n + 1) bound

/-- A choice-free `nthPrimeComputable`. Sequence: 2, 3, 5, 7, 11, 13, ... -/
def nthPrimeC : ℕ → ℕ
  | 0 => 2
  | n + 1 =>
    let prev := nthPrimeC n
    findPrimeFromC (prev + 1) (prev + 2)

/-- A choice-free `nthOddPrime`. Sequence: 3, 5, 7, 11, 13, ... -/
def nthOddPrimeC (n : ℕ) : ℕ := nthPrimeC (n + 1)

/-! ### Choice-free monotonicity and positivity for the `nthPrimeC` allocator

These mirror `primeIndexedAtom_strictMono` (which is choice-tainted) but live
on the constructive side. They are the canonical lemmas any choice-free
consumer of the prime allocator should reach for. -/

/-- `findPrimeFromC` returns a value at least as large as its starting point. -/
lemma findPrimeFromC_ge (m b : ℕ) : m ≤ findPrimeFromC m b := by
  induction b generalizing m with
  | zero => exact Nat.le_refl _
  | succ b ih =>
    unfold findPrimeFromC
    split_ifs with hp
    · exact Nat.le_refl _
    · exact Nat.le_trans (Nat.le_succ _) (ih (m + 1))

/-- `nthPrimeC` is strictly positive for every input. -/
lemma nthPrimeC_pos (n : ℕ) : 0 < nthPrimeC n := by
  induction n with
  | zero => decide
  | succ n ih =>
    unfold nthPrimeC
    exact lt_of_lt_of_le (Nat.succ_pos _) (findPrimeFromC_ge _ _)

/-- `nthOddPrimeC` is strictly positive. -/
lemma nthOddPrimeC_pos (n : ℕ) : 0 < nthOddPrimeC n := by
  unfold nthOddPrimeC
  exact nthPrimeC_pos _

/-- `nthOddPrimeC` is non-zero. -/
lemma nthOddPrimeC_ne_zero (n : ℕ) : nthOddPrimeC n ≠ 0 :=
  Nat.pos_iff_ne_zero.mp (nthOddPrimeC_pos n)

/-- Each successor of `nthPrimeC` is strictly greater: the recursion
`nthPrimeC (n+1) = findPrimeFromC (prev+1) _` returns at least `prev+1`. -/
lemma nthPrimeC_succ_ge (n : ℕ) :
    nthPrimeC n + 1 ≤ nthPrimeC (n + 1) := by
  show nthPrimeC n + 1 ≤
    findPrimeFromC (nthPrimeC n + 1) (nthPrimeC n + 2)
  exact findPrimeFromC_ge _ _

/-- `nthPrimeC (n+1) ≠ 1`: a successor is at least `prev+1 ≥ 2`. -/
lemma nthPrimeC_succ_ne_one (n : ℕ) : nthPrimeC (n + 1) ≠ 1 := by
  intro h
  have h_ge := nthPrimeC_succ_ge n
  have h_prev_pos : 0 < nthPrimeC n := nthPrimeC_pos n
  rw [h] at h_ge
  exact Nat.lt_irrefl 0 (Nat.lt_of_lt_of_le h_prev_pos (Nat.le_of_succ_le_succ h_ge))

/-- `nthOddPrimeC n ≠ 1` for all `n`. -/
lemma nthOddPrimeC_ne_one (n : ℕ) : nthOddPrimeC n ≠ 1 := by
  unfold nthOddPrimeC
  exact nthPrimeC_succ_ne_one n

/-- Strict monotonicity of `nthPrimeC`: `m < n → nthPrimeC m < nthPrimeC n`.
This is the choice-free peer of `primeIndexedAtom_strictMono`. -/
lemma nthPrimeC_lt_of_lt :
    ∀ {m n : ℕ}, m < n → nthPrimeC m < nthPrimeC n := by
  intro m n h
  induction n with
  | zero => exact absurd h (Nat.not_lt_zero _)
  | succ n ih =>
    have h_step : nthPrimeC n < nthPrimeC (n + 1) :=
      Nat.lt_of_succ_le (nthPrimeC_succ_ge n)
    rcases Nat.lt_succ_iff_lt_or_eq.mp h with hlt | heq
    · exact lt_trans (ih hlt) h_step
    · subst heq
      exact h_step

/-- `nthPrimeC` is strictly monotone — packaged in `StrictMono` form. -/
lemma nthPrimeC_strictMono : StrictMono nthPrimeC := fun _ _ h => nthPrimeC_lt_of_lt h

/-- `nthPrimeC` is injective. -/
lemma nthPrimeC_injective : Function.Injective nthPrimeC :=
  nthPrimeC_strictMono.injective

/-- Strict monotonicity of `nthOddPrimeC`. The choice-free peer of
`primeIndexedAtom_strictMono` for the odd-only sequence. -/
lemma nthOddPrimeC_strictMono : StrictMono nthOddPrimeC := by
  intro m n h_mn
  unfold nthOddPrimeC
  exact nthPrimeC_lt_of_lt (Nat.succ_lt_succ h_mn)

/-- `nthOddPrimeC` is injective. -/
lemma nthOddPrimeC_injective : Function.Injective nthOddPrimeC :=
  nthOddPrimeC_strictMono.injective

/-!
## Variable Prime

`variablePrime` maps each variable index to a unique prime number via
`nthPrimeComputable`. Each variable maps to one prime, regardless of
polarity. `x₀` and `¬x₀` share the same prime — the sign is carried
separately as a Bool.
-/

/-- The prime for a variable index. Each variable maps to one prime,
regardless of polarity. `x₀` and `¬x₀` share the same prime. -/
def variablePrime {k : ℕ} (idx : Fin k) : ℕ :=
  nthPrimeComputable idx.val

/-- `Literal.toNat` is injective. -/
lemma Literal.toNat_injective {k : ℕ} :
    Function.Injective (@Literal.toNat k) := by
  intro ⟨idx₁, pol₁⟩ ⟨idx₂, pol₂⟩ h
  simp only [Literal.toNat] at h
  -- Choice-free (omega carries Classical.choice on Lean ≥ 4.37): polarity by parity,
  -- index by cancelling the common summand and the factor 2.
  have h_pol : pol₁ = pol₂ := by
    have hmod := congrArg (· % 2) h
    cases pol₁ <;> cases pol₂
    · rfl
    · exfalso
      change (2 * idx₁.val + 0) % 2 = (2 * idx₂.val + 1) % 2 at hmod
      rw [Nat.mul_add_mod, Nat.mul_add_mod] at hmod
      exact absurd hmod (by decide)
    · exfalso
      change (2 * idx₁.val + 1) % 2 = (2 * idx₂.val + 0) % 2 at hmod
      rw [Nat.mul_add_mod, Nat.mul_add_mod] at hmod
      exact absurd hmod (by decide)
    · rfl
  subst h_pol
  have h_idx : idx₁.val = idx₂.val := by
    cases pol₁
    · change 2 * idx₁.val + 0 = 2 * idx₂.val + 0 at h
      exact Nat.eq_of_mul_eq_mul_left (by decide) (Nat.add_right_cancel h)
    · change 2 * idx₁.val + 1 = 2 * idx₂.val + 1 at h
      exact Nat.eq_of_mul_eq_mul_left (by decide) (Nat.add_right_cancel h)
  congr 1; exact Fin.ext h_idx

/-- Clause composite: product of variable primes in the clause. -/
def clauseComposite {k : ℕ} (clause : Clause k) : ℕ :=
  (clause.map (fun lit => variablePrime lit.particle_idx)).prod

/-- Global composite: product of ALL variable primes in the CNF. -/
def cnfComposite {k : ℕ} (cnf : List (List (Literal k))) : ℕ :=
  ((cnf.flatMap id).map (fun lit => variablePrime lit.particle_idx)).prod

/-- A Clause is a Composite Number (product of its literals). -/
abbrev ClauseComposite := ℕ

/-- Encode a clause as a composite number (product of its literal codes). -/
def ClauseToComposite {k : ℕ} (clause : Clause k) : ClauseComposite :=
  (clause.map LiteralToPrime).prod

/-- A CNF is a list of Composites. -/
def CNFToNumberList {k : ℕ} (cnf : SyntacticCNF k) : List ClauseComposite :=
  cnf.map ClauseToComposite

/-!
## Prime Dictionary

The deduplicated list of variable primes from a CNF. One prime per variable
that appears, regardless of polarity. Used by `StandardComplexity.lean` for
prime atom detection.
-/

/-- Extract the variable primes from a clause (ignoring polarity). -/
def clauseVariablePrimes {k : ℕ} (clause : Clause k) : List ℕ :=
  clause.map (fun lit => variablePrime lit.particle_idx)

/-- The prime dictionary: deduplicated variable primes from the CNF.
One prime per variable that appears, regardless of polarity.
Every entry is a genuine prime -- a vector, not a scalar. -/
def allVectors {k : ℕ} (cnf : SyntacticCNF k) : List ℕ :=
  (cnf.flatMap clauseVariablePrimes).eraseDups

/-- Backward-compatible alias: the deduplicated prime atoms. -/
abbrev cnfPrimeAtoms {k : ℕ} (cnf : SyntacticCNF k) : List ℕ :=
  allVectors cnf

/-- Does the CNF have extractable prime atoms? Returns `true` iff
at least one prime vector appears across the CNF's clauses. -/
def hasExtractableAtoms {k : ℕ} (cnf : SyntacticCNF k) : Bool :=
  (allVectors cnf).length > 0

set_option linter.flexible false in
/-- If `hasExtractableAtoms` returns `true`, the CNF has prime atoms. -/
theorem hasExtractableAtoms_sound {k : ℕ} (cnf : SyntacticCNF k)
    (h : hasExtractableAtoms cnf = true) :
    (cnfPrimeAtoms cnf).length > 0 := by
  simp [hasExtractableAtoms] at h
  exact h

set_option linter.flexible false in
/-- If the CNF has clauses with literals, then
`hasExtractableAtoms` returns `true`. -/
theorem hasExtractableAtoms_complete {k : ℕ} (cnf : SyntacticCNF k)
    (h : (cnfPrimeAtoms cnf).length > 0) :
    hasExtractableAtoms cnf = true := by
  simp [hasExtractableAtoms]
  exact h

/-- `hasExtractableAtoms` iff the CNF has at least one prime atom. -/
theorem hasExtractableAtoms_iff {k : ℕ} (cnf : SyntacticCNF k) :
    (cnfPrimeAtoms cnf).length > 0 ↔
    hasExtractableAtoms cnf = true :=
  ⟨hasExtractableAtoms_complete cnf, hasExtractableAtoms_sound cnf⟩

end InformationTheory
