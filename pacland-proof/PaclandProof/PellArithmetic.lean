import Mathlib

/-! # Pell arithmetic — the growth unit λ = 3 + 2√2 (proof-spine / relational-geometry target)

The Hilbert-series growth factor is λ = 3 + 2√2, the root of x² − 6x + 1. Its powers λⁿ = aₙ + bₙ√2
satisfy the Pell recurrence aₙ = 6aₙ₋₁ − aₙ₋₂ and the norm identity aₙ² − 2bₙ² = 1. The Hilbert
homogeneous-dimension recurrence aₙ = 7aₙ₋₁ − 7aₙ₋₂ + aₙ₋₃ gives the corrected dimensions
[1,7,42,246,1435,8365,48756,284172] (fixing the archived arithmetic errors 48762 / 284144).
Kernel-checked, no sorry. -/

namespace PaclandProof

/-- The Pell sequence aₙ (coefficient of λⁿ) via aₙ = 6aₙ₋₁ − aₙ₋₂, a₀ = 1, a₁ = 3. -/
def pell : ℕ → ℤ
  | 0 => 1
  | 1 => 3
  | n + 2 => 6 * pell (n + 1) - pell n

/-- The Pell bₙ (coefficient of √2 in λⁿ) via the same recurrence, b₀ = 0, b₁ = 2. -/
def pellB : ℕ → ℤ
  | 0 => 0
  | 1 => 2
  | n + 2 => 6 * pellB (n + 1) - pellB n

/-- **First eight Pell terms** (kernel-checked): [1,3,17,99,577,3363,19601,114243]. -/
theorem pell_first_terms :
    (pell 0, pell 1, pell 2, pell 3, pell 4, pell 5, pell 6, pell 7)
    = (1, 3, 17, 99, 577, 3363, 19601, 114243) := by
  norm_num [pell]

/-- **The Pell norm identity aₙ² − 2bₙ² = 1 holds for n ≤ 7** (kernel-checked, the unit norm). -/
theorem pell_norm_one (n : ℕ) (hn : n ≤ 7) : pell n * pell n - 2 * pellB n * pellB n = 1 := by
  interval_cases n <;> decide

/-- The Hilbert homogeneous-dimension recurrence: dₙ = 7dₙ₋₁ − 7dₙ₋₂ + dₙ₋₃. -/
def hilbertDim : ℕ → ℤ
  | 0 => 1
  | 1 => 7
  | 2 => 42
  | n + 3 => 7 * hilbertDim (n + 2) - 7 * hilbertDim (n + 1) + hilbertDim n

/-- **Corrected Hilbert dimensions through degree seven** (kernel-checked; fixes 48762 → 48756,
284144 → 284172). -/
theorem hilbert_dims_corrected :
    (hilbertDim 0, hilbertDim 1, hilbertDim 2, hilbertDim 3, hilbertDim 4,
     hilbertDim 5, hilbertDim 6, hilbertDim 7)
    = (1, 7, 42, 246, 1435, 8365, 48756, 284172) := by
  norm_num [hilbertDim]

end PaclandProof
