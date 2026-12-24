import Lean.Elab.Command
import Rosetta.Forms
import Rosetta.Source
import Rosetta.InterfaceNames

/-!
# The form check: a check of the build

It reads the forms of a law on an interface's names (a constant of type `Forms`, or a function
from the terms to their texts), the interface (a structure), the enumeration of its members, a
table that gives each slot the constant it reads, and the signature the folds read. A term's
name HAS AN EQUATION TO READ when it is a member with a contract that is an equation, or a
definition derived on the interface (`InterfaceNames.lean::derivedOn`); a contract's member is
`InterfaceNames.lean::memberOfContract`. WHEN A TEXT READS AN EXPRESSION is said case by case in
`texReads`, each case one exact shape:
* the flip reads the numeral `2`;
* the folds read the contract's first variable, or the folds' signature at `2 ^` that variable;
* a reference to a word reads the interface's name of that word, applied to variables or to `2 ^`
  the contract's first variable, and to nothing else;
* a slot the table gives a constant reads that constant applied to variables alone; applied to a
  text, it reads the constant applied to one explicit argument that the text reads;
* a slot the table gives no constant reads nothing by itself; applied to a text, it reads a
  variable of the contract applied to one argument that the text reads;
* a product reads a product or a whole multiple, part by part; a power reads a power.
The build stops, by the clause named, when:
* NO READING: a slot of the forms has no entry in the table;
* OWN NAME: a term's form is neither the term itself nor an equation whose left side is the reference to that term and nothing else;
* BARE: a term's form is the term itself, and the term's name has an equation to read;
* OWN REFERENCE: the right side of a term's form refers to the term itself;
* READS: the right side of a term's form reads the right side of no contract of the term's
  name, or does not read the body of its derived definition.
A form's right side is what is held to the contract; its left side is the term's own reference
(OWN NAME).
Declares: `texReads`, `texRefers`, `formCheck`.
-/
-- web:skip-begin (a check of the build, no statement of the library)
namespace Rosetta
open Lean Elab Command Meta

/-- does the text `tex` read the expression `e`? `slots` gives each slot the constant it reads
(none: a variable of the contract), `folds` the signature the folds read, `lead` the contract's
first variable. The cases are the header's -/
partial def texReads (iface : Name) (slots : List (Name × Name)) (folds : Name)
    (lead : Option Expr) (tex e : Expr) : MetaM Bool := do
  let tex ← whnf tex
  let e := e.consumeMData
  let args := tex.getAppArgs
  let es := e.getAppArgs
  -- a text of two parts reads an application of one of `heads`, part by part
  let two (heads : List Name) : MetaM Bool := do
    if heads.any (e.isAppOf ·) && es.size ≥ 2 && args.size ≥ 2 then
      return (← texReads iface slots folds lead args[args.size - 2]! es[es.size - 2]!)
        && (← texReads iface slots folds lead args.back! es.back!)
    else return false
  -- the constant the table gives a slot (anonymous: none)
  let markOf (v : Expr) : MetaM Name := do
    let some v := (← whnf v).constName? | throwError "form check: a slot is not a constructor"
    let some (_, mark) := slots.find? (·.1 == v)
      | throwError "form check NO READING: no reading is given for the slot {v}"
    return mark
  -- how many explicit arguments the head of `e` is applied to
  let explicitArgs : MetaM Nat := do
    let info ← getFunInfoNArgs e.getAppFn es.size
    return ((List.range es.size).filter fun i =>
      i ≥ info.paramInfo.size || info.paramInfo[i]!.isExplicit).length
  -- `2 ^` the contract's first variable
  let twoToLead (p : Expr) : Bool :=
    let p := p.consumeMData
    let ps := p.getAppArgs
    p.isAppOf ``HPow.hPow && ps.size ≥ 2
      && (ps[ps.size - 2]!.nat? == some 2 || ps[ps.size - 2]!.rawNatLit? == some 2)
      && lead.any (· == ps.back!)
  match tex.getAppFn.constName? with
  | some ``Tex.num =>
    let a ← whnf args.back!
    if a.isConstOf ``Alloc.flip then return e.nat? == some 2 || e.rawNatLit? == some 2
    else if a.isConstOf ``Alloc.folds then
      if lead.any (· == e) then return true
      unless e.getAppFn.isConstOf folds && es.size ≥ 1 do return false
      return twoToLead es.back!
    else return false
  | some ``Tex.ref =>
    let some k := (← whnf args.back!).constName? | return false
    return e.getAppFn.isConstOf (iface ++ k.componentsRev.head!)
      && es.all fun a => a.consumeMData.isFVar || twoToLead a
  | some ``Tex.var =>
    let mark ← markOf args.back!
    return !mark.isAnonymous && e.getAppFn.isConstOf mark && es.all (·.isFVar)
  | some ``Tex.call =>
    if es.size == 0 || args.size < 2 then return false
    let mark ← markOf args[args.size - 2]!
    let headOk := if mark.isAnonymous then e.getAppFn.isFVar && es.size == 1 else e.getAppFn.isConstOf mark
    unless headOk && (← explicitArgs) == 1 do return false
    texReads iface slots folds lead args.back! es.back!
  | some ``Tex.mul => two [``HMul.hMul, ``HSMul.hSMul]
  | some ``Tex.pow => two [``HPow.hPow]
  | _ => return false

/-- does the text `tex` refer to the word `k`, anywhere in it? -/
partial def texRefers (k : Name) (tex : Expr) : MetaM Bool := do
  let tex ← whnf tex
  if tex.isAppOf ``Tex.ref then return (← whnf tex.appArg!).isConstOf k
  let mut found := false
  for a in tex.getAppArgs do
    if (← whnf (← inferType a)).isAppOf ``Tex then
      if ← texRefers k a then found := true
  return found

/-- the form check, on the forms, the interface, the enumeration of its members, the constant
each slot reads and the signature the folds read -/
def formCheck (forms iface member : Name) (slots : List (Name × Name)) (folds : Name) :
    CommandElabM Unit := do
  let env ← getEnv
  let some finfo := env.find? forms | throwError "form check: {forms} is not declared"
  unless isStructure env iface do throwError "form check: {iface} is not a structure"
  let some (.inductInfo mi) := env.find? member
    | throwError "form check: {member} is not an inductive type"
  let fields := getStructureFields env iface
  let isForms := finfo.type.isAppOf ``Rosetta.Forms
  let kv := if isForms then finfo.type.getAppArgs else finfo.type.bindingBody!.getAppArgs
  let some terms := kv[0]!.constName? | throwError "form check: the terms of {forms} are not a declared type"
  let some (.inductInfo ti) := env.find? terms | throwError "form check: {terms} is not an inductive type"
  if let some (.inductInfo si) := kv[1]!.constName?.bind env.find? then
    for v in si.ctors do
      unless slots.any (·.1 == v) do
        throwError "form check NO READING: no reading is given for the slot {v}"
  let formOf (k : Name) : Expr :=
    if isForms then mkAppN (mkConst ``Rosetta.Forms.form) #[kv[0]!, kv[1]!, mkConst forms, mkConst k]
    else mkApp (mkConst forms) (mkConst k)
  let derived (name : Name) : Bool := derivedOn env iface name
  -- the contracts of the name `name` that are equations, each with what `read` says of it
  let contractsOf (name : Name) (read : Option Expr → Expr → MetaM Bool) : CommandElabM (Array (Name × Bool)) := do
    let mut out := #[]
    for f in fields do
      if memberOfContract f == name then
        let some info := env.find? (iface ++ f) | continue
        let ok? ← liftTermElabM <| forallTelescope info.type fun xs b => do
          unless ← isProp b do return none
          let some (_, _, r) := b.eq? | return none
          return some (← read (if xs.size > 1 then some xs[1]! else none) r)
        if let some ok := ok? then out := out.push (f, ok)
    return out
  -- the left and right sides of a form, when it is an equation with a reference on its left
  let sides (form : Expr) : CommandElabM (Option (Name × Option Expr)) := liftTermElabM do
    let form ← whnf form
    let args := form.getAppArgs
    if form.isAppOf ``Tex.ref then
      return (← whnf args.back!).constName?.map (·, none)
    else if form.isAppOf ``Tex.eq && args.size ≥ 2 then
      let l ← whnf args[args.size - 2]!
      unless l.isAppOf ``Tex.ref do return none
      return (← whnf l.getAppArgs.back!).constName?.map (·, some args.back!)
    else return none
  let mut said : Array String := #[]
  for c in ti.ctors do
    let name := c.componentsRev.head!
    let some (k, rhs?) ← sides (formOf c)
      | throwError "form check OWN NAME: the form of the term {c} is neither the term itself nor an equation whose left side is the reference to that term and nothing else"
    unless k == c do
      throwError "form check OWN NAME: the form of the term {c} is neither the term itself nor an equation whose left side is the reference to that term and nothing else"
    let isMember := mi.ctors.contains (member ++ name)
    match rhs? with
    | none =>
      let eqs ← if isMember then contractsOf name (fun _ _ => pure true) else pure #[]
      if derived name || !eqs.isEmpty then
        throwError "form check BARE: the form of the term {c} is the term itself, and the name {name} has an equation to read in {iface}"
      said := said.push s!"{name}: the term itself (its name has no equation to read)"
    | some rhs =>
      if ← liftTermElabM (texRefers c rhs) then
        throwError "form check OWN REFERENCE: the right side of the form of the term {c} refers to the term itself"
      if isMember then
        let some (f, _) := (← contractsOf name (texReads iface slots folds · rhs)).find? (·.2)
          | throwError "form check READS: the right side of the form of {c} reads the right side of no contract of the name {name} in {iface}"
        said := said.push s!"{name}: reads the contract {f}"
      else if derived name then
        let some (.defnInfo d) := env.find? (iface ++ name) | unreachable!
        let ok ← liftTermElabM <| lambdaTelescope d.value fun _ b => texReads iface slots folds none rhs b
        unless ok do
          throwError "form check READS: the right side of the form of {c} does not read the body of the derived definition {iface ++ name}"
        said := said.push s!"{name}: reads the derived definition {iface ++ name}"
      else
        throwError "form check READS: the term {c} has an equation for its form, and {name} is neither a member nor a derived definition of {iface}"
  logInfo m!"form check: {ti.ctors.length} forms of {forms}, read against {iface}: {said}"

run_cmd formCheck ``Rosetta.Stone.forms ``Rosetta.Source.Interface ``Rosetta.Source.Member [(``Rosetta.Stone.Slot.binaryTreeDepthOf, .anonymous), (``Rosetta.Stone.Slot.sumOver, ``List.sum), (``Rosetta.Stone.Slot.primeFactorsPerClass, ``Rosetta.Source.Interface.primeFactorsPerClass)] ``Rosetta.Source.Interface.binaryTreeDepth
end Rosetta
-- web:skip-end
