import Lean.Elab.Command
import Rosetta
/-!
The axiom audit, run on a package (`tools/check.sh <shadow> axioms.lean <root module>`).
WHAT IT READS is `read.lean`'s: every constant of every module read and of the file it runs in,
whatever its name (the package's own modules, by the root module `tools/check.sh` gives in
`ROSETTA_ROOT`, and every module that reaches the framework).
EVERY CONSTANT READ IS AUDITED (`Lean.collectAxioms`, which follows everything the constant
depends on, read or not). One that depends on `Classical.choice`, on `sorryAx`, or on any axiom
other than `propext` and `Quot.sound` is printed on a line `AXIOM` and the file fails.
ONE KIND IS AUDITED FOR LESS: a program of the elaborator, which is a constant that is neither a
theorem nor an axiom and whose type names a constant under `Lean` declared in a module of Lean's
(the ring step's reader and the checks of the build are such). It may depend on
`Classical.choice` and on nothing else outside `propext` and `Quot.sound`; a program writes a
proof term and is no part of it, and the terms it writes are constants and are audited in full.
The controls: `controls/axioms_*.lean`, and the control `axioms_module` of `tools/controls.sh`.
-/
open Lean Elab Command in
run_cmd do
  let rd ← liftCoreM RosettaCheck.read
  liftCoreM <| RosettaCheck.checkKernel rd
  let mut bad : Nat := 0
  let mut programs : Array Name := #[]
  for (_, c, info) in rd.consts do
    let program := !(info matches .thmInfo _) && !(info matches .axiomInfo _)
      && info.type.getUsedConstants.any fun k => (`Lean).isPrefixOf k && rd.isLeans k
    if program then programs := programs.push c
    let ax ← liftCoreM <| Lean.collectAxioms c
    let extra := ax.filter fun a =>
      a != ``propext && a != ``Quot.sound && !(program && a == ``Classical.choice)
    if !extra.isEmpty then
      bad := bad + 1
      logInfo m!"AXIOM {c}: {extra}"
  logInfo m!"axiom audit: modules read: {rd.modules.size}: {rd.modules.qsort Name.lt}"
  logInfo m!"axiom audit: programs of the elaborator, audited but for Classical.choice: {programs.size}: {programs.qsort Name.lt}"
  logInfo m!"axiom audit: {rd.consts.size} constants read, none left out, of {rd.modules.size} modules and this file; {bad} outside propext and Quot.sound"
  if bad != 0 then throwError "axiom audit failed"
