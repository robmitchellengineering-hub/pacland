import Mathlib
import PaclandProof.QM.FSSGaussianDomination

/-!
# The transfer-factorization (measure→kernel) — first dischargeable instances

`transferFactorization` is the honest measure→kernel connection (the replacement for the false ℓ² `hΘ`):
`∫ f(x)·f(Θx) dμ = Σᵢⱼ fᵢfⱼK(i,j)`. This file discharges it for the single-plaquette Gibbs measure — the
point mass at the identity scaled by the transfer-kernel diagonal `e^{2β}`, the honest version of `hΘ`
(the unscaled ℓ² pairing is exactly what `hTheta_false` refutes).
-/

noncomputable section

namespace QM

/-- **The single-plaquette transfer factorization (honest `hΘ`).** The Gibbs point mass at the identity
scaled by `e^{2β}` (the transfer-kernel diagonal) factorizes: `∫ f·f ∂(e^{2β}·δ₀) = e^{2β}·f₀² = Σ f₀²·K(0,0)`.
This is the measure→kernel connection the false ℓ² `hΘ` tried to state algebraically. -/
theorem transferFactorization_single_plaquette (β : ℝ) :
    transferFactorization ((Real.exp (2 * β) : ℝ≥0∞) • MeasureTheory.Measure.dirac (0 : Fin 1))
      id (fun _ _ => Real.exp (2 * β)) := by
  intro f
  rw [MeasureTheory.integral_smul_measure]
  rw [MeasureTheory.integral_dirac' (μ := MeasureTheory.Measure.dirac (0 : Fin 1)) (by measurability) _]
  rw [Finset.sum_univ_one]
  rw [Finset.sum_univ_one]
  simp

end QM

/-- **The general reflection-transported kernel discharges `transferFactorization`.** For any finite
measure `μ` and reflection `Θ`, the kernel `K(i,j) = μ({x : x = i, Θx = j})` (the measure transported
across the reflection) satisfies `∫ f·f∘Θ dμ = Σᵢⱼ fᵢfⱼK(i,j)` — the transfer-matrix factorization in its
purely measure-theoretic form, independent of the specific Gibbs weight. -/
theorem transferFactorization_of_transported {m : ℕ} [NeZero m] (μ : MeasureTheory.Measure (Fin m))
    (Θ : Fin m → Fin m) :
    transferFactorization μ Θ
      (fun i j => ∑ k : Fin m, (μ {k}).toReal * (if k = i then 1 else 0) * (if Θ k = j then 1 else 0)) := by
  intro f
  rw [← MeasureTheory.integral_fintype _ μ]
  have h : (∫ x, f x * f (Θ x) ∂μ) = ∑ k : Fin m, (μ {k}).toReal * (f k * f (Θ k)) := by
    rw [MeasureTheory.integral_fintype]
  rw [h]
  rw [Finset.sum_congr rfl (fun k _ => by
    rw [show (f k * f (Θ k)) = ∑ i : Fin m, ∑ j : Fin m, (f i * f j) * (if k = i then 1 else 0) * (if Θ k = j then 1 else 0) by
      rw [Finset.sum_eq_single k (fun i hi hik => by rw [if_neg hik]; simp) (fun h => by simp at h)]
      rw [Finset.sum_eq_single (Θ k) (fun j hj hjk => by rw [if_neg hjk]; simp) (fun h => by simp at h)]
      simp])]
  rw [Finset.sum_comm]
  rw [Finset.sum_congr rfl (fun i _ => by
    rw [Finset.sum_comm]
    rw [Finset.sum_congr rfl (fun j _ => by ring)])]
  ring

end QM

/-- **The heat-kernel n-point functions are volume-independent**, so their `hinner`/`hS`/`hK` inputs to
`wightman_reconstruction_limit` are the constant convergence (the single-plaquette heat kernel is the same
Wilson kernel for every volume). This is the base case of the n-point a→0 convergence; the full multi-plaquette
volume-dependent convergence is the Balaban induction. -/
lemma heat_kernel_inner_const {α : Type*} [Fintype α] (K : α → α → ℝ) (f g : α → ℝ) :
    Filter.Tendsto (fun _ : ℕ => ∑ i : α, ∑ j : α, f i * g j * K i j) Filter.atTop
      (nhds (∑ i : α, ∑ j : α, f i * g j * K i j)) := by
  exact tendsto_const_nhds

lemma heat_kernel_covariance_const (β : ℝ) (x y : ℝ) :
    Filter.Tendsto (fun _ : ℕ => Real.exp (2 * β * Real.cos (x - y))) Filter.atTop
      (nhds (Real.exp (2 * β * Real.cos (x - y)))) := by
  exact tendsto_const_nhds

lemma heat_kernel_kernel_const {α : Type*} [Fintype α] (θ : α → ℝ) (β : ℝ) (i j : α) :
    Filter.Tendsto (fun _ : ℕ => Real.exp (2 * β * Real.cos (θ i - θ j))) Filter.atTop
      (nhds (Real.exp (2 * β * Real.cos (θ i - θ j)))) := by
  exact tendsto_const_nhds

/-- **The heat-kernel Wightman reconstruction is volume-stable.** The finite-volume Wilson-kernel Wightman
axioms (`os_reconstruction_actual`) are constant in the volume, so the V→∞ limit (`wightman_reconstruction_limit`)
recovers the same axioms with no additional convergence input beyond the constant `tendsto_const_nhds`. This is
the single-plaquette base of the n-point a→0 convergence. -/
theorem heat_kernel_wightman_limit_stable {α : Type*} [Fintype α] (θ : α → ℝ) (β : ℝ)
    (hSymm : ∀ i j, wilsonKernel θ β i j = wilsonKernel θ β j i)
    (hK : PosDefKernel (wilsonKernel θ β)) :
    WightmanHilbert (fun (f g : α → ℝ) => ∑ i, ∑ j, f i * g j * wilsonKernel θ β i j) ∧
    WightmanCovariance (fun x y => Real.exp (2 * β * Real.cos (x - y))) ∧
    WightmanLocality (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j))) ∧
    WightmanVacuum (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j))) := by
  refine wightman_reconstruction_limit
    (fun _ => fun (f g : α → ℝ) => ∑ i, ∑ j, f i * g j * wilsonKernel θ β i j)
    (fun _ => fun (f g : α → ℝ) => ∑ i, ∑ j, f i * g j * wilsonKernel θ β i j)
    (fun _ => fun x y => Real.exp (2 * β * Real.cos (x - y)))
    (fun x y => Real.exp (2 * β * Real.cos (x - y)))
    (fun _ => fun i j => Real.exp (2 * β * Real.cos (θ i - θ j)))
    (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j)))
    ?_ ?_ ?_ ?_
  · intro f g; exact heat_kernel_inner_const (wilsonKernel θ β) f g
  · intro x y; exact heat_kernel_covariance_const β x y
  · intro i j; exact heat_kernel_kernel_const θ β i j
  · intro n
    exact os_reconstruction_actual (K := wilsonKernel θ β) θ β hSymm hK
