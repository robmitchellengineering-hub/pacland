import Mathlib
import PaclandProof.QM.PosDefKernel

open Lean Meta Elab Command

run_cmd do
  let env ← getEnv
  let mut out : Array (Name × Format) := #[]
  for (n, c) in env.constants.toList do
    if n.toString.startsWith "QM." && c.isTheorem then
      let ty ← liftTermElabM <| Meta.ppExpr c.type
      out := out.push (n, ty)
  for (n, ty) in out do
    logInfo m!"{n} | {ty}"
