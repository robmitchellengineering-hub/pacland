import Construction
import Lean

open Lean Elab Command

/- Independent declaration exporter — Lean 4.32 environment API, no regex.
Run from the OpenAI YM submission directory:
  lake env lean ExportDecl.lean
Emits EXPORT_ lines: name, elaborated type, direct constant dependencies (type ∪ value),
and the transitive axiom closure. -/

def collectConsts (e : Expr) : NameSet :=
  Expr.foldConsts e NameSet.empty (fun n acc => acc.insert n)

elab "dump_decl " n:ident : command => do
  let name := n.getId
  let env ← getEnv
  let some info := env.find? name | throwError "unknown constant {name}"
  let deps := collectConsts info.type
  let deps := match info.value? with
    | some v => collectConsts v
    | none => deps
  let axioms ← collectAxioms name
  logInfo m!"EXPORT_NAME {name}"
  logInfo m!"EXPORT_TYPE {info.type}"
  logInfo m!"EXPORT_DEP_COUNT {deps.size}"
  logInfo m!"EXPORT_DEPS {deps.toArray.map toString}"
  logInfo m!"EXPORT_AXIOMS {axioms.map toString}"

dump_decl YangMills.jointExistence
dump_decl YangMills.constructed
dump_decl YangMills.JointExistence
