-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Further.StationMirror
public import LongWay.FromTheTop.StationPlanck
public import LongWay.Emc2.MassShell

/-!
# A tick is a record, its hops a station: E = mc² read from the top

One tick on one axis is `n` hops, each forward or back: a record of `n` flips. The station of the
tick's hops is the one-family, weight-one station on them (`Station.oneFamily`, its weight cast to
`ℤ` so the population's statements are in a ring: `onHops`, `hopStation`). Its lift is all the
ticks of `n` hops (`hop_window`), and ONE budget taken one level up, "`f` hops forward"
(`Station.budget`), is the datum; every count below is computed from the station and that budget.

(T1) A tick is a record of its own hops' lift (`tick_mem`); its lifted weight is its forward count
(`weight_forward`, from `Station.oneFamily_weight`) and its mirror's is its back count
(`weight_back`; the mirror flips every hop, `forward_mirror`).

(T2) CONSERVATION IS THE MIRROR: `Station.weight_mirror` at the tick's station reads, through (T1),
as `TickBudget.tick_conservation` (`mirror_iff_conservation`); the opposite pairs are held × left
(`pairs_eq`), and `TickBudget.budget_sq` reads on the station as budget² − (held − left)² =
4 × held × left (`budget_sq_station`). The owners stay `TickBudget`'s.

(T3) THE POPULATION ONE LEVEL UP: over all ticks of `n` hops, `N² × cov(forward, back) =
−N² × var(forward)` (`cov_forward_back`, `cov_ticks`: `Station.mirror_covariance` through (T1)), and
at every level of the tower, each level the lift of the one below (`tower_cov`).

(T4) WHAT THE BUDGET PINS AT A HOP: for the budget "`f + 1` forward", the ticks holding hop `i`
number `C(n − 1, f)` (`held_hop`: `Station.held_finest`, counted by `ticks_with` from
`Records.records_choose`); THE TWO STAGES: `(f + 1) × (ticks with f + 1 forward) = n × C(n − 1, f)`
(`two_stages_hops`, from `Station.two_stages`).

(T5) THREE AXES: the station of a tick's hops with the family of a hop its axis (`axes`); the
senses of the hops are a record over it (`senses`), and per axis the mirror statement is
`Station.profile_mirror` (`axis_mirror`). Agreement with `MassShell`, the owner: the drift on an
axis is forward less back (`drift_axis`), the hops on an axis are the family's size
(`steps_axis`), and `within` is four times the opposite pairs of each family plus twice the hops of
every two different families (`within_axes`, from `within_eq` and `one_step_a_tick`).

(T6) TYPED ON THE HIERARCHY: the hops indexed by `Nat_L 0` (`hopsL`, through
`entropyNatEquivNat`); the budget "`E` forward" typed as an object of `Nat_L 2` (`budgetTop`) is,
record by record, the budget (`natL_budget`), so (T4) holds for it (`natL_held`,
`natL_two_stages`), (T3) holds at level zero (`natL_cov`), and `Station.two_stages_natL` at this
station, for any `B : Nat_L 2`, adds the `held` numbers over the positions
(`natL_two_stages_top`). The instance it needed: `DecidableEq (Nat_L 0)`, given here from
`EntropyNat`'s lists (`decEqNatL0`, local).

Lists, whole numbers and `ℤ`; identities only; nothing divided.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace TickIsStation

open TwoReadings (sum sum_map sum_congr_mem sum_ext cov var cov_congr_mem cnt sum_const_nsmul)
open TwoStages (allAddr allAddr_length)
open Records (mem_records records_complete_of_length records_choose countWith)
open Station (oneFamily positions occ mirror)

variable {α : Type}

/-- the station of a window of hops, weighed in the ring ℤ: the one-family, weight-one station
`Station.oneFamily W`, its weight cast -/
def onHops (W : List α) : Station α ℤ :=
  ⟨(oneFamily W).window, (oneFamily W).box, fun a => ((oneFamily W).weight a : ℤ)⟩

/-- the station of a tick's `n` hops -/
def hopStation (n : ℕ) : Station ℕ ℤ := onHops (List.range n)

theorem sum_cast (f : α → ℕ) : ∀ L : List α, sum (fun a => (f a : ℤ)) L = ((sum f L : ℕ) : ℤ)
  | [] => rfl
  | a :: L => by
      show (f a : ℤ) + sum (fun a => (f a : ℤ)) L = ((f a + sum f L : ℕ) : ℤ)
      rw [sum_cast f L, Nat.cast_add]

theorem onHops_window (W : List α) : (onHops W).lift.window = (oneFamily W).lift.window := rfl

theorem onHops_weight (W : List α) (p : List Bool) :
    (onHops W).lift.weight p = (((oneFamily W).lift.weight p : ℕ) : ℤ) :=
  sum_cast _ _

theorem onHops_total (W : List α) : (onHops W).total = (W.length : ℤ) := by
  show sum (fun _ => ((1 : ℕ) : ℤ)) W = _
  rw [sum_cast, TwoReadings.sum_const_nsmul, smul_eq_mul, Nat.mul_one]

/-- (T1) a record of the hops' lift weighs its forward hops -/
theorem weight_forward (W : List α) (p : List Bool) (hp : p ∈ (onHops W).lift.window) :
    (onHops W).lift.weight p = TickBudget.forward p := by
  rw [onHops_weight, Station.oneFamily_weight W p hp, TickBudget.forward_eq_numOnes]

theorem forward_mirror : ∀ p : List Bool, TickBudget.forward (mirror p) = TickBudget.back p
  | [] => rfl
  | b :: p => by
      show (if (!b) = true then 1 else 0) + TickBudget.forward (mirror p)
        = (if b = true then 0 else 1) + TickBudget.back p
      rw [forward_mirror p]; cases b <;> rfl

/-- (T1) the mirror of a record of the hops' lift weighs its back hops -/
theorem weight_back (W : List α) (p : List Bool) (hp : p ∈ (onHops W).lift.window) :
    (onHops W).lift.weight (mirror p) = TickBudget.back p := by
  rw [weight_forward W (mirror p) (Station.mirror_mem_lift _ p hp), forward_mirror]

/-- (T1) a tick is a record of the lift of its own hops' station -/
theorem tick_mem (p : List Bool) : p ∈ (hopStation p.length).lift.window :=
  records_complete_of_length _ _ (List.length_range).symm

/-- (T1) a tick weighs its forward hops in the lift of its own hops' station -/
theorem tick_forward (p : List Bool) :
    (hopStation p.length).lift.weight p = TickBudget.forward p :=
  weight_forward _ p (tick_mem p)

/-- (T1) a tick's mirror weighs the tick's back hops -/
theorem tick_back (p : List Bool) :
    (hopStation p.length).lift.weight (mirror p) = TickBudget.back p :=
  weight_back _ p (tick_mem p)

/-- the whole weight of a tick's hops is its count of hops -/
theorem tick_total (p : List Bool) : (hopStation p.length).total = (p.length : ℤ) := by
  rw [hopStation, onHops_total, List.length_range]

/-- (T2) THE MIRROR IS CONSERVATION: `Station.weight_mirror` at the station of a tick's hops reads,
through (T1), as `TickBudget.tick_conservation`, which stays the owner -/
theorem mirror_iff_conservation (p : List Bool) :
    ((hopStation p.length).lift.weight p + (hopStation p.length).lift.weight (mirror p)
        = (hopStation p.length).total)
      ↔ TickBudget.forward p + TickBudget.back p = (p.length : ℤ) := by
  rw [tick_forward, tick_back, tick_total]

/-- (T2) the opposite pairs are the product of the weight a tick holds and the weight it leaves -/
theorem pairs_eq (p : List Bool) :
    TickBudget.pairs p
      = (hopStation p.length).lift.weight p * (hopStation p.length).lift.weight (mirror p) := by
  rw [tick_forward, tick_back]; rfl

/-- (T2) the budget squared less (held − left)² is four times held × left: `TickBudget.budget_sq`,
which stays the owner, read on the station -/
theorem budget_sq_station (p : List Bool) :
    (hopStation p.length).total * (hopStation p.length).total
        - ((hopStation p.length).lift.weight p - (hopStation p.length).lift.weight (mirror p))
          * ((hopStation p.length).lift.weight p - (hopStation p.length).lift.weight (mirror p))
      = 4 * ((hopStation p.length).lift.weight p
          * (hopStation p.length).lift.weight (mirror p)) := by
  rw [← pairs_eq, tick_total, tick_forward, tick_back]
  exact TickBudget.budget_sq p

/-- (T3) THE POPULATION ONE LEVEL UP: over all the records of a window of hops,
`N² × covariance(forward, back) = −N² × variance(forward)`: `Station.mirror_covariance` read
through (T1) -/
theorem cov_forward_back (W : List α) :
    cov TickBudget.forward TickBudget.back (onHops W).lift.window
      = -var TickBudget.forward (onHops W).lift.window := by
  have h := Station.mirror_covariance (onHops W)
  rw [cov_congr_mem _ TickBudget.forward _ TickBudget.back _
    (fun p hp => weight_forward W p hp) (fun p hp => weight_back W p hp)] at h
  rw [h]
  exact congrArg Neg.neg (cov_congr_mem _ _ _ _ _ (fun p hp => weight_forward W p hp)
    (fun p hp => weight_forward W p hp))


/-- (T3) THE POPULATION AT EVERY LEVEL of the tower over the hops: `Station.tower_mirror_covariance`
at this station; level `k + 1` is the lift of level `k`, read from the one above -/
theorem tower_cov (W : List α) (k : ℕ) :
    cov ((onHops W).tower (k + 1)).weight (fun p => ((onHops W).tower (k + 1)).weight (mirror p))
        ((onHops W).tower (k + 1)).window
      = -var ((onHops W).tower (k + 1)).weight ((onHops W).tower (k + 1)).window :=
  Station.tower_mirror_covariance (onHops W) k

/-- a record of the hops' lift weighs its count of trues, in ℤ -/
theorem weight_numOnes (W : List α) (p : List Bool) (hp : p ∈ (onHops W).lift.window) :
    (onHops W).lift.weight p = (numOnes p : ℤ) := by
  rw [onHops_weight, Station.oneFamily_weight W p hp]

theorem decide_cast_eq (m f : ℕ) : decide ((m : ℤ) = (f : ℤ)) = Nat.beq m f := by
  cases h : Nat.beq m f
  · exact decide_eq_false (fun e => Nat.ne_of_beq_eq_false h (Int.ofNat.inj e))
  · exact decide_eq_true (congrArg _ (Nat.eq_of_beq_eq_true h))

theorem length_eq_sum {β : Type} (L : List β) : L.length = sum (fun _ => (1 : ℕ)) L := by
  rw [sum_const_nsmul, smul_eq_mul, Nat.mul_one]

/-- THE TICKS WITH `f` FORWARD, counted from the budget: the records of a window of hops that the
budget `f` occupies number `C(m, f)`, `m` the window's length (`Records.records_choose`) -/
theorem ticks_with (W : List α) (f : ℕ) :
    ((onHops W).lift.window.filter ((onHops W).budget (f : ℤ))).length = W.length.choose f := by
  rw [length_eq_sum, Physics.GridRotation.sum_filter_cond]
  refine Eq.trans ?_ ((Station.countWith_eq_sum f _).symm.trans (records_choose _ f))
  refine sum_congr_mem _ _ _ (fun p hp => ?_)
  show cond (decide ((onHops W).lift.weight p = (f : ℤ))) 1 0 = _
  rw [weight_numOnes W p hp, decide_cast_eq]

/-- (T4) WHAT THE BUDGET PINS AT A HOP: for the budget "`f + 1` forward" one level up, the ticks
holding hop `i` number `C(m − 1, f)`: `Station.held_finest` at the hops' station, counted by
`ticks_with` on the window with hop `i` left out -/
theorem held_hop (W : List α) (f i : ℕ) (hi : i < W.length) :
    (onHops W).held ((onHops W).budget ((f : ℤ) + 1)) i = (W.length - 1).choose f := by
  have ha : W[i]? = some W[i] := List.getElem?_eq_getElem hi
  have h := Station.held_finest (onHops W) (f : ℤ) i W[i] ha
  have hw : (onHops W).weight W[i] = 1 := Nat.cast_one
  rw [hw] at h
  rw [h]
  exact (ticks_with (W.eraseIdx i) f).trans (by rw [List.length_eraseIdx_of_lt hi])

/-- (T4) THE TWO STAGES: `(f + 1) × (ticks with f + 1 forward) = m × C(m − 1, f)`, from
`Station.two_stages` at the budget "`f + 1` forward" with (T4) at every hop -/
theorem two_stages_hops (W : List α) (f : ℕ) :
    ((f : ℤ) + 1) * ((onHops W).lift.window.filter ((onHops W).budget ((f : ℤ) + 1))).length
      = W.length * (W.length - 1).choose f := by
  have h := Station.two_stages (onHops W) ((onHops W).budget ((f : ℤ) + 1))
  rw [Station.weight_restrict] at h
  have hl : sum (onHops W).lift.weight
      ((onHops W).lift.window.filter ((onHops W).budget ((f : ℤ) + 1)))
      = ((onHops W).lift.window.filter ((onHops W).budget ((f : ℤ) + 1))).length • ((f : ℤ) + 1) := by
    rw [← sum_const_nsmul]
    exact sum_congr_mem _ _ _ (fun p hp => of_decide_eq_true (List.mem_filter.mp hp).2)
  have hr : sum (fun x => (onHops W).held ((onHops W).budget ((f : ℤ) + 1)) x.1 • (onHops W).weight x.2)
      ((List.range (onHops W).window.length).zip (onHops W).window)
      = ((List.range W.length).zip W).length • (((W.length - 1).choose f : ℕ) : ℤ) := by
    rw [← sum_const_nsmul]
    refine sum_congr_mem _ _ _ (fun x hx => ?_)
    have hx1 : x.1 < W.length := List.mem_range.mp (List.of_mem_zip hx).1
    show (onHops W).held _ x.1 • ((1 : ℕ) : ℤ) = _
    rw [held_hop W f x.1 hx1, Nat.cast_one, nsmul_eq_mul, mul_one]
  rw [hl, hr, List.length_zip, List.length_range, Nat.min_self, nsmul_eq_mul, nsmul_eq_mul] at h
  rw [mul_comm]; exact h


/-! ## (T3) over all the ticks of `n` hops -/

/-- the lift of a tick's `n` hops is all the ticks of `n` hops -/
theorem hop_window (n : ℕ) : (hopStation n).lift.window = allAddr n := Station.positions_window n

/-- (T3) OVER ALL THE TICKS OF `n` HOPS: `N² × covariance(forward, back) = −N² × variance(forward)` -/
theorem cov_ticks (n : ℕ) :
    cov TickBudget.forward TickBudget.back (allAddr n) = -var TickBudget.forward (allAddr n) := by
  rw [← hop_window]; exact cov_forward_back (List.range n)

/-! ## (T5) Three axes: the family of a hop is its axis -/

open MassShell (Hop comp)

/-- the station of a tick's hops on three axes: each hop a unit, its family its axis, weight one -/
def axes (t : List Hop) : Station Hop ℤ := ⟨t, fun h => [h.1.val], fun _ => 1⟩

/-- the senses of a tick's hops: the record over its window, forward `true` -/
def senses (t : List Hop) : List Bool := (axes t).restrict Prod.snd

/-- the forward hops on axis `a`: the profile of the senses at the family `[a]` -/
def forwardOn (a : Fin 3) (t : List Hop) : ℕ := (axes t).count [a.val] (occ t (senses t))

/-- the back hops on axis `a`: the profile of the senses' mirror at the family `[a]` -/
def backOn (a : Fin 3) (t : List Hop) : ℕ := (axes t).count [a.val] (occ t (mirror (senses t)))

/-- (T5) PER AXIS, THE MIRROR: forward + back on axis `a` = the hops on axis `a`
(`Station.profile_mirror` at the family `[a]`) -/
theorem axis_mirror (a : Fin 3) (t : List Hop) :
    forwardOn a t + backOn a t = (axes t).size [a.val] :=
  Station.profile_mirror (axes t) [a.val] (senses t) (Station.restrict_mem _ _)

theorem beq_axis (x a : Fin 3) : ([x.val] == [a.val]) = decide (x = a) := by
  revert x a; decide

theorem count_occ_cons (t : List Hop) (F : List ℕ) (h : Hop) (c : Bool) (q : List Bool) :
    (axes (h :: t)).count F (occ (h :: t) (c :: q))
      = cond c (cond ([h.1.val] == F) 1 0) 0 + (axes t).count F (occ t q) := by
  cases c
  · exact (Nat.zero_add _).symm
  · rfl

theorem comp_split (a : Fin 3) (h : Hop) :
    comp a h = ((cond h.2 (cond ([h.1.val] == [a.val]) 1 0) 0 : ℕ) : ℤ)
      - ((cond (!h.2) (cond ([h.1.val] == [a.val]) 1 0) 0 : ℕ) : ℤ) := by
  obtain ⟨x, b⟩ := h
  revert a x b; decide

theorem comp_sq (a : Fin 3) (h : Hop) :
    comp a h * comp a h = ((cond ([h.1.val] == [a.val]) 1 0 : ℕ) : ℤ) := by
  obtain ⟨x, b⟩ := h
  revert a x b; decide

/-- (T5) agreement: the drift on axis `a` (`MassShell.drift`, the owner) is forward less back -/
theorem drift_axis (a : Fin 3) : ∀ t : List Hop,
    MassShell.drift a t = (forwardOn a t : ℤ) - (backOn a t : ℤ)
  | [] => rfl
  | h :: t => by
      rw [MassShell.drift_cons, drift_axis a t, comp_split]
      show _ = (((axes (h :: t)).count [a.val] (occ (h :: t) (h.2 :: senses t)) : ℕ) : ℤ)
        - (((axes (h :: t)).count [a.val] (occ (h :: t) ((!h.2) :: mirror (senses t))) : ℕ) : ℤ)
      rw [count_occ_cons, count_occ_cons, Nat.cast_add, Nat.cast_add]
      simp only [forwardOn, backOn, axes]
      ring

/-- (T5) agreement: the hops on axis `a` (`MassShell.steps`, the owner) are the family's size -/
theorem steps_axis (a : Fin 3) : ∀ t : List Hop, MassShell.steps a t = ((axes t).size [a.val] : ℤ)
  | [] => rfl
  | h :: t => by
      have ih := steps_axis a t
      simp only [MassShell.steps, TwoReadings.board, List.map_cons, Conservation.quantaSq] at ih ⊢
      rw [ih, one_mul, comp_sq]
      show _ = (((cond ([h.1.val] == [a.val]) 1 0 + (axes t).count [a.val] t : ℕ)) : ℤ)
      rw [Nat.cast_add]; rfl

/-- (T5) THE WITHIN ON THREE AXES, read on the station: four times the opposite pairs of each
family, plus twice the hops of every two different families. From `MassShell.within_eq` and
`MassShell.one_step_a_tick`, which stay the owners. -/
theorem within_axes (t : List Hop) :
    MassShell.within t
      = 4 * ((forwardOn 0 t : ℤ) * backOn 0 t + (forwardOn 1 t : ℤ) * backOn 1 t
          + (forwardOn 2 t : ℤ) * backOn 2 t)
        + 2 * (((axes t).size [0] : ℤ) * (axes t).size [1] + ((axes t).size [0] : ℤ) * (axes t).size [2]
          + ((axes t).size [1] : ℤ) * (axes t).size [2]) := by
  have hN := MassShell.one_step_a_tick t
  rw [steps_axis, steps_axis, steps_axis] at hN
  have s0 := congrArg (Nat.cast : ℕ → ℤ) (axis_mirror 0 t)
  have s1 := congrArg (Nat.cast : ℕ → ℤ) (axis_mirror 1 t)
  have s2 := congrArg (Nat.cast : ℕ → ℤ) (axis_mirror 2 t)
  rw [Nat.cast_add] at s0 s1 s2
  rw [MassShell.within_eq, ← hN]
  simp only [MassShell.driftSq]
  rw [drift_axis, drift_axis, drift_axis]
  change _ = _ + 2 * (((axes t).size [(0 : Fin 3).val] : ℤ) * (axes t).size [(1 : Fin 3).val]
    + ((axes t).size [(0 : Fin 3).val] : ℤ) * (axes t).size [(2 : Fin 3).val]
    + ((axes t).size [(1 : Fin 3).val] : ℤ) * (axes t).size [(2 : Fin 3).val])
  rw [← s0, ← s1, ← s2]
  ring

/-! ## (T6) Typed on the hierarchy -/

/-- equality of level-zero objects is decided on their lists (the instance `two_stages_natL`
needs at `n = 0`) -/
@[instance_reducible] def decEqNatL0 : DecidableEq (Nat_L 0) := inferInstanceAs (DecidableEq EntropyNat)

attribute [local instance] decEqNatL0

/-- a whole number read as a level-zero object, through `entropyNatEquivNat` -/
def toL0 (k : ℕ) : Nat_L 0 := entropyNatEquivNat.symm k

/-- the `n` hops indexed by level-zero objects -/
def hopsL (n : ℕ) : List (Nat_L 0) := (List.range n).map toL0

theorem range_nodup : ∀ n : ℕ, (List.range n).Nodup
  | 0 => List.nodup_nil
  | n + 1 => by
      rw [List.range_succ, List.nodup_append]
      refine ⟨range_nodup n, List.nodup_singleton n, fun a ha b hb e => ?_⟩
      rw [List.mem_singleton.mp hb] at e
      have hlt := List.mem_range.mp ha
      rw [e] at hlt
      exact Nat.lt_irrefl n hlt

theorem hopsL_nodup (n : ℕ) : (hopsL n).Nodup :=
  (range_nodup n).map (fun _ _ e => entropyNatEquivNat.symm.injective e)

theorem hopsL_length (n : ℕ) : (hopsL n).length = n := by
  exact (List.length_map _).trans List.length_range

/-- on a window with no repeats, the record read back from "the units it occupies" is the
record -/
theorem occ_reads {β : Type} [DecidableEq β] : ∀ (L : List β) (p : List Bool), L.Nodup →
    p.length = L.length → L.map (fun a => decide (a ∈ occ L p)) = p
  | [], [], _, _ => rfl
  | [], _ :: _, _, h => absurd h (Nat.succ_ne_zero _)
  | _ :: _, [], _, h => absurd h.symm (Nat.succ_ne_zero _)
  | a :: L, b :: p, hn, h => by
      have ha : a ∉ L := (List.nodup_cons.mp hn).1
      have hL : L.Nodup := (List.nodup_cons.mp hn).2
      have ih := occ_reads L p hL (Nat.succ.inj h)
      rw [List.map_cons]
      congr 1
      · cases b
        · exact decide_eq_false (fun hm => ha (Station.mem_occ L p a hm))
        · exact decide_eq_true (List.mem_cons_self ..)
      · refine Eq.trans (List.map_congr_left (fun x hx => ?_)) ih
        have hxa : x ≠ a := fun e => ha (e ▸ hx)
        cases b
        · rfl
        · exact decide_eq_decide.mpr ⟨fun hm => (List.mem_cons.mp hm).resolve_left hxa,
            fun hm => List.mem_cons_of_mem a hm⟩

/-- the budget one level up typed as an object of level two: its flip on a level-one object `φ` is
the budget's flip on `φ`'s record -/
def budgetTop (W : List α) (E : ℤ) : (α → Bool) → Bool := fun φ => (onHops W).budget E ((onHops W).restrict φ)

/-- (T6) at `n` hops on level zero, the budget typed at level two is the budget, record by record -/
theorem natL_budget (n : ℕ) (E : ℤ) : ∀ p ∈ (onHops (hopsL n)).lift.window,
    (onHops (hopsL n)).fromTop (budgetTop (hopsL n) E) p = (onHops (hopsL n)).budget E p := by
  intro p hp
  show (onHops (hopsL n)).budget E ((hopsL n).map fun a => decide (a ∈ occ (hopsL n) p)) = _
  rw [occ_reads (hopsL n) p (hopsL_nodup n) (mem_records _ p hp)]

theorem held_congr (W : List α) (Ψ Ψ' : List Bool → Bool)
    (h : ∀ p ∈ (onHops W).lift.window, Ψ p = Ψ' p) (i : ℕ) :
    (onHops W).held Ψ i = (onHops W).held Ψ' i :=
  sum_congr_mem _ _ _ (fun p hp => by rw [h p hp])

/-- (T6) the budget `B : Nat_L 2`, "`f + 1` forward", pins at hop `i` of `n` the count `C(n − 1, f)` -/
theorem natL_held (n f i : ℕ) (hi : i < n) :
    (onHops (hopsL n)).held ((onHops (hopsL n)).fromTop (budgetTop (hopsL n) ((f : ℤ) + 1))) i
      = (n - 1).choose f := by
  rw [held_congr _ _ _ (natL_budget n _) i, held_hop _ f i (by rw [hopsL_length]; exact hi),
    hopsL_length]

/-- (T6) the two stages for the budget `B : Nat_L 2`, "`f + 1` forward" -/
theorem natL_two_stages (n f : ℕ) :
    ((f : ℤ) + 1)
        * ((onHops (hopsL n)).lift.window.filter
            ((onHops (hopsL n)).fromTop (budgetTop (hopsL n) ((f : ℤ) + 1)))).length
      = n * (n - 1).choose f := by
  rw [List.filter_congr (natL_budget n _), two_stages_hops, hopsL_length]

/-- (T6) the population at level zero: (T3) at the hops indexed by `Nat_L 0` -/
theorem natL_cov (n : ℕ) :
    cov TickBudget.forward TickBudget.back (onHops (hopsL n)).lift.window
      = -var TickBudget.forward (onHops (hopsL n)).lift.window :=
  cov_forward_back (hopsL n)

/-- (T6) `Station.two_stages_natL` at the hops' station, for any budget `B : Nat_L 2`: weight one,
so the budget's weight two levels up is the `held` numbers added over the positions -/
theorem natL_two_stages_top (n : ℕ) (B : Nat_L 2) :
    (onHops (hopsL n)).lift.lift.weight ((onHops (hopsL n)).lift.restrict ((onHops (hopsL n)).fromTop B))
      = sum (fun x => (((onHops (hopsL n)).held ((onHops (hopsL n)).fromTop B) x.1 : ℕ) : ℤ))
          ((List.range (hopsL n).length).zip (hopsL n)) := by
  rw [Station.two_stages_natL 0 (onHops (hopsL n)) B]
  exact sum_ext (fun x => by
    show _ • ((1 : ℕ) : ℤ) = _
    rw [Nat.cast_one, nsmul_eq_mul, mul_one]) _

/-! ## The tick's own station, at `n` hops -/

/-- (T4) at the tick's `n` hops -/
theorem held_ticks (n f i : ℕ) (hi : i < n) :
    (hopStation n).held ((hopStation n).budget ((f : ℤ) + 1)) i = (n - 1).choose f := by
  have h := held_hop (List.range n) f i (by rw [List.length_range]; exact hi)
  rw [List.length_range] at h
  exact h

/-- (T4) the two stages at the tick's `n` hops -/
theorem two_stages_ticks (n f : ℕ) :
    ((f : ℤ) + 1) * ((hopStation n).lift.window.filter ((hopStation n).budget ((f : ℤ) + 1))).length
      = n * (n - 1).choose f := by
  have h := two_stages_hops (List.range n) f
  rw [List.length_range] at h
  exact h

end TickIsStation
end Physics
end InformationTheory
