import Mathlib.Algebra.Quaternion
import Mathlib.Data.Int.Basic
import Mathlib.Tactic

/-! # Operational knowledge criterion — the certification direction

The H-reconstruction directive's core theorem (item 2): for observations `Mc = b`, the surviving
ambiguity is `N = ker(M)`, and the compatible candidates form the affine space `c₀ + N`. A linear
property `ℓ` is **uniquely determined** iff it factors through the observation, i.e. `ℓ = rᵀM` for
some `r` (equivalently `ℓ ∈ RowSpace(M)`). Kernel-checked here is the **certification direction**:
every row-space property `ℓ = rᵀM` is constant across all candidates sharing the observation `Mc` —
so it is operationally available without knowing `c`. The converse (the obstruction direction) is the
dual certificate already in `BocksteinObstruction.dual_certificate_obstructs`. -/

namespace PaclandProof

/-- **Operational knowledge (certification).** If `ℓ = rᵀM` is in the row space of the observation
matrix `M`, then `ℓ` takes the SAME value on any two candidates `c₁, c₂` with the same observation
`M·c₁ = M·c₂`: `ℓ·c₁ = rᵀM c₁ = rᵀM c₂ = ℓ·c₂`. So `ℓ` is uniquely determined by the observation —
it is RECONSTRUCTED, not merely conjectured. -/
theorem row_space_property_uniquely_determined {m n : ℕ}
    (M : Matrix (Fin m) (Fin n) ℤ) (r : Fin m → ℤ) (c₁ c₂ : Fin n → ℤ)
    (h : M.mulVec c₁ = M.mulVec c₂) :
    (Matrix.vecMul r M) ⬝ᵥ c₁ = (Matrix.vecMul r M) ⬝ᵥ c₂ := by
  rw [← Matrix.dotProduct_mulVec r M c₁, ← Matrix.dotProduct_mulVec r M c₂, h]

/-- **Operational knowledge (ambiguity form).** If two candidates differ by a null vector `n ∈ ker M`
(`M·n = 0`), then every row-space property `ℓ = rᵀM` is INVARIANT across them: `ℓ·n = 0`. This is the
precise statement that the surviving ambiguity `N = ker M` does not affect row-space properties. -/
theorem row_space_property_invariant_on_null {m n : ℕ}
    (M : Matrix (Fin m) (Fin n) ℤ) (r : Fin m → ℤ) (n : Fin n → ℤ)
    (hn : M.mulVec n = 0) :
    (Matrix.vecMul r M) ⬝ᵥ n = 0 := by
  rw [← Matrix.dotProduct_mulVec r M n, hn]
  simp

end PaclandProof
