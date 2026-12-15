# RosettaShowcase

**The page builder is frozen.** The last commit of `page/` is printed by `git log -1 --format='%h %cs' -- Lean/AIM/RosettaShowcase/page` (from the repository's root), and `node page/check.mjs` prints a line that opens with `check.mjs could not compute the slots`: `page/build.mjs` and `page/check.mjs` expect the JavaScript port of the earlier library (the git tag `rosetta-full-2026-12-10`) and one manifest with the page's front in it (`grep -n "manifest.front" page/build.mjs`).

**The cards and the front.** `MANIFEST.json` holds the framework's cards; the samples' cards are `../RosettaSamples/CARDS.json`. `FRONT.json` is the page's front, the frozen page's own content: its key `front` holds the prose and its key `background` the reading list (`python3 -c "import json; print(list(json.load(open('FRONT.json'))))"`). The top of `RECORD.json` is the record of the gates at the commit and date its fields `commit` and `date` name; its `kernelCheck` is rewritten by each run of `../Rosetta/tools/kernel_check.sh`, which uses the tools under `kernel/`.

The showcase page of the Rosetta library ("Solving Is Translation") and the kernel check behind its
"Check the proofs here" instrument. `MANIFEST.json` says what the page must hold; `page/build.mjs` builds it
from the manifest, `RECORD.json` and the files under `Lean/AIM/Rosetta`, cutting every Lean declaration it shows
from its source by name (as it was written for the earlier library: see the first paragraph). The files of this folder are outside the library's package: the library's import gate reads the folder it is given
(`python3 ../Rosetta/tools/import_gate.py ../Rosetta --skip web`).

## The two commands

```sh
sh Lean/AIM/Rosetta/tools/kernel_check.sh      # after sh Lean/AIM/Rosetta/tools/build.sh; writes RECORD.json kernelCheck and page/kernel/
node Lean/AIM/RosettaShowcase/page/build.mjs   # writes page/dist/
```

`node page/check.mjs` reports each slot's state; `node page/src/check-default.mjs` checks the built page.

## Layout

| Path | What |
|---|---|
| `MANIFEST.json` | the framework's sections and slots; the samples' slots are `../RosettaSamples/CARDS.json` |
| `FRONT.json` | the page's front |
| `RECORD.json` | the compiler's record; `kernelCheck` is written by `kernel_check.sh` |
| `page/build.mjs`, `page/check.mjs`, `page/src/` | the page's builder, slot report and sources |
| `page/kernel/rosetta_check.wasm`, `page/kernel/rosetta_check.mjs` | the shipped WebAssembly checker and its glue |
| `kernel/exporter/RosettaExport.lean` | the driver over the stock lean4export `Export` module |
| `kernel/checker-wrap/` | the `rosetta_check` crate over nanoda_lib (Cargo.toml, Cargo.lock, src/) |
| `kernel/tools/` | the kernel check's steps; `paths.sh` owns the cache folder's path |
| `kernel/SOURCES.md` | the fetched repositories, the crates, and how to fetch the cache again |

## Generated, not versioned

`page/dist/` (the built page) and `page/kernel/*.ndjson` (the exports and the falsified control, copied by
`kernel_check.sh` from the cache folder `../../../_build/RosettaKernel`; `RECORD.json` holds each one's sha256).
The clones, the cargo home, the builds, the exports and the logs live in the cache folder (`kernel/SOURCES.md`).
