/-
Copyright (c) 2026 PACLAND contributors. Released under MIT license.
-/
module

public import PaclandProof.QM.PhaseGap

open Filter MeasureTheory Topology
open scoped InnerProductSpace

@[expose] public section

noncomputable section
namespace QM.PhaseGap

variable {X : Type*} [TopologicalSpace X] [CompactSpace X]
  [MeasurableSpace X] [BorelSpace X] {ν : Measure X}
  [IsProbabilityMeasure ν] [ν.IsOpenPosMeasure]


/-- The quadratic form of B - (1-q) A evaluated on one mixed preparation.
The readings are real diagonal returns, including all cross terms. -/
def gramMargin (q x y z : ℝ) : ℝ :=
  (x - 2 * y + z) - (1 - q) * (x - y)

theorem gramMargin_iff (q x y z ε : ℝ) :
    -ε ≤ gramMargin q x y z ↔ y - z ≤ q * (x - y) + ε := by
  unfold gramMargin
  constructor <;> intro h <;> linarith

theorem spectrum_of_offset_returns
    {H : X → Type*} [∀ i, NormedAddCommGroup (H i)]
    [∀ i, InnerProductSpace ℂ (H i)] [∀ i, CompleteSpace (H i)]
    (T : ∀ i, H i →L[ℂ] H i) (hT : ∀ i, IsSelfAdjoint (T i))
    (hs : ∀ i, spectrum ℝ (T i) ⊆ Set.Icc 0 1)
    {W : Type*} (v : ∀ i, W → H i) (hd : ∀ i, DenseRange (v i))
    {q : ℝ} (hq : 0 ≤ q) (hlt : q < 1)
    (R : W → ℕ → ℕ → ℕ → ℝ) (S : W → ℕ → ℕ → ℝ)
    (uv : ∀ w n, ∀ᶠ L in atTop, Tendsto (fun k => R w L k n) atTop (𝓝 (S w L n)))
    (hC : ∀ w (n : ℕ), Continuous (fun i => (inner ℂ (((T i)^n) (v i w)) (v i w)).re))
    (vol : ∀ w (n : ℕ), Tendsto (fun L => S w L n) atTop
      (𝓝 (∫ i, (inner ℂ (((T i)^n) (v i w)) (v i w)).re ∂ν)))
    (margin : ∀ w n, ∀ ε : ℝ, 0 < ε → ∀ᶠ L in atTop, ∀ᶠ k in atTop,
      -ε ≤ gramMargin q (R w L k n) (R w L k (n + 1)) (R w L k (n + 1 + 1))) :
    0 < 1 - q ∧ ∀ i, spectrum ℝ (T i) ⊆ Set.Icc 0 q ∪ {1} := by
  have hD (w : W) (n : ℕ) : Continuous (fun i => dropAt (T i) (v i w) n) := by
    simp_rw [fun i => dropAt_eq (T i) (hT i) (v i w) n]
    exact (hC w n).sub (hC w (n + 1))
  refine spectrum_of_lattice_steps (ν := ν) T hT hs v hd hD hq hlt
    (fun w L _ n => S w L n - S w L (n + 1))
    (fun w L n => S w L n - S w L (n + 1))
    (fun _ _ _ => tendsto_const_nhds) ?_ ?_
  · intro w n
    have hi (m : ℕ) := (hC w m).integrable_of_hasCompactSupport (μ := ν)
      (HasCompactSupport.of_compactSpace _)
    simp_rw [fun i => dropAt_eq (T i) (hT i) (v i w) n]
    rw [integral_sub (hi n) (hi (n + 1))]
    exact (vol w n).sub (vol w (n + 1))
  · intro w n ε he
    filter_upwards [margin w n ε he, uv w n, uv w (n + 1), uv w (n + 1 + 1)] with L hL h₀ h₁ h₂
    apply Eventually.of_forall
    intro _
    apply le_of_tendsto_of_tendsto (h₁.sub h₂) (((h₀.sub h₁).const_mul q).add_const ε)
    filter_upwards [hL] with k hk
    exact (gramMargin_iff _ _ _ _ _).mp hk

theorem spectrum_of_three_returns
    {H : X → Type*} [∀ i, NormedAddCommGroup (H i)]
    [∀ i, InnerProductSpace ℂ (H i)] [∀ i, CompleteSpace (H i)]
    (T : ∀ i, H i →L[ℂ] H i) (hT : ∀ i, IsSelfAdjoint (T i))
    (hs : ∀ i, spectrum ℝ (T i) ⊆ Set.Icc 0 1)
    {W : Type*} (v : ∀ i, W → H i) (hd : ∀ i, DenseRange (v i))
    {q : ℝ} (hq : 0 ≤ q) (hlt : q < 1)
    (R : W → ℕ → ℕ → ℕ → ℝ) (S : W → ℕ → ℕ → ℝ)
    (uv : ∀ w n, ∀ᶠ L in atTop, Tendsto (fun k => R w L k n) atTop (𝓝 (S w L n)))
    (hC : ∀ w (n : ℕ), Continuous (fun i => (inner ℂ (((T i)^n) (v i w)) (v i w)).re))
    (vol : ∀ w (n : ℕ), Tendsto (fun L => S w L n) atTop
      (𝓝 (∫ i, (inner ℂ (((T i)^n) (v i w)) (v i w)).re ∂ν)))
    (shift : ∀ w n, ∃ u, ∀ i,
      dropAt (T i) (v i w) n = dropAt (T i) (v i u) 0 ∧
      dropAt (T i) (v i w) (n + 1) = dropAt (T i) (v i u) 1)
    (margin : ∀ w, ∀ ε : ℝ, 0 < ε → ∀ᶠ L in atTop, ∀ᶠ k in atTop,
      -ε ≤ gramMargin q (R w L k 0) (R w L k (0 + 1)) (R w L k (0 + 1 + 1))) :
    0 < 1 - q ∧ ∀ i, spectrum ℝ (T i) ⊆ Set.Icc 0 q ∪ {1} := by
  have hD (w : W) (n : ℕ) : Continuous (fun i => dropAt (T i) (v i w) n) := by
    simp_rw [fun i => dropAt_eq (T i) (hT i) (v i w) n]
    exact (hC w n).sub (hC w (n + 1))
  refine spectrum_of_three_readings (ν := ν) T hT hs v hd hD hq hlt
    (fun w L _ n => S w L n - S w L (n + 1))
    (fun w L n => S w L n - S w L (n + 1))
    (fun _ _ _ => tendsto_const_nhds) ?_ shift ?_
  · intro w n
    have hi (m : ℕ) := (hC w m).integrable_of_hasCompactSupport (μ := ν)
      (HasCompactSupport.of_compactSpace _)
    simp_rw [fun i => dropAt_eq (T i) (hT i) (v i w) n]
    rw [integral_sub (hi n) (hi (n + 1))]
    exact (vol w n).sub (vol w (n + 1))
  · intro w ε he
    filter_upwards [margin w ε he, uv w 0, uv w (0 + 1), uv w (0 + 1 + 1)] with L hL h₀ h₁ h₂
    apply Eventually.of_forall
    intro _
    apply le_of_tendsto_of_tendsto (h₁.sub h₂) (((h₀.sub h₁).const_mul q).add_const ε)
    filter_upwards [hL] with k hk
    exact (gramMargin_iff _ _ _ _ _).mp hk

end QM.PhaseGap
