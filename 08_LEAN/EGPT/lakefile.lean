import Lake
open Lake DSL

package «egpt» where
  leanOptions := #[
    ⟨`autoImplicit, false⟩
  ]

@[default_target]
lean_lib InformationTheory where
  srcDir := "."

require mathlib from git "https://github.com/leanprover-community/mathlib4.git" @ "6c9a0a07bbbce9b0205b16c83a17b8458f4bcdf9"
