import Rosetta.Foundation.RingStep

/-!
# The ring's normal form

The ring's own normal form is proved after the semiring's step exists: each line of it is a
semiring identity once the opposite is cancelled.
Declares: `sub_add_cancel`, `denote_normR`, `eq_of_normR`.
-/

namespace Rosetta

universe u

section Ring
variable {R : Type u} [CommRing R]

theorem sub_add_cancel (a b : R) : a - b + b = a := by
  rw [sub_eq_add_neg, add_assoc, neg_add_cancel, add_zero]

instance : AddCancelCommMonoid R where
  add_left_cancel := fun a b c h => by
    have := congrArg (fun x => -a + x) h
    simp only [← add_assoc, neg_add_cancel, zero_add] at this
    exact this

namespace Ring.RExpr

/-- what is added is the expression with what is taken away -/
theorem denote_normR (ctx : List R) :
    ∀ e : RExpr, polyDenote ctx e.normR.1 = e.denoteR ctx + polyDenote ctx e.normR.2
  | leaf i => by
    show (1 : R) * (ctx.getD i 0 * 1) + 0 = ctx.getD i 0 + 0
    rw [one_mul, mul_one]
  | num n => by
    show polyDenote ctx (polyAddTerm n [] []) = OfNat.ofNat n + 0
    rw [polyDenote_addTerm]
    show (OfNat.ofNat n : R) * 1 + 0 = OfNat.ofNat n + 0
    rw [mul_one]
  | add a b => by
    show polyDenote ctx (polyAdd a.normR.1 b.normR.1)
      = a.denoteR ctx + b.denoteR ctx + polyDenote ctx (polyAdd a.normR.2 b.normR.2)
    rw [polyDenote_add, polyDenote_add, denote_normR ctx a, denote_normR ctx b]
    exact Rosetta.Ring.RExpr.eq_of_normS ([(denoteR ctx a), (polyDenote ctx a.normR.snd), (denoteR ctx b), (polyDenote ctx b.normR.snd)] : List (R)) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.leaf 1)) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.leaf 2) (Rosetta.Ring.RExpr.leaf 3))) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.leaf 2)) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.leaf 1) (Rosetta.Ring.RExpr.leaf 3))) (by decide +kernel)
  | mul a b => by
    show polyDenote ctx (polyAdd (polyMul a.normR.1 b.normR.1) (polyMul a.normR.2 b.normR.2))
      = a.denoteR ctx * b.denoteR ctx
        + polyDenote ctx (polyAdd (polyMul a.normR.1 b.normR.2) (polyMul a.normR.2 b.normR.1))
    simp only [polyDenote_add, polyDenote_mul]
    rw [denote_normR ctx a, denote_normR ctx b]
    exact Rosetta.Ring.RExpr.eq_of_normS ([(denoteR ctx a), (polyDenote ctx a.normR.snd), (denoteR ctx b), (polyDenote ctx b.normR.snd)] : List (R)) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.leaf 1)) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.leaf 2) (Rosetta.Ring.RExpr.leaf 3))) (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 1) (Rosetta.Ring.RExpr.leaf 3))) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.leaf 2)) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.leaf 1)) (Rosetta.Ring.RExpr.leaf 3)) (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 1) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.leaf 2) (Rosetta.Ring.RExpr.leaf 3))))) (by decide +kernel)
  | pow a k => by
    show polyDenote ctx (normR.powR a.normR k).1
      = a.denoteR ctx ^ k + polyDenote ctx (normR.powR a.normR k).2
    induction k with
    | zero =>
      show (1 : R) * 1 + 0 = a.denoteR ctx ^ 0 + 0
      rw [pow_zero, mul_one]
    | succ k ih =>
      show polyDenote ctx (polyAdd (polyMul (normR.powR a.normR k).1 a.normR.1)
          (polyMul (normR.powR a.normR k).2 a.normR.2))
        = a.denoteR ctx ^ (k + 1)
          + polyDenote ctx (polyAdd (polyMul (normR.powR a.normR k).1 a.normR.2)
            (polyMul (normR.powR a.normR k).2 a.normR.1))
      simp only [polyDenote_add, polyDenote_mul]
      rw [ih, denote_normR ctx a, pow_succ]
      exact Rosetta.Ring.RExpr.eq_of_normS ([(denoteR ctx a ^ k), (polyDenote ctx (normR.powR a.normR k).snd), (denoteR ctx a), (polyDenote ctx a.normR.snd)] : List (R)) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.leaf 1)) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.leaf 2) (Rosetta.Ring.RExpr.leaf 3))) (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 1) (Rosetta.Ring.RExpr.leaf 3))) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.leaf 2)) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.leaf 1)) (Rosetta.Ring.RExpr.leaf 3)) (Rosetta.Ring.RExpr.mul (Rosetta.Ring.RExpr.leaf 1) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.leaf 2) (Rosetta.Ring.RExpr.leaf 3))))) (by decide +kernel)
  | neg a => by
    show polyDenote ctx a.normR.2 = -a.denoteR ctx + polyDenote ctx a.normR.1
    rw [denote_normR ctx a, ← add_assoc, neg_add_cancel, zero_add]
  | sub a b => by
    show polyDenote ctx (polyAdd a.normR.1 b.normR.2)
      = a.denoteR ctx - b.denoteR ctx + polyDenote ctx (polyAdd a.normR.2 b.normR.1)
    rw [polyDenote_add, polyDenote_add, denote_normR ctx a, denote_normR ctx b]
    have hD := sub_add_cancel (a.denoteR ctx) (b.denoteR ctx)
    generalize a.denoteR ctx - b.denoteR ctx = D at hD ⊢
    rw [← hD]
    exact Rosetta.Ring.RExpr.eq_of_normS ([(D), (denoteR ctx b), (polyDenote ctx a.normR.snd), (polyDenote ctx b.normR.snd)] : List (R)) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.leaf 1)) (Rosetta.Ring.RExpr.leaf 2)) (Rosetta.Ring.RExpr.leaf 3)) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.leaf 2) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.leaf 1) (Rosetta.Ring.RExpr.leaf 3)))) (by decide +kernel)

/-- **AN IDENTITY OF A RING, BY ITS NORMAL FORM**: two expressions are equal when what the one
adds with what the other takes away is the same list both ways round -/
theorem eq_of_normR (ctx : List R) (a b : RExpr)
    (h : decide (polyAdd a.normR.1 b.normR.2 = polyAdd b.normR.1 a.normR.2) = true) :
    a.denoteR ctx = b.denoteR ctx := by
  have h1 := congrArg (polyDenote ctx) (of_decide_eq_true h)
  rw [polyDenote_add, polyDenote_add, denote_normR ctx a, denote_normR ctx b] at h1
  apply add_right_cancel (c := polyDenote ctx a.normR.2 + polyDenote ctx b.normR.2)
  rw [← add_assoc, h1]
  exact Rosetta.Ring.RExpr.eq_of_normS ([(denoteR ctx b), (polyDenote ctx b.normR.snd), (polyDenote ctx a.normR.snd)] : List (R)) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.leaf 1)) (Rosetta.Ring.RExpr.leaf 2)) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.leaf 0) (Rosetta.Ring.RExpr.add (Rosetta.Ring.RExpr.leaf 2) (Rosetta.Ring.RExpr.leaf 1))) (by decide +kernel)

end Ring.RExpr
end Ring

end Rosetta
