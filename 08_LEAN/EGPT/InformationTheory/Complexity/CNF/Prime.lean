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
public import Mathlib.Data.Nat.Pairing



/-!
# Prime Encoding for CNF Literals and Clauses

This file defines a prime-indexed encoding of CNF literals and clauses.
The sequence of primes is `primeIndexedAtomC`, built on `Nat.findC` and the choice-free
`exists_prime_ge_C`; clauses are encoded as products of their literal codes.

## Main definitions

* `ClauseComposite` -- type alias for the composite number encoding of a clause.
* `primeIndexedAtomC` -- a strictly increasing sequence of primes.
* `literalAtom` -- a literal's prime: `primeIndexedAtomC` at the literal's `Nat.pair` index.
* `clauseCompositePrime` / `CNFToPrimeNumberList` -- a clause as the product of its literal atoms,
  a CNF as the list of those composites.

## Main results

* `exists_prime_ge_C` -- for every `n` there is a prime `p ≥ n`.
* `primeIndexedAtomC_prime` -- every term in the sequence is prime.
* `primeIndexedAtomC_strictMono` -- the sequence is strictly increasing.
* `primeIndexedAtomC_injective` -- the sequence is injective.
* `primeIndexedAtomC_succ_ge`, `primeIndexedAtomC_min` -- each step is the least prime past the last.
* `pair_injective_C` -- `Nat.pair` is injective.
* `literalAtom_prime`, `literalAtom_injective` -- a literal's atom is prime; distinct literals have
  distinct atoms.

This file is free of choice.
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

/-!
## Computable Prime Sequence

Each literal must map to a unique PRIME — a vector, not a scalar.
The primality test and its decidability instance come first so that
everything below decides `Nat.Prime` choice-free.
-/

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

/-! ## Choice-free primality and prime allocation

The Mathlib `Nat.decidablePrime` instance pulls `Classical.choice` (via
`Nat.minFac` / `Nat.minFac_prime`, which themselves transitively depend on
`Real.log` infrastructure). The Mathlib `Nat.exists_infinite_primes` lemma
also leaks `Classical.choice`. Likewise the canonical
information-theoretic prime decompositions (`PrimeAtoms.primeAtomSum_eq_logb`,
`InformationTheory.EntropyNumber.LFTA`'s `fta_via_information` and `lfta_real`,
`factorial_information_increment`, …) all route
through `Real.logb` and inherit `Classical.choice`.

Translation 1 (`InformationTheory.Isomorphisms.CNF.CNFPolynomialSystem`) and any future
`{propext, Quot.sound}`-only consumer needs a **choice-free** prime
allocator. We therefore provide a local trial-division primality test, a
matching allocator, and the constructive monotonicity lemmas all callers
need. -/

/-! ### The prime sequence on `Nat.findC`

`primeIndexedAtomC` is the sequence of primes, each the least prime past the last, on `Nat.findC`
with a choice-free Euclid existence (`exists_prime_ge_C`) and `primeDecidableC` as its
decidability. -/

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

/-- The sequence of primes, each the least prime past the last, on `Nat.findC` and `exists_prime_ge_C`. -/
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

/-- Each step of `primeIndexedAtomC` is at least one past the last. -/
lemma primeIndexedAtomC_succ_ge (n : ℕ) : primeIndexedAtomC n + 1 ≤ primeIndexedAtomC (n + 1) :=
  (Nat.findC_spec (exists_prime_ge_C (primeIndexedAtomC n + 1))).1

/-- Each step of `primeIndexedAtomC` is the least prime at least one past the last. -/
lemma primeIndexedAtomC_min (n m : ℕ) (hm : m < primeIndexedAtomC (n + 1)) :
    ¬ (primeIndexedAtomC n + 1 ≤ m ∧ Nat.Prime m) :=
  Nat.findC_min (exists_prime_ge_C (primeIndexedAtomC n + 1)) hm

/-! ### The literal atoms

A literal's index is `Nat.pair` of its variable and its polarity bit, the number `Encodable.encode`
gives it, and its atom is the prime at
that index. Mathlib's `Nat.unpair_pair` prints `Classical.choice`, so the pairing is shown
injective here from the two squares that bracket it. -/

private theorem pair_of_lt {a b : ℕ} (h : a < b) : Nat.pair a b = b * b + a := by
  unfold Nat.pair; exact ite_eq_left_of_eq_true _ _ (eq_true h)

private theorem pair_of_not_lt {a b : ℕ} (h : ¬ a < b) : Nat.pair a b = a * a + a + b := by
  unfold Nat.pair; exact ite_eq_right_of_eq_false _ _ (eq_false h)

private theorem succ_mul_succ (m : ℕ) : (m + 1) * (m + 1) = m * m + m + m + 1 := by
  rw [Nat.add_mul, Nat.mul_add, Nat.mul_one, Nat.one_mul]; rfl

/-- Two squares bracket at most one number's square root: `m*m ≤ v < (m+1)*(m+1)` fixes `m`. -/
private theorem sq_bracket_unique {m n v : ℕ} (hm : m * m ≤ v) (hm' : v < (m + 1) * (m + 1))
    (hn : n * n ≤ v) (hn' : v < (n + 1) * (n + 1)) : m = n := by
  rcases Nat.lt_trichotomy m n with h | h | h
  · exact absurd (Nat.lt_of_lt_of_le hm' (Nat.le_trans (Nat.mul_self_le_mul_self h) hn))
      (Nat.lt_irrefl v)
  · exact h
  · exact absurd (Nat.lt_of_lt_of_le hn' (Nat.le_trans (Nat.mul_self_le_mul_self h) hm))
      (Nat.lt_irrefl v)

/-- `Nat.pair` is injective: the larger coordinate is the square root of the value (both values
lie between its square and the next), the branch is fixed by the remainder. -/
theorem pair_injective_C {a b c d : ℕ} (h : Nat.pair a b = Nat.pair c d) : a = c ∧ b = d := by
  have lo1 : ∀ {x y : ℕ}, x < y → y * y ≤ Nat.pair x y ∧ Nat.pair x y < (y + 1) * (y + 1) :=
    fun {x y} hxy => by
      rw [pair_of_lt hxy, succ_mul_succ]
      exact ⟨Nat.le_add_right _ _, Nat.lt_succ_of_le (Nat.add_le_add_left
        (Nat.le_trans (Nat.le_of_lt hxy) (Nat.le_add_left y y)) _ |>.trans (by rw [Nat.add_assoc]))⟩
  have lo2 : ∀ {x y : ℕ}, ¬ x < y → x * x ≤ Nat.pair x y ∧ Nat.pair x y < (x + 1) * (x + 1) :=
    fun {x y} hxy => by
      rw [pair_of_not_lt hxy, succ_mul_succ, Nat.add_assoc (x * x)]
      exact ⟨Nat.le_add_right _ _, Nat.lt_succ_of_le (Nat.add_le_add_left
        (Nat.add_le_add_left (Nat.le_of_not_lt hxy) _) _ |>.trans (by rw [Nat.add_assoc]))⟩
  by_cases hab : a < b <;> by_cases hcd : c < d
  · have hm := sq_bracket_unique (lo1 hab).1 (lo1 hab).2 (h ▸ (lo1 hcd).1) (h ▸ (lo1 hcd).2)
    subst hm
    rw [pair_of_lt hab, pair_of_lt hcd] at h
    exact ⟨Nat.add_left_cancel h, rfl⟩
  · have hm := sq_bracket_unique (lo1 hab).1 (lo1 hab).2 (h ▸ (lo2 hcd).1) (h ▸ (lo2 hcd).2)
    subst hm
    rw [pair_of_lt hab, pair_of_not_lt hcd, Nat.add_assoc] at h
    exact absurd (Nat.add_left_cancel h ▸ Nat.le_add_right b d) (Nat.not_le_of_lt hab)
  · have hm := sq_bracket_unique (lo2 hab).1 (lo2 hab).2 (h ▸ (lo1 hcd).1) (h ▸ (lo1 hcd).2)
    subst hm
    rw [pair_of_not_lt hab, pair_of_lt hcd, Nat.add_assoc] at h
    exact absurd (Nat.add_left_cancel h ▸ Nat.le_add_right a b) (Nat.not_le_of_lt hcd)
  · have hm := sq_bracket_unique (lo2 hab).1 (lo2 hab).2 (h ▸ (lo2 hcd).1) (h ▸ (lo2 hcd).2)
    subst hm
    rw [pair_of_not_lt hab, pair_of_not_lt hcd] at h
    exact ⟨rfl, Nat.add_left_cancel h⟩

/--
Prime-indexed atom for literals: the prime of `primeIndexedAtomC` at the literal's `Nat.pair`
index (variable, polarity bit). `x` and `¬x` are distinct primes.
This is the theorem-bearing encoding path used by SAT common-factor proofs.
-/
def literalAtom {k : ℕ} (lit : Literal k) : ℕ :=
  primeIndexedAtomC (Nat.pair lit.particle_idx.val (cond lit.polarity 1 0))

/-- The prime-indexed literal atom is prime. -/
lemma literalAtom_prime {k : ℕ} (lit : Literal k) : Nat.Prime (literalAtom lit) :=
  primeIndexedAtomC_prime _

/-- The prime-indexed literal atom map is injective. -/
lemma literalAtom_injective {k : ℕ} : Function.Injective (@literalAtom k) := by
  intro ⟨i₁, p₁⟩ ⟨i₂, p₂⟩ h
  obtain ⟨hi, hp⟩ := pair_injective_C (primeIndexedAtomC_injective h)
  have hp' : p₁ = p₂ := by
    cases p₁ <;> cases p₂
    · rfl
    · exact Nat.noConfusion hp
    · exact Nat.noConfusion hp
    · rfl
  have hi' : i₁ = i₂ := Fin.ext hi
  rw [hi', hp']

/-- Find the smallest prime `≥ n` (per `isPrimeBool`), searching up to
`bound` steps. The fallback returns `n` if the bound is exhausted; with a
generous bound this branch is unreachable for reasonable inputs. -/
def findPrimeFromC (n bound : ℕ) : ℕ :=
  match bound with
  | 0 => n
  | bound + 1 =>
    if isPrimeBool n then n
    else findPrimeFromC (n + 1) bound

/-- The `n`-th prime, choice-free. Sequence: 2, 3, 5, 7, 11, 13, ... -/
def nthPrimeC : ℕ → ℕ
  | 0 => 2
  | n + 1 =>
    let prev := nthPrimeC n
    findPrimeFromC (prev + 1) (prev + 2)

/-- The `n`-th odd prime, choice-free. Sequence: 3, 5, 7, 11, 13, ... -/
def nthOddPrimeC (n : ℕ) : ℕ := nthPrimeC (n + 1)

/-! ### Choice-free monotonicity and positivity for the `nthPrimeC` allocator

They are the canonical lemmas any choice-free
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

/-- Strict monotonicity of `nthPrimeC`: `m < n → nthPrimeC m < nthPrimeC n`. -/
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

/-- Strict monotonicity of `nthOddPrimeC`. -/
lemma nthOddPrimeC_strictMono : StrictMono nthOddPrimeC := by
  intro m n h_mn
  unfold nthOddPrimeC
  exact nthPrimeC_lt_of_lt (Nat.succ_lt_succ h_mn)

/-- `nthOddPrimeC` is injective. -/
lemma nthOddPrimeC_injective : Function.Injective nthOddPrimeC :=
  nthOddPrimeC_strictMono.injective

/-- A Clause is a Composite Number (product of its literals). -/
abbrev ClauseComposite := ℕ

/--
Clause composite using the prime-indexed atom encoding.
This is used for SAT-compatible common-factor predicates.
-/
def clauseCompositePrime {k : ℕ} (clause : Clause k) : ClauseComposite :=
  (clause.map literalAtom).prod

/-- CNF number list built from prime-indexed clause composites. -/
def CNFToPrimeNumberList {k : ℕ} (cnf : SyntacticCNF k) : List ClauseComposite :=
  cnf.map clauseCompositePrime

end InformationTheory
