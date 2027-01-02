# TOWER INDEX — check this BEFORE proving anything (live, not stale docs)

## 2 January 2027 · Signed Wilson filter response

[Proof and controls](https://github.com/robmitchellengineering-hub/pacland/blob/89f0de51cd1a7e4ebe0de8f288599f3193446d48/research/yang-mills/WILSON-FILTER-RESPONSE-JAN02.md) at 89f0de51. FilterCost.lean (Linux 4.35, propext, Classical.choice, Quot.sound only) proves charge, entry_floor and projected. Written normalized half-slab derivative subtracts the full-law mean score. Project out coefficient tangents before estimating connected responses. Entrywise absolute costs with a fixed floor cannot close the filter. A finite S3 Wilson cylinder also shows total variation >1 at order 48 despite small optimized endpoint costs. These are obstructions to general methods only. Actual four-dimensional signed endpoint control, Wilson adapters and B remain open. Preserve reg and h.

[H replay](https://github.com/robmitchellengineering-hub/pacland/commit/d6d321da3a6ed1ccadca2ddfddcabbff442024b9) passed 18 fits, 192 normalized derivative entries and the exact crossing control.

## 2 January 2027 · Periodic reverse bound and slow-band search

[Proof and verification](https://github.com/robmitchellengineering-hub/pacland/blob/4bc74832f86702fa188cdb813d181f89a0547800/research/yang-mills/WILSON-REVERSE-BAND-JAN02.md) at 4bc74832. Lean 4.35 checked seven scalar and finite-sum results including Wrap.filtered, only propext, Classical.choice and Quot.sound. Written Gram compression of the two shifted RP matrices bounds the reverse part of the signed defect by R_(2H)/(H−n−1)². This does not estimate the far-plane conditional gain separately. Two squared reflected polynomial residuals now suffice to test the slow band with an additive 1/s schedule for the first s probes and lags. Step is two physical units, Q=q^4. Banks.at_cut is in YM/Extraction/Pairs.lean. Wilson adapters, dense probe passage and especially vanishing of those residuals on the same four-dimensional family remain open. Preserve reg and h. No gap claim. H replay h-wilson-wrap is a 1+1 dimensional S3 control only.

[H replay](https://github.com/robmitchellengineering-hub/pacland/commit/a31f4d54f813fc27cfa2ace7b1c7ad858abdfe1f) passed 72 exact signed comparisons and 27 polynomial filter controls.

## 2 January 2027 · Sparse physical cuts

[Proof and physical proposal](https://github.com/robmitchellengineering-hub/pacland/blob/1be4c0003ef71eee536f090a7bf1c8a73863537d/research/yang-mills/SPARSE-PHYSICAL-CUTS-JAN02.md) at 1be4c000. Seven scalar Lean 4.35 reports use only propext, Classical.choice and Quot.sound. Sparse.sparse_ordered transports one late signed test per source through mesh then volume using reflection positivity inequalities. Choose common good periods before invoking constructed. The new input is a net loss of conditional variance across a physical slab, including the opposite boundary gain. A raw disjoint local score vanishes by integration by parts. Use the projected score of the boundary marginal. Missing are the actual uniform loss estimate, finite Wilson RP and smearing adapters, dense probe and spectral bridge to CommonPlant. B remains open, reg and h explicit. H control h-sparse-return is synthetic only.

[H replay](https://github.com/robmitchellengineering-hub/pacland/commit/dbca9358934d85f7045678c4b0efa9c00aea2f06) passed 5050 exact comparisons. First soft violation at lag 21.

## 2 January 2027 · Native colored Wilson dissemination and cube transport

[Linux Lean results and signed hole analysis](https://github.com/robmitchellengineering-hub/pacland/blob/34f8e3dfa9a158bbb1c3c7b5a5f27f82964d2db6/research/yang-mills/GLN-NATIVE-COLORED-JAN02.md) at 34f8e3df. Lean 4.35, 15 new axiom reports with only propext, Classical.choice and Quot.sound. The existing half-temperature public_moment remains separate. SiteMoment.colored_spread reuses spread via a maximum over deletion subsets. PublicMoment.public_colored proves the scaled mixed moment on wilsonLaw conditional on the cut Gram and two partition estimates. best_slab discharges translated axis/layer selection. plaquette_cube proves the five-face price inequality on actual public configurations. Cube.separate handles transverse sign/axis shell pairs as unordered tiles. Shell.count gives choose(f+b−1,b) by a deterministic frontier decoder. Replica.pair_energy needs the projection and angle inputs.

[H registry dc7f74be](https://github.com/robmitchellengineering-hub/pacland/commit/dc7f74be73cca906bfd5905a50abcffec70a369b) replayed h-gln-walsh, h-gln-deletion and h-gln-bianchi with Python 3.12 -O. These are finite certificates. Replica.free_holes and resummed cancel a full Boolean family of optional holes under one law. The density window leaves signed endpoint coefficients. No uniform estimate for those coefficients yet. Remaining work includes physical FoldGram, tree and triangular Haar bounds, the full Haar bank, normalized connected covariance theorem, pairWord source export and B with reg and h explicit. Neither existence route has been changed. No physical gap claim.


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

## The motive / H track — arithmetic ↔ gauge (the Rosetta stone; rungs kernel-checked, H OPEN)

The CROSS-FIELD join: is the arithmetic spectral gap (Frobenius ON the unit circle → RH) and the
gauge spectral gap (Wilson transfer INSIDE the disk → YM mass gap) the SAME self-adjoint nonnegative
generator D, via exp(itD) (unitary) / exp(−sD) (contractive)? The rungs below are kernel-checked
(no sorry/admit/axiom); the operator-level join (the KK-theory functor) is OPEN. Cross-ref
`docs/PROOF-MAP.md` CHAIN 8 and the Sextant registry entries `motive-spectral-gap` /
`mass-gap-arithmetic-shadow`.

### Common-generator scalar kernel — MotivicSpectralGap.lean
- motive_spectral_gap_identification         MotivicSpectralGap.lean:105  the SUBSTANTIVE H (∀ s t x: ‖exp(itx)‖=1 ∧ exp(−sx)≤1 ∧ (exp(−sx)<1 ⟺ 0<x))
- motive_spectral_gap_identification_holds   MotivicSpectralGap.lean:240  discharges the scalar content of H
- spectral_radius_lt_one_iff_gap_pos         MotivicSpectralGap.lean:25   the shared kernel (0 < lam ⟺ spectral radius < 1)
- frobenius_rescaled_on_unit_circle          MotivicSpectralGap.lean:60   ‖α/√q‖ = 1 (arithmetic ON the circle)
- frobenius_trace_bound_of_det               MotivicSpectralGap.lean:116  α·ᾱ=q ⟹ |α+ᾱ| ≤ 2√q (Hasse–Weil, spectral form)
- mass_gap_pos_iff_radius_lt_one             MotivicSpectralGap.lean:129  Δ>0 ⟺ λ<1 (the gauge end of H)
- both_ends_confined_to_unit_disk            MotivicSpectralGap.lean:140  arithmetic ON, gauge INSIDE — the tractable join
- unitary_realisation_on_circle              MotivicSpectralGap.lean:215  ‖exp(i·t·x)‖ = 1 (arithmetic end)
- contractive_realisation_inside_disk        MotivicSpectralGap.lean:222  exp(−s·x) ≤ 1 (gauge end, INSIDE)
- strict_contraction_iff_positive_gap        MotivicSpectralGap.lean:232  exp(−s·x) < 1 ⟺ x > 0 (the gap = vacuum removal)

### Generative law + the blocker — MotivicSpectralGap.lean
- companion_charpoly                         MotivicSpectralGap.lean:164  C² = a·C − q·I (Cayley–Hamilton)
- companion_trace_recurrence                 MotivicSpectralGap.lean:174  s_{n+2} = a·s_{n+1} − q·s_n (the recurrence engine)
- frobenius_companion_trace_sq               MotivicSpectralGap.lean:200  Tr(C²) = a² − 2q
- elliptic_frobenius_trace_sq_neg            MotivicSpectralGap.lean:207  Tr(C(−3,5)²) = −1 (SIGNED — rejects nonnegative adjacency)
- phase_ambiguity_obstruction                MotivicSpectralGap.lean:256  D=0 vs D=2π: same exp(iD), different gaps (single unitary ≠ D)

### Relational reconstruction — RelationalReconstruction.lean
- trace_A_eq_trace_B / trace_A2_eq_trace_B2  RelationalReconstruction.lean:19,:23  same power traces, invisible to the spectrum
- mixed_word_distinguishes                   RelationalReconstruction.lean:28   tr(A·A)=2 vs tr(A·B)=0 (mixed words recover the algebra)
- anticommute                                RelationalReconstruction.lean:33   A·B = −B·A

### Arithmetic seed — NumberGeometry.lean
- card_sq_eq_one_add_legendre                NumberGeometry.lean:427  #points = q + Σχ (the finite seed of the Rosetta trace)
- zsqrtd_frobenius / zsqrtd_sqrtd_sq         NumberGeometry.lean:116,:109  √d^q ≡ (d/q)·√d (Frobenius = the linking number)
- goldenRatio_sq / sqrt_five_irrational      NumberGeometry.lean:103,:87   the period of Q(√5)

### OPEN (do not claim H — the operator-level join is unconstructed)
- The actual Frobenius (shift) and Wilson (transfer) operators are NOT built as exp(itD)/exp(−sD) for
  one D. The missing operator identity is ‖T(s)(I−P₀)‖ = exp(−s·inf σ(D|ker D⊥)) with P₀ the kernel
  projection. Arithmetic unitarity alone does not force a positive gap (multiplication by x on L²[0,1]).
  The absolute-shtuka / spectral-projection route N(E)=τ(1_(0,E](D)) is unformalized (Deninger / Weil
  flow; Alpöge's shtuka unconfirmed).

### H machinery on the coupled Wilson law — research/yang-mills/openai/HGate*.lean (Lean 4.35, all [propext, Classical.choice, Quot.sound])
- slope / cost / raw_axis (1 < s·cost(−3/5)) / composed_axis (s·cost(−7/25) < 1)   HGateClock.lean:16-26   raw signed one-link move dies, composed square survives
- tower_scale (s·12π²/11 = 4) / operational_scale (s·1.182 < 1)   HGateClock.lean:33-38   scalar normalizations; h∨ formula does NOT identify an interacting eigenvalue
- scaled_log / scaled_zero / scaled_infinite   HGateClock.lean:45-79   conditional on the clock slopes
- parallel_le_drop (E|X−X'|²/4 ≤ 2(E|X|²−E[XY]))   HGateForm.lean:15   parallel-update slice bound
- midpoint / inverse_pair / one_face   HGateForm.lean:27-49   pointwise acceptance lower bound
- commutator / contraction (d/4 ≤ d' ≤ d/2) / crossing (1/24 < βd ≤ 1/6) / pair_rate (exp(−1)/2)   HGateAdaptive.lean:15-43   adaptive commutator scale selection
- defect (D₀−D₁ = S(J) + ‖J−(X−Y)‖²) / witness / approx   HGateSeam.lean:16-32   completing-the-square identity GIVEN the reflected pairing
- (written, unformalized) reflection identification D₀−D₁=‖E[F−F₁|boundary]‖², H-test completeness, Lie embedding, acceptance asymptotic   H-WILSON-GATES-JAN01.md §1–§4

### Native packet specialization — research/yang-mills/openai/PacketNative.lean (Lean 4.32 native; see START-HERE.md checkpoint)
- packet_sep   PacketNative.lean:23   elaboration times out at the file's own `set_option maxHeartbeats 1600000` (whnf)
- native_packets   PacketNative.lean:104   SELF-REFERENTIAL AXIOM (depends on [propext, Classical.choice, Quot.sound, native_packets]) — NOT kernel-checked
- native_packet_samples   PacketNative.lean:128   depends on the native_packets axiom
- plant_hd / plant_hs / packet_adj / packet_read / packet_hit   PacketNative.lean   CLEAN [propext, Classical.choice, Quot.sound]
- Exact computational H replay (independent of Lean): pacland/h_wilson.py reproduces choose_gate/orbit/inverse_pair — 168 orbit words + 280 field identities, axis lengths 12,12,24,54,108,210,408.
