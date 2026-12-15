import Export
open Lean

/-- Driver over the stock lean4export `Export` module (unchanged): load one root module, take
every constant whose defining module's name has the given prefix, and dump each with its
closure. Also writes a side list `name<TAB>module` of every constant of the environment, so the
export's declarations can be counted by owner.
Usage: RosettaExport <root module> <module prefix> <side list path> [-- const ...] -/
def main (args : List String) : IO Unit := do
  initSearchPath (← findSysroot)
  let (pre, post) := args.span (· != "--")
  let [root, pfx, side] := pre | throw <| IO.userError "usage: <root> <prefix> <side list> [-- const ...]"
  let rootN := Syntax.decodeNameLit ("`" ++ root) |>.get!
  let pfxN := Syntax.decodeNameLit ("`" ++ pfx) |>.get!
  let env ← importModules #[{ module := rootN }] {}
  let mods := env.header.moduleNames
  let mut own : Array Name := #[]
  let mut lines : Array String := #[]
  for (n, _) in env.constants.toList do
    match env.getModuleIdxFor? n with
    | some idx =>
      let m := mods[idx.toNat]!
      lines := lines.push s!"{n.toString (escape := false)}\t{m}"
      if pfxN.isPrefixOf m then own := own.push n
    | none => lines := lines.push s!"{n.toString (escape := false)}\t?"
  IO.FS.writeFile side (String.intercalate "\n" (lines.qsort (· < ·)).toList ++ "\n")
  let ownSorted := own.qsort (fun a b => a.toString < b.toString)
  let constants : Array Name := match post.tail? with
    | some cs => cs.toArray.map fun c => Syntax.decodeNameLit ("`" ++ c) |>.get!
    | none => ownSorted
  IO.eprintln s!"environment constants: {lines.size}; in modules under {pfx}: {own.size}; requested: {constants.size}"
  M.run env do
    let _ ← initState env []
    dumpMetadata
    for c in constants do
      modify (fun st => { st with noMDataExprs := {} })
      dumpConstant c
