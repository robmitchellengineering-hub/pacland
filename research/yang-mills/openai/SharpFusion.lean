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

/-- A self-adjoint idempotent (orthogonal projection) has operator norm ≤ 1. -/
theorem norm_le_one_of_idempotent_selfAdjoint {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [CompleteSpace E]
    (P : E →L[ℂ] E) (hP2 : P * P = P) (hPs : IsSelfAdjoint P) :
    ‖P‖ ≤ 1 := by
  have h := ContinuousLinearMap.norm_adjoint_comp_self P
  rw [hPs.adjoint_eq] at h
  rw [show P ∘SL P = P * P by rfl] at h
  rw [hP2] at h
  nlinarith [h, norm_nonneg P]

/-- Weak two-projector bound `‖P+Q‖² ≤ 2 + 2‖PQ‖`. Subadditivity + C*-identity
half; the sharp `1+‖PQ‖` (Halmos) needs the two-subspaces canonical form. -/
theorem norm_add_sq_le_two_add_two_norm_mul {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [CompleteSpace E]
    (P Q : E →L[ℂ] E) (hP2 : P * P = P) (hQ2 : Q * Q = Q)
    (hPs : IsSelfAdjoint P) (hQs : IsSelfAdjoint Q) :
    ‖P + Q‖ ^ 2 ≤ 2 + 2 * ‖P * Q‖ := by
  have hself : IsSelfAdjoint (P + Q) := hPs.add hQs
  have hnorm : ‖P + Q‖ ^ 2 = ‖(P + Q) * (P + Q)‖ := by
    have h := ContinuousLinearMap.norm_adjoint_comp_self (P + Q)
    rw [hself.adjoint_eq] at h
    rw [show (P + Q) ∘SL (P + Q) = (P + Q) * (P + Q) by rfl] at h
    simpa [pow_two] using h.symm
  rw [hnorm]
  rw [mul_add, add_mul, add_mul]
  rw [hP2, hQ2]
  have htri : ‖P + Q + P * Q + Q * P‖ ≤ ‖P‖ + ‖Q‖ + ‖P * Q‖ + ‖Q * P‖ := by
    have h1 : ‖P + Q + P * Q + Q * P‖ ≤ ‖P + Q + P * Q‖ + ‖Q * P‖ := norm_add_le _ _
    have h2 : ‖P + Q + P * Q‖ ≤ ‖P + Q‖ + ‖P * Q‖ := norm_add_le _ _
    have h3 : ‖P + Q‖ ≤ ‖P‖ + ‖Q‖ := norm_add_le _ _
    nlinarith
  have hadj : ContinuousLinearMap.adjoint (P * Q) = Q * P := by
    rw [← ContinuousLinearMap.star_eq_adjoint (P * Q)]
    rw [star_mul]
    rw [hQs.star_eq, hPs.star_eq]
  have hQP : ‖Q * P‖ = ‖P * Q‖ := by
    rw [← hadj]
    exact ContinuousLinearMap.adjoint.norm_map' (P * Q)
  have hPn : ‖P‖ ≤ 1 := norm_le_one_of_idempotent_selfAdjoint P hP2 hPs
  have hQn : ‖Q‖ ≤ 1 := norm_le_one_of_idempotent_selfAdjoint Q hQ2 hQs
  have hsum : ‖P‖ + ‖Q‖ + ‖P * Q‖ + ‖Q * P‖ ≤ 2 + 2 * ‖P * Q‖ := by
    nlinarith [hPn, hQn, hQP]
  simpa [add_assoc, add_comm, add_left_comm] using (le_trans htri hsum)

/-- The swap-block operator `(a,b) ↦ (B b, A a)` on `E×E` (max product norm) has
operator norm ≤ `max ‖A‖ ‖B‖`. This is the `‖R‖ ≤ ‖PQ‖` ingredient of the Halmos
block-map proof (with `A = QP`, `B = PQ`); the sharp bound also needs the `WithLp 2`
ℓ² product for the adjoint/C*-identity step. -/
theorem norm_swap_block_le {E : Type*} [NormedAddCommGroup E] [NormedSpace ℂ E] [CompleteSpace E]
    (A B : E →L[ℂ] E) :
    ‖(ContinuousLinearMap.prod (B.comp (ContinuousLinearMap.snd ℂ E E))
        (A.comp (ContinuousLinearMap.fst ℂ E E)))‖ ≤ max ‖A‖ ‖B‖ := by
  refine ContinuousLinearMap.opNorm_le_bound _ (le_max_of_le_left (norm_nonneg A)) (fun p => ?_)
  rw [Prod.norm_def, Prod.norm_def]
  have hB : ‖B p.2‖ ≤ ‖B‖ * ‖p.2‖ := ContinuousLinearMap.le_opNorm B p.2
  have hA : ‖A p.1‖ ≤ ‖A‖ * ‖p.1‖ := ContinuousLinearMap.le_opNorm A p.1
  have h1 : ‖B p.2‖ ≤ max ‖A‖ ‖B‖ * max ‖p.1‖ ‖p.2‖ := by
    calc
      ‖B p.2‖ ≤ ‖B‖ * ‖p.2‖ := hB
      _ ≤ max ‖A‖ ‖B‖ * max ‖p.1‖ ‖p.2‖ := by
        gcongr
        · exact le_max_right _ _
        · exact le_max_right _ _
  have h2 : ‖A p.1‖ ≤ max ‖A‖ ‖B‖ * max ‖p.1‖ ‖p.2‖ := by
    calc
      ‖A p.1‖ ≤ ‖A‖ * ‖p.1‖ := hA
      _ ≤ max ‖A‖ ‖B‖ * max ‖p.1‖ ‖p.2‖ := by
        gcongr
        · exact le_max_left _ _
        · exact le_max_left _ _
  exact max_le h1 h2

/-- Final Halmos analytic step: `‖I + R‖ ≤ 1 + ‖R‖` (triangle + `‖id‖ = 1`).
Combined with `norm_swap_block_le` (`‖R‖ ≤ ‖PQ‖`) this gives `‖TT*‖ = ‖I+R‖ ≤ 1+‖PQ‖`.
The only remaining Halmos step is the `WithLp 2` ℓ²-product C*-identity
`‖P+Q‖ = ‖T*T‖ = ‖TT*‖` for the block map `T v = (Pv, Qv)`. -/
theorem norm_id_add_le_one_add {E : Type*} [NormedAddCommGroup E] [NormedSpace ℂ E] [NontrivialTopology E] [CompleteSpace E]
    (R : E →L[ℂ] E) :
    ‖ContinuousLinearMap.id ℂ E + R‖ ≤ 1 + ‖R‖ := by
  calc
    ‖ContinuousLinearMap.id ℂ E + R‖ ≤ ‖ContinuousLinearMap.id ℂ E‖ + ‖R‖ := norm_add_le _ _
    _ = 1 + ‖R‖ := by rw [ContinuousLinearMap.norm_id]

/-- The "A A*" C*-identity: `‖A ∘SL A†‖ = ‖A‖²` (mathlib has the "A† A" form via
`norm_adjoint_comp_self`; this is the transpose). Together they give
`‖P+Q‖ = ‖T*T‖ = ‖T‖² = ‖TT*‖`. -/
theorem norm_comp_adjoint_eq {E F : Type*} [NormedAddCommGroup E] [NormedAddCommGroup F]
    [InnerProductSpace ℂ E] [InnerProductSpace ℂ F] [CompleteSpace E] [CompleteSpace F]
    (A : E →L[ℂ] F) :
    ‖A ∘SL ContinuousLinearMap.adjoint A‖ = ‖A‖ ^ 2 := by
  have h := ContinuousLinearMap.norm_adjoint_comp_self (ContinuousLinearMap.adjoint A)
  rw [ContinuousLinearMap.adjoint_adjoint] at h
  have hnorm : ‖ContinuousLinearMap.adjoint A‖ = ‖A‖ := ContinuousLinearMap.adjoint.norm_map' A
  rw [hnorm] at h
  simpa [pow_two] using h

end YangMills.Pacland.WilsonAnimals
