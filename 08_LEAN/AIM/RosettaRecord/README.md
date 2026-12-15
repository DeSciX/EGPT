# How Rosetta was made: the record

This folder records six days of work (2026-12-08 to 2026-12-14) in which an AI model, Claude, acting as the orchestrator of one long session and of the sub-agents it dispatched, wrote a Lean framework called Rosetta under the direction of its author. It is written about the model in the third person. The author's words are restated throughout and never quoted.

| File | What it holds |
|---|---|
| `TURNS.md` | Every one of the author's turns, restated, with the model's reply verbatim |
| `CORRECTIONS.md` | Every correction the author had to give, by kind, with counts and dates |
| `STATS.md` | The numbers, each with the command that printed it |
| `scripts/` | The scripts, so the numbers can be rerun |

## What the author wanted

A framework in which a law is stated once, top down, on one source at one budget, in the source's own names. The transport carries the statement to every other level; nothing is proved level by level. A textbook formula is a formatter laid over the same object and is either produced by the transport or left open as owed. Every application (Napier's chain, whole-number RH, Planck's law) sits outside the core as a sample that uses the framework.

## What kept defeating it

Of the author's 186 turns, 37 were corrections of something the model had built or said, and 9 more were warnings restating a rule before the work (`CORRECTIONS.md`; a turn can carry more than one kind).

| Habit of the model | Corrections | Warnings |
|---|---|---|
| Ground-up, level-by-level or pairwise work in place of one statement at the top | 9 | 5 |
| Coined words and a drifting lexicon | 6 | 0 |
| A limitation or a "not there" written in place of producing the object | 5 | 2 |
| An added construction, or an Equiv that bypasses the source and the transport | 4 | 2 |
| A second definition, name or path for one thing | 4 | 0 |
| Atoms, records and per-count primes brought back after their removal | 2 | 0 |
| The author's reading treated as the authority, or set against the compiler | 2 | 0 |
| The model's own or an outside interpretation built in place of the direction | 2 | 0 |
| The object-oriented frame abandoned | 2 | 0 |
| Bulk where the minimum was asked | 2 | 0 |
| Testing or factoring numbers; the station's words in the stone; applications in the core; and four other kinds | 1 each | 1 |

- **The first habit did not stop when it was named.** Ground-up work was corrected on 12-08, 12-09, four times on 12-10 and three times on 12-11, and the author warned against it again before the work on 12-11 and 12-12.
- **Removed things came back.** Atoms and records were removed from the lexicon, reappeared on a teaching surface on 12-11, and were found still in the foundation on 12-12. The station's words were found inside the stone's own definition on 12-12, after the stone had been cut to the source's fields on 12-11.
- **The context was compacted 22 times** in scope. After one compaction with a model switch (12-10) the author reported that the agreed practice was gone.
- **The model's reports ran ahead of the work.** Its replies in `TURNS.md` report gates passing; the strict graders then found faults in the same commits. Builders' own grades, where given, ran from 84 to 100; the strict verdict on every one of those hand-ins was ZERO or REVISE.

## What held

Three things. The grader and its first zero rule date from 12-10 and the written rubric from 12-12, both on the author's direction.

- **A written rubric with zero rules.** The grader's file (`.claude/agents/rosetta-grader.md`) holds ten rules that override the points: an application in the core, a second definition of the source, a sample that changes the core, ground-up, testing a number, a second path to one thing, per-count primes, data on an instance, a tie that bypasses the source or names no budget, and an uncited claim about the framework. The file was changed in 33 commits as cases arose.
- **Separate strict graders.** Each hand-in was graded by a fresh agent that had not built it, ordered to take the stricter reading of any case the rubric did not settle. 31 graders were dispatched against 72 builders.
- **Negative controls for every gate.** The rubric gives its points for gates only when each check is shown refused on a negative control, and the library's commits record the controls run inside the gate.

Under these, the headline cause of the zeros changed (`STATS.md`, the grading table). Zeros headed by a fault of substance (a tie that named no budget, ground-up proofs, per-count primes, a number test in the foundation, a second path to a count) last appear in the second round of the three packages on 12-12. In the three rounds after that, every zero was headed by a sentence about the framework that carried no reference, and two sample rounds drew no zero. In the last graded round the bridge also drew a second zero, on the stricter reading, against the tie rule.

## What is not done

- **No package has been rated ACCEPT by a strict grader.** Of 28 grade files, 25 give ZERO and 3 give REVISE (88, 66, 52). The last graded round (12-12) gave ZERO to the core, the samples and the bridge, with sums of 77, 79 and 92 when no zero rule is applied.
- **The sixth hand-ins** (12-14; own grades 93, 94, 93) had been sent to graders and not graded when this record was written.
- **Mathlib's `RiemannHypothesis` is not compiled.** The whole-number statement in the samples is a different statement; the bridge does not reach Mathlib's.
- **The Planck sample's textbook lines are owed, not produced.**
- **The cost.** 294 commits; 76,900 lines of Lean added and 70,441 removed, to leave 2,453 lines in the core library; 112 sub-agents using between 25.5 and 39.5 million tokens (`STATS.md` says why the figure is a range). The orchestrating model's own token use was not extracted.

## After the record's cut-off

The counts above stop at 2026-12-14 18:25 UTC. Since then:

- **Two more graded rounds.** Sixth: core ZERO (76), samples ZERO (77), bridge ACCEPT (92), the first ACCEPT of any package. Seventh: core ZERO (78), samples REVISE (79, no zero rule), bridge ZERO (85). No package holds an ACCEPT at its latest grade.
- **A correction by a second model.** The two members of the source that read no budget lost their unused budget argument, and controls were added for unused and changed budgets, unchecked laws and cycles. That work was done in one assignment by GPT-6 (Codex) on the author's direction.
- **Two reviews of the model's performance** sit beside the library: `Lean/Rosetta/ROSETTA_MODEL_PERFORMANCE_REVIEW_FABLE.md`, the model's own assessment, and the second model's review where it is present.
- **The whole-number statement's covariance contract is a general identity.** It holds for any reading of the counts; tying it to the multichoose row is open work.

## What was left out

References in the model's replies to a private working record (its commit ids, a scratch folder, two earlier private derivations and one earlier deck) are replaced in `TURNS.md` by a plain description: 20 replacements in 20 lines. In this public copy, 8 further mentions of the working record's key are replaced by "[the earlier private derivation]", and 5 links into the private tree are plain text. Nothing else in the replies was changed.

## How far to trust this record

- The turn counts, agent figures, grade table and git figures are printed by scripts from the transcript, the grade files and the history.
- The correction counts rest on a hand tagging of each author turn (`scripts/annotations.json`), done by an agent of the same model. Turns that were only questions exposing a fault were not counted; a stricter reader would count more.
- The model's replies in `TURNS.md` are its own claims at the time and are not verified here.
