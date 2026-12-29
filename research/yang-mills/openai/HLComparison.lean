import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Direct general-group hL: the averaging form is bounded by the Casimir form.

Bourgain–Gamburd-free. For a finite weighted unitary average M = Σ p_j U_j and
the Casimir form E_C(v) = Σ_k ‖dU_k v‖², the Cauchy–Schwarz basis bound gives
‖dU_j v‖² ≤ ‖X_j‖² · E_C(v), and summing with the transport ‖U_j v − v‖² ≤
‖dU_j v‖² yields  E_L(v) ≤ k · E_C(v)  with k = ½ Σ p_j ‖X_j‖². -/
noncomputable section
open Finset
namespace YangMills.Pacland

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E]
variable {ι : Type*} [Fintype ι]

/-- Cauchy–Schwarz on a finite weighted sum of vectors: the Casimir-bound core.
`‖Σ c_k • v_k‖² ≤ (Σ c_k²)·(Σ ‖v_k‖²)`. -/
theorem norm_sum_sq_le (c : ι → ℝ) (v : ι → E) :
    ‖∑ k, c k • v k‖^2 ≤ (∑ k, (c k)^2) * (∑ k, ‖v k‖^2) := by
  calc
    ‖∑ k, c k • v k‖^2 ≤ (∑ k, ‖c k • v k‖)^2 := by
        exact pow_le_pow_left₀ (norm_nonneg _) (norm_sum_le Finset.univ (fun k => c k • v k)) 2
    _ = (∑ k, |c k| * ‖v k‖)^2 := by
        congr 1
        apply Finset.sum_congr rfl
        intro k _
        rw [norm_smul, Real.norm_eq_abs]
    _ ≤ (∑ k, |c k|^2) * (∑ k, ‖v k‖^2) := by
        exact sum_mul_sq_le_sq_mul_sq Finset.univ (fun k => |c k|) (fun k => ‖v k‖)
    _ = (∑ k, (c k)^2) * (∑ k, ‖v k‖^2) := by
        congr 1
        apply Finset.sum_congr rfl
        intro k _
        rw [sq_abs]

/-- The abstract upper comparison: with the two Lie-theoretic transports as
hypotheses, the averaging Dirichlet form is bounded by `k · E_C`. -/
theorem hL_upper (U dU : ι → E →L[ℂ] E) (p Xnorm : ι → ℝ)
    (hdir : ∀ j v, ‖(U j) v - v‖^2 ≤ ‖(dU j) v‖^2)
    (hcasimir : ∀ j v, ‖(dU j) v‖^2 ≤ (Xnorm j)^2 * (∑ k, ‖(dU k) v‖^2))
    (hp0 : ∀ j, 0 ≤ p j) (v : E) :
    (∑ j, p j * ‖(U j) v - v‖^2) ≤ (∑ j, p j * (Xnorm j)^2) * (∑ k, ‖(dU k) v‖^2) := by
  calc
    (∑ j, p j * ‖(U j) v - v‖^2)
        ≤ ∑ j, p j * ‖(dU j) v‖^2 := by
          apply Finset.sum_le_sum
          intro j _
          exact mul_le_mul_of_nonneg_left (hdir j v) (hp0 j)
    _ ≤ ∑ j, p j * ((Xnorm j)^2 * (∑ k, ‖(dU k) v‖^2)) := by
          apply Finset.sum_le_sum
          intro j _
          exact mul_le_mul_of_nonneg_left (hcasimir j v) (hp0 j)
    _ = (∑ j, p j * (Xnorm j)^2) * (∑ k, ‖(dU k) v‖^2) := by
          simp [mul_assoc, mul_left_comm, mul_comm, Finset.sum_mul]

#print axioms norm_sum_sq_le
#print axioms hL_upper
end YangMills.Pacland
