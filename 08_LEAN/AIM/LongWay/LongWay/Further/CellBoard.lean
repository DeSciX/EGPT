-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.FieldLevel

/-!
# The board of one cell: its 64 states sorted by count and drift

THE RULE OF THIS FILE. The only data of a statement are the states of one cell. A cell has six
channels, one for each hop `(axis, forward?)`; one occupant to a channel is the grid's rule, so a
state of the cell is one flip per channel, `Hop → Bool`: a budget of six flips, whose `2^6 = 64`
records ARE the states. A state is read as the field (`FieldLevel.Field`) with every cell in that
state, at the cell `0`; every reading here is the field's own reading there (`FieldLevel.fwdF`,
`bwdF`, `driftF`, `fluxF`, `countF`), so nothing is derived twice. There is no collision object: a
head-on pair is a coincidence of the forward and back flips of one axis, and it is counted.

(C1) THE LISTING. The states are the records of six flips (`TwoStages.allAddr 6`) read channel by
channel in the order of `CubicSample.hops` (`ofRecord`); every state is listed (`states_complete`),
a state's record gives it back (`ofRecord_toRecord`, `toRecord_ofRecord`), the listed states'
records are the records of six flips (`records_of_states`), and the listing holds
`64` states (`states_length`).
(C2) ONE STATE'S LINE. On every state and axis the flux is the drift squared plus twice the head-on
pair, `π_a = d_a² + 2·h_a` (`flux_line`, the field's `FieldLevel.flux_pairs` at one cell), so the
count is `ρ = |d|² + 2·Σ_a h_a` (`count_line`); a head-on pair sits only on an axis with no drift
(`pair_still`). PRIMARY: `(ρ, d)`. CARRY: on which axes the head-on pairs sit.
(C3) THE BOARD. Sorted into boxes by `(ρ, d₀, d₁, d₂)` (`key`): in a box the number of head-on
pairs and the trace of the stress (`trace_line`: `ρ² − |d|²`, `LocalBalance.trace_cell` at one cell)
are fixed (`box_fixed`); two states with the same drift and the same head-on pair on every axis
are one state (`box_carry`), so the states of a box differ only in which of the axes with no drift
carry a head-on pair; a box with `j` axes of no drift and `p` head-on pairs holds `C(j, p)` states
(`box_size`), and the sizes of the `54` boxes add to `64` (`books`, `boxes_length`).
(C4) THE HEAD-ON TURN IS A RELABELLING INSIDE ONE BOX. Exchanging the channels of two axes `a ≠ b`
(`turn`) is a bijection of the states, its own inverse (`turn_turn`, `turn_symm`); on a state with a
head-on pair on `a` and no units on `b` it stays in the box (count and every drift kept), moves the
flux by `−2` on `a` and `+2` on `b`, keeps the number of head-on pairs and the trace, moves the
stress on the diagonal by `∓2·ρ`, and the turned state carries the reverse move's conditions
(`head_on_turn`).
(C5) THE POPULATION'S COVARIANCE. Over the 64 states, on every axis, the head-on pairs times the
count are the product of the forward and back sums plus their covariance (`head_on_cov`), and the
numbers are `64 × 16 = 32 × 32 + 0` (`head_on_values`).
No limit, no real number, no division. No statement here uses `Classical.choice`.

## Main statements
* `CellBoard.states_length`, `states_complete`, `records_of_states`, `ofRecord_toRecord`,
  `toRecord_ofRecord` — (C1).
* `CellBoard.flux_line`, `count_line`, `pair_still` — (C2).
* `CellBoard.trace_line`, `stress_line`, `box_fixed`, `box_carry`, `box_size`, `books`,
  `boxes_length` — (C3).
* `CellBoard.turn_turn`, `turn_symm`, `head_on_turn` — (C4).
* `CellBoard.head_on_cov`, `head_on_values` — (C5).
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace CellBoard

open FieldLevel LocalBalance
open MassShell (Hop)
open InverseSquare (bit bit_sq)
open TwoReadings (sum cnt cov)

/-! ## (C1) The listing -/

/-- the state of a cell read from a record of six flips, channel by channel in the order of
`CubicSample.hops`: forward and back on axis `0`, then on `1`, then on `2` -/
def ofRecord (r : List Bool) : Hop → Bool := fun h => r.getD (2 * h.1.val + cond h.2 0 1) false

/-- the record of a state: its six flips in the order of `CubicSample.hops` -/
def toRecord (σ : Hop → Bool) : List Bool := CubicSample.hops.map σ

/-- the states of one cell: the records of six flips, each read as a state -/
def states : List (Hop → Bool) := (TwoStages.allAddr 6).map ofRecord

/-- (C1) a state's record gives it back -/
theorem ofRecord_toRecord (σ : Hop → Bool) : ofRecord (toRecord σ) = σ := by
  funext h
  obtain ⟨a, d⟩ := h
  revert a
  apply CubicSample.fin3_cases <;> cases d <;> rfl

/-- (C1) a record of six flips is the record of its state -/
theorem toRecord_ofRecord : ∀ r : List Bool, r.length = 6 → toRecord (ofRecord r) = r
  | [_, _, _, _, _, _], _ => rfl

/-- (C1) every state is listed -/
theorem states_complete (σ : Hop → Bool) : σ ∈ states := by
  rw [← ofRecord_toRecord σ]
  exact List.mem_map_of_mem (Records.records_complete_of_length 6 (toRecord σ) rfl)

/-- (C1) EACH STATE COUNTS ONCE: the records of the listed states are the records of six flips,
in the listing's order -/
theorem records_of_states : states.map toRecord = TwoStages.allAddr 6 := by
  decide +kernel

/-- (C1) the listing holds `2^6 = 64` states -/
theorem states_length : states.length = 64 := by
  rw [states, List.length_map, TwoStages.allAddr_length]; rfl

/-! ## (C2) One state's line -/

/-- the field with every cell in the state `σ` -/
def cell (σ : Hop → Bool) : Field := fun _ h => σ h

/-- `f_a`: the forward channel on `a` -/
def fwd (σ : Hop → Bool) (a : Fin 3) : ℤ := fwdF (cell σ) a 0

/-- `g_a`: the back channel on `a` -/
def bwd (σ : Hop → Bool) (a : Fin 3) : ℤ := bwdF (cell σ) a 0

/-- `d_a = f_a − g_a` -/
def drift (σ : Hop → Bool) (a : Fin 3) : ℤ := driftF (cell σ) a 0

/-- `π_a = f_a + g_a` -/
def flux (σ : Hop → Bool) (a : Fin 3) : ℤ := fluxF (cell σ) a 0

/-- `ρ = π₀ + π₁ + π₂` -/
def count (σ : Hop → Bool) : ℤ := countF (cell σ) 0

/-- `h_a = f_a · g_a`: the head-on pair on `a`, a coincidence of two flips -/
def pair (σ : Hop → Bool) (a : Fin 3) : ℤ := fwd σ a * bwd σ a

/-- `Σ_a h_a`: the head-on pairs of the state -/
def pairs (σ : Hop → Bool) : ℤ := pair σ 0 + pair σ 1 + pair σ 2

/-- `|d|² = d₀² + d₁² + d₂²` -/
def driftSq (σ : Hop → Bool) : ℤ :=
  drift σ 0 * drift σ 0 + drift σ 1 * drift σ 1 + drift σ 2 * drift σ 2

/-- (C2) ONE STATE'S LINE ON AN AXIS: `π_a = d_a² + 2·h_a`, the field's `flux_pairs` at one cell -/
theorem flux_line (σ : Hop → Bool) (a : Fin 3) :
    flux σ a = drift σ a * drift σ a + 2 * pair σ a :=
  flux_pairs (cell σ) a 0

/-- (C2) ONE STATE'S LINE: the count is the drift squared plus twice the head-on pairs,
`ρ = |d|² + 2·Σ_a h_a` -/
theorem count_line (σ : Hop → Bool) : count σ = driftSq σ + 2 * pairs σ := by
  show flux σ 0 + flux σ 1 + flux σ 2 = driftSq σ + 2 * pairs σ
  rw [flux_line, flux_line, flux_line, driftSq, pairs]; ring

/-- two flips: their pair times their difference is zero -/
theorem bits_pair_still (u v : Bool) : bit u * bit v * (bit u - bit v) = 0 := by
  cases u <;> cases v <;> rfl

/-- (C2) a head-on pair sits only on an axis with no drift: `h_a · d_a = 0` -/
theorem pair_still (σ : Hop → Bool) (a : Fin 3) : pair σ a * drift σ a = 0 :=
  bits_pair_still (σ (a, true)) (σ (a, false))

/-! ## (C3) The board -/

/-- the hops of the units at the cell `0` of the field `cell σ` -/
def hopsAt (σ : Hop → Bool) : List Hop := Stress.hops (cellUnits 0 (placed (cell σ) [0]))

/-- the trace of the stress of the units of a state -/
def trace (σ : Hop → Bool) : ℤ :=
  Stress.stress 0 0 (hopsAt σ) + Stress.stress 1 1 (hopsAt σ) + Stress.stress 2 2 (hopsAt σ)

/-- the box of a state: its count and its drift on the three axes -/
def key (σ : Hop → Bool) : ℤ × ℤ × ℤ × ℤ := (count σ, drift σ 0, drift σ 1, drift σ 2)

/-- `j`: the number of axes with no drift -/
def stillAxes (σ : Hop → Bool) : ℕ :=
  (if drift σ 0 = 0 then 1 else 0) + (if drift σ 1 = 0 then 1 else 0)
    + (if drift σ 2 = 0 then 1 else 0)

theorem mem_cell0 : (0 : Fin 3 → ℤ) ∈ [(0 : Fin 3 → ℤ)] := List.mem_singleton_self _

theorem nodup_cell0 : [(0 : Fin 3 → ℤ)].Nodup := List.nodup_singleton _

theorem density_state (σ : Hop → Bool) : density 0 (placed (cell σ) [0]) = count σ := by
  rw [LatticeEquation.density_is_trace,
    restrict_flux (cell σ) [0] nodup_cell0 0 0 mem_cell0,
    restrict_flux (cell σ) [0] nodup_cell0 1 0 mem_cell0,
    restrict_flux (cell σ) [0] nodup_cell0 2 0 mem_cell0]
  rfl

/-- (C3) THE TRACE OF A STATE is its count squared less its drift squared, `ρ² − |d|²`:
`LocalBalance.trace_cell` at one cell -/
theorem trace_line (σ : Hop → Bool) : trace σ = count σ * count σ - driftSq σ := by
  rw [trace, hopsAt, trace_cell, density_state,
    restrict_drift (cell σ) [0] nodup_cell0 0 0 mem_cell0,
    restrict_drift (cell σ) [0] nodup_cell0 1 0 mem_cell0,
    restrict_drift (cell σ) [0] nodup_cell0 2 0 mem_cell0]
  rfl

/-- (C3) the stress of a state on the diagonal: `ρ·π_c − d_c²` (`LocalBalance.flux_cell` at one
cell) -/
theorem stress_line (σ : Hop → Bool) (c : Fin 3) :
    Stress.stress c c (hopsAt σ) = count σ * flux σ c - drift σ c * drift σ c := by
  have e := flux_cell c c 0 (placed (cell σ) [0])
  rw [density_state, restrict_flux (cell σ) [0] nodup_cell0 c 0 mem_cell0,
    restrict_drift (cell σ) [0] nodup_cell0 c 0 mem_cell0] at e
  rw [hopsAt, show count σ * flux σ c - drift σ c * drift σ c
      = count σ * fluxF (cell σ) c 0 - driftF (cell σ) c 0 * driftF (cell σ) c 0 from rfl, e]
  ring

/-- (C3) the head-on pairs of a state, cleared: `2·Σ_a h_a = ρ − |d|²` -/
theorem pairs_line (σ : Hop → Bool) : 2 * pairs σ = count σ - driftSq σ := by
  rw [count_line]; ring

/-- (C3) IN A BOX THE HEAD-ON PAIRS AND THE TRACE ARE FIXED: two states with the same count and
drift have the same number of head-on pairs and the same trace of the stress -/
theorem box_fixed (σ τ : Hop → Bool) (h : key σ = key τ) :
    pairs σ = pairs τ ∧ trace σ = trace τ := by
  obtain ⟨hρ, h0, h1, h2⟩ : count σ = count τ ∧ drift σ 0 = drift τ 0 ∧ drift σ 1 = drift τ 1
      ∧ drift σ 2 = drift τ 2 := by
    simp only [key, Prod.mk.injEq] at h; exact h
  have hd : driftSq σ = driftSq τ := by rw [driftSq, driftSq, h0, h1, h2]
  refine ⟨?_, ?_⟩
  · have e : 2 * pairs σ = 2 * pairs τ := by rw [pairs_line, pairs_line, hρ, hd]
    exact Int.eq_of_mul_eq_mul_left (by decide) e
  · rw [trace_line, trace_line, hρ, hd]

/-- two pairs of flips with the same difference and the same product are the same flips -/
theorem bits_carry (u v u' v' : Bool) (hd : bit u - bit v = bit u' - bit v')
    (hp : bit u * bit v = bit u' * bit v') : u = u' ∧ v = v' := by
  revert hd hp
  cases u <;> cases v <;> cases u' <;> cases v' <;> decide

/-- (C3) THE CARRY IS THE ONLY FREEDOM IN A BOX: two states with the same drift and the same
head-on pair on every axis are one state -/
theorem box_carry (σ τ : Hop → Bool) (hd : ∀ a, drift σ a = drift τ a)
    (hp : ∀ a, pair σ a = pair τ a) : σ = τ := by
  funext h
  obtain ⟨a, e⟩ := h
  have := bits_carry (σ (a, true)) (σ (a, false)) (τ (a, true)) (τ (a, false)) (hd a) (hp a)
  cases e
  · exact this.2
  · exact this.1

/-- the boxes of the board: the distinct keys of the states -/
def boxes : List (ℤ × ℤ × ℤ × ℤ) := (states.map key).dedup

/-- the states of the box `k` -/
def box (k : ℤ × ℤ × ℤ × ℤ) : List (Hop → Bool) := states.filter fun τ => decide (key τ = k)

theorem box_size_all :
    states.all (fun σ => decide ((box (key σ)).length = (stillAxes σ).choose (pairs σ).toNat)) = true := by
  decide +kernel

/-- (C3) THE SIZE OF A BOX: the box of a state with `j` axes of no drift and `p` head-on pairs holds
`C(j, p)` states -/
theorem box_size (σ : Hop → Bool) : (box (key σ)).length = (stillAxes σ).choose (pairs σ).toNat := by
  have h := List.all_eq_true.mp box_size_all σ (states_complete σ)
  exact of_decide_eq_true h

/-- (C3) THE BOOKS: the boxes' sizes add to the 64 states -/
theorem books : sum (fun k => (box k).length) boxes = 64 := by
  decide +kernel

/-- (C3) the board has `54` boxes -/
theorem boxes_length : boxes.length = 54 := by
  decide +kernel

/-! ## (C4) The head-on turn -/

/-- the axis `c` with `a` and `b` exchanged -/
def swap (a b c : Fin 3) : Fin 3 := if c = a then b else if c = b then a else c

/-- THE TURN: the channels of the axes `a` and `b` exchanged -/
def turn (a b : Fin 3) (σ : Hop → Bool) : Hop → Bool := fun h => σ (swap a b h.1, h.2)

theorem swap_left (a b : Fin 3) : swap a b a = b := ite_eq_left_of_eq_true _ _ (eq_true rfl)

theorem swap_right (a b : Fin 3) (hab : a ≠ b) : swap a b b = a := by
  rw [swap, ite_eq_right_of_eq_false _ _ (eq_false (Ne.symm hab)), ite_eq_left_of_eq_true _ _ (eq_true rfl)]

theorem swap_other (a b c : Fin 3) (ha : c ≠ a) (hb : c ≠ b) : swap a b c = c := by
  rw [swap, ite_eq_right_of_eq_false _ _ (eq_false ha), ite_eq_right_of_eq_false _ _ (eq_false hb)]

theorem swap_swap (a b c : Fin 3) : swap a b (swap a b c) = c := by
  rcases Decidable.em (c = a) with ha | ha
  · rw [ha, swap_left]
    rcases Decidable.em (a = b) with hab | hab
    · rw [hab, swap_left]
    · exact swap_right a b hab
  · rcases Decidable.em (c = b) with hb | hb
    · rw [hb, swap_right a b (fun e => ha (hb.trans e.symm)), swap_left]
    · rw [swap_other a b c ha hb, swap_other a b c ha hb]

/-- (C4) the turn is its own inverse -/
theorem turn_turn (a b : Fin 3) (σ : Hop → Bool) : turn a b (turn a b σ) = σ := by
  funext h
  show σ (swap a b (swap a b h.1), h.2) = σ h
  rw [swap_swap]

theorem swap_comm (a b : Fin 3) (c : Fin 3) : swap b a c = swap a b c := by
  rcases Decidable.em (c = a) with ha | ha
  · rcases Decidable.em (c = b) with hb | hb
    · subst ha; subst hb; rfl
    · rw [ha, swap_left, swap_right b a (fun e => hb (ha.trans e.symm))]
  · rcases Decidable.em (c = b) with hb | hb
    · rw [hb, swap_left, swap_right a b (fun e => ha (hb.trans e.symm))]
    · rw [swap_other a b c ha hb, swap_other b a c hb ha]

/-- (C4) the turn of `b` onto `a` is the turn of `a` onto `b`: the reverse move is the same map -/
theorem turn_symm (a b : Fin 3) (σ : Hop → Bool) : turn b a σ = turn a b σ := by
  funext h
  show σ (swap b a h.1, h.2) = σ (swap a b h.1, h.2)
  rw [swap_comm]

/-- three readings of the axes taken in the exchanged order add to the same total -/
theorem sum_swap (F : Fin 3 → ℤ) (a b : Fin 3) (hab : a ≠ b) :
    F (swap a b 0) + F (swap a b 1) + F (swap a b 2) = F 0 + F 1 + F 2 := by
  revert a b
  apply CubicSample.fin3_cases <;> apply CubicSample.fin3_cases <;> intro hab
  · exact absurd rfl hab
  · show F 1 + F 0 + F 2 = F 0 + F 1 + F 2; ring
  · show F 2 + F 1 + F 0 = F 0 + F 1 + F 2; ring
  · show F 1 + F 0 + F 2 = F 0 + F 1 + F 2; ring
  · exact absurd rfl hab
  · show F 0 + F 2 + F 1 = F 0 + F 1 + F 2; ring
  · show F 2 + F 1 + F 0 = F 0 + F 1 + F 2; ring
  · show F 0 + F 2 + F 1 = F 0 + F 1 + F 2; ring
  · exact absurd rfl hab

theorem drift_turn (a b c : Fin 3) (σ : Hop → Bool) : drift (turn a b σ) c = drift σ (swap a b c) :=
  rfl

theorem flux_turn (a b c : Fin 3) (σ : Hop → Bool) : flux (turn a b σ) c = flux σ (swap a b c) :=
  rfl

theorem pair_turn (a b c : Fin 3) (σ : Hop → Bool) : pair (turn a b σ) c = pair σ (swap a b c) :=
  rfl

theorem count_turn (a b : Fin 3) (hab : a ≠ b) (σ : Hop → Bool) : count (turn a b σ) = count σ :=
  sum_swap (flux σ) a b hab

theorem pairs_turn (a b : Fin 3) (hab : a ≠ b) (σ : Hop → Bool) : pairs (turn a b σ) = pairs σ :=
  sum_swap (pair σ) a b hab

theorem driftSq_turn (a b : Fin 3) (hab : a ≠ b) (σ : Hop → Bool) :
    driftSq (turn a b σ) = driftSq σ :=
  sum_swap (fun c => drift σ c * drift σ c) a b hab

/-- a head-on pair is two occupied channels -/
theorem bits_full (u v : Bool) (h : bit u * bit v = 1) : u = true ∧ v = true := by
  revert h; cases u <;> cases v <;> decide

/-- no units on an axis is two empty channels -/
theorem bits_empty (u v : Bool) (h : bit u + bit v = 0) : u = false ∧ v = false := by
  revert h; cases u <;> cases v <;> decide

/-- (C4) THE HEAD-ON TURN IS A RELABELLING INSIDE ONE BOX. For axes `a ≠ b` and a state with a
head-on pair on `a` and no units on `b`, the turn keeps the box (count and every drift), moves the
flux by `−2` on `a` and `+2` on `b`, keeps the number of head-on pairs and the trace, moves the
stress on the diagonal by `−2·ρ` on `a` and `+2·ρ` on `b`; the turned state has a head-on pair on
`b` and no units on `a`, the conditions of the reverse move, which is the same map and gives the
state back. -/
theorem head_on_turn (a b : Fin 3) (hab : a ≠ b) (σ : Hop → Bool) (hp : pair σ a = 1)
    (he : flux σ b = 0) :
    key (turn a b σ) = key σ
      ∧ flux (turn a b σ) a = flux σ a - 2
      ∧ flux (turn a b σ) b = flux σ b + 2
      ∧ pairs (turn a b σ) = pairs σ
      ∧ trace (turn a b σ) = trace σ
      ∧ Stress.stress a a (hopsAt (turn a b σ)) = Stress.stress a a (hopsAt σ) - 2 * count σ
      ∧ Stress.stress b b (hopsAt (turn a b σ)) = Stress.stress b b (hopsAt σ) + 2 * count σ
      ∧ pair (turn a b σ) b = 1 ∧ flux (turn a b σ) a = 0
      ∧ turn b a (turn a b σ) = σ := by
  obtain ⟨fa, ba⟩ := bits_full (σ (a, true)) (σ (a, false)) hp
  obtain ⟨fb, bb⟩ := bits_empty (σ (b, true)) (σ (b, false)) he
  have da : drift σ a = 0 := by
    show bit (σ (a, true)) - bit (σ (a, false)) = 0; rw [fa, ba]; rfl
  have db : drift σ b = 0 := by
    show bit (σ (b, true)) - bit (σ (b, false)) = 0; rw [fb, bb]; rfl
  have πa : flux σ a = 2 := by
    show bit (σ (a, true)) + bit (σ (a, false)) = 2; rw [fa, ba]; rfl
  have hd : ∀ c, drift (turn a b σ) c = drift σ c := fun c => by
    rw [drift_turn]
    rcases Decidable.em (c = a) with ha | ha
    · rw [ha, swap_left, da, db]
    · rcases Decidable.em (c = b) with hb | hb
      · rw [hb, swap_right a b hab, da, db]
      · rw [swap_other a b c ha hb]
  have hρ := count_turn a b hab σ
  have fA : flux (turn a b σ) a = flux σ b := by rw [flux_turn, swap_left]
  have fB : flux (turn a b σ) b = flux σ a := by rw [flux_turn, swap_right a b hab]
  refine ⟨?_, ?_, ?_, pairs_turn a b hab σ, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · show (count (turn a b σ), drift (turn a b σ) 0, drift (turn a b σ) 1, drift (turn a b σ) 2)
      = (count σ, drift σ 0, drift σ 1, drift σ 2)
    rw [hρ, hd 0, hd 1, hd 2]
  · rw [fA, he, πa]; rfl
  · rw [fB, he, πa]; rfl
  · rw [trace_line, trace_line, hρ, driftSq_turn a b hab σ]
  · rw [stress_line, stress_line, hρ, fA, hd a, he, πa]; ring
  · rw [stress_line, stress_line, hρ, fB, hd b, he, πa]; ring
  · rw [pair_turn, swap_right a b hab, hp]
  · rw [fA, he]
  · rw [turn_symm, turn_turn]

/-! ## (C5) The population's covariance -/

/-- (C5) THE HEAD-ON PAIRS OF THE CELL OVER ITS STATES, cleared: on every axis, the count of states
times the head-on pairs is the product of the forward and back sums plus their covariance -/
theorem head_on_cov (a : Fin 3) :
    (cnt states : ℤ) * sum (fun σ => pair σ a) states
      = sum (fun σ => fwd σ a) states * sum (fun σ => bwd σ a) states
        + cov (fun σ => fwd σ a) (fun σ => bwd σ a) states := by
  simp only [cov, pair]; ring

/-- (C5) the numbers on every axis: `64` states, `16` head-on pairs, `32` forward and `32` back
flips, covariance `0`: `64 × 16 = 32 × 32 + 0` -/
theorem head_on_values (a : Fin 3) :
    (cnt states : ℤ) = 64 ∧ sum (fun σ => pair σ a) states = 16
      ∧ sum (fun σ => fwd σ a) states = 32 ∧ sum (fun σ => bwd σ a) states = 32
      ∧ cov (fun σ => fwd σ a) (fun σ => bwd σ a) states = 0 := by
  revert a
  apply CubicSample.fin3_cases <;> decide

end CellBoard
end Physics
end InformationTheory
