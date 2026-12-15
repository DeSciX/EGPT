# Agent files for users of Rosetta

Three agent files for building and grading work on the Rosetta library (`Lean/AIM/Rosetta`) with a
coding model:

| File | Role |
|---|---|
| `rosetta-identity-builder.md` | builds a new application proof top down from the budget: typed constructions, inheritance from the source, existing contracts |
| `rosetta-builder.md` | the builder's workflow: plan first, self-grade by the grader's rubric, hand in with evidence |
| `rosetta-grader.md` | the strict rubric for the core, a sample or a tie, with the zero rules |

The owner of each text is the repository's working agent file of the same name under
`.claude/agents/`. `python3 make.py` writes these copies from the owners (session words replaced,
two rules of one machine left out); `python3 make.py --check` fails if a copy is not what its
owner now gives.

In this public copy, the three files are generated in the private source repository; `make.py` is
included for reference.

To use them with Claude Code, copy the three files into your project's `.claude/agents/`.
