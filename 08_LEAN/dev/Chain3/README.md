# Chain 3 (staged)

Staged, not part of the compiled core; chain 3 is being rebuilt in factored form on the Rosetta base.

This folder is its own Lake package (`chain3`, `lakefile.lean` here) that requires the core package
`egpt` (`../../EGPT`). It is outside every lake target of the core: it is not under `Lean/EGPT/`,
not imported by `Lean/EGPT/InformationTheory.lean`, not listed in `Lean/EGPT/CORE_MODULES.txt` or
`Lean/AIM/LongWay/CORE_MODULES.txt`, not in `Lean/EGPT/build_report.lean`, and not built by any gate
or CI workflow. It imports the core; the core never imports it.

## What is here

`StandardComplexity.lean` (module `StandardComplexity`), moved whole from
`Lean/EGPT/InformationTheory/Traditional/Complexity/StandardComplexity.lean`: chain 2's classes `P`
and `NP` (`Lean/EGPT/InformationTheory/Complexity/PPNP.lean`) read on binary strings.

| Declaration | Kind | Axioms printed before the move (`#print axioms`, tree `e03bddf`) |
|---|---|---|
| `InformationTheory.P_eq_NP_info_standard` (capstone) | theorem | propext, Quot.sound |
| `InformationTheory.Language` | abbrev `Set (List Bool)` | none |
| `InformationTheory.languageFromCNFFamily` | def | none |
| `InformationTheory.L_SAT_Info_standard_eq` | theorem | propext, Quot.sound |
| `InformationTheory.L_SAT_standard_in_P_via_EGPT` | theorem | propext, Quot.sound |
| `InformationTheory.L_SAT_standard_in_NP_via_EGPT` | theorem | propext |

`SATLanguage.lean` (module `SATLanguage`), moved from
`Lean/EGPT/InformationTheory/Complexity/PPNP.lean`: the SAT language and its membership in `P` and
`NP`. No root of the core reaches them; `StandardComplexity.lean` uses them.

| Declaration | Kind | Axioms printed before the move (`#print axioms`, tree `8dd3038`) |
|---|---|---|
| `InformationTheory.L_SAT_Info` | def | propext |
| `InformationTheory.L_SAT_Info_in_NP` | theorem | propext |
| `InformationTheory.L_SAT_Info_in_P` | theorem | propext, Quot.sound |

`L_SAT_Info_in_P` keeps its statement and docstring. Its proof in `PPNP.lean` used two private
helpers of that file (`n_squared_bound_c`, `walk_complexity_bound_c`), which kept code there still
uses and which no other module can see; here it is proved as `L_SAT_Info_in_NP` rewritten across
`P_eq_NP_info`.

The compiler-computed dependency closure of `P_eq_NP_info_standard` holds three declarations that
are in no closure of the core's capstones (`P_eq_NP`, `P_eq_NP_info`, LongWay's
`riemannHypothesisWN_proved`, `waveParticleDualityDisproved`, the hierarchy `Equiv`s,
`cardinality_is_beth`; RosettaSamples' `riemannHypothesisWN_proved` does not depend on the EGPT
library): `Language`, `languageFromCNFFamily` and `P_eq_NP_info_standard`. The three `L_SAT_Info`
declarations are in no closure of those roots or of any declaration `build_report.lean` prints.

## Compile it (opt-in)

From this folder, with the core's Mathlib in place:

```bash
cd Lean/dev/Chain3 && lake build
```
