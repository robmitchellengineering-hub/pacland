import Mathlib

/-! Sharp-fusion building blocks (the inequivalent-irrep case). The full sharp
fusion `P_s P_t P_s = d⁻² P_s` and the two-projector bound `‖P+Q‖ ≤ 1+‖PQ‖`
(Halmos) remain; this file carries the trivial inequivalent case. -/
namespace YangMills.Pacland.WilsonAnimals

/-- Orthogonal idempotents with zero product sum to an idempotent (the
inequivalent-irrep case of the sharp fusion `P_s P_t = 0`). A pure ring identity. -/
theorem isProjection_add_of_mul_eq_zero {R : Type*} [NonUnitalNonAssocRing R] {P Q : R}
    (hP : P * P = P) (hQ : Q * Q = Q) (hPQ : P * Q = 0) (hQP : Q * P = 0) :
    (P + Q) * (P + Q) = P + Q := by
  rw [mul_add, add_mul, add_mul]
  rw [hP, hQ, hPQ, hQP]
  abel

end YangMills.Pacland.WilsonAnimals
