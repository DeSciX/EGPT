# The bridge

This package requires Rosetta, its samples and Mathlib (`grep -c "^require" lakefile.lean` counts
the three lines). Here two objects of Mathlib, its count (`Nat.card`) and its logarithm
(`Complex.log`), are read on the zeta stone of the whole-number RH sample at the stone's folds
(`RosettaBridge/CountAndLog.lean::CountAndLogAligned`; the header of that file sets down "the
stone's folds").

## The zeta function

Whether a field of this package reads Mathlib's zeta function on the budget is reported by the
acceptance from the compiled tie: `sh tools/acceptance.sh` prints a line that opens with
`report:`, and the same check, run on a root that names `riemannZeta`, prints a line that opens
with `report rule:`. The names `RosettaBridge.ZetaAligned.primeClass`,
`RosettaBridge.ZetaAligned.primeFactors` and `RosettaBridge.ZetaAligned.kernel` are on the list of
the clause GONE (`acceptance.lean`, the list of its line `for gone in`), and the name `ZetaAligned` is in no module of
the package: from the repository's root,
`grep -rc "ZetaAligned" Lean/AIM/RosettaBridge/RosettaBridge Lean/AIM/RosettaBridge/RosettaBridge.lean`
prints one line for each of the package's three module files, each ending in `:0`.

## What it holds

| File | Holds |
|---|---|
| `RosettaBridge/Classes.lean` | the conversions the tie's proof calls (`commRing`, `nsmul_eq`) and the two they stand on: a commutative semiring (`commSemiring`) and a commutative ring (`commRing`) of Mathlib each give Rosetta's structure of that name on the same type, with its sums (`addCommMonoid`); Rosetta's whole multiple there is Mathlib's (`nsmul_eq`) |
| `RosettaBridge/CountAndLog.lean` | one structure, `CountAndLogAligned t`, its one proof, `countAndLogTie`, and the proof that the price adds (`price_adds`). The stone is `RosettaSamples.WholeNumberRH.riemannZetaStone 1 ((Rosetta.Obj.ofKind .complex).space t).scale`. Fields that hold an object of Mathlib, each with nothing for its delta: `iidEventsTotal` (Mathlib's `Nat.card` of the stone's cells is the total at the stone's folds, the source's `iidEventsTotal`), `binaryTreeDepth` (for each `s : ℂ`: the price `s · Complex.log` of that count is the source's `binaryTreeDepth` at the stone's total, `Rosetta.Source.implementation.binaryTreeDepth (2 ^ …)`, times the price of one flip). Fields that are the type of one call (`type_of%`): `cell` (the member `infoTransportIsIdentity`, held on the stone by `Rosetta.RosettaStone.holds`, read at the top form and the row of its scale), `wholeNumberRH` (the sample's capstone `RosettaSamples.WholeNumberRH.riemannHypothesisWN_proved` at the stone's folds) |

## How to check, from the repository's root

| Statement | Command |
|---|---|
| Rosetta's files import Rosetta's modules and the modules of the list `ALLOWED` in `Lean/AIM/Rosetta/tools/import_gate.py` (Lean's elaborator and `Lake`) | `python3 Lean/AIM/Rosetta/tools/import_gate.py Lean/AIM/Rosetta --skip web` |
| The count of `require` lines in Rosetta's lakefile | `grep -c require Lean/AIM/Rosetta/lakefile.lean` |
| The samples' files import Rosetta, the samples' modules and the modules of that list `ALLOWED` | `python3 Lean/AIM/Rosetta/tools/import_gate.py Lean/AIM/RosettaSamples --may-import Rosetta` |
| The lines of Rosetta and of its samples that name this package | `git grep -c -i "RosettaBridge" -- Lean/AIM/Rosetta Lean/AIM/RosettaSamples` |
| The tie's fields | `sh Lean/AIM/RosettaBridge/tools/acceptance.sh`, its first line, after `The fields of RosettaBridge.CountAndLogAligned:` |
| The imports of Rosetta's web copy that are neither Rosetta's own modules nor `Lake`, counted | `grep -rhE "^import" Lean/AIM/Rosetta/web \| grep -vcE "^import (Rosetta\|Lake)"` |

## The gates

`sh tools/build.sh [shadow folder]` builds against the built Mathlib (it refuses to build Mathlib),
runs the framework's law check (`../Rosetta/lawcheck.lean`; its lines open with `law check:`,
and the second names the modules it reads), and reports which declarations carry `Classical.choice` (`axioms.lean`): this is
the classical side, and choice is reported here. The shadow folder's manifest is the script's: when
`lake-manifest.json` is missing there, `tools/manifest.py` writes it (a path entry for each
`require`, and each required package's own entries as inherited), and it stops with a line
`MANIFEST: … has no entry for the `require` of …` when one is missing.
`sh tools/acceptance.sh [shadow folder]` runs `acceptance.lean` on the tie, each control of
`controls/` with its twin, the negative controls of the clauses (its lines `clause …`, and the
lines `twin …` for the controls that have a twin), the timeout rule and the report rule.
