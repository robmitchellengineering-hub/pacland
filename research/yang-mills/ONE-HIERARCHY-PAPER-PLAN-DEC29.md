# A single construction for the Yang–Mills paper

29 December 2026 · Decision and proof plan · Reviewed through [9d239fb6](https://github.com/robmitchellengineering-hub/pacland/commit/9d239fb62c5b6b7dcd83e60f371df2c4b32f2f0f)

## Decision

Keep the external construction as the existence input. Build PACLAND's spectral argument inside its public hierarchy. Use PACLAND's native construction work wherever it supplies an estimate on that hierarchy or an independent check. Preserve the existing [integrated manuscript](https://github.com/robmitchellengineering-hub/pacland/blob/a46922f4e12c5f1dd30d227b6fdb65dee105d6a4/docs/YANG-MILLS-INTEGRATED.pdf) as a research record. Draft a shorter proof around a single implication and put the alternatives in appendices.

[PublicGap.lean](openai/PublicGap.lean) implements that implication on the external public types. It is a conditional theorem. Neither the existence proof alone nor this implication supplies the two source hypotheses.

| Route | What still has to be established | Decision |
|---|---|---|
| Finish a native PACLAND existence proof | A four-dimensional interacting limit with one full field algebra, vacuum, covariance, locality, nontriviality, physical translations and a uniform spectral estimate on those translations | Reopen as the main route only if someone produces a native family with that estimate already attached through the limit. Merely finishing the remaining axiom predicates leaves the spectral identification outstanding. |
| Transport a separate gapped operator | A map respecting physical time and all needed states, or a quantitative form comparison on the same measure, with constants surviving the limits | Keep any independently proved comparison as a possible estimate. Full operator isomorphism costs more than this paper requires. |
| Construct and test one hierarchy | Retain the selected actor and calculate a signed physical return from its very own Wilson family. Prove the estimate on those returns. | Primary route. The public endpoint compiles without importing the full construction or porting all of PACLAND. |

## Where the join failed

Read both the [sun-replica review map](../../docs/REVIEW-MAP.md) and the [selected Wilson proof map](https://github.com/robmitchellengineering-hub/pacland/blob/a46922f4e12c5f1dd30d227b6fdb65dee105d6a4/docs/PROOF-MAP.md). Their status labels refer to different statements. Follow the data that the statements actually bind.

| Tower item | What the source establishes and how it can help |
|---|---|
| [OSAxioms](../../pacland-proof/PaclandProof/QM/OSAxioms.lean) and [OSAnalyticContinuation](../../pacland-proof/PaclandProof/QM/OSAnalyticContinuation.lean) | The former's os_reconstruction_full pairs a positive finite kernel with the separate energy n² on ℤ. The latter's os_reconstruction_actual combines kernel inequalities and two-point predicates. Use the positivity arguments where their kernels match. |
| [YMClayComplete](../../pacland-proof/PaclandProof/QM/YMClayComplete.lean), [WightmanAxiomsFull](../../pacland-proof/PaclandProof/QM/WightmanAxiomsFull.lean) | The first uses a constant heatKernelMassGap as energy. The second includes a ThermodynamicHamiltonian with gap_uniform supplied. Later W0, W1 and W3 work includes compatible energies, Minkowski two-point symmetries and example matrix fields. The joint limit of the interacting fields with that Hamiltonian is still needed. |
| [YangMillsMeasure](../../pacland-proof/PaclandProof/QM/YangMillsMeasure.lean), [FullLattice](../../pacland-proof/PaclandProof/QM/FullLattice.lean) | Keep gauge and integration identities. A fixed-action moment limit or a normalized single-plaquette character estimate is insufficient for the collective physical energy spectrum. |
| [AssemblyGap](../../pacland-proof/PaclandProof/QM/AssemblyGap.lean), [ConnectedNPoint](../../pacland-proof/PaclandProof/QM/ConnectedNPoint.lean), [OrnsteinZernike](../../pacland-proof/PaclandProof/QM/OrnsteinZernike.lean) | The two sides of assembly_gap_two_sides are a positive character expression and scalar positivity. The general-G positivity formulas do not constrain the hierarchy's energy projection. Use estimates only after identifying the actual correlations, constants and clock. |
| [Off-diagonal](../../pacland-proof/PaclandProof/QM/YMOffDiagonalMassGap.lean), [final assembly](../../pacland-proof/PaclandProof/QM/YMOffDiagonalFinalAssembly.lean) | transferMatrixReduction includes an energy lower bound and observable domination. offDiagonalTorusReduction_false rules out that particular torus reduction. Avoid reintroducing either conclusion as an assumption hidden behind a name. |
| [H comparison](../../pacland-proof/PaclandProof/QM/HeatCapCheck.lean), [rooted decay](../../pacland-proof/PaclandProof/QM/RootedDecay.lean) | Use the factor-two repair if comparing positive forms on a common space. The rooted bound is useful once the actual aggregate coefficients and graph distance are controlled uniformly. |
| [WordDecay](https://github.com/robmitchellengineering-hub/pacland/blob/a46922f4e12c5f1dd30d227b6fdb65dee105d6a4/pacland-proof/PaclandProof/QM/WordDecay.lean), [WilsonReturns](https://github.com/robmitchellengineering-hub/pacland/blob/a46922f4e12c5f1dd30d227b6fdb65dee105d6a4/pacland-proof/PaclandProof/QM/WilsonReturns.lean) | Preserve the long-time word test and band criterion. PublicGap proves a direct spectral-measure version on the selected theory and uses W1 for density. It avoids an extra assumption identifying a separate transfer matrix. |

## The exact paper endpoint

For each compact simple group in scope, retain a single family C, a strictly increasing volume extraction and a hierarchy T with its properties. Require one M>0 for this choice with

$$
T.\mathrm{theory}.\mathrm{energyMomentum}.\mathrm{projection}\{p:0<p_0<M\}=0.
$$

The definition `Target g` binds T across all conclusions. This corrects a scoping error in the earlier schematic [final statement](FINAL-THEOREM-STATEMENT-DEC28.md). A match to the [Clay statement](https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf) also needs a written check of the group quantifiers and physical axioms. In particular explain faithful representations and global forms for the intended groups. A theorem for the SU(2) test case cannot discharge them.

Take energy in units of one fixed physical time step. On a single smeared field word w let μ_w be the public energy-momentum diagonal measure of the vector obtained by applying w to the vacuum. Write x(p)=exp(−max(0,p₀)). Define

$$
D_w(n)=\int x(p)^n(1-x(p))\,d\mu_w(p).
$$

The clipping makes the integrand bounded. On forward spectral support this is the difference of consecutive heat returns. In the band 0<p₀<M the weight 1−x is strictly positive and xⁿ≥exp(−Mn). Thus D_w(n) ≥ exp(−Mn) times the integral of that fixed weight on the band. One reading below δ exp(−Mn) for every δ>0 forces the weight integral to vanish. Projection positivity kills that word, and W1 cyclicity and density kill the projection. No simple first eigenvalue or spectrum made only of eigenvalues is required.

**Checked in Lean 4.35** — `null_band`, `exclude`, `ordered`, `public_gap` and `assemble`. The ordered lemma uses `T.Properties.wilson` for finite signed lists of separated test functions and derives the mesh and volume limits. The time n is held fixed throughout. The theorem uses nested arbitrarily late indices, allowing a stronger eventual bound or a cofinal one in each successive limit. A single simultaneous diagonal sequence is insufficient.

## Work in this order

### 1. Keep the witness in scope

Use the [external sources at 319ecd52](https://github.com/yang-mills-group/YM/tree/319ecd5274241200b27bb5b143a59133fd670ea6/submissions/openai-20261028/submission). Follow Solution.lean through YangMills.constructed, retaining F, L and Q. HierarchyBridge.lean defines the hierarchy's theory as view F.action, its selected character as F.α.atPoint and its unselected correlations through spectator. EveryPhase/Pack.lean gives L.baseR. PublicView.lean sets projection equal to the actor's momentum.region. Keep the family, order and field labels together. Prove the public conclusion first for this choice. No theorem asserting spectral exclusion on every possible reconstruction is needed.

The seven public and construction files checked against [3456e5e7](https://github.com/yang-mills-group/OpenAI-YM-20261028/tree/3456e5e75cf8d4cd558955a5c7638fba2d68f464) matched in content. The public definitions compiled locally in 4.35. The external development targets 4.32. Replay the upstream verifier separately in its native environment, then check the endpoint there if claiming a fully composed kernel proof. A mathematical paper can cite a verified external result with its exact scope and prove the specialization on paper. Keep those evidence levels separate.

### 2. Construct SourceTest.samples and prove identify

This is the priority for the Mac construction session. Define samples w n j as a finite list of public tokens and separated tests. Signs and complex coefficients belong inside the tests. Fix the sampling prescription from the fields, reflection, translations and selector before estimating the result. Never choose a coefficient from the target return itself.

* Start with a nonzero centered field word. Use the same word and its reflected adjoint for lags n and n+1. Check the empty word gives zero drop. Check a two-letter mixed word and its adjoint, including the order reversal. Keep the physical separation fixed when refining the mesh.
* Use EveryPhase/Projection.reaches and bHeat_pair to identify the spectral integrals on the selected actor. Verify forward support and identify the smeared public field vector via PublicView.vector_eq. Approximate it by positive-time preparations using density. The contraction gives a return error bounded by (‖v‖+‖u‖)‖v−u‖ for one lag and twice this for a difference.
* Use the selector on the **whole reflected pair**, following pages 13–17 of the integrated manuscript and the [source guide](https://github.com/robmitchellengineering-hub/pacland/blob/a46922f4e12c5f1dd30d227b6fdb65dee105d6a4/docs/INTEGRATED-PAPER-SOURCES.md). Convert to separated smeared tests. The public Wilson limit evaluates the unselected mixture. Full support by itself does not turn that average into a selected value. Prove selector localization, support separation and the combined outer preparation limit indexed by j. If the selector requires an extra limit, prove a diagonal choice for fixed w,n after the two inner limits.
* Exit condition — a formula for samples and a proof of `SourceTest.identify` on all required words. If it breaks, return the first missing identity with its quantifiers. A numerically matching plaquette is a control only.

### 3. Prove SourceTest.small on those exact samples

Choose M>0 once for this group and construction. For each w and δ>0 find n before choosing the late preparation j, late volume L and fine mesh k. Bound the real signed sum of the actual normalized smears at k and order(L) by δ exp(−Mn). The bound may be one-sided. Large-field, wraparound, selector and renormalization costs count. At the continuum level a bound C_w exp(−mn) with m>M suffices. A polynomial decay rate or a positive cutoff-dependent lattice gap alone does not.

The other session's normalized inversion work is worth pursuing on this input. Keep endpoint regions active, cancel disconnected factors, and compare the absolute sum by support size after the signed aggregation. Translate the resulting distance into fixed physical units. Test with an enlarged box and weak coupling before investing in general counting. The small-field cutoff in RgFlow must include a proved complement estimate. If absolute values still lose the rate, switch to the signed periodic band test in equation (27) or the [periodic boundary trials](https://github.com/robmitchellengineering-hub/pacland/blob/171864411439722381e0b4ff2bfad1064c70a8e2/research/yang-mills/PERIODIC-SOURCE.md). These are alternative sufficient lines of attack. Do not assume their hypotheses coincide.

H's job is to compare independent readings with the same normalization, detect spectator or phase errors, and find the first word or support on which the estimate fails. Track predictions made before the comparison, a deliberately wrong normalization and unresolved cases. The finite-fibre machinery can separate a declared finite list of rival models. Its output cannot exclude an unobserved continuum of soft modes.

### 4. Assemble the paper and its checks

| Section | What to write now | Completion test |
|---|---|---|
| 1. Statement and scope | State Target and explain the physical group and axioms | Same T binds all conclusions, with group coverage justified |
| 2. Construction | Pin the source release, selected actor, nonfree trace and convergence order | Verification record and correspondence to the cited result |
| 3. Measured return | Derive samples, smearing and selector | identify proved, including the controlled limits |
| 4. Spectral criterion | Use the short weighted-band argument above | PublicGap replay, already checked conditionally |
| 5. Interacting estimate | State the one-sided bound, show all errors and scale factors | small proved without a gap input |
| 6. Conclusion | Apply assemble to that witness | No residual source hypothesis for any group in scope |

Until sections 3 and 5 close, present this as a conditional criterion paper. Put the alternative tower proofs, finite H controls and counterexamples in appendices. Keep the existing manuscript unchanged until its claims and the new theorem agree.

## Normalization correction for the first experiment

At 9d239fb6, su2_transfer_return.py integrates the zero-lag normalization and sets later values to that constant times the proposed eigenvalue to the n. Its ratio must reproduce that input. For the fundamental character with SU(2) Haar and density proportional to exp(2b cos θ), the normalized fundamental convolution eigenvalue is

$$
\frac{\int_0^\pi e^{2b\cos\theta}\cos\theta\sin^2\theta\,d\theta}
{\int_0^\pi e^{2b\cos\theta}\sin^2\theta\,d\theta}
=\frac{I_2(2b)}{I_1(2b)} .
$$

This follows by differentiating the log of the denominator with respect to 2b, using the Bessel recurrence. I₁/I₀ belongs to the flat circle average. In PublicWilson the coefficient B multiplying 1−ReTr(U)/2 is 2b. This control is for an isolated convolution. A heat semigroup, a torus restriction, and the four-dimensional interacting Wilson law require their own treatment. Do not globally replace formulas in the tower.

[Independent control](check_su2_haar_clock.py) computes the first two returns from Haar increments, compares direct quadrature and the character expression, and checks the flat-angle negative control. The [replay record](PUBLIC-GAP-REPLAY.txt) contains results and exact inputs. The numbers are numerical checks, with no claim of a certified quadrature error.
