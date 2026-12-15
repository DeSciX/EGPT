import Rosetta.Foundation.Basics

/-!
# The normal form of sums and products

Two expressions of sums and products are equal when they have one normal form. The normal form is
a list of terms, each a count with a list of `leaf`s; an expression with subtraction is a pair of
such lists, what is added and what is taken away. The normal form is computed, and the kernel
checks the computation: the proof of an identity is that two lists are the same list.

The classes here are Rosetta's own: sums with a zero (`AddCommMonoid`, `AddCancelCommMonoid`), a
commutative semiring (`CommSemiring`) and a commutative ring (`CommRing`).
Declares: `AddCommMonoid`, `AddCancelCommMonoid`, `add_assoc`, `add_comm`, `zero_add`, `add_zero`,
`add_left_comm`, `nsmul`, `zero_nsmul`, `succ_nsmul`, `add_left_cancel`, `add_right_cancel`,
`CommSemiring`, `CommRing`, `mul_add`, `mul_one`, `mul_zero`, `add_mul`, `mul_left_comm`,
`ofNat_add`, `ofNat_mul`, `Mon`, `Poly`, `monDenote`, `monInsert`, `monDenote_insert`, `monMul`,
`monDenote_mul`, `monLt`, `polyDenote`, `polyInsert`, `polyDenote_insert`, `polyAddTerm`,
`polyDenote_addTerm`, `polyAdd`, `polyDenote_add`, `polyMulTerm`, `polyDenote_mulTerm`, `polyMul`,
`polyDenote_mul`, `polyPow`, `polyDenote_pow`, `RExpr`, `denoteS`, `normS`, `denote_normS`,
`eq_of_normS`, `normR`, `denoteR`.
-/

namespace Rosetta

universe u

/-- **SUMS WITH A ZERO**, in any order and any grouping -/
class AddCommMonoid (M : Type u) extends Add M where
  /-- nothing -/
  [zero : OfNat M 0]
  add_assoc : ∀ a b c : M, a + b + c = a + (b + c)
  add_comm : ∀ a b : M, a + b = b + a
  zero_add : ∀ a : M, 0 + a = a

attribute [instance_reducible, instance] AddCommMonoid.zero

/-- sums where a common part can be taken away from both sides -/
class AddCancelCommMonoid (M : Type u) extends AddCommMonoid M where
  add_left_cancel : ∀ a b c : M, a + b = a + c → b = c

section Monoid
variable {M : Type u} [AddCommMonoid M]

theorem add_assoc (a b c : M) : a + b + c = a + (b + c) := AddCommMonoid.add_assoc a b c
theorem add_comm (a b : M) : a + b = b + a := AddCommMonoid.add_comm a b
theorem zero_add (a : M) : 0 + a = a := AddCommMonoid.zero_add a
theorem add_zero (a : M) : a + 0 = a := by rw [add_comm, zero_add]
theorem add_left_comm (a b c : M) : a + (b + c) = b + (a + c) := by
  rw [← add_assoc, add_comm a b, add_assoc]
/-- a thing taken a whole number of times -/
def nsmul : Nat → M → M
  | 0, _ => 0
  | n + 1, x => nsmul n x + x

instance : SMul Nat M := ⟨nsmul⟩

theorem zero_nsmul (x : M) : (0 : Nat) • x = 0 := rfl
theorem succ_nsmul (x : M) (n : Nat) : (n + 1) • x = n • x + x := rfl
end Monoid

theorem add_left_cancel {M : Type u} [AddCancelCommMonoid M] {a b c : M} (h : a + b = a + c) :
    b = c := AddCancelCommMonoid.add_left_cancel a b c h

theorem add_right_cancel {M : Type u} [AddCancelCommMonoid M] {a b c : M} (h : a + c = b + c) :
    a = b := by
  rw [add_comm a c, add_comm b c] at h
  exact add_left_cancel h

/-- **A COMMUTATIVE SEMIRING**: sums and products with the usual laws, and the counts inside it -/
class CommSemiring (R : Type u) extends Add R, Mul R, NatPow R where
  /-- every count is a thing of `R` -/
  [ofNat : ∀ n : Nat, OfNat R n]
  add_assoc : ∀ a b c : R, a + b + c = a + (b + c)
  add_comm : ∀ a b : R, a + b = b + a
  zero_add : ∀ a : R, 0 + a = a
  mul_assoc : ∀ a b c : R, a * b * c = a * (b * c)
  mul_comm : ∀ a b : R, a * b = b * a
  one_mul : ∀ a : R, 1 * a = a
  zero_mul : ∀ a : R, 0 * a = 0
  left_distrib : ∀ a b c : R, a * (b + c) = a * b + a * c
  ofNat_succ : ∀ n : Nat, (OfNat.ofNat (n + 1) : R) = OfNat.ofNat n + 1
  pow_zero : ∀ a : R, a ^ 0 = 1
  pow_succ : ∀ (a : R) (n : Nat), a ^ (n + 1) = a ^ n * a

attribute [instance_reducible, instance] CommSemiring.ofNat

/-- **A COMMUTATIVE RING**: a commutative semiring where every thing has its opposite -/
class CommRing (R : Type u) extends CommSemiring R, Neg R, Sub R where
  neg_add_cancel : ∀ a : R, -a + a = 0
  sub_eq_add_neg : ∀ a b : R, a - b = a + -b

export CommSemiring (mul_assoc mul_comm one_mul zero_mul pow_zero pow_succ)

instance {R : Type u} [CommSemiring R] : AddCommMonoid R where
  zero := CommSemiring.ofNat 0
  add_assoc := CommSemiring.add_assoc
  add_comm := CommSemiring.add_comm
  zero_add := CommSemiring.zero_add
export CommRing (neg_add_cancel sub_eq_add_neg)

/-- the counts read inside a semiring -/
instance (priority := low) {R : Type u} [CommSemiring R] : NatCast R := ⟨fun n => OfNat.ofNat n⟩

section Semiring
variable {R : Type u} [CommSemiring R]

theorem mul_add (a b c : R) : a * (b + c) = a * b + a * c := CommSemiring.left_distrib a b c
theorem mul_one (a : R) : a * 1 = a := by rw [mul_comm, one_mul]
theorem mul_zero (a : R) : a * 0 = 0 := by rw [mul_comm, zero_mul]
theorem add_mul (a b c : R) : (a + b) * c = a * c + b * c := by
  rw [mul_comm, mul_add, mul_comm c a, mul_comm c b]
theorem mul_left_comm (a b c : R) : a * (b * c) = b * (a * c) := by
  rw [← mul_assoc, mul_comm a b, mul_assoc]

theorem ofNat_add (m : Nat) : ∀ n : Nat, (OfNat.ofNat (m + n) : R) = OfNat.ofNat m + OfNat.ofNat n
  | 0 => (add_zero _).symm
  | n + 1 => by
    show (OfNat.ofNat (m + n + 1) : R) = OfNat.ofNat m + OfNat.ofNat (n + 1)
    rw [CommSemiring.ofNat_succ (m + n), ofNat_add m n, CommSemiring.ofNat_succ n, add_assoc]

theorem ofNat_mul (m : Nat) : ∀ n : Nat, (OfNat.ofNat (m * n) : R) = OfNat.ofNat m * OfNat.ofNat n
  | 0 => (mul_zero _).symm
  | n + 1 => by
    show (OfNat.ofNat (m * n + m) : R) = OfNat.ofNat m * OfNat.ofNat (n + 1)
    rw [ofNat_add, ofNat_mul m n, CommSemiring.ofNat_succ n, mul_add, mul_one]

end Semiring

namespace Ring

/-- a monomial: its `leaf`s, in order -/
abbrev Mon := List Nat
/-- a normal form: terms, each a count with a monomial -/
abbrev Poly := List (Nat × Mon)

section Semiring
variable {R : Type u} [CommSemiring R]

/-- what a monomial stands for, the `leaf`s read from `ctx` -/
def monDenote (ctx : List R) : Mon → R
  | [] => 1
  | i :: m => ctx.getD i 0 * monDenote ctx m

/-- one more `leaf`, put in its place -/
def monInsert (i : Nat) : Mon → Mon
  | [] => [i]
  | j :: m => if i ≤ j then i :: j :: m else j :: monInsert i m

theorem monDenote_insert (ctx : List R) (i : Nat) :
    ∀ m : Mon, monDenote ctx (monInsert i m) = ctx.getD i 0 * monDenote ctx m
  | [] => rfl
  | j :: m => by
    simp only [monInsert]
    split
    · rfl
    · simp only [monDenote]
      rw [monDenote_insert ctx i m, mul_left_comm]

/-- the product of two monomials -/
def monMul : Mon → Mon → Mon
  | [], n => n
  | i :: m, n => monInsert i (monMul m n)

theorem monDenote_mul (ctx : List R) :
    ∀ m n : Mon, monDenote ctx (monMul m n) = monDenote ctx m * monDenote ctx n
  | [], n => (one_mul _).symm
  | i :: m, n => by
    show monDenote ctx (monInsert i (monMul m n)) = ctx.getD i 0 * monDenote ctx m * monDenote ctx n
    rw [monDenote_insert, monDenote_mul ctx m n, mul_assoc]

/-- an order on monomials, to keep a normal form in one order -/
def monLt : Mon → Mon → Bool
  | [], [] => false
  | [], _ :: _ => true
  | _ :: _, [] => false
  | a :: as, b :: bs => if a < b then true else if a = b then monLt as bs else false

/-- what a normal form stands for -/
def polyDenote (ctx : List R) : Poly → R
  | [] => 0
  | (c, m) :: p => OfNat.ofNat c * monDenote ctx m + polyDenote ctx p

/-- one more term, joined to the term of its monomial or put in its place -/
def polyInsert (c : Nat) (m : Mon) : Poly → Poly
  | [] => [(c, m)]
  | (d, n) :: p =>
    if m = n then (c + d, n) :: p
    else if monLt m n then (c, m) :: (d, n) :: p
    else (d, n) :: polyInsert c m p

theorem polyDenote_insert (ctx : List R) (c : Nat) (m : Mon) :
    ∀ p : Poly, polyDenote ctx (polyInsert c m p)
      = OfNat.ofNat c * monDenote ctx m + polyDenote ctx p
  | [] => rfl
  | (d, n) :: p => by
    simp only [polyInsert]
    split
    · next h =>
      subst h
      simp only [polyDenote]
      rw [ofNat_add, add_mul, add_assoc]
    · split
      · rfl
      · simp only [polyDenote]
        rw [polyDenote_insert ctx c m p, add_left_comm]

/-- one more term; a term of count zero is nothing -/
def polyAddTerm (c : Nat) (m : Mon) (p : Poly) : Poly := if c = 0 then p else polyInsert c m p

theorem polyDenote_addTerm (ctx : List R) (c : Nat) (m : Mon) (p : Poly) :
    polyDenote ctx (polyAddTerm c m p) = OfNat.ofNat c * monDenote ctx m + polyDenote ctx p := by
  unfold polyAddTerm
  split
  · next h =>
    subst h
    show polyDenote ctx p = (0 : R) * monDenote ctx m + polyDenote ctx p
    rw [zero_mul, zero_add]
  · exact polyDenote_insert ctx c m p

/-- the sum of two normal forms -/
def polyAdd : Poly → Poly → Poly
  | [], q => q
  | (c, m) :: p, q => polyAddTerm c m (polyAdd p q)

theorem polyDenote_add (ctx : List R) :
    ∀ p q : Poly, polyDenote ctx (polyAdd p q) = polyDenote ctx p + polyDenote ctx q
  | [], q => (zero_add _).symm
  | (c, m) :: p, q => by
    show polyDenote ctx (polyAddTerm c m (polyAdd p q))
      = OfNat.ofNat c * monDenote ctx m + polyDenote ctx p + polyDenote ctx q
    rw [polyDenote_addTerm, polyDenote_add ctx p q, add_assoc]

/-- a normal form times one term -/
def polyMulTerm (c : Nat) (m : Mon) : Poly → Poly
  | [] => []
  | (d, n) :: q => polyAddTerm (c * d) (monMul m n) (polyMulTerm c m q)

theorem polyDenote_mulTerm (ctx : List R) (c : Nat) (m : Mon) :
    ∀ q : Poly, polyDenote ctx (polyMulTerm c m q)
      = OfNat.ofNat c * monDenote ctx m * polyDenote ctx q
  | [] => (mul_zero _).symm
  | (d, n) :: q => by
    show polyDenote ctx (polyAddTerm (c * d) (monMul m n) (polyMulTerm c m q))
      = OfNat.ofNat c * monDenote ctx m * (OfNat.ofNat d * monDenote ctx n + polyDenote ctx q)
    rw [polyDenote_addTerm, polyDenote_mulTerm ctx c m q, ofNat_mul, monDenote_mul, mul_add]
    congr 1
    rw [mul_assoc, mul_assoc]
    congr 1
    exact mul_left_comm _ _ _

/-- the product of two normal forms -/
def polyMul : Poly → Poly → Poly
  | [], _ => []
  | (c, m) :: p, q => polyAdd (polyMulTerm c m q) (polyMul p q)

theorem polyDenote_mul (ctx : List R) :
    ∀ p q : Poly, polyDenote ctx (polyMul p q) = polyDenote ctx p * polyDenote ctx q
  | [], _ => (zero_mul _).symm
  | (c, m) :: p, q => by
    show polyDenote ctx (polyAdd (polyMulTerm c m q) (polyMul p q))
      = (OfNat.ofNat c * monDenote ctx m + polyDenote ctx p) * polyDenote ctx q
    rw [polyDenote_add, polyDenote_mulTerm, polyDenote_mul ctx p q, add_mul]

/-- a normal form multiplied by itself `k` times -/
def polyPow (p : Poly) : Nat → Poly
  | 0 => [(1, [])]
  | k + 1 => polyMul (polyPow p k) p

theorem polyDenote_pow (ctx : List R) (p : Poly) :
    ∀ k : Nat, polyDenote ctx (polyPow p k) = polyDenote ctx p ^ k
  | 0 => by
    show (1 : R) * 1 + 0 = polyDenote ctx p ^ 0
    rw [pow_zero, add_zero, mul_one]
  | k + 1 => by
    show polyDenote ctx (polyMul (polyPow p k) p) = polyDenote ctx p ^ (k + 1)
    rw [polyDenote_mul, polyDenote_pow ctx p k, pow_succ]

end Semiring

/-- an expression of sums, products, powers, opposites and differences over numbered `leaf`s -/
inductive RExpr : Type
  | leaf (i : Nat)
  | num (n : Nat)
  | add (a b : RExpr)
  | mul (a b : RExpr)
  | pow (a : RExpr) (k : Nat)
  | neg (a : RExpr)
  | sub (a b : RExpr)
  deriving Inhabited

namespace RExpr

section Semiring
variable {R : Type u} [CommSemiring R]

/-- what an expression stands for in a semiring (it has no opposites there) -/
def denoteS (ctx : List R) : RExpr → R
  | leaf i => ctx.getD i 0
  | num n => OfNat.ofNat n
  | add a b => denoteS ctx a + denoteS ctx b
  | mul a b => denoteS ctx a * denoteS ctx b
  | pow a k => denoteS ctx a ^ k
  | neg _ => 0
  | sub _ _ => 0

/-- the normal form of an expression in a semiring -/
def normS : RExpr → Poly
  | leaf i => [(1, [i])]
  | num n => polyAddTerm n [] []
  | add a b => polyAdd (normS a) (normS b)
  | mul a b => polyMul (normS a) (normS b)
  | pow a k => polyPow (normS a) k
  | neg _ => []
  | sub _ _ => []

theorem denote_normS (ctx : List R) : ∀ e : RExpr, polyDenote ctx e.normS = e.denoteS ctx
  | leaf i => by
    show (1 : R) * (ctx.getD i 0 * 1) + 0 = ctx.getD i 0
    rw [add_zero, one_mul, mul_one]
  | num n => by
    show polyDenote ctx (polyAddTerm n [] []) = OfNat.ofNat n
    rw [polyDenote_addTerm]
    show (OfNat.ofNat n : R) * 1 + 0 = OfNat.ofNat n
    rw [add_zero, mul_one]
  | add a b => by
    show polyDenote ctx (polyAdd a.normS b.normS) = a.denoteS ctx + b.denoteS ctx
    rw [polyDenote_add, denote_normS ctx a, denote_normS ctx b]
  | mul a b => by
    show polyDenote ctx (polyMul a.normS b.normS) = a.denoteS ctx * b.denoteS ctx
    rw [polyDenote_mul, denote_normS ctx a, denote_normS ctx b]
  | pow a k => by
    show polyDenote ctx (polyPow a.normS k) = a.denoteS ctx ^ k
    rw [polyDenote_pow, denote_normS ctx a]
  | neg _ => rfl
  | sub _ _ => rfl

/-- **AN IDENTITY OF A SEMIRING, BY ITS NORMAL FORM**: two expressions with one normal form are
equal, whatever the `leaf`s are -/
theorem eq_of_normS (ctx : List R) (a b : RExpr) (h : decide (a.normS = b.normS) = true) :
    a.denoteS ctx = b.denoteS ctx := by
  rw [← denote_normS ctx a, ← denote_normS ctx b, of_decide_eq_true h]

end Semiring

/-- the normal form of an expression in a ring: what is added, and what is taken away -/
def normR : RExpr → Poly × Poly
  | leaf i => ([(1, [i])], [])
  | num n => (polyAddTerm n [] [], [])
  | add a b => (polyAdd (normR a).1 (normR b).1, polyAdd (normR a).2 (normR b).2)
  | mul a b =>
    (polyAdd (polyMul (normR a).1 (normR b).1) (polyMul (normR a).2 (normR b).2),
      polyAdd (polyMul (normR a).1 (normR b).2) (polyMul (normR a).2 (normR b).1))
  | pow a k => powR (normR a) k
  | neg a => ((normR a).2, (normR a).1)
  | sub a b => (polyAdd (normR a).1 (normR b).2, polyAdd (normR a).2 (normR b).1)
where
  /-- a signed normal form multiplied by itself `k` times -/
  powR (p : Poly × Poly) : Nat → Poly × Poly
    | 0 => ([(1, [])], [])
    | k + 1 =>
      (polyAdd (polyMul (powR p k).1 p.1) (polyMul (powR p k).2 p.2),
        polyAdd (polyMul (powR p k).1 p.2) (polyMul (powR p k).2 p.1))

/-- what an expression stands for in a ring -/
def denoteR {R : Type u} [CommRing R] (ctx : List R) : RExpr → R
  | leaf i => ctx.getD i 0
  | num n => OfNat.ofNat n
  | add a b => denoteR ctx a + denoteR ctx b
  | mul a b => denoteR ctx a * denoteR ctx b
  | pow a k => denoteR ctx a ^ k
  | neg a => -denoteR ctx a
  | sub a b => denoteR ctx a - denoteR ctx b

end RExpr

end Ring

end Rosetta
