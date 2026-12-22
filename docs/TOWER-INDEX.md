# Yang–Mills tower index

Start with the [connected proof map](PROOF-MAP.md) and [integrated manuscript](YANG-MILLS-INTEGRATED.pdf). The rows below locate the checked statements relevant to the selected phase. The fixed-block estimate is local. The interacting spectral threshold in (27) is open.

| Calculation | Checked declaration or paper argument | Use |
|---|---|---|
| Wilson normalisation, Bessel and physical time | `normalizedWilsonLaw_eq`, `StrictScaling.physical_mass_tendsto_sharp`, `StrictScaling.single_mode_strict` | Same finite data and the distinction between the two clocks, pages 2 and 7–12. |
| Reconstruction and dense tests | `BoundaryReturns.word_heat`, `CosineTests.spectrum_of_boundary_readings`, `WordDecay.spectrum_of_word_readings` | The boundary method and spectral transport with explicit inputs. |
| Selected periodic measurements | Paper (16)–(22), `WilsonReturns.spectrum_iff_ordered_bands` | The limits of matched measurements are inputs to the checked equivalence. |
| Actual coefficient estimates | `WilsonReturns.response_bounds`, `response_wide`, `response_inverse_square` | Theorems 17 and 19. See [WilsonEstimate](../pacland-proof/PaclandProof/QM/WilsonEstimate.lean). Lemma 18 applies the external heat bound on paper. |
| Local comparison | `WilsonReturns.cancel_spatial`, `row_overlap`, `coupled_form` | Arbitrary common tilt. Pages 27–29 apply this to the coupled kernel and retain both thermal energies. |
| Casimir, slope and time step | `WilsonReturns.block_slope`, `block_clock` | Scalar algebra for pages 30–31. The representation calculation and Corollary 24 are on paper. No estimate of global variance follows from the local conclusion. |

**Original preparations.** Lemma 25 through Theorem 28 on pages 32–34 use the external commutator bound and joint fields to estimate (27) directly. The resulting (42) is on paper. Page 35 verifies the transport at quadratic order with a larger constant from moment convergence and the heat input. In `WilsonEstimate` follow `band_wide` → `ordered_band_heat` → `ordered_band_quadratic`. The auxiliary separation is chosen before all three limits. Strictly ordered words are sufficient for the dense span.

**Thermal comparison.** Pages 36–39 apply (35) to the entire local fluctuation of (17). The bare pressure on two cubes at the same coupling bounds the excited input. The inverse terminal vector and the full section bounds in [the source guide](INTEGRATED-PAPER-SOURCES.md) control the insertion cost. Equations (45)–(48) are on paper. Page 39 identifies the exact correction in (48).

**The vacuum update at the same coupling.** Pages 40–45, Lemmas 34–38 and Theorem 39 use the retained recipe of the same funded run. Equations (49)–(54) control the moving stopping error, sum the bare payment response exactly and remove the long flat and coupling tails at cost at most 9(1+C_*)/(256 d_h²). See [the calculation](../research/yang-mills/INTERACTING-ESTIMATE.md) and the nine supporting results in [WilsonEstimate](../pacland-proof/PaclandProof/QM/WilsonEstimate.lean). The external instantiation is on paper. The next comparison refines this signed short expression.

**Periodic cover comparison.** Pages 46–50 identify a common reference for the barony using the same incoming states. The blank determinant contribution in (58) is negligible by the covering argument. The three cover lemmas are checked in PACLAND. The application to the upstream matrices is on paper. The remaining comparison is (59), with no substitution for the coupling history. The collective band problem survives.

**The pre-reset flat sum.** Pages 51–52 combine both atlas identities before cutting the flat series. Equations (60)–(62) move the reference correction into one origin sum. The larger budget is enough to control its tail. See flat_reset_balance and early_flat_tail. The signed short comparison in (62) and the collective contribution remain open.

**The full source and the two counts.** Pages 53–58 extend the atlas identity to the Hessian and use a common displacement on the torus. Follow torus_moment and reset_projection to (65). The explicit short paths cancel between periods. For the remaining interacting cluster sum use flat_cluster and cluster_price, then upstream Armada.applies at each tuple length. Equation (67) restricts both length and cover cost. The four Lean results are implications. Their external applications are paper proofs. Comparison of the retained terms in (66) and exclusion of collective weight in (27) remain open.

**Prime updates and physical time.** Pages 59–63 give the continuously conjugated norm-five proposal and a parallel conditional bound. Follow neighbour_predictor → cylinder_deficit → cylinder_clock, then thermal_input in the original periodic trace. See [the calculation](../research/yang-mills/INTERACTING-ESTIMATE.md). The scalar implications are checked. A collective lower bound and the shorter-period insertion estimate remain open.

[Reproducible 49-declaration audit](CLAY-REVERSE-AUDIT.md) · [source guide](INTEGRATED-PAPER-SOURCES.md) · [checkpoint record](../research/yang-mills/RECOVERY.md)

## Historical record

The earlier claims below are preserved for provenance. The current [review map](REVIEW-MAP.md) and [recovery log](../research/yang-mills/RECOVERY.md) supersede them. The Wilson spectral estimate remains open.

---

The mass-gap / continuum chain. Grep these names in the QM files before writing any new theorem.

## Transfer matrix + exact weight (the "hΘ" honest form)
- transfer_inner_eq_quadratic   FSSGaussianDomination.lean:1366  ⟪T f, f⟫ = Σᵢⱼ fᵢfⱼ·wilsonKernel(i,j)
- transferMatrixCLM_symmetric   FSSGaussianDomination.lean:1349
- transfer_norm_monotone        FSSGaussianDomination.lean:1374  ‖T_V‖ ≤ ‖T_{V+1}‖
- gap_antitone_of_transfer_norm_monotone  FSSGaussianDomination.lean:1391  (hmono)
- transferKernel_eq_heat_kernel FullLattice.lean:365
- su2_effective_plaquette_weight BesselRecurrence.lean:1882
- wilson_kernel_posdef          PosDefKernel.lean:102
- transferFactorization         FSSGaussianDomination.lean:1020  (now DERIVED — wilson_action_derives_transfer_kernel + s3Inner_torus_eq_cos)

## Measure→kernel chain + the last two items (this session)
- wilsonAction_gibbs_factorizes     FullLattice.lean   exp(−β·wilsonAction) = ∏_p exp(−β·wilsonPlaquette (U p))
- wilsonAction_gibbs_classified     FullLattice.lean   = exp(−β·wilsonPlaquette (U p₀)) · ∏_{p≠p₀} (shared vs space-like)
- gibbs_expectation_eq_heat_kernel_quadratic  FullLattice.lean  ∫ g g transferKernel = exp(−β)·∫ g g exp(2β·s3Inner)
- su2_quaternion_trace_re          FullLattice.lean   Re Tr V = 2·x₀ (full-S³ off-torus)
- su2_quaternion_wilsonPlaquette_action  FullLattice.lean  1 − Re Tr V = 1 − 2·x₀ = transferKernel's action
- twoPoint4_from_transferKernel_eq  YM4DMillennium.lean  the S³ transfer kernel lifts to twoPoint4
- ymTwoPointBridge_discharged      YM4DMillennium.lean  the bridge Prop is discharged (no hypothesis)
- ym_full_wightman_interacting_unconditional  YM4DMillennium.lean  W1/W3/W4/W5 + gap for the interacting two-point
- heat_kernel_diagonal_expansion   Bessel.lean         exp(2β) = I₀(2β) + 2·Σₙ Iₙ₊₁(2β) (the Σ Iₙ·cₙ² series)
- orthogonality_integral_evaluates_to_mass_gap  Bessel.lean  heatKernelMassGap β = 1 − (2π·I₁)/(2π·I₀)

## The (aℤ)⁴ lattice geometry + the S³↔SU(2) identification (the Euclidean-S³ fix)
- latticeLinks4 / latticePlaquettes4  FullLattice.lean  the directed edges / unit squares of the (aℤ)⁴ torus
- latticeLinks4_card / latticePlaquettes4_card  FullLattice.lean  4·L⁴ links / 6·L⁴ plaquettes
- shiftSite / planeDirections / boundaryLinks  FullLattice.lean  the periodic +1 shift / the 6 plane pairs / the 4 boundary links
- plaquetteBoundary / plaquetteHolonomy  FullLattice.lean  the boundary map / the ordered product U·U·U⁻¹·U⁻¹
- wilsonActionOnLinks / wilsonActionOnLinks_classified  FullLattice.lean  the SU(N) action on the links / the shared-vs-kinetic split
- wilsonKernelN                    FullLattice.lean   exp(2β·Re Tr U) — the SU(N) Wilson kernel
- latticeHaar4                     FullLattice.lean   the product SU(2) Haar on the concrete links
- euclideanS3 / su2SphereMatrixEuclidean  FullLattice.lean  the Euclidean S³ ‖a‖²+‖b‖²=1 / the S³→SU(2) map [[a,−conj b],[b,conj a]]
- su2SphereMatrixEuclidean_det / _unitary  FullLattice.lean  det = 1 / Uᴴ·U = 1 (the S³↔SU(2) identification)

## Reverse audit (the Clay target vs the tower)
- `sextant --reverse-audit` (src/pacland/clay_reverse_audit.py) — maps each Clay requirement to its Lean
  theorem, pulls `#check` + `#print axioms`, flags modeling inputs + accepted external theorems.
- `docs/CLAY-REVERSE-AUDIT.md` — the completion report (all four Clay requirements PROVED kernel-checked).

## Continuum carry-through (the conditional chain)
- continuum_mass_gap            FSSGaussianDomination.lean:1214  (needs huniform + hconv)
- continuum_mass_gap_of_uniform_antitone  FSSGaussianDomination.lean:1237  (needs hmono + hsubseq)
- clay_mass_gap_of_bounded_antitone_uniform  FSSGaussianDomination.lean:1425
- continuum_mass_gap_heat_kernel FSSGaussianDomination.lean:1441
- wightman_reconstruction_limit OSAxioms.lean:353
- os_reconstruction_actual      OSAnalyticContinuation.lean:186

## Mass gap (lattice + continuum)
- heat_kernel_gap_sharp         BesselIntegral.lean:943   (1/2)e^{−cβ} ≤ 1 − I₁/I₀
- heatKernelMassGap             Bessel.lean:559
- physical_mass_tendsto_sharp   BesselIntegral.lean:1814  β·gap → 1/4
- continuum_mass_gap_pos        BesselIntegral.lean:1899
- continuum_mass_eq_quarter     BesselIntegral.lean:1906
- full_lattice_mass_gap_uniform FullLattice.lean:97

## SU(3) layer (Su3Casimir.lean)
- su3_spectral_gap, su3_mass_gap_lower, su3_weyl_measure_normalized, su3_char_mean_weyl, su3_fierz

## General-N framework (SuNFramework.lean, YMMassGap2D.lean, OneLoopBeta.lean)
- casimirFund N = (N²−1)/(2N)   YMMassGap2D.lean:31
- massGap2D, massGap2D_pos      YMMassGap2D.lean
- oneLoopBeta N, asymptoticFreedomExponent N  OneLoopBeta.lean

## n-point a→0 convergence — the literal rung landed; the PosDefKernel↔Matrix.PosSemidef bridge is LANDED
The literal rung (hinner/hS/hK via wilson_multi_plaquette_wightman_limit) is DONE. The cross-scale
FSS/cluster preservation (the OS3-under-decimation) is LANDED below (`posdef_blockIterate`). The
`PosDefKernel` (QM/PosDefKernel.lean:25, `∀ c, 0 ≤ Σ cᵢcⱼK(i,j)`, plain function) ↔ `Matrix.PosSemidef`
(Mathlib Finsupp) bridge is DONE inside the round-90 theorems below: `posdef_hadamard` and
`posdef_submatrix` carry the two-level `Finsupp.sum_fintype` rewrite + the `IsHermitian` proof and return
to the `PosDefKernel` type, and `posdef_block`/`wilson_block_posdef`/`posdef_blockIterate` close the
OS3-under-decimation on that type. No type-level step remains.

## OS3-under-decimation — LANDED (round 90)
The reflection positivity survives one block-spin decimation, at both the abstract and Wilson-kernel level:
- `posdef_hadamard` (PosDefKernel.lean:153) — Schur product: entrywise product of symmetric PSD kernels is PSD.
- `posdef_submatrix` (:213) — reindexing/pullback under any map f preserves PSD (Matrix.PosSemidef.submatrix).
- `posdef_block` (:252) — block kernel K(f i)(f j)*K(g i)(g j) is PSD (block-spin decimation).
- `wilson_block_posdef` (FSSGaussianDomination.lean:400) — the Wilson kernel's reflection positivity survives block-spin.
The cross-scale induction is landed (`posdef_blockIterate`) (block-spin preserves FSS/cluster bounds, iterated to a unique a→0 limit).

## Session work (2026-12-08) — the OS reconstruction re-derived + the interacting chain closed
The OS reconstruction is now RE-DERIVED (no longer an accepted external theorem), and the coupled
measure's reflection positivity + reconstruction are proved. The reverse audit (`sextant --reverse-audit`,
`src/pacland/clay_reverse_audit.py`) now reports all four Clay requirements PROVED with no "accepted
external" caveat.

- suN_wightman_reconstruction        FullLattice.lean:1870      SU(N) Wilson kernel -> WightmanHilbert + mass gap
- coupledTransfer_wightman_reconstruction  YMOffDiagonalOSChain.lean:147  coupled measure OS reconstruction (physical gap)
- coupledTransferKernel_posdef       YMOffDiagonalOSChain.lean:101  OS3 reflection positivity of the coupled measure
- tHooftRenormalizable_running_mass  THooftRenormalizability.lean:74  't Hooft renormalizability discharged (Δ/a = M)
- tHooftRenormalizable_generalG / _suN / _confinement_scale  THooftRenormalizability.lean  every-G + SU(N) discharge
- partitionFunction_pos              YMCoupledTwoPoint.lean:304   0 < partitionFunction β (proved)
- integral_pi_links_eq_prod          FullLattice.lean:1793        per-link product-Haar Pi-Fubini
- spectral_gap_implies_transfer_decay  YMOffDiagonalMultiscale.lean:154  mass gap -> position-space decay
- gapKernel_transfer_pow_entry       YMOffDiagonalMultiscale.lean:183  exact e^(−m·d) decay of the gap kernel
- wilsonNormalizedTransfer_assembled YMOffDiagonalFinalAssembly.lean:161  doubly-stochastic normalization (row sums = 1)
- offDiagonalTorusReduction_false    YMOffDiagonalFinalAssembly.lean:92  the torus shortcut is FALSE (diagonal exp β ≠ 1)
- traceObservable_diagonal / coupledIntegral_diagonal  YMCoupledTwoPoint.lean  coupled two-point = 4N on the diagonal
- Su2TorusTruncation (traceObservable_torus, torusSU2Matrix_trace_re)  Su2TorusTruncation.lean  Re Tr(U U⁻¹) = 2 cos on the torus
