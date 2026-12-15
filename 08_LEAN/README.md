# 08_LEAN — the Lean source

`Archive/`, `PPNP/` and the other files at this folder's root mirror the `Lean/` directory of the
public repository **github.com/DeSciX/egpt-lean**, branch **`lean-archive-proofs`**, at commit
**`6a2769f8bb94c851070c6cf03b0e90da7c0917f2`** (3 September 2026), byte for byte. `EGPT/`, `AIM/`
(the `Rosetta*` folders and `LongWay/`) and `PROOF_CHAINS.md` are the author's research tree of 15 December 2026 (Lean
v4.36.0, Mathlib at commit `6c9a0a07bbbce9b0205b16c83a17b8458f4bcdf9`). `CHECKSUMS.txt` at the
root of this collection carries the hash of each file.

A path `Lean/X` in that repository, in the debate record, in Maxi's memories or in the Rosetta
and LongWay documents is `08_LEAN/X` here; `Lean/AIM/X` is `08_LEAN/AIM/X`. `AIM/RosettaRecord/` and the two
performance reviews keep the paths they had when written: their `Lean/Rosetta…/` and `Lean/LongWay/` are
`08_LEAN/AIM/Rosetta…/` and `08_LEAN/AIM/LongWay/`.

## What is in it

| Folder | What it is |
|---|---|
| `EGPT/` | The current proof tree, `EntropyNat` era. The three capstones: `P_eq_NP` in `EGPT/InformationTheory/Complexity/SetRFL.lean`, `P_eq_NP_info` in `Complexity/PPNP.lean`, `P_eq_NP_info_standard` in `Traditional/Complexity/StandardComplexity.lean`. `IIDParticleSource`, the i.i.d. coin stream everything is built from, is declared in `AIM/LongWay/LongWay/Source/Source.lean`, with a budget argument. `EGPT/InformationTheory/Isomorphisms/` is the bijection chain, spelled out link by link. |
| `Archive/` | The debate-era proof tree, `ParticlePath` era: the code the 18.313x debate was about. `Archive/NumberTheory/Core.lean` is where `equivParticlePathToNat : ParticlePath ≃ ℕ` lives. When a debate record or a memory names a file that is not where it says, this migration is usually why; check both trees. |
| `PPNP/` | The earliest proof sketches, kept as history. |
| `AIM/Rosetta/` | The Rosetta library: `README.md`, `GUIDE.md`, `PLAYBOOK.md`, and the two model performance reviews. |
| `AIM/RosettaSamples/`, `AIM/RosettaBridge/` | Laws written with Rosetta (Napier, Planck, whole-number RH), and the bridge to Mathlib. |
| `AIM/RosettaShowcase/`, `AIM/RosettaDeck/`, `AIM/RosettaRecord/` | The showcase's cards, record and kernel check; the slide deck and its player; the record of the six days of work. |
| `AIM/RosettaAgents/` | The agent files for users of Rosetta. |
| `AIM/LongWay/` | Four proofs coded the long way (whole-number RH, Planck's law to the fluid law, E = mc², the inverse-square law); it requires `EGPT/`. |
| `PROOF_CHAINS.md` | The three chains, capstone theorems, axiom table and file map. |

The private-tree build reports of 15 May 2026 — the axiom closure listed per theorem — are in
`06_LEAN_MATHLIB/lean_source/`; they were generated from the same source and are the record the
chronology cites.

## Building it

The standard is the kernel, not this folder. To check any claim about a theorem, build it:

```
git clone -b lean-archive-proofs https://github.com/DeSciX/egpt-lean.git
cd EGPT-Lean/Lean && lake build
```

Then, in a scratch file importing the capstone, `#print axioms P_eq_NP` and read what the kernel
says. The expected closure for the three capstones is `{propext, Quot.sound}`.

The trees from the research side build in place, with the toolchain each `lean-toolchain` names:

```
cd 08_LEAN/EGPT && lake exe cache get && lake build
cd ../AIM/LongWay && lake exe cache get && lake build && lake env lean axioms.lean
```
