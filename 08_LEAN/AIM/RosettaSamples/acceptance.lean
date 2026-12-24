import Lean.Elab.Command
import RosettaSamples
/-! THE ACCEPTANCE of the samples. It reads the compiled declarations, not their comments, and
stops the run, by the clause named, when:
* STATEMENT: the statement named is not, at every total, the statements of the members named,
  together (`Rosetta.Source.Member.stmt`), by definition;
* PROOF: a proof named does not have its statement as its type;
* ONE CALL: a capstone named with its call is not one call of it: its term, read at its head,
  through the body of a function at its head, through a `let` and through its explicit
  arguments, calls a theorem other than the objects named, or calls more than one, or does not
  name the call (a projection of a structure and an auxiliary name the compiler made are not
  counted); or a capstone named with the call `rfl` is not that one term;
* BOTH: a round trip named with two constants, the first for its outer map and the second for
  what that map is applied to, does not write them so: its statement, read after elaboration and
  under its binders, is not an equation whose left side is a map applied to one argument, the
  map naming the first constant and not the second, the argument naming the second and not the
  first;
* PROVED: a capstone named is not a theorem, or depends on an axiom other than `propext` and
  `Quot.sound`;
* OBJECT: an object named is not a theorem whose statement is its class at the object's
  arguments.
Its last line names whole-number RH's statement and its three members, the statement's proof,
each capstone of the samples with its one call, each class's object, and the two round trips,
each with the two laws whose maps it writes. `tools/acceptance.sh`
runs it, and runs the same check on the negative controls of its clauses (the lines `clause …`
of that script). -/
open Lean Elab Command Meta

/-- how many theorems a term calls: its head, the body of a function at its head, a `let`'s
value and body, and, in turn, each explicit argument (an implicit argument is not read). The
theorems of `skip`, a structure's projections and the compiler's own auxiliary names are left
out -/
partial def theoremsCalled (skip : List Name) (e : Expr) : MetaM Nat :=
  lambdaTelescope e.consumeMData fun _ b => do
    let env ← getEnv
    let b := b.consumeMData
    if let .letE _ _ v body _ := b then
      return (← theoremsCalled skip v) + (← theoremsCalled skip (body.instantiate1 v))
    let f := b.getAppFn
    let mut n := 0
    if let .const c _ := f then
      if !skip.contains c && !c.isInternal && !env.isProjectionFn c then
        if (env.find? c) matches some (.thmInfo _) then n := 1
    else if f.isLambda || f.isLet then n := n + (← theoremsCalled skip f)
    let info ← getFunInfoNArgs f b.getAppNumArgs
    let args := b.getAppArgs
    for i in [0:args.size] do
      if i ≥ info.paramInfo.size || info.paramInfo[i]!.isExplicit then
        n := n + (← theoremsCalled skip args[i]!)
    return n

/-- Constants in the executed expression: ignore implicit type arguments and unused let or
lambda arguments, retaining the named operations rather than unfolding their definitions. -/
partial def activeConstants (e : Expr) : MetaM NameSet := do
  let e := e.consumeMData.headBeta
  if let .letE _ _ v b _ := e then return ← activeConstants (b.instantiate1 v)
  if e.isLambda then return ← lambdaTelescope e fun _ b => activeConstants b
  let f := e.getAppFn
  let mut out : NameSet := {}
  if let .const c _ := f then out := out.insert c
  else if f != e then out := ← activeConstants f
  if e.isApp then
    let fi ← getFunInfoNArgs f e.getAppNumArgs
    let env ← getEnv
    let body? := f.constName?.bind fun c => (env.find? c).bind (·.value?)
    let live? ← match body? with
      | none => pure none
      | some body => lambdaTelescope body fun xs b => do
          -- Determine dependence after traversing the body, not merely by a syntactic mention.
          -- A marker is a local variable, so it cannot be forged by a type-only occurrence.
          let rec uses (fuel : Nat) (e : Expr) (x : FVarId) : MetaM Bool := do
            if fuel == 0 then throwError "acceptance BOTH: argument-use traversal exhausted"
            let e := e.consumeMData.headBeta
            if !e.containsFVar x then return false
            if e.isFVar then return e.fvarId! == x
            if let .proj _ _ v := e then return ← uses (fuel - 1) v x
            if let .letE _ _ v b _ := e then return ← uses (fuel - 1) (b.instantiate1 v) x
            if e.isLambda then return ← lambdaTelescope e fun _ b => uses (fuel - 1) b x
            if !e.isApp then return false
            let f := e.getAppFn
            if f.isFVar && f.fvarId! == x then return true
            let fi ← getFunInfoNArgs f e.getAppNumArgs
            if let some c := f.constName? then
              if let some v := (env.find? c).bind (·.value?) then
                let expanded := (mkAppN v e.getAppArgs).headBeta
                if expanded != e then return ← uses (fuel - 1) expanded x
            for i in [0:e.getAppNumArgs] do
              if i ≥ fi.paramInfo.size || fi.paramInfo[i]!.isExplicit then
                if ← uses (fuel - 1) e.getAppArgs[i]! x then return true
            return false
          return some (← xs.mapM fun x => uses 256 b x.fvarId!)
    for i in [0:e.getAppNumArgs] do
      let used := live?.all fun live => i ≥ live.size || live[i]!
      if used && (i ≥ fi.paramInfo.size || fi.paramInfo[i]!.isExplicit) then
        let ns ← activeConstants e.getAppArgs[i]!
        out := ns.toList.foldl (·.insert ·) out
  return out

def acceptSamples (stmt : Name) (members : List Name) (proofs : List (Name × Name))
    (capstones : List (Name × Name)) (objects : List (Name × Name))
    (both : List (Name × Name × Name)) : CommandElabM Unit := do
  let env ← getEnv
  unless env.contains stmt do throwError "acceptance STATEMENT: {stmt} is not declared"
  let same ← liftTermElabM do
    let expected ← withLocalDeclD `t (mkConst ``Nat) fun t => do
      let stmts := members.map fun m => mkApp2 (mkConst ``Rosetta.Source.Member.stmt) (mkConst m) t
      let some last := stmts.getLast? | throwError "acceptance STATEMENT: no member is named"
      mkForallFVars #[t] (stmts.dropLast.foldr mkAnd last)
    isDefEq (mkConst stmt) expected
  unless same do
    throwError "acceptance STATEMENT: {stmt} is not, at every total, the statements of {members}"
  for (p, s) in proofs do
    let some info := env.find? p | throwError "acceptance PROOF: {p} is not declared"
    unless info.type.isConstOf s do throwError "acceptance PROOF: {p} does not have {s} as its type"
  for (c, call) in capstones do
    let some (.thmInfo v) := env.find? c | throwError "acceptance PROVED: {c} is not a theorem"
    let n ← liftTermElabM <| theoremsCalled (objects.map (·.1)) v.value
    if call == ``rfl then
      let isRfl ← liftTermElabM <| lambdaTelescope v.value fun _ b =>
        return b.consumeMData.isAppOf ``rfl || b.consumeMData.isAppOf ``Eq.refl
      unless n == 0 && isRfl do
        throwError "acceptance ONE CALL: {c} is not one `rfl`: its term calls {n} theorems"
    else unless n == 1 && (v.value.find? fun e => e.isConstOf call).isSome do
      throwError "acceptance ONE CALL: {c} is not one call of {call}: its term calls {n} theorems"
  for (c, outer, inner) in both do
    let some info := env.find? c | throwError "acceptance BOTH: {c} is not declared"
    liftTermElabM <| forallTelescope info.type fun _ body => do
      let some (_, lhs, _) := body.eq?
        | throwError "acceptance BOTH: the statement of {c} is not an equation"
      let lhs := lhs.consumeMData.headBeta
      unless lhs.isApp do throwError "acceptance BOTH: the left side of the statement of {c} is not a map applied to an argument"
      let map ← activeConstants lhs.appFn!
      let arg ← activeConstants lhs.appArg!
      unless map.contains outer && !map.contains inner do
        throwError "acceptance BOTH: the outer map of the statement of {c} does not name {outer} alone of the two"
      unless arg.contains inner && !arg.contains outer do
        throwError "acceptance BOTH: what the outer map of the statement of {c} is applied to does not name {inner} alone of the two"
  for c in capstones.map (·.1) ++ proofs.map (·.1) ++ objects.map (·.1) do
    let some (.thmInfo _) := env.find? c | throwError "acceptance PROVED: {c} is not a theorem"
    let ax ← liftCoreM <| Lean.collectAxioms c
    let extra := ax.filter fun a => a != ``propext && a != ``Quot.sound
    unless extra.isEmpty do throwError "acceptance PROVED: {c} depends on {extra}"
  for (o, cls) in objects do
    let some info := env.find? o | throwError "acceptance OBJECT: {o} is not declared"
    let ok ← liftTermElabM <| forallTelescope info.type fun xs b =>
      return b.isAppOf cls && b.getAppArgs == xs
    unless ok do throwError "acceptance OBJECT: {o} is not the object of the class {cls}"
  logInfo m!"ACCEPTED: {stmt} is, at every total, the statements of the members {members}, by definition. Proofs, each with its statement as its type: {proofs}. Capstones, each one call of the call named beside it: {capstones}. Capstones, proofs and objects, each a theorem on propext and Quot.sound. Objects, each of its class at the object's arguments: {objects}. Round trips, each with the law its outer map names and the law the map's argument names, alone of the two: {both}"

run_cmd acceptSamples `RosettaSamples.WholeNumberRH.RiemannHypothesisWN [``Rosetta.Source.Member.binaryTreeDepth, ``Rosetta.Source.Member.primeFactorsPerClass, ``Rosetta.Source.Member.primeClassAndFactorCovariance] [(`RosettaSamples.WholeNumberRH.riemannHypothesisWN_proved, `RosettaSamples.WholeNumberRH.RiemannHypothesisWN)] [(`RosettaSamples.WholeNumberRH.riemannHypothesisWN_proved, ``Rosetta.Source.Law.membersHold), (`RosettaSamples.NapierSame.oneObject, ``rfl), (`RosettaSamples.NapierSame.foldedThenUnfolded, ``Rosetta.Equiv.apply_symm_apply), (`RosettaSamples.NapierSame.unfoldedThenFolded, ``Rosetta.Equiv.symm_apply_apply), (`RosettaSamples.Satisfiability.leftThenBack, ``Rosetta.Equiv.apply_symm_apply), (`RosettaSamples.Satisfiability.leavesNothing_iff, ``Rosetta.Space.left_empty_iff), (`RosettaSamples.Satisfiability.budgetTableLeavesNothing, ``Rosetta.Equiv.symm_apply_apply)] [(`RosettaSamples.WholeNumberRH.wholeNumbersStone, `RosettaSamples.WholeNumberRH.WholeNumbers), (`RosettaSamples.WholeNumberRH.riemannZetaStone, `RosettaSamples.WholeNumberRH.RiemannZeta), (`RosettaSamples.Planck.textbookStone, `RosettaSamples.Planck.Textbook), (`RosettaSamples.Planck.blackbodyStationStone, `RosettaSamples.Planck.BlackbodyStation), (`RosettaSamples.NapierFromCounts.stone, `RosettaSamples.NapierFromCounts.FromCounts), (`RosettaSamples.NapierFromTopForm.stone, `RosettaSamples.NapierFromTopForm.FromTopForm), (`RosettaSamples.Satisfiability.stone, `RosettaSamples.Satisfiability.Assignments)] [(`RosettaSamples.NapierSame.foldedThenUnfolded, `RosettaSamples.NapierFromTopForm.built, `RosettaSamples.NapierFromCounts.built), (`RosettaSamples.NapierSame.unfoldedThenFolded, `RosettaSamples.NapierFromCounts.built, `RosettaSamples.NapierFromTopForm.built)]
