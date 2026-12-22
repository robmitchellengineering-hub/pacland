import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Data.Matrix.Basic

/-! # The rank-two universal trace identity — the excursion ↔ Wilson comparison layer

Lafforgue's excursion operators evaluate invariant functions of tuples of Galois elements; ordinary
unramified Hecke operators are the arity-1 case, and higher-arity excursions carry relational data.
The algebraic comparison layer with Wilson spin networks is the rank-two trace identity
`t(g)t(h) = t(gh) + t(g·h⁻¹)` (for `t = trace`), which for `det = 1` is exactly the adjugate form
`Tr(A)Tr(B) = Tr(A·B) + Tr(A·adj B)` since `adj B = B⁻¹` when `det B = 1`. This is the SU(2)
Clebsch–Gordan / spin-network fusion `2 ⊗ 2 = 1 ⊕ 3` at the level of characters: the product of two
Wilson holonomies decomposes into Wilson holonomies of `gh` and `gh⁻¹`. Kernel-checked here for
general 2×2 over ℤ (no determinant hypothesis). -/

namespace PaclandProof

/-- The explicit 2×2 adjugate: `adj [[p,q],[r,s]] = [[s,−q],[−r,p]]`. -/
def adj2 (B : Matrix (Fin 2) (Fin 2) ℤ) : Matrix (Fin 2) (Fin 2) ℤ :=
  !![B 1 1, -B 0 1; -B 1 0, B 0 0]

/-- **The rank-two trace identity** `Tr(A)Tr(B) = Tr(A·B) + Tr(A·adj B)`, general 2×2 over ℤ.
For `det B = 1` this is the Wilson/excursion form `t(g)t(h) = t(gh) + t(gh⁻¹)` (since
`adj B = B⁻¹`). It is the algebraic comparison layer: a mixed word of two holonomies is a linear
combination of holonomies of the products `gh` and `gh⁻¹`. -/
theorem trace_mul_eq_trace_mul_add_adj (A B : Matrix (Fin 2) (Fin 2) ℤ) :
    A.trace * B.trace = (A * B).trace + (A * adj2 B).trace := by
  simp [Matrix.trace, Matrix.mul_apply, adj2, Fin.sum_univ_two]
  ring

end PaclandProof
