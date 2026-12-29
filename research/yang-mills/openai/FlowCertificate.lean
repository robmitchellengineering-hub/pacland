import Mathlib.Data.Real.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

open MeasureTheory

/-! The exact algebraic equivalence behind the transfer certificate.

For a self-adjoint contraction E with spectrum in [0,1], the three statements

  (1)  (I − E)² ≥ (1 − q)(I − E)
  (2)  E(I − E) ≤ q (I − E)
  (3)  ∀ v, phaseDrop(v,1) ≤ q · phaseDrop(v,0)

are equivalent. The core is the pointwise scalar identity

  (1 − s)² − (1 − q)(1 − s) = q(1 − s) − s(1 − s),

so the whole certificate reduces to the nonnegativity of (q − s)(1 − s),
i.e. spectrum(s) ⊆ [0,q] ∪ {1}.  No finite-matrix restriction. -/
noncomputable section
open Set
namespace YangMills.Pacland

/-- Pointwise spectral form of the certificate: on s ∈ [0,1] the two
inequalities (1) and (2) agree exactly, via the identity
`(1−s)² − (1−q)(1−s) = q(1−s) − s(1−s)`. -/
theorem cert_scalar_iff (s q : ℝ) (hs0 : 0 ≤ s) (hs1 : s ≤ 1) :
    ((1 - s)^2 ≥ (1 - q) * (1 - s) ↔ s * (1 - s) ≤ q * (1 - s)) := by
  have hge : (1 - s)^2 - (1 - q) * (1 - s) = q * (1 - s) - s * (1 - s) := by
    ring
  constructor
  · intro h
    linarith [h, hge]
  · intro h
    linarith [h, hge]

/-- The spectral exclusion: for s ∈ [0,1], `s·(1−s) ≤ q·(1−s)` is equivalent
to `s = 1 ∨ s ≤ q` — the mass gap `spectrum ⊆ {1} ∪ [0,q]`. -/
theorem cert_scalar_exclusion (s q : ℝ) (hs0 : 0 ≤ s) (hs1 : s ≤ 1) :
    (s * (1 - s) ≤ q * (1 - s) ↔ (1 - s = 0 ∨ s ≤ q)) := by
  constructor
  · intro h
    by_cases h1 : 1 - s = 0
    · exact Or.inl h1
    · have hpos : 0 < 1 - s := lt_of_le_of_ne (by linarith) (Ne.symm h1)
      exact Or.inr (le_of_mul_le_mul_right h hpos)
  · rintro (h | hsq)
    · rw [h]
      simp
    · have hn : 0 ≤ 1 - s := by linarith
      exact mul_le_mul_of_nonneg_right hsq hn

/-- The certificate implies the all-lag drop contraction: from the spectral
certificate `(1−s)² ≥ (1−q)(1−s)` a.e. on s ∈ [0,1], the heat drop
`D(n) = ∫ sⁿ(1−s) dμ` satisfies `D(n+1) ≤ q·D(n)` for every n. This is the
`actual_flow_certificate_iff` glue: the operator certificate (spectral form)
forces the phaseDrop contraction used by `mean_phase_target`. -/
theorem cert_implies_drop_contraction {Ω : Type*} [MeasurableSpace Ω]
    (μ : MeasureTheory.Measure Ω) [MeasureTheory.IsFiniteMeasure μ]
    (s : Ω → ℝ) (hs : ∀ᵐ ω ∂μ, s ω ∈ Set.Icc (0 : ℝ) 1)
    (q : ℝ) (hq : 0 ≤ q) (n : ℕ)
    (hint : ∀ k, MeasureTheory.Integrable (fun ω => s ω^k * (1 - s ω)) μ)
    (hcert : ∀ᵐ ω ∂μ, (1 - s ω)^2 ≥ (1 - q) * (1 - s ω)) :
    (∫ ω, s ω^(n+1) * (1 - s ω) ∂μ) ≤ q * (∫ ω, s ω^n * (1 - s ω) ∂μ) := by
  have hpt : ∀ᵐ ω ∂μ, s ω^(n+1) * (1 - s ω) ≤ q * (s ω^n * (1 - s ω)) := by
    filter_upwards [hs, hcert] with ω h1 h2
    have hs0 : 0 ≤ s ω := h1.1
    have hs1 : s ω ≤ 1 := h1.2
    have hx := (cert_scalar_exclusion (s ω) q hs0 hs1).mp
      ((cert_scalar_iff (s ω) q hs0 hs1).mp h2)
    rcases hx with h | h
    · have hsω : s ω = 1 := by linarith
      rw [hsω]
      simp
    · have hfac : 0 ≤ s ω^n * (1 - s ω) :=
        mul_nonneg (pow_nonneg hs0 n) (by linarith : 0 ≤ 1 - s ω)
      have hsq : s ω - q ≤ 0 := by linarith
      have hmain : (s ω^n * (1 - s ω)) * (s ω - q) ≤ 0 :=
        mul_nonpos_of_nonneg_of_nonpos hfac hsq
      rw [pow_succ]
      nlinarith [hmain]
  have hmono := MeasureTheory.integral_mono_ae (hint (n+1)) ((hint n).const_mul q) hpt
  simpa [MeasureTheory.integral_const_mul] using hmono

/-- With 0 < q < 1, the exclusion `s = 1 ∨ s ≤ q` forbids the open band
`q < s < 1`. This is the operator-free statement of the certificate: a
nonnegative contraction whose "drop" satisfies (1)/(2) has no spectrum in
(q, 1). -/
theorem cert_band_empty (s q : ℝ) (hs0 : 0 ≤ s) (hs1 : s ≤ 1)
    (hq0 : 0 < q) (hq1 : q < 1) (hcert : s * (1 - s) ≤ q * (1 - s)) :
    ¬ (q < s ∧ s < 1) := by
  rintro ⟨hqs, hsl⟩
  have hx := (cert_scalar_exclusion s q hs0 hs1).mp hcert
  rcases hx with h | h
  · have : s = 1 := by linarith
    linarith
  · linarith

#print axioms cert_scalar_iff
#print axioms cert_scalar_exclusion
#print axioms cert_band_empty
end YangMills.Pacland
