-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Further.StationMirror
public import LongWay.FromTheTop.StationPlanck
public import LongWay.Fluid.FluidLaw
public import LongWay.Further.ThermalRecord
public import LongWay.Fluid.StationScale
public import LongWay.Fluid.Window

/-!
# The fluid is a station: every fluid reading is a lifted weight of one record

A state of a window is ONE record over the window's channels (a flip on every channel: a cell of
the window with one of the six hops). Read from the top, every quantity of the fluid is the
lifted weight of that one record under a choice of unit weight; a budget one level up is a flip
on every state. Nothing is followed through a tick.

(N1) THE BASE CLASS (`fluidStation w wt`): the station on the channels of `w` (the window of
`Station.field w`), the family of a channel its hop (six families, labelled `[axis, sense]`), its
weight `wt` in any commutative monoid or ring. `Station.field w` is the case of weight one, up to
the cast (`field_case`); the windows, lifts and records agree (`window_field`,
`lift_window_field`, `restrict_field`).

(N2) EVERY FLUID READING IS A LIFTED WEIGHT (`reading`). A state's reading at any unit weight is
the unit weight added over the channels it occupies (`reading_eq`, from `Station.weight_restrict`
and `Station.field_occ`; for a bare record, `weight_record`). At weight one it is the count
(`mass_reading`, and `mass_field` against `Station.field_weight`); at the hop's component it is
the drift (`momentum_reading`, against `FluidLaw.drift_hops`); at a product of two components
it is the flux sum of `Stress.flux_split` (`flux_reading`); at a position times a component the
virial is a covariance of three such readings (`virial_reading`).

(N3) THE BOOKS OF ANY BUDGET, AT EVERY WEIGHT (`books`: `Station.two_stages` at this station):
the reading added over the states a budget `Ψ` holds is the sum over the channels of
`held Ψ • (unit weight)`; named at mass, momentum and flux (`mass_books`, `momentum_books`,
`flux_books`). At the whole budget every channel is held by half the states
(`Station.held_whole`), and forward and back channels pair off (`Window.comp_pair`): the total
momentum over all states is zero on every axis (`momentum_whole`). Off the diagonal every
channel's flux weight is zero, so the flux added over the states of any budget, the whole one
included, is zero (`flux_off_diagonal`).

(N4) THE PRESSURE IS PLANCK'S COVARIANCE AT THIS STATION. Inside one state the stress is the
covariance of two momentum readings of its channels (`stress_cov`), so it is three lifted
readings (`stress_reading`), and `Stress.flux_split` reads as `flux_split_reading`;
`ThermalJoin.pressure_is_minus_covariance` (the budget law `TwoReadings.cov_left`) reads on the
state's channels as `pressure_reading`. Across the states one level up, occupied against vacant,
`Station.mirror_covariance` holds at every weight (`mirror_reading`).

(N5) THE LEVEL LAW IS CONDITIONAL ADDITIVITY. A window cut in two: a record's lifted weight is the
sum over the parts (`record_append`, `Station.weight_append` at this station), so every reading
adds over a cut (`reading_append`) and over any number of parts (`reading_flatten`), with no
hypothesis. The stress over a cut is `Stress.stress_append` read in lifted readings
(`stress_append_reading`). No statement here assumes bodies of equal count: a window cut into
unequal parts is read part by part.

(N6) THE SCALE LAW IS THE LEVEL LAW ON A ROW. The row's station (`rowStation`): its full record's
readings (`rowReading`, `rowReading_eq`) give the row's spread (`spread_reading`); the row of
`p·q` cells cut into `p` blocks adds its readings over the blocks (`row_cut`), and
`StationScale.level_row`, `level_split` read in these readings (`level_row_reading`,
`level_split_reading`). The exchanges of units of `StationScale` are untouched.

(N7) THE THERMAL JOIN AT THIS STATION. The rides and boxes on an axis are two lifted weights of
one record (`rides_reading`, `boxes_reading`, through `forward_axisRecord`, `back_axisRecord`);
the drift is rides less boxes and the board covariance line of `ThermalRecord.thermal_join_tick`
holds with the drift read as a lifted weight (`thermal_join_station`); Planck's step at weight one
is `Station.held_finest`: the states of one more ride holding a channel are the states of the
station with that channel set aside (`held_channel`).

Whole numbers, `ℤ`, lists and a commutative monoid or ring of weights; identities only; nothing
divided. No statement here follows a population through a tick.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace FluidIsStation

open TwoReadings (sum sum_append sum_map sum_flatten sum_flatMap sum_congr_mem sum_zero_mem
  sum_mul_left cnt cov var cnt_eq_length cnt_eq_sum cnt_map cov_map)
open TwoStages (allAddr)
open Station (occ occ_map mirror)
open MassShell (Hop comp drift)
open Stress (Placed stress virial)
open FieldLevel (Field placed)

/-! ## (N1) The base class -/

/-- (N1) THE FLUID'S STATION on the window `w`: its units are the channels of `w` (every cell of
`w` with each of the six hops: the window of `Station.field w`), the family of a channel its hop
(labelled `[axis, sense]`), its weight the unit weight `wt`. -/
def fluidStation {R : Type} (w : List (Fin 3 → ℤ)) (wt : Placed → R) : Station Placed R :=
  ⟨(Station.field w).window, fun c => [c.2.1.val, c.2.2.toNat], wt⟩

/-- a field's state on the window read at the unit weight `wt`: the lifted weight of its record -/
def reading {R : Type} [AddCommMonoid R] (w : List (Fin 3 → ℤ)) (wt : Placed → R) (φ : Field) :
    R :=
  (fluidStation w wt).lift.weight ((fluidStation w wt).restrict fun c => φ c.1 c.2)

theorem window_field {R : Type} (w : List (Fin 3 → ℤ)) (wt : Placed → R) :
    (fluidStation w wt).window = (Station.field w).window := rfl

theorem lift_window_field {R : Type} [AddCommMonoid R] (w : List (Fin 3 → ℤ)) (wt : Placed → R) :
    (fluidStation w wt).lift.window = (Station.field w).lift.window := rfl

theorem restrict_field {R : Type} (w : List (Fin 3 → ℤ)) (wt : Placed → R) (φ : Field) :
    (fluidStation w wt).restrict (fun c => φ c.1 c.2) = (Station.field w).restrict fun c => φ c.1 c.2 :=
  rfl

/-- (N1) `Station.field w` is the case of weight one, up to the cast -/
theorem field_case {R : Type} [CommRing R] (w : List (Fin 3 → ℤ)) (p : List Bool) :
    (fluidStation w (fun _ => (1 : R))).lift.weight p = (((Station.field w).lift.weight p : ℕ) : R) := by
  show sum (fun _ => (1 : R)) (occ (Station.field w).window p)
    = ((sum (fun _ => (1 : ℕ)) (occ (Station.field w).window p) : ℕ) : R)
  rw [TwoReadings.sum_const, TwoReadings.sum_const, one_mul, one_mul, cnt_eq_length (R := R),
    cnt_eq_length (R := ℕ), Nat.cast_id]

/-! ## (N2) Every fluid reading is a lifted weight -/

/-- (N2) a bare record's lifted weight: the unit weight added over the channels it occupies -/
theorem weight_record {R : Type} [AddCommMonoid R] (w : List (Fin 3 → ℤ)) (wt : Placed → R)
    (p : List Bool) :
    (fluidStation w wt).lift.weight p = sum wt (occ (Station.field w).window p) := rfl

/-- (N2) THE GENERAL READING: a field's state read at any unit weight is the unit weight added over
the channels it occupies, its placed units (`Station.weight_restrict`, `Station.field_occ`) -/
theorem reading_eq {R : Type} [AddCommMonoid R] (w : List (Fin 3 → ℤ)) (wt : Placed → R)
    (φ : Field) : reading w wt φ = sum wt (placed φ w) := by
  unfold reading
  rw [Station.weight_restrict]
  exact congrArg (sum wt) ((occ_map _ _).symm.trans (Station.field_occ φ w))

/-- the unit weight of the mass: one -/
def unitMass : Placed → ℤ := fun _ => 1

/-- the unit weight of the momentum on axis `b`: the hop's component -/
def unitMomentum (b : Fin 3) : Placed → ℤ := fun c => comp b c.2

/-- the unit weight of the momentum flux on axes `a`, `b`: the product of the hop's components -/
def unitFlux (a b : Fin 3) : Placed → ℤ := fun c => comp a c.2 * comp b c.2

/-- the unit weight of the position on axis `a` -/
def unitPosition (a : Fin 3) : Placed → ℤ := fun c => c.1 a

/-- the unit weight of the virial: position on `a` times the hop's component on `b` -/
def unitVirial (a b : Fin 3) : Placed → ℤ := fun c => c.1 a * comp b c.2

/-- (N2) MASS: the reading at weight one is the count of the occupied channels -/
theorem mass_reading (w : List (Fin 3 → ℤ)) (φ : Field) :
    reading w unitMass φ = cnt (placed φ w) := by
  rw [reading_eq]; exact (cnt_eq_sum _).symm

/-- (N2) MASS, against `Station.field_weight`: the count of the placed units -/
theorem mass_field (w : List (Fin 3 → ℤ)) (φ : Field) :
    reading w unitMass φ = ((placed φ w).length : ℤ) :=
  (field_case w _).trans (congrArg (fun n : ℕ => (n : ℤ)) (Station.field_weight φ w))

/-- (N2) MOMENTUM: the reading at the hop's component is the drift (`FluidLaw.drift_hops`) -/
theorem momentum_reading (b : Fin 3) (w : List (Fin 3 → ℤ)) (φ : Field) :
    reading w (unitMomentum b) φ = drift b (Stress.hops (placed φ w)) := by
  rw [reading_eq]; exact FluidLaw.drift_hops b (placed φ w)

/-- (N2) FLUX: the reading at the product of two components is the flux sum of
`Stress.flux_split` -/
theorem flux_reading (a b : Fin 3) (w : List (Fin 3 → ℤ)) (φ : Field) :
    reading w (unitFlux a b) φ = sum (fun h => comp a h * comp b h) (Stress.hops (placed φ w)) := by
  rw [reading_eq]
  show _ = sum _ ((placed φ w).map Prod.snd)
  rw [sum_map]; rfl

/-- (N2) THE VIRIAL is the covariance of position and hop over the occupied channels: three lifted
readings of one record -/
theorem virial_reading (a b : Fin 3) (w : List (Fin 3 → ℤ)) (φ : Field) :
    virial a b (placed φ w)
      = reading w unitMass φ * reading w (unitVirial a b) φ
        - reading w (unitPosition a) φ * reading w (unitMomentum b) φ := by
  rw [reading_eq, reading_eq, reading_eq, reading_eq]
  show (cnt (placed φ w) : ℤ) * _ - _ = _
  rw [cnt_eq_sum]; rfl

/-! ## (N3) The books of a budget, at every weight -/

/-- (N3) THE BOOKS AT EVERY WEIGHT: for any budget `Ψ` on the window's states, the reading added
over the states `Ψ` holds is the sum over the channels of `held Ψ • (unit weight)`
(`Station.two_stages` at this station) -/
theorem books {R : Type} [AddCommMonoid R] (w : List (Fin 3 → ℤ)) (wt : Placed → R)
    (Ψ : List Bool → Bool) :
    sum (fluidStation w wt).lift.weight ((fluidStation w wt).lift.window.filter Ψ)
      = sum (fun x => (fluidStation w wt).held Ψ x.1 • wt x.2)
          ((List.range (Station.field w).window.length).zip (Station.field w).window) :=
  (Station.weight_restrict _ Ψ).symm.trans (Station.two_stages _ Ψ)

/-- (N3) the books of mass: the counts added over the states held are the `held` numbers added
over the channels -/
theorem mass_books (w : List (Fin 3 → ℤ)) (Ψ : List Bool → Bool) :
    sum (fluidStation w unitMass).lift.weight ((fluidStation w unitMass).lift.window.filter Ψ)
      = sum (fun x => ((fluidStation w unitMass).held Ψ x.1 : ℤ))
          ((List.range (Station.field w).window.length).zip (Station.field w).window) := by
  rw [books]
  exact TwoReadings.sum_ext (fun x => by
    show (fluidStation w unitMass).held Ψ x.1 • (1 : ℤ) = _
    rw [nsmul_eq_mul, mul_one]) _

/-- (N3) the books of momentum on axis `b` -/
theorem momentum_books (b : Fin 3) (w : List (Fin 3 → ℤ)) (Ψ : List Bool → Bool) :
    sum (fluidStation w (unitMomentum b)).lift.weight
        ((fluidStation w (unitMomentum b)).lift.window.filter Ψ)
      = sum (fun x => (fluidStation w (unitMomentum b)).held Ψ x.1 • comp b x.2.2)
          ((List.range (Station.field w).window.length).zip (Station.field w).window) :=
  books w (unitMomentum b) Ψ

/-- (N3) the books of the flux on axes `a`, `b` -/
theorem flux_books (a b : Fin 3) (w : List (Fin 3 → ℤ)) (Ψ : List Bool → Bool) :
    sum (fluidStation w (unitFlux a b)).lift.weight
        ((fluidStation w (unitFlux a b)).lift.window.filter Ψ)
      = sum (fun x => (fluidStation w (unitFlux a b)).held Ψ x.1 • (comp a x.2.2 * comp b x.2.2))
          ((List.range (Station.field w).window.length).zip (Station.field w).window) :=
  books w (unitFlux a b) Ψ

/-- a reading of the second member, added over the positions zipped with a window, is the reading
added over the window -/
theorem sum_zip_snd {β R : Type} [AddCommMonoid R] (f : β → R) (W : List β) :
    sum (fun x : ℕ × β => f x.2) ((List.range W.length).zip W) = sum f W :=
  (sum_map f Prod.snd _).symm.trans
    (congrArg (sum f) (List.map_snd_zip (Nat.le_of_eq (by rw [List.length_range]))))

/-- the six hops' components on any axis add to zero: forward and back pair off
(`Window.comp_pair`) -/
theorem sum_comp_hops (b : Fin 3) : sum (fun h => comp b h) CubicSample.hops = 0 := by
  have e0 := Window.comp_pair 0 b
  have e1 := Window.comp_pair 1 b
  have e2 := Window.comp_pair 2 b
  show comp b ((0 : Fin 3), true) + (comp b ((0 : Fin 3), false) + (comp b ((1 : Fin 3), true)
    + (comp b ((1 : Fin 3), false) + (comp b ((2 : Fin 3), true)
    + (comp b ((2 : Fin 3), false) + 0))))) = 0
  rw [show comp b ((0 : Fin 3), true) + (comp b ((0 : Fin 3), false) + (comp b ((1 : Fin 3), true)
      + (comp b ((1 : Fin 3), false) + (comp b ((2 : Fin 3), true)
      + (comp b ((2 : Fin 3), false) + 0)))))
    = (comp b ((0 : Fin 3), false) + comp b ((0 : Fin 3), true))
      + (comp b ((1 : Fin 3), false) + comp b ((1 : Fin 3), true))
      + (comp b ((2 : Fin 3), false) + comp b ((2 : Fin 3), true)) by ring, e0, e1, e2]
  ring

/-- the channels of a window: the components on any axis add to zero -/
theorem sum_comp_channels (b : Fin 3) (w : List (Fin 3 → ℤ)) :
    sum (fun c : Placed => comp b c.2) (Station.field w).window = 0 := by
  show sum _ (w.flatMap fun y => CubicSample.hops.map fun h => (y, h)) = 0
  rw [sum_flatMap]
  refine sum_zero_mem _ _ (fun y _ => ?_)
  rw [sum_map]
  exact sum_comp_hops b

/-- (N3) AT THE WHOLE BUDGET THE TOTAL MOMENTUM IS ZERO on every axis: every channel is held by
half the states (`Station.held_whole`, through the books) and forward and back channels pair off -/
theorem momentum_whole (b : Fin 3) (w : List (Fin 3 → ℤ)) :
    sum (fluidStation w (unitMomentum b)).lift.weight (fluidStation w (unitMomentum b)).lift.window
      = 0 := by
  have hb := books w (unitMomentum b) (fun _ => true)
  rw [List.filter_eq_self.mpr (fun _ _ => rfl)] at hb
  have key : ∀ x ∈ (List.range (Station.field w).window.length).zip (Station.field w).window,
      2 * ((fluidStation w (unitMomentum b)).held (fun _ => true) x.1 • unitMomentum b x.2)
        = (2 : ℤ) ^ (Station.field w).window.length * unitMomentum b x.2 := by
    intro x hx
    have hi : x.1 < (fluidStation w (unitMomentum b)).window.length :=
      List.mem_range.mp (List.of_mem_zip hx).1
    have h2 := congrArg (fun n : ℕ => (n : ℤ))
      (Station.held_whole (fluidStation w (unitMomentum b)) x.1 hi)
    simp only [Nat.cast_mul, Nat.cast_pow, Nat.cast_ofNat] at h2
    rw [nsmul_eq_mul, ← mul_assoc, h2]
    rfl
  have h2 : 2 * sum (fluidStation w (unitMomentum b)).lift.weight
      (fluidStation w (unitMomentum b)).lift.window = 0 := by
    rw [hb, ← sum_mul_left, sum_congr_mem _ _ _ key, sum_mul_left,
      sum_zip_snd (unitMomentum b) (Station.field w).window]
    rw [show sum (unitMomentum b) (Station.field w).window = 0 from sum_comp_channels b w, mul_zero]
  omega

/-- (N3) OFF THE DIAGONAL THE FLUX IS ZERO: every channel's flux weight is zero (a hop names one
axis, `Stress.comp_mul_comp`), so for any budget, the whole one included, the flux added over the
states it holds is zero -/
theorem flux_off_diagonal (a b : Fin 3) (hab : a ≠ b) (w : List (Fin 3 → ℤ))
    (Ψ : List Bool → Bool) :
    sum (fluidStation w (unitFlux a b)).lift.weight
        ((fluidStation w (unitFlux a b)).lift.window.filter Ψ) = 0 := by
  rw [books]
  refine sum_zero_mem _ _ (fun x _ => ?_)
  show _ • (comp a x.2.2 * comp b x.2.2) = 0
  rw [Stress.comp_mul_comp a b hab, smul_zero]

/-! ## (N4) The pressure is Planck's covariance at this station -/

/-- (N4) inside one state the stress is the covariance of two momentum readings of its channels -/
theorem stress_cov (a b : Fin 3) (w : List (Fin 3 → ℤ)) (φ : Field) :
    stress a b (Stress.hops (placed φ w)) = cov (unitMomentum a) (unitMomentum b) (placed φ w) := by
  show cov (comp a) (comp b) ((placed φ w).map Prod.snd) = _
  rw [cov_map]; rfl

/-- (N4) the stress of a state is three lifted readings of its record: count × flux − momentum ×
momentum -/
theorem stress_reading (a b : Fin 3) (w : List (Fin 3 → ℤ)) (φ : Field) :
    stress a b (Stress.hops (placed φ w))
      = reading w unitMass φ * reading w (unitFlux a b) φ
        - reading w (unitMomentum a) φ * reading w (unitMomentum b) φ := by
  rw [stress_cov, reading_eq, reading_eq, reading_eq, reading_eq]
  show (cnt (placed φ w) : ℤ) * _ - _ = _
  rw [cnt_eq_sum]; rfl

/-- the mass reading is the count of the state's hops -/
theorem mass_hops (w : List (Fin 3 → ℤ)) (φ : Field) :
    reading w unitMass φ = ((Stress.hops (placed φ w)).length : ℤ) := by
  rw [mass_reading, cnt_eq_length]
  show _ = (((placed φ w).map Prod.snd).length : ℤ)
  rw [List.length_map]

/-- (N4) agreement with `Stress.flux_split`, which stays the owner: count × flux = momentum ×
momentum + stress, in lifted readings -/
theorem flux_split_reading (a b : Fin 3) (w : List (Fin 3 → ℤ)) (φ : Field) :
    reading w unitMass φ * reading w (unitFlux a b) φ
      = reading w (unitMomentum a) φ * reading w (unitMomentum b) φ
        + stress a b (Stress.hops (placed φ w)) := by
  rw [mass_hops, flux_reading, momentum_reading, momentum_reading]
  exact Stress.flux_split a b _

/-- (N4) agreement with `ThermalJoin.pressure_is_minus_covariance` (the budget law
`TwoReadings.cov_left`), which stays the owner: on the state's channels the pressure on an axis is
minus the covariance of what any budget `B` leaves of the momentum reading (the mode) with the
momentum reading (the quantum) -/
theorem pressure_reading (B : ℤ) (a : Fin 3) (w : List (Fin 3 → ℤ)) (φ : Field) :
    stress a a (Stress.hops (placed φ w))
      = -cov (fun c : Placed => B - unitMomentum a c) (unitMomentum a) (placed φ w) := by
  rw [ThermalJoin.pressure_is_minus_covariance B a]
  show -cov _ _ ((placed φ w).map Prod.snd) = _
  rw [cov_map]; rfl

/-- (N4) ACROSS THE STATES ONE LEVEL UP, at every weight: the covariance of the weight a state
holds with the weight it leaves is minus the variance of the weight it holds
(`Station.mirror_covariance` at this station) -/
theorem mirror_reading {R : Type} [CommRing R] (w : List (Fin 3 → ℤ)) (wt : Placed → R) :
    cov (fluidStation w wt).lift.weight (fun p => (fluidStation w wt).lift.weight (mirror p))
        (fluidStation w wt).lift.window
      = -var (fluidStation w wt).lift.weight (fluidStation w wt).lift.window :=
  Station.mirror_covariance _

/-! ## (N5) The level law is conditional additivity -/

theorem field_window_append (w₁ w₂ : List (Fin 3 → ℤ)) :
    (Station.field (w₁ ++ w₂)).window = (Station.field w₁).window ++ (Station.field w₂).window :=
  List.flatMap_append

/-- (N5) A RECORD OVER A CUT WINDOW: its lifted weight is the sum over the two parts, at every
weight (`Station.weight_append` at this station) -/
theorem record_append {R : Type} [AddCommMonoid R] (w₁ w₂ : List (Fin 3 → ℤ)) (wt : Placed → R)
    (p : List Bool) :
    (fluidStation (w₁ ++ w₂) wt).lift.weight p
      = (fluidStation w₁ wt).lift.weight (p.take (Station.field w₁).window.length)
        + (fluidStation w₂ wt).lift.weight (p.drop (Station.field w₁).window.length) := by
  have h := Station.weight_append (fluidStation w₁ wt) (Station.field w₁).window
    (Station.field w₂).window p
  rw [← field_window_append] at h
  exact h

/-- (N5) EVERY READING ADDS OVER A CUT: mass, momentum, flux, at every weight -/
theorem reading_append {R : Type} [AddCommMonoid R] (w₁ w₂ : List (Fin 3 → ℤ)) (wt : Placed → R)
    (φ : Field) : reading (w₁ ++ w₂) wt φ = reading w₁ wt φ + reading w₂ wt φ := by
  unfold reading
  rw [record_append]
  have e : (fluidStation (w₁ ++ w₂) wt).restrict (fun c => φ c.1 c.2)
      = (fluidStation w₁ wt).restrict (fun c => φ c.1 c.2)
        ++ (fluidStation w₂ wt).restrict (fun c => φ c.1 c.2) := by
    show List.map _ (Station.field (w₁ ++ w₂)).window
      = List.map _ (Station.field w₁).window ++ List.map _ (Station.field w₂).window
    rw [field_window_append, List.map_append]
  have hl : ((fluidStation w₁ wt).restrict fun c => φ c.1 c.2).length
      = (Station.field w₁).window.length := List.length_map _
  rw [e, List.take_left' hl, List.drop_left' hl]

/-- (N5) EVERY READING ADDS OVER ANY NUMBER OF PARTS, with no hypothesis on the parts -/
theorem reading_flatten {R : Type} [AddCommMonoid R] (wt : Placed → R) (φ : Field) :
    ∀ ws : List (List (Fin 3 → ℤ)), reading ws.flatten wt φ = sum (fun v => reading v wt φ) ws
  | [] => by rw [reading_eq]; rfl
  | v :: ws => by
      rw [List.flatten_cons, reading_append, reading_flatten wt φ ws]; rfl

theorem placed_append (φ : Field) (w₁ w₂ : List (Fin 3 → ℤ)) :
    placed φ (w₁ ++ w₂) = placed φ w₁ ++ placed φ w₂ := by
  rw [Station.placed_filter, Station.placed_filter, Station.placed_filter, List.flatMap_append,
    List.filter_append]

theorem placed_flatten (φ : Field) :
    ∀ ws : List (List (Fin 3 → ℤ)), placed φ ws.flatten = (ws.map (placed φ)).flatten
  | [] => rfl
  | v :: ws => by
      rw [List.flatten_cons, placed_append, placed_flatten φ ws, List.map_cons, List.flatten_cons]

theorem hops_append (φ : Field) (w₁ w₂ : List (Fin 3 → ℤ)) :
    Stress.hops (placed φ (w₁ ++ w₂)) = Stress.hops (placed φ w₁) ++ Stress.hops (placed φ w₂) := by
  show List.map Prod.snd (placed φ (w₁ ++ w₂))
    = List.map Prod.snd (placed φ w₁) ++ List.map Prod.snd (placed φ w₂)
  rw [placed_append, List.map_append]

/-- (N5) agreement with `Stress.stress_append` (the scale law `TwoReadings.cov_append`), which stays
the owner: the stress of a state over a cut window, in the lifted readings of the two parts -/
theorem stress_append_reading (a b : Fin 3) (w₁ w₂ : List (Fin 3 → ℤ)) (φ : Field) :
    reading w₁ unitMass φ * reading w₂ unitMass φ * stress a b (Stress.hops (placed φ (w₁ ++ w₂)))
      = (reading w₁ unitMass φ + reading w₂ unitMass φ)
          * (reading w₂ unitMass φ * stress a b (Stress.hops (placed φ w₁))
            + reading w₁ unitMass φ * stress a b (Stress.hops (placed φ w₂)))
        + (reading w₁ unitMass φ * reading w₂ (unitMomentum a) φ
            - reading w₂ unitMass φ * reading w₁ (unitMomentum a) φ)
          * (reading w₁ unitMass φ * reading w₂ (unitMomentum b) φ
            - reading w₂ unitMass φ * reading w₁ (unitMomentum b) φ) := by
  rw [hops_append, mass_hops, mass_hops, momentum_reading, momentum_reading, momentum_reading,
    momentum_reading]
  exact Stress.stress_append a b _ _

/-! ## (N6) The scale law is the level law on a row -/

/-- (N6) THE ROW'S STATION: its units are the positions of a row of `n` cells, one family, the unit
weight `wt` -/
def rowStation {R : Type} (n : ℕ) (wt : ℤ → R) : Station ℤ R :=
  ⟨StationScale.row n, fun _ => [0], wt⟩

/-- (N6) the row's full record (every cell occupied) read at the unit weight `wt` -/
def rowReading {R : Type} [AddCommMonoid R] (n : ℕ) (wt : ℤ → R) : R :=
  (rowStation n wt).lift.weight ((rowStation n wt).restrict fun _ => true)

/-- (N6) the full record's reading is the unit weight added over the row -/
theorem rowReading_eq {R : Type} [AddCommMonoid R] (n : ℕ) (wt : ℤ → R) :
    rowReading n wt = sum wt (StationScale.row n) := by
  unfold rowReading
  rw [Station.weight_restrict]
  exact congrArg (sum wt) (List.filter_eq_self.mpr fun _ _ => rfl)

/-- (N6) THE ROW'S SPREAD (`StationScale.spread`, the owner) is three readings of the full record -/
theorem spread_reading (n : ℕ) :
    StationScale.spread (StationScale.row n)
      = rowReading n (fun _ => (1 : ℤ)) * rowReading n (fun x => x * x)
        - rowReading n (fun x => x) * rowReading n (fun x => x) := by
  rw [rowReading_eq, rowReading_eq, rowReading_eq]
  show (cnt (StationScale.row n) : ℤ) * _ - _ = _
  rw [cnt_eq_sum]

/-- (N6) THE CUT OF THE ROW: the row of `p·q` cells is `p` blocks of `q`, and every reading of its
full record is the blocks' readings added (conditional additivity at the row's station) -/
theorem row_cut {R : Type} [AddCommMonoid R] (wt : ℤ → R) (p q : ℕ) :
    rowReading (p * q) wt = sum (fun b => sum wt b) (StationScale.blocks p q) := by
  rw [rowReading_eq, ← StationScale.flatten_blocks, sum_flatten]

/-- (N6) agreement with `StationScale.level_row`, which stays the owner, in the row's readings -/
theorem level_row_reading (p q : ℕ) :
    rowReading (p * q) (fun _ => (1 : ℤ)) * rowReading (p * q) (fun x => x * x)
        - rowReading (p * q) (fun x => x) * rowReading (p * q) (fun x => x)
      = (p : ℤ) * p * (rowReading q (fun _ => (1 : ℤ)) * rowReading q (fun x => x * x)
          - rowReading q (fun x => x) * rowReading q (fun x => x))
        + (q : ℤ) ^ 4 * (rowReading p (fun _ => (1 : ℤ)) * rowReading p (fun x => x * x)
          - rowReading p (fun x => x) * rowReading p (fun x => x)) := by
  rw [← spread_reading, ← spread_reading, ← spread_reading]
  exact StationScale.level_row p q

/-- (N6) agreement with `StationScale.level_split`, which stays the owner, in the row's readings -/
theorem level_split_reading (r m : ℕ) :
    12 * (rowReading (m * r) (fun _ => (1 : ℤ)) * rowReading (m * r) (fun x => x * x)
        - rowReading (m * r) (fun x => x) * rowReading (m * r) (fun x => x))
      = ((m : ℤ) * r) ^ 2 * ((r : ℤ) ^ 2 * ((m : ℤ) ^ 2 - 1) + ((r : ℤ) ^ 2 - 1))
    ∧ 12 * (rowReading (m * r) (fun _ => (1 : ℤ)) * rowReading (m * r) (fun x => x * x)
        - rowReading (m * r) (fun x => x) * rowReading (m * r) (fun x => x))
      = (m : ℤ) * m * (12 * (rowReading r (fun _ => (1 : ℤ)) * rowReading r (fun x => x * x)
          - rowReading r (fun x => x) * rowReading r (fun x => x)))
        + (r : ℤ) ^ 4 * (12 * (rowReading m (fun _ => (1 : ℤ)) * rowReading m (fun x => x * x)
          - rowReading m (fun x => x) * rowReading m (fun x => x))) := by
  rw [← spread_reading, ← spread_reading, ← spread_reading]
  exact StationScale.level_split r m

/-! ## (N7) The thermal join at this station -/

/-- the unit weight of the rides on axis `a`: one on a forward channel of `a` -/
def unitRide (a : Fin 3) : Placed → ℤ := fun c => if c.2.1 = a then (if c.2.2 then 1 else 0) else 0

/-- the unit weight of the boxes on axis `a`: one on a back channel of `a` -/
def unitBox (a : Fin 3) : Placed → ℤ := fun c => if c.2.1 = a then (if c.2.2 then 0 else 1) else 0

/-- the forward hops of a tick's own record on `a` (`ThermalRecord.axisRecord`) are its hops' ride
weights added -/
theorem forward_axisRecord (a : Fin 3) : ∀ t : List Hop,
    TickBudget.forward (ThermalRecord.axisRecord a t)
      = sum (fun h : Hop => if h.1 = a then (if h.2 then (1 : ℤ) else 0) else 0) t
  | [] => rfl
  | (c, e) :: t => by
      show TickBudget.forward (if c = a then e :: ThermalRecord.axisRecord a t
          else ThermalRecord.axisRecord a t)
        = (if c = a then (if e then (1 : ℤ) else 0) else 0) + sum _ t
      rw [← forward_axisRecord a t]
      rcases Decidable.em (c = a) with hc | hc
      · rw [ite_eq_left hc, ite_eq_left hc]; rfl
      · rw [ite_eq_right hc, ite_eq_right hc, zero_add]

/-- the back hops of a tick's own record on `a` are its hops' box weights added -/
theorem back_axisRecord (a : Fin 3) : ∀ t : List Hop,
    TickBudget.back (ThermalRecord.axisRecord a t)
      = sum (fun h : Hop => if h.1 = a then (if h.2 then (0 : ℤ) else 1) else 0) t
  | [] => rfl
  | (c, e) :: t => by
      show TickBudget.back (if c = a then e :: ThermalRecord.axisRecord a t
          else ThermalRecord.axisRecord a t)
        = (if c = a then (if e then (0 : ℤ) else 1) else 0) + sum _ t
      rw [← back_axisRecord a t]
      rcases Decidable.em (c = a) with hc | hc
      · rw [ite_eq_left hc, ite_eq_left hc]; rfl
      · rw [ite_eq_right hc, ite_eq_right hc, zero_add]

/-- (N7) THE RIDES ON AN AXIS ARE A LIFTED WEIGHT of the state's record -/
theorem rides_reading (a : Fin 3) (w : List (Fin 3 → ℤ)) (φ : Field) :
    TickBudget.forward (ThermalRecord.axisRecord a (Stress.hops (placed φ w)))
      = reading w (unitRide a) φ := by
  rw [forward_axisRecord, reading_eq]
  show sum _ ((placed φ w).map Prod.snd) = _
  rw [sum_map]; rfl

/-- (N7) THE BOXES ON AN AXIS ARE A LIFTED WEIGHT of the state's record -/
theorem boxes_reading (a : Fin 3) (w : List (Fin 3 → ℤ)) (φ : Field) :
    TickBudget.back (ThermalRecord.axisRecord a (Stress.hops (placed φ w)))
      = reading w (unitBox a) φ := by
  rw [back_axisRecord, reading_eq]
  show sum _ ((placed φ w).map Prod.snd) = _
  rw [sum_map]; rfl

/-- (N7) agreement with `ThermalRecord.thermal_join_tick`, which stays the owner: on a state's
hops the momentum reading is the rides less the boxes, both lifted weights of one record, and the
board covariance line of the join holds with the drift read as the momentum reading -/
theorem thermal_join_station (a : Fin 3) (w : List (Fin 3 → ℤ)) (φ : Field) :
    reading w (unitMomentum a) φ = reading w (unitRide a) φ - reading w (unitBox a) φ
    ∧ Conservation.units (TwoReadings.board (comp a) (Stress.hops (placed φ w)))
          * Conservation.quantaModes 1 (TwoReadings.board (comp a) (Stress.hops (placed φ w)))
        - reading w (unitMomentum a) φ
          * Conservation.modes 1 (TwoReadings.board (comp a) (Stress.hops (placed φ w)))
      = -stress a a (Stress.hops (placed φ w)) := by
  have h := ThermalRecord.thermal_join_tick a (Stress.hops (placed φ w))
  rw [momentum_reading]
  refine ⟨?_, h.2.1⟩
  rw [h.1, ← rides_reading, ← boxes_reading]; rfl

/-- (N7) PLANCK'S STEP AT WEIGHT ONE (`Station.held_finest` at this station): the states of one
more ride (`E + 1`) holding the channel at position `i` are as many as the states of weight `E` of
the station with that channel set aside -/
theorem held_channel (w : List (Fin 3 → ℤ)) (E : ℤ) (i : ℕ) (c : Placed)
    (hc : (Station.field w).window[i]? = some c) :
    (fluidStation w unitMass).held ((fluidStation w unitMass).budget (E + 1)) i
      = (((fluidStation w unitMass).on ((Station.field w).window.eraseIdx i)).lift.window.filter
          (((fluidStation w unitMass).on ((Station.field w).window.eraseIdx i)).budget E)).length :=
  Station.held_finest (fluidStation w unitMass) E i c hc

end FluidIsStation
end Physics
end InformationTheory
