import Lean.Elab.Command
import Rosetta.Source

/-!
# Check the implementation and its inherited distribution at build time

`checkRowCall` checks each contract of `Implementation.lean::Source.implementation`
for a direct Foundation theorem call. The independent indexed-list expression in
`checkRowBoard` guards `Foundation/Board.lean::ofRow` against replacing a prime class
index by its weight. The examples check that a caller can read the covariance at
the total and cast the distribution's sum using the inherited contracts.
Declares: `checkRowCall`, `checkRowBoard`.
-/
-- web:skip-begin (build checks)
namespace Rosetta
open Lean Elab Command Meta

/-- Inspect the implementation term before proof irrelevance can erase a detour. -/
def checkRowCall (proof : Expr) : CommandElabM Unit := do
  -- Lean can lift a proof field to an auxiliary theorem during elaboration.
  let proof ← liftTermElabM <| lambdaTelescope proof fun xs body => do
    let some n := body.getAppFn.constName? | return proof
    unless n.getPrefix == ``Source.implementation do return proof
    let some (.thmInfo aux) := (← getEnv).find? n | return proof
    mkLambdaFVars xs (mkAppN aux.value body.getAppArgs).headBeta
  liftTermElabM <| lambdaTelescope proof fun _ body => do
    let some owner := body.getAppFn.constName? | throwError "row check CALL: expected theorem"
    let env ← getEnv
    let some idx := env.getModuleIdxFor? owner | throwError "row check CALL: local proof"
    unless (`Rosetta.Foundation).isPrefixOf env.header.moduleNames[idx.toNat]! &&
        (env.find? owner).any (fun c => c matches .thmInfo _) &&
        !body.getAppArgs.any (fun a => a.getUsedConstants.contains owner) do
      throwError "row check CALL: expected a direct Foundation theorem, got {owner}"

/-- Check the indexed list against the order of its inputs, on arbitrary rows. -/
def checkRowBoard (candidate : Name) : CommandElabM Unit := do
  liftTermElabM do
   let expected ← Term.elabTermAndSynthesize
    (← `(fun (R : Type) [CommRing R] (row : List Nat) =>
      row.zipIdx.map fun p => ((p.1 : R), (p.2 : R)))) none
   unless ← isDefEq (mkConst candidate) expected do
    throwError "row check POSITION: expected weight and class index"

run_cmd checkRowBoard ``Board.ofRow
run_cmd do
  let env ← getEnv
  let some (.defnInfo impl) := env.find? ``Source.implementation | throwError "missing implementation"
  let fields := getStructureFields env ``Source.Interface
  let args := impl.value.getAppArgs
  unless impl.value.getAppFn.isConstOf ``Source.Interface.mk && args.size == fields.size do
    throwError "row check: expected the interface constructor"
  unless fields.size == args.size do throwError "row check CALL: implementation arity"
  let mut checked : Nat := 0
  for field in fields, proof in args do
    if ← liftTermElabM <| isProof proof then
      checkRowCall proof
      checked := checked + 1
      logInfo m!"contract call checked: {field}"
  logInfo m!"contract calls checked: {checked}"

-- A general board identity must specialize to this exact board and this budget.
open Board in
example (I : Source.Interface) (N : Nat) (R : Type) [CommRing R] :
    let board := ofRow R (I.primeFactorsPerClass N)
    let B := (I.binaryTreeDepth N : R)
    units board * factorsClasses B board - factors board * classes B board
      = -(units board * factorsSq board - factors board * factors board) :=
  I.primeClassAndFactorCovariance N R
-- A ring reads the total by transporting the one natural equality.
open Board in
example (I : Source.Interface) (y : ℕ) (R : Type) [CommRing R] :
    units (ofRow R (I.primeFactorsPerClass (2 ^ y))) = ((2 ^ y : ℕ) : R) := by
  rw [units_ofRow, I.primeFactorsPerClass_units]
end Rosetta
-- web:skip-end
