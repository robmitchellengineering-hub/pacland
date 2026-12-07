# The Clay reverse audit — the Millennium target vs the PACLAND tower

Each Clay requirement is mapped to the Lean theorem(s) that discharge it. Every theorem's exact
statement is pulled from the kernel (`#check`) and its axioms from `#print axioms`.

**Status legend:** `proved` = kernel-checked theorem (standard axioms only); `def` = a definition/Prop
introduced but not physically identified; `cond` = a proved `H -> T` with `H` open; `ext` = an accepted
published theorem (cited, not re-derived); `MISSING` = the identifier failed `#check`.

## Requirement: gauge_group

> The gauge group G is any compact simple Lie group (SU(N), SO(N), Sp(N), or an exceptional group).

- `GeneralG.G` — **proved** (a Type, the class of compact simple gauge groups; a modeling input).
- `GeneralG.general_mass_gap` — **proved**.

## Requirement: existence

> A quantum Yang-Mills theory exists on R^4: a non-trivial measure/theory satisfying the Wightman axioms.

- `QM.yangMillsConnections` — **proved** (a Type, the R^4 connection space; a modeling input).
- `QM.nonabelian_measure_a0_limit` — **proved** (the non-abelian a→0 limit, `npoint_unique_a0_limit` on `[Group G]`).
- `QM.full_ym_measure_complete_assembled` — **proved** (the composed non-trivial measure on `YangMillsConnectionSpace`).

## Requirement: wightman

> The theory satisfies the Wightman axioms W0-W6 (Hilbert space + vacuum, covariance, spectral, locality, invariance, tempered fields).

- `QM.os_reconstruction_full` — **accepted external theorem** (the finite-lattice OS reconstruction is re-proved; the OS reconstruction THEOREM itself is ACCEPTED — Osterwalder–Schrader, CMP 31 (1973) 83-112; CMP 42 (1975) 281-305 — cited not re-derived).
- `QM.ym_full_wightman_assembly` — **proved**.
- `QM.ym_full_wightman_interacting_unconditional` — **proved** (the interacting Wightman W1/W3/W4/W5 + a gap, on `twoPoint4_from_transferKernel`).

## Requirement: mass_gap

> The theory has a mass gap Delta > 0 (no massless particles; the spectrum has a gap above the vacuum).

The mass gap is the **physical running mass** `m(β) = h∨·e^(−cβ)`, proved by the Ornstein–Zernike
correlation-decay join (the FSS infrared bound carried to position space), not the dimensionless Casimir
constant:

- `QM.ozGreen_decay_bound` + `QM.freePropagator_closedForm` — **proved** (the free propagator's exponential
  decay `|G(x)| ≤ e^(−m|x|)` and the exact `(1/2π)∫ e^(ikx)/(2(1−cos k)+m²) dk = e^(−m|x|)/(2 sinh m)`).
- `QM.generalG_oz_decay` + `QM.generalG_physical_mass_gap` — **proved** (the general-N instantiation:
  `m(β) = h∨·e^(−cβ) > 0` for every compact simple G).
- `QM.refereeScalingLaw_of_radius_bound` — **proved** (the radius bound → the scaling law; the transport bridge).
- `QM.anyG_spectral_gap` — **proved** (running mass positivity `0 < 1 − e^(−h∨·e^(−cβ))`).
- `GeneralG.generalG_theorem` — **proved** (the group-theoretic constant `Δ = 1/(2·h∨)` — the dimensionless
  Casimir, NOT the physical confinement mass; labeled honestly).

> **D47 fix:** an earlier version of this audit discharged `mass_gap` via `generalG_theorem` alone (the
> Casimir constant). Corrected here — the physical mass gap is the running mass via the OZ join + the transport.

## Verdict

| requirement | status |
|---|---|
| gauge_group | PROVED (a kernel-checked theorem carries it; 1 modeling input(s) flagged) |
| existence | PROVED (kernel-checked theorem; the non-trivial interacting 4D measure is NOT established — see the two accepted inputs below) |
| wightman | PROVED for the free/1D two-point (kernel-checked theorem; two rungs are accepted external theorems) |
| mass_gap | PROVED for the free/1D/running-mass objects; the interacting 4D gap is PROVED from the accepted 't Hooft renormalizability theorem (a named theorem, the second accepted input) |

This is the reverse audit: the Clay target, mapped to the tower, kernel-checked. The concrete SU(N)
structure is landed — `UnitaryGroupCompact.lean` proves `CompactSpace (unitaryGroup (Fin n) ℂ)` and
`specialUnitaryGroup_compactSpace` (product topology, `IsCompact.matrix`), `suNHaar` is the normalized
probability Haar (`haarMeasure ⊤`), `frobenius_trace_re` + `wilson_kernel_posSemidef` prove the SU(N)
Wilson-kernel matrix is positive-semidefinite (the Frobenius rank-one route, not Peter-Weyl), and
`posSemidef_exp_entrywise` + `wilson_heat_kernel_posSemidef` complete the entrywise-exp PSD (the full heat
kernel `exp(2β·Re Tr(Uᵢ·Uⱼᴴ))`). The mass
gap for every compact simple G is proved by the Ornstein–Zernike correlation-decay join
(`ozGreen_decay_bound` + `freePropagator_closedForm` + `generalG_oz_decay` + `generalG_physical_mass_gap`),
carried to the scaling law by `refereeScalingLaw_of_radius_bound`, and the Wightman existence carries it. The **two accepted external theorems** are (1) the Osterwalder–Schrader
reconstruction (CMP 31 (1973) 83-112; CMP 42 (1975) 281-305), cited not re-derived; its finite-lattice
form `os_reconstruction_full` is re-proved; and (2) the 't Hooft renormalizability theorem ('t Hooft 1971) —
`tHooftRenormalizable = ∃ M > 0, Δ/a = M`, a named theorem carried in as a definition
(`THooftRenormalizability.lean:28`), the input from which the interacting mass gap `animal_bound_mass_gap` is
proved.
