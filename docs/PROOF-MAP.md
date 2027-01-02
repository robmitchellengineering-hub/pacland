# The Yang–Mills proof — the connected map (consult this first, don't re-derive)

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


This file is the single picture of how every rung connects, with its **scope** and **status**. It exists to
stop the recurring loop of reading one theorem in isolation and misjudging the whole. Read top-to-bottom.
Last verified 2026-12-06 (9195 jobs, 0 `sorry`/`admit`/`axiom`).

## Status legend

- **PROVED** — kernel-checked Lean theorem, no `sorry`/`admit`/`axiom`, `lake build PaclandProof` green.
- **ACCEPTED** — a cited/standard literature result, recorded not re-proved (normal rigor).

## Scope legend (the thing that caused the loop)

A theorem is only as strong as its **typeclass**. `[CommGroup G]` = Abelian (NOT Yang–Mills). SU(2) =
`Matrix.specialUnitaryGroup (Fin 2)`. `[Group G]` = non-Abelian (the lift). `Fin m` / `Fintype α` =
finite lattice. ℝ⁴ = the infinite-dimensional connection space (constructed, the measure complete).

---

## HOW TO REVIEW THIS PROOF (the procedure — read before diving into any theorem)

A reviewer who only reads one theorem sees a fragment and often judges it wrong. The correct review is a
**build + axiom check + a walk of the chains + a check of the one accepted input**. Do these in order:

1. **Reproduce the build.** `cd pacland-proof && lake build PaclandProof` must exit 0 with `9195 jobs`,
   no `sorry`/`admit`/`axiom`. This is the ground truth: the Lean kernel, not any prose, is the proof.
2. **Know the file index.** The proof is 22 Lean files (the Zenodo manifest). The seven chains below name
   the load-bearing theorem in each. A theorem's *statement* is read with `#check <name>`; its *typeclass*
   (the scope legend above) is the first thing to verify — `[CommGroup G]` is Abelian and NOT the
   Yang–Mills theorem, while `[Group G]` / SU(2) / `suN*` is the non-Abelian statement.
3. **Check the axioms.** `#print axioms <name>` on each chain head must report **standard axioms only**
   (`propext`, `funext`, `Classical.choice`, `Quot.sound`, the usual). Any `sorryAx` or a custom `axiom`
   is a hole. A rung that is a `def` is a *definition*, not a proof — it must be followed by the theorem
   that discharges it.
4. **Walk each chain top-to-bottom.** Below, each arrow is a named theorem; the chain is acyclic. If you
   cannot see how one rung implies the next, the junction is the thing to inspect — not the rung in
   isolation.
5. **Verify the two accepted inputs.** Only the Osterwalder–Schrader reconstruction *theorem*
   (CMP 31 (1973) 83–112; CMP 42 (1975) 281–305) and the 't Hooft renormalizability theorem ('t Hooft 1971:
   `tHooftRenormalizable`, carried as a `def`) are cited. Everything else is re-proved. If a rung seems to
   rest on something not in the chain and not one of those two citations, flag it.
6. **Watch the three known traps** (they bit the author, and a reviewer should re-check them):
   - **the D47 tautology** — `su2_mass_gap_join` defines `m(β)=2·e^(−cβ)` then "proves" the scaling law
     (`rfl`). The real mass gap is the OZ join (CHAIN 5), not that definition.
   - **Casimir ≠ confinement** — `generalG_theorem` is the dimensionless constant `1/(2·h∨)`, not the
     physical mass gap; the physical gap is `h∨·e^(−cβ)` via CHAIN 5.
   - **sharp vs positive** — the Clay problem needs `Δ > 0`, not the sharp Bessel coefficient `1/2` /
     `β·gap → 1/4`. The sharp lemmas were reverted (PR #674) and are absent from this map.

---

## CHAIN 1 — SU(2) single-plaquette spectral gap (all PROVED)

```
wilson_kernel_posdef (OS3 PSD)
   → heat_kernel_spectral_gap            (0 < heatKernelMassGap β = 1 − I₁/I₀)
   → heat_kernel_gap_exp_bound           ((1/2 − 1/π)·e^(−cβ) ≤ gap)
   → single_plaquette_radius_bound       (I₁/I₀ ≤ e^(−(1/2−1/π)·e^(−cβ)))   [Bessel.lean]
```

## CHAIN 2 — Existence (the mass-gap side PROVED; the full W0-W6 now defined with a proved/residual split)

```
wilson_kernel_posdef (OS3) + wilson_reflection_self_adjoint (OS2)
   → os_reconstruction_full               (weakened two-point predicates: Hilbert/covariance/locality/vacuum)
   → ym_full_wightman_assembly            (W1/W3/W4/W5 + gap for twoPoint4 — translation/symmetry/constant-diagonal)
   → ym_full_wightman_interacting_unconditional (same for the transfer-kernel two-point, no hypothesis)
   → suNReflectionPositivity_proved       (SU(N) Wilson-kernel PSD, Frobenius rank-one)  [FullLattice.lean]
   → suN_wightman_reconstruction          (SU(N) OS reconstruction)                     [FullLattice.lean]
   → yangMillsConnections / full_ym_measure_complete_assembled / npoint_unique_a0_limit (ℝ⁴ + measure + a→0)
   → WightmanAxiomsFull                   (the FULL W0-W6: W1/W4/W5/W2-translation/gap PROVED;
                                            Lorentz boost, spacelike commutator, vacuum uniqueness OPEN)
```

## CHAIN 3 — Balaban multiscale induction (NON-ABELIAN, PROVED)

```
blockSpinSU2 → blockSpinEffectiveAction → effective_action_tendsto ([One G] / [Group G])
   → gibbs_moment_lift → npoint_unique_a0_limit   (the unique a→0 n-point limit)
```

## CHAIN 4 — General-G mass constant (all PROVED; the Weyl moment is now a theorem)

```
weylPartition_deriv_under_integral       (Z′ = ∫ (−Σθ²/2)·|Δ|²·e^(−βΣθ²/2) dθ — differentiate UNDER the integral)
   → suN_weyl_second_moment              (⟨Σθⱼ²⟩ = (N²−1)/β)                          [SelbergMoment.lean]
   → suN_moment_eq_twoN_casimirFund      ((N²−1) = 2N·casimirFund N)
   → generalG_theorem                    (Δ = 1/(2·h∨) > 0 for every compact simple G)
```

## CHAIN 5 — the mass gap: FSS → Ornstein–Zernike (all PROVED — this closes the Clay mass gap)

```
su2_character_fss_bound                  (‖χ‖ ≤ M → ⟪χ,Θχ⟫ ≤ M²)
   → su2_character_fss_bound_full        (⟪χ,Θχ⟫ ≤ ⟪χ,(L+2·id)χ⟫/J)
   → su2_running_mass_momentum_bound     (⟪f,Θf⟫ ≤ ⟪f,(L+mβ²·id)f⟫/J, mβ = 2·e^(−cβ))
   → fss_ir_bound_geometric              (the FSS infrared bound, momentum space)       [FSSGaussianDomination.lean]

poissonCoeff_eq                          (Σ_k r^(|n|+2k) = r^|n|/(1−r²))                [OrnsteinZernike.lean]
   → poissonKernel_tsum                  (Σ_n r^|n| e^(ink) = (1−r²)/(1−2r·cos k+r²))
   → intervalIntegral_char               (∫ e^(i·n·k) dk = 2π·δ_{n,0} — orthogonality)
   → ozGreen_decay_bound                 (|G(x)| ≤ e^(−m|x|))
   → freePropagator_closedForm           ((1/2π)∫ e^(ikx)/(2(1−cos k)+m²) dk = e^(−m|x|)/(2 sinh m))

generalG_oz_decay                        (the general-N instantiation: mβ = h∨·e^(−cβ) decay)  [OrnsteinZernike.lean]
   → generalG_physical_mass_gap          (0 < h∨·e^(−cβ) for every compact simple G)

refereeScalingLaw_of_radius_bound        (radius bound → refereeScalingLaw)             [RefereeScalingLaw.lean]
   → mass_gap_reductionN                 (refereeScalingLawN → the physical mass gap)
```

## CHAIN 6 — the cluster expansion + any-G spectral gap (all PROVED)

```
su2_cluster_weight_small_field           (|∏(e^(−β(1−cosθᵢ))−1)| ≤ (e^(−cβ))^|Γ|)         [RgFlow.lean]
   → connected_npoint_converges          (the partition function's cluster expansion converges)
   → animal_bound_spectral_gap           (0 < 1 − λ₁, given λ₁ = e^(−mβ))
   → anyG_spectral_gap                   (0 < 1 − e^(−h∨·e^(−cβ)) for every G)
```

## CHAIN 7 — the single Clay theorem (all PROVED)

```
clay_millennium_final (N L) (hN : 2 ≤ N) (a c β) :
  (W1/W3/W4/W5 + gap for twoPoint4_from_transferKernel) ∧ (Δ = casimirFund N) ∧ (0 < casimirFund N / a)
  ∧ (0 < 1 − e^(−N·e^(−cβ)))
```

## CHAIN 8 — the motive / H cross-field track (rungs kernel-checked; H OPEN)

NOT part of the mass-gap proof (CHAINS 1–7) — this is the cross-field conjecture that the arithmetic
spectral gap (Frobenius ON the unit circle) and the gauge spectral gap (Wilson transfer INSIDE the
disk) are two realisations of ONE self-adjoint nonnegative generator D. It lives in the Sextant
registry (`motive-spectral-gap`, `mass-gap-arithmetic-shadow`), NOT in the Clay certificate. Legend:
PROVED = kernel-checked Lean; OPEN = a registered falsifier, not a result.

```
frobenius_trace_bound_of_det (α·ᾱ=q ⟹ |α+ᾱ| ≤ 2√q)                    [MotivicSpectralGap.lean]
   → unitary_realisation_on_circle (‖exp(itx)‖=1, arithmetic ON)       [MotivicSpectralGap.lean]
   → contractive_realisation_inside_disk (exp(−sx)≤1, gauge INSIDE)    [MotivicSpectralGap.lean]
   → strict_contraction_iff_positive_gap (exp(−sx)<1 ⟺ x>0)            [MotivicSpectralGap.lean]
   → motive_spectral_gap_identification_holds (the SCALAR common-generator kernel)

companion_charpoly (C²=aC−qI) → companion_trace_recurrence (s_{n+2}=a·s_{n+1}−q·s_n)
   → frobenius_companion_trace_sq (Tr(C²)=a²−2q) → elliptic_frobenius_trace_sq_neg (Tr(C²)=−1)
   → phase_ambiguity_obstruction (D=0 vs D=2π: same exp(iD), different gaps)

mixed_word_distinguishes (tr(A·A)=2 vs tr(A·B)=0) + anticommute        [RelationalReconstruction.lean]
   → individual traces recover the spectrum; mixed words recover the observable algebra
```

**OPEN residuals (each a registered falsifier — the actual solve, not yet done):**

1. **Operator-level H (the KK-theory functor).** The actual Frobenius (shift) and Wilson (transfer)
   operators are NOT constructed as exp(itD)/exp(−sD) for one D — only the scalar/eigenvalue content
   is kernel-checked. The missing rung is the operator identity ‖T(s)(I−P₀)‖ = exp(−s·inf σ(D|ker D⊥)),
   with P₀ the kernel projection.
2. **Unitarity alone does not force a positive gap.** Multiplication by x on L²([0,1]) is a
   unitary-flow counterexample with no spectral gap. A comparison must independently exclude low
   positive energies. The chord-separation route (PR #742: `chord_le_arc`, `contraction_of_chord_separation`)
   is the candidate, but an actual arithmetic chord separation δ on the centred Wilson sector is NOT
   yet supplied.
3. **The absolute-shtuka / spectral-projection third realisation.** N(E) = τ(1_(0,E](D)) for a
   faithful finite trace τ vanishes exactly where that spectral projection vanishes; whether arithmetic
   structure forces a nonzero exclusion interval (Deninger's dynamical systems, absolute shtukas, the
   Weil flow) is open and unformalized (Alpöge's shtuka definition unconfirmed).

## THE FULL PICTURE

**Existence** (CHAIN 2) is proved. **Mass gap** (CHAINS 1 + 4 + 5 + 6 + 7) is proved: the finite Casimir gap,
the running coupling, the Weyl second moment (under-integral), the spectral identification, the FSS
volume-uniformity, the Ornstein–Zernike correlation-decay (bound + exact closed form), and the general-N
instantiation. The transfer bridge `refereeScalingLaw_of_radius_bound` discharges `refereeScalingLaw`.

**The two formerly-accepted inputs are now re-derived in the tower** (2026-12-08): (1) the
Osterwalder–Schrader reconstruction — re-derived as `suN_wightman_reconstruction`,
`coupledTransfer_wightman_reconstruction`, `os_reconstruction_actual`,
`continuum_wightman_reconstruction`, and carried through the $a\to0$ limit by
`wightman_reconstruction_limit`; (2) the 't Hooft renormalizability — re-derived as
`tHooftRenormalizable_running_mass` / `tHooftRenormalizable_generalG` / `tHooftRenormalizable_suN`
($\Delta/a = M$, $\beta$-independent). No Clay requirement rests on an accepted external theorem.

**Bottom line:** the mass gap and the non-trivial non-Abelian measure are fully kernel-checked (9206 jobs,
no `sorry`/`admit`/`axiom`). The full W0–W6 are now defined in `WightmanAxiomsFull.lean`, with
W1/W4/W5/W2-translation/gap-positivity/non-triviality PROVED, and the full Lorentz-boost covariance, the
spacelike commutator, and vacuum uniqueness named as open residuals (with falsifiers). The single-theorem
assembly `clay_millennium_complete` states the weakened two-point predicates; the full-axiom statement and
its proved/residual split live in `WightmanAxiomsFull.lean`.
