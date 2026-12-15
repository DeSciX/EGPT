/-!
# The basics, on Lean's core alone

What Rosetta needs beside Lean's core it states here, once. The Equiv: two maps, each the other's
inverse, with the two proofs; it is what the compiler checks when one thing is said to be another
in other dress. Rows end to end and tables of rows; parts and sigmas regrouped; the values on one
more place; the positive counts; the multichoose and its row; statements together.
Declares: `Equiv`, `refl`, `symm`, `trans`, `symm_apply_apply`, `apply_symm_apply`, `injective`,
`prodCongr`, `sumCongr`, `prodComm`, `boolProdEquivSum`, `finCongr`, `finSumFinEquiv`,
`finSuccProd`, `finProdFinEquiv`, `partCongr`, `partOfProd`, `sigmaCongrRight`, `sigmaFibre`,
`sigma_eq`, `sigmaCongrLeft`, `sigmaCons`, `consEquiv`, `PNat`, `eq`, `mul_one`, `pow_zero`,
`pow_succ`, `multichoose`, `multichooseRow`, `sigmaUnit`, `together`, `together_map`.
-/

namespace Rosetta

@[inherit_doc] scoped notation "ℕ" => Nat

universe u v w

/-- **AN EQUIV**: two maps, each the inverse of the other -/
structure Equiv (α : Sort u) (β : Sort v) where
  /-- the map out -/
  toFun : α → β
  /-- the map back -/
  invFun : β → α
  /-- out and back is where it started -/
  left_inv : ∀ x, invFun (toFun x) = x
  /-- back and out is where it started -/
  right_inv : ∀ y, toFun (invFun y) = y

@[inherit_doc] scoped infixl:25 " ≃ " => Equiv

namespace Equiv
variable {α : Sort u} {β : Sort v} {γ : Sort w}

instance : CoeFun (α ≃ β) (fun _ => α → β) := ⟨Equiv.toFun⟩

/-- a thing is itself -/
def refl (α : Sort u) : α ≃ α := ⟨fun x => x, fun x => x, fun _ => rfl, fun _ => rfl⟩

/-- an Equiv read the other way -/
def symm (e : α ≃ β) : β ≃ α := ⟨e.invFun, e.toFun, e.right_inv, e.left_inv⟩

/-- two Equivs, one after the other -/
def trans (e : α ≃ β) (f : β ≃ γ) : α ≃ γ :=
  ⟨fun x => f.toFun (e.toFun x), fun z => e.invFun (f.invFun z),
    fun x => by rw [f.left_inv, e.left_inv], fun z => by rw [e.right_inv, f.right_inv]⟩

theorem symm_apply_apply (e : α ≃ β) (x : α) : e.symm (e x) = x := e.left_inv x
theorem apply_symm_apply (e : α ≃ β) (y : β) : e (e.symm y) = y := e.right_inv y

theorem injective (e : α ≃ β) {x y : α} (h : e x = e y) : x = y := by
  have := congrArg e.symm h
  rwa [symm_apply_apply, symm_apply_apply] at this

/-- pairs, carried side by side -/
def prodCongr {α β γ δ : Type u} (e : α ≃ β) (f : γ ≃ δ) : (α × γ) ≃ (β × δ) :=
  ⟨fun p => (e p.1, f p.2), fun p => (e.symm p.1, f.symm p.2),
    fun p => by simp only [symm_apply_apply], fun p => by simp only [apply_symm_apply]⟩

/-- two copies, each carried -/
def sumCongr {α β γ δ : Type u} (e : α ≃ β) (f : γ ≃ δ) : (α ⊕ γ) ≃ (β ⊕ δ) :=
  ⟨fun s => match s with | .inl a => .inl (e a) | .inr c => .inr (f c),
   fun s => match s with | .inl b => .inl (e.symm b) | .inr d => .inr (f.symm d),
   fun s => by cases s <;> simp only [symm_apply_apply],
   fun s => by cases s <;> simp only [apply_symm_apply]⟩

/-- a pair read in the other order -/
def prodComm (α β : Type u) : (α × β) ≃ (β × α) :=
  ⟨fun p => (p.2, p.1), fun p => (p.2, p.1), fun _ => rfl, fun _ => rfl⟩

/-- a flip and a thing are one of two copies of the thing: `false` the first, `true` the second -/
def boolProdEquivSum (α : Type u) : (Bool × α) ≃ (α ⊕ α) :=
  ⟨fun p => match p with | (false, a) => .inl a | (true, a) => .inr a,
   fun s => match s with | .inl a => (false, a) | .inr a => (true, a),
   fun p => by obtain ⟨b, a⟩ := p; cases b <;> rfl,
   fun s => by cases s <;> rfl⟩

end Equiv

/-- rows of equal length are one row -/
def finCongr {m n : Nat} (h : m = n) : Fin m ≃ Fin n :=
  ⟨Fin.cast h, Fin.cast h.symm, fun _ => rfl, fun _ => rfl⟩

/-- two rows end to end are the row of the lengths added: the first row, then the second -/
def finSumFinEquiv {m n : Nat} : (Fin m ⊕ Fin n) ≃ Fin (m + n) where
  toFun s := match s with
    | .inl i => ⟨i.1, Nat.lt_of_lt_of_le i.2 (Nat.le_add_right m n)⟩
    | .inr j => ⟨m + j.1, Nat.add_lt_add_left j.2 m⟩
  invFun x := if h : x.1 < m then .inl ⟨x.1, h⟩ else .inr ⟨x.1 - m, by omega⟩
  left_inv s := by
    cases s with
    | inl i => simp only [i.2, dite_true]
    | inr j =>
      have : ¬ (m + j.1 < m) := by omega
      simp only [this, dite_false]
      congr 1
      exact Fin.ext (by simp only; omega)
  right_inv x := by
    by_cases h : x.1 < m
    · simp only [h, dite_true]
    · simp only [h, dite_false]
      exact Fin.ext (by simp only; omega)

/-- a table of one row more is its first row, beside the table of the rest -/
def finSuccProd (m n : ℕ) : Fin (m + 1) × Fin n ≃ Fin n ⊕ (Fin m × Fin n) where
  toFun p := Fin.cases (motive := fun _ => Fin n ⊕ (Fin m × Fin n)) (.inl p.2) (fun a => .inr (a, p.2)) p.1
  invFun := Sum.elim (fun b => (0, b)) (fun q => (q.1.succ, q.2))
  left_inv := by
    rintro ⟨a, b⟩
    refine Fin.cases ?_ (fun j => ?_) a <;> rfl
  right_inv := by rintro (b | q) <;> rfl

/-- a table of `m` rows of `n` cells is the row of `m * n` cells: the first row, then the table
of the rest, end to end. The cell at row `a`, column `b` is cell `a * n + b` -/
def finProdFinEquiv : {m n : ℕ} → Fin m × Fin n ≃ Fin (m * n)
  | 0, n => ⟨fun p => p.1.elim0, fun x => (Fin.cast (Nat.zero_mul n) x).elim0,
      fun p => p.1.elim0, fun x => (Fin.cast (Nat.zero_mul n) x).elim0⟩
  | m + 1, n => (finSuccProd m n).trans ((Equiv.sumCongr (Equiv.refl _) finProdFinEquiv).trans
      (finSumFinEquiv.trans (finCongr (by rw [Nat.succ_mul, Nat.add_comm]))))

/-! ## A type parted by a flag; sums and products rearranged -/

/-- an Equiv carries a part to the part it is sent to -/
def partCongr {α β : Type} (e : α ≃ β) {P : α → Prop} {Q : β → Prop} (h : ∀ a, P a ↔ Q (e a)) :
    {a : α // P a} ≃ {b : β // Q b} :=
  ⟨fun a => ⟨e a.1, (h a.1).1 a.2⟩,
   fun b => ⟨e.symm b.1, (h _).2 ((e.apply_symm_apply b.1).symm ▸ b.2)⟩,
   fun a => Subtype.ext (e.symm_apply_apply a.1), fun b => Subtype.ext (e.apply_symm_apply b.1)⟩
/-- a part of a product is a first thing with a part of the second things -/
def partOfProd {A B : Type} (Q : A → B → Prop) :
    {p : A × B // Q p.1 p.2} ≃ ((a : A) × {b : B // Q a b}) :=
  ⟨fun p => ⟨p.1.1, ⟨p.1.2, p.2⟩⟩, fun x => ⟨(x.1, x.2.1), x.2.2⟩, fun _ => rfl, fun _ => rfl⟩

/-! ## Rows over any index: the fibres carried, an index carried along an Equiv -/

/-- an Equiv in each fibre is an Equiv of the whole -/
def sigmaCongrRight {α : Type} {B C : α → Type} (e : ∀ a, B a ≃ C a) :
    ((a : α) × B a) ≃ ((a : α) × C a) :=
  ⟨fun x => ⟨x.1, e x.1 x.2⟩, fun y => ⟨y.1, (e y.1).symm y.2⟩,
    fun x => congrArg (Sigma.mk x.1) ((e x.1).symm_apply_apply x.2),
    fun y => congrArg (Sigma.mk y.1) ((e y.1).apply_symm_apply y.2)⟩

/-- **A SIGMA OVER AN INDEXING MAP, REGROUPED**: a thing with a cell of
the row its index names is the index, with a thing of that index and a cell of the index's row -/
def sigmaFibre {X I : Type} (ix : X → I) (F : I → Type) :
    ((x : X) × F (ix x)) ≃ ((i : I) × ({x : X // ix x = i} × F i)) where
  toFun x := ⟨ix x.1, (⟨x.1, rfl⟩, x.2)⟩
  invFun y := ⟨y.2.1.1, Eq.mpr (congrArg F y.2.1.2) y.2.2⟩
  left_inv _ := rfl
  right_inv := by rintro ⟨_, ⟨_, rfl⟩, _⟩; rfl
/-- two things of a sigma are one thing when the indices agree and the cells agree across them -/
theorem sigma_eq {α : Type} {C : α → Type} {a a' : α} {b : C a} {c : C a'} (h1 : a = a')
    (h2 : HEq b c) : (⟨a, b⟩ : (a : α) × C a) = ⟨a', c⟩ := by
  subst h1; exact congrArg (Sigma.mk a) (eq_of_heq h2)
/-- **A SIGMA CARRIED ALONG AN EQUIV OF ITS INDEX**: the cell stays; back, it is carried along the
Equiv's round trip (no count is read) -/
def sigmaCongrLeft {α β : Type} (e : α ≃ β) (C : β → Type) :
    ((a : α) × C (e a)) ≃ ((b : β) × C b) where
  toFun x := ⟨e x.1, x.2⟩
  invFun y := ⟨e.symm y.1, cast (congrArg C (e.apply_symm_apply y.1).symm) y.2⟩
  left_inv x := sigma_eq (e.symm_apply_apply x.1) (cast_heq _ _)
  right_inv y := sigma_eq (e.apply_symm_apply y.1) (cast_heq _ _)
/-- the rows over a listing one longer are the first entry's row, and the rows over the rest -/
def sigmaCons {α : Type} (g : α → ℕ) (a : α) (L : List α) :
    ((i : Fin (a :: L).length) × Fin (g (a :: L)[i.1]))
      ≃ Fin (g a) ⊕ ((i : Fin L.length) × Fin (g L[i.1])) where
  toFun x := match x with
    | ⟨⟨0, _⟩, k⟩ => .inl k
    | ⟨⟨j + 1, h⟩, k⟩ => .inr ⟨⟨j, Nat.lt_of_succ_lt_succ h⟩, k⟩
  invFun := Sum.elim (fun k => ⟨⟨0, Nat.succ_pos _⟩, k⟩)
    (fun y => ⟨⟨y.1.1 + 1, Nat.succ_lt_succ y.1.2⟩, y.2⟩)
  left_inv x := match x with
    | ⟨⟨0, _⟩, _⟩ => rfl
    | ⟨⟨_ + 1, _⟩, _⟩ => rfl
  right_inv s := match s with
    | .inl _ => rfl
    | .inr _ => rfl
/-! ## The values on one more place -/

namespace Fin
/-- a first value and the rest are the values on one more place -/
def consEquiv {n : Nat} (α : Fin (n + 1) → Type u) :
    (α 0 × ((i : Fin n) → α i.succ)) ≃ ((i : Fin (n + 1)) → α i) where
  toFun p := fun i => Fin.cases p.1 p.2 i
  invFun f := (f 0, fun i => f i.succ)
  left_inv p := rfl
  right_inv f := funext fun i => by
    refine Fin.cases ?_ (fun j => ?_) i <;> rfl
end Fin

/-! ## The positive counts -/

/-- **A POSITIVE COUNT**: a count that is not nothing -/
def PNat : Type := {n : Nat // 0 < n}

@[inherit_doc] scoped notation "ℕ+" => PNat

namespace PNat

instance : CoeOut PNat Nat := ⟨Subtype.val⟩
instance : Mul PNat := ⟨fun a b => ⟨a.1 * b.1, Nat.mul_pos a.2 b.2⟩⟩
instance : NatPow PNat := ⟨fun a k => ⟨a.1 ^ k, Nat.pow_pos a.2⟩⟩
instance (n : Nat) : OfNat PNat (n + 1) := ⟨⟨n + 1, Nat.succ_pos n⟩⟩

theorem eq {a b : PNat} (h : (a : Nat) = b) : a = b := Subtype.ext h
theorem mul_one (a : PNat) : a * 1 = a := eq (Nat.mul_one _)
theorem pow_zero (a : PNat) : a ^ 0 = 1 := rfl
theorem pow_succ (a : PNat) (k : Nat) : a ^ (k + 1) = a ^ k * a := rfl

end PNat

instance : One PNat := ⟨⟨1, Nat.one_pos⟩⟩

/-! ## The multichoose and its row -/

/-- the number of ways to put `k` units that cannot be told apart into `n` boxes -/
def multichoose : Nat → Nat → Nat
  | _, 0 => 1
  | 0, _ + 1 => 0
  | n + 1, k + 1 => multichoose n (k + 1) + multichoose (n + 1) k

/-- **THE ROW OF THE MULTICHOOSE** at `y`: one entry for each position `b` from `0` to `y`, the
ways to put `b` units that cannot be told apart into `y - b + 1` boxes -/
def multichooseRow (y : Nat) : List Nat :=
  (List.range (y + 1)).map fun b => multichoose (y - b + 1) b

/-- a sigma of one cell in each fibre is its index -/
def sigmaUnit (A : Type) : ((_ : A) × Unit) ≃ A :=
  ⟨fun x => x.1, fun a => ⟨a, ()⟩, fun _ => rfl, fun _ => rfl⟩

/-! ## Statements, together -/

/-- the statements of a list, together: their conjunction, in the list's order -/
def together : List Prop → Prop
  | [] => True
  | [p] => p
  | p :: q :: ps => p ∧ together (q :: ps)

/-- a statement that holds of everything holds of a list's things, together -/
theorem together_map {α : Type} (f : α → Prop) (h : ∀ a, f a) : ∀ l : List α, together (l.map f)
  | [] => trivial
  | [a] => h a
  | a :: _ :: l => ⟨h a, together_map f h (_ :: l)⟩

end Rosetta
