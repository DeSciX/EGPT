# RosettaSamples

The samples that ship with Rosetta (`../Rosetta`): each is a translation problem done with the
framework, as an example of what a student does with it.

| Statement about this package | Command, from this folder |
|---|---|
| It requires the framework | `grep -n "^require" lakefile.lean` |
| The count of `require` lines in the framework's lakefile | `grep -c require ../Rosetta/lakefile.lean` |
| Its files import the framework, this package's modules and the modules of the list `ALLOWED` in `../Rosetta/tools/import_gate.py` | `python3 ../Rosetta/tools/import_gate.py . --may-import Rosetta` |
| The counts of its constants in a namespace of the framework, of its classes of stones, of its types and its other constants that name a source or a stone outside a class of stones, and of its constants of the forms' type that are other than the stone's forms or a built law's | `sh tools/build.sh`, its lines that open with `law check:` |
| Each sample is one file, and each file's header names the steps of the playbook it shows: the lines of each file that name a step, counted | `grep -c "step [1-5]" RosettaSamples/*.lean` |
| Each sample is one namespace: the lines `namespace` of each file | `grep -n "^namespace" RosettaSamples/*.lean` |

## Headline

The statement, the capstones and the objects of the samples, as `sh tools/acceptance.sh` names
them (`acceptance.lean`, its last line):

| Sample | File, namespace | Statement | Capstones (each one call) | Objects (each class's one object) |
|---|---|---|---|---|
| Whole-number RH | `RosettaSamples/WholeNumberRH.lean`, `RosettaSamples.WholeNumberRH` | `RiemannHypothesisWN` | `riemannHypothesisWN_proved` | `wholeNumbersStone`, `riemannZetaStone` |
| Planck's law | `RosettaSamples/Planck.lean`, `RosettaSamples.Planck` | two lexicons; the textbook's three lines are typed and on `OWED.txt` (`grep -c "^typed:" OWED.txt` counts them) | | `textbookStone`, `blackbodyStationStone` |
| Napier, from the count | `RosettaSamples/NapierFromCounts.lean`, `RosettaSamples.NapierFromCounts` | the law `built` (a `Rosetta.Built`) | | `stone` |
| Napier, from the top form | `RosettaSamples/NapierFromTopForm.lean`, `RosettaSamples.NapierFromTopForm` | the law `built` (a `Rosetta.Built`) | | `stone` |
| Napier, the same object | `RosettaSamples/NapierSame.lean`, `RosettaSamples.NapierSame` | two laws whose objects are one object | `oneObject`, `foldedThenUnfolded`, `unfoldedThenFolded` | |
| Satisfiability, what a table leaves of the budget | `RosettaSamples/Satisfiability.lean`, `RosettaSamples.Satisfiability` | the law `built` (a `Rosetta.Built`), and three readings of the framework's table of a space | `leftThenBack`, `leavesNothing_iff`, `budgetTableLeavesNothing` | `stone` |

Each print quoted below is what `#eval` of the call beside it prints from the compiled package.
The first, as a command from this folder after `sh tools/build.sh` (`D` is that script's shadow
folder, its line `D=`):

```
printf 'import RosettaSamples\nopen Rosetta RosettaSamples.WholeNumberRH\n#eval [Stone.Term.iidEventsTotal, .binaryTreeDepth, .primeFactors].map (wholeNumbers.say (1 * 10))\n' | lake -d $D env lean --stdin
```

It prints `["N = 2^{10}", "b = 10 c(2)", "F = \\sum(f)"]`. A stone `RosettaStone script C t` is
the source at `C * t` folds (`../Rosetta/Rosetta/RosettaStone.lean::RosettaStone`); each call below
prints a script's text at those folds (`../Rosetta/Rosetta/Script.lean::say`) or reads a built
law's object there (`../Rosetta/Rosetta/Foundation/Objects.lean::Obj.space`).

## Whole-number RH: the stone's own statement

| Statement | Where (in `RosettaSamples/WholeNumberRH.lean`, namespace `RosettaSamples.WholeNumberRH`) |
|---|---|
| The law is the list of three members of the source: `binaryTreeDepth`, `primeFactorsPerClass`, `primeClassAndFactorCovariance` | `law` (its field `members`) |
| At every total `2^t`, `binaryTreeDepth` is `t` and every cost additive on products charges `t` times its cost of one flip. The distribution `primeFactorsPerClass` is the multichoose row at `t` and its sum is `2^t`. The prime class at index `i` has the corresponding weight from that distribution. The covariance of `i` and `binaryTreeDepth (2^t) − i` is minus the variance of `i`, with denominators cleared. | `RosettaSamples/WholeNumberRH.lean::RiemannHypothesisWN`, `../Rosetta/Rosetta/Source.lean::Source.Member.stmt`, `../Rosetta/Rosetta/Interface.lean::Source.Interface` |
| Its proof: the source at that total, one call | `riemannHypothesisWN_proved` |
| Its lexicon, a script of the stone's forms, each term produced. `[.iidEventsTotal, .binaryTreeDepth, .primeFactors].map (wholeNumbers.say (1 * 10))` prints `["N = 2^{10}", "b = 10 c(2)", "F = \\sum(f)"]`; at two dimensions of ten folds, `wholeNumbers.say (2 * 10) .binaryTreeDepth` prints `"b = 20 c(2)"`; `wholeNumbers.say (1 * 10) Stone.forms.budgetWord` prints `"N = 2^{10}"`. The `2` is the flip's two values, allocated (`../Rosetta/Rosetta/Text.lean::Alloc`, the case `flip`) | `wholeNumbers`, the class `WholeNumbers`, its one object `wholeNumbersStone` |
| The zeta function's lexicon, a second script of the stone's forms, each term produced. `[.iidEventsTotal, .binaryTreeDepth, .primeFactors].map (riemannZeta.say (1 * 10))` prints `["N = 2^{10}", "\\log N = 10 \\log(2)", "\\mathcal{F} = \\sum(\\kappa)"]`; the symbols `\mathcal{F}` and `\kappa` are this sample's own choice | `riemannZeta`, the class `RiemannZeta`, its one object `riemannZetaStone` |

`RiemannHypothesisWN → RiemannHypothesis` (Mathlib's statement) is work. The command that reads
the two packages for that name, from the repository's root:
`grep -rnw RiemannHypothesis Lean/AIM/Rosetta/Rosetta Lean/AIM/RosettaSamples/RosettaSamples`.

### Worked example: whole-number RH by translation

**Keep the complete address.** At fixed folds, give a flip address its prime class and
one of the prime factors on that prime class. The inverse returns the original address
(`../Rosetta/Rosetta/Foundation/Boxes.lean::rowAddresses`). The distribution is one list
whose sum is the total (`../Rosetta/Rosetta/Interface.lean::Source.Interface.primeFactorsPerClass_spec`,
`../Rosetta/Rosetta/Interface.lean::Source.Interface.primeFactorsPerClass_units`).

**Read the same distribution.** Equal numbers of prime factors on two prime classes
give equal weights. Their indices differ before casting (`../Rosetta/Rosetta/Foundation/Board.lean::ofRow`).
The source pairs each index with its complement in the total's binary tree depth
(`../Rosetta/Rosetta/Interface.lean::Source.Interface.primeClassAndFactorCovariance`).

**Call the owner.** The sample selects three members in `RosettaSamples/WholeNumberRH.lean::law`.
`RosettaSamples/WholeNumberRH.lean::riemannHypothesisWN_proved` applies
`../Rosetta/Rosetta/Law.lean::Source.Law.membersHold` once. The caller inherits the
statements at the same budget (`../Rosetta/Rosetta/Source.lean::Source.Member.stmt`).

The sign identity applies to any board
(`../Rosetta/Rosetta/Foundation/Board.lean::covariance_is_minus_variance`).

## Planck's law: two lexicons

The two scripts, each in its own column beside the stone's name (a term or a slot):

| The stone's name | The station's script | The textbook's script |
|---|---|---|
| `iidEventsTotal` (a term) | temperature | `T` |
| `binaryTreeDepth` (a term) | entropy | `S` |
| `primeFactors` (a term) | quanta in the station | `N` |
| the slot `binaryTreeDepthOf` | price | `ln` |
| the slot `sumOver` | sum over the bus lines | no name: the empty string (`RosettaSamples/Planck.lean::textbook`, its field `slot`) |
| the slot `primeFactorsPerClass` | tickets on a bus line | no name: the empty string (the same field) |

| Statement | Where (in `RosettaSamples/Planck.lean`, namespace `RosettaSamples.Planck`) |
|---|---|
| The station's script produces each term. `[.iidEventsTotal, .binaryTreeDepth, .primeFactors].map (station.say (1 * 10))` prints `["temperature = 2^{10}", "entropy = 10 price(2)", "quanta in the station = sum over the bus lines(tickets on a bus line)"]`; `station.say (1 * 10) Stone.forms.budgetWord` prints `"temperature = 2^{10}"` | `station`, the class `BlackbodyStation`, its one object `blackbodyStationStone` |
| The textbook's script types its three lines. `[.iidEventsTotal, .binaryTreeDepth, .primeFactors].map (textbook.say (1 * 10))` prints `["(1)/(T) = (dS)/(dU)", "S = k ln(W)", "(1)/((e^{(h f)/(k T)} − 1))"]` | `textbook`, the class `Textbook`, its one object `textbookStone` |

The count of this sample's theorems and definitions (the two scripts and the two objects by
`{}`): `grep -c "^theorem\|^def" RosettaSamples/Planck.lean`.

### What the textbook's script has not paid for

The unpaid list (`OWED.txt`, printed by the framework's `owed.lean` on this package's seven
scripts, and compared by `sh tools/build.sh`) is the textbook's script's
(`grep -c "" OWED.txt` counts its lines; `grep -vc "Planck's law, the textbook" OWED.txt` counts
those of another script): its three typed lines, the constants they owe, `k` in the line for
`binaryTreeDepth` and `e`, `h`, `k` in the line for `primeFactors`, and its two slots with no name,
the lines that open with `unnamed:` (`Planck.lean::textbook`). Work to
do: the textbook's law `ρ(f, T)` is to be written as its author's own function, so that it adds
up to the entropy id.

## Satisfiability: what a table leaves of the budget

One law, declared by its constructions (`../Rosetta/Rosetta/Built.lean::Built`), with one word.

| The law's word | The script `assignmentsScript` |
|---|---|
| `assignment` | assignment |

A table is `x : Fin m → Carrier`, `m` rows, each a thing of the budget's object. A row holds
the thing it is; the things held and the things left are the framework's
(`../Rosetta/Rosetta/Foundation/Table.lean::Held`, `Left`), and the budget's things are the two
side by side by one Equiv (`../Rosetta/Rosetta/Foundation/Table.lean::heldOrLeft`).

| Statement | Where (in `RosettaSamples/Satisfiability.lean`, namespace `RosettaSamples.Satisfiability`) |
|---|---|
| The word's object is the budget: the flip along the budget's folds | `built`; `../Rosetta/Rosetta/Foundation/Objects.lean::Obj.budget` |
| Its script, the word produced. `assignmentsScript.say (3 * 10) .assignment` prints `"assignment = 2^{30}"` | `assignmentsScript`, the class `Assignments`, its one object `stone` |
| A thing the table leaves, sent among the budget's things and back, is that thing among the left, at `f` folds: one call. That it is no row is the second component of its type | `leftThenBack`; `../Rosetta/Rosetta/Foundation/Basics.lean::apply_symm_apply`; `../Rosetta/Rosetta/Foundation/Table.lean::Left` |
| The table leaves nothing exactly when `heldOrLeft` sends every thing of the budget among the held, at `f` folds: one call. | `leavesNothing_iff`; `../Rosetta/Rosetta/Foundation/Table.lean::left_empty_iff` |
| The budget's table, the fold read back (`fun n => ((built.obj .assignment).space f).toSegment.symm n`), leaves nothing, at `f` folds: one call | `budgetTableLeavesNothing`; `../Rosetta/Rosetta/Foundation/Ladder.lean::toSegment`; `../Rosetta/Rosetta/Foundation/Basics.lean::symm_apply_apply` |

What this sample is and is not:

- Its three statements hold of every space of the ladder, by the same calls, and they read no
  member of the source: each is one call of a lemma of the foundation, named with it on the last
  line of `acceptance.lean`.
- The table is a free listing beside a budget of `f` folds. It is not a thing of the budget.
- Next step, not done: tie the table to `../Rosetta/Rosetta/Foundation/Dimensions.lean::Tables` at
  `C * t` folds, where a table of `C` rows is itself a thing of the budget, and read what it
  leaves off the source's members (`../Rosetta/Rosetta/Interface.lean::Source.Interface.dimensions`,
  `primeFactorsPerClass_spec`, `primeFactorsPerClass_units`, `primeClassAndFactorCovariance`) by
  the framework's forms.
- Status: staged. It is not a proof of the satisfiability statement. As a client it is a zero by
  the rule "Zero for a result obtained by none of the three endings, a claim not at the law's own
  object and budget, or an addition to the foundation without prior approval"
  (`../RosettaAgents/rosetta-grader.md`): its results are stated on the
  foundation's table (`../Rosetta/Rosetta/Foundation/Table.lean::Held`, `Left`, `heldOrLeft`), a
  map no member's proof calls and a free listing that is not the law's own object, so they are
  obtained by none of the three endings on the law's own object. That foundation file was added
  on the author's approval beforehand; no member's proof calls it and it serves this sample only,
  so it is a zero in its own right.

## Napier: one Equiv, read both ways

Three samples. The first two are two laws, each declared by its constructions
(`../Rosetta/Rosetta/Built.lean::Built`; `sh tools/build.sh` lists both on its line
that opens with `law check:` and lists the laws after `typed:`), and the third states that their objects are one object
(`RosettaSamples/NapierSame.lean::oneObject`).

| The law's word, in both laws | The script `counts` of `NapierFromCounts` | The script `topForm` of `NapierFromTopForm` |
|---|---|---|
| `count` | count | `m` |
| `stream` | stream | `w` |
| `top` | top form | `q` |

The words `count`, `stream` and `top form` are the core's words for three kinds of number
(`../Rosetta/Rosetta/Foundation/Objects.lean::NumberKind`, the docstrings of its cases). The
symbols `q`, `m` and `w` are the second sample's own choice
(`RosettaSamples/NapierFromTopForm.lean::topForm`).

| Statement | Where |
|---|---|
| From the count: the count is the flip along the budget's folds, the stream is a flip at each thing of the count, and the top form is the count beside the stream, each by the join | `RosettaSamples/NapierFromCounts.lean::built`; `../Rosetta/Rosetta/Foundation/Objects.lean::Obj`, `Family`, `Dim` |
| Its script, each word produced. `[.count, .stream, .top].map (counts.say (1 * 10))` prints `["count = 2^{10}", "stream = 2^{count}", "top form = count stream"]`. The folds of the three objects at the same budget: `[.count, .stream, .top].map fun w => ((built.obj w).space (1 * 10)).scale` prints `[10, 1024, 1034]` | `RosettaSamples/NapierFromCounts.lean::counts`, the class `FromCounts`, its one object `stone` |
| Its map: a cell of the row of the top form's folds, folded into the thing of the top form: `((built.obj .top).space f).toSegment.symm` | `../Rosetta/Rosetta/Foundation/Ladder.lean::Space.toSegment`; `../Rosetta/Rosetta/Foundation/Basics.lean::symm` |
| From the top form: the top form is the object of the kind `.complex`, and its count and its stream are the objects of the kinds `.nat` and `.real` | `RosettaSamples/NapierFromTopForm.lean::built`; `../Rosetta/Rosetta/Foundation/Objects.lean::Obj.ofKind` |
| Its script, each word produced. `[.top, .count, .stream].map (topForm.say (1 * 10))` prints `["q = m w", "m = 2^{10}", "w = 2^{m}"]` | `RosettaSamples/NapierFromTopForm.lean::topForm`, the class `FromTopForm`, its one object `stone` |
| Its map: a thing of the top form, unfolded to its cell of the row of the top form's folds: `((built.obj .top).space f).toSegment` | `../Rosetta/Rosetta/Foundation/Ladder.lean::Space.toSegment` |
| The two laws' objects, read through each law's own words, are one list of objects, place by place: one `rfl`. The pairing is by position in the two lists `words`, not by the words' names | `RosettaSamples/NapierSame.lean::oneObject`; `../Rosetta/Rosetta/Built.lean::Built`, its field `words`; `controls/oneObject_another_object.lean` |
| A cell of the row of the first law's top form's folds, folded by the first law's map and unfolded by the second's, is that cell, at `f` folds: one call. The statement writes both laws' maps (the acceptance's clause BOTH) | `RosettaSamples/NapierSame.lean::foldedThenUnfolded`; `../Rosetta/Rosetta/Foundation/Basics.lean::apply_symm_apply` |
| A thing of the second law's top form, unfolded by the second law's map and folded by the first's, is that thing, at `f` folds: one call. The statement writes both laws' maps (the acceptance's clause BOTH) | `RosettaSamples/NapierSame.lean::unfoldedThenFolded`; `../Rosetta/Rosetta/Foundation/Basics.lean::symm_apply_apply` |

## The gates

`sh tools/build.sh`, after the framework's gate has passed. It calls the framework's tools with
this package, its laws and its scripts as arguments (`tools/build.sh`, the lines `LAWS=` and
`SCRIPTS=`): the import gate, the member-use check (`MEMBERUSE.json`), the build, the level scan
of the compiled constants (`LEVELS.json`), the axiom audit of every constant of this package's modules (`propext`, `Quot.sound`), the law
check, and the unpaid list against `OWED.txt`. Then `sh tools/acceptance.sh`: the acceptance of
the headline (`acceptance.lean`, the clauses STATEMENT, PROOF, ONE CALL, BOTH, PROVED and OBJECT), with
the negative controls of the clauses, each with its twin (`tools/acceptance.sh`, its lines
`clause …`), and the controls of `controls/` with their twins. The showcase's cards for the
samples are `CARDS.json`.
