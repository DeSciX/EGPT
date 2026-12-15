# The Champollion Method

Open `index.html` for the local interactive deck. Use the Previous/Next buttons or arrow keys;
use Source notes for each slide's declaration references. The player works without a server.

The authored source is `project/deck.json`, `project/deck.css`, and `project/slides/*.html`.
`python3 gen.py` assembles the player without modifying that source. Prior slides removed from
the active order remain on disk for editorial provenance. Do not run a historical generator
over this project.

## Teaching path

The opening now follows the author's translation setup: slide 2 restores the RH question
and cryptic textbook formula; slide 3 maps Champollion's languages to entropy/information,
the textbook symbols, and familiar statistics; slide 4 shows the existing line-and-residual
plot. Slide 5 explains the retained probability/information account and the exact whole-count
representation before asking how primes fill the whole numbers. A visual sequence turns whole unary marks into balls, tries pairs on 3 and 4, and lets the
student test equal groups for counts 2 through 16. Rotation preserves the count. An explicit
check of every smaller group size discovers prime labels, then recursive groups show 9 and 12.
Only after that sequence do prime tickets introduce the station. The station keeps the exact
arrangement picture and ordered recipe. A vocabulary toggle turns uses into ticket parts and
families into buses. Students can carry their checked arrangement directly from the workshop;
the adapter retains the same source record and groups references to its factor occurrences,
without recounting or factoring it again. The vocabulary selector keeps the row fixed.

The OO lesson binds the budget and inherits the source contracts. The whole-number RH example
shows the actual one-call Lean capstone, followed by the checked correspondence to the longer
statement: translate the distribution and aggregate readings, call their existing owners,
and retain the longer statement's record fields through their established proofs. Those
record fields are not a deficiency or an added requirement for Rosetta's own theorem.
Expandable panels explain the correspondence without crowding the first reading.

The textbook notation follows the construction. The Napier count/stream/top-form example
illustrates definitional equality and inverse maps. Interactive views also let the student
choose a cell, vary the parameter binding, and read distributions at different folds.

## Calculation and proof

`project/station-model.js` is an exact-integer teaching illustration of
`Rosetta/Foundation/Basics.lean::multichooseRow` and the source's length/sum readings. It uses
BigInt for counts. `project/deck-interactions.js` owns display behavior. Neither file is part of
the Lean core or a replacement for its proofs. The budget-binding card illustrates a rule;
it does not run Lean in the browser.

Run `node --test project/station-model.test.mjs project/deck-interactions.test.mjs` from this directory for model and event-wiring checks. The interaction harness does not render a browser.
`node --check project/deck-interactions.js` checks its JavaScript syntax.
`validation-manifest.json` records the code/document snapshot and validation provenance.
Previous proof-check counts are dated historical receipts, not a new compilation claim.

For the proof-building workflow see `../Rosetta/README.md` and the agent file
`Lean/AIM/RosettaAgents/rosetta-identity-builder.md`. For the exact sample statement read
`../RosettaSamples/RosettaSamples/WholeNumberRH.lean::RiemannHypothesisWN`; its header records the
three contracts and distinguishes the general covariance identity from the source distribution.
