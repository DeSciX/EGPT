-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Source.Source
public import LongWay.Traditional.LeftoverStrip
public import LongWay.Traditional.OwnPrimesAtPoint
public import Mathlib.Order.SuccPred.IntervalSucc
public import InformationTheory.Traditional.RiemannZeta.ZetaBoard
public import InformationTheory.Transport.EntropyNumber.ChangeOfBase

/-!
# Traditional: the zeta function at an instance's budget, from the source's leftover books

The abstract source keeps the books of the leftover at its budget (`IIDParticleSource.leftoverBooks`,
the class's member). This file consumes that member on any instance and carries it to Mathlib's
`riemannZeta`.

* `level_books`: the instance's member read at the level `2^t / f`: label times the level's whole
  part plus the level's fractional part times the label is the budget.
* `budgetSum`, `window_on_records`: the budget's own sum over the member's records, and the
  window's law on them; everything within the budget.
* `level_on_records`: the step from one budget to the next, on the records the larger budget adds.
* `zeta_levels`: THE LEVEL-ONE FORMATION. Right of 0 (the strip included), the levels' terms sum
  to `(1 − s) ζ(s) + s`. Every term is within its own budget; the whole is every level, once. No
  term lies beyond a budget.
* `wall_step`, `unary_reading`, `term_additive`, `zeta_levels_exchange`: with one flip as the
  unit, the level's wall term is the exchange factor `2^(1−s) − 1` times the level's unary reading
  (its `2^j` records, each read at the level's whole number); a count's term is the level's
  reading times what the fractional part of its logarithm base two carries; and the level-one sum
  restated in that form.
* `fracSum`, `level_factor`, `zeta_levels_fractional`: the level's reading taken out. Over the
  levels, the level's reading times [`(1 − s)` times the fractional parts' sum, less the exchange
  factor times the level's records] sums to `(1 − s) ζ(s) + 1`.
* `logb_own_record`, `fract_through_record`: in the unit of one flip, a count's logarithm is the
  fold over the atoms of its own record, and on the level `j` the fractional part is that fold less
  the level. This is where the counts' own primes enter the level's fractional sum.
* `zero_on_levels`: RESTATEMENT, closes nothing.

Nothing here states or proves `RiemannHypothesis`. Mathlib's analysis is used (the owners are
`Leftover.window_leftover` and `LeftoverStrip.zeta_strip`); statements print `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace IIDParticleSource

open MeasureTheory Set Traditional

/-- THE INSTANCE'S BOOKS AT A LEVEL: the member read at the level `2^t / f` -/
theorem level_books (α : Type) (t : ℕ) [inst : IIDParticleSource α t] {f : ℕ} (hf : 1 ≤ f) :
    (f : ℝ) * (⌊((2 ^ t : ℕ) : ℝ) / f⌋ : ℝ) + Int.fract (((2 ^ t : ℕ) : ℝ) / f) * f
      = ((2 ^ t : ℕ) : ℝ) := by
  rw [Leftover.level_rides hf, Leftover.level_leftover hf, Int.cast_natCast]
  have h := congrArg (Nat.cast : ℕ → ℝ) (inst.leftoverBooks.1 f hf)
  push_cast at h ⊢
  exact h

/-- **THE WINDOW'S LAW ON THE BUDGET'S RECORDS**: inside the budget, for every `s`, `(1 − s)` times
the sum over the budget's records (the member's, one for each count within the budget) is the
budget's wall term less `s`, less `(1 − s) s` times the leftover's transform over the levels within
the budget. Everything in it is within the budget -/
theorem window_on_records (α : Type) (t : ℕ) [inst : IIDParticleSource α t] (s : ℂ) :
    (1 - s) * ∑ k ∈ (Finset.Icc 1 (2 ^ t)).attach,
        ((OwnPrimesAtPoint.recordOf α t (OwnPrimesAtPoint.withinBudget t k)).1.map fun a =>
          ((EntropyNat.toNat a : ℕ) : ℂ) ^ (-s)).prod
      = ((2 ^ t : ℕ) : ℂ) ^ (1 - s) - s
        - (1 - s) * (s * ∫ x in (1 : ℝ)..((2 ^ t : ℕ) : ℝ),
            ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1)) := by
  rw [← OwnPrimesAtPoint.budget_sum_records α t s]
  exact Leftover.window_leftover s (2 ^ t) Nat.one_le_two_pow

/-- THE BUDGET'S OWN SUM, over its records: the member's records, one for each count within the
budget, each read as the product of its atoms' terms -/
noncomputable def budgetSum (α : Type) (t : ℕ) [IIDParticleSource α t] (s : ℂ) : ℂ :=
  ∑ k ∈ (Finset.Icc 1 (2 ^ t)).attach,
    ((OwnPrimesAtPoint.recordOf α t (OwnPrimesAtPoint.withinBudget t k)).1.map fun a =>
      ((EntropyNat.toNat a : ℕ) : ℂ) ^ (-s)).prod

/-- the leftover's transform over one level, from the budget `2^j` to the budget `2^(j+1)`, is the
difference of the two budgets' transforms -/
theorem level_integral (s : ℂ) (j : ℕ) :
    ∫ x in Ico (((2 ^ j : ℕ) : ℝ)) (((2 ^ (j + 1) : ℕ) : ℝ)),
        ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1)
      = (∫ x in (1 : ℝ)..((2 ^ (j + 1) : ℕ) : ℝ), ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1))
        - ∫ x in (1 : ℝ)..((2 ^ j : ℕ) : ℝ), ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1) := by
  have hb := (Leftover.window_split s (2 ^ (j + 1)) Nat.one_le_two_pow).1
  have ha := (Leftover.window_split s (2 ^ j) Nat.one_le_two_pow).1
  have hle : ((2 ^ j : ℕ) : ℝ) ≤ ((2 ^ (j + 1) : ℕ) : ℝ) := by
    exact_mod_cast Nat.pow_le_pow_right (by norm_num) (Nat.le_succ j)
  rw [intervalIntegral.integral_interval_sub_left hb ha, intervalIntegral.integral_of_le hle,
    integral_Ico_eq_integral_Ioc]

/-- **ONE LEVEL, ON THE RECORDS**: the step from the budget `2^j` to the budget `2^(j+1)`. `(1 − s)`
times the records the larger budget adds, less the difference of the two wall terms, is minus
`(1 − s) s` times the leftover's transform over that one level. Everything in it is within the
larger budget -/
theorem level_on_records (α : Type) [∀ t, IIDParticleSource α t] (s : ℂ) (j : ℕ) :
    (1 - s) * (budgetSum α (j + 1) s - budgetSum α j s)
        - (((2 ^ (j + 1) : ℕ) : ℂ) ^ (1 - s) - ((2 ^ j : ℕ) : ℂ) ^ (1 - s))
      = -((1 - s) * (s * ∫ x in Ico (((2 ^ j : ℕ) : ℝ)) (((2 ^ (j + 1) : ℕ) : ℝ)),
          ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1))) := by
  have h1 := window_on_records α (j + 1) s
  have h0 := window_on_records α j s
  rw [level_integral]
  unfold budgetSum
  linear_combination h1 - h0

/-- the levels are every level from the unit up, each once -/
theorem iUnion_levels :
    (⋃ j : ℕ, Ico (((2 ^ j : ℕ) : ℝ)) (((2 ^ (j + 1) : ℕ) : ℝ))) = Ici (1 : ℝ) := by
  ext x
  simp only [mem_iUnion, mem_Ico, mem_Ici]
  constructor
  · rintro ⟨j, h1, _⟩
    have : (1 : ℝ) ≤ ((2 ^ j : ℕ) : ℝ) := by exact_mod_cast Nat.one_le_two_pow
    linarith
  · intro hx
    obtain ⟨n, h1, h2⟩ := exists_nat_pow_near hx one_lt_two
    exact ⟨n, by push_cast; exact h1, by push_cast; exact h2⟩

/-- **THE ZETA FUNCTION FORMED ON EVERY LEVEL OF THE SOURCE**, right of 0, `s ≠ 1` (the strip
included): over the levels `j = 0, 1, 2, …`, the records each budget adds to the one before
(`(1 − s)` times them, less the difference of the wall terms) sum to `(1 − s) ζ(s) + s`. Every
term is within its own budget; the whole is every level, each once -/
theorem zeta_levels (α : Type) [∀ t, IIDParticleSource α t] (s : ℂ) (hs : 0 < s.re) (hs1 : s ≠ 1) :
    HasSum (fun j : ℕ => (1 - s) * (budgetSum α (j + 1) s - budgetSum α j s)
        - (((2 ^ (j + 1) : ℕ) : ℂ) ^ (1 - s) - ((2 ^ j : ℕ) : ℂ) ^ (1 - s)))
      ((1 - s) * riemannZeta s + s) := by
  have hmono : Monotone fun j : ℕ => ((2 ^ j : ℕ) : ℝ) := fun a b hab => by
    show ((2 ^ a : ℕ) : ℝ) ≤ ((2 ^ b : ℕ) : ℝ)
    exact Nat.cast_le.2 (Nat.pow_le_pow_right (by norm_num) hab)
  have hint : IntegrableOn (fun x : ℝ => ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1))
      (⋃ j : ℕ, Ico (((2 ^ j : ℕ) : ℝ)) (((2 ^ (j + 1) : ℕ) : ℝ))) := by
    rw [iUnion_levels, integrableOn_Ici_iff_integrableOn_Ioi]
    exact LeftoverStrip.leftover_integrable s hs
  have hd : Pairwise (Function.onFun Disjoint fun j : ℕ =>
      Ico (((2 ^ j : ℕ) : ℝ)) (((2 ^ (j + 1) : ℕ) : ℝ))) :=
    Monotone.pairwise_disjoint_on_Ico_succ hmono
  have hsum := hasSum_integral_iUnion (fun j => measurableSet_Ico) hd hint
  rw [iUnion_levels, integral_Ici_eq_integral_Ioi] at hsum
  have hs1' : s - 1 ≠ 0 := sub_ne_zero.2 hs1
  have hz : (1 - s) * riemannZeta s + s
      = -((1 - s) * (s * ∫ x in Ioi (1 : ℝ), ((Int.fract x : ℝ) : ℂ) * (x : ℂ) ^ (-s - 1))) := by
    rw [LeftoverStrip.zeta_strip s hs hs1]
    field_simp
    ring
  rw [hz]
  have h2 := ((hsum.mul_left s).mul_left (1 - s)).neg
  refine h2.congr_fun fun j => ?_
  exact (level_on_records α s j).symm ▸ rfl

/-! ## The level's term as the exchange between the additive and the product reading

With one flip as the unit, a count's logarithm base two is its place in additive space; its whole
part is the level and its fractional part is what the binary encoding carries within the level. -/

/-- a power of two read at a rate is the rate's reading of two, taken level many times -/
theorem natPow_cpow (j : ℕ) (w : ℂ) : (((2 ^ j : ℕ) : ℂ)) ^ w = ((2 : ℂ) ^ w) ^ j := by
  have h1 := Complex.natCast_cpow_natCast_mul 2 j w
  have h2 := Complex.cpow_nat_mul (2 : ℂ) j w
  rw [Nat.cast_pow, Nat.cast_ofNat]
  rw [Nat.cast_ofNat] at h1
  rw [← h1, h2]

/-- THE WALL'S STEP IS THE EXCHANGE FACTOR TIMES THE LEVEL'S UNARY READING -/
theorem wall_step (s : ℂ) (j : ℕ) :
    (((2 ^ (j + 1) : ℕ) : ℂ)) ^ (1 - s) - (((2 ^ j : ℕ) : ℂ)) ^ (1 - s)
      = ((2 : ℂ) ^ (1 - s) - 1) * ((2 : ℂ) ^ (1 - s)) ^ j := by
  rw [natPow_cpow, natPow_cpow, pow_succ]
  ring

/-- THE LEVEL'S UNARY READING: the level's `2^j` records, each read at the level's whole number -/
theorem unary_reading (s : ℂ) (j : ℕ) :
    ((2 : ℂ) ^ (1 - s)) ^ j = ((2 ^ j : ℕ) : ℂ) * ((2 : ℂ) ^ (-s)) ^ j := by
  have h : (2 : ℂ) ^ (1 - s) = 2 * (2 : ℂ) ^ (-s) := by
    rw [sub_eq_add_neg, Complex.cpow_add _ _ two_ne_zero, Complex.cpow_one]
  rw [h, mul_pow]
  push_cast
  ring

/-- **A COUNT'S TERM IN ADDITIVE SPACE**: a count read at the rate `−s` is the level's reading (the
whole part of its logarithm base two) times what the fractional part of its logarithm carries -/
theorem term_additive (n : ℕ) (hn : 1 ≤ n) (s : ℂ) :
    ((n : ℂ)) ^ (-s)
      = ((2 : ℂ) ^ (-s)) ^ (Nat.log2 n)
        * (2 : ℂ) ^ (-(s * ((Int.fract (Real.logb 2 n) : ℝ) : ℂ))) := by
  have hn0 : ((n : ℂ)) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
  have hl2 : Real.log 2 ≠ 0 := (Real.log_pos one_lt_two).ne'
  have hlog2 : Complex.log 2 = ((Real.log 2 : ℝ) : ℂ) := by
    rw [Complex.ofReal_log (by norm_num)]; norm_num
  have hL : Real.log n = Real.logb 2 n * Real.log 2 := by
    rw [← Real.log_div_log, div_mul_cancel₀ _ hl2]
  have hfl : (⌊Real.logb 2 (n : ℝ)⌋ : ℝ) = (Nat.log2 n : ℝ) := by
    rw [floor_logb_two_natCast]; norm_cast
  have hsplit : Real.logb 2 n = (Nat.log2 n : ℝ) + Int.fract (Real.logb 2 (n : ℝ)) := by
    rw [← hfl]; exact (Int.floor_add_fract _).symm
  rw [Complex.cpow_def_of_ne_zero hn0, ← Complex.natCast_log, hL,
    Complex.cpow_def_of_ne_zero two_ne_zero, Complex.cpow_def_of_ne_zero two_ne_zero,
    ← Complex.exp_natCast_mul, ← Complex.exp_add, hlog2]
  congr 1
  conv_lhs => rw [hsplit]
  push_cast
  ring

/-- **THE ZETA FUNCTION ON EVERY LEVEL, AS THE EXCHANGE**: right of 0, `s ≠ 1`, the levels' terms
sum to `(1 − s) ζ(s) + s`, each level's term being `(1 − s)` times the records the budget adds,
less the exchange factor `2^(1−s) − 1` times the level's unary reading (its `2^j` records, each
read at the level's whole number) -/
theorem zeta_levels_exchange (α : Type) [∀ t, IIDParticleSource α t] (s : ℂ) (hs : 0 < s.re)
    (hs1 : s ≠ 1) :
    HasSum (fun j : ℕ => (1 - s) * (budgetSum α (j + 1) s - budgetSum α j s)
        - ((2 : ℂ) ^ (1 - s) - 1) * (((2 ^ j : ℕ) : ℂ) * ((2 : ℂ) ^ (-s)) ^ j))
      ((1 - s) * riemannZeta s + s) := by
  refine (zeta_levels α s hs hs1).congr_fun fun j => ?_
  rw [wall_step, unary_reading]

section LevelFraction
open Finset

/-- THE FRACTIONAL PARTS' SUM OVER ONE LEVEL: over the counts from `2^j` up to `2^(j+1)`, what the
fractional part of each count's logarithm base two carries at the rate `s` -/
noncomputable def fracSum (j : ℕ) (s : ℂ) : ℂ :=
  ∑ n ∈ Finset.Ico (2 ^ j : ℕ) (2 ^ (j + 1) : ℕ),
    (2 : ℂ) ^ (-(s * ((Int.fract (Real.logb 2 ((n : ℕ) : ℝ)) : ℝ) : ℂ)))

/-- on the level `j` the whole part of the logarithm base two is `j` -/
theorem log2_level (j n : ℕ) (h1 : 2 ^ j ≤ n) (h2 : n < 2 ^ (j + 1)) : Nat.log2 n = j := by
  have hpos : 0 < 2 ^ j := Nat.pow_pos (by decide)
  have h0 : n ≠ 0 := by omega
  exact Nat.le_antisymm (Nat.le_of_lt_succ ((Nat.log2_lt h0).mpr h2)) ((Nat.le_log2 h0).mpr h1)

/-- **THE LEVEL'S READING TAKEN OUT**: the level's counts read at the rate `−s` are the level's
reading times the fractional parts' sum -/
theorem level_factor (j : ℕ) (s : ℂ) :
    ∑ n ∈ Finset.Ico (2 ^ j : ℕ) (2 ^ (j + 1) : ℕ), ((n : ℕ) : ℂ) ^ (-s)
      = ((2 : ℂ) ^ (-s)) ^ j * fracSum j s := by
  unfold fracSum
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun n hn => ?_
  obtain ⟨h1, h2⟩ := Finset.mem_Ico.1 hn
  have hpos : 0 < 2 ^ j := Nat.pow_pos (by decide)
  rw [term_additive n (by omega) s, log2_level j n h1 h2]

/-- two budgets' sums differ by the level between them, with the two end counts exchanged -/
theorem Icc_split (f : ℕ → ℂ) (j : ℕ) :
    ∑ n ∈ Finset.Icc 1 (2 ^ (j + 1)), f n - ∑ n ∈ Finset.Icc 1 (2 ^ j), f n
      = ∑ n ∈ Finset.Ico (2 ^ j : ℕ) (2 ^ (j + 1) : ℕ), f n + f (2 ^ (j + 1)) - f (2 ^ j) := by
  have hpos : 0 < 2 ^ j := Nat.pow_pos (by decide)
  have hlt : 2 ^ j < 2 ^ (j + 1) := by rw [Nat.pow_succ]; omega
  have hA : ∑ n ∈ Finset.Icc 1 (2 ^ j), f n = ∑ n ∈ Finset.Ico 1 (2 ^ j + 1), f n := by
    rw [Finset.Ico_add_one_right_eq_Icc]
  have hB : ∑ n ∈ Finset.Icc 1 (2 ^ (j + 1)), f n = ∑ n ∈ Finset.Ico 1 (2 ^ (j + 1) + 1), f n := by
    rw [Finset.Ico_add_one_right_eq_Icc]
  have hcons := Finset.sum_Ico_consecutive f (show 1 ≤ 2 ^ j + 1 by omega)
    (show 2 ^ j + 1 ≤ 2 ^ (j + 1) + 1 by omega)
  have htop := Finset.sum_Ico_succ_top (show 2 ^ j + 1 ≤ 2 ^ (j + 1) by omega) f
  have hbot := Finset.sum_eq_sum_Ico_succ_bot hlt f
  rw [hA, hB, ← hcons, htop, hbot]
  ring

/-- right of 0 the reading of one flip is smaller than one -/
theorem rate_norm_lt_one (s : ℂ) (hs : 0 < s.re) : ‖(2 : ℂ) ^ (-s)‖ < 1 := by
  have h := ZetaBoard.weight_norm 2 (by norm_num) s
  rw [Nat.cast_ofNat] at h
  rw [h]
  exact Real.rpow_lt_one_of_one_lt_of_neg (by norm_num) (by linarith)

/-- **THE ZETA FUNCTION ON EVERY LEVEL, WITH THE LEVEL'S READING TAKEN OUT**: right of 0, `s ≠ 1`,
over the levels `j`, the level's reading `(2^(−s))^j` times [`(1 − s)` times the fractional parts'
sum, less the exchange factor times the level's `2^j` records] sums to `(1 − s) ζ(s) + 1`. The
whole part of every count's logarithm is in the level's reading; what is left in the bracket is
the fractional parts against the exchange factor -/
theorem zeta_levels_fractional (α : Type) [∀ t, IIDParticleSource α t] (s : ℂ) (hs : 0 < s.re)
    (hs1 : s ≠ 1) :
    HasSum (fun j : ℕ => ((2 : ℂ) ^ (-s)) ^ j
        * ((1 - s) * fracSum j s - ((2 : ℂ) ^ (1 - s) - 1) * ((2 ^ j : ℕ) : ℂ)))
      ((1 - s) * riemannZeta s + 1) := by
  have hr := rate_norm_lt_one s hs
  have hgeo := (hasSum_geometric_of_norm_lt_one hr).mul_left ((1 - s) * ((2 : ℂ) ^ (-s) - 1))
  have hz := zeta_levels_exchange α s hs hs1
  have hne : (1 : ℂ) - (2 : ℂ) ^ (-s) ≠ 0 := by
    intro h
    have : (2 : ℂ) ^ (-s) = 1 := by linear_combination -h
    rw [this, norm_one] at hr
    exact lt_irrefl 1 hr
  have hsub := hz.sub hgeo
  have hval : (1 - s) * riemannZeta s + s - (1 - s) * ((2 : ℂ) ^ (-s) - 1) * (1 - (2 : ℂ) ^ (-s))⁻¹
      = (1 - s) * riemannZeta s + 1 := by
    field_simp
    ring
  rw [hval] at hsub
  refine hsub.congr_fun fun j => ?_
  have hb1 := OwnPrimesAtPoint.budget_sum_records α (j + 1) s
  have hb0 := OwnPrimesAtPoint.budget_sum_records α j s
  have hsplit := Icc_split (fun n : ℕ => ((n : ℕ) : ℂ) ^ (-s)) j
  have hd : budgetSum α (j + 1) s - budgetSum α j s
      = ((2 : ℂ) ^ (-s)) ^ j * fracSum j s + ((2 : ℂ) ^ (-s)) ^ (j + 1) - ((2 : ℂ) ^ (-s)) ^ j := by
    unfold budgetSum
    rw [← hb1, ← hb0, hsplit, level_factor, natPow_cpow, natPow_cpow]
  rw [hd, pow_succ]
  ring

/-! ### The fractional part through the count's own record -/

/-- the logarithm base two of a product of nonzero counts is the sum of their logarithms -/
theorem logb_list_prod : ∀ l : List ℕ, (∀ a ∈ l, a ≠ 0) →
    Real.logb 2 ((l.prod : ℕ) : ℝ) = (l.map fun a => Real.logb 2 ((a : ℕ) : ℝ)).sum
  | [], _ => by
    rw [List.prod_nil, Nat.cast_one, Real.logb_one, List.map_nil, List.sum_nil]
  | a :: l, h => by
    have ha : ((a : ℕ) : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (h a (List.mem_cons_self))
    have hl : ∀ b ∈ l, b ≠ 0 := fun b hb => h b (List.mem_cons_of_mem a hb)
    have hp : ((l.prod : ℕ) : ℝ) ≠ 0 :=
      Nat.cast_ne_zero.mpr (List.prod_ne_zero (fun h0 => hl 0 h0 rfl))
    rw [List.prod_cons, Nat.cast_mul, Real.logb_mul ha hp, logb_list_prod l hl, List.map_cons,
      List.sum_cons]

/-- **THE LOGARITHM OF A COUNT IS THE FOLD OVER ITS OWN RECORD**, in the unit of one flip: the
logarithm base two of a count is the sum of the logarithms of the atoms of its own record -/
theorem logb_own_record (m : PosEntropyNat) :
    Real.logb 2 ((EntropyNat.toNat m.1 : ℕ) : ℝ)
      = ((EntropyNat.ownRecord m.1).map fun a => Real.logb 2 ((EntropyNat.toNat a : ℕ) : ℝ)).sum := by
  have h : EntropyNat.toNat m.1 = ((EntropyNat.ownRecord m.1).map EntropyNat.toNat).prod := by
    rw [← EntropyNat.toNat_joinRecord, EntropyNat.joinRecord_ownRecord m.1 m.2]
  have hne : ∀ a ∈ (EntropyNat.ownRecord m.1).map EntropyNat.toNat, a ≠ 0 := by
    intro a ha
    obtain ⟨x, hx, rfl⟩ := List.mem_map.1 ha
    have := (EntropyNat.ownRecord_atoms m.1 x hx).1
    omega
  conv_lhs => rw [h]
  rw [logb_list_prod _ hne, List.map_map]
  rfl

/-- **THE FRACTIONAL PART THROUGH THE OWN RECORD**: for a count on the level `j`, the fractional
part of its logarithm base two is the fold over its own record's atoms, less the level -/
theorem fract_through_record (j : ℕ) (m : PosEntropyNat) (h1 : 2 ^ j ≤ EntropyNat.toNat m.1)
    (h2 : EntropyNat.toNat m.1 < 2 ^ (j + 1)) :
    Int.fract (Real.logb 2 ((EntropyNat.toNat m.1 : ℕ) : ℝ))
      = ((EntropyNat.ownRecord m.1).map fun a => Real.logb 2 ((EntropyNat.toNat a : ℕ) : ℝ)).sum
        - (j : ℝ) := by
  have hfl : (⌊Real.logb 2 ((EntropyNat.toNat m.1 : ℕ) : ℝ)⌋ : ℝ) = (j : ℝ) := by
    rw [floor_logb_two_natCast, log2_level j _ h1 h2]; norm_cast
  rw [← logb_own_record m, ← hfl]
  exact (Int.self_sub_floor _).symm

/-! ### The level is the shares of its budget, and the next level halves it -/

/-- a count read at the rate is the level's reading times the count's ratio to the level's first
count, read at the rate -/
theorem count_over_level (j n : ℕ) (s : ℂ) :
    ((n : ℕ) : ℂ) ^ (-s)
      = ((2 : ℂ) ^ (-s)) ^ j * ((((n : ℝ) / 2 ^ j : ℝ)) : ℂ) ^ (-s) := by
  have h2 : (0 : ℝ) ≤ 2 ^ j := by positivity
  have hmul := Complex.ofReal_mul_cpow h2 ((((n : ℝ) / 2 ^ j : ℝ)) : ℂ) (-s)
  have e : ((n : ℕ) : ℂ) = (((2 : ℝ) ^ j : ℝ) : ℂ) * ((((n : ℝ) / 2 ^ j : ℝ)) : ℂ) := by
    push_cast
    field_simp
  have hc : (((2 : ℝ) ^ j : ℝ) : ℂ) = ((2 ^ j : ℕ) : ℂ) := by push_cast; rfl
  conv_lhs => rw [e]
  rw [hmul, hc, natPow_cpow]

/-- **THE LEVEL'S SUM IS OVER THE SHARES OF ITS BUDGET**: the level `j` holds `2^j` counts, one for
each share `k / 2^j` of the budget of `2^j`, and what the fractional part of a count's logarithm
carries is one whole plus its share, read at the rate -/
theorem fracSum_shares (j : ℕ) (s : ℂ) :
    fracSum j s = ∑ k ∈ Finset.range (2 ^ j), (((1 + (k : ℝ) / 2 ^ j : ℝ)) : ℂ) ^ (-s) := by
  have hne : ((2 : ℂ) ^ (-s)) ^ j ≠ 0 := by
    refine pow_ne_zero _ ?_
    rw [Complex.cpow_def_of_ne_zero two_ne_zero]
    exact Complex.exp_ne_zero _
  have h' : ∑ n ∈ Finset.Ico (2 ^ j : ℕ) (2 ^ (j + 1) : ℕ), ((n : ℕ) : ℂ) ^ (-s)
      = ((2 : ℂ) ^ (-s)) ^ j
        * ∑ n ∈ Finset.Ico (2 ^ j : ℕ) (2 ^ (j + 1) : ℕ), ((((n : ℝ) / 2 ^ j : ℝ)) : ℂ) ^ (-s) := by
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun n _ => count_over_level j n s
  have hcancel := mul_left_cancel₀ hne ((level_factor j s).symm.trans h')
  have hw : 2 ^ (j + 1) - 2 ^ j = 2 ^ j := by rw [Nat.pow_succ]; omega
  rw [hcancel, Finset.sum_Ico_eq_sum_range, hw]
  refine Finset.sum_congr rfl fun k _ => ?_
  have e : (((2 ^ j + k : ℕ) : ℝ) / 2 ^ j) = 1 + (k : ℝ) / 2 ^ j := by
    push_cast
    field_simp
  rw [e]

/-- a sum over twice a count is the sum over the even places plus the sum over the odd places -/
theorem sum_range_double (f : ℕ → ℂ) : ∀ m : ℕ,
    ∑ k ∈ Finset.range (2 * m), f k
      = ∑ k ∈ Finset.range m, f (2 * k) + ∑ k ∈ Finset.range m, f (2 * k + 1)
  | 0 => by simp
  | m + 1 => by
    rw [show 2 * (m + 1) = 2 * m + 1 + 1 from by ring, Finset.sum_range_succ, Finset.sum_range_succ,
      sum_range_double f m, Finset.sum_range_succ, Finset.sum_range_succ]
    ring

/-- **THE NEXT LEVEL HALVES THE LEVEL**: the level `j + 1` is the level `j`'s shares, each kept, and
between every two of them the new half, the share `(2k + 1) / 2^(j+1)`; its sum is the level `j`'s
sum plus the sum over the new halves (the class's `shareHalving`, read on zeta's level) -/
theorem fracSum_halving (j : ℕ) (s : ℂ) :
    fracSum (j + 1) s
      = fracSum j s
        + ∑ k ∈ Finset.range (2 ^ j),
            (((1 + ((2 * k + 1 : ℕ) : ℝ) / 2 ^ (j + 1) : ℝ)) : ℂ) ^ (-s) := by
  rw [fracSum_shares, fracSum_shares, show (2 : ℕ) ^ (j + 1) = 2 * 2 ^ j from by rw [pow_succ]; ring,
    sum_range_double]
  congr 1
  refine Finset.sum_congr rfl fun k _ => ?_
  have e : (1 + ((2 * k : ℕ) : ℝ) / 2 ^ (j + 1) : ℝ) = 1 + (k : ℝ) / 2 ^ j := by
    push_cast
    rw [pow_succ]
    field_simp
  rw [e]

/-- the level's term, with the level's records divided out: the level's reading one level up times
[`(1 − s)` times the mean over the level's shares, less the exchange factor] -/
theorem level_mean_form (j : ℕ) (s : ℂ) :
    ((2 : ℂ) ^ (-s)) ^ j
        * ((1 - s) * fracSum j s - ((2 : ℂ) ^ (1 - s) - 1) * ((2 ^ j : ℕ) : ℂ))
      = ((2 : ℂ) ^ (1 - s)) ^ j
        * ((1 - s) * (fracSum j s / ((2 ^ j : ℕ) : ℂ)) - ((2 : ℂ) ^ (1 - s) - 1)) := by
  have h2 : (2 : ℂ) ^ (1 - s) = 2 * (2 : ℂ) ^ (-s) := by
    rw [sub_eq_add_neg, Complex.cpow_add _ _ two_ne_zero, Complex.cpow_one]
  have hc : ((2 ^ j : ℕ) : ℂ) = (2 : ℂ) ^ j := by push_cast; rfl
  have hp : (2 : ℂ) ^ j ≠ 0 := pow_ne_zero _ two_ne_zero
  rw [h2, mul_pow, hc]
  field_simp

/-- **THE ZETA FUNCTION ON EVERY LEVEL, AS THE MEAN OVER THE LEVEL'S SHARES AGAINST THE EXCHANGE
FACTOR**: right of 0, `s ≠ 1`, over the levels `j`, the reading `(2^(1−s))^j` times [`(1 − s)`
times the mean over the level's `2^j` shares of one whole plus the share read at the rate, less the
exchange factor] sums to `(1 − s) ζ(s) + 1` -/
theorem zeta_levels_means (α : Type) [∀ t, IIDParticleSource α t] (s : ℂ) (hs : 0 < s.re)
    (hs1 : s ≠ 1) :
    HasSum (fun j : ℕ => ((2 : ℂ) ^ (1 - s)) ^ j
        * ((1 - s) * (fracSum j s / ((2 ^ j : ℕ) : ℂ)) - ((2 : ℂ) ^ (1 - s) - 1)))
      ((1 - s) * riemannZeta s + 1) :=
  (zeta_levels_fractional α s hs hs1).congr_fun fun j => (level_mean_form j s).symm

/-- THE LEVEL'S COUNTS ARE THE ADDRESSES OF ITS BUDGET: the counts from `2^j` up to `2^(j+1)` are,
by Equiv, the addresses of depth `j` -/
def levelAddr (j : ℕ) : TwoStages.Addr j ≃ {n : ℕ // 2 ^ j ≤ n ∧ n < 2 ^ (j + 1)} :=
  ((Equiv.vectorEquivFin Bool j).trans
    ((Equiv.arrowCongr (Equiv.refl _) finTwoEquiv.symm).trans finFunctionFinEquiv)).trans
  { toFun := fun k => ⟨2 ^ j + k.1, Nat.le_add_right _ _, by
      have := k.2; rw [Nat.pow_succ]; omega⟩
    invFun := fun n => ⟨n.1 - 2 ^ j, by
      have h1 := n.2.1
      have h2 : n.1 < 2 ^ j * 2 := Nat.lt_of_lt_of_eq n.2.2 (Nat.pow_succ 2 j)
      omega⟩
    left_inv := fun k => Fin.ext (Nat.add_sub_cancel_left (2 ^ j) k.1)
    right_inv := fun n => Subtype.ext (Nat.add_sub_cancel' n.2.1) }

/-- **NO SHORTER CODE ON ZETA'S LEVEL**: the instance's member, read on the level: no one-to-one
coding of the level's `2^j` counts into tapes shorter than `j` exists, so the level's reading of
`j` flips is the shortest that tells its counts apart -/
theorem level_no_shorter_code (α : Type) (j : ℕ) [inst : IIDParticleSource α j]
    (f : {n : ℕ // 2 ^ j ≤ n ∧ n < 2 ^ (j + 1)} → {l : List Bool // l.length < j}) :
    ¬ Function.Injective f :=
  fun hf => inst.noShorterCode (f ∘ levelAddr j) (hf.comp (levelAddr j).injective)

/-! ### The offset: the levels cover every count once only from one whole -/

/-- THE SHARES' SUM FROM AN OFFSET: over the `2^j` shares of the budget of `2^j`, the offset plus
the share read at the rate -/
noncomputable def shareSum (a : ℝ) (j : ℕ) (s : ℂ) : ℂ :=
  ∑ k ∈ Finset.range (2 ^ j), (((a + (k : ℝ) / 2 ^ j : ℝ)) : ℂ) ^ (-s)

/-- zeta's level is the shares' sum from the offset of one whole -/
theorem fracSum_eq_shareSum (j : ℕ) (s : ℂ) : fracSum j s = shareSum 1 j s := fracSum_shares j s

/-- THE HALVING HOLDS FROM EVERY OFFSET: the next level is the level's shares kept plus the new
halves, whatever the offset -/
theorem shareSum_halving (a : ℝ) (j : ℕ) (s : ℂ) :
    shareSum a (j + 1) s
      = shareSum a j s
        + ∑ k ∈ Finset.range (2 ^ j),
            (((a + ((2 * k + 1 : ℕ) : ℝ) / 2 ^ (j + 1) : ℝ)) : ℂ) ^ (-s) := by
  unfold shareSum
  rw [show (2 : ℕ) ^ (j + 1) = 2 * 2 ^ j from by rw [pow_succ]; ring, sum_range_double]
  congr 1
  refine Finset.sum_congr rfl fun k _ => ?_
  have e : (a + ((2 * k : ℕ) : ℝ) / 2 ^ (j + 1) : ℝ) = a + (k : ℝ) / 2 ^ j := by
    push_cast
    rw [pow_succ]
    field_simp
  rw [e]

/-- **THE LEVELS MEET ONLY FROM ONE WHOLE**: from the offset `a` the level `j` runs from `a · 2^j`
up to `(a + 1) · 2^j` and the next begins at `a · 2^(j+1)`; the end of a level is the beginning of
the next, so that the levels hold every count once, exactly when the offset is one whole -/
theorem levels_meet_iff (a : ℝ) (j : ℕ) : (a + 1) * 2 ^ j = a * 2 ^ (j + 1) ↔ a = 1 := by
  have hp : (2 : ℝ) ^ j ≠ 0 := pow_ne_zero _ two_ne_zero
  constructor
  · intro h
    rw [pow_succ] at h
    have h0 : (a - 1) * 2 ^ j = 0 := by linear_combination -h
    have := (mul_eq_zero.1 h0).resolve_right hp
    linarith
  · rintro rfl
    rw [pow_succ]
    ring

end LevelFraction

/-- RESTATEMENT, closes nothing: right of 0, a zero is a point where the levels' terms sum to `s` -/
theorem zero_on_levels (α : Type) [∀ t, IIDParticleSource α t] (s : ℂ) (hs : 0 < s.re)
    (hs1 : s ≠ 1) :
    riemannZeta s = 0 ↔
      HasSum (fun j : ℕ => (1 - s) * (budgetSum α (j + 1) s - budgetSum α j s)
        - (((2 ^ (j + 1) : ℕ) : ℂ) ^ (1 - s) - ((2 ^ j : ℕ) : ℂ) ^ (1 - s))) s := by
  have h := zeta_levels α s hs hs1
  have hs1' : (1 : ℂ) - s ≠ 0 := sub_ne_zero.2 (Ne.symm hs1)
  constructor
  · intro hz
    rw [hz, mul_zero, zero_add] at h
    exact h
  · intro e
    have hu := h.unique e
    have h0 : (1 - s) * riemannZeta s = 0 := by linear_combination hu
    exact (mul_eq_zero.1 h0).resolve_left hs1'

end IIDParticleSource
end InformationTheory
