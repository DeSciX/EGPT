-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.WalledWindow
public import LongWay.Fluid.FieldLevel
public import LongWay.Emc2.RestResponse

/-!
# The mass from the wall's push

The only thing on the grid that turns a hop is the wall (`WalledWindow.wallStep`). So the push
that measures a mass is the wall's. The data are a field `φ` (one flip per channel), an axis `b`
and the walled window `run b (m + 1) x`. The population is every placed unit of the window, the
restriction `placed φ (run b (m + 1) x)`, before and after one walled step; its hops are
`hopsBefore` and `hopsAfter`. Every reading is computed from them: the hops `N`, the drifts, the
momenta, the energy.

* (P1) `windowDrift_hops`: a window's drift is the drift of its hops when every unit hopping on the
  axis sits on a cell of the window; `walled_on_cells`: after the walled step every unit of the
  window hopping on `b` is still on a cell of the window.
* (P2) `wall_mass`: the walled step keeps the hops' count; it changes their drift on `b` by the
  wall term `−2 × (the forward flip at the far cell) + 2 × (the back flip at the near cell)`, the
  field's own bits (`wallTerm`, by `WalledWindow.walled_drift`); the response
  `I × (C·D'·N − C·D·N') = N × N' × (P' − P)` holds with `I × C = μ × N`
  (`RestResponse.response_holds`); and where the wall term is nonzero every coefficient that fits
  it is that one (`RestResponse.coefficient_forced`).
* (P3) `rest_fixture`, `moving_fixture`: two walled steps of small fields' windows, computed: the
  count kept, the drift changed by the wall term, the coefficient that fits, the energy `C² × I`
  at rest, and `(E² − C²·|P|²) × N² = I² × within × C⁴` in motion.

Everything is cross-multiplied, so nothing is divided. No statement here uses
`Classical.choice`.

## Main statements
* `WallPush.windowDrift_hops`, `walled_on_cells` — the window's drift is its hops' drift.
* `WallPush.wall_mass` — the mass measured by the wall's push on the whole window.
* `WallPush.rest_fixture`, `moving_fixture` — walled steps of fields, computed.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace WallPush

open TwoReadings MassShell Stress LocalBalance LatticeEquation Channels Window WalledWindow
open FieldLevel (Field placed mem_placed restrict_hop cellInd_ne fwdF bwdF)

/-! ## (P1) The window's drift is the drift of its hops -/

/-- every cell of a run is one of its walks -/
theorem mem_run_walk (b : Fin 3) : ∀ (n : ℕ) (x y : Fin 3 → ℤ), y ∈ run b n x →
    ∃ k, k < n ∧ y = walk b k x
  | 0, _, _, hy => by cases hy
  | n + 1, x, y, hy => by
      rcases List.mem_cons.mp hy with e | e
      · exact ⟨0, Nat.succ_pos n, e⟩
      · obtain ⟨k, hk, e'⟩ := mem_run_walk b n (above b x) y e
        exact ⟨k + 1, Nat.succ_lt_succ hk, e'⟩

/-- every walk short of the run's length is a cell of the run -/
theorem walk_mem_run (b : Fin 3) : ∀ (n k : ℕ) (x : Fin 3 → ℤ), k < n → walk b k x ∈ run b n x
  | 0, _, _, h => absurd h (Nat.not_lt_zero _)
  | _ + 1, 0, _, _ => List.mem_cons_self
  | n + 1, k + 1, x, h =>
      List.mem_cons_of_mem x (walk_mem_run b n k (above b x) (Nat.lt_of_succ_lt_succ h))

theorem moved_fwd (b : Fin 3) (z : Fin 3 → ℤ) : moved (z, (b, true)) = above b z := by
  funext i
  show z i + comp i (b, true) = z i - comp i (b, false)
  have e := comp_pair b i
  omega

theorem moved_bwd (b : Fin 3) (z : Fin 3 → ℤ) : moved (z, (b, false)) = below b z := by
  funext i
  show z i + comp i (b, false) = z i - comp i (b, true)
  have e := comp_pair b i
  omega

/-- "is at" added over the cells of a window that does not hold the point is zero -/
theorem sum_at_out (q : Fin 3 → ℤ) : ∀ w : List (Fin 3 → ℤ), q ∉ w →
    TwoReadings.sum (fun y => cellInd y q) w = 0
  | [], _ => rfl
  | z :: w, hq => by
      have hz : q ≠ z := fun e => hq (List.mem_cons.mpr (Or.inl e))
      have hq' : q ∉ w := fun m => hq (List.mem_cons.mpr (Or.inr m))
      show cellInd z q + TwoReadings.sum (fun y => cellInd y q) w = 0
      rw [cellInd_ne hz, sum_at_out q w hq']; rfl

/-- "is at" added over the cells of a window of distinct cells that holds the point is one -/
theorem sum_at_in (q : Fin 3 → ℤ) : ∀ w : List (Fin 3 → ℤ), w.Nodup → q ∈ w →
    TwoReadings.sum (fun y => cellInd y q) w = 1
  | [], _, hq => by cases hq
  | z :: w, hn, hq => by
      obtain ⟨hzw, hn'⟩ := List.nodup_cons.mp hn
      show cellInd z q + TwoReadings.sum (fun y => cellInd y q) w = 1
      rcases List.mem_cons.mp hq with e | e
      · rw [e, cellInd_self, sum_at_out z w hzw]; rfl
      · have hz : q ≠ z := fun ez => hzw (ez ▸ e)
        rw [cellInd_ne hz, sum_at_in q w hn' e]; rfl

/-- (P1) THE WINDOW'S DRIFT IS ITS HOPS' DRIFT. On a window `w` of distinct cells, for a population
whose every unit hopping on `b` sits on a cell of `w`, the window's drift on `b` is the drift of
the population's hops. -/
theorem windowDrift_hops (b : Fin 3) (w : List (Fin 3 → ℤ)) (hw : w.Nodup) (S : List Placed)
    (on : ∀ p ∈ S, comp b p.2 ≠ 0 → p.1 ∈ w) :
    windowDrift b w S = drift b (Stress.hops S) := by
  rw [← FluidLaw.drift_hops]
  show TwoReadings.sum (fun y => TwoReadings.sum (fun p : Placed => comp b p.2 * cellInd y p.1) S) w = _
  rw [sum_comm (fun y (p : Placed) => comp b p.2 * cellInd y p.1) S w]
  refine sum_congr_mem _ _ S (fun p hp => ?_)
  rw [sum_mul_left (comp b p.2) (fun y => cellInd y p.1) w]
  rcases Decidable.em (comp b p.2 = 0) with h0 | h0
  · rw [h0, zero_mul]
  · rw [sum_at_in p.1 w hw (on p hp h0), mul_one]

/-- (P1) AFTER THE WALLED STEP every unit of the window hopping on `b` is still on a cell of the
window: a turned unit keeps its cell, a free one moves one cell along `b` and stays short of the
walls. -/
theorem walled_on_cells (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (φ : Field) :
    ∀ q ∈ wallStep b (x b) (x b + m) (placed φ (run b (m + 1) x)),
      comp b q.2 ≠ 0 → q.1 ∈ run b (m + 1) x := by
  intro q hq hc
  obtain ⟨⟨z, c, e⟩, hp, rfl⟩ := List.mem_map.mp hq
  have hz : z ∈ run b (m + 1) x := mem_placed φ _ _ hp
  obtain ⟨k, hk, ez⟩ := mem_run_walk b (m + 1) x z hz
  cases hF : atFar b (x b + m) (z, (c, e))
  · cases hN : atNear b (x b) (z, (c, e))
    · rw [wallUnit_free b _ _ z (c, e) hF hN] at hc ⊢
      rcases Decidable.em (c = b) with hcb | hcb
      · rw [hcb] at hF hN ⊢
        cases e
        · rw [atNear_bwd] at hN
          have hz0 := of_decide_eq_false hN
          obtain ⟨k', rfl⟩ : ∃ k', k = k' + 1 := by
            cases k with
            | zero => exact (hz0 (by rw [ez]; rfl)).elim
            | succ k' => exact ⟨k', rfl⟩
          show moved (z, (b, false)) ∈ run b (m + 1) x
          rw [moved_bwd, ez, walk_succ, below_above]
          exact walk_mem_run b (m + 1) k' x (by omega)
        · rw [atFar_fwd] at hF
          have hzm := of_decide_eq_false hF
          have hkm : k ≠ m := fun e' => hzm (by rw [ez, walk_coord, e'])
          show moved (z, (b, true)) ∈ run b (m + 1) x
          rw [moved_fwd, ez, ← walk_succ]
          exact walk_mem_run b (m + 1) (k + 1) x (by omega)
      · exact absurd (comp_off hcb e) hc
    · rw [wallUnit_near b _ _ z (c, e) hF hN]
      exact hz
  · rw [wallUnit_far b _ _ z (c, e) hF]
    exact hz

/-! ## (P2) The mass measured by the wall's push -/

/-- the hops of the window's placed units before the walled step -/
def hopsBefore (φ : Field) (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) : List Hop :=
  Stress.hops (placed φ (run b (m + 1) x))

/-- the hops of the window's placed units after one walled step -/
def hopsAfter (φ : Field) (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) : List Hop :=
  Stress.hops (wallStep b (x b) (x b + m) (placed φ (run b (m + 1) x)))

/-- the wall term, read from the field's own bits: `−2 ×` the forward flip at the far cell
`+ 2 ×` the back flip at the near cell -/
def wallTerm (φ : Field) (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) : ℤ :=
  -2 * fwdF φ b (walk b m x) + 2 * bwdF φ b x

/-- the walled step keeps the window's hops' count -/
theorem walled_length (φ : Field) (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) :
    (hopsAfter φ b m x).length = (hopsBefore φ b m x).length := by
  simp only [hopsAfter, hopsBefore, Stress.hops, wallStep, List.length_map]

/-- the walled step changes the window's hops' drift on `b` by the wall term -/
theorem walled_hops_drift (φ : Field) (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) :
    drift b (hopsAfter φ b m x) - drift b (hopsBefore φ b m x) = wallTerm φ b m x := by
  have hw := run_nodup b (m + 1) x
  have inside := placed_inside b m x φ
  obtain ⟨near, far⟩ := feeds_empty b m x _ inside
  have d := walled_drift b m x _ near far
  rw [windowDrift_hops b _ hw _ (walled_on_cells b m x φ),
    windowDrift_hops b _ hw _ (fun p hp _ => mem_placed φ _ p hp)] at d
  rw [hopsAfter, hopsBefore, d, wallTerm, fwd, bwd,
    restrict_hop φ _ hw _ _ (walk_mem_run b (m + 1) m x (Nat.lt_succ_self m)),
    restrict_hop φ _ hw _ _ (show x ∈ run b (m + 1) x from List.mem_cons_self)]
  rfl

variable {R : Type} [CommRing R] [IsCancelMulZero R]

/-- (P2) THE MASS FROM THE WALL'S PUSH. For a field `φ`, an axis `b` and the walled window
`run b (m + 1) x`, with `t` and `t'` the hops of the window's placed units before and after one
walled step: the count is kept; the drift on `b` changes by the wall term (the field's forward
flip at the far cell and back flip at the near cell); the response cleared by `N × N'` and by `C`
holds with `I × C = μ × N`; and where the wall term is nonzero, any `I` that fits the computed
response satisfies `I × C = μ × N`. -/
theorem wall_mass (μ C I : R) (φ : Field) (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) :
    (hopsAfter φ b m x).length = (hopsBefore φ b m x).length
    ∧ drift b (hopsAfter φ b m x) - drift b (hopsBefore φ b m x) = wallTerm φ b m x
    ∧ (μ * ((hopsBefore φ b m x).length : R))
        * (C * ((drift b (hopsAfter φ b m x) : ℤ) : R) * ((hopsBefore φ b m x).length : R)
          - C * ((drift b (hopsBefore φ b m x) : ℤ) : R) * ((hopsAfter φ b m x).length : R))
      = C * (((hopsBefore φ b m x).length : R) * ((hopsAfter φ b m x).length : R)
          * (momentum μ b (hopsAfter φ b m x) - momentum μ b (hopsBefore φ b m x)))
    ∧ (((hopsBefore φ b m x).length : R) ≠ 0 → ((wallTerm φ b m x : ℤ) : R) ≠ 0 →
        I * (C * ((drift b (hopsAfter φ b m x) : ℤ) : R) * ((hopsBefore φ b m x).length : R)
          - C * ((drift b (hopsBefore φ b m x) : ℤ) : R) * ((hopsAfter φ b m x).length : R))
        = ((hopsBefore φ b m x).length : R) * ((hopsAfter φ b m x).length : R)
          * (momentum μ b (hopsAfter φ b m x) - momentum μ b (hopsBefore φ b m x)) →
        I * C = μ * ((hopsBefore φ b m x).length : R)) := by
  have hlen := walled_length φ b m x
  have hd := walled_hops_drift φ b m x
  refine ⟨hlen, hd, RestResponse.response_holds μ C b _ _ hlen, fun hN hW fit => ?_⟩
  have hD : ((drift b (hopsAfter φ b m x) : ℤ) : R) ≠ ((drift b (hopsBefore φ b m x) : ℤ) : R) := by
    intro h
    apply hW
    rw [← hd, Int.cast_sub, h, sub_self]
  exact RestResponse.coefficient_forced μ C I b _ _ hlen hN hD fit

/-! ## (P3) Walled steps of fields, computed -/

/-- a field whose cell `(1, 0, 0)` holds a forward and a back unit on axis `0`, every other cell
empty -/
def restField : Field := fun y h =>
  decide (y 0 = 1 ∧ y 1 = 0 ∧ y 2 = 0) && decide (h.1 = 0)

/-- a field whose cells on the line `y 1 = y 2 = 0` hold a forward unit on axis `0`, and whose
cell `(1, 0, 0)` also holds a back unit on axis `0` -/
def movingField : Field := fun y h =>
  decide (y 1 = 0 ∧ y 2 = 0) && decide (h.1 = 0) && (decide (y 0 = 1) || h.2)

/-- (P3) AT REST. The walled window of two cells from `0` on axis `0` of `restField`: the count is
kept (`2`); the body is at rest before; the drift on axis `0` changes by the wall term `−2`; the
coefficient `2` fits the computed response with `μ = C = 1`; and the energy of the resting body is
`1² × 2`, the fitted coefficient (`RestResponse.rest_energy`). At rest all of the budget is within:
`within = N²`. -/
theorem rest_fixture :
    (hopsAfter restField 0 1 (fun _ => 0)).length = 2
    ∧ (hopsBefore restField 0 1 (fun _ => 0)).length = 2
    ∧ (∀ a : Fin 3, drift a (hopsBefore restField 0 1 (fun _ => 0)) = 0)
    ∧ drift 0 (hopsAfter restField 0 1 (fun _ => 0)) - drift 0 (hopsBefore restField 0 1 (fun _ => 0))
        = -2
    ∧ wallTerm restField 0 1 (fun _ => 0) = -2
    ∧ within (hopsBefore restField 0 1 (fun _ => 0)) = 2 * 2
    ∧ (2 : ℤ) * (1 * ((drift 0 (hopsAfter restField 0 1 (fun _ => 0)) : ℤ) : ℤ)
          * ((hopsBefore restField 0 1 (fun _ => 0)).length : ℤ)
        - 1 * ((drift 0 (hopsBefore restField 0 1 (fun _ => 0)) : ℤ) : ℤ)
          * ((hopsAfter restField 0 1 (fun _ => 0)).length : ℤ))
      = ((hopsBefore restField 0 1 (fun _ => 0)).length : ℤ)
          * ((hopsAfter restField 0 1 (fun _ => 0)).length : ℤ)
          * (momentum (1 : ℤ) 0 (hopsAfter restField 0 1 (fun _ => 0))
            - momentum (1 : ℤ) 0 (hopsBefore restField 0 1 (fun _ => 0)))
    ∧ energy (1 : ℤ) 1 (hopsBefore restField 0 1 (fun _ => 0)) = 1 * 1 * 2 := by
  have fit : (2 : ℤ) * (1 * ((drift 0 (hopsAfter restField 0 1 (fun _ => 0)) : ℤ) : ℤ)
          * ((hopsBefore restField 0 1 (fun _ => 0)).length : ℤ)
        - 1 * ((drift 0 (hopsBefore restField 0 1 (fun _ => 0)) : ℤ) : ℤ)
          * ((hopsAfter restField 0 1 (fun _ => 0)).length : ℤ))
      = ((hopsBefore restField 0 1 (fun _ => 0)).length : ℤ)
          * ((hopsAfter restField 0 1 (fun _ => 0)).length : ℤ)
          * (momentum (1 : ℤ) 0 (hopsAfter restField 0 1 (fun _ => 0))
            - momentum (1 : ℤ) 0 (hopsBefore restField 0 1 (fun _ => 0))) := by
    decide +kernel
  have rest : ∀ a : Fin 3, drift a (hopsBefore restField 0 1 (fun _ => 0)) = 0 := by decide +kernel
  refine ⟨by decide +kernel, by decide +kernel, rest, by decide +kernel, by decide +kernel,
    by decide +kernel, fit, ?_⟩
  exact RestResponse.rest_energy (1 : ℤ) 1 2 0 _ _ (walled_length restField 0 1 (fun _ => 0))
    (by decide +kernel) rest (by decide +kernel) fit

/-- (P3) IN MOTION. The walled window of two cells from `0` on axis `0` of `movingField`: three
hops, two forward and one back, so the drift is `1` and the part within is `4 × 2 × 1 = 8`; the
count is kept; the drift on axis `0` changes by the wall term `−2`; the coefficient `3` fits the
computed response with `μ = C = 1`; and `(3² − 1²) × 3² = 3² × 8 × 1`
(`RestResponse.moving_mass`). -/
theorem moving_fixture :
    (hopsAfter movingField 0 1 (fun _ => 0)).length = 3
    ∧ (hopsBefore movingField 0 1 (fun _ => 0)).length = 3
    ∧ drift 0 (hopsBefore movingField 0 1 (fun _ => 0)) = 1
    ∧ within (hopsBefore movingField 0 1 (fun _ => 0)) = 8
    ∧ drift 0 (hopsAfter movingField 0 1 (fun _ => 0))
        - drift 0 (hopsBefore movingField 0 1 (fun _ => 0)) = -2
    ∧ wallTerm movingField 0 1 (fun _ => 0) = -2
    ∧ (3 : ℤ) * (1 * ((drift 0 (hopsAfter movingField 0 1 (fun _ => 0)) : ℤ) : ℤ)
          * ((hopsBefore movingField 0 1 (fun _ => 0)).length : ℤ)
        - 1 * ((drift 0 (hopsBefore movingField 0 1 (fun _ => 0)) : ℤ) : ℤ)
          * ((hopsAfter movingField 0 1 (fun _ => 0)).length : ℤ))
      = ((hopsBefore movingField 0 1 (fun _ => 0)).length : ℤ)
          * ((hopsAfter movingField 0 1 (fun _ => 0)).length : ℤ)
          * (momentum (1 : ℤ) 0 (hopsAfter movingField 0 1 (fun _ => 0))
            - momentum (1 : ℤ) 0 (hopsBefore movingField 0 1 (fun _ => 0)))
    ∧ (energy (1 : ℤ) 1 (hopsBefore movingField 0 1 (fun _ => 0))
          * energy (1 : ℤ) 1 (hopsBefore movingField 0 1 (fun _ => 0))
        - 1 * 1 * (momentum (1 : ℤ) 0 (hopsBefore movingField 0 1 (fun _ => 0))
              * momentum (1 : ℤ) 0 (hopsBefore movingField 0 1 (fun _ => 0))
            + momentum (1 : ℤ) 1 (hopsBefore movingField 0 1 (fun _ => 0))
              * momentum (1 : ℤ) 1 (hopsBefore movingField 0 1 (fun _ => 0))
            + momentum (1 : ℤ) 2 (hopsBefore movingField 0 1 (fun _ => 0))
              * momentum (1 : ℤ) 2 (hopsBefore movingField 0 1 (fun _ => 0))))
        * (((hopsBefore movingField 0 1 (fun _ => 0)).length : ℤ)
          * ((hopsBefore movingField 0 1 (fun _ => 0)).length : ℤ))
      = 3 * 3 * ((within (hopsBefore movingField 0 1 (fun _ => 0)) : ℤ) : ℤ) * (1 * 1 * (1 * 1)) := by
  have fit : (3 : ℤ) * (1 * ((drift 0 (hopsAfter movingField 0 1 (fun _ => 0)) : ℤ) : ℤ)
          * ((hopsBefore movingField 0 1 (fun _ => 0)).length : ℤ)
        - 1 * ((drift 0 (hopsBefore movingField 0 1 (fun _ => 0)) : ℤ) : ℤ)
          * ((hopsAfter movingField 0 1 (fun _ => 0)).length : ℤ))
      = ((hopsBefore movingField 0 1 (fun _ => 0)).length : ℤ)
          * ((hopsAfter movingField 0 1 (fun _ => 0)).length : ℤ)
          * (momentum (1 : ℤ) 0 (hopsAfter movingField 0 1 (fun _ => 0))
            - momentum (1 : ℤ) 0 (hopsBefore movingField 0 1 (fun _ => 0))) := by
    decide +kernel
  refine ⟨by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel,
    by decide +kernel, by decide +kernel, fit, ?_⟩
  exact RestResponse.moving_mass (1 : ℤ) 1 3 0 _ _ (walled_length movingField 0 1 (fun _ => 0))
    (by decide +kernel) (by decide +kernel) fit

end WallPush
end Physics
end InformationTheory
