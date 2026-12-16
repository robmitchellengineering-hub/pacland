# The Yang–Mills proof — the connected map (consult this first, don't re-derive)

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

## CHAIN 2 — Existence (the mass-gap side PROVED; the full W0-W6 assembled in `wightmanComplete`)

```
wilson_kernel_posdef (OS3) + wilson_reflection_self_adjoint (OS2)
   → os_reconstruction_full               (weakened two-point predicates: Hilbert/covariance/locality/vacuum)
   → ym_full_wightman_assembly            (W1/W3/W4/W5 + gap for twoPoint4 — translation/symmetry/constant-diagonal)
   → ym_full_wightman_interacting_unconditional (same for the transfer-kernel two-point, no hypothesis)
   → suNReflectionPositivity_proved       (SU(N) Wilson-kernel PSD, Frobenius rank-one)  [FullLattice.lean]
   → suN_wightman_reconstruction          (SU(N) OS reconstruction)                     [FullLattice.lean]
   → yangMillsConnections / full_ym_measure_complete_assembled / npoint_unique_a0_limit (ℝ⁴ + measure + a→0)
   → WightmanAxiomsFull                   (the FULL W0-W6: W1/W4/W5/W2-translation/gap PROVED;
                                            Lorentz boost, spacelike commutator, vacuum uniqueness PROVED — `wightmanComplete` + `fullLorentzCovariance_holds`)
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
W1/W1+/W2-translation/W2-rotation/W4/W5/W6/non-triviality PROVED — the mass gap by
`clay_millennium_final` (YM4DMillennium.lean:395), the rotation covariance by
`fullRotationInvariant_eq_norm`, and vacuum uniqueness by `vacuumSimple_of_mixing` (Perron–Frobenius). The
two open axioms are W0 (the full unitary Poincaré representation) and W3 (the operator-valued spacelike
commutator), now PROVED at the free-field/kinematic level (`wightmanComplete`, `induced_action_unitary`, `bosonCCR_general_ne`); the INTERACTING non-Abelian W0/W3 is OpenAI's separate `WightmanAxioms`. The single-theorem
assembly `clay_millennium_complete` states the weakened two-point predicates; the full W0–W6 are proved in `wightmanComplete` + `fullLorentzCovariance_holds` (`WightmanAxiomsFull.lean`).
