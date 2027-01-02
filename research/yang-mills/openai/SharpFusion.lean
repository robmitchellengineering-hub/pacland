import Mathlib

/-! Sharp-fusion building blocks. Carried so far: the inequivalent-irrep case
(`P_s P_t = 0`) and the C*-identity overlap `‖P·Q‖² = ‖P·Q·P‖`. The full sharp
fusion `P_s P_t P_s = d⁻² P_s` and the two-projector bound `‖P+Q‖ ≤ 1+‖PQ‖`
(Halmos) remain. -/
open scoped ComplexOrder
namespace YangMills.Pacland.WilsonAnimals

/-- Orthogonal idempotents with zero product sum to an idempotent (the
inequivalent-irrep case of the sharp fusion `P_s P_t = 0`). A pure ring identity. -/
theorem isProjection_add_of_mul_eq_zero {R : Type*} [NonUnitalNonAssocRing R] {P Q : R}
    (hP : P * P = P) (hQ : Q * Q = Q) (hPQ : P * Q = 0) (hQP : Q * P = 0) :
    (P + Q) * (P + Q) = P + Q := by
  rw [mul_add, add_mul, add_mul]
  rw [hP, hQ, hPQ, hQP]
  abel

/-- C*-identity for a self-adjoint-idempotent pair: `‖P·Q‖² = ‖P·Q·P‖`. This is
the overlap step toward the sharp fusion `P Q P = d⁻² P` (with `‖P Q‖ = d⁻¹`). -/
theorem norm_mul_sq_eq_norm_mul_mul {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [CompleteSpace E]
    (P Q : E →L[ℂ] E) (hP : IsSelfAdjoint P) (hQ : IsSelfAdjoint Q) (hQ2 : Q * Q = Q) :
    ‖P * Q‖ ^ 2 = ‖P * Q * P‖ := by
  have hadj : ContinuousLinearMap.adjoint (P * Q) = Q * P := by
    rw [← ContinuousLinearMap.star_eq_adjoint (P * Q)]
    rw [star_mul]
    rw [hQ.star_eq, hP.star_eq]
  have h := ContinuousLinearMap.norm_adjoint_comp_self (ContinuousLinearMap.adjoint (P * Q))
  rw [ContinuousLinearMap.adjoint_adjoint, hadj] at h
  have hcomp : (P * Q) ∘SL (Q * P) = P * Q * P := by
    change (P * Q) * (Q * P) = P * Q * P
    rw [mul_assoc, ← mul_assoc Q Q P, hQ2, ← mul_assoc]
  rw [hcomp] at h
  have hnorm : ‖Q * P‖ = ‖P * Q‖ := by
    rw [← hadj]
    exact ContinuousLinearMap.adjoint.norm_map' (P * Q)
  rw [hnorm] at h
  simpa [pow_two] using h.symm

end YangMills.Pacland.WilsonAnimals
