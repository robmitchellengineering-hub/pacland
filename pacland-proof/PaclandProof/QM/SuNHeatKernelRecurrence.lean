import Mathlib
import PaclandProof.QM.BesselRecurrence
import PaclandProof.QM.SuNHeatKernelGeneral

/-!
# The general Bessel recurrence — the power-series route

`Iₙ − I_{n+2} = (2(n+1)/x)·I_{n+1}` (the `I_{n−1} − I_{n+1} = (2n/x)·I_n` recurrence), derived from the
power series `Iₙ(x) = Σ_k (x/2)^{2k+n}/(k!(k+n)!)` by the factorial telescoping — the direct
generalization of `BesselRecurrence.bessel_term_identity` (the `n = 0` case) to general `n`. This
avoids the `sin(kθ)` chain rule that the integration-by-parts route needs.
-/

open Real intervalIntegral
open scoped BigOperators

noncomputable section

namespace QM

/-- The general factorial identity at the heart of the recurrence: for `k ≥ 1`,
`1/(k!(k+n)!) − 1/((k−1)!(k+n+1)!) = (n+1)/(k!(k+n+1)!)`. The `n = 0` case is the tower's
`bessel_factorial_identity`. -/
lemma bessel_factorial_identity_general (n k : ℕ) (hk : 1 ≤ k) :
    1 / ((k.factorial : ℝ) * (k + n).factorial) - 1 / (((k - 1).factorial : ℝ) * (k + n + 1).factorial)
      = (n + 1 : ℝ) / ((k.factorial : ℝ) * (k + n + 1).factorial) := by
  have h1 : ((k + n + 1).factorial : ℝ) = (k + n + 1 : ℝ) * ((k + n).factorial : ℝ) := by
    rw [Nat.factorial_succ]
    norm_num
  have h2 : (k.factorial : ℝ) = (k : ℝ) * ((k - 1).factorial : ℝ) := by
    have hk' : k = (k - 1) + 1 := by omega
    rw [hk', Nat.factorial_succ]
    norm_num
  have hk0 : (k : ℝ) ≠ 0 := by exact_mod_cast (ne_of_gt (lt_of_lt_of_le zero_lt_one hk))
  have hfac0 : (k.factorial : ℝ) ≠ 0 := by positivity
  have hfacn0 : ((k + n).factorial : ℝ) ≠ 0 := by positivity
  have hfacn10 : ((k + n + 1).factorial : ℝ) ≠ 0 := by positivity
  rw [h1, h2]
  field_simp [hk0, hfac0, hfacn0, hfacn10]
  ring

/-- The general term-wise identity that telescopes the recurrence: for `k ≥ 1` and `x ≠ 0`,
`(x/2)^{2k+n}/(k!(k+n)!) − (x/2)^{2k+n}/((k−1)!(k+n+1)!) = (2(n+1)/x)·(x/2)^{2k+n+1}/(k!(k+n+1)!)`. -/
lemma bessel_term_identity_general (n k : ℕ) (hk : 1 ≤ k) (x : ℝ) (hx : x ≠ 0) :
    (x / 2)^(2 * k + n) / ((k.factorial : ℝ) * (k + n).factorial)
        - (x / 2)^(2 * k + n) / (((k - 1).factorial : ℝ) * (k + n + 1).factorial)
      = (2 * (n + 1 : ℝ) / x) * ((x / 2)^(2 * k + n + 1) / ((k.factorial : ℝ) * (k + n + 1).factorial)) := by
  have hfac := bessel_factorial_identity_general n k hk
  have hscal : (2 * (n + 1 : ℝ) / x) * (x / 2)^(2 * k + n + 1) = (n + 1 : ℝ) * (x / 2)^(2 * k + n) := by
    rw [pow_succ]
    field_simp [hx]
  calc
    (x / 2)^(2 * k + n) / ((k.factorial : ℝ) * (k + n).factorial)
        - (x / 2)^(2 * k + n) / (((k - 1).factorial : ℝ) * (k + n + 1).factorial)
        = (x / 2)^(2 * k + n) * (1 / ((k.factorial : ℝ) * (k + n).factorial) - 1 / (((k - 1).factorial : ℝ) * (k + n + 1).factorial)) := by ring
    _ = (x / 2)^(2 * k + n) * ((n + 1 : ℝ) / ((k.factorial : ℝ) * (k + n + 1).factorial)) := by rw [hfac]
    _ = (2 * (n + 1 : ℝ) / x) * ((x / 2)^(2 * k + n + 1) / ((k.factorial : ℝ) * (k + n + 1).factorial)) := by
      have hfac0 : (k.factorial : ℝ) * (k + n + 1).factorial ≠ 0 := by positivity
      field_simp [hx, hfac0]
      rw [pow_succ]
      ring

/-- The general telescoping sum: `Σ_{k<N} (A_{k+1} − B_k) = (2(n+1)/x)·Σ_{k<N} C_{k+1}`, assembled
term-by-term from `bessel_term_identity_general`. -/
lemma bessel_telescope_sum_general (n N : ℕ) (x : ℝ) (hx : x ≠ 0) :
    Finset.sum (Finset.range N) (fun k =>
        (x / 2) ^ (2 * (k + 1) + n) / (((k + 1).factorial : ℝ) * (k + 1 + n).factorial)
          - (x / 2) ^ (2 * k + n + 2) / ((k.factorial : ℝ) * (k + n + 2).factorial))
      = (2 * (n + 1 : ℝ) / x) * Finset.sum (Finset.range N) (fun k =>
        (x / 2) ^ (2 * (k + 1) + n + 1) / (((k + 1).factorial : ℝ) * ((k + 1) + n + 1).factorial)) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl ?_
    intro k _
    have hke : 2 * (k + 1) + n = 2 * k + n + 2 := by omega
    have hke1 : k + 1 - 1 = k := by omega
    have hke2 : k + 1 + n + 1 = k + n + 2 := by omega
    simpa [hke, hke1, hke2] using bessel_term_identity_general n (k + 1) (by omega) x hx

/-- **The finite general Bessel recurrence**: `Sₙ(N) − S_{n+2}(N) = (2(n+1)/x)·S_{n+1}(N) − E_N`,
where the error `E_N = (x/2)^{2N+n+2}/(N!(N+n+2)!)` vanishes as `N → ∞`. -/
lemma bessel_recurrence_partial_general (n N : ℕ) (x : ℝ) (hx : x ≠ 0) :
    besselPartial n N x - besselPartial (n + 2) N x
      = (2 * (n + 1 : ℝ) / x) * besselPartial (n + 1) N x - (x / 2)^(2 * N + n + 2) / ((N.factorial : ℝ) * (N + n + 2).factorial) := by
  dsimp [besselPartial]
  rw [Finset.sum_range_succ', Finset.sum_range_succ, Finset.sum_range_succ']
  have hsub : Finset.sum (Finset.range N) (fun k => (x / 2) ^ (2 * (k + 1) + n) / (((k + 1).factorial : ℝ) * (k + 1 + n).factorial))
        - Finset.sum (Finset.range N) (fun k => (x / 2) ^ (2 * k + n + 2) / ((k.factorial : ℝ) * (k + n + 2).factorial))
      = (2 * (n + 1 : ℝ) / x) * Finset.sum (Finset.range N) (fun k => (x / 2) ^ (2 * (k + 1) + n + 1) / (((k + 1).factorial : ℝ) * ((k + 1) + n + 1).factorial)) := by
    rw [← Finset.sum_sub_distrib]
    simpa using bessel_telescope_sum_general n N x hx
  have hA0C0 : (x / 2) ^ (2 * 0 + n) / ((Nat.factorial 0 : ℝ) * (Nat.factorial (0 + n) : ℝ))
      = (2 * (n + 1 : ℝ) / x) * ((x / 2) ^ (2 * 0 + n + 1) / ((Nat.factorial 0 : ℝ) * (Nat.factorial (0 + n + 1) : ℝ))) := by
    norm_num [Nat.factorial_succ]
    field_simp [hx]
    ring
  simp only [Nat.add_assoc, Nat.zero_add, Nat.add_zero] at hsub hA0C0 ⊢
  rw [mul_add]
  nlinarith [hsub, hA0C0]

/-- **The full general Bessel recurrence**: `Iₙ − I_{n+2} = (2(n+1)/x)·I_{n+1}` for `n ≥ 1` and
`x > 0` — the `N → ∞` limit of `bessel_recurrence_partial_general`. -/
lemma bessel_recurrence_general (n : ℕ) (hn : 0 < n) (x : ℝ) (hx : 0 < x) :
    besselI n x - besselI (n + 2) x = (2 * (n + 1 : ℝ) / x) * besselI (n + 1) x := by
  have hx0 : 0 ≤ x := le_of_lt hx
  have hxne : x ≠ 0 := ne_of_gt hx
  have hconv_n : Filter.Tendsto (fun N : ℕ => besselPartial n N x) Filter.atTop (nhds (besselI n x)) :=
    besselPartial_tendsto n hx0
  have hconv_n2 : Filter.Tendsto (fun N : ℕ => besselPartial (n + 2) N x) Filter.atTop (nhds (besselI (n + 2) x)) :=
    besselPartial_tendsto (n + 2) hx0
  have hconv_n1 : Filter.Tendsto (fun N : ℕ => besselPartial (n + 1) N x) Filter.atTop (nhds (besselI (n + 1) x)) :=
    besselPartial_tendsto (n + 1) hx0
  have herr : Filter.Tendsto (fun N : ℕ => (x / 2)^(2 * N + n + 2) / ((N.factorial : ℝ) * (N + n + 2).factorial)) Filter.atTop (nhds 0) := by
    have hsum : Summable (fun k => (x / 2) ^ (2 * k + n + 2) / ((k.factorial : ℝ) * (k + n + 2).factorial)) :=
      besselI_summable_of_nonneg (n + 2) hx0
    exact (Summable.tendsto_cofinite_zero hsum).mono_left Filter.atTop_le_cofinite
  have hlhs : Filter.Tendsto (fun N : ℕ => besselPartial n N x - besselPartial (n + 2) N x) Filter.atTop (nhds (besselI n x - besselI (n + 2) x)) :=
    hconv_n.sub hconv_n2
  have hrhs : Filter.Tendsto (fun N : ℕ => besselPartial n N x - besselPartial (n + 2) N x) Filter.atTop (nhds ((2 * (n + 1 : ℝ) / x) * besselI (n + 1) x)) := by
    have hmul : Filter.Tendsto (fun N : ℕ => (2 * (n + 1 : ℝ) / x) * besselPartial (n + 1) N x) Filter.atTop (nhds ((2 * (n + 1 : ℝ) / x) * besselI (n + 1) x)) :=
      hconv_n1.const_mul (2 * (n + 1 : ℝ) / x)
    have hsub : Filter.Tendsto (fun N : ℕ => (2 * (n + 1 : ℝ) / x) * besselPartial (n + 1) N x - (x / 2)^(2 * N + n + 2) / ((N.factorial : ℝ) * (N + n + 2).factorial)) Filter.atTop (nhds ((2 * (n + 1 : ℝ) / x) * besselI (n + 1) x - 0)) :=
      hmul.sub herr
    have hsub' : Filter.Tendsto (fun N : ℕ => (2 * (n + 1 : ℝ) / x) * besselPartial (n + 1) N x - (x / 2)^(2 * N + n + 2) / ((N.factorial : ℝ) * (N + n + 2).factorial)) Filter.atTop (nhds ((2 * (n + 1 : ℝ) / x) * besselI (n + 1) x)) := by
      simpa using hsub
    rw [show (fun N : ℕ => besselPartial n N x - besselPartial (n + 2) N x)
          = (fun N : ℕ => (2 * (n + 1 : ℝ) / x) * besselPartial (n + 1) N x - (x / 2)^(2 * N + n + 2) / ((N.factorial : ℝ) * (N + n + 2).factorial)) by
      funext N
      exact bessel_recurrence_partial_general n N x hxne]
    exact hsub'
  exact tendsto_nhds_unique hlhs hrhs

/-- **The general-j SU(2) heat-kernel coefficient**: for `j ≥ 1`, the Weyl-integral coefficient
`c_j = (2/π)·∫₀^π exp(2β·cos θ)·sin((2j+1)θ)·sin θ dθ` equals `(2j+1)·I_{2j+1}(2β)/β`. The product-to-sum
turns the character weight into `cos(2jθ) − cos((2j+2)θ)`, the general-n Bessel integral
(`besselI_n_eq_integral`) gives `I_{2j} − I_{2j+2}`, and the recurrence
(`bessel_recurrence_general`) closes it to `(2j+1)·I_{2j+1}(2β)/β`. This is the pin that connects the
`SuNHeatKernel` shell to the Bessel tower. -/
theorem su2_heat_coeff_general (j : ℕ) (hj : 0 < j) (β : ℝ) (hβ : 0 < β) :
    (2 / Real.pi) * ∫ θ in (0 : ℝ)..Real.pi, Real.exp (2 * β * Real.cos θ) * Real.sin (((2 * j + 1 : ℕ) : ℝ) * θ) * Real.sin θ
      = ((2 * j + 1 : ℕ) : ℝ) * besselI (2 * j + 1) (2 * β) / β := by
  let x := 2 * β
  have hx : 0 < x := by dsimp [x]; exact mul_pos two_pos hβ
  have hx0 : 0 ≤ x := le_of_lt hx
  -- the product-to-sum: sin((2j+1)θ)·sin θ = (cos(2jθ) − cos((2j+2)θ))/2
  have hpt : ∀ θ : ℝ, Real.sin (((2 * j + 1 : ℕ) : ℝ) * θ) * Real.sin θ = (Real.cos (((2 * j : ℕ) : ℝ) * θ) - Real.cos (((2 * j + 2 : ℕ) : ℝ) * θ)) / 2 := by
    intro θ
    have hcos := Real.cos_sub_cos (((2 * j : ℕ) : ℝ) * θ) (((2 * j + 2 : ℕ) : ℝ) * θ)
    -- cos(A) - cos(B) = -2 sin((A+B)/2) sin((A-B)/2)
    have h1 : (((2 * j : ℕ) : ℝ) * θ + ((2 * j + 2 : ℕ) : ℝ) * θ) / 2 = ((2 * j + 1 : ℕ) : ℝ) * θ := by push_cast; ring
    have h2 : (((2 * j : ℕ) : ℝ) * θ - ((2 * j + 2 : ℕ) : ℝ) * θ) / 2 = -θ := by push_cast; ring
    rw [h1, h2] at hcos
    rw [Real.sin_neg] at hcos
    rw [hcos]
    ring
  -- the coefficient = I_{2j} − I_{2j+2}
  have hcoeff : (∫ θ in (0 : ℝ)..Real.pi, Real.exp (x * Real.cos θ) * Real.sin (((2 * j + 1 : ℕ) : ℝ) * θ) * Real.sin θ)
      = (Real.pi / 2) * (besselI (2 * j) x - besselI (2 * j + 2) x) := by
    have hpt2 : (fun θ => Real.exp (x * Real.cos θ) * Real.sin (((2 * j + 1 : ℕ) : ℝ) * θ) * Real.sin θ)
        = (fun θ => (1 / 2 : ℝ) * (Real.exp (x * Real.cos θ) * Real.cos (((2 * j : ℕ) : ℝ) * θ) - Real.exp (x * Real.cos θ) * Real.cos (((2 * j + 2 : ℕ) : ℝ) * θ))) := by
      funext θ
      rw [mul_assoc]
      rw [hpt θ]
      ring
    rw [hpt2]
    rw [intervalIntegral.integral_const_mul]
    rw [intervalIntegral.integral_sub]
    · -- (1/2)·(∫ e·cos(2jθ) - ∫ e·cos((2j+2)θ)) = (π/2)·(I_{2j} - I_{2j+2})
      have hI2j : (1 / Real.pi) * ∫ θ in (0 : ℝ)..Real.pi, Real.exp (x * Real.cos θ) * Real.cos (((2 * j : ℕ) : ℝ) * θ) = besselI (2 * j) x := by
        exact (besselI_n_eq_integral (2 * j) (by omega) x hx0).symm
      have hI2j2 : (1 / Real.pi) * ∫ θ in (0 : ℝ)..Real.pi, Real.exp (x * Real.cos θ) * Real.cos (((2 * j + 2 : ℕ) : ℝ) * θ) = besselI (2 * j + 2) x := by
        exact (besselI_n_eq_integral (2 * j + 2) (by omega) x hx0).symm
      rw [← hI2j, ← hI2j2]
      field_simp [Real.pi_ne_zero]
    · exact (by continuity : Continuous (fun θ : ℝ => Real.exp (x * Real.cos θ) * Real.cos (((2 * j : ℕ) : ℝ) * θ))).intervalIntegrable (0 : ℝ) Real.pi
    · exact (by continuity : Continuous (fun θ : ℝ => Real.exp (x * Real.cos θ) * Real.cos (((2 * j + 2 : ℕ) : ℝ) * θ))).intervalIntegrable (0 : ℝ) Real.pi
  -- close via the recurrence: I_{2j} − I_{2j+2} = (2(2j+1)/x)·I_{2j+1}
  have hrec : besselI (2 * j) x - besselI (2 * j + 2) x = (2 * ((2 * j + 1 : ℕ) : ℝ) / x) * besselI (2 * j + 1) x := by
    simpa [Nat.cast_add, Nat.cast_one] using bessel_recurrence_general (2 * j) (by omega) x hx
  rw [hcoeff]
  rw [hrec]
  dsimp [x]
  -- (2/π)·(π/2)·(2(2j+1)/(2β))·I_{2j+1}(2β) = (2j+1)·I_{2j+1}(2β)/β
  field_simp [hβ, Real.pi_ne_zero]


/-- **The SU(2) adjoint heat-kernel coefficient** — `c_adj(β) = 3·I₃(2β)/β`, the j=1 case of
`su2_heat_coeff_general`. This is the N=2 anchor of the general `suN_heat_coeff_adj`: the adjoint
coefficient (dimension 3) of the single-plaquette heat kernel. -/
theorem su2_heat_coeff_adj (β : ℝ) (hβ : 0 < β) :
    (2 / Real.pi) * ∫ θ in (0 : ℝ)..Real.pi, Real.exp (2 * β * Real.cos θ) * Real.sin (3 * θ) * Real.sin θ
      = 3 * besselI 3 (2 * β) / β := by
  simpa [show ((2 * 1 + 1 : ℕ) : ℝ) = 3 by norm_num] using (su2_heat_coeff_general 1 (by norm_num) β hβ)

end QM
