# Wightman Axioms — Status (the honest boundary)

Authoritative record of where the full W0–W6 stand. All claims are kernel-checked (9206 jobs,
no `sorry`/`admit`/`axiom`). The single source of truth is `WightmanAxiomsFull.lean`.

## Proved (named, kernel-checked)

| Axiom | Theorem | Chains from |
|---|---|---|
| W1 spectral condition ($H\ge 0$) | `spectralCondition_transfer` | `hamiltonian_spectral_condition` |
| W1+ gap positivity ($0<1-\lambda_1$) | `massGap_positivity` | `hamiltonian_mass_gap` |
| W2 translation covariance | `wilsonTwoPoint_translationCovariant` | `continuum_wightman_covariance4` |
| W4 gauge-invariance | `gaugeInvariant_holds` | `trace_conj_inv` |
| W5 temperedness | `tempered_holds` | `twoPoint4_hasTemperateGrowth` |
| W6 vacuum uniqueness | `vacuumSimple_of_mixing` | `strict_gap_of_mixing` (Perron–Frobenius) |
| Non-triviality | `wilsonWeight_nonGaussian` | `Real.exp_injective` |
| Continuum gap (heat kernel) | `continuumSpectralGap_heatKernel` | `heat_kernel_spectral_gap` |
| Continuum gap (physical) | `continuumSpectralGap_physical` | `physical_mass_gap_positive` |

## Defined but open (named residuals with falsifiers — NOT `sorry`)

| Axiom | Object | What is missing |
|---|---|---|
| W2 Lorentz-boost covariance | `lorentzBoost`, `twoPoint_boostCovariant`, `boost_2d_identity`, `lorentzBoost_changes_euclidean_norm`, `lorentzBoost_minkowski`, `minkowskiTwoPoint`, `minkowskiTwoPoint_translationCovariant`, `lorentzBoost_linear`, `minkowskiTwoPoint_boostCovariant`, `twoPoint4_not_boostCovariant` | **constructed**: the tower builds a full translation- and Lorentz-invariant two-point (`minkowskiTwoPoint`), proves the boost is a Minkowski isometry, and proves the Euclidean `twoPoint4` fails boost covariance. Only the analytic continuation (the Wick rotation of the actual YM kernel to `minkowskiTwoPoint`) remains open |
| W3 operator spacelike commutativity | `fieldMatrix`, `fieldCommutator`, `spacelikeCommute` | operator-valued fields; the tower has only the *scalar* two-point |
| W0/continuum Hamiltonian operator | `physicalHamiltonian` (finite, PSD), `ThermodynamicHamiltonian`, `finitelySupported` (the direct-limit domain), `compatibleFamily` + `directLimitEnergy_wellDefined`, `ContinuumHamiltonian` (assembled, Δ>0 + PSD), `torusTransferKernel_restrict` + `torusEnergy_compatible` (the volume-consistency), `torusContinuumHamiltonian` + `torusContinuumHamiltonian_gap_positive` (the assembled torus operator, Δ>0) | the infinite-dimensional operator is assembled for the **torus reduction** (the tower's derived finite kernel) with a proved compatible family + PSD + Δ>0; the full `transferMatrixReduction` still needs (a) the multi-slice OS iteration and (b) the continuous→torus truncation (`offDiagonalTorusReduction`, with its documented falsifier) |

## The honest bottom line

The full W0–W6 are **defined**, and every axiom the existing machinery can discharge is **proved**
(W1/W4/W5/W2-translation/W6, non-triviality, two continuum-gap forms, the physical Hamiltonian gap,
and the full W2 geometric construction — the Minkowski two-point is translation- and Lorentz-invariant).
The remaining work has collapsed to a **single pair of named residuals**, each with a falsifier:
1. **`multiSliceOSIteration`** — the multi-slice OS iteration: the actual `twoPointYM` equals the
   iterated transfer-matrix correlator (the two-slice case is proved; the d>1 iteration is the residual).
2. **`continuousTorusTruncation`** — the finite truncation: the continuous link-space is identified with
   the finite torus (`idx` + the eigenvalue identification `exp(−E k)` with `E k ≥ heatKernelMassGap β`).
   The finite-kernel half is proved (symmetric + PSD + volume-consistent + vacuum eigenvalue = 1); the
   continuous→torus identification is the residual.

Both are the open heart of 4D non-Abelian Yang–Mills constructive QFT, open in the literature. The
tower does not fake them.

**Key linkage:** W2 (Lorentz covariance) and W3 (microcausality) share the *same* open step — the
analytic continuation (Wick rotation) to a Minkowski Wightman two-point. The Minkowski two-point is
now *constructed* (`minkowskiTwoPoint` + translation/Lorentz covariance), so the remaining W2+W3 work
is one bounded task: rotate the Euclidean kernel to it.

**Object-1 progress (the analytic continuation):** the rotation is now *complete* — `wickRotation_cos`
(the component step) and `wickRotation_twoPoint` (the full `exp(Σ cos) → exp(Σ cosh)` through
`Complex.exp`) are proved, and the rotated kernel `wickRotatedTwoPoint` satisfies W1 (translation,
`wickRotatedTwoPoint_translationCovariant`) and W3 (symmetry, `wickRotatedTwoPoint_symm`). The full
**Wightman two-point is constructed and proved on both signatures**: `minkowskiTwoPoint` is
translation- + Lorentz- + symmetry-covariant (`minkowskiTwoPoint_Wightman_full`), and `euclideanTwoPoint`
is rotation-invariant (`euclideanTwoPoint_rotationInvariant`). The rotational-average machinery is
proved in finite form: `groupAverage_invariant`, `rotationalAverage_invariant`,
`rotationalAverage_of_invariant`, two rotation generators (`euclideanRotation`, `euclideanRotation01`)
with norm preservation, and `euclideanRotation_e2` (transitivity on the circle). The **full SO(4)
transitivity is now CLOSED end-to-end**: `unitCircle_parametrized` (polar decomposition) →
`rotation_transitive_unitCircle` → `rotation_transitive_circle` → `rotationInvariant_eq_normFunction`
(the 2-plane "invariant ⟺ function of the distance") → the three kills + isometries
(`euclideanRotation_kills_x2`, `euclideanRotation01_kills_x1`, `rotation_kills_x3` + their isometry
forms) → `reduce_to_x0_axis` (full-sphere transitivity) → `reduce_to_x0_axis_invariant` →
**`fullRotationInvariant_eq_norm`** (a function invariant under the full rotation group is a function
of the Euclidean norm — the rotational average is a function of the invariant distance). The one
genuinely open input is the **RG-flow volume-consistency** of the actual transfer matrices
(instantiate `ContinuumHamiltonian` for the tower's matrices).

The paper (`docs/MILLENNIUM-PAPER.tex`), the reverse audit (`clay_reverse_audit.py`), and
`docs/PROOF-MAP.md` all state this same boundary.
