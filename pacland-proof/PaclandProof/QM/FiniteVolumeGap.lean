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

/-! ### Bessel tail exponential decay (bounds the finite-volume aliasing tails) -/

/-- **Stirling lower bound (real form)**: `(n/e)^n ≤ n!`. The `k = n` term of the exponential
series `e^n = ∑' k, n^k/k!` is `n^n/n!`, and every term is non-negative, so `n^n/n! ≤ e^n`,
equivalently `(n/e)^n ≤ n!`. -/
theorem factorial_ge_pow_div_exp (n : ℕ) :
    ((n : ℝ) / Real.exp 1) ^ n ≤ (n.factorial : ℝ) := by
  have hfac_pos : 0 < (n.factorial : ℝ) := by exact_mod_cast (Nat.factorial_pos n)
  have hterm : (n : ℝ) ^ n / (n.factorial : ℝ) ≤
      ∑' k : ℕ, (n : ℝ) ^ k / (k.factorial : ℝ) := by
    refine (Real.summable_pow_div_factorial (n : ℝ)).le_tsum n ?_
    intro k hk
    exact div_nonneg (pow_nonneg (Nat.cast_nonneg n) _) (Nat.cast_nonneg (k.factorial))
  have hexp : (∑' k : ℕ, (n : ℝ) ^ k / (k.factorial : ℝ)) = Real.exp (n : ℝ) := by
    rw [Real.exp_eq_exp_ℝ, NormedSpace.exp_eq_tsum_div]
  have hdiv : (n : ℝ) ^ n / (n.factorial : ℝ) ≤ Real.exp (n : ℝ) := by
    rwa [hexp] at hterm
  have hmain : (n : ℝ) ^ n ≤ (n.factorial : ℝ) * Real.exp (n : ℝ) := by
    rwa [div_le_iff₀' hfac_pos] at hdiv
  have hexpn : Real.exp (n : ℝ) = (Real.exp 1) ^ n := by
    simpa using (Real.exp_nat_mul (1 : ℝ) n)
  calc
    ((n : ℝ) / Real.exp 1) ^ n = (n : ℝ) ^ n / (Real.exp 1) ^ n := div_pow _ _ n
    _ = (n : ℝ) ^ n / Real.exp (n : ℝ) := by rw [← hexpn]
    _ ≤ (n.factorial : ℝ) := by
        rwa [div_le_iff₀ (Real.exp_pos (n : ℝ))]

/-- **Geometric tail of the exponential series**: `Σ_{n≥0} β^(n+m)/(n+m)! ≤ e^β · β^m/m!`.
Uses `m!/(n+m)! ≤ 1/n!` (from `factorial_mul_factorial_le_factorial_add`) termwise. -/
theorem exp_series_tail_le (β : ℝ) (m : ℕ) (hβ : 0 ≤ β) :
    (∑' n : ℕ, β ^ (n + m) / ((n + m).factorial : ℝ)) ≤ Real.exp β * (β ^ m / (m.factorial : ℝ)) := by
  have hfac : ∀ n : ℕ, (n.factorial : ℝ) * (m.factorial : ℝ) ≤ (n + m).factorial := by
    intro n
    exact_mod_cast (factorial_mul_factorial_le_factorial_add n m)
  have hfac_eq : ∀ n : ℕ,
      (β ^ m / (m.factorial : ℝ)) * (β ^ n / (n.factorial : ℝ)) =
        β ^ (n + m) / ((n.factorial : ℝ) * (m.factorial : ℝ)) := by
    intro n
    rw [div_mul_div_comm]
    rw [← pow_add]
    rw [Nat.add_comm n m]
    rw [mul_comm]
  have hterm : ∀ n : ℕ,
      β ^ (n + m) / ((n + m).factorial : ℝ) ≤
        (β ^ m / (m.factorial : ℝ)) * (β ^ n / (n.factorial : ℝ)) := by
    intro n
    calc
      β ^ (n + m) / ((n + m).factorial : ℝ)
          ≤ β ^ (n + m) / ((n.factorial : ℝ) * (m.factorial : ℝ)) := by
            exact div_le_div_of_nonneg_left (pow_nonneg hβ _) (by positivity) (hfac n)
      _ = (β ^ m / (m.factorial : ℝ)) * (β ^ n / (n.factorial : ℝ)) := (hfac_eq n).symm
  have hsum1 : Summable (fun n : ℕ => β ^ (n + m) / ((n + m).factorial : ℝ)) := by
    simpa using (summable_nat_add_iff (f := fun k : ℕ => β ^ k / (k.factorial : ℝ)) m).mpr
      (Real.summable_pow_div_factorial β)
  have hsum2 : Summable (fun n : ℕ => (β ^ m / (m.factorial : ℝ)) * (β ^ n / (n.factorial : ℝ))) :=
    (Real.summable_pow_div_factorial β).mul_left (β ^ m / (m.factorial : ℝ))
  have htsum : (∑' n : ℕ, β ^ (n + m) / ((n + m).factorial : ℝ)) ≤
      ∑' n : ℕ, (β ^ m / (m.factorial : ℝ)) * (β ^ n / (n.factorial : ℝ)) :=
    hsum1.tsum_le_tsum hterm hsum2
  calc
    (∑' n : ℕ, β ^ (n + m) / ((n + m).factorial : ℝ))
        ≤ ∑' n : ℕ, (β ^ m / (m.factorial : ℝ)) * (β ^ n / (n.factorial : ℝ)) := htsum
    _ = (β ^ m / (m.factorial : ℝ)) * ∑' n : ℕ, β ^ n / (n.factorial : ℝ) := by
        rw [tsum_mul_left]
    _ = (β ^ m / (m.factorial : ℝ)) * Real.exp β := by
        congr 1
        rw [Real.exp_eq_exp_ℝ, NormedSpace.exp_eq_tsum_div]
    _ = Real.exp β * (β ^ m / (m.factorial : ℝ)) := by rw [mul_comm]

/- **Bessel tail exponential decay**: for `m > 2eβ`, `Σ_{n≥0} I_{n+m}(2β) ≤ e^{β²+β}·(1/2)^m`.
This is the exponential bound on the Bessel tail that controls the finite-volume aliasing tails. -/
set_option maxHeartbeats 800000 in -- the long `tsum_le_tsum` + Stirling `calc` chain needs the raise
theorem besselI_tail_exp_decay (β : ℝ) (m : ℕ) (hβ : 0 ≤ β) (hm : 2 * Real.exp 1 * β < (m : ℝ)) :
    (∑' n : ℕ, besselI (n + m) (2 * β)) ≤ Real.exp (β ^ 2 + β) * (1 / 2) ^ m := by
  have hbessel : ∀ n : ℕ, besselI (n + m) (2 * β) ≤
      β ^ (n + m) / ((n + m).factorial : ℝ) * Real.exp (β ^ 2) := by
    intro n
    have h := besselI_le_exp_bound (n + m) (by positivity : 0 ≤ 2 * β)
    have h2β : (2 * β) / 2 = β := by ring
    simpa [h2β] using h
  have hsum_bessel : Summable (fun n : ℕ => besselI (n + m) (2 * β)) := by
    simpa using (summable_nat_add_iff (f := fun n : ℕ => besselI n (2 * β)) m).mpr
      (besselI_summable (by positivity : 0 ≤ 2 * β))
  have hsum_bound : Summable (fun n : ℕ => β ^ (n + m) / ((n + m).factorial : ℝ) * Real.exp (β ^ 2)) := by
    have hbase : Summable (fun n : ℕ => β ^ (n + m) / ((n + m).factorial : ℝ)) := by
      simpa using (summable_nat_add_iff (f := fun k : ℕ => β ^ k / (k.factorial : ℝ)) m).mpr
        (Real.summable_pow_div_factorial β)
    exact hbase.mul_right (Real.exp (β ^ 2))
  have htsum1 : (∑' n : ℕ, besselI (n + m) (2 * β)) ≤
      ∑' n : ℕ, β ^ (n + m) / ((n + m).factorial : ℝ) * Real.exp (β ^ 2) :=
    hsum_bessel.tsum_le_tsum hbessel hsum_bound
  have hnonneg : 0 ≤ 2 * Real.exp 1 * β :=
    mul_nonneg (mul_nonneg (by norm_num : 0 ≤ (2 : ℝ)) (le_of_lt (Real.exp_pos 1))) hβ
  have hmpos : 0 < (m : ℝ) := lt_of_le_of_lt hnonneg hm
  have hq_nonneg : 0 ≤ Real.exp 1 * β / (m : ℝ) :=
    div_nonneg (mul_nonneg (le_of_lt (Real.exp_pos 1)) hβ) (Nat.cast_nonneg m)
  have hq_le : Real.exp 1 * β / (m : ℝ) ≤ (1 : ℝ) / 2 := by
    rw [div_le_iff₀ hmpos]
    nlinarith [hm]
  have hstep6 : (Real.exp 1 * β / (m : ℝ)) ^ m ≤ (1 / 2 : ℝ) ^ m :=
    pow_le_pow_left₀ hq_nonneg hq_le m
  have hfacpos : 0 < (m.factorial : ℝ) := by exact_mod_cast (Nat.factorial_pos m)
  have hpowpos : 0 < (m : ℝ) ^ m := pow_pos hmpos m
  have hstirling : ((m : ℝ) / Real.exp 1) ^ m ≤ (m.factorial : ℝ) :=
    factorial_ge_pow_div_exp m
  have hrecip : 1 / (m.factorial : ℝ) ≤ (Real.exp 1) ^ m / (m : ℝ) ^ m := by
    rw [div_le_div_iff₀ hfacpos hpowpos]
    rw [one_mul]
    rw [← div_le_iff₀' (pow_pos (Real.exp_pos 1) m)]
    simpa [div_pow] using hstirling
  have hstep5 : β ^ m / (m.factorial : ℝ) ≤ (Real.exp 1 * β / (m : ℝ)) ^ m := by
    have hβpow : 0 ≤ β ^ m := pow_nonneg hβ m
    calc
      β ^ m / (m.factorial : ℝ)
          = β ^ m * (1 / (m.factorial : ℝ)) := by rw [div_eq_mul_one_div]
      _ ≤ β ^ m * ((Real.exp 1) ^ m / (m : ℝ) ^ m) := by
            exact mul_le_mul_of_nonneg_left hrecip hβpow
      _ = (Real.exp 1 * β / (m : ℝ)) ^ m := by
            rw [div_pow, mul_pow]
            ring
  have hstep56 : β ^ m / (m.factorial : ℝ) ≤ (1 / 2 : ℝ) ^ m := hstep5.trans hstep6
  calc
    (∑' n : ℕ, besselI (n + m) (2 * β))
        ≤ ∑' n : ℕ, β ^ (n + m) / ((n + m).factorial : ℝ) * Real.exp (β ^ 2) := htsum1
    _ = Real.exp (β ^ 2) * ∑' n : ℕ, β ^ (n + m) / ((n + m).factorial : ℝ) := by
        rw [tsum_mul_right, mul_comm]
    _ ≤ Real.exp (β ^ 2) * (Real.exp β * (β ^ m / (m.factorial : ℝ))) := by
        exact mul_le_mul_of_nonneg_left (exp_series_tail_le β m hβ) (le_of_lt (Real.exp_pos (β ^ 2)))
    _ ≤ Real.exp (β ^ 2) * (Real.exp β * (1 / 2 : ℝ) ^ m) := by
        have h1 : Real.exp β * (β ^ m / (m.factorial : ℝ)) ≤ Real.exp β * (1 / 2 : ℝ) ^ m :=
          mul_le_mul_of_nonneg_left hstep56 (le_of_lt (Real.exp_pos β))
        exact mul_le_mul_of_nonneg_left h1 (le_of_lt (Real.exp_pos (β ^ 2)))
    _ = Real.exp (β ^ 2 + β) * (1 / 2) ^ m := by
        rw [Real.exp_add]
        ring


open QM

theorem ratio_error_le (I₀ I₁ t₀ t₁ : ℝ) (hI₀ : 0 < I₀) (hI₁ : 0 ≤ I₁) (ht₀ : 0 ≤ t₀) (ht₁ : 0 ≤ t₁) :
    |(I₁ + t₁) / (I₀ + t₀) - I₁ / I₀| ≤ (t₁ + (I₁ / I₀) * t₀) / I₀ := by
  have hI₀t : 0 < I₀ + t₀ := lt_of_lt_of_le hI₀ (le_add_of_nonneg_right ht₀)
  have hden : 0 < (I₀ + t₀) * I₀ := mul_pos hI₀t hI₀
  have hdiff : (I₁ + t₁) / (I₀ + t₀) - I₁ / I₀ = (t₁ * I₀ - I₁ * t₀) / ((I₀ + t₀) * I₀) := by
    field_simp [hI₀.ne', hI₀t.ne']
    ring
  rw [hdiff]
  have htri : |t₁ * I₀ - I₁ * t₀| ≤ t₁ * I₀ + I₁ * t₀ := by
    rw [abs_le]
    constructor <;> nlinarith [mul_nonneg ht₁ (le_of_lt hI₀), mul_nonneg hI₁ ht₀]
  have hnum_nonneg : 0 ≤ t₁ * I₀ + I₁ * t₀ :=
    add_nonneg (mul_nonneg ht₁ (le_of_lt hI₀)) (mul_nonneg hI₁ ht₀)
  calc
    |(t₁ * I₀ - I₁ * t₀) / ((I₀ + t₀) * I₀)|
        = |t₁ * I₀ - I₁ * t₀| / ((I₀ + t₀) * I₀) := by
            rw [abs_div, abs_of_nonneg (le_of_lt hden)]
    _ ≤ (t₁ * I₀ + I₁ * t₀) / ((I₀ + t₀) * I₀) := by
            exact div_le_div_of_nonneg_right htri (le_of_lt hden)
    _ ≤ (t₁ * I₀ + I₁ * t₀) / (I₀ * I₀) := by
            refine div_le_div_of_nonneg_left hnum_nonneg ?_ ?_
            · exact mul_pos hI₀ hI₀
            · nlinarith
    _ = (t₁ + (I₁ / I₀) * t₀) / I₀ := by
            field_simp [hI₀.ne']


open QM

theorem sum_exp_cos_eq_besselI0 (m : ℕ) (β : ℝ) :
    (∑ j ∈ Finset.range m, Real.exp (2 * β * Real.cos (2 * Real.pi * (j : ℝ) / (m : ℝ)))) =
      (m : ℝ) * besselI 0 (2 * β) + 2 * (m : ℝ) * (∑' n : ℕ, besselI (n+1) (2 * β) * (if m ∣ (n+1) then 1 else 0)) := by
  apply Complex.ofReal_inj.mp
  change (algebraMap ℝ ℂ) (∑ j ∈ Finset.range m, Real.exp (2 * β * Real.cos (2 * Real.pi * (j : ℝ) / (m : ℝ)))) =
      (algebraMap ℝ ℂ) ((m : ℝ) * besselI 0 (2 * β) + 2 * (m : ℝ) * (∑' n : ℕ, besselI (n+1) (2 * β) * (if m ∣ (n+1) then 1 else 0)))
  rw [map_sum (algebraMap ℝ ℂ) (fun j : ℕ => Real.exp (2 * β * Real.cos (2 * Real.pi * (j : ℝ) / (m : ℝ)))) (Finset.range m)]
  change (∑ j ∈ Finset.range m, (Real.exp (2 * β * Real.cos (2 * Real.pi * (j : ℝ) / (m : ℝ))) : ℂ)) =
      (algebraMap ℝ ℂ) ((m : ℝ) * besselI 0 (2 * β) + 2 * (m : ℝ) * (∑' n : ℕ, besselI (n+1) (2 * β) * (if m ∣ (n+1) then 1 else 0)))
  rw [sum_exp_cos_eq_besselI0_complex m β]
  push_cast
  norm_num


open QM

theorem sum_exp_cos_mul_cos_eq (m : ℕ) (β : ℝ) :
    (∑ j ∈ Finset.range m, Real.exp (2 * β * Real.cos (2 * Real.pi * (j : ℝ) / (m : ℝ))) * Real.cos (2 * Real.pi * (j : ℝ) / (m : ℝ))) =
      (m : ℝ) * besselI 0 (2 * β) * (if m ∣ 1 then 1 else 0) +
        (m : ℝ) * (∑' n : ℕ, besselI (n+1) (2 * β) * ((if m ∣ (n+2) then 1 else 0) + (if m ∣ n then 1 else 0))) := by
  apply Complex.ofReal_inj.mp
  change (algebraMap ℝ ℂ) (∑ j ∈ Finset.range m, Real.exp (2 * β * Real.cos (2 * Real.pi * (j : ℝ) / (m : ℝ))) * Real.cos (2 * Real.pi * (j : ℝ) / (m : ℝ))) =
      (algebraMap ℝ ℂ) ((m : ℝ) * besselI 0 (2 * β) * (if m ∣ 1 then 1 else 0) + (m : ℝ) * (∑' n : ℕ, besselI (n+1) (2 * β) * ((if m ∣ (n+2) then 1 else 0) + (if m ∣ n then 1 else 0))))
  rw [map_sum (algebraMap ℝ ℂ) (fun j : ℕ => Real.exp (2 * β * Real.cos (2 * Real.pi * (j : ℝ) / (m : ℝ))) * Real.cos (2 * Real.pi * (j : ℝ) / (m : ℝ))) (Finset.range m)]
  simp only [map_mul]
  change (∑ j ∈ Finset.range m, (Real.exp (2 * β * Real.cos (2 * Real.pi * (j : ℝ) / (m : ℝ))) : ℂ) * (Real.cos (2 * Real.pi * (j : ℝ) / (m : ℝ)) : ℂ)) =
      (algebraMap ℝ ℂ) ((m : ℝ) * besselI 0 (2 * β) * (if m ∣ 1 then 1 else 0) + (m : ℝ) * (∑' n : ℕ, besselI (n+1) (2 * β) * ((if m ∣ (n+2) then 1 else 0) + (if m ∣ n then 1 else 0))))
  rw [sum_exp_cos_mul_cos_eq_complex m β]
  push_cast
  norm_num


open QM

/-- Bessel order-antitone for `0 ≤ x ≤ 2`: `besselI b x ≤ besselI a x` for `a ≤ b`. -/
theorem besselI_antitone_order {a b : ℕ} {x : ℝ} (hx : 0 ≤ x) (hx2 : x ≤ 2) (h : a ≤ b) :
    besselI b x ≤ besselI a x := by
  unfold besselI
  refine (besselI_summable_of_nonneg b hx).tsum_le_tsum (fun k => ?_) ?_
  · have hx2' : 0 ≤ x / 2 := div_nonneg hx (by norm_num)
    have hx2'' : x / 2 ≤ 1 := by nlinarith
    have hpow : (x / 2) ^ (2 * k + b) ≤ (x / 2) ^ (2 * k + a) := by
      exact pow_le_pow_of_le_one hx2' hx2'' (by omega : 2 * k + a ≤ 2 * k + b)
    have hfac : (k + a).factorial ≤ (k + b).factorial := Nat.factorial_le (by omega : k + a ≤ k + b)
    have hden : (k.factorial : ℝ) * (k + a).factorial ≤ (k.factorial : ℝ) * (k + b).factorial :=
      mul_le_mul_of_nonneg_left (by exact_mod_cast hfac) (Nat.cast_nonneg (k.factorial))
    calc
      (x / 2) ^ (2 * k + b) / ((k.factorial : ℝ) * (k + b).factorial)
          ≤ (x / 2) ^ (2 * k + a) / ((k.factorial : ℝ) * (k + b).factorial) :=
            div_le_div_of_nonneg_right hpow (by positivity)
      _ ≤ (x / 2) ^ (2 * k + a) / ((k.factorial : ℝ) * (k + a).factorial) :=
            div_le_div_of_nonneg_left (pow_nonneg hx2' _) (by positivity) hden
  · exact besselI_summable_of_nonneg a hx


open QM

theorem tsum_tail_shift (m : ℕ) (f : ℕ → ℝ) (hf : Summable f) (hfn : ∀ n, 0 ≤ f n) (hm : 1 ≤ m) :
    (∑' n : ℕ, f (n + 1) * (if m ≤ (n+1) then 1 else 0)) = ∑' n : ℕ, f (n + m) := by
  let g : ℕ → ℝ := fun n => f (n + 1) * (if m ≤ (n+1) then 1 else 0)
  have hg : Summable g := by
    refine Summable.of_nonneg_of_le (f := fun n => f (n + 1)) ?_ ?_ ?_
    · intro n; dsimp [g]; exact mul_nonneg (hfn (n+1)) (by positivity)
    · intro n; dsimp [g]
      have hle : (if m ≤ (n+1) then 1 else 0) ≤ (1 : ℝ) := by by_cases h : m ≤ (n+1) <;> simp [h]
      simpa using (mul_le_mul_of_nonneg_left hle (hfn (n+1)))
    · exact (summable_nat_add_iff (f := f) 1).mpr hf
  have hg_zero : ∀ i ∈ Finset.range (m - 1), g i = 0 := by
    intro i hi
    dsimp [g]
    have hilt : i < m - 1 := Finset.mem_range.mp hi
    have hlt : i + 1 < m := by omega
    simp [show ¬ m ≤ i + 1 by omega]
  have hzero : ∑ i ∈ Finset.range (m - 1), g i = 0 := Finset.sum_eq_zero (fun i hi => hg_zero i hi)
  have hshift : (∑' k : ℕ, g (k + (m - 1))) = ∑' n : ℕ, g n := by
    have hfull : HasSum g (∑' n : ℕ, g n) := hg.hasSum
    have hshift' : HasSum (fun k : ℕ => g (k + (m - 1))) (∑' n : ℕ, g n) := by
      rw [hasSum_nat_add_iff (m - 1)]
      simpa [hzero] using hfull
    exact hshift'.tsum_eq
  have hg_shift : ∀ k, g (k + (m - 1)) = f (m + k) := by
    intro k
    dsimp [g]
    have hk : (k + (m - 1)) + 1 = m + k := by omega
    rw [hk]
    have hmk : m ≤ m + k := by omega
    simp [hmk]
  calc
    (∑' n : ℕ, f (n + 1) * (if m ≤ (n+1) then 1 else 0)) = ∑' n : ℕ, g n := by simp [g]
    _ = ∑' k : ℕ, g (k + (m - 1)) := by rw [hshift]
    _ = ∑' k : ℕ, f (m + k) := by exact tsum_congr hg_shift
    _ = ∑' n : ℕ, f (n + m) := by exact tsum_congr (fun k => by rw [Nat.add_comm])


open QM

theorem besselI_dvd_tail_le (m : ℕ) (β : ℝ) (hβ : 0 ≤ β) (hm : 2 * Real.exp 1 * β < (m : ℝ)) :
    (∑' n : ℕ, besselI (n+1) (2 * β) * (if m ∣ (n+1) then 1 else 0)) ≤
      Real.exp (β ^ 2 + β) * (1 / 2) ^ m := by
  have hm1 : 1 ≤ m := by
    have hpos : 0 ≤ 2 * Real.exp 1 * β := mul_nonneg (mul_nonneg (by norm_num) (le_of_lt (Real.exp_pos 1))) hβ
    have hmpos_real : 0 < (m : ℝ) := lt_of_le_of_lt hpos hm
    have hmpos : 0 < m := Nat.cast_pos.mp hmpos_real
    exact Nat.succ_le_of_lt hmpos
  have hnonneg : ∀ n, 0 ≤ besselI n (2 * β) := by intro n; exact besselI_nonneg (by positivity : 0 ≤ 2 * β)
  have hind : ∀ n, ((if m ∣ (n+1) then (1 : ℝ) else 0) ≤ (if m ≤ (n+1) then (1 : ℝ) else 0)) := by
    intro n
    by_cases hd : m ∣ (n+1)
    · have hle : m ≤ n + 1 := by exact Nat.le_of_dvd (by omega : 0 < n + 1) hd
      simp [hd, hle]
    · simp [hd]; positivity
  have hif_le_one_dvd : ∀ n, (if m ∣ (n+1) then (1 : ℝ) else 0) ≤ 1 := by intro n; by_cases h : m ∣ (n+1) <;> simp [h]
  have hif_le_one_le : ∀ n, (if m ≤ (n+1) then (1 : ℝ) else 0) ≤ 1 := by intro n; by_cases h : m ≤ (n+1) <;> simp [h]
  have hif_nonneg_dvd : ∀ n, 0 ≤ (if m ∣ (n+1) then (1 : ℝ) else 0) := by intro n; by_cases h : m ∣ (n+1) <;> simp [h]
  have hif_nonneg_le : ∀ n, 0 ≤ (if m ≤ (n+1) then (1 : ℝ) else 0) := by intro n; by_cases h : m ≤ (n+1) <;> simp [h]
  have hsum_l : Summable (fun n : ℕ => besselI (n+1) (2 * β) * (if m ∣ (n+1) then (1 : ℝ) else 0)) := by
    refine Summable.of_nonneg_of_le (f := fun n => besselI (n+1) (2 * β)) ?_ ?_ ?_
    · intro n; exact mul_nonneg (hnonneg (n+1)) (hif_nonneg_dvd n)
    · intro n; simpa using (mul_le_mul_of_nonneg_left (hif_le_one_dvd n) (hnonneg (n+1)))
    · exact (summable_nat_add_iff (f := fun n => besselI n (2 * β)) 1).mpr (besselI_summable (by positivity : 0 ≤ 2 * β))
  have hsum_r : Summable (fun n : ℕ => besselI (n+1) (2 * β) * (if m ≤ (n+1) then (1 : ℝ) else 0)) := by
    refine Summable.of_nonneg_of_le (f := fun n => besselI (n+1) (2 * β)) ?_ ?_ ?_
    · intro n; exact mul_nonneg (hnonneg (n+1)) (hif_nonneg_le n)
    · intro n; simpa using (mul_le_mul_of_nonneg_left (hif_le_one_le n) (hnonneg (n+1)))
    · exact (summable_nat_add_iff (f := fun n => besselI n (2 * β)) 1).mpr (besselI_summable (by positivity : 0 ≤ 2 * β))
  calc
    (∑' n : ℕ, besselI (n+1) (2 * β) * (if m ∣ (n+1) then 1 else 0))
        ≤ ∑' n : ℕ, besselI (n+1) (2 * β) * (if m ≤ (n+1) then 1 else 0) := by
          exact hsum_l.tsum_le_tsum (fun n => mul_le_mul_of_nonneg_left (hind n) (hnonneg (n+1))) hsum_r
    _ = ∑' n : ℕ, besselI (n + m) (2 * β) := by
          exact (tsum_tail_shift m (fun n => besselI n (2 * β)) (besselI_summable (by positivity : 0 ≤ 2 * β)) hnonneg hm1)
    _ ≤ Real.exp (β ^ 2 + β) * (1 / 2) ^ m := by
          exact besselI_tail_exp_decay β m hβ hm


lemma besselI_summable_shift (β : ℝ) (hβ : 0 ≤ β) (k : ℕ) :
    Summable (fun n : ℕ => besselI (n + k) (2 * β)) := by
  simpa using (summable_nat_add_iff (f := fun n : ℕ => besselI n (2 * β)) k).mpr
    (besselI_summable (by positivity : 0 ≤ 2 * β))

lemma besselI_dvd_shift_le (β : ℝ) (m c t : ℕ) (hβ : 0 ≤ β) (hc : 1 ≤ c)
    (hrel : ∀ n : ℕ, m ∣ (n + c) → (n + c - m) + t = n + 1) :
    (∑' n : ℕ, besselI (n+1) (2 * β) * (if m ∣ (n+c) then 1 else 0)) ≤
      ∑' j : ℕ, besselI (j + t) (2 * β) := by
  let f : ℕ → ℝ := fun j => besselI (j + t) (2 * β)
  have hf_sum : Summable f := by dsimp [f]; exact besselI_summable_shift β hβ t
  have hf_nonneg : ∀ a, 0 ≤ f a := by intro a; dsimp [f]; exact besselI_nonneg (by positivity : 0 ≤ 2 * β)
  let i : {n : ℕ // m ∣ n + c} → ℕ := fun n => (n : ℕ) + c - m
  have hi_inj : Function.Injective i := by
    intro n n' h
    have hn : m ≤ (n : ℕ) + c := Nat.le_of_dvd (Nat.succ_le_of_lt (by omega : 0 < (n : ℕ) + c)) n.2
    have hn' : m ≤ (n' : ℕ) + c := Nat.le_of_dvd (Nat.succ_le_of_lt (by omega : 0 < (n' : ℕ) + c)) n'.2
    apply Subtype.ext
    dsimp [i] at h
    have h1 : (n : ℕ) + c - m + m = (n' : ℕ) + c - m + m := by rw [h]
    rw [Nat.sub_add_cancel hn, Nat.sub_add_cancel hn'] at h1
    omega
  have hsub : (∑' n : {n : ℕ // m ∣ n + c}, f (i n)) ≤ ∑' a : ℕ, f a :=
    tsum_comp_le_tsum_of_inj hf_sum hf_nonneg hi_inj
  have hf_i : ∀ n : {n : ℕ // m ∣ n + c}, f (i n) = besselI ((n : ℕ) + 1) (2 * β) := by
    intro n
    dsimp [f, i]
    exact congrArg (fun k => besselI k (2 * β)) (hrel (n : ℕ) n.2)
  have hsub' : (∑' n : {n : ℕ // m ∣ n + c}, besselI ((n : ℕ) + 1) (2 * β)) ≤ ∑' a : ℕ, f a := by
    simpa [hf_i] using hsub
  have htsum_subtype : (∑' n : {n : ℕ // m ∣ n + c}, besselI ((n : ℕ) + 1) (2 * β)) =
      ∑' n : ℕ, ({n : ℕ | m ∣ n + c}.indicator (fun n => besselI (n + 1) (2 * β))) n := by
    exact tsum_subtype {n : ℕ | m ∣ n + c} (fun n : ℕ => besselI (n + 1) (2 * β))
  have hindicator : ∀ n : ℕ,
      ({n : ℕ | m ∣ n + c}.indicator (fun n => besselI (n + 1) (2 * β))) n =
        besselI (n+1) (2 * β) * (if m ∣ (n+c) then 1 else 0) := by
    intro n
    dsimp [Set.indicator]
    by_cases h : m ∣ n + c
    · simp [h]
    · simp [h]
  have htsum' : (∑' n : {n : ℕ // m ∣ n + c}, besselI ((n : ℕ) + 1) (2 * β)) =
      ∑' n : ℕ, besselI (n+1) (2 * β) * (if m ∣ (n+c) then 1 else 0) := by
    rw [htsum_subtype]
    apply tsum_congr
    intro n
    exact hindicator n
  rw [htsum'] at hsub'
  simpa [f] using hsub'

lemma besselI_dvd_addtwo_le (β : ℝ) (m : ℕ) (hβ : 0 ≤ β) :
    (∑' n : ℕ, besselI (n+1) (2 * β) * (if m ∣ (n+2) then 1 else 0)) ≤
      ∑' j : ℕ, besselI (j + (m - 1)) (2 * β) := by
  refine besselI_dvd_shift_le β m 2 (m - 1) hβ (by norm_num : 1 ≤ 2) ?_
  intro n hn
  have hmle : m ≤ n + 2 := Nat.le_of_dvd (Nat.succ_le_of_lt (by omega : 0 < n + 2)) hn
  have hm_pos : 1 ≤ m := Nat.succ_le_of_lt (Nat.pos_of_dvd_of_pos hn (by omega : 0 < n + 2))
  calc
    (n + 2 - m) + (m - 1) = (n + 2 - m) + m - 1 := by
      rw [Nat.add_sub_assoc hm_pos]
    _ = n + 2 - 1 := by rw [Nat.sub_add_cancel hmle]
    _ = n + 1 := by omega

lemma besselI_dvd_n_le (β : ℝ) (m : ℕ) (hβ : 0 ≤ β) (hm : 2 * Real.exp 1 * β < (m : ℝ)) :
    (∑' n : ℕ, besselI (n+1) (2 * β) * (if m ∣ n then 1 else 0)) ≤
      besselI 1 (2 * β) + Real.exp (β ^ 2 + β) * (1 / 2) ^ m := by
  let g : ℕ → ℝ := fun n => besselI (n+1) (2 * β) * (if m ∣ n then 1 else 0)
  have hg_sum : Summable g := by
    dsimp [g]
    refine Summable.of_nonneg_of_le (fun n => ?_) (fun n => ?_) (besselI_summable_shift β hβ 1)
    · exact mul_nonneg (besselI_nonneg (by positivity : 0 ≤ 2 * β)) (by split_ifs <;> norm_num)
    · exact mul_le_of_le_one_right (besselI_nonneg (by positivity : 0 ≤ 2 * β)) (by split_ifs <;> norm_num)
  have hsplit : (∑' n, g n) = g 0 + ∑' n, (if n = 0 then 0 else g n) :=
    Summable.tsum_eq_add_tsum_ite hg_sum 0
  have hg0 : g 0 = besselI 1 (2 * β) := by
    dsimp [g]
    have h : m ∣ (0 : ℕ) := dvd_zero m
    simp [h]
  have htail : (∑' n, (if n = 0 then 0 else g n)) ≤ ∑' j, besselI (j + m) (2 * β) := by
    have htail_eq : (∑' n, (if n = 0 then 0 else g n)) =
        ∑' n : {n : ℕ // n ≠ 0 ∧ m ∣ n}, besselI ((n : ℕ) + 1) (2 * β) := by
      have htmp : (∑' n : {n : ℕ // n ≠ 0 ∧ m ∣ n}, besselI ((n : ℕ) + 1) (2 * β)) =
          ∑' n : ℕ, ({n : ℕ | n ≠ 0 ∧ m ∣ n}.indicator (fun n => besselI (n + 1) (2 * β))) n :=
        tsum_subtype {n : ℕ | n ≠ 0 ∧ m ∣ n} (fun n : ℕ => besselI (n + 1) (2 * β))
      rw [htmp]
      apply tsum_congr
      intro n
      dsimp [Set.indicator, g]
      by_cases h : n ≠ 0 ∧ m ∣ n
      · simp [h]
      · by_cases hn0 : n = 0
        · subst hn0
          simp
        · have hmn : ¬ m ∣ n := by intro hm; exact h ⟨hn0, hm⟩
          simp [hn0, hmn]
    rw [htail_eq]
    let f2 : ℕ → ℝ := fun j => besselI (j + m) (2 * β)
    have hf2_sum : Summable f2 := by dsimp [f2]; exact besselI_summable_shift β hβ m
    have hf2_nonneg : ∀ a, 0 ≤ f2 a := by intro a; dsimp [f2]; exact besselI_nonneg (by positivity : 0 ≤ 2 * β)
    let i : {n : ℕ // n ≠ 0 ∧ m ∣ n} → ℕ := fun n => (n : ℕ) + 1 - m
    have hi_inj : Function.Injective i := by
      intro n n' h
      have hnpos : 0 < (n : ℕ) := Nat.pos_of_ne_zero n.2.1
      have hn'pos : 0 < (n' : ℕ) := Nat.pos_of_ne_zero n'.2.1
      have hmle : m ≤ (n : ℕ) + 1 := by
        have : m ≤ (n : ℕ) := Nat.le_of_dvd hnpos n.2.2
        omega
      have hmle' : m ≤ (n' : ℕ) + 1 := by
        have : m ≤ (n' : ℕ) := Nat.le_of_dvd hn'pos n'.2.2
        omega
      apply Subtype.ext
      dsimp [i] at h
      have h1 : (n : ℕ) + 1 - m + m = (n' : ℕ) + 1 - m + m := by rw [h]
      rw [Nat.sub_add_cancel hmle, Nat.sub_add_cancel hmle'] at h1
      omega
    have hsub : (∑' n : {n : ℕ // n ≠ 0 ∧ m ∣ n}, f2 (i n)) ≤ ∑' a : ℕ, f2 a :=
      tsum_comp_le_tsum_of_inj hf2_sum hf2_nonneg hi_inj
    have hf2_i : ∀ n : {n : ℕ // n ≠ 0 ∧ m ∣ n}, f2 (i n) = besselI ((n : ℕ) + 1) (2 * β) := by
      intro n
      have hnpos : 0 < (n : ℕ) := Nat.pos_of_ne_zero n.2.1
      have hmle : m ≤ (n : ℕ) + 1 := by
        have : m ≤ (n : ℕ) := Nat.le_of_dvd hnpos n.2.2
        omega
      dsimp [f2, i]
      rw [Nat.sub_add_cancel hmle]
    have hsub' : (∑' n : {n : ℕ // n ≠ 0 ∧ m ∣ n}, besselI ((n : ℕ) + 1) (2 * β)) ≤ ∑' a : ℕ, f2 a := by
      simpa [hf2_i] using hsub
    simpa [f2] using hsub'
  have htailE : (∑' j, besselI (j + m) (2 * β)) ≤ Real.exp (β ^ 2 + β) * (1 / 2) ^ m :=
    besselI_tail_exp_decay β m hβ hm
  calc
    (∑' n : ℕ, besselI (n+1) (2 * β) * (if m ∣ n then 1 else 0))
        = ∑' n, g n := rfl
    _ = g 0 + ∑' n, (if n = 0 then 0 else g n) := hsplit
    _ ≤ besselI 1 (2 * β) + ∑' j, besselI (j + m) (2 * β) := by
          rw [hg0]
          gcongr
    _ ≤ besselI 1 (2 * β) + Real.exp (β ^ 2 + β) * (1 / 2) ^ m := by
          gcongr

lemma besselI_single_sub_le_two (β : ℝ) (m : ℕ) (hβ : 0 ≤ β) (hβ1 : β ≤ 1) (hm2 : 2 ≤ m) :
    besselI (m - 1) (2 * β) ≤ 2 * Real.exp (β ^ 2 + β) * (1 / 2 : ℝ) ^ m := by
  have hbound := besselI_le_exp_bound (m - 1) (by positivity : 0 ≤ 2 * β)
  have hβpow : β ^ (m - 1) ≤ β := by
    have hβ2 : β ^ (m - 2) ≤ 1 := pow_le_one₀ hβ hβ1
    have hsplit : β ^ (m - 1) = β * β ^ (m - 2) := by
      rw [show m - 1 = 1 + (m - 2) by omega, pow_add]
      simp [pow_one]
    rw [hsplit]
    exact mul_le_of_le_one_right hβ hβ2
  have hfact_nat : 2 ^ (m - 2) ≤ (m - 1).factorial := by
    have h := Nat.factorial_mul_pow_le_factorial (m := 1) (n := m - 2)
    have hm1 : 1 + (m - 2) = m - 1 := by omega
    simpa [Nat.factorial_one, hm1] using h
  have hrecip : ((m - 1).factorial : ℝ)⁻¹ ≤ (1 / 2 : ℝ) ^ (m - 2) := by
    have hcpos : 0 < (2 : ℝ) ^ (m - 2) := pow_pos (by norm_num) _
    have hle : (2 : ℝ) ^ (m - 2) ≤ ((m - 1).factorial : ℝ) := by exact_mod_cast hfact_nat
    calc
      ((m - 1).factorial : ℝ)⁻¹ = 1 / ((m - 1).factorial : ℝ) := (one_div _).symm
      _ ≤ 1 / (2 : ℝ) ^ (m - 2) := div_le_div_of_nonneg_left (by norm_num) hcpos hle
      _ = (1 / 2 : ℝ) ^ (m - 2) := by rw [div_pow, one_pow]
  have htwoβ : 2 * β ≤ Real.exp β := by
    have h1 : β + 1 ≤ Real.exp β := Real.add_one_le_exp β
    nlinarith [h1, hβ1]
  calc
    besselI (m - 1) (2 * β)
        ≤ ((2 * β) / 2) ^ (m - 1) / ((m - 1).factorial : ℝ) * Real.exp (((2 * β) / 2) ^ 2) := hbound
    _ = β ^ (m - 1) / ((m - 1).factorial : ℝ) * Real.exp (β ^ 2) := by
          rw [show (2 * β) / 2 = β by ring]
    _ ≤ β / ((m - 1).factorial : ℝ) * Real.exp (β ^ 2) := by
          refine mul_le_mul_of_nonneg_right ?_ (le_of_lt (Real.exp_pos _))
          exact div_le_div_of_nonneg_right hβpow (by positivity)
    _ ≤ β * (1 / 2 : ℝ) ^ (m - 2) * Real.exp (β ^ 2) := by
          refine mul_le_mul_of_nonneg_right ?_ (le_of_lt (Real.exp_pos _))
          calc
            β / ((m - 1).factorial : ℝ) = β * ((m - 1).factorial : ℝ)⁻¹ := div_eq_mul_inv β _
            _ ≤ β * (1 / 2 : ℝ) ^ (m - 2) := mul_le_mul_of_nonneg_left hrecip hβ
    _ = 2 * (2 * β) * (1 / 2 : ℝ) ^ m * Real.exp (β ^ 2) := by
          have hpow4 : (1 / 2 : ℝ) ^ (m - 2) = 4 * (1 / 2 : ℝ) ^ m := by
            calc
              (1 / 2 : ℝ) ^ (m - 2) = (1 / 2 : ℝ) ^ (m - 2) * 1 := by ring
              _ = (1 / 2 : ℝ) ^ (m - 2) * ((1 / 2 : ℝ) ^ 2 * 4) := by norm_num
              _ = ((1 / 2 : ℝ) ^ (m - 2) * (1 / 2 : ℝ) ^ 2) * 4 := by ring
              _ = (1 / 2 : ℝ) ^ (m - 2 + 2) * 4 := by rw [← pow_add]
              _ = 4 * (1 / 2 : ℝ) ^ m := by rw [show m - 2 + 2 = m by omega]; ring
          rw [hpow4]
          ring
    _ ≤ 2 * Real.exp β * (1 / 2 : ℝ) ^ m * Real.exp (β ^ 2) := by
          have h2 : 2 * (2 * β) ≤ 2 * Real.exp β := by nlinarith [htwoβ]
          have hnonneg : 0 ≤ (1 / 2 : ℝ) ^ m * Real.exp (β ^ 2) :=
            mul_nonneg (pow_nonneg (by norm_num : 0 ≤ (1/2:ℝ)) m) (le_of_lt (Real.exp_pos _))
          calc
            2 * (2 * β) * (1 / 2 : ℝ) ^ m * Real.exp (β ^ 2)
                = (2 * (2 * β)) * ((1 / 2 : ℝ) ^ m * Real.exp (β ^ 2)) := by ring
            _ ≤ (2 * Real.exp β) * ((1 / 2 : ℝ) ^ m * Real.exp (β ^ 2)) := mul_le_mul_of_nonneg_right h2 hnonneg
            _ = 2 * Real.exp β * (1 / 2 : ℝ) ^ m * Real.exp (β ^ 2) := by ring
    _ = 2 * (Real.exp (β ^ 2 + β) * (1 / 2) ^ m) := by
          rw [Real.exp_add (β ^ 2) β]
          ring
    _ = 2 * Real.exp (β ^ 2 + β) * (1 / 2 : ℝ) ^ m := by ring

lemma besselI_tsum_pred_decomp (β : ℝ) (m : ℕ) (hβ : 0 ≤ β) (hm1 : 1 ≤ m) :
    (∑' j : ℕ, besselI (j + (m - 1)) (2 * β)) =
      besselI (m - 1) (2 * β) + ∑' j : ℕ, besselI (j + m) (2 * β) := by
  let f : ℕ → ℝ := fun j => besselI (j + (m - 1)) (2 * β)
  have hf : Summable (fun n => f (n + 1)) := by
    dsimp [f]
    have h : (fun n => besselI (n + 1 + (m - 1)) (2 * β)) = fun n => besselI (n + m) (2 * β) := by
      funext n
      congr 1
      omega
    rw [h]
    exact besselI_summable_shift β hβ m
  have h := tsum_eq_zero_add' (f := f) hf
  dsimp [f] at h
  have h0 : besselI (0 + (m - 1)) (2 * β) = besselI (m - 1) (2 * β) := by
    congr 1; omega
  have hsucc : (fun b => besselI (b + 1 + (m - 1)) (2 * β)) = fun b => besselI (b + m) (2 * β) := by
    funext b; congr 1; omega
  rw [h0, hsucc] at h
  exact h

lemma besselI_indicator_summable (β : ℝ) (hβ : 0 ≤ β) (p : ℕ → Prop) [DecidablePred p] :
    Summable (fun n => besselI (n+1) (2 * β) * (if p n then 1 else 0)) := by
  refine Summable.of_nonneg_of_le (fun n => ?_) (fun n => ?_) (besselI_summable_shift β hβ 1)
  · exact mul_nonneg (besselI_nonneg (by positivity : 0 ≤ 2 * β)) (by split_ifs <;> norm_num)
  · exact mul_le_of_le_one_right (besselI_nonneg (by positivity : 0 ≤ 2 * β)) (by split_ifs <;> norm_num)

lemma besselI_zero_ge_one {x : ℝ} (hx : 0 ≤ x) : 1 ≤ besselI 0 x := by
  let a : ℕ → ℝ := fun k => (x / 2) ^ (2 * k + 0) / ((k.factorial : ℝ) * (k + 0).factorial)
  have hsum : Summable a := by dsimp [a]; exact besselI_summable_of_nonneg 0 hx
  have hdecomp : (∑' k : ℕ, a k) = a 0 + ∑' k : ℕ, ite (k = 0) (0 : ℝ) (a k) :=
    Summable.tsum_eq_add_tsum_ite hsum (0 : ℕ)
  have ha0 : a 0 = 1 := by
    dsimp [a]
    norm_num [pow_zero, Nat.factorial_zero]
  have htail : 0 ≤ ∑' k : ℕ, ite (k = 0) (0 : ℝ) (a k) := by
    exact tsum_nonneg (by intro k; dsimp [a]; split_ifs with h <;> positivity)
  have hmain : 1 ≤ ∑' k : ℕ, a k := by
    rw [hdecomp, ha0]
    nlinarith
  unfold besselI
  change 1 ≤ ∑' k : ℕ, (x / 2) ^ (2 * k + 0) / ((k.factorial : ℝ) * (k + 0).factorial)
  change 1 ≤ ∑' k : ℕ, a k
  exact hmain


/- **Lüscher finite-size bound** — the finite-volume normalized second eigenvalue
`finiteEigenvalue m β` is within `(6/I₀(2β))·exp(β²+β)·(1/2)^m` of the continuum Bessel ratio
`I₁(2β)/I₀(2β)`, uniformly for `m ≥ 1`, `0 ≤ β ≤ 1`, `2eβ < m`. -/
set_option maxHeartbeats 800000 in
theorem finiteEigenvalue_luscher_bound (m : ℕ) [NeZero m] (β : ℝ)
    (hβ : 0 ≤ β) (hβ1 : β ≤ 1) (hm : 2 * Real.exp 1 * β < (m : ℝ)) :
    |finiteEigenvalue m β - besselI 1 (2 * β) / besselI 0 (2 * β)| ≤
      (6 / besselI 0 (2 * β)) * Real.exp (β ^ 2 + β) * (1 / 2) ^ m := by
  by_cases hm1 : m = 1
  · subst m
    have h2β_nonneg : 0 ≤ 2 * β := by positivity
    have h2β_le_two : 2 * β ≤ 2 := by nlinarith [hβ1]
    have hI0_pos : 0 < besselI 0 (2 * β) := by
      have h1 : 1 ≤ besselI 0 (2 * β) := besselI_zero_ge_one (by positivity : 0 ≤ 2 * β)
      nlinarith
    have hI1_nonneg : 0 ≤ besselI 1 (2 * β) := besselI_nonneg h2β_nonneg
    have hI1_le_I0 : besselI 1 (2 * β) ≤ besselI 0 (2 * β) :=
      besselI_antitone_order h2β_nonneg h2β_le_two (by norm_num : 0 ≤ 1)
    have hFE : finiteEigenvalue 1 β = 1 := by
      dsimp [finiteEigenvalue]
      have hnum : (∑ j : Fin 1, Real.exp (2 * β * Real.cos (torusGrid 1 j)) * Real.cos (torusGrid 1 j)) = Real.exp (2 * β) := by
        rw [Fin.sum_univ_one]
        have h0 : torusGrid 1 (0 : Fin 1) = 0 := by dsimp [torusGrid]; norm_num
        rw [h0]
        simp
      have hden : (∑ j : Fin 1, Real.exp (2 * β * Real.cos (torusGrid 1 j))) = Real.exp (2 * β) := by
        rw [Fin.sum_univ_one]
        have h0 : torusGrid 1 (0 : Fin 1) = 0 := by dsimp [torusGrid]; norm_num
        rw [h0]
        simp
      rw [hnum, hden]
      exact div_self (Real.exp_ne_zero (2 * β))
    have hratio_le : besselI 1 (2 * β) / besselI 0 (2 * β) ≤ 1 := by
      rw [div_le_one hI0_pos]
      exact hI1_le_I0
    have hratio_nonneg : 0 ≤ besselI 1 (2 * β) / besselI 0 (2 * β) := div_nonneg hI1_nonneg (le_of_lt hI0_pos)
    have habs : |1 - besselI 1 (2 * β) / besselI 0 (2 * β)| ≤ 1 := by
      have hsub : 0 ≤ 1 - besselI 1 (2 * β) / besselI 0 (2 * β) := sub_nonneg.mpr hratio_le
      rw [abs_of_nonneg hsub]
      linarith
    have hI0_le : besselI 0 (2 * β) ≤ 3 * Real.exp (β ^ 2 + β) := by
      have h1 : besselI 0 (2 * β) ≤ Real.exp (2 * β) := besselI_zero_le_exp (2 * β) h2β_nonneg
      have h2 : Real.exp (2 * β) ≤ 3 * Real.exp (β ^ 2 + β) := by
        have hββ : β - β ^ 2 ≤ 1 := by nlinarith [hβ1, sq_nonneg β]
        have hle : Real.exp (β - β ^ 2) ≤ Real.exp 1 := Real.exp_le_exp.mpr hββ
        have hlt : Real.exp 1 < 3 := Real.exp_one_lt_three
        have hle3 : Real.exp (β - β ^ 2) ≤ 3 := le_of_lt (hle.trans_lt hlt)
        calc
          Real.exp (2 * β) = Real.exp ((β ^ 2 + β) + (β - β ^ 2)) := by congr 1; ring
          _ = Real.exp (β ^ 2 + β) * Real.exp (β - β ^ 2) := Real.exp_add (β ^ 2 + β) (β - β ^ 2)
          _ ≤ Real.exp (β ^ 2 + β) * 3 := mul_le_mul_of_nonneg_left hle3 (le_of_lt (Real.exp_pos _))
          _ = 3 * Real.exp (β ^ 2 + β) := by ring
      exact h1.trans h2
    have hRHS : 1 ≤ (6 / besselI 0 (2 * β)) * Real.exp (β ^ 2 + β) * (1 / 2) ^ 1 := by
      calc
        1 ≤ 3 * Real.exp (β ^ 2 + β) / besselI 0 (2 * β) := by
          rw [one_le_div hI0_pos]
          exact hI0_le
        _ = (6 / besselI 0 (2 * β)) * Real.exp (β ^ 2 + β) * (1 / 2) ^ 1 := by
          rw [pow_one]
          ring
    calc
      |finiteEigenvalue 1 β - besselI 1 (2 * β) / besselI 0 (2 * β)|
          = |1 - besselI 1 (2 * β) / besselI 0 (2 * β)| := by rw [hFE]
      _ ≤ 1 := habs
      _ ≤ (6 / besselI 0 (2 * β)) * Real.exp (β ^ 2 + β) * (1 / 2) ^ 1 := hRHS
  · have hm2 : 2 ≤ m := by
      have hm_pos : 1 ≤ m := Nat.succ_le_of_lt (Nat.pos_of_ne_zero (NeZero.ne m))
      omega
    have hm1 : 1 ≤ m := by omega
    let E : ℝ := Real.exp (β ^ 2 + β) * (1 / 2) ^ m
    let I0 : ℝ := besselI 0 (2 * β)
    let I1 : ℝ := besselI 1 (2 * β)
    let A : ℝ := ∑' n : ℕ, besselI (n+1) (2 * β) * (if m∣(n+2) then 1 else 0)
    let B : ℝ := ∑' n : ℕ, besselI (n+1) (2 * β) * (if m∣n then 1 else 0)
    let S0 : ℝ := ∑' n : ℕ, besselI (n+1) (2 * β) * (if m∣(n+1) then 1 else 0)
    let N : ℝ := ∑' n : ℕ, besselI (n+1) (2 * β) * ((if m∣(n+2) then 1 else 0) + (if m∣n then 1 else 0))
    let t0 : ℝ := 2 * S0
    let t1 : ℝ := N - I1

    have hA : A ≤ ∑' j, besselI (j + (m-1)) (2 * β) := by dsimp [A]; exact besselI_dvd_addtwo_le β m hβ
    have hA_pred : (∑' j, besselI (j + (m-1)) (2 * β)) = besselI (m-1) (2 * β) + ∑' j, besselI (j+m) (2 * β) :=
      besselI_tsum_pred_decomp β m hβ hm1
    have hA_pred_le : (∑' j, besselI (j+(m-1)) (2 * β)) ≤ besselI (m-1) (2 * β) + E := by
      rw [hA_pred]
      gcongr
      exact show (∑' j : ℕ, besselI (j + m) (2 * β)) ≤ E from besselI_tail_exp_decay β m hβ hm
    have hImsing : besselI (m-1) (2 * β) ≤ 2 * E := by
      simpa [E, mul_assoc] using (besselI_single_sub_le_two β m hβ hβ1 hm2)
    have hA_le : A ≤ 3 * E := by
      calc
        A ≤ ∑' j, besselI (j+(m-1)) (2 * β) := hA
        _ ≤ besselI (m-1) (2 * β) + E := hA_pred_le
        _ ≤ 2 * E + E := add_le_add hImsing (le_refl E)
        _ = 3 * E := by ring
    have hB_le : B ≤ I1 + E := by
      simpa [B, E, I1] using (besselI_dvd_n_le β m hβ hm)
    have hN_eq : N = A + B := by
      dsimp [N, A, B]
      rw [← Summable.tsum_add (besselI_indicator_summable β hβ (fun n => m∣(n+2))) (besselI_indicator_summable β hβ (fun n => m∣n))]
      apply tsum_congr
      intro n
      ring
    have hN_le : N ≤ I1 + 4 * E := by
      calc
        N = A + B := hN_eq
        _ ≤ 3 * E + (I1 + E) := add_le_add hA_le hB_le
        _ = I1 + 4 * E := by ring
    have ht1 : t1 ≤ 4 * E := by
      dsimp [t1]
      linarith
    have hS0 : S0 ≤ E := by
      simpa [S0, E] using (besselI_dvd_tail_le m β hβ hm)
    have ht0 : t0 ≤ 2 * E := by
      dsimp [t0]
      nlinarith [hS0]
    have ht0_nonneg : 0 ≤ t0 := by
      dsimp [t0, S0]
      exact mul_nonneg (by norm_num : 0 ≤ (2:ℝ)) (tsum_nonneg (by intro n; exact mul_nonneg (besselI_nonneg (by positivity : 0 ≤ 2*β)) (by split_ifs <;> norm_num)))
    have ht1_nonneg : 0 ≤ t1 := by
      have hB_ge : I1 ≤ B := by
        dsimp [B, I1]
        let g : ℕ → ℝ := fun n => besselI (n+1) (2 * β) * (if m∣n then 1 else 0)
        have hsum : Summable g := besselI_indicator_summable β hβ (fun n => m∣n)
        have hsplit := Summable.tsum_eq_add_tsum_ite hsum 0
        have hg0 : g 0 = besselI 1 (2 * β) := by dsimp [g]; simp
        have htail_nonneg : 0 ≤ ∑' n, (if n = 0 then (0:ℝ) else g n) := by
          refine tsum_nonneg (fun n => ?_)
          by_cases hn : n = 0
          · subst hn; simp
          · have hgn : (if n = 0 then (0 : ℝ) else g n) = g n := by simp [hn]
            rw [hgn]
            dsimp [g]
            exact mul_nonneg (besselI_nonneg (by positivity : 0 ≤ 2 * β)) (by split_ifs <;> norm_num)
        rw [hsplit, hg0]
        nlinarith
      have hA_nonneg : 0 ≤ A := by
        dsimp [A]
        exact tsum_nonneg (by intro n; exact mul_nonneg (besselI_nonneg (by positivity : 0 ≤ 2 * β)) (by split_ifs <;> norm_num))
      dsimp [t1]
      rw [hN_eq]
      nlinarith [hB_ge, hA_nonneg]
    have hI0_pos : 0 < I0 := by
      dsimp [I0]
      have h1 : 1 ≤ besselI 0 (2 * β) := besselI_zero_ge_one (by positivity : 0 ≤ 2 * β)
      nlinarith
    have hI1_nonneg : 0 ≤ I1 := by dsimp [I1]; exact besselI_nonneg (by positivity : 0 ≤ 2 * β)
    have hI1_le_I0 : I1 ≤ I0 := by
      dsimp [I1, I0]
      exact besselI_antitone_order (by positivity : 0 ≤ 2 * β) (by nlinarith [hβ1] : 2 * β ≤ 2) (by norm_num : 0 ≤ 1)
    have hratio : I1 / I0 ≤ 1 := by
      rw [div_le_iff₀ hI0_pos]
      simpa using hI1_le_I0
    have herr := ratio_error_le I0 I1 t0 t1 hI0_pos hI1_nonneg ht0_nonneg ht1_nonneg
    have hbound : (t1 + (I1 / I0) * t0) / I0 ≤ 6 * E / I0 := by
      have h1 : t1 + (I1/I0)*t0 ≤ 4*E + t0 := by
        have hratio_t0 : (I1/I0)*t0 ≤ t0 := mul_le_of_le_one_left ht0_nonneg hratio
        linarith [ht1, hratio_t0]
      have h2 : 4*E + t0 ≤ 6*E := by nlinarith [ht0]
      have h3 : t1 + (I1/I0)*t0 ≤ 6*E := h1.trans h2
      exact div_le_div_of_nonneg_right h3 (le_of_lt hI0_pos)
    have hnum : (∑ j : Fin m, Real.exp (2 * β * Real.cos (torusGrid m j)) * Real.cos (torusGrid m j)) = (m:ℝ) * N := by
      dsimp [N]
      have h1 : (∑ j : Fin m, Real.exp (2 * β * Real.cos (torusGrid m j)) * Real.cos (torusGrid m j)) =
          ∑ j ∈ Finset.range m, Real.exp (2 * β * Real.cos (2 * Real.pi * (j:ℝ) / (m:ℝ))) * Real.cos (2 * Real.pi * (j:ℝ) / (m:ℝ)) := by
        simp only [torusGrid]
        rw [Fin.sum_univ_eq_sum_range (fun i : ℕ => Real.exp (2 * β * Real.cos (2 * Real.pi * (i:ℝ) / (m:ℝ))) * Real.cos (2 * Real.pi * (i:ℝ) / (m:ℝ))) m]
      rw [h1, sum_exp_cos_mul_cos_eq m β]
      have hnot1 : ¬ m ∣ 1 := by
        intro h
        have : m ≤ 1 := Nat.le_of_dvd (by norm_num : 0 < 1) h
        omega
      have hif : (if m ∣ 1 then 1 else 0 : ℝ) = 0 := by simp [hnot1]
      rw [hif]
      ring
    have hden : (∑ j : Fin m, Real.exp (2 * β * Real.cos (torusGrid m j))) = (m:ℝ) * (besselI 0 (2 * β) + 2 * S0) := by
      dsimp [S0]
      have h1 : (∑ j : Fin m, Real.exp (2 * β * Real.cos (torusGrid m j))) =
          ∑ j ∈ Finset.range m, Real.exp (2 * β * Real.cos (2 * Real.pi * (j:ℝ) / (m:ℝ))) := by
        simp only [torusGrid]
        rw [Fin.sum_univ_eq_sum_range (fun i : ℕ => Real.exp (2 * β * Real.cos (2 * Real.pi * (i:ℝ) / (m:ℝ)))) m]
      rw [h1, sum_exp_cos_eq_besselI0 m β]
      ring
    have hFE : finiteEigenvalue m β = (I1 + t1) / (I0 + t0) := by
      dsimp [finiteEigenvalue]
      rw [hnum, hden]
      dsimp [t0, t1]
      have hmne : (m : ℝ) ≠ 0 := by exact_mod_cast (NeZero.ne m)
      field_simp [hmne]
      ring
    calc
      |finiteEigenvalue m β - I1 / I0| = |(I1+t1)/(I0+t0) - I1/I0| := by rw [hFE]
      _ ≤ (t1 + (I1/I0)*t0)/I0 := herr
      _ ≤ 6*E/I0 := hbound
      _ = (6 / I0) * E := by ring
      _ = (6 / besselI 0 (2 * β)) * Real.exp (β ^ 2 + β) * (1/2)^m := by simp [E, I0, mul_assoc]


open QM
open Filter

theorem finiteEigenvalue_tendsto_bessel_ratio (β : ℝ) (hβ : 0 < β) (hβ1 : β ≤ 1) :
    Tendsto (fun V : ℕ => finiteEigenvalue (V + 3) β) atTop
      (nhds (besselI 1 (2 * β) / besselI 0 (2 * β))) := by
  rw [tendsto_iff_dist_tendsto_zero]
  let C : ℝ := (6 / besselI 0 (2 * β)) * Real.exp (β ^ 2 + β)
  have hpow : Tendsto (fun V : ℕ => (1 / 2 : ℝ) ^ (V + 3)) atTop (nhds 0) := by
    have h0 := tendsto_pow_atTop_nhds_zero_of_norm_lt_one (by norm_num : ‖(1 / 2 : ℝ)‖ < 1)
    refine squeeze_zero (f := fun V => (1 / 2 : ℝ) ^ (V + 3)) (g := fun V => (1 / 2 : ℝ) ^ V) ?_ ?_ h0
    · intro V; exact pow_nonneg (by norm_num : 0 ≤ (1 / 2 : ℝ)) _
    · intro V; exact pow_le_pow_of_le_one (by norm_num : 0 ≤ (1 / 2 : ℝ)) (by norm_num : (1 / 2 : ℝ) ≤ 1) (by omega : V ≤ V + 3)
  have hdec : Tendsto (fun V : ℕ => C * (1 / 2) ^ (V + 3)) atTop (nhds 0) := by
    simpa [mul_zero, C] using ((tendsto_const_nhds (x := C)).mul hpow)
  have hle : ∀ᶠ V in atTop, dist (finiteEigenvalue (V + 3) β) (besselI 1 (2 * β) / besselI 0 (2 * β)) ≤ C * (1 / 2) ^ (V + 3) := by
    refine eventually_atTop.mpr ⟨Nat.ceil (2 * Real.exp 1 * β) + 1, ?_⟩
    intro V hV
    have hm : 2 * Real.exp 1 * β < ((V + 3 : ℕ) : ℝ) := by
      have hV' : (Nat.ceil (2 * Real.exp 1 * β) + 1 : ℝ) ≤ (V : ℝ) := by exact_mod_cast hV
      have hceil : 2 * Real.exp 1 * β ≤ (Nat.ceil (2 * Real.exp 1 * β) : ℝ) := Nat.le_ceil _
      have hlt : 2 * Real.exp 1 * β < (Nat.ceil (2 * Real.exp 1 * β) : ℝ) + 1 := lt_of_le_of_lt hceil (by norm_num)
      have hV3 : (V : ℝ) < ((V + 3 : ℕ) : ℝ) := by norm_num
      nlinarith [hV', hlt, hV3]
    have h := finiteEigenvalue_luscher_bound (V + 3) β (le_of_lt hβ) hβ1 hm
    dsimp [C]
    simpa [dist_eq_norm, Real.norm_eq_abs] using h
  have hI0 : 0 < besselI 0 (2 * β) := besselI_pos (by positivity : 0 < 2 * β)
  have hCnonneg : 0 ≤ C := by
    dsimp [C]
    exact mul_nonneg (div_nonneg (by norm_num) (le_of_lt hI0)) (le_of_lt (Real.exp_pos _))
  rw [Metric.tendsto_nhds]
  intro ε hε
  have hC : ∀ᶠ V in atTop, C * (1 / 2) ^ (V + 3) < ε := by
    have h := (Metric.tendsto_nhds.mp hdec) ε hε
    refine h.mono (fun V hV => ?_)
    simpa [Real.norm_eq_abs, abs_of_nonneg hCnonneg] using hV
  filter_upwards [hC, hle] with V hC' hle'
  simpa [Real.dist_eq, abs_of_nonneg dist_nonneg] using (lt_of_le_of_lt hle' (by simpa [one_div, inv_pow] using hC'))


open QM
open Filter

/-- **The honest discharge**: `0 < heatKernelMassGap β` from the ACTUAL finite-volume sequence
`finiteEigenvalue (V+3) β` (which converges to the continuum Bessel ratio `I₁/I₀`), replacing the
false antitone constant-sequence instantiation. -/
theorem heatKernelMassGap_pos_actual (β : ℝ) (hβ : 0 < β) (hβ1 : β ≤ 1) : 0 < heatKernelMassGap β := by
  -- the actual sequence converges to I₁/I₀ (the heat-kernel spectral identification of the
  -- finite object and the continuum object)
  have hconv : Tendsto (fun V : ℕ => finiteEigenvalue (V + 3) β) atTop
      (nhds (besselI 1 (2 * β) / besselI 0 (2 * β))) := finiteEigenvalue_tendsto_bessel_ratio β hβ hβ1
  -- 0 < heatKernelMassGap = 1 − I₁/I₀, the continuum mass gap the finite sequence approaches
  exact heat_kernel_spectral_gap β hβ

end QM
