import RosettaBridge
/-! THE ACCEPTANCE of the tie (`RosettaBridge.countAndLogTie`, the structure
`RosettaBridge.CountAndLogAligned`). It reads the compiled declarations, not their comments: it walks
from the root through every declaration of the bridge that the root's statement or proof names.
It stops the run, by the clause named, when:
* GONE: a removed declaration is back;
* SORRY: the root, or a bridge declaration it reaches, rests on `sorryAx`;
* STATEMENT: a statement reached names a restriction on `s` (`Complex.re`), a sum of Mathlib's
  over the counts (`tsum`, `Summable`, `HasSum`), `Filter.Tendsto`, a test of a number, Mathlib's
  primes, or `RiemannHypothesis`;
* PROOF: a proof reached uses one of those, or one of two of Mathlib's lemmas, each of which
  states the function as a `tsum` right of one (`zeta_eq_tsum_one_div_nat_add_one_cpow`,
  `zeta_eq_tsum_one_div_nat_cpow`);
* REACH: Mathlib's count, its logarithm, the row's cells (`Rosetta.Segment`), the total, the
  kinds' objects or the sample's law are not named by a statement reached, or the sample's stone,
  its capstone, a method of the stone or a member of the source the tie must draw is not reached;
* FIELD: a field of the tie has no field of its name in the structure;
* PARAMETER: the structure is not a structure, has an index, or takes an argument other than the
  one budget, a `ℕ`;
* TOTAL: the field `iidEventsTotal` of the structure, read with the structure's argument and the
  structure opened and NOTHING ELSE (a hypothesis in front of the equation is not opened), is not
  the equation of Mathlib's count (`Nat.card`) of the cells of the row of the stone's folds with
  the total there, the left side of the source's contract `iidEventsTotal` at the stone's folds.
  The stone's folds are written once, before the clause;
* BINARY TREE DEPTH: the field `binaryTreeDepth` of the structure, read the same way, is not, for one
  variable `s` and no hypothesis, an equation whose left side holds the cast of that count and
  whose right side is the cast of the source's `binaryTreeDepth` at the stone's total times the left
  side with `2` in the place of the cast count. No statement is typed in the clause: the two
  sides are read from the structure's declaration, the count is the clause TOTAL's, and the
  multiplier is read off the source's contract `binaryTreeDepth_ofCost` at the stone's folds (the
  left factor of the whole multiple on its right side);
* ROOT: the root's statement is not the structure at every budget `t : ℕ` and nothing else (a
  hypothesis in front of it, or the structure at one budget, stops the run).
It REPORTS, and does not judge: whether an object of Mathlib's zeta function (`riemannZeta`,
`completedRiemannZeta`, a constant under `HurwitzZeta` or `LSeries`) is named by a statement or a
proof reached, and which members of the source (the constructors of `Rosetta.Source.Member`) the
walk does not meet by name. `tools/acceptance.sh` runs it on the tie, runs each control, and runs
the same check on the negative controls of its clauses; the controls of TOTAL (a hypothesis),
BINARY TREE DEPTH (a hypothesis), PARAMETER and ROOT each have a twin that must be accepted. -/
open Lean Elab Command

def acceptCountAndLogTie (root : Name) (struct : Name := `RosettaBridge.CountAndLogAligned) :
    CommandElabM Unit := do
  let env ← getEnv
  let inBridge (c : Name) : Bool := (`RosettaBridge).isPrefixOf c
  for gone in [`RosettaBridge.riemannZeta_by_stone, `RosettaBridge.riemannZeta_on_plane,
      `RosettaBridge.zetaEquiv, `RosettaBridge.riemannZetaOnPlane, `RosettaBridge.point,
      `RosettaBridge.completed_by_formation, `RosettaBridge.function_by_formation,
      `RosettaBridge.kernel_by_formation, `RosettaBridge.covariance_by_source,
      `RosettaBridge.ZetaAligned.completed, `RosettaBridge.ZetaAligned.covariance,
      `RosettaBridge.Plane, `RosettaBridge.zetaFolds, `RosettaBridge.zetaStone,
      `RosettaBridge.things, `RosettaBridge.sum_units, `RosettaBridge.kernelTerm,
      `RosettaBridge.kernelTerm_eq, `RosettaBridge.kernel_on_budget, `RosettaBridge.zetaTerm_eq,
      `RosettaBridge.nsmul_eq_mul, `RosettaBridge.iidEventsTotal_by_source,
      `RosettaBridge.information_by_source, `RosettaBridge.price_by_source,
      `RosettaBridge.term_by_source, `RosettaBridge.zetaPrice, `RosettaBridge.zetaPrice_mul,
      `RosettaBridge.ZetaAligned.function, `RosettaBridge.ZetaAligned.folded,
      `RosettaBridge.log2_eq, `RosettaBridge.unique_up_to_rate, `RosettaBridge.equiv_apply,
      `RosettaBridge.equiv_symm_apply, `RosettaBridge.equiv_trans, `RosettaBridge.equiv_refl,
      `RosettaBridge.pnat, `RosettaBridge.pnat_coe, `RosettaBridge.pnat_mul,
      `RosettaBridge.pnat_pow, `RosettaBridge.pnat_one, `RosettaBridge.pnat_two,
      `RosettaBridge.pnat_le, `RosettaBridge.pnat_symm_mul, `RosettaBridge.pnat_symm_le,
      `RosettaBridge.choose_eq, `RosettaBridge.multichoose_eq, `RosettaBridge.iterate_eq,
      `RosettaBridge.existsUnique_iff, `RosettaBridge.zero_eq, `RosettaBridge.linearOrder,
      `RosettaBridge.isStrictOrderedRing, `RosettaBridge.archimedean,
      `RosettaBridge.ZetaAligned.primeClass, `RosettaBridge.ZetaAligned.primeFactors,
      `RosettaBridge.ZetaAligned.kernel, `RosettaBridge.ZetaAligned, `RosettaBridge.zetaTie, `RosettaBridge.equiv, `RosettaBridge.sum_eq] do
    if env.contains gone then throwError "acceptance GONE: {gone} is back"
  unless env.contains root do throwError "acceptance: {root} is missing"
  let mut seen : NameSet := {}
  let mut stmt : NameSet := {}
  let mut prf : NameSet := {}
  let mut todo : List Name := [root]
  for _ in [0:100000] do
    match todo with
    | [] => break
    | c :: rest =>
      todo := rest
      if seen.contains c then continue
      seen := seen.insert c
      let some info := env.find? c | continue
      let mut here : Array Name := info.type.getUsedConstants
      stmt := here.foldl (·.insert ·) stmt
      match info with
      | .thmInfo v =>
        let u := v.value.getUsedConstants
        prf := u.foldl (·.insert ·) prf
        here := here ++ u
      | .defnInfo v =>
        let u := v.value.getUsedConstants
        stmt := u.foldl (·.insert ·) stmt
        here := here ++ u
      | .inductInfo v => here := here ++ v.ctors.toArray
      | _ => pure ()
      for d in here do
        if inBridge d && !seen.contains d then todo := d :: todo
  let all : NameSet := prf.toList.foldl (·.insert ·) stmt
  for c in seen.toList do
    let ax ← liftCoreM <| Lean.collectAxioms c
    if ax.contains ``sorryAx then throwError "acceptance SORRY: {c} depends on sorryAx"
  let noStmt := [`Complex.re, `tsum, `Summable, `HasSum, `Filter.Tendsto, `Nat.Prime, `Nat.Primes,
    `Nat.primeFactors, `Nat.primeFactorsList, `Nat.factorization, `Dvd.dvd, `HMod.hMod, `Nat.gcd,
    `RiemannHypothesis]
  let tsumLemmas := [`zeta_eq_tsum_one_div_nat_add_one_cpow, `zeta_eq_tsum_one_div_nat_cpow]
  let noProof := noStmt ++ tsumLemmas
  let badS := noStmt.filter stmt.contains
  unless badS.isEmpty do throwError "acceptance STATEMENT: a statement the tie reaches names {badS}"
  let badP := noProof.filter prf.contains
  unless badP.isEmpty do throwError "acceptance PROOF: a proof the tie reaches uses {badP}"
  let mustStmt := [`Nat.card, `Complex.log, `Rosetta.Segment, `Rosetta.ShortestCode.allAddr,
    `Rosetta.Obj.ofKind, `RosettaSamples.WholeNumberRH.law]
  let missingS := mustStmt.filter (!stmt.contains ·)
  unless missingS.isEmpty do
    throwError "acceptance REACH: no statement the tie reaches names {missingS}"
  let must := [`RosettaSamples.WholeNumberRH.riemannZetaStone,
    `RosettaSamples.WholeNumberRH.riemannHypothesisWN_proved, `Rosetta.RosettaStone.holds,
    `Rosetta.Source.Member.infoTransportIsIdentity, `Rosetta.Source.Member.iidEventsTotal,
    `Rosetta.Source.Member.binaryTreeDepth]
  let missing := must.filter (!all.contains ·)
  unless missing.isEmpty do throwError "acceptance REACH: the tie does not reach {missing}"
  let fields := if isStructure env struct then getStructureFields env struct else #[]
  for f in [`cell, `iidEventsTotal, `binaryTreeDepth, `wholeNumberRH] do
    unless fields.contains f do throwError "acceptance FIELD: {struct} has no field {f}"
  -- PARAMETER: the structure's one argument is the budget
  let some (.inductInfo si) := env.find? struct | throwError "acceptance PARAMETER: {struct} is not a structure"
  let oneBudget ← liftTermElabM <| Meta.forallTelescope si.type fun xs _ => do
    if xs.size != 1 then return false
    return (← Meta.inferType xs[0]!).isConstOf ``Nat
  unless isStructure env struct && si.numParams == 1 && si.numIndices == 0 && oneBudget do
    throwError "acceptance PARAMETER: {struct} takes an argument other than the one budget, a ℕ"
  -- the stone's folds, written once
  let foldsAt (t : Expr) : TermElabM Expr := do
    let f ← Term.elabTerm (← `(fun (t : ℕ) => 1 * ((Rosetta.Obj.ofKind .complex).space t).scale)) none
    Term.synthesizeSyntheticMVarsNoPostponing
    return (mkApp (← instantiateMVars f) t).headBeta
  -- TOTAL: the statement of the field `iidEventsTotal`, at the stone's folds
  let some total := env.find? (struct ++ `iidEventsTotal)
    | throwError "acceptance FIELD: {struct} has no field iidEventsTotal"
  let atStone ← liftTermElabM do
    Meta.forallBoundedTelescope total.type (some (si.numParams + 1)) fun xs b => do
      if xs.size == 0 then return false
      let n ← foldsAt xs[0]!
      let contract ← Meta.inferType (mkApp2 (mkConst ``Rosetta.Source.Interface.iidEventsTotal)
        (mkConst ``Rosetta.Source.implementation) n)
      let some (_, theTotal, _) := contract.eq? | return false
      let count ← Meta.mkAppM ``Nat.card #[mkApp (mkConst ``Rosetta.Segment) n]
      Meta.withReducible <| Meta.isDefEq b (← Meta.mkEq count theTotal)
  unless atStone do
    throwError "acceptance TOTAL: the field iidEventsTotal of {struct} is not Mathlib's count of the cells of the row of the stone's folds set equal to the total there"
  -- BINARY TREE DEPTH: the statement of the field `binaryTreeDepth`, at the stone's folds
  let some depthField := env.find? (struct ++ `binaryTreeDepth)
    | throwError "acceptance FIELD: {struct} has no field binaryTreeDepth"
  let depthAtStone ← liftTermElabM do
    Meta.forallBoundedTelescope depthField.type (some (si.numParams + 1)) fun xs b => do
      if xs.size == 0 then return false
      let n ← foldsAt xs[0]!
      -- the multiplier, read off the contract `binaryTreeDepth_ofCost` at the stone's folds
      let contract ← Meta.inferType (mkApp2 (mkConst ``Rosetta.Source.Interface.binaryTreeDepth_ofCost)
        (mkConst ``Rosetta.Source.implementation) n)
      let multiplier? ← Meta.forallTelescope contract fun _ c => do
        let some (_, _, r) := c.eq? | return none
        return if r.isAppOfArity ``HSMul.hSMul 6 then some (r.getArg! 4) else none
      let some multiplier := multiplier? | return false
      let count ← Meta.mkAppM ``Nat.card #[mkApp (mkConst ``Rosetta.Segment) n]
      -- the field: one variable, then an equation
      Meta.forallBoundedTelescope b (some 1) fun ss body => do
        if ss.size != 1 then return false
        let some (ty, lhs, rhs) := body.eq? | return false
        unless ← Meta.isDefEq (← Meta.inferType ss[0]!) ty do return false
        let castCount ← Meta.mkAppOptM ``Nat.cast #[ty, none, count]
        let price ← Meta.kabstract lhs castCount
        unless price.hasLooseBVars do return false
        let ofOneFlip := price.instantiate1 (← Meta.mkNumeral ty 2)
        let expected ← Meta.mkMul (← Meta.mkAppOptM ``Nat.cast #[ty, none, multiplier]) ofOneFlip
        Meta.withReducible <| Meta.isDefEq rhs expected
  unless depthAtStone do
    throwError "acceptance BINARY TREE DEPTH: the field binaryTreeDepth of {struct} is not the price of Mathlib's count of the cells set equal to the source's binaryTreeDepth at the stone's total times the price of one flip"
  -- ROOT: the root's statement is the structure at every budget
  let some rootInfo := env.find? root | throwError "acceptance: {root} is missing"
  let atEveryBudget ← liftTermElabM <| Meta.forallTelescope rootInfo.type fun xs b => do
    if xs.size != 1 then return false
    return (← Meta.inferType xs[0]!).isConstOf ``Nat && b == mkApp (mkConst struct) xs[0]!
  unless atEveryBudget do
    throwError "acceptance ROOT: the statement of {root} is not {struct} at every budget t : ℕ and nothing else"
  let some (.inductInfo members) := env.find? ``Rosetta.Source.Member
    | throwError "acceptance: the source's members are missing"
  let notDrawn := (members.ctors.filter (!all.contains ·)).map (·.componentsRev.head!)
  let zeta := all.toList.filter fun c =>
    c == `riemannZeta || c == `completedRiemannZeta || (`HurwitzZeta).isPrefixOf c || (`LSeries).isPrefixOf c
  let fn : String := if zeta.isEmpty
    then "NO object of Mathlib's zeta function (riemannZeta, completedRiemannZeta, a constant under HurwitzZeta or LSeries) is named by a statement or a proof reached"
    else s!"an object of Mathlib's zeta function OCCURS in a statement or a proof reached: {zeta}"
  logInfo m!"ACCEPTED {root}: {seen.size} bridge declarations reached, none on sorryAx. No statement reached names {noStmt}. No proof reached uses those or the two lemmas {tsumLemmas}. Statements reached name {mustStmt}; the walk reaches {must}. The fields of {struct}: {fields}; its one argument is the budget; its fields iidEventsTotal and binaryTreeDepth are equations at the stone's folds with no hypothesis in front, the second with the source's binaryTreeDepth as its multiplier; the statement of {root} is {struct} at every budget. REPORTED: {fn}; members of the source the walk does not meet by name: {notDrawn}"

run_cmd acceptCountAndLogTie `RosettaBridge.countAndLogTie
