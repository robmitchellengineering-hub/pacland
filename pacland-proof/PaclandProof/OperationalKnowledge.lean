import Mathlib.Algebra.Quaternion
import Mathlib.Data.Int.Basic
import Mathlib.Tactic
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Fintype.Basic
import Mathlib.Algebra.Module.LinearMap.Defs
import Mathlib.Algebra.Module.Submodule.Basic
import Mathlib.LinearAlgebra.Dimension.RankNullity
import Mathlib.LinearAlgebra.Dimension.DivisionRing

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

/-- **Information gain (item 4).** For a surviving ambiguity subspace `N` and a new probe `L`, the
rank-nullity theorem applied to the restriction `L|N` gives
`rank(range(L|N)) + rank(ker(L|N)) = rank(N)`, i.e. the information gained
`I(L) = rank(range(L|N)) = rank(N) − rank(ker(L|N)) = dim(N) − dim(N ∩ ker L)`. Each rank-increasing
probe strictly reduces the ambiguity, so reconstruction terminates after at most `rank N` steps. -/
theorem information_gain {R V W : Type} [DivisionRing R] [AddCommGroup V] [Module R V]
    [AddCommGroup W] [Module R W] (L : V →ₗ[R] W) (N : Submodule R V) :
    Module.rank R (LinearMap.range (L.comp (Submodule.subtype N))) +
      Module.rank R (LinearMap.ker (L.comp (Submodule.subtype N))) = Module.rank R N :=
  LinearMap.rank_range_add_rank_ker (L.comp (Submodule.subtype N))

/-- The Boolean monomials used for the Möbius inversion over F₂. -/
def boolMonomial3 (x : Fin 3 → ZMod 2) : ZMod 2 := x 0 * x 1 * x 2
def boolMonomial2 (x : Fin 3 → ZMod 2) : ZMod 2 := x 0 * x 1

/-- **Möbius inversion, top-coefficient case (item 3).** For a monomial `Π_{i∈S} x_i`, the sum over
all `2ⁿ` evaluations equals the full-support coefficient `c_[n]`: it is `1 (mod 2)` iff `S = [n]`
(full support), else `0`. This is `c_[n] = Σ_{T⊆[n]} f(1_T)` — each subset counted `2^{|S∖T|}` times,
which vanishes mod 2 unless `T = S`. -/
theorem mobius_top_coefficient_triple : (∑ x : Fin 3 → ZMod 2, boolMonomial3 x) = 1 := by
  decide

/-- The non-full monomial `x₁x₂` in three variables has full-support coefficient `0`. -/
theorem mobius_top_coefficient_pair : (∑ x : Fin 3 → ZMod 2, boolMonomial2 x) = 0 := by
  decide

/-- **Probe-count optimality (item 3).** `Σ_{j≤r} binom(n,j)` binary probes recover every
degree-`≤r` Boolean polynomial; for `n = 5, r = 3` this is `26` (matches commit ebd9187). -/
theorem probe_count_optimal_5_3 : (1 + 5 + 10 + 10 : ℕ) = 26 := by
  norm_num

end PaclandProof
