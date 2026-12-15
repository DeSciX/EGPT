-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
public import Mathlib.Algebra.Order.Floor.Ring
public import Mathlib.Algebra.Order.Floor.Semifield
public import Mathlib.Algebra.BigOperators.Intervals
public import LongWay.Further.RideCost

/-!
# Traditional: Leftover: the window's law has only wall terms and the leftover

The core file `Physics/RideCost` (D4) books one mode offered the whole budget: `E / f` rides and
the leftover `E % f`, with `f × rides + leftover = E`. Here the same split is read in the standard
dress, on a whole window `[1, N]` (`N ≥ 1`) and at EVERY complex `s`. The only data are `N` and `s`;
the rides `⌊x⌋` and the leftover `fract x` at each level `x` are computed.

(W0) THE TIE. At the level `x = E / f` of a budget `E` against a mode `f ≥ 1`, the rides are the
core's: `⌊E / f⌋ = (posRides f E).length` (`level_rides`, by `rides_length`), and the leftover times
the label is the core's leftover: `fract (E / f) · f = E % f` (`level_leftover`). Together they are
`one_mode` read at the level: `f · ⌊E / f⌋ + fract (E / f) · f = E` (`level_books`).

(W1) THE RIDES. Each level `x ∈ [1, N]` carries its rides `⌊x⌋`. The ride-number series over the
window is the wall term plus `s` times the rides weighed by `x^(−s−1)`:
`Σ_{k=1..N} k^(−s) = N · N^(−s) + s · ∫_1^N ⌊x⌋ · x^(−s−1)` (`window_rides`). A finite induction on
`N`: on `[n, n + 1]` the rides are `n` (`piece`), and the power integrates in closed form
(`piece_cpow`, Mathlib's `integral_cpow`); at `s = 0` both sides are `N`. No side condition on `s`.

(W2) THE SPLIT. `⌊x⌋ = x − fract x` parts the rides into the classical share `x` and the leftover
`fract x`: `Σ_{k=1..N} k^(−s) = N · N^(−s) + s · ∫_1^N x^(−s) − s · ∫_1^N fract x · x^(−s−1)`
(`window_split`), every `s`.

(W3) THE WINDOW'S LAW. The classical share integrates to wall terms (powers of `N` and the unit at
`1`). Cross-multiplied by `1 − s`, for every `s`:
`(1 − s) · Σ_{k=1..N} k^(−s) = N^(1−s) − s − (1 − s) · s · ∫_1^N fract x · x^(−s−1)`
(`window_leftover`).
A window's law has only wall terms and the leftover. Every statement is exact on the finite window;
nothing here takes `N → ∞`.

(W4) THE TRANSPORT TO `riemannZeta` is made in `LeftoverStrip.lean`, as the standard dress; no
limit is taken in this file.

Statements print `Classical.choice` (Mathlib's reals, floors and integrals). Nothing here states or
uses anything about the zeros.

## Main statements
* `Leftover.level_rides`, `level_leftover`, `level_books` — (W0).
* `Leftover.piece`, `piece_cpow` — one level.
* `Leftover.window_rides` — (W1).
* `Leftover.share_pow`, `window_split` — (W2).
* `Leftover.window_leftover` — (W3).
-/

@[expose] public section

namespace InformationTheory
namespace Traditional
namespace Leftover

open Set MeasureTheory intervalIntegral
open scoped Interval

/-- (W0) THE RIDES AT A LEVEL: the level `E / f` of a budget `E` against a mode `f ≥ 1` carries the
core's rides, `⌊E / f⌋ = (posRides f E).length` -/
theorem level_rides {f : ℕ} (hf : 1 ≤ f) (E : ℕ) :
    ⌊(E : ℝ) / f⌋ = ((Physics.OneBudget.posRides f E).length : ℤ) := by
  rw [Physics.RideCost.rides_length hf E, ← Int.natCast_floor_eq_floor (by positivity),
    Nat.floor_div_eq_div]

/-- (W0) THE LEFTOVER AT A LEVEL: the level's fractional part times the label is the core's
whole-number leftover, `fract (E / f) · f = E % f` -/
theorem level_leftover {f : ℕ} (hf : 1 ≤ f) (E : ℕ) :
    Int.fract ((E : ℝ) / f) * f = ((E % f : ℕ) : ℝ) := by
  have hf0 : (f : ℝ) ≠ 0 := by exact_mod_cast Nat.one_le_iff_ne_zero.mp hf
  rw [Int.fract_div_natCast_eq_div_natCast_mod, div_mul_cancel₀ _ hf0]

/-- (W0) THE BOOKS AT A LEVEL: `one_mode` read at the level, `f · ⌊E / f⌋ + fract (E / f) · f = E` -/
theorem level_books {f : ℕ} (hf : 1 ≤ f) (E : ℕ) :
    (f : ℝ) * (⌊(E : ℝ) / f⌋ : ℝ) + Int.fract ((E : ℝ) / f) * f = E := by
  rw [level_rides hf E, level_leftover hf E, Int.cast_natCast]
  have h := congrArg (Nat.cast : ℕ → ℝ) (Physics.RideCost.one_mode hf E)
  push_cast at h
  exact h

/-- ONE LEVEL: on `[n, n + 1]` every level carries the `n` rides of the window's whole point
`n` (`⌊x⌋ = n` off the endpoint), so the rides weighed by `x^(−s−1)` integrate to `n` times the power -/
theorem piece (s : ℂ) (n : ℕ) (hn : 1 ≤ n) :
    IntervalIntegrable (fun x : ℝ => ((⌊x⌋ : ℤ) : ℂ) * (x : ℂ) ^ (-s - 1)) volume n (n + 1)
      ∧ ∫ x in (n : ℝ)..(n + 1), ((⌊x⌋ : ℤ) : ℂ) * (x : ℂ) ^ (-s - 1)
        = (n : ℂ) * ∫ x in (n : ℝ)..(n + 1), (x : ℂ) ^ (-s - 1) := by
  have h0 : (0 : ℝ) ∉ [[(n : ℝ), (n : ℝ) + 1]] := by
    rw [uIcc_of_le (by linarith)]
    intro h
    have : (1 : ℝ) ≤ n := by exact_mod_cast hn
    linarith [h.1]
  have hg : IntervalIntegrable (fun x : ℝ => (n : ℂ) * (x : ℂ) ^ (-s - 1)) volume n (n + 1) :=
    (intervalIntegrable_cpow (Or.inr h0)).const_mul _
  have heq : EqOn (fun x : ℝ => (n : ℂ) * (x : ℂ) ^ (-s - 1))
      (fun x : ℝ => ((⌊x⌋ : ℤ) : ℂ) * (x : ℂ) ^ (-s - 1)) (Ioo (n : ℝ) (n + 1)) := by
    intro x hx
    have hf : ⌊x⌋ = (n : ℤ) := by
      rw [Int.floor_eq_iff]
      exact ⟨by exact_mod_cast hx.1.le, by exact_mod_cast hx.2⟩
    simp only [hf, Int.cast_natCast]
  refine ⟨hg.congr_uIoo (by rw [uIoo_of_le (by linarith)]; exact heq), ?_⟩
  rw [← intervalIntegral.integral_const_mul]
  exact (integral_congr_Ioo_of_le (by linarith) heq).symm

/-- one level's integral of `x^(−s−1)`, cross-multiplied by `s` (`s ≠ 0`, where Mathlib's
`integral_cpow` divides by `s`) -/
theorem piece_cpow (s : ℂ) (hs : s ≠ 0) (n : ℕ) (hn : 1 ≤ n) :
    s * ∫ x in (n : ℝ)..(n + 1), (x : ℂ) ^ (-s - 1)
      = (n : ℂ) ^ (-s) - ((n : ℂ) + 1) ^ (-s) := by
  have h0 : (0 : ℝ) ∉ [[(n : ℝ), (n : ℝ) + 1]] := by
    rw [uIcc_of_le (by linarith)]
    intro h
    have : (1 : ℝ) ≤ n := by exact_mod_cast hn
    linarith [h.1]
  have hr : -s - 1 ≠ -1 := fun h => hs (by linear_combination -h)
  rw [integral_cpow (Or.inr ⟨hr, h0⟩), show -s - 1 + 1 = -s by ring]
  push_cast
  field_simp
  ring

/-- (L4a) THE WINDOW'S LAW: the ride-number series over the window `[1, N]` is the wall term
`N · N^(−s)` plus `s` times each level's rides `⌊x⌋` weighed by `x^(−s−1)` -/
theorem window_rides (s : ℂ) (N : ℕ) (hN : 1 ≤ N) :
    IntervalIntegrable (fun x : ℝ => ((⌊x⌋ : ℤ) : ℂ) * (x : ℂ) ^ (-s - 1)) volume 1 N
      ∧ ∑ k ∈ Finset.Icc 1 N, (k : ℂ) ^ (-s)
        = (N : ℂ) * (N : ℂ) ^ (-s)
          + s * ∫ x in (1 : ℝ)..N, ((⌊x⌋ : ℤ) : ℂ) * (x : ℂ) ^ (-s - 1) := by
  induction N, hN using Nat.le_induction with
  | base =>
      refine ⟨by simp, ?_⟩
      simp
  | succ n hn ih =>
      obtain ⟨hI, hS⟩ := ih
      obtain ⟨hP, hPe⟩ := piece s n hn
      have hP' : IntervalIntegrable (fun x : ℝ => ((⌊x⌋ : ℤ) : ℂ) * (x : ℂ) ^ (-s - 1)) volume
          (n : ℝ) ((n + 1 : ℕ) : ℝ) := by
        rw [Nat.cast_succ]; exact hP
      refine ⟨hI.trans hP', ?_⟩
      rw [Finset.sum_Icc_succ_top (by omega), hS,
        ← intervalIntegral.integral_add_adjacent_intervals hI hP',
        show ((n + 1 : ℕ) : ℝ) = (n : ℝ) + 1 by push_cast; ring, hPe]
      push_cast
      rcases eq_or_ne s 0 with rfl | hs
      · simp
      · have hc := piece_cpow s hs n hn
        rw [mul_add, ← mul_assoc s (n : ℂ), mul_comm s (n : ℂ), mul_assoc, hc]
        ring


/-- one level's power, read as the classical share's integrand: for `x > 0`,
`x · x^(−s−1) = x^(−s)` -/
theorem share_pow (s : ℂ) {x : ℝ} (hx : 0 < x) :
    (x : ℂ) * (x : ℂ) ^ (-s - 1) = (x : ℂ) ^ (-s) := by
  have hx0 : (x : ℂ) ≠ 0 := by exact_mod_cast hx.ne'
  rw [Complex.cpow_sub _ _ hx0, Complex.cpow_one]
  field_simp

/-- (L4b) THE SPLIT, for every `s`: the rides `⌊x⌋ = x − fract x` part into the classical share
and the leftover; the series is the wall term, plus `s` times the classical share's integral, less
`s` times the leftover's transform -/
theorem window_split (s : ℂ) (N : ℕ) (hN : 1 ≤ N) :
    IntervalIntegrable (fun x : ℝ => ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1)) volume 1 N
      ∧ ∑ k ∈ Finset.Icc 1 N, (k : ℂ) ^ (-s)
        = (N : ℂ) * (N : ℂ) ^ (-s) + s * (∫ x in (1 : ℝ)..N, (x : ℂ) ^ (-s))
          - s * ∫ x in (1 : ℝ)..N, ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1) := by
  obtain ⟨hI, hS⟩ := window_rides s N hN
  have hN1 : (1 : ℝ) ≤ N := by exact_mod_cast hN
  have h0 : (0 : ℝ) ∉ [[(1 : ℝ), (N : ℝ)]] := by
    rw [uIcc_of_le hN1]
    intro h
    linarith [h.1]
  have hpos : ∀ x ∈ [[(1 : ℝ), (N : ℝ)]], 0 < x := by
    intro x hx
    rw [uIcc_of_le hN1] at hx
    linarith [hx.1]
  have heq : EqOn (fun x : ℝ => (x : ℂ) ^ (-s)) (fun x : ℝ => (x : ℂ) * (x : ℂ) ^ (-s - 1))
      [[(1 : ℝ), (N : ℝ)]] := fun x hx => (share_pow s (hpos x hx)).symm
  have hX : IntervalIntegrable (fun x : ℝ => (x : ℂ) * (x : ℂ) ^ (-s - 1)) volume 1 N :=
    (intervalIntegrable_cpow (r := -s) (Or.inr h0)).congr
      (heq.mono uIoc_subset_uIcc)
  have hsplit : (fun x : ℝ => ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1))
      = fun x : ℝ => (x : ℂ) * (x : ℂ) ^ (-s - 1) - ((⌊x⌋ : ℤ) : ℂ) * (x : ℂ) ^ (-s - 1) := by
    funext x
    rw [← sub_mul, ← Int.self_sub_floor]
    push_cast
    ring
  have hF : IntervalIntegrable (fun x : ℝ => ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1))
      volume 1 N := by
    rw [hsplit]; exact hX.sub hI
  refine ⟨hF, ?_⟩
  rw [hS, hsplit, intervalIntegral.integral_sub hX hI, integral_congr heq.symm]
  ring

/-- (L4c) THE WINDOW'S LAW, cross-multiplied, for every `s`: the classical share integrates to the
wall terms, and the series is the wall terms less `s` times the leftover's transform:
`(1 − s) · Σ_{k=1..N} k^(−s) = N^(1−s) − s − (1 − s) · s · ∫_1^N fract x · x^(−s−1)` -/
theorem window_leftover (s : ℂ) (N : ℕ) (hN : 1 ≤ N) :
    (1 - s) * ∑ k ∈ Finset.Icc 1 N, (k : ℂ) ^ (-s)
      = (N : ℂ) ^ (1 - s) - s
        - (1 - s) * (s * ∫ x in (1 : ℝ)..N, ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1)) := by
  obtain ⟨_, hS⟩ := window_split s N hN
  have hN0 : (N : ℂ) ≠ 0 := by exact_mod_cast (Nat.pos_iff_ne_zero.1 hN)
  have hwall : (N : ℂ) * (N : ℂ) ^ (-s) = (N : ℂ) ^ (1 - s) := by
    rw [sub_eq_add_neg, Complex.cpow_add _ _ hN0, Complex.cpow_one]
  rw [hS, hwall]
  rcases eq_or_ne s 1 with rfl | hs1
  · simp
  · have hN1 : (1 : ℝ) ≤ N := by exact_mod_cast hN
    have h0 : (0 : ℝ) ∉ [[(1 : ℝ), (N : ℝ)]] := by
      rw [uIcc_of_le hN1]
      intro h
      linarith [h.1]
    have hr : -s ≠ -1 := fun h => hs1 (neg_inj.1 h)
    have hr1 : -s + 1 ≠ 0 := fun h => hs1 (by linear_combination -h)
    rw [integral_cpow (Or.inr ⟨hr, h0⟩)]
    push_cast
    rw [Complex.one_cpow, show -s + 1 = 1 - s by ring]
    have hs1' : (1 : ℂ) - s ≠ 0 := sub_ne_zero.2 (Ne.symm hs1)
    field_simp
    ring

end Leftover
end Traditional
end InformationTheory
