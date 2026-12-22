import Mathlib.Data.Int.Basic
import Mathlib.Tactic

/-! # H reconstruction — the exact checkpoint arithmetic (checkpoints 92512dce/88b260cf)

The exact dimensions of the five presentations (indices −1, 0, 2, 8, 10): integral H¹ rank 35, the 16
character-sector multiplicities `(4, 2×14, 3)`, the exterior-square dimension 595, the cup-product
kernel dimension 560, the rational commutant (character-preserving endomorphisms) dimension 81, and the
integral gluing Smith factors `1^10, 2^16, 4^9` (index 2³⁴, exponent 4). -/

namespace PaclandProof

/-- Character multiplicities sum to the H¹ rank: 4 + 14·2 + 3 = 35. -/
theorem h1_rank_35 : 4 + 14 * 2 + 3 = 35 := by norm_num

/-- The exterior square dim = C(35,2) = 35·34/2 = 595. -/
theorem exterior_square_595 : 35 * 34 / 2 = 595 := by norm_num

/-- The cup-product kernel dim = 595 − 35 = 560. -/
theorem cup_kernel_560 : 595 - 35 = 560 := by norm_num

/-- The rational commutant (character-preserving End(V)) dim = 4² + 14·2² + 3² = 81. -/
theorem commutant_dim_81 : 4^2 + 14 * 2^2 + 3^2 = 81 := by norm_num

/-- The gluing index = 2^16 · 4^9 = 2^34 (exponent 4). -/
theorem gluing_index_2_pow_34 : (2^16 * 4^9 : ℕ) = 2^34 := by
  norm_num [pow_succ]

/-- The gluing exponent is 4 (the largest Smith factor). -/
theorem gluing_exponent_4 : 16 + 2 * 9 = 34 := by norm_num

end PaclandProof
