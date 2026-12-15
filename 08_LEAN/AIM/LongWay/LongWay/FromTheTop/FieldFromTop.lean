-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.FromTheTop.StationPlanck
public import LongWay.Further.StationMirror
public import LongWay.Source.ShortestCode
public import LongWay.Further.Counted
public import LongWay.FromTheTop.CavityFromTop
public import LongWay.Further.FieldConstructible

/-!
# The fluid read from the top: a field is a record, the tick carries the budget onto itself

The data are a station and ONE budget `E` taken one level up (`Station.budget`: the flip on every
record of the window that is on exactly when the record weighs `E`). A bijection `σ` of the
records (an `Equiv.Perm (List Bool)` that keeps a record's length) is a rearrangement of the whole
population over the window (`window_perm`).

(F1) A WEIGHT-KEEPING BIJECTION FIXES THE BUDGET, ANY STATION. When `σ` keeps the lifted weight
(a property of the map): (a) the budget's flip on `σ p` is its flip on `p` (`budget_carried`), so
the records it occupies are the records whose image it occupies (`occupied_same`); (b) `σ` carries
the occupied records onto a rearrangement of themselves (`occupied_carried`), so their number is
unchanged; (c) the carried records weigh what the positions weigh, each counted `held` times
(`books_carried`, `Station.two_stages` read through (b)). The books at the budget:
the occupied records' number times `E` is the positions' `held` numbers times their weights, added
(`books_from_top`).

(F2) THE POPULATION'S TWO READINGS ARE CARRIED: for any length-keeping bijection and any two
readings, covariance and variance over the population are unchanged (`cov_carried`, `var_carried`:
`TwoReadings.cov_map` and `cov_perm`), so `Station.mirror_covariance` holds read through `σ`
(`mirror_covariance_carried`); for the ring's tick: `ring_cov_carried`, `ring_mirror_covariance`.

(F3) THE CLOSED WINDOW'S TICK. Read as the ring of `n + n` cells (`ClosedWindow.ringEquiv`), the
tick of the closed window is the rotation `unshift`, the inverse of `InverseSquare.shiftEquiv`
(`ringTick`, and on records of one length `ringTickA`, which is `ClosedWindow.unshiftA`); the
closed window's step is an `Equiv` of its states (`stepEquiv`, equal to `ClosedWindow.stepA`). On
the one-family, weight-one station of the ring's cells the tick KEEPS THE LIFTED WEIGHT, PROVED
(`ring_tick_weight`: the weight is the count of ones, `Counted.numOnes_unshift`). So (F1) and (F2)
hold for it: the budget "mass `E`"
is fixed (`ring_budget_kept`), the records of mass `E` are rearranged (`ring_states_carried`), the
number of states of mass `E` is the same after the tick (`ring_states_same`), and the mass of the
closed window is kept (`closed_mass_kept`: `ClosedWindow.ring_mass`, `step_is_unshift`). Nothing is
stated over a count of ticks.

(F4) THE FIELD'S STATION. For `Station.field w` a field's record is a lifted unit whose weight is
the window's occupancy (`Station.field_restrict_mem`, `Station.field_weight`, the owners); a field
is occupied by the budget exactly when its placed count is `E` (`field_in_budget`); the budget
`E + 1` pins, at each channel, the count of the records of weight `E` with that channel set aside
(`field_held`, `Station.held_finest` at this station); the books (`field_books`); and over all the
fields on the window, occupancy against vacancy has covariance minus the variance
(`field_mirror_covariance`, `Station.mirror_covariance` read with the weights cast to `ℤ`,
`mirror_covariance_nat`).

(F5) TYPED ON THE HIERARCHY. The budget "`E` occupied channels on `w`" is a flip on every channel
reading (`topBudget`); across `FieldConstructible.fieldEquivLevelOne` (a field is a `Nat_L 1`
object) it is the `Nat_L 2` object `levelTwo` (`levelTwo_reads`); and on a window of distinct cells
its reading on the records through `Station.fromTop` is the budget (`fromTop_budget`,
`field_budget_level_two`). What it needed: the decidable equality of the channels, read coordinate
by coordinate (`cellDecEq`, a local instance), and the window's cells without repeats (so that its
channels have none: `channels_nodup`).

(F6) AT EVERY LEVEL. (F1) and (F2) hold for every level of the tower, the budget of level `n`
flipping the records of level `n + 1` (`tower_budget_carried`, `tower_occupied_carried`,
`tower_books_carried`, `tower_cov_carried`): instantiation, nothing re-proved.

Lists, whole numbers, additive commutative monoids and commutative rings; identities only; nothing
divided. No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace FieldFromTop

open TwoReadings (sum sum_perm sum_congr_mem sum_const_nsmul cov var cov_map cov_perm cov_congr_mem)
open TwoStages (allAddr Addr)
open Station (occ mirror)
open InverseSquare (unshift shiftEquiv length_unshift)
open ClosedWindow (ring ringEquiv stepA unshiftA ringEquiv_step ring_mass closedStep
  step_is_unshift)
open Counted (numOnes_unshift)
open CavityFromTop (perm_of_nodup_of_mem_iff)
open ShortestCode (mem_allAddr allAddr_nodup)
open FieldLevel (Field placed)
open Stress (Placed)
open FieldConstructible (fieldEquivLevelOne channelReadingEquivField)

/-! ## A length-keeping bijection rearranges the population -/

/-- the inverse of a length-keeping bijection keeps length -/
theorem symm_length (σ : Equiv.Perm (List Bool)) (hlen : ∀ p, (σ p).length = p.length)
    (p : List Bool) : (σ.symm p).length = p.length := by
  have h := hlen (σ.symm p)
  rw [Equiv.apply_symm_apply] at h
  exact h.symm

/-- a bijection that maps a duplicate-free list into itself, its inverse too, rearranges it -/
theorem map_perm_of_closed (σ : Equiv.Perm (List Bool)) {L : List (List Bool)} (hL : L.Nodup)
    (hin : ∀ p ∈ L, σ p ∈ L) (hout : ∀ p ∈ L, σ.symm p ∈ L) : (L.map σ).Perm L :=
  perm_of_nodup_of_mem_iff _ _ (List.Nodup.map σ.injective hL) hL (fun x => ⟨fun hx => by
      obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
      exact hin y hy,
    fun hx => List.mem_map.2 ⟨σ.symm x, hout x hx, σ.apply_symm_apply x⟩⟩)

/-- THE POPULATION IS REARRANGED: a length-keeping bijection maps the records of depth `m` onto a
rearrangement of themselves -/
theorem window_perm (σ : Equiv.Perm (List Bool)) (hlen : ∀ p, (σ p).length = p.length) (m : ℕ) :
    ((allAddr m).map σ).Perm (allAddr m) :=
  map_perm_of_closed σ (allAddr_nodup m)
    (fun p hp => (mem_allAddr m _).2 ((hlen p).trans ((mem_allAddr m p).1 hp)))
    (fun p hp => (mem_allAddr m _).2 ((symm_length σ hlen p).trans ((mem_allAddr m p).1 hp)))

/-- a length-keeping bijection that keeps a flip on the records rearranges the records it keeps -/
theorem filter_perm (σ : Equiv.Perm (List Bool)) (hlen : ∀ p, (σ p).length = p.length) (m : ℕ)
    (q : List Bool → Bool) (hq : ∀ p ∈ allAddr m, q (σ p) = q p) :
    (((allAddr m).filter q).map σ).Perm ((allAddr m).filter q) :=
  map_perm_of_closed σ ((allAddr_nodup m).filter q)
    (fun p hp => by
      obtain ⟨h1, h2⟩ := List.mem_filter.1 hp
      exact List.mem_filter.2
        ⟨(mem_allAddr m _).2 ((hlen p).trans ((mem_allAddr m p).1 h1)), (hq p h1).trans h2⟩)
    (fun p hp => by
      obtain ⟨h1, h2⟩ := List.mem_filter.1 hp
      have hs : σ.symm p ∈ allAddr m :=
        (mem_allAddr m _).2 ((symm_length σ hlen p).trans ((mem_allAddr m p).1 h1))
      refine List.mem_filter.2 ⟨hs, ?_⟩
      have h3 := hq (σ.symm p) hs
      rw [Equiv.apply_symm_apply] at h3
      exact h3.symm.trans h2)

/-! ## (F1) A weight-keeping bijection fixes the budget, any station -/

section F1
variable {α M : Type} [AddCommMonoid M] [DecidableEq M]

/-- (F1)(a) THE BUDGET IS FIXED: the budget's flip on `σ p` is its flip on `p` -/
theorem budget_carried (S : Station α M) (E : M) (σ : Equiv.Perm (List Bool))
    (hσ : ∀ p ∈ S.lift.window, S.lift.weight (σ p) = S.lift.weight p)
    (p : List Bool) (hp : p ∈ S.lift.window) : S.budget E (σ p) = S.budget E p := by
  show decide (S.lift.weight (σ p) = E) = decide (S.lift.weight p = E)
  rw [hσ p hp]

/-- (F1)(a) the records the budget occupies are the records whose image it occupies -/
theorem occupied_same (S : Station α M) (E : M) (σ : Equiv.Perm (List Bool))
    (hσ : ∀ p ∈ S.lift.window, S.lift.weight (σ p) = S.lift.weight p) :
    S.lift.window.filter (fun p => S.budget E (σ p)) = S.lift.window.filter (S.budget E) :=
  List.filter_congr (fun p hp => budget_carried S E σ hσ p hp)

/-- (F1)(b) THE OCCUPIED RECORDS ARE CARRIED ONTO THEMSELVES: `σ` maps the records the budget
occupies to a rearrangement of themselves -/
theorem occupied_carried (S : Station α M) (E : M) (σ : Equiv.Perm (List Bool))
    (hlen : ∀ p, (σ p).length = p.length)
    (hσ : ∀ p ∈ S.lift.window, S.lift.weight (σ p) = S.lift.weight p) :
    ((S.lift.window.filter (S.budget E)).map σ).Perm (S.lift.window.filter (S.budget E)) :=
  filter_perm σ hlen S.window.length (S.budget E) (fun p hp => budget_carried S E σ hσ p hp)

/-- (F1)(c) THE BOOKS ARE CARRIED: the carried records weigh what the positions of the window
weigh, each counted `held` times (`Station.two_stages`, read through (b)) -/
theorem books_carried (S : Station α M) (E : M) (σ : Equiv.Perm (List Bool))
    (hlen : ∀ p, (σ p).length = p.length)
    (hσ : ∀ p ∈ S.lift.window, S.lift.weight (σ p) = S.lift.weight p) :
    sum S.lift.weight ((S.lift.window.filter (S.budget E)).map σ)
      = sum (fun x => S.held (S.budget E) x.1 • S.weight x.2)
          ((List.range S.window.length).zip S.window) :=
  (sum_perm S.lift.weight (occupied_carried S E σ hlen hσ)).trans
    ((Station.weight_restrict S.lift (S.budget E)).symm.trans (Station.two_stages S (S.budget E)))

/-- THE BOOKS AT THE BUDGET: the occupied records' number times `E` is the positions' `held`
numbers times their weights, added (`Station.two_stages` at the budget) -/
theorem books_from_top (S : Station α M) (E : M) :
    (S.lift.window.filter (S.budget E)).length • E
      = sum (fun x => S.held (S.budget E) x.1 • S.weight x.2)
          ((List.range S.window.length).zip S.window) := by
  rw [← sum_const_nsmul E (S.lift.window.filter (S.budget E)),
    sum_congr_mem (fun _ => E) S.lift.weight _
      (fun p hp => (of_decide_eq_true (List.mem_filter.1 hp).2).symm)]
  exact (Station.weight_restrict S.lift (S.budget E)).symm.trans (Station.two_stages S (S.budget E))

end F1

/-! ## (F2) The population's two readings are carried -/

section F2
variable {α M : Type} [AddCommMonoid M] {R : Type} [CommRing R]

/-- (F2) THE COVARIANCE IS CARRIED: for a length-keeping bijection of the records and any two
readings, the covariance over the population is unchanged -/
theorem cov_carried (S : Station α M) (σ : Equiv.Perm (List Bool))
    (hlen : ∀ p, (σ p).length = p.length) (f g : List Bool → R) :
    cov (fun p => f (σ p)) (fun p => g (σ p)) S.lift.window = cov f g S.lift.window :=
  (cov_map f g σ S.lift.window).symm.trans (cov_perm f g (window_perm σ hlen S.window.length))

/-- (F2) THE VARIANCE IS CARRIED -/
theorem var_carried (S : Station α M) (σ : Equiv.Perm (List Bool))
    (hlen : ∀ p, (σ p).length = p.length) (g : List Bool → R) :
    var (fun p => g (σ p)) S.lift.window = var g S.lift.window :=
  cov_carried S σ hlen g g

/-- (F2) `Station.mirror_covariance` READ THROUGH `σ`: weight held against weight left has
covariance minus the variance -/
theorem mirror_covariance_carried (S : Station α R) (σ : Equiv.Perm (List Bool))
    (hlen : ∀ p, (σ p).length = p.length) :
    cov (fun p => S.lift.weight (σ p)) (fun p => S.lift.weight (mirror (σ p))) S.lift.window
      = -var (fun p => S.lift.weight (σ p)) S.lift.window :=
  (cov_carried S σ hlen S.lift.weight (fun p => S.lift.weight (mirror p))).trans
    ((Station.mirror_covariance S).trans (congrArg Neg.neg (var_carried S σ hlen S.lift.weight).symm))

end F2

/-- a count added over a list, cast to `ℤ`, is the casts added -/
theorem natCast_sum {α : Type} (w : α → ℕ) : ∀ L : List α,
    ((sum w L : ℕ) : ℤ) = sum (fun a => (w a : ℤ)) L
  | [] => rfl
  | a :: L => by
      show ((w a + sum w L : ℕ) : ℤ) = (w a : ℤ) + sum (fun a => (w a : ℤ)) L
      rw [Nat.cast_add, natCast_sum w L]

/-- `Station.mirror_covariance` for a station weighed in whole numbers, the weights cast to `ℤ` -/
theorem mirror_covariance_nat {α : Type} (S : Station α ℕ) :
    cov (fun p => (S.lift.weight p : ℤ)) (fun p => (S.lift.weight (mirror p) : ℤ)) S.lift.window
      = -var (fun p => (S.lift.weight p : ℤ)) S.lift.window := by
  have h := Station.mirror_covariance (⟨S.window, S.box, fun a => (S.weight a : ℤ)⟩ : Station α ℤ)
  have e : ∀ p, (⟨S.window, S.box, fun a => (S.weight a : ℤ)⟩ : Station α ℤ).lift.weight p
      = (S.lift.weight p : ℤ) := fun p => (natCast_sum S.weight _).symm
  refine (cov_congr_mem _ _ _ _ S.lift.window (fun p _ => (e p).symm)
    (fun p _ => (e (mirror p)).symm)).trans (h.trans (congrArg Neg.neg ?_))
  exact cov_congr_mem _ _ _ _ S.lift.window (fun p _ => e p) (fun p _ => e p)

/-! ## (F3) The closed window's tick -/

/-- (F3) THE TICK OF THE RING: one rotation, the inverse of `InverseSquare.shiftEquiv` -/
def ringTick : Equiv.Perm (List Bool) := shiftEquiv.symm

theorem ringTick_apply (p : List Bool) : ringTick p = unshift p := rfl

theorem ringTick_length (p : List Bool) : (ringTick p).length = p.length := length_unshift p

/-- (F3) the tick on the records of one length -/
def ringTickA (m : ℕ) : Addr m ≃ Addr m :=
  ringTick.subtypeEquiv (fun p => by rw [ringTick_length])

/-- (F3) it is `ClosedWindow.unshiftA` -/
theorem ringTickA_apply (m : ℕ) (r : Addr m) : ringTickA m r = unshiftA m r := rfl

/-- (F3) THE CLOSED WINDOW'S STEP IS AN EQUIV OF ITS STATES: the ring's tick read back through
`ClosedWindow.ringEquiv` -/
def stepEquiv (n : ℕ) : Addr n × Addr n ≃ Addr n × Addr n :=
  (ringEquiv n).trans ((ringTickA (n + n)).trans (ringEquiv n).symm)

/-- (F3) and it is the closed window's step `ClosedWindow.stepA` (from `ringEquiv_step`) -/
theorem stepEquiv_apply (n : ℕ) (x : Addr n × Addr n) : stepEquiv n x = stepA n x := by
  show (ringEquiv n).symm (ringTickA (n + n) (ringEquiv n x)) = stepA n x
  rw [ringTickA_apply, ← ringEquiv_step, Equiv.symm_apply_apply]

/-- (F3) THE TICK KEEPS THE LIFTED WEIGHT, PROVED: on the one-family, weight-one station of the
ring's `n + n` cells a record weighs its count of ones, and the rotation keeps it -/
theorem ring_tick_weight (n : ℕ) :
    ∀ p ∈ (Station.positions (n + n)).lift.window,
      (Station.positions (n + n)).lift.weight (ringTick p)
        = (Station.positions (n + n)).lift.weight p := by
  intro p hp
  have hp' : ringTick p ∈ (Station.positions (n + n)).lift.window :=
    Records.records_complete_of_length _ _ ((ringTick_length p).trans (Records.mem_records _ p hp))
  exact (Station.oneFamily_weight (List.range (n + n)) _ hp').trans
    ((numOnes_unshift p).trans (Station.oneFamily_weight (List.range (n + n)) _ hp).symm)

/-- (F3)(a) THE BUDGET "MASS `E`" ON THE RING IS FIXED BY THE TICK: (F1)(a) at the tick -/
theorem ring_budget_kept (n E : ℕ) (p : List Bool)
    (hp : p ∈ (Station.positions (n + n)).lift.window) :
    (Station.positions (n + n)).budget E (ringTick p) = (Station.positions (n + n)).budget E p :=
  budget_carried _ E ringTick (ring_tick_weight n) p hp

/-- (F3)(b) THE RECORDS OF MASS `E` ARE REARRANGED BY THE TICK: (F1)(b) at the tick -/
theorem ring_states_carried (n E : ℕ) :
    (((Station.positions (n + n)).lift.window.filter ((Station.positions (n + n)).budget E)).map
        ringTick).Perm
      ((Station.positions (n + n)).lift.window.filter ((Station.positions (n + n)).budget E)) :=
  occupied_carried _ E ringTick ringTick_length (ring_tick_weight n)

/-- (F3) THE NUMBER OF STATES OF MASS `E` IS THE SAME AFTER THE TICK -/
theorem ring_states_same (n E : ℕ) :
    ((Station.positions (n + n)).lift.window.filter
        (fun p => (Station.positions (n + n)).budget E (ringTick p))).length
      = ((Station.positions (n + n)).lift.window.filter
          ((Station.positions (n + n)).budget E)).length :=
  congrArg List.length (List.filter_congr (fun p hp => ring_budget_kept n E p hp))

/-- (F2) FOR THE RING: any two readings of the ring's records keep their covariance through the
tick -/
theorem ring_cov_carried {R : Type} [CommRing R] (n : ℕ) (f g : List Bool → R) :
    cov (fun p => f (ringTick p)) (fun p => g (ringTick p)) (Station.positions (n + n)).lift.window
      = cov f g (Station.positions (n + n)).lift.window :=
  cov_carried _ ringTick ringTick_length f g

/-- (F2) FOR THE RING: `Station.mirror_covariance` after the tick: mass held against mass left
has covariance minus the variance -/
theorem ring_mirror_covariance (n : ℕ) :
    cov (fun p => ((Station.positions (n + n)).lift.weight (ringTick p) : ℤ))
        (fun p => ((Station.positions (n + n)).lift.weight (mirror (ringTick p)) : ℤ))
        (Station.positions (n + n)).lift.window
      = -var (fun p => ((Station.positions (n + n)).lift.weight (ringTick p) : ℤ))
          (Station.positions (n + n)).lift.window :=
  (ring_cov_carried n _ _).trans ((mirror_covariance_nat _).trans
    (congrArg Neg.neg (ring_cov_carried n _ _).symm))

/-- (F3) THE CLOSED WINDOW KEEPS ITS MASS through its step (`ClosedWindow.ring_mass`,
`step_is_unshift`) -/
theorem closed_mass_kept (fw bk : List Bool) (h : fw.length = bk.length) :
    numOnes (closedStep fw bk).1 + numOnes (closedStep fw bk).2 = numOnes fw + numOnes bk := by
  rw [← ring_mass, step_is_unshift fw bk h, numOnes_unshift, ring_mass]

/-- (F3) THE CLOSED WINDOW'S STATE STAYS IN ITS BUDGET: after its step its ring is occupied by
the ring's budget "mass `E`" exactly when it was -/
theorem closed_budget_kept (n : ℕ) (fw bk : List Bool) (hf : fw.length = n) (hb : bk.length = n)
    (E : ℕ) :
    (Station.positions (n + n)).budget E (ring (closedStep fw bk).1 (closedStep fw bk).2)
      = (Station.positions (n + n)).budget E (ring fw bk) := by
  rw [step_is_unshift fw bk (hf.trans hb.symm)]
  refine ring_budget_kept n E _ (Records.records_complete_of_length _ _ ?_)
  show (fw ++ bk.reverse).length = (List.range (n + n)).length
  rw [List.length_append, List.length_reverse, hf, hb, List.length_range]

/-! ## (F4) The field's station -/

/-- (F4) a field is occupied by the budget exactly when its placed count on the window is `E` -/
theorem field_in_budget (φ : Field) (w : List (Fin 3 → ℤ)) (E : ℕ) :
    (Station.field w).budget E ((Station.field w).restrict fun c => φ c.1 c.2)
      = decide ((placed φ w).length = E) := by
  show decide ((Station.field w).lift.weight ((Station.field w).restrict fun c => φ c.1 c.2) = E) = _
  rw [Station.field_weight]

/-- (F4) WHAT THE BUDGET PINS AT A CHANNEL: the records of `E + 1` occupied channels that hold the
channel at position `i` are as many as the records of `E` occupied channels with that channel set
aside (`Station.held_finest` at the field's station) -/
theorem field_held (w : List (Fin 3 → ℤ)) (E i : ℕ) (hi : i < (Station.field w).window.length) :
    (Station.field w).held ((Station.field w).budget (E + 1)) i
      = (((Station.field w).on ((Station.field w).window.eraseIdx i)).lift.window.filter
          (((Station.field w).on ((Station.field w).window.eraseIdx i)).budget E)).length :=
  Station.held_finest (Station.field w) E i _ (List.getElem?_eq_getElem hi)

/-- (F4) THE BOOKS OF THE FIELD: the fields of `E` occupied channels, counted, times `E`, are the
channels' `held` numbers added -/
theorem field_books (w : List (Fin 3 → ℤ)) (E : ℕ) :
    ((Station.field w).lift.window.filter ((Station.field w).budget E)).length • E
      = sum (fun x => (Station.field w).held ((Station.field w).budget E) x.1
            • (Station.field w).weight x.2)
          ((List.range (Station.field w).window.length).zip (Station.field w).window) :=
  books_from_top (Station.field w) E

/-- (F4) OVER ALL THE FIELDS ON THE WINDOW: occupancy against vacancy has covariance minus the
variance -/
theorem field_mirror_covariance (w : List (Fin 3 → ℤ)) :
    cov (fun p => ((Station.field w).lift.weight p : ℤ))
        (fun p => ((Station.field w).lift.weight (mirror p) : ℤ)) (Station.field w).lift.window
      = -var (fun p => ((Station.field w).lift.weight p : ℤ)) (Station.field w).lift.window :=
  mirror_covariance_nat (Station.field w)

/-! ## (F5) Typed on the hierarchy -/

/-- the equality of two cells, read coordinate by coordinate (constructive: the instance Mathlib
finds for functions on `Fin 3` prints `Classical.choice`) -/
@[instance_reducible] def cellDecEq : DecidableEq (Fin 3 → ℤ) := fun f g =>
  if h : f 0 = g 0 ∧ f 1 = g 1 ∧ f 2 = g 2 then
    isTrue (funext fun i => match i with
      | ⟨0, _⟩ => h.1
      | ⟨1, _⟩ => h.2.1
      | ⟨2, _⟩ => h.2.2
      | ⟨k + 3, hk⟩ => absurd hk (by omega))
  else isFalse (fun e => h ⟨congrFun e 0, congrFun e 1, congrFun e 2⟩)

section F5
attribute [local instance high] cellDecEq

/-- the six hops are distinct -/
theorem hops_nodup : CubicSample.hops.Nodup := by decide

/-- on a window of distinct cells the channels are distinct -/
theorem channels_nodup : ∀ w : List (Fin 3 → ℤ), w.Nodup →
    (w.flatMap fun y => CubicSample.hops.map fun h => (y, h)).Nodup
  | [], _ => List.nodup_nil
  | y :: w, hw => by
      have hw' := List.nodup_cons.mp hw
      rw [List.flatMap_cons, List.nodup_append]
      refine ⟨List.Nodup.map (fun _ _ e => (Prod.mk.inj e).2) hops_nodup, channels_nodup w hw'.2, ?_⟩
      intro a ha b hb e
      obtain ⟨h, _, rfl⟩ := List.mem_map.1 ha
      obtain ⟨z, hz, hb'⟩ := List.mem_flatMap.1 hb
      obtain ⟨h', _, rfl⟩ := List.mem_map.1 hb'
      exact hw'.1 ((Prod.mk.inj e).1 ▸ hz)

/-- on a window without repeats, the record of the units a record holds is the record itself -/
theorem map_mem_occ {β : Type} [DecidableEq β] : ∀ (L : List β) (p : List Bool), L.Nodup →
    p.length = L.length → L.map (fun a => decide (a ∈ occ L p)) = p
  | [], [], _, _ => rfl
  | [], _ :: _, _, h => absurd h (Nat.succ_ne_zero _)
  | _ :: _, [], _, h => absurd h.symm (Nat.succ_ne_zero _)
  | a :: L, b :: p, hL, h => by
      have hL' := List.nodup_cons.mp hL
      have ih := map_mem_occ L p hL'.2 (Nat.succ.inj h)
      cases b
      · show decide (a ∈ occ L p) :: L.map (fun x => decide (x ∈ occ L p)) = false :: p
        rw [ih, decide_eq_false (fun h' => hL'.1 (Station.mem_occ L p a h'))]
      · show decide (a ∈ a :: occ L p) :: L.map (fun x => decide (x ∈ a :: occ L p)) = true :: p
        rw [decide_eq_true (List.mem_cons_self ..)]
        refine congrArg (true :: ·) ((List.map_congr_left (fun x hx => ?_)).trans ih)
        exact decide_eq_decide.mpr ⟨fun h' => (List.mem_cons.1 h').resolve_left
          (fun e => hL'.1 (e ▸ hx)), List.mem_cons_of_mem a⟩

/-- (F5) THE BUDGET "`E` OCCUPIED CHANNELS ON `w`" as a flip on every channel reading: an object
one level above the fields -/
def topBudget (w : List (Fin 3 → ℤ)) (E : ℕ) : (Placed → Bool) → Bool :=
  fun ψ => decide ((Station.field w).lift.weight ((Station.field w).restrict ψ) = E)

/-- (F5) THE SAME BUDGET AS A `Nat_L 2` OBJECT: a flip on every `Nat_L 1` object, each read as a
field across `FieldConstructible.fieldEquivLevelOne` -/
def levelTwo (w : List (Fin 3 → ℤ)) (E : ℕ) : Nat_L 2 :=
  fun g => topBudget w E (channelReadingEquivField.symm (fieldEquivLevelOne.symm g))

/-- (F5) the level-two object read on a channel reading is the budget -/
theorem levelTwo_reads (w : List (Fin 3 → ℤ)) (E : ℕ) (ψ : Placed → Bool) :
    levelTwo w E (fieldEquivLevelOne (channelReadingEquivField ψ)) = topBudget w E ψ := by
  show topBudget w E (channelReadingEquivField.symm
      (fieldEquivLevelOne.symm (fieldEquivLevelOne (channelReadingEquivField ψ)))) = _
  rw [Equiv.symm_apply_apply, Equiv.symm_apply_apply]

/-- (F5) THE BUDGET READ FROM THE TOP: on a window of distinct cells, the level-two budget read on
the records through `Station.fromTop` is the station's budget -/
theorem fromTop_budget (w : List (Fin 3 → ℤ)) (hw : w.Nodup) (E : ℕ) :
    ∀ p ∈ (Station.field w).lift.window,
      (Station.field w).fromTop (topBudget w E) p = (Station.field w).budget E p := by
  intro p hp
  exact congrArg (fun r => decide ((Station.field w).lift.weight r = E))
    (map_mem_occ (Station.field w).window p (channels_nodup w hw) (Records.mem_records _ p hp))

/-- (F5) THE SAME, FROM THE `Nat_L 2` OBJECT -/
theorem field_budget_level_two (w : List (Fin 3 → ℤ)) (hw : w.Nodup) (E : ℕ) :
    ∀ p ∈ (Station.field w).lift.window,
      (Station.field w).fromTop
          (fun ψ => levelTwo w E (fieldEquivLevelOne (channelReadingEquivField ψ))) p
        = (Station.field w).budget E p := by
  have e : (fun ψ => levelTwo w E (fieldEquivLevelOne (channelReadingEquivField ψ)))
      = topBudget w E := funext (levelTwo_reads w E)
  rw [e]
  exact fromTop_budget w hw E

end F5

/-! ## (F6) At every level -/

section F6
variable {α M : Type} [AddCommMonoid M]

/-- (F6) the budget of level `n`, on the records of level `n + 1`, is fixed by a weight-keeping
bijection -/
theorem tower_budget_carried [DecidableEq M] (S : Station α M) (n : ℕ) (E : M)
    (σ : Equiv.Perm (List Bool))
    (hσ : ∀ p ∈ (S.tower (n + 1)).window, (S.tower (n + 1)).weight (σ p) = (S.tower (n + 1)).weight p)
    (p : List Bool) (hp : p ∈ (S.tower (n + 1)).window) :
    (S.tower n).budget E (σ p) = (S.tower n).budget E p :=
  budget_carried (S.tower n) E σ hσ p hp

/-- (F6) the records of level `n + 1` the budget occupies are carried onto themselves -/
theorem tower_occupied_carried [DecidableEq M] (S : Station α M) (n : ℕ) (E : M)
    (σ : Equiv.Perm (List Bool)) (hlen : ∀ p, (σ p).length = p.length)
    (hσ : ∀ p ∈ (S.tower (n + 1)).window, (S.tower (n + 1)).weight (σ p) = (S.tower (n + 1)).weight p) :
    (((S.tower (n + 1)).window.filter ((S.tower n).budget E)).map σ).Perm
      ((S.tower (n + 1)).window.filter ((S.tower n).budget E)) :=
  occupied_carried (S.tower n) E σ hlen hσ

/-- (F6) the books carried at level `n + 1` -/
theorem tower_books_carried [DecidableEq M] (S : Station α M) (n : ℕ) (E : M)
    (σ : Equiv.Perm (List Bool)) (hlen : ∀ p, (σ p).length = p.length)
    (hσ : ∀ p ∈ (S.tower (n + 1)).window, (S.tower (n + 1)).weight (σ p) = (S.tower (n + 1)).weight p) :
    sum (S.tower (n + 1)).weight (((S.tower (n + 1)).window.filter ((S.tower n).budget E)).map σ)
      = sum (fun x => (S.tower n).held ((S.tower n).budget E) x.1 • (S.tower n).weight x.2)
          ((List.range (S.tower n).window.length).zip (S.tower n).window) :=
  books_carried (S.tower n) E σ hlen hσ

/-- (F6) the covariance of any two readings of the records of level `n + 1` is carried -/
theorem tower_cov_carried {R : Type} [CommRing R] (S : Station α M) (n : ℕ)
    (σ : Equiv.Perm (List Bool)) (hlen : ∀ p, (σ p).length = p.length) (f g : List Bool → R) :
    cov (fun p => f (σ p)) (fun p => g (σ p)) (S.tower (n + 1)).window
      = cov f g (S.tower (n + 1)).window :=
  cov_carried (S.tower n) σ hlen f g

end F6

end FieldFromTop
end Physics
end InformationTheory
