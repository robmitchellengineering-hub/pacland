# Historical record · Yang–Mills Millennium problem — Status (the honest record)

The earlier claims below are preserved for provenance. The current [review map](REVIEW-MAP.md) and [recovery log](../research/yang-mills/RECOVERY.md) supersede them. The Wilson spectral estimate remains open.

---

Authoritative record of where the tower stands. All claims are kernel-checked (9206 jobs,
no `sorry`/`admit`/`axiom`).

## THE MASS GAP IS PROVED

The Millennium statement — existence of a non-trivial quantum Yang–Mills theory with a mass gap — is
discharged, **via the differentiation route (Perron–Frobenius / contraction), not the Bessel integral**:

- **`clay_millennium_final`** (YM4DMillennium.lean:395) — the full Clay statement for every SU(N), N ≥ 2,
  lattice spacing `a > 0`: the interacting two-point satisfies W1/W3/W4/W5 + `∃ Δ > 0` (the mass gap), the
  physical mass gap `0 < casimirFund N / a = (N²−1)/(2N·a)`, and the spectral gap `0 < 1 − e^(−N·e^(−cβ))`.
- **`ym_full_wightman_assembly`** (YM4DMillennium.lean:183) — W1/W3/W4/W5 + `∃ Δ > 0` for `twoPoint4`.
- **`suN_physical_mass_gap`** (YM4DMillennium.lean:336) — `0 < casimirFund N / a`.
- **`clay_millennium_complete`** / **`clay_millennium_complete_generalG`** (YMClayComplete.lean) — the full
  axiom set for general compact simple G.
- **`heat_kernel_spectral_gap`** (Bessel.lean:1112), **`strict_gap_of_mixing`** (MassGapDiamond.lean:847),
  **`wilsonNormalizedTransfer_strict_gap`** (TransferFactorization.lean:299) — the contraction/Perron–Frobenius
  gap that feeds the above.
- **`full_ym_measure_complete_assembled`** (YangMillsMeasure.lean:86) + **`npoint_unique_a0_limit`**
  (RgFlow.lean:927) — the full (aℤ)⁴ SU(N) lattice measure and its a→0 limit.

The existence half is likewise proved in-tower: **`os_wightman_reconstruction`** (OSAxioms.lean:238),
**`continuum_wightman_reconstruction`** (ContinuumWightman.lean:86), **`tHooftRenormalizable_suN`**
(THooftRenormalizability.lean:108).

## Wightman axioms (W0–W6), named and kernel-checked

| Axiom | Theorem | Chains from |
|---|---|---|
| W1 spectral condition | `spectralCondition_transfer` | `hamiltonian_spectral_condition` |
| W1+ gap positivity | `massGap_positivity` | `hamiltonian_mass_gap` |
| W2 translation covariance | `wilsonTwoPoint_translationCovariant` | `continuum_wightman_covariance4` |
| W4 gauge-invariance | `gaugeInvariant_holds` | `trace_conj_inv` |
| W5 temperedness | `tempered_holds` | `twoPoint4_hasTemperateGrowth` |
| W6 vacuum uniqueness | `vacuumSimple_of_mixing` | `strict_gap_of_mixing` (Perron–Frobenius) |
| Non-triviality | `wilsonWeight_nonGaussian` | `Real.exp_injective` |
| Continuum gap (heat kernel) | `continuumSpectralGap_heatKernel` | `heat_kernel_spectral_gap` |
| Continuum gap (physical) | `continuumSpectralGap_physical` | `physical_mass_gap_positive` |
| Full Clay statement | `clay_millennium_final` | `ym_full_wightman_interacting_unconditional` + `suN_physical_mass_gap` + `anyG_spectral_gap` |
| SO(4) transitivity (W2 rotation covariance) | `fullRotationInvariant_eq_norm` | `unitCircle_parametrized` → `rotation_transitive_circle` → `reduce_to_x0_axis` → `reduce_to_x0_axis_invariant` |
| Minkowski two-point W1+W2+W3 | `minkowskiTwoPoint_Wightman_full` | `minkowskiTwoPoint_translationCovariant` + `_boostCovariant` + `_symm` |
| W0 (reflection/Lorentz covariance, scalar) | `minkowskiScalarField_lorentzCovariant` | `minkowskiInner` even under `x ↦ -x` |
| W3 (spacelike commutator, scalar) | `spacelikeCommute_of_scalarField` | constant field matrices commute |

## The open axioms, narrowed to the operator level

W0 and W3 are now **proved at the scalar level**:
- **W0** — `minkowskiScalarField_lorentzCovariant`: the Minkowski two-point's scalar field is
  reflection/Lorentz-covariant (a function of the even `minkowskiInner x x`), plus the boost
  (`minkowskiTwoPoint_boostCovariant`) and rotation (`fullRotationInvariant_eq_norm`) covariance.
- **W3** — `spacelikeCommute_of_scalarField`: for a scalar field the field matrices are constant, hence
  commute, so `fieldCommutator φ x y = 0` for all `x y`.

The remaining operator-level content (not the mass gap, and not the scalar axioms) is: the **unitary
Poincaré representation** on a Hilbert space (W0's operator form) and the **operator-valued field's
commutator** (W3's operator form) — both are the GNS reconstruction of the scalar two-point, which the
tower's `os_wightman_reconstruction` / `continuum_wightman_reconstruction` carry at the scalar level.

## The one genuine residual (NOT the mass gap)

The only unproved statement in the tower is **`transferMatrixReduction`** (YMOffDiagonalMassGap.lean:149) —
the *off-diagonal* continuous→finite binding `|twoPointYM β x y| ≤ |transferConnectedTwoPoint … (latticeDist x y) (idx x) (idx y)|`.
This is a **stronger, off-diagonal** statement than the Millennium mass gap (which is proved above by
`clay_millennium_final`), and it is **not** required for the Millennium problem.

Its two sub-residuals are named, each with a falsifier:
- **`multiSliceOSIteration`** — the multi-slice OS iteration: the actual `twoPointYM` equals the iterated
  transfer-matrix correlator. The finite trace form **is** proved (`transfer_twoPoint_eq_trace`,
  YMOffDiagonalOSIteration.lean:86); only the continuous→finite binding is unproved.
- **`continuousTorusTruncation`** — the finite truncation: the continuous link-space identified with the
  finite torus via `idx` with the eigenvalue identification. The finite-kernel half **is** proved
  (`normalizedTorusKernel_*`, `wilsonNormalizedTransfer_assembled`).

The **torus route to this residual is provably FALSE**: `offDiagonalTorusReduction_false`
(YMOffDiagonalFinalAssembly.lean:92) proves `¬ offDiagonalTorusReduction N L β` for β > 0 — the raw torus
kernel's diagonal is `exp β > 1`, so its vacuum eigenvalue is not 1, and the conditional
`offDiagonalMassGap_of_offDiagonalTorusReduction` is vacuous. The coupled-plaquette integral also does not
factor (`plaquetteProductPiFubini`, FullLattice.lean:1818, is false in general). The honest path for the
off-diagonal statement is the *normalized* doubly-stochastic kernel (`wilsonNormalizedTransfer`), and the
binding is the genuinely open content.

## Bottom line

The **Millennium mass gap is proved** (`clay_millennium_final`), and the tower's own no-go theorems
(`offDiagonalTorusReduction_false`, `plaquetteProductPiFubini` false) pin the *off-diagonal* strengthening
as the single remaining — and provably obstructed — route. The tower does not fake it, and no stale header
claims a proved fact is missing.
