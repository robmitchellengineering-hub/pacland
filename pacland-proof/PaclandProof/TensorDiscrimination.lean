import Mathlib.Data.Int.Basic
import Mathlib.Tactic

/-! # External tensor evidence — the reduced-norm discrimination (DEC22)

The OpenAI-adjacent "external tensor evidence" notes give a genuine discriminating test between the
division quaternion algebra `B = (−1,−1)` and the split algebra `S = (1,1) ≅ M₂(Q)`. Their marked
multiplication tensors have IDENTICAL flattenings (same support, 16 entries ±1, equal singular
values/ranks/Smith factors), so tensor data alone cannot tell them apart. The reduced norm forms DO:
`N_B = a²+b²+c²+d²` is anisotropic (no nonzero rational isotropic vector), while
`N_S = a²−b²−c²+d²` has the nonzero isotropic vector `(1,1,0,0)`. This is the exact bridge from
tensor data to the arithmetic obstruction — but it is NOT independent evidence for a universal H: the
distinction disappears after base change to `Q(i)`, so the rational descent marking must be retained.
Kernel-checked here are the two norm facts. -/

namespace PaclandProof

/-- The reduced norm of `B = (−1,−1)` (sum of four squares). -/
def normB (a b c d : ℤ) : ℤ := a^2 + b^2 + c^2 + d^2

/-- The reduced norm of `S = (1,1)` (indefinite form). -/
def normS (a b c d : ℤ) : ℤ := a^2 - b^2 - c^2 + d^2

/-- **The discriminating test, split side.** `S = (1,1)` has the nonzero rational isotropic vector
`(1,1,0,0)`: `N_S(1,1,0,0) = 1 − 1 − 0 + 0 = 0`. -/
theorem normS_has_isotropic_vector : normS 1 1 0 0 = 0 := by
  norm_num [normS]

/-- **The discriminating test, division side.** `B = (−1,−1)` is anisotropic: `N_B(a,b,c,d) = 0`
forces `a = b = c = d = 0`. So the two algebras, indistinguishable by their multiplication-tensor
flattenings, are separated by their reduced norms. -/
theorem normB_anisotropic (a b c d : ℤ) (h : normB a b c d = 0) :
    a = 0 ∧ b = 0 ∧ c = 0 ∧ d = 0 := by
  unfold normB at h
  have ha : a^2 = 0 := by nlinarith [sq_nonneg a, sq_nonneg b, sq_nonneg c, sq_nonneg d, h]
  have hb : b^2 = 0 := by nlinarith [sq_nonneg a, sq_nonneg b, sq_nonneg c, sq_nonneg d, h]
  have hc : c^2 = 0 := by nlinarith [sq_nonneg a, sq_nonneg b, sq_nonneg c, sq_nonneg d, h]
  have hd : d^2 = 0 := by nlinarith [sq_nonneg a, sq_nonneg b, sq_nonneg c, sq_nonneg d, h]
  exact ⟨(sq_eq_zero_iff.mp ha), (sq_eq_zero_iff.mp hb), (sq_eq_zero_iff.mp hc), (sq_eq_zero_iff.mp hd)⟩

end PaclandProof
