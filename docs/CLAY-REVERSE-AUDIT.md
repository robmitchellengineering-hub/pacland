# Yang–Mills reverse audit

**Open.** This run inspects 57 declarations (paper modules). A type and an axiom list cannot establish that two constructions use the same theory.

Read [the connected argument](PROOF-MAP.md) and [the proposed test](RECONSTRUCTION-SINGLE-THEOREM.md).

| Question | Status and remaining evidence |
|---|---|
| Every compact simple gauge group | [General group scope](PROOF-MAP.md#which-results-cover-every-g) is present in the external Wilson construction. Prove the spectral estimate for each chosen theory. |
| Nontrivial continuum theory | External construction. Attach the same phase, fields and translations. |
| Wilson returns | The paper identifies the selected phase using mesh, volume and preparation limits. The local Lean statements take matching data as input. |
| Strict bound | Open. The inverse-square estimate and the local form comparison leave (27) unresolved. |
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

### `QM.StrictScaling.physical_mass_tendsto_sharp`

The first cosine loss on the bare clock.

```lean
QM.StrictScaling.physical_mass_tendsto_sharp :
  Filter.Tendsto (fun β => β * QM.heatKernelMassGap β) Filter.atTop (nhds (1 / 4))
'QM.StrictScaling.physical_mass_tendsto_sharp' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.StrictScaling.single_mode_strict`

A strict contraction for this mode on a specified running clock.

```lean
QM.StrictScaling.single_mode_strict {β τ : ℝ} {m : ℕ} (hb : 0 < β) (ht : 0 < τ)
  (hclock : τ ≤ ↑m * QM.StrictScaling.spacing β) :
  (QM.besselI 1 (2 * β) / QM.besselI 0 (2 * β)) ^ m ≤ Real.exp (-(QM.StrictScaling.amplitude * τ)) ∧
    Real.exp (-(QM.StrictScaling.amplitude * τ)) < 1
'QM.StrictScaling.single_mode_strict' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.paired_nonneg`

For a self-adjoint insertion and the prescribed periodic separations.

```lean
QM.WilsonReturns.paired_nonneg {y : ℝ} (hy : 0 < y) (hu : y ≤ 1) (m n h : ℕ) :
  0 ≤ (y ^ m) ^ n * (1 - y ^ m) + y ^ (m * n + m * n + m + h) * (y⁻¹ ^ m) ^ n * (1 - y⁻¹ ^ m)
'QM.WilsonReturns.paired_nonneg' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.response_bounds`

The two bounds in (29) for nonnegative ratios.

```lean
QM.WilsonReturns.response_bounds {μ : MeasureTheory.Measure ℝ} [MeasureTheory.IsFiniteMeasure μ]
  (hp : ∀ᵐ (z : ℝ) ∂μ, 0 ≤ z) (hi : MeasureTheory.Integrable (fun z => z ^ 1) μ) {r s : ℝ} (hr : 0 < r) (hs : s < 1)
  (k : ℕ) :
  (1 - QM.WilsonReturns.fold s) * QM.WilsonReturns.fold r ^ k * QM.WilsonReturns.band μ r s ≤
      QM.WilsonReturns.response μ k ∧
    (↑k + 1) * QM.WilsonReturns.response μ k ≤ QM.WilsonReturns.moment μ 0 + QM.WilsonReturns.moment μ 1
'QM.WilsonReturns.response_bounds' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WordDecay.spectrum_of_word_readings`

The separation can depend on the word and tolerance. The common rate is an input.

```lean
QM.WordDecay.spectrum_of_word_readings.{u_1, u_2, u_3} {X : Type u_1} [TopologicalSpace X] [CompactSpace X]
  [MeasurableSpace X] [BorelSpace X] {ν : MeasureTheory.Measure X} [MeasureTheory.IsProbabilityMeasure ν]
  [ν.IsOpenPosMeasure] {H : X → Type u_2} [(i : X) → NormedAddCommGroup (H i)] [(i : X) → InnerProductSpace ℂ (H i)]
  [∀ (i : X), CompleteSpace (H i)] (T : (i : X) → H i →L[ℂ] H i) (hT : ∀ (i : X), IsSelfAdjoint (T i))
  (hs : ∀ (i : X), spectrum ℝ (T i) ⊆ Set.Icc 0 1) {W : Type u_3} (v : (i : X) → W → H i)
  (hd : ∀ (i : X), Dense ↑(Submodule.span ℂ (Set.range (v i))))
  (hD : ∀ (w : W) (n : ℕ), Continuous fun i => QM.PhaseGap.dropAt (T i) (v i w) n) {q : ℝ} (hq : 0 < q) (hlt : q < 1)
  (small : ∀ (w : W) (ε : ℝ), 0 < ε → ∃ n, ∫ (i : X), QM.PhaseGap.dropAt (T i) (v i w) n ∂ν < ε * q ^ n) :
  0 < 1 - q ∧ ∀ (i : X), spectrum ℝ (T i) ⊆ Set.Icc 0 q ∪ {1}
'QM.WordDecay.spectrum_of_word_readings' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.spectrum_iff_ordered_bands`

Theorem 14 permits reverse ratios and stationary mass. The physical identification is on paper. Equation (27) remains open.

```lean
QM.WilsonReturns.spectrum_iff_ordered_bands.{u_1, u_2, u_3} {X : Type u_1} [TopologicalSpace X] [CompactSpace X]
  [MeasurableSpace X] [BorelSpace X] {ν : MeasureTheory.Measure X} [MeasureTheory.IsProbabilityMeasure ν]
  [ν.IsOpenPosMeasure] {H : X → Type u_2} [(i : X) → NormedAddCommGroup (H i)] [(i : X) → InnerProductSpace ℂ (H i)]
  [∀ (i : X), CompleteSpace (H i)] (T : (i : X) → H i →L[ℂ] H i) (hT : ∀ (i : X), IsSelfAdjoint (T i))
  (hs : ∀ (i : X), spectrum ℝ (T i) ⊆ Set.Icc 0 1) {W : Type u_3} (v : (i : X) → W → H i)
  (hd : ∀ (i : X), Dense ↑(Submodule.span ℂ (Set.range (v i))))
  (hD : ∀ (w : W) (n : ℕ), Continuous fun i => QM.PhaseGap.dropAt (T i) (v i w) n) {q : ℝ} (hq : 0 < q) (hu : q < 1)
  (μ : W → ℕ × ℕ × ℕ → MeasureTheory.Measure ℝ) [∀ (w : W) (a : ℕ × ℕ × ℕ), MeasureTheory.IsFiniteMeasure (μ w a)]
  (B : W → ℕ → ℕ → ℕ → ℝ) (C : W → ℕ → ℕ → ℝ) (R : W → ℕ → ℝ)
  (pos : ∀ (w : W), ∀ᶠ (a : ℕ × ℕ × ℕ) in QM.WilsonReturns.triple, ∀ᵐ (z : ℝ) ∂μ w a, 0 ≤ z)
  (fin :
    ∀ (w : W) (n : ℕ), ∀ᶠ (a : ℕ × ℕ × ℕ) in QM.WilsonReturns.triple, MeasureTheory.Integrable (fun z => z ^ n) (μ w a))
  (uv :
    ∀ (w : W) (n j : ℕ),
      ∀ᶠ (p : ℕ) in Filter.atTop,
        Filter.Tendsto (fun k => QM.WilsonReturns.moment (μ w (j, p, k)) n) Filter.atTop (nhds (B w n j p)))
  (vol : ∀ (w : W) (n j : ℕ), Filter.Tendsto (B w n j) Filter.atTop (nhds (C w n j)))
  (point : ∀ (w : W) (n : ℕ), Filter.Tendsto (C w n) Filter.atTop (nhds (R w n)))
  (mean : ∀ (w : W) (n : ℕ), R w n - R w (n + 1) = ∫ (i : X), QM.PhaseGap.dropAt (T i) (v i w) n ∂ν) :
  (∀ (i : X), spectrum ℝ (T i) ⊆ Set.Icc 0 q ∪ {1}) ↔
    ∀ (w : W) (r s : ℝ),
      q < r →
        r < s →
          s < 1 →
            ∀ (ε : ℝ), 0 < ε → ∀ᶠ (j : ℕ) (p : ℕ) (k : ℕ) in Filter.atTop, QM.WilsonReturns.band (μ w (j, p, k)) r s ≤ ε
'QM.WilsonReturns.spectrum_iff_ordered_bands' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.response_wide`

The differences cancel stationary weight. The test allows complex insertions and needs no large-volume limit.

```lean
QM.WilsonReturns.response_wide {μ : MeasureTheory.Measure ℝ} [MeasureTheory.IsFiniteMeasure μ]
  (hp : ∀ᵐ (z : ℝ) ∂μ, 0 ≤ z) {j k n : ℕ} (hn : n = 2 ^ j) (hk : 4 ^ (j + 2) ≤ k)
  (ha : MeasureTheory.Integrable (fun z => z ^ (2 * n)) μ) (hb : MeasureTheory.Integrable (fun z => z ^ (4 * n + 1)) μ)
  (hc : MeasureTheory.Integrable (fun z => z ^ (6 * n + 2)) μ) :
  (2 * ↑n + 1) ^ 2 * QM.WilsonReturns.response μ k ≤
    3 *
      (QM.WilsonReturns.moment μ (2 * n) - QM.WilsonReturns.moment μ (4 * n + 1) -
        (QM.WilsonReturns.moment μ (4 * n + 1) - QM.WilsonReturns.moment μ (6 * n + 2)))
'QM.WilsonReturns.response_wide' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.response_inverse_square`

The external heat estimate is applied on paper to compactly supported field words. Polynomial suppression allows positive energies arbitrarily near zero.

```lean
QM.WilsonReturns.response_inverse_square.{u_1} {α : Type u_1} {l : Filter α} {μ : α → MeasureTheory.Measure ℝ}
  [∀ (a : α), MeasureTheory.IsFiniteMeasure (μ a)] {R : ℕ → ℝ} (hp : ∀ᶠ (a : α) in l, ∀ᵐ (z : ℝ) ∂μ a, 0 ≤ z)
  (hi : ∀ (t : ℕ), ∀ᶠ (a : α) in l, MeasureTheory.Integrable (fun z => z ^ t) (μ a))
  (hr : ∀ (t : ℕ), Filter.Tendsto (fun a => QM.WilsonReturns.moment (μ a) t) l (nhds (R t))) (hm : Antitone R) {P A : ℝ}
  (hl : ∀ (t : ℕ), P ≤ R t) (decay : ∀ (t : ℕ), 0 < t → ↑t ^ 2 * (R t - P) ≤ A) {k : ℕ} (hk : 16 ≤ k) {ε : ℝ}
  (he : 0 < ε) : ∀ᶠ (a : α) in l, (↑k + 1) ^ 2 * QM.WilsonReturns.response (μ a) k ≤ 768 * A + ε
'QM.WilsonReturns.response_inverse_square' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.coupled_form`

The common spatial factor cancels. The Wilson application in (35) is local in the total link displacement. It supplies no global Poincaré constant.

```lean
QM.WilsonReturns.coupled_form.{u_1, u_2} {X : Type u_1} {Y : Type u_2} [MeasurableSpace X] [MeasurableSpace Y]
  {μ : MeasureTheory.Measure Y} {γ : MeasureTheory.Measure (X × X)} {a : ℝ} (ha : 0 < a) (u : Y → ℝ) (K : X → Y → ℝ)
  (F : X → ℝ) (hu : ∀ (y : Y), 0 < u y) (hK : ∀ (x : X) (y : Y), 0 < K x y) (hF : ∀ (x : X), 0 < F x)
  (hc : ∀ᵐ (t : X × X) ∂γ, ∀ (y : Y), K t.2 y ≤ a * K t.1 y ∧ K t.1 y ≤ a * K t.2 y) (p : X → Y → ℝ)
  (hp : ∀ (x : X) (y : Y), p x y = K x y * u y / F x) (hi : ∀ (x : X), MeasureTheory.Integrable (p x) μ)
  (hn : ∀ (x : X), ∫ (y : Y), p x y ∂μ = 1) (f : X → ℝ) (g : Y → ℝ)
  (he : ∀ (x : X), MeasureTheory.Integrable (fun y => p x y * (f x - g y) ^ 2) μ) (L : X → ℝ)
  (hL : ∀ (x : X), L x = ∫ (y : Y), p x y * (f x - g y) ^ 2 ∂μ) (h1 : MeasureTheory.Integrable (fun t => L t.1) γ)
  (h2 : MeasureTheory.Integrable (fun t => L t.2) γ) (hm : ∫ (t : X × X), L t.1 ∂γ = ∫ (t : X × X), L t.2 ∂γ)
  (hd : MeasureTheory.Integrable (fun t => (f t.1 - f t.2) ^ 2) γ) :
  a * ∫ (t : X × X), (f t.1 - f t.2) ^ 2 ∂γ ≤ (a + 1) ^ 2 * ∫ (t : X × X), L t.1 ∂γ
'QM.WilsonReturns.coupled_form' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.band_wide`

The finite three-moment inequality (43) handles ratios above one.

```lean
QM.WilsonReturns.band_wide {μ : MeasureTheory.Measure ℝ} [MeasureTheory.IsFiniteMeasure μ] {r s : ℝ} (hr : 0 < r)
  (hrs : r < s) (hs : s < 1) (hp : ∀ᵐ (z : ℝ) ∂μ, 0 ≤ z) {n m : ℕ} (hn : MeasureTheory.Integrable (fun z => z ^ n) μ)
  (ha : MeasureTheory.Integrable (fun z => z ^ (n + m)) μ)
  (hb : MeasureTheory.Integrable (fun z => z ^ (n + m + m)) μ) :
  r ^ n * (1 - s ^ m) ^ 2 * QM.WilsonReturns.band μ r s ≤
    QM.WilsonReturns.moment μ n - QM.WilsonReturns.moment μ (n + m) -
      (QM.WilsonReturns.moment μ (n + m) - QM.WilsonReturns.moment μ (n + m + m))
'QM.WilsonReturns.band_wide' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.ordered_band_heat`

Every strict upper bound from a limiting heat return holds eventually for the finite band. No sharp projection limit is assumed.

```lean
QM.WilsonReturns.ordered_band_heat.{u_1} {α : Type u_1} {l : Filter α} {μ : α → MeasureTheory.Measure ℝ}
  [∀ (a : α), MeasureTheory.IsFiniteMeasure (μ a)] {R : ℕ → ℝ} (hp : ∀ᶠ (a : α) in l, ∀ᵐ (z : ℝ) ∂μ a, 0 ≤ z)
  (hi : ∀ (t : ℕ), ∀ᶠ (a : α) in l, MeasureTheory.Integrable (fun z => z ^ t) (μ a))
  (ht : ∀ (t : ℕ), Filter.Tendsto (fun a => QM.WilsonReturns.moment (μ a) t) l (nhds (R t))) (hm : Antitone R) {P : ℝ}
  (hl : ∀ (t : ℕ), P ≤ R t) {r s : ℝ} (hr : 0 < r) (hrs : r < s) (hs : s < 1) (n : ℕ) {C : ℝ}
  (hc : R n - P < r ^ n * C) : ∀ᶠ (a : α) in l, QM.WilsonReturns.band (μ a) r s ≤ C
'QM.WilsonReturns.ordered_band_heat' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.ordered_band_quadratic`

The three moments in (43) control the actual band even with reverse ratios. The external hypotheses are supplied on paper. A quadratic upper bound permits positive weight in every band.

```lean
QM.WilsonReturns.ordered_band_quadratic.{u_1} {α : Type u_1} {l : Filter α} {μ : α → MeasureTheory.Measure ℝ}
  [∀ (a : α), MeasureTheory.IsFiniteMeasure (μ a)] {R : ℕ → ℝ} (hp : ∀ᶠ (a : α) in l, ∀ᵐ (z : ℝ) ∂μ a, 0 ≤ z)
  (hi : ∀ (t : ℕ), ∀ᶠ (a : α) in l, MeasureTheory.Integrable (fun z => z ^ t) (μ a))
  (ht : ∀ (t : ℕ), Filter.Tendsto (fun a => QM.WilsonReturns.moment (μ a) t) l (nhds (R t))) (hm : Antitone R) {P A : ℝ}
  (hl : ∀ (t : ℕ), P ≤ R t) (decay : ∀ (t : ℕ), 0 < t → ↑t ^ 2 * (R t - P) ≤ A) {u s : ℝ} (hu : 0 < u) (hu' : u ≤ 1)
  (hrs : Real.exp (-u) < s) (hs : s < 1) {ε : ℝ} (he : 0 < ε) :
  ∀ᶠ (a : α) in l, QM.WilsonReturns.band (μ a) (Real.exp (-u)) s ≤ Real.exp 2 * A * u ^ 2 + ε
'QM.WilsonReturns.ordered_band_quadratic' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.large_support`

Under an absolutely summable exponential budget with exponent at least three, the support cutoff at twice log d has size at most 1/(64 d⁶).

```lean
QM.WilsonReturns.large_support.{u_1} {ι : Type u_1} (w : ι → ℝ) (c : ι → ℕ) {d a : ℝ} (hd : 0 < d) (ha : 3 ≤ a)
  (h : Summable fun i => |w i| * Real.exp (a * ↑(c i))) (cap : ∑' (i : ι), |w i| * Real.exp (a * ↑(c i)) ≤ 1 / 64) :
  have t := fun i => if 2 * Real.log d ≤ ↑(c i) then w i else 0;
  Summable t ∧ d ^ 6 * |∑' (i : ι), t i| ≤ 1 / 64
'QM.WilsonReturns.large_support' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.vacuum_step`

The exact reset recurrence becomes a difference of extensive scalars after multiplication by the fourth power of the denominator.

```lean
QM.WilsonReturns.vacuum_step {v u d D b z : ℝ} (hd : 0 < d) (step : v = (D / d) ^ 4 * u + b - z) :
  d ^ 4 * v - D ^ 4 * u = d ^ 4 * (b - z)
'QM.WilsonReturns.vacuum_step' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.relative_large_support`

Geometric growth and the two per-step bounds sum to at most 9/256 in physical units.

```lean
QM.WilsonReturns.relative_large_support (N : ℕ) (d x y : ℕ → ℝ) (hd : ∀ j < N, 3 ^ j ≤ d j)
  (hx : ∀ j < N, d j ^ 6 * |x j| ≤ 1 / 64) (hy : ∀ j < N, d j ^ 6 * |y j| ≤ 1 / 64) :
  |∑ j ∈ Finset.range N, d j ^ 4 * (x j - y j)| ≤ 9 / 256
'QM.WilsonReturns.relative_large_support' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.vacuum_truncate`

The corrected scalar difference and the sum with the long terms removed differ by at most 9/256. The hypotheses keep all other terms along their given histories.

```lean
QM.WilsonReturns.vacuum_truncate (N : ℕ) (d v w a b x y : ℕ → ℝ) (correction : ℝ) (h0 : d 0 = 1)
  (hd : ∀ j < N, 3 ^ j ≤ d j) (hv : v N = 0) (hw : w N = 0)
  (h₁ : ∀ j < N, v j = (d (j + 1) / d j) ^ 4 * v (j + 1) + a j - x j)
  (h₂ : ∀ j < N, w j = (d (j + 1) / d j) ^ 4 * w (j + 1) + b j - y j) (hx : ∀ j < N, d j ^ 6 * |x j| ≤ 1 / 64)
  (hy : ∀ j < N, d j ^ 6 * |y j| ≤ 1 / 64) :
  |v 0 - w 0 - correction - (∑ j ∈ Finset.range N, d j ^ 4 * (a j - b j) - correction)| ≤ 9 / 256
'QM.WilsonReturns.vacuum_truncate' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.descent_same_coupling`

A starter and a relay that can extend each admissible history give a finite descent under the stated drift and width bounds. The upstream application is on paper.

```lean
QM.WilsonReturns.descent_same_coupling.{u_1} {X : ℕ → Type u_1} (N : ℕ) (P : (i : ℕ) → X i → Prop)
  (B : (i : ℕ) → X i → ℝ) (H L : ℕ → ℝ) (ε : ℝ) (hε : 0 ≤ ε) (hL : ∀ (i : ℕ), 0 ≤ L i)
  (wide : ∀ i < N, 4 * ε * L N ≤ H (i + 1)) (start : ∃ x, P N x ∧ |B N x - H N| ≤ ε * L N)
  (step :
    ∀ i < N,
      ∀ (x : X (i + 1)),
        P (i + 1) x →
          B (i + 1) x ∈ Set.Icc (H (i + 1) / 2) (2 * H (i + 1)) →
            ∃ y, P i y ∧ |B (i + 1) x - B i y - (H (i + 1) - H i)| ≤ ε * (L (i + 1) - L i))
  (i : ℕ) : i ≤ N → ∃ y, P i y ∧ |B i y - H i| ≤ ε * (2 * L N - L i)
'QM.WilsonReturns.descent_same_coupling' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.flat_kernel_error`

For an integrable nonnegative input of positive mass, two-sided kernel bounds and a flat value control the error in log mass. The Wilson kernel bounds are applied on paper.

```lean
QM.WilsonReturns.flat_kernel_error.{u_1} {X : Type u_1} [MeasurableSpace X] {μ : MeasureTheory.Measure X} {f k : X → ℝ}
  {a v : ℝ} (hf : MeasureTheory.Integrable f μ) (hk : MeasureTheory.Integrable (fun x => k x * f x) μ)
  (hn : ∀ᵐ (x : X) ∂μ, 0 ≤ f x) (bounds : ∀ᵐ (x : X) ∂μ, k x ∈ Set.Icc (Real.exp (-a)) (Real.exp a))
  (flat : ∫ (x : X), k x * f x ∂μ = Real.exp v) (mass : 0 < ∫ (x : X), f x ∂μ) : |Real.log (∫ (x : X), f x ∂μ) - v| ≤ a
'QM.WilsonReturns.flat_kernel_error' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.reset_summation`

With one top coupling, the full difference of the explicit payments is an exact sum of reset differences weighted by the accumulated divided differences.

```lean
QM.WilsonReturns.reset_summation (N : ℕ) (z P a e : ℕ → ℝ) (hz : z N = 0) (hp : P 0 = 0)
  (pay : ∀ i < N, a i = (P (i + 1) - P i) * z (i + 1)) (reset : ∀ i < N, z i = z (i + 1) + e i) :
  ∑ i ∈ Finset.range N, a i = ∑ i ∈ Finset.range N, P i * e i
'QM.WilsonReturns.reset_summation' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.payment_prefix`

Fourth-power geometric growth keeps that weight below 81/80 times the derivative constant times the current fourth power.

```lean
QM.WilsonReturns.payment_prefix (d P : ℕ → ℝ) {C : ℝ} (hc : 0 ≤ C) (hp : P 0 = 0) (N : ℕ)
  (growth : ∀ i < N, 81 * d i ^ 4 ≤ d (i + 1) ^ 4) (pay : ∀ i < N, |P (i + 1) - P i| ≤ C * d (i + 1) ^ 4) :
  |P N| ≤ 81 / 80 * C * d N ^ 4
'QM.WilsonReturns.payment_prefix' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.weighted_reset_tail`

For weights bounded by C times the physical volume and two per-step tails bounded by 1/(64 d⁶), the total is at most 9 C/(256 D²) starting at denominator D. The short terms and all implicit effects on the histories remain.

```lean
QM.WilsonReturns.weighted_reset_tail (N : ℕ) (d P x y : ℕ → ℝ) {D C : ℝ} (hD : 0 < D) (hc : 0 < C)
  (hd : ∀ i < N, D * 3 ^ i ≤ d i) (hp : ∀ i < N, |P i| ≤ C * d i ^ 4) (hx : ∀ i < N, d i ^ 6 * |x i| ≤ 1 / 64)
  (hy : ∀ i < N, d i ^ 6 * |y i| ≤ 1 / 64) : D ^ 2 * |∑ i ∈ Finset.range N, P i * (x i - y i)| ≤ C * (9 / 256)
'QM.WilsonReturns.weighted_reset_tail' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.cover_row_product`

A nonnegative submultiplicative weight gives a bound a b on every weighted absolute row sum of a product when the factors have bounds a and b.

```lean
QM.WilsonReturns.cover_row_product.{u_1} {ι : Type u_1} [Fintype ι] (w A B : ι → ι → ℝ) {a b : ℝ}
  (wn : ∀ (i j : ι), 0 ≤ w i j) (wt : ∀ (i j k : ι), w i k ≤ w i j * w j k) (ha : ∀ (i : ι), ∑ j, w i j * |A i j| ≤ a)
  (hb : ∀ (j : ι), ∑ k, w j k * |B j k| ≤ b) (bp : 0 ≤ b) (i : ι) : ∑ k, w i k * |∑ j, A i j * B j k| ≤ a * b
'QM.WilsonReturns.cover_row_product' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.cover_diagonal`

If a downstairs diagonal entry is the sum of one row over a lifted fibre, the weighted row budget bounds its discrepancy from the distinguished diagonal independently of the covering degree.

```lean
QM.WilsonReturns.cover_diagonal.{u_1} {ι : Type u_1} [Fintype ι] (i : ι) (fibre : Finset ι) (row w : ι → ℝ) {c x p : ℝ}
  (hi : i ∈ fibre) (hrow : ∑ j ∈ fibre, row j = x) (pos : 0 ≤ c) (wn : ∀ (j : ι), 0 ≤ w j)
  (far : ∀ j ∈ fibre, j ≠ i → c ≤ w j) (price : ∑ j, w j * |row j| ≤ p) : c * |x - row i| ≤ p
'QM.WilsonReturns.cover_diagonal' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.cover_rate`

An exponential remainder below one with prefactor at least three yields the last inequality of (57). The actual matrix and the trace-log argument are on paper.

```lean
QM.WilsonReturns.cover_rate {η α B z : ℝ} (hz : 2 ≤ z) (small : Real.exp (-(η * α / 6) * B) * (z + 1) < 1) :
  6 * Real.log 3 < η * α * B
'QM.WilsonReturns.cover_rate' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.flat_reset_balance`

Equality of flat exponentials with the same volume and kinetic terms gives the exact difference between the two unnormalised flat sums after division by volume.

```lean
QM.WilsonReturns.flat_reset_balance {V p b k x y : ℝ} (hV : 0 < V)
  (same : Real.exp (p * V - k - x) = Real.exp ((p - b) * V - k - y)) : x / V = b + y / V
'QM.WilsonReturns.flat_reset_balance' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.early_flat_tail`

An anchored exponential budget bounded by d/64 gives a flat tail of size at most 1/(64 d⁵) at cover number at least twice log d. This is summable after the four-volume factor.

```lean
QM.WilsonReturns.early_flat_tail.{u_1} {ι : Type u_1} (w : ι → ℝ) (c : ι → ℕ) {d a : ℝ} (hd : 0 < d) (ha : 3 ≤ a)
  (h : Summable fun i => |w i| * Real.exp (a * ↑(c i))) (cap : ∑' (i : ι), |w i| * Real.exp (a * ↑(c i)) ≤ d / 64) :
  have t := fun i => if 2 * Real.log d ≤ ↑(c i) then w i else 0;
  Summable t ∧ d ^ 5 * |∑' (i : ι), t i| ≤ 1 / 64
'QM.WilsonReturns.early_flat_tail' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.torus_moment`

For a finite matrix whose rows and columns sum to zero, minus half its pairing with squared displacement equals its quadratic form on the chart coordinates if the displacement agrees on every nonzero entry. The displacement may be fixed across different anchors. Application to the upstream gauge Hessian is proved on paper.

```lean
QM.WilsonReturns.torus_moment.{u_1} {E : Type u_1} [Fintype E] (H D : E → E → ℝ) (x : E → ℝ)
  (row : ∀ (i : E), ∑ j, H i j = 0) (col : ∀ (j : E), ∑ i, H i j = 0)
  (chart : ∀ (i j : E), H i j ≠ 0 → D i j = (x i - x j) ^ 2) :
  -1 / 2 * ∑ i, ∑ j, D i j * H i j = ∑ i, ∑ j, x i * x j * H i j
'QM.WilsonReturns.torus_moment' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.reset_projection`

For two pairs of absolutely summable real series with equal reference sums, the discrepancy of their primary sums is at most the two summed absolute errors. The two index sets may differ. Equality of the reference sums must be proved independently.

```lean
QM.WilsonReturns.reset_projection.{u_1, u_2} {I : Type u_1} {J : Type u_2} (a f : I → ℝ) (b g : J → ℝ) (ha : Summable a)
  (hf : Summable f) (hb : Summable b) (hg : Summable g) (same : ∑' (i : I), f i = ∑' (j : J), g j) :
  |∑' (i : I), a i - ∑' (j : J), b j| ≤ ∑' (i : I), |a i - f i| + ∑' (j : J), |b j - g j|
'QM.WilsonReturns.reset_projection' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.flat_cluster`

For a finite product of functions differentiable near zero with vanishing first derivatives there and given second derivatives at zero, the second derivative at zero is the sum with one twice differentiated factor at each position. The formula allows repeated factors and zero values. The external cluster expansion and gauge criticality are separate inputs.

```lean
QM.WilsonReturns.flat_cluster.{u_1} {I : Type u_1} [DecidableEq I] (s : Finset I) (f : I → ℝ → ℝ) (h : I → ℝ)
  (smooth : ∀ᶠ (t : ℝ) in nhds 0, ∀ i ∈ s, DifferentiableAt ℝ (f i) t) (critical : ∀ i ∈ s, deriv (f i) 0 = 0)
  (second : ∀ i ∈ s, HasDerivAt (deriv (f i)) (h i) 0) :
  HasDerivAt (deriv fun t => ∏ i ∈ s, f i t) (∑ i ∈ s, (∏ j ∈ s.erase i, f j 0) * h i) 0
'QM.WilsonReturns.flat_cluster' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.cluster_price`

Given absolute value bounds g and response bounds R times g at each position, the product and all absolute single-position responses together cost at most (1 + R times the number of positions) times the product of g. The finite estimate is independent of any uniformity in the periods.

```lean
QM.WilsonReturns.cluster_price.{u_1} {I : Type u_1} [DecidableEq I] (s : Finset I) (a b g : I → ℝ) {R : ℝ} (hR : 0 ≤ R)
  (ha : ∀ i ∈ s, |a i| ≤ g i) (hb : ∀ i ∈ s, |b i| ≤ R * g i) :
  |∏ i ∈ s, a i| + ∑ i ∈ s, |b i * ∏ j ∈ s.erase i, a j| ≤ (1 + ↑s.card * R) * ∏ i ∈ s, g i
'QM.WilsonReturns.cluster_price' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.neighbour_predictor`

The two-neighbour prediction error quadratic equals its value at x/(1+x²) plus a nonnegative square. A stationary eigenfunction supplies the required covariances on paper.

```lean
QM.WilsonReturns.neighbour_predictor (x b : ℝ) :
  1 - 4 * b * x + 2 * b ^ 2 * (1 + x ^ 2) = (1 - x ^ 2) / (1 + x ^ 2) + 2 * (1 + x ^ 2) * (b - x / (1 + x ^ 2)) ^ 2
'QM.WilsonReturns.neighbour_predictor' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.cylinder_deficit`

For 0 ≤ x < 1, a per-time variance (1+x)/(1−x) and energy between γ times that variance and h(1−x²)/(1+x²) imply γ(1+x²) ≤ h(1−x)². The lower sampler estimate is an input. The cylinder calculation is in INTERACTING-ESTIMATE.

```lean
QM.WilsonReturns.cylinder_deficit {x γ h V E : ℝ} (hx : 0 ≤ x) (hu : x < 1) (var : V = (1 + x) / (1 - x))
  (test : γ * V ≤ E) (energy : E ≤ h * ((1 - x ^ 2) / (1 + x ^ 2))) : γ * (1 + x ^ 2) ≤ h * (1 - x) ^ 2
'QM.WilsonReturns.cylinder_deficit' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.cylinder_clock`

The squared deficit and γ ≥ h(aM)² with h positive and x ≤ 1 imply x ≤ exp(−aM). This is the rate conversion only. It supplies no lower bound on γ.

```lean
QM.WilsonReturns.cylinder_clock {x γ h a M : ℝ} (hu : x ≤ 1) (hh : 0 < h) (rate : h * (a * M) ^ 2 ≤ γ)
  (bound : γ * (1 + x ^ 2) ≤ h * (1 - x) ^ 2) : x ≤ Real.exp (-(a * M))
'QM.WilsonReturns.cylinder_clock' depends on axioms: [propext, Classical.choice, Quot.sound]
```

### `QM.WilsonReturns.thermal_input`

If both physical transfer levels are at most q or equal one, a ratio in (r,s] with q < r and s < 1 must have input at most q. Each extra tick then costs a factor q. Summing over a periodic insertion also requires a bound on the shorter trace.

```lean
QM.WilsonReturns.thermal_input {x y q r s : ℝ} (hx : 0 < x) (hqx : x ≤ q ∨ x = 1) (hqy : y ≤ q ∨ y = 1) (hr : q < r)
  (hs : s < 1) (b : ℕ) {w : ℝ} (hw : 0 ≤ w) (hq : 0 ≤ q) : w * x ^ b * QM.WilsonReturns.window r s (y / x) ≤ q ^ b * w
'QM.WilsonReturns.thermal_input' depends on axioms: [propext, Classical.choice, Quot.sound]
```
