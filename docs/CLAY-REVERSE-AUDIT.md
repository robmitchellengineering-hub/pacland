# Yang–Mills reverse audit

**Open.** This run inspects 23 declarations (paper modules). A type and an axiom list cannot establish that two constructions use the same theory.

Read [the connected argument](PROOF-MAP.md) and [the proposed test](RECONSTRUCTION-SINGLE-THEOREM.md).

| Question | Status and remaining evidence |
|---|---|
| Every compact simple gauge group | [General group scope](PROOF-MAP.md#which-results-cover-every-g) is present in the external Wilson construction. Prove the spectral estimate for each chosen theory. |
| Nontrivial continuum theory | External construction. Attach the same phase, fields and translations. |
| Wilson returns | Boundary identity conditional on common spectral and pair data. A finite route also needs both limits. |
| Strict bound | Open. Prove a common rate below one for all test combinations at fixed physical time. |
| Positive Hamiltonian gap | Conditional. Apply the spectral result to the identified semigroup and exhibit positive spectral weight. |

## Lean declarations

Scope notes are editorial. The code blocks reproduce Lean output. The full inventory also includes definitions.

Regenerate from the repository root after building the corresponding modules.

`PYTHONPATH=src python3 -m pacland.clay_reverse_audit --paper`

### `QM.normalizedWilsonLaw_eq`

Same prior and trace functions, with a rescaled coupling.

```lean
QM.normalizedWilsonLaw_eq.{u_1, u_2} {P : Type u_1} {X : Type u_2} [Fintype P] [MeasurableSpace X]
  (μ : MeasureTheory.Measure X) (x : X → P → ℝ) (β d : ℝ) (hd : d ≠ 0) :
  QM.normalizedWilsonLaw μ (fun u => ∑ p, QM.ourPlaquette (x u p)) β =
    QM.normalizedWilsonLaw μ (fun u => ∑ p, QM.openaiPrice d (x u p)) (d * β)
'QM.normalizedWilsonLaw_eq' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.compact_dirichlet_identity`

Dirichlet identity for a symmetric normalised density.

```lean
QM.compact_dirichlet_identity.{u_1} {X : Type u_1} [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X]
  [MeasurableSpace X] [BorelSpace X] (μ : MeasureTheory.Measure X) [MeasureTheory.IsProbabilityMeasure μ]
  (K : X × X → ℝ) (hK : Continuous K) (hs : ∀ (x y : X), K (x, y) = K (y, x))
  (hr : ∀ (x : X), ∫ (y : X), K (x, y) ∂μ = 1) (f : X → ℝ) (hf : Continuous f) :
  ∫ (p : X × X), K p * (f p.1 - f p.2) ^ 2 ∂μ.prod μ =
    2 * (∫ (x : X), f x ^ 2 ∂μ - ∫ (p : X × X), K p * (f p.1 * f p.2) ∂μ.prod μ)
'QM.compact_dirichlet_identity' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.compact_dirichlet_gap`

Form bound under a uniform positive lower bound.

```lean
QM.compact_dirichlet_gap.{u_1} {X : Type u_1} [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X]
  [MeasurableSpace X] [BorelSpace X] (μ : MeasureTheory.Measure X) [MeasureTheory.IsProbabilityMeasure μ]
  (K : X × X → ℝ) (hK : Continuous K) (hs : ∀ (x y : X), K (x, y) = K (y, x))
  (hr : ∀ (x : X), ∫ (y : X), K (x, y) ∂μ = 1) {δ : ℝ} (hδ : ∀ (p : X × X), δ ≤ K p) (f : X → ℝ) (hf : Continuous f)
  (hzero : ∫ (x : X), f x ∂μ = 0) :
  δ * ∫ (x : X), f x ^ 2 ∂μ ≤ ∫ (x : X), f x ^ 2 ∂μ - ∫ (p : X × X), K p * (f p.1 * f p.2) ∂μ.prod μ
'QM.compact_dirichlet_gap' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.group_transfer_form_gap`

Arbitrary compact group under the listed hypotheses. One convolution kernel at fixed coupling.

```lean
QM.group_transfer_form_gap.{u_1} {X : Type u_1} [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X]
  [MeasurableSpace X] [BorelSpace X] (μ : MeasureTheory.Measure X) [MeasureTheory.IsProbabilityMeasure μ] [Group X]
  [IsTopologicalGroup X] [μ.IsMulLeftInvariant] {χ : X → ℝ} (hχ : Continuous χ) (heven : ∀ (x : X), χ x⁻¹ = χ x)
  {d β : ℝ} (hd : ∀ (x : X), |χ x| ≤ d) (hβ : 0 ≤ β) (f : X → ℝ) (hf : Continuous f) (hzero : ∫ (x : X), f x ∂μ = 0) :
  Real.exp (-(2 * d * β)) * ∫ (x : X), f x ^ 2 ∂μ ≤
    ∫ (x : X), f x ^ 2 ∂μ - ∫ (p : X × X), QM.groupTransferDensity μ χ β p * (f p.1 * f p.2) ∂μ.prod μ
'QM.group_transfer_form_gap' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.PhaseGap.dropAt_eq`

A spectral multiplier equals a difference of two returns.

```lean
QM.PhaseGap.dropAt_eq.{u_2} {E : Type u_2} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [CompleteSpace E]
  (T : E →L[ℂ] E) (hT : IsSelfAdjoint T) (v : E) (n : ℕ) :
  QM.PhaseGap.dropAt T v n = (inner ℂ ((T ^ n) v) v).re - (inner ℂ ((T ^ (n + 1)) v) v).re
'QM.PhaseGap.dropAt_eq' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.PhaseGap.spectrum_of_mean_decay`

Conditional on dense tests and averaged decay.

```lean
QM.PhaseGap.spectrum_of_mean_decay.{u_1, u_2, u_3} {X : Type u_1} [TopologicalSpace X] [CompactSpace X]
  [MeasurableSpace X] [BorelSpace X] {ν : MeasureTheory.Measure X} [MeasureTheory.IsProbabilityMeasure ν]
  [ν.IsOpenPosMeasure] {H : X → Type u_2} [(i : X) → NormedAddCommGroup (H i)] [(i : X) → InnerProductSpace ℂ (H i)]
  [∀ (i : X), CompleteSpace (H i)] (T : (i : X) → H i →L[ℂ] H i) (hT : ∀ (i : X), IsSelfAdjoint (T i))
  (hs : ∀ (i : X), spectrum ℝ (T i) ⊆ Set.Icc 0 1) {W : Type u_3} (v : (i : X) → W → H i)
  (hd : ∀ (i : X), DenseRange (v i)) (hD : ∀ (w : W) (n : ℕ), Continuous fun i => QM.PhaseGap.dropAt (T i) (v i w) n)
  {q : ℝ} (hq : 0 ≤ q) (hdec : ∀ (w : W), ∃ C, ∀ (n : ℕ), ∫ (i : X), QM.PhaseGap.dropAt (T i) (v i w) n ∂ν ≤ C * q ^ n)
  (i : X) (x : ℝ) : x ∈ spectrum ℝ (T i) → q < x → x < 1 → False
'QM.PhaseGap.spectrum_of_mean_decay' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.PhaseGap.spectrum_of_lattice_steps`

Conditional on two limits and a common rate.

```lean
QM.PhaseGap.spectrum_of_lattice_steps.{u_1, u_2, u_3} {X : Type u_1} [TopologicalSpace X] [CompactSpace X]
  [MeasurableSpace X] [BorelSpace X] {ν : MeasureTheory.Measure X} [MeasureTheory.IsProbabilityMeasure ν]
  [ν.IsOpenPosMeasure] {H : X → Type u_2} [(i : X) → NormedAddCommGroup (H i)] [(i : X) → InnerProductSpace ℂ (H i)]
  [∀ (i : X), CompleteSpace (H i)] (T : (i : X) → H i →L[ℂ] H i) (hT : ∀ (i : X), IsSelfAdjoint (T i))
  (hs : ∀ (i : X), spectrum ℝ (T i) ⊆ Set.Icc 0 1) {W : Type u_3} (v : (i : X) → W → H i)
  (hd : ∀ (i : X), DenseRange (v i)) (hD : ∀ (w : W) (n : ℕ), Continuous fun i => QM.PhaseGap.dropAt (T i) (v i w) n)
  {q : ℝ} (hq : 0 ≤ q) (hlt : q < 1) (A : W → ℕ → ℕ → ℕ → ℝ) (B : W → ℕ → ℕ → ℝ)
  (uv : ∀ (w : W) (L n : ℕ), Filter.Tendsto (fun k => A w L k n) Filter.atTop (nhds (B w L n)))
  (vol :
    ∀ (w : W) (n : ℕ),
      Filter.Tendsto (fun L => B w L n) Filter.atTop (nhds (∫ (i : X), QM.PhaseGap.dropAt (T i) (v i w) n ∂ν)))
  (step : ∀ (w : W) (n : ℕ) (ε : ℝ), 0 < ε → ∀ᶠ (L : ℕ) (k : ℕ) in Filter.atTop, A w L k (n + 1) ≤ q * A w L k n + ε) :
  0 < 1 - q ∧ ∀ (i : X), spectrum ℝ (T i) ⊆ Set.Icc 0 q ∪ {1}
'QM.PhaseGap.spectrum_of_lattice_steps' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.PhaseGap.spectrum_of_three_readings`

Conditional on the limits, test shifts and a strict estimate.

```lean
QM.PhaseGap.spectrum_of_three_readings.{u_1, u_2, u_3} {X : Type u_1} [TopologicalSpace X] [CompactSpace X]
  [MeasurableSpace X] [BorelSpace X] {ν : MeasureTheory.Measure X} [MeasureTheory.IsProbabilityMeasure ν]
  [ν.IsOpenPosMeasure] {H : X → Type u_2} [(i : X) → NormedAddCommGroup (H i)] [(i : X) → InnerProductSpace ℂ (H i)]
  [∀ (i : X), CompleteSpace (H i)] (T : (i : X) → H i →L[ℂ] H i) (hT : ∀ (i : X), IsSelfAdjoint (T i))
  (hs : ∀ (i : X), spectrum ℝ (T i) ⊆ Set.Icc 0 1) {W : Type u_3} (v : (i : X) → W → H i)
  (hd : ∀ (i : X), DenseRange (v i)) (hD : ∀ (w : W) (n : ℕ), Continuous fun i => QM.PhaseGap.dropAt (T i) (v i w) n)
  {q : ℝ} (hq : 0 ≤ q) (hlt : q < 1) (A : W → ℕ → ℕ → ℕ → ℝ) (B : W → ℕ → ℕ → ℝ)
  (uv : ∀ (w : W) (L n : ℕ), Filter.Tendsto (fun k => A w L k n) Filter.atTop (nhds (B w L n)))
  (vol :
    ∀ (w : W) (n : ℕ),
      Filter.Tendsto (fun L => B w L n) Filter.atTop (nhds (∫ (i : X), QM.PhaseGap.dropAt (T i) (v i w) n ∂ν)))
  (shift :
    ∀ (w : W) (n : ℕ),
      ∃ u,
        ∀ (i : X),
          QM.PhaseGap.dropAt (T i) (v i w) n = QM.PhaseGap.dropAt (T i) (v i u) 0 ∧
            QM.PhaseGap.dropAt (T i) (v i w) (n + 1) = QM.PhaseGap.dropAt (T i) (v i u) 1)
  (step : ∀ (u : W) (ε : ℝ), 0 < ε → ∀ᶠ (L : ℕ) (k : ℕ) in Filter.atTop, A u L k 1 ≤ q * A u L k 0 + ε) :
  0 < 1 - q ∧ ∀ (i : X), spectrum ℝ (T i) ⊆ Set.Icc 0 q ∪ {1}
'QM.PhaseGap.spectrum_of_three_readings' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.BoundaryReturns.weight_cos`

Exact Cauchy cosine transform at every real energy by Fourier inversion.

```lean
QM.BoundaryReturns.weight_cos {s : ℝ} (hs : 0 < s) (E : ℝ) :
  ∫ (t : ℝ), QM.BoundaryReturns.weight s t * Real.cos (t * E) = Real.exp (-(s * |E|))
'QM.BoundaryReturns.weight_cos' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.BoundaryReturns.heat_of_cosine`

Arbitrary finite positive-energy spectral measure, including atoms.

```lean
QM.BoundaryReturns.heat_of_cosine.{u_1} {P : Type u_1} [MeasurableSpace P] (μ : MeasureTheory.Measure P)
  [MeasureTheory.IsFiniteMeasure μ] {energy : P → ℝ} (hm : Measurable energy) (hp : ∀ᵐ (p : P) ∂μ, 0 ≤ energy p) {s : ℝ}
  (hs : 0 < s) :
  ∫ (p : P), Real.exp (-(s * energy p)) ∂μ =
    ∫ (t : ℝ), QM.BoundaryReturns.weight s t * ∫ (p : P), Real.cos (t * energy p) ∂μ
'QM.BoundaryReturns.heat_of_cosine' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.BoundaryReturns.average_weight`

Fubini for phase-continuous, uniformly bounded returns at a fixed word.

```lean
QM.BoundaryReturns.average_weight.{u_1} {X : Type u_1} [MetricSpace X] [CompactSpace X] [MeasurableSpace X]
  [BorelSpace X] (ν : MeasureTheory.Measure X) [MeasureTheory.IsFiniteMeasure ν] (F : X → ℝ → ℝ)
  (hc : ∀ (t : ℝ), Continuous fun i => F i t) (hm : ∀ (i : X), Measurable (F i)) {M : ℝ}
  (hb : ∀ (i : X) (t : ℝ), |F i t| ≤ M) {s : ℝ} (hs : 0 < s) :
  ∫ (i : X), ∫ (t : ℝ), QM.BoundaryReturns.weight s t * F i t ∂ν =
    ∫ (t : ℝ), QM.BoundaryReturns.weight s t * ∫ (i : X), F i t ∂ν
'QM.BoundaryReturns.average_weight' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.BoundaryReturns.heat_of_boundary`

Equation (5) from the real boundary identification at each time.

```lean
QM.BoundaryReturns.heat_of_boundary.{u_1, u_2} {X : Type u_1} {P : Type u_2} [MetricSpace X] [CompactSpace X]
  [MeasurableSpace X] [BorelSpace X] [MeasurableSpace P] (ν : MeasureTheory.Measure X) [MeasureTheory.IsFiniteMeasure ν]
  (μ : X → MeasureTheory.Measure P) [∀ (i : X), MeasureTheory.IsFiniteMeasure (μ i)] {energy : P → ℝ}
  (hm : Measurable energy) (hp : ∀ (i : X), ∀ᵐ (p : P) ∂μ i, 0 ≤ energy p) (F : X → ℝ → ℝ) (B : ℝ → ℝ)
  (hf : ∀ (i : X) (t : ℝ), F i t = ∫ (p : P), Real.cos (t * energy p) ∂μ i) (hc : ∀ (t : ℝ), Continuous fun i => F i t)
  (hb : ∀ (t : ℝ), ∫ (i : X), F i t ∂ν = B t) {s : ℝ} (hs : 0 < s) :
  ∫ (i : X), ∫ (p : P), Real.exp (-(s * energy p)) ∂μ i ∂ν = ∫ (t : ℝ), QM.BoundaryReturns.weight s t * B t
'QM.BoundaryReturns.heat_of_boundary' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.BoundaryReturns.word_pairing`

The left coefficients are conjugated. Both finite lists can be different.

```lean
QM.BoundaryReturns.word_pairing.{u_1, u_2, u_3} {I : Type u_1} {J : Type u_2} [Fintype I] [Fintype J] {H : Type u_3}
  [NormedAddCommGroup H] [InnerProductSpace ℂ H] (c : I → ℂ) (d : J → ℂ) (v : I → H) (w : J → H) (U : H →L[ℂ] H)
  (K : I → J → ℂ) (hk : ∀ (i : I) (j : J), inner ℂ (v i) (U (w j)) = K i j) :
  inner ℂ (∑ i, c i • v i) (U (∑ j, d j • w j)) = QM.BoundaryReturns.pairSum c d K
'QM.BoundaryReturns.word_pairing' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.BoundaryReturns.pairSum_mean`

Averaging commutes with the finite complex pairing.

```lean
QM.BoundaryReturns.pairSum_mean.{u_1, u_2, u_3} {I : Type u_1} {J : Type u_2} [Fintype I] [Fintype J] {X : Type u_3}
  [MetricSpace X] [CompactSpace X] [MeasurableSpace X] [BorelSpace X] (ν : MeasureTheory.Measure X)
  [MeasureTheory.IsFiniteMeasure ν] (c : I → ℂ) (d : J → ℂ) (K : X → I → J → ℂ)
  (hc : ∀ (i : I) (j : J), Continuous fun ξ => K ξ i j) :
  ∫ (ξ : X), QM.BoundaryReturns.pairSum c d (K ξ) ∂ν = QM.BoundaryReturns.pairSum c d fun i j => ∫ (ξ : X), K ξ i j ∂ν
'QM.BoundaryReturns.pairSum_mean' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.BoundaryReturns.word_heat`

Equation (5) and time zero from single-word pairings and the common energy law.

```lean
QM.BoundaryReturns.word_heat.{u_1, u_3, u_4, u_5} {I : Type u_1} [Fintype I] {X : Type u_3} [MetricSpace X]
  [CompactSpace X] [MeasurableSpace X] [BorelSpace X] (ν : MeasureTheory.Measure X) [MeasureTheory.IsFiniteMeasure ν]
  {P : Type u_4} [MeasurableSpace P] {H : X → Type u_5} [(ξ : X) → NormedAddCommGroup (H ξ)]
  [(ξ : X) → InnerProductSpace ℂ (H ξ)] (v : (ξ : X) → I → H ξ) (U : (ξ : X) → ℝ → H ξ →L[ℂ] H ξ)
  (K : X → ℝ → I → I → ℂ) (B : ℝ → I → I → ℂ)
  (hk : ∀ (ξ : X) (t : ℝ) (i j : I), inner ℂ (v ξ i) ((U ξ t) (v ξ j)) = K ξ t i j)
  (hc : ∀ (t : ℝ) (i j : I), Continuous fun ξ => K ξ t i j)
  (hb : ∀ (t : ℝ) (i j : I), ∫ (ξ : X), K ξ t i j ∂ν = B t i j) (c : I → ℂ) (μ : X → MeasureTheory.Measure P)
  [∀ (ξ : X), MeasureTheory.IsFiniteMeasure (μ ξ)] {energy : P → ℝ} (hm : Measurable energy)
  (hp : ∀ (ξ : X), ∀ᵐ (p : P) ∂μ ξ, 0 ≤ energy p)
  (hspec :
    ∀ (ξ : X) (t : ℝ),
      have w := ∑ i, c i • v ξ i;
      inner ℂ w ((U ξ t) w) = ∫ (p : P), Complex.exp (↑(t * energy p) * Complex.I) ∂μ ξ)
  {s : ℝ} (hs : 0 ≤ s) :
  ∫ (ξ : X), ∫ (p : P), Real.exp (-(s * energy p)) ∂μ ξ ∂ν =
    QM.BoundaryReturns.reading (fun t => (QM.BoundaryReturns.pairSum c c (B t)).re) s
'QM.BoundaryReturns.word_heat' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.CosineTests.reading_certificate`

If all length-N tests pass with N positive then Q(1) + (2N−1) Q(h) is nonnegative.

```lean
QM.CosineTests.reading_certificate {μ : MeasureTheory.Measure ℝ} [MeasureTheory.IsFiniteMeasure μ] {g : ℝ → ℝ}
  (hg : MeasureTheory.Integrable g μ) {s : ℝ} (hs : 0 < s) {N : ℕ} (hN : 0 < N)
  (test : ∀ (ts : List ℝ), ts.length = N → 0 ≤ ∫ (E : ℝ), g E * QM.CosineTests.trial ts E ^ 2 ∂μ) :
  0 ≤ ∫ (E : ℝ), g E ∂μ + (2 * ↑N - 1) * ∫ (E : ℝ), g E * QM.CosineTests.heat s E ^ 2 ∂μ
'QM.CosineTests.reading_certificate' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.CosineTests.reading_witness`

For a heat violation of size δ, every positive length N with (2N−1)δ > Q(1) admits a failing cosine list.

```lean
QM.CosineTests.reading_witness {μ : MeasureTheory.Measure ℝ} [MeasureTheory.IsFiniteMeasure μ] {g : ℝ → ℝ}
  (hg : MeasureTheory.Integrable g μ) {s : ℝ} (hs : 0 < s) {δ : ℝ}
  (violation : ∫ (E : ℝ), g E * QM.CosineTests.heat s E ^ 2 ∂μ ≤ -δ) {N : ℕ} (hN : 0 < N)
  (size : ∫ (E : ℝ), g E ∂μ < (2 * ↑N - 1) * δ) :
  ∃ ts, ts.length = N ∧ ∫ (E : ℝ), g E * QM.CosineTests.trial ts E ^ 2 ∂μ < 0
'QM.CosineTests.reading_witness' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.CosineTests.finite_certificate`

N cosine terms bound the heat-test deficit by twice the absolute integral divided by N.

```lean
QM.CosineTests.finite_certificate {μ : MeasureTheory.Measure ℝ} [MeasureTheory.IsFiniteMeasure μ] {g : ℝ → ℝ}
  (hg : MeasureTheory.Integrable g μ) {s : ℝ} (hs : 0 < s) (N : ℕ)
  (test : ∀ (ts : List ℝ), ts.length = N → 0 ≤ ∫ (E : ℝ), g E * QM.CosineTests.trial ts E ^ 2 ∂μ) :
  -(2 * ∫ (E : ℝ), |g E| ∂μ) * ↑N ≤ ↑N ^ 2 * ∫ (E : ℝ), g E * QM.CosineTests.heat s E ^ 2 ∂μ
'QM.CosineTests.finite_certificate' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.CosineTests.finite_witness`

A strict heat-test violation has a finite cosine witness at each sufficiently large length.

```lean
QM.CosineTests.finite_witness {μ : MeasureTheory.Measure ℝ} [MeasureTheory.IsFiniteMeasure μ] {g : ℝ → ℝ}
  (hg : MeasureTheory.Integrable g μ) {s : ℝ} (hs : 0 < s) {δ : ℝ} (hd : 0 < δ)
  (violation : ∫ (E : ℝ), g E * QM.CosineTests.heat s E ^ 2 ∂μ ≤ -δ) {N : ℕ} (size : 2 * ∫ (E : ℝ), |g E| ∂μ < ↑N * δ) :
  ∃ ts, ts.length = N ∧ ∫ (E : ℝ), g E * QM.CosineTests.trial ts E ^ 2 ∂μ < 0
'QM.CosineTests.finite_witness' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.CosineTests.heat_test`

Nonnegativity on all finite cosine sums implies nonnegativity after a heat shift.

```lean
QM.CosineTests.heat_test {μ : MeasureTheory.Measure ℝ} [MeasureTheory.IsFiniteMeasure μ] {g : ℝ → ℝ}
  (hg : MeasureTheory.Integrable g μ) {s : ℝ} (hs : 0 < s)
  (test : ∀ (ts : List ℝ), 0 ≤ ∫ (E : ℝ), g E * QM.CosineTests.trial ts E ^ 2 ∂μ) :
  0 ≤ ∫ (E : ℝ), g E * QM.CosineTests.heat s E ^ 2 ∂μ
'QM.CosineTests.heat_test' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.CosineTests.all_separations`

A one-step scalar inequality for cosine sums propagates to every integer separation.

```lean
QM.CosineTests.all_separations {μ : MeasureTheory.Measure ℝ} [MeasureTheory.IsFiniteMeasure μ] {τ : ℝ} (ht : 0 < τ)
  {q : ℝ}
  (test :
    ∀ (ts : List ℝ),
      ∫ (E : ℝ), QM.CosineTests.heat τ E * QM.CosineTests.trial ts E ^ 2 ∂μ ≤
        q * ∫ (E : ℝ), QM.CosineTests.trial ts E ^ 2 ∂μ)
  (n : ℕ) : ∫ (E : ℝ), QM.CosineTests.heat τ E ^ (n + 1) ∂μ ≤ q * ∫ (E : ℝ), QM.CosineTests.heat τ E ^ n ∂μ
'QM.CosineTests.all_separations' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.CosineTests.spectrum_of_real_translates`

Conditional on common moments, translated tests and the strict rate. No exact heat-shifted test is required.

```lean
QM.CosineTests.spectrum_of_real_translates.{u_1, u_2, u_3} {X : Type u_1} [TopologicalSpace X] [CompactSpace X]
  [MeasurableSpace X] [BorelSpace X] {ν : MeasureTheory.Measure X} [MeasureTheory.IsProbabilityMeasure ν]
  [ν.IsOpenPosMeasure] {H : X → Type u_2} [(i : X) → NormedAddCommGroup (H i)] [(i : X) → InnerProductSpace ℂ (H i)]
  [∀ (i : X), CompleteSpace (H i)] (T : (i : X) → H i →L[ℂ] H i) (hT : ∀ (i : X), IsSelfAdjoint (T i))
  (hs : ∀ (i : X), spectrum ℝ (T i) ⊆ Set.Icc 0 1) {W : Type u_3} (v : (i : X) → W → H i)
  (hd : ∀ (i : X), DenseRange (v i)) (hD : ∀ (w : W) (n : ℕ), Continuous fun i => QM.PhaseGap.dropAt (T i) (v i w) n)
  {τ q : ℝ} (ht : 0 < τ) (hq : 0 ≤ q) (hlt : q < 1) (ρ : W → MeasureTheory.Measure ℝ)
  [∀ (w : W), MeasureTheory.IsFiniteMeasure (ρ w)]
  (moments :
    ∀ (w : W) (n : ℕ), ∫ (i : X), QM.PhaseGap.dropAt (T i) (v i w) n ∂ν = ∫ (E : ℝ), QM.CosineTests.heat τ E ^ n ∂ρ w)
  (translations :
    ∀ (w : W) (ts : List ℝ),
      ∃ u,
        ∫ (i : X), QM.PhaseGap.dropAt (T i) (v i u) 0 ∂ν = ∫ (E : ℝ), QM.CosineTests.trial ts E ^ 2 ∂ρ w ∧
          ∫ (i : X), QM.PhaseGap.dropAt (T i) (v i u) 1 ∂ν =
            ∫ (E : ℝ), QM.CosineTests.heat τ E * QM.CosineTests.trial ts E ^ 2 ∂ρ w)
  (strict :
    ∀ (u : W),
      ∫ (i : X), QM.PhaseGap.dropAt (T i) (v i u) 1 ∂ν ≤ q * ∫ (i : X), QM.PhaseGap.dropAt (T i) (v i u) 0 ∂ν) :
  0 < 1 - q ∧ ∀ (i : X), spectrum ℝ (T i) ⊆ Set.Icc 0 q ∪ {1}
'QM.CosineTests.spectrum_of_real_translates' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.CosineTests.spectrum_of_boundary_readings`

From the three unselected boundary readings to every phase spectrum, given the representation, moment and translation identities and one common strict inequality.

```lean
QM.CosineTests.spectrum_of_boundary_readings.{u_1, u_2, u_3, u_4, u_5} {X : Type u_1} [MetricSpace X] [CompactSpace X]
  [MeasurableSpace X] [BorelSpace X] {ν : MeasureTheory.Measure X} [MeasureTheory.IsProbabilityMeasure ν]
  [ν.IsOpenPosMeasure] {H : X → Type u_2} [(i : X) → NormedAddCommGroup (H i)] [(i : X) → InnerProductSpace ℂ (H i)]
  [∀ (i : X), CompleteSpace (H i)] (T : (i : X) → H i →L[ℂ] H i) (hT : ∀ (i : X), IsSelfAdjoint (T i))
  (hs : ∀ (i : X), spectrum ℝ (T i) ⊆ Set.Icc 0 1) {W : Type u_3} (v : (i : X) → W → H i)
  (hd : ∀ (i : X), DenseRange (v i))
  (hC : ∀ (w : W) (n : ℕ), Continuous fun i => (inner ℂ ((T i ^ n) (v i w)) (v i w)).re) {τ q : ℝ} (ht : 0 < τ)
  (hq : 0 ≤ q) (hlt : q < 1) (ρ : W → MeasureTheory.Measure ℝ) [∀ (w : W), MeasureTheory.IsFiniteMeasure (ρ w)]
  (moments :
    ∀ (w : W) (n : ℕ), ∫ (i : X), QM.PhaseGap.dropAt (T i) (v i w) n ∂ν = ∫ (E : ℝ), QM.CosineTests.heat τ E ^ n ∂ρ w)
  (translations :
    ∀ (w : W) (ts : List ℝ),
      ∃ u,
        ∫ (i : X), QM.PhaseGap.dropAt (T i) (v i u) 0 ∂ν = ∫ (E : ℝ), QM.CosineTests.trial ts E ^ 2 ∂ρ w ∧
          ∫ (i : X), QM.PhaseGap.dropAt (T i) (v i u) 1 ∂ν =
            ∫ (E : ℝ), QM.CosineTests.heat τ E * QM.CosineTests.trial ts E ^ 2 ∂ρ w)
  {I : W → Type u_4} [(w : W) → Fintype (I w)] (c : (w : W) → I w → ℂ) (a : (w : W) → (i : X) → I w → H i)
  (hv : ∀ (w : W) (i : X), v i w = ∑ j, c w j • a w i j) (U : (i : X) → ℝ → H i →L[ℂ] H i)
  (K : (w : W) → X → ℝ → I w → I w → ℂ) (B : (w : W) → ℝ → I w → I w → ℂ)
  (hk : ∀ (w : W) (i : X) (t : ℝ) (j k : I w), inner ℂ (a w i j) ((U i t) (a w i k)) = K w i t j k)
  (hc : ∀ (w : W) (t : ℝ) (j k : I w), Continuous fun i => K w i t j k)
  (hb : ∀ (w : W) (t : ℝ) (j k : I w), ∫ (i : X), K w i t j k ∂ν = B w t j k) {P : Type u_5} [MeasurableSpace P]
  (σ : W → X → MeasureTheory.Measure P) [∀ (w : W) (i : X), MeasureTheory.IsFiniteMeasure (σ w i)] {energy : P → ℝ}
  (hm : Measurable energy) (hp : ∀ (w : W) (i : X), ∀ᵐ (p : P) ∂σ w i, 0 ≤ energy p)
  (hspec :
    ∀ (w : W) (i : X) (t : ℝ),
      inner ℂ (v i w) ((U i t) (v i w)) = ∫ (p : P), Complex.exp (↑(t * energy p) * Complex.I) ∂σ w i)
  (hheat :
    ∀ (w : W) (i : X) (n : ℕ),
      (inner ℂ ((T i ^ n) (v i w)) (v i w)).re = ∫ (p : P), Real.exp (-(↑n * τ * energy p)) ∂σ w i)
  (R : W → ℝ → ℝ)
  (hR :
    ∀ (w : W) (s : ℝ),
      R w s = QM.BoundaryReturns.reading (fun t => (QM.BoundaryReturns.pairSum (c w) (c w) (B w t)).re) s)
  (strict : ∀ (w : W), R w τ - R w (2 * τ) ≤ q * (R w 0 - R w τ)) :
  0 < 1 - q ∧ ∀ (i : X), spectrum ℝ (T i) ⊆ Set.Icc 0 q ∪ {1}
'QM.CosineTests.spectrum_of_boundary_readings' depends on axioms: [propext, Classical.choice, Quot.sound]
```
