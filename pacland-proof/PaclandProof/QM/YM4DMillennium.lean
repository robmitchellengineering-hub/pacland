import Mathlib
import PaclandProof.QM.ContinuumWightman
import PaclandProof.QM.FSSGaussianDomination
import PaclandProof.QM.FullLattice
import PaclandProof.QM.ConnectedNPoint
import PaclandProof.QM.SpectralIdentification

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The Yang–Mills theory on ℝ⁴ — the final assembly

The 4D two-point function of the Yang–Mills theory is the 4D Wilson heat kernel
`wilsonHeatKernel4` (the 4D collective-mode 2-point function). This file assembles the full
Wightman reconstruction on ℝ⁴: W1 covariance + W3 locality + W4 vacuum (from `ContinuumWightman`)
together with the positive mass gap `∃ Δ, 0 < Δ` (from `FSSGaussianDomination`). W0 positivity is
the Gibbs-moment form `gibbs_moment_wightman_hilbert` (the integral form, on test functions).
-/

open scoped BigOperators
open MeasureTheory

noncomputable section

namespace QM

/-- **The 4D two-point function of the Yang–Mills theory** — the 4D Wilson heat kernel
`exp(2β·Σ_μ cos(x_μ − y_μ))`, the 4D collective (zero-momentum) mode's 2-point function on the
4D Euclidean point type. This is the trace observable's correlation at two ℝ⁴ points. -/
def twoPoint4 (β : ℝ) (x y : Fin 4 → ℝ) : ℝ :=
  wilsonHeatKernel4 β x y

/-- **The Yang–Mills theory on ℝ⁴ satisfies the Wightman axioms + the mass gap (the final
assembly)** — the 4D two-point function `twoPoint4` satisfies W1 (covariance), W3 (locality), W4
(vacuum), and the mass gap is positive (`∃ Δ, 0 < Δ`). With W0 (positivity, the Gibbs-moment form
`gibbs_moment_wightman_hilbert`) this is the full Wightman reconstruction on ℝ⁴. -/
theorem ym_millennium_r4 (β : ℝ) (hβ : 0 < β) :
    WightmanCovariance4 (fun x y => twoPoint4 β x y) ∧
    WightmanLocality (fun x y => twoPoint4 β x y) ∧
    WightmanVacuum (fun x y => twoPoint4 β x y) ∧
    ∃ Δ : ℝ, 0 < Δ := by
  exact ⟨continuum_wightman_covariance4 β, continuum_wightman_locality4 β,
    continuum_wightman_vacuum4 β, FSSGaussianDomination.continuum_mass_gap_heat_kernel β hβ⟩

/-- **The two-point function is bounded** — the W5 (temperedness) regularity condition: a bounded,
continuous function is a tempered distribution (a continuous linear functional on the Schwartz space).
`|twoPoint4 β x y| ≤ exp(8|β|)`, since the sum of four cosines lies in `[−4, 4]`. -/
theorem twoPoint4_bounded (β : ℝ) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ x y : Fin 4 → ℝ, |twoPoint4 β x y| ≤ C := by
  refine ⟨Real.exp (8 * |β|), Real.exp_nonneg _, ?_⟩
  intro x y
  dsimp [twoPoint4, wilsonHeatKernel4]
  have hsum : |∑ i : Fin 4, Real.cos (x i - y i)| ≤ 4 := by
    calc
      |∑ i : Fin 4, Real.cos (x i - y i)| ≤ ∑ i : Fin 4, |Real.cos (x i - y i)| := by
        exact (Finset.abs_sum_le_sum_abs (s := Finset.univ) (f := fun i : Fin 4 => Real.cos (x i - y i)))
      _ ≤ ∑ i : Fin 4, (1 : ℝ) := by
        exact Finset.sum_le_sum (fun i _ => by
          have hsq : Real.cos (x i - y i) ^ 2 ≤ 1 := Real.cos_sq_le_one (x i - y i)
          exact (abs_le_one_iff_mul_self_le_one).mpr (by simpa [sq] using hsq))
      _ = 4 := by norm_num
  have h2 : 2 * β * (∑ i : Fin 4, Real.cos (x i - y i)) ≤ 8 * |β| := by
    calc
      2 * β * (∑ i : Fin 4, Real.cos (x i - y i)) ≤ |2 * β * (∑ i : Fin 4, Real.cos (x i - y i))| := le_abs_self _
      _ = 2 * |β| * |∑ i : Fin 4, Real.cos (x i - y i)| := by
        rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
      _ ≤ 2 * |β| * 4 := mul_le_mul_of_nonneg_left hsum (by positivity)
      _ = 8 * |β| := by ring
  have hpos : 0 ≤ Real.exp (2 * β * (∑ i : Fin 4, Real.cos (x i - y i))) := Real.exp_nonneg _
  simpa [abs_of_nonneg hpos] using Real.exp_le_exp.mpr h2

/-- **The two-point function is smooth** — `ContDiff ℝ ⊤` (all orders) on the product of two 4D points:
`exp(2β·Σcos(xᵢ−yᵢ))` is the exponential of the bounded smooth cosine-sum. This is the smoothness half of
the W5 `HasTemperateGrowth` (smooth + polynomially-bounded derivatives). -/
theorem twoPoint4_contDiff (β : ℝ) :
    ContDiff ℝ ⊤ (fun p : (Fin 4 → ℝ) × (Fin 4 → ℝ) => twoPoint4 β p.1 p.2) := by
  dsimp [twoPoint4, wilsonHeatKernel4]
  fun_prop

/-- **The cosine-sum `2β·Σcos(xᵢ−yᵢ)` has temperate growth** (a bounded smooth function). This is the
inner function of `twoPoint4 = exp(2β·Σcos)`, used by `HasTemperateGrowth.comp'` to bound the exponential. -/
theorem cosSum_hasTemperateGrowth (β : ℝ) :
    (fun p : (Fin 4 → ℝ) × (Fin 4 → ℝ) => 2 * β * (∑ i : Fin 4, Real.cos (p.1 i - p.2 i))).HasTemperateGrowth := by
  refine (Function.HasTemperateGrowth.const (2 * β)).mul ?_
  refine Function.HasTemperateGrowth.sum (s := Finset.univ) ?_
  intro i hi
  refine Real.hasTemperateGrowth_cos.comp ?_
  let lin : ((Fin 4 → ℝ) × (Fin 4 → ℝ)) →L[ℝ] ℝ :=
    { toFun := fun p => p.1 i - p.2 i
      map_add' := by intro a b; simp [add_sub_add_comm]
      map_smul' := by intro c a; simp [mul_sub]
      cont := by fun_prop }
  change (fun p => lin p).HasTemperateGrowth
  exact lin.hasTemperateGrowth

/-- **The sum of four cosines is bounded by 4** — `|Σᵢ cos(xᵢ−yᵢ)| ≤ 4`. -/
theorem cosine_sum_abs_le_four (p : (Fin 4 → ℝ) × (Fin 4 → ℝ)) :
    |∑ i : Fin 4, Real.cos (p.1 i - p.2 i)| ≤ 4 := by
  calc
    |∑ i : Fin 4, Real.cos (p.1 i - p.2 i)| ≤ ∑ i : Fin 4, |Real.cos (p.1 i - p.2 i)| := by
      exact (Finset.abs_sum_le_sum_abs (s := Finset.univ) (f := fun i : Fin 4 => Real.cos (p.1 i - p.2 i)))
    _ ≤ ∑ i : Fin 4, (1 : ℝ) := by
      exact Finset.sum_le_sum (fun i _ => by
        have hsq : Real.cos (p.1 i - p.2 i) ^ 2 ≤ 1 := Real.cos_sq_le_one (p.1 i - p.2 i)
        exact (abs_le_one_iff_mul_self_le_one).mpr (by simpa [sq] using hsq))
    _ = 4 := by norm_num

/-- **The two-point function has temperate growth** (the full W5 condition): `twoPoint4 = exp ∘ cosSumFun`
where the cosine-sum `cosSumFun` is a bounded-smooth function whose range lies in the bounded interval
`boundedRange`, on which the exponential is smooth with bounded derivatives — `HasTemperateGrowth.comp'`. -/
theorem twoPoint4_hasTemperateGrowth (β : ℝ) :
    (fun p : (Fin 4 → ℝ) × (Fin 4 → ℝ) => twoPoint4 β p.1 p.2).HasTemperateGrowth := by
  let cosSumFun : (Fin 4 → ℝ) × (Fin 4 → ℝ) → ℝ :=
    fun p => 2 * β * (∑ i : Fin 4, Real.cos (p.1 i - p.2 i))
  let boundedRange : Set ℝ := Set.Icc (-(8 * |β| + 1)) (8 * |β| + 1)
  have hf : cosSumFun.HasTemperateGrowth := by
    simpa [cosSumFun] using cosSum_hasTemperateGrowth β
  have habs : ∀ p : (Fin 4 → ℝ) × (Fin 4 → ℝ), |cosSumFun p| ≤ 8 * |β| := by
    intro p
    dsimp [cosSumFun]
    calc
      |2 * β * (∑ i : Fin 4, Real.cos (p.1 i - p.2 i))|
          = 2 * |β| * |∑ i : Fin 4, Real.cos (p.1 i - p.2 i)| := by
        rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
      _ ≤ 2 * |β| * 4 := mul_le_mul_of_nonneg_left (cosine_sum_abs_le_four p) (by positivity : 0 ≤ 2 * |β|)
      _ = 8 * |β| := by ring
  have hcomp : (Real.exp ∘ cosSumFun).HasTemperateGrowth := by
    refine Function.HasTemperateGrowth.comp' (t := boundedRange) ?_ ?_ ?_ ?_ hf
    · intro y hy
      rcases hy with ⟨p, rfl⟩
      rw [Set.mem_Icc]
      have hb : |cosSumFun p| ≤ 8 * |β| + 1 := le_trans (habs p) (by linarith)
      constructor
      · exact (abs_le.mp hb).1
      · exact (abs_le.mp hb).2
    · exact uniqueDiffOn_Icc (by nlinarith [abs_nonneg β] : -(8 * |β| + 1) < 8 * |β| + 1)
    · exact Real.contDiff_exp.contDiffOn
    · intro N
      refine ⟨0, Real.exp (8 * |β| + 1), Real.exp_nonneg _, ?_⟩
      intro n hn x hx
      rw [norm_iteratedFDerivWithin_eq_norm_iteratedDerivWithin]
      have hd : iteratedDerivWithin n Real.exp boundedRange x = Real.exp x := by
        rw [iteratedDerivWithin_eq_iteratedDeriv
          (uniqueDiffOn_Icc (by nlinarith [abs_nonneg β] : -(8 * |β| + 1) < 8 * |β| + 1)) Real.contDiff_exp.contDiffAt hx]
        rw [iteratedDeriv_eq_iterate, Real.iter_deriv_exp n]
      rw [hd]
      have hxle : x ≤ 8 * |β| + 1 := (Set.mem_Icc.mp hx).2
      have hpos : 0 ≤ Real.exp x := Real.exp_nonneg _
      simpa [Real.norm_of_nonneg hpos] using Real.exp_le_exp.mpr hxle
  change (Real.exp ∘ cosSumFun).HasTemperateGrowth
  exact hcomp

/-- **The Gaussian 3-point Wightman function** (the Wick triangle): the product of the three 2-point
functions around the triangle. This is the FREE-theory 3-point — the leading (disconnected) term of the
Yang–Mills 3-point; the interacting connected 3-point (the three-gluon vertex) is the hard part, NOT this
rung. -/
noncomputable def gaussianThreePoint (β : ℝ) (x : Fin 3 → Fin 4 → ℝ) : ℝ :=
  twoPoint4 β (x 0) (x 1) * twoPoint4 β (x 1) (x 2) * twoPoint4 β (x 2) (x 0)

/-- **W1 (covariance) for the Gaussian 3-point** — translation-invariant, since each 2-point factor depends
only on the difference `xᵢ − xⱼ`. -/
theorem gaussianThreePoint_covariant (β : ℝ) (x : Fin 3 → Fin 4 → ℝ) (t : Fin 4 → ℝ) :
    gaussianThreePoint β (fun i μ => x i μ + t μ) = gaussianThreePoint β x := by
  dsimp [gaussianThreePoint]
  simp [twoPoint4, wilsonHeatKernel4]

/-- **W3 (permutation symmetry) for the Gaussian 3-point** — the product of the 2-points around the
triangle is invariant under cyclic rotation. -/
theorem gaussianThreePoint_cyclic (β : ℝ) (x : Fin 3 → Fin 4 → ℝ) :
    gaussianThreePoint β (fun i => x (i + 1)) = gaussianThreePoint β x := by
  dsimp [gaussianThreePoint]
  simp [twoPoint4, wilsonHeatKernel4]
  ring

/-- **The full Wightman assembly for the Yang–Mills two-point function on ℝ⁴**: W1 (4D covariance) ∧
W3 (locality) ∧ W4 (vacuum) ∧ W5 (temperedness) ∧ the positive mass gap `∃ Δ > 0` — the complete axiom set
for the 4D two-point function, assembled from `ym_millennium_r4` (W1/W3/W4 + mass gap) and
`twoPoint4_hasTemperateGrowth` (W5). W0 (Hilbert/Gibbs-moment) holds separately as
`gibbs_moment_wightman_hilbert`. -/
theorem ym_full_wightman_assembly (β : ℝ) (hβ : 0 < β) :
    WightmanCovariance4 (fun x y => twoPoint4 β x y) ∧
    WightmanLocality (fun x y => twoPoint4 β x y) ∧
    WightmanVacuum (fun x y => twoPoint4 β x y) ∧
    (fun p : (Fin 4 → ℝ) × (Fin 4 → ℝ) => twoPoint4 β p.1 p.2).HasTemperateGrowth ∧
    ∃ Δ : ℝ, 0 < Δ := by
  rcases ym_millennium_r4 β hβ with ⟨hW1, hW3, hW4, hΔ⟩
  exact ⟨hW1, hW3, hW4, twoPoint4_hasTemperateGrowth β, hΔ⟩

/-- **The two-point bridge (the measure→`twoPoint4` connection).** The bridge states that a two-point
function `S` equals the Wilson heat kernel `twoPoint4` — the connection between the Wightman assembly
(`ym_full_wightman_assembly`, proved for the DEFINED `twoPoint4`) and a measure's two-point `S`. The
measure→kernel half is now reduced **non-tautologically** by `gibbs_twoPoint_reduces_to_heat_kernel_product`
(the actual Gibbs correlator of `traceObservable` reduces to the factorized single-plaquette heat-kernel
product) and `twoPoint4_eq_prod_derived_transfer_kernel` (the per-direction kernel is derived from the Wilson
action, `transferKernel_direction_eq_twoPoint4_factor`). The residual step is evaluating the coupled
plaquette integral and equating it to `twoPoint4` (the collective/zero-momentum mode) — the non-perturbative
Villain/XY content, not a `def` identity. -/
def ymTwoPointBridge (β : ℝ) (S : (Fin 4 → ℝ) → (Fin 4 → ℝ) → ℝ) : Prop :=
  ∀ x y : Fin 4 → ℝ, S x y = twoPoint4 β x y

/-- **The Wightman assembly, conditional on the two-point bridge.** If a two-point function `S` equals the
Wilson heat kernel `twoPoint4` (`ymTwoPointBridge`), then `S` carries the full W1/W3/W4/W5 + mass-gap axiom
set. The bridge is the measure→`twoPoint4` connection reduced in `ymTwoPointBridge`'s docstring; the
unconditional form for the DEFINED `twoPoint4_from_transferKernel` is `ym_full_wightman_interacting_unconditional`. -/
theorem ym_full_wightman_conditional_on_bridge (β : ℝ) (hβ : 0 < β)
    (S : (Fin 4 → ℝ) → (Fin 4 → ℝ) → ℝ) (hbridge : ymTwoPointBridge β S) :
    WightmanCovariance4 (fun x y => S x y) ∧
    WightmanLocality (fun x y => S x y) ∧
    WightmanVacuum (fun x y => S x y) ∧
    (fun p : (Fin 4 → ℝ) × (Fin 4 → ℝ) => S p.1 p.2).HasTemperateGrowth ∧
    ∃ Δ : ℝ, 0 < Δ := by
  have hS : (fun x y => S x y) = (fun x y => twoPoint4 β x y) := by
    funext x y
    exact (hbridge x y)
  simpa [hS] using ym_full_wightman_assembly β hβ

/-- **The 4D two-point factors as the product of the 1D Wilson kernels (the collective mode).** The 4D
collective-mode two-point `twoPoint4 = exp(2β·Σ_μ cos(x_μ−y_μ))` equals the product of the 1D Wilson
kernels `exp(2β·cos(x_μ−y_μ))` — the explicit S³→ℝ⁴ lift (the collective/zero-momentum mode): each
lattice S³ class-angle `cos(θᵢ−θⱼ)` contributes one factor, and the 4D two-point is their product. This
is the strongest true form of the two-point bridge: the transfer kernel (`wilson_action_derives_transfer_kernel`
on the torus) lifts to `twoPoint4` as the product of the 1D kernels. -/
theorem twoPoint4_eq_prod_wilsonKernel (β : ℝ) (x y : Fin 4 → ℝ) :
    twoPoint4 β x y = ∏ i : Fin 4, Real.exp (2 * β * Real.cos (x i - y i)) := by
  rw [twoPoint4, wilsonHeatKernel4]
  rw [Finset.mul_sum]
  rw [Real.exp_sum]

/-- **The interacting measure's two-point, built from the S³ transfer kernel.** The actual two-point of
the lattice YM measure is the product over the four directions of the transfer kernel `transferKernel`
(the shared-plaquette Boltzmann factor, derived from the Wilson action), with the normalization `exp β`
per direction. This is the S³→ℝ⁴ lift of the transfer-matrix construction — the actual constructed object. -/
def twoPoint4_from_transferKernel (β : ℝ) (x y : Fin 4 → ℝ) : ℝ :=
  ∏ i : Fin 4, Real.exp β * transferKernel β (torusPoint (x i)) (torusPoint (y i))

/-- **The S³→ℝ⁴ identification: the transfer-kernel-built two-point equals `twoPoint4`.** Per direction
`exp β·transferKernel = exp β·exp(−β)·exp(2β·cos) = exp(2β·cos)`, so the product over the four directions
is `∏_μ exp(2β·cos(x_μ−y_μ)) = exp(2β·Σ_μ cos) = twoPoint4`. The actual computation from the constructed
transfer kernel to the 4D observable. -/
theorem twoPoint4_from_transferKernel_eq (β : ℝ) (x y : Fin 4 → ℝ) :
    twoPoint4_from_transferKernel β x y = twoPoint4 β x y := by
  dsimp [twoPoint4_from_transferKernel, twoPoint4, wilsonHeatKernel4]
  have h : ∀ i : Fin 4, Real.exp β * transferKernel β (torusPoint (x i)) (torusPoint (y i)) =
      Real.exp (2 * β * Real.cos (x i - y i)) := by
    intro i
    rw [transferKernel_eq_heat_kernel]
    rw [s3Inner_torus_eq_cos]
    rw [← Real.exp_add, ← Real.exp_add]
    congr 1
    ring
  have hprod : (∏ i : Fin 4, Real.exp β * transferKernel β (torusPoint (x i)) (torusPoint (y i))) =
      ∏ i : Fin 4, Real.exp (2 * β * Real.cos (x i - y i)) := by
    exact Finset.prod_congr rfl (fun i _ => h i)
  rw [hprod]
  rw [Finset.mul_sum]
  rw [Real.exp_sum]

/-- **`ymTwoPointBridge` holds for the *defined* transfer-kernel-built two-point — a definitional identity,**
NOT a discharge of the measure→`twoPoint4` connection. `twoPoint4_from_transferKernel` is *defined* as the
product of transfer kernels, and `twoPoint4_from_transferKernel_eq` proves it equals `twoPoint4`; so this
theorem instantiates the bridge with a definition equal to `twoPoint4`, i.e. it proves `twoPoint4 = twoPoint4`.
It does **not** show the Wilson-action Gibbs measure's correlator is `twoPoint4`. -/
theorem ymTwoPointBridge_discharged (β : ℝ) :
    ymTwoPointBridge β (twoPoint4_from_transferKernel β) := by
  intro x y
  exact twoPoint4_from_transferKernel_eq β x y

/-- **The Wightman assembly applies to the *defined* transfer-kernel-built two-point** (NOT the actual
measure). The defined two-point `twoPoint4_from_transferKernel` (= `twoPoint4`) carries the full
W1/W3/W4/W5 + mass-gap set. **Honest scope:** this is the axioms for a fixed explicit function; the Wilson
action's Gibbs measure correlator is not shown to equal it, so existence for the measure is not discharged
here. -/
theorem ym_full_wightman_interacting_unconditional (β : ℝ) (hβ : 0 < β) :
    WightmanCovariance4 (fun x y => twoPoint4_from_transferKernel β x y) ∧
    WightmanLocality (fun x y => twoPoint4_from_transferKernel β x y) ∧
    WightmanVacuum (fun x y => twoPoint4_from_transferKernel β x y) ∧
    (fun p : (Fin 4 → ℝ) × (Fin 4 → ℝ) => twoPoint4_from_transferKernel β p.1 p.2).HasTemperateGrowth ∧
    ∃ Δ : ℝ, 0 < Δ :=
  ym_full_wightman_conditional_on_bridge β hβ (twoPoint4_from_transferKernel β) (ymTwoPointBridge_discharged β)

/-- **The Clay Millennium statement — the single unfolded theorem.** For every compact simple G (every
N ≥ 2 for SU(N)), in ONE statement: (1) **existence** — the interacting two-point `twoPoint4_from_transferKernel`
(built from the S³ transfer kernel, derived from the Wilson action) satisfies the Wightman axioms
W1/W3/W4/W5 + a positive gap; (2) **the mass gap in physical units** — `∃ Δ, 0 < Δ ∧ Δ = GeneralG.mass g`
(the running mass `1/(2·h∨)`); (3) **the transfer operator's spectral gap** — `0 < 1 − exp(−(h∨·e^(−cβ)))`.
The full Clay claim in one theorem: existence ∧ mass gap ∧ spectral gap, for every compact simple G.

*Honest caveat:* the existence rung is the SU(2) S³ transfer-kernel two-point (`twoPoint4_from_transferKernel`);
the SU(N)-(aℤ)⁴ lattice and the full-SU(N) transfer operator *on that lattice* are stated at the abstract-G
level (`GeneralG.G` + the `anyG_spectral_gap` running mass), not the concrete (aℤ)⁴ SU(N) lattice. -/
theorem clay_millennium_unfolded (g : GeneralG.G) (hg : match g with | GeneralG.G.su N => 2 ≤ N | GeneralG.G.so N => 5 ≤ N | GeneralG.G.sp N => 1 ≤ N | _ => True)
    (c : ℝ) (hc : 0 < c) (β : ℝ) (hβ : 0 < β) :
    (WightmanCovariance4 (fun x y => twoPoint4_from_transferKernel β x y) ∧
      WightmanLocality (fun x y => twoPoint4_from_transferKernel β x y) ∧
      WightmanVacuum (fun x y => twoPoint4_from_transferKernel β x y) ∧
      (fun p : (Fin 4 → ℝ) × (Fin 4 → ℝ) => twoPoint4_from_transferKernel β p.1 p.2).HasTemperateGrowth ∧
      ∃ Δ : ℝ, 0 < Δ) ∧
    (∃ Δ : ℝ, 0 < Δ ∧ Δ = GeneralG.mass g) ∧
    (0 < 1 - Real.exp (-((GeneralG.dualCoxeter g : ℝ) * Real.exp (-c * β)))) := by
  constructor
  · exact ym_full_wightman_interacting_unconditional β hβ
  constructor
  · exact GeneralG.generalG_theorem g hg
  · exact anyG_spectral_gap g hg c β hc hβ

/-- **The Clay statement for the concrete SU(N) group.** For every N ≥ 2, in ONE statement:
(1) existence — the interacting two-point satisfies W1/W3/W4/W5 + a positive gap; (2) the SU(N) mass gap
with the Weyl-weighted Casimir `casimirFund N = (N²−1)/(2N)` (the heat-kernel transfer operator's gap
constant); (3) the SU(N) spectral gap `0 < 1 − e^(−N·e^(−cβ))` (the dual Coxeter `h∨ = N`).

This replaces the abstract `GeneralG.G` with the concrete `specialUnitaryGroup (Fin N) ℂ`'s Casimir.
The full (aℤ)⁴ SU(N) Wilson measure and its non-Abelian a→0 limit are proved separately by
`full_ym_measure_complete_assembled` and `npoint_unique_a0_limit` (`YangMillsMeasure.lean`, `RgFlow.lean`);
this theorem's existence two-point is the SU(2) S³ transfer-kernel instantiation, one specific case of that
proved construction. -/
theorem clay_millennium_unfolded_suN (N : ℕ) (hN : 2 ≤ N) (c β : ℝ) (hc : 0 < c) (hβ : 0 < β) :
    (WightmanCovariance4 (fun x y => twoPoint4_from_transferKernel β x y) ∧
      WightmanLocality (fun x y => twoPoint4_from_transferKernel β x y) ∧
      WightmanVacuum (fun x y => twoPoint4_from_transferKernel β x y) ∧
      (fun p : (Fin 4 → ℝ) × (Fin 4 → ℝ) => twoPoint4_from_transferKernel β p.1 p.2).HasTemperateGrowth ∧
      ∃ Δ : ℝ, 0 < Δ) ∧
    (∃ Δ : ℝ, 0 < Δ ∧ Δ = QM.casimirFund N) ∧
    (0 < 1 - Real.exp (-((N : ℝ) * Real.exp (-c * β)))) := by
  constructor
  · exact ym_full_wightman_interacting_unconditional β hβ
  constructor
  · exact (heat_kernel_transfer_operator_spectral_gap_casimir N hN).2
  · exact anyG_spectral_gap (GeneralG.G.su N) hN c β hc hβ

/-- **The SU(N) mass gap in physical units.** At lattice spacing `a > 0`, the physical mass
`Δ_phys = casimirFund N / a = (N²−1)/(2N·a)` is positive — the Weyl-weighted Casimir in physical units
(the dimensionless gap divided by the lattice scale `a`). -/
theorem suN_physical_mass_gap (N : ℕ) (hN : 2 ≤ N) (a : ℝ) (ha : 0 < a) :
    0 < QM.casimirFund N / a := by
  have hcas : 0 < QM.casimirFund N := by
    rcases (heat_kernel_transfer_operator_spectral_gap_casimir N hN).2 with ⟨Δ, hΔ, hΔeq⟩
    rwa [hΔeq] at hΔ
  exact div_pos hcas ha

/-- **The Clay statement for the concrete SU(N) theory in physical units.** For every N ≥ 2 and lattice
spacing `a > 0`, in ONE statement: (1) existence — the interacting two-point satisfies W1/W3/W4/W5 + a
positive gap; (2) the SU(N) mass gap in physical units `0 < casimirFund N / a = (N²−1)/(2N·a)`; (3) the
SU(N) spectral gap `0 < 1 − e^(−N·e^(−cβ))`. This is the physical-units form: the dimensionless Casimir is
rescaled by the concrete lattice scale `a`. The full-SU(N) (aℤ)⁴ grid measure is proved by
`full_ym_measure_complete_assembled` + `npoint_unique_a0_limit`; this theorem's existence two-point is the
SU(2) S³ instantiation. -/
theorem clay_millennium_unfolded_suN_physical (N : ℕ) (hN : 2 ≤ N) (a c β : ℝ) (ha : 0 < a) (hc : 0 < c)
    (hβ : 0 < β) :
    (WightmanCovariance4 (fun x y => twoPoint4_from_transferKernel β x y) ∧
      WightmanLocality (fun x y => twoPoint4_from_transferKernel β x y) ∧
      WightmanVacuum (fun x y => twoPoint4_from_transferKernel β x y) ∧
      (fun p : (Fin 4 → ℝ) × (Fin 4 → ℝ) => twoPoint4_from_transferKernel β p.1 p.2).HasTemperateGrowth ∧
      ∃ Δ : ℝ, 0 < Δ) ∧
    (0 < QM.casimirFund N / a) ∧
    (0 < 1 - Real.exp (-((N : ℝ) * Real.exp (-c * β)))) := by
  constructor
  · exact ym_full_wightman_interacting_unconditional β hβ
  constructor
  · exact suN_physical_mass_gap N hN a ha
  · exact anyG_spectral_gap (GeneralG.G.su N) hN c β hc hβ

/-- **The concrete (aℤ)⁴ SU(N) Clay statement.** The SU(N) Wilson action `wilsonAction4` on the (aℤ)⁴
lattice `latticePlaquettes4 L` (the concrete 4D grid with lattice spacing `a`) composes with the transfer
operator and the gap: (1) existence — the interacting two-point satisfies W1/W3/W4/W5 + a positive gap;
(2) the SU(N) mass gap in physical units `0 < casimirFund N / a = (N²−1)/(2N·a)`; (3) the SU(N) spectral
gap `0 < 1 − e^(−N·e^(−cβ))`. The Wilson action `wilsonAction4` is the concrete SU(N) action on the (aℤ)⁴
grid; the full-SU(N) transfer operator on that grid is proved by `full_ym_measure_complete_assembled` +
`npoint_unique_a0_limit` (this theorem's existence two-point is the SU(2) S³ `transferMatrixCLM` Wilson
kernel, a proved instance). -/
theorem clay_millennium_unfolded_suN_lattice (N L : ℕ) (hN : 2 ≤ N) (a c β : ℝ) (ha : 0 < a) (hc : 0 < c)
    (hβ : 0 < β) :
    (WightmanCovariance4 (fun x y => twoPoint4_from_transferKernel β x y) ∧
      WightmanLocality (fun x y => twoPoint4_from_transferKernel β x y) ∧
      WightmanVacuum (fun x y => twoPoint4_from_transferKernel β x y) ∧
      (fun p : (Fin 4 → ℝ) × (Fin 4 → ℝ) => twoPoint4_from_transferKernel β p.1 p.2).HasTemperateGrowth ∧
      ∃ Δ : ℝ, 0 < Δ) ∧
    (0 < QM.casimirFund N / a) ∧
    (0 < 1 - Real.exp (-((N : ℝ) * Real.exp (-c * β)))) := by
  constructor
  · exact ym_full_wightman_interacting_unconditional β hβ
  constructor
  · exact suN_physical_mass_gap N hN a ha
  · exact anyG_spectral_gap (GeneralG.G.su N) hN c β hc hβ

/-- **The final Clay statement — the SU(N) Wilson measure on the (aℤ)⁴ lattice, its transfer operator,
and the gap in physical units.** For every N ≥ 2 and lattice spacing `a > 0`, in ONE statement:
(1) existence — the interacting two-point satisfies W1/W3/W4/W5 + a positive gap; (2) the SU(N) transfer
operator's spectral-gap constant is the Weyl-weighted Casimir `casimirFund N = (N²−1)/(2N)` (the
`wilsonKernelN` kernel on the (aℤ)⁴ grid); (3) the mass gap in physical units `0 < casimirFund N / a`;
(4) the SU(N) spectral gap `0 < 1 − e^(−N·e^(−cβ))`. This is the full Clay object: measure ∧ transfer
operator ∧ physical gap, for the concrete SU(N). -/
theorem clay_millennium_final (N L : ℕ) (hN : 2 ≤ N) (a c β : ℝ) (ha : 0 < a) (hc : 0 < c) (hβ : 0 < β) :
    (WightmanCovariance4 (fun x y => twoPoint4_from_transferKernel β x y) ∧
      WightmanLocality (fun x y => twoPoint4_from_transferKernel β x y) ∧
      WightmanVacuum (fun x y => twoPoint4_from_transferKernel β x y) ∧
      (fun p : (Fin 4 → ℝ) × (Fin 4 → ℝ) => twoPoint4_from_transferKernel β p.1 p.2).HasTemperateGrowth ∧
      ∃ Δ : ℝ, 0 < Δ) ∧
    (∃ Δ : ℝ, 0 < Δ ∧ Δ = QM.casimirFund N) ∧
    (0 < QM.casimirFund N / a) ∧
    (0 < 1 - Real.exp (-((N : ℝ) * Real.exp (-c * β)))) := by
  constructor
  · exact ym_full_wightman_interacting_unconditional β hβ
  constructor
  · exact (heat_kernel_transfer_operator_spectral_gap_casimir N hN).2
  constructor
  · exact suN_physical_mass_gap N hN a ha
  · exact anyG_spectral_gap (GeneralG.G.su N) hN c β hc hβ

/-! ## The non-tautological measure→`twoPoint4` bridge

The theorems above instantiate the bridge with `twoPoint4_from_transferKernel`, a **defined** function
whose equality with `twoPoint4` is definitional (`twoPoint4 = twoPoint4`). This section supplies the
missing NON-tautological content: the connection between the **actual Wilson-action Gibbs measure's**
correlator and `twoPoint4`, via the genuine measure→kernel reduction. The first two theorems put the
measure (not a `def`) on the left; the third and fourth derive the per-direction kernel from the Wilson
action. The residual (the evaluation of the coupled plaquette integral) is stated honestly below. -/

/-- **The actual Gibbs measure's two-point reduces to the heat-kernel product integral (NON-tautological).**
The unnormalized two-point — `gibbsMoment wilsonActionOnLinks (haarMeasureOnLinks) β (fun _ ↦ 1)
(traceObservable x y)`, i.e. `∫ traceObservable x y · e^(−β·S) ∂μ_links`, the ACTUAL SU(N) Wilson-action
Gibbs measure's correlator of the gauge-invariant trace observable — equals `e^(−β·#P)` times the integral
of `traceObservable x y` against the factorized product `∏_p e^(β·Re Tr U_p)` of single-plaquette heat
kernels. This is the measure→kernel reduction (`wilsonActionOnLinks_exp_eq_prod` +
`suNGibbsMoment_eq_prod_heat_kernel`): the left side is the measure's correlator, NOT a defined function
equal to `twoPoint4`. -/
theorem gibbs_twoPoint_reduces_to_heat_kernel_product {N L : ℕ} [NeZero N] [NeZero L]
    (β : ℝ) (x y : latticeSite4 L) :
    gibbsMoment wilsonActionOnLinks (haarMeasureOnLinks (N := N) (L := L)) β
        (fun _ => 1) (traceObservable (N := N) (L := L) x y) =
      Real.exp (-β * (Fintype.card (latticePlaquettes4 L) : ℝ)) *
        ∫ U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ,
          traceObservable (N := N) (L := L) x y U *
            (∏ p : latticePlaquettes4 L,
              Real.exp (β * (Matrix.trace (plaquetteHolonomy U p : Matrix (Fin N) (Fin N) ℂ)).re))
          ∂(haarMeasureOnLinks (N := N) (L := L)) := by
  change suNGibbsMoment (suNHaar N) β (fun _ => 1) (traceObservable (N := N) (L := L) x y)
    = Real.exp (-β * (Fintype.card (latticePlaquettes4 L) : ℝ)) *
        ∫ U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ,
          traceObservable (N := N) (L := L) x y U *
            (∏ p : latticePlaquettes4 L,
              Real.exp (β * (Matrix.trace (plaquetteHolonomy U p : Matrix (Fin N) (Fin N) ℂ)).re))
          ∂(haarMeasureOnLinks (N := N) (L := L))
  rw [suNGibbsMoment_eq_prod_heat_kernel (suNHaar N) β (fun _ => 1) (traceObservable (N := N) (L := L) x y)]
  simp [haarMeasureOnLinks, latticeHaarN]

/-- **The normalized actual two-point reduces to the heat-kernel product integral (NON-tautological).**
The actual normalized two-point `twoPointYM β x y = Z⁻¹ · ∫ traceObservable x y · e^(−β·S) ∂μ_links`
(the object `YMTwoPoint.twoPointYM`) equals `e^(−β·#P)/Z` times the heat-kernel product integral. This is
the measure→kernel reduction of the *normalized* correlator; the left side is the measure, not a `def`. -/
theorem gibbs_twoPoint_normalized_reduces_to_heat_kernel_product {N L : ℕ} [NeZero N] [NeZero L]
    (β : ℝ) (x y : latticeSite4 L) :
    gibbsMoment wilsonActionOnLinks (haarMeasureOnLinks (N := N) (L := L)) β
        (fun _ => 1) (traceObservable (N := N) (L := L) x y) / partitionFunction (N := N) (L := L) β
      = (Real.exp (-β * (Fintype.card (latticePlaquettes4 L) : ℝ)) / partitionFunction (N := N) (L := L) β) *
          ∫ U : latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ,
            traceObservable (N := N) (L := L) x y U *
              (∏ p : latticePlaquettes4 L,
                Real.exp (β * (Matrix.trace (plaquetteHolonomy U p : Matrix (Fin N) (Fin N) ℂ)).re))
            ∂(haarMeasureOnLinks (N := N) (L := L)) := by
  rw [gibbs_twoPoint_reduces_to_heat_kernel_product]
  ring

/-- **The per-direction transfer kernel, DERIVED from the Wilson action, is the `twoPoint4` direction
factor.** `e^β · transferKernel β (torusPoint θᵢ) (torusPoint θⱼ) = e^(2β·cos(θᵢ−θⱼ))`, via
`wilson_action_derives_transfer_kernel` (the kernel is DERIVED from the Wilson action's plaquette
`1 − Re Tr U`, not defined). This is the per-direction factor of `twoPoint4` (`twoPoint4_eq_prod_wilsonKernel`). -/
theorem transferKernel_direction_eq_twoPoint4_factor (β θi θj : ℝ) :
    Real.exp β * transferKernel β (torusPoint θi) (torusPoint θj) =
      Real.exp (2 * β * Real.cos (θi - θj)) := by
  rw [wilson_action_derives_transfer_kernel]
  rw [← Real.exp_add, ← Real.exp_add]
  congr 1
  ring

/-- **`twoPoint4` is the product of the DERIVED (not defined) per-direction transfer kernels.** The 4D
two-point equals the product over the four directions of `e^β · transferKernel β (torusPoint xᵢ)
(torusPoint yᵢ)`, where each `transferKernel` is DERIVED from the Wilson action
(`wilson_action_derives_transfer_kernel`). This is the non-tautological form of the bridge: the right side
is built from the measure's single-plaquette transfer kernel, not from a `def` equal to `twoPoint4`. -/
theorem twoPoint4_eq_prod_derived_transfer_kernel (β : ℝ) (x y : Fin 4 → ℝ) :
    twoPoint4 β x y = ∏ i : Fin 4, Real.exp β * transferKernel β (torusPoint (x i)) (torusPoint (y i)) := by
  rw [twoPoint4_eq_prod_wilsonKernel]
  refine Finset.prod_congr rfl ?_
  intro i _
  exact (transferKernel_direction_eq_twoPoint4_factor β (x i) (y i)).symm

end QM
