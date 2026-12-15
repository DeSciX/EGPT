-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.FromTheTop.TickIsStation
public import LongWay.FromTheTop.InverseSquareFromTop
public import InformationTheory.EntropyNumber.ContinuumHypothesis
public import LongWay.FromTheTop.FieldFromTop
public import LongWay.FromTheTop.FluidIsStation

/-!
# The defect form: the mass shell from the top, at every level

(1) EVERY UNIT IS NULL: a hop's four-vector (count one; one component of size one) has invariant
zero (`inv_fourOf`).
(2) THE INVARIANT OF A WINDOW IS TWICE THE PAIR TERMS OF ITS UNITS (`within_units`; the pair term
of two hops is `0`, `2` or `1`: `shell_fourOf_cases`).
(3) THE DEFECT OF ANY CUT (`defect`, `defect2`: the whole's invariant less the parts') IS TWICE THE
PAIR TERMS OF ITS PARTS (`defect_eq`, `defect2_eq`): at rest the product of the masses (`defect2_rest`,
and the inverse-square count, `law_from_top_shell`), in motion with the drifts, across all
partitions (`defect_eq`, `defect_finest`) and at every level read from above (`tower_inv_profile`).
(4) COVARIANCE AND CONSERVATION ARE THE CLASS'S OWN STATEMENTS AT THE FOUR-VECTOR CURRENCY: the
`Station` and `FieldFromTop` statements instantiated at `M := Four` (`shell_books`,
`shell_budget_carried`, `shell_occupied_carried`, `shell_cov_carried`), and the second moments'
books (`moment_two_stages`), their table traceless in the shell's signature (`record_trace`).

The author reads the defect form as the algebraic form of general relativity; this module proves
the algebra and contains no metric field, curvature or geodesic.

The currency of a station is taken as a FOUR-VECTOR, `Four = ℤ × ℤ × ℤ × ℤ` (count; drift on each
of three axes). A hop weighs `fourOf h = (1; its component on each axis)`, so the station of a
tick's hops (`shellStation`) lifts each record to its (count; drift 0, drift 1, drift 2): energy and
momentum together, as one budget. The family of a hop is its axis AND its sense
(`[axis, 1 if forward else 0]`): the hops of one family are then instances of one mode, each
weighing the same four-vector.

(R1) THE CURRENCY. A record's lifted weight is `four` of the hops it occupies (`weight_record`),
and `four t = (|t|; drift 0 t, drift 1 t, drift 2 t)` (`four_eq`, against `MassShell.drift`, the
owner); through `Station.weight_restrict`, `weight_restrict_four`.

(R2) THE CLASS'S LAW AT A FOUR-VECTOR BUDGET, by instantiation at `M := Four` of the
`Station` statements proved for every additive cancellative commutative monoid with decidable
equality (as `Station.price_*` does at prices): `shell_held_finest`, `shell_heldFam_slot`,
`shell_slots_rides`, `shell_books` (energy and momentum conserved in one line),
`shell_pinned_iff_lift_family`, `shell_tower_heldFam_slot`, `shell_tower_books`. No uniformity
hypothesis: it is discharged by `Station.finest_uniform`.

(R3) THE INVARIANT AND THE PAIR TERM. `shell x y` is the product of the counts less the products
of the drifts; `inv x = shell x x`. Polarization: `inv (x + y) = inv x + inv y + 2 * shell x y`
(`inv_add`). Agreement with the owners: `MassShell.within t = inv (four t)` (`within_inv`, from
`within_eq`), and `MassShell.pair t u = shell (four t) (four u)` (`pair_shell`).

(R4) THE JOIN OF TWO BODIES. The lifted four-vector adds over a cut window
(`lift_append`, `Station.weight_append`), so the invariant of a joined record is the two
invariants plus twice the pair term (`inv_join_record`); for two ticks, `within_join`, one line
from `MassShell.within_append` (the owner). AT REST (zero drift on every axis) the pair term is the
product of the two counts (`shell_rest`, `within_join_rest`); a body at rest has the four-vector
`atRest` of its count (`four_rest`). The inverse-square count: the right side of
`InverseSquareFromTop.law_from_top` (the owner) is the rest pair term of the two masses times the
two counts of layings (`law_from_top_shell`).

(R5) ACROSS ALL PARTITIONS. For any list of parts the invariant of the whole is the parts'
invariants plus twice the pair terms of every unordered pair (`inv_sum`, any four-vectors;
`within_flatten_shell`, one line from `MassShell.within_flatten`, the owner, with `pairs_shell`).

(R6) ONE LEVEL UP, READ FROM ABOVE. In the lift of the finest reading, a record's four-vector is
the sum over the lower families of (its entry) • (the family's four-vector)
(`lift_four_profile`, `Station.lift_weight_profile` with `Station.finest_uniform`); so its
invariant is `Σ e_F² · inv w_F + 2 Σ_{F before G} e_F e_G · shell w_F w_G` (`inv_lift_profile`, from
`inv_profile`). The same at every level of the tower, each level read from the one above through
`Station.finest_tower_family_weight` (`tower_four_profile`, `tower_inv_profile`).

(R7) THE MIRROR. A record's four-vector and its mirror's add to the window's (`four_mirror`,
`Station.weight_mirror` at `Four`), so `inv (four W) = inv w + inv w' + 2 * shell w w'`
(`inv_mirror`, `within_mirror`). A tick is at rest on an axis exactly when its forward and back
counts on it agree (`rest_axis_iff`, against `TickIsStation.drift_axis`).

(R8) EVERY UNIT IS NULL: `inv (fourOf h) = 0` (`inv_fourOf`); the pair term of two hops is `0`,
`2` or `1` (same axis and sense, same axis opposite senses, different axes: `shell_fourOf_cases`,
closed form `shell_fourOf`); so a tick's `within` is twice the pair terms of its hops
(`within_units`, the finest partition), in agreement with `TickIsStation.within_axes`, the owner
(`within_units_axes`).

The type `Four` passes the type test (`four_constructible`): four integers, each the base across
`entropyNatEquivNat` and `Equiv.intEquivNat`.

(R9) THE DEFECT FORM: `defect`, `defect_eq`, `defect2_eq`, `defect2_rest`, `defect_finest`,
`defect_finest_units`; covariance by instantiation of `FieldFromTop` at `Four`; the second moments
`moment μ ν` (components indexed by `Fin 4`: `0` the count, `1`–`3` the drifts), their books
(`moment_two_stages`), their trace (`moment_trace`, `record_trace`), and agreement with
`FluidIsStation.unitMass`, `unitMomentum`, `unitFlux` (`unitMass_moment`, `unitMomentum_moment`,
`unitFlux_moment`).

Lists, whole numbers and `ℤ`; identities only; nothing divided.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace ShellFromTop

open TwoReadings (sum sum_append sum_ext)
open MassShell (Hop comp drift within)
open Station (occ mirror)

/-! ## (R1) The four-vector currency -/

/-- a four-vector: (count; drift on axis 0, axis 1, axis 2) -/
abbrev Four := ℤ × ℤ × ℤ × ℤ

/-- a hop weighs one in count and its component on each axis -/
def fourOf (h : Hop) : Four := (1, comp 0 h, comp 1 h, comp 2 h)

/-- the four-vector of a list of hops: their weights added -/
def four (t : List Hop) : Four := sum fourOf t

/-- the station of a window of hops weighed in four-vectors; the family of a hop is its axis and
its sense -/
def shellStation (W : List Hop) : Station Hop Four := ⟨W, fun h => [h.1.val, cond h.2 1 0], fourOf⟩

/-- (R1) agreement with `MassShell.drift`, the owner: the four-vector of a tick is its count and
its drift on each axis -/
theorem four_eq : ∀ t : List Hop, four t = ((t.length : ℤ), drift 0 t, drift 1 t, drift 2 t)
  | [] => rfl
  | h :: t => by
      show fourOf h + four t = _
      rw [four_eq t, MassShell.drift_cons, MassShell.drift_cons, MassShell.drift_cons]
      simp only [fourOf, Prod.mk_add_mk, List.length_cons]
      push_cast
      rw [add_comm (1 : ℤ)]

/-- (R1) a record's lifted weight is the four-vector of the hops it occupies -/
theorem weight_record (W : List Hop) (p : List Bool) :
    (shellStation W).lift.weight p = four (occ W p) := rfl

/-- (R1) the window's whole weight is its four-vector -/
theorem total_four (W : List Hop) : (shellStation W).total = four W := rfl

/-- (R1) an object one level up, read on the window: its lifted weight is (count; drifts) of the
hops it occupies (`Station.weight_restrict`) -/
theorem weight_restrict_four (W : List Hop) (φ : Hop → Bool) :
    (shellStation W).lift.weight ((shellStation W).restrict φ)
      = (((W.filter φ).length : ℤ), drift 0 (W.filter φ), drift 1 (W.filter φ),
          drift 2 (W.filter φ)) := by
  rw [Station.weight_restrict]
  exact four_eq _

/-! ## (R3) The invariant and the pair term -/

/-- THE PAIR TERM of two four-vectors: the product of the counts less the products of the
drifts -/
def shell (x y : Four) : ℤ := x.1 * y.1 - (x.2.1 * y.2.1 + x.2.2.1 * y.2.2.1 + x.2.2.2 * y.2.2.2)

/-- THE INVARIANT of a four-vector: count squared less drift squared -/
def inv (x : Four) : ℤ := shell x x

theorem shell_symm (x y : Four) : shell x y = shell y x := by
  simp only [shell]; ring

theorem shell_add_left (x y z : Four) : shell (x + y) z = shell x z + shell y z := by
  simp only [shell, Prod.fst_add, Prod.snd_add]; ring

theorem shell_add_right (x y z : Four) : shell x (y + z) = shell x y + shell x z := by
  simp only [shell, Prod.fst_add, Prod.snd_add]; ring

theorem shell_zero_right (x : Four) : shell x 0 = 0 := by
  simp only [shell, Prod.fst_zero, Prod.snd_zero]; ring

/-- a whole-number multiple of a four-vector, component by component -/
theorem nsmul_four (k : ℕ) (x : Four) : k • x = (k • x.1, k • x.2.1, k • x.2.2.1, k • x.2.2.2) := rfl

theorem shell_nsmul (k l : ℕ) (x y : Four) :
    shell (k • x) (l • y) = (k : ℤ) * l * shell x y := by
  rw [nsmul_four k x, nsmul_four l y]
  simp only [shell, nsmul_eq_mul]; ring

/-- (R3) POLARIZATION: the invariant of a sum is the two invariants plus twice the pair term -/
theorem inv_add (x y : Four) : inv (x + y) = inv x + inv y + 2 * shell x y := by
  simp only [inv, shell, Prod.fst_add, Prod.snd_add]; ring

theorem inv_nsmul (k : ℕ) (x : Four) : inv (k • x) = (k : ℤ) * k * inv x :=
  shell_nsmul k k x x

/-- (R3) agreement with `MassShell.within_eq`, the owner: `within` is the invariant of the tick's
four-vector -/
theorem within_inv (t : List Hop) : within t = inv (four t) := by
  rw [MassShell.within_eq, four_eq]
  simp only [inv, shell, MassShell.driftSq]

/-- (R3) agreement with `MassShell.pair`: the cross term of two bodies is the pair term of their
four-vectors -/
theorem pair_shell (t u : List Hop) : MassShell.pair t u = shell (four t) (four u) := by
  rw [four_eq, four_eq]; rfl

/-! ## (R4) The join of two bodies -/

/-- the four-vector adds over a joined list of hops -/
theorem four_append (t u : List Hop) : four (t ++ u) = four t + four u := sum_append _ _ _

/-- (R4) the lifted four-vector adds over a cut window (`Station.weight_append`) -/
theorem lift_append (W W' : List Hop) (p : List Bool) :
    (shellStation (W ++ W')).lift.weight p
      = (shellStation W).lift.weight (p.take W.length)
        + (shellStation W').lift.weight (p.drop W.length) :=
  Station.weight_append (shellStation W) W W' p

/-- (R4) THE JOIN, record by record: the invariant of a record over a cut window is the two
parts' invariants plus twice their pair term -/
theorem inv_join_record (W W' : List Hop) (p : List Bool) :
    inv ((shellStation (W ++ W')).lift.weight p)
      = inv ((shellStation W).lift.weight (p.take W.length))
        + inv ((shellStation W').lift.weight (p.drop W.length))
        + 2 * shell ((shellStation W).lift.weight (p.take W.length))
            ((shellStation W').lift.weight (p.drop W.length)) := by
  rw [lift_append, inv_add]

/-- (R4) THE JOIN OF TWO TICKS: one line from `MassShell.within_append`, the owner -/
theorem within_join (t u : List Hop) :
    within (t ++ u) = within t + within u + 2 * shell (four t) (four u) := by
  rw [MassShell.within_append, ← pair_shell]; rfl

/-- the four-vector of a count at rest -/
def atRest (m : ℕ) : Four := ((m : ℤ), 0, 0, 0)

/-- (R4) a tick with zero drift on every axis has the four-vector of its count at rest -/
theorem four_rest (t : List Hop) (ht : ∀ a, drift a t = 0) : four t = atRest t.length := by
  rw [four_eq, ht 0, ht 1, ht 2]; rfl

/-- (R4) the pair term at rest is the product of the counts -/
theorem shell_atRest (m₁ m₂ : ℕ) : shell (atRest m₁) (atRest m₂) = (m₁ : ℤ) * m₂ := by
  simp only [shell, atRest]; ring

/-- (R4) AT REST: two ticks with zero drift on every axis have as their pair term the product of
their counts -/
theorem shell_rest (t u : List Hop) (ht : ∀ a, drift a t = 0) (hu : ∀ a, drift a u = 0) :
    shell (four t) (four u) = (t.length : ℤ) * u.length := by
  rw [four_rest t ht, four_rest u hu, shell_atRest]

/-- (R4) THE JOIN AT REST -/
theorem within_join_rest (t u : List Hop) (ht : ∀ a, drift a t = 0) (hu : ∀ a, drift a u = 0) :
    within (t ++ u) = within t + within u + 2 * ((t.length : ℤ) * u.length) := by
  rw [within_join, shell_rest t u ht hu]

/-- (R4) THE TIE TO THE INVERSE SQUARE: the right side of `InverseSquareFromTop.law_from_top` (the
owner) is the rest pair term of the two masses times the two counts of layings -/
theorem law_from_top_shell (n f₁ f₂ : ℕ) :
    ((n + 1 : ℕ) : ℤ) * InverseSquare.total (n + 1) (f₁ + 1) (f₂ + 1)
      = shell (atRest (f₁ + 1)) (atRest (f₂ + 1)) * ((n + 1).choose (f₁ + 1) : ℤ)
          * ((n + 1).choose (f₂ + 1) : ℤ) := by
  rw [shell_atRest]
  exact InverseSquareFromTop.law_from_top n f₁ f₂

/-! ## (R2) The class's law at a four-vector budget, by instantiation -/

/-- (R2)(U1) WHAT A FOUR-VECTOR BUDGET PINS AT A HOP SET ASIDE: the records the budget
`E + fourOf h` occupies that hold position `i` (hop `h`) are as many as the records of four-vector
`E` of the window with that hop left out (`Station.held_finest` at `M := Four`) -/
theorem shell_held_finest (W : List Hop) (E : Four) (i : ℕ) (h : Hop) (hh : W[i]? = some h) :
    (shellStation W).held ((shellStation W).budget (E + fourOf h)) i
      = ((shellStation (W.eraseIdx i)).lift.window.filter
          ((shellStation (W.eraseIdx i)).budget E)).length :=
  (shellStation W).held_finest E i h hh

/-- (R2)(G3) THE SLOT LAW at a four-vector budget, at the finest reading -/
theorem shell_heldFam_slot (W : List Hop) (F : List ℕ) (j : ℕ)
    (hj : j < (shellStation W).finest.size F) (E : Four) :
    (shellStation W).finest.heldFam (E + (j + 1) • (shellStation W).finest.famWeight F) F j
      = (((shellStation W).finest.drop F (j + 1)).pinned E).length :=
  (shellStation W).finest_heldFam_slot F j hj E

/-- (R2)(G4) the slots of a family add to its rides, at a four-vector budget -/
theorem shell_slots_rides (W : List Hop) (E : Four) (F : List ℕ) :
    (shellStation W).finest.rides E F
      = sum (fun j => (shellStation W).finest.heldFam E F j)
          (List.range ((shellStation W).finest.size F)) :=
  (shellStation W).finest.slots_rides E F

/-- (R2)(G5) THE BOOKS IN FOUR-VECTORS: the pinned families' number times the budget is the rides
times the families' four-vectors, added; energy and momentum are conserved in one line -/
theorem shell_books (W : List Hop) (E : Four) :
    ((shellStation W).finest.pinned E).length • E
      = sum (fun F => (shellStation W).finest.rides E F • (shellStation W).finest.famWeight F)
          (shellStation W).finest.fams :=
  (shellStation W).finest_books E

/-- (R2)(G6')(iii) the arrangements pinned at a four-vector `e` are the families one level up of
four-vector `e` -/
theorem shell_pinned_iff_lift_family (W : List Hop) (e : Four) (Φ : List ℕ) :
    Φ ∈ (shellStation W).finest.pinned e
      ↔ Φ ∈ (shellStation W).finest.lift.fams.filter
          (fun Ψ => decide ((shellStation W).finest.lift.famWeight Ψ = e)) :=
  (shellStation W).finest.pinned_iff_lift_family (shellStation W).finest_uniform e Φ

/-- (R2)(G3) the slot law at every level above the finest reading -/
theorem shell_tower_heldFam_slot (W : List Hop) (n : ℕ) (F : List ℕ) (j : ℕ)
    (hj : j < ((shellStation W).finest.tower n).size F) (E : Four) :
    ((shellStation W).finest.tower n).heldFam
        (E + (j + 1) • ((shellStation W).finest.tower n).famWeight F) F j
      = ((((shellStation W).finest.tower n).drop F (j + 1)).pinned E).length :=
  (shellStation W).finest_tower_heldFam_slot n F j hj E

/-- (R2)(G5) the books in four-vectors at every level above the finest reading -/
theorem shell_tower_books (W : List Hop) (n : ℕ) (E : Four) :
    (((shellStation W).finest.tower n).pinned E).length • E
      = sum (fun F => ((shellStation W).finest.tower n).rides E F
          • ((shellStation W).finest.tower n).famWeight F) ((shellStation W).finest.tower n).fams :=
  (shellStation W).finest_tower_books n E

/-! ## (R5) Across all partitions -/

/-- the pair readings `g b c` of every unordered pair of a list, each pair once -/
def pairsBy {β : Type} (g : β → β → ℤ) : List β → ℤ
  | [] => 0
  | b :: bs => sum (g b) bs + pairsBy g bs

theorem shell_sum_right {β : Type} (x : Four) (f : β → Four) :
    ∀ L : List β, shell x (sum f L) = sum (fun c => shell x (f c)) L
  | [] => shell_zero_right x
  | c :: L => by
      show shell x (f c + sum f L) = shell x (f c) + sum (fun c => shell x (f c)) L
      rw [shell_add_right, shell_sum_right x f L]

/-- (R5) POLARIZATION OVER A LIST: the invariant of a sum of four-vectors is their invariants plus
twice the pair terms of every unordered pair -/
theorem inv_sum {β : Type} (f : β → Four) :
    ∀ L : List β, inv (sum f L)
      = sum (fun b => inv (f b)) L + 2 * pairsBy (fun b c => shell (f b) (f c)) L
  | [] => by
      show shell 0 0 = 0 + 2 * 0
      rw [shell_zero_right]; rfl
  | b :: L => by
      show inv (f b + sum f L) = inv (f b) + sum (fun b => inv (f b)) L
        + 2 * (sum (fun c => shell (f b) (f c)) L + pairsBy (fun b c => shell (f b) (f c)) L)
      rw [inv_add, inv_sum f L, shell_sum_right]
      ring

/-- (R5) agreement with `MassShell.cross`: one body against a list of bodies is the pair terms
added -/
theorem cross_shell (t : List Hop) :
    ∀ us : List (List Hop), MassShell.cross t us = sum (fun u => shell (four t) (four u)) us
  | [] => rfl
  | u :: us => by
      show MassShell.pair t u + MassShell.cross t us = shell (four t) (four u) + _
      rw [pair_shell, cross_shell t us]

/-- (R5) agreement with `MassShell.pairs`: the cross terms of all unordered pairs are the pair
terms of their four-vectors -/
theorem pairs_shell :
    ∀ bodies : List (List Hop),
      MassShell.pairs bodies = pairsBy (fun t u => shell (four t) (four u)) bodies
  | [] => rfl
  | t :: ts => by
      show MassShell.cross t ts + MassShell.pairs ts = _ + _
      rw [cross_shell, pairs_shell ts]

/-- (R5) agreement with `MassShell.withinSum`: the parts' `within` are their invariants -/
theorem withinSum_inv :
    ∀ bodies : List (List Hop), MassShell.withinSum bodies = sum (fun t => inv (four t)) bodies
  | [] => rfl
  | t :: ts => by
      show within t + MassShell.withinSum ts = inv (four t) + _
      rw [within_inv, withinSum_inv ts]

/-- the four-vector of a flattened list of bodies is the bodies' four-vectors added -/
theorem four_flatten : ∀ bodies : List (List Hop), four bodies.flatten = sum four bodies
  | [] => rfl
  | t :: ts => by
      rw [List.flatten_cons, four_append, four_flatten ts]; rfl

/-- (R5) ACROSS ALL PARTITIONS: one line from `MassShell.within_flatten`, the owner, stated with
the pair term -/
theorem within_flatten_shell (bodies : List (List Hop)) :
    within bodies.flatten
      = MassShell.withinSum bodies + 2 * pairsBy (fun t u => shell (four t) (four u)) bodies := by
  rw [MassShell.within_flatten, pairs_shell]

/-- (R5) the same with each part's `within` read as its invariant -/
theorem within_flatten_inv (bodies : List (List Hop)) :
    inv (four bodies.flatten)
      = sum (fun t => inv (four t)) bodies
        + 2 * pairsBy (fun t u => shell (four t) (four u)) bodies := by
  rw [← within_inv, within_flatten_shell, withinSum_inv]

/-! ## (R6) One level up, read from above -/

/-- (R6) the invariant of a sum of multiples: `Σ e² · inv w + 2 Σ_{pairs} e e' · shell w w'` -/
theorem inv_profile {β : Type} (e : β → ℕ) (w : β → Four) (L : List β) :
    inv (sum (fun F => e F • w F) L)
      = sum (fun F => (e F : ℤ) * e F * inv (w F)) L
        + 2 * pairsBy (fun F G => (e F : ℤ) * e G * shell (w F) (w G)) L := by
  rw [inv_sum]
  simp only [inv_nsmul, shell_nsmul]

/-- (R6) ONE LEVEL UP: a record's four-vector is the sum over the lower families of its entry
times the family's four-vector (`Station.lift_weight_profile`, uniformity by
`Station.finest_uniform`) -/
theorem lift_four_profile (W : List Hop) (p : List Bool) :
    (shellStation W).finest.lift.weight p
      = sum (fun F => (shellStation W).finest.entry ((shellStation W).finest.lift.box p) F
          • (shellStation W).finest.famWeight F) (shellStation W).finest.fams :=
  (shellStation W).finest.lift_weight_profile (shellStation W).finest_uniform p

/-- (R6) ONE LEVEL UP, THE INVARIANT: polarization over the lower families -/
theorem inv_lift_profile (W : List Hop) (p : List Bool) :
    inv ((shellStation W).finest.lift.weight p)
      = sum (fun F => ((shellStation W).finest.entry ((shellStation W).finest.lift.box p) F : ℤ)
            * (shellStation W).finest.entry ((shellStation W).finest.lift.box p) F
            * inv ((shellStation W).finest.famWeight F)) (shellStation W).finest.fams
        + 2 * pairsBy (fun F G =>
            ((shellStation W).finest.entry ((shellStation W).finest.lift.box p) F : ℤ)
              * (shellStation W).finest.entry ((shellStation W).finest.lift.box p) G
              * shell ((shellStation W).finest.famWeight F) ((shellStation W).finest.famWeight G))
            (shellStation W).finest.fams := by
  rw [lift_four_profile]
  exact inv_profile _ _ _

/-- (R6) AT EVERY LEVEL, READ FROM ABOVE: a record of level `n + 1` has the four-vector that is
its entries times the four-vectors of the families of level `n` (`Station.lift_weight_profile` at
level `n`, its uniformity from `Station.finest_tower_family_weight`) -/
theorem tower_four_profile (W : List Hop) (n : ℕ) (p : List Bool) :
    ((shellStation W).finest.tower (n + 1)).weight p
      = sum (fun F => ((shellStation W).finest.tower n).entry
            (((shellStation W).finest.tower (n + 1)).box p) F
          • ((shellStation W).finest.tower n).famWeight F) ((shellStation W).finest.tower n).fams :=
  ((shellStation W).finest.tower n).lift_weight_profile
    (((shellStation W).finest.tower n).uniform_of_family_weight
      ((shellStation W).finest_tower_family_weight n)) p

/-- (R6) THE INVARIANT AT EVERY LEVEL, READ FROM ABOVE -/
theorem tower_inv_profile (W : List Hop) (n : ℕ) (p : List Bool) :
    inv (((shellStation W).finest.tower (n + 1)).weight p)
      = sum (fun F => (((shellStation W).finest.tower n).entry
              (((shellStation W).finest.tower (n + 1)).box p) F : ℤ)
            * ((shellStation W).finest.tower n).entry
              (((shellStation W).finest.tower (n + 1)).box p) F
            * inv (((shellStation W).finest.tower n).famWeight F))
          ((shellStation W).finest.tower n).fams
        + 2 * pairsBy (fun F G =>
            (((shellStation W).finest.tower n).entry
              (((shellStation W).finest.tower (n + 1)).box p) F : ℤ)
              * ((shellStation W).finest.tower n).entry
                (((shellStation W).finest.tower (n + 1)).box p) G
              * shell (((shellStation W).finest.tower n).famWeight F)
                  (((shellStation W).finest.tower n).famWeight G))
            ((shellStation W).finest.tower n).fams := by
  rw [tower_four_profile]
  exact inv_profile _ _ _

/-! ## (R7) The mirror -/

/-- (R7) a record's four-vector and its mirror's add to the window's (`Station.weight_mirror` at
`Four`) -/
theorem four_mirror (W : List Hop) (p : List Bool) (hp : p ∈ (shellStation W).lift.window) :
    (shellStation W).lift.weight p + (shellStation W).lift.weight (mirror p) = four W :=
  Station.weight_mirror _ p hp

/-- (R7) THE PAIR TERM OF A RECORD WITH ITS MIRROR: the window's invariant is the two invariants
plus twice their pair term -/
theorem inv_mirror (W : List Hop) (p : List Bool) (hp : p ∈ (shellStation W).lift.window) :
    inv (four W)
      = inv ((shellStation W).lift.weight p) + inv ((shellStation W).lift.weight (mirror p))
        + 2 * shell ((shellStation W).lift.weight p) ((shellStation W).lift.weight (mirror p)) := by
  rw [← four_mirror W p hp, inv_add]

/-- (R7) the same read as the tick's `within` (`within_inv`) -/
theorem within_mirror (W : List Hop) (p : List Bool) (hp : p ∈ (shellStation W).lift.window) :
    within W
      = inv ((shellStation W).lift.weight p) + inv ((shellStation W).lift.weight (mirror p))
        + 2 * shell ((shellStation W).lift.weight p) ((shellStation W).lift.weight (mirror p)) := by
  rw [within_inv, inv_mirror W p hp]

/-- (R7) at every level: a record of level `n + 1` and its mirror, against the whole four-vector of
level `n` (`Station.tower_mirror`) -/
theorem tower_inv_mirror (W : List Hop) (n : ℕ) (p : List Bool)
    (hp : p ∈ ((shellStation W).tower (n + 1)).window) :
    inv ((shellStation W).tower n).total
      = inv (((shellStation W).tower (n + 1)).weight p)
        + inv (((shellStation W).tower (n + 1)).weight (mirror p))
        + 2 * shell (((shellStation W).tower (n + 1)).weight p)
            (((shellStation W).tower (n + 1)).weight (mirror p)) := by
  rw [← Station.tower_mirror _ n p hp, inv_add]

/-- (R7) AT REST ON AN AXIS: zero drift on axis `a` exactly when the forward and back counts on it
agree (against `TickIsStation.drift_axis`) -/
theorem rest_axis_iff (a : Fin 3) (t : List Hop) :
    drift a t = 0 ↔ TickIsStation.forwardOn a t = TickIsStation.backOn a t := by
  rw [TickIsStation.drift_axis, sub_eq_zero, Nat.cast_inj]

/-! ## (R8) Every unit is null, and the mass is the pair terms -/

/-- (R8)(a) EVERY UNIT IS NULL: a hop has count one and one component of size one -/
theorem inv_fourOf (h : Hop) : inv (fourOf h) = 0 := by
  show 1 * 1 - (comp 0 h * comp 0 h + comp 1 h * comp 1 h + comp 2 h * comp 2 h) = 0
  rw [MassShell.comp_sq_sum]; rfl

/-- (R8)(b) the pair term of two hops, closed form -/
theorem shell_fourOf (h h' : Hop) :
    shell (fourOf h) (fourOf h') = 1 - (comp 0 h * comp 0 h' + comp 1 h * comp 1 h' + comp 2 h * comp 2 h') := by
  show 1 * 1 - (comp 0 h * comp 0 h' + comp 1 h * comp 1 h' + comp 2 h * comp 2 h') = _
  rw [one_mul]

/-- (R8)(b) the pair term of two hops, by cases: `0` on the same axis and sense, `2` on the same
axis and opposite senses, `1` on different axes -/
theorem shell_fourOf_cases (h h' : Hop) :
    shell (fourOf h) (fourOf h') = if h.1 = h'.1 then (if h.2 = h'.2 then 0 else 2) else 1 := by
  obtain ⟨a, b⟩ := h
  obtain ⟨a', b'⟩ := h'
  revert a b a' b'; decide

/-- (R8)(c) THE FINEST PARTITION: a tick's `within` is twice the pair terms of its hops, every
unordered pair once (from (R5)'s `inv_sum` at the hops, each hop's own invariant zero) -/
theorem within_units (t : List Hop) :
    within t = 2 * pairsBy (fun h h' => shell (fourOf h) (fourOf h')) t := by
  rw [within_inv]
  show inv (sum fourOf t) = _
  rw [inv_sum, sum_ext inv_fourOf t, TwoReadings.sum_zero, zero_add]

/-- (R8)(d) agreement with `TickIsStation.within_axes`, the owner -/
theorem within_units_axes (t : List Hop) :
    2 * pairsBy (fun h h' => shell (fourOf h) (fourOf h')) t
      = 4 * ((TickIsStation.forwardOn 0 t : ℤ) * TickIsStation.backOn 0 t
          + (TickIsStation.forwardOn 1 t : ℤ) * TickIsStation.backOn 1 t
          + (TickIsStation.forwardOn 2 t : ℤ) * TickIsStation.backOn 2 t)
        + 2 * (((TickIsStation.axes t).size [0] : ℤ) * (TickIsStation.axes t).size [1]
          + ((TickIsStation.axes t).size [0] : ℤ) * (TickIsStation.axes t).size [2]
          + ((TickIsStation.axes t).size [1] : ℤ) * (TickIsStation.axes t).size [2]) := by
  rw [← within_units]; exact TickIsStation.within_axes t

/-! ## (R9) The defect form -/

/-- (R9)(a) THE DEFECT OF A CUT: the whole's `within` less the parts' `within`, computed from the
partition alone -/
def defect (parts : List (List Hop)) : ℤ := within parts.flatten - MassShell.withinSum parts

/-- (R9)(a) the defect of a cut in two -/
def defect2 (t u : List Hop) : ℤ := within (t ++ u) - within t - within u

/-- (R9)(a) THE FIELD EQUATION OF THE FORM: the defect of any cut is twice the pair terms of its
parts, every unordered pair once (one line from `within_flatten_shell`) -/
theorem defect_eq (parts : List (List Hop)) :
    defect parts = 2 * pairsBy (fun t u => shell (four t) (four u)) parts := by
  rw [defect, within_flatten_shell]; ring

/-- (R9)(a) the defect of a cut in two is twice the pair term (one line from `within_join`) -/
theorem defect2_eq (t u : List Hop) : defect2 t u = 2 * shell (four t) (four u) := by
  rw [defect2, within_join]; ring

/-- (R9)(a) AT REST the defect of a cut in two is twice the product of the counts -/
theorem defect2_rest (t u : List Hop) (ht : ∀ a, drift a t = 0) (hu : ∀ a, drift a u = 0) :
    defect2 t u = 2 * ((t.length : ℤ) * u.length) := by
  rw [defect2_eq, shell_rest t u ht hu]

/-- a single hop has `within` zero: every unit is null -/
theorem within_single (h : Hop) : within [h] = 0 := by
  rw [within_inv]
  show inv (fourOf h + 0) = 0
  rw [add_zero, inv_fourOf]

/-- the cut of a tick into its single hops flattens back to the tick -/
theorem flatten_singles : ∀ t : List Hop, (t.map fun h => [h]).flatten = t
  | [] => rfl
  | h :: t => by rw [List.map_cons, List.flatten_cons, flatten_singles t]; rfl

theorem withinSum_singles : ∀ t : List Hop, MassShell.withinSum (t.map fun h => [h]) = 0
  | [] => rfl
  | h :: t => by
      show within [h] + MassShell.withinSum (t.map fun h => [h]) = 0
      rw [within_single, withinSum_singles t, add_zero]

/-- (R9)(a) AT THE FINEST PARTITION the parts' invariants are zero and the defect is the whole
invariant -/
theorem defect_finest (t : List Hop) : defect (t.map fun h => [h]) = within t := by
  rw [defect, flatten_singles, withinSum_singles, sub_zero]

/-- (R9)(a) at the finest partition, the defect is twice the pair terms of the hops ((R8)(c)) -/
theorem defect_finest_units (t : List Hop) :
    defect (t.map fun h => [h]) = 2 * pairsBy (fun h h' => shell (fourOf h) (fourOf h')) t :=
  (defect_finest t).trans (within_units t)

/-- (R9)(b) COVARIANCE: a bijection of the records that keeps the lifted four-vector carries a
four-vector budget onto itself (`FieldFromTop.budget_carried` at `M := Four`) -/
theorem shell_budget_carried (W : List Hop) (E : Four) (σ : Equiv.Perm (List Bool))
    (hσ : ∀ p ∈ (shellStation W).lift.window,
      (shellStation W).lift.weight (σ p) = (shellStation W).lift.weight p)
    (p : List Bool) (hp : p ∈ (shellStation W).lift.window) :
    (shellStation W).budget E (σ p) = (shellStation W).budget E p :=
  FieldFromTop.budget_carried (shellStation W) E σ hσ p hp

/-- (R9)(b) the records a four-vector budget occupies are carried onto a rearrangement of
themselves (`FieldFromTop.occupied_carried` at `M := Four`) -/
theorem shell_occupied_carried (W : List Hop) (E : Four) (σ : Equiv.Perm (List Bool))
    (hlen : ∀ p, (σ p).length = p.length)
    (hσ : ∀ p ∈ (shellStation W).lift.window,
      (shellStation W).lift.weight (σ p) = (shellStation W).lift.weight p) :
    (((shellStation W).lift.window.filter ((shellStation W).budget E)).map σ).Perm
      ((shellStation W).lift.window.filter ((shellStation W).budget E)) :=
  FieldFromTop.occupied_carried (shellStation W) E σ hlen hσ

/-- (R9)(b) the population's two readings in `ℤ` (the invariant among them) are carried by any
length-keeping bijection (`FieldFromTop.cov_carried` at the four-vector station) -/
theorem shell_cov_carried (W : List Hop) (σ : Equiv.Perm (List Bool))
    (hlen : ∀ p, (σ p).length = p.length) (f g : List Bool → ℤ) :
    TwoReadings.cov (fun p => f (σ p)) (fun p => g (σ p)) (shellStation W).lift.window
      = TwoReadings.cov f g (shellStation W).lift.window :=
  FieldFromTop.cov_carried (shellStation W) σ hlen f g

/-- the component `μ` of a four-vector: `0` the count, `1`, `2`, `3` the drifts on axes 0, 1, 2 -/
def comp4 (μ : Fin 4) (x : Four) : ℤ :=
  match μ.val with
  | 0 => x.1
  | 1 => x.2.1
  | 2 => x.2.2.1
  | _ => x.2.2.2

/-- (R9)(c) THE SECOND MOMENT `μ ν` of a hop: the product of the `μ`-th and `ν`-th components of
its four-vector -/
def moment (μ ν : Fin 4) (h : Hop) : ℤ := comp4 μ (fourOf h) * comp4 ν (fourOf h)

/-- (R9)(c) the station of a window of hops weighed by the second moment `μ ν` -/
def momentStation (W : List Hop) (μ ν : Fin 4) : Station Hop ℤ :=
  ⟨W, (shellStation W).box, moment μ ν⟩

/-- (R9)(c) a record's lifted weight at `moment μ ν` is the second-moment table entry of its
occupied hops -/
theorem moment_record (W : List Hop) (μ ν : Fin 4) (p : List Bool) :
    (momentStation W μ ν).lift.weight p = sum (moment μ ν) (occ W p) := rfl

/-- (R9)(c) CONSERVATION OF THE SECOND MOMENTS: the books of the table over any budget
(`StationFromTop.two_stages` at the weight `moment μ ν`) -/
theorem moment_two_stages (W : List Hop) (μ ν : Fin 4) (Ψ : List Bool → Bool) :
    (momentStation W μ ν).lift.lift.weight ((momentStation W μ ν).lift.restrict Ψ)
      = sum (fun x => (momentStation W μ ν).held Ψ x.1 • moment μ ν x.2)
          ((List.range W.length).zip W) :=
  Station.two_stages (momentStation W μ ν) Ψ

/-- (R9)(c) THE TABLE IS TRACELESS IN THE SHELL'S SIGNATURE, hop by hop (`inv_fourOf`) -/
theorem moment_trace (h : Hop) :
    moment 0 0 h - moment 1 1 h - moment 2 2 h - moment 3 3 h = 0 := by
  have h0 := inv_fourOf h
  simp only [inv, shell] at h0
  show (fourOf h).1 * (fourOf h).1 - (fourOf h).2.1 * (fourOf h).2.1
    - (fourOf h).2.2.1 * (fourOf h).2.2.1 - (fourOf h).2.2.2 * (fourOf h).2.2.2 = 0
  rw [← h0]; ring

theorem sum_trace : ∀ L : List Hop,
    sum (moment 0 0) L - sum (moment 1 1) L - sum (moment 2 2) L - sum (moment 3 3) L = 0
  | [] => rfl
  | h :: L => by
      have ih := sum_trace L
      have hh := moment_trace h
      show moment 0 0 h + sum (moment 0 0) L - (moment 1 1 h + sum (moment 1 1) L)
        - (moment 2 2 h + sum (moment 2 2) L) - (moment 3 3 h + sum (moment 3 3) L) = 0
      rw [show moment 0 0 h + sum (moment 0 0) L - (moment 1 1 h + sum (moment 1 1) L)
          - (moment 2 2 h + sum (moment 2 2) L) - (moment 3 3 h + sum (moment 3 3) L)
          = (moment 0 0 h - moment 1 1 h - moment 2 2 h - moment 3 3 h)
            + (sum (moment 0 0) L - sum (moment 1 1) L - sum (moment 2 2) L - sum (moment 3 3) L)
          by ring, hh, ih, add_zero]

/-- (R9)(c) every record's lifted table is traceless in the shell's signature -/
theorem record_trace (W : List Hop) (p : List Bool) :
    (momentStation W 0 0).lift.weight p - (momentStation W 1 1).lift.weight p
      - (momentStation W 2 2).lift.weight p - (momentStation W 3 3).lift.weight p = 0 :=
  sum_trace (occ W p)

/-- (R9)(c) agreement: `FluidIsStation.unitMass` is the table's entry `0 0` -/
theorem unitMass_moment (c : Stress.Placed) : FluidIsStation.unitMass c = moment 0 0 c.2 := rfl

/-- (R9)(c) agreement: `FluidIsStation.unitMomentum b` is the table's entry `0 (b + 1)` -/
theorem unitMomentum_moment (b : Fin 3) (c : Stress.Placed) :
    FluidIsStation.unitMomentum b c = moment 0 b.succ c.2 := by
  obtain ⟨x, h⟩ := c
  show comp b h = moment 0 b.succ h
  obtain ⟨a, s⟩ := h
  revert b a s; decide

/-- (R9)(c) agreement: `FluidIsStation.unitFlux a b` (the flux reading's weight) is the table's
entry `(a + 1) (b + 1)` -/
theorem unitFlux_moment (a b : Fin 3) (c : Stress.Placed) :
    FluidIsStation.unitFlux a b c = moment a.succ b.succ c.2 := by
  obtain ⟨x, h⟩ := c
  show comp a h * comp b h = moment a.succ b.succ h
  obtain ⟨e, s⟩ := h
  revert a b e s; decide

/-! ## The type test -/

/-- the integers are the base across `entropyNatEquivNat` and `Equiv.intEquivNat` -/
theorem int_constructible : TypeTheoryConstructible ℤ :=
  TypeTheoryConstructible.equiv TypeTheoryConstructible.base
    (entropyNatEquivNat.trans Equiv.intEquivNat.symm)

/-- `Four` is constructible: four integers -/
theorem four_constructible : TypeTheoryConstructible Four :=
  TypeTheoryConstructible.prod int_constructible
    (TypeTheoryConstructible.prod int_constructible
      (TypeTheoryConstructible.prod int_constructible int_constructible))

end ShellFromTop
end Physics
end InformationTheory
