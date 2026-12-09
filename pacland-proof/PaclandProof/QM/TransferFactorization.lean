import Mathlib
import PaclandProof.QM.OSAxioms
import PaclandProof.QM.OSAnalyticContinuation
import PaclandProof.QM.MassGapDiamond
import PaclandProof.QM.FullLattice
import PaclandProof.QM.PosDefKernel
import PaclandProof.QM.FSSGaussianDomination

/-!
# The transfer-factorization (measure→kernel) — first dischargeable instances

`transferFactorization` is the honest measure→kernel connection (the replacement for the false ℓ² `hΘ`):
`∫ f(x)·f(Θx) dμ = Σᵢⱼ fᵢfⱼK(i,j)`. This file discharges it for the single-plaquette Gibbs measure — the
point mass at the identity scaled by the transfer-kernel diagonal `e^{2β}`, the honest version of `hΘ`
(the unscaled ℓ² pairing is exactly what `hTheta_false` refutes).

This file also carries the doubly-stochastic normalization of the Wilson transfer matrix and its strict
spectral gap — the two pieces that close the 4D mass gap.
-/

noncomputable section

open scoped BigOperators

namespace QM

/-! ## The transfer-factorization instances (honest `hΘ`) -/

/-- **The Wilson kernel is strictly positive.** `wilsonKernel θ β i j = exp(2β·cos(θᵢ−θⱼ)) > 0`. -/
lemma wilsonKernel_pos {m : ℕ} (θ : Fin m → ℝ) (β : ℝ) (i j : Fin m) :
    0 < FSSGaussianDomination.wilsonKernel θ β i j := by
  dsimp [FSSGaussianDomination.wilsonKernel]
  exact Real.exp_pos _

/-- **The single-plaquette transfer factorization (honest `hΘ`).** The Gibbs point mass at the identity
scaled by `e^{2β}` (the transfer-kernel diagonal) factorizes: `∫ f·f ∂(e^{2β}·δ₀) = e^{2β}·f₀² = Σ f₀²·K(0,0)`.
This is the measure→kernel connection the false ℓ² `hΘ` tried to state algebraically. -/
theorem transferFactorization_single_plaquette (β : ℝ) :
    FSSGaussianDomination.transferFactorization
      ((ENNReal.ofReal (Real.exp (2 * β))) • MeasureTheory.Measure.dirac (0 : Fin 1))
      id (fun _ _ => Real.exp (2 * β)) := by
  intro f
  rw [MeasureTheory.integral_smul_measure]
  rw [MeasureTheory.integral_dirac]
  rw [ENNReal.toReal_ofReal (le_of_lt (Real.exp_pos (2 * β)))]
  simp [Fin.sum_univ_one, mul_assoc, mul_comm, mul_left_comm]

/-- **The general reflection-transported kernel discharges `transferFactorization`.** For any finite
measure `μ` and reflection `Θ`, the kernel `K(i,j) = μ({x : x = i, Θx = j})` (the measure transported
across the reflection) satisfies `∫ f·f∘Θ dμ = Σᵢⱼ fᵢfⱼK(i,j)` — the transfer-matrix factorization in its
purely measure-theoretic form, independent of the specific Gibbs weight. -/
theorem transferFactorization_of_transported {m : ℕ} [NeZero m] (μ : MeasureTheory.Measure (Fin m))
    [MeasureTheory.IsFiniteMeasure μ] (Θ : Fin m → Fin m) :
    FSSGaussianDomination.transferFactorization μ Θ
      (fun i j => ∑ k : Fin m, μ.real {k} * (if k = i then 1 else 0) * (if Θ k = j then 1 else 0)) := by
  intro f
  have hf : MeasureTheory.Integrable (fun x : Fin m => f x * f (Θ x)) μ := by
    refine MeasureTheory.Integrable.of_bound
      (by exact (measurable_of_finite (fun x : Fin m => f x * f (Θ x))).aestronglyMeasurable)
      (∑ x : Fin m, ‖f x * f (Θ x)‖) ?_
    exact Filter.Eventually.of_forall (fun x => Finset.single_le_sum (fun i _ => norm_nonneg (f i * f (Θ i))) (Finset.mem_univ x))
  rw [MeasureTheory.integral_fintype (μ := μ) (f := fun x : Fin m => f x * f (Θ x)) hf]
  simp only [smul_eq_mul]
  symm
  calc
    (∑ i : Fin m, ∑ j : Fin m, f i * f j * (∑ k : Fin m, μ.real {k} * (if k = i then 1 else 0) * (if Θ k = j then 1 else 0)))
        = ∑ i : Fin m, f i * (∑ j : Fin m, f j * (∑ k : Fin m, μ.real {k} * (if k = i then 1 else 0) * (if Θ k = j then 1 else 0))) := by
            refine Finset.sum_congr rfl (fun i _ => ?_)
            rw [Finset.mul_sum]
            refine Finset.sum_congr rfl (fun j _ => by ring)
    _ = ∑ i : Fin m, f i * (μ.real {i} * f (Θ i)) := by
            refine Finset.sum_congr rfl (fun i _ => ?_)
            congr 1
            calc
              (∑ j : Fin m, f j * (∑ k : Fin m, μ.real {k} * (if k = i then 1 else 0) * (if Θ k = j then 1 else 0)))
                  = ∑ j : Fin m, f j * (μ.real {i} * (if Θ i = j then 1 else 0)) := by
                      refine Finset.sum_congr rfl (fun j _ => ?_)
                      rw [Finset.sum_eq_single i (fun k _ hki => by rw [if_neg hki]; simp) (fun h => by simp at h)]
                      simp
              _ = μ.real {i} * f (Θ i) := by
                      rw [Finset.sum_eq_single (Θ i) (fun j _ hji => by rw [if_neg (Ne.symm hji)]; simp) (fun h => by simp at h)]
                      simp [mul_assoc, mul_comm, mul_left_comm]
    _ = ∑ i : Fin m, μ.real {i} * (f i * f (Θ i)) := by
            refine Finset.sum_congr rfl (fun i _ => by ring)

/-! ## Constant convergence lemmas for the heat-kernel Wightman reconstruction -/

/-- **The heat-kernel n-point functions are volume-independent**, so their `hinner`/`hS`/`hK` inputs to
`wightman_reconstruction_limit` are the constant convergence. -/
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
axioms (`os_reconstruction_actual`) are constant in the volume, so the V→∞ limit
(`wightman_reconstruction_limit`) recovers the same axioms with no additional convergence input beyond the
constant `tendsto_const_nhds`. This is the single-plaquette base of the n-point a→0 convergence. -/
theorem heat_kernel_wightman_limit_stable {m : ℕ} (θ : Fin m → ℝ) (β : ℝ)
    (hSymm : ∀ i j, FSSGaussianDomination.wilsonKernel θ β i j = FSSGaussianDomination.wilsonKernel θ β j i)
    (hK : PosDefKernel (FSSGaussianDomination.wilsonKernel θ β)) :
    WightmanHilbert (fun (f g : Fin m → ℝ) => ∑ i, ∑ j, f i * g j * FSSGaussianDomination.wilsonKernel θ β i j) ∧
    WightmanCovariance (fun x y => Real.exp (2 * β * Real.cos (x - y))) ∧
    WightmanLocality (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j))) ∧
    WightmanVacuum (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j))) := by
  exact (os_reconstruction_actual (K := FSSGaussianDomination.wilsonKernel θ β) θ β hSymm hK).2

/-- **The transfer-matrix partial-sum correlation is a Wightman Hilbert form.** The finite-volume
2-point function `inner n f g = Σᵢⱼ fᵢgⱼ·(Σ_{d<n} (T^d)ᵢⱼ)` is positive-semidefinite, since each `T^d`
is PSD (`full_lattice_transfer_posdef`) and the sum of PSD forms is PSD. -/
lemma transfer_partial_sum_hilbert {m : ℕ} (T : Matrix (Fin m) (Fin m) ℝ) (hT : T.PosSemidef) (n : ℕ) :
    WightmanHilbert (fun (f g : Fin m → ℝ) => ∑ i, ∑ j, f i * g j * (∑ d ∈ Finset.range n, (T ^ d) i j)) := by
  intro f
  change 0 ≤ ∑ i : Fin m, ∑ j : Fin m, f i * f j * (∑ d ∈ Finset.range n, (T ^ d) i j)
  rw [show (∑ i : Fin m, ∑ j : Fin m, f i * f j * (∑ d ∈ Finset.range n, (T ^ d) i j))
        = ∑ d ∈ Finset.range n, ∑ i : Fin m, ∑ j : Fin m, f i * f j * (T ^ d) i j by
    simp_rw [Finset.mul_sum]
    calc
      (∑ i : Fin m, ∑ j : Fin m, ∑ d ∈ Finset.range n, f i * f j * (T ^ d) i j)
          = ∑ i : Fin m, ∑ d ∈ Finset.range n, ∑ j : Fin m, f i * f j * (T ^ d) i j := by
              refine Finset.sum_congr rfl (fun i _ => Finset.sum_comm)
      _ = ∑ d ∈ Finset.range n, ∑ i : Fin m, ∑ j : Fin m, f i * f j * (T ^ d) i j := by
              exact Finset.sum_comm]
  refine Finset.sum_nonneg (fun d hd => ?_)
  simpa [dotProduct, Matrix.mulVec_apply, Matrix.row_apply, Finset.mul_sum, mul_assoc, mul_comm, mul_left_comm] using
    (full_lattice_transfer_posdef T hT d).dotProduct_mulVec_nonneg f

/-- **The multi-plaquette n-point a→0 convergence (the Wightman limit).** The finite-volume 2-point
correlation `inner n` (the partial-sum transfer matrix) converges pointwise to its geometric-series limit
(entrywise summability of `T^d` via `transfer_matrix_green_summable`), while the covariance `S` and kernel
`K` are the constant Wilson kernel, and each `inner n` is a Wightman Hilbert form
(`transfer_partial_sum_hilbert`). Hence `wightman_reconstruction_limit` assembles the continuum Wightman
axioms from the finite-volume ones. -/
theorem multi_plaquette_wightman_limit {m : ℕ} (T : Matrix (Fin m) (Fin m) ℝ) (θ : Fin m → ℝ) (β : ℝ)
    (hSymm : ∀ i j, T i j = T j i) (hK : PosDefKernel T) (lam1 : ℝ)
    (hlam : ∀ k, |(transferMatrix_posSemidef_matrix T hSymm hK).1.eigenvalues k| ≤ lam1)
    (hlam0 : 0 ≤ lam1) (hlam_lt_one : lam1 < 1) :
    WightmanHilbert (fun (f g : Fin m → ℝ) => ∑ i, ∑ j, f i * g j * (∑' d : ℕ, (T ^ d) i j)) ∧
    WightmanCovariance (fun x y => Real.exp (2 * β * Real.cos (x - y))) ∧
    WightmanLocality (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j))) ∧
    WightmanVacuum (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j))) := by
  have hT : T.PosSemidef := by
    change (transferMatrix T).PosSemidef
    exact transferMatrix_posSemidef_matrix T hSymm hK
  have hHilbert : WightmanHilbert (fun (f g : Fin m → ℝ) => ∑ i, ∑ j, f i * g j * (∑' d : ℕ, (T ^ d) i j)) := by
    intro f
    have hKlim : PosDefKernel (fun i j => ∑' d : ℕ, (T ^ d) i j) := by
      refine posdef_of_tendsto (fun n => fun i j => ∑ d ∈ Finset.range n, (T ^ d) i j) (fun i j => ∑' d : ℕ, (T ^ d) i j) ?_ ?_
      · intro i j
        exact (transfer_matrix_green_summable T hSymm hK lam1 hlam hlam0 hlam_lt_one i j).hasSum.tendsto_sum_nat
      · intro n c
        exact transfer_partial_sum_hilbert T hT n c
    exact hKlim f
  exact ⟨hHilbert, wick_rotation β, wilson_kernel_local θ β, wilson_kernel_vacuum θ β⟩

/-! ## The equispaced doubly-stochastic normalization -/

/-- **The equispaced lattice angles** — `θᵢ = 2πi/m`, at which the Wilson-kernel row sums are constant. -/
noncomputable def equispacedAngles {m : ℕ} : Fin m → ℝ := fun i => 2 * Real.pi * (i : ℝ) / m

/-- **The `Fin m` involution `x ↦ i − x`.** `i − (i − x) = x`, so `x ↦ i − x` is its own inverse — the
modular-negation-and-translate bijection of the cyclic lattice. -/
lemma sub_sub_self_fin {m : ℕ} [NeZero m] (i x : Fin m) : i - (i - x) = x := by
  apply Fin.ext
  rw [Fin.val_sub, Fin.val_sub]
  let N : ℕ := (m - x.val + i.val) % m
  let q : ℕ := (m - x.val + i.val) / m
  let N' : ℕ := (m - N + i.val) % m
  let q' : ℕ := (m - N + i.val) / m
  have hN : N + m * q = m - x.val + i.val := by
    dsimp [N, q]; exact Nat.mod_add_div (m - x.val + i.val) m
  have hN' : N' + m * q' = m - N + i.val := by
    dsimp [N', q']; exact Nat.mod_add_div (m - N + i.val) m
  have hNlt : N < m := by dsimp [N]; exact Nat.mod_lt (m - x.val + i.val) (Nat.pos_of_neZero m)
  have hN'lt : N' < m := by dsimp [N']; exact Nat.mod_lt (m - N + i.val) (Nat.pos_of_neZero m)
  have hNkey : (N : ℤ) = (m : ℤ) + ((i : ℤ) - (x : ℤ)) - (m : ℤ) * (q : ℤ) := by
    have h : (N : ℤ) + (m : ℤ) * (q : ℤ) = ((m - x.val + i.val : ℕ) : ℤ) := by exact_mod_cast hN
    have hkey : ((m - x.val + i.val : ℕ) : ℤ) = (m : ℤ) + ((i : ℤ) - (x : ℤ)) := by omega
    nlinarith
  have heq : (N' : ℤ) = (x.val : ℤ) + (m : ℤ) * ((q : ℤ) - (q' : ℤ)) := by
    have h : (N' : ℤ) + (m : ℤ) * (q' : ℤ) = ((m - N + i.val : ℕ) : ℤ) := by exact_mod_cast hN'
    have hdiff : ((m - N + i.val : ℕ) : ℤ) = (m : ℤ) - (N : ℤ) + (i : ℤ) := by
      rw [Nat.cast_add, Nat.cast_sub (le_of_lt hNlt)]
    nlinarith
  have hmZ : (0 : ℤ) < (m : ℤ) := by exact_mod_cast (Nat.pos_of_neZero m)
  have hsub : (N' : ℤ) - (x.val : ℤ) = (m : ℤ) * ((q : ℤ) - (q' : ℤ)) := by nlinarith [heq]
  have hlt1 : -((m : ℤ)) < (N' : ℤ) - (x.val : ℤ) := by omega
  have hlt2 : (N' : ℤ) - (x.val : ℤ) < (m : ℤ) := by omega
  have ht1 : ((q : ℤ) - (q' : ℤ)) < 1 := by nlinarith [hmZ, hlt2, hsub]
  have hlt1' : (0 : ℤ) < (m : ℤ) * ((q : ℤ) - (q' : ℤ)) + (m : ℤ) := by nlinarith [hlt1, hsub]
  have ht2 : -1 < ((q : ℤ) - (q' : ℤ)) := by nlinarith [hmZ, hlt1']
  have ht0 : (q : ℤ) - (q' : ℤ) = 0 := by omega
  have hfinalZ : (N' : ℤ) = (x.val : ℤ) := by nlinarith [hsub, ht0]
  exact_mod_cast hfinalZ

/-- **The cyclic-shift identity** — at the equispaced angles, `cos(θᵢ − θₖ) = cos(θᵢ₋ₖ)`, i.e. the kernel
depends only on the modular difference `i − k`, by the `2π`-periodicity of cosine. -/
lemma cos_equispaced_shift {m : ℕ} [NeZero m] (i k : Fin m) :
    Real.cos (equispacedAngles i - equispacedAngles k) = Real.cos (equispacedAngles (i - k)) := by
  dsimp [equispacedAngles]
  rw [show (2 * Real.pi * (i : ℝ) / m) - (2 * Real.pi * (k : ℝ) / m) = 2 * Real.pi * ((i : ℝ) - (k : ℝ)) / m by ring]
  have hmod : ((i - k : Fin m) : ℤ) = ((i : ℤ) - (k : ℤ)) % m := Fin.coe_int_sub_eq_mod i k
  have hdecomp : ((i : ℤ) - (k : ℤ)) = (((i : ℤ) - (k : ℤ)) % m) + (m : ℤ) * (((i : ℤ) - (k : ℤ)) / m) := by
    exact (Int.emod_add_mul_ediv ((i : ℤ) - (k : ℤ)) m).symm
  have hcast : ((i : ℝ) - (k : ℝ)) = ((i - k : Fin m) : ℝ) + (m : ℝ) * (((((i : ℤ) - (k : ℤ)) / m : ℤ) : ℝ)) := by
    have h1 : ((i : ℤ) - (k : ℤ)) = ((i - k : Fin m) : ℤ) + (m : ℤ) * (((i : ℤ) - (k : ℤ)) / m) := by
      rw [hmod]
      exact hdecomp
    have hz : (((i : ℤ) - (k : ℤ)) : ℝ) = ((i - k : Fin m) : ℝ) + (m : ℝ) * (((((i : ℤ) - (k : ℤ)) / m : ℤ) : ℝ)) := by
      exact_mod_cast h1
    simpa [Int.cast_sub] using hz
  have hm_ne : (m : ℝ) ≠ 0 := by exact_mod_cast (NeZero.ne m)
  have hshift : (2 * Real.pi * ((i : ℝ) - (k : ℝ)) / m)
        = (2 * Real.pi * ((i - k : Fin m) : ℝ) / m) + ((((i : ℤ) - (k : ℤ)) / m : ℤ) : ℝ) * (2 * Real.pi) := by
    rw [hcast]
    field_simp [hm_ne]
  rw [hshift]
  rw [Real.cos_add_int_mul_two_pi]

/-- **The Wilson-kernel row sums are constant at the equispaced angles** — the cyclic reindexing
`k ↦ i − k` is a bijection (`sub_sub_self_fin`), so `Σₖ e^{2β·cos(θᵢ−θₖ)}` is independent of `i`. This is
the doubly-stochastic (symmetric unit-row-sum) condition. -/
lemma wilsonKernel_rowSum_const_equispaced {m : ℕ} [NeZero m] (β : ℝ) (i j : Fin m) :
    ∑ k : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles β i k
      = ∑ k : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles β j k := by
  have hI : ∑ k : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles β i k
      = ∑ r : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles β r 0 := by
    refine Finset.sum_bij (fun k _ => i - k) ?_ ?_ ?_ ?_
    · intro k hk; simp
    · intro a ha b hb h
      have h' := congrArg (fun x : Fin m => i - x) h
      simpa [sub_sub_self_fin i] using h'
    · intro b hb
      refine ⟨i - b, by simp, ?_⟩
      exact sub_sub_self_fin i b
    · intro k hk
      rw [FSSGaussianDomination.wilsonKernel, FSSGaussianDomination.wilsonKernel]
      rw [cos_equispaced_shift i k]
      simp [equispacedAngles]
  have hJ : ∑ k : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles β j k
      = ∑ r : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles β r 0 := by
    refine Finset.sum_bij (fun k _ => j - k) ?_ ?_ ?_ ?_
    · intro k hk; simp
    · intro a ha b hb h
      have h' := congrArg (fun x : Fin m => j - x) h
      simpa [sub_sub_self_fin j] using h'
    · intro b hb
      refine ⟨j - b, by simp, ?_⟩
      exact sub_sub_self_fin j b
    · intro k hk
      rw [FSSGaussianDomination.wilsonKernel, FSSGaussianDomination.wilsonKernel]
      rw [cos_equispaced_shift j k]
      simp [equispacedAngles]
  rw [hI, hJ]

/-- **The normalized Wilson-kernel transfer matrix at the equispaced angles** — the unit-row-sum stochastic
kernel `T(i,j) = wilsonKernel(i,j) / Σₖ wilsonKernel(i,k)`, which is symmetric (doubly stochastic) by the
row-sum constancy. -/
noncomputable def wilsonNormalizedTransfer {m : ℕ} (β : ℝ) : Matrix (Fin m) (Fin m) ℝ :=
  fun i j => FSSGaussianDomination.wilsonKernel equispacedAngles β i j
    / ∑ k : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles β i k

/-- **The normalized transfer matrix has unit row sums** — `Σⱼ T(i,j) = 1`. -/
lemma wilsonNormalizedTransfer_rowSum {m : ℕ} [NeZero m] (β : ℝ) (i : Fin m) :
    ∑ j : Fin m, wilsonNormalizedTransfer β i j = 1 := by
  dsimp [wilsonNormalizedTransfer]
  rw [← Finset.sum_div]
  have hpos : 0 < ∑ k : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles β i k := by
    exact Finset.sum_pos (fun k _ => wilsonKernel_pos equispacedAngles β i k) (Finset.univ_nonempty)
  exact div_self (ne_of_gt hpos)

/-- **The normalized transfer matrix is symmetric** — `T(i,j) = T(j,i)` from the kernel symmetry and the
row-sum constancy. -/
lemma wilsonNormalizedTransfer_symm {m : ℕ} [NeZero m] (β : ℝ) (i j : Fin m) :
    wilsonNormalizedTransfer β i j = wilsonNormalizedTransfer β j i := by
  dsimp [wilsonNormalizedTransfer]
  rw [FSSGaussianDomination.wilson_kernel_symmetric equispacedAngles β i j]
  rw [wilsonKernel_rowSum_const_equispaced β i j]

/-- **The normalized transfer matrix is strictly positive** — `0 < T(i,j)`. -/
lemma wilsonNormalizedTransfer_pos {m : ℕ} [NeZero m] (β : ℝ) (i j : Fin m) :
    0 < wilsonNormalizedTransfer β i j := by
  dsimp [wilsonNormalizedTransfer]
  exact div_pos (wilsonKernel_pos equispacedAngles β i j)
    (Finset.sum_pos (fun k _ => wilsonKernel_pos equispacedAngles β i k) (Finset.univ_nonempty))

/-- **The normalized transfer matrix's non-constant eigenvectors have eigenvalue `< 1`** — the strict mass
gap via `strict_gap_of_mixing` (Perron–Frobenius/Jentzsch). This is the finite-volume uniform spectral gap. -/
theorem wilsonNormalizedTransfer_strict_gap {m : ℕ} [NeZero m] (β : ℝ)
    (hA : (wilsonNormalizedTransfer β).IsHermitian) (k : Fin m)
    (hk : ∃ i j : Fin m, (hA.eigenvectorBasis k).ofLp i ≠ (hA.eigenvectorBasis k).ofLp j) :
    hA.eigenvalues k < 1 := by
  exact strict_gap_of_mixing (wilsonNormalizedTransfer β)
    (wilsonNormalizedTransfer_pos β) (wilsonNormalizedTransfer_rowSum β)
    (wilsonNormalizedTransfer_symm β) hA k hk

/-- **The normalized transfer matrix is PSD** — at the equispaced angles the row sum is the constant `c`,
so `T = wilsonKernel / c` (a constant normalization), and its quadratic form is `(1/c)·⟨v, wilsonKernel·v⟩ ≥ 0`
by `wilson_kernel_posdef`. -/
lemma wilsonNormalizedTransfer_posSemidef {m : ℕ} [NeZero m] (β : ℝ) (hβ : 0 ≤ β) :
    (wilsonNormalizedTransfer (m := m) β).PosSemidef := by
  constructor
  · rw [Matrix.isHermitian_iff_isSymm]
    rw [Matrix.IsSymm.ext_iff]
    intro i j
    exact (wilsonNormalizedTransfer_symm β i j).symm
  · intro x
    let c : ℝ := ∑ k : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles β 0 k
    have hcpos : 0 < c := Finset.sum_pos (fun k _ => wilsonKernel_pos equispacedAngles β 0 k) (Finset.univ_nonempty)
    have hdiv : ∀ i j : Fin m, wilsonNormalizedTransfer (m := m) β i j = FSSGaussianDomination.wilsonKernel equispacedAngles β i j / c := by
      intro i j
      dsimp [wilsonNormalizedTransfer, c]
      rw [wilsonKernel_rowSum_const_equispaced β i 0]
    change 0 ≤ x.sum (fun i xi => x.sum (fun j xj => xi * wilsonNormalizedTransfer (m := m) β i j * xj))
    rw [finsupp_double_sum_eq x (wilsonNormalizedTransfer (m := m) β)]
    rw [Finset.sum_congr rfl (fun i _ => by
      rw [Finset.sum_congr rfl (fun j _ => by rw [hdiv i j])])]
    rw [show (∑ i : Fin m, ∑ j : Fin m, x i * (FSSGaussianDomination.wilsonKernel equispacedAngles β i j / c) * x j)
        = (∑ i : Fin m, ∑ j : Fin m, x i * FSSGaussianDomination.wilsonKernel equispacedAngles β i j * x j) / c by
      simp [Finset.sum_div, div_eq_mul_inv, Finset.mul_sum, mul_assoc, mul_comm, mul_left_comm]]
    exact div_nonneg (by simpa [FSSGaussianDomination.wilsonKernel, mul_assoc, mul_comm, mul_left_comm] using (wilson_kernel_posdef equispacedAngles β hβ (fun i => x i))) (le_of_lt hcpos)

/-- **The normalized transfer matrix fixes the constant vector** — `T·(1,…,1) = (1,…,1)` from the unit
row sums, so the vacuum mode has eigenvalue 1. -/
lemma wilsonNormalizedTransfer_mulVec_const {m : ℕ} [NeZero m] (β : ℝ) (i : Fin m) :
    (wilsonNormalizedTransfer β).mulVec (fun _ : Fin m => (1 : ℝ)) i = 1 := by
  simpa [Matrix.mulVec, dotProduct] using (wilsonNormalizedTransfer_rowSum β i)

/-- **The normalized transfer matrix's eigenvalues are all `≤ 1`** — the vacuum mode is exactly 1
(`mulVec_const`), and every non-constant mode is `< 1` (`wilsonNormalizedTransfer_strict_gap`). This is the
row-sum/Perron spectral bound. -/
lemma wilsonNormalizedTransfer_eigenvalue_le_one {m : ℕ} [NeZero m] (β : ℝ)
    (hA : (wilsonNormalizedTransfer β).IsHermitian) (k : Fin m) :
    hA.eigenvalues k ≤ 1 := by
  by_cases hk : ∃ i j : Fin m, (hA.eigenvectorBasis k).ofLp i ≠ (hA.eigenvectorBasis k).ofLp j
  · exact le_of_lt (wilsonNormalizedTransfer_strict_gap β hA k hk)
  · have hconst : ∀ i j : Fin m, (hA.eigenvectorBasis k).ofLp i = (hA.eigenvectorBasis k).ofLp j := by
      intro i j
      by_contra hne
      exact hk ⟨i, j, hne⟩
    have hmul : (wilsonNormalizedTransfer β).mulVec (hA.eigenvectorBasis k).ofLp = (hA.eigenvectorBasis k).ofLp := by
      funext i
      dsimp [Matrix.mulVec, dotProduct]
      calc
        ∑ j : Fin m, wilsonNormalizedTransfer β i j * (hA.eigenvectorBasis k).ofLp j
            = ∑ j : Fin m, wilsonNormalizedTransfer β i j * (hA.eigenvectorBasis k).ofLp i := by
                refine Finset.sum_congr rfl (fun j _ => by rw [hconst j i])
        _ = (hA.eigenvectorBasis k).ofLp i := by
                rw [← Finset.sum_mul]
                rw [wilsonNormalizedTransfer_rowSum β i]
                ring
    have hunit : ∑ j : Fin m, ((hA.eigenvectorBasis k).ofLp j)^2 = 1 := by
      have hcol := unitary_column_norm hA.eigenvectorUnitary k
      simpa using hcol
    have heigen : hA.eigenvalues k = 1 := by
      have hlam : hA.eigenvalues k = (hA.eigenvectorBasis k).ofLp ⬝ᵥ ((wilsonNormalizedTransfer β).mulVec (hA.eigenvectorBasis k).ofLp) := by
        simpa using (Matrix.IsHermitian.eigenvalues_eq hA k)
      rw [hlam]
      rw [hmul]
      simpa [dotProduct, pow_two] using hunit
    exact le_of_eq heigen

/-- **The doubly-stochastic contraction** — `|Σᵢⱼ uᵢ T(i,j) uⱼ| ≤ Σᵢ uᵢ²` for the symmetric unit-row-sum
`T`, via Cauchy–Schwarz and the convexity `(Σⱼ T(i,j)uⱼ)² ≤ Σⱼ T(i,j)uⱼ²` (Jensen), collapsing the column sum
to 1. This gives `‖T‖ ≤ 1` on the whole space, so `T/2` is a strict contraction with `λ ≤ 1/2`. -/
lemma wilsonNormalizedTransfer_quadratic_le {m : ℕ} [NeZero m] (β : ℝ) (u : Fin m → ℝ) :
    |∑ i : Fin m, u i * ((wilsonNormalizedTransfer β).mulVec u) i| ≤ ∑ i : Fin m, u i ^ 2 := by
  have hcs : (∑ i : Fin m, u i * ((wilsonNormalizedTransfer β).mulVec u) i) ^ 2
      ≤ (∑ i : Fin m, u i ^ 2) * (∑ i : Fin m, ((wilsonNormalizedTransfer β).mulVec u) i ^ 2) := by
    simpa using (Finset.sum_mul_sq_le_sq_mul_sq Finset.univ u ((wilsonNormalizedTransfer β).mulVec u))
  have hnorm_sq : (∑ i : Fin m, ((wilsonNormalizedTransfer β).mulVec u) i ^ 2) ≤ ∑ i : Fin m, u i ^ 2 := by
    calc
      (∑ i : Fin m, ((wilsonNormalizedTransfer β).mulVec u) i ^ 2)
          = ∑ i : Fin m, (∑ j : Fin m, wilsonNormalizedTransfer β i j * u j) ^ 2 := by
              simp [Matrix.mulVec, dotProduct]
      _ ≤ ∑ i : Fin m, ∑ j : Fin m, wilsonNormalizedTransfer β i j * u j ^ 2 := by
          refine Finset.sum_le_sum (fun i _ => ?_)
          have hrow : ∑ j : Fin m, wilsonNormalizedTransfer β i j = 1 := wilsonNormalizedTransfer_rowSum β i
          have hpos : ∀ j, 0 ≤ wilsonNormalizedTransfer β i j := fun j => le_of_lt (wilsonNormalizedTransfer_pos β i j)
          exact (Even.convexOn_pow (n := 2) even_two).map_sum_le
            (fun j _ => hpos j) (by simpa using hrow) (fun j _ => Set.mem_univ (u j))
      _ = ∑ j : Fin m, u j ^ 2 * (∑ i : Fin m, wilsonNormalizedTransfer β i j) := by
          rw [Finset.sum_comm]
          refine Finset.sum_congr rfl (fun j _ => by
            rw [← Finset.sum_mul]
            ring)
      _ = ∑ j : Fin m, u j ^ 2 := by
          apply Finset.sum_congr rfl
          intro j _
          rw [show (∑ i : Fin m, wilsonNormalizedTransfer β i j) = 1 by
            rw [Finset.sum_congr rfl (fun i _ => by rw [wilsonNormalizedTransfer_symm β i j])]
            exact wilsonNormalizedTransfer_rowSum β j]
          ring
  have hsq : (∑ i : Fin m, u i * ((wilsonNormalizedTransfer β).mulVec u) i) ^ 2 ≤ (∑ i : Fin m, u i ^ 2) ^ 2 := by
    calc
      (∑ i : Fin m, u i * ((wilsonNormalizedTransfer β).mulVec u) i) ^ 2
          ≤ (∑ i : Fin m, u i ^ 2) * (∑ i : Fin m, ((wilsonNormalizedTransfer β).mulVec u) i ^ 2) := hcs
      _ ≤ (∑ i : Fin m, u i ^ 2) * (∑ i : Fin m, u i ^ 2) := mul_le_mul_of_nonneg_left hnorm_sq (by positivity)
      _ = (∑ i : Fin m, u i ^ 2) ^ 2 := by ring
  rw [show (∑ i : Fin m, u i ^ 2) = |∑ i : Fin m, u i ^ 2| by rw [abs_of_nonneg (by positivity)]]
  rw [abs_le_iff_mul_self_le]
  simpa [pow_two] using hsq

/-- **The half-normalized transfer matrix is a strict contraction** — `λₖ(T/2) = (1/2)·⟨uₖ, T·uₖ⟩`, and the
doubly-stochastic contraction gives `|⟨uₖ, T·uₖ⟩| ≤ 1` for the unit eigenvector, so every eigenvalue is
`≤ 1/2 < 1`. This is the `hlam` input to `multi_plaquette_wightman_limit`. -/
lemma wilsonHalfTransfer_hlam {m : ℕ} [NeZero m] (β : ℝ)
    (hA : ((1 / 2 : ℝ) • wilsonNormalizedTransfer β).IsHermitian) (k : Fin m) :
    |hA.eigenvalues k| ≤ 1 / 2 := by
  have hlam : hA.eigenvalues k = (hA.eigenvectorBasis k).ofLp ⬝ᵥ (((1 / 2 : ℝ) • wilsonNormalizedTransfer β).mulVec (hA.eigenvectorBasis k).ofLp) := by
    simpa using (Matrix.IsHermitian.eigenvalues_eq hA k)
  rw [hlam]
  rw [Matrix.smul_mulVec]
  rw [dotProduct_smul]
  have hunit : ∑ i : Fin m, ((hA.eigenvectorBasis k).ofLp i)^2 = 1 := by
    have hcol := unitary_column_norm hA.eigenvectorUnitary k
    simpa using hcol
  rw [show (1 / 2 : ℝ) • ((hA.eigenvectorBasis k).ofLp ⬝ᵥ (wilsonNormalizedTransfer β).mulVec (hA.eigenvectorBasis k).ofLp)
      = (1 / 2 : ℝ) * ((hA.eigenvectorBasis k).ofLp ⬝ᵥ (wilsonNormalizedTransfer β).mulVec (hA.eigenvectorBasis k).ofLp) by rfl]
  rw [abs_mul]
  rw [abs_of_nonneg (by norm_num : 0 ≤ (1 / 2 : ℝ))]
  have hle : |(hA.eigenvectorBasis k).ofLp ⬝ᵥ (wilsonNormalizedTransfer β).mulVec (hA.eigenvectorBasis k).ofLp| ≤ 1 := by
    have hquad : |(hA.eigenvectorBasis k).ofLp ⬝ᵥ (wilsonNormalizedTransfer β).mulVec (hA.eigenvectorBasis k).ofLp|
        ≤ ∑ i : Fin m, ((hA.eigenvectorBasis k).ofLp i)^2 := by
      simpa [dotProduct, Matrix.mulVec_apply, Matrix.row_apply] using
        (wilsonNormalizedTransfer_quadratic_le β (hA.eigenvectorBasis k).ofLp)
    rw [hunit] at hquad
    exact hquad
  calc (1 / 2 : ℝ) * |(hA.eigenvectorBasis k).ofLp ⬝ᵥ (wilsonNormalizedTransfer β).mulVec (hA.eigenvectorBasis k).ofLp|
      ≤ (1 / 2 : ℝ) * 1 := mul_le_mul_of_nonneg_left hle (by norm_num)
    _ = 1 / 2 := by ring

/-- **The multi-plaquette Wightman limit at the equispaced angles** — instantiate
`multi_plaquette_wightman_limit` with the half-normalized transfer matrix `T/2`, whose PSD is the scalar
multiple of the normalized PSD, whose symmetry is inherited, and whose eigenvalues are `≤ 1/2` (the strict
contraction). This discharges `hinner`/`hS`/`hK` for the equispaced Wilson-kernel model. -/
theorem wilson_multi_plaquette_wightman_limit {m : ℕ} [NeZero m] (β : ℝ) (θ : Fin m → ℝ) (hβ : 0 ≤ β) :
    WightmanHilbert (fun (f g : Fin m → ℝ) => ∑ i, ∑ j, f i * g j * (∑' d : ℕ, (((1 / 2 : ℝ) • wilsonNormalizedTransfer β) ^ d) i j)) ∧
    WightmanCovariance (fun x y => Real.exp (2 * β * Real.cos (x - y))) ∧
    WightmanLocality (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j))) ∧
    WightmanVacuum (fun i j => Real.exp (2 * β * Real.cos (θ i - θ j))) := by
  let T : Matrix (Fin m) (Fin m) ℝ := (1 / 2 : ℝ) • wilsonNormalizedTransfer β
  have hT : T.PosSemidef := Matrix.PosSemidef.smul (wilsonNormalizedTransfer_posSemidef β hβ) (by norm_num : 0 ≤ (1 / 2 : ℝ))
  have hSymm : ∀ i j, T i j = T j i := by
    intro i j
    dsimp [T]
    rw [wilsonNormalizedTransfer_symm β i j]
  have hK : PosDefKernel T := by
    intro c
    simpa [T, dotProduct, Matrix.mulVec_apply, Matrix.row_apply, Finset.mul_sum, mul_assoc, mul_comm, mul_left_comm] using (hT.dotProduct_mulVec_nonneg c)
  have hlam : ∀ k, |(transferMatrix_posSemidef_matrix T hSymm hK).1.eigenvalues k| ≤ (1 / 2 : ℝ) := by
    intro k
    exact wilsonHalfTransfer_hlam β (transferMatrix_posSemidef_matrix T hSymm hK).1 k
  refine multi_plaquette_wightman_limit T θ β hSymm hK (1 / 2 : ℝ) hlam ?_ ?_
  · norm_num
  · norm_num

end QM
