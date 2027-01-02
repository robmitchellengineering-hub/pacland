import Mathlib
import PaclandProof.QM.Bessel

/-! Finite-volume → continuum thermodynamic limit (the real remaining seam).
Defines the uniform torus grid and the finite-volume normalized second eigenvalue
`λ₁(m)`, whose convergence to `I₁(2β)/I₀(2β)` (the continuum Bessel ratio, already
identified via `heat_kernel_eigenfunction_cos` + `integral_exp_cos_two_pi`) is the
Lüscher finite-size bound the reverse-audit flagged as un-wired. -/
open scoped BigOperators
noncomputable section
namespace QM

/-- The uniform m-point torus grid: `θ_j = 2π·j/m` for `j : Fin m`. -/
def torusGrid (m : ℕ) (i : Fin m) : ℝ := 2 * Real.pi * (i : ℝ) / (m : ℝ)

/-- The finite-volume normalized second eigenvalue: the cos-eigenvector Rayleigh quotient
at θ = 0 (the transfer `wilsonTransferMatrix` is translation-invariant/circulant, so the
eigenvalue is independent of the base point). -/
def finiteEigenvalue (m : ℕ) [NeZero m] (β : ℝ) : ℝ :=
  (∑ j : Fin m, Real.exp (2 * β * Real.cos (torusGrid m j)) * Real.cos (torusGrid m j))
    / (∑ j : Fin m, Real.exp (2 * β * Real.cos (torusGrid m j)))

/-- The target: the finite-volume normalized second eigenvalue converges to the continuum
Bessel ratio `I₁(2β)/I₀(2β)` (the thermodynamic limit). This is the Lüscher seam to close. -/
def finiteVolumeContinuumJoin (β : ℝ) : Prop :=
  Filter.Tendsto (fun m : ℕ => finiteEigenvalue (m + 1) β) Filter.atTop
    (nhds (besselI 1 (2 * β) / besselI 0 (2 * β)))



/-- Root-of-unity sum: `Σ_{j < m} exp(2πi·n·j/m) = m` if `m ∣ n`, else `0`. -/
theorem sum_exp_two_pi_mul_I (m n : ℕ) :
    (∑ j ∈ Finset.range m, Complex.exp (2 * Real.pi * Complex.I * ((n * j : ℕ) : ℂ) / (m : ℂ))) =
      if m ∣ n then (m : ℂ) else 0 := by
  by_cases hm0 : m = 0
  · subst hm0; simp
  by_cases hdiv : m ∣ n
  · rcases hdiv with ⟨k, rfl⟩
    have hterm : ∀ j ∈ Finset.range m, Complex.exp (2 * Real.pi * Complex.I * ((m * k * j : ℕ) : ℂ) / (m : ℂ)) = 1 := by
      intro j hj
      have hmmul : ((m * k * j : ℕ) : ℂ) / (m : ℂ) = ((k * j : ℕ) : ℂ) := by
        rw [Nat.cast_mul, Nat.cast_mul, Nat.cast_mul]
        field_simp [Nat.cast_ne_zero.mpr hm0]
      rw [mul_div_assoc]
      rw [hmmul]
      rw [show 2 * Real.pi * Complex.I * ((k * j : ℕ) : ℂ) = ((k * j : ℕ) : ℂ) * (2 * Real.pi * Complex.I) by ring]
      rw [Complex.exp_nat_mul]
      simp [Complex.exp_two_pi_mul_I]
    rw [Finset.sum_congr rfl (by intro j hj; exact hterm j hj)]
    simp
  · let ζ : ℂ := Complex.exp (2 * Real.pi * Complex.I * (n : ℂ) / (m : ℂ))
    have hζ : ζ ≠ 1 := by
      intro hζ1
      have h := (Complex.exp_eq_one_iff).mp hζ1
      rcases h with ⟨k, hk⟩
      have h2pi_ne : (2 * Real.pi * Complex.I : ℂ) ≠ 0 := by
        apply mul_ne_zero
        · norm_num [Real.pi_ne_zero]
        · exact Complex.I_ne_zero
      have hnm : (n : ℂ) / (m : ℂ) = (k : ℂ) := by
        rw [mul_div_assoc] at hk
        rw [mul_comm (k : ℂ)] at hk
        exact mul_left_cancel₀ h2pi_ne hk
      have hn : (n : ℂ) = (k : ℂ) * (m : ℂ) := by
        rw [div_eq_iff (Nat.cast_ne_zero.mpr hm0)] at hnm
        simpa [mul_comm] using hnm
      have hn' : (n : ℤ) = k * (m : ℤ) := by exact_mod_cast hn
      have hk_nonneg : 0 ≤ k := by
        have hm_pos : 0 < (m : ℤ) := by exact_mod_cast (Nat.pos_of_ne_zero hm0)
        nlinarith [Int.natCast_nonneg n, hn', hm_pos]
      refine hdiv ⟨k.toNat, ?_⟩
      have hkm : ((k.toNat : ℤ) * (m : ℤ)) = k * (m : ℤ) := by rw [Int.toNat_of_nonneg hk_nonneg]
      have hnm_nat : n = k.toNat * m := by
        apply Int.ofNat.inj
        calc
          Int.ofNat n = k * (m : ℤ) := hn'
          _ = (k.toNat : ℤ) * (m : ℤ) := hkm.symm
          _ = Int.ofNat (k.toNat * m) := by simpa [Nat.cast_mul]
      simpa [Nat.mul_comm] using hnm_nat
    have hsum : ∑ j ∈ Finset.range m, ζ ^ j = (ζ ^ m - 1) / (ζ - 1) := geom_sum_eq hζ m
    have hζm : ζ ^ m = 1 := by
      rw [show ζ = Complex.exp (2 * Real.pi * Complex.I * (n : ℂ) / (m : ℂ)) by rfl]
      rw [← Complex.exp_nat_mul]
      rw [show (m : ℂ) * (2 * Real.pi * Complex.I * (n : ℂ) / (m : ℂ)) = (n : ℂ) * (2 * Real.pi * Complex.I) by
        field_simp [Nat.cast_ne_zero.mpr hm0]]
      rw [Complex.exp_nat_mul]
      simp [Complex.exp_two_pi_mul_I]
    have hzero : ∑ j ∈ Finset.range m, ζ ^ j = 0 := by
      rw [hsum, hζm]
      simp
    have hfin : (∑ j ∈ Finset.range m, Complex.exp (2 * Real.pi * Complex.I * ((n * j : ℕ) : ℂ) / (m : ℂ))) = ∑ j ∈ Finset.range m, ζ ^ j := by
      apply Finset.sum_congr rfl
      intro j hj
      rw [show ζ = Complex.exp (2 * Real.pi * Complex.I * (n : ℂ) / (m : ℂ)) by rfl]
      rw [← Complex.exp_nat_mul]
      congr 1
      rw [Nat.cast_mul]
      ring
    rw [hfin]
    rw [show (if m ∣ n then (m : ℂ) else 0) = 0 by simp [hdiv]]
    exact hzero




/-- The Euler bridge: `e^{iθ} + e^{-iθ} = 2·cos θ` (complex form). The key identity
linking the complex Jacobi–Anger / root-of-unity to the real cosine. -/
theorem exp_I_add_exp_neg_I (θ : ℝ) :
    Complex.exp ((θ : ℂ) * Complex.I) + Complex.exp (-((θ : ℂ) * Complex.I)) = 2 * (Real.cos θ : ℂ) := by
  rw [Complex.exp_mul_I]
  have hneg : Complex.exp (-((θ : ℂ) * Complex.I)) = (Real.cos θ : ℂ) - (Real.sin θ : ℂ) * Complex.I := by
    rw [show -((θ : ℂ) * Complex.I) = (-(θ : ℂ)) * Complex.I by ring]
    rw [Complex.exp_mul_I]
    simp [Complex.ofReal_cos, Complex.ofReal_sin, Complex.cos_neg, Complex.sin_neg]
    ring
  rw [hneg]
  rw [show Complex.cos (θ : ℂ) = (Real.cos θ : ℂ) by exact (Complex.ofReal_cos θ).symm]
  rw [show Complex.sin (θ : ℂ) = (Real.sin θ : ℂ) by exact (Complex.ofReal_sin θ).symm]
  ring


open QM

/-- The argument bridge: `(x/2)(e^{iθ} + e^{-iθ}) = x·cos θ`. -/
theorem half_mul_exp_add (x θ : ℝ) :
    (x / 2 : ℂ) * (Complex.exp ((θ : ℂ) * Complex.I) + Complex.exp (-((θ : ℂ) * Complex.I))) = (x * Real.cos θ : ℂ) := by
  rw [exp_I_add_exp_neg_I θ]
  ring

end QM
