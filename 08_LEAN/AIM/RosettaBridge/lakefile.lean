import Lake
open Lake DSL

/-- The bridge: this package requires Rosetta, its samples and Mathlib (the three `require` lines
below). What it holds: `README.md`. -/
package «rosetta-bridge» where
  leanOptions := #[
    ⟨`autoImplicit, false⟩
  ]

@[default_target]
lean_lib RosettaBridge where
  srcDir := "."

require rosetta from "../Rosetta"
require «rosetta-samples» from "../RosettaSamples"
require mathlib from git "https://github.com/leanprover-community/mathlib4.git" @ "6c9a0a07bbbce9b0205b16c83a17b8458f4bcdf9"
