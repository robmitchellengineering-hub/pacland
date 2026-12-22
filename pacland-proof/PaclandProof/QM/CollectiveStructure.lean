import Mathlib

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# Collective structure detection — the higher-order obstruction (QUATERNION-INTERMEDIATE-ORDERS-DEC22)

The instrument: local/pairwise compatibility does not recover collective structure. Concrete core: the
tuple `(0,0,0,2)` over `ℤ⁴` has all entries of common parity (every *pair* agrees), yet its coordinate
sum `2` is not divisible by `4` — so the collective condition `Σ vᵢ ≡ 0 (mod 4)` is invisible to every
pairwise "same parity" test. This is the algebraic form of the collective obstruction (§30) that the
`γ ≥ 6(aM*)²` input (collective coercivity across colours/times) must overcome.
-/

noncomputable section

namespace PaclandProof

/-- **Higher-order obstruction: pairwise parity does not force collective `sum ≡ 0 (mod 4)`.** The
vector `(0,0,0,2) : ℤ⁴` has all entries even (pairwise common parity), but its sum `2` is not divisible
by `4`. Hence pairwise compatibility is strictly weaker than the collective (mod-4) constraint. -/
theorem collective_obstruction_counterexample :
    (∀ i j : Fin 4, (![0, 0, 0, 2] : Fin 4 → ℤ) i % 2 = (![0, 0, 0, 2] : Fin 4 → ℤ) j % 2) ∧
      ¬ (4 ∣ ∑ i : Fin 4, (![0, 0, 0, 2] : Fin 4 → ℤ) i) := by
  constructor
  · intro i j
    fin_cases i <;> fin_cases j <;> norm_num
  · intro h
    norm_num [Fin.sum_univ_four] at h

end PaclandProof
