import Mathlib
namespace YangMills.Pacland.Replica
open MeasureTheory
variable {V Ω : Type} [DecidableEq V] [MeasurableSpace Ω]

-- Fixed factors can include signed sources and every exterior constraint.
-- A mark z records a hole. No independence between a's is needed.
theorem free_holes (U : Finset V) (a : V → ℝ) (z : ℝ) :
    (∑ H ∈ U.powerset, (∏ i ∈ H, z*a i) * ∏ i ∈ U \ H, (1-a i)) =
      ∏ i ∈ U, (1+(z-1)*a i) := by
  rw [← Finset.prod_add (fun i => z*a i) (fun i => 1-a i)]
  apply Finset.prod_congr rfl
  intros
  ring

theorem resummed (μ : Measure Ω) (U : Finset V) (a : V → Ω → ℝ) (F : Ω → ℝ)
    (h : ∀ H ∈ U.powerset, Integrable (fun x =>
      F x * ((∏ i ∈ H, a i x) * ∏ i ∈ U \ H, (1-a i x))) μ) :
    (∑ H ∈ U.powerset, ∫ x, F x * ((∏ i ∈ H, a i x) *
      ∏ i ∈ U \ H, (1-a i x)) ∂μ) = ∫ x, F x ∂μ := by
  rw [← integral_finsetSum _ h]
  apply integral_congr_ae
  refine ae_of_all _ fun x => ?_
  simp only [← Finset.mul_sum]
  have e := free_holes U (fun i => a i x) 1
  simp only [one_mul,sub_self,zero_mul,add_zero,Finset.prod_const_one] at e
  rw [e,mul_one]

-- Sharp pair angle bound. Inputs are the projection identities and
-- cross-term control on this vector, independent of the tensor realization.
theorem pair_energy {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    (x p q : E) (c : ℝ) (hc : 0 ≤ c)
    (hp : inner ℝ x p = ‖p‖^2) (hq : inner ℝ x q = ‖q‖^2)
    (h : inner ℝ p q ≤ c*‖p‖*‖q‖) :
    ‖p‖^2 + ‖q‖^2 ≤ (1+c)*‖x‖^2 := by
  have hi := sq_nonneg ‖(1+c) • x - (p+q)‖
  rw [norm_sub_sq_real, norm_smul, Real.norm_eq_abs, mul_pow, sq_abs,
    real_inner_smul_left, inner_add_right, hp, hq, norm_add_sq_real] at hi
  apply le_of_mul_le_mul_left _ (show 0 < 1+c by linarith)
  linarith [mul_nonneg hc (sq_nonneg (‖p‖ - ‖q‖))]

#print axioms free_holes
#print axioms resummed
#print axioms pair_energy
end YangMills.Pacland.Replica
