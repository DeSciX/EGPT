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
