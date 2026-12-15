import Lean.Elab.Command
import Rosetta
/-!
The unpaid list, run on a package that holds scripts (`tools/check.sh <shadow> owed.lean <root
module>`). `ROSETTA_SCRIPTS` holds the scripts, by name, separated by spaces. For each script, in
the order given, and for each word of its law, in the order the law declares its words, it
prints one line for a text typed by hand with nothing claimed for it (`Script.isTyped`), then one
line for a text that writes a constant it has not allocated (`Script.owed`), then, for each slot
of its law, in the order declared, one line for a slot the script gives the empty string for its
name (`unnamed:`). The words and the slots are read from the script's own type. The caller compares what this prints with its reviewed list.
-/
open Lean Elab Command in
run_cmd do
  let env ← getEnv
  let scripts := ((← IO.getEnv "ROSETTA_SCRIPTS").getD "").splitOn " " |>.filter (· ≠ "") |>.map String.toName
  for s in scripts do
    let some info := env.find? s | throwError "unpaid list: {s} is not declared"
    unless info.type.isAppOf ``Rosetta.Script do throwError "unpaid list: {s} is not a `Script`"
    let some k := info.type.getAppArgs[0]!.constName? | throwError "unpaid list: the words of {s} are not a declared type"
    let some (.inductInfo ki) := env.find? k | throwError "unpaid list: {k} is not an inductive type"
    let mut cmd := s!"#eval (do\n"
    for c in ki.ctors do
      cmd := cmd ++ s!"  if Rosetta.Script.isTyped {s} {c} then IO.println (\"typed: \" ++ Rosetta.Script.name {s} ++ \": {c.getString!}\")\n"
    for c in ki.ctors do
      cmd := cmd ++ s!"  if !(Rosetta.Script.owed {s} {c}).isEmpty then IO.println (\"owed: \" ++ Rosetta.Script.name {s} ++ \": {c.getString!}: \" ++ \" \".intercalate (Rosetta.Script.owed {s} {c}))\n"
    if let some (.inductInfo vi) := info.type.getAppArgs[1]!.constName?.bind env.find? then
      for v in vi.ctors do
        cmd := cmd ++ s!"  if Rosetta.Script.slot {s} {v} == \"\" then IO.println (\"unnamed: \" ++ Rosetta.Script.name {s} ++ \": {v.getString!}\")\n"
    cmd := cmd ++ "  : IO Unit)"
    match Parser.runParserCategory env `command cmd with
    | .error e => throwError "unpaid list: {e}"
    | .ok stx => elabCommand stx
