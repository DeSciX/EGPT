# The kernel check's sources and its cache

The cache folder is `C = <work tree>/../_build/RosettaKernel` (`kernel/tools/paths.sh` owns the path). It is
outside every repository and holds nothing written here by hand:

| In C | What |
|---|---|
| `fetched/lean4export`, `fetched/nanoda_lib` | the two clones below |
| `cargo-home/` | the cargo home: the crates.io registry copy of the crates below |
| `target/` | cargo output: `release/nanoda_bin` (the stock checker), `release/rosetta_check_native` (the wrapper, native) |
| `target-remap/` | cargo output with machine paths remapped: `wasm32-unknown-unknown/release/rosetta_check.wasm`, the shipped checker |
| `exporter-build/` | `Export.olean`, `Export.ilean`: the exporter's one module, compiled |
| `export/` | the whole export, the one-declaration export (`rosetta_oneLaw.ndjson`), their side lists, Lean's version and githash |
| `tampered/` | the falsified control (and the earlier test controls) |
| `logs/` | build and check logs; `kc_facts.json` |
| `shots/` | headless screenshots of the page's kernel instrument |

## Fetched repositories

| Repository | URL | Commit | Licence (its LICENSE file) |
|---|---|---|---|
| lean4export (the exporter) | https://github.com/leanprover/lean4export | `26cd00e9c7aee06dffe313226ada0edafb58a717` | Apache License, Version 2.0, January 2004 |
| nanoda_lib (the checker) | https://github.com/ammkrn/nanoda_lib | `7aa17cf6d5aca6a298db935f5a317076db2d1e25` | Apache License, Version 2.0, January 2004 (Cargo.toml: `license = "Apache-2.0"`) |

Both are used unchanged. The driver `exporter/RosettaExport.lean` is ours; it imports the stock `Export` module.

## Crates (from `checker-wrap/Cargo.lock`)

`rosetta_check` 0.1.0 (ours, this folder) depends on `nanoda_lib` 0.4.33 (path, the clone above) and
`serde_json`. The crates.io packages locked:

| Crate | Version |
|---|---|
| autocfg | 1.5.1 |
| equivalent | 1.0.3 |
| hashbrown | 0.17.2 |
| indexmap | 2.14.2 |
| itoa | 1.0.19 |
| memchr | 2.8.4 |
| num-bigint | 0.5.1 |
| num-integer | 0.1.47 |
| num-traits | 0.2.19 |
| proc-macro2 | 1.0.107 |
| quote | 1.0.47 |
| rustc-hash | 1.1.0 |
| semver | 1.0.28 |
| serde | 1.0.230 |
| serde_core | 1.0.230 |
| serde_derive | 1.0.230 |
| serde_json | 1.0.157 |
| syn | 3.0.10 |
| unicode-ident | 1.0.27 |
| zmij | 1.0.23 |

`nanoda_bin` is built from the clone's own `Cargo.lock`, which locks its own crate set in `C/cargo-home`.

## Fetching the cache again

With `KS` this `kernel/` folder and `C` the cache folder (toolchain: rustc 1.94.0, cargo 1.94.0, target
`wasm32-unknown-unknown`; Lean from `Lean/AIM/Rosetta/web/lean-toolchain`, v4.36.0):

```sh
mkdir -p $C/fetched $C/logs $C/export $C/tampered $C/exporter-build $C/shots
git clone https://github.com/leanprover/lean4export $C/fetched/lean4export
git -C $C/fetched/lean4export checkout 26cd00e9c7aee06dffe313226ada0edafb58a717
git clone https://github.com/ammkrn/nanoda_lib $C/fetched/nanoda_lib
git -C $C/fetched/nanoda_lib checkout 7aa17cf6d5aca6a298db935f5a317076db2d1e25
# the exporter's module, under the Lean lock (kernel/tools/with_lean_lock.sh)
~/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean --root=$C/fetched/lean4export \
  -o $C/exporter-build/Export.olean -i $C/exporter-build/Export.ilean $C/fetched/lean4export/Export.lean
# the stock checker
CARGO_HOME=$C/cargo-home CARGO_TARGET_DIR=$C/target cargo build --release --manifest-path $C/fetched/nanoda_lib/Cargo.toml
# the wrapper, native
CARGO_HOME=$C/cargo-home CARGO_TARGET_DIR=$C/target cargo build --release --bin rosetta_check_native --manifest-path $KS/checker-wrap/Cargo.toml
# the wrapper, WebAssembly, machine paths remapped (the shipped checker)
RUSTFLAGS="-C link-arg=-zstack-size=33554432 --remap-path-prefix=$HOME=/home --remap-path-prefix=$C/cargo-home=/cargo-home --remap-path-prefix=$C/fetched/nanoda_lib=/nanoda_lib --remap-path-prefix=$KS/checker-wrap=/checker-wrap" \
  CARGO_HOME=$C/cargo-home CARGO_TARGET_DIR=$C/target-remap cargo build --offline --release --lib --target wasm32-unknown-unknown --manifest-path $KS/checker-wrap/Cargo.toml
```

`checker-wrap/Cargo.toml` names the clone by its absolute path in `C`. `sh Lean/AIM/Rosetta/tools/kernel_check.sh`
takes the checker from `$C/target-remap/wasm32-unknown-unknown/release/rosetta_check.wasm`, copies it to
`page/kernel/rosetta_check.wasm` and records its sha256 in `RECORD.json` `kernelCheck`.
