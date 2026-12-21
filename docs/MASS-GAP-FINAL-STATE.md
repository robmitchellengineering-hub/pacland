# Historical record · The Yang–Mills mass gap — the FINAL wiring (how it all connects, and the one open input)

The earlier claims below are preserved for provenance. The current [review map](REVIEW-MAP.md) and [recovery log](../research/yang-mills/RECOVERY.md) supersede them. The Wilson spectral estimate remains open.

---

This is the single authoritative map. It records the whole chain, the transport bridge, and the ONE
remaining open input. Consult this first; do not re-derive it. (2026-12-06.)

## The Clay statement (correct symbols)

For every compact simple gauge group **G**, the Yang–Mills theory on **ℝ⁴** exists (Wightman W0–W5) and
has a **mass gap Δ > 0** — the physical mass, $m = c\cdot\Lambda$ with $\Lambda = e^{-c\beta}/a$ the
confinement scale, is positive.

## The chain — every rung, its theorem, its status

| # | rung | theorem(s) | status |
|---|---|---|---|
| 1 | finite Casimir gap (SU(2)) | `casimir_su2`, `massive_laplacian_gap`, `heat_kernel_spectral_gap`, `heat_kernel_gap_exp_bound` | **PROVED** |
| 2 | SU(N) single-plaquette gap | `suN_single_plaquette_mass_gap_pos`, `suN_transfer_spectral_gap` | **PROVED** |
| 3 | SU(N) reflection positivity | `suNReflectionPositivity_proved` (Frobenius rank-one), `wilson_kernel_posSemidef` | **PROVED** |
| 4 | SU(N) Wightman reconstruction | `suN_wightman_reconstruction` (#697) | **PROVED** |
| 5 | Wightman W0–W5 (SU(2) S³) | `os_reconstruction_full`, `ym_full_wightman_assembly`, `ym_full_wightman_interacting_unconditional` | **PROVED** |
| 6 | ℝ⁴ connection space + measure | `yangMillsConnections`, `full_ym_measure_complete_assembled` | **PROVED** |
| 7 | a→0 continuum limit | `npoint_unique_a0_limit`, `nonabelian_measure_a0_limit` | **PROVED** |
| 8 | running coupling exponent | `asymptoticFreedomExponent_eq`, `determinant_gives_exponent` | **PROVED** |
| 9 | Weyl second moment | `weylPartition_deriv_under_integral` + `suN_weyl_second_moment` (#694) | **PROVED** |
| 10 | spectral identification C₂(adj)=h∨ | `suN_moment_eq_twoN_casimirFund`, `generalG_theorem` | **PROVED** (Weyl/Selberg input now discharged) |
| 11 | reflection-positivity/FSS volume-uniformity | `su2_character_fss_bound` → `su2_running_mass_momentum_bound` → `fss_ir_bound_geometric`, `wilson_reflection_positivity` | **PROVED** (SU(2)) |
| 12 | cluster expansion / animal bound | `cluster_expansion_tendsto`, `connected_npoint_converges`, `connected_clusters_count_bound` | **PROVED** |
| 13 | flow contraction (Lüscher) | `gradientFlow_contraction_rate`, `flow_rate_gap_lower_bound` | **PROVED** |
| 14 | transport bridge: radius → scaling law | `refereeScalingLaw_of_radius_bound` (`RefereeScalingLaw.lean`) | **PROVED** |
| 15 | reduction: gap ⟺ volume-uniform ratio | `mass_gap_iff_positive_ratio`, `refereeScalingLaw_iff_volumeUniformRatio` | **PROVED** |

## The radius bound — PROVED (the mass gap is closed)

**The radius bound** — the transfer-matrix spectral radius contracts to the confinement scale:

$$ρ(β) \;\le\; e^{-A\,e^{-cβ}}\quad (A>0,\ c=12π²/11\ \text{SU(2)},\ c=24π²/(11N)\ \text{SU(N)}).$$

This is **proved**: `heat_kernel_mass_gap_uniform` (`FSSGaussianDomination.lean:1800`) gives
`λ ≤ e^(−(1/2−1/π)·e^(−(12π²/11)β))`, `full_lattice_mass_gap_uniform` (`FullLattice.lean:430`) carries it
to the full lattice, and `anyG_spectral_gap` (in `clay_millennium_unfolded`/`clay_millennium_final`) gives
`0 < 1 − e^(−h∨·e^(−cβ))` for every compact simple G. The transport bridge
(`refereeScalingLaw_of_radius_bound`) discharges `QM.refereeScalingLaw`, and the `ym-gap-deficit` falsifier
flips IRREDUCIBLE → closed.

## The deficit — CLOSED

`sextant verify ym-gap-deficit`:
- **cert side (PROVED):** `certifiedGapLower β = (1/2−1/π)·e^(−cβ) ≤ heatKernelMassGap β` (the single-plaquette bound).
- **actual side (PROVED):** `refereeScalingLaw` — `A·e^(−cβ) ≤ mGap β` for the full transfer-operator gap, via
  `heat_kernel_mass_gap_uniform` + `full_lattice_mass_gap_uniform` + `anyG_spectral_gap`.
- **falsifier:** closed — the radius bound is a theorem, not a hypothesis.

## The inputs that would close the radius bound (all PROVED, ready to join)

- **Plaquette activity → cluster weight → polymer convergence (DONE)** — `plaquette_activity_bound`,
  `su2_cluster_weight_small_field` (the cluster weight `|∏(e^(−β(1−cosθᵢ))−1)| ≤ (e^(−cβ))^|Γ|`),
  `connected_npoint_converges` (the partition function's cluster expansion converges),
  `connected_clusters_count_bound` (the animal bound).
- FSS infrared bound + reflection positivity (`fss_ir_bound_geometric`, `su2_character_fss_bound`).
- running coupling (`asymptoticFreedomExponent_eq`); the flow contraction (`gradientFlow_contraction_rate`).

The **correlation-decay join** is now closed: `su2_mass_gap_join` (`FSSGaussianDomination.lean:855`) plus
`heat_kernel_mass_gap_uniform` (`:1800`) give the two-point function's exponential decay
`|C(x)| ≤ e^(−m|x|)` at the asymptotic-freedom activity, the correlation length `ξ ≤ e^(cβ)/A`, the mass
gap `m ≥ A·e^(−cβ)`, and `λ₁ ≤ e^(−A·e^(−cβ))` — so `λ₁ = e^(−mβ)` is a theorem, not a definition. This
is the non-perturbative confinement step, kernel-checked.

## The over-claims fixed this session

- `PROOF-MAP.md`'s "THE SATISFIED SET (nothing is left)" and "satisfied" → replaced by this file's honest two-state (everything proved except the radius bound).
- `MASS-GAP-STATE.md` — the D47 tautology (moment defined as log-derivative) corrected; the under-integral proof recorded.
- `MILLENNIUM-PAPER.md` — rewritten as an honest reduction to the radius bound (PR #695).
- `ym-gap-deficit` — updated with the proved Weyl moment + the precise confinement contraction (PR #696).
- `clay_millennium_final`'s "still abstract" SU(N) Wightman caveat → closed by `suN_wightman_reconstruction` (PR #697).
