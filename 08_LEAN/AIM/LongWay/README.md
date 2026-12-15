# LongWay

This package holds four proofs and their extensions: a whole-number statement named `RiemannHypothesisWN`; Planck's law on a finite cavity through to the fluid law of the grid; E = mc²; and the inverse-square law as a count. The four proofs compile. They are not structured the way the Rosetta framework and the author's approach require. They were coded the long way and mostly the wrong way round, from the ground up. The package requires the EGPT library in `../../EGPT`, with the edits listed under "Edits to the library this tree needs". It does not import the Rosetta framework.

## The four proofs

Axioms are what `lake env lean axioms.lean` prints for each declaration. Every declaration below is in the namespace `InformationTheory`.

| Proof | Capstone declaration | File | What it states | Axioms |
|---|---|---|---|---|
| 1. Whole-number statement | `riemannHypothesisWN_proved` | `LongWay/RH/WholeNumberRH.lean` | `RiemannHypothesisWN`: a positive count and its record of primes are in bijection and the count's logarithm is the fold of the record's logarithms; and on the board of `t` levels, for every cost that adds on products, the covariance of quanta and modes is minus the variance of the quanta, cleared of denominators | `propext`, `Quot.sound` |
| 2. Planck's law to the fluid law | `Physics.ThermalJoin.planck_step` | `LongWay/Fluid/ThermalJoin.lean` | `C(N+M+1, M+1)·(M+1) = C(N+M, M)·(N+M+1)` | `propext` |
| | `Physics.PlanckLaw.entropy_step` | `LongWay/Fluid/PlanckLaw.lean` | for a cost that adds on products, the cost of the count at `M+1` quanta plus the cost of `M+1` equals the cost of the count at `M` quanta plus the cost of `N+M+1` | `propext` |
| | `Physics.LatticeEquation.momentum_equation` | `LongWay/Fluid/LatticeEquation.lean` | twice the change of momentum density at a cell over one tick equals the difference of the flux at the two neighbouring cells plus the second difference of the momentum density | `propext`, `Quot.sound` |
| | `Physics.Channels.flux_equation` | `LongWay/Fluid/Channels.lean` | the same form for the flux density, with the momentum density in the place of the flux | `propext`, `Quot.sound` |
| 3. E = mc² | `Physics.MassShell.mass_shell` | `LongWay/Emc2/MassShell.lean` | `E² − C²·(p₀² + p₁² + p₂²) = μ²·C²·within` for a tick given as a list of hops | `propext`, `Quot.sound` |
| | `Physics.RestResponse.rest_energy` | `LongWay/Emc2/RestResponse.lean` | for a tick with no drift, and a coefficient `I` that fits the response to a push, `E = C²·I` | `propext`, `Quot.sound` |
| | `Physics.RestResponse.moving_mass` | `LongWay/Emc2/RestResponse.lean` | the mass-shell form with the fitted coefficient `I` in the place of the unit mass | `propext`, `Quot.sound` |
| | `Physics.WallPush.wall_mass` | `LongWay/Emc2/WallPush.lean` | the push of a wall on a window keeps the number of hops, changes the drift by the wall term, and forces `I·C = μ·N` on any coefficient that fits it | `propext`, `Quot.sound` |
| 4. Inverse-square law | `Physics.InverseSquare.law` | `LongWay/Gravity/InverseSquare.lean` | `A · total A m₁ m₂ = m₁ · m₂ · C(A, m₁) · C(A, m₂)`: the coincidences of two populations counted over all arrangements on `A` cells | `propext`, `Quot.sound` |

`axioms.lean` prints the axioms of thirteen further declarations of the same four proofs, of seventeen from-the-top restatements in `LongWay/FromTheTop/` with `entropyConservation_proved`, and of `CNFIsStation`'s `books`, `formula_from_record`, `formula_price` and `complexity_instance`: 45 declarations. Each prints `propext`, or `propext` and `Quot.sound`. No declaration it lists prints `Classical.choice` or `sorryAx`.

## How these proofs are built, and why that is not the intended form

The intended form states a law once, at the budget, and reads the levels below from it. It does not build a law upward from lists, test a number, fix a particular budget, or define new objects for one proof. The proofs here do each of these. The places are cited as `file::declaration`, with paths under `LongWay/`.

### Proof 1, the whole-number statement

- It is built from the ground up, number by number. The library's `EntropyNumber/LFTA.lean::ld` is the least divisor of a number, found by `Nat.find`, and `EntropyNumber/LFTA.lean::ld_prime` shows it is prime. `RH/OwnPrimes.lean::arrangements` lists the arrangements of a count over given labels, `RH/OwnPrimes.lean::exists_atom_dvd` is a descent on the count, and `RH/OwnPrimes.lean::one_arrangement` shows that a count has exactly one arrangement over its own atoms.
- `RH/UniquenessWhole.lean::trapping` and `RH/UniquenessWhole.lean::unique_up_to_rate` are the trapping argument on positive naturals, one scale at a time.
- It is stated at one family of budgets. `RH/LogRatio.lean::boardUnits` is `2 ^ t`. `RH/BoardCovariance.lean::board` is row `t` of Pascal's triangle. `RH/BoardCovariance.lean::board_covariance_is_minus_variance` is a statement about that board.
- It has constructions made for this proof. `RH/LogRatio.lean` declares the structure `LogRatio` with `Same`, `quantum`, `mode` and `budget`. `RH/Conservation.lean` declares six list folds: `units`, `quanta`, `quantaSq`, `modes`, `quantaModes`, `modesSq`.
- It tests a number. `RH/LogRatio.lean` ends with an `example` at `boardUnits 3`, closed by `decide`.

### Proof 2, Planck's law to the fluid law

- Planck's law is a binomial identity at given `N` and `M`: `Fluid/ThermalJoin.lean::planck_step`. `Fluid/PlanckLaw.lean::count`, `Fluid/PlanckLaw.lean::entropy_step` and `Fluid/PlanckLaw.lean::cross_difference` state it one quantum at a time, and `Fluid/PlanckLaw.lean::shell_books` adds the shell counts of a cavity of side `L` to `L³`.
- Each file declares its own objects. `Fluid/Stress.lean`: `stress`, `Placed`, `virial`, `advance`, `hops`. `Fluid/ViscousResponse.lean`: `between`, `cubicForm`, `shearPush`, `extensionPush`. `Fluid/LatticeEquation.lean`: `below`, `above`, `fwd`, `bwd`, `dev`. `Fluid/Channels.lean`: `Field`, `unitsAt`, `placed`, `conflicts`, `incoming`. `Fluid/CubicSample.lean`: `sample`, `m1`, `m2`, `m4`, `S2`, `S4`, `S22`, `kappa`.
- The dimension and the grid are fixed. `Emc2/MassShell.lean::Hop` is `Fin 3 × Bool`. `Fluid/LatticeEquation.lean::momentum_equation` is stated on cells `Fin 3 → ℤ`.
- It tests numbers. `Fluid/CubicSample.lean::fixture_two` states `S2 2 = 24 ∧ S22 2 = 8 ∧ S4 2 = 48` and is closed by `decide`. `Fluid/PushResponse.lean::fixture_one` states `pushCoeff 1 = 432` with two more values. `Fluid/MeasuredPush.lean::fixture_lagrange` is a third.
- It goes level by level. `Common/TwoReadings.lean::sum` is a fold defined by recursion on a list, and `sum_append` and `sum_map` are proved by the same recursion. The file has 58 theorems on those folds. Its budget, tick, scale and level laws are `cov_left`, `cov_step`, `cov_append` and `cov_flatten_equal`, each an identity on one list or on one list of lists. `Fluid/StationScale.lean::level_row` is the level law for a row of `p·q` cells taken as `p` bodies of `q`.

### Proof 3, E = mc²

- A tick is a list of hops with its own readings. `Emc2/TickBudget.lean`: `box`, `hops`, `forward`, `back`, `drift`, `pairs`. `Emc2/MassShell.lean`: `comp`, `drift`, `steps`, `within`, `energy`, `momentum`.
- `Emc2/MassShell.lean::mass_shell` is an algebraic identity with the constants `μ` and `C` supplied as arguments.
- The mass is a fitted coefficient under hypotheses. `Emc2/RestResponse.lean::coefficient_forced` and `Emc2/RestResponse.lean::rest_energy` take the hypotheses `hlen`, `hN`, `hD` and `fit`, where `fit` says that a coefficient `I` fits the response to a push.
- It tests particular fields. `Emc2/WallPush.lean::rest_fixture` and `Emc2/WallPush.lean::moving_fixture` evaluate `restField` and `movingField` at one cell. Thirteen lines of that file use `decide`.
- Its last file needs the fluid's windows. `Emc2/WallPush.lean` imports `Fluid/WalledWindow.lean` and `Fluid/FieldLevel.lean`.

### Proof 4, the inverse-square law

- It has its own state space and counts. `Gravity/InverseSquare.lean` declares `bit`, `coin`, `occ`, `occCount`, `cells`, `total`, `shift` and `shiftEquiv`.
- `Gravity/InverseSquare.lean::law` is a count over all arrangements at given `A`, `m₁` and `m₂`. `Gravity/InverseSquare.lean::inverse_square` is the same law with the window `A = 2r · 2r` written in.
- It imports the fluid line. `Gravity/InverseSquare.lean` imports `Fluid/ThermalTick.lean` and opens its namespace. A text search finds no declaration of that file named in it.

### The four proofs are one import chain

- `RH/WholeNumberRH.lean` with what it imports, directly or through other files, is 5 files, all in `RH/`.
- `Emc2/RestResponse.lean` reaches 5 files.
- `Gravity/InverseSquare.lean` reaches 24 files: 6 of the 7 of `RH/`, all 5 of `Common/`, 2 of `Emc2/`, 10 of `Fluid/`.
- The three capstone files of proof 2 (`Fluid/PlanckLaw.lean`, `Fluid/LatticeEquation.lean`, `Fluid/Channels.lean`) reach 27 files, among them `Gravity/InverseSquare.lean`.
- `Emc2/WallPush.lean` reaches 34 of the 36 files of the five folders.
- The folders import each other in both directions. `Common/TicketMirror.lean` imports `Emc2/TickBudget.lean`. `Emc2/MassShell.lean` imports `Common/TwoReadings.lean`.
- `Common/TicketCuts.lean::pr` is a primality test on the library's `isPrimeBool`. That file is among the files proofs 2, 3 and 4 reach.

## The folders

| Folder | Files | What it holds |
|---|---|---|
| `LongWay/RH/` | 7 | proof 1, the whole-number statement, and `OwnPrimesTypeTest` |
| `LongWay/Common/` | 5 | the list folds and readings proofs 2 to 4 share |
| `LongWay/Emc2/` | 4 | proof 3, E = mc² |
| `LongWay/Fluid/` | 16 | proof 2, Planck's law to the fluid law |
| `LongWay/Gravity/` | 4 | proof 4, the inverse-square count |
| `LongWay/Further/` | 25 | extensions of proofs 2 and 4 |
| `LongWay/Source/` | 16 | the abstract source class, the five files that the from-the-top files need with it, and ten files built on the class |
| `LongWay/FromTheTop/` | 13 | the laws restated from one budget, and `EntropyConservation` |
| `LongWay/Complexity/` | 1 | `CNFIsStation`: a CNF formula as a station |
| `LongWay/Traditional/` | 22 | standard-dress readings in Mathlib's reals, complex numbers and analysis; statements print `Classical.choice` |
| `LongWay/Transport/` | 2 | `CNFIsStation` read through the UTM's time complexity, and the reals as bit streams up to equal reading; statements print `Classical.choice` |
| | 115 | |

- `LongWay/Further/` holds 25 extensions of the fluid and inverse-square proofs, written the same way. On Planck's side: `Partition`, `Inherit`, `BoardUnits`, `BoardDuality`, `Station`, `StationMirror`, `OneBudget`, `ThermalRecord`. On the fluid's windows: `Dissipation`, `FluxCuts`, `ConservationForm`, `AllTime`, `CellBoard`, `FieldConstructible`, `Box`, `WalledBox`, `Counted`, `FullTurn`, `UnequalWindows`. On the inverse-square count: `OneArrangement`, `HopClasses`. On the stations and the rides of an atom: `StationInstances`, `RideCost`, `GridRotation`, `BoxFromLabel`.
- `LongWay/Source/` holds `Source.lean`, which declares the class `IIDParticleSource (α : Type) (t : ℕ)`, and five files the from-the-top files import or name: `CountPrice`, `Order`, `OwnPrimesTies`, `ShortestCode`, `SpaceLadder`. Ten more files are built on the class or on `Order`: `SourceStation`, `SourceCarry`, `PopulationDrift`, `ShortestCodeTie`, `LadderTransport`, `Upcasts`, `ShareCut`, `RateStream`, `ComplexCut`, `EntropyComplex`.
- `LongWay/FromTheTop/` holds the four laws restated from one budget at the top: `StationFromTop`, `StationPlanck`, `StationHalf`, `StationSymmetry`, `CavityFromTop`, `CavityIsStation`, `TickIsStation`, `InverseSquareFromTop`, `FluidIsStation`, `FieldFromTop`, `ShellFromTop`, `HalfInstances`, and `EntropyConservation`, whose `entropyConservation_proved` cites one law at every station. These restatements are built in the same long way as the four proofs.
- `LongWay/Complexity/CNFIsStation.lean` reads a CNF formula as a count and its clauses as a station: `books`, `formula_from_record`, `formula_price`, `complexity_instance`.
- `LongWay/Traditional/` holds the standard-dress files whose imports reach this package: the Riemann zeta readings (`ZetaIsSource`, `ZetaIsStation`, `EntropyConservationZeta`, `Reflection`, `StandingWave`, `WallTerms`, `Leftover`, `LeftoverStrip`, `RideSeries`, `PlanckSphere`, `BudgetHalf`, `OwnPrimesAtPoint`, `SourceRate`, `SourceShare`, `SourceLeftover`, `ZeroObject`), the physics readings (`DifferentialForm`, `FieldReal`, `PlanckJoin`, `TextbookForm`) and two number readings (`EntropyComplexTie`, `SourceDistribution`). Their statements print `Classical.choice`; `axioms.lean` lists none of them.
- `LongWay/Transport/` holds `CNFIsStation.lean` (the reading of the formula's tape through the UTM's time complexity) and `RealReading.lean` (the reals are the bit streams up to equal reading, `entropyRealReadEquiv`). Their statements print `Classical.choice`; `axioms.lean` lists none of them.
- `CORE_MODULES.txt` lists the modules of this package that are free of choice and import only listed modules (of this list or `../../EGPT/CORE_MODULES.txt`) and Lean or Mathlib. `tools/check_core.sh` checks both lists.

## Edits to the library this tree needs

The library in `../../EGPT` carries these edits for this tree. No theorem statement of the library changed.

1. **The toolchain move to Lean v4.36.0** (`lean-toolchain`, the Mathlib pin in `lakefile.lean` and `lake-manifest.json`; the other edits of that move are to proofs and imports). Three changes in it are not proofs or imports:
   - In `InformationTheory/Complexity/CNF/Prime.lean`, the instance `instance : DecidablePred Nat.Prime := Nat.decidablePrime` is replaced by `primeDecidableC`, a `DecidablePred Nat.Prime` by trial division declared at high priority, so every later `[DecidablePred Nat.Prime]` resolves to it. Nine declarations are added for it: `isPrimeBool.loop_eq_true_iff`, `isPrimeBool_eq_true_iff`, `primeDecidableC`, `prime_two_C`, `exists_prime_ge_C`, `primeIndexedAtomC`, `primeIndexedAtomC_prime`, `primeIndexedAtomC_strictMono`, `primeIndexedAtomC_injective`.
   - In `InformationTheory/EntropyNumber/Real.lean`, `entropyRealEquivFunNat` and `iidParticleSourceEquivEntropyReal` are no longer `noncomputable`, and `entropyRealEquivFunNat` has a new body: its four fields are given directly in place of `Equiv.arrowCongr entropyNatEquivNat (Equiv.refl Bool)`. Its type is unchanged. (`iidParticleSourceEquivEntropyReal` then leaves the library: item 2.)
   - In `InformationTheory/EntropyNumber/Polynomial.lean`, the proof term carried by `EntropyRat.mk` names `ite_eq_right` in two `simp only` calls where it named `if_neg`. Its data are unchanged.
   Two files are added to the library by the move: `InformationTheory/LawfulBEqBool.lean` and `InformationTheory/Complexity/CNF/FindC.lean`.
2. **The abstract source leaves the library.** Seven declarations are removed from it. Each is declared now in `LongWay/Source/Source.lean`, and each there takes a budget argument `t : ℕ`:

   | Removed from | Declaration | Declared now (`LongWay/Source/Source.lean`) |
   |---|---|---|
   | `InformationTheory/Basic.lean` | `class IIDParticleSource (α : Type)` | `class IIDParticleSource (α : Type) (t : ℕ)` |
   | `InformationTheory/Basic.lean` | `class CanonicalIIDParticleSource` | `class CanonicalIIDParticleSource (t : ℕ)` |
   | `InformationTheory/Basic.lean` | `mkPseudoRandomSource (seed : ℕ)` | `mkPseudoRandomSource (seed t : ℕ)` |
   | `InformationTheory/Basic.lean` | `mkBiasedIIDParticleSource (seed p q : ℕ) (_h : p + q > 0)` | the same, then `(t : ℕ)` |
   | `InformationTheory/EntropyNumber/Rat.lean` | `EntropyRat.toBiasedSource (r : EntropyRat) (seed : ℕ)` | `EntropyRat.toBiasedSource (r : EntropyRat) (seed t : ℕ)` |
   | `InformationTheory/EntropyNumber/Real.lean` | `iidParticleSourceEquivFunNat` | `iidParticleSourceEquivFunNat (t : ℕ)` |
   | `InformationTheory/EntropyNumber/Real.lean` | `iidParticleSourceEquivEntropyReal` | `iidParticleSourceEquivEntropyReal (t : ℕ)` |

   No other library declaration names the class. The library root builds after the removal.
3. **Two `noncomputable` removals** in `InformationTheory/EntropyNumber/Int.lean`: `intEquivNatProdBool` and `entropyIntEquivInt`, types and bodies unchanged. `LongWay/Source/SpaceLadder.lean` computes with `entropyIntEquivInt`; without this edit it fails to compile.

## How to build

The package uses the toolchain named in `lean-toolchain`, the same line as `../../EGPT/lean-toolchain`. `lakefile.lean` requires the EGPT library from `../../EGPT` and Mathlib from the relative folder that `../../EGPT/lakefile.lean` names. Mathlib must already be built there.

```
lake build
lake env lean axioms.lean
```

In a copy of this tree whose lakefiles name Mathlib by a git pin instead of a relative folder, the two commands above are all there is, after `lake exe cache get`; `tools/build.sh` is not for that layout.

Where the lakefiles name Mathlib by the relative folder and that path does not reach a built Mathlib from the package folder, `tools/build.sh` builds in a shadow folder: it links the library and this package into `<shadow>/a/b/c/d/` (the library at `EGPT`, this package at `AIM/LongWay`), links `<shadow>/Lean/mathlib4-window` to the built Mathlib, and runs the two commands there with the lake of the toolchain named in `lean-toolchain`, called by its path:

```
tools/build.sh <shadow folder> <toolchain bin folder> <built Mathlib folder>
```

The three may also be given as `SHADOW_DIR`, `LEAN_BIN` and `MATHLIB_DIR`; `LAKE_PACKAGES`, if set, is linked as `.lake/packages` so that Mathlib's dependencies are not fetched.

The two core lists, `../../EGPT/CORE_MODULES.txt` and `CORE_MODULES.txt`, are checked by `tools/check_core.sh`, with the same three arguments. It runs `tools/build.sh`, then checks that every listed module imports only listed modules and Lean or Mathlib, and that every constant a listed module declares depends on `propext` and `Quot.sound` at most. Each list is loaded in its own environment. It prints `CORE-RESULT PASS` or `CORE-RESULT FAIL` with a `CORE-FAIL` line per failure, and exits 1 on a failure. `CORE_LIB_LIST` and `CORE_LW_LIST` name other list files.

`lake build` compiles the twenty-two library modules the package imports, with what they import, and then the 115 files here. `lake-manifest.json` holds a path entry for `egpt`, a git entry for `mathlib` at commit `6c9a0a07bbbce9b0205b16c83a17b8458f4bcdf9`, and the entries of `../../EGPT/lake-manifest.json` as inherited. `lake update` was not run.

## What is not here

- Mathlib's `RiemannHypothesis` is not compiled anywhere in this tree or the repository. `RiemannHypothesisWN` is a different statement, in whole numbers.
- No file here contains `sorry`, `axiom` or `native_decide` outside comments.
- The Rosetta framework is not in this package and no file here imports it.

License: `LICENSE` at the root of the repository.
