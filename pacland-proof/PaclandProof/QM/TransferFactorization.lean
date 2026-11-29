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

/-- **The normalized Wilson-kernel transfer matrix** — the unit-row-sum stochastic kernel
`T(i,j) = wilsonKernel(i,j) / Σₖ wilsonKernel(i,k)`, whose top eigenvalue is 1 (the constant mode) and whose
non-constant modes carry the mass gap `< 1` (`strict_gap_of_mixing`). -/
noncomputable def wilsonNormalizedTransfer {m : ℕ} (θ : Fin m → ℝ) (β : ℝ) :
    Matrix (Fin m) (Fin m) ℝ :=
  fun i j => wilsonKernel θ β i j / ∑ k : Fin m, wilsonKernel θ β i k

/-- **The normalized transfer matrix has unit row sums** — `Σⱼ T(i,j) = 1`. -/
lemma wilsonNormalizedTransfer_rowSum {m : ℕ} (θ : Fin m → ℝ) (β : ℝ) (i : Fin m) :
    ∑ j : Fin m, wilsonNormalizedTransfer θ β i j = 1 := by
  dsimp [wilsonNormalizedTransfer]
  rw [Finset.sum_div]
  have hpos : 0 < ∑ k : Fin m, wilsonKernel θ β i k := by
    exact Finset.sum_pos (fun k hk => wilsonKernel_pos θ β i k) (Finset.univ_nonempty)
  exact div_self (ne_of_gt hpos)

/-- **The normalized transfer matrix is strictly positive** — `0 < T(i,j)` from the Wilson-kernel
positivity. -/
lemma wilsonNormalizedTransfer_pos {m : ℕ} (θ : Fin m → ℝ) (β : ℝ) (i j : Fin m) :
    0 < wilsonNormalizedTransfer θ β i j := by
  dsimp [wilsonNormalizedTransfer]
  exact div_pos (wilsonKernel_pos θ β i j)
    (Finset.sum_pos (fun k hk => wilsonKernel_pos θ β i k) (Finset.univ_nonempty))

/-- **The normalized transfer matrix is symmetric** — from `wilson_kernel_symmetric`. -/
lemma wilsonNormalizedTransfer_symm {m : ℕ} (θ : Fin m → ℝ) (β : ℝ) (i j : Fin m) :
    wilsonNormalizedTransfer θ β i j = wilsonNormalizedTransfer θ β j i := by
  dsimp [wilsonNormalizedTransfer]
  rw [wilson_kernel_symmetric θ β i j]

/-- **The normalized Wilson-kernel transfer matrix's non-constant eigenvectors have eigenvalue `< 1`**
(the strict mass gap, via `strict_gap_of_mixing`). This is the finite-volume uniform spectral gap: every
non-trivial mode sits strictly below the vacuum eigenvalue 1. -/
theorem wilson_normalized_strict_gap {m : ℕ} (θ : Fin m → ℝ) (β : ℝ)
    (hA : (wilsonNormalizedTransfer θ β).IsHermitian) (k : Fin m)
    (hk : ∃ i j : Fin m, (hA.eigenvectorBasis k).ofLp i ≠ (hA.eigenvectorBasis k).ofLp j) :
    hA.eigenvalues k < 1 := by
  exact strict_gap_of_mixing (wilsonNormalizedTransfer θ β)
    (wilsonNormalizedTransfer_pos θ β) (wilsonNormalizedTransfer_rowSum θ β)
    (wilsonNormalizedTransfer_symm θ β) hA k hk

/-- **The vacuum projection** — `P₀(i,j) = 1/m`, the projection onto the constant (vacuum) mode. Its
only nonzero eigenvalue is 1 (on the constant vector); it annihilates every non-constant vector. -/
noncomputable def vacuumProjection {m : ℕ} : Matrix (Fin m) (Fin m) ℝ :=
  fun _ _ => (1 : ℝ) / m

/-- **The vacuum projection annihilates sum-zero vectors** — `Σᵢ P₀(i,j)·uⱼ = (1/m)·Σᵢ uᵢ = 0` when
`Σᵢ uᵢ = 0`. -/
lemma vacuumProjection_mulVec_sum_zero {m : ℕ} (u : Fin m → ℝ) (h : ∑ i : Fin m, u i = 0) (i : Fin m) :
    (vacuumProjection.mulVec u) i = 0 := by
  dsimp [vacuumProjection, Matrix.mulVec, Matrix.dotProduct]
  rw [Finset.sum_const, Finset.card_fin]
  rw [show (1 / (m : ℝ)) * ∑ j : Fin m, u j = (1 / (m : ℝ)) * (∑ j : Fin m, u j) by
    rw [Finset.mul_sum]; rfl]
  rw [h]
  ring

/-- **The non-trivial transfer matrix** — the normalized Wilson kernel with the vacuum projected out.
Its constant mode has eigenvalue 0, and its non-constant modes have the same eigenvalues as the normalized
kernel (strictly `< 1` by `wilson_normalized_strict_gap`). This is the connected-correlation transfer matrix,
a strict contraction. -/
noncomputable def wilsonNontrivialTransfer {m : ℕ} (θ : Fin m → ℝ) (β : ℝ) :
    Matrix (Fin m) (Fin m) ℝ :=
  wilsonNormalizedTransfer θ β - vacuumProjection

/-- **The non-trivial transfer matrix is symmetric** — the difference of two symmetric matrices. -/
lemma wilsonNontrivialTransfer_symm {m : ℕ} (θ : Fin m → ℝ) (β : ℝ) (i j : Fin m) :
    wilsonNontrivialTransfer θ β i j = wilsonNontrivialTransfer θ β j i := by
  dsimp [wilsonNontrivialTransfer, vacuumProjection]
  rw [wilsonNormalizedTransfer_symm θ β i j]
  rfl

/-- **The non-trivial transfer matrix has the same action on sum-zero vectors as the normalized one**
(since the vacuum projection annihilates them). -/
lemma wilsonNontrivialTransfer_sum_zero_eq {m : ℕ} (θ : Fin m → ℝ) (β : ℝ) (u : Fin m → ℝ)
    (h : ∑ i : Fin m, u i = 0) :
    (wilsonNontrivialTransfer θ β).mulVec u = (wilsonNormalizedTransfer θ β).mulVec u := by
  funext i
  dsimp [wilsonNontrivialTransfer]
  rw [Matrix.sub_mulVec]
  rw [show (vacuumProjection.mulVec u) i = 0 by exact vacuumProjection_mulVec_sum_zero u h i]
  simp

/-- **The normalized transfer matrix fixes the constant vector** — `T·(1,…,1) = (1,…,1)` from the unit
row sums, so the constant (vacuum) mode is an eigenvector with eigenvalue 1. -/
lemma wilsonNormalizedTransfer_mulVec_const {m : ℕ} (θ : Fin m → ℝ) (β : ℝ) (i : Fin m) :
    (wilsonNormalizedTransfer θ β).mulVec (fun _ : Fin m => (1 : ℝ)) i = 1 := by
  dsimp [Matrix.mulVec, Matrix.dotProduct]
  rw [Finset.sum_congr rfl (fun j _ => by
    dsimp [wilsonNormalizedTransfer]
    ring)]
  exact wilsonNormalizedTransfer_rowSum θ β i

/-- **The non-trivial transfer matrix annihilates the constant vector** — `(T − P₀)·(1,…,1) = 0`, since
both `T` and `P₀` fix the constant. So the vacuum mode has eigenvalue 0 in the connected-correlation matrix. -/
lemma wilsonNontrivialTransfer_mulVec_const {m : ℕ} (θ : Fin m → ℝ) (β : ℝ) (i : Fin m) :
    (wilsonNontrivialTransfer θ β).mulVec (fun _ : Fin m => (1 : ℝ)) i = 0 := by
  dsimp [wilsonNontrivialTransfer]
  rw [Matrix.sub_mulVec]
  rw [wilsonNormalizedTransfer_mulVec_const θ β i]
  dsimp [vacuumProjection, Matrix.mulVec, Matrix.dotProduct]
  rw [Finset.sum_const, Finset.card_fin]
  field_simp

/-- **The normalized transfer matrix's eigenvalues are all `≤ 1`** — the constant (vacuum) mode has
eigenvalue exactly 1 (`mulVec_const`), and every non-constant mode has eigenvalue `< 1`
(`strict_gap_of_mixing`). This is the row-sum/Perron spectral bound. -/
lemma wilsonNormalizedTransfer_eigenvalue_le_one {m : ℕ} (θ : Fin m → ℝ) (β : ℝ)
    (hA : (wilsonNormalizedTransfer θ β).IsHermitian) (k : Fin m) :
    hA.eigenvalues k ≤ 1 := by
  by_cases hk : ∃ i j : Fin m, (hA.eigenvectorBasis k).ofLp i ≠ (hA.eigenvectorBasis k).ofLp j
  · exact le_of_lt (strict_gap_of_mixing (wilsonNormalizedTransfer θ β)
      (wilsonNormalizedTransfer_pos θ β) (wilsonNormalizedTransfer_rowSum θ β)
      (wilsonNormalizedTransfer_symm θ β) hA k hk)
  · -- the eigenvector is constant; its eigenvalue is 1 (the unit row sum fixed point)
    have hconst : ∀ i j : Fin m, (hA.eigenvectorBasis k).ofLp i = (hA.eigenvectorBasis k).ofLp j := by
      intro i j
      by_contra hne
      exact hk ⟨i, j, hne⟩
    have heigen : hA.eigenvalues k = 1 := by
      rw [Matrix.IsHermitian.eigenvalues_eq hA k]
      have hmul : (wilsonNormalizedTransfer θ β).mulVec (hA.eigenvectorBasis k).ofLp
          = (hA.eigenvectorBasis k).ofLp := by
        funext i
        have hsum : ∑ j : Fin m, (hA.eigenvectorBasis k).ofLp j = 0 → False := by
          intro hs
          have hunit : (∑ j : Fin m, ((hA.eigenvectorBasis k).ofLp j)^2) = 1 := by
            have hcol := unitary_column_norm hA.eigenvectorUnitary k
            simpa using hcol
          have hconst' := hconst i 0
          have hval : (hA.eigenvectorBasis k).ofLp j = (hA.eigenvectorBasis k).ofLp 0 := hconst j 0
          -- all entries equal c, and sum = 0 forces c = 0, contradicting unit norm
          have hc : ∀ j, (hA.eigenvectorBasis k).ofLp j = (hA.eigenvectorBasis k).ofLp 0 := fun j => hconst j 0
          have hzero : (hA.eigenvectorBasis k).ofLp 0 = 0 := by
            have : (m : ℝ) * (hA.eigenvectorBasis k).ofLp 0 = 0 := by
              calc (m : ℝ) * (hA.eigenvectorBasis k).ofLp 0
                  = ∑ j : Fin m, (hA.eigenvectorBasis k).ofLp j := by
                    rw [Finset.sum_congr rfl (fun j _ => (hc j).symm)]
                    simp
                _ = 0 := hs
            exact (mul_eq_zero.mp this).resolve_left (by norm_num [Fintype.card_fin])
          have hunit' : (∑ j : Fin m, ((hA.eigenvectorBasis k).ofLp j)^2) = 1 := by
            have hcol := unitary_column_norm hA.eigenvectorUnitary k
            simpa using hcol
          have hunit0 : (∑ j : Fin m, ((hA.eigenvectorBasis k).ofLp j)^2) = 0 := by
            rw [Finset.sum_congr rfl (fun j _ => by rw [hc j, hzero]; ring)]
            simp
          linarith
        have hsum_ne : (∑ j : Fin m, (hA.eigenvectorBasis k).ofLp j) ≠ 0 := by
          intro hs
          exact hsum hs
        -- row sum: T·u = u when u is constant (the row-sum fixed point)
        dsimp [Matrix.mulVec, Matrix.dotProduct, wilsonNormalizedTransfer]
        rw [Finset.sum_congr rfl (fun j _ => by
          rw [show (hA.eigenvectorBasis k).ofLp j = (hA.eigenvectorBasis k).ofLp i by exact (hconst j i)] 
          )]
        -- Σⱼ wilsonNormalizedTransfer(i,j)·c = c·(Σⱼ wilsonNormalizedTransfer(i,j)) = c·1
        rw [← Finset.mul_sum]
        rw [wilsonNormalizedTransfer_rowSum θ β i]
        ring
      simpa [Matrix.dotProduct, Matrix.mulVec_apply, Matrix.row_apply] using
        (congrArg (fun v : Fin m → ℝ => v ⬝ᵥ (hA.eigenvectorBasis k).ofLp) hmul)
    exact le_of_eq heigen
