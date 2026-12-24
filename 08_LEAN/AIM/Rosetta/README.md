# Rosetta

The framework: the source (`Rosetta/Interface.lean::Source.Interface`), the fold
(`Rosetta/Foundation/Ladder.lean::Space.toSegment`), the stone
(`Rosetta/RosettaStone.lean::RosettaStone`) and a law declared by its constructions
(`Rosetta/Built.lean::Built`).

Read `PLAYBOOK.md` (the Champollion method) before writing a law, and `GUIDE.md` before touching
the library.

## For a CS student: identify, inherit, translate

Start with the entropy budget. A stone at dimensions `C` and folds `t` extends
`Source (C * t)`; its total is `2 ^ (C * t)`
(`Rosetta/RosettaStone.lean::RosettaStone`, `Rosetta/Source.lean::Source`).
Identify what your words describe, bind that construction to the budget, and reuse its
established properties. A different vocabulary changes the presentation of the object
(`Rosetta/Script.lean::Script`), not the source implementation
(`Rosetta/Implementation.lean::Source.implementation`).

| Familiar CS idea | Rosetta counterpart | What you supply |
|---|---|---|
| Interface and implementation | `Rosetta/Interface.lean::Source.Interface`, `Rosetta/Implementation.lean::Source.implementation` | Read the contracts before coding |
| Parameterized base type | `Rosetta/Source.lean::Source` | Identify the budget |
| Specialized type | `Rosetta/RosettaStone.lean::RosettaStone` | Bind one script and preserve `C` and `t` |
| Computed properties | `Source.Interface.primeClass`, `Source.Interface.primeFactors` in `Rosetta/Interface.lean` | Read the distribution's length and sum |
| Presentation layer | `Rosetta/Script.lean::Script` | Names for the existing forms |
| Declarative construction | `Rosetta/Built.lean::Built` | Objects made with the existing constructors |
| Reused guarantee | `RosettaStone.holds`, `Source.Law.membersHold` | Call the property you need |

This is OO-style reuse expressed through structures and types. `Source` and `RosettaStone`
are propositions without additional instance data; constructing a stone needs no new evidence
or stored simulation (`Rosetta/Source.lean::Source`,
`Rosetta/RosettaStone.lean::RosettaStone.inDimension`). The syntax `{}` fills that empty
structure. A class binding a script specializes the type; it does not override the source's
behavior (`Rosetta/RosettaStone.lean::RosettaStone`).

### One distribution owns its readings

`Source.Interface.primeFactorsPerClass` is the distribution. Its length is `primeClass`, its
sum is `primeFactors`, and `primeClassAndFactorCovariance` uses the same list
(`Rosetta/Interface.lean::Source.Interface`, `Source.Interface.primeClass`,
`Source.Interface.primeFactors`). Do not maintain independent copies of those quantities.
At `y` folds, the address determines the prime class and the place in that prime class.
Together they recover the address (`Rosetta/Foundation/Boxes.lean::rowAddresses`).
The sum is the total (`Rosetta/Interface.lean::Source.Interface.primeFactorsPerClass_units`).
Read that equality in a ring with `Rosetta/Foundation/Board.lean::units_ofRow`.

The weight is the number of prime factors on the prime class. The reading is its index
(`Rosetta/Foundation/Board.lean::ofRow`). Its complement is taken against `binaryTreeDepth N`
(`Rosetta/Interface.lean::Source.Interface.primeClassAndFactorCovariance`).
The general check of contract ownership is `Rosetta/Conformance.lean::conformance`.
`Rosetta/RowCheck.lean::checkRowBoard` checks indexing and `Rosetta/RowCheck.lean::checkRowCall`
checks the direct proof heads of all contract fields in
`Rosetta/Implementation.lean::Source.implementation`.

### Three proof endings, three jobs

| Job | Use | What Lean checks |
|---|---|---|
| Two definitions describe the same construction | `rfl` | The two sides are definitionally equal after unfolding |
| Translate there and back | `Equiv.apply_symm_apply` or `Equiv.symm_apply_apply` | The supplied inverse maps return the original input |
| Reuse a property of the source | `RosettaStone.holds` or `Source.Law.membersHold` | The inherited contract at the required budget |

For the inverse identities see `Rosetta/Foundation/Basics.lean::Equiv.apply_symm_apply` and
`Rosetta/Foundation/Basics.lean::Equiv.symm_apply_apply`. For inheritance see
`Rosetta/RosettaStone.lean::RosettaStone.holds` and `Rosetta/Law.lean::Source.Law.membersHold`.

A short application proof reuses work already proved in the foundation. `rfl` checks
**definitional identity**. An identification with an outside definition requires the
correspondence to be stated and proved; giving a script a familiar name alone changes its
text (`Rosetta/Script.lean::Script.text`).

Global contracts `onlyOneEquiv` and `infoTransportIsIdentity` take no budget argument.
Budget-dependent contracts read the actual source budget
(`Rosetta/Source.lean::Source.Member.stmt`, `Source.Member.holds`). For example, the global
call is `Source.Member.holds .onlyOneEquiv`; introducing an unused budget does not strengthen it.

### Before writing a new proof

1. Write the target statement and the lexicon. Name the existing construction behind every word.
2. Bind one script and the actual budget with `RosettaStone`; use `Built` when describing joins.
3. Find the existing owner of the required property. Choose one of the three proof endings above.
4. Read the call's statement with `type_of%` where the API calls for it; avoid copying its type.
5. Run the package gate and its negative controls. Report the exact statement and evidence.

These are the application steps in `PLAYBOOK.md`, "Form the stone; write no other code".
For agent-assisted work use the agent file `Lean/AIM/RosettaAgents/rosetta-identity-builder.md`.
Numerical examples illustrate an object; the general proof comes from the declarations above.

## What it stands on

| Statement | Command, from this folder |
|---|---|
| The library's files import this package's modules and the modules of the list `ALLOWED` in `tools/import_gate.py` (the generated folder `web` is left out) | `python3 tools/import_gate.py . --skip web` |
| The count of `require` lines in the package's lakefile | `grep -c require lakefile.lean` |
| The full earlier library is a git tag | `git tag -l rosetta-full-2026-12-10` |

## The source: one definition

- The definition of the source is one structure: signatures, each a function of `iidEventsTotal`
  alone, then the contracts (`Rosetta/Interface.lean::Source.Interface`). The structures,
  classes and inductives of the three files of the source:
  `grep -n "^structure\|^class\|^inductive" Rosetta/Interface.lean Rosetta/Implementation.lean Rosetta/Source.lean`.
- It has one implementation (`Rosetta/Implementation.lean::Source.implementation`):
  `grep -rn ": Source.Interface where" Rosetta`.
- An object is the source at a budget of `t` folds, a class with no `where`
  (`Rosetta/Source.lean::Source`): `grep "^class Source" Rosetta/Source.lean`.
- The members are an enumeration; a member's statement at `u` folds is the conjunction of the
  contracts of its name, each `type_of%` of the implementation's contract, and its proof is the
  implementation's (`Rosetta/Source.lean::Source.Member`, `Source.Member.stmt`,
  `Source.Member.holds`). The global members `onlyOneEquiv` and `infoTransportIsIdentity`
  take no budget (`Rosetta/Source.lean::Source.Member.stmt`, `Source.Member.holds`).
- The build stops unless each contract is read by the member of its name
  (`Rosetta/Conformance.lean::conformance`); `sh tools/build.sh` prints its line, which opens
  with `conformance:`.

The members and their contracts (this table is written by `tools/doc_lists.py` from
`Rosetta/Interface.lean` and `Rosetta/Source.lean`, and the gate fails when it differs):

<!-- members:begin -->
| Member | Signature | Contracts |
|---|---|---|
| `iidEventsTotal` | none | `iidEventsTotal` |
| `binaryTreeDepth` | `binaryTreeDepth` | `binaryTreeDepth_spec`, `binaryTreeDepth_ofCost` |
| `primeFactorsPerClass` | `primeFactorsPerClass` | `primeFactorsPerClass_spec`, `primeFactorsPerClass_units` |
| `primeClassAndFactorCovariance` | none | `primeClassAndFactorCovariance` |
| `entropyInFolds` | `entropyInFolds` | `entropyInFolds_spec` |
| `binaryAddress` | none | `binaryAddress` |
| `infoTransportIsIdentity` | none | `infoTransportIsIdentity` |
| `noShorterCode` | none | `noShorterCode` |
| `onlyOneEquiv` | none | `onlyOneEquiv` |
| `dimensions` | none | `dimensions` |
<!-- members:end -->

The interface, field by field, then the definitions derived on it (written by
`tools/doc_lists.py` from the docstrings of `Rosetta/Interface.lean` and the lines of
`Rosetta/Implementation.lean`, and checked by the gate):

<!-- interface:begin -->
| Name | Kind | Its docstring (`Rosetta/Interface.lean`) | In `Rosetta/Implementation.lean` |
|---|---|---|---|
| `binaryTreeDepth` | signature | the binary tree depth (folds) of `2 ^ y` events: `binaryTreeDepth (2 ^ y) = y` | `Nat.log2 N` |
| `primeFactorsPerClass` | signature | THE DISTRIBUTION, one list: the prime factors on each prime class, in the classes' order | `multichooseRow (Nat.log2 N)` |
| `entropyInFolds` | signature | the folds of a kind of number at the total: the scale of the kind's object there | `((Obj.ofKind k).space (Nat.log2 N)).scale` |
| `binaryTreeDepth_spec` | contract | a total of `2 ^ y` events has binary tree depth `y` folds | `Entropy.log2_two_pow'` |
| `binaryTreeDepth_ofCost` | contract | MANDATE, ONE RATE: a cost that adds when counts multiply reads the total of `2 ^ y` as the total's `binaryTreeDepth` times its reading of one flip | `Entropy.cost_two_pow_log2 c add y` |
| `primeFactorsPerClass_spec` | contract | MANDATE, THE MULTICHOOSE: THE DISTRIBUTION IS THE MULTICHOOSE'S ROW. On a total of `2 ^ y` events the list is the row of the multichoose at `y` (`Foundation/Basics.lean::multichooseRow`) | `Entropy.multichooseRow_log2` |
| `primeFactorsPerClass_units` | contract | The sum of the distribution at a total of `2 ^ y` is that total (`Foundation/Boxes.lean::rowTotal`). | `Entropy.multichooseRow_units` |
| `primeClassAndFactorCovariance` | contract | MANDATE, STRICT CONSERVATION: on the distribution of the total, the entry at position b weighs b against the remaining binary tree depth. The covariance is minus the variance, cleared of denominators (`Foundation/Board.lean::ofRow`). | `Board.covariance_is_minus_variance (Nat.log2 N : R) _` |
| `entropyInFolds_spec` | contract | THE FOLDS OF THE KINDS, FROM THE FOLDS OF THE COUNTS, at a total of `2 ^ y`. The counts' folds are the total's `binaryTreeDepth`. A signed count has one fold more; a ratio is a signed count twice; a level-one stream has a fold at every count; the top form is a count beside a stream | `scaleOfKind (Nat.log2 (2 ^ y))` |
| `binaryAddress` | contract | UNARY TO BINARY: the events of a total of `2 ^ y` are the binary names of `y` places, one for one | `marksSegment_nonempty` |
| `infoTransportIsIdentity` | contract | SAME ENTROPY, SAME CELLS: two spaces of the same folds correspond, each thing at its own cell of the row | `Space.infoTransportIsIdentity` |
| `iidEventsTotal` | contract | THE TOTAL IS `2 ^ y` THINGS: the addresses of depth `y` number `2 ^ y` | `ShortestCode.allAddr_length` |
| `noShorterCode` | contract | MANDATE, NO SHORTER CODE: THE TOTAL IS THE SHORTEST CODE. No one-to-one coding of the total's `2 ^ y` things into tapes shorter than `y` exists | `ShortestCode.no_shorter_code` |
| `onlyOneEquiv` | contract | MANDATE, ONE CONSTRUCTION, THE STRONG FORM: a map of every row to itself that sends each half to the matching half, with the same carry, at every fold, moves no cell | `Space.onlyEquivRespectingFolds` |
| `dimensions` | contract | THE CENTRAL LIMIT, EXACT: `C` totals of `y` folds joined, parted by total weight, are the boxes of the board of `C * y` folds, and the total is the rows' weights added | `Dimensions.central_limit` |
| `Source.Interface.primeClass` | derived definition | **HOW MANY PRIME CLASSES** the total has: the length of the distribution's list. It has no contract of its own | |
| `Source.Interface.primeFactors` | derived definition | **HOW MANY PRIME FACTORS** the total has: the sum of the distribution's list. `Source.Interface.primeFactorsPerClass_units` fixes that sum at every total of the form `2 ^ y`. | |
<!-- interface:end -->

The distribution is ONE LIST, the signature `primeFactorsPerClass`. The two derived definitions
read that list (its length, its sum), and the board of the contract
`primeClassAndFactorCovariance` is built from it
(`Rosetta/Interface.lean::Source.Interface.primeClass`, `Source.Interface.primeFactors`, and the
`let board` of the contract).

## The mandates

The mandates are the contracts of `Rosetta/Interface.lean::Source.Interface` whose docstring
opens with the word MANDATE. `GUIDE.md`, "What is a mandate, what is a defect, what is work",
lists them from the Lean. The lemma that proves each is in the last column of the interface's
table above, and each is read on a stone by `Rosetta/RosettaStone.lean::RosettaStone.holds`.

## Files

Written by `tools/doc_lists.py` from each file's header; the header check holds each header to
what its file declares (`python3 tools/header_list.py .`). What to call for each task is the
table of `GUIDE.md`, "What to call".

<!-- files:begin -->
| File | Declares |
|---|---|
| `Rosetta/Built.lean` | `Built`, `name`, `part`, `shape`, `familyShape`, `dimShape`, `form` |
| `Rosetta/Conformance.lean` | `conformance` |
| `Rosetta/FormCheck.lean` | `texReads`, `texRefers`, `formCheck` |
| `Rosetta/Forms.lean` | `Forms`, `Stone.forms`, `Built.forms` |
| `Rosetta/Foundation/Basics.lean` | `Equiv`, `refl`, `symm`, `trans`, `symm_apply_apply`, `apply_symm_apply`, `injective`, `prodCongr`, `sumCongr`, `prodComm`, `boolProdEquivSum`, `finCongr`, `finSumFinEquiv`, `finSuccProd`, `finProdFinEquiv`, `partCongr`, `partOfProd`, `sigmaCongrRight`, `sigmaFibre`, `sigma_eq`, `sigmaCongrLeft`, `sigmaCons`, `consEquiv`, `PNat`, `eq`, `mul_one`, `pow_zero`, `pow_succ`, `multichoose`, `multichooseRow`, `sigmaUnit`, `together`, `together_map` |
| `Rosetta/Foundation/Board.lean` | `units`, `factors`, `factorsSq`, `classes`, `factorsClasses`, `classes_eq`, `factorsClasses_eq`, `covariance_is_minus_variance`, `ofRow`, `units_ofRow` |
| `Rosetta/Foundation/Boxes.lean` | `heads`, `heads_map`, `Heads`, `headList`, `box`, `box_headList`, `headsRow`, `Box`, `box_le`, `weight`, `byWeight`, `zeroBox`, `splitBox`, `rowBox`, `rowAddresses`, `rowTotal` |
| `Rosetta/Foundation/Dimensions.lean` | `tableRows`, `headsByRow`, `box_table`, `Tables`, `total`, `joined`, `joined_keeps`, `total_sum`, `central_limit` |
| `Rosetta/Foundation/Entropy.lean` | `log2_squeeze`, `log2_two_pow'`, `multichooseRow_log2`, `cost_one_mon`, `cost_pow_mon`, `cost_two_pow_log2`, `multichooseRow_units` |
| `Rosetta/Foundation/Ladder.lean` | `Segment`, `twoSegments`, `prodSegment`, `emptyArrow`, `marksSegment`, `marksSegment_nonempty`, `halveSegment`, `powSegment`, `Space`, `scale`, `Carrier`, `arrowRight`, `arrowLeft`, `arrowCurry`, `toSegment`, `sameEntropyEquiv`, `infoTransportIsIdentity`, `onlyEquivRespectingFolds` |
| `Rosetta/Foundation/Objects.lean` | `NumberKind`, `Obj`, `Family`, `Dim`, `Obj.space`, `Family.space`, `Dim.over`, `Obj.budget`, `Obj.ofKind`, `scaleOfKind` |
| `Rosetta/Foundation/Part.lean` | `listRow`, `Cells.overFin`, `Cells.overFin_length` |
| `Rosetta/Foundation/Ring.lean` | `AddCommMonoid`, `AddCancelCommMonoid`, `add_assoc`, `add_comm`, `zero_add`, `add_zero`, `add_left_comm`, `nsmul`, `zero_nsmul`, `succ_nsmul`, `add_left_cancel`, `add_right_cancel`, `CommSemiring`, `CommRing`, `mul_add`, `mul_one`, `mul_zero`, `add_mul`, `mul_left_comm`, `ofNat_add`, `ofNat_mul`, `Mon`, `Poly`, `monDenote`, `monInsert`, `monDenote_insert`, `monMul`, `monDenote_mul`, `monLt`, `polyDenote`, `polyInsert`, `polyDenote_insert`, `polyAddTerm`, `polyDenote_addTerm`, `polyAdd`, `polyDenote_add`, `polyMulTerm`, `polyDenote_mulTerm`, `polyMul`, `polyDenote_mul`, `polyPow`, `polyDenote_pow`, `RExpr`, `denoteS`, `normS`, `denote_normS`, `eq_of_normS`, `normR`, `denoteR` |
| `Rosetta/Foundation/RingNormal.lean` | `sub_add_cancel`, `denote_normR`, `eq_of_normR` |
| `Rosetta/Foundation/RingStep.lean` | `RExpr.toExpr`, `RExpr.toSrc`, `leafIndex`, `reify`, `proveEq` |
| `Rosetta/Foundation/Rows.lean` | `fin_le`, `fin_count`, `Cells`, `Cells.over`, `Cells.over_length` |
| `Rosetta/Foundation/ShortestCode.lean` | `Addr`, `allAddr`, `allAddr_length`, `mem_allAddr`, `allAddr_nodup`, `shorter`, `mem_shorter`, `shorter_count`, `take_out`, `nodup_length_le`, `nodup_map_on`, `no_shorter_code` |
| `Rosetta/Foundation/Table.lean` | `Held`, `Left`, `heldOrLeft`, `left_empty_iff` |
| `Rosetta/Implementation.lean` | `Source.implementation` |
| `Rosetta/Interface.lean` | `Source.Interface`, `primeClass`, `primeFactors` |
| `Rosetta/InterfaceNames.lean` | `memberOfContract`, `derivedOn` |
| `Rosetta/Law.lean` | `Source.Law`, `MembersStmt`, `membersHold` |
| `Rosetta/RosettaStone.lean` | `RosettaStone`, `holds`, `inDimension`, `RosettaStone.dimensions` |
| `Rosetta/RowCheck.lean` | `checkRowCall`, `checkRowBoard` |
| `Rosetta/Script.lean` | `Said`, `Script`, `text`, `isTyped`, `owed`, `say`, `translate` |
| `Rosetta/Source.lean` | `Source`, `Source.Member`, `stmt`, `holds` |
| `Rosetta/Stone.lean` | `Term`, `Slot`, `form` |
| `Rosetta/TermCheck.lean` | `termCheck` |
| `Rosetta/Text.lean` | `Alloc`, `Alloc.count`, `Tex`, `render`, `isForm`, `owes` |
<!-- files:end -->

## The gate

`sh tools/build.sh`. Its steps, written by `tools/doc_lists.py` from the lines `# STEP:` of
`tools/build.sh`:

<!-- gate:begin -->
1. the import gate, with the layers
2. the header check (`tools/header_list.py`): every file's header lists what the file declares
3. the documents' lists (`tools/doc_lists.py`): each block of the three documents is what the Lean and the tools say
4. the member-use check (`tools/member_use.py`)
5. the build (`lake build`), with the count of its output's lines that hold the word sorry
6. the level scan of the compiled constants (`tools/level_scan.py`, which runs `levelscan.lean` by `tools/check.sh` and compares with `LEVELS.json`)
7. the axiom audit of every constant of the package's modules (`axioms.lean`, by `tools/check.sh`; `read.lean` says which constants)
8. the lines of the conformance check, the term check and the form check, from the build's output; the documents' reading of each member's contracts is held to the conformance check's (`tools/doc_lists.py --conformance`)
9. the controls of the checks, each with its twin (`tools/controls.sh`, `controls/`)
10. the web copy (`web/`, `tools/gen_web.py`): current, importing Rosetta's own modules, built, audited
<!-- gate:end -->

Proved means this exits 0 and you ran it. `sh tools/kernel_check.sh` rechecks the exported proof
terms in an independent checker; the declaration it exports by itself and the theorem its
control falsifies are its second and third arguments (`tools/kernel_check.sh`, the lines `LAW=`
and `THM=`).

The checks a package of laws needs are tools that take the package, its laws and its scripts as
arguments: `tools/check.sh` runs `axioms.lean`, `lawcheck.lean`, `levelscan.lean` and `owed.lean`
(the unpaid list: typed texts, owed constants and slots with no name) on a package, with the
reader `read.lean` written in front of each (the header of `read.lean` says which constants a
check reads); `tools/import_gate.py` and `tools/member_use.py` take the package's folder, and so
does `tools/level_scan.py`, which runs `levelscan.lean` on the compiled package and compares its
print with the package's `LEVELS.json` (the package's root module is
`tools/package.py::root_module`'s). The clauses of the law
check, written by `tools/doc_lists.py` from the header of `lawcheck.lean`:

<!-- lawcheck:begin -->
| Clause | The check stops when |
|---|---|
| TYPED | a name given is not declared, or is neither a `Source.Law` written by its field nor a `Built` |
| NAMESPACE | a constant read stands in a namespace of the framework (`Rosetta.`) |
| CLASS | an inductive type read (a structure is one) whose own type or a constructor's type names a source is not a class of stones |
| NAMES | any other constant read (a definition, an axiom, an opaque constant, a theorem) names a source in its type, or, when it is no theorem, in its value, other than in these two places: a binder of a theorem or of an instance; a conclusion that is what holds a source, applied to arguments that name none |
| FORMS | a constant read names the constructor of `Rosetta.Forms`; or a constant read whose type is `Rosetta.Forms` once its definitions are unfolded is neither `Rosetta.Stone.forms` nor written by `Rosetta.Built.forms` |
<!-- lawcheck:end -->
