import Mathlib
import PaclandProof.QM.PosDefKernel

open Lean Meta Elab Command

/-- Dump the QM theorems: `name | pretty-printed type | docstring`, one per line (the doc
is base64 so the newlines stay on one line). The Python side renders the statement via
Lean's notation and the docstring segments via the glyph classifier. -/
#eval show IO Unit from do
  let env ← getEnv
  let mut out : Array String := #[]
  for (n, c) in env.constants.toList do
    if n.toString.startsWith "QM." && c.isTheorem then
      let ty ← Meta.ppExpr c.type
      let doc ← match (getDocString? env n) with
        | some d => pure d
        | none => pure ""
      out := out.push s!"{n} | {ty} | {doc}"
  for l in out do
    IO.println l
  pure ()
