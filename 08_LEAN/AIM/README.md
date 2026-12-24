# AIM: Address Is the Map

This folder teaches one method of proof and holds the framework that states it. The method is
proof by identity, the tradition of the paper proof: a thing is given once, and a second
description of it is correct because it is the same thing read in another script. It stands
against proof by measuring: cases, levels and estimates that are checked one at a time and do
not close.

This folder holds one idea in two forms. The idea is that solving a problem is translating it:
a thing is given once, by its address in a finite budget of events, and every other description
of it (a number of another kind, a law of physics, a textbook formula) is the same address read
in another script. `Rosetta/` states that directly. `LongWay/` reaches the same results by building them up step
by step. Both compile. Only the first is how the work is meant to be done.

## 1. Ulam's word

Gian-Carlo Rota records Stanislaw Ulam saying:

> It is the word ‘as’ that must be mathematically formalized, on a par with the connectives
> ‘and’, ‘or’, ‘implies’ and ‘not’…

and, of that task:

> I see no reason why we shouldn’t do with ‘as’ what Einstein did with simultaneity.

(Both quoted in Gian-Carlo Rota, “The Barrier of Meaning,” *Letters in Mathematical Physics*
10:2, pp. 97–99; address May 1985, printed 1985.) Ulam's examples are plain ones: you see an
object as a key, a man in a car as a passenger, some sheets of paper as a book.

The reading taken here: to see A *as* B is to hold a correspondence between them that loses
nothing and adds nothing, so that whatever is true of the one can be read off the other. In
Lean that is an `Equiv`. The claim of this folder is stronger than "an Equiv exists".

## 2. The strong form of bijection

Two finite collections of the same size have many one-to-one correspondences. If "A as B" meant
only that some correspondence exists, it would say nothing more than that the sizes agree.

The strong form says there is exactly one correspondence that respects how the things were
counted, and that it is the identity on addresses: each thing sits at the same cell before and
after. Then a translation cannot be chosen, tuned or got wrong. The address is the map.

"Counted" has a fixed meaning. A budget of `y` folds is `2 ^ y` equally likely events, written
`iidEventsTotal`. Halving the row of events `y` times names each event by `y` binary places. An
object's entropy budget is that count of folds, and the library's working premise is that the
budget identifies the object: two things of the same budget are the same row, read differently.

## 3. Where that is proved: the source

Everything in `Rosetta/` inherits from one structure, `Source.Interface`
(`Rosetta/Rosetta/Interface.lean`), which has one implementation
(`Rosetta/Rosetta/Implementation.lean`). Each field below is a contract of that interface. Each
is proved in the implementation by one call of a lemma of `Rosetta/Rosetta/Foundation/`, and
the foundation is the only place where anything is built by recursion: the gate's level scan
reads every compiled constant outside `Foundation/` for it (`Rosetta/tools/build.sh`, the step
"the level scan"; the reviewed list is `Rosetta/LEVELS.json`).

| Contract | What it says | Statement |
|---|---|---|
| `binaryAddress` | The events of a total of `2 ^ y` are the binary names of `y` places, one for one | `∀ y, Nonempty ((Fin y → Bool) ≃ Fin (2 ^ y))` |
| `iidEventsTotal` | The addresses of depth `y` number `2 ^ y` | `∀ y, (ShortestCode.allAddr y).length = 2 ^ y` |
| `noShorterCode` | The total is the shortest code: no one-to-one coding of its `2 ^ y` things into tapes shorter than `y` exists | `∀ y (f : Addr y → {l : List Bool // l.length < y}), ¬ Function.Injective f` |
| `infoTransportIsIdentity` | Two spaces of the same folds correspond with each thing at its own cell of the row | `(b.toSegment (Space.sameEntropyEquiv a b h x)).1 = (a.toSegment x).1` |
| `onlyOneEquiv` | The strong form: a map of every row to itself that sends each half to the matching half, with the same carry, at every fold, moves no cell | `(∀ n x, halveSegment n (e (n+1) x) = (e n (halveSegment n x).1, (halveSegment n x).2)) → ∀ n x, e n x = x` |
| `binaryTreeDepth_spec`, `binaryTreeDepth_ofCost` | A total of `2 ^ y` events has `y` folds, and any cost that adds when counts multiply reads it at one rate | `binaryTreeDepth (2 ^ y) = y` |
| `primeFactorsPerClass_spec` | The distribution of prime factors over prime classes is the multichoose's row | `primeFactorsPerClass (2 ^ y) = multichooseRow y` |

Read in order, the first three say that an address of `y` places is a name for an event and
that no shorter name exists. The fourth says that moving between two spaces of the same budget
moves no cell. The fifth says that this is the only map there could have been. That is the
sense in which the address is the map, and it is a statement about every budget at once, not a
check of cases.

What it rests on: the core imports Lean's own core and nothing else (no Mathlib):
`grep -c require Rosetta/lakefile.lean` prints 0. Its gate audits every constant it declares
(`sh Rosetta/tools/build.sh`, the line that opens with `axiom audit:`). A second, independent
kernel (not Lean's) rechecks the exported proofs and is shown to refuse a falsified one
(`sh Rosetta/tools/kernel_check.sh`, the line that opens with `KERNEL CHECK OK`). The two lines
as the gate last printed them:

<!-- GATE-STAMP: the two lines below are copied from the gate's output by the command in section 8; they are not typed -->
```text
axiom audit: 1422 constants read, none left out, of 30 modules and this file; 0 outside propext and Quot.sound
KERNEL CHECK OK at 523fb2e1: Lean 4.36.0; whole 3747 declarations in 317.9 ms, one law 2629 in 238.5 ms, axioms propext, Quot.sound; control (swap) refused at Rosetta.Entropy.multichooseRow_log2; the showcase's entry kernelCheck and page/kernel written
```
<!-- /GATE-STAMP -->

A law is then written once, at the top, as a `Source.Law`: a list of the source's members it
draws on. Its proof is one call, `Source.Law.membersHold`. The transport carries it to every
other level. Nothing is proved level by level. `Rosetta/GUIDE.md` and `Rosetta/PLAYBOOK.md`
teach this; the 18.313x explainer (`RosettaDeck/`) shows it as an interactive page.

## 4. Where things are

| Layer | Folder | What it owns | Read it when |
|---|---|---|---|
| Core | `Rosetta/` | the source, its one implementation, the foundation, the law, the stone and the scripts, and the checks. Lean core only | you want the method |
| Course examples | `RosettaSamples/` | laws written with the core, each capstone one call | you want to see a law of thirty lines |
| Tie | `RosettaBridge/` | the one stated crossing from the framework's objects to Mathlib's | you want the textbook's objects |
| Instructions | `RosettaAgents/`, `Rosetta/PLAYBOOK.md`, `Rosetta/GUIDE.md` | the builder's and the grader's instructions, with the instructor's ten checks | you are about to work here |
| Record | `RosettaRecord/` | the record behind the public summary | you want the summary's support |
| The long way | `LongWay/` | four results built from the ground up, on the library in `../EGPT` | you do not yet trust the short form |
| Teaching surfaces | `RosettaDeck/`, `RosettaShowcase/` | the 18.313x explainer; the checklist page and the second kernel's check | you want the idea in pictures, or to audit |

One rule sorts every file: a package holds only what its gate proves. Work with an
open goal is staged outside the packages and says it is not proved.

`LongWay/` is here on purpose. Trusting that a budget identifies its object is a large first
step, and a reader is entitled to see the same conclusions reached without it. Its own README
says plainly that it is not how these proofs should be built: it works upward from lists, fixes
budgets, and defines objects per proof. Read it for confidence, then read `Rosetta/` for the
method. Do not copy its shape.

A public summary of how two models performed on this method exists:
`Rosetta/ROSETTA_MODEL_PERFORMANCE_REVIEW.md` and `Rosetta/ROSETTA_MODEL_PERFORMANCE_REVIEW_FABLE.md`.

## 5. What is proved, and what is staged

**Proved: the course examples, one call each.**

| Example | Its statements | Each proof |
|---|---|---|
| Napier: two presentations are one object (`RosettaSamples/RosettaSamples/NapierSame.lean`) | `oneObject`, `foldedThenUnfolded`, `unfoldedThenFolded` | `rfl`; `Equiv.apply_symm_apply`; `Equiv.symm_apply_apply` |
| Whole-number RH (`RosettaSamples/RosettaSamples/WholeNumberRH.lean`) | `riemannHypothesisWN_proved : RiemannHypothesisWN`, three members of the source at every total | `Source.Law.membersHold` |
| Planck (`RosettaSamples/RosettaSamples/Planck.lean`) | `textbookStone`, `blackbodyStationStone`: the two lexicons' stones | `{}`. Its textbook lines are listed as owed, not produced (`RosettaSamples/OWED.txt`) |

These three step kinds are the whole method: a definitional identity (`rfl`), an inverse law of
an existing `Equiv`, and an inherited contract read from the source.

**Staged, not proved.** One thing staged is in this tree.

- The satisfiability table: `Rosetta/Rosetta/Foundation/Table.lean` (a table of a space, the
  things it holds beside the things it leaves) and the sample
  `RosettaSamples/RosettaSamples/Satisfiability.lean` on it. STAGED, not a proof of the
  satisfiability statement: its statements hold of every space and read no member of the source
  (each file's header, "WHAT THIS … IS AND IS NOT"). The foundation file was added on the author's
  approval beforehand; no member's proof calls it and it serves one sample, so it is a zero in
  its own right and stays staged. Next step, not done and paused: tie the
  table to `Rosetta/Rosetta/Foundation/Dimensions.lean::Tables` at `C * t` folds.
- RHFold, an exercise on the correspondence with Mathlib's `RiemannHypothesis`, is held on a
  branch pending revision.

**Not compiled.** Mathlib's `RiemannHypothesis` is not compiled in these packages.
`RiemannHypothesisWN` is a different statement. The command
`git grep -nw RiemannHypothesis -- Lean/AIM/Rosetta/Rosetta Lean/AIM/RosettaSamples/RosettaSamples Lean/AIM/RosettaBridge`
prints two lines, both in `RosettaBridge/acceptance.lean`: its list of the names that stop the
bridge's acceptance when a statement or a proof the tie reaches uses one.

**The state of the base.** The EGPT core (`../EGPT`) has had an interim clean-up of agentically
introduced drift. It precedes a re-implementation of all the capstones on the Rosetta base
(`../README.md` holds the counts).

## 6. Working here

The grader's file states each of these as a rule with its penalty; this is the short form.

1. **Start from the total.** Name the budget and the members of the source your law reads.
   Write the statement once, at the top. An induction, a base case or a table belongs in
   `Foundation/` and nowhere else.
2. **Use the lexicon and add nothing to it.** If a statement will not print in the existing
   words, the statement is wrong, not the vocabulary.
3. **Never test or factor a number.** Counts come from the multichoose row.
4. **One owner per fact.** Before you define or compute anything, find where it already is and
   call it.
5. **A sentence that something is missing or unproven carries the command that shows it.**
   Prefer producing the thing to reporting it.
6. **A check counts only after it has been watched to fail** on a deliberately wrong input.
7. **Work is graded by a separate strict reader**, and "it compiles" is not "it is done": Lean
   accepts a theorem whose statement ignores its own argument.
8. **The intended form of a law is about thirty lines.** Work that is growing has left the
   method.

Take `RosettaAgents/rosetta-identity-builder.md` as your working instructions and
`RosettaAgents/rosetta-grader.md` as the standard, and answer the instructor's ten checks in the
grader's file before you hand anything back.

### Reading the whole-number statement


A flip address identifies a prime class and one of the prime factors on that prime class
(`Rosetta/Rosetta/Foundation/Boxes.lean::rowAddresses`). At a total of `2^t`, the counts
on the prime classes sum to the total
(`Rosetta/Rosetta/Interface.lean::Source.Interface.primeFactorsPerClass_units`).
Each prime class has index `i` and weight equal to the number of prime factors on it
(`Rosetta/Rosetta/Foundation/Board.lean::ofRow`). The covariance pairs `i` with the
total's binary tree depth minus `i`
(`Rosetta/Rosetta/Interface.lean::Source.Interface.primeClassAndFactorCovariance`).
The algebra applies to every board
(`Rosetta/Rosetta/Foundation/Board.lean::covariance_is_minus_variance`).

## 7. Where to read it: the published work and the papers behind it

Every link below is to the public repository `DeSciX/EGPT`, where this tree is published under
`08_LEAN/AIM/`. In this table "long way" means the first proof, built from the ground up in
`LongWay/`, and "Rosetta" means the same statement read once from the source.

| What | Link | What it is | The paper that motivated the proof |
|---|---|---|---|
| The 18.313x explainer | [RosettaDeck/index.html](https://github.com/DeSciX/EGPT/blob/main/08_LEAN/AIM/RosettaDeck/index.html) ([folder](https://github.com/DeSciX/EGPT/blob/main/08_LEAN/AIM/RosettaDeck), [build notes](https://github.com/DeSciX/EGPT/blob/main/08_LEAN/AIM/RosettaDeck/README.md)) | An interactive explainer. The folder holds the built page of the 18.313x explainer, a static site: serve it over http from any web host or subpath. The folder's README has the build notes. | Rota's manuscript and the addendum (the last row but one) |
| Whole-number RH under Rosetta | [RosettaSamples/WholeNumberRH.lean](https://github.com/DeSciX/EGPT/blob/main/08_LEAN/AIM/RosettaSamples/RosettaSamples/WholeNumberRH.lean), read with [Rosetta/Interface.lean](https://github.com/DeSciX/EGPT/blob/main/08_LEAN/AIM/Rosetta/Rosetta/Interface.lean) | `RiemannHypothesisWN` as three members of the source read at one total: the one rate of information, the distribution of the prime factors over the prime classes (the multichoose's row, which sums to the total), and the covariance of the prime class index with its complement in the total's binary tree depth. The proof is one call, `Source.Law.membersHold`. It is not Mathlib's `RiemannHypothesis`. | The addendum to Rota's manuscript |
| Long way 1: the whole-number statement | [RH/WholeNumberRH.lean](https://github.com/DeSciX/EGPT/blob/main/08_LEAN/AIM/LongWay/LongWay/RH/WholeNumberRH.lean) | The same name proved number by number: a count and its record of primes in bijection, then covariance equal to minus variance on the board of `t` levels, for every cost that adds on products. | [An Addendum on Entropy and the Zeta Function](https://github.com/DeSciX/EGPT/blob/main/04_ROTA/manuscript_1992/My%20Posthumous%20Addendum/Rota_RH_Proof_Book_Addendum.pdf) ([markdown](https://github.com/DeSciX/EGPT/blob/main/04_ROTA/manuscript_1992/My%20Posthumous%20Addendum/Rota_RH_Proof_Book_Addendum.md)): the author's addendum to Rota's 1992 probability manuscript, which reads the Riemann Hypothesis from the entropy properties and the fair coin and brings in Shannon's coding theorem as a theorem about counting. The author cites it as the source for the equivalence of RH with Rota's Entropy Theorem, and of that theorem with Shannon's coding theorem, on the strong form of bijection of section 2. Rota's theorem itself: [the original proof](https://github.com/DeSciX/EGPT/blob/main/04_ROTA/entropy_theorem/Rota_Entropy_Theorem_Original_Proof.pdf). |
| Long way 2: Planck's law to the fluid law | [Fluid/ThermalJoin.lean](https://github.com/DeSciX/EGPT/blob/main/08_LEAN/AIM/LongWay/LongWay/Fluid/ThermalJoin.lean), [Fluid/PlanckLaw.lean](https://github.com/DeSciX/EGPT/blob/main/08_LEAN/AIM/LongWay/LongWay/Fluid/PlanckLaw.lean), [Fluid/LatticeEquation.lean](https://github.com/DeSciX/EGPT/blob/main/08_LEAN/AIM/LongWay/LongWay/Fluid/LatticeEquation.lean), [Fluid/Channels.lean](https://github.com/DeSciX/EGPT/blob/main/08_LEAN/AIM/LongWay/LongWay/Fluid/Channels.lean) | Planck's law on a finite cavity as an identity of counts, one quantum at a time, then the exact difference equations of the grid for momentum and flux. Section 7 says how the first led to the second. Under Rosetta so far: [RosettaSamples/Planck.lean](https://github.com/DeSciX/EGPT/blob/main/08_LEAN/AIM/RosettaSamples/RosettaSamples/Planck.lean), with its textbook lines owed. | [Without Attraction, You've Got Nothing](https://github.com/DeSciX/EGPT/blob/main/10_PAPERS/Without_Attraction_There_Is_Nothing/Without_Attraction_There_Is_Nothing.pdf) (December 2024, DOI [10.13140/RG.2.2.36150.61761](https://doi.org/10.13140/RG.2.2.36150.61761)): Planck's law derived by balls into boxes, with no continuum. |
| Long way 3: E = mc² | [Emc2/MassShell.lean](https://github.com/DeSciX/EGPT/blob/main/08_LEAN/AIM/LongWay/LongWay/Emc2/MassShell.lean), [Emc2/RestResponse.lean](https://github.com/DeSciX/EGPT/blob/main/08_LEAN/AIM/LongWay/LongWay/Emc2/RestResponse.lean), [Emc2/WallPush.lean](https://github.com/DeSciX/EGPT/blob/main/08_LEAN/AIM/LongWay/LongWay/Emc2/WallPush.lean) | A tick is a list of hops. The budget squared is the drift squared plus what cancels within; the mass is the one coefficient that fits the response to a push, never named from the target; with it `E = C²·I` at rest and the mass shell in motion. | None. This derivation is new here. |
| Long way 4: the inverse-square law | [Gravity/InverseSquare.lean](https://github.com/DeSciX/EGPT/blob/main/08_LEAN/AIM/LongWay/LongWay/Gravity/InverseSquare.lean) | The coincidences of two populations counted over all arrangements on `A` cells: `A · total = m₁ · m₂ · C(A, m₁) · C(A, m₂)`, and with the window `A = 2r · 2r` the inverse-square form. Nothing pulls: a collision is a coincidence, and it is counted. | [Emergent Inverse-Square Laws from Cellular Automata](https://github.com/DeSciX/EGPT/blob/main/10_PAPERS/GravityPaper/GravityPaper.pdf), Nile Abadir and Essam Abadir: two swarms walking a finite grid under single occupancy, the probability of interaction in the form `m₁m₂/r²`. |
| The long way as a whole | [LongWay/README.md](https://github.com/DeSciX/EGPT/blob/main/08_LEAN/AIM/LongWay/README.md) | The four proofs, their capstones and axioms, and a file-by-file account of why they are not in the intended form. | as above |

## 8. Building

Each package has its own `README.md` with its gate. In short: `Rosetta/tools/build.sh`,
`RosettaSamples/tools/build.sh` and `acceptance.sh`, `RosettaBridge/tools/build.sh` and
`acceptance.sh`, `Rosetta/tools/kernel_check.sh`, and `LongWay/tools/build.sh` with
`LongWay/tools/check_core.sh`. The Lean module names are `Rosetta`,
`RosettaSamples`, `RosettaBridge`, `LongWay`.

The stamp of section 3 is the gate's own two lines, the core gate's output saved to a file `G`
and the kernel check's to a file `K`:
`grep -h '^axiom audit:' G | head -1; grep -h '^KERNEL CHECK OK' K`.

## 9. From Planck's law to the fluid: what the parameter search found

This section is about the long way, and it is the part of it most worth carrying forward.

**The search.** Planck's law came first, as a count on a finite cavity
(`LongWay/Fluid/ThermalJoin.lean::planck_step`, `LongWay/Fluid/PlanckLaw.lean::entropy_step`).
The question after it was which parts of a reading of that cavity depend on the level it is read
at. So the hierarchy was made a parameter: a row of `n = r·m` cells taken as `m` bodies of `r`,
for every `r` and `m`, and the reading split into what is the same at every such cut and what is
not. The search closed in two compiled statements.

- The level law, on any list of lists of equal count: the covariance of the whole is the number of
  bodies times the bodies' covariances added, plus the covariance of the bodies' totals
  (`LongWay/Common/TwoReadings.lean::cov_flatten_equal`).
- On the row, cleared of denominators: `n² − 1 = r²(m² − 1) + (r² − 1)`
  (`LongWay/Fluid/StationScale.lean::level_row`, `level_split`). The first term is level-free.
  The second is a whole number, the row's quantization, and it is carried, not dropped.

**Scale invariance, as an identity.** With the split in hand the units follow by exchange, with
nothing divided: a length scaled by `ℓ` goes with a tick scaled by `ℓ²`, and that pairing keeps
the level-free parts fixed (`LongWay/Fluid/StationScale.lean::length_exchange`,
`tick_exchange`, `spatial_split`, `temporal_split`). Scale invariance here is not an assumption
about a continuum. It is the statement that the law is the part of the reading that the cut
does not move, with the remainder named exactly.

**What that pinned.** It pinned the fluid as the same problem at another scale, not a new one.

- Every reading of the fluid (mass, momentum, flux) is the weight of one record of the same
  station, under a choice of unit weight: weight one gives the count, a hop's component gives
  momentum, a product of two components gives flux
  (`LongWay/FromTheTop/FluidIsStation.lean::reading_eq`, `mass_reading`, `momentum_reading`,
  `flux_reading`).
- The pressure is Planck's covariance at that station
  (`LongWay/FromTheTop/FluidIsStation.lean::pressure_reading`), and the level law is conditional
  additivity (`record_append`).
- So the grid's fluid law, the exact difference equations for momentum and flux
  (`LongWay/Fluid/LatticeEquation.lean::momentum_equation`,
  `LongWay/Fluid/Channels.lean::flux_equation`), is Planck's statement read one level up, from a
  count to a field, with a change of unit weight.
- The pairing of a length `1/L` with a tick `1/L²` is the scaling under which the exact grid
  law, read through assumed real fields, is `2·∂ₜG = −2·∂ₓQ + ∂ₓ²G`
  (`LongWay/Traditional/DifferentialForm.lean::differential_form`; that file is the classical
  dress and its statements print `Classical.choice`).

**What is not claimed.** That file's header says it: no statement that such
fields exist or are smooth, nothing about solutions for all time, and no claim that the per-axis
equation is the textbook Navier–Stokes equation in every term. The response of the stress to a
push has three coefficients on the grid, and it has the Newtonian form exactly when the cubic
one is zero (`LongWay/Fluid/ViscousResponse.lean::newtonian_iff`); that coefficient is carried
as an object.

**The right way, under Rosetta.** The long way reached all of this from the ground up, by
recursion on lists, with its own objects in every file. What the search found says how it is to
be done under Rosetta. That is future work:

1. The fluid is stated once, at the budget, as a `Source.Law` on the members Planck's law
   already reads. Its proof is the one call, `Source.Law.membersHold`. No fluid law is in the
   core or the samples yet:
   `git grep -n -i -E "fluid|navier" -- Lean/AIM/Rosetta/Rosetta Lean/AIM/RosettaSamples/RosettaSamples`
   prints nothing.
2. A field presents two things and no more: its space (a mark on every channel, so one level
   above the row of channels) and its unit weight. The core carries no unit weight yet:
   `git grep -n -i -E "unit weight|unitWeight" -- Lean/AIM/Rosetta/Rosetta` prints nothing.
3. The level-free part and the carried part are then returned by the transport, at every
   level, and are not proved level by level. The split `n² − 1 = r²(m² − 1) + (r² − 1)` is
   what that return has to reproduce, as an identity.
4. The two grid equations and the three coefficients of the stress are read from that one
   statement by the same transport, with the cubic coefficient kept as the exact object it is.
5. The differential form stays what it is in the long way: a reading in the classical dress,
   after the identity, never the statement.
