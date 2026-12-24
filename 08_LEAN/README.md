# 08_LEAN — the Lean source

`Archive/` began as the `Lean/` directory of the public repository **github.com/DeSciX/egpt-lean**,
branch **`lean-archive-proofs`**, at commit **`6a2769f8bb94c851070c6cf03b0e90da7c0917f2`**
(3 September 2026). It now follows the author's research tree: the earliest proof sketches, once
`PPNP/`, are in `Archive/PPNP/`, and `Archive/history/` and `Archive/mathlib-submission/` hold the
historical documents. `EGPT/`, `AIM/` (the `Rosetta*` folders and `LongWay/`), `dev/`,
`PROOF_CHAINS.md` and the other files at this folder's root are the author's research tree of
23 December 2026 (Lean v4.36.0, Mathlib at commit `6c9a0a07bbbce9b0205b16c83a17b8458f4bcdf9`). `CHECKSUMS.txt` at the
root of this collection carries the hash of each file.

A path `Lean/X` in that repository, in the debate record, in Maxi's memories or in the Rosetta
and LongWay documents is `08_LEAN/X` here; `Lean/AIM/X` is `08_LEAN/AIM/X`. `AIM/RosettaRecord/` and the two
performance reviews keep the paths they had when written: their `Lean/Rosetta…/` and `Lean/LongWay/` are
`08_LEAN/AIM/Rosetta…/` and `08_LEAN/AIM/LongWay/`.

## What is in it

| Folder | What it is |
|---|---|
| `EGPT/` | The current proof tree, `EntropyNat` era. The capstones: `P_eq_NP` in `EGPT/InformationTheory/Complexity/SetRFL.lean`, `P_eq_NP_info` in `Complexity/PPNP.lean`. The third, `P_eq_NP_info_standard`, is staged outside the core in `dev/Chain3/StandardComplexity.lean` (see the chain 3 section below). `IIDParticleSource`, the i.i.d. coin stream everything is built from, is declared in `AIM/LongWay/LongWay/Source/Source.lean`, with a budget argument. `EGPT/InformationTheory/Isomorphisms/` is the bijection chain, spelled out link by link. |
| `Archive/` | The debate-era proof tree, `ParticlePath` era: the code the 18.313x debate was about. `Archive/NumberTheory/Core.lean` is where `equivParticlePathToNat : ParticlePath ≃ ℕ` lives. When a debate record or a memory names a file that is not where it says, this migration is usually why; check both trees. |
| `Archive/PPNP/` | The earliest proof sketches, kept as history. |
| `dev/Chain3/` | Chain 3, staged outside the compiled core: its own Lake package that requires `EGPT/`. |
| `AIM/Rosetta/` | The Rosetta library: `README.md`, `GUIDE.md`, `PLAYBOOK.md`, and the two model performance reviews. |
| `AIM/RosettaSamples/`, `AIM/RosettaBridge/` | Laws written with Rosetta (Napier, Planck, whole-number RH), and the bridge to Mathlib. |
| `AIM/RosettaShowcase/`, `AIM/RosettaDeck/`, `AIM/RosettaRecord/` | The showcase's cards, record and kernel check; the slide deck and its player; the record of the six days of work. |
| `AIM/RosettaAgents/` | The agent files for users of Rosetta. |
| `AIM/LongWay/` | Four proofs coded the long way (whole-number RH, Planck's law to the fluid law, E = mc², the inverse-square law); it requires `EGPT/`. |
| `PROOF_CHAINS.md` | The three chains, capstone theorems, axiom table and file map. |

The private-tree build reports of 15 May 2026 — the axiom closure listed per theorem — are in
`06_LEAN_MATHLIB/lean_source/`; they were generated from the same source and are the record the
chronology cites.

## Why the third proof chain is being rebuilt

Chain 3 is `InformationTheory.P_eq_NP_info_standard`, now staged in
[`dev/Chain3/StandardComplexity.lean`](dev/Chain3/README.md), outside the compiled core: it states
the images of chain 2's `P` and `NP` under `languageFromCNFFamily`, over
`Language := Set (List Bool)`. What happened to it, from the git history:

- `344e056` deleted `P_standard`, `NP_standard`, `DecisionProcedure`, `IsPolynomiallyBounded`,
  `L_SAT_standard` and `StandardSAT.lean`. None of them lay in any capstone's compiled dependency
  closure. At `647ca9a`, `DecisionProcedure` had one field, `decide : List Bool → Bool`, and
  `P_standard` was `{ L | ∃ M : DecisionProcedure, ∀ x, x ∈ L ↔ M.decide x = true }`; the theorem
  `P_standard = Set.univ` compiled against that tree. The class as written carried no content.
  `P_eq_NP_info_standard` uses none of the deleted declarations and prints `[propext, Quot.sound]`
  before and after.
- `e82127b` fixed the CNF encoder. The earlier `encodeCNF` wrote the satisfiable formula `[[¬x₀]]`
  and the unsatisfiable formula `[[], []]` to one tape. `encodeLiteral` now writes the variable
  index plus one, and `encodeCNF_injective` and `decodeCNF_encodeCNF` (both
  `[propext, Quot.sound]`) are in `EGPT/InformationTheory/Complexity/CNF/Encoding.lean`.
- `6c91068` deleted `computeTableau?` and the statements about it; `aa1558a` deleted 202 unused
  declarations (97 library, 105 LongWay); `3f7b31b` deleted 18 unused modules.
- Chain 3 was moved whole to `dev/Chain3/` (its file and its three chain-3-only declarations,
  `Language`, `languageFromCNFFamily` and `P_eq_NP_info_standard`, measured by dependency closure).
  The core keeps chains 1 and 2 and the constructive number hierarchy. The SAT language
  `L_SAT_Info` and its membership theorems `L_SAT_Info_in_P` and `L_SAT_Info_in_NP`, which only
  chain 3 used, followed it to `dev/Chain3/SATLanguage.lean`.
- Chain 3 is to be rebuilt in factored form on the Rosetta base, top down from the information
  budget. A first staging of that, a table of a space beside what it leaves, is in
  `AIM/Rosetta/Rosetta/Foundation/Table.lean` with the sample
  `AIM/RosettaSamples/RosettaSamples/Satisfiability.lean`: staged, not a proof (see
  [AIM/README.md](AIM/README.md), "Staged, not proved").

### Cause

The breakages above were introduced in agent-written scaffolding: side-by-side alternate
implementations, docstrings that drifted from the code, and ground-up constructions and
measurements in place of identities. The record of the Rosetta work gives the figures
(`AIM/RosettaRecord/STATS.md`, `AIM/RosettaRecord/CORRECTIONS.md`): of 186 turns from the author,
37 were corrections and 9 were warnings; nine corrections and five warnings were for ground-up
work; four corrections were for a second definition, name or path for one thing. Of 28 strict
grade files, 25 give ZERO and 3 give REVISE. The model's own assessment is
[ROSETTA_MODEL_PERFORMANCE_REVIEW_FABLE.md](AIM/Rosetta/ROSETTA_MODEL_PERFORMANCE_REVIEW_FABLE.md),
and the second model's review is
[ROSETTA_MODEL_PERFORMANCE_REVIEW.md](AIM/Rosetta/ROSETTA_MODEL_PERFORMANCE_REVIEW.md).

### What stands

Axioms as printed after the chain 3 move, identical to those at `50a7e34` (table below):

- `entropyNatEquivNat` : `[propext]`. `entropyIntEquivInt` : `[propext, Quot.sound]`.
  `entropyRatEquivRat` is free of `Classical.choice` since `a68ba6b`. `entropyRealEquivReal` and
  `cardinality_is_beth` print `Classical.choice`, which enters from Mathlib's `ℝ` and `Cardinal` on
  the standard side of the boundary; the EGPT side of each construction is built without it.
- `P_eq_NP` and `P_eq_NP_info` : `[propext, Quot.sound]`.
- The EGPT number hierarchy is constructive and in bijection with Lean's standard types by these
  compiled `Equiv`s. That a mathematical object is expressible in it as a polynomial construction
  follows from how the hierarchy is built from the information budget; the translation bijections
  make it explicit.
- The proof chains and the bijections have been challenged repeatedly, and the challenges are
  recorded:
  - The compiled challenges, with their outputs and what was done about each:
    [Archive/history/challenges-2026-12/](Archive/history/challenges-2026-12/README.md).
  - The performance reviews and the turn record of the Rosetta work: the two reviews named above
    and `AIM/RosettaRecord/` (`TURNS.md`, `CORRECTIONS.md`, `STATS.md`).
  - The debate record, an archive (`Archive/debate/`, reference tag `debate-reference-2026`):
    `Archive/debate/DEBATE_STATE.md` (34 exchanges, 42 consensus points and 16
    concessions, closing unanimously at C42; four further entries, C43 to C46, record the
    deleted-code audits), `18.313x/debate_log.jsonl`, and
    `PeqNP_SKEPTICS_GUIDE.md`. Its recorded failures, F8 and F9, are test cases that a greedy walk
    in a deleted `Walk.lean` failed; they concern that walk and not the bijections.
- Across that record, the compiled defects found were two, both in agent-written scaffolding:
  `P_standard` as a class with no content (removed at `344e056`) and an `encodeCNF` that gave one
  tape to two formulas (fixed at `e82127b`). No compiled statement in it shows the hierarchy
  failing to be bijective with Lean's standard types, or failing to express an object as a
  polynomial construction.
- A challenge is a failing compile: a failing `lake build` line, or an axiom outside `propext` and
  `Quot.sound` in `#print axioms` on a capstone. An argument from prose or a docstring is not one.

### Next

The capstones are to be re-implemented on the Rosetta base. `AIM` is the staging ground for
teaching proof by identity, translation through the object's information, as opposed to proof by
measuring.

## Build

The standard is the kernel, not this folder. To check any claim about a theorem, build it. The
core package pins Mathlib by git, with the toolchain its `lean-toolchain` names:

```
git clone https://github.com/DeSciX/EGPT.git
cd EGPT/08_LEAN/EGPT && lake exe cache get && lake build
```

Then, in a scratch file importing the capstone, `#print axioms P_eq_NP` and read what the kernel
says. The expected closure for the capstones is `{propext, Quot.sound}`.

The long-way proofs build beside it, from `08_LEAN/EGPT`:

```
cd ../AIM/LongWay && lake exe cache get && lake build && lake env lean axioms.lean
```
