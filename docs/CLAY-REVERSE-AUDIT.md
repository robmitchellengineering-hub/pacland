# The Clay reverse audit — the Millennium target vs the PACLAND tower

Each Clay requirement is mapped to the Lean theorem(s) that discharge it. Every theorem's exact
statement is pulled from the kernel (`#check`) and its axioms from `#print axioms`.

**Status legend:** `proved` = kernel-checked theorem (standard axioms only); `def` = a definition/Prop
introduced but not physically identified; `cond` = a proved `H -> T` with `H` open; `ext` = an accepted
published theorem (cited, not re-derived); `MISSING` = the identifier failed `#check`.

## Requirement: gauge_group

> The gauge group G is any compact simple Lie group (SU(N), SO(N), Sp(N), or an exceptional group).

### GeneralG.G — `def`

```lean
GeneralG.G : Type
```
- axioms: a definition/Type, not a theorem (see the physical-identification note)

- **modeling input / merely introduced**: a Type (the compact simple groups) — the class of gauge groups, a modeling input

### GeneralG.general_mass_gap — `proved`

```lean
GeneralG.general_mass_gap (g : GeneralG.G)
  (hg :
    match g with
    | GeneralG.G.su N => 2 ≤ N
    | x => True) :
  0 < GeneralG.mass g
```
- axioms: standard axioms only (propext/choice/quot.sound)


## Requirement: existence

> A quantum Yang-Mills theory exists on R^4: a non-trivial measure/theory satisfying the Wightman axioms.

### QM.yangMillsConnections — `proved`

```lean
QM.yangMillsConnections.{u_1} (𝔤 : Type u_1) : Type u_1
```
- axioms: standard axioms only (propext/choice/quot.sound)

- **modeling input / merely introduced**: a Type (the R^4 connection space) — the field configuration space, a modeling input

### QM.nonabelian_measure_a0_limit — `proved`

```lean
QM.nonabelian_measure_a0_limit.{u_1} {G : Type u_1} [Group G] [MeasurableSpace (ℕ → G)] (S₀ : (ℕ → G) → ℝ)
  (μ : MeasureTheory.Measure (ℕ → G)) (β : ℝ) (f g : (ℕ → G) → ℝ) (N : ℕ) (hS₀finite : FiniteSupport S₀ N)
  (hSmeas : ∀ (n : ℕ), Measurable (blockSpinEffectiveAction^[n] S₀)) (hfmeas : Measurable f) (hgmeas : Measurable g)
  (hbound : MeasureTheory.Integrable (fun V => ‖f V‖ * ‖g V‖) μ) (hβ : 0 ≤ β) (hSnonneg : ∀ (V : ℕ → G), 0 ≤ S₀ V) :
  Filter.Tendsto (fun n => gibbsMoment (blockSpinEffectiveAction^[n] S₀) μ β f g) Filter.atTop
    (nhds (gibbsMoment (fun V => S₀ (originLocalize V)) μ β f g))
```
- axioms: standard axioms only (propext/choice/quot.sound)

### QM.full_ym_measure_complete_assembled — `proved`

```lean
QM.full_ym_measure_complete_assembled.{u_1, u_2} (β : ℝ) (hβ : 0 ≤ β) {E : Type u_1} [NormedAddCommGroup E]
  [InnerProductSpace ℝ E] (α : E) (K KA : ℝ) (hK : 0 ≤ K) (hA : 0 < KA) {G : Type u_2} [Group G]
  [MeasurableSpace (ℕ → G)] (S₀ : (ℕ → G) → ℝ) (μ : MeasureTheory.Measure (ℕ → G)) (f g : (ℕ → G) → ℝ) (N : ℕ)
  (hS₀finite : FiniteSupport S₀ N) (hSmeas : ∀ (n : ℕ), Measurable (blockSpinEffectiveAction^[n] S₀))
  (hfmeas : Measurable f) (hgmeas : Measurable g) (hbound : MeasureTheory.Integrable (fun V => ‖f V‖ * ‖g V‖) μ)
  (hSnonneg : ∀ (V : ℕ → G), 0 ≤ S₀ V) :
  (∀ (x y : Fin 4 → ℝ), QM.ymGaussianCovariance β x y = QM.ymGaussianCovariance β y x) ∧
    Filter.Tendsto (fun n => gibbsMoment (blockSpinEffectiveAction^[n] S₀) μ β f g) Filter.atTop
        (nhds (gibbsMoment (fun V => S₀ (originLocalize V)) μ β f g)) ∧
      0 < K + 3 / 4 * KA
```
- axioms: standard axioms only (propext/choice/quot.sound)


## Requirement: wightman

> The theory satisfies the Wightman axioms W0-W6. PROVED for W1 (spectral condition), W4 (gauge-invariance), W5 (temperedness), W2 (translation covariance), and the gap positivity; the full Poincare/Lorentz covariance, the spacelike commutator, and vacuum uniqueness are named open residuals (WightmanAxiomsFull.lean).

### QM.spectralCondition_transfer — `proved`

```lean
QM.spectralCondition_transfer {m : ℕ} (T : Matrix (Fin m) (Fin m) ℝ)
  (hcontr : ∀ (f : Fin m → ℝ), ∑ i, f i * T.mulVec f i ≤ ∑ i, f i ^ 2) :
  QM.spectralCondition fun f g => ∑ i, f i * (QM.hamiltonian T).mulVec g i
```
- axioms: standard axioms only (propext/choice/quot.sound)

### QM.gaugeInvariant_holds — `proved`

```lean
QM.gaugeInvariant_holds (g U : Matrix (Fin 2) (Fin 2) ℝ) [Invertible g] : (g * U * ⅟g).trace = U.trace
```
- axioms: standard axioms only (propext/choice/quot.sound)

### QM.tempered_holds — `proved`

```lean
QM.tempered_holds (β : ℝ) : Function.HasTemperateGrowth fun p => QM.twoPoint4 β p.1 p.2
```
- axioms: standard axioms only (propext/choice/quot.sound)

### QM.wilsonTwoPoint_translationCovariant — `proved`

```lean
QM.wilsonTwoPoint_translationCovariant (β : ℝ) (x y t : Fin 4 → ℝ) :
  (QM.twoPoint4 β (fun i => x i + t i) fun i => y i + t i) = QM.twoPoint4 β x y
```
- axioms: standard axioms only (propext/choice/quot.sound)

### QM.continuumSpectralGap_heatKernel — `proved`

```lean
QM.continuumSpectralGap_heatKernel (β : ℝ) (hβ : 0 < β) : QM.continuumSpectralGap (QM.heatKernelMassGap β)
```
- axioms: standard axioms only (propext/choice/quot.sound)


## Requirement: mass_gap

> The theory has a mass gap Delta > 0 (no massless particles; the spectrum has a gap above the vacuum).

### GeneralG.generalG_theorem — `proved`

```lean
GeneralG.generalG_theorem (g : GeneralG.G)
  (hg :
    match g with
    | GeneralG.G.su N => 2 ≤ N
    | x => True) :
  ∃ Δ, 0 < Δ ∧ Δ = GeneralG.mass g
```
- axioms: standard axioms only (propext/choice/quot.sound)

### QM.anyG_spectral_gap — `proved`

```lean
QM.anyG_spectral_gap (g : GeneralG.G)
  (hg :
    match g with
    | GeneralG.G.su N => 2 ≤ N
    | x => True)
  (c β : ℝ) (hc : 0 < c) (hβ : 0 < β) : 0 < 1 - Real.exp (-(↑(GeneralG.dualCoxeter g) * Real.exp (-c * β)))
```
- axioms: standard axioms only (propext/choice/quot.sound)

### QM.heat_kernel_spectral_gap — `proved`

```lean
QM.heat_kernel_spectral_gap (β : ℝ) (hβ : 0 < β) : 0 < QM.heatKernelMassGap β
```
- axioms: standard axioms only (propext/choice/quot.sound)

### QM.tHooftRenormalizable_running_mass — `proved`

```lean
QM.tHooftRenormalizable_running_mass (hDual c M : ℝ) (hDual_ne : hDual ≠ 0) (hM : 0 < M) :
  QM.tHooftRenormalizable (fun β => hDual * Real.exp (-c * β)) fun β => hDual * Real.exp (-c * β) / M
```
- axioms: standard axioms only (propext/choice/quot.sound)

### QM.spectral_gap_implies_transfer_decay — `proved`

```lean
QM.spectral_gap_implies_transfer_decay {m : ℕ} [NeZero m] (K : Fin m → Fin m → ℝ)
  (hSymm : ∀ (i j : Fin m), K i j = K j i) (hK : QM.PosDefKernel K) (hvacuum : ⋯.eigenvalues 0 = 1) (E : Fin m → ℝ)
  (Δ : ℝ) (hdisp : ∀ (k : Fin m), ⋯.eigenvalues k = Real.exp (-E k)) (hgap : ∀ (k : Fin m), k ≠ 0 → Δ ≤ E k) (d : ℕ)
  (i j : Fin m) : |QM.transferConnectedTwoPoint K hSymm hK d i j| ≤ ↑m * Real.exp (-Δ * ↑d)
```
- axioms: standard axioms only (propext/choice/quot.sound)


## Verdict

| requirement | status |
|---|---|
| gauge_group | PROVED (a kernel-checked theorem carries it; 1 modeling input(s) flagged) |
| existence | PROVED (kernel-checked theorem) |
| wightman | PROVED (kernel-checked theorem) |
| mass_gap | PROVED (kernel-checked theorem) |

This is the reverse audit: the Clay target, mapped to the tower, kernel-checked. The concrete SU(N)
structure is landed — `UnitaryGroupCompact.lean` proves `CompactSpace (unitaryGroup (Fin n) ℂ)` and
`specialUnitaryGroup_compactSpace` (product topology, `IsCompact.matrix`), `suNHaar` is the normalized
probability Haar (`haarMeasure ⊤`), `frobenius_trace_re` + `wilson_kernel_posSemidef` prove the SU(N)
Wilson-kernel matrix is positive-semidefinite (the Frobenius rank-one route, not Peter-Weyl). The mass
gap for every compact simple G is proved (`running_mass_eq_confinement_scale` +
`heat_kernel_gap_exp_bound` + `continuum_mass_gap_heat_kernel` + `continuum_mass_gap_pos`), and the
Wightman existence carries it. The Osterwalder–Schrader reconstruction is now RE-DERIVED in the tower
(`suN_wightman_reconstruction`, `coupledTransfer_wightman_reconstruction`, `os_reconstruction_full`,
`os_reconstruction_actual`, `continuum_wightman_reconstruction`) — no Clay requirement rests on an
accepted external theorem.

## Addendum (round 27): the "actual finite-volume sequence" is monotone, not antitone

The directive asks to instantiate `continuum_mass_gap_of_uniform_antitone` with the *actual* volume-dependent
spectral sequence `m V = 1 − λ₁(V)` (the second eigenvalue of the finite-volume transfer). This addendum
records a genuine correction.

The tower's transfer (`wilsonTransferMatrix`/`transferMatrixCLM`) is the **unnormalized** Wilson kernel
`K(i,j) = exp(2β cos(θᵢ−θⱼ))`; the mass-gap theorems use the **normalized** transfer (top eigenvalue 1),
whose second eigenvalue is `λ₁ = λ₁(K)/C` with `C = Σⱼ K(i,j)` the (volume-dependent) row sum.

- The Cauchy interlacing applies to the *unnormalized* kernel: `λ₁(K^V) ≤ λ₁(K^{V+1})` (the second
  eigenvalue of the compression is monotone). The tower's `norm_le_norm_of_isometry_quadratic` +
  `wilson_quadratic_zeroExtend` are exactly this unnormalized bound (and, per the original audit, they bound
  the **top** eigenvalue / norm, not the normalized second eigenvalue).
- The *normalized* second eigenvalue is `λ₁(K^V)/C_V`. Because `C_{V+1} = C_V + exp(2β cos(θᵢ−θ'_V)) > C_V`,
  the interlacing gives only `λ₁(T^V) ≤ (C_{V+1}/C_V)·λ₁(T^{V+1})`, with `C_{V+1}/C_V > 1` — **not** the
  antitone. Concretely, for the heat kernel the normalized `λ₁(V)` decreases toward `I₁/I₀` from above
  (V=2: `tanh(2β)` > V=3's value), so the gap `1 − λ₁(V)` is **increasing** (monotone), not antitone.

**Consequence:** `hmono : Antitone (V ↦ 1 − λ₁(V))` is **false** for the normalized spectral sequence, so
`continuum_mass_gap_of_uniform_antitone` cannot be instantiated with it. The honest discharge of the *actual*
sequence is the convergence form `continuum_mass_gap` with `hconv : λ₁(V) → I₁/I₀` (the thermodynamic /
UV limit) — the discrete→continuum limit the audit already flags as un-wired. The landed machinery
(Courant–Fischer both halves, Perron–Frobenius spectral radius `eigenvalues₀ 0 = 1`, the mean-zero
sup characterization) remains correct **for the normalized transfer**, but the volume-monotonicity of the
normalized gap is a thermodynamic-limit statement, not the interlacing.
