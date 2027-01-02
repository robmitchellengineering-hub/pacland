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


open QM

theorem exp_mul_cos_eq_besselI_series_complex (x θ : ℝ) :
    (Real.exp (x * Real.cos θ) : ℂ) =
      (besselI 0 x : ℂ) + 2 * (∑' n : ℕ, (besselI (n+1) x : ℂ) * (Real.cos ((n+1) * θ) : ℂ)) := by
  let z : ℂ := Complex.exp ((θ : ℂ) * Complex.I)
  have hz : z ≠ 0 := by dsimp [z]; exact Complex.exp_ne_zero _
  have h := besselI_generating x z hz
  have hz_inv : z⁻¹ = Complex.exp (-((θ : ℂ) * Complex.I)) := by
    dsimp [z]
    rw [Complex.exp_neg]
  have harg : (x / 2 : ℂ) * (z + z⁻¹) = (x * Real.cos θ : ℂ) := by
    rw [hz_inv]
    dsimp [z]
    exact half_mul_exp_add x θ
  rw [harg] at h
  rw [show (↑x : ℂ) * (↑(Real.cos θ) : ℂ) = ↑(x * Real.cos θ) by exact (Complex.ofReal_mul x (Real.cos θ)).symm] at h
  rw [← Complex.ofReal_exp] at h
  have hterm : ∀ n : ℕ, (besselI (n+1) x : ℂ) * (z ^ (n+1) + z⁻¹ ^ (n+1)) =
      (besselI (n+1) x : ℂ) * (2 * (Real.cos ((n+1) * θ) : ℂ)) := by
    intro n
    have hshift : Complex.exp (((n+1 : ℕ) : ℂ) * (θ : ℂ) * Complex.I) + Complex.exp (-(((n+1 : ℕ) : ℂ) * (θ : ℂ) * Complex.I)) =
        2 * (Real.cos ((n+1 : ℕ) * θ) : ℂ) := by
      norm_cast
      simpa [Complex.ofReal_mul] using exp_I_add_exp_neg_I ((n+1 : ℕ) * θ)
    rw [show z ^ (n+1) = Complex.exp (((n+1 : ℕ) : ℂ) * (θ : ℂ) * Complex.I) by
      dsimp [z]
      rw [← Complex.exp_nat_mul]
      ring]
    rw [show z⁻¹ ^ (n+1) = Complex.exp (-(((n+1 : ℕ) : ℂ) * (θ : ℂ) * Complex.I)) by
      rw [hz_inv]
      rw [← Complex.exp_nat_mul]
      ring]
    rw [hshift]
    simp [Nat.add_comm, mul_comm, mul_left_comm, mul_assoc]
  have htsum : (∑' n : ℕ, (besselI (n+1) x : ℂ) * (z ^ (n+1) + z⁻¹ ^ (n+1))) =
      ∑' n : ℕ, (besselI (n+1) x : ℂ) * (2 * (Real.cos ((n+1) * θ) : ℂ)) := by
    apply tsum_congr
    intro n
    exact hterm n
  rw [htsum] at h
  rw [show (∑' n : ℕ, (besselI (n+1) x : ℂ) * (2 * (Real.cos ((n+1) * θ) : ℂ))) =
      2 * (∑' n : ℕ, (besselI (n+1) x : ℂ) * (Real.cos ((n+1) * θ) : ℂ)) by
    rw [← tsum_mul_left]
    apply tsum_congr
    intro n
    ring] at h
  exact h

theorem factorial_mul_factorial_le_factorial_add (k n : ℕ) :
    k.factorial * n.factorial ≤ (k + n).factorial := by
  have h : (k + n).choose k * k.factorial * (k + n - k).factorial = (k + n).factorial :=
    Nat.choose_mul_factorial_mul_factorial (n := k + n) (k := k) (by omega : k ≤ k + n)
  have h' : (k + n - k).factorial = n.factorial := by rw [Nat.add_sub_cancel_left]
  have hpos : 1 ≤ (k + n).choose k := Nat.succ_le_of_lt (Nat.choose_pos (by omega : k ≤ k + n))
  rw [h'] at h
  nlinarith [h, hpos, Nat.factorial_pos k, Nat.factorial_pos n]

open QM

theorem besselI_le_mul_besselI0 (n : ℕ) (x : ℝ) (hx : 0 ≤ x) :
    besselI n x ≤ (x / 2) ^ n / (n.factorial : ℝ) * besselI 0 x := by
  unfold besselI
  rw [← tsum_mul_left]
  refine (besselI_summable_of_nonneg n hx).tsum_le_tsum (fun k => ?_) ?_
  · have hfac : k.factorial * n.factorial ≤ (k + n).factorial := factorial_mul_factorial_le_factorial_add k n
    rw [show (x / 2) ^ (2 * k + 0) = (x / 2) ^ (2 * k) by simp]
    rw [show (k + 0).factorial = k.factorial by simp]
    rw [show (x / 2) ^ (2 * k + n) = (x / 2) ^ n * (x / 2) ^ (2 * k) by
      rw [← pow_add]; congr 1; omega]
    rw [show (x / 2) ^ n / (n.factorial : ℝ) * ((x / 2) ^ (2 * k) / ((k.factorial : ℝ) * (k.factorial : ℝ))) =
        (x / 2) ^ n * (x / 2) ^ (2 * k) / ((n.factorial : ℝ) * (k.factorial : ℝ) * (k.factorial : ℝ)) by ring]
    have hfac' : (n.factorial : ℝ) * (k.factorial : ℝ) ≤ (k + n).factorial := by
      simpa [mul_comm] using (by exact_mod_cast hfac : (k.factorial : ℝ) * (n.factorial : ℝ) ≤ (k + n).factorial)
    have hA : 0 ≤ (x / 2) ^ n * (x / 2) ^ (2 * k) := by positivity
    have hB : 0 < (k.factorial : ℝ) * (k + n).factorial := by positivity
    have hC : 0 < (n.factorial : ℝ) * (k.factorial : ℝ) * (k.factorial : ℝ) := by positivity
    have hden : (n.factorial : ℝ) * (k.factorial : ℝ) * (k.factorial : ℝ) ≤ (k.factorial : ℝ) * (k + n).factorial := by
      have hkpos : 0 ≤ (k.factorial : ℝ) := by positivity
      nlinarith [mul_le_mul_of_nonneg_right hfac' hkpos]
    rw [div_le_div_iff₀ hB hC]
    exact mul_le_mul_of_nonneg_left hden hA
  · exact (besselI_summable_of_nonneg 0 hx).mul_left ((x / 2) ^ n / (n.factorial : ℝ))



open QM

theorem sum_cos_complex (m n : ℕ) :
    (∑ j ∈ Finset.range m, (Real.cos (2 * Real.pi * (n : ℝ) * (j : ℝ) / (m : ℝ)) : ℂ)) =
      (m : ℂ) * (if m ∣ n then 1 else 0) := by
  have hbridge : ∀ j ∈ Finset.range m, (Real.cos (2 * Real.pi * (n : ℝ) * (j : ℝ) / (m : ℝ)) : ℂ) =
      (Complex.exp (2 * Real.pi * Complex.I * ((n * j : ℕ) : ℂ) / (m : ℂ)) +
        Complex.exp (-(2 * Real.pi * Complex.I * ((n * j : ℕ) : ℂ) / (m : ℂ)))) / 2 := by
    intro j hj
    have h := exp_I_add_exp_neg_I (2 * Real.pi * (n : ℝ) * (j : ℝ) / (m : ℝ))
    rw [show (↑(2 * Real.pi * (n : ℝ) * (j : ℝ) / (m : ℝ)) : ℂ) * Complex.I = 2 * Real.pi * Complex.I * ((n * j : ℕ) : ℂ) / (m : ℂ) by norm_num; ring] at h
    rw [h]
    field_simp
  rw [Finset.sum_congr rfl (by intro j hj; exact hbridge j hj)]
  rw [← Finset.sum_div]
  rw [Finset.sum_add_distrib]
  have h1 := sum_exp_two_pi_mul_I m n
  have hneg : (∑ j ∈ Finset.range m, Complex.exp (-(2 * Real.pi * Complex.I * ((n * j : ℕ) : ℂ) / (m : ℂ)))) =
      if m ∣ n then (m : ℂ) else 0 := by
    have hconj : (∑ j ∈ Finset.range m, Complex.exp (-(2 * Real.pi * Complex.I * ((n * j : ℕ) : ℂ) / (m : ℂ)))) =
        (starRingEnd ℂ) (∑ j ∈ Finset.range m, Complex.exp (2 * Real.pi * Complex.I * ((n * j : ℕ) : ℂ) / (m : ℂ))) := by
      rw [map_sum (starRingEnd ℂ) (fun j : ℕ => Complex.exp (2 * Real.pi * Complex.I * ((n * j : ℕ) : ℂ) / (m : ℂ))) (Finset.range m)]
      apply Finset.sum_congr rfl
      intro j hj
      rw [(Complex.exp_conj (2 * Real.pi * Complex.I * ((n * j : ℕ) : ℂ) / (m : ℂ))).symm]
      rw [show (starRingEnd ℂ) (2 * Real.pi * Complex.I * ((n * j : ℕ) : ℂ) / (m : ℂ)) = -(2 * Real.pi * Complex.I * ((n * j : ℕ) : ℂ) / (m : ℂ)) by
        rw [map_div₀, map_mul, map_mul]
        norm_num [Complex.conj_ofReal, Complex.conj_I]
        have h2 : (starRingEnd ℂ) (2 : ℂ) = 2 := by
          change (starRingEnd ℂ) ((2 : ℝ) : ℂ) = (2 : ℝ)
          exact Complex.conj_ofReal (2 : ℝ)
        rw [h2]
        ring]
    rw [hconj, h1]
    by_cases hdiv : m ∣ n <;> simp [hdiv]
  rw [h1, hneg]
  by_cases hdiv : m ∣ n <;> simp [hdiv]


open QM

/-- Product-to-sum: `cos a · cos b = (cos(a+b) + cos(a−b))/2`. Key for the numerator
finite-sum formula (the cos-eigenvector Rayleigh quotient). -/
theorem cos_mul_cos_eq (a b : ℝ) :
    Real.cos a * Real.cos b = (Real.cos (a + b) + Real.cos (a - b)) / 2 := by
  rw [Real.cos_add, Real.cos_sub]
  ring


open QM

/- The denominator finite-sum formula (complex form): the sum of `exp(2β·cos(2πj/m))` over the
uniform torus grid equals `m·I₀(2β)` plus a root-of-unity-picked correction over the Bessel tail
`I_{n+1}(2β)` for indices `n+1` divisible by `m`. The heartbeat raise keeps the double
tsum-interchange proof within the default budget. -/
set_option maxHeartbeats 800000 in
theorem sum_exp_cos_eq_besselI0_complex (m : ℕ) (β : ℝ) :
    (∑ j ∈ Finset.range m, (Real.exp (2 * β * Real.cos (2 * Real.pi * (j : ℝ) / (m : ℝ))) : ℂ)) =
      (m : ℂ) * (besselI 0 (2 * β) : ℂ) +
        2 * (m : ℂ) * (∑' n : ℕ, (besselI (n+1) (2 * β) : ℂ) * (if m ∣ (n+1) then 1 else 0)) := by
  let θ : ℕ → ℝ := fun j => 2 * Real.pi * (j : ℝ) / (m : ℝ)
  change (∑ j ∈ Finset.range m, (Real.exp (2 * β * Real.cos (θ j)) : ℂ)) =
      (m : ℂ) * (besselI 0 (2 * β) : ℂ) +
        2 * (m : ℂ) * (∑' n : ℕ, (besselI (n+1) (2 * β) : ℂ) * (if m ∣ (n+1) then 1 else 0))
  have habs : ∀ n : ℕ, |besselI n (2 * β)| ≤ besselI n |2 * β| := by
    intro n
    unfold besselI
    calc
      |∑' k : ℕ, (2 * β / 2) ^ (2 * k + n) / ((k.factorial : ℝ) * (k + n).factorial)|
          = ‖∑' k : ℕ, (2 * β / 2) ^ (2 * k + n) / ((k.factorial : ℝ) * (k + n).factorial)‖ := (Real.norm_eq_abs _).symm
      _ ≤ ∑' k : ℕ, ‖(2 * β / 2) ^ (2 * k + n) / ((k.factorial : ℝ) * (k + n).factorial)‖ := by
          apply norm_tsum_le_tsum_norm
          have hs : Summable (fun k : ℕ => (|2 * β| / 2) ^ (2 * k + n) / ((k.factorial : ℝ) * (k + n).factorial)) :=
            besselI_summable_of_nonneg n (abs_nonneg (2 * β))
          exact hs.congr (fun k => by simp [Real.norm_eq_abs])
      _ = ∑' k : ℕ, (|2 * β| / 2) ^ (2 * k + n) / ((k.factorial : ℝ) * (k + n).factorial) := by
          apply tsum_congr
          intro k
          simp [Real.norm_eq_abs]
  have hsumm : ∀ j ∈ Finset.range m, Summable (fun n : ℕ => (besselI (n+1) (2 * β) : ℂ) * (Real.cos ((n+1) * θ j) : ℂ)) := by
    intro j hj
    refine Summable.of_norm_bounded (g := fun n => besselI (n+1) |2 * β|) ?_ ?_
    · exact (summable_nat_add_iff (k := 1)).mpr (besselI_summable (abs_nonneg (2 * β)))
    · intro n
      calc ‖(besselI (n+1) (2 * β) : ℂ) * (Real.cos ((n+1) * θ j) : ℂ)‖
          ≤ ‖(besselI (n+1) (2 * β) : ℂ)‖ * ‖(Real.cos ((n+1) * θ j) : ℂ)‖ := norm_mul_le _ _
          _ ≤ |besselI (n+1) (2 * β)| * 1 := by
            apply mul_le_mul
            · rw [Complex.norm_real, Real.norm_eq_abs]
            · rw [Complex.norm_real, Real.norm_eq_abs]
              exact Real.abs_cos_le_one _
            · exact norm_nonneg _
            · exact abs_nonneg _
          _ = |besselI (n+1) (2 * β)| := by ring
          _ ≤ besselI (n+1) |2 * β| := habs (n+1)
  have hexp : ∀ j ∈ Finset.range m, (Real.exp (2 * β * Real.cos (θ j)) : ℂ) =
      (besselI 0 (2 * β) : ℂ) + 2 * (∑' n : ℕ, (besselI (n+1) (2 * β) : ℂ) * (Real.cos ((n+1) * θ j) : ℂ)) := by
    intro j hj
    exact exp_mul_cos_eq_besselI_series_complex (2 * β) (θ j)
  rw [Finset.sum_congr rfl (by intro j hj; exact hexp j hj)]
  rw [Finset.sum_add_distrib]
  rw [Finset.sum_const, Finset.card_range, nsmul_eq_mul]
  rw [← Finset.mul_sum]
  have hswap : (∑' n : ℕ, ∑ j ∈ Finset.range m, (besselI (n+1) (2 * β) : ℂ) * (Real.cos ((n+1) * θ j) : ℂ)) =
      ∑ j ∈ Finset.range m, ∑' n : ℕ, (besselI (n+1) (2 * β) : ℂ) * (Real.cos ((n+1) * θ j) : ℂ) := by
    exact Summable.tsum_finsetSum hsumm
  rw [← hswap]
  have hcos_arg (n j : ℕ) : (n+1) * θ j = 2 * Real.pi * ((n+1 : ℕ) : ℝ) * (j : ℝ) / (m : ℝ) := by
    dsimp [θ]
    rw [Nat.cast_succ]
    ring_nf
  have hterm (n : ℕ) :
      (∑ j ∈ Finset.range m, (besselI (n+1) (2 * β) : ℂ) * (Real.cos ((n+1) * θ j) : ℂ)) =
        (m : ℂ) * ((besselI (n+1) (2 * β) : ℂ) * (if m ∣ (n+1) then 1 else 0)) := by
    rw [← Finset.mul_sum]
    have hcos : ∀ j ∈ Finset.range m, (Real.cos ((n+1) * θ j) : ℂ) =
        (Real.cos (2 * Real.pi * ((n+1 : ℕ) : ℝ) * (j : ℝ) / (m : ℝ)) : ℂ) := by
      intro j hj
      exact congrArg (fun t => (Real.cos t : ℂ)) (hcos_arg n j)
    rw [Finset.sum_congr rfl hcos]
    rw [sum_cos_complex m (n+1)]
    ring
  have htsum2 : (∑' n : ℕ, ∑ j ∈ Finset.range m, (besselI (n+1) (2 * β) : ℂ) * (Real.cos ((n+1) * θ j) : ℂ)) =
      (m : ℂ) * (∑' n : ℕ, (besselI (n+1) (2 * β) : ℂ) * (if m ∣ (n+1) then 1 else 0)) := by
    rw [tsum_congr hterm]
    rw [tsum_mul_left]
  rw [htsum2]
  ring

/- The numerator finite-sum formula (complex form): the finite-volume numerator
`Σ_j exp(2β·cos θ_j)·cos θ_j` equals `m·I₀(2β)·[m∣1]` (the leading term, vanishing for `m ≥ 2`)
plus the root-of-unity-picked Bessel tail `m·Σ_n I_{n+1}(2β)·([m∣(n+2)] + [m∣n])`. Mirrors the
denominator proof (`sum_exp_cos_eq_besselI0_complex`) with the extra `cos θ_j` factor handled by
`cos_mul_cos_eq`. -/
set_option maxHeartbeats 800000 in
theorem sum_exp_cos_mul_cos_eq_complex (m : ℕ) (β : ℝ) :
    (∑ j ∈ Finset.range m, (Real.exp (2 * β * Real.cos (2 * Real.pi * (j : ℝ) / (m : ℝ))) : ℂ)
        * (Real.cos (2 * Real.pi * (j : ℝ) / (m : ℝ)) : ℂ)) =
      (m : ℂ) * (besselI 0 (2 * β) : ℂ) * (if m ∣ 1 then 1 else 0) +
        (m : ℂ) * (∑' n : ℕ, (besselI (n+1) (2 * β) : ℂ) *
          ((if m ∣ (n+2) then 1 else 0) + (if m ∣ n then 1 else 0))) := by
  let θ : ℕ → ℝ := fun j => 2 * Real.pi * (j : ℝ) / (m : ℝ)
  change (∑ j ∈ Finset.range m, (Real.exp (2 * β * Real.cos (θ j)) : ℂ) * (Real.cos (θ j) : ℂ)) =
      (m : ℂ) * (besselI 0 (2 * β) : ℂ) * (if m ∣ 1 then 1 else 0) +
        (m : ℂ) * (∑' n : ℕ, (besselI (n+1) (2 * β) : ℂ) * ((if m ∣ (n+2) then 1 else 0) + (if m ∣ n then 1 else 0)))
  have habs : ∀ n : ℕ, |besselI n (2 * β)| ≤ besselI n |2 * β| := by
    intro n
    unfold besselI
    calc
      |∑' k : ℕ, (2 * β / 2) ^ (2 * k + n) / ((k.factorial : ℝ) * (k + n).factorial)|
          = ‖∑' k : ℕ, (2 * β / 2) ^ (2 * k + n) / ((k.factorial : ℝ) * (k + n).factorial)‖ := (Real.norm_eq_abs _).symm
      _ ≤ ∑' k : ℕ, ‖(2 * β / 2) ^ (2 * k + n) / ((k.factorial : ℝ) * (k + n).factorial)‖ := by
          apply norm_tsum_le_tsum_norm
          have hs : Summable (fun k : ℕ => (|2 * β| / 2) ^ (2 * k + n) / ((k.factorial : ℝ) * (k + n).factorial)) :=
            besselI_summable_of_nonneg n (abs_nonneg (2 * β))
          exact hs.congr (fun k => by simp [Real.norm_eq_abs])
      _ = ∑' k : ℕ, (|2 * β| / 2) ^ (2 * k + n) / ((k.factorial : ℝ) * (k + n).factorial) := by
          apply tsum_congr
          intro k
          simp [Real.norm_eq_abs]
  have hsumm : ∀ j ∈ Finset.range m, Summable (fun n : ℕ => (besselI (n+1) (2 * β) : ℂ) * (Real.cos ((n+1) * θ j) : ℂ) * (Real.cos (θ j) : ℂ)) := by
    intro j hj
    refine Summable.of_norm_bounded (g := fun n => besselI (n+1) |2 * β|) ?_ ?_
    · exact (summable_nat_add_iff (k := 1)).mpr (besselI_summable (abs_nonneg (2 * β)))
    · intro n
      have hb : ‖(besselI (n+1) (2 * β) : ℂ)‖ ≤ |besselI (n+1) (2 * β)| := by
        rw [Complex.norm_real, Real.norm_eq_abs]
      have hc1 : ‖(Real.cos ((n+1) * θ j) : ℂ)‖ ≤ (1 : ℝ) := by
        rw [Complex.norm_real, Real.norm_eq_abs]
        exact Real.abs_cos_le_one _
      have hc0 : ‖(Real.cos (θ j) : ℂ)‖ ≤ (1 : ℝ) := by
        rw [Complex.norm_real, Real.norm_eq_abs]
        exact Real.abs_cos_le_one _
      calc ‖(besselI (n+1) (2 * β) : ℂ) * (Real.cos ((n+1) * θ j) : ℂ) * (Real.cos (θ j) : ℂ)‖
          ≤ ‖(besselI (n+1) (2 * β) : ℂ)‖ * ‖(Real.cos ((n+1) * θ j) : ℂ)‖ * ‖(Real.cos (θ j) : ℂ)‖ := by
            exact (norm_mul_le _ _).trans (mul_le_mul_of_nonneg_right (norm_mul_le _ _) (norm_nonneg _))
          _ ≤ |besselI (n+1) (2 * β)| * 1 * 1 := by
            gcongr
          _ = |besselI (n+1) (2 * β)| := by ring
          _ ≤ besselI (n+1) |2 * β| := habs (n+1)
  have hθ1 (j : ℕ) : θ j = 2 * Real.pi * ((1 : ℕ) : ℝ) * (j : ℝ) / (m : ℝ) := by
    dsimp [θ]
    norm_num
  have hcos_arg (k j : ℕ) : (k : ℝ) * θ j = 2 * Real.pi * (k : ℝ) * (j : ℝ) / (m : ℝ) := by
    dsimp [θ]
    ring_nf
  have hsum_cos (k : ℕ) :
      (∑ j ∈ Finset.range m, (Real.cos ((k : ℝ) * θ j) : ℂ)) = (m : ℂ) * (if m ∣ k then 1 else 0) := by
    have hcos : ∀ j ∈ Finset.range m, (Real.cos ((k : ℝ) * θ j) : ℂ) =
        (Real.cos (2 * Real.pi * (k : ℝ) * (j : ℝ) / (m : ℝ)) : ℂ) := by
      intro j hj
      exact congrArg (fun t => (Real.cos t : ℂ)) (hcos_arg k j)
    rw [Finset.sum_congr rfl hcos]
    rw [sum_cos_complex m k]
  have hI0part : (∑ j ∈ Finset.range m, (besselI 0 (2 * β) : ℂ) * (Real.cos (θ j) : ℂ)) =
      (m : ℂ) * (besselI 0 (2 * β) : ℂ) * (if m ∣ 1 then 1 else 0) := by
    rw [← Finset.mul_sum]
    rw [Finset.sum_congr rfl (by intro j hj; exact congrArg (fun t => (Real.cos t : ℂ)) (hθ1 j))]
    rw [sum_cos_complex m 1]
    ring
  have hreal_arg_add (n j : ℕ) : ((n : ℝ) + 1) * θ j + θ j = ((n + 2 : ℕ) : ℝ) * θ j := by
    dsimp [θ]
    rw [Nat.cast_succ, Nat.cast_succ]
    ring_nf
  have hreal_arg_sub (n j : ℕ) : ((n : ℝ) + 1) * θ j - θ j = (n : ℝ) * θ j := by
    dsimp [θ]
    ring_nf
  have hcosj (n j : ℕ) :
      (2 : ℂ) * ((besselI (n+1) (2 * β) : ℂ) * (Real.cos ((n+1) * θ j) : ℂ) * (Real.cos (θ j) : ℂ)) =
        (besselI (n+1) (2 * β) : ℂ) * ((Real.cos (((n+2 : ℕ) : ℝ) * θ j) : ℂ) + (Real.cos ((n : ℝ) * θ j) : ℂ)) := by
    have hreal : 2 * (Real.cos ((n+1) * θ j) * Real.cos (θ j)) = Real.cos (((n+2 : ℕ) : ℝ) * θ j) + Real.cos ((n : ℝ) * θ j) := by
      calc
        2 * (Real.cos ((n+1) * θ j) * Real.cos (θ j))
            = 2 * ((Real.cos (((n+1) * θ j) + θ j) + Real.cos (((n+1) * θ j) - θ j)) / 2) := by
                rw [cos_mul_cos_eq ((n+1) * θ j) (θ j)]
            _ = Real.cos (((n+1) * θ j) + θ j) + Real.cos (((n+1) * θ j) - θ j) := by ring
            _ = Real.cos (((n+2 : ℕ) : ℝ) * θ j) + Real.cos ((n : ℝ) * θ j) := by rw [hreal_arg_add n j, hreal_arg_sub n j]
    have hC : (2 : ℂ) * (Real.cos ((n+1) * θ j) : ℂ) * (Real.cos (θ j) : ℂ) = (Real.cos (((n+2 : ℕ) : ℝ) * θ j) : ℂ) + (Real.cos ((n : ℝ) * θ j) : ℂ) := by
      rw [show (2 : ℂ) = ((2 : ℝ) : ℂ) by norm_num]
      rw [← Complex.ofReal_mul, ← Complex.ofReal_mul]
      rw [show ((2 : ℝ) * Real.cos ((n+1) * θ j) * Real.cos (θ j)) = Real.cos (((n+2 : ℕ) : ℝ) * θ j) + Real.cos ((n : ℝ) * θ j) by
        rw [mul_assoc]
        exact hreal]
      rw [← Complex.ofReal_add]
    calc
      (2 : ℂ) * ((besselI (n+1) (2 * β) : ℂ) * (Real.cos ((n+1) * θ j) : ℂ) * (Real.cos (θ j) : ℂ))
          = (besselI (n+1) (2 * β) : ℂ) * ((2 : ℂ) * (Real.cos ((n+1) * θ j) : ℂ) * (Real.cos (θ j) : ℂ)) := by ring
          _ = (besselI (n+1) (2 * β) : ℂ) * ((Real.cos (((n+2 : ℕ) : ℝ) * θ j) : ℂ) + (Real.cos ((n : ℝ) * θ j) : ℂ)) := by rw [hC]
  have hterm (n : ℕ) :
      2 * (∑ j ∈ Finset.range m, (besselI (n+1) (2 * β) : ℂ) * (Real.cos ((n+1) * θ j) : ℂ) * (Real.cos (θ j) : ℂ)) =
        (m : ℂ) * ((besselI (n+1) (2 * β) : ℂ) * ((if m ∣ (n+2) then 1 else 0) + (if m ∣ n then 1 else 0))) := by
    rw [Finset.mul_sum]
    rw [Finset.sum_congr rfl (by intro j hj; exact hcosj n j)]
    rw [← Finset.mul_sum]
    rw [Finset.sum_add_distrib]
    rw [hsum_cos (n+2), hsum_cos n]
    ring_nf
  have htail : (∑ j ∈ Finset.range m, (2 * (∑' n : ℕ, (besselI (n+1) (2 * β) : ℂ) * (Real.cos ((n+1) * θ j) : ℂ))) * (Real.cos (θ j) : ℂ)) =
      (m : ℂ) * (∑' n : ℕ, (besselI (n+1) (2 * β) : ℂ) * ((if m ∣ (n+2) then 1 else 0) + (if m ∣ n then 1 else 0))) := by
    rw [Finset.sum_congr rfl (by intro j hj; rw [mul_assoc, ← tsum_mul_right])]
    rw [← Finset.mul_sum]
    rw [← Summable.tsum_finsetSum hsumm]
    rw [← tsum_mul_left]
    rw [tsum_congr hterm]
    rw [tsum_mul_left]
  have hexp : ∀ j ∈ Finset.range m, (Real.exp (2 * β * Real.cos (θ j)) : ℂ) =
      (besselI 0 (2 * β) : ℂ) + 2 * (∑' n : ℕ, (besselI (n+1) (2 * β) : ℂ) * (Real.cos ((n+1) * θ j) : ℂ)) := by
    intro j hj
    exact exp_mul_cos_eq_besselI_series_complex (2 * β) (θ j)
  rw [Finset.sum_congr rfl (by intro j hj; rw [hexp j hj])]
  rw [Finset.sum_congr rfl (by intro j hj; rw [add_mul])]
  rw [Finset.sum_add_distrib]
  rw [hI0part, htail]

end QM
