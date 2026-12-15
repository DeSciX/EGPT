-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import Mathlib.NumberTheory.EulerProduct.DirichletLSeries
public import Mathlib.Analysis.SpecialFunctions.Pow.Real
public import Mathlib.Analysis.SpecialFunctions.Complex.Log
public import Mathlib.NumberTheory.LSeries.RiemannZeta
public import Mathlib.Analysis.Analytic.Uniqueness
public import Mathlib.Analysis.Normed.Module.Connected
public import Mathlib.LinearAlgebra.Complex.FiniteDimensional

/-!
# The primes' normalizer is ζ

A hierarchy is a type of modes, each with a positive energy and a multiplicity; its log normalizer
is the sum over modes of −g_i · log(1 − e^(−β·ε_i)). For the primes' hierarchy (one mode per prime
at energy log p) the exponentiated log normalizer equals Mathlib's `riemannZeta` at every real
β > 1 (`GeneratorIsZeta.Generator.Hierarchy.primes_normalizer_eq_zeta`), by Mathlib's Euler product in
exp-log form.

`GeneratorIsZeta.generator_is_zeta` composes three clauses: the normalizer is ζ on the real
half-line, the Euler product over the atoms is ζ on the half-plane, and any function analytic on
ℂ ∖ {1} that agrees with the Euler product on the half-plane is ζ on ℂ ∖ {1}.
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

namespace GeneratorIsZeta

set_option linter.style.longLine false
set_option linter.unusedVariables false

namespace Generator

open Real

/-! ## The hierarchy -/

/-- A hierarchy of atoms: a type of modes, each with a positive energy and a multiplicity. -/
structure Hierarchy where
  ι : Type
  energy : ι → ℝ
  energy_pos : ∀ i, 0 < energy i
  mult : ι → ℕ

namespace Hierarchy

variable (H : Hierarchy)

/-- The ratio of mode i at rate β: e^(−β·ε_i), the weight of one more quantum. -/
noncomputable def modeRatio (β : ℝ) (i : H.ι) : ℝ := Real.exp (-(β * H.energy i))

/-- The log normalizer of mode i: −g_i · log(1 − r_i). -/
noncomputable def modeLogZ (β : ℝ) (i : H.ι) : ℝ := -(H.mult i : ℝ) * Real.log (1 - H.modeRatio β i)

/-- The log of the normalizer (partition function): the sum over modes. -/
noncomputable def logNormalizer (β : ℝ) : ℝ := ∑' i, H.modeLogZ β i

/-! ## The primes -/

/-- **The primes.** One mode per prime at energy log p, multiplicity 1: the Dirichlet density's gas. -/
noncomputable def primes : Hierarchy where
  ι := Nat.Primes
  energy p := Real.log ((p : ℕ) : ℝ)
  energy_pos p := Real.log_pos (by exact_mod_cast p.2.one_lt)
  mult _ := 1

/-- **The primes' mode ratio is p^(−β)**: the Dirichlet weight of one more factor p. -/
theorem primes_modeRatio (β : ℝ) (p : primes.ι) :
    primes.modeRatio β p = (((show Nat.Primes from p) : ℕ) : ℝ) ^ (-β) := by
  have hp : (0 : ℝ) < (((show Nat.Primes from p) : ℕ) : ℝ) := by
    exact_mod_cast (show Nat.Primes from p).2.pos
  show Real.exp (-(β * Real.log (((show Nat.Primes from p) : ℕ) : ℝ))) = _
  rw [Real.rpow_def_of_pos hp]
  congr 1
  ring

/-- The primes' log normalizer as a sum over primes of −log(1 − p^(−β)). -/
theorem primes_logNormalizer_eq (β : ℝ) :
    primes.logNormalizer β = ∑' p : Nat.Primes, -Real.log (1 - ((p : ℕ) : ℝ) ^ (-β)) := by
  unfold logNormalizer modeLogZ
  refine tsum_congr fun p => ?_
  rw [primes_modeRatio]
  have hm : primes.mult p = 1 := rfl
  rw [hm]
  simp only [Nat.cast_one, neg_mul, one_mul]

/-- **The primes' normalizer is zeta** where the series converges (1 < β): exp(log Z(β)) = ζ(β), by
Mathlib's Euler product in exp-log form. -/
theorem primes_normalizer_eq_zeta {β : ℝ} (hβ : 1 < β) :
    Complex.exp ((primes.logNormalizer β : ℝ) : ℂ) = riemannZeta (β : ℂ) := by
  rw [primes_logNormalizer_eq, Complex.ofReal_tsum]
  have hre : 1 < (β : ℂ).re := by simpa using hβ
  rw [← riemannZeta_eulerProduct_exp_log hre]
  congr 1
  refine tsum_congr fun p => ?_
  have hp0 : (0 : ℝ) < ((p : ℕ) : ℝ) := by exact_mod_cast p.2.pos
  have hlt : ((p : ℕ) : ℝ) ^ (-β) < 1 := by
    rw [Real.rpow_neg hp0.le]
    exact inv_lt_one_of_one_lt₀ (Real.one_lt_rpow (by exact_mod_cast p.2.one_lt) (by linarith))
  have hnn : (0 : ℝ) ≤ 1 - ((p : ℕ) : ℝ) ^ (-β) := by linarith
  rw [Complex.ofReal_neg, Complex.ofReal_log hnn, Complex.ofReal_sub, Complex.ofReal_one,
    Complex.ofReal_cpow hp0.le, Complex.ofReal_neg, Complex.ofReal_natCast]

end Hierarchy

end Generator

end GeneratorIsZeta


/-! ## The composition: the generator is ζ
The generator's normalizer and the Euler product over the atoms are ζ on the half-plane, and ζ is
the only analytic function on ℂ ∖ {1} that agrees with the Euler product there. Nothing new is
proved about ζ; the clauses are the chain's own theorem, Mathlib's Euler product and Mathlib's
identity theorem. -/

namespace GeneratorIsZeta

open GeneratorIsZeta.Generator GeneratorIsZeta.Generator.Hierarchy

/-- The half-plane `re s > 1` is open. -/
theorem isOpen_halfPlane : IsOpen {s : ℂ | 1 < s.re} :=
  isOpen_lt continuous_const Complex.continuous_re

/-- `ℂ ∖ {1}` is connected (a point removed from a real plane of rank 2). -/
theorem isPreconnected_compl_one : IsPreconnected ({1}ᶜ : Set ℂ) :=
  (isConnected_compl_singleton_of_one_lt_rank
    (by rw [Complex.rank_real_complex]; exact Cardinal.one_lt_two) (1 : ℂ)).isPreconnected

/-- **The generator is ζ.** (1) The generator's normalizer on the real half-line is ζ.
(2) The Euler product over the atoms is ζ on the half-plane. (3) Any function analytic on
ℂ ∖ {1} that agrees with the Euler product on the half-plane is ζ everywhere on ℂ ∖ {1}: ζ is the
generator's one continuation. -/
theorem generator_is_zeta :
    (∀ β : ℝ, 1 < β → Complex.exp ((primes.logNormalizer β : ℝ) : ℂ) = riemannZeta (β : ℂ)) ∧
    (∀ s : ℂ, 1 < s.re →
      Complex.exp (∑' p : Nat.Primes, -Complex.log (1 - (p : ℂ) ^ (-s))) = riemannZeta s) ∧
    (∀ g : ℂ → ℂ, DifferentiableOn ℂ g {1}ᶜ →
      (∀ s : ℂ, 1 < s.re →
        g s = Complex.exp (∑' p : Nat.Primes, -Complex.log (1 - (p : ℂ) ^ (-s)))) →
      Set.EqOn g riemannZeta {1}ᶜ) := by
  refine ⟨fun β hβ => primes_normalizer_eq_zeta hβ,
    fun s hs => riemannZeta_eulerProduct_exp_log hs, ?_⟩
  intro g hg hgs
  have hg' : AnalyticOnNhd ℂ g {1}ᶜ := hg.analyticOnNhd isOpen_compl_singleton
  have h2 : (2 : ℂ) ∈ ({1}ᶜ : Set ℂ) := by norm_num
  have h2' : (2 : ℂ) ∈ {s : ℂ | 1 < s.re} := by
    show (1 : ℝ) < (2 : ℂ).re
    norm_num
  have hfg : g =ᶠ[nhds (2 : ℂ)] riemannZeta := by
    filter_upwards [isOpen_halfPlane.mem_nhds h2'] with s hs
    rw [hgs s hs, riemannZeta_eulerProduct_exp_log hs]
  exact AnalyticOnNhd.eqOn_of_preconnected_of_eventuallyEq hg' analyticOn_riemannZeta
    isPreconnected_compl_one h2 hfg

end GeneratorIsZeta
