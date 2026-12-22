import Mathlib.Algebra.Quaternion
import Mathlib.Data.Int.Basic

/-! # Commutant reconstruction — recovering hidden operations (§7)

The calibrated signed generators recover `i=(u−1)/2, j=(v−1)/2, k=(w−1)/2` with the Hamilton relations,
so the rational algebra is `B = (−1,−1)`. Its regular left multiplication `L_a(x) = a·x` has commutant
exactly the right multiplication algebra `R(B)` (`R_b(x) = x·b`), which is the OPPOSITE algebra `Bᵒᵖ`.
Kernel-checked here: left/right multiplications commute (associativity), and every map commuting with
all left multiplications is right multiplication by its value at `1`. The dimension-4 statement
(`Comm(L(B)) = R(B) ≅ Bᵒᵖ`, the concrete 4×4 basis `R_i,R_j,R_k,R_1`) is verified numerically in
`operational_reconstruction.py`. -/

namespace PaclandProof

/-- **§7 — left/right multiplication commute** (associativity: `a·(x·b) = (a·x)·b`). -/
theorem left_right_commute (a b x : Quaternion ℤ) : a * (x * b) = (a * x) * b := by
  rw [mul_assoc]

/-- **§7 — the commutant of the left-regular representation is right multiplication.** Any map `X`
commuting with every left multiplication (`X(a·x) = a·X(x)`) is `R_{X(1)}`, i.e. `X(x) = x·X(1)`. -/
theorem left_commutant_eq_right (X : Quaternion ℤ → Quaternion ℤ)
    (hX : ∀ a x, X (a * x) = a * X x) :
    ∀ x, X x = x * X 1 := by
  intro x
  calc
    X x = X (x * 1) := by rw [mul_one]
    _ = x * X 1 := hX x 1

end PaclandProof
