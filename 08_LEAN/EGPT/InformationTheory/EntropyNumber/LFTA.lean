-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.EntropyNumber.LogarithmBijective
public import InformationTheory.EntropyNumber.Factorization
public import Mathlib.Data.Nat.Prime.Basic
public import Mathlib.Data.Nat.GCD.Basic
public import Mathlib.Data.Nat.Find
public import Mathlib.Data.Nat.Factors
public import Mathlib.Data.Nat.Factorization.Basic
public import Mathlib.Data.Finsupp.Multiset
public import Mathlib.Data.Multiset.Sort
public import Mathlib.Data.List.Sort
public import Mathlib.Data.PNat.Basic
public import Mathlib.Algebra.BigOperators.Group.List.Basic
public import Mathlib.Analysis.SpecialFunctions.Log.Basic

/-!
# The Log Fundamental Theorem of Arithmetic (LFTA)

The fundamental theorem of arithmetic on Mathlib's positive naturals, in its constructive form
and in its logarithmic readings: an EVALUATOR of the owner `EntropyNat.givesItsOwnPrimes`
(`EntropyNumber/OwnPrimes.lean`, a count gives its own primes; the two agree by
`EntropyNat.boseEquivC_eq_givesItsOwnPrimes`), with an explicit `Equiv` back to Mathlib's
`Nat.factorizationEquiv`.

1. **The constructive FTA, choice-free.** The tree's fuel-bounded trial-division factoriser
   `factorListC` is correct (`factorListC_spec`: product `n`, every element prime,
   non-decreasing), and two sorted prime lists with one product are one list
   (`sorted_primes_unique`, Euclid's lemma by the gcd). Together they give
   `boseEquivC : ℕ+ ≃ PrimeRecord`, forward by trial division, back by the product,
   on `propext` and `Quot.sound` only.
2. **The seam to Mathlib.** `factorListC_perm`: the constructive list is a permutation of
   `Nat.primeFactorsList`. `recordEquivFactorization`: a prime record read as a finitely
   supported exponent function (classical, since `Multiset.toFinsupp` is noncomputable).
   `boseEquivC_trans_eq`: `boseEquivC.trans recordEquivFactorization = Nat.factorizationEquiv`,
   an equality of `Equiv`s, so the constructive factorisation IS Mathlib's.
3. **The one LFTA, choice-free** (`lfta_C`): the constructive logarithm of `n` is the
   `log_add` fold of the constructive logarithms of its prime record, the product fact
   proven from `factorListC_prod`.
4. **The classical readings** (`lfta_real`, `fta_via_information`):
   `log n = Σ_p v_p(n) log p` in `Real.log` and in `Real.logb 2`.

## Main definitions
* `PrimeRecord` — a non-decreasing list of primes (the atoms with multiplicity).
* `boseEquivC` — `ℕ+ ≃ PrimeRecord`, choice-free.
* `recordEquivFactorization` — `PrimeRecord ≃ {f : ℕ →₀ ℕ // ∀ p ∈ f.support, Nat.Prime p}`.
* `primesToPNat` — a list of primes read as a list of positive naturals.

## Main results
* `factorListC_spec`, `factorListC_perm`, `factorListC_count_eq`
* `boseEquivC_trans_eq` — the `Equiv` back to Mathlib's fundamental theorem of arithmetic.
* `lfta_C`, `lfta_real`, `fta_via_information`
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

/-! ### Euclid's lemma without choice -/

theorem prime_dvd_mul_C {p a b : ℕ} (hp : Nat.Prime p) (h : p ∣ a * b) : p ∣ a ∨ p ∣ b := by
  have hg : Nat.gcd p a ∣ p := Nat.gcd_dvd_left p a
  rcases Nat.Prime.eq_one_or_self_of_dvd hp _ hg with h1 | h1
  · have hc : Nat.Coprime p a := Nat.coprime_iff_gcd_eq_one.mpr h1
    exact Or.inr (Nat.Coprime.dvd_of_dvd_mul_left hc h)
  · exact Or.inl (h1 ▸ Nat.gcd_dvd_right p a)

theorem prime_dvd_prod_C {p : ℕ} (hp : Nat.Prime p) :
    ∀ (L : List ℕ), p ∣ L.prod → ∃ q ∈ L, p ∣ q
  | [], h => by
    rw [List.prod_nil] at h
    have := Nat.le_of_dvd Nat.one_pos h
    have := hp.two_le
    omega
  | q :: L, h => by
    rw [List.prod_cons] at h
    rcases prime_dvd_mul_C hp h with h1 | h1
    · exact ⟨q, List.mem_cons.2 (Or.inl rfl), h1⟩
    · obtain ⟨r, hr, hpr⟩ := prime_dvd_prod_C hp L h1
      exact ⟨r, List.mem_cons.2 (Or.inr hr), hpr⟩

/-! ### The least divisor, by `Nat.find` -/

theorem exists_divisor (n : ℕ) (hn : 2 ≤ n) : ∃ m, 2 ≤ m ∧ n % m = 0 := ⟨n, hn, Nat.mod_self n⟩

/-- The least divisor `≥ 2` of `n` (for `2 ≤ n`). -/
def ld (n : ℕ) (hn : 2 ≤ n) : ℕ := Nat.find (exists_divisor n hn)

theorem ld_two_le (n : ℕ) (hn : 2 ≤ n) : 2 ≤ ld n hn := (Nat.find_spec (exists_divisor n hn)).1

theorem ld_dvd (n : ℕ) (hn : 2 ≤ n) : ld n hn ∣ n :=
  Nat.dvd_of_mod_eq_zero (Nat.find_spec (exists_divisor n hn)).2

theorem ld_min (n : ℕ) (hn : 2 ≤ n) {m : ℕ} (hm2 : 2 ≤ m) (hm : m ∣ n) : ld n hn ≤ m :=
  Nat.find_min' _ ⟨hm2, Nat.mod_eq_zero_of_dvd hm⟩

theorem ld_prime (n : ℕ) (hn : 2 ≤ n) : Nat.Prime (ld n hn) := by
  rw [Nat.prime_def]
  refine ⟨ld_two_le n hn, fun e he => ?_⟩
  have hq2 := ld_two_le n hn
  have hqn := ld_dvd n hn
  have hq0 : 0 < ld n hn := by omega
  have he0 : 0 < e := Nat.pos_of_dvd_of_pos he hq0
  rcases Nat.lt_or_ge e 2 with h | h
  · left; omega
  · right
    have h1 : ld n hn ≤ e := ld_min n hn h (Nat.dvd_trans he hqn)
    have h2 : e ≤ ld n hn := Nat.le_of_dvd hq0 he
    omega

/-- A number `≥ 2` with no prime factor below itself is prime. -/
theorem prime_of_no_smaller_factor {d : ℕ} (hd : 2 ≤ d)
    (h : ∀ q, Nat.Prime q → q ∣ d → d ≤ q) : Nat.Prime d := by
  have h1 : d ≤ ld d hd := h _ (ld_prime d hd) (ld_dvd d hd)
  have h2 : ld d hd ≤ d := Nat.le_of_dvd (by omega) (ld_dvd d hd)
  have : ld d hd = d := Nat.le_antisymm h2 h1
  exact this ▸ ld_prime d hd

/-! ### The fuel invariant of the tree's factoriser -/

theorem aux_spec : ∀ (fuelD fuelN n d : ℕ), 2 ≤ d → d ≤ n → n + 1 ≤ fuelN + d →
    n + 1 ≤ fuelD + d → (∀ q, Nat.Prime q → q ∣ n → d ≤ q) →
    (factorListAux fuelN n d fuelD).prod = n ∧
    (∀ p ∈ factorListAux fuelN n d fuelD, Nat.Prime p) ∧
    List.Pairwise (· ≤ ·) (factorListAux fuelN n d fuelD) ∧
    (∀ p ∈ factorListAux fuelN n d fuelD, d ≤ p) := by
  intro fuelD
  induction fuelD with
  | zero =>
    intro fuelN n d _ hdn hN hD _
    exfalso
    omega
  | succ fuelD ih =>
    intro fuelN n d hd hdn hN hD hq
    obtain ⟨n, rfl⟩ : ∃ m, n = m + 2 := ⟨n - 2, by omega⟩
    cases fuelN with
    | zero => exfalso; omega
    | succ fuelN =>
    have hunf : factorListAux (fuelN + 1) (n + 2) d (fuelD + 1) =
        (if d < 2 then factorListAux (fuelN + 1) (n + 2) 2 fuelD
         else if d * d > n + 2 then [n + 2]
         else if (n + 2) % d = 0 then d :: factorListAux fuelN ((n + 2) / d) d fuelD
         else factorListAux (fuelN + 1) (n + 2) (d + 1) fuelD) := rfl
    rw [hunf]
    split_ifs with h1 h2 h3
    · exfalso; omega
    · -- d * d > n + 2: n + 2 has no factor in [d, √(n+2)], so it is prime
      have hp : Nat.Prime (n + 2) := by
        apply prime_of_no_smaller_factor (by omega)
        intro q hq' hqd
        obtain ⟨m, hm⟩ := hqd
        have hqd' : d ≤ q := hq q hq' ⟨m, hm⟩
        have hq0 : 0 < q := hq'.pos
        have hm0 : m ≠ 0 := by rintro rfl; omega
        rcases Nat.lt_or_ge m 2 with hm1 | hm2
        · have : m = 1 := by omega
          rw [this, Nat.mul_one] at hm
          omega
        · exfalso
          have hr := ld_prime m hm2
          have hrm := ld_dvd m hm2
          have hrd : d ≤ ld m hm2 := hq _ hr (Nat.dvd_trans hrm ⟨q, by rw [hm, Nat.mul_comm]⟩)
          have hrle : ld m hm2 ≤ m := Nat.le_of_dvd (by omega) hrm
          have : d * d ≤ q * m := Nat.mul_le_mul hqd' (by omega)
          omega
      refine ⟨by simp, ?_, ?_, ?_⟩
      · intro p hp'
        rw [List.mem_singleton] at hp'
        exact hp' ▸ hp
      · simp
      · intro p hp'
        rw [List.mem_singleton] at hp'
        omega
    · -- extraction: d ∣ n + 2
      have hdvd : d ∣ n + 2 := Nat.dvd_of_mod_eq_zero h3
      have hdp : Nat.Prime d :=
        prime_of_no_smaller_factor hd (fun q hq' hqd => hq q hq' (Nat.dvd_trans hqd hdvd))
      have hmul : d * ((n + 2) / d) = n + 2 := Nat.mul_div_cancel' hdvd
      obtain ⟨m, hm⟩ : ∃ m, (n + 2) / d = m := ⟨_, rfl⟩
      rw [hm] at hmul
      have hdd : d * d ≤ n + 2 := by omega
      have hd2 : d * 2 ≤ d * d := Nat.mul_le_mul_left d hd
      have hm2 : 2 ≤ m := by
        rcases Nat.lt_or_ge m 2 with hlt | hge
        · exfalso
          rcases (by omega : m = 0 ∨ m = 1) with h0 | h0
          · rw [h0, Nat.mul_zero] at hmul; omega
          · rw [h0, Nat.mul_one] at hmul; omega
        · exact hge
      have hdiv : m ∣ n + 2 := ⟨d, by rw [← hmul, Nat.mul_comm]⟩
      have hdn' : d ≤ m := by
        have hr := ld_prime m hm2
        have hrd := ld_dvd m hm2
        have hr_ge : d ≤ ld m hm2 := hq _ hr (Nat.dvd_trans hrd hdiv)
        have hr_le : ld m hm2 ≤ m := Nat.le_of_dvd (by omega) hrd
        omega
      have hlt : m < n + 2 := by
        have : m * 2 ≤ m * d := Nat.mul_le_mul_left m hd
        rw [Nat.mul_comm m d] at this
        omega
      rw [hm]
      obtain ⟨ih1, ih2, ih3, ih4⟩ := ih fuelN m d hd hdn' (by omega) (by omega)
        (fun q hq' hqd => hq q hq' (Nat.dvd_trans hqd hdiv))
      refine ⟨?_, ?_, ?_, ?_⟩
      · rw [List.prod_cons, ih1]; exact hmul
      · intro p hp'
        rcases List.mem_cons.1 hp' with rfl | hp'
        · exact hdp
        · exact ih2 p hp'
      · rw [List.pairwise_cons]; exact ⟨ih4, ih3⟩
      · intro p hp'
        rcases List.mem_cons.1 hp' with rfl | hp'
        · exact Nat.le_refl _
        · exact ih4 p hp'
    · -- scan: d ∤ n + 2 and d * d ≤ n + 2
      have hndvd : ¬ d ∣ n + 2 := fun h => h3 (Nat.mod_eq_zero_of_dvd h)
      have hdd : d * d ≤ n + 2 := by omega
      have hd2 : d * 2 ≤ d * d := Nat.mul_le_mul_left d hd
      have hd1 : d + 1 ≤ n + 2 := by omega
      obtain ⟨ih1, ih2, ih3, ih4⟩ := ih (fuelN + 1) (n + 2) (d + 1) (by omega) hd1 (by omega) (by omega)
        (fun q hq' hqd => by
          have := hq q hq' hqd
          rcases Nat.lt_or_ge d q with h | h
          · exact h
          · exfalso
            have : q = d := by omega
            exact hndvd (this ▸ hqd))
      exact ⟨ih1, ih2, ih3, fun p hp' => Nat.le_of_succ_le (ih4 p hp')⟩

/-- **The tree's factoriser is correct:** product `n`, every element prime, non-decreasing. -/
theorem factorListC_spec {n : ℕ} (hn : 2 ≤ n) :
    (factorListC n).prod = n ∧ (∀ p ∈ factorListC n, Nat.Prime p) ∧
      List.Pairwise (· ≤ ·) (factorListC n) := by
  obtain ⟨h1, h2, h3, -⟩ := aux_spec n n n 2 (Nat.le_refl 2) hn (by omega) (by omega)
    (fun q hq _ => hq.two_le)
  exact ⟨h1, h2, h3⟩

theorem factorListC_zero : factorListC 0 = [] := rfl
theorem factorListC_one : factorListC 1 = [] := rfl

theorem factorListC_primes (n : ℕ) : ∀ p ∈ factorListC n, Nat.Prime p := by
  rcases Nat.lt_or_ge n 2 with h | h
  · rcases (by omega : n = 0 ∨ n = 1) with rfl | rfl
    · rw [factorListC_zero]; intro p hp; simp at hp
    · rw [factorListC_one]; intro p hp; simp at hp
  · exact (factorListC_spec h).2.1

theorem factorListC_sorted (n : ℕ) : List.Pairwise (· ≤ ·) (factorListC n) := by
  rcases Nat.lt_or_ge n 2 with h | h
  · rcases (by omega : n = 0 ∨ n = 1) with rfl | rfl
    · rw [factorListC_zero]; exact List.Pairwise.nil
    · rw [factorListC_one]; exact List.Pairwise.nil
  · exact (factorListC_spec h).2.2

theorem factorListC_prod {n : ℕ} (hn : 0 < n) : (factorListC n).prod = n := by
  rcases Nat.lt_or_ge n 2 with h | h
  · have : n = 1 := by omega
    subst this
    rfl
  · exact (factorListC_spec h).1

/-! ### Unique factorization for sorted prime lists -/

theorem prod_pos_of_primes : ∀ (L : List ℕ), (∀ p ∈ L, Nat.Prime p) → 0 < L.prod
  | [], _ => by rw [List.prod_nil]; exact Nat.one_pos
  | p :: L, h => by
    rw [List.prod_cons]
    exact Nat.mul_pos (h p (List.mem_cons.2 (Or.inl rfl))).pos
      (prod_pos_of_primes L (fun q hq => h q (List.mem_cons.2 (Or.inr hq))))

theorem eq_nil_of_prod_eq_one : ∀ (L : List ℕ), (∀ p ∈ L, Nat.Prime p) → L.prod = 1 → L = []
  | [], _, _ => rfl
  | p :: L, h, hprod => by
    rw [List.prod_cons] at hprod
    have hp := (h p (List.mem_cons.2 (Or.inl rfl))).two_le
    have := Nat.eq_one_of_mul_eq_one_right hprod
    omega

theorem mem_of_prime_dvd_prod {p : ℕ} (hp : Nat.Prime p) (L : List ℕ)
    (hL : ∀ q ∈ L, Nat.Prime q) (h : p ∣ L.prod) : p ∈ L := by
  obtain ⟨q, hq, hpq⟩ := prime_dvd_prod_C hp L h
  have := (Nat.prime_dvd_prime_iff_eq hp (hL q hq)).1 hpq
  exact this ▸ hq

theorem sorted_primes_unique : ∀ (L1 L2 : List ℕ), (∀ p ∈ L1, Nat.Prime p) →
    (∀ p ∈ L2, Nat.Prime p) → List.Pairwise (· ≤ ·) L1 → List.Pairwise (· ≤ ·) L2 →
    L1.prod = L2.prod → L1 = L2
  | [], L2, _, h2, _, _, hprod =>
    (eq_nil_of_prod_eq_one L2 h2 (by rw [← hprod, List.prod_nil])).symm
  | p :: L1, [], h1, _, _, _, hprod =>
    absurd (eq_nil_of_prod_eq_one (p :: L1) h1 (by rw [hprod, List.prod_nil]))
      (List.cons_ne_nil p L1)
  | p :: L1, q :: L2, h1, h2, s1, s2, hprod => by
    have hp : Nat.Prime p := h1 p (List.mem_cons.2 (Or.inl rfl))
    have hq : Nat.Prime q := h2 q (List.mem_cons.2 (Or.inl rfl))
    have hp_dvd : p ∣ (q :: L2).prod := by
      rw [← hprod, List.prod_cons]; exact Nat.dvd_mul_right p _
    have hq_dvd : q ∣ (p :: L1).prod := by
      rw [hprod, List.prod_cons]; exact Nat.dvd_mul_right q _
    have hp_mem := mem_of_prime_dvd_prod hp _ h2 hp_dvd
    have hq_mem := mem_of_prime_dvd_prod hq _ h1 hq_dvd
    rw [List.pairwise_cons] at s1 s2
    have hqp : q ≤ p := by
      rcases List.mem_cons.1 hp_mem with h | h
      · rw [h]
      · exact s2.1 p h
    have hpq : p ≤ q := by
      rcases List.mem_cons.1 hq_mem with h | h
      · rw [h]
      · exact s1.1 q h
    have hpq' : p = q := Nat.le_antisymm hpq hqp
    subst hpq'
    rw [List.prod_cons, List.prod_cons] at hprod
    have hL : L1.prod = L2.prod := Nat.eq_of_mul_eq_mul_left hp.pos hprod
    rw [sorted_primes_unique L1 L2 (fun r hr => h1 r (List.mem_cons.2 (Or.inr hr)))
      (fun r hr => h2 r (List.mem_cons.2 (Or.inr hr))) s1.2 s2.2 hL]

/-! ### The Bose Equiv -/

/-- The exponent record: the atoms with multiplicity, non-decreasing (a multiset of primes). -/
abbrev PrimeRecord := { L : List ℕ // (∀ p ∈ L, Nat.Prime p) ∧ List.Pairwise (· ≤ ·) L }

/-- An EVALUATOR of the owner `EntropyNat.givesItsOwnPrimes`, not an owner: ℕ⁺ ≃ the prime
records, forward by the tree's `factorListC` (trial division with fuel), back by the product.
Across `entropyNatEquivNat` its record is the owner's record read in non-decreasing order
(`EntropyNat.boseEquivC_eq_givesItsOwnPrimes`). -/
def boseEquivC : ℕ+ ≃ PrimeRecord where
  toFun n := ⟨factorListC n, factorListC_primes n, factorListC_sorted n⟩
  invFun L := ⟨L.1.prod, prod_pos_of_primes L.1 L.2.1⟩
  left_inv n := Subtype.ext (factorListC_prod n.pos)
  right_inv L := Subtype.ext (sorted_primes_unique _ _ (factorListC_primes _) L.2.1
    (factorListC_sorted _) L.2.2 (factorListC_prod (prod_pos_of_primes L.1 L.2.1)))

theorem boseEquivC_apply (n : ℕ+) : (boseEquivC n).1 = factorListC n := rfl
theorem boseEquivC_symm_apply (L : PrimeRecord) : (boseEquivC.symm L : ℕ) = L.1.prod := rfl

/-! ### The one LFTA, choice-free -/

/-- Map a `List ℕ` of primes into a `List PNat` by filtering positive elements. -/
def primesToPNat (L : List ℕ) : List PNat :=
  L.filterMap (fun x => if h : x > 0 then some ⟨x, h⟩ else none)

/-- On a list of positive naturals `primesToPNat` drops nothing: the products agree. -/
theorem primesToPNat_prod_coe : ∀ (L : List ℕ), (∀ p ∈ L, 0 < p) →
    ((primesToPNat L).prod : ℕ) = L.prod
  | [], _ => by simp [primesToPNat]
  | p :: L, h => by
    have hp : 0 < p := h p (List.mem_cons.2 (Or.inl rfl))
    have hstep : primesToPNat (p :: L) = Nat.toPNat p hp :: primesToPNat L :=
      List.filterMap_cons_some (dite_eq_left hp)
    rw [hstep, List.prod_cons, List.prod_cons, PNat.mul_coe,
      primesToPNat_prod_coe L (fun q hq => h q (List.mem_cons.2 (Or.inr hq)))]
    all_goals rfl

/-- The product of the prime record of `n`, read in `ℕ+`, is `n` (from `factorListC_prod`). -/
theorem primesToPNat_factorListC_prod (n : ℕ+) : (primesToPNat (factorListC n)).prod = n :=
  PNat.coe_inj.1 (by
    rw [primesToPNat_prod_coe _ (fun p hp => (factorListC_primes n p hp).pos)]
    exact factorListC_prod n.pos)

/-- **The log fundamental theorem of arithmetic, choice-free:** the constructive logarithm of
`n` is the `log_add` fold of the constructive logarithms of its prime record. -/
theorem lfta_C (n : ℕ+) :
    logEquivPNat.symm n = log_add_list (primesToPNat (boseEquivC n).1) := by
  rw [boseEquivC_apply, log_add_list_eq_prod, primesToPNat_factorListC_prod]
  rfl

end InformationTheory

#print axioms InformationTheory.boseEquivC
#print axioms InformationTheory.lfta_C
