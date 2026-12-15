import Lean.Elab.Command
import Rosetta
/-!
The law check, run on a package that holds laws (`tools/check.sh <shadow> lawcheck.lean <root
module>`). `ROSETTA_LAWS` holds the laws to check, by name, separated by spaces: each a constant
of type `Rosetta.Source.Law`, or a law declared by its constructions (a constant of type
`Rosetta.Built`).
WHAT IT READS is `read.lean`'s: every constant of every module read and of the file it runs in,
whatever its name (a private name is read as it is written, `Lean.privateToUserName`). It is run
on a package that is not the framework, so the framework's own modules are not read.
THE CLAUSES CLASS AND NAMES ARE AN ALLOWLIST. WHAT HOLDS A SOURCE is `Rosetta.Source`,
`Rosetta.RosettaStone` and each class of stones. A CLASS OF STONES is a structure read that has
no index, two parameters at most, each a `Nat` (the dimensions and the folds); one parent, which
holds a source at exactly its own parameters; and no field but that parent. The script
is independent of the parameters. With one parameter only the folds vary; the dimensions are fixed. A constant NAMES A SOURCE when a constant that holds
a source occurs in it.
JUDGED WITH ITS TYPE, and not by itself, is a constant the compiler made for an inductive type
read: a constructor, a recursor (the kernel's two kinds), an auxiliary recursor
(`Lean.isAuxRecursor`), a `noConfusion` (`Lean.isNoConfusion`) and a structure's projection
(`Lean.Environment.isProjectionFn`). The check prints how many.
It stops, by the clause named, when:
* TYPED: a name given is not declared, or is neither a `Source.Law` written by its field nor a `Built`;
* NAMESPACE: a constant read stands in a namespace of the framework (`Rosetta.`);
* CLASS: an inductive type read (a structure is one) whose own type or a constructor's type names a source is not a class of stones;
* NAMES: any other constant read (a definition, an axiom, an opaque constant, a theorem) names a source in its type, or, when it is no theorem, in its value, other than in these two places: a binder of a theorem or of an instance; a conclusion that is what holds a source, applied to arguments that name none;
* FORMS: a constant read names the constructor of `Rosetta.Forms`; or a constant read whose type is `Rosetta.Forms` once its definitions are unfolded is neither `Rosetta.Stone.forms` nor written by `Rosetta.Built.forms`.
What a law lists as its members is typed (`Rosetta.Source.Law`, the field `members`, a list of
`Rosetta.Source.Member`), so this check has no clause for it. Forms held inside another type (a
pair, a function's value) and assumed by an axiom are read by no clause here: the axiom audit
reads the same constants and stops on the axiom, whatever its name and its module
(`tools/check.sh <shadow> axioms.lean <root module>`, its line `AXIOM`; the controls
`controls/axioms_pair_underscore.lean` and `controls/axioms_pair_other_namespace.lean`).
-/
open Lean Elab Command Meta in
run_cmd do
  let env ← getEnv
  let laws := ((← IO.getEnv "ROSETTA_LAWS").getD "").splitOn " " |>.filter (· ≠ "") |>.map String.toName
  let mut typed : Array Name := #[]
  for c in laws do
    let some info := env.find? c | throwError "law check TYPED: {c} is not declared"
    if info.type.isConstOf ``Rosetta.Source.Law then
      let some v := info.value? | throwError "law check TYPED: {c} has no value"
      unless v.isAppOfArity ``Rosetta.Source.Law.mk 1 do
        throwError "law check TYPED: {c} is not written by the field of `Source.Law`"
    else unless info.type.isAppOf ``Rosetta.Built do
      throwError "law check TYPED: {c} is neither a `Source.Law` nor a `Built`"
    typed := typed.push c
  let rd ← liftCoreM RosettaCheck.read
  liftCoreM <| RosettaCheck.checkKernel rd
  let ctor := (getStructureCtor env ``Rosetta.Forms).name
  -- what holds a source: the source, the stone, and, to a fixed point, each class of stones
  let mut holds : NameSet := (NameSet.empty.insert ``Rosetta.Source).insert ``Rosetta.RosettaStone
  let mut classes : Array Name := #[]
  let mut notClass : Array Name := #[]
  for _ in [0:rd.consts.size + 1] do
    let mut changed := false
    notClass := #[]
    for (_, c, info) in rd.consts do
      let .inductInfo i := info | continue
      if holds.contains c then continue
      let h := holds
      let uses := i.type.getUsedConstants ++ i.ctors.toArray.flatMap fun k =>
        ((env.find? k).map (·.type.getUsedConstants)).getD #[]
      unless uses.any h.contains do continue
      let natParams ← liftTermElabM <| forallTelescope i.type fun xs _ =>
        xs.allM fun x => do return (← inferType x).isConstOf ``Nat
      let parents := getStructureParentInfo env c
      let fields := if isStructure env c then getStructureFields env c else #[]
      let shapeOK := isStructure env c && i.numIndices == 0 && i.numParams ≤ 2 && natParams
          && parents.size == 1 && h.contains parents[0]!.structName
          && fields.size == 1 && (isSubobjectField? env c fields[0]!).isSome
      let bound ← if !shapeOK then pure false else liftTermElabM do
        let ct := (← getConstInfoCtor i.ctors.head!).type
        forallTelescope ct fun xs _ => do
          if xs.size != i.numParams + 1 then return false
          let parent ← whnf (← inferType xs[i.numParams]!)
          let args := parent.getAppArgs
          let params := xs.extract 0 i.numParams
          if parent.isAppOf ``Rosetta.RosettaStone then
            if args.size != 6 then return false
            -- The vocabulary is fixed before either of the object's dimensions is supplied.
            if (args.extract 0 4).any (fun e => params.any fun x => e.containsFVar x.fvarId!) then
              return false
            if params.size == 2 then return args[4]! == params[0]! && args[5]! == params[1]!
            if params.size == 1 then return !args[4]!.hasFVar && args[5]! == params[0]!
            return !args[4]!.hasFVar && !args[5]!.hasFVar
          else if parent.isAppOf ``Rosetta.Source then
            if args.size != 1 then return false
            if params.size == 2 then return args[0]! == (← mkMul params[0]! params[1]!)
            if params.size == 1 then return args[0]! == params[0]!
            return !args[0]!.hasFVar
          else
            -- A derived parent already passed this check; pass its parameters unchanged.
            return args == params
      if shapeOK && bound then
        holds := holds.insert c; classes := classes.push c; changed := true
      else notClass := notClass.push c
    unless changed do break
  let naming (e : Expr) (h : NameSet) : Bool := e.getUsedConstants.any h.contains
  let mut strays : Array Name := #[]
  let mut named : Array Name := #[]
  let mut made : Nat := 0
  let mut formsConsts : Array Name := #[]
  let mut notProduced : Array Name := #[]
  let mut writers : Array Name := #[]
  for (_, c, info) in rd.consts do
    let h := holds
    let used := info.type.getUsedConstants ++ ((info.value? (allowOpaque := true)).map (·.getUsedConstants)).getD #[]
    if used.contains ctor then writers := writers.push c
    -- the constant's type, under its binders, with its definitions unfolded
    let isForms ← liftTermElabM <| forallTelescopeReducing info.type fun _ b => do
      return (← whnf b).isAppOf ``Rosetta.Forms
    if isForms then
      formsConsts := formsConsts.push c
      let body := ((info.value? (allowOpaque := true)).getD (mkConst c)).getLambdaBody
      let typedValue ← liftTermElabM do
        let some value := info.value? (allowOpaque := true) | return false
        isDefEq (← inferType value) info.type
      unless typedValue && (body.isConstOf ``Rosetta.Stone.forms || body.isAppOf ``Rosetta.Built.forms) do
        notProduced := notProduced.push c
    if (`Rosetta).isPrefixOf (privateToUserName c) then strays := strays.push c
    if info matches .inductInfo _ then continue
    if (info matches .ctorInfo _) || (info matches .recInfo _) || isAuxRecursor env c
        || isNoConfusion env c || env.isProjectionFn c then
      made := made + 1; continue
    let isThm := info matches .thmInfo _
    let free := isThm || (← liftCoreM <| Meta.isInstance c)
    let (inBinder, inConclusion) ← liftTermElabM <| forallTelescopeReducing info.type fun xs b => do
      let mut inBinder := false
      for x in xs do
        if naming (← inferType x) h then inBinder := true
      let applied := (b.getAppFn.constName?).any h.contains && b.getAppArgs.all (!naming · h)
      return (inBinder, naming b h && !applied)
    let inValue := !isThm && ((info.value? (allowOpaque := true)).any (naming · h))
    if (inBinder && !free) || inConclusion || inValue then named := named.push c
  let names (a : Array Name) := ", ".intercalate ((a.qsort Name.lt).toList.map (·.toString))
  logInfo m!"law check: {typed.size} typed: {names typed}"
  logInfo m!"law check: {rd.consts.size} constants read, none left out, of this file and of {rd.modules.size} modules: {names rd.modules}"
  logInfo m!"law check: {made} of them the compiler made for an inductive type read (a constructor, a recursor, an auxiliary recursor, a noConfusion, a projection): judged with their type"
  logInfo m!"law check: {strays.size} constants read in a namespace of the framework: {names strays}"
  logInfo m!"law check: {classes.size} classes of stones read: {names classes}"
  logInfo m!"law check: {notClass.size} types read that name a source or a stone and are not a class of stones: {names notClass}"
  logInfo m!"law check: {named.size} other constants read that name a source or a stone outside a theorem's or an instance's binder and outside a conclusion that is one, applied: {names named}"
  logInfo m!"law check: {formsConsts.size} constants read of the type Rosetta.Forms, {notProduced.size} neither Rosetta.Stone.forms nor written by Rosetta.Built.forms: {names notProduced}"
  logInfo m!"law check: {writers.size} constants read name the constructor of Rosetta.Forms: {names writers}"
  unless strays.isEmpty do throwError "law check NAMESPACE: a constant read stands in a namespace of the framework"
  unless notClass.isEmpty do throwError "law check CLASS: a type read names a source or a stone and is not a class of stones"
  unless named.isEmpty do throwError "law check NAMES: a constant read names a source or a stone outside a class of stones"
  unless writers.isEmpty do throwError "law check FORMS: a constant read names the constructor of Rosetta.Forms"
  unless notProduced.isEmpty do throwError "law check FORMS: a constant read of the type Rosetta.Forms is neither Rosetta.Stone.forms nor written by Rosetta.Built.forms"
