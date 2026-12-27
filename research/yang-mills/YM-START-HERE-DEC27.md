# Yang–Mills working directive for the next PACLAND session

27 December 2026. Start here, then check for newer heads. The objective is a positive **physical** spectral gap on the very continuum theory constructed for each compact simple group. Keep the symbols for the group, phase, action, cutoff family, physical clock, source insertions and reconstructed Hamiltonian attached to every comparison. A finite SU(N) calculation is a valuable test case. It does not cover every compact simple group.

> **Status 2026-12-27 (later).** The objective of §3 is **assembled in Lean, `0 sorry`**: the full Clay
> statement — existence (Wightman W0–W6 + the measure) **and** the mass gap (Δ = `casimirFund N =
> (N²−1)/(2N) > 0`, the transfer spectral gap, the confinement scale) — is the single theorem
> `QM.clay_millennium_complete` (SU(N)) / `QM.clay_millennium_complete_generalG` (SU(N) + the five
> exceptional groups), assembled across ~15 modules. See
> [`docs/YM-MASS-GAP-PAPER.md`](../../docs/YM-MASS-GAP-PAPER.md) (the paper) and the two entry files
> [`YMClayComplete.lean`](../../pacland-proof/PaclandProof/QM/YMClayComplete.lean) /
> [`YM4DMillennium.lean`](../../pacland-proof/PaclandProof/QM/YM4DMillennium.lean). Remaining scope
> items, stated in the paper §4: SO(n)/Sp(n) are not separately enumerated in `GeneralG.G` (the
> dual-Coxeter formula `m = 1/(2h∨)` extends to them but is not separately instantiated), and the
> strong-coupling transfer bound holds for `|β| < log(15/14)/(4N)`.

## Immediate decision after checking the proposed composition

**Do not make twoPointYMDecayBound the completion criterion.** In the current tower it can hold at every rate for a vanishing open-line expectation. A four-dimensional physical gap requires the vacuum-subtracted dynamics on a dense physical sector. The proposed chain has substantive missing inputs.

| Declaration | Exact obstacle to using it in the proposed chain |
| --- | --- |
| [single_plaquette_radius_bound](../../pacland-proof/PaclandProof/QM/Bessel.lean#L1441-L1454) | Bounds the scalar Bessel ratio I₁(2β)/I₀(2β). Its statement has no N, volume, coupled law or operator comparison. |
| [connected_npoint_converges](../../pacland-proof/PaclandProof/QM/ConnectedNPoint.lean#L39-L54) | Convergence of an exponential of a connected-subset sum on a finite graph. Requires pointwise angular cuts and small activity. No insertion separation or Wilson covariance occurs in the conclusion. |
| [animal_bound_spectral_gap](../../pacland-proof/PaclandProof/QM/ConnectedNPoint.lean#L110-L112) | Takes positive m and λ = exp(−m) as inputs and concludes 0 < 1−λ. Identifying and bounding the physical spectrum is still required. |
| [npoint_unique_a0_limit](../../pacland-proof/PaclandProof/QM/RgFlow.lean#L927-L937) | For a fixed finite-support action on sequences, concludes a moment limit using originLocalize. A Wilson pushforward and physical continuum limit need a separate identification. |
| [balaban_multiscale_of_pieces](../../pacland-proof/PaclandProof/QM/RgFlow.lean#L456-L462) | Takes convergence, mass monotonicity, a base bound and a strictly positive limiting mass as hypotheses. Supplying the last input by assuming survival would be circular. |

### New work already available on this branch

[SunCoupledBridge.lean](../../pacland-proof/PaclandProof/QM/SunCoupledBridge.lean) checks the normalized SU(N) coupled law, product Haar probabilities, all pair moments with the product inside one integral, and the exact split of temporal and spatial plaquette energies. The main declarations are QM.SunCoupled.law_probability, law_pair, law_product and split_density. The module passed Lean 4.35.0 after recompiling the branch copies of FullLattice and YMCoupledTwoPoint against cached dependencies. The printed axioms for law_probability, law_product and split_density are propext, Classical.choice and Quot.sound. No full tower rebuild or Lean proof of the transfer estimate is claimed.

[The control script](check_periodic_source.py) now supports four_d(base,M,1,diagnostics=True). [All 24 diagnostic rows](periodic-residuals.txt) report the trial ratio, exact-trace reference rounded for display, and the three contributions to the difference. The default replay is unchanged. At base 3 and M=14 the trial goes from −0.6213031 to +0.09950778 after four updates, against a reference +0.09950796. Thus δ=0.1 fails for this experiment even with perfect trials. M=18 at the same base gives +0.17569620. These are finite S₃ controls, not SU(N) data or a statement about cofinal cutoffs.

**Next output to commit.** Read [PeriodicSource.lean](../../pacland-proof/PaclandProof/QM/PeriodicSource.lean), especially defect, relative, Witness and spectrum_of_trials. Do not reprove the existing score identity. Instantiate the projected margin and both residual costs on the selected family. If using relative, explicitly convert the resulting adjacent-reading inequality to the aggregate criterion or construct the required Witness. Audit readout, regular, dom and tests separately. Use the same transfer T, physical clock and dense preparation map throughout. Track the remaining quantitative input exactly as described in §3.

## 1. Reconcile before building

Use [main at 78587a3b](https://github.com/robmitchellengineering-hub/pacland/commit/78587a3b5538936df78e90ef7b62ae543cb7f62a) for merged declarations, [periodic source at 17186441](https://github.com/robmitchellengineering-hub/pacland/tree/171864411439722381e0b4ff2bfad1064c70a8e2/research/yang-mills) for the latest selected-family criterion in this review, [selected Wilson at a46922f4](https://github.com/robmitchellengineering-hub/pacland/commit/a46922f4e12c5f1dd30d227b6fdb65dee105d6a4) for the thermal and collective issues and [ymm-statement at a02914eb](https://github.com/robmitchellengineering-hub/pacland/commit/a02914eb3e285bbd2030d7385c92ef2efcb699af) for the symbolic pushforward falsifier. Use the current branch for the [strong-coupling argument](SUN-REPLICA-GAP.md).

Read [the connected review](../../docs/REVIEW-MAP.md), [post-recovery audit](POST-RECOVERY-STATUS-DEC27.md), [all-G reconciliation](ALL-G-RECONCILIATION.md), [periodic-source instructions](PERIODIC-SOURCE.md) and [paper, especially pages 3 and 14–18](../../docs/YM-Periodic-Source.pdf). Check the local branch and unpushed commits too. When application code and comments disagree, print the declaration and its hypotheses. A stale comment in FullLattice near suNTransferQuadratic still describes Haar instances as absent.

For every claim maintain a short row recording branch, SHA, file, exact theorem type, inputs supplied, output consumed and remaining hypothesis. Before calling a result missing, search all fetched refs by identifier and synonyms. Before calling it closed, compile a composition at the concrete parameters and inspect its axioms. Distinguish finite tests, paper arguments, checked implications and fully instantiated results.

## 2. Findings to carry forward

| Source in PaclandProof/QM | What the statement actually supplies | Decision |
| --- | --- | --- |
| [UnitaryGroupCompact](../../pacland-proof/PaclandProof/QM/UnitaryGroupCompact.lean#L43-L99), [YMCoupledTwoPoint](../../pacland-proof/PaclandProof/QM/YMCoupledTwoPoint.lean#L170-L179) | SU(N) compactness, normalized Haar, Haar instance, probability lemma. The same file proves partitionFunction_pos at line 304. | Reuse them. Install the probability lemma locally where necessary. |
| [SuNMassGapGroup](../../pacland-proof/PaclandProof/QM/SuNMassGapGroup.lean#L449-L461) | suN_single_plaquette_mass_gap_pos proves strict positivity of 1 minus one normalized adjoint character average. | This does not bound the full transfer spectrum. |
| [FullLattice, SU(2)](../../pacland-proof/PaclandProof/QM/FullLattice.lean#L938-L956) | gibbs_expectation_eq_heat_kernel_quadratic is an identity on two sphere variables with transferKernel, under integrability. | Require a separate theorem to identify the full linked four-dimensional theory, even at N=2. |
| [FullLattice, SU(N)](../../pacland-proof/PaclandProof/QM/FullLattice.lean#L1750-L1781) | wilsonActionOnLinks_exp_eq_prod and suNGibbsMoment_eq_prod_heat_kernel already put the product of plaquette weights inside a single link integral for arbitrary f,g. | Specialize μ to suNHaar N and normalize by the same Z. No independent-plaquette Fubini. |
| [FullLattice, proposed factorization](../../pacland-proof/PaclandProof/QM/FullLattice.lean#L1818-L1863) | plaquetteProductPiFubini asks for a product of integrals. suN_transfer_spectral_gap pairs a definitional equality with positivity of a single-plaquette scalar. | Do not use either as a coupled operator bound. |
| [YMOffDiagonalMassGap](../../pacland-proof/PaclandProof/QM/YMOffDiagonalMassGap.lean#L149-L159) | transferMatrixReduction asks for existence of a finite comparison kernel and a bound for one observable. | It does not identify the physical transfer on the dense source domain. |
| [YMOffDiagonalMultiscale](../../pacland-proof/PaclandProof/QM/YMOffDiagonalMultiscale.lean#L87-L99), [YMElitzur](../../pacland-proof/PaclandProof/QM/YMElitzur.lean#L226-L248) | twoPointYMDecayBound follows at every rate if elitzurVanishing holds. The observable is an open link trace. The [distance](../../pacland-proof/PaclandProof/QM/YMCoupledTwoPoint.lean#L35-L42) counts unequal coordinates and is at most four. | A vanishing channel cannot measure a gap. Use physical time and a nontrivial family of centered gauge-invariant words. |
| [AnimalsBound](../../pacland-proof/PaclandProof/QM/AnimalsBound.lean#L510-L522), [RgFlow](../../pacland-proof/PaclandProof/QM/RgFlow.lean#L456-L470), [SuNMassGap](../../pacland-proof/PaclandProof/QM/SuNMassGap.lean#L403-L416) | Counting requires activity smallness. balaban_multiscale_of_pieces takes convergence and a positive limit as inputs. balaban_a0_convergence_and_massConstant gives an origin-localized limit and separate positivity of a constant. | Supply actual induced activities and a uniform physical estimate on the selected family. |
| [YMMillenniumAssembly](../../pacland-proof/PaclandProof/QM/YMMillenniumAssembly.lean) | A volumeUniform sequence and a separately quantified finite kernel occur in the conditional assembly. | Exhibit the same reconstructed Hamiltonian in both conclusions. |

## 3. Main task now — a relative estimate on the selected Wilson family

Start with [equation (22)](PERIODIC-SOURCE.md). For each group seek one δ_G in (0,1) working at arbitrarily late admissible horizons in every eventual set of experiments. Use the original periodic weights for the full mixed preparation aggregate, both boundaries, the same phase, the same temporal links and even h = 2s. Updates can depend on the cutoff. The requested bound is

    2 Re⟨2w−t,b⟩ − ‖b‖² − ‖t‖² ≥ 4 δ_G ‖w‖²,     ‖w‖ > 0.

First calculate the two residual costs after alternating first and last interior-slice updates. Keep the full boundary and the original squared half-kernel measure. Normalize every error by ‖w‖². Replay the existing four_d cases and report the lower and upper brackets, including negative cases.

**Concrete reduction.** Write P for orthogonal projection onto boundary functions in that weighted space. Set a = Pw, c = Pt, r = w−a and s = t−c. Boundary-preserving updates leave a and c fixed. For boundary b the exact numerator above equals

    4(‖a‖² − Re⟨a,c⟩) − ‖s‖² − ‖b−(2a−c)‖².

The denominator is 4(‖a‖²+‖r‖²). Thus the target is equivalent to

    ‖s‖² + ‖b−(2a−c)‖² + 4 δ_G ‖r‖²
        ≤ 4((1−δ_G)‖a‖² − Re⟨a,c⟩).

Use this to separate a true failure of the boundary comparison from a poor trial. In particular optimizing b cannot repair a nonpositive projected margin for a nonzero a. A negative trial lower bound alone does not refute a proposed δ. Use the rigorous upper bracket to refute it. Never tune δ independently at each cutoff and report it as uniform.

**First deliverable.** Use the existing defect identity and bound the projected margin and the joint residual cost on the same family. Preserve every mixed preparation and the eventual-set quantifier. Append the exact inequality, assumptions and a replayable sign test to the branch. A uniform estimate on these data is the substantive target. An algebraic restatement alone is insufficient.

## 4. Companion finite-lattice work

1. Reuse Haar and the product inside the link integral. Prove the full normalized probability law and pair-moment identity. Avoid spending a session reconstructing an existing one-plaquette result.
2. Identify the transfer of that law. Add the two spatial half-weights to transferMatrix4D. Prove cyclic integration including source insertions and check normalization by the Perron eigenvalue. Arbitrary row normalization changes the operator.
3. Formalize the replica cancellation for the actual link law. The [paper argument](SUN-REPLICA-GAP.md) gives q = 15(1−exp(−4N|β|)) and a volume-uniform transfer bound for q < 1. Use the finite checker as a regression test. This range does not include a bare β tending to infinity.
4. On actual coarse-grained measures, seek a connected-chain or animal estimate with physical time weights. Verify the induced interactions and source renormalization arise from the true Gibbs pushforward. If the bounded-oscillation test fails, record the failure and return to the relative boundary estimate. Do not substitute a symbolic section for the induced measure.

## 5. Completion checks

* Keep the chosen continuum existence input explicit. Verify fixed-reading convergence, mixing, nontriviality and coverage of a dense physical domain for those same observables. State exactly what relies on an external result.
* Transport the uniform inequality through the selected limit using the physical time scale. Check that any excited-sector bound excludes (0,Δ_G) for the Hamiltonian reconstructed from those correlations. Use a direct sum of modewise minima only where that is the form actually proved.
* Record group scope. The SU(N) route cannot by itself settle arbitrary compact simple groups or central quotients. Where the all-group periodic argument applies, track its own inputs directly.
* End each work session with the commit, test commands, strongest quantified result, first still-unproved inequality and an updated source index. Keep H reconstruction separate unless an explicit theorem maps its data to one of these inequalities.
