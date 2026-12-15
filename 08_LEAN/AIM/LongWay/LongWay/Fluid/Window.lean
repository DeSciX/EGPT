-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.Channels
public import LongWay.Gravity.HeadOnCount

/-!
# The sample window: walls, a space cut into windows, and the records as the fields

The population is one list of placed units (`Stress.Placed`), taken whole. A WINDOW is a list of
cells; a window's reading of a cell field is the field added over its cells. A RUN is the window
of `n` cells `x₀, x₀ + e_b, …, x₀ + (n − 1)·e_b` on an axis `b` (`run`); `walk b n x₀ = x₀ + n·e_b`
is the cell after it. The WALL before a cell `y` stands between `y − e_b` and `y`.

* (W1) `window_drift`, `window_flux`: over one tick the window's drift and its flux on `b` change
  only by the four channels at its two walls:
  `ΔG = ρ₊(x₋₁) + ρ₋(x₀) − ρ₊(x_{n−1}) − ρ₋(x_n)`, `ΔΠ = ρ₊(x₋₁) − ρ₋(x₀) − ρ₊(x_{n−1}) + ρ₋(x_n)`.
  Proved by induction on `n` from `Channels.fwd_tick`, `bwd_tick` (with `momentum_axis`,
  `flux_axis`): the inside cancels in pairs. In wall form (`window_drift_walls`,
  `window_flux_walls`): `ΔG = wallDrift(x₀) − wallDrift(x_n)`, `ΔΠ = wallFlux(x₀) − wallFlux(x_n)`.
* (W2) `two_windows_drift`, `cut_additive`, `cut_drift`, `cut_flux`: two adjacent windows share a
  wall, whose terms enter their two laws with opposite signs; for a run cut into any number of
  windows of any lengths the windows' changes add up to the whole run's, which has only the two
  outer walls.
* (W6) `numOnes_record`, `coin_record`, `head_on_window`: on the restriction of a field to a
  window of distinct cells (`FieldLevel.placed`; a run is one, `run_nodup`), where exclusion by
  channel is a theorem (`FieldLevel.restrict_channels`), the record of a hop read over a window
  has `numOnes` = the window's sum of that hop's channel, and `coin fw bk` = the window's sum of
  `ρ₊·ρ₋`.
* (W3) `below_coord`, `above_coord`, `walk_coord`, `mem_run_coord`, `run_nodup`: the coordinates
  of a run on its axis; a run is a window of distinct cells. `window_trace` sums
  `LocalBalance.trace_cell` over a window.

The grid's wall is `WalledWindow.wallStep`, under which a turned unit stays in its cell for the
tick; it keeps one unit to a channel (`WalledWindow.new_wall_keeps`), and its step on the window's
records is `ClosedWindow.closedStep`, one rotation of the ring.

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace Window

open TwoReadings MassShell Stress LocalBalance LatticeEquation Channels
open FieldLevel (Field placed restrict_channels)

/-! ## Runs of cells on an axis -/

theorem comp_pair (b i : Fin 3) : comp i (b, false) + comp i (b, true) = 0 := by
  revert b i; decide

/-- one cell on and one cell back is the same cell -/
theorem below_above (b : Fin 3) (x : Fin 3 → ℤ) : below b (above b x) = x := by
  funext i
  show x i - comp i (b, false) - comp i (b, true) = x i
  rw [sub_sub, comp_pair, sub_zero]

/-- the cell `x + n·e_b` -/
def walk (b : Fin 3) : ℕ → (Fin 3 → ℤ) → (Fin 3 → ℤ)
  | 0, x => x
  | k + 1, x => walk b k (above b x)

/-- the run of `n` cells `x, x + e_b, …, x + (n − 1)·e_b` -/
def run (b : Fin 3) : ℕ → (Fin 3 → ℤ) → List (Fin 3 → ℤ)
  | 0, _ => []
  | n + 1, x => x :: run b n (above b x)

/-- the drift on `b` of a window: `g_b` added over its cells -/
def windowDrift (b : Fin 3) (w : List (Fin 3 → ℤ)) (s : List Placed) : ℤ :=
  TwoReadings.sum (fun y => momentumDensity b y s) w

/-- the flux on `b` of a window (its count of units hopping on `b`): `Π_bb` added over its cells -/
def windowFlux (b : Fin 3) (w : List (Fin 3 → ℤ)) (s : List Placed) : ℤ :=
  TwoReadings.sum (fun y => fluxDensity b b y s) w

/-- the drift carried across the wall before `y`, from `y − e_b` into `y`: `ρ₊(y − e_b) + ρ₋(y)` -/
def wallDrift (b : Fin 3) (y : Fin 3 → ℤ) (s : List Placed) : ℤ := fwd b (below b y) s + bwd b y s

/-- the count carried across the wall before `y`, from `y − e_b` into `y`: `ρ₊(y − e_b) − ρ₋(y)` -/
def wallFlux (b : Fin 3) (y : Fin 3 → ℤ) (s : List Placed) : ℤ := fwd b (below b y) s - bwd b y s

theorem walk_succ (b : Fin 3) : ∀ (n : ℕ) (x : Fin 3 → ℤ), walk b (n + 1) x = above b (walk b n x)
  | 0, _ => rfl
  | n + 1, x => walk_succ b n (above b x)

theorem walk_add (b : Fin 3) : ∀ (m n : ℕ) (x : Fin 3 → ℤ), walk b (m + n) x = walk b n (walk b m x)
  | 0, n, x => by rw [Nat.zero_add]; rfl
  | m + 1, n, x => by rw [Nat.succ_add]; exact walk_add b m n (above b x)

theorem run_add (b : Fin 3) : ∀ (m n : ℕ) (x : Fin 3 → ℤ),
    run b (m + n) x = run b m x ++ run b n (walk b m x)
  | 0, n, x => by rw [Nat.zero_add]; rfl
  | m + 1, n, x => by
      rw [Nat.succ_add]
      show x :: run b (m + n) (above b x) = x :: (run b m (above b x) ++ run b n (walk b m (above b x)))
      rw [run_add b m n (above b x)]

/-! ## (W1) The window's law has only wall terms -/

/-- (W1) THE WINDOW'S DRIFT. Over one tick the drift on `b` of the run of `n` cells from `x`
changes only by the four channels at its two walls:
`ΔG = ρ₊(x − e_b) + ρ₋(x) − ρ₊(x_n − e_b) − ρ₋(x_n)`, `x_n = x + n·e_b`. -/
theorem window_drift (b : Fin 3) (s : List Placed) : ∀ (n : ℕ) (x : Fin 3 → ℤ),
    windowDrift b (run b n x) (advance s) - windowDrift b (run b n x) s
      = fwd b (below b x) s + bwd b x s - fwd b (below b (walk b n x)) s - bwd b (walk b n x) s
  | 0, x => by
      show (0 : ℤ) - 0 = fwd b (below b x) s + bwd b x s - fwd b (below b x) s - bwd b x s; ring
  | n + 1, x => by
      have ih := window_drift b s n (above b x)
      show (momentumDensity b x (advance s) + windowDrift b (run b n (above b x)) (advance s))
          - (momentumDensity b x s + windowDrift b (run b n (above b x)) s)
        = fwd b (below b x) s + bwd b x s - fwd b (below b (walk b n (above b x))) s
          - bwd b (walk b n (above b x)) s
      rw [show (momentumDensity b x (advance s) + windowDrift b (run b n (above b x)) (advance s))
          - (momentumDensity b x s + windowDrift b (run b n (above b x)) s)
          = (momentumDensity b x (advance s) - momentumDensity b x s)
            + (windowDrift b (run b n (above b x)) (advance s) - windowDrift b (run b n (above b x)) s)
          by ring, ih, momentum_tick_axis, momentum_axis, below_above]
      ring

/-- (W1) THE WINDOW'S FLUX (its count on the axis):
`ΔΠ = ρ₊(x − e_b) − ρ₋(x) − ρ₊(x_n − e_b) + ρ₋(x_n)`. -/
theorem window_flux (b : Fin 3) (s : List Placed) : ∀ (n : ℕ) (x : Fin 3 → ℤ),
    windowFlux b (run b n x) (advance s) - windowFlux b (run b n x) s
      = fwd b (below b x) s - bwd b x s - fwd b (below b (walk b n x)) s + bwd b (walk b n x) s
  | 0, x => by
      show (0 : ℤ) - 0 = fwd b (below b x) s - bwd b x s - fwd b (below b x) s + bwd b x s; ring
  | n + 1, x => by
      have ih := window_flux b s n (above b x)
      show (fluxDensity b b x (advance s) + windowFlux b (run b n (above b x)) (advance s))
          - (fluxDensity b b x s + windowFlux b (run b n (above b x)) s)
        = fwd b (below b x) s - bwd b x s - fwd b (below b (walk b n (above b x))) s
          + bwd b (walk b n (above b x)) s
      rw [show (fluxDensity b b x (advance s) + windowFlux b (run b n (above b x)) (advance s))
          - (fluxDensity b b x s + windowFlux b (run b n (above b x)) s)
          = (fluxDensity b b x (advance s) - fluxDensity b b x s)
            + (windowFlux b (run b n (above b x)) (advance s) - windowFlux b (run b n (above b x)) s)
          by ring, ih, Channels.flux_tick_axis, flux_axis, below_above]
      ring

/-- (W1) in wall form: `ΔG = wallDrift(x) − wallDrift(x_n)` -/
theorem window_drift_walls (b : Fin 3) (s : List Placed) (n : ℕ) (x : Fin 3 → ℤ) :
    windowDrift b (run b n x) (advance s) - windowDrift b (run b n x) s
      = wallDrift b x s - wallDrift b (walk b n x) s := by
  rw [window_drift, wallDrift, wallDrift]; ring

/-- (W1) in wall form: `ΔΠ = wallFlux(x) − wallFlux(x_n)` -/
theorem window_flux_walls (b : Fin 3) (s : List Placed) (n : ℕ) (x : Fin 3 → ℤ) :
    windowFlux b (run b n x) (advance s) - windowFlux b (run b n x) s
      = wallFlux b x s - wallFlux b (walk b n x) s := by
  rw [window_flux, wallFlux, wallFlux]; ring

/-! ## (W2) Action and reaction; a run cut into windows -/

/-- (W2) ACTION AND REACTION. Two adjacent windows, the run of `m` cells from `x` and the run of
`n` cells after it, share the wall before `x_m`. It enters the first window's law as
`− wallDrift(x_m)` and the second's as `+ wallDrift(x_m)`; their changes add to the change of the
run of `m + n` cells, which has only the two outer walls. -/
theorem two_windows_drift (b : Fin 3) (s : List Placed) (m n : ℕ) (x : Fin 3 → ℤ) :
    (windowDrift b (run b m x) (advance s) - windowDrift b (run b m x) s)
        + (windowDrift b (run b n (walk b m x)) (advance s) - windowDrift b (run b n (walk b m x)) s)
      = windowDrift b (run b (m + n) x) (advance s) - windowDrift b (run b (m + n) x) s
    ∧ windowDrift b (run b (m + n) x) (advance s) - windowDrift b (run b (m + n) x) s
      = wallDrift b x s - wallDrift b (walk b (m + n) x) s := by
  refine ⟨?_, window_drift_walls b s (m + n) x⟩
  rw [window_drift_walls, window_drift_walls, window_drift_walls, walk_add]; ring

/-- (W2) the same for the flux -/
theorem two_windows_flux (b : Fin 3) (s : List Placed) (m n : ℕ) (x : Fin 3 → ℤ) :
    (windowFlux b (run b m x) (advance s) - windowFlux b (run b m x) s)
        + (windowFlux b (run b n (walk b m x)) (advance s) - windowFlux b (run b n (walk b m x)) s)
      = windowFlux b (run b (m + n) x) (advance s) - windowFlux b (run b (m + n) x) s
    ∧ windowFlux b (run b (m + n) x) (advance s) - windowFlux b (run b (m + n) x) s
      = wallFlux b x s - wallFlux b (walk b (m + n) x) s := by
  refine ⟨?_, window_flux_walls b s (m + n) x⟩
  rw [window_flux_walls, window_flux_walls, window_flux_walls, walk_add]; ring

/-- the run from `x` cut into windows of the lengths `ls`, laid end to end -/
def cut (b : Fin 3) : List ℕ → (Fin 3 → ℤ) → List (List (Fin 3 → ℤ))
  | [], _ => []
  | n :: ls, x => run b n x :: cut b ls (walk b n x)

/-- the windows of a cut, laid end to end, are the whole run -/
theorem flatten_cut (b : Fin 3) : ∀ (ls : List ℕ) (x : Fin 3 → ℤ),
    (cut b ls x).flatten = run b ls.sum x
  | [], _ => rfl
  | n :: ls, x => by
      rw [cut, List.flatten_cons, flatten_cut b ls, List.sum_cons, run_add]

/-- (W2) a cell field added over the windows of a cut is the field added over the whole run -/
theorem cut_additive (b : Fin 3) (F : (Fin 3 → ℤ) → ℤ) (ls : List ℕ) (x : Fin 3 → ℤ) :
    TwoReadings.sum (fun w => TwoReadings.sum F w) (cut b ls x) = TwoReadings.sum F (run b ls.sum x) := by
  rw [← flatten_cut, sum_flatten]

/-- (W2) A RUN CUT INTO WINDOWS. For windows of any lengths `ls` laid end to end, the windows'
changes of drift add to the whole run's, which has only the two outer walls. -/
theorem cut_drift (b : Fin 3) (s : List Placed) : ∀ (ls : List ℕ) (x : Fin 3 → ℤ),
    TwoReadings.sum (fun w => windowDrift b w (advance s) - windowDrift b w s) (cut b ls x)
      = wallDrift b x s - wallDrift b (walk b ls.sum x) s
  | [], x => by show (0 : ℤ) = wallDrift b x s - wallDrift b x s; ring
  | n :: ls, x => by
      show (windowDrift b (run b n x) (advance s) - windowDrift b (run b n x) s)
          + TwoReadings.sum (fun w => windowDrift b w (advance s) - windowDrift b w s) (cut b ls (walk b n x))
        = _
      rw [window_drift_walls, cut_drift b s ls (walk b n x), List.sum_cons, walk_add]; ring

/-- (W2) the same for the flux -/
theorem cut_flux (b : Fin 3) (s : List Placed) : ∀ (ls : List ℕ) (x : Fin 3 → ℤ),
    TwoReadings.sum (fun w => windowFlux b w (advance s) - windowFlux b w s) (cut b ls x)
      = wallFlux b x s - wallFlux b (walk b ls.sum x) s
  | [], x => by show (0 : ℤ) = wallFlux b x s - wallFlux b x s; ring
  | n :: ls, x => by
      show (windowFlux b (run b n x) (advance s) - windowFlux b (run b n x) s)
          + TwoReadings.sum (fun w => windowFlux b w (advance s) - windowFlux b w s) (cut b ls (walk b n x))
        = _
      rw [window_flux_walls, cut_flux b s ls (walk b n x), List.sum_cons, walk_add]; ring

/-! ## (W6) The records are the fields -/

/-- the record of hop `h` read off the population over the window `w`: cell by cell, whether the
channel is occupied -/
def record (h : Hop) (w : List (Fin 3 → ℤ)) (s : List Placed) : List Bool :=
  w.map fun y => decide (hopDensity h y s = 1)

theorem length_record (h : Hop) (w : List (Fin 3 → ℤ)) (s : List Placed) :
    (record h w s).length = w.length := List.length_map _

/-- a channel equal to its own square reads back as itself -/
private theorem bit_channel (h : Hop) (y : Fin 3 → ℤ) (s : List Placed)
    (e : hopDensity h y s * hopDensity h y s = hopDensity h y s) :
    InverseSquare.bit (decide (hopDensity h y s = 1)) = hopDensity h y s := by
  rcases idem_cases e with z | o
  · rw [z]; decide
  · rw [o]; decide

/-- (W6) THE RECORD'S MASS IS THE WINDOW'S CHANNEL SUM. On the restriction of a field `φ` to a
window `v` of distinct cells, read over any window `w`:
`numOnes (record h w (placed φ v)) = Σ_{y ∈ w} ρ_h(y)`. -/
theorem numOnes_record (h : Hop) (φ : Field) (v : List (Fin 3 → ℤ)) (hv : v.Nodup) :
    ∀ w : List (Fin 3 → ℤ), (numOnes (record h w (placed φ v)) : ℤ)
      = TwoReadings.sum (fun y => hopDensity h y (placed φ v)) w
  | [] => rfl
  | y :: w => by
      show (numOnes (decide (hopDensity h y (placed φ v) = 1) :: record h w (placed φ v)) : ℤ)
        = hopDensity h y (placed φ v) + TwoReadings.sum (fun y => hopDensity h y (placed φ v)) w
      rw [InverseSquare.numOnes_cons, numOnes_record h φ v hv w,
        bit_channel h y _ (restrict_channels φ v hv h y)]

/-- the step of `coin_record` where every channel is its own square -/
private theorem coin_record_of (b : Fin 3) (s : List Placed)
    (excl : ∀ h y, hopDensity h y s * hopDensity h y s = hopDensity h y s) :
    ∀ w : List (Fin 3 → ℤ),
      (InverseSquare.coin (record (b, true) w s) (record (b, false) w s) : ℤ)
        = TwoReadings.sum (fun y => fwd b y s * bwd b y s) w
  | [] => rfl
  | y :: w => by
      show (InverseSquare.coin (decide (hopDensity (b, true) y s = 1) :: record (b, true) w s)
          (decide (hopDensity (b, false) y s = 1) :: record (b, false) w s) : ℤ)
        = hopDensity (b, true) y s * hopDensity (b, false) y s
          + TwoReadings.sum (fun y => fwd b y s * bwd b y s) w
      rw [InverseSquare.coin_cons, coin_record_of b s excl w, bit_channel _ y s (excl _ y),
        bit_channel _ y s (excl _ y)]

/-- (W6) THE HEAD-ON PAIRS OF THE RECORDS ARE THE WINDOW'S PAIR FIELD. On the restriction of a
field `φ` to a window `v` of distinct cells, read over any window `w`:
`coin fw bk = Σ_{y ∈ w} ρ₊(y)·ρ₋(y)`, with `fw`, `bk` the forward and back records on `b`. -/
theorem coin_record (b : Fin 3) (φ : Field) (v : List (Fin 3 → ℤ)) (hv : v.Nodup) (w : List (Fin 3 → ℤ)) :
    (InverseSquare.coin (record (b, true) w (placed φ v)) (record (b, false) w (placed φ v)) : ℤ)
      = TwoReadings.sum (fun y => fwd b y (placed φ v) * bwd b y (placed φ v)) w :=
  coin_record_of b (placed φ v) (restrict_channels φ v hv) w

/-- (W6) `HeadOnCount.head_on_pairs` read on the fields of a window: on the restriction of a
field `φ` to a window `v` of distinct cells, read over any window `w`,
`|w| × Σ ρ₊ρ₋ = Σ ρ₊ × Σ ρ₋ + cov`, the covariance of the two records over the window's cells. -/
theorem head_on_window (b : Fin 3) (φ : Field) (v : List (Fin 3 → ℤ)) (hv : v.Nodup)
    (w : List (Fin 3 → ℤ)) :
    (w.length : ℤ) * TwoReadings.sum (fun y => fwd b y (placed φ v) * bwd b y (placed φ v)) w
      = TwoReadings.sum (fun y => fwd b y (placed φ v)) w * TwoReadings.sum (fun y => bwd b y (placed φ v)) w
        + cov (fun x : Bool × Bool => InverseSquare.bit x.1) (fun x => InverseSquare.bit x.2)
            (List.zip (record (b, true) w (placed φ v)) (record (b, false) w (placed φ v))) := by
  have e := HeadOnCount.head_on_pairs (record (b, true) w (placed φ v)) (record (b, false) w (placed φ v))
    (by rw [length_record, length_record])
  rw [length_record, coin_record b φ v hv w, numOnes_record _ φ v hv w, numOnes_record _ φ v hv w] at e
  exact e

/-! ## (W3) Coordinates on an axis; the trace over a window -/

theorem comp_fwd (b : Fin 3) : comp b (b, true) = 1 := by revert b; decide

theorem comp_bwd (b : Fin 3) : comp b (b, false) = -1 := by revert b; decide

/-- the coordinate on `b` of the cell before `y` -/
theorem below_coord (b : Fin 3) (y : Fin 3 → ℤ) : below b y b = y b - 1 := by
  show y b - comp b (b, true) = y b - 1; rw [comp_fwd]

/-- the coordinate on `b` of the cell after `y` -/
theorem above_coord (b : Fin 3) (y : Fin 3 → ℤ) : above b y b = y b + 1 := by
  show y b - comp b (b, false) = y b + 1; rw [comp_bwd]; ring

theorem walk_coord (b : Fin 3) : ∀ (k : ℕ) (y : Fin 3 → ℤ), walk b k y b = y b + k
  | 0, y => by show y b = y b + ((0 : ℕ) : ℤ); push_cast; ring
  | k + 1, y => by
      show walk b k (above b y) b = _
      rw [walk_coord b k (above b y), above_coord]; push_cast; ring

/-- every cell of the run of `n` cells from `x` along `b` lies at `x b`, …, `x b + n − 1` on `b` -/
theorem mem_run_coord (b : Fin 3) : ∀ (n : ℕ) (x y : Fin 3 → ℤ), y ∈ run b n x →
    x b ≤ y b ∧ y b < x b + n
  | 0, _, _, hy => by cases hy
  | n + 1, x, y, hy => by
      rcases List.mem_cons.mp hy with e | e
      · rw [e]; exact ⟨Int.le_refl _, by push_cast; omega⟩
      · have ih := mem_run_coord b n (above b x) y e
        rw [above_coord] at ih
        exact ⟨by omega, by push_cast; omega⟩

/-- a run is a window of distinct cells -/
theorem run_nodup (b : Fin 3) : ∀ (n : ℕ) (x : Fin 3 → ℤ), (run b n x).Nodup
  | 0, _ => List.nodup_nil
  | n + 1, x => by
      refine List.nodup_cons.mpr ⟨fun hx => ?_, run_nodup b n (above b x)⟩
      have h := (mem_run_coord b n (above b x) x hx).1
      rw [above_coord] at h
      omega

theorem onCell_coord (b : Fin 3) (y z : Fin 3 → ℤ) (h : onCell y z = true) : z b = y b := by
  have e := of_decide_eq_true h
  revert b
  exact CubicSample.fin3_cases _ e.1 e.2.1 e.2.2

theorem cellInd_off (y z : Fin 3 → ℤ) (h : onCell y z = false) : cellInd y z = 0 := by
  unfold cellInd; rw [h]; rfl

theorem run_succ_last (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) :
    run b (m + 1) x = run b m x ++ [walk b m x] :=
  run_add b m 1 x

/-- (W3) the trace of the stress added over a window is `Σ (ρ² − |g|²)` over its cells
(`LocalBalance.trace_cell` at every cell of the window) -/
theorem window_trace (w : List (Fin 3 → ℤ)) (s : List Placed) :
    TwoReadings.sum (fun y => stress 0 0 (Stress.hops (cellUnits y s)) + stress 1 1 (Stress.hops (cellUnits y s))
        + stress 2 2 (Stress.hops (cellUnits y s))) w
      = TwoReadings.sum (fun y => density y s * density y s
          - (momentumDensity 0 y s * momentumDensity 0 y s + momentumDensity 1 y s * momentumDensity 1 y s
            + momentumDensity 2 y s * momentumDensity 2 y s)) w :=
  sum_ext (fun y => LocalBalance.trace_cell y s) w

end Window
end Physics
end InformationTheory
