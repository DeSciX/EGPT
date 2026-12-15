import Lake
open Lake DSL

package «rosetta» where
  leanOptions := #[
    ⟨`autoImplicit, false⟩
  ]

@[default_target]
lean_lib Rosetta where
  srcDir := "."
