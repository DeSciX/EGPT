# Rosetta: the working guide

One page. Read it before touching `Lean/AIM/Rosetta`. `PLAYBOOK.md` says how to approach a law (the
Champollion method); this says how to work in the library.

**The library is the framework.** A law is written in another package that requires this one.
`Lean/EGPT` is the long way: carry from it, do not import it.

## The one idea

An object's identity is its entropy: a thing of a space is a cell of the row of the space's
scale (`Foundation/Ladder.lean::Space.toSegment`). Two things of the same entropy are the same
thing in other dress (`Foundation/Ladder.lean::Space.sameEntropyEquiv`; the member
`infoTransportIsIdentity`). A book's formula is such a dress: a label on the source at a budget,
exact when it is produced from the law's form (`Script.lean::Script`, `Said`).

## The source, in one place

`Interface.lean::Source.Interface` is the one definition: signatures, each a function of
`iidEventsTotal` alone, and the contracts. `Implementation.lean::Source.implementation` is the
one implementation. `Source.lean::Source` is an object, the source at a budget of `t` folds;
`Source.lean::Source.Member` is the enumeration of the members. The tables of the members and of
the interface's fields are in `README.md`, written from the Lean. The primes are the total's
own, by one path: the distribution, ONE LIST (the signature `primeFactorsPerClass`; the contract
`primeFactorsPerClass_spec` says the list is the multichoose's row,
`Foundation/Basics.lean::multichooseRow`). How many prime classes is the list's length, and how
many prime factors is its sum (`Interface.lean::Source.Interface.primeClass`,
`Source.Interface.primeFactors`).

The folds of the counts at a total are the signature `binaryTreeDepth`. The folds of each kind are
the signature `entropyInFolds`, and its contract `entropyInFolds_spec` writes the folds of four
kinds from `binaryTreeDepth` (`Interface.lean::Source.Interface`). A kind's space at `t` folds is
its object's space, `(Obj.ofKind k).space t` (`Foundation/Objects.lean::Obj.ofKind`,
`Obj.space`), and its folds are that space's `scale` (`Foundation/Ladder.lean::Space.scale`).
`Segment n` is the packed row of `n` folds (`Foundation/Ladder.lean::Segment`).

## The one fold, and the one join

A space of the ladder is the row of its scale by one Equiv
(`Foundation/Ladder.lean::Space.toSegment`): THE FOLD. From a thing to its cell it unfolds; its
`symm` (`Foundation/Basics.lean::Equiv.symm`), from a cell to the thing, folds. An author's
object is the flip, or THE JOIN of a family of objects (`Foundation/Objects.lean::Obj`); its
space at a budget is computed by the ladder's joins (`Foundation/Objects.lean::Obj.space`).

## The cases

The cases of the types an author meets, written by `tools/doc_lists.py` from each constructor's
docstring (the gate fails when this table differs from the Lean):

<!-- cases:begin -->
| Type | Case | Its docstring |
|---|---|---|
| `Rosetta/Foundation/Objects.lean::Obj` | `flip` | one flip: the row of one fold |
| `Rosetta/Foundation/Objects.lean::Obj` | `join` | THE JOIN of a family of objects |
| `Rosetta/Foundation/Objects.lean::Family` | `pair` | two objects side by side |
| `Rosetta/Foundation/Objects.lean::Family` | `along` | one object `a` along a dimension `d`: a copy of `a` at each place of `d` |
| `Rosetta/Foundation/Objects.lean::Dim` | `folds` | the budget's folds: one place for each fold |
| `Rosetta/Foundation/Objects.lean::Dim` | `things` | the things of another object `b`: one place for each thing of `b` |
| `Rosetta/Foundation/Objects.lean::NumberKind` | `nat` | a count |
| `Rosetta/Foundation/Objects.lean::NumberKind` | `int` | a signed count |
| `Rosetta/Foundation/Objects.lean::NumberKind` | `rat` | a ratio |
| `Rosetta/Foundation/Objects.lean::NumberKind` | `real` | a level-one stream |
| `Rosetta/Foundation/Objects.lean::NumberKind` | `complex` | the top form |
| `Rosetta/Foundation/Ladder.lean::Space` | `row` | the packed row of `n` folds |
| `Rosetta/Foundation/Ladder.lean::Space` | `prod` | two spaces side by side: the folds add |
| `Rosetta/Foundation/Ladder.lean::Space` | `pow` | `d` dimensions of a space: the folds multiply by `d` |
| `Rosetta/Foundation/Ladder.lean::Space` | `level` | a thing of `a` at every thing of `b`, a new level over `b`: the folds of `a` multiply by the things of `b` |
| `Rosetta/Text.lean::Alloc` | `unit` | one cell: the total at no folds |
| `Rosetta/Text.lean::Alloc` | `flip` | the two values of one flip: the total at one fold |
| `Rosetta/Text.lean::Alloc` | `folds` | the budget's folds |
| `Rosetta/Text.lean::Tex` | `ref` | a word of the law: it prints as the script's symbol for it |
| `Rosetta/Text.lean::Tex` | `var` | a slot of the law's form: it prints as the script's name for it |
| `Rosetta/Text.lean::Tex` | `call` | a slot applied to a text |
| `Rosetta/Text.lean::Tex` | `num` | a numeral: an allocation, read at the budget's folds |
| `Rosetta/Text.lean::Tex` | `sym` | a free name, for hand-written text: `Tex.isForm` is false of it |
| `Rosetta/Text.lean::Tex` | `owed` | a constant written and not allocated, for hand-written text: `Tex.isForm` is false of it, and `Tex.owes` reads it back |
| `Rosetta/Text.lean::Tex` | `mul` | a product |
| `Rosetta/Text.lean::Tex` | `div` | a quotient |
| `Rosetta/Text.lean::Tex` | `pow` | a power |
| `Rosetta/Text.lean::Tex` | `sub` | a difference |
| `Rosetta/Text.lean::Tex` | `eq` | an equation |
| `Rosetta/Script.lean::Said` | `produced` | produced from the law's form in the script's vocabulary: the exact text |
| `Rosetta/Script.lean::Said` | `typed` | a hand-written text, typed, for which nothing is claimed |
<!-- cases:end -->

## Layers

The layers are the `--layers` arguments of the import gate's line in `tools/build.sh`, copied
here by `tools/doc_lists.py` (the gate fails when the copy differs):

<!-- layers:begin -->
`Rosetta.Foundation.=0 Rosetta.Interface=1 Rosetta.Implementation=2 Rosetta.Source=3 Rosetta.InterfaceNames=1 Rosetta.Conformance=4 Rosetta.RowCheck=4 Rosetta.Law=4 Rosetta.Text=1 Rosetta.Stone=2 Rosetta.Built=2 Rosetta.Forms=3 Rosetta.Script=4 Rosetta.RosettaStone=5 Rosetta.TermCheck=6 Rosetta.FormCheck=6`
<!-- layers:end -->

A file imports Rosetta modules of its own layer or below, and the modules of the list `ALLOWED`
in `tools/import_gate.py`; the import gate fails on another import (its lines `LAYER` and
`IMPORT`). Before writing a helper over Lean's core, look in the foundation's files
(`ls Rosetta/Foundation` lists them).

## What to call

| You want | Call |
|---|---|
| a signature of the source, at a total | `Source.implementation.<signature> N`, for a signature of the interface's table (`Implementation.lean::Source.implementation`; `README.md`, the block `interface`) |
| how many prime classes, how many prime factors, at a total | `Source.implementation.primeClass N`, `Source.implementation.primeFactors N` (`Interface.lean::Source.Interface.primeClass`, `Source.Interface.primeFactors`) |
| the same total in a ring | `Foundation/Board.lean::units_ofRow` followed by `Interface.lean::Source.Interface.primeFactorsPerClass_units` (ring example in `Rosetta/RowCheck.lean`) |
| a budgeted member | `Source.Member.stmt m u`, proved by `Source.Member.holds m u` (`Source.lean::stmt`, `holds`) |
| a global member | `Source.Member.stmt .onlyOneEquiv` or `.infoTransportIsIdentity`, proved by `Source.Member.holds` at that member, with no budget (`Source.lean::stmt`, `holds`) |
| one contract of a member | a projection of the member's statement, with an object of the source in scope: `(@Source.Member.holds .binaryTreeDepth u {}).1`, `.2` (`Source.lean::Source.Member.holds`) |
| the source at a budget | `({} : Source u)`: an object is its budget (`Source.lean::Source`, a class with no `where`) |
| a kind of number as an object; its space at `t` folds; its folds | `Obj.ofKind k`; `(Obj.ofKind k).space t`; `((Obj.ofKind k).space t).scale` (`Foundation/Objects.lean::Obj.ofKind`, `Obj.space`) |
| a member at the scale of a kind's space | `@Source.Member.holds m ((Obj.ofKind k).space t).scale {}` |
| a thing of a space as a cell of the row of its scale; a cell as the thing | `s.toSegment x`; `s.toSegment.symm n` (`Foundation/Ladder.lean::Space.toSegment`), for `s` an object's space |
| the dimensions `C` | an input of the stone's type, beside the folds `t`: `RosettaStone script C t` is the source at `C * t` folds; `RosettaStone.dimensions C t` reads the member `dimensions` at `t` folds, at `C` |
| the stone's own terms and slots | `Stone.Term`, `Stone.Slot` (`Stone.lean::Stone.Term`, `Stone.Slot`; listed in `PLAYBOOK.md`, the block `stone`); their forms are `Stone.forms` (`Forms.lean::Stone.forms`) |
| a lexicon | a `Script` of a `Forms`: `Script Stone.forms` for a law on the stone's three terms, `Script B.forms` for a law declared by its constructions (`B : Built Word`) (`Script.lean::Script`, `Forms.lean::Forms`, `Built.forms`) |
| a class of stones | `structure X (C t : ℕ) : Prop extends RosettaStone script C t`, with no field and no parameter but the dimensions and the folds (`RosettaStone.lean::RosettaStone`; the law check, `lawcheck.lean`, its clause CLASS, stops on another, as on `controls/lawcheck_class.lean` and `controls/lawcheck_class_parameter_hypothesis.lean`); its object is `{}` |
| that a member holds on a stone | `RosettaStone.holds A m` |
| two scripts' texts for one word | `A.translate B word` (`Script.translate`) |
| a script's text for a word, and for the budget's word | `script.say f word`, `script.say f L.budgetWord` (`L` the forms the script is of; `Forms.lean::Forms`, the field `budgetWord`), at a budget of `f` folds; on a stone `RosettaStone script C t`, `f` is `C * t` |
| a stone of a script at other dimensions | `RosettaStone.inDimension script C' t` |
| an exact text | `.produced`: the law's form in the script's vocabulary (`Script.lean::Said`, `Script.text`) |
| a word or a slot of the law inside a text | `Tex.ref word`, `Tex.var slot`, `Tex.call slot …` |
| a text whose shape is not the law's form | `.typed text` (`Script.lean::Said`): it must be on your package's reviewed list (`tools/check.sh <shadow> owed.lean <root module>` prints the list) |
| a numeral in a text | `Tex.num` with an `Alloc` (its cases: "The cases", above) |
| a constant with no allocation yet | `Tex.owed "…"`; it is read back (`Script.owed`) and listed |
| a law by its constructions | `Built Word` (words, `obj : Word → Obj`, the budget's word); `B.forms` its forms (`Forms.lean::Built.forms`), `B.form word` one of them; an object at a budget of `f` folds is `(B.obj w).space f`, at the same `f` as the script's text |
| an object | `Obj.flip`, `Obj.budget`, `Obj.join family` (the cases of `Family` and `Dim`: "The cases", above) |
| the folds of a built law's word | `((B.obj w).space f).scale` (`Built.lean::Built`, its field `obj`; `Foundation/Objects.lean::Obj.space`) |
| two objects of the same folds, as one | `Space.sameEntropyEquiv a b h` (keeps the cell: the member `infoTransportIsIdentity`) |
| a table of a space (`x : Fin m → s.Carrier`, `m` rows, each a thing of the space; a free listing, not a thing of the budget): the things it holds, the things it leaves, and the space as the two side by side | `s.Held x`, `s.Left x`, `s.heldOrLeft x`; a table that leaves nothing: `s.left_empty_iff x` (`Foundation/Table.lean::Held`, `Left`, `heldOrLeft`, `left_empty_iff`) |
| a law | `Source.Law` (its one field `members`); its statement `L.MembersStmt u`, proved by `L.membersHold u` |

## How to add things

- **A law.** In your own package, by the Champollion method, lexicon first (`PLAYBOOK.md`). Write
  a `Script Stone.forms`: a word for each term of the stone, in your lexicon; and one class
  derived from `RosettaStone` for it. A second script is a second lexicon on the same terms. A
  script that cannot say a term in the stone's form says `.typed`.
- **A law whose objects are the budget folded.** Declare it by its constructions
  (`Built.lean::Built`): the words, and each word's object from the flip by `Obj.join`. Its
  scripts are `Script B.forms` (`Forms.lean::Built.forms`).
- **A member of the source your law draws.** List it (`Source.Law`, the field `members`, a list
  of `Source.Member`).
- **A member of the source.** On the author's word. A signature or a contract in
  `Interface.lean`; its computation or its proof, one call of a lemma of `Foundation/`, in
  `Implementation.lean`; its constructor and its two cases in `Source.lean`
  (`Source.Member`, `stmt`, `holds`). The build stops until the three agree
  (`Conformance.lean::conformance`; its clauses are in that file's header, each refused on a
  file `controls/conformance_*.lean` by `tools/controls.sh`).

## Build and gates

`sh tools/build.sh` from the package folder; then `sh tools/kernel_check.sh`. Proved means the
build exits 0 and you ran it. After a change to a source, regenerate the web copy with
`python3 tools/gen_web.py . <shadow folder>` under the Lean lock, or the build fails
(`tools/build.sh`, its line `gen_web.py … --check`). After adding or deleting a declaration,
`python3 tools/header_list.py . --write` rewrites each header's list and
`python3 tools/doc_lists.py . --write` the documents' lists. Name each pattern variable a `ring`
step will meet, and give each `ring` one goal.

**Keep it minimal.** A declaration that nothing calls is deleted in the change that orphans it.
Some of core's own lemmas depend on the choice axiom in this Lean (`#print axioms String.toList`
and `#print axioms Nat.pow_lt_pow_right` each print `Classical.choice`); the audit names the
declaration that draws one.

## Tripwires (each is something that has already gone wrong)

1. **Level by level.** Do not compute or prove at depth 0, then depth 1 from depth 0. State it
   once at the whole budget.
2. **"Its own content, not a matter of scale."** Before writing that anything needs its own proof,
   find the member of the source that states it.
3. **Ground-up comparison.** Do not compare two things by building each from small cases. Compare
   the members that state them.
4. **Retyping.** Do not copy a statement's text. Write `type_of%` of the call, as
   `Source.lean::Source.Member.stmt` does.
5. **A build from the ground up.** A law is ONE stone and ONE check at the top. A law file of many
   hundreds of lines, with recursions on cells or lists and cases, has been built from the ground
   up.
6. **The grammar of a sample.** "pair of", "for any", "any two", "at every level". Write of a
   partition of the one space and the conditional entropy of its parts.
7. **A count typed in.** A numeral a text prints is read from the source's total
   (`Text.lean::Alloc.count`, which reads `Foundation/ShortestCode.lean::allAddr`).
8. **A second count.** A density, a shell, a table counted beside what the source carries. A law
   lists members of the source (`Law.lean::Source.Law`, the field `members`).
9. **An Equiv read off the numbers.** Write a law's objects by the join
   (`Foundation/Objects.lean::Obj`) and take the fold (`Foundation/Ladder.lean::Space.toSegment`);
   do not write an Equiv of your own from the counts.
10. **A label with a proof.** A text (`Text.lean::Tex`) is data. If a proof mentions a text, or a
    property is proved again for a stone, the stone is being built from the ground up.
11. **"Approximately."** A text is produced from the law's form, or it is `.typed`
    (`Script.lean::Said`; its cases are in "The cases", above).
12. **A constant typed in.** A numeral is an `Alloc`. A constant with no allocation is `Tex.owed`
    and is listed.
13. **A formula typed in.** An exact text is `.produced`. A formula written by hand in a script is
    `.typed`.
14. **Data on an instance.** An object of the source is its budget. A stream, a value type or
    any other field or parameter an object would bring is unpaid (`Source.lean::Source`, a class
    with no `where`; the law check's clause CLASS, `controls/lawcheck_class_parameter_stream.lean`).
15. **A scale in the author's hand.** A number of folds, or an object written as a function of
    the budget, in a law. The author writes the joins; the object at the stone's folds is
    computed (`Foundation/Objects.lean::Obj.space`).
16. **A second definition of the source.** A structure or a class that says again what a source
    is, a name with two types, a statement of the source as a lemma beside the interface
    (`Interface.lean::Source.Interface` is the definition).
17. **Something of one law in the framework.** A law's name, a lexicon's word, a number of
    dimensions. It belongs in the law's package.
18. **Kept for later.** Keep nothing for later.
19. **A list of one count's own primes.** The source states its primes by the multichoose
    (`Interface.lean::Source.Interface`, the contract `primeFactorsPerClass_spec`). Do not factor
    a count, and do not read a cost as a sum over one count's primes.
20. **A second path.** The distribution is one list (the signature `primeFactorsPerClass`). How
    many prime classes is its length and how many prime factors is its sum, each defined once
    (`Interface.lean::Source.Interface.primeClass`, `Source.Interface.primeFactors`). Do not
    define either again. The single sum equality at `2 ^ y` belongs to the distribution
    (`Interface.lean::Source.Interface.primeFactorsPerClass_units`). To read it in a ring,
    rewrite with `Foundation/Board.lean::units_ofRow` and that contract.
21. **A second fold, or a way back.** An object is written from the flip by the join
    (`Foundation/Objects.lean::Obj.join`). The way back is the fold's Equiv read the other way
    (`Foundation/Ladder.lean::Space.toSegment`, `Foundation/Basics.lean::Equiv.symm`), never a
    second constructor.
22. **Forms of your own.** A lexicon is a `Script` of the stone's forms or of a built law's
    (`Forms.lean::Stone.forms`, `Forms.lean::Built.forms`). The controls of forms a package
    writes for itself are rows of `PLAYBOOK.md`, the block `controls`.

## What is a mandate, what is a defect, what is work

Keep the three apart in every report, page and slide.

- **A mandate** is a contract of the interface (`Interface.lean::Source.Interface`) whose
  docstring opens with the word MANDATE, proved in the implementation
  (`Implementation.lean::Source.implementation`). Do not call one a limit. The list, written by
  `tools/doc_lists.py` from the Lean:

<!-- mandates:begin -->
| Contract | Its docstring (`Rosetta/Interface.lean`) |
|---|---|
| `binaryTreeDepth_ofCost` | MANDATE, ONE RATE: a cost that adds when counts multiply reads the total of `2 ^ y` as the total's `binaryTreeDepth` times its reading of one flip |
| `primeFactorsPerClass_spec` | MANDATE, THE MULTICHOOSE: THE DISTRIBUTION IS THE MULTICHOOSE'S ROW. On a total of `2 ^ y` events the list is the row of the multichoose at `y` (`Foundation/Basics.lean::multichooseRow`) |
| `primeClassAndFactorCovariance` | MANDATE, STRICT CONSERVATION: on the distribution of the total, the entry at position b weighs b against the remaining binary tree depth. The covariance is minus the variance, cleared of denominators (`Foundation/Board.lean::ofRow`). |
| `noShorterCode` | MANDATE, NO SHORTER CODE: THE TOTAL IS THE SHORTEST CODE. No one-to-one coding of the total's `2 ^ y` things into tapes shorter than `y` exists |
| `onlyOneEquiv` | MANDATE, ONE CONSTRUCTION, THE STRONG FORM: a map of every row to itself that sends each half to the matching half, with the same carry, at every fold, moves no cell |
<!-- mandates:end -->

- **A defect** is something built counter to the method: a walk from level to level, one Equiv
  under two names, a text typed where it should be produced. A defect is removed.
- **Work** is what has not been built yet.

Three things that are by definition and are listed as no shortfall: a real is a level-one stream
read at a budget, a flip at each thing of the count (`Foundation/Objects.lean::Obj.ofKind`, the
case `.real`); a text is data (`Text.lean::Tex`, an inductive type); the stone is a source
(`RosettaStone.lean::RosettaStone` extends `Source`).
