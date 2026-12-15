import RosettaBridge
/-! What each tie of the bridge stands on. The bridge is the classical side: `Classical.choice`
may appear here, and is reported, not refused. `sorryAx` is refused. -/
open Lean Elab Command in
run_cmd do
  let env ← getEnv
  let mut n : Nat := 0
  let mut withChoice : Array Name := #[]
  for (c, _) in env.constants.toList do
    if (`RosettaBridge).isPrefixOf c && !c.isInternal then
      n := n + 1
      let ax ← liftCoreM <| Lean.collectAxioms c
      if ax.contains ``sorryAx then throwError "bridge: {c} depends on sorryAx"
      if ax.contains ``Classical.choice then withChoice := withChoice.push c
  logInfo m!"bridge: {n} declarations, none on sorryAx; {withChoice.size} carry Classical.choice: {withChoice.qsort Name.lt}"
