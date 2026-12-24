-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import Mathlib.Data.Nat.Prime.Infinite
public import Mathlib.Data.Nat.Find
public import Mathlib.Logic.Equiv.Defs
public import Mathlib.Data.Nat.Factorization.Defs
public import Mathlib.NumberTheory.Chebyshev
public import InformationTheory.EntropyNumber.Basic
public import InformationTheory.Transport.EntropyNumber.LFTA
import InformationTheory.Complexity.CNF.Prime

/-!
# The prime coder

A stream `s : ℕ → Bool` of cells has a mass (`mass s t`, the occupied cells among the first t);
the coder for a decidable predicate `P` emits at a cell when the cell is occupied and the new mass
is a `P`-number (`Emission`). On a stream of unbounded mass the code is a bijection onto the
`P`-numbers (`code_bijective`, `emissionEquiv`), and composed with the constructive enumeration
`natEquivC` and `entropyNatEquivNat` it is `coderEquivEntropyNatC`, whose prime instance is
`primeCoderChain`.

The log side is Mathlib's exponent-vector space (`logEquivVec`), on which `log_add` is vector
addition (`logEquivVec_log_add`). On a stream of unbounded mass the codes `≤ x` are the primes
`≤ x` (`codesUpTo_eq`) and their information is Chebyshev's `θ x` (`emittedInfo_eq_theta`).
The twin: `PrimeCodingTheorem s` (the coder's ledger and the cell count agree to `k` bits past
some cell, for every `k`) is the prime number theorem in the `θ` form, `PNT_theta` (`twin_iff`);
`PrimeCodingTheoremEquiv` is the same `Iff` as an `Equiv`.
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

namespace PrimeCodingTheorem
open InformationTheory

/-! ## The coder -/

section Coder

variable (P : ℕ → Prop) [DecidablePred P] (s : ℕ → Bool)

/-- The mass after t cells: one per occupied cell. -/
def mass : ℕ → ℕ
  | 0 => 0
  | t + 1 => mass t + (if s t then 1 else 0)

theorem mass_succ (t : ℕ) : mass s (t + 1) = mass s t + (if s t then 1 else 0) := rfl

theorem mass_succ_of_true {t : ℕ} (h : s t = true) : mass s (t + 1) = mass s t + 1 := by
  simp [mass, h]

theorem mass_succ_of_false {t : ℕ} (h : s t = false) : mass s (t + 1) = mass s t := by
  simp [mass, h]

theorem mass_le_succ (t : ℕ) : mass s t ≤ mass s (t + 1) := by
  rw [mass_succ]; exact Nat.le_add_right _ _

theorem mass_succ_le (t : ℕ) : mass s (t + 1) ≤ mass s t + 1 := by
  rw [mass_succ]; split <;> omega

theorem mass_mono_le {a b : ℕ} (h : a ≤ b) : mass s a ≤ mass s b := by
  induction h with
  | refl => exact Nat.le_refl _
  | step _ ih => exact Nat.le_trans ih (mass_le_succ s _)

/-- The coder emits at cell t when the cell is occupied and the new mass satisfies P. -/
def emits (t : ℕ) : Prop := s t = true ∧ P (mass s (t + 1))

instance : DecidablePred (emits P s) := fun t => by unfold emits; infer_instance

omit [DecidablePred P] in
/-- Two emissions with the same code are the same cell. -/
theorem emits_injective {t₁ t₂ : ℕ} (h₁ : emits P s t₁) (h₂ : emits P s t₂)
    (h : mass s (t₁ + 1) = mass s (t₂ + 1)) : t₁ = t₂ := by
  by_contra hne
  rcases Nat.lt_or_gt_of_ne hne with hlt | hlt
  · have h3 : mass s (t₁ + 1) ≤ mass s t₂ := mass_mono_le s (Nat.succ_le_of_lt hlt)
    have h4 := mass_succ_of_true s h₂.1
    omega
  · have h3 : mass s (t₂ + 1) ≤ mass s t₁ := mass_mono_le s (Nat.succ_le_of_lt hlt)
    have h4 := mass_succ_of_true s h₁.1
    omega

/-- A mass that grows without bound passes through every value. -/
theorem mass_hits (hu : ∀ n, ∃ t, n ≤ mass s t) (v : ℕ) : ∃ t, mass s t = v := by
  have hex : ∃ t, v ≤ mass s t := hu v
  refine ⟨Nat.find hex, ?_⟩
  have h0 : v ≤ mass s (Nat.find hex) := Nat.find_spec hex
  rcases Nat.eq_zero_or_pos (Nat.find hex) with hz | hpos
  · rw [hz] at h0 ⊢
    have hv : v = 0 := Nat.le_zero.mp h0
    rw [hv]; rfl
  · have hmin : ¬ v ≤ mass s (Nat.find hex - 1) := Nat.find_min hex (Nat.sub_lt hpos Nat.one_pos)
    have hstep : mass s (Nat.find hex) ≤ mass s (Nat.find hex - 1) + 1 := by
      have := mass_succ_le s (Nat.find hex - 1)
      rwa [Nat.sub_add_cancel hpos] at this
    have hlt : mass s (Nat.find hex - 1) < v := Nat.lt_of_not_le hmin
    exact Nat.le_antisymm (Nat.le_trans hstep (Nat.succ_le_of_lt hlt)) h0

omit [DecidablePred P] in
/-- Every P-number is emitted, at the cell where the mass first reaches it. -/
theorem emits_surjective (hP0 : ¬ P 0) (hu : ∀ n, ∃ t, n ≤ mass s t) {p : ℕ} (hp : P p) :
    ∃ t, emits P s t ∧ mass s (t + 1) = p := by
  have hex : ∃ t, mass s t = p := mass_hits s hu p
  have hspec : mass s (Nat.find hex) = p := Nat.find_spec hex
  have hpos : 0 < Nat.find hex := by
    rcases Nat.eq_zero_or_pos (Nat.find hex) with hz | hz
    · exfalso
      rw [hz] at hspec
      have h0 : (0 : ℕ) = p := hspec
      exact hP0 (h0 ▸ hp)
    · exact hz
  have hprev : ¬ mass s (Nat.find hex - 1) = p :=
    Nat.find_min hex (Nat.sub_lt hpos Nat.one_pos)
  refine ⟨Nat.find hex - 1, ⟨?_, ?_⟩, ?_⟩
  · by_contra hf
    have hf' : s (Nat.find hex - 1) = false := Bool.eq_false_iff.mpr hf
    have hm := mass_succ_of_false s hf'
    rw [Nat.sub_add_cancel hpos] at hm
    exact hprev (hm.symm.trans hspec)
  · rw [Nat.sub_add_cancel hpos, hspec]; exact hp
  · rw [Nat.sub_add_cancel hpos, hspec]

/-- An emission: a cell at which the coder emits. -/
def Emission := { t : ℕ // emits P s t }

/-- The code emitted: the new mass, a P-number. -/
def code (e : Emission P s) : { p : ℕ // P p } := ⟨mass s (e.1 + 1), e.2.2⟩

omit [DecidablePred P] in
theorem code_bijective (hP0 : ¬ P 0) (hu : ∀ n, ∃ t, n ≤ mass s t) :
    Function.Bijective (code P s) := by
  constructor
  · intro e₁ e₂ h
    exact Subtype.ext (emits_injective P s e₁.2 e₂.2 (congrArg Subtype.val h))
  · intro p
    obtain ⟨t, ht, hm⟩ := emits_surjective P s hP0 hu p.2
    exact ⟨⟨t, ht⟩, Subtype.ext hm⟩

/-- The emission time of a P-number: the first cell at which the coder emits it. Constructive
(`Nat.find` on a decidable predicate), given that the mass is unbounded. -/
def emissionTime (hP0 : ¬ P 0) (hu : ∀ n, ∃ t, n ≤ mass s t) (p : { p : ℕ // P p }) : ℕ :=
  Nat.find (emits_surjective P s hP0 hu p.2)

theorem emissionTime_spec (hP0 : ¬ P 0) (hu : ∀ n, ∃ t, n ≤ mass s t) (p : { p : ℕ // P p }) :
    emits P s (emissionTime P s hP0 hu p) ∧ mass s (emissionTime P s hP0 hu p + 1) = p.1 :=
  Nat.find_spec (emits_surjective P s hP0 hu p.2)

/-- Emissions ≃ P-numbers, by the code, with the emission time as the explicit inverse. No choice. -/
def emissionEquiv (hP0 : ¬ P 0) (hu : ∀ n, ∃ t, n ≤ mass s t) : Emission P s ≃ { p : ℕ // P p } where
  toFun := code P s
  invFun := fun p => ⟨emissionTime P s hP0 hu p, (emissionTime_spec P s hP0 hu p).1⟩
  left_inv := fun e => Subtype.ext
    (emits_injective P s (emissionTime_spec P s hP0 hu (code P s e)).1 e.2
      ((emissionTime_spec P s hP0 hu (code P s e)).2 :
        mass s (emissionTime P s hP0 hu (code P s e) + 1) = mass s (e.1 + 1)))
  right_inv := fun p => Subtype.ext (emissionTime_spec P s hP0 hu p).2

/-! ### The constructive enumeration: `Nat.find` forward, a count back. -/

/-- The number of P-numbers below n. -/
def countP : ℕ → ℕ
  | 0 => 0
  | n + 1 => countP n + if P n then 1 else 0

theorem countP_succ (n : ℕ) : countP P (n + 1) = countP P n + if P n then 1 else 0 := rfl

theorem countP_mono_le {a b : ℕ} (h : a ≤ b) : countP P a ≤ countP P b := by
  induction h with
  | refl => exact Nat.le_refl _
  | step _ ih => exact Nat.le_trans ih (by rw [countP_succ]; exact Nat.le_add_right _ _)

theorem count_of_none {q q' : ℕ} (hq : q ≤ q') (h : ∀ r, q ≤ r → r < q' → ¬ P r) :
    countP P q' = countP P q := by
  induction hq with
  | refl => rfl
  | @step m hle ih =>
    have hm : ¬ P m := h m hle (Nat.lt_succ_self m)
    rw [countP_succ, if_neg hm, Nat.add_zero]
    exact ih (fun r hr hrm => h r hr (Nat.lt_succ_of_lt hrm))

theorem exists_count_eq (hex : ∀ a : ℕ, ∃ p, a < p ∧ P p) (n : ℕ) :
    ∃ q, P q ∧ countP P q = n := by
  induction n with
  | zero =>
    obtain ⟨p, -, hp⟩ := hex 0
    have hex0 : ∃ q, P q := ⟨p, hp⟩
    refine ⟨Nat.find hex0, Nat.find_spec hex0, ?_⟩
    rw [count_of_none P (Nat.zero_le _) (fun r _ hr => Nat.find_min hex0 hr)]
    rfl
  | succ n ih =>
    obtain ⟨q, hq, hc⟩ := ih
    have hex' : ∃ r, q < r ∧ P r := hex q
    refine ⟨Nat.find hex', (Nat.find_spec hex').2, ?_⟩
    have hlt : q + 1 ≤ Nat.find hex' := (Nat.find_spec hex').1
    have hnone : ∀ r, q + 1 ≤ r → r < Nat.find hex' → ¬ P r :=
      fun r hr hr' hP => Nat.find_min hex' hr' ⟨Nat.lt_of_succ_le hr, hP⟩
    rw [count_of_none P hlt hnone, countP_succ, if_pos hq, hc]

/-- The n-th P-number: the least P-number with exactly n P-numbers below it. Computable. -/
def nthP (hex : ∀ a : ℕ, ∃ p, a < p ∧ P p) (n : ℕ) : ℕ := Nat.find (exists_count_eq P hex n)

theorem nthP_spec (hex : ∀ a : ℕ, ∃ p, a < p ∧ P p) (n : ℕ) :
    P (nthP P hex n) ∧ countP P (nthP P hex n) = n :=
  Nat.find_spec (exists_count_eq P hex n)

theorem nthP_count (hex : ∀ a : ℕ, ∃ p, a < p ∧ P p) {p : ℕ} (hp : P p) :
    nthP P hex (countP P p) = p := by
  have hle : nthP P hex (countP P p) ≤ p := Nat.find_min' _ ⟨hp, rfl⟩
  rcases Nat.lt_or_eq_of_le hle with hlt | heq
  · exfalso
    have h1 : countP P (nthP P hex (countP P p) + 1) ≤ countP P p :=
      countP_mono_le P (Nat.succ_le_of_lt hlt)
    rw [countP_succ, if_pos (nthP_spec P hex _).1, (nthP_spec P hex _).2] at h1
    omega
  · exact heq

/-- ℕ ≃ the P-numbers, constructively: forward by `nthP`, back by `countP`. -/
def natEquivC (hex : ∀ a : ℕ, ∃ p, a < p ∧ P p) : ℕ ≃ { p : ℕ // P p } where
  toFun n := ⟨nthP P hex n, (nthP_spec P hex n).1⟩
  invFun x := countP P x.1
  left_inv n := (nthP_spec P hex n).2
  right_inv x := Subtype.ext (nthP_count P hex x.2)

/-- **The coder's bijection onto the tree's `EntropyNat`, constructively.** Hypotheses: `P`
decidable, `¬ P 0`, `P` unbounded (as a witness-giving statement), the mass unbounded. -/
def coderEquivEntropyNatC (hex : ∀ a : ℕ, ∃ p, a < p ∧ P p) (hP0 : ¬ P 0)
    (hu : ∀ n, ∃ t, n ≤ mass s t) : Emission P s ≃ EntropyNat :=
  (emissionEquiv P s hP0 hu).trans ((natEquivC P hex).symm.trans entropyNatEquivNat.symm)

end Coder

/-! ### The prime instance -/

theorem not_prime_zero' : ¬ Nat.Prime 0 := Nat.not_prime_zero

theorem prime_unbounded : ∀ a : ℕ, ∃ p, a < p ∧ Nat.Prime p := fun a =>
  let ⟨p, hle, hp⟩ := InformationTheory.exists_prime_ge_C (a + 1)
  ⟨p, hle, hp⟩

/-- The prime coder's emissions ≃ the tree's `EntropyNat`. -/
def primeCoderChain (s : ℕ → Bool) (hu : ∀ n, ∃ t, n ≤ mass s t) :
    Emission Nat.Prime s ≃ EntropyNat :=
  coderEquivEntropyNatC Nat.Prime s prime_unbounded not_prime_zero' hu

/-! ## The unique codes and the vector space -/

section Atoms

/-- The source of a sum of logs is the product of the sources (by definition of `log_add`). -/
theorem src_log_add (a b : ConstructibleLog) : (log_add a b).src = a.src * b.src := rfl

/-- Mathlib's target type of `Nat.factorizationEquiv`, named: the finitely supported exponent vectors
over the primes. -/
abbrev Vec := {f : ℕ →₀ ℕ // ∀ p ∈ f.support, Nat.Prime p}

/-- The log side IS the exponent-vector space: `logEquivPNat` then Mathlib's `factorizationEquiv`. -/
def logEquivVec : ConstructibleLog ≃ Vec := logEquivPNat.trans Nat.factorizationEquiv

/-- The vector of a log is the factorization of its source. -/
theorem logEquivVec_apply (c : ConstructibleLog) : (logEquivVec c).1 = (c.src : ℕ).factorization :=
  rfl

/-- **Log(P·Q) = Log(P) + Log(Q) in the vector space:** `log_add` is vector addition
(`Nat.factorization_mul`, both sources nonzero). -/
theorem logEquivVec_log_add (a b : ConstructibleLog) :
    (logEquivVec (log_add a b)).1 = (logEquivVec a).1 + (logEquivVec b).1 := by
  rw [logEquivVec_apply, logEquivVec_apply, logEquivVec_apply, src_log_add, PNat.mul_coe,
    Nat.factorization_mul a.src.ne_zero b.src.ne_zero]

end Atoms

/-! ## The output in the code clock -/

section CodeClock

variable (s : ℕ → Bool)

/-- The prime p is emitted on s: some cell emits it. -/
def Emitted (p : ℕ) : Prop := ∃ t, emits Nat.Prime s t ∧ mass s (t + 1) = p

open Classical in
/-- The codes ≤ x emitted on s. Classical as a Finset (whether a given p is ever emitted is not
decidable from s alone); `codesUpTo_eq` identifies it, for every stream of unbounded mass, with the
primes ≤ x. -/
noncomputable def codesUpTo (x : ℕ) : Finset ℕ := (Finset.range (x + 1)).filter (Emitted s)

/-- On a stream of unbounded mass, emitted ↔ prime (`emits_surjective`, and a code is a prime). -/
theorem emitted_iff_prime (hu : ∀ n, ∃ t, n ≤ mass s t) (p : ℕ) : Emitted s p ↔ Nat.Prime p :=
  ⟨fun ⟨_, ht, hm⟩ => hm ▸ ht.2, fun hp => emits_surjective Nat.Prime s not_prime_zero' hu hp⟩

/-- **The codes ≤ x are the primes ≤ x**, on every stream of unbounded mass. -/
theorem codesUpTo_eq (hu : ∀ n, ∃ t, n ≤ mass s t) (x : ℕ) :
    codesUpTo s x = (Finset.range (x + 1)).filter Nat.Prime := by
  ext p
  simp only [codesUpTo, Finset.mem_filter]
  rw [emitted_iff_prime s hu p]

/-- The information of the codes ≤ x emitted on s, in nats: Σ log p over the codes. -/
noncomputable def emittedInfo (x : ℕ) : ℝ := ∑ p ∈ codesUpTo s x, Real.log p

/-- **The emitted information is θ(x)** (Chebyshev), on every stream of unbounded mass. -/
theorem emittedInfo_eq_theta (hu : ∀ n, ∃ t, n ≤ mass s t) (x : ℕ) :
    emittedInfo s x = Chebyshev.theta x := by
  unfold emittedInfo
  rw [codesUpTo_eq s hu x, Chebyshev.theta_eq_sum_Icc, Nat.floor_natCast,
    ← Nat.range_succ_eq_Icc_zero]

end CodeClock

/-! ## The constructive twin of the rate, and the explicit Equiv -/

section Twin

open Real Filter Topology Chebyshev
open scoped Chebyshev

/-- The prime number theorem in the ledgers' words: space over time tends to 1. -/
def PNT_theta : Prop := Tendsto (fun x : ℝ => θ x / x) atTop (𝓝 1)

set_option linter.dupNamespace false in
/-- **The prime coding theorem, the constructive twin of the rate.** The coder's own ledger on the
coder's own clock: for every read width k there is a cell x₀ past which the ledger and the cell
count agree to k bits (the read hides changes below its last bit). The namespace and this Prop
share the name `PrimeCodingTheorem`; the duplicate-namespace linter is silenced for this one
declaration. -/
def PrimeCodingTheorem (s : ℕ → Bool) : Prop :=
  ∀ k : ℕ, ∃ x₀ : ℕ, ∀ x ≥ x₀, |emittedInfo s x - x| * 2 ^ k < x

/-- **The explicit Equiv, as an Iff.** The twin is the prime number theorem in the ledgers' words.
Route: `emittedInfo s x` is `θ x` (`emittedInfo_eq_theta`); (←) `Metric.tendsto_atTop` with ε = 2^(−k), restricted to
natural x; (→) from the ℕ-indexed statement to real x via `theta_eq_theta_coe_floor`,
`Nat.floor_le`, `Nat.lt_floor_add_one`: with n = ⌊x⌋₊, `|θ n − x| ≤ |θ n − n| + 1 < n / 2^k + 1 ≤
x / 2^k + 1`, and k, N chosen so that this is below ε · x. -/
theorem twin_iff (s : ℕ → Bool) (hu : ∀ n, ∃ t, n ≤ mass s t) :
    PrimeCodingTheorem s ↔ PNT_theta := by
  have hrw : PrimeCodingTheorem s ↔
      ∀ k : ℕ, ∃ x₀ : ℕ, ∀ x ≥ x₀, |θ (x : ℝ) - x| * 2 ^ k < x := by
    unfold PrimeCodingTheorem
    simp only [emittedInfo_eq_theta s hu]
  rw [hrw]
  unfold PNT_theta
  rw [Metric.tendsto_atTop]
  constructor
  · -- (→): the ℕ-indexed statement gives the real limit.
    intro h ε hε
    obtain ⟨k, hk⟩ := pow_unbounded_of_one_lt (2 / ε) (by norm_num : (1 : ℝ) < 2)
    obtain ⟨x₀, hx₀⟩ := h k
    refine ⟨max (x₀ : ℝ) (2 / ε), fun x hx => ?_⟩
    have hx₀' : (x₀ : ℝ) ≤ x := le_trans (le_max_left _ _) hx
    have hxε : 2 / ε ≤ x := le_trans (le_max_right _ _) hx
    have hxpos : 0 < x := lt_of_lt_of_le (div_pos two_pos hε) hxε
    obtain ⟨n, hn⟩ : ∃ n : ℕ, n = ⌊x⌋₊ := ⟨_, rfl⟩
    have hn_le : (n : ℝ) ≤ x := hn ▸ Nat.floor_le hxpos.le
    have hx_lt : x < n + 1 := hn ▸ Nat.lt_floor_add_one x
    have hn_ge : x₀ ≤ n := hn ▸ Nat.le_floor hx₀'
    have hbound : |θ (n : ℝ) - n| * 2 ^ k < n := hx₀ n hn_ge
    rw [Real.dist_eq, theta_eq_theta_coe_floor x, ← hn]
    have h2k : (0 : ℝ) < 2 ^ k := by positivity
    have hsplit : θ (n : ℝ) / x - 1 = (θ (n : ℝ) - x) / x := by field_simp
    rw [hsplit, abs_div, abs_of_pos hxpos, div_lt_iff₀ hxpos]
    have h1 : |θ (n : ℝ) - x| ≤ |θ (n : ℝ) - n| + 1 := by
      have hnx : |(n : ℝ) - x| ≤ 1 := by
        rw [abs_le]; constructor <;> linarith
      calc |θ (n : ℝ) - x| ≤ |θ (n : ℝ) - n| + |(n : ℝ) - x| := abs_sub_le _ _ _
        _ ≤ |θ (n : ℝ) - n| + 1 := by linarith
    have h2 : |θ (n : ℝ) - n| < n / 2 ^ k := by rwa [lt_div_iff₀ h2k]
    have h3 : (n : ℝ) / 2 ^ k ≤ x / 2 ^ k := div_le_div_of_nonneg_right hn_le h2k.le
    have h4' : (1 : ℝ) < 2 ^ k * (ε / 2) := by
      have := (div_lt_iff₀ hε).mp hk
      linarith
    have h4 : x / 2 ^ k < x * (ε / 2) := by
      rw [div_lt_iff₀ h2k]
      calc x = x * 1 := (mul_one x).symm
        _ < x * (2 ^ k * (ε / 2)) := mul_lt_mul_of_pos_left h4' hxpos
        _ = x * (ε / 2) * 2 ^ k := by ring
    have h5 : (1 : ℝ) ≤ x * (ε / 2) := by
      have := (div_le_iff₀ hε).mp hxε
      linarith
    calc |θ (n : ℝ) - x| ≤ |θ (n : ℝ) - n| + 1 := h1
      _ < n / 2 ^ k + 1 := by linarith
      _ ≤ x / 2 ^ k + 1 := by linarith
      _ < x * (ε / 2) + x * (ε / 2) := by linarith
      _ = ε * x := by ring
  · -- (←): the real limit at ε = 2^(−k), read at natural x.
    intro h k
    have h2k : (0 : ℝ) < 2 ^ k := by positivity
    have hε : (0 : ℝ) < 1 / 2 ^ k := by positivity
    obtain ⟨N, hN⟩ := h (1 / 2 ^ k) hε
    refine ⟨⌈N⌉₊ + 1, fun x hx => ?_⟩
    have hceil : (⌈N⌉₊ : ℝ) ≤ x := by exact_mod_cast Nat.le_of_succ_le hx
    have hxN : N ≤ (x : ℝ) := le_trans (Nat.le_ceil N) hceil
    have hxpos : (0 : ℝ) < x := by
      exact_mod_cast Nat.lt_of_lt_of_le (Nat.succ_pos _) hx
    have hd := hN x hxN
    rw [Real.dist_eq] at hd
    have hsplit : θ (x : ℝ) / x - 1 = (θ (x : ℝ) - x) / x := by field_simp
    rw [hsplit, abs_div, abs_of_pos hxpos, div_lt_iff₀ hxpos] at hd
    calc |θ (x : ℝ) - x| * 2 ^ k < (1 / 2 ^ k * x) * 2 ^ k := mul_lt_mul_of_pos_right hd h2k
      _ = x := by field_simp

/-- The Iff as an `Equiv` of subtypes (`Equiv.subtypeEquivRight`), so the chain's last link has the
same shape as the others. -/
def PrimeCodingTheoremEquiv (s : ℕ → Bool) (hu : ∀ n, ∃ t, n ≤ mass s t) :
    { _u : Unit // PrimeCodingTheorem s } ≃ { _u : Unit // PNT_theta } :=
  Equiv.subtypeEquivRight (fun _ => twin_iff s hu)

end Twin

end PrimeCodingTheorem
