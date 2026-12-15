import Lake
open Lake DSL

/-- The samples that ship with Rosetta: each is a translation problem done with the framework.
This package requires the framework (the `require` line below). -/
package «rosetta-samples» where
  leanOptions := #[
    ⟨`autoImplicit, false⟩
  ]

@[default_target]
lean_lib RosettaSamples where
  srcDir := "."

require rosetta from "../Rosetta"
