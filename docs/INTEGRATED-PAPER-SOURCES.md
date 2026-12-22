# The quietest excitation

[Integrated paper](YANG-MILLS-INTEGRATED.pdf) · [LaTeX](YANG-MILLS-INTEGRATED.tex) · [Proof map](PROOF-MAP.md) · [Recovery](../research/yang-mills/RECOVERY.md)

The main theorem is a conditional equivalence. Equations (17)–(21) use the same physical phase as the construction. Equation (27) is the unproved numerical inequality on the family of interacting periodic traces. Equation (29) is an unconditional estimate for those finite measures. Its rate is weaker than (30).

## Evidence by transition

Read the [upstream submission](https://github.com/yang-mills-group/YM/tree/319ecd5274241200b27bb5b143a59133fd670ea6/submissions/openai-20261028/submission/YM) at 319ecd52. Below, upstream paths are relative to its YM directory. The external project and the local PACLAND project use different versions of Lean. The connection between them is a mathematical argument.

| Paper | Exact input and use |
|---|---|
| 2–4 | Nonperturbative/Headlines and HeadlineSpec, Spec/Closed. Fix C, the refined extraction f, continuum table, Final F and Almanac. Select the actor using baseR. TraceExtension/Centered and WilsonTrace give theta and pinned. The selected centered field has its own vacuum subtraction. |
| 5–12 | The previous manuscript supplies the clock comparison, coupled form and finite trace. See the earlier guide below for the Lean and paper split. Use one count per positive face in Wilson/Law. Lattice/Scale gives the period and reciprocal mesh. |
| 13 | Hilbert/Kolmogorov.Gram.dense, OS/Schwinger, OS/Flow.Semigroup, OS/Dynamics.Chamber.atBirth, OS/Slabs.Spread.reads and Ground/Lean.going. The proof of density in the stated fixed slab uses separate heat analyticity. |
| 14–15 | Source/Construction.localO, continuousO and rotated, Extraction/LatticeFamily.seen, Banks.stem and Pairs.at_cut, Cells/Polar.form, Euclid/Pairing.withOther and at_integral, Extraction/Orders.limits, Extraction/Limits.Ordered.reads and the ordered field of F.room. Formula (19) integrates temporal links with the insertion present. Avoid substituting the smaller generic patch in (18). |
| 16–17 | OS/Slabs.blank, concatenate and adjoints. Phase/Mixture.slot, Resolution.receives, Out.weak, support, onto and ground, and Selection.Certificate.chosen. Use EveryPhase/Pack.Almanac, Fields/Spectrum.Intervenes.scale, EveryPhase/Projection.reaches and bHeat_pair. The outside projections in (20) condition the complete return. No phasewise domination assumption under an interchange of integrals is needed. |
| 18–20 | [WilsonReturns](../pacland-proof/PaclandProof/QM/WilsonReturns.lean) proves the paired scalar formula, the two moment inequalities, the ordered limits and the exact conditional cutoff equivalence. For (21) specialise to a one-point phase index after conditioning. WordDecay supplies the last spectral implication through PhaseGap. |
| 21 | [CheckWilsonInputs](../pacland-proof/CheckWilsonInputs.lean) inspects ten historical declarations. The positive physical ratio in tHooftRenormalizable is a hypothesis. It would be circular to supply it using the desired mass. See also EveryPhase/Light.light_bound. |
| 22–23 | WilsonReturns.response_bounds and bands_of_response prove the two-sided coefficient estimates and sufficiency of a small reading. The clipping argument and identification of the power series radius are on paper. |
| 24–26 | [WilsonEstimate.lean](../pacland-proof/PaclandProof/QM/WilsonEstimate.lean) proves response_wide and response_inverse_square with explicit moment assumptions. EveryPhase/Polynomials.finite, Light.light_bound, Decay.inverse_square and the selected actor enter Lemma 18 and Theorem 19 on paper. For the compact cutoff argument use the doubled word moments of the Wightman theory. |
| 27–28 | row_chord, row_overlap, cancel_spatial and coupled_form are checked for real functions. Split real and imaginary parts on paper. The operator form uses reversibility under h² times Haar and the predictor Pf. This avoids a whole-slice minimum at bounded BD. |
| 29 | (36) and (37) are on paper. The extra input-level term is kept, even for a non-self-adjoint insertion. A sublinear logarithmic ratio for a selected component has not been proved. |
| 30–31 | PublicTheory.GaugeGroup, HierarchyBridge.regular, YM/Gauge/Colors.casimir and slopeConstant, RG/History.Selected.running, Source/Construction.Makes.wilson, Lattice/Scale.scale. The trace calculation and spectral projections are on paper. block_slope and block_clock check the scalar inequalities. Select one representation before using constructed. The fixed-block estimate gives no global bound on the collective variance. |
| 32–34 | EveryPhase/Light.fee, annulus and dyadic, Next/BOUNDARY/Core.Attachment.smears, EveryPhase/Hot.vector_cooled, Frequency.chilled, Shift/Sol.lifts, Distribution/Tests.hat_eq, Spectral/Frequencies.Orbit.Spectrum, Work/C23.shot_control, EveryPhase/Surjective.ordered_covered. Lemma 25 through Theorem 28 are mathematical deductions. Strictly increasing heights give exponential damping in every suffix momentum. Sharp band endpoints use an upper bound on a closed interval. |
| 35 | `QM.WilsonReturns.band_wide`, `ordered_band_heat` and `ordered_band_quadratic` prove (43) and (44) directly from the three moments and the heat assumption. The factor exp(2) is a loss relative to the projection estimate in (42). |
| 36 | The transfer of (12) with all scalar factors restored applies along each rectangular axis. Monotonicity of eigenvalue sequence norms proves (45) at one fixed coupling. |
| 37–38 | Source/Insertion.initial and cylinder, Work/D01.terminal_ball, RG/History.Calendar.threshold and Extra/WILSON_STARTUP/SourceInk.whole_scaled control the actual local insertions. Use (35) and the empty steps in (17) for (47). The finite matrix tests check the trace calculation only. |
| 39 | RG/History.partition_eq, FullVolume/Scalar.strips and saved, Vac/Shelter.Rep.exponent_hi, SectorNext/VACUUM_NORMALIZATION/Covered.gas_le_one. UVExtension/Upland/Summit.winding and Upland/Plinth specify the scope of fixed-level limits. The scalar in (48) is excluded there. No rate on the corrected difference is inferred. |
| 40 | FullVolume/Cross.Run.tuning, FullVolume/Rods.Chosen.receipts, still and enroll, Shoot/Criteria.Curve.mono and Issues, RG/History.Running and Fits. Apply descent_same_coupling after reindexing h as zero. Its predicate records the entire admissible prefix with the singleton curve. No tuning assertion at the auxiliary endpoint. |
| 41 | RG/Block.penaltyWeight, chosen, density_total, Gauge/MatrixGroup.price_range, SectorNext/VACUUM_NORMALIZATION/Stripped.flat_density. Apply flat_kernel_error with v equal to the extensive scalar and a equal to 8κβV. |
| 42 | Under PhysicalNext/RG_NEXT_COMPLETE_REPEATABLE_NONLINEAR_STEP use Graces/Eagles, Mallow/Pediment.core, moves and owns, Rain/Glazing.stanzaFee, Roof/Moment.payment, Opera.Guide and Song/Embassy.token. Together with Tree/{Pines,Cut}, Next/FLUCTUATIONS/Sector.prefactor and AnalyticNext/CONNECTED_ACTIVITY_JETS_E6/{Fact,Steam,Peak} these give (51). UVNext/COUPLING_RESET/Advance.predictor fixes the common increment. |
| 43 | vacuum_step gives the volume factor. reset_summation and payment_prefix apply to the exact divided difference of the explicit payment. The derivative estimate uses the incoming band and price_range. |
| 44 | AnalyticBridge/VERIFIED_RESET_STEP/{Trays,Quotes,Opening,Tables,Isotropy,Projection,Evaluation}, Push/ABSOLUTE_SUMS/Footprint.Anchored and Trace/Physicalv2/Germ.wrap_lower_nat. Use large_support for both anchored series. The termwise projection cap is projection_diag. |
| 45 | weighted_reset_tail applies with D=d_h and multipliers 1 and C_*. relative_large_support and vacuum_truncate cover the full-depth scalar version with a common correction. Theorem 39 combines the estimates on paper. Neither UVExtension/Camp/Pear.artistry nor Meadow/Tableau.replay establishes the residual bound under these hypotheses. |
| 46 | In the repeatable step, match the two uses of Rain/Innings.topped for one Rain/Room.Zeal. Mallow/Pediment.faces gives the template. Apply the untrimmed Trio/Card.caged as instantiated in Rain/Risen.worthy. Its forks property comes from Slide/Echo.parses via Meadow/Tableau.replay. Continuity is Rain/Room.attunes with Shingle/Mild.budget. Keep the old outgoing coupling. |
| 47 | Repeat/Roost/Foundry.floor and Pane/Divisors.AsDivisors give the common period. Use Pressure/Seeds.ships and proceeds, Sward/Greenbelt.prism, AnalyticNext/CONNECTED_ACTIVITY_JETS_E6 (E6) files Silhouette.unafraid, Dye, Gram, Rod, Carrier, and PREC/FrameResponse.probe. Lift at flat field, including the orientation action and the adjoint. |
| 48 | E6/Issue.GrantBodies.localP and glides, Depot.Port.empty, Shutter.Torch, Resolvent.Allow and scraps, FieldCount.price0, Shell.atEdge and Progress/STATIONARY_SCENES/Green.Rows. cover_rate checks the last numerical inference in (57). |
| 49 | cover_row_product and cover_diagonal prove the row and fibre inequalities used in (58). The spectral trace expansion, geometry, actual matrix identification and summation over the calendar are on paper. This calculation handles the intensive blank determinant. It does not assert a cross-period bound for interacting field insertions. |
| 50 | Combine (50), (52), (53), (55) and (58). The residual in (59) contains the newly evaluated short flat terms, the original short projections and one reference evaluated at the actual pair of incoming couplings. |
| 51 | Roof/Moment.patrons, Beam/Docket.travels and Rain/Glazing.sprint give two equal expressions for the same atlas target. Compare VERIFIED_RESET_STEP/Inputs.atlas and Evaluation.earlyValue, RG/Activities.gas_one and Moves. The exponential identity is flat_reset_balance. |
| 52 | Rain/Risen.twined, E6/IssuePlan.Expense.arrives, Roof/Porch.pan via WorksIn.terms.allot, Rain/Glazing.varnish, Trio/Ninety, Boulevard/Oro.ticket and Boulevard/Dawn.gold. Apply early_flat_tail at the origin. The upstream application and summation in (62) are paper arguments. |
| 53–54 | RG/Masks.flags_spec and Collection.Local.cheap extend the cancellation to a neighbourhood. In VERIFIED_RESET_STEP use Jets.hessian_agrees, hessian_gradient, hessian_diag and hessian_symm, Affine.wedge_field and Projection.projection. The matrix identity is torus_moment. |
| 55 | Trace/Physicalv2/Germ.wrap_lower_nat and Projection.projection_diag control the discrepancy in (65). The inequality for the two summed errors is reset_projection. |
| 56 | Repeat/Song/Embassy, Score, Procession and Octet. Check Rows.Low.home, Next/SCHEDULE/Circuit.walkCuts and RG/PathActions. The short path cancellation uses the entire connected cover. |
| 57 | Repeat/Cadre/Match.Alliance.furrow, Song.reconnects, Cadre/Tassel.arrived, collective and gloryBudget, Push/ABSOLUTE_SUMS/FiniteLog.term, Projection.quad_moves, Jets.flat_critical. The real product derivative is flat_cluster. |
| 58 | E6/Armada.applies at r, Embroidery.markΦ, Hem.costsD, Tint.a_oneB, Brush.bound, Repeat/Boulevard/Blue.lays and Song/Octet.postage. The absolute product comparison is cluster_price. The joint cutoff and the applications to external functions on pages 53–58 are on paper. |
| 59–60 | [PR 740](https://github.com/robmitchellengineering-hub/pacland/pull/740) and the v45 follow-up, sections 25, 30–32 and 56–58. Compare [prime quaternion seed](https://github.com/robmitchellengineering-hub/pacland/pull/750), [transport](https://github.com/robmitchellengineering-hub/pacland/pull/751), [free heat estimate](https://github.com/robmitchellengineering-hub/pacland/pull/752) and [mixed words](https://github.com/robmitchellengineering-hub/pacland/pull/754). Standard inputs are [Woit on SU(2) characters](https://www.math.columbia.edu/~woit/QMbook/qmbook.pdf#page=133) and [Taylor on roots](https://mtaylor.web.unc.edu/wp-content/uploads/sites/16915/2018/04/m273.pdf#page=150). The proposal is continuously conjugated. |
| 61–62 | On the original Wilson law use (12), the ground-state transform and the time-sum calculation in [the research notes](../research/yang-mills/INTERACTING-ESTIMATE.md). The conditional update comparison is on paper. neighbour_predictor, cylinder_deficit and cylinder_clock prove the scalar steps of Theorem 57. |
| 63 | thermal_input proves the summand inequality in (71). The passage to the circle and the counterexample are on paper. The 24 stationary path tests and 15 product spectra are exact finite checks. |
| 64–65 | Spectral meaning, references and scope. The original Clay problem asks for each group separately. No numerical mass or claim about confinement is inferred. |

## Reproduce the checks

Run the following in the review tree with the pinned local Lean toolchain and Mathlib cache.

```bash
python3 research/yang-mills/check_bands.py
python3 research/yang-mills/check_interacting.py
mkdir -p /tmp/pacland-ym-review
tectonic --keep-logs -o /tmp/pacland-ym-review docs/YANG-MILLS-INTEGRATED.tex
cd pacland-proof
lake build PaclandProof.QM.WilsonEstimate PaclandProof.QM.WilsonReturns PaclandProof.QM.StrictScaling PaclandProof.QM.CosineTests PaclandProof.QM.KernelDirichlet
for name in BakryEmeryLSI BakryEmery LogSobolev MassGapDiamond GaussianRigidity FSSGaussianDomination FullLattice ConnectedNPoint
do
  lake build "PaclandProof.QM.$name" || exit 1
done
for check in CheckPaper CheckScaling CheckWordDecay CheckWilsonInputs CheckWilsonReturns CheckWilsonEstimate
do
  lake env lean "$check.lean" || exit 1
done
```

The new [proof checker](../pacland-proof/CheckWilsonReturns.lean) prints 21 public theorem types, axiom lists and selected proof terms. [CheckWilsonEstimate](../pacland-proof/CheckWilsonEstimate.lean) inspects 43 additional declarations. The updated Clay audit covers a selection of 57 across the modules. The finite rational tests exercise both signs of a first difference and repeated and zero levels. The additional checks use 1,501 displacement and product examples, 363 rational reset sequences and 24 covering matrices with an orientation-reversing block. They do not test the continuum conclusion.

---


## Previous guide for One Wilson Weight

[Read the paper](ONE-WILSON-WEIGHT.pdf) · [LaTeX](ONE-WILSON-WEIGHT.tex) · [Technical companion](MILLENNIUM-PAPER.pdf) · [Proof map](PROOF-MAP.md) · [Recovery log](../research/yang-mills/RECOVERY.md)

The question concerns the Hamiltonian of one and the same four-dimensional theory for each compact simple group. The selected-phase criterion in Theorem 2 is exact. Theorem 3 gives a sufficient way to establish it from ordered limits. The strict inequality for the interacting Wilson correlations is open in this review. No assumption that the problem requires one Lean declaration enters this judgement.

## Read these sources in order

1. [Original review protocol](https://github.com/robmitchellengineering-hub/pacland/blob/53f0753d6a7848ffb4e9f5fe20fe5a397ccc7dfb/docs/REVIEW-MAP.md) and [original seven chains](https://github.com/robmitchellengineering-hub/pacland/blob/53f0753d6a7848ffb4e9f5fe20fe5a397ccc7dfb/docs/PROOF-MAP.md). Follow the transfer, reconstruction and limit arguments together. The [Journey](MILLENNIUM-JOURNEY.md) records the two roles of the scale in section 2.6.
2. [Original paper](https://github.com/robmitchellengineering-hub/pacland/blob/53f0753d6a7848ffb4e9f5fe20fe5a397ccc7dfb/docs/MILLENNIUM-PAPER.tex) and [last addendum](https://github.com/robmitchellengineering-hub/pacland/blob/53f0753d6a7848ffb4e9f5fe20fe5a397ccc7dfb/docs/RECONSTRUCTION-SINGLE-THEOREM.md). The archived paper describes the 4.32 transfer port. The addendum singles out a comparison of the origin-localised Gibbs moment with continuum spacetime distributions. This is the source for the proposed common-weight argument.
3. [Assessment](https://github.com/yang-mills-group/YM/blob/319ecd5274241200b27bb5b143a59133fd670ea6/docs/assessment-1.pdf) and [pinned submission](https://github.com/yang-mills-group/YM/tree/319ecd5274241200b27bb5b143a59133fd670ea6/submissions/openai-20261028/submission). PublicWilson defines link variables, mesh, insertions and law. ChallengeSpec fixes the running condition. Construction supplies the witness. HeadlineSpec and Fields/System give the phase, moments and density. The external project is separate from the local Lean check.
4. [Original Zenodo manifest](https://github.com/robmitchellengineering-hub/pacland/blob/53f0753d6a7848ffb4e9f5fe20fe5a397ccc7dfb/scripts/zenodo_upload_millennium.py). It lists the paper as `0-MILLENNIUM-PAPER.pdf`, the Journey as `1-MILLENNIUM-JOURNEY.pdf`, the source, maps and audit. The saved paper excerpts describe the same integration. Live records [25344134](https://zenodo.org/records/25344134) and [24761934](https://zenodo.org/records/24761934) could not be retrieved in this session. These links are provenance leads. No assertion of byte identity, newest release, or independent validation by a deposit is made. No deposit was created or changed.

## What each proof establishes

| Paper | Evidence and scope |
|---|---|
| Page 2, (1) | `QM.normalizedWilsonLaw_eq` compares the two probability laws on common data after setting the normalised-trace coupling to d times the other coupling. The public insertions and prior must be retained. |
| Pages 3–4, (2)–(3) | Ordinary mathematical application of the external reconstruction. `QM.BoundaryReturns.word_heat` proves the common word calculation for supplied pairings. `meets` realises the moments of the specified reconstructed surface. |
| Pages 5–6, (4)–(8) | The selected version follows by functional calculus. The local PhaseGap and CosineTests modules prove conditional results for mean returns, including the real-time translation version. The weights and clocks must still be identified with the actual Wilson data. |
| Page 7, (9)–(10) | [StrictScaling](../pacland-proof/PaclandProof/QM/StrictScaling.lean) re-proves the quarter limit via a polynomial barrier. The existing Bessel bound gives the physical-time inequality for that coefficient. [Details on both scales](STRICT-CONTINUUM-BOUND.md). |
| Page 8, (11) | A proof on paper for a compact connected group. Any positive exponential exponent is admissible at the cost of a group-dependent prefactor. It tensorises for independent links. The prior Lean result `group_transfer_form_gap` gives a different, explicit fixed exponent. |
| Page 9, (12)–(13) | Direct finite-lattice calculation on paper. The site gauge average is integration over temporal links. The spatial action multiplies both sides of the kinetic kernel. The ground-state transform yields a positive finite bound. |
| Page 10, (14) | The coefficient obtained by the global minimum in (13) necessarily loses its strength in physical units. This does not estimate the actual gap from above. |
| Pages 11–12, (15) | Exact periodic trace algebra on paper. The two levels in each term can both be excited. [Numerical regression check](../research/yang-mills/check_periodic.py) uses arbitrary finite positive contractions and complex matrices. It tests the algebra only. |

## A shorter route using longer times

See the [completion plan](../research/yang-mills/COMPLETION-PLAN.md) and [WordDecay.lean](../pacland-proof/PaclandProof/QM/WordDecay.lean). With a common q strictly between zero and one, an arbitrarily small mean drop relative to qⁿ for each individual word suffices when their linear span is dense. This removes the need to estimate every mixed combination separately if later times are allowed. The three-reading test still needs the combinations. The five supplementary declarations in [CheckWordDecay.lean](../pacland-proof/CheckWordDecay.lean) are separate from the earlier audit. The qualifying bound for the actual Wilson fields remains open.

## The earlier route via three readings

For the fixed external extraction take smeared words with disjoint ordered time supports. Construct the finite combinations of renormalised insertions and show that reflection gives precisely the adjoint block used in (15), with the correct normalisations and no contact terms. Identify the three limits using the smeared correlation theorems. If these yield averages, include common shifts and verify density, continuity and full support as on page 6. An unselected average cannot simply be labelled a chosen phase.

For each group, prove a common positive M such that the ordered upper limit of (15) is nonpositive for every such combination, with q equal to exp(−Mτ). A direct proof of (4) on the selected theory also suffices. One test with positive limiting excess would refute this choice of q. It would not rule out all positive M. The use of a dense span prevents an invisible low-energy sector from escaping detection.

## Reproduction

Run from the repository root with Tectonic, Python with NumPy, the pinned Lean toolchain and its Mathlib cache. Check results from the full working copy. The recovery package contains an offline Git base and no preinstalled external dependencies.

```bash
mkdir -p /tmp/pacland-ym-paper
tectonic --keep-logs -o /tmp/pacland-ym-paper docs/ONE-WILSON-WEIGHT.tex
python3 research/yang-mills/check_periodic.py
cd pacland-proof
lake build PaclandProof.QM.StrictScaling PaclandProof.QM.CosineTests PaclandProof.QM.KernelDirichlet
lake env lean CheckScaling.lean
lake env lean CheckPaper.lean
```

The new local check covers twelve declarations, including two Bessel inputs and a zero-vector test for the old torus premise. The original 23 declarations are included in the [expanded audit](CLAY-REVERSE-AUDIT.md). None of these commands imports the external 4.32 project or verifies the application of (7) to its fields. The [review map](REVIEW-MAP.md) gives the other targeted checks.
