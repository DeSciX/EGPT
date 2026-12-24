import InformationTheory.Complexity.StandardComplexity
open InformationTheory

/-- Every language over `List Bool` is in `P_standard`. -/
theorem every_language_in_P_standard (L : Language) : L ∈ P_standard := by
  classical
  exact ⟨⟨fun x => decide (x ∈ L)⟩, fun x => by simp⟩

/-- In particular P_standard is the set of all languages. -/
theorem P_standard_eq_univ : P_standard = Set.univ :=
  Set.eq_univ_of_forall every_language_in_P_standard

#print axioms every_language_in_P_standard
#print axioms P_standard_eq_univ
#print axioms InformationTheory.P_eq_NP_info_standard
