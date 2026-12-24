# Rosetta: the playbook

How a law is approached here, before any Lean is written. The guide says how to work in the
library; this says how to think about a problem.

## The Champollion method

Champollion read the hieroglyphs by setting a language that was cryptic but known (Coptic) beside
the root that looked like mystery (the pharaohs' signs), finding them one language, and writing the
translation in a modern one (French). A law is approached here the same way.

| | The root | Known, but cryptic | The modern language |
|---|---|---|---|
| Champollion | the pharaohs' signs (hieroglyphs) | Coptic | French |
| The stone's scripts | information theory, unary | number theory, binary | a book's formulas |
| The library | `Source.Interface` | `Source.Interface` | a `Script`, printed by `Script.say` |

The first two scripts are the source's own members (`Interface.lean::Source.Interface`). THE
BILINGUAL LINE between them is the member `primeClassAndFactorCovariance`, on the distribution
the total fixes: one list, the multichoose's row (the contract `primeFactorsPerClass_spec`). The
third script is what a formatter's author writes.

**Start from the known translations: the lexicon.** Before a law's first word is declared, the
translations already known on the source are set down, and later sentences use these words. One
word for one object. The stone's terms are names of the source's interface
(`Stone.lean::Stone.Term`, held by `TermCheck.lean::termCheck`), and its slots are the stone's
own names (`Stone.lean::Stone.Slot`). A lexicon is a column of words beside them, held in its
own `Script` (`Script.lean::Script`). The stone's terms and slots (this table is written by
`tools/doc_lists.py` from the Lean, and the gate fails when it differs):

<!-- stone:begin -->
| The stone's name | Its docstring (`Rosetta/Stone.lean`) |
|---|---|
| `iidEventsTotal` (a term) | the total, in units: the flip's two values to the stone's folds |
| `binaryTreeDepth` (a term) | the total in flips: the stone's folds times the depth-cost of one flip |
| `primeFactors` (a term) | the total's prime factors: the sum, over its prime classes, of the factors on each class |
| `binaryTreeDepthOf` (a slot) | the additive cost of a count: the cost the member `binaryTreeDepth` is generic in |
| `sumOver` (a slot) | the sum over the total's prime classes |
| `primeFactorsPerClass` (a slot) | the factors on a class: an entry of the source's list of that name |
<!-- stone:end -->

A script gives a word to each term and a name to each slot (`Script.lean::Script`, its fields
`symbol` and `slot`). The stone's input `C`, the
dimensions, is read by `RosettaStone.lean::RosettaStone.dimensions` (the member `dimensions` at
`t` folds, at `C`); a member of the source is read on the stone by
`RosettaStone.lean::RosettaStone.holds`.

**Form the stone; write no other code.** A law is a `RosettaStone` (`RosettaStone.lean::RosettaStone`), and the work is
these five steps.

1. **One budget.** Name the dimensions `C` and the folds `t`: the stone is the source at
   `C * t` folds (`RosettaStone.lean::RosettaStone`). Both are in the stone's type, and a stone is that
   budget. A text, an object and a member are read at that one budget: a script's text at
   `script.say (C * t)`, a built law's object at `(B.obj w).space (C * t)`, a member by
   `RosettaStone.holds`. If you cannot name the budget, you are not ready to state anything.
2. **Align each word of your lexicon to a term of the stone, and let the stone do the work.** The
   total sets the prime classes and the prime factors on them: one list, the multichoose's row
   (the contract `primeFactorsPerClass_spec`). The stone names what it holds, once
   (`Stone.lean::Stone.Term`), with its form for each term (`Forms.lean::Stone.forms`). A
   lexicon is a `Script` of the stone's forms, a word for each term. A regrouping of the budget for one prime at a time, a
   list of one count's own primes, or any analysis that sets one part against another, is the
   ground-up form and is not written. If the stone lacks a term, the missing thing is a member of
   the source: list it in your law (`Source.Law`, the field `members`). A law whose objects are
   the budget folded is declared by its constructions (`Built.lean::Built`): each object from
   the flip by the join (`Foundation/Objects.lean::Obj.join`).
3. **A script is a vocabulary; say how each word is said.** A script gives a symbol for every
   word and a name for every slot, and for each word it says one of the cases of
   `Script.lean::Said` (`GUIDE.md`, "The cases", lists them). A typed text (the case
   `Script.lean::Said.typed`) is a text whose form you have not found yet: go back to step 2.
   **Allocate every constant.** A numeral is an allocation from the stone's inputs (`Text.lean::Alloc`), never
   a literal. A constant you cannot allocate is written as owed (`Tex.owed`) and listed.
4. **Prove nothing twice.** A member of the source holds on the stone by `RosettaStone.holds`;
   a law's listed members hold by `Source.Law.membersHold`. A proof written for the stone
   itself is the ground-up form.
5. **Publish in a modern language.** A second script on the same terms, with its class at the same
   dimensions and folds, labels them in plain words, and `Script.translate` gives the two texts
   for one word.

**What refuses a ground-up line.** Each row is a control that `tools/controls.sh` runs, with
its twin, in `sh tools/build.sh`: a line, the check that meets it, and the words the check stops
with. This table is written by `tools/doc_lists.py` from the controls.

<!-- controls:begin -->
| A line | The check that meets it | It stops with | The control |
|---|---|---|---|
| forms held in a pair and assumed by an axiom in a namespace that is not the package's | the axiom audit (`axioms.lean`), after the law check (`lawcheck.lean`) has read the same file and passed | AXIOM Other.pair: [Other.pair] | `controls/axioms_pair_other_namespace.lean` |
| forms held in a pair and assumed by an axiom whose name has a component that opens with `_` | the axiom audit (`axioms.lean`), after the law check (`lawcheck.lean`) has read the same file and passed | AXIOM Ctl._h.pair: [Ctl._h.pair] | `controls/axioms_pair_underscore.lean` |
| a theorem in a namespace that is not the package's, proved by `sorry` | the axiom audit (`axioms.lean`), after the law check (`lawcheck.lean`) has read the same file and passed | AXIOM Other.claim: [sorryAx] | `controls/axioms_sorry_other_namespace.lean` |
| a budget supplied to the global onlyOneEquiv contract | the Lean type checker, budgetless `Source.Member.stmt` | Function expected | `controls/budgetless_member.lean` |
| a member of the source with the name of no contract of the interface | the conformance check (`Rosetta/Conformance.lean::conformance`), clause NO CONTRACT | conformance NO CONTRACT: the member Ctl.M.z has the name of no contract of Ctl.I | `controls/conformance_no_contract.lean` |
| a contract of the interface with the name of no member | the conformance check (`Rosetta/Conformance.lean::conformance`), clause NO MEMBER | conformance NO MEMBER: the contract c of Ctl.I is read by no member of Ctl.M | `controls/conformance_no_member.lean` |
| a member whose proof leaves out a contract of its name | the conformance check (`Rosetta/Conformance.lean::conformance`), clause NOT READ | conformance NOT READ: the contract a_more of Ctl.I is not read by its member Ctl.M.a | `controls/conformance_not_read.lean` |
| a member whose proof reads a contract of another name | the conformance check (`Rosetta/Conformance.lean::conformance`), clause OTHER NAME | conformance OTHER NAME: the member Ctl.M.b reads the contract a_spec | `controls/conformance_other_name.lean` |
| a term's form that is the bare term, where the term's name has a contract that is an equation | the form check (`Rosetta/FormCheck.lean::formCheck`), clause BARE | form check BARE: the form of the term Ctl.T.a is the term itself, and the name a has an equation to read in Ctl.I | `controls/formcheck_bare.lean` |
| a term's form whose left side is the term's reference times the flip | the form check (`Rosetta/FormCheck.lean::formCheck`), clause OWN NAME | form check OWN NAME: the form of the term Ctl.T.d is neither the term itself nor an equation whose left side is the reference to that term and nothing else | `controls/formcheck_left_side.lean` |
| a slot of the forms with no reading in the table the check is given | the form check (`Rosetta/FormCheck.lean::formCheck`), clause NO READING | form check NO READING: no reading is given for the slot Ctl.S.costOf | `controls/formcheck_no_reading.lean` |
| a term's form that is an equation with another term on its left | the form check (`Rosetta/FormCheck.lean::formCheck`), clause OWN NAME | form check OWN NAME: the form of the term Ctl.T.d is neither the term itself nor an equation whose left side is the reference to that term and nothing else | `controls/formcheck_own_name.lean` |
| a term's form with the term itself on its right side | the form check (`Rosetta/FormCheck.lean::formCheck`), clause OWN REFERENCE | form check OWN REFERENCE: the right side of the form of the term Ctl.T.a refers to the term itself | `controls/formcheck_own_reference.lean` |
| a term's form whose right side is other than the term's derived definition | the form check (`Rosetta/FormCheck.lean::formCheck`), clause READS | form check READS: the right side of the form of Ctl.T.d does not read the body of the derived definition Ctl.I.d | `controls/formcheck_reads.lean` |
| a term's form that says the term is the folds, where no contract of the term's name writes that | the form check (`Rosetta/FormCheck.lean::formCheck`), clause READS | form check READS: the right side of the form of Ctl.T.a reads the right side of no contract of the name a in Ctl.I | `controls/formcheck_reads_folds.lean` |
| a term's form that refers to another word, where the contract writes that word at another total | the form check (`Rosetta/FormCheck.lean::formCheck`), clause READS | form check READS: the right side of the form of Ctl.T.d reads the right side of no contract of the name d in Ctl.I | `controls/formcheck_reads_reference.lean` |
| a term's form that sets a slot the table gives no constant, bare, where the derived definition has the total: `d = sumOver(a(costOf))` | the form check (`Rosetta/FormCheck.lean::formCheck`), clause READS | form check READS: the right side of the form of Ctl.T.d does not read the body of the derived definition Ctl.I.d | `controls/formcheck_reads_slot_bare.lean` |
| a term's form with the cost's slot bare, the flip it is read at gone: `a = folds costOf` | the form check (`Rosetta/FormCheck.lean::formCheck`), clause READS | form check READS: the right side of the form of Ctl.T.a reads the right side of no contract of the name a in Ctl.I | `controls/formcheck_reads_slot_flip.lean` |
| forms a package writes by the structure's fields | the compiler, on the private constructor of `Rosetta/Forms.lean::Forms` | constructor for `Rosetta.Forms` is marked as private | `controls/forms_by_hand.lean` |
| dimensions changed before passing to the parent | the law check (`lawcheck.lean`), clause CLASS | law check CLASS: a type read names a source or a stone and is not a class of stones | `controls/lawcheck_changed_budget.lean` |
| a class derived from the stone, with a field of its own | the law check (`lawcheck.lean`), clause CLASS | law check CLASS: a type read names a source or a stone and is not a class of stones | `controls/lawcheck_class.lean` |
| a stone as an argument of a structure that has a field | the law check (`lawcheck.lean`), clause CLASS | law check CLASS: a type read names a source or a stone and is not a class of stones | `controls/lawcheck_class_argument.lean` |
| a source as an instance argument of a structure that has a field | the law check (`lawcheck.lean`), clause CLASS | law check CLASS: a type read names a source or a stone and is not a class of stones | `controls/lawcheck_class_argument_source.lean` |
| a structure whose one field holds a stone inside a conjunction | the law check (`lawcheck.lean`), clause CLASS | law check CLASS: a type read names a source or a stone and is not a class of stones | `controls/lawcheck_class_conjunction.lean` |
| a structure whose one field is a stone and that does not extend it | the law check (`lawcheck.lean`), clause CLASS | law check CLASS: a type read names a source or a stone and is not a class of stones | `controls/lawcheck_class_holder_field.lean` |
| a structure whose one field is a stone, with a hypothesis as a parameter | the law check (`lawcheck.lean`), clause CLASS | law check CLASS: a type read names a source or a stone and is not a class of stones | `controls/lawcheck_class_holder_parameter.lean` |
| a structure that holds a stone in a field beside another field | the law check (`lawcheck.lean`), clause CLASS | law check CLASS: a type read names a source or a stone and is not a class of stones | `controls/lawcheck_class_holds.lean` |
| an inductive family whose one constructor holds a stone, with a statement as its index | the law check (`lawcheck.lean`), clause CLASS | law check CLASS: a type read names a source or a stone and is not a class of stones | `controls/lawcheck_class_index.lean` |
| an inductive proposition whose constructor holds a stone and another statement | the law check (`lawcheck.lean`), clause CLASS | law check CLASS: a type read names a source or a stone and is not a class of stones | `controls/lawcheck_class_inductive.lean` |
| an inductive proposition with a stone in one constructor and another statement in a second | the law check (`lawcheck.lean`), clause CLASS | law check CLASS: a type read names a source or a stone and is not a class of stones | `controls/lawcheck_class_inductive_cases.lean` |
| a class derived from the stone that takes a hypothesis as a parameter, with the object that brings it | the law check (`lawcheck.lean`), clause CLASS | law check CLASS: a type read names a source or a stone and is not a class of stones | `controls/lawcheck_class_parameter_hypothesis.lean` |
| a class derived from the stone that takes a value type and a stream as parameters, with the object that brings them | the law check (`lawcheck.lean`), clause CLASS | law check CLASS: a type read names a source or a stone and is not a class of stones | `controls/lawcheck_class_parameter_stream.lean` |
| a class derived from a class derived from the stone, with a field of its own | the law check (`lawcheck.lean`), clause CLASS | law check CLASS: a type read names a source or a stone and is not a class of stones | `controls/lawcheck_class_parent.lean` |
| a class derived from the stone and from a second parent that brings a field | the law check (`lawcheck.lean`), clause CLASS | law check CLASS: a type read names a source or a stone and is not a class of stones | `controls/lawcheck_class_second_parent.lean` |
| a structure that extends the source, with a field of its own | the law check (`lawcheck.lean`), clause CLASS | law check CLASS: a type read names a source or a stone and is not a class of stones | `controls/lawcheck_class_source.lean` |
| a class derived from the source that takes a hypothesis as a parameter | the law check (`lawcheck.lean`), clause CLASS | law check CLASS: a type read names a source or a stone and is not a class of stones | `controls/lawcheck_class_source_parameter.lean` |
| a class derived from the stone whose name has a component that opens with `_`, with a field of its own | the law check (`lawcheck.lean`), clause CLASS | law check CLASS: a type read names a source or a stone and is not a class of stones | `controls/lawcheck_class_underscore.lean` |
| forms a package writes by the tactic `constructor` | the law check (`lawcheck.lean`), clause FORMS | law check FORMS: a constant read names the constructor of Rosetta.Forms | `controls/lawcheck_forms.lean` |
| a constant that is neither the stone's forms nor written by `Built.forms`, its type the forms' type behind a definition of the package | the law check (`lawcheck.lean`), clause FORMS | law check FORMS: a constant read of the type Rosetta.Forms is neither Rosetta.Stone.forms nor written by Rosetta.Built.forms | `controls/lawcheck_forms_alias.lean` |
| a constant of the forms' type that is neither the stone's forms nor written by `Built.forms` | the law check (`lawcheck.lean`), clause FORMS | law check FORMS: a constant read of the type Rosetta.Forms is neither Rosetta.Stone.forms nor written by Rosetta.Built.forms | `controls/lawcheck_forms_typed.lean` |
| a definition that takes a stone as an argument (a theorem's binder is free) | the law check (`lawcheck.lean`), clause NAMES | law check NAMES: a constant read names a source or a stone outside a class of stones | `controls/lawcheck_names_argument.lean` |
| a definition of the package whose value is a stone | the law check (`lawcheck.lean`), clause NAMES | law check NAMES: a constant read names a source or a stone outside a class of stones | `controls/lawcheck_names_definition.lean` |
| a definition of the package that sets a stone beside another statement, and the theorem that proves it | the law check (`lawcheck.lean`), clause NAMES | law check NAMES: a constant read names a source or a stone outside a class of stones | `controls/lawcheck_names_definition_conjunction.lean` |
| a theorem whose statement sets a stone beside another statement | the law check (`lawcheck.lean`), clause NAMES | law check NAMES: a constant read names a source or a stone outside a class of stones | `controls/lawcheck_names_theorem_conjunction.lean` |
| a declaration of a package in a namespace of the framework | the law check (`lawcheck.lean`), clause NAMESPACE | law check NAMESPACE: a constant read stands in a namespace of the framework | `controls/lawcheck_namespace.lean` |
| a private declaration of a package in a namespace of the framework | the law check (`lawcheck.lean`), clause NAMESPACE | law check NAMESPACE: a constant read stands in a namespace of the framework | `controls/lawcheck_namespace_private.lean` |
| a declaration of a package in a namespace of the framework, under a component that opens with `_` | the law check (`lawcheck.lean`), clause NAMESPACE | law check NAMESPACE: a constant read stands in a namespace of the framework | `controls/lawcheck_namespace_underscore.lean` |
| a script depending on dimensions | the law check (`lawcheck.lean`), clause CLASS | law check CLASS: a type read names a source or a stone and is not a class of stones | `controls/lawcheck_script_budget.lean` |
| a name given as a law that is neither a `Source.Law` nor a `Built` | the law check (`lawcheck.lean`), clause TYPED | law check TYPED: Ctl.law is neither a `Source.Law` nor a `Built` | `controls/lawcheck_typed.lean` |
| an unchecked false declaration justified only by itself | the law check and axiom audit, shared kernel recheck (`read.lean::RosettaCheck.checkKernel`) | kernel audit CYCLE: | `controls/lawcheck_unchecked_cycle.lean` |
| a declaration inserted without kernel checking, with a body of the wrong type | the law check and axiom audit, shared kernel recheck (`read.lean::RosettaCheck.checkKernel`) | kernel audit TYPE/VALUE: | `controls/lawcheck_unchecked_false.lean` |
| a declaration inserted without kernel checking, with a body of the wrong type | the law check and axiom audit, shared kernel recheck (`read.lean::RosettaCheck.checkKernel`) | kernel audit TYPE/VALUE: | `controls/lawcheck_unchecked_forms.lean` |
| an unchecked theorem justified only by itself | the law check and axiom audit, shared kernel recheck (`read.lean::RosettaCheck.checkKernel`) | kernel audit CYCLE: | `controls/lawcheck_unchecked_theorem_cycle.lean` |
| an unused dimensions parameter | the law check (`lawcheck.lean`), clause CLASS | law check CLASS: a type read names a source or a stone and is not a class of stones | `controls/lawcheck_unused_budget.lean` |
| an indirect proof inside an implementation auxiliary theorem | Rosetta/RowCheck.lean::checkRowCall | row check CALL | `controls/row_aux.lean` |
| read the budget at another total | the Lean type checker on Rosetta/Interface.lean::Source.Interface.primeClassAndFactorCovariance | Type mismatch | `controls/row_budget.lean` |
| composing repeated calls instead of returning one proof | Rosetta/RowCheck.lean::checkRowCall | row check CALL | `controls/row_call.lean` |
| the algebra is rebuilt from two calls to its owner | Rosetta/RowCheck.lean::checkRowCall | row check CALL | `controls/row_covariance_call.lean` |
| read the distribution at another total | the Lean type checker on Rosetta/Interface.lean::Source.Interface.primeClassAndFactorCovariance | Type mismatch | `controls/row_distribution.lean` |
| using the weight again as the class reading | Rosetta/RowCheck.lean::checkRowBoard | row check POSITION | `controls/row_position.lean` |
| read the sum from another budget | the Lean type checker on Rosetta/Interface.lean::Source.Interface.primeFactorsPerClass_units | Application type mismatch | `controls/row_total.lean` |
| a term of the stone with the name of no signature, member or derived definition of the interface | the term check (`Rosetta/TermCheck.lean::termCheck`), clause NO NAME | term check NO NAME: the term Ctl.T.z is the name of no signature, member or derived definition of Ctl.I | `controls/termcheck_no_name.lean` |
| forms a package writes by the tactic `constructor` in a second module, `Other.Made`, whose name is outside the names of the package's modules | the law check (`lawcheck.lean`), clause FORMS | law check FORMS: a constant read names the constructor of Rosetta.Forms | `tools/controls.sh` |
| a theorem proved by `sorry` in a compiled module of the package, `Other.Claim` (the root module given), that imports no module of the framework | the axiom audit (`axioms.lean`) | AXIOM Other.claim: [sorryAx] | `tools/controls.sh` |
| a compiled module of sixteen statements: a variable beside its successor spelled `t + 1`, `1 + t`, `t.succ`, `Nat.succ t`, `t+1`, `succ t`, beside `t + 2`, its double `2 * t` and its predecessor `t - 1`; in a private theorem, a protected one, one in a namespace, a structure's field, a signature past a default value, a match on `n+1`; and an `example`, which it does not read | the level scan (`tools/level_scan.py`, `levelscan.lean`) | level scan: NOT REVIEWED, for each of the fifteen it reads (sixteen declarations listed in all, the field's structure among them; no line for the example) | `tools/controls.sh` |
| a compiled module of four recursions (a proof by the tactic `induction`, a proof by `Nat.rec`, a recursion on a list, a recursion on `n / 2`), with seven statements the scan does not read (`t + one` with `one` a definition, `Nat.succ (id t)`, `t + u`, `t / 2`, `2 ^ t`, `t <<< 1`, a statement over `List.range fuel`) and a module `Ctl.Foundation.Walk` that states `t + 1` | the level scan (`tools/level_scan.py`, `levelscan.lean`) | level scan: NOT REVIEWED, for each of the four recursions (four declarations listed; no line for the seven statements or for the module under Foundation) | `tools/controls.sh` |
| a build log whose line `conformance reads:` gives the contract `binaryTreeDepth_ofCost` to the member `iidEventsTotal` | the documents' lists (`tools/doc_lists.py --conformance`) | doc lists: the members' contracts are not as the conformance check read them | `tools/controls.sh` |
| a law's entry of `MEMBERUSE.json` that lists a member the law leaves out | the member-use check (`tools/member_use.py`) | does not draw Source.Member.noShorterCode | `tools/controls.sh` |
| a law that draws a member its entry of `MEMBERUSE.json` leaves out | the member-use check (`tools/member_use.py`) | draws Source.Member.dimensions, which its entry does not list | `tools/controls.sh` |
<!-- controls:end -->

**What the method rests on: the whole tablet constrains each sign.** Champollion did not impute a
meaning to one sign and build the language up from it. He let the whole text, in a language
already known, constrain every sign at once.

**The mandates.** The contracts of `Interface.lean::Source.Interface` whose docstring opens with
the word MANDATE, proved in `Implementation.lean::Source.implementation`; `GUIDE.md`, "What is a
mandate, what is a defect, what is work", lists them from the Lean. Do not call one a limit of
the work.

## Tells that a build has gone from the ground up

- The words "pair of", "for any", "any two", one thing against another, "at every level", "the
  next", "one more". Write "partition" and "the conditional entropy of its parts" instead.
- A law file of many hundreds of lines; recursion on cells or on a list; a list of cases.
- A count that is a number someone typed; a second count beside the source's.
- A proof about a label; a text called approximate.
- More theorems offered as progress. The question is always: what is the ONE stone, and what does
  each of its texts leave off.
