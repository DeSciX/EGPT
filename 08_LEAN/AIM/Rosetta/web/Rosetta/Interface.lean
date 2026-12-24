import Rosetta.Foundation.Objects
import Rosetta.Foundation.ShortestCode
import Rosetta.Foundation.Board
import Rosetta.Foundation.Dimensions

/-!
# The source's interface: the one definition of the source

ONE INPUT: `iidEventsTotal`. Each signature is a function of the total alone; the signatures,
the contracts and the two definitions derived below are listed, each with its docstring, in
`README.md` (its block `interface`, written from this file).

A MEMBER of the interface is one name with all its contracts: a signature's contracts are named
`<signature>_…`, and a contract with no signature of its own is a member by its own name
(`README.md`, the block `members`).

The one implementation is `Implementation.lean::Source.implementation`; an object is
`Source.lean::Source`; a member read at an object's total is `Source.lean::Source.Member`.
Declares: `Source.Interface`, `primeClass`, `primeFactors`.
-/
namespace Rosetta
open Board

/-- **THE SOURCE'S INTERFACE.** Signatures, each a function of `iidEventsTotal` alone; then every
contract -/
structure Source.Interface where
  /-- the binary tree depth (folds) of `2 ^ y` events: `binaryTreeDepth (2 ^ y) = y` -/
  binaryTreeDepth : (iidEventsTotal : ℕ) → ℕ
  /-- THE DISTRIBUTION, one list: the prime factors on each prime class, in the classes' order -/
  primeFactorsPerClass : (iidEventsTotal : ℕ) → List ℕ
  /-- the folds of a kind of number at the total: the scale of the kind's object there -/
  entropyInFolds : (iidEventsTotal : ℕ) → NumberKind → ℕ

  /-- a total of `2 ^ y` events has binary tree depth `y` folds -/
  binaryTreeDepth_spec : ∀ y : ℕ, binaryTreeDepth (2 ^ y) = y
  /-- MANDATE, ONE RATE: a cost that adds when counts multiply reads the total of `2 ^ y` as the
  total's `binaryTreeDepth` times its reading of one flip -/
  binaryTreeDepth_ofCost : ∀ (y : ℕ) (M : Type) [AddCancelCommMonoid M] (c : ℕ+ → M),
    (∀ a b, c (a * b) = c a + c b) → c ((2 : ℕ+) ^ y) = binaryTreeDepth (2 ^ y) • c 2

  /-- MANDATE, THE MULTICHOOSE: THE DISTRIBUTION IS THE MULTICHOOSE'S ROW. On a total of `2 ^ y`
  events the list is the row of the multichoose at `y` (`Foundation/Basics.lean::multichooseRow`) -/
  primeFactorsPerClass_spec : ∀ y : ℕ, primeFactorsPerClass (2 ^ y) = multichooseRow y

  /-- The sum of the distribution at a total of `2 ^ y` is that total
  (`Foundation/Boxes.lean::rowTotal`). -/
  primeFactorsPerClass_units : ∀ y : ℕ, (primeFactorsPerClass (2 ^ y)).sum = 2 ^ y

  /-- MANDATE, STRICT CONSERVATION: on the distribution of the total, the entry at
  position b weighs b against the remaining binary tree depth. The covariance is minus the
  variance, cleared of denominators (`Foundation/Board.lean::ofRow`). -/
  primeClassAndFactorCovariance : ∀ (N : ℕ) (R : Type) [CommRing R],
    let board := ofRow R (primeFactorsPerClass N)
    let B := (binaryTreeDepth N : R)
    units board * factorsClasses B board - factors board * classes B board
      = -(units board * factorsSq board - factors board * factors board)

  /-- THE FOLDS OF THE KINDS, FROM THE FOLDS OF THE COUNTS, at a total of `2 ^ y`. The counts'
  folds are the total's `binaryTreeDepth`. A signed count has one fold more; a ratio is a signed
  count twice; a level-one stream has a fold at every count; the top form is a count beside a
  stream -/
  entropyInFolds_spec : ∀ y : ℕ,
    entropyInFolds (2 ^ y) .int = binaryTreeDepth (2 ^ y) + 1
      ∧ entropyInFolds (2 ^ y) .rat = (binaryTreeDepth (2 ^ y) + 1) + (binaryTreeDepth (2 ^ y) + 1)
      ∧ entropyInFolds (2 ^ y) .real = 2 ^ binaryTreeDepth (2 ^ y)
      ∧ entropyInFolds (2 ^ y) .complex = binaryTreeDepth (2 ^ y) + 2 ^ binaryTreeDepth (2 ^ y)

  /-- UNARY TO BINARY: the events of a total of `2 ^ y` are the binary names of `y` places, one
  for one -/
  binaryAddress : ∀ y : ℕ, Nonempty ((Fin y → Bool) ≃ Fin (2 ^ y))
  /-- SAME ENTROPY, SAME CELLS: two spaces of the same folds correspond, each thing at its own
  cell of the row -/
  infoTransportIsIdentity : ∀ (a b : Space) (h : a.scale = b.scale) (x : a.Carrier),
    (b.toSegment (Space.sameEntropyEquiv a b h x)).1 = (a.toSegment x).1
  /-- THE TOTAL IS `2 ^ y` THINGS: the addresses of depth `y` number `2 ^ y` -/
  iidEventsTotal : ∀ y : ℕ, (ShortestCode.allAddr y).length = 2 ^ y
  /-- MANDATE, NO SHORTER CODE: THE TOTAL IS THE SHORTEST CODE. No one-to-one coding of the
  total's `2 ^ y` things into tapes shorter than `y` exists -/
  noShorterCode : ∀ (y : ℕ) (f : ShortestCode.Addr y → {l : List Bool // l.length < y}),
    ¬ Function.Injective f
  /-- MANDATE, ONE CONSTRUCTION, THE STRONG FORM: a map of every row to itself that sends each
  half to the matching half, with the same carry, at every fold, moves no cell -/
  onlyOneEquiv : ∀ (e : ∀ n : ℕ, Segment n → Segment n),
    (∀ n (x : Segment (n + 1)),
      halveSegment n (e (n + 1) x) = (e n (halveSegment n x).1, (halveSegment n x).2)) →
    ∀ n (x : Segment n), e n x = x
  /-- THE CENTRAL LIMIT, EXACT: `C` totals of `y` folds joined, parted by total
  weight, are the boxes of the board of `C * y` folds, and the total is the rows' weights added -/
  dimensions : ∀ y C : ℕ,
    ∃ e : Dimensions.Tables y C ≃ ((s : Fin (C * y + 1)) × Boxes.Box (C * y) s.1),
      ∀ x, ((e x).1 : ℕ) = ((List.finRange C).map fun i => Boxes.box (x i)).sum

namespace Source.Interface

/-- **HOW MANY PRIME CLASSES** the total has: the length of the distribution's list. It has no
contract of its own -/
def primeClass (I : Source.Interface) (iidEventsTotal : ℕ) : ℕ :=
  (I.primeFactorsPerClass iidEventsTotal).length

/-- **HOW MANY PRIME FACTORS** the total has: the sum of the distribution's list.
`Source.Interface.primeFactorsPerClass_units` fixes that sum at every total of the form `2 ^ y`. -/
def primeFactors (I : Source.Interface) (iidEventsTotal : ℕ) : ℕ :=
  (I.primeFactorsPerClass iidEventsTotal).sum

end Source.Interface
end Rosetta
