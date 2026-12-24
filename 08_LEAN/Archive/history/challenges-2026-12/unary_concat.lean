import InformationTheory.EntropyNumber.Basic
open InformationTheory EntropyNat

-- binary N <-> unary EntropyNat: the tape of N is N trues; its length is N
#eval (ofNat 6).val
#eval toNat (ofNat 6)

-- addition in the unary space IS concatenation of the two tapes (for all a b, not samples)
theorem add_val_eq_append (a b : EntropyNat) : (add a b).val = a.val ++ b.val := by
  obtain ⟨la, ha⟩ := a; obtain ⟨lb, hb⟩ := b
  have e1 : la = List.replicate la.length true := List.eq_replicate_of_mem ha
  have e2 : lb = List.replicate lb.length true := List.eq_replicate_of_mem hb
  show List.replicate (la.length + lb.length) true = la ++ lb
  conv_rhs => rw [e1, e2]
  exact (List.replicate_append_replicate).symm
#print axioms add_val_eq_append

-- a composite p*q in the unary space: p's tape concatenated q times (toNat_mul is the library's)
#eval (mul (ofNat 3) (ofNat 5)).val.length
#eval ((List.replicate 5 (ofNat 3).val).flatten == (mul (ofNat 3) (ofNat 5)).val)
#check @toNat_mul
