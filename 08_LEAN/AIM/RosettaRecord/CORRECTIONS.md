# Rosetta: the corrections the author had to give

Counted from the transcript by `scripts/build_record.py` over `scripts/annotations.json`, in which each of the author's turns was read and tagged by hand. The turn numbers are those of `TURNS.md`.

- A **correction** is a turn in which the author told the model that something it had built, written or said was wrong. A **warning** is a turn in which he restated a rule before the work, to head off a habit he had already corrected. Go-aheads, questions and new directions are not counted.
- One turn can carry more than one kind, so the kinds sum to more than the turns.
- In scope: 186 author turns, of which **37 were corrections** and 9 were warnings.
- The tagging is a reading. Where a turn was only a question that exposed a fault, or a refinement offered as a clarification, it was not counted as a correction; a stricter reader would count more.
- The last column is the rule as the library's grader file (`.claude/agents/rosetta-grader.md`) or the session's notes now state it, restated here.

| Kind | Corrections | Dates of corrections (turns) | Warnings (turns) | The rule as it stands now |
|---|---|---|---|---|
| Ground-up, level-by-level or pairwise work | 9 | 12-08 (8); 12-09 (23); 12-10 (90, 91, 93, 95); 12-11 (129, 131, 150) | 5: 12-08 (10); 12-09 (22, 24); 12-11 (156); 12-12 (160) | A law is one statement at the top, on the whole budget, and the transport carries it; a statement at a budget and its successor, a recursion on places or numbers, a proof for one prime or one pair at a time, or a count rebuilt by parts scores zero (grader: "Zero for ground-up"). |
| Coined words and a drifting lexicon | 6 | 12-11 (128, 129, 130, 133, 141, 150) | 0: — | The lexicon comes first: the translations already known on the source are fixed before any other word, each word names one object, and no word is coined or redeclared to make a text print. |
| A limitation, a "not there" or a loose reading written in place of the object | 5 | 12-10 (76, 77, 103, 104); 12-11 (126) | 2: 12-10 (88); 12-11 (113) | The textbook form is produced by the transport or the card stays open as owed; a stated limit or absence carries its Lean reference or its command, or it is removed (grader: "Zero for an uncited claim about the framework"). |
| An added construction, or an Equiv that bypasses the source and the transport | 4 | 12-11 (148); 12-12 (162, 166, 167) | 2: 12-11 (156); 12-12 (160) | A tie is made on the top form first and carried by the fold; every field of a tie names the stone's budget and must fail to compile with another outside object in its place; nothing is built for an illustration that the framework does not need (grader: "Zero for a tie that bypasses the source or names no budget"). |
| A second definition, name or path for one thing | 4 | 12-11 (140); 12-12 (175, 181, 183) | 0: — | One definition of the source (the interface), one name for each thing, one path to each count, one fold read both ways (grader: "Zero for a second definition of the source", "Zero for a second path to one thing"). |
| Atoms, records and per-count primes brought back | 2 | 12-11 (150); 12-12 (183) | 0: — | The source states how many prime classes and prime factors a total has, by the multichoose; a list of one count's own primes, an atom or a record appears nowhere, teaching surfaces included (grader: "Zero for per-count primes"). |
| Treating the author's reading as the authority, or setting it against the compiler | 2 | 12-09 (62); 12-11 (122) | 0: — | The author's reading decides nothing; the model compiles the consistent definition and makes the accounting add up, and does not hand the author a choice between his definition and the library's. |
| The model's own or an outside interpretation built in place of the direction | 2 | 12-09 (21, 27) | 0: — | No outside interpretation is imported into a brief; the statement is made top down on the whole space, where the interpretation does not enter. |
| The object-oriented frame abandoned | 2 | 12-09 (35); 12-12 (175) | 0: — | Inheritance and typing are real: a law derives from the stone, an instance is exactly its budget, and the types refuse a way round the framework (grader: "Zero for data on an instance"; the core rubric's part "Inheritance and typing are real"). |
| Bulk and noise where the minimum was asked | 2 | 12-09 (23); 12-11 (134) | 0: — | The library holds the minimum the headline needs; what nothing calls is deleted, not kept or annotated (the core rubric's part "One owner, nothing dead"). |
| Testing or factoring numbers | 1 | 12-11 (137) | 0: — | No number is tested or factored anywhere, the foundation included; the source's primes come from the multichoose only (grader: "Zero for testing a number"). |
| The station's words in the stone | 1 | 12-12 (175) | 0: — | The stone speaks only the source's fields; a lexicon's word stays in its own script and class (grader: "Zero for an application in the core"). |
| Applications inside the core | 1 | 12-12 (177) | 0: — | Every translation problem is a sample in its own package that imports the core; the core holds no application and a sample does not change the core (grader: "Zero for an application in the core", "Zero for a sample that changes the core"). |
| Stopping, or expecting non-closure, before the method was tried | 1 | 12-08 (8) | 1: 12-08 (20) | A builder does not stop short of the accepted form unless the method was truly tried and the block is cited; no dispatch is made that is predicted to fail. |
| A showcase built from what exists and not from what must be there | 1 | 12-09 (52) | 0: — | The showcase is a manifest of what must be there, with open slots that the framework has to fill in its own manner. |
| Output that did not serve the reader | 1 | 12-09 (56) | 0: — | A teaching surface explains from the source's terms and is written for the named reader. |
| Practice lost across a compaction or a model switch | 1 | 12-10 (79) | 0: — | A guide and a quiz are reread after every compaction, before any work on the library. |

## Kinds named in the request for this record that have no counted turn in scope

- **Restating instead of building** and **predicting failure**, as habits corrected by name, were corrected before 2026-12-08, in work outside this record; the session's notes hold those rules. In scope the nearest counted kinds are the limitation line written in place of the object (5 corrections) and stopping or expecting non-closure (1 correction, 1 warning).
- Nothing was estimated: a kind with no tagged turn is reported as zero in scope.

## Corrections that came as answers to prompts

The model put 30 interactive prompts to the author in scope. Most answers chose an offered option. Six were written out by the author in place of a choice (read by hand from the tool results). Three of those redirected or corrected the model and are restated here; the second and third are counted as corrections with their turns:

- Turn 97 (12-10): he asked why there was not one temperature object passed to both sides, so that both work on the same budget.
- Turn 175 (12-12): he confirmed that the stone was to be purged of the station's words and the station made an instance or formatter of the stone.
- Turn 183 (12-12): he confirmed that the multichoose is the only way to the counts of prime classes and prime factors, and questioned any second or third path.

## Every correction, in order

| Turn | Date | Kinds | What it corrected |
|---|---|---|---|
| 8 | 2026-12-08 | Ground-up, level-by-level or pairwise work; Stopping, or expecting non-closure, before the method was tried | Correction: no 'own content' outside scale; do not expect non-closure before looking. |
| 21 | 2026-12-09 | The model's own or an outside interpretation built in place of the direction | Correction: gravity is not a pull; the builder was redirected. |
| 23 | 2026-12-09 | Ground-up, level-by-level or pairwise work; Bulk and noise where the minimum was asked | Correction: one build, one check at the top; reviews dispatched. |
| 27 | 2026-12-09 | The model's own or an outside interpretation built in place of the direction | Correction of the model's reading; starts the playbook. |
| 35 | 2026-12-09 | The object-oriented frame abandoned | Correction: inheritance abandoned by agents; equivalence must enforce the budget. |
| 52 | 2026-12-09 | A showcase built from what exists and not from what must be there | Correction: the showcase is a manifest of what must be there. |
| 56 | 2026-12-09 | Output that did not serve the reader | Correction: output not useful to the reader. |
| 62 | 2026-12-09 | Treating the author's reading as the authority, or setting it against the compiler | Correction: the compiler arbitrates, not the author's reading. |
| 76 | 2026-12-10 | A limitation, a "not there" or a loose reading written in place of the object | Correction: no reading laid on the counts; the form is counted or it is absent. |
| 77 | 2026-12-10 | A limitation, a "not there" or a loose reading written in place of the object | Rule: the textbook form is produced or not. |
| 79 | 2026-12-10 | Practice lost across a compaction or a model switch | Correction: practice lost across a model switch and compaction. |
| 90 | 2026-12-10 | Ground-up, level-by-level or pairwise work | Correction: level-by-level work found and admitted. |
| 91 | 2026-12-10 | Ground-up, level-by-level or pairwise work | Correction: the step-by-step laws deleted; level-law list reviewed. |
| 93 | 2026-12-10 | Ground-up, level-by-level or pairwise work | Correction: a separate count still stood beside the fold; the law rebuilt on the fold. |
| 95 | 2026-12-10 | Ground-up, level-by-level or pairwise work | Correction: no piecewise reconstruction of what the budget fixes. |
| 103 | 2026-12-10 | A limitation, a "not there" or a loose reading written in place of the object | Correction: a stated limit must be cited in Lean or removed. |
| 104 | 2026-12-10 | A limitation, a "not there" or a loose reading written in place of the object | Correction: mandates are not limits; the walk removed. |
| 122 | 2026-12-11 | Treating the author's reading as the authority, or setting it against the compiler | Correction: do the accounting; never set the author's definition against the library's. |
| 126 | 2026-12-11 | A limitation, a "not there" or a loose reading written in place of the object | Correction: a textbook formula is never given and never a limitation line. |
| 128 | 2026-12-11 | Coined words and a drifting lexicon | Correction: lexicon first. |
| 129 | 2026-12-11 | Coined words and a drifting lexicon; Ground-up, level-by-level or pairwise work | Correction: coined words and a ground-up calculation. |
| 130 | 2026-12-11 | Coined words and a drifting lexicon | Correction: the pinned lexicon restored. |
| 131 | 2026-12-11 | Ground-up, level-by-level or pairwise work | Correction: the one-prime regrouping deleted. |
| 133 | 2026-12-11 | Coined words and a drifting lexicon | Correction: fields renamed. |
| 134 | 2026-12-11 | Bulk and noise where the minimum was asked | Correction: reinitialise around the events total. |
| 137 | 2026-12-11 | Testing or factoring numbers | Correction: never factor or test numbers. |
| 140 | 2026-12-11 | A second definition, name or path for one thing | Correction: one name for one thing. |
| 141 | 2026-12-11 | Coined words and a drifting lexicon | Correction: unclear field name; fields justified. |
| 148 | 2026-12-11 | An added construction, or an Equiv that bypasses the source and the transport | Correction: no added Lean for an illustration. |
| 150 | 2026-12-11 | Atoms, records and per-count primes brought back; Ground-up, level-by-level or pairwise work; Coined words and a drifting lexicon | Correction: atoms, records and the classical formula removed from the teaching surface. |
| 162 | 2026-12-12 | An added construction, or an Equiv that bypasses the source and the transport | Correction: tie on the plane first, then fold. |
| 166 | 2026-12-12 | An added construction, or an Equiv that bypasses the source and the transport | Correction: an Equiv that holds for any outside object is no tie. |
| 167 | 2026-12-12 | An added construction, or an Equiv that bypasses the source and the transport | Correction: an added restriction questioned; honesty demanded. |
| 175 | 2026-12-12 | The station's words in the stone; A second definition, name or path for one thing; The object-oriented frame abandoned | Correction: the stone speaks only the source's fields; station words move to the station's script. |
| 177 | 2026-12-12 | Applications inside the core | Correction: applications leave the core. |
| 181 | 2026-12-12 | A second definition, name or path for one thing | Correction: one fold read both ways, not a second move. |
| 183 | 2026-12-12 | Atoms, records and per-count primes brought back; A second definition, name or path for one thing | Correction: per-count primes removed; zero rules for per-count primes and for a second path. |

## Corrections per day

| Date | Author turns | Corrections | Warnings |
|---|---|---|---|
| 2026-12-08 | 20 | 1 | 3 |
| 2026-12-09 | 51 | 7 | 2 |
| 2026-12-10 | 41 | 9 | 1 |
| 2026-12-11 | 47 | 13 | 2 |
| 2026-12-12 | 25 | 7 | 1 |
| 2026-12-14 | 2 | 0 | 0 |
