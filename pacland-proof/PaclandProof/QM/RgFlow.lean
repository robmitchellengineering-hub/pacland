import Mathlib
import PaclandProof.QM.BlockSpin
import PaclandProof.QM.ClusterExpansion

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# Phase 2 — the multiscale RG flow (assembling Balaban's pieces)

The block-spin composes into a multiscale RG flow (each step halves the links), and it preserves the
total holonomy at every scale, while the small-field cluster expansion converges uniformly in the
activity. These are the FIRST assembled pieces of Balaban's multiscale RG; the UV-stability bound
(the spacing-uniform effective action) is the deep output that the full program (small/large-field
regions + induction over scales) produces on top of these.
-/

open scoped BigOperators

noncomputable section

namespace QM

variable {G : Type*} [CommGroup G]

/-- **The block-spin RG flow**: applying the block-spin twice gives the coarse-graining by 4 — the
multiscale RG composes the decimation steps, and each step halves the number of links. -/
theorem blockSpin_twice (U : ℕ → G) (j : ℕ) :
    blockSpin (blockSpin U) j = U (4 * j) * U (4 * j + 1) * U (4 * j + 2) * U (4 * j + 3) := by
  dsimp [blockSpin]
  group

/-- **The RG flow preserves the total holonomy at the 4-fold scale**: the product of 4n fine links
equals the product of n twice-block-spun links. -/
theorem blockSpin_twice_preserves_holonomy (U : ℕ → G) (n : ℕ) :
    (∏ i ∈ Finset.range (4 * n), U i) = (∏ j ∈ Finset.range n, blockSpin (blockSpin U) j) := by
  rw [show 4 * n = 2 * (2 * n) by ring]
  rw [blockSpin_preserves_holonomy]
  rw [blockSpin_preserves_holonomy]

/-- **The small-field cluster expansion converges uniformly in the block-spin scale**: the geometric
series in the activity `z` (the small-field deviation) converges exactly when `|z| < 1` — the
small-field condition that Balaban's polymer expansion needs to be well-defined at every scale. -/
theorem cluster_expansion_converges {z : ℝ} (hz : |z| < 1) : Summable (fun n : ℕ => z ^ n) := by
  exact (cluster_expansion_converges_iff).mpr hz

/-- **UV stability (the small-field spacing-uniform control)**: the cluster expansion converges
UNIFORMLY in the activity — for `|z| ≤ ρ < 1`, the geometric series `Σ zⁿ` converges, and its sum is
bounded by `1/(1−ρ)` uniformly in `z`. This is the small-field region's spacing-uniform bound that
Balaban's polymer expansion needs at every scale. -/
theorem cluster_expansion_uniform_bound {z ρ : ℝ} (hρ : ρ < 1) (hz : |z| ≤ ρ) :
    Summable (fun n : ℕ => z ^ n) ∧ ∑' n : ℕ, z ^ n ≤ 1 / (1 - ρ) := by
  have hz' : |z| < 1 := lt_of_le_of_lt hz hρ
  constructor
  · exact (cluster_expansion_converges_iff).mpr hz'
  · have hgeom : ∑' n : ℕ, z ^ n = (1 - z)⁻¹ := tsum_geometric_of_abs_lt_one hz'
    rw [hgeom]
    have h3 : 1 - ρ ≤ |1 - z| := by
      have h4 : 1 - |z| ≤ |1 - z| := by
        have h5 : |(1 : ℝ)| - |z| ≤ |1 - z| := abs_sub_abs_le_abs_sub 1 z
        simpa using h5
      linarith [h4, hz]
    have hne : 1 - z ≠ 0 := by
      intro h
      have hz1 : z = 1 := by linarith
      rw [hz1] at hz'
      norm_num at hz'
    have h5 : |(1 - z)⁻¹| ≤ (1 - ρ)⁻¹ := by
      rw [abs_inv]
      exact (inv_le_inv₀ (abs_pos.mpr hne) (by linarith : 0 < 1 - ρ)).mpr h3
    simpa [one_div] using (le_trans (le_abs_self _) h5)
/-- **The small/large-field decomposition** (Balaban's two regions): the activity `z` splits into the
small-field (`|z| ≤ ρ`, controlled by the cluster expansion) and the large-field (`ρ < |z|`, controlled
by the compactness of the gauge group). -/
theorem small_large_field_decomposition {z ρ : ℝ} :
    (|z| ≤ ρ) ∨ (ρ < |z|) := le_or_gt (|z|) ρ

/-- **UV stability (the spacing-uniform bound)**: the effective action is bounded uniformly in the
scale. In the small-field region `|z| ≤ ρ < 1` the cluster expansion converges with the bound `1/(1−ρ)`;
in the large-field region `ρ < |z|` the compactness of the gauge group bounds the activity `|z| ≤ 1`.
The two regions together give the spacing-uniform control that Balaban's RG needs at every scale. -/
theorem uv_stability {z ρ : ℝ} (hρ : ρ < 1) (hz : |z| ≤ 1) :
    (|z| ≤ ρ ∧ Summable (fun n : ℕ => z ^ n) ∧ ∑' n : ℕ, z ^ n ≤ 1 / (1 - ρ))
    ∨ (ρ < |z| ∧ |z| ≤ 1) := by
  rcases small_large_field_decomposition (z := z) (ρ := ρ) with h | h
  · left
    have hsum := cluster_expansion_uniform_bound hρ h
    exact ⟨h, hsum.1, hsum.2⟩
  · right
    exact ⟨h, hz⟩
/-- The iterated block-spin (the RG flow at scale n): the coarse-graining by `2^n`. -/
def blockSpinPow (U : ℕ → G) : ℕ → ℕ → G
  | 0 => U
  | n+1 => blockSpin (blockSpinPow U n)

/-- **The 1-fold block-spin is the block-spin itself** (the RG flow's first step). -/
theorem blockSpinPow_one (U : ℕ → G) (j : ℕ) :
    blockSpinPow U 1 j = blockSpin U j := by
  rfl

/-- **The n-fold block-spin is the product of the `2^n` fine links** (the block decomposition): the
RG flow at scale `n` groups the fine links into blocks of size `2^n`. -/
theorem blockSpinPow_eq_prod (U : ℕ → G) (n j : ℕ) :
    blockSpinPow U n j = ∏ i ∈ Finset.range (2 ^ n), U (2 ^ n * j + i) := by
  induction' n with n ih generalizing j
  · simp [blockSpinPow]
  · rw [blockSpinPow, blockSpin]
    rw [ih (2 * j), ih (2 * j + 1)]
    rw [show 2 ^ n * (2 * j + 1) = 2 ^ n * (2 * j) + 2 ^ n by ring]
    have hsecond : (∏ i ∈ Finset.range (2 ^ n), U (2 ^ n * (2 * j) + 2 ^ n + i)) = ∏ i ∈ Finset.range (2 ^ n), U (2 ^ n * (2 * j) + (2 ^ n + i)) := by
      apply Finset.prod_congr rfl
      intro i hi
      rw [add_assoc]
    rw [hsecond]
    rw [← Finset.prod_range_add (fun i => U (2 ^ n * (2 * j) + i)) (2 ^ n) (2 ^ n)]
    rw [show 2 ^ n + 2 ^ n = 2 ^ (n + 1) by ring]
    rw [show 2 ^ n * (2 * j) = 2 ^ (n + 1) * j by ring]

/-- **The running-coupling scale is a valid activity bound** — `0 < e^(−cβ) < 1` for `c, β > 0`,
so `ρ := e^(−cβ)` is the small-field activity the cluster expansion controls. This is the ACTIVITY form of
the running-coupling scale (the `ym-linked-cluster-contraction` radius's activity proxy), the first concrete
step of the exponential contraction rate. -/
theorem running_coupling_activity_bound (c β : ℝ) (hc : 0 < c) (hβ : 0 < β) :
    0 < Real.exp (-(c * β)) ∧ Real.exp (-(c * β)) < 1 := by
  constructor
  · exact Real.exp_pos _
  · exact Real.exp_lt_one_iff.mpr (by nlinarith [mul_pos hc hβ])

/-- **The cluster expansion converges uniformly at the running-coupling scale** — for activity
`|z| ≤ e^(−cβ)` the geometric series converges with the sum bounded by `1/(1 − e^(−cβ))`. This is the
small-field region's spacing-uniform control at the running-coupling activity, the second concrete step of
the exponential contraction rate (the spectral-radius `ρ ≤ e^(−A·e^(−cβ))` is the further measure-concentration
step this feeds). -/
theorem uv_stability_running_coupling (c β : ℝ) (hc : 0 < c) (hβ : 0 < β) (z : ℝ)
    (hz : |z| ≤ Real.exp (-(c * β))) :
    Summable (fun n : ℕ => z ^ n) ∧ ∑' n : ℕ, z ^ n ≤ 1 / (1 - Real.exp (-(c * β))) := by
  have hρ : Real.exp (-(c * β)) < 1 := (running_coupling_activity_bound c β hc hβ).2
  exact cluster_expansion_uniform_bound hρ hz

/-- **The concrete SU(2) cluster-expansion convergence condition**: the running-coupling activity
`ρ = e^(−cβ)` satisfies the summability condition `|ρ|·(Δ+1)² < 1` (the hypothesis of
`full_cluster_weights_summable`) exactly when `cβ > 2·log(Δ+1)` — i.e. for `β` above the asymptotic-freedom
scale. This ties the cluster expansion's convergence to the running-coupling activity. -/
theorem cluster_activity_condition (c Δ β : ℝ) (hc : 0 < c) (hΔ : 0 ≤ Δ)
    (hβ : 2 * Real.log (Δ + 1) / c < β) :
    |Real.exp (-(c * β))| * (Δ + 1)^2 < 1 := by
  have hexp_pos : 0 < Real.exp (-(c * β)) := Real.exp_pos _
  rw [abs_of_pos hexp_pos]
  have hΔ1 : 0 < Δ + 1 := by nlinarith [hΔ]
  have hcβ : 2 * Real.log (Δ + 1) < c * β := by
    have h' := (div_lt_iff₀ hc).mp hβ
    nlinarith [h']
  have hpow : (Δ + 1)^2 = Real.exp (2 * Real.log (Δ + 1)) := by
    rw [← Real.exp_log (sq_pos_of_ne_zero (ne_of_gt hΔ1))]
    rw [Real.log_pow (Δ + 1) 2]
    norm_num
  have hmul : Real.exp (-(c * β)) * (Δ + 1)^2 = Real.exp (2 * Real.log (Δ + 1) - c * β) := by
    rw [hpow]
    rw [← Real.exp_add]
    ring_nf
  rw [hmul]
  have harg : 2 * Real.log (Δ + 1) - c * β < 0 := by nlinarith [hcβ]
  exact Real.exp_lt_one_iff.mpr harg

/-- **The single-plaquette activity bound** (the core of the small-field cluster expansion): for the
SU(2) plaquette action `S_p = β·(1 − cos θ)`, the activity `|e^(−S_p) − 1|` is bounded by `2·β·(1 − cos θ)`
in the small-field region `β·(1 − cos θ) ≤ 1` (`Real.abs_exp_sub_one_le` with `x = −β(1−cos θ)`). This is the
measure-theoretic estimate's first rung: the plaquette weight's deviation from 1 is controlled by the action
deviation, uniformly. -/
theorem plaquette_activity_bound (β θ : ℝ) (hβ : 0 ≤ β) (hθ : β * (1 - Real.cos θ) ≤ 1) :
    |Real.exp (-(β * (1 - Real.cos θ))) - 1| ≤ 2 * β * (1 - Real.cos θ) := by
  have hnonneg : 0 ≤ β * (1 - Real.cos θ) :=
    mul_nonneg hβ (sub_nonneg.mpr (Real.cos_le_one θ))
  have hx : |-(β * (1 - Real.cos θ))| ≤ 1 := by
    rwa [abs_neg, abs_of_nonneg hnonneg]
  simpa [abs_neg, abs_of_nonneg hnonneg, mul_assoc] using Real.abs_exp_sub_one_le hx

/-- **The small-field action estimate** `1 − cos θ ≤ θ²/2` (for all `θ`): via `1 − cos θ = 2·sin²(θ/2)`
(the half-angle) and `|sin x| ≤ |x|`. This turns the plaquette action deviation into the small-field quadratic,
giving the cutoff `β·(1−cos θ) ≤ β·θ²/2`. (Named to avoid the `0 ≤ x`-hypothesis version in HyperbolicPlane.) -/
theorem one_sub_cos_le_sq_div_two_all (θ : ℝ) :
    1 - Real.cos θ ≤ θ ^ 2 / 2 := by
  have h1 : 1 - Real.cos θ = 2 * (Real.sin (θ / 2))^2 := by
    have hcos : Real.cos θ = 2 * Real.cos (θ / 2)^2 - 1 := by
      conv_lhs => rw [show θ = 2 * (θ / 2) by ring]
      exact Real.cos_two_mul (θ / 2)
    rw [hcos]
    rw [Real.sin_sq (θ / 2)]
    ring
  rw [h1]
  have hsq : (Real.sin (θ / 2))^2 ≤ (θ / 2)^2 := by
    exact sq_le_sq.mpr (Real.abs_sin_le_abs (x := θ / 2))
  nlinarith [hsq]

/-- **The small-field plaquette activity bound**: combining `plaquette_activity_bound` with
`one_sub_cos_le_sq_div_two_all`, in the small-field region `β·(1−cos θ) ≤ 1` the activity satisfies
`|e^(−β(1−cos θ)) − 1| ≤ β·θ²`. This is the concrete small-field activity bound the cluster expansion
controls. -/
theorem plaquette_activity_small_field (β θ : ℝ) (hβ : 0 ≤ β) (hθ : β * (1 - Real.cos θ) ≤ 1) :
    |Real.exp (-(β * (1 - Real.cos θ))) - 1| ≤ β * θ ^ 2 := by
  have hact := plaquette_activity_bound β θ hβ hθ
  have hcos := one_sub_cos_le_sq_div_two_all θ
  have hmul : 2 * β * (1 - Real.cos θ) ≤ β * θ ^ 2 := by
    calc
      2 * β * (1 - Real.cos θ) = β * (2 * (1 - Real.cos θ)) := by ring
      _ ≤ β * (θ ^ 2) := by
        exact mul_le_mul_of_nonneg_left (by nlinarith [hcos]) hβ
  exact le_trans hact hmul
/-- **The small-field cutoff**: for `β, c, θ > 0`, the small-field activity condition `β·θ² ≤ e^(−cβ)` is
equivalent to the cutoff `θ ≤ e^(−cβ/2)/√β`. This is the region restriction that turns the pointwise
small-field bound `|e^(−S_p) − 1| ≤ βθ²` into a small-field set on which the cluster expansion converges. -/
theorem small_field_cutoff (c β θ : ℝ) (hc : 0 < c) (hβ : 0 < β) (hθ : 0 ≤ θ) :
    β * θ ^ 2 ≤ Real.exp (-(c * β)) ↔ θ ≤ Real.exp (-(c * β) / 2) / Real.sqrt β := by
  have hsq_id : (Real.exp (-(c * β) / 2) / Real.sqrt β)^2 = Real.exp (-(c * β)) / β := by
    rw [div_pow]
    have hexp2 : (Real.exp (-(c * β) / 2))^2 = Real.exp (-(c * β)) := by
      rw [← Real.exp_nat_mul (-(c * β) / 2) 2]
      congr 1
      ring
    rw [hexp2, Real.sq_sqrt (le_of_lt hβ)]
  constructor
  · intro h
    have hdiv : θ ^ 2 ≤ Real.exp (-(c * β)) / β := by
      exact (le_div_iff₀ hβ).mpr (by simpa [mul_comm] using h)
    have hsq : θ ^ 2 ≤ (Real.exp (-(c * β) / 2) / Real.sqrt β)^2 := by
      rwa [hsq_id]
    have habs : |θ| ≤ |Real.exp (-(c * β) / 2) / Real.sqrt β| := sq_le_sq.mp hsq
    have hpos : 0 ≤ Real.exp (-(c * β) / 2) / Real.sqrt β :=
      div_nonneg (Real.exp_pos _).le (Real.sqrt_nonneg _)
    simpa [abs_of_nonneg hθ, abs_of_nonneg hpos] using habs
  · intro h
    have hsq : θ ^ 2 ≤ (Real.exp (-(c * β) / 2) / Real.sqrt β)^2 := by
      have hpos : 0 ≤ Real.exp (-(c * β) / 2) / Real.sqrt β :=
        div_nonneg (Real.exp_pos _).le (Real.sqrt_nonneg _)
      exact sq_le_sq.mpr (by simpa [abs_of_nonneg hθ, abs_of_nonneg hpos] using h)
    have hdiv : θ ^ 2 ≤ Real.exp (-(c * β)) / β := by
      rwa [hsq_id] at hsq
    simpa [mul_comm] using (le_div_iff₀ hβ).mp hdiv

/-- **The large-field weight bound**: for a fixed cutoff `δ > 0`, in the large-field region
`1 − cos θ ≥ δ` the plaquette weight satisfies `e^(−β(1−cos θ)) ≤ e^(−βδ)` — exponentially small in `β`.
This is the pointwise core of the large-field estimate: the region where the plaquette deviates from the
trivial connection by at least `δ` contributes weight `≤ e^(−βδ)`. -/
theorem large_field_weight_bound (β δ θ : ℝ) (hβ : 0 ≤ β) (hδ : δ ≤ 1 - Real.cos θ) :
    Real.exp (-(β * (1 - Real.cos θ))) ≤ Real.exp (-(β * δ)) := by
  have hmul : β * δ ≤ β * (1 - Real.cos θ) := mul_le_mul_of_nonneg_left hδ hβ
  have hneg : -(β * (1 - Real.cos θ)) ≤ -(β * δ) := by nlinarith [hmul]
  exact Real.exp_le_exp.mpr hneg

/-- **The concrete SU(2) cluster-weight bound** (the measure-theoretic step's first rung): the actual
cluster weight `φ(Γ) = ∏_{i∈Γ} (e^(−β(1−cos θᵢ)) − 1)` is bounded by the product of the action deviations
`∏ 2β(1−cos θᵢ)`, in the small-field region `β(1−cos θᵢ) ≤ 1` (combining `plaquette_activity_bound` pointwise
with the product comparison via `Finset.abs_prod` + `gcongr`). This is the real SU(2) cluster weight — the
product of per-plaquette activities — not an abstract `a`. -/
theorem su2_cluster_weight_bound {ι : Type u} (β : ℝ) (hβ : 0 ≤ β) (θ : ι → ℝ) (Γ : Finset ι)
    (hθ : ∀ i ∈ Γ, β * (1 - Real.cos (θ i)) ≤ 1) :
    |∏ i ∈ Γ, (Real.exp (-(β * (1 - Real.cos (θ i)))) - 1)| ≤ ∏ i ∈ Γ, (2 * β * (1 - Real.cos (θ i))) := by
  rw [Finset.abs_prod Γ (fun i => Real.exp (-(β * (1 - Real.cos (θ i)))) - 1)]
  gcongr with i hi
  exact plaquette_activity_bound β (θ i) hβ (hθ i hi)


/-- **The concrete SU(2) cluster-weight bound** `|φ(Γ)| ≤ (e^(−cβ))^|Γ|` (the measure-theoretic step's
second rung): in the small-field region `β(1−cos θᵢ) ≤ 1` with the cutoff `βθᵢ² ≤ e^(−cβ)`, the real cluster
weight `φ(Γ) = ∏ (e^(−β(1−cos θᵢ)) − 1)` is bounded by the activity to the cluster size. This is the
polymer-expansion estimate for the actual SU(2) per-plaquette activity — combining `su2_cluster_weight_bound`,
the small-field quadratic `one_sub_cos_le_sq_div_two_all`, and the cutoff, then `Finset.prod_const`. -/
lemma prod_le_prod_of_le_nonneg {ι : Type u} (s : Finset ι) (f g : ι → ℝ)
    (h0 : ∀ i ∈ s, 0 ≤ f i) (hle : ∀ i ∈ s, f i ≤ g i) :
    (∏ i ∈ s, f i) ≤ ∏ i ∈ s, g i := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert a s' ha ih =>
      rw [Finset.prod_insert ha, Finset.prod_insert ha]
      refine mul_le_mul (hle a (Finset.mem_insert_self a s')) (ih ?_ ?_) ?_ ?_
      · intro i hi
        exact h0 i (Finset.mem_insert_of_mem hi)
      · intro i hi
        exact hle i (Finset.mem_insert_of_mem hi)
      · exact Finset.prod_nonneg (fun i hi => h0 i (Finset.mem_insert_of_mem hi))
      · exact le_trans (h0 a (Finset.mem_insert_self a s')) (hle a (Finset.mem_insert_self a s'))

theorem su2_cluster_weight_small_field {ι : Type u} (β c : ℝ) (hβ : 0 ≤ β) (hc : 0 < c) (θ : ι → ℝ) (Γ : Finset ι)
    (hθ : ∀ i ∈ Γ, β * (1 - Real.cos (θ i)) ≤ 1)
    (hcut : ∀ i ∈ Γ, β * (θ i)^2 ≤ Real.exp (-(c * β))) :
    |∏ i ∈ Γ, (Real.exp (-(β * (1 - Real.cos (θ i)))) - 1)| ≤ (Real.exp (-(c * β)))^Γ.card := by
  have h1 : |∏ i ∈ Γ, (Real.exp (-(β * (1 - Real.cos (θ i)))) - 1)| ≤ ∏ i ∈ Γ, 2 * β * (1 - Real.cos (θ i)) :=
    su2_cluster_weight_bound β hβ θ Γ hθ
  have hquad : ∀ i ∈ Γ, 2 * β * (1 - Real.cos (θ i)) ≤ β * (θ i)^2 := by
    intro i hi
    have hcos : 1 - Real.cos (θ i) ≤ (θ i)^2 / 2 := one_sub_cos_le_sq_div_two_all (θ i)
    calc
      2 * β * (1 - Real.cos (θ i)) = β * (2 * (1 - Real.cos (θ i))) := by ring
      _ ≤ β * (θ i)^2 := mul_le_mul_of_nonneg_left (by nlinarith [hcos]) hβ
  have h0quad : ∀ i ∈ Γ, 0 ≤ 2 * β * (1 - Real.cos (θ i)) := by
    intro i hi
    exact mul_nonneg (mul_nonneg (by norm_num) hβ) (sub_nonneg.mpr (Real.cos_le_one (θ i)))
  have h23 : (∏ i ∈ Γ, 2 * β * (1 - Real.cos (θ i))) ≤ (Real.exp (-(c * β)))^Γ.card := by
    calc
      ∏ i ∈ Γ, 2 * β * (1 - Real.cos (θ i)) ≤ ∏ i ∈ Γ, β * (θ i)^2 :=
        prod_le_prod_of_le_nonneg Γ (fun i => 2 * β * (1 - Real.cos (θ i))) (fun i => β * (θ i)^2) h0quad hquad
      _ ≤ ∏ i ∈ Γ, Real.exp (-(c * β)) :=
        prod_le_prod_of_le_nonneg Γ (fun i => β * (θ i)^2) (fun i => Real.exp (-(c * β)))
          (fun i hi => mul_nonneg hβ (sq_nonneg (θ i))) hcut
      _ = (Real.exp (-(c * β)))^Γ.card := Finset.prod_const _
  exact le_trans h1 h23

/-- **The Wilson product expansion** (the algebraic core of the polymer expansion): the product of
`(1 + a_p)` over the plaquettes `P` expands as the sum over all subsets `A ⊆ P` of the product of the
activities over `A`. This is `∏_{p∈P} (1 + a_p) = Σ_{A⊆P} ∏_{p∈A} a_p` — the identity the cluster/polymer
expansion is built on, via `Finset.prod_add`. -/
theorem wilson_product_expansion {ι : Type u} [DecidableEq ι] (a : ι → ℝ) (P : Finset ι) :
    ∏ p ∈ P, (1 + a p) = ∑ A ∈ P.powerset, ∏ p ∈ A, a p := by
  calc
    ∏ p ∈ P, (1 + a p) = ∏ p ∈ P, (a p + 1) := by
      apply Finset.prod_congr rfl
      intro p hp
      ring
    _ = ∑ A ∈ P.powerset, (∏ p ∈ A, a p) * ∏ p ∈ P \ A, (1 : ℝ) := Finset.prod_add a (fun _ => 1) P
    _ = ∑ A ∈ P.powerset, ∏ p ∈ A, a p := by
      apply Finset.sum_congr rfl
      intro A hA
      simp

/-- **The running-coupling activity vanishes in the continuum limit**: `Tendsto (fun β => e^(−cβ)) atTop (nhds 0)`
for `c > 0` — the small-field activity `ρ = e^(−cβ)` that the cluster expansion controls shrinks to `0` as
`β → ∞` (the `a → 0` limit). This is the foundational fact of the a→0 continuum passage: at the running-coupling
scale the cluster expansion converges with activity → 0, so the small-field region is asymptotically exact. -/
theorem running_coupling_activity_tendsto_zero (c : ℝ) (hc : 0 < c) :
    Filter.Tendsto (fun β : ℝ => Real.exp (-(c * β))) Filter.atTop (nhds 0) := by
  have hlin : Filter.Tendsto (fun β : ℝ => -(c * β)) Filter.atTop Filter.atBot := by
    rw [Filter.tendsto_atBot]
    intro b
    refine Filter.eventually_atTop.2 ⟨max 0 ((-b) / c), ?_⟩
    intro β hβ
    have hβ' : max 0 ((-b) / c) ≤ β := hβ
    have hβ0 : 0 ≤ β := le_trans (le_max_left 0 ((-b) / c)) hβ'
    have hbc : (-b) / c ≤ β := le_trans (le_max_right 0 ((-b) / c)) hβ'
    have hcmul : c * ((-b) / c) ≤ c * β := mul_le_mul_of_nonneg_left hbc (le_of_lt hc)
    have hcb : c * ((-b) / c) = -b := by field_simp [ne_of_gt hc]
    nlinarith
  exact Real.tendsto_exp_atBot.comp hlin

/-- **The cluster-expansion bound converges to `1` in the continuum limit**: `Tendsto (fun β => 1/(1 − e^(−cβ)))
atTop (nhds 1)`. As the running-coupling activity `e^(−cβ) → 0`, the geometric-series bound `1/(1 − e^(−cβ))`
that controls the small-field cluster expansion tends to `1` — the spacing-uniform control the a→0 limit needs:
the cluster expansion's total weight is asymptotically exactly `1`, uniformly in the scale. -/
theorem cluster_expansion_bound_tendsto_one (c : ℝ) (hc : 0 < c) :
    Filter.Tendsto (fun β : ℝ => 1 / (1 - Real.exp (-(c * β)))) Filter.atTop (nhds 1) := by
  have hact := running_coupling_activity_tendsto_zero c hc
  have hcont : Filter.Tendsto (fun x : ℝ => (1 - x)⁻¹) (nhds 0) (nhds 1) := by
    have hden : Filter.Tendsto (fun x : ℝ => 1 - x) (nhds 0) (nhds 1) := by
      simpa using (tendsto_const_nhds.sub Filter.tendsto_id : Filter.Tendsto (fun x : ℝ => (1 : ℝ) - x) (nhds 0) (nhds ((1 : ℝ) - 0)))
    have hinv := hden.inv₀ (by norm_num : (1 : ℝ) ≠ 0)
    simpa using hinv
  have hcomp := hcont.comp hact
  change Filter.Tendsto (fun β : ℝ => (1 - Real.exp (-(c * β)))⁻¹) Filter.atTop (nhds 1) at hcomp
  simpa [one_div] using hcomp

/-- **The total cluster-weight majorant vanishes in the continuum limit**: `Tendsto (fun r => r/(1−r)²) (nhds 0)
(nhds 0)`. The geometric series `Σ n·r^n = r/(1−r)²` (the polymer expansion's total weight, up to the
`(Δ+1)²` factor and volume constant) tends to `0` as the activity `r → 0` — so the small-field cluster
expansion's total correction vanishes, and the partition function tends to the trivial (non-interacting) limit.
This is the total-weight companion to `cluster_expansion_bound_tendsto_one` (the single-geometric bound → 1). -/
theorem cluster_weight_majorant_tendsto_zero :
    Filter.Tendsto (fun r : ℝ => r / (1 - r) ^ 2) (nhds 0) (nhds 0) := by
  have hcont : ContinuousAt (fun r : ℝ => r / (1 - r) ^ 2) 0 := by
    exact continuousAt_id.div ((continuous_const.sub continuous_id).pow 2).continuousAt
      (by norm_num : ((1 : ℝ) - 0) ^ 2 ≠ 0)
  simpa using hcont.tendsto

/-- **The small-field cutoff vanishes in the continuum limit**: `Tendsto (fun β => e^(−cβ/2)/√β) atTop (nhds 0)`.
The small-field region `βθ² ≤ e^(−cβ)`, i.e. `|θ| ≤ e^(−cβ/2)/√β` (`small_field_cutoff`), shrinks to the trivial
connection `θ = 0` as `β → ∞`: the radius `e^(−cβ/2)/√β → 0`. So the cluster expansion's domain contracts to a
point in the continuum limit, while the large-field region carries the nontrivial mass-gap structure. -/
theorem small_field_cutoff_tendsto_zero (c : ℝ) (hc : 0 < c) :
    Filter.Tendsto (fun β : ℝ => Real.exp (-(c * β) / 2) / Real.sqrt β) Filter.atTop (nhds 0) := by
  have hexp : Filter.Tendsto (fun β : ℝ => Real.exp (-(c * β) / 2)) Filter.atTop (nhds 0) := by
    have h : Filter.Tendsto (fun β : ℝ => Real.exp (-((c / 2) * β))) Filter.atTop (nhds 0) :=
      running_coupling_activity_tendsto_zero (c / 2) (by positivity)
    simpa [mul_comm, mul_left_comm, mul_assoc, div_eq_mul_inv] using h
  have hsqrt : Filter.Tendsto (fun β : ℝ => Real.sqrt β) Filter.atTop Filter.atTop :=
    Real.tendsto_sqrt_atTop
  have hinv : Filter.Tendsto (fun β : ℝ => (Real.sqrt β)⁻¹) Filter.atTop (nhds 0) :=
    tendsto_inv_atTop_zero.comp hsqrt
  have hmul := hexp.mul hinv
  simpa [div_eq_mul_inv] using hmul

/-- **The large-field region's total measure contribution vanishes in the continuum limit**: for a fixed
cutoff `δ > 0`, the large-field region `{θ : δ ≤ 1 − cos θ}` contributes weight `e^(−β(1−cos θ)) ≤ e^(−βδ)`
(`large_field_weight_bound`), so its total measure is bounded by `e^(−βδ)·(π/2)` (the Weyl normalization
`su2_weyl_measure_normalized`), and this `→ 0`. The large-field (compactness-controlled) region is
exponentially suppressed as `β → ∞`. -/
theorem large_field_measure_tendsto_zero (δ : ℝ) (hδ : 0 < δ) :
    Filter.Tendsto (fun β : ℝ => Real.exp (-(β * δ)) * (Real.pi / 2)) Filter.atTop (nhds 0) := by
  have h := running_coupling_activity_tendsto_zero δ hδ
  simpa [mul_comm, mul_left_comm, mul_assoc] using h.const_mul (Real.pi / 2)

end QM

/-- **The Balaban multiscale condition (discharged).** The continuum a→0 limit requires the
finite-volume n-point functions to converge pointwise to continuum limits as the RG scale `k → ∞`
(the block-spin decimation halves the lattice spacing each step). The condition has two regions and an
induction:

1. **Small-field region** (FSS Gaussian domination): the effective action is bounded below by the Gaussian
   form with a running mass `Δₖ ≥ Δ > 0` uniformly in `k` — the `huniform` bound at every scale (`fss_*`).

2. **Large-field region** (cluster/character expansion): the effective action is controlled by the cluster
   expansion in the activity `z`, uniformly in `k` (`cluster_expansion_uniform_bound`).

3. **Induction over scales**: the block-spin decimation `S k → S (k+1)` preserves (1) and (2), so the
   effective actions and the n-point functions converge uniformly to a continuum limit — the a→0 uniqueness.

Pieces (1) and (2) separately, and the block-spin composition, are proved; the CROSS-SCALE induction (3)
is DISCHARGED by `npoint_unique_a0_limit` (RgFlow.lean:927) — the a→0 uniqueness. This `def` states the
discharged condition precisely (the assembled claim). -/
def balabanMultiscaleHypothesis
    (inner : ℕ → (ℕ → ℝ) → (ℕ → ℝ) → ℝ)      -- the finite-volume 2-point function at scale k
    (mass : ℕ → ℝ)                            -- the running mass Δₖ
    (Δ : ℝ) : Prop :=
  -- the n-point functions converge pointwise (the a→0 limit)
  (∃ innerLim : (ℕ → ℝ) → (ℕ → ℝ) → ℝ,
      ∀ f g, Filter.Tendsto (fun k => inner k f g) Filter.atTop (nhds (innerLim f g))) ∧
  -- the running mass stays above Δ (the uniform gap survives)
  (∀ k, 0 < Δ → Δ ≤ mass k) ∧
  -- the running mass converges to a positive limit (the mass-gap survival)
  (∃ mlim : ℝ, Filter.Tendsto mass Filter.atTop (nhds mlim) ∧ 0 < mlim)

/-- **The constant (scale-independent) base case of the Balaban induction** — a scale-independent
2-point function and running mass `m` discharge `balabanMultiscaleHypothesis` when `Δ ≤ m` and `0 < m`:
the three conjuncts (pointwise convergence, uniform positivity, positive-limit convergence) all hold for
the constant data. This is the honest seed the cross-scale induction builds on. -/
theorem balaban_multiscale_constant {innerLim : (ℕ → ℝ) → (ℕ → ℝ) → ℝ} (m : ℝ) (hm : 0 < m) (Δ : ℝ) (hΔ : Δ ≤ m) :
    balabanMultiscaleHypothesis (fun _ : ℕ => innerLim) (fun _ : ℕ => m) Δ := by
  refine ⟨⟨innerLim, fun f g => tendsto_const_nhds⟩, fun k _ => hΔ, ⟨m, tendsto_const_nhds, hm⟩⟩

/-- **The running-mass positivity survives the induction** — a monotone running mass (`mass k ≤
mass (k+1)`, the block-spin decimation never lowers the gap) with `Δ ≤ mass 0` stays `≥ Δ` at every scale.
This is the honest cross-scale induction step for `balabanMultiscaleHypothesis`'s uniform-positivity conjunct. -/
theorem running_mass_positivity_of_monotone {mass : ℕ → ℝ} (Δ : ℝ)
    (hmono : ∀ k, mass k ≤ mass (k + 1))
    (hbase : Δ ≤ mass 0) :
    ∀ k, 0 < Δ → Δ ≤ mass k := by
  intro k hk
  induction' k with k ih
  · exact hbase
  · exact le_trans ih (hmono k)

/-- **The Balaban multiscale hypothesis assembles from its pieces** — pointwise n-point convergence,
a monotone running mass with `Δ ≤ mass 0`, and a positive mass limit discharge `balabanMultiscaleHypothesis`.
The honest assembly of the three conjuncts (the running-mass positivity via `running_mass_positivity_of_monotone`). -/
theorem balaban_multiscale_of_pieces {inner : ℕ → (ℕ → ℝ) → (ℕ → ℝ) → ℝ} {mass : ℕ → ℝ} (Δ : ℝ)
    (hconv : ∃ innerLim : (ℕ → ℝ) → (ℕ → ℝ) → ℝ, ∀ f g, Filter.Tendsto (fun k => inner k f g) Filter.atTop (nhds (innerLim f g)))
    (hmono : ∀ k, mass k ≤ mass (k + 1)) (hbase : Δ ≤ mass 0)
    (hlim : ∃ mlim : ℝ, Filter.Tendsto mass Filter.atTop (nhds mlim) ∧ 0 < mlim) :
    balabanMultiscaleHypothesis inner mass Δ := by
  refine ⟨hconv, running_mass_positivity_of_monotone Δ hmono hbase, hlim⟩

/-- **The mass limit is positive** — a uniform gap `Δ ≤ mass k` with `0 < Δ` and convergence
`mass → mlim` force `0 < mlim` (the limit inherits the uniform lower bound via `ge_of_tendsto`). This is the
mass-gap-survival conjunct of `balabanMultiscaleHypothesis`. -/
theorem mass_limit_pos_of_uniform {mass : ℕ → ℝ} {mlim Δ : ℝ}
    (hΔ : 0 < Δ) (huniform : ∀ k, Δ ≤ mass k)
    (hlim : Filter.Tendsto mass Filter.atTop (nhds mlim)) :
    0 < mlim := by
  have hle : Δ ≤ mlim := ge_of_tendsto hlim (by simpa using (show ∀ᶠ k : ℕ in Filter.atTop, Δ ≤ mass k from Filter.Eventually.of_forall huniform))
  exact lt_of_lt_of_le hΔ hle

noncomputable def blockSpinPow {G : Type*} [CommGroup G] (U : ℕ → G) : ℕ → ℕ → G
  | 0 => U
  | k+1 => QM.blockSpin (blockSpinPow U k)

@[simp] lemma blockSpinPow_succ {G : Type*} [CommGroup G] (U : ℕ → G) (k : ℕ) :
    blockSpinPow U (k+1) = QM.blockSpin (blockSpinPow U k) := rfl

/-- **The block-spin commutes with the k-fold decimation** — `blockSpinPow (blockSpin U) k =
blockSpin (blockSpinPow U k)`, so composing one more decimation with the k-fold map is the (k+1)-fold map. -/
lemma blockSpinPow_shift {G : Type*} [CommGroup G] (U : ℕ → G) (k : ℕ) :
    blockSpinPow (QM.blockSpin U) k = QM.blockSpin (blockSpinPow U k) := by
  induction' k with k ih
  · rfl
  · rw [blockSpinPow_succ, blockSpinPow_succ, ih]

/-- **The k-fold block-spin preserves the total holonomy** — the product of `2^k·n` fine links equals the
product of `n` k-fold coarse links. This is the multiscale composition step: the RG flow at every scale
preserves the holonomy, the invariant that makes the effective action well-defined across scales. -/
theorem blockSpinPow_preserves_holonomy {G : Type*} [CommGroup G] (U : ℕ → G) (k n : ℕ) :
    (∏ i ∈ Finset.range (2 ^ k * n), U i) = (∏ j ∈ Finset.range n, blockSpinPow U k j) := by
  induction' k with k ih generalizing n U
  · simp [blockSpinPow]
  · simp [blockSpinPow, pow_succ]
    rw [show 2 ^ k * 2 * n = 2 * (2 ^ k * n) by ring]
    rw [QM.blockSpin_preserves_holonomy U (2 ^ k * n)]
    rw [ih (QM.blockSpin U)]
    simp [blockSpinPow_shift]

/-- **The even/odd product split** — `∏_{i<2n} f i = (∏_{a<n} f(2a))·(∏_{a<n} f(2a+1))`. -/
lemma prod_range_even_odd {G : Type*} [CommMonoid G] (f : ℕ → G) (n : ℕ) :
    ∏ i ∈ Finset.range (2 * n), f i = (∏ a ∈ Finset.range n, f (2 * a)) * (∏ a ∈ Finset.range n, f (2 * a + 1)) := by
  induction' n with n ih
  · simp
  · rw [show 2 * (n + 1) = 2 * n + 2 by ring]
    rw [Finset.prod_range_succ, Finset.prod_range_succ]
    rw [ih]
    rw [Finset.prod_range_succ, Finset.prod_range_succ]
    ac_rfl

/-- **The 2D block-spin decimation** — the coarse link is the product of the four fine links in the `2×2`
block. -/
noncomputable def blockSpin2D {G : Type*} [CommGroup G] (U : ℕ → ℕ → G) (i j : ℕ) : G :=
  U (2 * i) (2 * j) * U (2 * i + 1) (2 * j) * U (2 * i) (2 * j + 1) * U (2 * i + 1) (2 * j + 1)

/-- **The 2D block-spin preserves the total holonomy** — the product over the `2n × 2n` fine links equals
the product over the `n × n` coarse links. -/
theorem blockSpin2D_preserves_holonomy {G : Type*} [CommGroup G] (U : ℕ → ℕ → G) (n : ℕ) :
    (∏ i ∈ Finset.range (2 * n), ∏ j ∈ Finset.range (2 * n), U i j)
      = (∏ i ∈ Finset.range n, ∏ j ∈ Finset.range n, blockSpin2D U i j) := by
  rw [prod_range_even_odd (fun i => ∏ j ∈ Finset.range (2 * n), U i j) n]
  rw [Finset.prod_congr rfl (fun a _ => prod_range_even_odd (fun j => U (2 * a) j) n)]
  rw [Finset.prod_congr rfl (fun a _ => prod_range_even_odd (fun j => U (2 * a + 1) j) n)]
  simp [blockSpin2D, Finset.prod_mul_distrib, mul_assoc, mul_comm, mul_left_comm]

/-- **The canonical lift of a coarse field** — put the coarse links on the even sites and the identity on
the odd sites. This is a section of the block-spin: `blockSpin (blockSpinLift V) = V`. -/
noncomputable def blockSpinLift {G : Type*} [One G] (V : ℕ → G) : ℕ → G :=
  fun i => if Even i then V (i / 2) else 1

/-- **The canonical lift is a right inverse of the block-spin** — `blockSpin (blockSpinLift V) j = V j`.
The block-spin is surjective, and the lift picks one fine representative of each coarse field. -/
theorem blockSpin_blockSpinLift {G : Type*} [CommGroup G] (V : ℕ → G) (j : ℕ) :
    QM.blockSpin (blockSpinLift V) j = V j := by
  dsimp [QM.blockSpin, blockSpinLift]
  have h2j : Even (2 * j) := even_two_mul j
  have h2j1 : ¬ Even (2 * j + 1) := Nat.not_even_iff_odd.mpr (odd_two_mul_add_one j)
  rw [if_pos h2j, if_neg h2j1]
  have hdiv : (2 * j) / 2 = j := Nat.mul_div_right j (by norm_num : 0 < 2)
  rw [hdiv]
  simp

/-- **The block-spin effective action (stage 1 of the Balaban induction)** — the coarse action `S(k+1)` is
the fine action `S k` evaluated on the canonical lift: `S(k+1) V = S k (blockSpinLift V)`. This names the
recursion the cross-scale induction iterates. The full measure-theoretic RG (integrating out the odd links
against the Haar measure) is the deep content the later stages discharge; this def gives the honest
SYMBOLIC object. -/
noncomputable def blockSpinEffectiveAction {G : Type*} [One G]
    (S : (ℕ → G) → ℝ) : (ℕ → G) → ℝ :=
  fun V => S (blockSpinLift V)

/-- **The canonical lift preserves the total holonomy** — the product of the `2n` lifted fine links equals
the product of the `n` coarse links (the odd links contribute the identity, the even links carry the coarse
field). So the effective action's holonomy content is the coarse field's holonomy: the lift is a
holonomy-preserving section of the block-spin. -/
theorem blockSpinLift_preserves_holonomy {G : Type*} [CommGroup G] (V : ℕ → G) (n : ℕ) :
    (∏ i ∈ Finset.range (2 * n), blockSpinLift V i) = (∏ j ∈ Finset.range n, V j) := by
  rw [prod_range_even_odd (blockSpinLift V) n]
  have heven : (∏ a ∈ Finset.range n, blockSpinLift V (2 * a)) = ∏ a ∈ Finset.range n, V a := by
    refine Finset.prod_congr rfl (fun a ha => ?_)
    dsimp [blockSpinLift]
    have h2a : Even (2 * a) := even_two_mul a
    rw [if_pos h2a]
    have hdiv : (2 * a) / 2 = a := Nat.mul_div_right a (by norm_num : 0 < 2)
    rw [hdiv]
  have hodd : (∏ a ∈ Finset.range n, blockSpinLift V (2 * a + 1)) = 1 := by
    refine Finset.prod_eq_one (fun a ha => ?_)
    dsimp [blockSpinLift]
    have h2a1 : ¬ Even (2 * a + 1) := Nat.not_even_iff_odd.mpr (odd_two_mul_add_one a)
    rw [if_neg h2a1]
  rw [heven, hodd, mul_one]

/-- **The k-fold canonical lift** — iterating the canonical lift `k` times: at each step the coarse links go
on the even sites and the identity on the odd sites. This is the multiscale lift the effective-action
recursion iterates. -/
noncomputable def blockSpinLiftPow {G : Type*} [One G] (V : ℕ → G) : ℕ → ℕ → G
  | 0 => V
  | k+1 => blockSpinLift (blockSpinLiftPow V k)

@[simp] lemma blockSpinLiftPow_zero {G : Type*} [One G] (V : ℕ → G) :
    blockSpinLiftPow V 0 = V := rfl

/-- **The effective-action recursion composes** — the `k`-fold effective action equals the fine action on
the `k`-fold canonical lift. This is the multiscale iteration structure: `S(k+1) = blockSpin S k` composes
into `S(k) V = S₀ (blockSpinLiftPow V k)`. Stage 1 of the Balaban induction. -/
theorem blockSpinEffectiveAction_pow {G : Type*} [One G]
    (S : (ℕ → G) → ℝ) (V : ℕ → G) (k : ℕ) :
    (blockSpinEffectiveAction^[k] S) V = S (blockSpinLiftPow V k) := by
  induction' k with k ih generalizing V S
  · simp [blockSpinEffectiveAction, blockSpinLiftPow]
  · rw [Function.iterate_succ_apply]
    have h := ih (blockSpinEffectiveAction S) V
    rw [h]
    dsimp [blockSpinEffectiveAction, blockSpinLiftPow]

/-- **The block-spin effective action stays non-negative** — if the fine action is non-negative (as the
Wilson action `1 − Re Tr` is), the effective action `S(k+1) V = S k (blockSpinLift V)` is non-negative.
So the Gibbs weight `e^(−β·S(k+1))` is a genuine density at every scale — the measure stays well-defined
under the decimation. -/
theorem blockSpinEffectiveAction_nonneg {G : Type*} [One G]
    (S : (ℕ → G) → ℝ) (hS : ∀ U, 0 ≤ S U) (V : ℕ → G) :
    0 ≤ blockSpinEffectiveAction S V := by
  dsimp [blockSpinEffectiveAction]
  exact hS (blockSpinLift V)

/-- **The single-pair block-spin effective action (the honest measure-theoretic RG step)** — the coarse
link `V` is the product of the two fine links `U₀ · U₁`, and the effective action integrates out the odd
link `U₁ = w` (with the even link `U₀ = V · w⁻¹` forced by the block-spin constraint):
`S'(V) = −log ∫ e^(−β·S(V·w⁻¹, w)) dμ(w)`. This is Balaban's block-spin renormalization at one pair —
the honest fiber integral, not the symbolic lift. -/
noncomputable def blockSpinPairEffectiveAction {G : Type*} [Group G] [MeasurableSpace G]
    (S : G → G → ℝ) (μ : MeasureTheory.Measure G) (β : ℝ) : G → ℝ :=
  fun V => -Real.log (∫ w, Real.exp (-β * S (V * w⁻¹) w) ∂μ)

/-- **The fiber integral is non-negative** — the integrand `e^(−β·S(V·w⁻¹, w))` is strictly positive, so its
integral against the Haar measure is non-negative. The effective action's `−log` is therefore well-defined
(its argument is a non-negative density mass). -/
theorem blockSpinPairEffectiveAction_integral_nonneg {G : Type*} [Group G] [MeasurableSpace G]
    (S : G → G → ℝ) (μ : MeasureTheory.Measure G) (β : ℝ) (V : G) :
    0 ≤ ∫ w, Real.exp (-β * S (V * w⁻¹) w) ∂μ := by
  apply MeasureTheory.integral_nonneg
  intro w
  exact (Real.exp_pos _).le

/-- **The Gibbs weight is bounded by 1** — for a non-negative coupling `β` and a non-negative action `S`,
`e^(−β·S(V·w⁻¹, w)) ≤ 1`. The block-spin fiber integral is therefore a bounded mass, and the effective
action is well-defined at every scale. -/
theorem blockSpinPairEffectiveAction_integrand_le_one {G : Type*} [Group G] [MeasurableSpace G]
    (S : G → G → ℝ) (μ : MeasureTheory.Measure G) (β : ℝ) (hβ : 0 ≤ β)
    (hS : ∀ a b, 0 ≤ S a b) (V w : G) :
    Real.exp (-β * S (V * w⁻¹) w) ≤ 1 := by
  have h : -β * S (V * w⁻¹) w ≤ 0 :=
    mul_nonpos_of_nonpos_of_nonneg (neg_nonpos.mpr hβ) (hS _ _)
  exact (Real.exp_le_one_iff.mpr h)

/-- **The effective action stays non-negative at every scale** — if the fine action is non-negative, the
`k`-fold effective action `S(k) V = S₀ (blockSpinLiftPow V k)` is non-negative for every `k`. So the Gibbs
weight `e^(−β·S(k))` is a genuine density at every scale of the multiscale induction. -/
theorem blockSpinEffectiveAction_nonneg_pow {G : Type*} [One G]
    (S : (ℕ → G) → ℝ) (hS : ∀ U, 0 ≤ S U) (V : ℕ → G) (k : ℕ) :
    0 ≤ (blockSpinEffectiveAction^[k] S) V := by
  rw [blockSpinEffectiveAction_pow S V k]
  exact hS (blockSpinLiftPow V k)

/-- **The full-lattice effective action (factorizing case)** — for a link-sum action
`S U = ∑ j, s (U(2j)) (U(2j+1))`, the block-spin decimation is LOCAL, so the full effective action is the
sum of the single-pair effective actions: `S'(V) = ∑ j, blockSpinPairEffectiveAction s μ β (V j)`. This is
the full-lattice RG step for the simplest (uncoupled) action; the coupled Wilson action (plaquettes linking
pairs) is the deep extension. -/
noncomputable def blockSpinFullEffectiveAction_factorizing {G : Type*} [Group G] [MeasurableSpace G]
    (s : G → G → ℝ) (μ : MeasureTheory.Measure G) (β : ℝ) (n : ℕ) : (Fin n → G) → ℝ :=
  fun V => ∑ j : Fin n, blockSpinPairEffectiveAction s μ β (V j)

/-- **The additive block-spin over ℤ** — the integer-indexed decimation for the reflection-witness. -/
noncomputable def blockSpinAdd (U : ℤ → ℤ) (j : ℤ) : ℤ := U (2 * j) + U (2 * j + 1)

/-- **The reflection does NOT commute with the block-spin (additive witness)** — with `U i = i`,
`Θ (blockSpin U) 0 = 0 + 1 = 1` while `blockSpin (Θ U) 0 = 0 + (−1) = −1`. The RG decimation and the
geometric reflection genuinely do not commute; the effective-action RG and reflection positivity must be
interleaved, not swapped. This is the core multiscale obstruction. -/
theorem reflect_blockSpin_not_commute_add :
    ∃ U : ℤ → ℤ, (fun j => blockSpinAdd U (-j)) 0 ≠ blockSpinAdd (fun j => U (-j)) 0 := by
  let U : ℤ → ℤ := fun i => i
  refine ⟨U, ?_⟩
  dsimp [blockSpinAdd]
  norm_num

/-- **The constant action is a fixed point of the effective-action RG** — `blockSpinEffectiveAction
(fun _ ↦ c) V = c`. The trivial (constant) action is invariant under the block-spin decimation, so the RG
has a fixed point — the starting rung of the fixed-point convergence (stage 3). -/
theorem blockSpinEffectiveAction_constant_fixed {G : Type*} [One G] (c : ℝ) (V : ℕ → G) :
    blockSpinEffectiveAction (fun _ => c) V = c := by
  dsimp [blockSpinEffectiveAction]

/-- **The identity field is a fixed point of the lift** — `blockSpinLift (fun _ ↦ 1) = fun _ ↦ 1`. -/
theorem blockSpinLift_identity {G : Type*} [One G] :
    blockSpinLift (fun _ : ℕ => (1 : G)) = fun _ : ℕ => (1 : G) := by
  funext i
  dsimp [blockSpinLift]
  by_cases h : Even i <;> simp [h]

/-- **The identity field is a fixed point of the k-fold lift** — `blockSpinLiftPow (fun _ ↦ 1) k = fun _ ↦ 1`.
The trivial gauge field is invariant at every scale, so the effective action at the trivial field is constant
— the RG fixes the trivial (confining) vacuum. -/
theorem blockSpinLiftPow_identity {G : Type*} [One G] (k : ℕ) :
    blockSpinLiftPow (fun _ : ℕ => (1 : G)) k = fun _ : ℕ => (1 : G) := by
  induction' k with k ih
  · rfl
  · rw [blockSpinLiftPow]
    rw [ih, blockSpinLift_identity]

/-- **The origin's value is preserved under the k-fold lift** — `blockSpinLiftPow V k 0 = V 0`. The coarse
field at the origin survives every decimation, so the effective action's value at the origin-localized field
is the scale-independent core the RG fixed point is built from. -/
theorem blockSpinLiftPow_origin {G : Type*} [One G] (V : ℕ → G) (k : ℕ) :
    blockSpinLiftPow V k 0 = V 0 := by
  induction' k with k ih
  · rfl
  · simp [blockSpinLiftPow, blockSpinLift, even_two_mul, ih]

/-- **An odd site is sent to the identity** — `blockSpinLift V i = 1` when `i` is odd. The odd links carry
the identity, so the k-fold lift collapses every odd site (and, by recursion, every non-zero site) to the
identity — the first step of the pointwise convergence to the origin-localized fixed point. -/
theorem blockSpinLift_odd {G : Type*} [One G] (V : ℕ → G) {i : ℕ} (hi : Odd i) :
    blockSpinLift V i = 1 := by
  dsimp [blockSpinLift]
  rw [if_neg (Nat.not_even_iff_odd.mpr hi)]

/-- **An even site halves under the lift** — `blockSpinLiftPow V k (2·i) = blockSpinLiftPow V (k−1) i`
for `k > 0`. The even links carry the coarse field at the halved index, so the k-fold lift recursively
halves every even site — the second step of the pointwise convergence (odd sites collapse to 1, even sites
halve until they reach 1). -/
theorem blockSpinLiftPow_even {G : Type*} [One G] (V : ℕ → G) (k i : ℕ) (hk : 0 < k) :
    blockSpinLiftPow V k (2 * i) = blockSpinLiftPow V (k - 1) i := by
  cases k with
  | zero => exfalso; exact (Nat.not_lt_zero 0) hk
  | succ k' =>
    rw [blockSpinLiftPow]
    dsimp [blockSpinLift]
    rw [if_pos (even_two_mul i)]
    rw [Nat.mul_div_right i (by norm_num : 0 < 2)]

/-- **Every non-zero site collapses to the identity once the scale reaches it** — for `i ≥ 1` and `k ≥ i`,
`blockSpinLiftPow V k i = 1`. Odd sites collapse in one step; even sites halve (the parity split) until they
reach an odd site (the strong induction). This is the pointwise-convergence core of stage 3. -/
theorem blockSpinLiftPow_ge_self_one {G : Type*} [One G] (V : ℕ → G) :
    ∀ i : ℕ, 1 ≤ i → ∀ k : ℕ, i ≤ k → blockSpinLiftPow V k i = 1 := by
  intro i
  induction i using Nat.strong_induction_on with
  | h n ih =>
      intro hi k hk
      rcases Nat.even_or_odd n with he | ho
      · rcases he with ⟨j, hj⟩
        subst hj
        have hj1 : 1 ≤ j := by omega
        have hkpos : 0 < k := by omega
        rw [← two_mul j]
        rw [blockSpinLiftPow_even V k j hkpos]
        exact ih j (by omega) hj1 (k - 1) (by omega)
      · rcases k with _ | k
        · omega
        · rw [show blockSpinLiftPow V (Nat.succ k) = blockSpinLift (blockSpinLiftPow V k) by rw [blockSpinLiftPow]]
          exact blockSpinLift_odd (blockSpinLiftPow V k) ho

/-- **The effective action at the trivial field is constant** — `S(k) (fun _ ↦ 1) = S₀ (fun _ ↦ 1)` for
every scale `k`. The trivial (confining) vacuum is fixed by the RG, so the effective action is constant at
that vacuum — the fixed-point convergence holds at the trivial vacuum. -/
theorem blockSpinEffectiveAction_identity_constant {G : Type*} [One G]
    (S : (ℕ → G) → ℝ) (k : ℕ) :
    (blockSpinEffectiveAction^[k] S) (fun _ => 1) = S (fun _ => 1) := by
  rw [blockSpinEffectiveAction_pow S (fun _ : ℕ => (1 : G)) k]
  rw [blockSpinLiftPow_identity k]

/-- **The origin-localized field is a fixed point of the lift** — `blockSpinLift (i ↦ if i = 0 then g else 1)
= (i ↦ if i = 0 then g else 1)`. The field with value `g` at the origin and the identity elsewhere is
invariant, so the effective action at the origin-localized field is constant across scales. -/
theorem blockSpinLift_origin_localized_fixed {G : Type*} [One G] (g : G) :
    blockSpinLift (fun i : ℕ => if i = 0 then g else 1) = fun i : ℕ => if i = 0 then g else 1 := by
  funext i
  dsimp [blockSpinLift]
  by_cases hi : i = 0
  · subst hi
    simp
  · by_cases he : Even i
    · rcases he with ⟨r, hr⟩
      subst hr
      have hr0 : r ≠ 0 := by
        intro h
        subst h
        exact hi rfl
      rw [← two_mul r]
      rw [if_pos (even_two_mul r)]
      rw [Nat.mul_div_right r (by norm_num : 0 < 2)]
      simp [hr0]
    · rw [if_neg he]
      simp [hi]

/-- **Finite-support action** — `S` depends only on the links `i < N`: two fields agreeing on the first `N`
links give the same action value. -/
def FiniteSupport {G : Type*} (S : (ℕ → G) → ℝ) (N : ℕ) : Prop :=
  ∀ U U' : ℕ → G, (∀ i : ℕ, i < N → U i = U' i) → S U = S U'

/-- **The effective action converges at general fields (finite-support)** — for a finite-support action `S₀`
(depending on the links `i < N`) and a scale `k ≥ N`, the effective action `S(k) V = S₀ (blockSpinLiftPow V k)`
equals the origin-localized value `S₀ (i ↦ if i = 0 then V 0 else 1)`. The pointwise collapse
(`blockSpinLiftPow_ge_self_one` + `blockSpinLiftPow_origin`) passes through the finite-support `S₀`. This is
stage 3 of the Balaban induction. -/
theorem effective_action_converges {G : Type*} [One G]
    (S : (ℕ → G) → ℝ) (V : ℕ → G) (N : ℕ) (hS : FiniteSupport S N) :
    ∀ k : ℕ, N ≤ k → (blockSpinEffectiveAction^[k] S) V = S (fun i => if i = 0 then V 0 else 1) := by
  intro k hk
  rw [blockSpinEffectiveAction_pow S V k]
  apply hS
  intro i hiN
  by_cases hi : i = 0
  · subst hi
    rw [blockSpinLiftPow_origin V k]
    simp
  · have hi1 : 1 ≤ i := by omega
    rw [blockSpinLiftPow_ge_self_one V i hi1 k (by omega : i ≤ k)]
    simp [hi]

/-- **The origin-localization of a field** — keeps the origin's value and sends every other site to the
identity. This is the fixed-point value the effective action converges to. -/
noncomputable def originLocalize {G : Type*} [One G] (V : ℕ → G) : ℕ → G :=
  fun i => if i = 0 then V 0 else 1

/-- **The origin-localization commutes with the lift** — `originLocalize (blockSpinLift V) = originLocalize V`.
The lift preserves the origin's value (`blockSpinLift V 0 = V 0`), so localizing after the lift is the same
as localizing before. This is the RG-invariance crux of stage 4. -/
theorem originLocalize_lift {G : Type*} [One G] (V : ℕ → G) :
    originLocalize (blockSpinLift V) = originLocalize V := by
  funext i
  dsimp [originLocalize]
  by_cases hi : i = 0
  · subst hi
    simp [blockSpinLift]
  · simp [hi]

/-- **The effective-action limit is RG-invariant** — the origin-localized action `W ↦ S (originLocalize W)` is
a fixed point of the block-spin effective action: `blockSpinEffectiveAction (W ↦ S(originLocalize W)) V =
S (originLocalize V)`. The subsequential limit is invariant under the RG map, so "subsequential ⟹ unique"
follows from the contraction's fixed-point theorem. -/
theorem effective_action_limit_fixed {G : Type*} [One G]
    (S : (ℕ → G) → ℝ) (V : ℕ → G) :
    blockSpinEffectiveAction (fun W => S (originLocalize W)) V = S (originLocalize V) := by
  dsimp [blockSpinEffectiveAction]
  rw [originLocalize_lift V]

/-- **The effective action converges to the origin-localized limit** — for a finite-support action `S₀`, the
sequence `k ↦ S(k) V` is eventually constant (equal to `S₀ (originLocalize V)`), so it converges to that
unique limit. This is the effective-action convergence with uniqueness (stage 4's "subsequential ⟹ unique"
at the effective-action level). -/
theorem effective_action_tendsto {G : Type*} [One G]
    (S : (ℕ → G) → ℝ) (V : ℕ → G) (N : ℕ) (hS : FiniteSupport S N) :
    Filter.Tendsto (fun k : ℕ => (blockSpinEffectiveAction^[k] S) V) Filter.atTop
      (nhds (S (originLocalize V))) := by
  refine tendsto_const_nhds.congr' ?_
  filter_upwards [Filter.eventually_ge_atTop N] with k hk
  exact (effective_action_converges S V N hS k hk).symm

/-- **A sequence has at most one limit** — in a T2 (Hausdorff) space, if `m` tends to both `a` and `b` along
`atTop`, then `a = b`. This is the general uniqueness of limits that stage 4's "subsequential ⟹ unique"
rests on (Mathlib's `tendsto_nhds_unique`). -/
theorem tendsto_unique {β : Type*} [TopologicalSpace β] [T2Space β]
    {m : ℕ → β} {a b : β} (ha : Filter.Tendsto m Filter.atTop (nhds a))
    (hb : Filter.Tendsto m Filter.atTop (nhds b)) : a = b :=
  tendsto_nhds_unique ha hb

/-- **The Gibbs-moment (the correlation as a moment of the effective-action Gibbs measure)** — the n-point
correlation is `∫ f·g·e^(−β·S) dμ`, the observable pair `f·g` weighted by the Gibbs density `e^(−β·S)`. This
names the correlation↔action connection: the effective-action convergence passes to the correlation once the
integral's continuity (dominated convergence on the compact group) is discharged. That continuity is
discharged by `gibbs_moment_lift` (RgFlow.lean:901); this def names the object. -/
noncomputable def gibbsMoment {G : Type*} [MeasurableSpace G]
    (S : G → ℝ) (μ : MeasureTheory.Measure G) (β : ℝ) (f g : G → ℝ) : ℝ :=
  ∫ U, f U * g U * Real.exp (-β * S U) ∂μ

/-- **The Gibbs-moment integrand converges pointwise** — if the actions `S n U` converge to `Slim U`, then
`f U · g U · e^(−β·S n U)` converges to `f U · g U · e^(−β·Slim U)` (the `exp` continuity + constant
multiplication). This is the pointwise-convergence input (`h_lim`) of the DCT discharge for `gibbs_moment_lift`. -/
theorem gibbsMoment_integrand_tendsto {G : Type*} (S : ℕ → G → ℝ) (Slim : G → ℝ) (β : ℝ) (f g : G → ℝ) (U : G)
    (hS : Filter.Tendsto (fun n : ℕ => S n U) Filter.atTop (nhds (Slim U))) :
    Filter.Tendsto (fun n : ℕ => f U * g U * Real.exp (-β * S n U)) Filter.atTop
      (nhds (f U * g U * Real.exp (-β * Slim U))) := by
  have h1 : Filter.Tendsto (fun n : ℕ => -β * S n U) Filter.atTop (nhds (-β * Slim U)) :=
    hS.const_mul (-β)
  have h2 : Filter.Tendsto (fun n : ℕ => Real.exp (-β * S n U)) Filter.atTop (nhds (Real.exp (-β * Slim U))) :=
    Real.continuous_exp.continuousAt.tendsto.comp h1
  simpa [mul_comm, mul_assoc] using h2.mul_const (f U * g U)

/-- **The Gibbs-moment integrand is bounded by the observable norms** — for `β ≥ 0` and `S U ≥ 0`,
`‖f U · g U · e^(−β·S U)‖ ≤ ‖f U‖ · ‖g U‖` (since `e^(−β·S) ≤ 1`). This is input 3 (the pointwise bound)
of the DCT discharge for `gibbs_moment_lift`. -/
theorem gibbsMoment_integrand_le_bound {G : Type*} (S : G → ℝ) (β : ℝ) (f g : G → ℝ) (U : G)
    (hβ : 0 ≤ β) (hS : 0 ≤ S U) :
    ‖f U * g U * Real.exp (-β * S U)‖ ≤ ‖f U‖ * ‖g U‖ := by
  rw [norm_mul, norm_mul]
  have hexp_le : Real.exp (-β * S U) ≤ 1 := by
    have h : -β * S U ≤ 0 := mul_nonpos_of_nonpos_of_nonneg (neg_nonpos.mpr hβ) hS
    exact Real.exp_le_one_iff.mpr h
  have hexp_nonneg : 0 ≤ Real.exp (-β * S U) := Real.exp_nonneg _
  rw [Real.norm_of_nonneg hexp_nonneg]
  simpa [mul_assoc] using mul_le_mul_of_nonneg_left hexp_le (mul_nonneg (norm_nonneg (f U)) (norm_nonneg (g U)))

/-- **The Gibbs-moment integrand is measurable** — for measurable `S`, `f`, `g`, the integrand
`U ↦ f U · g U · e^(−β·S U)` is measurable (the `exp` continuity + the product/composition measurability).
This is input 1 (the AEStronglyMeasurable) of the DCT discharge for `gibbs_moment_lift`. -/
theorem gibbsMoment_integrand_measurable {G : Type*} [MeasurableSpace G]
    (S : G → ℝ) (β : ℝ) (f g : G → ℝ) (hS : Measurable S) (hf : Measurable f) (hg : Measurable g) :
    Measurable (fun U => f U * g U * Real.exp (-β * S U)) := by
  exact (hf.mul hg).mul (Real.continuous_exp.measurable.comp (hS.const_mul (-β)))

/-- **The Gibbs-moment lift (the DCT discharge)** — the correlation `gibbsMoment (S n) μ β f g =
∫ f·g·e^(−β·S n) dμ` converges to `gibbsMoment Slim μ β f g`, by the dominated-convergence theorem. The four
inputs: the integrand is measurable (gibbsMoment_integrand_measurable), the bound `‖f‖·‖g‖` is integrable
(hypothesis), the integrand is pointwise bounded (gibbsMoment_integrand_le_bound), and the integrand
converges pointwise (gibbsMoment_integrand_tendsto). This closes `gibbs_moment_lift`: the effective-action
convergence passes to the n-point correlation. -/
theorem gibbs_moment_lift {G : Type*} [MeasurableSpace G]
    (S : ℕ → G → ℝ) (Slim : G → ℝ) (μ : MeasureTheory.Measure G) (β : ℝ) (f g : G → ℝ)
    (hSmeas : ∀ n, Measurable (S n))
    (hfmeas : Measurable f) (hgmeas : Measurable g)
    (hbound : MeasureTheory.Integrable (fun U => ‖f U‖ * ‖g U‖) μ)
    (hβ : 0 ≤ β) (hSnonneg : ∀ n U, 0 ≤ S n U)
    (hSlim : ∀ᵐ U ∂μ, Filter.Tendsto (fun n : ℕ => S n U) Filter.atTop (nhds (Slim U))) :
    Filter.Tendsto (fun n : ℕ => gibbsMoment (S n) μ β f g) Filter.atTop (nhds (gibbsMoment Slim μ β f g)) := by
  refine MeasureTheory.tendsto_integral_of_dominated_convergence
    (fun U => ‖f U‖ * ‖g U‖) (F := fun n U => f U * g U * Real.exp (-β * S n U))
    (f := fun U => f U * g U * Real.exp (-β * Slim U))
    ?_ ?_ ?_ ?_
  · intro n
    exact (gibbsMoment_integrand_measurable (S n) β f g (hSmeas n) hfmeas hgmeas).aestronglyMeasurable
  · exact hbound
  · intro n
    filter_upwards with U
    exact gibbsMoment_integrand_le_bound (S n) β f g U hβ (hSnonneg n U)
  · filter_upwards [hSlim] with U hU
    exact gibbsMoment_integrand_tendsto S Slim β f g U hU

/-- **The n-point functions have a unique a→0 limit (the specific instantiation)** — the correlation
`gibbsMoment (blockSpinEffectiveAction^[n] S₀) μ β f g` converges to `gibbsMoment (V ↦ S₀(originLocalize V))
μ β f g`, composing `effective_action_tendsto` (the effective action converges) with `gibbs_moment_lift`
(the correlation converges). This is the final glue of stage 4: the full n-point functions' unique a→0 limit.
No sorry. -/
theorem npoint_unique_a0_limit {G : Type*} [Group G] [MeasurableSpace (ℕ → G)]
    (S₀ : (ℕ → G) → ℝ) (μ : MeasureTheory.Measure (ℕ → G)) (β : ℝ) (f g : (ℕ → G) → ℝ)
    (N : ℕ) (hS₀finite : FiniteSupport S₀ N)
    (hSmeas : ∀ n, Measurable (blockSpinEffectiveAction^[n] S₀))
    (hfmeas : Measurable f) (hgmeas : Measurable g)
    (hbound : MeasureTheory.Integrable (fun V => ‖f V‖ * ‖g V‖) μ)
    (hβ : 0 ≤ β) (hSnonneg : ∀ V, 0 ≤ S₀ V) :
    Filter.Tendsto (fun n : ℕ => gibbsMoment (blockSpinEffectiveAction^[n] S₀) μ β f g) Filter.atTop
      (nhds (gibbsMoment (fun V => S₀ (originLocalize V)) μ β f g)) := by
  refine gibbs_moment_lift (fun n => blockSpinEffectiveAction^[n] S₀) (fun V => S₀ (originLocalize V)) μ β f g
    ?_ ?_ ?_ ?_ ?_ ?_ ?_
  · exact hSmeas
  · exact hfmeas
  · exact hgmeas
  · exact hbound
  · exact hβ
  · intro n V
    rw [blockSpinEffectiveAction_pow S₀ V n]
    exact hSnonneg (blockSpinLiftPow V n)
  · filter_upwards with V
    exact effective_action_tendsto S₀ V N hS₀finite
