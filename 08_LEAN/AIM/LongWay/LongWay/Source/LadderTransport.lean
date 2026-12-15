-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Source.Source
public import LongWay.Source.ShareCut

/-!
# Transport on the ladder: the number types at a budget, the levels, and the transport test

1. THE NUMBER TYPES AT A BUDGET. The counts within the budget of `2^t` are the cells of the row of
   `t` folds (`natRow`), and a cell is `t` binary digits (`binaryRow`): the exchange from the unary
   writing, whose length is the count, to the binary writing, whose length is the folds. A signed
   count within the budget is a count and one flip for the side (`intRow`); a pair of signed counts
   is the window (`windowRow`). A level-one stream is read on the row (`realRow`), and the top form
   is read as its share's first `t` carries with its stream on the row (`complexRow`).
2. THE LEVELS. `levelSpace n t` is the level-`n` space over the row of `t` folds; one level more is
   a mark on every thing of the level below (`levelSpace_succ`, the shape of `Nat_L`). A level
   `n + 1` space at the budget `t` and the level `n` space at the budget `2^t` have one scale
   (`levelSpace_shift`), so things are carried down a level and back up (`levelDown`, `levelUp`),
   and any level is carried to its row and back (`levelRow`). The finer step is one fold
   (`foldUp`): two copies of a row are the row one fold on.
3. THE TRANSPORT TEST. A test names two spaces. Its one check is that their scales, whole numbers
   of folds, are equal (`TransportTest.scalesAgree`). A passed check gives the transport, and the
   transport keeps the cell and returns (`TransportTest.transportWhenScalesAgree`, `transportWhenScalesAgree_cell`, `transportWhenScalesAgree_back`). The tests at
   the end are stated for every budget; the controls are spaces whose scales differ.

4. THE TRANSPORT ON THE SOURCE. A member of the source is a statement of the budget's folds with
   its proof from any instance (`IIDParticleSource.Member`). The same stream at another budget is
   a source (`sameStreamAtBudget`), so every kind has its source at its own scale (`sourceAtScaleOfKind`), a kind at the
   budget is a count at its scale by `rfl` (`everyKindIsACountAtItsScale`), and every member holds at the scale
   of every kind (`memberHoldsOnKind`); between two kinds of one entropy a member is one statement
   (`memberIsOneStatementAcrossKinds`). A number of any kind is read on its space and sent through the folds
   (`readNumberAtBudget`, `sendNumberThroughFolds`). Every member of the class is a `Member` whose statement is the class field's
   own type (`Member.everyClassField`), and a kind is transported whole (`deepCopy`): the source at its scale
   with every member, its things as counts, the stream kept. A check at build time stops the build when
   a class field has no `Member` in the list. A definition on one kind is applied to another of the
   same entropy (`applyDefinitionFromKind`), an operation likewise (`carryOperationToKind`), every thing of every kind
   is a count within its scale (`asCountWithinScale`), and a definition on the counts applies to any kind
   (`applyCountDefinition`). A whole theorem is carried in one call: any law of an operation, an identity between two
   expressions in any number of things (`OpTerm`, `OpTerm.law_iff`, `carryLawToKind`), and any
   statement about every thing or some thing of a kind (`carryForAllToKind`, `carryExistsToKind`). Planck's law is a member (`planck`), and on the level-one streams it is the
   member at the budget of `2^(2^t)` (`planck_on_real`).

Written by hand, choice-free. Nothing here is about zeros of zeta.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace LadderTransport

open SpaceLadder SpaceLadder.Space

/-! ## 1. The number types at a budget -/

/-- the counts within the budget of `2^t` -/
abbrev NatAt (t : ℕ) : Type := {m : EntropyNat // EntropyNat.toNat m < 2 ^ t}

/-- **A COUNT WITHIN THE BUDGET IS A CELL OF THE ROW**: the unary writing's length is the cell -/
def natRow (t : ℕ) : NatAt t ≃ (Space.row t).Carrier where
  toFun m := ⟨EntropyNat.toNat m.1, m.2⟩
  invFun i := ⟨EntropyNat.ofNat i.1, (EntropyNat.ofNat_toNat i.1).symm ▸ i.2⟩
  left_inv m := Subtype.ext (EntropyNat.toNat_ofNat m.1)
  right_inv i := Fin.ext (EntropyNat.ofNat_toNat i.1)

/-- the cell of a count is the length of its unary writing -/
theorem natRow_cell (t : ℕ) (m : NatAt t) : (natRow t m).1 = m.1.val.length := rfl

/-- **UNARY TO BINARY**: a count within the budget of `2^t`, written in up to `2^t` marks, is `t`
binary digits -/
def binaryRow (t : ℕ) : NatAt t ≃ (Fin t → Bool) := (natRow t).trans (marksSegment t).symm

/-- the signed counts within the budget: a count and one flip for the side -/
abbrev IntAt (t : ℕ) : Type := NatAt t × Bool

/-- a signed count within the budget is a signed count -/
def IntAt.toInt {t : ℕ} (z : IntAt t) : EntropyInt := (z.1.1, z.2)

/-- **A SIGNED COUNT WITHIN THE BUDGET IS A THING OF TWO ROWS** -/
def intRow (t : ℕ) : IntAt t ≃ (Space.two (Space.row t)).Carrier :=
  (Equiv.prodComm (NatAt t) Bool).trans
    ((Equiv.prodCongr (Equiv.refl Bool) (natRow t)).trans (Equiv.boolProdEquivSum (Segment t)))

/-- **A PAIR OF SIGNED COUNTS WITHIN THE BUDGET IS A THING OF THE WINDOW** -/
def windowRow (t : ℕ) :
    IntAt t × IntAt t ≃ (Space.prod (Space.two (Space.row t)) (Space.two (Space.row t))).Carrier :=
  Equiv.prodCongr (intRow t) (intRow t)

/-- **A LEVEL-ONE STREAM READ AT THE BUDGET** is its marks on the row (`onSegment`, the owner) -/
def realRow (t : ℕ) (x : EntropyReal) : (Space.level (Space.row t)).Carrier := onSegment x t

/-- **THE TOP FORM READ AT THE BUDGET**: the share's first `t` carries, as a cell of the row, with
the stream's marks on the row -/
def complexRow (t : ℕ) (z : EntropyComplex) :
    (Space.prod (Space.row t) (Space.level (Space.row t))).Carrier :=
  (marksSegment t (fun i => z.re.carry (EntropyNat.ofNat i.1)), onSegment z.im t)

/-! ## 2. The levels -/

/-- **THE LEVEL-`n` SPACE OVER THE ROW OF `t` FOLDS** -/
def levelSpace : ℕ → ℕ → Space
  | 0, t => Space.row t
  | n + 1, t => Space.level (levelSpace n t)

/-- one level more is a mark on every thing of the level below: the shape of `Nat_L` -/
theorem levelSpace_succ (n t : ℕ) :
    (levelSpace (n + 1) t).Carrier = ((levelSpace n t).Carrier → Bool) := rfl

/-- the scale of one level more is two to the scale below -/
theorem levelSpace_scale_succ (n t : ℕ) :
    (levelSpace (n + 1) t).scale = 2 ^ (levelSpace n t).scale := rfl

/-- **ONE LEVEL UP AT THE BUDGET IS THE SAME LEVEL AT THE BUDGET OF THE MARKS** -/
theorem levelSpace_shift : ∀ n t : ℕ, (levelSpace (n + 1) t).scale = (levelSpace n (2 ^ t)).scale
  | 0, _ => rfl
  | n + 1, t => congrArg (fun k => 2 ^ k) (levelSpace_shift n t)

/-- **DOWN A LEVEL**: a thing of level `n + 1` at the budget `t` is a thing of level `n` at the
budget `2^t` -/
def levelDown (n t : ℕ) : (levelSpace (n + 1) t).Carrier ≃ (levelSpace n (2 ^ t)).Carrier :=
  Space.sameEntropyEquiv _ _ (levelSpace_shift n t)

/-- **UP A LEVEL**: the same transport, read the other way -/
def levelUp (n t : ℕ) : (levelSpace n (2 ^ t)).Carrier ≃ (levelSpace (n + 1) t).Carrier :=
  (levelDown n t).symm

/-- **ANY LEVEL TO ITS ROW** -/
def levelRow (n t : ℕ) : (levelSpace n t).Carrier ≃ Segment (levelSpace n t).scale :=
  (levelSpace n t).toSegment

/-- **ONE FOLD**, the finer step: two copies of a row are the row one fold on -/
def foldUp (t : ℕ) : (Space.two (Space.row t)).Carrier ≃ (Space.row (t + 1)).Carrier :=
  Space.sameEntropyEquiv (Space.two (Space.row t)) (Space.row (t + 1)) rfl

/-! ## 3. The transport test -/

/-- **A TRANSPORT TEST** names the two spaces -/
structure TransportTest where
  /-- the space the things come from -/
  src : Space
  /-- the space they are sent to -/
  dst : Space

namespace TransportTest

/-- **THE CHECK**: the two scales, whole numbers of folds, are equal -/
def scalesAgree (T : TransportTest) : Bool := decide (T.src.scale = T.dst.scale)

/-- **A PASSED CHECK GIVES THE TRANSPORT** -/
def transportWhenScalesAgree (T : TransportTest) (h : T.scalesAgree = true) : T.src.Carrier ≃ T.dst.Carrier :=
  Space.sameEntropyEquiv T.src T.dst (of_decide_eq_true h)

/-- the transport keeps the cell of the row -/
theorem transportWhenScalesAgree_cell (T : TransportTest) (h : T.scalesAgree = true) (x : T.src.Carrier) :
    (T.dst.toSegment (T.transportWhenScalesAgree h x)).1 = (T.src.toSegment x).1 :=
  Space.sameEntropyEquiv_cell T.src T.dst (of_decide_eq_true h) x

/-- the test read the other way -/
def back (T : TransportTest) : TransportTest := ⟨T.dst, T.src⟩

/-- the check passes one way exactly when it passes the other -/
theorem scalesAgree_back (T : TransportTest) (h : T.scalesAgree = true) : T.back.scalesAgree = true :=
  decide_eq_true (of_decide_eq_true h).symm

/-- the transport returns: there and back is where it started -/
theorem transportWhenScalesAgree_back (T : TransportTest) (h : T.scalesAgree = true) (x : T.src.Carrier) :
    T.back.transportWhenScalesAgree (T.scalesAgree_back h) (T.transportWhenScalesAgree h x) = x :=
  T.src.toSegment.injective (Fin.ext
    ((T.back.transportWhenScalesAgree_cell (T.scalesAgree_back h) (T.transportWhenScalesAgree h x)).trans (T.transportWhenScalesAgree_cell h x)))

end TransportTest

/-- the test between two kinds at two sources' budgets -/
def kindTest (α : Type) (t : ℕ) [IIDParticleSource α t] (β : Type) (u : ℕ) [IIDParticleSource β u]
    (k k' : NumberKind) : TransportTest :=
  ⟨IIDParticleSource.spaceOfKindAtBudget α t k, IIDParticleSource.spaceOfKindAtBudget β u k'⟩

/-- **THE CHECK IS `hasSameEntropyAs`**: the kind test passes exactly when the entropies compare -/
theorem kindTest_scalesAgree_iff (α : Type) (t : ℕ) [IIDParticleSource α t]
    (β : Type) (u : ℕ) [IIDParticleSource β u] (k k' : NumberKind) :
    (kindTest α t β u k k').scalesAgree = true ↔ IIDParticleSource.hasSameEntropyAs α t β u k k' :=
  decide_eq_true_iff

/-! ### The tests, for every budget -/

/-- a signed count is a count one fold on -/
theorem test_int_nat (t : ℕ) : (TransportTest.mk (.two (.row t)) (.row (t + 1))).scalesAgree = true :=
  decide_eq_true rfl

/-- the window is a count at twice the signed count's folds -/
theorem test_window_nat (t : ℕ) :
    (TransportTest.mk (.prod (.two (.row t)) (.two (.row t))) (.row ((t + 1) + (t + 1)))).scalesAgree
      = true :=
  decide_eq_true rfl

/-- a level-one space at the budget is a count at the budget of the marks -/
theorem test_real_nat (t : ℕ) : (TransportTest.mk (.level (.row t)) (.row (2 ^ t))).scalesAgree = true :=
  decide_eq_true rfl

/-- the top form at the budget is a count at `t + 2^t` folds -/
theorem test_complex_nat (t : ℕ) :
    (TransportTest.mk (.prod (.row t) (.level (.row t))) (.row (t + 2 ^ t))).scalesAgree = true :=
  decide_eq_true rfl

/-- down a level, at every level and budget -/
theorem test_level (n t : ℕ) :
    (TransportTest.mk (levelSpace (n + 1) t) (levelSpace n (2 ^ t))).scalesAgree = true :=
  decide_eq_true (levelSpace_shift n t)

/-- three directions of a row are the row of three times the folds -/
theorem test_cube (t : ℕ) : (TransportTest.mk (.pow 3 (.row t)) (.row (3 * t))).scalesAgree = true :=
  decide_eq_true rfl

/-- at the budget of three folds a level-one space and the window have one scale, eight folds -/
theorem test_level_window_three :
    (TransportTest.mk (.level (.row 3)) (.prod (.two (.row 3)) (.two (.row 3)))).scalesAgree = true := by
  decide

/-! ### The controls: scales that differ are refused by the check -/

/-- a row is not the row one fold on -/
theorem control_fold : (TransportTest.mk (.row 3) (.row 4)).scalesAgree = false := by decide

/-- a signed count at a budget is not a count at the same budget -/
theorem control_int : (TransportTest.mk (.two (.row 3)) (.row 3)).scalesAgree = false := by decide

/-- at the budget of four folds they do not: sixteen folds against ten -/
theorem control_level :
    (TransportTest.mk (.level (.row 4)) (.prod (.two (.row 4)) (.two (.row 4)))).scalesAgree = false := by
  decide

/-! ## 3b. Laws of an operation, carried whole across an Equiv -/

/-- **AN EXPRESSION** in `n` things and one operation -/
inductive OpTerm (n : ℕ) : Type
  | var (i : Fin n)
  | app (a b : OpTerm n)

namespace OpTerm

/-- the value of an expression, given the operation and the things -/
def eval {X : Type} (op : X → X → X) {n : ℕ} : OpTerm n → (Fin n → X) → X
  | var i, xs => xs i
  | app a b, xs => op (a.eval op xs) (b.eval op xs)

/-- an operation carried across an Equiv -/
def carried {X Y : Type} (e : X ≃ Y) (op : X → X → X) : Y → Y → Y :=
  fun a b => e (op (e.symm a) (e.symm b))

/-- the Equiv carries every expression: the value, carried, is the value on the carried things -/
theorem eval_carried {X Y : Type} (e : X ≃ Y) (op : X → X → X) {n : ℕ} :
    ∀ (tm : OpTerm n) (xs : Fin n → X),
      e (tm.eval op xs) = tm.eval (carried e op) (fun i => e (xs i))
  | var _, _ => rfl
  | app a b, xs => by
    show e (op (a.eval op xs) (b.eval op xs))
      = e (op (e.symm (a.eval (carried e op) (fun i => e (xs i))))
          (e.symm (b.eval (carried e op) (fun i => e (xs i)))))
    rw [← eval_carried e op a xs, ← eval_carried e op b xs, Equiv.symm_apply_apply,
      Equiv.symm_apply_apply]

/-- **EVERY LAW OF AN OPERATION IS CARRIED WHOLE**: an identity between two expressions holds for
the operation exactly when it holds for the carried operation -/
theorem law_iff {X Y : Type} (e : X ≃ Y) (op : X → X → X) {n : ℕ} (l r : OpTerm n) :
    (∀ xs : Fin n → X, l.eval op xs = r.eval op xs)
      ↔ (∀ ys : Fin n → Y, l.eval (carried e op) ys = r.eval (carried e op) ys) := by
  constructor
  · intro H ys
    have hy : (fun i => e (e.symm (ys i))) = ys := funext fun i => e.apply_symm_apply (ys i)
    have h := congrArg e (H (fun i => e.symm (ys i)))
    rw [eval_carried, eval_carried, hy] at h
    exact h
  · intro H xs
    apply e.injective
    rw [eval_carried, eval_carried]
    exact H _

end OpTerm

/-! ## 4. The transport on the source: a member at one budget is the member at the kind's scale -/

end LadderTransport
end Physics

open Physics.LadderTransport Physics.SpaceLadder

/-- **A MEMBER OF THE SOURCE**: a statement of the budget's folds, with its proof from any
instance at those folds -/
structure IIDParticleSource.Member where
  /-- the statement, at a budget of `u` folds -/
  stmt : ℕ → Prop
  /-- any instance at `u` folds proves it -/
  holds : ∀ (β : Type) (u : ℕ) [IIDParticleSource β u], stmt u

namespace IIDParticleSource

/-- **THE SAME STREAM AT ANOTHER BUDGET**: only the budget changes -/
@[reducible] def sameStreamAtBudget (α : Type) (t : ℕ) [inst : IIDParticleSource α t] (u : ℕ) :
    IIDParticleSource α u :=
  { stream := inst.stream }

/-- the stream is kept -/
theorem sameStreamAtBudget_stream (α : Type) (t : ℕ) [inst : IIDParticleSource α t] (u n : ℕ) :
    (sameStreamAtBudget α t u).stream n = inst.stream n := rfl

/-- **THE SOURCE OF A KIND**: the same stream at the budget of the kind's scale -/
@[reducible] def sourceAtScaleOfKind (α : Type) (t : ℕ) [IIDParticleSource α t] (k : NumberKind) :
    IIDParticleSource α (entropyInFolds α t k) :=
  sameStreamAtBudget α t (entropyInFolds α t k)

/-- **A KIND AT THE BUDGET IS A COUNT AT ITS SCALE**: the entropies compare, by `rfl` -/
theorem everyKindIsACountAtItsScale (α : Type) (t : ℕ) [IIDParticleSource α t] (k : NumberKind) :
    @hasSameEntropyAs α t _ α (entropyInFolds α t k) (sourceAtScaleOfKind α t k) k .nat := rfl

/-- **A THING OF ANY KIND, SENT TO THE COUNTS AT THE KIND'S SCALE** -/
def toCount (α : Type) (t : ℕ) [IIDParticleSource α t] (k : NumberKind) :
    (spaceOfKindAtBudget α t k).Carrier ≃ Segment (entropyInFolds α t k) :=
  @sameEntropyEquiv α t _ α (entropyInFolds α t k) (sourceAtScaleOfKind α t k) k .nat (everyKindIsACountAtItsScale α t k)

/-- **THE GENERAL TRANSPORT**: every member of the source holds at the scale of every kind, from
the source of that kind. Only the budget changes -/
theorem memberHoldsOnKind (α : Type) (t : ℕ) [IIDParticleSource α t] (M : Member) (k : NumberKind) :
    M.stmt (entropyInFolds α t k) :=
  @Member.holds M α (entropyInFolds α t k) (sourceAtScaleOfKind α t k)

/-- **THE TRANSPORT BETWEEN TWO KINDS OF ONE ENTROPY**: a member read on the one is the member
read on the other -/
theorem memberIsOneStatementAcrossKinds (α : Type) (t : ℕ) [IIDParticleSource α t]
    (β : Type) (u : ℕ) [IIDParticleSource β u] (k k' : NumberKind)
    (h : hasSameEntropyAs α t β u k k') (M : Member) :
    M.stmt (entropyInFolds α t k) ↔ M.stmt (entropyInFolds β u k') :=
  Iff.of_eq (congrArg M.stmt h)

/-- the type of a kind within the budget, in the library's own types -/
def TypeAt (t : ℕ) : NumberKind → Type
  | .nat => NatAt t
  | .int => IntAt t
  | .rat => IntAt t × IntAt t
  | .real => EntropyReal
  | .complex => EntropyComplex

/-- **READ A NUMBER OF ANY KIND ON ITS SPACE AT THE BUDGET** -/
def readNumberAtBudget (α : Type) (t : ℕ) [IIDParticleSource α t] :
    (k : NumberKind) → TypeAt t k → (spaceOfKindAtBudget α t k).Carrier
  | .nat => natRow t
  | .int => intRow t
  | .rat => windowRow t
  | .real => realRow t
  | .complex => complexRow t

/-- **SEND A NUMBER OF ANY KIND THROUGH THE FOLDS** to the counts at the kind's scale -/
def sendNumberThroughFolds (α : Type) (t : ℕ) [IIDParticleSource α t] (k : NumberKind) (x : TypeAt t k) :
    Segment (entropyInFolds α t k) :=
  toCount α t k (readNumberAtBudget α t k x)

/-- **PLANCK'S LAW AS A MEMBER**: offered the whole budget, a mode of label `f` takes its rides and
leaves a whole leftover, label times rides plus leftover being the budget; the labels are
`f + 1`, every label from one -/
def planck : Member where
  stmt u := ∀ f : ℕ,
    (f + 1) * (Physics.OneBudget.posRides (f + 1) (2 ^ u)).length + 2 ^ u % (f + 1) = 2 ^ u
  holds _ _ inst := fun f => inst.leftoverBooks.1 (f + 1) (Nat.succ_le_succ (Nat.zero_le f))

/-! ### Every member of the class, as a `Member`. The statement is the class field's own type,
read at the budget `u`; nothing is retyped -/

namespace Member

/-- the class's `ownPath`, as a member -/
def ownPath : Member where
  stmt u := type_of% (@IIDParticleSource.ownPath Unit u { stream := fun _ => () })
  holds _ _ inst := inst.ownPath

/-- the class's `records`, as a member -/
def records : Member where
  stmt u := type_of% (@IIDParticleSource.records Unit u { stream := fun _ => () })
  holds _ _ inst := inst.records

/-- the class's `unitsOnLabels`, as a member -/
def unitsOnLabels : Member where
  stmt u := type_of% (@IIDParticleSource.unitsOnLabels Unit u { stream := fun _ => () })
  holds _ _ inst := inst.unitsOnLabels

/-- the class's `unitsInBoxes`, as a member -/
def unitsInBoxes : Member where
  stmt u := type_of% (@IIDParticleSource.unitsInBoxes Unit u { stream := fun _ => () })
  holds _ _ inst := inst.unitsInBoxes

/-- the class's `ownPrimes`, as a member -/
def ownPrimes : Member where
  stmt u := type_of% (@IIDParticleSource.ownPrimes Unit u { stream := fun _ => () })
  holds _ _ inst := inst.ownPrimes

/-- the class's `lfta`, as a member -/
def lfta : Member where
  stmt u := type_of% (@IIDParticleSource.lfta Unit u { stream := fun _ => () })
  holds _ _ inst := inst.lfta

/-- the class's `budgetRecord`, as a member -/
def budgetRecord : Member where
  stmt u := type_of% (@IIDParticleSource.budgetRecord Unit u { stream := fun _ => () })
  holds _ _ inst := inst.budgetRecord

/-- the class's `budgetLog`, as a member -/
def budgetLog : Member where
  stmt u := type_of% (@IIDParticleSource.budgetLog Unit u { stream := fun _ => () })
  holds _ _ inst := inst.budgetLog

/-- the class's `leftoverBooks`, as a member -/
def leftoverBooks : Member where
  stmt u := type_of% (@IIDParticleSource.leftoverBooks Unit u { stream := fun _ => () })
  holds _ _ inst := inst.leftoverBooks

/-- the class's `condAdditivity`, as a member -/
def condAdditivity : Member where
  stmt u := type_of% (@IIDParticleSource.condAdditivity Unit u { stream := fun _ => () })
  holds _ _ inst := inst.condAdditivity

/-- the class's `equalHalves`, as a member -/
def equalHalves : Member where
  stmt u := type_of% (@IIDParticleSource.equalHalves Unit u { stream := fun _ => () })
  holds _ _ inst := inst.equalHalves

/-- the class's `mirrorBooks`, as a member -/
def mirrorBooks : Member where
  stmt u := type_of% (@IIDParticleSource.mirrorBooks Unit u { stream := fun _ => () })
  holds _ _ inst := inst.mirrorBooks

/-- the class's `emptyRecord`, as a member -/
def emptyRecord : Member where
  stmt u := type_of% (@IIDParticleSource.emptyRecord Unit u { stream := fun _ => () })
  holds _ _ inst := inst.emptyRecord

/-- the class's `covariance`, as a member -/
def covariance : Member where
  stmt u := type_of% (@IIDParticleSource.covariance Unit u { stream := fun _ => () })
  holds _ _ inst := inst.covariance

/-- the class's `equalSpreads`, as a member -/
def equalSpreads : Member where
  stmt u := type_of% (@IIDParticleSource.equalSpreads Unit u { stream := fun _ => () })
  holds _ _ inst := inst.equalSpreads

/-- the class's `zeroEvent`, as a member -/
def zeroEvent : Member where
  stmt u := type_of% (@IIDParticleSource.zeroEvent Unit u { stream := fun _ => () })
  holds _ _ inst := inst.zeroEvent

/-- the class's `shareHalving`, as a member -/
def shareHalving : Member where
  stmt u := type_of% (@IIDParticleSource.shareHalving Unit u { stream := fun _ => () })
  holds _ _ inst := inst.shareHalving

/-- the class's `wholeDoubling`, as a member -/
def wholeDoubling : Member where
  stmt u := type_of% (@IIDParticleSource.wholeDoubling Unit u { stream := fun _ => () })
  holds _ _ inst := inst.wholeDoubling

/-- the class's `logAdds`, as a member -/
def logAdds : Member where
  stmt u := type_of% (@IIDParticleSource.logAdds Unit u { stream := fun _ => () })
  holds _ _ inst := inst.logAdds

/-- the class's `logMono`, as a member -/
def logMono : Member where
  stmt u := type_of% (@IIDParticleSource.logMono Unit u { stream := fun _ => () })
  holds _ _ inst := inst.logMono

/-- the class's `logOne`, as a member -/
def logOne : Member where
  stmt u := type_of% (@IIDParticleSource.logOne Unit u { stream := fun _ => () })
  holds _ _ inst := inst.logOne

/-- the class's `budgetCost`, as a member -/
def budgetCost : Member where
  stmt u := type_of% (@IIDParticleSource.budgetCost Unit u { stream := fun _ => () })
  holds _ _ inst := inst.budgetCost

/-- the class's `trapping`, as a member -/
def trapping : Member where
  stmt u := type_of% (@IIDParticleSource.trapping Unit u { stream := fun _ => () })
  holds _ _ inst := inst.trapping

/-- the class's `costIsCount`, as a member -/
def costIsCount : Member where
  stmt u := type_of% (@IIDParticleSource.costIsCount Unit u { stream := fun _ => () })
  holds _ _ inst := inst.costIsCount

/-- the class's `sameScale`, as a member -/
def sameScale : Member where
  stmt u := type_of% (@IIDParticleSource.sameScale Unit u { stream := fun _ => () })
  holds _ _ inst := inst.sameScale

/-- the class's `uniqueRate`, as a member -/
def uniqueRate : Member where
  stmt u := type_of% (@IIDParticleSource.uniqueRate Unit u { stream := fun _ => () })
  holds _ _ inst := inst.uniqueRate

/-- the class's `logOrderIsScaleOrder`, as a member -/
def logOrderIsScaleOrder : Member where
  stmt u := type_of% (@IIDParticleSource.logOrderIsScaleOrder Unit u { stream := fun _ => () })
  holds _ _ inst := inst.logOrderIsScaleOrder

/-- the class's `complexityIsAddress`, as a member -/
def complexityIsAddress : Member where
  stmt u := type_of% (@IIDParticleSource.complexityIsAddress Unit u { stream := fun _ => () })
  holds _ _ inst := inst.complexityIsAddress

/-- the class's `shorterCount`, as a member -/
def shorterCount : Member where
  stmt u := type_of% (@IIDParticleSource.shorterCount Unit u { stream := fun _ => () })
  holds _ _ inst := inst.shorterCount

/-- the class's `noShorterCode`, as a member -/
def noShorterCode : Member where
  stmt u := type_of% (@IIDParticleSource.noShorterCode Unit u { stream := fun _ => () })
  holds _ _ inst := inst.noShorterCode

/-- **EVERY MEMBER OF THE CLASS** -/
def everyClassField : List Member :=
  [ownPath, records, unitsOnLabels, unitsInBoxes, ownPrimes, lfta, budgetRecord, budgetLog, leftoverBooks, condAdditivity, equalHalves, mirrorBooks, emptyRecord, covariance, equalSpreads, zeroEvent, shareHalving, wholeDoubling, logAdds, logMono, logOne, budgetCost, trapping, costIsCount, sameScale, uniqueRate, logOrderIsScaleOrder, complexityIsAddress, shorterCount, noShorterCode]

end Member

-- THE CONFORMANCE CHECK: the build stops when a field of the class has no `Member` in
-- `Member.everyClassField`
open Lean Elab Command in
run_cmd do
  let env ← getEnv
  let fields := (getStructureFields env ``InformationTheory.IIDParticleSource).filter (· != `stream)
  let some all := env.find? ``InformationTheory.IIDParticleSource.Member.everyClassField
    | throwError "conformance: Member.everyClassField is missing"
  let used := all.value!.getUsedConstants
  for f in fields do
    unless used.contains (``InformationTheory.IIDParticleSource.Member ++ f) do
      throwError "conformance: the class field {f} has no Member in Member.everyClassField"
  logInfo m!"conformance: {fields.size} class fields, each with its Member in Member.everyClassField"

/-- **A KIND, TRANSPORTED WHOLE**: the source at the kind's scale, carrying every member of the
class there; the kind's things as the counts at that scale; and the stream, kept -/
structure Transported (α : Type) (t : ℕ) [inst : IIDParticleSource α t] (k : NumberKind) where
  /-- the source at the kind's scale: every member of the class, at the new budget -/
  source : IIDParticleSource α (entropyInFolds α t k)
  /-- the kind's things are the counts at that scale -/
  things : (spaceOfKindAtBudget α t k).Carrier ≃ Segment (entropyInFolds α t k)
  /-- the stream is the one it came from -/
  stream_kept : ∀ n : ℕ, source.stream n = inst.stream n

/-- **THE DEEP COPY**: a kind at the budget, transported whole to the counts at its scale -/
def deepCopy (α : Type) (t : ℕ) [IIDParticleSource α t] (k : NumberKind) : Transported α t k where
  source := sourceAtScaleOfKind α t k
  things := toCount α t k
  stream_kept := fun _ => rfl

/-- the deep copy carries every statement that any instance proves -/
theorem deepCopy_member (α : Type) (t : ℕ) [IIDParticleSource α t] (k : NumberKind) (M : Member) :
    M.stmt (entropyInFolds α t k) :=
  @Member.holds M α (entropyInFolds α t k) (deepCopy α t k).source

/-- **THE DEEP COPY CARRIES EVERY MEMBER OF THE CLASS** -/
theorem deepCopy_all (α : Type) (t : ℕ) [IIDParticleSource α t] (k : NumberKind) :
    ∀ M ∈ Member.everyClassField, M.stmt (entropyInFolds α t k) :=
  fun M _ => deepCopy_member α t k M

/-- the things of the copy keep their cell of the row -/
theorem deepCopy_cell (α : Type) (t : ℕ) [IIDParticleSource α t] (k : NumberKind)
    (x : (spaceOfKindAtBudget α t k).Carrier) :
    ((deepCopy α t k).things x).1 = ((spaceOfKindAtBudget α t k).toSegment x).1 :=
  @transformThingTo_cell α t _ α (entropyInFolds α t k) (sourceAtScaleOfKind α t k) k .nat (everyKindIsACountAtItsScale α t k) x

/-! ### A definition on one kind, applied to another of the same entropy -/

/-- **A DEFINITION ON ONE KIND, APPLIED TO ANOTHER OF THE SAME ENTROPY**: anything defined on the
things of the first kind is defined on the things of the second, through the strong Equiv -/
def applyDefinitionFromKind (α : Type) (t : ℕ) [IIDParticleSource α t] (β : Type) (u : ℕ)
    [IIDParticleSource β u] (k k' : NumberKind) (h : hasSameEntropyAs α t β u k k') {γ : Sort*}
    (F : (spaceOfKindAtBudget α t k).Carrier → γ) : (spaceOfKindAtBudget β u k').Carrier → γ :=
  fun y => F ((sameEntropyEquiv α t β u k k' h).symm y)

/-- the definition applied to a transformed thing is the definition on the thing -/
theorem applyDefinitionFromKind_apply (α : Type) (t : ℕ) [IIDParticleSource α t] (β : Type) (u : ℕ)
    [IIDParticleSource β u] (k k' : NumberKind) (h : hasSameEntropyAs α t β u k k') {γ : Sort*}
    (F : (spaceOfKindAtBudget α t k).Carrier → γ) (x : (spaceOfKindAtBudget α t k).Carrier) :
    applyDefinitionFromKind α t β u k k' h F (transformThingTo α t β u k k' h x) = F x :=
  congrArg F ((sameEntropyEquiv α t β u k k' h).symm_apply_apply x)

/-- **AN OPERATION ON ONE KIND, AS AN OPERATION ON ANOTHER OF THE SAME ENTROPY** -/
def carryOperationToKind (α : Type) (t : ℕ) [IIDParticleSource α t] (β : Type) (u : ℕ)
    [IIDParticleSource β u] (k k' : NumberKind) (h : hasSameEntropyAs α t β u k k')
    (op : (spaceOfKindAtBudget α t k).Carrier → (spaceOfKindAtBudget α t k).Carrier → (spaceOfKindAtBudget α t k).Carrier) :
    (spaceOfKindAtBudget β u k').Carrier → (spaceOfKindAtBudget β u k').Carrier → (spaceOfKindAtBudget β u k').Carrier :=
  fun a b => sameEntropyEquiv α t β u k k' h
    (op ((sameEntropyEquiv α t β u k k' h).symm a) ((sameEntropyEquiv α t β u k k' h).symm b))

/-- the transform carries the operation: the transform of a result is the result on the
transforms -/
theorem carryOperationToKind_apply (α : Type) (t : ℕ) [IIDParticleSource α t] (β : Type) (u : ℕ)
    [IIDParticleSource β u] (k k' : NumberKind) (h : hasSameEntropyAs α t β u k k')
    (op : (spaceOfKindAtBudget α t k).Carrier → (spaceOfKindAtBudget α t k).Carrier → (spaceOfKindAtBudget α t k).Carrier)
    (x y : (spaceOfKindAtBudget α t k).Carrier) :
    transformThingTo α t β u k k' h (op x y)
      = carryOperationToKind α t β u k k' h op (transformThingTo α t β u k k' h x)
          (transformThingTo α t β u k k' h y) := by
  show sameEntropyEquiv α t β u k k' h (op x y)
    = sameEntropyEquiv α t β u k k' h
        (op ((sameEntropyEquiv α t β u k k' h).symm (sameEntropyEquiv α t β u k k' h x))
          ((sameEntropyEquiv α t β u k k' h).symm (sameEntropyEquiv α t β u k k' h y)))
  rw [Equiv.symm_apply_apply, Equiv.symm_apply_apply]

/-- the operation carried by `carryOperationToKind` is the operation carried across the strong Equiv -/
theorem carryOperationToKind_carried (α : Type) (t : ℕ) [IIDParticleSource α t] (β : Type) (u : ℕ)
    [IIDParticleSource β u] (k k' : NumberKind) (h : hasSameEntropyAs α t β u k k')
    (op : (spaceOfKindAtBudget α t k).Carrier → (spaceOfKindAtBudget α t k).Carrier → (spaceOfKindAtBudget α t k).Carrier) :
    carryOperationToKind α t β u k k' h op = OpTerm.carried (sameEntropyEquiv α t β u k k' h) op := rfl

/-- **A WHOLE THEOREM, CARRIED IN ONE CALL**: any law of an operation on one kind, an identity
between two expressions in any number of things, holds exactly when it holds for the operation
on the other kind of the same entropy -/
theorem carryLawToKind (α : Type) (t : ℕ) [IIDParticleSource α t] (β : Type) (u : ℕ)
    [IIDParticleSource β u] (k k' : NumberKind) (h : hasSameEntropyAs α t β u k k')
    (op : (spaceOfKindAtBudget α t k).Carrier → (spaceOfKindAtBudget α t k).Carrier → (spaceOfKindAtBudget α t k).Carrier)
    {n : ℕ} (l r : OpTerm n) :
    (∀ xs : Fin n → (spaceOfKindAtBudget α t k).Carrier, l.eval op xs = r.eval op xs)
      ↔ (∀ ys : Fin n → (spaceOfKindAtBudget β u k').Carrier,
          l.eval (carryOperationToKind α t β u k k' h op) ys = r.eval (carryOperationToKind α t β u k k' h op) ys) :=
  OpTerm.law_iff (sameEntropyEquiv α t β u k k' h) op l r

/-- **A THEOREM ABOUT EVERY THING, CARRIED IN ONE CALL**: a property holds of every thing of one
kind exactly when the transformed property holds of every thing of the other -/
theorem carryForAllToKind (α : Type) (t : ℕ) [IIDParticleSource α t] (β : Type) (u : ℕ)
    [IIDParticleSource β u] (k k' : NumberKind) (h : hasSameEntropyAs α t β u k k')
    (P : (spaceOfKindAtBudget α t k).Carrier → Prop) :
    (∀ x, P x) ↔ (∀ y, applyDefinitionFromKind α t β u k k' h P y) :=
  ⟨fun H y => H _, fun H x => by
    have hx := H (sameEntropyEquiv α t β u k k' h x)
    unfold applyDefinitionFromKind at hx
    rw [Equiv.symm_apply_apply] at hx
    exact hx⟩

/-- a thing with a property exists in one kind exactly when one exists in the other -/
theorem carryExistsToKind (α : Type) (t : ℕ) [IIDParticleSource α t] (β : Type) (u : ℕ)
    [IIDParticleSource β u] (k k' : NumberKind) (h : hasSameEntropyAs α t β u k k')
    (P : (spaceOfKindAtBudget α t k).Carrier → Prop) :
    (∃ x, P x) ↔ (∃ y, applyDefinitionFromKind α t β u k k' h P y) :=
  ⟨fun ⟨x, hx⟩ => ⟨sameEntropyEquiv α t β u k k' h x, by
      unfold applyDefinitionFromKind
      rw [Equiv.symm_apply_apply]
      exact hx⟩,
    fun ⟨y, hy⟩ => ⟨_, hy⟩⟩

/-- the law that the order of two things does not matter, as two expressions -/
def commLaw : OpTerm 2 × OpTerm 2 :=
  (.app (.var 0) (.var 1), .app (.var 1) (.var 0))

/-- the law that the grouping of three things does not matter, as two expressions -/
def assocLaw : OpTerm 3 × OpTerm 3 :=
  (.app (.app (.var 0) (.var 1)) (.var 2), .app (.var 0) (.app (.var 1) (.var 2)))

/-- **EVERY THING OF EVERY KIND IS A COUNT WITHIN ITS SCALE**: the thing's own `EntropyNat` -/
def asCountWithinScale (α : Type) (t : ℕ) [IIDParticleSource α t] (k : NumberKind) :
    (spaceOfKindAtBudget α t k).Carrier ≃ NatAt (entropyInFolds α t k) :=
  (toCount α t k).trans (natRow (entropyInFolds α t k)).symm

/-- **A DEFINITION ON THE COUNTS, APPLIED TO ANY KIND** at the kind's scale -/
def applyCountDefinition (α : Type) (t : ℕ) [IIDParticleSource α t] (k : NumberKind) {γ : Sort*}
    (F : NatAt (entropyInFolds α t k) → γ) : (spaceOfKindAtBudget α t k).Carrier → γ :=
  fun x => F (asCountWithinScale α t k x)

/-- a definition on the counts, applied to a kind, read back on the count -/
theorem applyCountDefinition_count (α : Type) (t : ℕ) [IIDParticleSource α t] (k : NumberKind) {γ : Sort*}
    (F : NatAt (entropyInFolds α t k) → γ) (m : NatAt (entropyInFolds α t k)) :
    applyCountDefinition α t k F ((asCountWithinScale α t k).symm m) = F m :=
  congrArg F ((asCountWithinScale α t k).apply_symm_apply m)

/-- **PLANCK'S LAW ON THE LEVEL-ONE STREAMS**: at the budget of `2^t`, a level-one space has the
scale `2^t`, and Planck's law there is the member at the budget of `2^(2^t)` -/
theorem planck_on_real (α : Type) (t : ℕ) [IIDParticleSource α t] :
    ∀ f : ℕ,
      (f + 1) * (Physics.OneBudget.posRides (f + 1) (2 ^ (2 ^ t))).length + 2 ^ (2 ^ t) % (f + 1)
        = 2 ^ (2 ^ t) :=
  memberHoldsOnKind α t planck .real

/-- Planck's law on the signed counts: the member one fold on -/
theorem planck_on_int (α : Type) (t : ℕ) [IIDParticleSource α t] :
    ∀ f : ℕ,
      (f + 1) * (Physics.OneBudget.posRides (f + 1) (2 ^ (t + 1))).length + 2 ^ (t + 1) % (f + 1)
        = 2 ^ (t + 1) :=
  memberHoldsOnKind α t planck .int

/-- Planck's law on the top form: the member at `t + 2^t` folds -/
theorem planck_on_complex (α : Type) (t : ℕ) [IIDParticleSource α t] :
    ∀ f : ℕ,
      (f + 1) * (Physics.OneBudget.posRides (f + 1) (2 ^ (t + 2 ^ t))).length + 2 ^ (t + 2 ^ t) % (f + 1)
        = 2 ^ (t + 2 ^ t) :=
  memberHoldsOnKind α t planck .complex

/-- the multichoose count on the level-one streams -/
theorem unitsInBoxes_on_real (α : Type) (t : ℕ) [IIDParticleSource α t] :
    ∀ N : ℕ, (Physics.PlanckLaw.arrangements N (2 ^ (2 ^ t))).length
      = (N + 1).multichoose (2 ^ (2 ^ t)) :=
  memberHoldsOnKind α t Member.unitsInBoxes .real

end IIDParticleSource
end InformationTheory
