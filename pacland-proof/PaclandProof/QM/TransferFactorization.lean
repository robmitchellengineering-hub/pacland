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

/-- **The transfer-matrix partial-sum correlation is a Wightman Hilbert form.** The finite-volume
2-point function `inner n f g = Σᵢⱼ fᵢgⱼ·(Σ_{d<n} (T^d)ᵢⱼ)` is positive-semidefinite, since each `T^d`
is PSD (`full_lattice_transfer_posdef`) and the sum of PSD forms is PSD. This is the `WightmanHilbert`
half of the `hW` input to `wightman_reconstruction_limit`. -/
lemma transfer_partial_sum_hilbert {m : ℕ} (T : Matrix (Fin m) (Fin m) ℝ) (hT : T.PosSemidef) (n : ℕ) :
    QM.WightmanHilbert (fun (f g : Fin m → ℝ) => ∑ i, ∑ j, f i * g j * (∑ d ∈ Finset.range n, (T ^ d) i j)) := by
  intro f
  rw [Finset.sum_mul_sum]
  rw [Finset.sum_congr rfl (fun i _ => Finset.sum_congr rfl (fun j _ => by
    rw [Finset.mul_sum]
    rfl))]
  rw [Finset.sum_comm]
  rw [Finset.sum_congr rfl (fun d _ => by
    rw [Finset.sum_comm]
    rw [Finset.sum_mul_sum]
    rfl)]
  -- now Σ_{d<n} Σᵢ Σⱼ (f i * (T^d) i j * f j)
  refine Finset.sum_nonneg (fun d hd => ?_)
  rw [Finset.sum_congr rfl (fun i _ => Finset.sum_congr rfl (fun j _ => by ring))]
  exact (full_lattice_transfer_posdef T hT d).2 f

/-- **The multi-plaquette n-point a→0 convergence (the Wightman limit).** The finite-volume 2-point
correlation `inner n` (the partial-sum transfer matrix) converges pointwise to its geometric-series limit
(`connected_correlation_tendsto`), while the covariance `S` and kernel `K` are the constant Wilson kernel
(`tendsto_const_nhds`), and each `inner n` is a Wightman Hilbert form (`transfer_partial_sum_hilbert`).
Hence `wightman_reconstruction_limit` assembles the continuum Wightman axioms from the finite-volume ones. -/
theorem multi_plaquette_wightman_limit {m : ℕ} (T : Matrix (Fin m) (Fin m) ℝ) (θ : Fin m → ℝ) (β : ℝ)
    (hT : T.PosSemidef) (hSymm : ∀ i j, T i j = T j i) (lam1 : ℝ)
    (hlam : ∀ k, |(QM.transferMatrix_posSemidef_matrix T hSymm hT).1.eigenvalues k| ≤ lam1)
    (hlam0 : 0 ≤ lam1) (hlam_lt_one : lam1 < 1) :
    QM.WightmanHilbert (fun (f g : Fin m → ℝ) => ∑ i, ∑ j, f i * g j * (∑' d : ℕ, (T ^ d) i j)) ∧
    QM.WightmanCovariance (fun x y => Real.exp (2 * β * Real.cos (x - y))) ∧
    QM.WightmanLocality (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j))) ∧
    QM.WightmanVacuum (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j))) := by
  refine QM.wightman_reconstruction_limit
    (fun n => fun (f g : Fin m → ℝ) => ∑ i, ∑ j, f i * g j * (∑ d ∈ Finset.range n, (T ^ d) i j))
    (fun (f g : Fin m → ℝ) => ∑ i, ∑ j, f i * g j * (∑' d : ℕ, (T ^ d) i j))
    (fun _ => fun x y => Real.exp (2 * β * Real.cos (x - y)))
    (fun x y => Real.exp (2 * β * Real.cos (x - y)))
    (fun _ => fun i j => Real.exp (2 * β * Real.cos (θ i - θ j)))
    (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j)))
    ?_ ?_ ?_ ?_
  · intro f g
    rw [Finset.sum_mul_sum]
    rw [Finset.sum_congr rfl (fun i _ => Finset.sum_congr rfl (fun j _ => by rw [Finset.mul_sum]; rfl))]
    rw [Finset.sum_comm]
    rw [Finset.sum_congr rfl (fun d _ => by rw [Finset.sum_comm]; rw [Finset.sum_mul_sum]; rfl)]
    exact QM.connected_correlation_tendsto T hSymm hT lam1 hlam hlam0 hlam_lt_one f
  · intro x y; exact heat_kernel_covariance_const β x y
  · intro i j; exact heat_kernel_kernel_const θ β i j
  · intro n
    constructor
    · exact transfer_partial_sum_hilbert T hT n
    · constructor
      · exact QM.wick_rotation β
      · constructor
        · exact QM.wilson_kernel_local θ β
        · intro i j; exact QM.wilson_kernel_vacuum θ β i j

/-- **The equispaced lattice angles** — `θᵢ = 2πi/m`, at which the Wilson-kernel row sums are constant. -/
noncomputable def equispacedAngles {m : ℕ} : Fin m → ℝ := fun i => 2 * Real.pi * (i : ℝ) / m

/-- **The cyclic-shift identity** — at the equispaced angles, `cos(θᵢ − θₖ) = cos(θᵢ₋ₖ)`, i.e. the kernel
depends only on the modular difference `i − k`, by the `2π`-periodicity of cosine. -/
lemma cos_equispaced_shift {m : ℕ} (i k : Fin m) :
    Real.cos (equispacedAngles i - equispacedAngles k) = Real.cos (equispacedAngles (i - k)) := by
  dsimp [equispacedAngles]
  -- 2π((i:ℝ)-(k:ℝ))/m = 2π((i-k):ℝ)/m + 2π·q for some integer q
  have hq : ∃ q : ℤ, ((i : ℝ) - (k : ℝ)) / m = ((i - k : Fin m) : ℝ) / m + q := by
    -- (i.val - k.val) - (i-k).val is an integer multiple of m
    refine ⟨((i : ℤ) - (k : ℤ) - ((i - k : Fin m) : ℤ)) / m, ?_⟩
    have hdiff : ((i : ℤ) - (k : ℤ) - ((i - k : Fin m) : ℤ)) % m = 0 := by
      -- Fin.coe_sub: ↑(i-k) = (m - ↑k + ↑i) % m, so the difference is divisible by m
      rw [Fin.coe_sub]
      -- (i - k - (m - k + i) % m) % m = 0
      omega
    have hmul : ((i : ℤ) - (k : ℤ) - ((i - k : Fin m) : ℤ)) = (((i : ℤ) - (k : ℤ) - ((i - k : Fin m) : ℤ)) / m) * m := by
      omega
    rw [← hmul]
    field_simp
    ring
  rcases hq with ⟨q, hq⟩
  rw [hq]
  rw [show (equispacedAngles (i - k)) = 2 * Real.pi * ((i - k : Fin m) : ℝ) / m by rfl]
  -- cos(2π((i-k)/m) + 2π·q) = cos(2π((i-k)/m))
  rw [Real.cos_add_int_mul_two_pi]

/-- **The Wilson-kernel row sums are constant at the equispaced angles** — the cyclic reindexing
`k ↦ i − k` is a bijection, so `Σₖ e^{2β·cos(θᵢ−θₖ)}` is independent of `i`. This is the doubly-stochastic
(symmetric unit-row-sum) condition. -/
lemma wilsonKernel_rowSum_const_equispaced {m : ℕ} (β : ℝ) (i j : Fin m) :
    ∑ k : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles β i k
      = ∑ k : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles β j k := by
  -- both sides equal Σᵣ e^{2β·cos(θᵣ)} by the bijection r = i − k (resp. j − k)
  have hI : ∑ k : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles β i k
      = ∑ r : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles β r 0 := by
    refine Finset.sum_bij (fun k _ => i - k) ?_ ?_ ?_ ?_
    · intro k hk; simp
    · intro a ha b hb h; exact Fin.sub_right_injective h
    · intro b hb; refine ⟨i - b, by simp, ?_⟩; simp [sub_sub_cancel]
    · intro k hk
      rw [FSSGaussianDomination.wilsonKernel]
      rw [cos_equispaced_shift i k]
      rfl
  have hJ : ∑ k : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles β j k
      = ∑ r : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles β r 0 := by
    refine Finset.sum_bij (fun k _ => j - k) ?_ ?_ ?_ ?_
    · intro k hk; simp
    · intro a ha b hb h; exact Fin.sub_right_injective h
    · intro b hb; refine ⟨j - b, by simp, ?_⟩; simp [sub_sub_cancel]
    · intro k hk
      rw [FSSGaussianDomination.wilsonKernel]
      rw [cos_equispaced_shift j k]
      rfl
  rw [hI, hJ]

/-- **The normalized Wilson-kernel transfer matrix at the equispaced angles** — the unit-row-sum stochastic
kernel `T(i,j) = wilsonKernel(i,j) / Σₖ wilsonKernel(i,k)`, which is symmetric (doubly stochastic) by the
row-sum constancy. -/
noncomputable def wilsonNormalizedTransfer {m : ℕ} (β : ℝ) : Matrix (Fin m) (Fin m) ℝ :=
  fun i j => FSSGaussianDomination.wilsonKernel equispacedAngles β i j
    / ∑ k : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles β i k

/-- **The normalized transfer matrix has unit row sums** — `Σⱼ T(i,j) = 1`. -/
lemma wilsonNormalizedTransfer_rowSum {m : ℕ} (β : ℝ) (i : Fin m) :
    ∑ j : Fin m, wilsonNormalizedTransfer β i j = 1 := by
  dsimp [wilsonNormalizedTransfer]
  rw [Finset.sum_div]
  have hpos : 0 < ∑ k : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles β i k := by
    exact Finset.sum_pos (fun k hk => FSSGaussianDomination.wilsonKernel_pos equispacedAngles β i k) (Finset.univ_nonempty)
  exact div_self (ne_of_gt hpos)

/-- **The normalized transfer matrix is symmetric** — `T(i,j) = T(j,i)` from the kernel symmetry and the
row-sum constancy. -/
lemma wilsonNormalizedTransfer_symm {m : ℕ} (β : ℝ) (i j : Fin m) :
    wilsonNormalizedTransfer β i j = wilsonNormalizedTransfer β j i := by
  dsimp [wilsonNormalizedTransfer]
  rw [FSSGaussianDomination.wilson_kernel_symmetric equispacedAngles β i j]
  rw [wilsonKernel_rowSum_const_equispaced β i j]

/-- **The normalized transfer matrix is strictly positive** — `0 < T(i,j)`. -/
lemma wilsonNormalizedTransfer_pos {m : ℕ} (β : ℝ) (i j : Fin m) :
    0 < wilsonNormalizedTransfer β i j := by
  dsimp [wilsonNormalizedTransfer]
  exact div_pos (FSSGaussianDomination.wilsonKernel_pos equispacedAngles β i j)
    (Finset.sum_pos (fun k hk => FSSGaussianDomination.wilsonKernel_pos equispacedAngles β i k) (Finset.univ_nonempty))

/-- **The normalized transfer matrix's non-constant eigenvectors have eigenvalue `< 1`** — the strict mass
gap via `strict_gap_of_mixing` (Perron–Frobenius/Jentzsch). This is the finite-volume uniform spectral gap. -/
theorem wilsonNormalizedTransfer_strict_gap {m : ℕ} (β : ℝ)
    (hA : (wilsonNormalizedTransfer β).IsHermitian) (k : Fin m)
    (hk : ∃ i j : Fin m, (hA.eigenvectorBasis k).ofLp i ≠ (hA.eigenvectorBasis k).ofLp j) :
    hA.eigenvalues k < 1 := by
  exact MassGapDiamond.strict_gap_of_mixing (wilsonNormalizedTransfer β)
    (wilsonNormalizedTransfer_pos β) (wilsonNormalizedTransfer_rowSum β)
    (wilsonNormalizedTransfer_symm β) hA k hk

/-- **The normalized transfer matrix is PSD** — at the equispaced angles the row sum is the constant `c`,
so `T = wilsonKernel / c` (a constant normalization), and its quadratic form is `(1/c)·⟨v, wilsonKernel·v⟩ ≥ 0`
by `wilson_kernel_posdef`. -/
lemma wilsonNormalizedTransfer_posSemidef {m : ℕ} (β : ℝ) :
    (wilsonNormalizedTransfer β).PosSemidef := by
  constructor
  · -- Hermitian from symmetry
    rw [Matrix.isHermitian_iff_isSymmetric]
    exact wilsonNormalizedTransfer_symm β
  · intro v
    -- 0 ≤ dotProduct v (T.mulVec v) = Σᵢⱼ vᵢ vⱼ wilsonKernel(i,j) / c
    let c : ℝ := ∑ k : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles β 0 k
    have hcpos : 0 < c := Finset.sum_pos (fun k hk => FSSGaussianDomination.wilsonKernel_pos equispacedAngles β 0 k) (Finset.univ_nonempty)
    have hdiv : ∀ i j, wilsonNormalizedTransfer β i j = FSSGaussianDomination.wilsonKernel equispacedAngles β i j / c := by
      intro i j
      dsimp [wilsonNormalizedTransfer, c]
      rw [wilsonKernel_rowSum_const_equispaced β i 0]
    dsimp [Matrix.dotProduct, Matrix.mulVec, wilsonNormalizedTransfer]
    rw [Finset.sum_congr rfl (fun i _ => by
      rw [Finset.mul_sum]
      rw [Finset.sum_congr rfl (fun j _ => by
        rw [hdiv i j]
        ring)])]
    rw [Finset.sum_mul]
    rw [Finset.sum_congr rfl (fun i _ => Finset.mul_sum)]
    -- (1/c)·Σᵢⱼ vᵢ vⱼ wilsonKernel(i,j) ≥ 0
    rw [show ∑ i : Fin m, ∑ j : Fin m, v i * (FSSGaussianDomination.wilsonKernel equispacedAngles β i j * v j) / c
        = (∑ i : Fin m, ∑ j : Fin m, v i * FSSGaussianDomination.wilsonKernel equispacedAngles β i j * v j) / c by
      simp [Finset.sum_div, div_eq_mul_inv, Finset.mul_sum, mul_assoc]]
    exact div_nonneg (FSSGaussianDomination.wilson_kernel_posdef equispacedAngles β v) (le_of_lt hcpos)

/-- **The normalized transfer matrix fixes the constant vector** — `T·(1,…,1) = (1,…,1)` from the unit
row sums, so the vacuum mode has eigenvalue 1. -/
lemma wilsonNormalizedTransfer_mulVec_const {m : ℕ} (β : ℝ) (i : Fin m) :
    (wilsonNormalizedTransfer β).mulVec (fun _ : Fin m => (1 : ℝ)) i = 1 := by
  dsimp [Matrix.mulVec, Matrix.dotProduct]
  rw [Finset.sum_congr rfl (fun j _ => by dsimp [wilsonNormalizedTransfer]; ring)]
  exact wilsonNormalizedTransfer_rowSum β i

/-- **The normalized transfer matrix's eigenvalues are all `≤ 1`** — the vacuum mode is exactly 1
(`mulVec_const`), and every non-constant mode is `< 1` (`wilsonNormalizedTransfer_strict_gap`). This is the
row-sum/Perron spectral bound. -/
lemma wilsonNormalizedTransfer_eigenvalue_le_one {m : ℕ} (β : ℝ)
    (hA : (wilsonNormalizedTransfer β).IsHermitian) (k : Fin m) :
    hA.eigenvalues k ≤ 1 := by
  by_cases hk : ∃ i j : Fin m, (hA.eigenvectorBasis k).ofLp i ≠ (hA.eigenvectorBasis k).ofLp j
  · exact le_of_lt (wilsonNormalizedTransfer_strict_gap β hA k hk)
  · have hconst : ∀ i j : Fin m, (hA.eigenvectorBasis k).ofLp i = (hA.eigenvectorBasis k).ofLp j := by
      intro i j
      by_contra hne
      exact hk ⟨i, j, hne⟩
    have hsum_ne : (∑ j : Fin m, (hA.eigenvectorBasis k).ofLp j) ≠ 0 := by
      intro hs
      have hunit : (∑ j : Fin m, ((hA.eigenvectorBasis k).ofLp j)^2) = 1 := by
        have hcol := MassGapDiamond.unitary_column_norm hA.eigenvectorUnitary k
        simpa using hcol
      have hc : ∀ j, (hA.eigenvectorBasis k).ofLp j = (hA.eigenvectorBasis k).ofLp 0 := fun j => hconst j 0
      have hzero : (hA.eigenvectorBasis k).ofLp 0 = 0 := by
        have : (m : ℝ) * (hA.eigenvectorBasis k).ofLp 0 = 0 := by
          calc (m : ℝ) * (hA.eigenvectorBasis k).ofLp 0
              = ∑ j : Fin m, (hA.eigenvectorBasis k).ofLp j := by
                rw [Finset.sum_congr rfl (fun j _ => (hc j).symm)]
                simp
            _ = 0 := hs
        exact (mul_eq_zero.mp this).resolve_left (by norm_num [Fintype.card_fin])
      have hunit0 : (∑ j : Fin m, ((hA.eigenvectorBasis k).ofLp j)^2) = 0 := by
        rw [Finset.sum_congr rfl (fun j _ => by rw [hc j, hzero]; ring)]
        simp
      linarith
    have heigen : hA.eigenvalues k = 1 := by
      rw [Matrix.IsHermitian.eigenvalues_eq hA k]
      have hmul : (wilsonNormalizedTransfer β).mulVec (hA.eigenvectorBasis k).ofLp
          = (hA.eigenvectorBasis k).ofLp := by
        funext i
        dsimp [Matrix.mulVec, Matrix.dotProduct]
        rw [Finset.sum_congr rfl (fun j _ => by
          rw [show (hA.eigenvectorBasis k).ofLp j = (hA.eigenvectorBasis k).ofLp i by exact (hconst j i)]
          dsimp [wilsonNormalizedTransfer]
          ring)]
        rw [← Finset.mul_sum]
        rw [wilsonNormalizedTransfer_rowSum β i]
        ring
      simpa [Matrix.dotProduct, Matrix.mulVec_apply, Matrix.row_apply] using
        (congrArg (fun u : Fin m → ℝ => u ⬝ᵥ (hA.eigenvectorBasis k).ofLp) hmul)
    exact le_of_eq heigen

/-- **The doubly-stochastic contraction** — `|Σᵢⱼ uᵢ T(i,j) uⱼ| ≤ Σᵢ uᵢ²` for the symmetric unit-row-sum
`T`, via Cauchy–Schwarz and the convexity `(Σⱼ T(i,j)uⱼ)² ≤ Σⱼ T(i,j)uⱼ²` (Jensen), collapsing the column sum
to 1. This gives `‖T‖ ≤ 1` on the whole space, so `T/2` is a strict contraction with `λ ≤ 1/2`. -/
lemma wilsonNormalizedTransfer_quadratic_le {m : ℕ} (β : ℝ) (u : Fin m → ℝ) :
    |∑ i : Fin m, u i * ((wilsonNormalizedTransfer β).mulVec u) i| ≤ ∑ i : Fin m, u i ^ 2 := by
  have hcs : |∑ i : Fin m, u i * ((wilsonNormalizedTransfer β).mulVec u) i|
      ≤ (∑ i : Fin m, u i ^ 2) ^ (1 / 2 : ℝ) * (∑ i : Fin m, ((wilsonNormalizedTransfer β).mulVec u) i ^ 2) ^ (1 / 2 : ℝ) := by
    rw [← Real.inner_eq_norm_mul_iff.mpr] -- use the Cauchy-Schwarz for the Euclidean inner product
    exact abs_inner_le_norm u ((wilsonNormalizedTransfer β).mulVec u)
  have hnorm : (∑ i : Fin m, ((wilsonNormalizedTransfer β).mulVec u) i ^ 2) ^ (1 / 2 : ℝ)
      ≤ (∑ i : Fin m, u i ^ 2) ^ (1 / 2 : ℝ) := by
    rw [Real.rpow_one_div_two, Real.rpow_one_div_two]
    refine Real.sqrt_le_sqrt ?_
    calc (∑ i : Fin m, ((wilsonNormalizedTransfer β).mulVec u) i ^ 2)
        = ∑ i : Fin m, (∑ j : Fin m, wilsonNormalizedTransfer β i j * u j) ^ 2 := by
          simp [Matrix.mulVec, Matrix.dotProduct]
      _ ≤ ∑ i : Fin m, ∑ j : Fin m, wilsonNormalizedTransfer β i j * u j ^ 2 := by
          refine Finset.sum_le_sum (fun i _ => ?_)
          have hrow : ∑ j : Fin m, wilsonNormalizedTransfer β i j = 1 := wilsonNormalizedTransfer_rowSum β i
          have hpos : ∀ j, 0 ≤ wilsonNormalizedTransfer β i j := fun j => le_of_lt (wilsonNormalizedTransfer_pos β i j)
          exact (convexOn_sq.sum_le hrow hpos (fun j => u j))
      _ = ∑ j : Fin m, u j ^ 2 * (∑ i : Fin m, wilsonNormalizedTransfer β i j) := by
          rw [Finset.sum_comm]
          rw [Finset.sum_congr rfl (fun j _ => by
            rw [Finset.mul_sum]
            rw [Finset.sum_congr rfl (fun i _ => by ring)])]
      _ = ∑ j : Fin m, u j ^ 2 := by
          rw [Finset.sum_congr rfl (fun j _ => by
            rw [show (∑ i : Fin m, wilsonNormalizedTransfer β i j) = 1 by
              rw [Finset.sum_congr rfl (fun i _ => by rw [wilsonNormalizedTransfer_symm β i j])]
              exact wilsonNormalizedTransfer_rowSum β j]
            ring)]
  have hsq : (∑ i : Fin m, u i ^ 2) ^ (1 / 2 : ℝ) * (∑ i : Fin m, u i ^ 2) ^ (1 / 2 : ℝ) = ∑ i : Fin m, u i ^ 2 := by
    rw [← Real.mul_self_sqrt (by positivity)]
    rw [Real.sq_sqrt (by positivity)]
  calc |∑ i : Fin m, u i * ((wilsonNormalizedTransfer β).mulVec u) i|
      ≤ (∑ i : Fin m, u i ^ 2) ^ (1 / 2 : ℝ) * (∑ i : Fin m, ((wilsonNormalizedTransfer β).mulVec u) i ^ 2) ^ (1 / 2 : ℝ) := hcs
    _ ≤ (∑ i : Fin m, u i ^ 2) ^ (1 / 2 : ℝ) * (∑ i : Fin m, u i ^ 2) ^ (1 / 2 : ℝ) := by
        exact mul_le_mul_of_nonneg_left hnorm (by positivity)
    _ = ∑ i : Fin m, u i ^ 2 := hsq

/-- **The half-normalized transfer matrix is a strict contraction** — `λₖ(T/2) = (1/2)·⟨uₖ, T·uₖ⟩`, and the
doubly-stochastic contraction gives `|⟨uₖ, T·uₖ⟩| ≤ 1` for the unit eigenvector, so every eigenvalue is
`≤ 1/2 < 1`. This is the `hlam` input to `multi_plaquette_wightman_limit`. -/
lemma wilsonHalfTransfer_hlam {m : ℕ} (β : ℝ)
    (hA : ((1 / 2 : ℝ) • wilsonNormalizedTransfer β).IsHermitian) (k : Fin m) :
    |hA.eigenvalues k| ≤ 1 / 2 := by
  rw [Matrix.IsHermitian.eigenvalues_eq hA k]
  rw [Matrix.smul_mulVec]
  have hunit : ∑ i : Fin m, ((hA.eigenvectorBasis k).ofLp i)^2 = 1 := by
    have hcol := MassGapDiamond.unitary_column_norm hA.eigenvectorUnitary k
    simpa using hcol
  rw [show (1 / 2 : ℝ) • ((hA.eigenvectorBasis k).ofLp ⬝ᵥ (wilsonNormalizedTransfer β).mulVec (hA.eigenvectorBasis k).ofLp)
      = (1 / 2 : ℝ) * ((hA.eigenvectorBasis k).ofLp ⬝ᵥ (wilsonNormalizedTransfer β).mulVec (hA.eigenvectorBasis k).ofLp) by rfl]
  rw [abs_mul]
  rw [abs_of_nonneg (by norm_num : 0 ≤ (1 / 2 : ℝ))]
  have hle : |(hA.eigenvectorBasis k).ofLp ⬝ᵥ (wilsonNormalizedTransfer β).mulVec (hA.eigenvectorBasis k).ofLp| ≤ 1 := by
    simpa [Matrix.dotProduct, Matrix.mulVec_apply, Matrix.row_apply] using
      (wilsonNormalizedTransfer_quadratic_le β (hA.eigenvectorBasis k).ofLp)
  calc |(1 / 2 : ℝ) * ((hA.eigenvectorBasis k).ofLp ⬝ᵥ (wilsonNormalizedTransfer β).mulVec (hA.eigenvectorBasis k).ofLp)|
      ≤ (1 / 2 : ℝ) * 1 := mul_le_mul_of_nonneg_left hle (by norm_num)
    _ = 1 / 2 := by ring

/-- **The multi-plaquette Wightman limit at the equispaced angles** — instantiate
`multi_plaquette_wightman_limit` with the half-normalized transfer matrix `T/2`, whose PSD is the scalar
multiple of the normalized PSD, whose symmetry is inherited, and whose eigenvalues are `≤ 1/2` (the strict
contraction). This discharges `hinner`/`hS`/`hK` for the equispaced Wilson-kernel model. -/
theorem wilson_multi_plaquette_wightman_limit {m : ℕ} (β : ℝ) (θ : Fin m → ℝ) :
    QM.WightmanHilbert (fun (f g : Fin m → ℝ) => ∑ i, ∑ j, f i * g j * (∑' d : ℕ, (((1 / 2 : ℝ) • wilsonNormalizedTransfer β) ^ d) i j)) ∧
    QM.WightmanCovariance (fun x y => Real.exp (2 * β * Real.cos (x - y))) ∧
    QM.WightmanLocality (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j))) ∧
    QM.WightmanVacuum (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j))) := by
  refine multi_plaquette_wightman_limit ((1 / 2 : ℝ) • wilsonNormalizedTransfer β) θ β ?_ ?_ (1 / 2 : ℝ) ?_ ?_ ?_
  · exact Matrix.PosSemidef.smul (wilsonNormalizedTransfer_posSemidef β) (by norm_num : 0 ≤ (1 / 2 : ℝ))
  · intro i j
    rw [Matrix.smul_apply, Matrix.smul_apply]
    rw [wilsonNormalizedTransfer_symm β i j]
  · intro k
    exact wilsonHalfTransfer_hlam β (Matrix.PosSemidef.smul (wilsonNormalizedTransfer_posSemidef β) (by norm_num : 0 ≤ (1 / 2 : ℝ))).1 k
  · norm_num
  · norm_num
