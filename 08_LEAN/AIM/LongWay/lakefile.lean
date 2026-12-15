import Lake
open Lake DSL

/-- Four proofs coded the long way, with their extensions. This package requires the EGPT library
(`../../EGPT`) and Mathlib from the folder the library names. What it holds: `README.md`. -/
package «longway» where
  leanOptions := #[
    ⟨`autoImplicit, false⟩
  ]

@[default_target]
lean_lib LongWay where
  srcDir := "."

require egpt from "../../EGPT"
require mathlib from git "https://github.com/leanprover-community/mathlib4.git" @ "6c9a0a07bbbce9b0205b16c83a17b8458f4bcdf9"
