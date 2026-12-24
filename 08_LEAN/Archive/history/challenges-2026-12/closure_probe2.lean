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
  logInfo m!"{r}: closure has {s.size} constants, {own.length} in InformationTheory: {own}"
  for n in names do
    let t ← liftCoreM <| realizeGlobalConstNoOverloadWithInfo n
    logInfo m!"  {r} uses {t}: {s.contains t}"

open InformationTheory
#uses P_eq_NP_info : walk_construction_iff_verifier_exists
#uses P_eq_NP : verifierAccepts
