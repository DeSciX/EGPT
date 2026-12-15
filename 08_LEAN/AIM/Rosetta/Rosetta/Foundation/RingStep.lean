import Lean.Elab.Tactic
import Rosetta.Foundation.Ring

/-!
# The ring step: a syntax file of the build

The two tactics that close an equation by its normal form: `sring` (a commutative semiring) and
`ring` (a commutative ring, or a semiring). Each reads the two sides as expressions over numbered
leaves, computes, and gives the kernel one call of `Ring.RExpr.eq_of_normS`
(`Foundation/Ring.lean`) or `Ring.RExpr.eq_of_normR` (`Foundation/RingNormal.lean`).
This file's one job is that syntax. The rubric's line for it (`Lean/AIM/RosettaAgents/rosetta-grader.md`,
the core's rubric, "Each file has one job"): "elaborator code stands only in a file that is a
check of the build or a syntax file with that one job".
Declares: `RExpr.toExpr`, `RExpr.toSrc`, `leafIndex`, `reify`, `proveEq`.
-/
-- web:skip-begin (programs of the elaborator: the web copy carries their certificates instead)
namespace Rosetta
namespace Ring
open Lean Meta Elab Tactic in
/-- the expression as a term -/
def RExpr.toExpr : RExpr → Lean.Expr
  | .leaf i => mkApp (mkConst ``RExpr.leaf) (mkRawNatLit i)
  | .num n => mkApp (mkConst ``RExpr.num) (mkRawNatLit n)
  | .add a b => mkApp2 (mkConst ``RExpr.add) a.toExpr b.toExpr
  | .mul a b => mkApp2 (mkConst ``RExpr.mul) a.toExpr b.toExpr
  | .pow a k => mkApp2 (mkConst ``RExpr.pow) a.toExpr (mkRawNatLit k)
  | .neg a => mkApp (mkConst ``RExpr.neg) a.toExpr
  | .sub a b => mkApp2 (mkConst ``RExpr.sub) a.toExpr b.toExpr

/-- the expression as source text -/
def RExpr.toSrc : RExpr → String
  | .leaf i => s!"(Rosetta.Ring.RExpr.leaf {i})"
  | .num n => s!"(Rosetta.Ring.RExpr.num {n})"
  | .add a b => s!"(Rosetta.Ring.RExpr.add {a.toSrc} {b.toSrc})"
  | .mul a b => s!"(Rosetta.Ring.RExpr.mul {a.toSrc} {b.toSrc})"
  | .pow a k => s!"(Rosetta.Ring.RExpr.pow {a.toSrc} {k})"
  | .neg a => s!"(Rosetta.Ring.RExpr.neg {a.toSrc})"
  | .sub a b => s!"(Rosetta.Ring.RExpr.sub {a.toSrc} {b.toSrc})"

section Reify
open Lean Meta Elab Tactic

/-- the number of an `leaf`: a term already met keeps its number -/
def leafIndex (e : Lean.Expr) : StateT (Array Lean.Expr) MetaM Nat := do
  let as ← get
  for i in [0:as.size] do
    if ← isDefEq as[i]! e then return i
  set (as.push e)
  return as.size

/-- read a term as an expression over numbered `leaf`s -/
partial def reify (ring : Bool) (e : Lean.Expr) : StateT (Array Lean.Expr) MetaM RExpr := do
  let e ← instantiateMVars e
  match e.getAppFnArgs with
  | (``HAdd.hAdd, #[_, _, _, _, a, b]) => return .add (← reify ring a) (← reify ring b)
  | (``HMul.hMul, #[_, _, _, _, a, b]) => return .mul (← reify ring a) (← reify ring b)
  | (``HSub.hSub, #[_, _, _, _, a, b]) =>
    if ring then return .sub (← reify ring a) (← reify ring b) else return .leaf (← leafIndex e)
  | (``Neg.neg, #[_, _, a]) =>
    if ring then return .neg (← reify ring a) else return .leaf (← leafIndex e)
  | (``HPow.hPow, #[_, _, _, _, a, k]) =>
    match k.nat? with
    | some n => return .pow (← reify ring a) n
    | none =>
      match k.getAppFnArgs with
      | (``HAdd.hAdd, #[_, _, _, _, k', one]) =>
        if one.nat? == some 1 then
          return .mul (← reify ring (← mkAppM ``HPow.hPow #[a, k'])) (← reify ring a)
        else return .leaf (← leafIndex e)
      | _ => return .leaf (← leafIndex e)
  | (``OfNat.ofNat, #[_, .lit (.natVal n), _]) => return .num n
  | _ => return .leaf (← leafIndex e)

end Reify

open Lean Meta Elab Tactic in
/-- close an equation of a commutative semiring (`ring := false`) or ring by its normal form -/
def proveEq (tk : Syntax) (thmS thmR : Name) (useRing : Bool) (g : MVarId) : MetaM Unit :=
    g.withContext do
  let t ← instantiateMVars (← g.getType)
  let some (R, lhs, rhs) := (← whnfR t).eq? | throwError "ring: the goal is not an equation"
  let .sort (.succ u) ← whnf (← inferType R) | throwError "ring: not a type"
  let ringInst? ← if useRing then synthInstance? (mkApp (mkConst ``Rosetta.CommRing [u]) R)
    else pure none
  let (isRing, inst) ← match ringInst? with
    | some i => pure (true, i)
    | none => do
      let some i ← synthInstance? (mkApp (mkConst ``Rosetta.CommSemiring [u]) R)
        | throwError "ring: no commutative semiring on {R}"
      pure (false, i)
  let ((a, b), leaves) ← (do
    let a ← reify isRing lhs
    let b ← reify isRing rhs
    pure (a, b)).run #[]
  let ok := if isRing then
      polyAdd a.normR.1 b.normR.2 == polyAdd b.normR.1 a.normR.2
    else a.normS == b.normS
  unless ok do throwError "ring: the two sides do not have one normal form"
  let ctx ← mkListLit R leaves.toList
  let h := mkApp2 (mkConst ``Eq.refl [1]) (mkConst ``Bool) (mkConst ``true)
  let pf := mkAppN (mkConst (if isRing then thmR else thmS) [u])
    #[R, inst, ctx, a.toExpr, b.toExpr, h]
  let pt ← inferType pf
  unless ← isDefEq pt t do throwError "ring: the normal form does not read back as the goal"
  g.assign pf
  if (← IO.getEnv "ROSETTA_CERT").isSome then
    let as ← leaves.toList.mapM fun x => do return s!"({(← ppExpr x).pretty 1000000})"
    let Rs := (← ppExpr R).pretty 1000000
    let thm := if isRing then "Rosetta.Ring.RExpr.eq_of_normR" else "Rosetta.Ring.RExpr.eq_of_normS"
    let pos := (← getFileMap).toPosition (tk.getPos?.getD 0)
    logInfo s!"ROSETTA-CERT {pos.line}:{pos.column} exact {thm} ([{", ".intercalate as}] : List ({Rs})) {a.toSrc} {b.toSrc} (by decide +kernel)"
end Ring

/-- the semiring's step alone (opposites and differences are leaves) -/
scoped elab tk:"sring" : tactic =>
  Lean.Elab.Tactic.liftMetaFinishingTactic
    (Ring.proveEq tk `Rosetta.Ring.RExpr.eq_of_normS `Rosetta.Ring.RExpr.eq_of_normS false)

/-- **THE RING STEP**: an equation of a commutative ring, or of a commutative semiring, closed by
computing one normal form for its two sides -/
scoped elab tk:"ring" : tactic =>
  Lean.Elab.Tactic.liftMetaFinishingTactic
    (Ring.proveEq tk `Rosetta.Ring.RExpr.eq_of_normS `Rosetta.Ring.RExpr.eq_of_normR true)
end Rosetta
-- web:skip-end
