-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Traditional.StandingWave

/-!
# Traditional: the wall's terms as the unit's standing wave; a zero as a balance

`StandingWave.fold` reads the completed generator as half the walled levels' sum of (station +
shadow) × `wallObject v`, less `wallTerms s = 1/s + 1/(1 − s)`. The object on a level is the kernel
less its constant (`wallObject v = K(e^v) − 1`). Here the wall's terms are read as the same station
plus shadow reading, taken of that constant object `1` on the levels seen in the wall (`−v`). In the
strip a zero is then one balance: the modes read above the wall equal the unit read below it.
Nothing here states or proves `RiemannHypothesisWN → RiemannHypothesis`, and nothing takes a
hypothesis about the zeros.

## Main statements
* (P1) THE UNIT'S STANDING WAVE. `wallTerms_standing`: for `0 < re s < 1`,
  `wallTerms s = (∫_{v>0} station s (−v) + shadow s (−v)) / 2`; the halves `station_term`
  (`1/s`, undefined at `s = 0`: the mirror) and `shadow_term` (`1/(1 − s)`, undefined at `s = 1`: the
  pole at 1); `station_below_integral`, `shadow_below_integral` and their integrability.
* (P2) THE BALANCE. `balance`: `Λ(s) = (∫_{v>0} (modes − unit)) / 2` in the strip;
  `zero_iff_balance` (restatement): `ζ(s) = 0 ↔ ∫ modes = ∫ unit`.
* (P3) THE UNIT ON ONE LEVEL. `unit_cosh`: the unit's reading is `2 e^(−v/4) cosh((s − 1/2) v/2)`;
  `balanceObject` `D(v) = e^(v/4) wallObject v − e^(−v/4)`; `balance_level`, `balance_cosh`
  (`Λ(s) = ∫_{v>0} cosh((s − 1/2) v/2) D(v)`), `zero_iff_cosh_balance`.
* (P4) THE OBJECT FROM THE GENERATOR. `evenObject` `H(u) = e^(u/4) K(e^u)`, `evenObject_even`;
  `balanceObject_eq`: `D = H − 2 cosh(v/4)`; `balance_generator`, `zero_iff_generator`.

Mathlib's reals and analysis are used (`integral_exp_mul_complex_Ioi`,
`integrableOn_exp_mul_complex_Ioi`, `integral_sub`, `integral_re`, `integral_im` as transports);
statements print `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Traditional
namespace WallTerms

open MeasureTheory Set StandingWave

/-! ## (P1) The unit's standing wave -/

/-- (P1) the station weight read below the wall, `e^(−s v/2)` -/
theorem station_below (s : ℂ) (v : ℝ) : station s (-v) = Complex.exp (-(s / 2) * v) := by
  unfold station; congr 1; push_cast; ring

/-- (P1) the shadow weight read below the wall, `e^(−(1−s) v/2)` -/
theorem shadow_below (s : ℂ) (v : ℝ) : shadow s (-v) = Complex.exp (-((1 - s) / 2) * v) := by
  unfold shadow; congr 1; push_cast; ring

/-- (P1) the station read below the wall is integrable over the walled levels for `0 < re s` -/
theorem station_below_integrableOn {s : ℂ} (hs : 0 < s.re) :
    IntegrableOn (fun v : ℝ => station s (-v)) (Ioi 0) := by
  simp_rw [station_below]
  exact integrableOn_exp_mul_complex_Ioi (by simp; linarith) 0

/-- (P1) the shadow read below the wall is integrable over the walled levels for `re s < 1` -/
theorem shadow_below_integrableOn {s : ℂ} (hs : s.re < 1) :
    IntegrableOn (fun v : ℝ => shadow s (-v)) (Ioi 0) := by
  simp_rw [shadow_below]
  exact integrableOn_exp_mul_complex_Ioi (by simp; linarith) 0

/-- (P1) the unit's reading, station plus shadow below the wall, is integrable in the strip -/
theorem unit_integrableOn {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) :
    IntegrableOn (fun v : ℝ => station s (-v) + shadow s (-v)) (Ioi 0) :=
  (station_below_integrableOn h0).add (shadow_below_integrableOn h1)

/-- (P1) the station's integral below the wall: `∫_{v>0} e^(−s v/2) = 2/s` for `0 < re s`
(`integral_exp_mul_complex_Ioi`, a transport) -/
theorem station_below_integral {s : ℂ} (hs : 0 < s.re) :
    ∫ v in Ioi (0 : ℝ), station s (-v) = 2 / s := by
  have hs0 : s ≠ 0 := fun h => by rw [h, Complex.zero_re] at hs; exact lt_irrefl 0 hs
  simp_rw [station_below]
  rw [integral_exp_mul_complex_Ioi (by simp; linarith) 0]
  push_cast
  field_simp
  simp

/-- (P1) the shadow's integral below the wall: `∫_{v>0} e^(−(1−s) v/2) = 2/(1 − s)` for `re s < 1` -/
theorem shadow_below_integral {s : ℂ} (hs : s.re < 1) :
    ∫ v in Ioi (0 : ℝ), shadow s (-v) = 2 / (1 - s) := by
  have hs1 : 1 - s ≠ 0 := fun h => by
    have := congrArg Complex.re h; simp at this; linarith
  simp_rw [shadow_below]
  rw [integral_exp_mul_complex_Ioi (by simp; linarith) 0]
  push_cast
  field_simp
  simp

/-- (P1) the station's half: `1/s` -/
theorem station_term {s : ℂ} (hs : 0 < s.re) : (∫ v in Ioi (0 : ℝ), station s (-v)) / 2 = 1 / s := by
  rw [station_below_integral hs]; ring

/-- (P1) the shadow's half: `1/(1 − s)` -/
theorem shadow_term {s : ℂ} (hs : s.re < 1) :
    (∫ v in Ioi (0 : ℝ), shadow s (-v)) / 2 = 1 / (1 - s) := by
  rw [shadow_below_integral hs]; ring

/-- (P1) THE UNIT'S STANDING WAVE -/
theorem wallTerms_standing {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) :
    wallTerms s = (∫ v in Ioi (0 : ℝ), (station s (-v) + shadow s (-v))) / 2 := by
  rw [integral_add (station_below_integrableOn h0) (shadow_below_integrableOn h1), add_div,
    station_term h0, shadow_term h1, wallTerms]

/-! ## (P2) The balance -/

/-- (P2) THE BALANCE: in the strip the completed generator is half the walled levels' sum of the
modes' reading (station + shadow at `+v`, object `wallObject v`) less the unit's reading (station +
shadow at `−v`, object `1`) -/
theorem balance {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) :
    completedRiemannZeta s
      = (∫ v in Ioi (0 : ℝ),
          ((station s v + shadow s v) * (wallObject v : ℂ) - (station s (-v) + shadow s (-v)))) / 2 := by
  rw [fold, wallTerms_standing h0 h1, integral_sub (fold_integrableOn s) (unit_integrableOn h0 h1)]
  ring

/-- (P2) RESTATEMENT: in the strip a zero is the equality of the two readings, the modes above the
wall and the unit below it (`Reflection.zeta_zero_iff_completed`) -/
theorem zero_iff_balance {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) :
    riemannZeta s = 0 ↔
      ∫ v in Ioi (0 : ℝ), (station s v + shadow s v) * (wallObject v : ℂ)
        = ∫ v in Ioi (0 : ℝ), (station s (-v) + shadow s (-v)) := by
  rw [Reflection.zeta_zero_iff_completed h0, fold, wallTerms_standing h0 h1, ← sub_div,
    div_eq_zero_iff, sub_eq_zero]
  simp

/-! ## (P3) The unit on one level -/

/-- (P3) THE UNIT ON ONE LEVEL: station plus shadow at `−v` is `2 e^(−v/4) cosh((s − 1/2) v/2)`,
the same cosh as the modes' (`standing_cosh` at `−v`, `Complex.cosh_neg`) -/
theorem unit_cosh (s : ℂ) (v : ℝ) :
    station s (-v) + shadow s (-v)
      = 2 * ((Real.exp (-v / 4) : ℝ) : ℂ) * Complex.cosh ((s - 1 / 2) * ((v / 2 : ℝ) : ℂ)) := by
  rw [standing_cosh]
  have e : (((-v) / 2 : ℝ) : ℂ) = -((v / 2 : ℝ) : ℂ) := by push_cast; ring
  rw [e, mul_neg, Complex.cosh_neg]

/-- (P3) the one object on a walled level: the modes' `e^(v/4) · wallObject v` less the unit's
`e^(−v/4)` -/
noncomputable def balanceObject (v : ℝ) : ℝ := Real.exp (v / 4) * wallObject v - Real.exp (-v / 4)

/-- (P3) on one level the modes less the unit is twice the cosh times the one object -/
theorem balance_level (s : ℂ) (v : ℝ) :
    (station s v + shadow s v) * (wallObject v : ℂ) - (station s (-v) + shadow s (-v))
      = 2 * (Complex.cosh ((s - 1 / 2) * ((v / 2 : ℝ) : ℂ)) * (balanceObject v : ℂ)) := by
  rw [standing_cosh, unit_cosh, balanceObject]
  push_cast; ring

/-- (P3) in the strip the completed generator is one integral of the cosh against the one object -/
theorem balance_cosh {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) :
    completedRiemannZeta s
      = ∫ v in Ioi (0 : ℝ), Complex.cosh ((s - 1 / 2) * ((v / 2 : ℝ) : ℂ)) * (balanceObject v : ℂ) := by
  rw [balance h0 h1]
  simp_rw [balance_level]
  rw [integral_const_mul]
  ring

/-- (P3) RESTATEMENT: in the strip a zero is the vanishing of that one integral -/
theorem zero_iff_cosh_balance {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) :
    riemannZeta s = 0 ↔
      ∫ v in Ioi (0 : ℝ), Complex.cosh ((s - 1 / 2) * ((v / 2 : ℝ) : ℂ)) * (balanceObject v : ℂ) = 0 := by
  rw [Reflection.zeta_zero_iff_completed h0, balance_cosh h0 h1]

/-- (P3) the cosh against the one object is integrable over the walled levels in the strip -/
theorem cosh_balance_integrableOn {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) :
    IntegrableOn (fun v : ℝ => Complex.cosh ((s - 1 / 2) * ((v / 2 : ℝ) : ℂ)) * (balanceObject v : ℂ))
      (Ioi 0) := by
  have h : IntegrableOn (fun v : ℝ => (1 / 2 : ℂ) * ((station s v + shadow s v) * (wallObject v : ℂ)
      - (station s (-v) + shadow s (-v)))) (Ioi 0) :=
    ((fold_integrableOn s).sub (unit_integrableOn h0 h1)).const_mul (1 / 2 : ℂ)
  refine h.congr_fun (fun v _ => ?_) measurableSet_Ioi
  simp only
  rw [balance_level]
  ring

/-- (P3) the cosh against the object at `σ + iτ`, in real and imaginary parts (`a = σ − 1/2`) -/
theorem balance_parts (σ τ v : ℝ) :
    Complex.cosh ((((σ : ℂ) + (τ : ℂ) * Complex.I) - 1 / 2) * ((v / 2 : ℝ) : ℂ)) * (balanceObject v : ℂ)
      = ((Real.cosh ((σ - 1 / 2) * (v / 2)) * Real.cos (τ * (v / 2)) * balanceObject v : ℝ) : ℂ)
        + ((Real.sinh ((σ - 1 / 2) * (v / 2)) * Real.sin (τ * (v / 2)) * balanceObject v : ℝ) : ℂ)
          * Complex.I := by
  rw [point_centred, cosh_parts]
  push_cast; ring

/-! ## (P4) The object from the generator -/

/-- (P4) the generator's even object, `H(u) = e^(u/4) · K(e^u)` -/
noncomputable def evenObject (u : ℝ) : ℝ := Real.exp (u / 4) * HurwitzZeta.evenKernel 0 (Real.exp u)

/-- (P4) `H` is even (`Reflection.theta_even`) -/
theorem evenObject_even (u : ℝ) : evenObject (-u) = evenObject u :=
  (Reflection.theta_even u).symm

/-- (P4) THE OBJECT FROM THE GENERATOR: `D(v) = H(v) − 2 cosh(v/4)` -/
theorem balanceObject_eq (v : ℝ) : balanceObject v = evenObject v - 2 * Real.cosh (v / 4) := by
  rw [balanceObject, evenObject, wallObject, Real.cosh_eq, neg_div]
  ring

/-- (P4) in the strip the completed generator is the integral of the cosh against the generator's
even object less the unit's own standing wave -/
theorem balance_generator {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) :
    completedRiemannZeta s
      = ∫ v in Ioi (0 : ℝ), Complex.cosh ((s - 1 / 2) * ((v / 2 : ℝ) : ℂ))
          * ((evenObject v - 2 * Real.cosh (v / 4) : ℝ) : ℂ) := by
  simp_rw [← balanceObject_eq]
  exact balance_cosh h0 h1

/-- (P4) RESTATEMENT: in the strip a zero is the vanishing of that integral -/
theorem zero_iff_generator {s : ℂ} (h0 : 0 < s.re) (h1 : s.re < 1) :
    riemannZeta s = 0 ↔
      ∫ v in Ioi (0 : ℝ), Complex.cosh ((s - 1 / 2) * ((v / 2 : ℝ) : ℂ))
          * ((evenObject v - 2 * Real.cosh (v / 4) : ℝ) : ℂ) = 0 := by
  rw [Reflection.zeta_zero_iff_completed h0, balance_generator h0 h1]

end WallTerms
end Traditional
end InformationTheory
