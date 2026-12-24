import Lake
open Lake DSL

-- Staged chain 3: not part of the compiled core. It requires the core; the core never requires it.
package «chain3» where
  leanOptions := #[
    ⟨`autoImplicit, false⟩
  ]

@[default_target]
lean_lib Chain3 where
  srcDir := "."
  roots := #[`SATLanguage, `StandardComplexity]

require egpt from "../../EGPT"
