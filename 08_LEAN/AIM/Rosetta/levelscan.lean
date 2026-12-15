import Lean.Elab.Command
import Rosetta
/-!
The level scan's reader, run on a compiled package by `tools/level_scan.py` through
`tools/check.sh` (the tool compares what this prints with the package's `LEVELS.json`).
WHAT IT READS is `read.lean`'s modules (the package's own, by the root module in `ROSETTA_ROOT`,
and every module that reaches the framework), but for each module whose name has a component
`Foundation`, in any package: every
constant of the others, whatever its name, a structure's fields (their projections), the
constructors and the compiler's own constants included. The constants of the file it runs in are
not read.
A CONSTANT STEPS when its type or its value holds one of these, at the type `Nat`, with `x` a
bound variable and `k` a numeral: `Nat.succ x`, `Nat.pred x`; `x + k`, `k + x`, `x - k` for `k` at
least one; `k * x`, `x * k` for `k` at least two (`HAdd.hAdd`, `HSub.hSub`, `HMul.hMul`, and
`Nat.add`, `Nat.sub`, `Nat.mul`).
A CONSTANT RECURSES when its type or its value names one of these, or the constant itself:
* a recursor of a recursive inductive type (a constant of the kernel's kind `rec`, as `Nat.rec`
  and `List.rec`);
* a compiled recursion: `<inductive type>.brecOn…`, `.below…`, `.binductionOn…`, `.ibelow…`, or
  a constant under `WellFounded` whose last name holds `fix`;
* an eliminator the scan does not read (a constant of a module not scanned whose statement
  concludes with one of its own arguments, applied; neither a `casesOn`, `Lean.isCasesOnRecursor`,
  nor a sparse one, `Lean.isSparseCasesOn`) whose value names one of the two above, or an
  eliminator that does: `Nat.recAux`, which the tactic `induction` writes, is one.
A match on a successor is read as a step: its matcher's type holds `x + 1`. NOT COUNTED AS
RECURSING are a sparse `casesOn` the compiler made (a case split), and a constant the compiler
made for an inductive type read (it has no declaration range of its own,
`Lean.findDeclarationRangesCore?`, and the nearest prefix of its name that has one is an inductive
type): the type's own `recOn`, `casesOn`, `below`, `brecOn` and size. Such a constant is still
read for a step.
A CANDIDATE is the declaration a constant that steps or recurses comes from: the constant itself
when a source file writes it (it has a declaration range of its own); the inductive type, for a
constructor; and, for a constant the compiler made, the nearest prefix of its name that a source
file writes. It prints one line for each:
`level scan candidate: <module, from the root, without it>:<name> <where>`. The name is as written
(a private name without its prefix, the root's namespace taken off); `<where>` lists `type` and
`value` (a step), `recursion`, and `made:<name>` for each constructor or compiler's constant under
it that steps or recurses.
WHAT IT DOES NOT READ: an `example` (the compiled module holds no constant for it); a step whose
numeral or whose variable stands behind a definition (`t + one`, `Nat.succ (id t)`); a step by
anything but the shapes above (`t + u`, `t / 2`, `2 ^ t`, `t <<< 1`); a bound the reader supplies
(`List.range fuel`); a module under a folder `Foundation`. The two controls of
`tools/controls.sh` (`level_scan_spellings`, `level_scan_recursions`) print each.
-/
open Lean Elab Command Meta in
run_cmd do
  let env ← getEnv
  let root := ((← IO.getEnv "ROSETTA_ROOT").getD "Rosetta").toName
  let rd ← liftCoreM RosettaCheck.read
  let lit (e : Expr) : Nat := ((e.nat?).orElse fun _ => e.rawNatLit?).getD 0
  let op (s : Expr) (h f : Name) : Option (Expr × Expr) :=
    if s.isAppOfArity h 6 && (s.getArg! 0).isConstOf ``Nat then some (s.getArg! 4, s.getArg! 5)
    else if s.isAppOfArity f 2 then some (s.getArg! 0, s.getArg! 1) else none
  let steps (e : Expr) : Bool := (e.find? fun s =>
    ((s.isAppOfArity ``Nat.succ 1 || s.isAppOfArity ``Nat.pred 1) && s.appArg!.isBVar)
    || ((op s ``HAdd.hAdd ``Nat.add).any fun (a, b) => (a.isBVar && lit b ≥ 1) || (lit a ≥ 1 && b.isBVar))
    || ((op s ``HSub.hSub ``Nat.sub).any fun (a, b) => a.isBVar && lit b ≥ 1)
    || ((op s ``HMul.hMul ``Nat.mul).any fun (a, b) => (a.isBVar && lit b ≥ 2) || (lit a ≥ 2 && b.isBVar))).isSome
  let compiled (k : Name) : Bool := match k with
    | .str p s => ((env.find? p matches some (.inductInfo _))
          && (s.startsWith "brecOn" || s.startsWith "below" || s.startsWith "binductionOn" || s.startsWith "ibelow"))
        || ((`WellFounded).isPrefixOf k && ((s.splitOn "fix").length > 1))
    | _ => false
  let scanned : NameSet := rd.consts.foldl (init := {}) fun acc (m, c, _) =>
    if m.isAnonymous || m.components.contains `Foundation then acc else acc.insert c
  let direct (k : Name) : Bool := compiled k || match env.find? k with
    | some (.recInfo r) => r.all.any fun t => match env.find? t with
      | some (.inductInfo i) => i.isRec
      | _ => false
    | _ => false
  let concludesWithArgument (e : Expr) : Bool :=
    let b := e.getForallBody
    b.getAppFn.isBVar && b.getAppNumArgs ≥ 1
  let unreadEliminator (k : Name) : Option ConstantInfo :=
    if scanned.contains k || isCasesOnRecursor env k || isSparseCasesOn env k then none
    else (env.find? k).filter fun info => concludesWithArgument info.type
  let uses (info : ConstantInfo) : Array Name :=
    ((info.value? (allowOpaque := true)).map (·.getUsedConstants)).getD #[]
  let eliminator (k : Name) : Bool := (unreadEliminator k).any fun info =>
    (uses info).any fun j => direct j || (unreadEliminator j).any fun info' => (uses info').any direct
  let recurses (c : Name) (e : Expr) : Bool := !isSparseCasesOn env c && e.getUsedConstants.any fun k =>
    k == c || direct k || eliminator k
  let mut read : Nat := 0
  let mut skipped : Nat := 0
  let mut found : Array (String × String) := #[]
  for (m, c, info) in rd.consts do
    if m.isAnonymous || m.components.contains `Foundation then continue
    read := read + 1
    let value? := info.value? (allowOpaque := true)
    let inType := steps info.type
    let inValue := (value?.map steps).getD false
    let mut recursion := recurses c info.type || (value?.map (recurses c)).getD false
    unless inType || inValue || recursion do continue
    -- the declaration the constant comes from
    let mut owner := c
    for _ in [0:c.components.length] do
      if let some (.ctorInfo k) := env.find? owner then owner := k.induct; break
      if (← findDeclarationRangesCore? owner).isSome then break
      if owner.getPrefix.isAnonymous then break
      owner := owner.getPrefix
    if recursion && owner != c && (env.find? owner matches some (.inductInfo _)) then
      recursion := false; skipped := skipped + 1
    let shown (n : Name) : String := ((privateToUserName n).replacePrefix root .anonymous).toString
    let layer := "/".intercalate ((m.replacePrefix root .anonymous).components.map (·.toString))
    if owner == c then
      if inType then found := found.push (s!"{layer}:{shown owner}", "type")
      if inValue then found := found.push (s!"{layer}:{shown owner}", "value")
      if recursion then found := found.push (s!"{layer}:{shown owner}", "recursion")
    else if inType || inValue || recursion then
      found := found.push (s!"{layer}:{shown owner}", s!"made:{((privateToUserName c).replacePrefix (privateToUserName owner) .anonymous)}")
  let keys := (found.map (·.1)).qsort (· < ·) |>.toList.eraseDups
  let lines := keys.map fun k =>
    s!"level scan candidate: {k} {",".intercalate ((found.filter (·.1 == k)).map (·.2) |>.qsort (· < ·)).toList.eraseDups}"
  logInfo m!"level scan: {read} constants read of {rd.modules.size} modules, those under a folder Foundation left out; {skipped} the compiler made for an inductive type read are not counted as recursing\n{"\n".intercalate lines}"
