import LongWay

/-! The axioms under each capstone of the four proofs and of the from-the-top restatements, as
Lean prints them.
Run from the package folder after a build: `lake env lean axioms.lean`. -/

-- 1. The whole-number statement
#print axioms InformationTheory.riemannHypothesisWN_proved
#print axioms InformationTheory.Conservation.conservation
#print axioms InformationTheory.Conservation.covariance_is_minus_variance
#print axioms InformationTheory.Conservation.board_covariance_is_minus_variance
#print axioms InformationTheory.RotaWhole.trapping
#print axioms InformationTheory.RotaWhole.unique_up_to_rate

-- 2. Planck's law through to the fluid law of the grid
#print axioms InformationTheory.Physics.ThermalJoin.planck_step
#print axioms InformationTheory.Physics.ThermalJoin.thermal_join
#print axioms InformationTheory.Physics.PlanckLaw.entropy_step
#print axioms InformationTheory.Physics.PlanckLaw.books
#print axioms InformationTheory.Physics.Stress.flux_split
#print axioms InformationTheory.Physics.FluidLaw.count_tick
#print axioms InformationTheory.Physics.FluidLaw.drift_tick
#print axioms InformationTheory.Physics.FluidLaw.pressure_rest_energy
#print axioms InformationTheory.Physics.LatticeEquation.momentum_equation
#print axioms InformationTheory.Physics.Channels.flux_equation

-- 3. E = mc²
#print axioms InformationTheory.Physics.TickBudget.tick_conservation
#print axioms InformationTheory.Physics.MassShell.mass_shell
#print axioms InformationTheory.Physics.RestResponse.rest_energy
#print axioms InformationTheory.Physics.RestResponse.moving_mass
#print axioms InformationTheory.Physics.WallPush.wall_mass

-- 4. The inverse-square count
#print axioms InformationTheory.Physics.InverseSquare.law
#print axioms InformationTheory.Physics.InverseSquare.inverse_square

-- 5. The laws read from the top, and entropy conservation
#print axioms InformationTheory.Station.two_stages
#print axioms InformationTheory.Station.books
#print axioms InformationTheory.Station.fam_half
#print axioms InformationTheory.Station.same_mass_same_state
#print axioms InformationTheory.Physics.CavityFromTop.slots_agree
#print axioms InformationTheory.Physics.CavityIsStation.cavity_tower_books
#print axioms InformationTheory.Physics.TickIsStation.mirror_iff_conservation
#print axioms InformationTheory.Physics.TickIsStation.held_ticks
#print axioms InformationTheory.Physics.InverseSquareFromTop.law_from_top
#print axioms InformationTheory.Physics.InverseSquareFromTop.law_agrees
#print axioms InformationTheory.Physics.FluidIsStation.books
#print axioms InformationTheory.Physics.FluidIsStation.reading_eq
#print axioms InformationTheory.Physics.FieldFromTop.field_held
#print axioms InformationTheory.Physics.ShellFromTop.shell_books
#print axioms InformationTheory.Physics.HalfInstances.tick_half
#print axioms InformationTheory.Physics.HalfInstances.number_half
#print axioms InformationTheory.Physics.HalfInstances.wholeNumber_half
#print axioms InformationTheory.entropyConservation_proved

-- 6. A CNF formula is a station
#print axioms InformationTheory.CNFIsStation.books
#print axioms InformationTheory.CNFIsStation.formula_from_record
#print axioms InformationTheory.CNFIsStation.formula_price
#print axioms InformationTheory.CNFIsStation.complexity_instance
