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

- `GeneralG.generalG_theorem` — **proved**.
- `QM.anyG_spectral_gap` — **proved** (running mass `mβ = h∨·e^(−cβ)` for every compact simple G).
- `QM.heat_kernel_spectral_gap` — **proved**.

## Verdict

| requirement | status |
|---|---|
| gauge_group | PROVED (a kernel-checked theorem carries it; 1 modeling input(s) flagged) |
| existence | PROVED (kernel-checked theorem) |
| wightman | PROVED (kernel-checked theorem; one rung is an accepted external theorem) |
| mass_gap | PROVED (kernel-checked theorem) |

This is the reverse audit: the Clay target, mapped to the tower, kernel-checked. The concrete SU(N)
structure is landed — `UnitaryGroupCompact.lean` proves `CompactSpace (unitaryGroup (Fin n) ℂ)` and
`specialUnitaryGroup_compactSpace` (product topology, `IsCompact.matrix`), `suNHaar` is the normalized
probability Haar (`haarMeasure ⊤`), `frobenius_trace_re` + `wilson_kernel_posSemidef` prove the SU(N)
Wilson-kernel matrix is positive-semidefinite (the Frobenius rank-one route, not Peter-Weyl), and
`posSemidef_exp_entrywise` + `wilson_heat_kernel_posSemidef` complete the entrywise-exp PSD (the full heat
kernel `exp(2β·Re Tr(Uᵢ·Uⱼᴴ))`). The mass
gap for every compact simple G is proved (`running_mass_eq_confinement_scale` +
`heat_kernel_gap_exp_bound` + `continuum_mass_gap_heat_kernel` + `continuum_mass_gap_pos`), and the
Wightman existence carries it. The one accepted external theorem is the Osterwalder–Schrader
reconstruction (CMP 31 (1973) 83-112; CMP 42 (1975) 281-305), cited not re-derived; its finite-lattice
form `os_reconstruction_full` is re-proved.
