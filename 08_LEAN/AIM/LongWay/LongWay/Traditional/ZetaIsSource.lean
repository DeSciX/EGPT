-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Source.CountPrice
public import LongWay.Traditional.Reflection
public import LongWay.Traditional.WallTerms

/-!
# Traditional: the zeta function formed on the source's integers

Mathlib forms the zeta function, on the whole plane, from a pair whose kernel is a sum over ALL
the integers, both signs: `evenKernel 0 t = Σ_{d ∈ ℤ} exp(−π d² t)`. Across the library's
`entropyIntEquivInt : EntropyInt ≃ ℤ` that kernel is the sum over every `EntropyInt` of the
source: a magnitude and one sign bit, so BOTH halves of the budget (the natural numbers keep one
half, the integers both). The pair carries the exponent `1/2` and the completed zeta function is
half the pair's object read at `s/2`, for every `s`: both by `rfl` in Mathlib's definitions
(`Reflection.theta_pair_exponent`, `Reflection.completed_is_theta_mellin`). No half-plane enters.

## Main statements
* `source_kernel`, `pair_kernel_is_source`: Mathlib's kernel for zeta is the sum over the source's
  integers, at every `t > 0`.
* `kernel_halving_carry`: at every `t > 0` the kernel is the kernel one level on (`4t`, the even
  integers) plus the carry (the odd integers), Mathlib's kernel at the half shift.
* `balance_level_step`: the object on one level is the object on the next level (`v + ln 4`) at
  the weight `e^(−(ln 4)/4)`, less the unit's carry, plus the kernel's carry.
* `zeta_on_integers`: the formation, bundled: the kernel over the source's integers, the pair's
  exponent `1/2`, the completed zeta as the pair's object at every `s`, and the reflection.
* `term_own_record`: each count read at the rate `s` is the product, over the atoms of its own
  record (`givesItsOwnPrimes`), of the atoms read at the rate `s`.
* `term_envelope_oscillation`, `term_envelope_norm`: each count's term is an amplitude envelope
  (the real part against the count's information) times a pure oscillation (the imaginary part
  against the count's information); the term's size is the envelope alone.
* `budget_parts`, `budget_term`: the budget of `2^t` flips read at the point `s` is the one
  complex number `s · t · ln 2` (real part the envelope's exponent, imaginary part the
  oscillation's phase), and the budget's own term is `exp` of minus it.
* `atomEquivPrimes : {a : EntropyNat // Atom a} ≃ Nat.Primes`, and `zeta_euler_over_atoms`: right
  of one, Mathlib's Euler product written over the source's atoms (Mathlib's product converges
  only there; this one statement carries that hypothesis and is not the formation).

## What is not claimed
Nothing here is a statement about the zeros of `riemannZeta`, and nothing here states or proves
`RiemannHypothesis`. The formation says which function zeta is, from the source's integers; it
does not say where it vanishes.

Mathlib's complex numbers and analysis are used; statements print `Classical.choice`. Not core.
-/

@[expose] public section

set_option linter.unusedVariables false

namespace InformationTheory
namespace Traditional
namespace ZetaIsSource

open EntropyNat

/-! ## The formation on the source's integers -/

/-- **THE SOURCE'S KERNEL OVER ITS INTEGERS**: Mathlib's kernel for zeta (`evenKernel 0`) is the
sum, over every `EntropyInt` (magnitude and sign: both halves of the budget), of
`exp(−π d² t)`. Mathlib's own sum over `ℤ` (`hasSum_int_evenKernel`), re-indexed across
`entropyIntEquivInt`. For every `t > 0`. -/
theorem source_kernel {t : ℝ} (ht : 0 < t) :
    HasSum (fun x : EntropyInt => Real.exp (-Real.pi * ((entropyIntEquivInt x : ℤ) : ℝ) ^ 2 * t))
      (HurwitzZeta.evenKernel 0 t) := by
  have h := HurwitzZeta.hasSum_int_evenKernel 0 ht
  simp only [add_zero] at h
  have h' := (Equiv.hasSum_iff entropyIntEquivInt).2 h
  simpa [Function.comp_def] using h'

/-- a sum over every integer is its sum over the even ones plus its sum over the odd ones -/
theorem hasSum_int_even_add_odd {f : ℤ → ℝ} {a b : ℝ} (he : HasSum (fun k : ℤ => f (2 * k)) a)
    (ho : HasSum (fun k : ℤ => f (2 * k + 1)) b) : HasSum f (a + b) := by
  have := mul_right_injective₀ (two_ne_zero' ℤ)
  replace ho := ((add_left_injective 1).comp this).hasSum_range_iff.2 ho
  refine (this.hasSum_range_iff.2 he).add_isCompl ?_ ho
  simpa [Function.comp_def] using Int.isCompl_even_odd

/-- **THE KERNEL'S HALVING WITH ITS CARRY**: at every `t > 0` the kernel for zeta is the same
kernel one level on (the even integers: the level step is `t ↦ 4t`) plus the carry (the odd
integers), and the carry is Mathlib's kernel at the half shift, read at that level. An exact
identity; nothing is estimated -/
theorem kernel_halving_carry {t : ℝ} (ht : 0 < t) :
    HurwitzZeta.evenKernel 0 t = HurwitzZeta.evenKernel 0 (4 * t)
      + HurwitzZeta.evenKernel ((1 / 2 : ℝ) : UnitAddCircle) (4 * t) := by
  have h4 : 0 < 4 * t := by positivity
  have h := HurwitzZeta.hasSum_int_evenKernel 0 ht
  have he := HurwitzZeta.hasSum_int_evenKernel 0 h4
  have ho := HurwitzZeta.hasSum_int_evenKernel (1 / 2) h4
  simp only [add_zero] at h he
  have he' : HasSum (fun k : ℤ => Real.exp (-Real.pi * (((2 * k : ℤ) : ℝ)) ^ 2 * t))
      (HurwitzZeta.evenKernel ((0 : ℝ) : UnitAddCircle) (4 * t)) := by
    convert he using 2 with k
    congr 1; push_cast; ring
  have ho' : HasSum (fun k : ℤ => Real.exp (-Real.pi * (((2 * k + 1 : ℤ) : ℝ)) ^ 2 * t))
      (HurwitzZeta.evenKernel ((1 / 2 : ℝ) : UnitAddCircle) (4 * t)) := by
    convert ho using 2 with k
    congr 1; push_cast; ring
  have hsum := hasSum_int_even_add_odd
    (f := fun n : ℤ => Real.exp (-Real.pi * (n : ℝ) ^ 2 * t)) he' ho'
  have := h.unique hsum
  simpa using this

/-- **ONE LEVEL IS THE NEXT LEVEL AT THE HALF WEIGHT, PLUS THE CARRIES**: the object on the level
`v` (`WallTerms.balanceObject`) is the object on the next level `v + ln 4`, weighted by
`e^(−(ln 4)/4)` (the square root of one half), less the unit's carry `e^(−v/4) / 2`, plus the
kernel's carry on the odd integers (`kernel_halving_carry`). An exact identity at every level -/
theorem balance_level_step (v : ℝ) :
    WallTerms.balanceObject v
      = Real.exp (-(Real.log 4) / 4) * WallTerms.balanceObject (v + Real.log 4)
        - 1 / 2 * Real.exp (-v / 4)
        + Real.exp (v / 4) * HurwitzZeta.evenKernel ((1 / 2 : ℝ) : UnitAddCircle) (4 * Real.exp v) := by
  have e1 : Real.exp (v + Real.log 4) = 4 * Real.exp v := by
    rw [Real.exp_add, Real.exp_log (by norm_num), mul_comm]
  have e2 : Real.exp ((v + Real.log 4) / 4) = Real.exp (v / 4) * Real.exp (Real.log 4 / 4) := by
    rw [← Real.exp_add]; congr 1; ring
  have e3 : Real.exp (-(v + Real.log 4) / 4)
      = Real.exp (-v / 4) * Real.exp (-(Real.log 4) / 4) := by
    rw [← Real.exp_add]; congr 1; ring
  have hcp : Real.exp (-(Real.log 4) / 4) * Real.exp (Real.log 4 / 4) = 1 := by
    rw [← Real.exp_add, show -(Real.log 4) / 4 + Real.log 4 / 4 = 0 by ring, Real.exp_zero]
  have hcc : Real.exp (-(Real.log 4) / 4) * Real.exp (-(Real.log 4) / 4) = 1 / 2 := by
    have h4 : Real.log 4 = 2 * Real.log 2 := by
      rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]; norm_num
    rw [← Real.exp_add, h4, show -(2 * Real.log 2) / 4 + -(2 * Real.log 2) / 4 = -Real.log 2 by ring,
      Real.exp_neg, Real.exp_log (by norm_num)]
    norm_num
  unfold WallTerms.balanceObject StandingWave.wallObject
  rw [kernel_halving_carry (Real.exp_pos v), e1, e2, e3]
  linear_combination
    (-(Real.exp (v / 4) * (HurwitzZeta.evenKernel 0 (4 * Real.exp v) - 1))) * hcp
      + Real.exp (-v / 4) * hcc

/-- the function Mathlib takes the pair's object of is, at every `t > 0`, the sum over the
source's integers -/
theorem pair_kernel_is_source {t : ℝ} (ht : 0 < t) :
    HasSum (fun x : EntropyInt =>
        ((Real.exp (-Real.pi * ((entropyIntEquivInt x : ℤ) : ℝ) ^ 2 * t) : ℝ) : ℂ))
      ((HurwitzZeta.hurwitzEvenFEPair 0).f t) :=
  Complex.hasSum_ofReal.2 (source_kernel ht)

/-- **THE ZETA FUNCTION IS FORMED ON THE SOURCE'S INTEGERS**, on the whole plane: the pair's
kernel is the sum over the source's integers at every `t > 0`; the pair carries the exponent
`1/2`; the completed zeta function is half the pair's object read at `s/2`, for every `s`; and
it is its own reflection. The last three are the owners' (`Reflection`), cited. This says which
function zeta is; it says nothing about zeros. -/
theorem zeta_on_integers :
    (∀ t : ℝ, 0 < t → HasSum (fun x : EntropyInt =>
        ((Real.exp (-Real.pi * ((entropyIntEquivInt x : ℤ) : ℝ) ^ 2 * t) : ℝ) : ℂ))
      ((HurwitzZeta.hurwitzEvenFEPair 0).f t)) ∧
    (HurwitzZeta.hurwitzEvenFEPair 0).k = 1 / 2 ∧
    (∀ s : ℂ, completedRiemannZeta s = (HurwitzZeta.hurwitzEvenFEPair 0).Λ (s / 2) / 2) ∧
    (∀ s : ℂ, completedRiemannZeta (1 - s) = completedRiemannZeta s) :=
  ⟨fun _ ht => pair_kernel_is_source ht, Reflection.theta_pair_exponent,
    Reflection.completed_is_theta_mellin, Reflection.completed_reflection⟩

/-- a positive count is one unit more than its place among all counts -/
theorem count_eq_place_add_one (m : PosEntropyNat) :
    EntropyNat.toNat m.1 = entropyNatEquivNat (oneMoreUnit.symm m) + 1 := by
  obtain ⟨n, rfl⟩ := oneMoreUnit.surjective m
  rfl

/-- a product of whole numbers read at the rate `s` is the product of the factors read at `s` -/
theorem natCast_list_prod_cpow : ∀ (l : List ℕ) (s : ℂ),
    ((l.prod : ℕ) : ℂ) ^ s = (l.map fun n => ((n : ℕ) : ℂ) ^ s).prod
  | [], s => by rw [List.prod_nil, List.map_nil, List.prod_nil, Nat.cast_one, Complex.one_cpow]
  | n :: l, s => by
    rw [List.prod_cons, List.map_cons, List.prod_cons, ← natCast_list_prod_cpow l s, Nat.cast_mul,
      Complex.natCast_mul_cpow]

/-- **THE BUDGET'S COMPLEX NUMBER**: the budget of `2^t` flips read at the point `s` is one object,
`s` times the budget's information `t · ln 2`; its real part is the envelope's exponent and its
imaginary part the oscillation's phase, both against the same budget -/
theorem budget_parts (s : ℂ) (t : ℕ) :
    (LogRatio.read (Reflection.costAt s) (LogRatio.budget (LogRatio.boardUnits t))).re
        = s.re * (t * Real.log 2) ∧
    (LogRatio.read (Reflection.costAt s) (LogRatio.budget (LogRatio.boardUnits t))).im
        = s.im * (t * Real.log 2) := by
  rw [(Reflection.wn_at_point s t).1]
  have h2 : (2 : ℂ) = ((2 : ℝ) : ℂ) := by norm_num
  have hre : (Complex.log 2).re = Real.log 2 := by rw [h2, Complex.log_ofReal_re]
  have him : (Complex.log 2).im = 0 := by
    rw [h2, ← Complex.ofReal_log (by norm_num)]; exact Complex.ofReal_im _
  constructor <;> simp [Reflection.costAt, Reflection.realCost] <;> rw [hre, him] <;> ring

/-- **THE BUDGET'S TERM IS THE EXPONENTIAL OF ITS COMPLEX NUMBER**: the budget's own count `2^t`
read at the rate `−s` is `exp` of minus the budget read at the point `s` -/
theorem budget_term (s : ℂ) (t : ℕ) :
    ((2 ^ t : ℕ) : ℂ) ^ (-s) = Complex.exp
      (-(LogRatio.read (Reflection.costAt s) (LogRatio.budget (LogRatio.boardUnits t)))) := by
  have h2 : ((2 ^ t : ℕ) : ℂ) ≠ 0 := Nat.cast_ne_zero.mpr (pow_ne_zero t two_ne_zero)
  rw [Complex.cpow_def_of_ne_zero h2, ← Complex.natCast_log, (Reflection.wn_at_point s t).1]
  congr 1
  simp [Reflection.costAt, Reflection.realCost, Real.log_pow]
  ring

/-- **EACH TERM PRESENTS ITS OWN PRIMES**: a positive count read at the rate `s` is the
product, over the atoms of its own record (`ownRecord`), of each atom read at the rate `s`. -/
theorem term_own_record (m : PosEntropyNat) (s : ℂ) :
    ((EntropyNat.toNat m.1 : ℕ) : ℂ) ^ s =
      ((ownRecord m.1).map fun a => ((EntropyNat.toNat a : ℕ) : ℂ) ^ s).prod := by
  have h : EntropyNat.toNat m.1 = ((ownRecord m.1).map EntropyNat.toNat).prod := by
    rw [← toNat_joinRecord, joinRecord_ownRecord m.1 m.2]
  rw [h, natCast_list_prod_cpow, List.map_map]
  rfl

/-- **EACH TERM IS AN ENVELOPE TIMES AN OSCILLATION**: a positive count read at the rate `−s` is
the amplitude envelope, which reads only the real part and the count's information, times the pure
oscillation, which reads only the imaginary part against the count's information -/
theorem term_envelope_oscillation (m : PosEntropyNat) (s : ℂ) :
    ((EntropyNat.toNat m.1 : ℕ) : ℂ) ^ (-s) =
      ((Real.exp (-(s.re * Real.log (EntropyNat.toNat m.1))) : ℝ) : ℂ) *
        Complex.exp (-(s.im * Real.log (EntropyNat.toNat m.1)) * Complex.I) := by
  have hm : ((EntropyNat.toNat m.1 : ℕ) : ℂ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.pos_iff_ne_zero.mp m.2)
  have hl : Complex.log ((EntropyNat.toNat m.1 : ℕ) : ℂ)
      = ((Real.log (EntropyNat.toNat m.1) : ℝ) : ℂ) := Complex.natCast_log.symm
  rw [Complex.cpow_def_of_ne_zero hm, hl, Complex.ofReal_exp, ← Complex.exp_add]
  congr 1
  apply Complex.ext <;> simp <;> ring

/-- **THE ENVELOPE READS ONLY THE SHARE AND THE BUDGET**: the size of a count's term is the
envelope; the imaginary part does not enter -/
theorem term_envelope_norm (m : PosEntropyNat) (s : ℂ) :
    ‖((EntropyNat.toNat m.1 : ℕ) : ℂ) ^ (-s)‖ =
      Real.exp (-(s.re * Real.log (EntropyNat.toNat m.1))) := by
  rw [term_envelope_oscillation, norm_mul, Complex.norm_real, Real.norm_eq_abs,
    abs_of_pos (Real.exp_pos _), Complex.norm_exp]
  simp
  exact Or.inr (by rw [← Complex.natCast_log]; exact Complex.ofReal_im _)

/-- **THE SOURCE'S ATOMS ARE MATHLIB'S PRIMES**: forward the atom's length, back the count
of that many units; from `atom_iff_prime` and `entropyNatEquivNat`. -/
def atomEquivPrimes : {a : EntropyNat // Atom a} ≃ Nat.Primes where
  toFun a := ⟨EntropyNat.toNat a.1, (atom_iff_prime a.1).1 a.2⟩
  invFun p := ⟨EntropyNat.ofNat p.1, (atom_iff_prime _).2 (by rw [ofNat_toNat]; exact p.2)⟩
  left_inv a := Subtype.ext (toNat_ofNat a.1)
  right_inv p := Subtype.ext (ofNat_toNat p.1)

theorem atomEquivPrimes_apply (a : {a : EntropyNat // Atom a}) :
    ((atomEquivPrimes a : Nat.Primes) : ℕ) = EntropyNat.toNat a.1 := rfl

/-- **THE EULER PRODUCT OVER THE SOURCE'S ATOMS**, right of one: the owner
`generator_is_zeta`'s second clause re-indexed across `atomEquivPrimes`. -/
theorem zeta_euler_over_atoms {s : ℂ} (hs : 1 < s.re) :
    riemannZeta s = Complex.exp (∑' a : {a : EntropyNat // Atom a},
      -Complex.log (1 - ((EntropyNat.toNat a.1 : ℕ) : ℂ) ^ (-s))) := by
  rw [← _root_.GeneratorIsZeta.generator_is_zeta.2.1 s hs]
  congr 1
  exact (Equiv.tsum_eq atomEquivPrimes
    (fun p : Nat.Primes => -Complex.log (1 - ((p : ℕ) : ℂ) ^ (-s)))).symm

end ZetaIsSource
end Traditional
end InformationTheory
