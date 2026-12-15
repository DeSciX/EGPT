import Lean.Elab.Command
/-!
The reader of the three checks at the package's top (`axioms.lean`, `lawcheck.lean`,
`levelscan.lean`): WHICH CONSTANTS A CHECK READS is written once, here. This file is no module:
`tools/check.sh` writes its lines, from `open Lean in`, in front of a check's command (and prints
them for `tools/controls.sh`, which does the same in a control).
A MODULE IS PLACED BY ITS COMPILED FILE (`Lean.findOLean`, the path with its links resolved),
never by its name. Its FOLDER is that path with the module's own name taken off its end.
* LEAN'S: the file stands under the toolchain's library folder (`Lean.getLibDir`);
* THE FRAMEWORK'S OWN: its folder is the folder of the framework's root module `Rosetta`;
* THE PACKAGE'S OWN: its folder is the folder of the package's root module, which
  `tools/check.sh` gives in `ROSETTA_ROOT`.
A MODULE REACHES THE FRAMEWORK when it imports one of the framework's own, or a module that
reaches the framework.
THE MODULES READ are the package's own and every module that reaches the framework, but for Lean's
and the framework's own; the framework's own are read when the package is the framework (the two
folders are one).
THE CONSTANTS READ are every constant those modules declare, whatever its name, and every constant
of the file the check runs in (the lines of this file's own definitions among them).
WHAT IS NOT READ: a module outside the package's folder that imports no module of the framework
(an outside library's are such).
-/
open Lean in
/-- what a check reads: the modules, and each constant with its module (anonymous for the file the
check runs in); `isLeans` says whether a constant is declared in a module of Lean's -/
structure RosettaCheck.Read where
  modules : Array Name
  consts : Array (Name × Name × ConstantInfo)
  isLeans : Name → Bool

open Lean in
/-- read the environment as the header says -/
def RosettaCheck.read : CoreM RosettaCheck.Read := do
  let env ← getEnv
  let file (m : Name) : IO String := do return (← IO.FS.realPath (← Lean.findOLean m)).toString
  -- a module's folder: its compiled file's path, the module's name taken off its end
  let folderOf (m : Name) (p : String) : String :=
    (p.splitOn ("/" ++ "/".intercalate (m.components.map (·.toString)) ++ ".olean")).headD p
  let leans := (← IO.FS.realPath (← Lean.getLibDir (← Lean.getBuildDir))).toString ++ "/"
  let framework := folderOf `Rosetta (← file `Rosetta)
  let root := ((← IO.getEnv "ROSETTA_ROOT").getD "").toName
  let package ← if root.isAnonymous then pure "" else pure (folderOf root (← file root))
  let mods := env.header.moduleNames
  -- the place of each module: 1 Lean's, 2 the framework's own, 3 the package's own, 0 none of these
  let mut place : Array Nat := #[]
  for m in mods do
    let p ← file m
    place := place.push <|
      if p.startsWith leans then 1 else if folderOf m p == framework then 2
      else if folderOf m p == package then 3 else 0
  let mut reaches : Array Bool := place.map (· == 2)
  for _ in [0:mods.size] do
    let mut changed := false
    for i in [0:mods.size] do
      unless reaches[i]! do
        if env.header.moduleData[i]!.imports.any fun imp =>
            (env.getModuleIdx? imp.module).any fun j => reaches[j.toNat]! then
          reaches := reaches.set! i true; changed := true
    unless changed do break
  let mut modules : Array Name := #[]
  let mut consts : Array (Name × Name × ConstantInfo) := #[]
  for i in [0:mods.size] do
    if place[i]! == 3 || (place[i]! == 0 && reaches[i]!) || (place[i]! == 2 && framework == package) then
      modules := modules.push mods[i]!
      let md := env.header.moduleData[i]!
      for j in [0:md.constNames.size] do consts := consts.push (mods[i]!, md.constNames[j]!, md.constants[j]!)
  for (c, info) in env.constants.map₂.toList do consts := consts.push (.anonymous, c, info)
  let isLeans (c : Name) : Bool := (env.getModuleIdxFor? c).any fun i => place[i.toNat]! == 1
  return { modules, consts, isLeans }

open Lean in
/-- Recheck read declaration types and bodies with the kernel, including bodies inserted by
metaprograms without checking. Unsafe and partial executable bodies are excluded; their types are checked.
Safe proofs cannot use those bodies. An empty axiom list is not a kernel check. -/
def RosettaCheck.checkKernel (rd : RosettaCheck.Read) : CoreM Unit := do
  let env ← getEnv
  -- The environment already contains the declarations. Reject circular justification before
  -- using it to infer expression types; unsafe/partial executable definitions are not proofs.
  let safeBody (info : ConstantInfo) : Bool := !info.isUnsafe && match info with
    | .defnInfo d => d.safety == .safe
    | _ => true
  let mut pending := rd.consts.filter fun (_, _, info) => safeBody info && (info.value? (allowOpaque := true)).isSome
  for _ in [0:rd.consts.size + 1] do
    if pending.isEmpty then break
    let names : NameSet := pending.foldl (fun ns (_, c, _) => ns.insert c) {}
    let remaining := pending.filter fun (_, _, info) =>
      (info.type.getUsedConstants ++ ((info.value? (allowOpaque := true)).get!).getUsedConstants).any names.contains
    if remaining.size == pending.size then
      throwError "kernel audit CYCLE: circular declaration dependencies: {pending.map fun (_, c, _) => c}"
    pending := remaining
  for (_, c, info) in rd.consts do
    match Kernel.check env {} info.type with
    | .error _ => throwError "kernel audit TYPE: {c} failed kernel checking"
    | .ok ty =>
      match Kernel.whnf env {} ty with
      | .ok (.sort _) => pure ()
      | _ => throwError "kernel audit TYPE: {c} is not a type"
    if info.isUnsafe then continue
    if let .defnInfo d := info then
      if d.safety != .safe then continue
    if let some value := info.value? (allowOpaque := true) then
      match Kernel.check env {} value with
      | .error _ => throwError "kernel audit VALUE: {c} failed kernel checking"
      | .ok ty =>
        unless Kernel.isDefEqGuarded env {} ty info.type do
          throwError "kernel audit TYPE/VALUE: {c} has a value of a different type"
  logInfo m!"kernel audit: {rd.consts.size} declaration types and available safe bodies rechecked"
