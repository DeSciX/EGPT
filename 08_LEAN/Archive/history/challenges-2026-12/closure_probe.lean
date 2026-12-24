import InformationTheory.Complexity.StandardComplexity
import InformationTheory.Complexity.Decomposition
import InformationTheory.Complexity.SetRFL
open Lean Elab Command

partial def depClosure (env : Environment) (todo : List Name) (seen : NameSet) : NameSet :=
  match todo with
  | [] => seen
  | n :: rest =>
    if seen.contains n then depClosure env rest seen else
    match env.find? n with
    | none => depClosure env rest (seen.insert n)
    | some ci =>
      let deps := (ci.type.getUsedConstants ++ (match ci.value? (allowOpaque := true) with | some v => v.getUsedConstants | none => #[])).toList
      depClosure env (deps ++ rest) (seen.insert n)

elab "#uses " root:ident " : " names:ident* : command => do
  let env ← getEnv
  let r ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo root
  let s : NameSet := depClosure env [r] {}
  let own := s.toList.filter (fun n => (`InformationTheory).isPrefixOf n)
  logInfo m!"{r}: closure has {s.size} constants, {own.length} in InformationTheory"
  for n in names do
    let t ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo n
    logInfo m!"  {r} uses {t}: {s.contains t}"

open InformationTheory
#uses P_eq_NP : entropyNatEquivNat verifierAccepts informationBounded canonical_n_squared_bound literalAtom literalSharesFactor evalCNF_true_iff_cnfSharesFactor walkCNFPaths walk_construction_iff_verifier_exists
#uses P_eq_NP_info : entropyNatEquivNat walk_construction_iff_verifier_exists walkConstructionProgram walkCNFPaths literalAtom literalSharesFactor cnfSharesFactor evalCNF_true_iff_cnfSharesFactor evalLiteral_true_iff_literalSharesFactor assignmentCompositePrime timeComplexity_eq_length walkComplexity_upper_bound computeTableau_time_bounded
#uses P_eq_NP_info_standard : P_eq_NP_info languageFromCNFFamily P_standard NP_standard DecisionProcedure L_SAT_in_P_standard timeComplexity_eq_length walkComplexity_upper_bound walkConstructionProgram literalSharesFactor
#uses L_SAT_in_P_standard : P_standard DecisionProcedure timeComplexity_eq_length walkComplexity_upper_bound computeTableau_time_bounded walkConstructionProgram
