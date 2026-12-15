# Rosetta: the numbers

Every figure below was printed by a script in `scripts/`; the command is given with each. `T` is the session transcript (a JSONL file outside the repository, given on the command line), `WORK` a private scratch folder, `G` the grades folder `_briefs/rosetta-builders/grades`, `W` the library's worktree. Nothing is estimated; where a figure could not be had it says so.

```
python3 scripts/extract_turns.py T WORK 2026-12-14T18:25:00Z
python3 scripts/build_record.py WORK . G W --strip-prefix … --redact-file …
python3 scripts/grades_table.py G
sh scripts/git_stats.sh W origin/main
```

## Scope

- First turn in scope: 2026-12-08T19:11 UTC, the first turn that names the library's folder. One earlier turn (2026-11-24) uses the word Rosetta in passing, as an analogy inside other work; it is not in scope.
- Last event read: 2026-12-14T18:25 UTC (the cut-off given to `extract_turns.py`; the session was still open). Last author turn: 2026-12-14T18:17 UTC.
- No author turn after the first was about other work, so none was skipped.

## Turns (`extract_turns.py`, `build_record.py`)

| Figure | Count |
|---|---|
| Author turns | 186 (169 typed at a prompt, 17 sent while the model was working) |
| … of type correction | 37 |
| … of type warning | 9 |
| … of type direction | 74 |
| … of type approval | 44 |
| … of type question | 19 |
| … of type housekeeping | 3 |
| Assistant replies (a reply = the text that closes a stretch of work before the author's next turn or a sub-agent's return) | 309 |
| Assistant messages at the API level (distinct message ids) | 2050 |
| Assistant text blocks | 551 |
| Tool calls by the orchestrating model | 2075 |
| … shell commands | 1526 |
| … sub-agent dispatches (new agents) | 112 |
| … messages to running sub-agents | 45 |
| … interactive prompts put to the author | 30 |
| Replies cut for length in `TURNS.md` | 2 |

Author turns per day (UTC):

| Date | Author turns | Corrections | Warnings |
|---|---|---|---|
| 2026-12-08 | 20 | 1 | 3 |
| 2026-12-09 | 51 | 7 | 2 |
| 2026-12-10 | 41 | 9 | 1 |
| 2026-12-11 | 47 | 13 | 2 |
| 2026-12-12 | 25 | 7 | 1 |
| 2026-12-14 | 2 | 0 | 0 |

## Corrections by kind (`build_record.py` over `annotations.json`)

37 of the 186 author turns were corrections; 9 more were warnings. A turn can carry more than one kind.

| Kind | Corrections | Warnings |
|---|---|---|
| Ground-up, level-by-level or pairwise work | 9 | 5 |
| Coined words and a drifting lexicon | 6 | 0 |
| A limitation, a "not there" or a loose reading written in place of the object | 5 | 2 |
| An added construction, or an Equiv that bypasses the source and the transport | 4 | 2 |
| A second definition, name or path for one thing | 4 | 0 |
| Atoms, records and per-count primes brought back | 2 | 0 |
| Treating the author's reading as the authority, or setting it against the compiler | 2 | 0 |
| The model's own or an outside interpretation built in place of the direction | 2 | 0 |
| The object-oriented frame abandoned | 2 | 0 |
| Bulk and noise where the minimum was asked | 2 | 0 |
| Testing or factoring numbers | 1 | 0 |
| The station's words in the stone | 1 | 0 |
| Applications inside the core | 1 | 0 |
| Stopping, or expecting non-closure, before the method was tried | 1 | 1 |
| A showcase built from what exists and not from what must be there | 1 | 0 |
| Output that did not serve the reader | 1 | 0 |
| Practice lost across a compaction or a model switch | 1 | 0 |

## Compactions (`extract_turns.py`)

22 compactions of the model's context in scope: 7 manual, 15 auto. Per day: 2026-12-08 2, 2026-12-09 6, 2026-12-10 5, 2026-12-11 4, 2026-12-12 4, 2026-12-13 1.

Context size recorded at the 22 compactions that carry one: least 213179, most 589296 tokens.

## Sub-agents (`extract_turns.py`, from the dispatch calls and the task notifications)

| Class (by the dispatch's description) | Agents dispatched | Agents that reported usage | Notifications with usage | Tokens, summed over notifications | Tokens, greatest single notification per agent, summed | Tool uses, summed over notifications | Duration, summed over notifications (hours) |
|---|---|---|---|---|---|---|---|
| builder (Lean, pages, ports, tools) | 72 | 70 | 94 | 25,393,889 | 16,183,220 | 2,875 | 19.9 |
| grader | 31 | 28 | 28 | 7,493,029 | 7,493,029 | 691 | 5.5 |
| reviewer, tester or record-keeper | 9 | 5 | 16 | 5,547,144 | 1,269,096 | 185 | 1.0 |
| not matched to a dispatch in scope (dispatched before the first turn, or resumed by message) | 0 | 1 | 2 | 1,020,967 | 532,704 | 23 | 0.1 |
| **All** | 112 | 104 | 140 | 39,455,029 | 25,478,049 | 3,774 | 26.6 |

- The transcript does not say whether an agent's `subagent_tokens` figure is for one run or is cumulative over its resumptions. Both sums are therefore given: over every notification, and the greatest single notification per agent. The true total lies between them.
- 9 of the 149 task notifications carry no usage figures (background shell commands, agents stopped when a session ended, notices); they are in no sum.
- The orchestrating model's own token use is not in the task notifications and was not extracted.
- Seven agents were dispatched in the last turn (the merge preparation, including three strict graders of the sixth hand-ins and the agent that wrote this record); those that had not reported back by the cut-off are counted as dispatched and not in the usage columns.

## Grading rounds (`grades_table.py G`)

| Round | Package | Graded (file time) | Commit | Strict verdict | Sum with no zero rule (strict / looser where given) | Builder's own grade | Zero-rule cause |
|---|---|---|---|---|---|---|---|
| PLANCK_STONE_cb09134 | earlier single package (Planck stone) | 2026-12-10 15:38 | cb09134 | ZERO | 22 | not given | ground-up (a walk: recursion and budget-to-budget statements) |
| PLANCK_STONE_8a3f529 | earlier single package (Planck stone) | 2026-12-10 15:47 | 8a3f529 | ZERO | 33 | not given | uncited citations (twenty) and ground-up (two proofs written for the stone itself) |
| A | earlier single package (Rosetta) | 2026-12-12 11:27 | 64d3223 | ZERO | 52 | not given | uncited claim about the framework (three true absences in the report, no command beside them) |
| B | bridge | 2026-12-12 11:28 | aaeba7e | ZERO | 52 | not given | a tie that bypasses the source or names no budget (three fields) |
| A2 | earlier single package (Rosetta) | 2026-12-12 11:43 | 6f20932 | ZERO | 75 | not given | uncited claim about the framework (three sentences of the report) |
| B2 | bridge | 2026-12-12 12:09 | 1902172 | ZERO | 74 | not given | uncited claim about the framework |
| A3 | earlier single package (Rosetta) | 2026-12-12 12:11 | 2707006 | REVISE (88) | 88 | not given | none |
| B3 | bridge | 2026-12-12 12:32 | b81ebf8 | ZERO | 90 / 98 | not given | uncited claims about the framework (the README) |
| A4 | earlier single package (Rosetta) | 2026-12-12 12:33 | 12ef0fa | ZERO | 70 / 93 | not given | on the strict readings: ground-up (a capstone sets a statement at one budget equal to the statement at another) and an uncited claim |
| A5 | earlier single package (Rosetta) | 2026-12-12 13:12 | d430ea9 | ZERO | 81 / 93 | not given | on the strict reading: an uncited claim (one true sentence of the report with no command) |
| B5 | bridge | 2026-12-12 13:17 | 52f53f1 | ZERO | 82 / 85 | not given | on the strict reading: a tie that names no budget (two declarations hold an outside object and name none) |
| A6 | earlier single package (Rosetta) | 2026-12-12 13:51 | a5b4896 | ZERO | 12 | 88 | uncited claims about the framework (five sentences); on the strict reading also a proof written for the stone itself |
| B6 | bridge | 2026-12-12 13:54 | a5b4896 | ZERO | 87 / 90 | 95 | uncited claim (a pointer to another report in place of a reference) |
| B8 | bridge | 2026-12-12 15:41 | 30e5028 | ZERO | 79 / 93 | 96 | uncited claim (a grep described and not given) |
| S1 | samples | 2026-12-12 15:45 | 30e5028 | ZERO | 13 | 89 | per-count primes (the sample statement holds a list of one count's own primes) and an uncited absence |
| C1 | core | 2026-12-12 15:45 | 30e5028 | ZERO | 43 | 88 | on the strict readings, three rules: an application in the core (a lexicon word in a docstring), testing a number (`%` in a foundation definition), uncited claims |
| B9 | bridge | 2026-12-12 17:01 | 9917c5e | ZERO | 87 / 98 | 91 | on the strict reading: ground-up (a proof that recurses on a number); also an uncited claim |
| C2 | core | 2026-12-12 17:03 | 9917c5e | ZERO | 65 | 90 | a second path to one thing (the count of prime classes not read from the multichoose) |
| S2 | samples | 2026-12-12 17:03 | 9917c5e | ZERO | 48 | 84 | uncited claims about the framework |
| B10 | bridge | 2026-12-12 18:19 | 0fb9f2a | ZERO | 92 / 95 | 95 | uncited claim about the framework (one clause of the report) |
| C3 | core | 2026-12-12 18:23 | 0fb9f2a | ZERO | 65 | 91 | uncited claims about the framework (four sentences of the showcase manifest) |
| S3 | samples | 2026-12-12 18:24 | 0fb9f2a | REVISE (66) | 66 | 93 | none |
| B11 | bridge | 2026-12-12 19:57 | edcbbd6 | ZERO | 79 / 97 | 96 | on the strict reading: uncited claim about the framework (the report) |
| S4 | samples | 2026-12-12 19:59 | edcbbd6 | REVISE (52) | 52 | 93 | none |
| C4 | core | 2026-12-12 20:02 | edcbbd6 | ZERO | 76 | 94 | uncited claims about the framework (three sentences) |
| B12 | bridge | 2026-12-12 21:08 | 95f1260 | ZERO | 92 / 99 | 100 | on the strict reading: an absence cited by a declaration and not by its command (the README) |
| S5 | samples | 2026-12-12 21:10 | 95f1260 | ZERO | 79 | 98 | uncited claims (three lines of the cards file) |
| C5 | core | 2026-12-12 21:11 | 95f1260 | ZERO | 77 | 94 | on the strict reading: uncited claims about the framework (three sentences) |

Notes on the table:

- "Strict verdict" is the headline of the grade file. Under the dispatch's order the stricter reading of every case the rubric did not settle was the headline.
- "Sum with no zero rule" is the sum of the rubric table's points column as the grader gave it, shown only so a round can be compared with the next; under a zero the grader's file reports no score. In rounds A6 and S1 the grader entered 0 for each part a zero rule touched, so those sums (12, 13) are not comparable with the others. In the core rounds C1 to C4 the column was given with the zero questions read the lenient way.
- Two rounds of the earlier single package read ACCEPT (93) on the looser readings only (A4, A5); their strict verdict was ZERO. No grade file gives a strict verdict of ACCEPT.
- The builder's own grade was required from round A6 on (the rule of turn 176: hand back only at 85 or more). In every graded round where it was given it was 84 or more, and the grader did not bear it out.
- The sixth hand-ins of the core, the samples and the bridge (C6, S6, B13) were handed in on 2026-12-14. Their grading was dispatched in the last turn in scope; no grade file for them was in the folder when this was written.

## Git (`git_stats.sh W origin/main`)

Dates here are commit author dates in the machine's local time, not UTC.

```
## head
29f83e6 2026-12-14
## commits in origin/main..HEAD touching Lean/Rosetta* or .claude/agents/rosetta-*.md
295
## the same, per day (author date)
  43 2026-12-08
  37 2026-12-09
  70 2026-12-10
  34 2026-12-11
 109 2026-12-12
   2 2026-12-14
## the same, per day, by first word group of the subject
2026-12-08 | bridge | 1
2026-12-08 | rosetta (core or the single package) | 42
2026-12-09 | rosetta (core or the single package) | 26
2026-12-09 | showcase record | 11
2026-12-10 | grader rubric | 1
2026-12-10 | other | 2
2026-12-10 | rosetta (core or the single package) | 32
2026-12-10 | showcase record | 35
2026-12-11 | bridge | 2
2026-12-11 | rosetta (core or the single package) | 19
2026-12-11 | showcase record | 13
2026-12-12 | bridge | 16
2026-12-12 | builder instructions | 1
2026-12-12 | grader rubric | 24
2026-12-12 | rosetta (core or the single package) | 26
2026-12-12 | samples | 14
2026-12-12 | showcase record | 28
2026-12-14 | grader rubric | 1
2026-12-14 | showcase record | 1
## commits per path group
Lean/Rosetta/ 145
Lean/RosettaSamples/ 15
Lean/RosettaBridge/ 20
Lean/RosettaShowcase/ 100
Lean/RosettaDeck/ 3
.claude/agents/rosetta-*.md 34
## lines of Lean now (tracked *.lean files at HEAD, wc -l)
Lean/Rosetta files=96 lines=5545
Lean/Rosetta/Rosetta files=26 lines=2453
Lean/Rosetta/Rosetta/Foundation files=13 lines=1598
Lean/RosettaSamples files=10 lines=478
Lean/RosettaSamples/RosettaSamples files=5 lines=349
Lean/RosettaBridge files=9 lines=404
Lean/RosettaBridge/RosettaBridge files=2 lines=185
Lean/RosettaShowcase files=1 lines=37
Lean/RosettaDeck files=0 lines=0
## lines added and removed in *.lean files under Lean/Rosetta* over origin/main..HEAD (numstat, summed over commits)
added=76900 removed=70441
## declaration lines added and removed in *.lean files under Lean/Rosetta* over origin/main..HEAD
## (diff lines that open a theorem, lemma, def, abbrev, structure, class, instance or inductive;
##  a moved or renamed declaration counts once as removed and once as added)
declaration lines added=7742 removed=7138
## declaration lines in *.lean under Lean/Rosetta* at HEAD (same pattern)
604
```

- "Lines of Lean now" counts every tracked `.lean` file under the package's folder, which for `Lean/Rosetta` includes its check files, controls and web copy as well as the library proper.
- How many declarations were deleted cannot be had exactly from the history without compiling each commit. What the history gives simply is the count of diff lines that open a declaration, above: a moved or renamed declaration is counted once as removed and once as added, so "removed" is an upper bound on deletions.

## Redactions made in `TURNS.md` (`build_record.py`)

- ids: 1
- lines omitted: 4
- links: 43
- names and titles: 9
- paths made relative to the repository: 10
- paths outside the repository: 0
- runs of the author's words: 33

## Not extracted

- The orchestrating model's own tokens and cost.
- Sub-agent usage for agents that had not returned by the cut-off, and for notifications that carry no usage block.
- An exact count of deleted declarations (see Git).
- The content of the 30 prompt answers, other than the three written-out answers restated in `CORRECTIONS.md`.
- Wall-clock time the author spent; the transcript gives the times of his turns only.
