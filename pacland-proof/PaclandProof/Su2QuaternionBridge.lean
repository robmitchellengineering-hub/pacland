import Mathlib
import PaclandProof.JointStabilizerQuaternion

/-!
# SU(2) bridge — the norm-one quaternions are the determinant-one 2×2 matrices

The H-reconstruction calibrates H as `SL₁(B=(−1,−1))` = the norm-one Hamilton quaternions
(`JointStabilizerQuaternion.lean`, `slOne`). The Yang–Mills tower realises SU(2) as determinant-one
2×2 complex matrices (`su2Quaternion` / `su2SphereMatrixEuclidean` in `QM.FullLattice`). This file is
the bridge between the two: the standard quaternion → 2×2 matrix map has determinant equal to the
quaternion norm-square, so the norm-one quaternions land exactly in determinant-one matrices (SU(2)).
-/

namespace PaclandProof

open Quaternion

/-- The standard quaternion → 2×2 complex matrix map.
`q = a + b·I + c·J + d·K ↦ [[a+bi, c+di], [−c+di, a−bi]]`. -/
noncomputable def quaternionToMatrix (q : Quaternion ℝ) : Matrix (Fin 2) (Fin 2) ℂ :=
  !![(q.re : ℂ) + Complex.I * (q.imI : ℂ), (q.imJ : ℂ) + Complex.I * (q.imK : ℂ);
      (-(q.imJ : ℂ)) + Complex.I * (q.imK : ℂ), (q.re : ℂ) - Complex.I * (q.imI : ℂ)]

lemma ofReal_pow_two_re (r : ℝ) : ((r : ℂ) ^ 2).re = r ^ 2 := by
  rw [sq, sq, ← Complex.ofReal_mul, Complex.ofReal_re]

lemma ofReal_pow_two_im (r : ℝ) : ((r : ℂ) ^ 2).im = 0 := by
  rw [sq, ← Complex.ofReal_mul, Complex.ofReal_im]

/-- **The determinant of the quaternion matrix is the quaternion norm-square.**
`det = (a+bi)(a−bi) − (c+di)(−c+di) = a²+b²+c²+d² = normSq q`. -/
theorem quaternionToMatrix_det_eq_normSq (q : Quaternion ℝ) :
    (quaternionToMatrix q).det = ((Quaternion.normSq q : ℝ) : ℂ) := by
  rw [Quaternion.normSq_def']
  simp [quaternionToMatrix, Matrix.det_fin_two]
  apply Complex.ext
  · norm_num [ofReal_pow_two_re, Complex.ofReal_re, Complex.ofReal_im, Complex.add_re,
      Complex.mul_re, Complex.mul_im, Complex.sub_re, Complex.neg_re]
    ring
  · norm_num [ofReal_pow_two_im, Complex.ofReal_re, Complex.ofReal_im, Complex.add_im,
      Complex.mul_re, Complex.mul_im, Complex.sub_im, Complex.neg_im]
    ring

/-- **The norm-one quaternions (SL₁(B)) map to determinant-one matrices (SU(2)).**
This is the bridge from the H-reconstruction's `slOne` to the Yang–Mills determinant-one condition. -/
theorem slOne_det_eq_one (q : Quaternion ℝ) (hq : slOne q) :
    (quaternionToMatrix q).det = 1 := by
  rw [quaternionToMatrix_det_eq_normSq]
  unfold slOne at hq
  rw [hq]
  norm_num

/-- **The prime-5 generator `1+2I` maps to a determinant-5 matrix.**
By `det = normSq` and `normSq (1+2I) = 5`, the matrix has determinant 5, so dividing by `√5` lands in
SU(2). This wires the prime-5 construction (`PrimeNormQuaternion.lean`) into the determinant bridge. -/
theorem quaternionToMatrix_qI_det_eq_five :
    (quaternionToMatrix (⟨1, 2, 0, 0⟩ : Quaternion ℝ)).det = 5 := by
  rw [quaternionToMatrix_det_eq_normSq]
  norm_num [Quaternion.normSq]

/-- **All six prime-5 generators have determinant 5.**
The symmetric set `1±2I, 1±2J, 1±2K` each maps to a determinant-5 matrix, hence to SU(2) after
`√5`-normalisation. -/
theorem quaternionToMatrix_six_det_eq_five :
    (quaternionToMatrix (⟨1, 2, 0, 0⟩ : Quaternion ℝ)).det = 5 ∧
    (quaternionToMatrix (⟨1, 0, 2, 0⟩ : Quaternion ℝ)).det = 5 ∧
    (quaternionToMatrix (⟨1, 0, 0, 2⟩ : Quaternion ℝ)).det = 5 ∧
    (quaternionToMatrix (⟨-1, -2, 0, 0⟩ : Quaternion ℝ)).det = 5 ∧
    (quaternionToMatrix (⟨-1, 0, -2, 0⟩ : Quaternion ℝ)).det = 5 ∧
    (quaternionToMatrix (⟨-1, 0, 0, -2⟩ : Quaternion ℝ)).det = 5 := by
  repeat rw [quaternionToMatrix_det_eq_normSq]
  norm_num [Quaternion.normSq]


end PaclandProof
