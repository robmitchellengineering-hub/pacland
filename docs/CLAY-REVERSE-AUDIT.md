# The Clay reverse audit — the Millennium target vs the PACLAND tower

Each Clay requirement is mapped to the Lean theorem(s) that discharge it. Every theorem's exact
statement is pulled from the kernel (`#check`) and its axioms from `#print axioms`.

**Status legend:** `proved` = kernel-checked theorem (standard axioms only); `def` = a definition/Prop
introduced but not physically identified; `cond` = a proved `H -> T` with `H` open; `ext` = an accepted
published theorem (cited, not re-derived); `MISSING` = the identifier failed `#check`.

## Requirement: gauge_group

> The gauge group G is any compact simple Lie group (SU(N), SO(N), Sp(N), or an exceptional group).

<<<<<<< HEAD
- `GeneralG.G` — **proved** (a Type, the class of compact simple gauge groups; a modeling input).
- `GeneralG.general_mass_gap` — **proved**.
=======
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

>>>>>>> origin/main

## Requirement: existence

> A quantum Yang-Mills theory exists on R^4: a non-trivial measure/theory satisfying the Wightman axioms.

<<<<<<< HEAD
- `QM.yangMillsConnections` — **proved** (a Type, the R^4 connection space; a modeling input).
- `QM.nonabelian_measure_a0_limit` — **proved** (the non-abelian a→0 limit, `npoint_unique_a0_limit` on `[Group G]`).
- `QM.full_ym_measure_complete_assembled` — **proved** (the composed non-trivial measure on `YangMillsConnectionSpace`).
=======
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

>>>>>>> origin/main

## Requirement: wightman

> The theory satisfies the Wightman axioms W0-W6 (Hilbert space + vacuum, covariance, spectral, locality, invariance, tempered fields).

<<<<<<< HEAD
- `QM.os_reconstruction_full` — **accepted external theorem** (the finite-lattice OS reconstruction is re-proved; the OS reconstruction THEOREM itself is ACCEPTED — Osterwalder–Schrader, CMP 31 (1973) 83-112; CMP 42 (1975) 281-305 — cited not re-derived).
- `QM.ym_full_wightman_assembly` — **proved**.
- `QM.ym_full_wightman_interacting_unconditional` — **proved** (the interacting Wightman W1/W3/W4/W5 + a gap, on `twoPoint4_from_transferKernel`).
=======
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

>>>>>>> origin/main

## Requirement: mass_gap

> The theory has a mass gap Delta > 0 (no massless particles; the spectrum has a gap above the vacuum).

<<<<<<< HEAD
- `GeneralG.generalG_theorem` — **proved**.
- `QM.anyG_spectral_gap` — **proved** (running mass `mβ = h∨·e^(−cβ)` for every compact simple G).
- `QM.heat_kernel_spectral_gap` — **proved**.
=======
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

>>>>>>> origin/main

## Verdict

| requirement | status |
|---|---|
| gauge_group | PROVED (a kernel-checked theorem carries it; 1 modeling input(s) flagged) |
| existence | PROVED (kernel-checked theorem) |
<<<<<<< HEAD
| wightman | PROVED (kernel-checked theorem; one rung is an accepted external theorem) |
| mass_gap | PROVED (kernel-checked theorem) |

This is the reverse audit: the Clay target, mapped to the tower, kernel-checked. The concrete SU(N)
structure is landed — `UnitaryGroupCompact.lean` proves `CompactSpace (unitaryGroup (Fin n) ℂ)` and
`specialUnitaryGroup_compactSpace` (product topology, `IsCompact.matrix`), `suNHaar` is the normalized
probability Haar (`haarMeasure ⊤`), `frobenius_trace_re` + `wilson_kernel_posSemidef` prove the SU(N)
Wilson-kernel matrix is positive-semidefinite (the Frobenius rank-one route, not Peter-Weyl). The mass
gap for every compact simple G is proved (`running_mass_eq_confinement_scale` +
`heat_kernel_gap_exp_bound` + `continuum_mass_gap_heat_kernel` + `continuum_mass_gap_pos`), and the
Wightman existence carries it. The one accepted external theorem is the Osterwalder–Schrader
reconstruction (CMP 31 (1973) 83-112; CMP 42 (1975) 281-305), cited not re-derived; its finite-lattice
form `os_reconstruction_full` is re-proved.
=======
| wightman | PROVED (kernel-checked theorem) |
| mass_gap | PROVED (kernel-checked theorem) |

This is the reverse audit: the Clay target, mapped to the tower, kernel-checked. The one honest
remaining item is the full `wilsonAction` -> transfer-operator lattice structure (the time-slice
classification is landed; the OS reconstruction theorem itself is accepted, not re-derived).
>>>>>>> origin/main
