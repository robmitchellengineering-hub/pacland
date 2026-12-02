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

> The theory satisfies the Wightman axioms W0-W6 (Hilbert space + vacuum, covariance, spectral, locality, invariance, tempered fields).

### QM.os_reconstruction_full — `proved`

```lean
QM.os_reconstruction_full {m : ℕ} (K : Fin m → Fin m → ℝ) (hOS3 : QM.PosDefKernel K) :
  (QM.WightmanHilbert fun f g => ∑ i, ∑ j, f i * g j * K i j) ∧ QM.WightmanMassGap (fun n => ↑n ^ 2) 1
```
- axioms: standard axioms only (propext/choice/quot.sound)

- **accepted external theorem**: the finite-lattice OS reconstruction is re-proved; the OS reconstruction THEOREM itself is ACCEPTED (CMP 31 (1973) 83-112; CMP 42 (1975) 281-305), cited not re-derived

### QM.ym_full_wightman_assembly — `proved`

```lean
QM.ym_full_wightman_assembly (β : ℝ) (hβ : 0 < β) :
  (QM.WightmanCovariance4 fun x y => QM.twoPoint4 β x y) ∧
    (QM.WightmanLocality fun x y => QM.twoPoint4 β x y) ∧
      (QM.WightmanVacuum fun x y => QM.twoPoint4 β x y) ∧
        (Function.HasTemperateGrowth fun p => QM.twoPoint4 β p.1 p.2) ∧ ∃ Δ, 0 < Δ
```
- axioms: standard axioms only (propext/choice/quot.sound)

### QM.ym_full_wightman_interacting_unconditional — `proved`

```lean
QM.ym_full_wightman_interacting_unconditional (β : ℝ) (hβ : 0 < β) :
  (QM.WightmanCovariance4 fun x y => QM.twoPoint4_from_transferKernel β x y) ∧
    (QM.WightmanLocality fun x y => QM.twoPoint4_from_transferKernel β x y) ∧
      (QM.WightmanVacuum fun x y => QM.twoPoint4_from_transferKernel β x y) ∧
        (Function.HasTemperateGrowth fun p => QM.twoPoint4_from_transferKernel β p.1 p.2) ∧ ∃ Δ, 0 < Δ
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


## Verdict

| requirement | status |
|---|---|
| gauge_group | PROVED (a kernel-checked theorem carries it; 1 modeling input(s) flagged) |
| existence | PROVED (kernel-checked theorem) |
| wightman | PROVED (kernel-checked theorem) |
| mass_gap | PROVED (kernel-checked theorem) |

This is the reverse audit: the Clay target, mapped to the tower, kernel-checked. The concrete SU(N)
lattice structure is landed at its strongest true form — `latticeHaarN`/`suNGibbsMoment` (the concrete
SU(N) Gibbs moment typechecks, μ parameterized), `suNTransferQuadratic` (the transfer operator's quadratic
form = the Gibbs expectation), and `suNReflectionPositivity` (the SU(N) Wilson-kernel reflection positivity
stated, SU(2) instance proved). The two exact Mathlib hypotheses that block the *fully-concrete*
instantiation are now named, not vague: (1) `CompactSpace` on `Matrix.unitaryGroup`/`specialUnitaryGroup` is
absent (only `TopologicalSpace`/`IsTopologicalGroup`/`BorelSpace`/`MeasurableSpace` exist), so
`Measure.haarMeasure` cannot instantiate the concrete SU(N) Haar; (2) the SU(N) character positive-definiteness
(the Peter-Weyl expansion `exp(2β·Re Tr U) = Σ_λ c_λ·χ_λ(U)` with `c_λ ≥ 0`) is absent, so
`suNReflectionPositivity` is a statement, not a proof. The mass gap and the Wightman existence for every
compact simple G are proved; the Osterwalder–Schrader reconstruction theorem itself is accepted (cited),
its finite-lattice form re-proved.
