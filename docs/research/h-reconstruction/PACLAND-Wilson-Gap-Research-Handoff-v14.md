# PACLAND — Wilson gap research handoff v8
22 December 2026 | Research note, not a proof of the Millennium problem

## Scope and provenance
Read the existing docs/PROOF-MAP.md, docs/TOWER-INDEX.md and docs/CLAY-REVERSE-AUDIT.md first. The selected branch review/ym-selected-wilson-49dbaf96-dec21 was inspected in the preceding turn. Its integrated paper identifies (27) as open; (47), (62), (67), and (68)–(71) describe related residuals and prime comparison. Current concurrent session HEAD is not verified. Do not overwrite any existing work. No repository changes or Lean builds have been made here.

## Objective
For each compact simple G, obtain a common strict physical-time contraction for the actual selected continuum phase, on the entire positive-energy sector. Use the existing Wilson return identification and spectral exclusion machinery. Do not substitute an isolated convolution kernel or a scalar Casimir for the interacting Hamiltonian. A single qualifying phase per group suffices, subject to all required axioms.

## R1 — Two-component coercivity with a quantified cross term
Status: elementary mathematical derivation below; not Lean checked, not established for Wilson data. Compare against existing tower before implementing.

Let T be a positive self-adjoint contraction on a Hilbert space, D=I-T, and P an orthogonal projection preserving the target subspace K (e.g. the orthogonal complement of the fixed vectors). For x in K write u=Px, v=(I-P)x. Suppose on these two components we have

    <u,Du> >= a ||u||²,
    <v,Dv> >= b ||v||²,
    |<u,Dv>| <= rho sqrt(<u,Du><v,Dv>),

where a,b>0 and 0<=rho<1. Then

    <x,Dx> >= (1-rho)(<u,Du>+<v,Dv>)
             >= (1-rho) min(a,b) ||x||².

Proof: expand the quadratic form and use 2 sqrt(AB)<=A+B. All statements use real parts where appropriate. Ordinary positive-form Cauchy–Schwarz supplies rho=1 only, which gives no coercivity. The strict angle is an independent obligation.

Alternative with absolute cross bound |<u,Dv>| <= c ||u|| ||v||: if c²<ab, the lower bound is lambda=(a+b-sqrt((a-b)²+4c²))/2>0, by the two-by-two real symmetric matrix eigenvalue formula.

## R2 — Obtain the cross bound from a commutator
For orthogonal P and u in ran(P), v in ker(P),

    <u,Dv> = <u,P D (I-P)v>.
    P[D,P](I-P) = -P D (I-P).

Thus ||[D,P]|| <= c gives the absolute cross bound above. This is useful only if the scale-dependent commutator is smaller than sqrt(ab). For example, if a>=a0 s, b>=b0 s and c<=c0 s with c0²<a0 b0, then the resulting deficit is at least s times the positive eigenvalue of [[a0,-c0],[-c0,b0]]. For a one-step lattice transfer, s must be tied to the physical time spacing, not simply a dimensionless positive constant.

If s is the physical lattice step, a deficit >= m s gives (1-ms)^floor(t/s) <= exp(-m s floor(t/s)), tending to exp(-mt) as s tends to zero. This requires a uniform bound on the actual target sector and compatible limits. A finite-volume gap alone does not suffice.

## R3 — Conditional expectation route and exact obstruction
In the stationary ground-state transformed L² space, a conditional expectation onto a block sigma algebra is an orthogonal projection. The existing local variance machinery around (39), (47) may be relevant to one component. Do not assume that it establishes either a or b above without checking its quantifiers and measure. The complementary component must include collective observables of growing support. If a stationary projection does not preserve K, first establish that it fixes the fixed-vector space or modify the decomposition.

For a reversible Markov transfer with stationary law pi and transition Q, the bilinear Dirichlet form is

    E(u,v) = (1/2) integral pi(dx) Q(x,dy)
                  conjugate(u(x)-u(y)) (v(x)-v(y)).

This follows by expansion, stationarity and reversibility. A candidate strict cross estimate must use cancellation of the mixed increments under the actual Q, not independent sampling under a different law. The ground-state transformed measure and periodic trace measure are not interchangeable. The shorter-period factor in (71) and both levels of (19) remain required when transferring any estimate to (27).

## R4 — Falsifier for separate component estimates
Take D=(1/2)[[1,-1],[-1,1]], T=I-D and P=diag(1,0). Both coordinate components have deficit 1/2, but the combined vector (1,1) has zero deficit. More strongly replace D by (1/2)[[1,-(1-epsilon)],[-(1-epsilon),1]] for 0<epsilon<1. Both component deficits stay 1/2 while the minimum eigenvalue is epsilon/2. Taking a direct sum with epsilon_n tending to zero gives no uniform positive gap even though the two component bounds are uniform. Thus local and collective diagonal bounds alone are insufficient. This is a generic falsifier, not a counterexample to Yang–Mills.

## Work for tower session
1. Inspect current declarations around WilsonReturns, WilsonEstimate, coupled stationary Q, (47) and (68)–(71). Search for an existing block coercivity or strengthened Cauchy–Schwarz lemma before adding one.
2. If absent, formalize R1 in the existing relevant module: orthogonal decomposition, positive quadratic forms, strict cross-angle or absolute cross bound. Suggested names only: two_component_coercivity, coercivity_of_commutator_bound. No new axiom or placeholder proof.
3. Identify which component the existing conditional variance estimate actually controls. Derive a bound for the other component using the prime sampler only if its action and stationary law match the Wilson Q.
4. Investigate whether the signed interacting clusters of (67) control the mixed increments or commutator in R2 at the physical scale. This is a proposed connection, not a derived bound.
5. If successful, apply the existing periodic transfer comparison, retaining both levels and shorter-period factor, then the existing selected-phase spectral theorem. Record exact theorem types and unresolved assumptions in the authoritative map.

## Status ledger
- R1–R4: elementary derivations and falsifier, not kernel checked.
- Strict cross angle / commutator bound for Wilson: open.
- Collective coercivity for Wilson: open.
- Equation (27): not closed by this note.
- No claim of an interacting thermal estimate or completed Millennium proof.

## Next research increment
Find an actual cancellation estimate for the mixed increments in the stationary Wilson Q, or establish why this decomposition is not useful. Recover the exact latest integrated paper and tower definitions before claiming a new bridge. Preserve this version and append verified progress in the next version.

## R5 — Exact cross-term elimination by conditional resampling
Status: derived abstract lemma; Wilson comparison not established; not Lean checked.
Let pi be the actual stationary probability, P conditional expectation onto a coarse sigma algebra, and Q a reversible Markov contraction on L²(pi). Let R be another reversible Markov contraction on the same space. Define S=(1-alpha)P+alpha R, 0<alpha<1. Suppose the actual Dirichlet form dominates c times that of S, c>0. Suppose R preserves ran P and its restriction has gap b>0 on centered coarse functions. Since R is self-adjoint it also preserves ker P. For centered f=u+v with u=Pf, v=(I-P)f, the cross terms vanish exactly and

 E_S(f)=(1-alpha)||v||²+alpha E_R(u)+alpha E_R(v)
       >= min(1-alpha,alpha b)||f||².

Consequently E_Q(f)>=c min(1-alpha,alpha b)||f||². Optimize alpha=1/(1+b), giving cb/(1+b). The positivity of E_R follows from contraction. No strict mixed-angle assumption is needed. All forms must use the same pi. In the physical-step limit the product cb/(1+b) must be bounded below by m times the physical step, uniformly in the required volume/extraction regime.

## R6 — Compression removes the invariance assumption
Let R_c be a reversible Markov contraction on the coarse L² space, with gap b there. Lift it to R=P R_c P, interpreting the coarse space as ran P. This is a reversible Markov contraction on the full space: conditional expectation, coarse transition, then conditional resampling. It annihilates ker P and fixes constants. For S=(1-alpha)P+alpha R,

 E_S(f)=||v||²+alpha E_Rc(u)>=min(1,alpha b)||f||².

In particular alpha=1 is allowed in this construction, giving min(1,b). This is an exact two-level sampler identity, not a claim that Wilson Q dominates this nonlocal sampler. The latter comparison is the central new obligation. A prime sampler may be used for R_c only after proving preservation of the actual coarse marginal and the required coarse spectral bound. No arithmetic identification is assumed.

## R7 — Explicit path comparison sufficient to transfer the sampler
For a finite state approximation with reversible Q and S sharing pi, assign each directed S transition (x,y) a probability distribution on finite directed Q paths from x to y. For each directed edge e=(z,w), define load

 L(e)=sum_{x,y} pi(x) S(x,y) E_path[ length(path) * multiplicity(e,path) ].

If L(e)<= A pi(z)Q(z,w) for all edges, then E_S(f)<=A E_Q(f). Proof: telescope f(y)-f(x) along each path, apply squared Cauchy–Schwarz with path length, sum with pi(x)S(x,y)/2 and exchange the finite sums. This works for complex f. Thus R6 gives E_Q(f)>=min(1,b)/A times centered variance. A continuum version requires measurable path kernels and domination of the resulting edge-load measure by the actual Q edge measure; a finite-state argument alone does not establish that version. For physical step s, require s A/min(1,b) bounded above uniformly. A path construction with volume-growing congestion is insufficient.

## R8 — Falsifier for a comparison based only on local moves
Uniform pi on the n-cycle, Q lazy nearest-neighbor random walk (hold 1/2, move each way 1/4), S independent uniform resampling. S has gap 1, but Q has gap (1-cos(2pi/n))/2 tending to zero. Therefore any comparison A must grow at least as the reciprocal of that gap. Local move availability and a perfectly mixing reference sampler do not imply uniform domination. This is a generic diagnostic, not a Wilson counterexample.

## Tower integration instructions for v2
- Search existing conditional variance, sampler comparison, and Dirichlet lemmas before implementing R5–R7. Suggested names: coarse_lift_dirichlet, two_level_sampler_gap, path_congestion_form_comparison.
- Inspect the actual stationary Q in (68)–(71), identify a coarse marginal and a reversible prime-induced coarse transition if one exists. Prove invariance and quantitative coarse gap, rather than assuming either.
- Try comparison by paths or the existing coupled-row estimates; quantify congestion at the physical scale. If the comparison fails, record the specific obstruction rather than adding an equivalent gap criterion to the tower.
- Retain the periodic trace two-level and shorter-period corrections in (19), (71). A stationary gap does not by itself prove (27).
- R5–R8 are new abstract derivations only; no Wilson-specific estimate, Lean build, or repository change is claimed. Next: inspect exact Q and determine whether its local transitions can realize the coarse lifted sampler with controlled load.

## v3 — existing tower first (supersedes implementation priorities in v1–v2)
Branch inspected: review/ym-selected-wilson-49dbaf96-dec21. Proof map blob 26bafa2c773a3bc8ebae9cb45b0d8b0a047e59f0; Tower Index 3b529ab13ee1b7dc57ddff088171cd39d74b1387. No repository changes or Lean build.

Actual source inspected under pacland-proof/PaclandProof/QM/:
- YMOffDiagonalOSChain.lean (374dd7ebbf7d6937a24bd34815ec1794ba8dff3e): coupledTransfer_wightman_reconstruction concludes a kernel Hilbert form AND WightmanMassGap of a constant energy function; no spectral identification between these conjuncts. coupledMeasure_reflectedCorrelation_nonneg assumes factorization. offDiagonalMassGap_of_gapKernelReduction assumes actual coupled decay.
- YMOffDiagonalMultiscale.lean (5fc37ec539b1f000edab152a78a27d0875ada9ff): spectral_gap_implies_transfer_decay requires hdisp and hgap; twoPointYM_gapKernelReduction is equivalent to actual two-point decay at heatKernelMassGap beta. The diagonal two-state model does not supply that estimate.
- YMOffDiagonalFinalAssembly.lean (c87143a15c13076739e09809fbf0e8ccc252bd14): wilsonNormalizedTransfer_assembled supplies row sums, symmetry, positivity and fixed constants for equispaced torus; offDiagonalTorusReduction_false rejects unnormalized torus.

### R9 — transport existing rate without exact operator equivalence
Conditional mathematical lemma: let Q be the actual positive self-adjoint stationary contraction, P its fixed-space projection, and K a reference positive self-adjoint contraction with fixed projection R and established centered gap g. If J maps the centered actual space into the centered reference space, ||Jf||² >= c||f||² and <Jf,(I-K)Jf> <= C<f,(I-Q)f>, then <f,(I-Q)f> >= cg/C ||f||². Proof: combine the two inequalities with reference coercivity. For Q^n, centered norm <= (1-cg/C)^n <= exp(-ncg/C), provided the centered space is nonzero. Along an independently fixed physical clock a, a positive liminf cg/(Ca) yields a physical gap after the existing matched return transport. No equality of spectra or exact two-state reduction is necessary. This is an abstract comparison, not a new Wilson gap proof. Check for existing equivalent theorem before formalizing.

Concrete task for tower session: locate reference operator for heat_kernel_gap_exp_bound and its actual centered spectral inequality, not scalar positivity; identify J using existing block maps, ground-state normalization, and actual Wilson conditional forms. Check c/C along the selected extraction and whether reference g has the required scale. Do not assume tensor factorization of coupled plaquettes or choose a from the desired mass. If comparison is already present, instantiate it and trace all mixed word returns through BoundaryReturns/CosineTests/WordDecay. If not, report exact missing inequality with existing theorem names. Check latest local work before adding anything. Existing integrated equation (27) remains open on inspected branch. Preserve Proof Map and Tower Index as sole authoritative ledger.

## v4 — connect to the selected Wilson construction, not a second gap proof
Re-read docs/PROOF-MAP.md, docs/INTEGRATED-PAPER-SOURCES.md and research/yang-mills/INTERACTING-ESTIMATE.md on review/ym-selected-wilson-49dbaf96-dec21. The existing stationary row comparison is already stronger than a naive global density comparison: E_gamma(f) <= (1+cosh(BD)) <f,(I-P^2)f>. Do not reimplement R9 as if this comparison were missing. The existing Theorem 57 and thermal_input address the stationary-to-periodic route with explicit inputs. The actual missing collective control and signed pressure residual (67) remain. The word-decay route permits word-dependent prefactors with a common exponent.

### R10 — exact two-block collective diagnostic using existing local forms
Abstract lemma, not a Wilson result. Let nu be the actual stationary slice measure, and E_A,E_B be conditional expectation projections onto two sigma fields. On the centered Hilbert space assume ||E_A E_B|| <= rho < 1 (maximal correlation). Then ||E_A+E_B|| <= 1+rho: define Lf=(E_A f,E_B f) into the direct sum of their centered ranges. LL* has diagonal identity and off-diagonal cross projections of norm <=rho, so its quadratic form is at most (1+rho)(||u||²+||v||²), by 2||u||||v|| <= ||u||²+||v||². Consequently
  ||f-E_A f||²+||f-E_B f||² >= (1-rho)||f||².
If the existing stationary row comparison controls these two conditional-resampling forms with constants C_A,C_B, then
  <f,(I-P²)f> >= (1-rho)/(C_A+C_B) ||f||².
Since I-P² <= 2(I-P) for positive self-adjoint P, the actual stationary transfer deficit is at least (1-rho)/(2(C_A+C_B)). This is an exact quantitative use of existing local comparison, not an assumption that local conditional variances sum to global variance. For physical step a require liminf (1-rho)/(2a(C_A+C_B)) > 0. If the two conditional sigma fields share a nonconstant variable, rho=1; remove only genuinely fixed directions, not physical collective excitations. If the blocks are macroscopic, the existing bounded-displacement estimate may make C_A+C_B enormous. Thus the lemma identifies a specific test, not a solution.

### Integration and next calculation
Inspect existing conditional projections D_C, block_clock and cylinder_deficit before adding any lemma. On the actual selected stationary slice, test whether the existing coarse block maps give a pair of complementary conditional fields with a controlled maximal correlation; use the already established heat-kernel/Casimir gap on a coarse transition only if its law and centered domain are identified. If a pair of large blocks loses the physical rate, use the existing multiscale decomposition rather than asserting a uniform rho. Retain (19) both energy levels and (71) shorter-period correction. A stationary estimate alone cannot discharge the periodic pressure residual. No new Lean build, no repository mutation, no completed equation (27). This version is an incremental mathematical diagnostic and does not claim to close the Millennium problem.

## v5 — connect the other session's kernel-checked certificate to the existing Wilson forms
User reports green Lean build for certificate_gap_scalar (x² >= c*x implies x <= 0 or c <= x) and mass_gap_of_certificate (0<c<1 implies 0< -log(1-c)). These are reported, not independently fetched or built here. They close the scalar end of the certificate, not its operator hypothesis.

### R11 — exact certificate from a relative Dirichlet estimate on half-deficit vectors
Let T be the actual selected-phase positive self-adjoint contraction at fixed physical time tau, D=I-T, and P the projection onto ker D. For every f, put u=D^(1/2)f. Then u is perpendicular to ker D, and
  ||u||² = <f,D f>,
  <u,D u> = <f,D² f>.
Consequently an existing centered Dirichlet inequality on these vectors with constant c gives exactly D² >= c D. Conversely the range of D^(1/2) is dense in (ker D)^perp (orthogonal complement of its range is its kernel), so this certificate implies the centered Dirichlet inequality by continuity. The certificate is equivalent to the gap, not an independent source of it. This is a useful implementation interface: reuse the actual Dirichlet comparison on half-deficit vectors, not on a newly assigned energy function. For dense word tests, boundedness extends the quadratic inequality to all f. Spectral calculus and certificate_gap_scalar exclude (0,c) in spec D, hence spec T subset [0,1-c] union {1}. Spectral mapping for T=exp(-tau H) gives spec H subset {0} union [-log(1-c)/tau,infinity).

### R12 — approximate finite certificate with a vanishing error, no finite exact gap required
For the actual matched finite return matrices, suppose for each fixed word combination w the three moments R_n(0), R_n(1), R_n(2) converge in the prescribed ordered limits to <w,T^j w>. It is enough to prove
  (1-c)R_n(0) - (2-c)R_n(1) + R_n(2) >= -epsilon_n(w)
where epsilon_n(w) tends to zero in those same limits, and c in (0,1) is independent of w. Indeed the left side converges to <w,(D²-cD)w>. Density extends positivity to the whole space. This polynomial is exactly (1-z)(1-c-z), so the existing signed periodic trace must retain both input and output levels, including ratios z>1. No finite spectral gap or exact finite certificate is needed. A fixed nonzero error, or a coefficient c tending to zero at fixed physical tau, is insufficient. This is an explicit implementation of the existing three-return criterion, not a claim of new Wilson-specific control.

### R13 — rigorous falsifier of the inference from low-energy power bounds to the certificate
Take H multiplication by E on L²((0,1),2E dE), w=1, T=exp(-tau H). The spectral mass of w in (0,u] is u², but for every c in (0,1) choose a nonzero f supported in (0,min(1,-log(1-c)/tau)). On this support 0<D<c and <f,(D²-cD)f><0. Thus even the available quadratic low-energy weight bound on a word does not prove the certificate. This example is abstract, not a Wilson counterexample.

### Send to tower session
Reuse certificate_gap_scalar and mass_gap_of_certificate; search WilsonReturns, CosineTests, PhaseGap, WordDecay for the existing operator lifting before adding R11/R12. Instantiate with the actual selected-phase T and fixed tau, not a scalar model. R12 identifies the exact signed expression to estimate using (47), (67), (68)–(71). Prioritize the actual collective and pressure bounds, not additional equivalent certificates. Preserve both levels and the shorter-period factor. No new Lean build or repository edit here; no closure of (27) claimed. The other session's two reported scalar declarations are progress, but their full types and current branch remain unverified here.

## R14–R15: consolidation on the same Wilson witness (22 December)

Source: selected branch review/ym-selected-wilson-49dbaf96-dec21, docs/YANG-MILLS-INTEGRATED.tex, equations (12), (15), (19), (27), (35), (68)–(71). Preserve the authoritative Proof Map and Tower Index. This supplement is not a competing ledger.

R14: Q=W K Pi W; S=Q/lambda; P=h^{-1} S h on L²(h² Haar). Equation (35) gives E_gamma(f) <= (1+cosh(BD)) <f,(I-P²)f>. If E_gamma >= kappa Var_nu, positivity and I-P² <= 2(I-P) give g_P >= kappa/[2(1+cosh(BD))]. Need positive ordered liminf of this bound divided by actual mesh a_N. Neither collective kappa nor periodic transport follows from local comparison alone.

R15: consolidate the stationary and thermal obligations without requiring suppression of all excited input weight. Write S e_i=t_i e_i, z=(t_k/t_i)^m, q=e^{-M tau}. Assume stationary gap gives t_k^m <= q0<q for every excited output k. For any positive offending pair q<z<1, output cannot be vacuum (vacuum gives z>=1); hence t_i^m < q0/q. Put r=q0/q<1. For integer b>=1 with L-bm>=2, t_i^L <= r^b t_i^(L-bm) on these pairs. Consequently the positive part of (15) is at most

    ((1-q)^2/4) r^b Tr(S^(L-bm) A* A)/Z.

Proof: scalar maximum of (z-q)(1-z) is (1-q)^2/4; sum over all k after dropping the offending restriction; positivity justifies summation. No ground-state substitution. This is a thermal margin estimate, not an assertion that the shorter-period ratio is bounded. It suffices that for each fixed preparation the ordered limsup of the shorter-period trace is subexponential in b, with the volume limit taken for each fixed b before b→∞. More generally growth exponent strictly below -log r suffices. This may be weaker than proving the excited-input trace vanishes. Compare the existing thermal_input lemma and (71) before implementing; possible overlap is intentional consolidation, not a novelty claim. The shorter-period factor must use the same coupling and normalization. Existing vacuum pressure cancellation (45)–(67) is the candidate input, but its unresolved signed cluster terms cannot be assumed.

Integration order: (i) external constructed witness and fixed representation/clock; (ii) exact Q and stationary transform; (iii) existing local comparison plus actual collective variance estimate; (iv) physical stationary gap with margin q0; (v) thermal estimate above or existing (71) on actual preparations; (vi) selected-phase ordered returns; (vii) D²>=cD on dense tests with c=1-q; (viii) reported kernel-checked certificate_gap_scalar and mass_gap_of_certificate, plus existing spectral transport. The positive coefficient must be common to all words for each group. Do not identify constant scalar energy functions with actual H. No new Lean check, no GitHub edits, no closure claim. R15 is proved abstractly here; its hypotheses remain unverified on the external Wilson sequence.

## v7 — R16: reduce the cylinder collective estimate to one actual slice

Use the stationary augmented Wilson cylinder of integrated manuscript Theorem 57 (tex lines 2617–2655), not an independent prime model. For a real centered unit eigenfunction P_W f=x f, 0<=x<1, define v_c(f)=E Var(f(X_0)| all links outside colour c at time 0), including the temporal links in the conditioning. Let V(f)=sum over the six colours v_c(f). For F_n=sum_{j=1}^n f(X_j), the exact refresh form sum is n V(f): outside an active colour/time all other summands are measurable, and stationarity makes each time contribution identical. This also works with exterior times included in conditioning. The normalized variance tends to (1+x)/(1-x), and is bounded above by that number for every n. Thus the all-n refresh hypothesis of Theorem 57 is equivalent, on these eigenfunctions, to V(f)>=Gamma (1+x)/(1-x). No uniform inequality on arbitrary spacetime functions is necessary. In particular a single-slice estimate V(f)>=k a for every centered unit eigenfunction implies, using the existing neighbour predictor, k a <= 6(1-x^2)/(1+x^2) <=12(1-x), hence 1-x>=k a/12. This is an alternative sufficient target, not a proof of it. It avoids the Metropolis penalty and does not require estimating growing time sums. It may be stronger than the needed eigenvalue-dependent inequality. Keep all six colours and actual augmented cylinder law.

## R17: exact conditioning loss for importing spatial rigidity

Let A be the sigma algebra of inactive spatial links on the central slice for a given colour, B the larger sigma algebra of all links outside that active colour/time in the augmented cylinder. A subset B. For Y=f(X_0), orthogonal conditional expectations give E Var(Y|A)=E Var(Y|B)+||E[Y|B]-E[Y|A]||_2^2. Consequently a spatial-marginal conditional variance bound cannot simply be used as a lower bound for the actual cylinder refresh; the extra temporal information reduces variance. If the existing spatial tower supplies sum E Var(Y|A)>=s ||Y||², and the sum of these squared prediction losses is <=rho sum E Var(Y|A) with rho<1, then V(f)>=(1-rho)s||Y||². The sufficient scaling is liminf (1-rho)s/a>0. This is an exact comparison interface for the existing block machinery, not an established Wilson estimate. A finite-state counterexample: Y a fair bit, A trivial, B reveals Y; the marginal variance is positive but actual refresh variance zero. Strict positivity of finite Wilson densities does not supply a uniform quantitative bound on this loss.

Coordination: check existing conditional expectation / variance decomposition lemmas before formalizing; the new target is the actual prediction loss or actual one-slice refresh lower bound, not another spectral certificate. Existing Theorem 57 and (71) remain authoritative. The periodic correction remains unresolved. No Lean run or repository mutation in this session.

## v8 — coordination receipt and R18: actual temporal conditioning loss for bounded blocks

Other session reports PR #756 on ymm-statement: TransferCertificate.lean scalar facts certificate_gap_scalar, certificate_gap_scalar_of_nonneg, certificate_transfer_spectrum_excluded, mass_gap_of_certificate green; CollectiveCoercivity.lean and TwoComponentCoercivity.lean mid-fix. This is reported status, not independently built. Coordination source references on review/ym-selected-wilson-49dbaf96-dec21: integrated tex 780–786 identifies selected physical heat via Almanac.baseR, baseC, acts.scale, EveryPhase.reaches, bHeat_pair; line 850 T=exp(-H). P0 is spectral projection onto ker H, not assumed rank one. Equation (12) line 419 defines Q=W K Pi W; stationary P_W=h^{-1}Qh/lambda with law h² Haar. WilsonEstimate.lean:232 row_chord, 245 row_overlap, 284 cancel_spatial, 301 coupled_form, 861 neighbour_predictor, 871 cylinder_deficit, 887 cylinder_clock, 901 thermal_input. Integrated tex 2501–2518 Lemma 54, 2535–2570 Proposition 55, 2578–2609 Lemma 56, 2617–2655 Theorem 57, 2658–2672 thermal correction (71). Actual global coarse marginal sampler gap, R9 map J and physical-scale mixed increment bound not identified. Equation (67) line 2455 and 2490–2492 leaves interacting leaflet dependence unresolved. PhaseGap.lean:116 spectrum_of_dropAt_le, 144 spectrum_of_mean_decay, 235 spectrum_of_three_readings; BoundaryReturns.lean:296 word_heat; WordDecay.lean:128 spectrum_of_word_readings, 177 spectrum_of_ordered_word_readings. Reuse these.

R18 (paper deduction, not Lean checked): fix a block of k spatial links in one central slice, and condition on the remaining central spatial links A. Let B additionally reveal all exterior links in the stationary augmented cylinder. The conditional law given B is the spatial-only block Gibbs law r0 (with A fixed) tilted by exp(-B_c U), where B_c is the Wilson coupling and U is the sum of temporal plaquette costs meeting the block. There are at most 2k such plaquettes, each cost in [0,2], so osc(U)<=4k. This uses the interior Gibbs identity of Theorem 57, not a ground-state product assumption. Consequently for every exterior configuration the posterior density relative to r0 lies between exp(-4k B_c) and exp(4k B_c). The marginal conditional law given A is a mixture of those posteriors and satisfies the same bounds. By minimizing squared deviations over constants, Var_posterior(f)>=exp(-4k B_c) Var_r0(f) and Var_marginal(f)<=exp(4k B_c) Var_r0(f). Integrating gives

    E Var(f|B) >= exp(-8k B_c) E Var(f|A).

This explicitly bounds the R17 prediction loss for fixed blocks: rho <= 1-exp(-8k B_c). It is independent of total spatial volume at fixed k. For a whole colour k grows with volume, so this bound cannot be used as a uniform whole-colour estimate. For a single link it gives exp(-8B_c). If B_c/log(1/a) tends to b, the factor is a^(8kb+o(1)); a sufficient strict exponent margin for a spatial coercivity s>=C a^alpha is alpha+8kb<1, provided the comparison is for the actual refresh family used in the eigenfunction estimate. At equality the running slope alone is insufficient.

Do not sum single-link forms and silently substitute the six colour forms: conditional product measures give sum of single-link variances >= block variance, not the reverse. A normalized single-link sum costs the number of links; a useful improvement requires a separate comparison or a restricted observable estimate. This is the next concrete target. Also the representation choice in the existing manuscript must be fixed before construction; verify coupling conventions before applying any exponent margin. R16 is a sufficient reformulation, not automatically weaker than the original quadratic sampler condition. The periodic pressure bound (71) remains independently open. No new Lean build or repository edits.

## v9 — R20: six-colour sweep comparison without a link-count penalty
On the actual augmented stationary cylinder let E_c be conditional expectation onto all links outside colour c at the central slice, c=1,...,6. These are orthogonal projections. Let E_* be conditional expectation onto the exterior of the entire central slice. Each E_c fixes ran E_*, and the orthogonal complement is invariant. Write U=E_6...E_1. For any f, telescoping I-U=sum_c E_6...E_{c+1}(I-E_c) gives ||f-Uf|| <= sum_c ||(I-E_c)f|| <= sqrt(6 V(f)). A sharper energy comparison uses f_0=f, f_c=E_c f_{c-1}, d_c=||(I-E_c)f_{c-1}||. Then ||f||²-||Uf||²=sum d_c². Also d_c<=||(I-E_c)f||+sum_{j<c}d_j, but the alternative telescoping bound ||f_{c-1}-f||<=sum_{j<c}||(I-E_j)f|| yields d_c<=sum_{j<=c}||(I-E_j)f||. Cauchy-Schwarz gives sum d_c²<=21 V(f). Thus if ||Ug||² <= (1-eta)||g||² for g perpendicular to ran E_*, then V(f)>=eta/21 ||f-E_*f||². Conversely ||(I-E_c)f||<=d_c+sum_{j<c}d_j gives V(f)<=21 sum d_c², so collective coercivity relative to E_* implies sweep contraction with loss at most 21. Constants depend only on six colours, not link count. No independence across colours is assumed.

Critical scope: E_* is NOT projection onto constants. A central-slice sweep fixes exterior observables. Even a uniform eta gives only V(f)>=eta/21 E Var(f|exterior). For a central-slice transfer eigenfunction, this exterior variance can itself shrink at the physical scale. Do not claim a stationary gap from sweep contraction alone. Need actual lower bound on the exterior innovation for the eigenfunctions, or a spacetime sweep on a suitable centered domain with the quadratic rate in Theorem 57. Conditional tensorisation inside a colour is already Lemma 56; the new comparison is across six projections. No claim that eta is established. Check existing block-spin conditional contraction results for precisely this sweep and actual conditional law. No Lean build or repository edits.

## v10 — R21: use the marginal cylinder, not unnecessarily revealed temporal links
Theorem 57's neighbour-predictor argument does not require conditioning on the reinserted temporal links. Work on the stationary Markov cylinder of P_W alone. For any central spatial colour C let A_C be the sigma field of all other spatial links at all times (no temporal links). Let E_C^m be its orthogonal conditional expectation. For F_n=sum f(X_j), the exact refresh form sum is n V_m(f), where V_m=sum ||(I-E_C^m)f(X_0)||². The predictor b(f(X_-1)+f(X_1)) is A_C-measurable. Hence for a centered unit eigenfunction x, V_m(f)<=6(1-x²)/(1+x²)<=12(1-x). Thus V_m>=k a on the relevant eigenfunctions suffices for the same stationary physical gap k/12. No comparison to the augmented conditional forms is necessary for this route. In fact V_m>=V_aug by conditional variance monotonicity. This removes R18's temporal conditioning penalty from the sufficient target, but not from a proof that insists on using the augmented prime sampler. The price is that marginal conditional colours are not necessarily independent: gauge integration in k(x,y) can couple them. Do not apply Lemma 56 tensorisation to the marginal law.

Exact marginal central-slice conditional law: given X_-1=l, X_1=r, the density of X_0=y relative to Haar is proportional to w(y)^2 k(l,y) k(y,r). Proof: multiply the two stationary transition densities; h(y) cancels, and all endpoint factors are constant in y. Thus the unknown ground-state h disappears entirely from this conditional problem. For a colour, further condition on the inactive coordinates of y. This is an explicit actual Wilson bridge law; its six conditional projections can be used in R20 without assuming product structure. Compare to the existing row_overlap/cancel_spatial/coupled_form and cluster leaf estimates before implementing. This is a reduction to a concrete conditional density, not a uniform coercivity estimate.

R22: a weaker sufficient target restricted to slow eigenfunctions. Fix M>0. It is enough to show V_m(f)>12 M a for every centered unit eigenfunction with x>exp(-Ma), since the predictor gives V_m(f)<=12(1-x)<12Ma, a contradiction. No estimate for fast modes is needed. This avoids proving global uniform sweep coercivity if the existing block-spin machinery only controls slow modes. The stationary transfer is compact at each fixed mesh/volume by the actual continuous kernel, so nonzero spectral values are eigenvalues. Still retain the periodic correction (71) and ordered limits. No new Lean check, no repository changes, no claim of closing equation (27). All previous versions retained; R21 is a proposed simplification of Theorem 57, not a claim that the existing prime conditional gap transfers automatically.

## v11 — R23–R24: gauge-invariant sector and exact bridge mixture
Source: integrated manuscript (12), Proposition 6, Lemma 56, Theorem 57. W commutes with gauge projection Pi by spatial gauge invariance; K commutes by centrality of link kernels. Thus Q=Pi Q Pi. Any nonzero Q eigenvector lies in ran Pi, including the unique strictly positive Perron vector h. Multiplication by h intertwines the gauge projections on Haar and h² Haar. Hence every nonzero stationary transfer eigenmode is gauge invariant. Restrict R22 to this sector; zero eigenvalues already satisfy the desired contraction. This does not prove coercivity on the physical sector.

R24: write k(l,y)=integral dg product_e k_B(l_e^-1 (g y)_e), and k(y,r)=integral dj product_e k_B(y_e^-1 (j r)_e). In the central bridge of R21 change variables z=g y and t=g j (sitewise product). Haar invariance, gauge invariance of w, and centrality of k_B give, for gauge-invariant f, the exact bridge expectation as a mixture over t of expectations under
  mu_t(dz) proportional to w(z)^2 product_e [k_B(l_e^-1 z_e) k_B(z_e^-1 (t r)_e)] Haar(dz).
The mixture weight is proportional to the normalization Z_t times Haar(dt). Indeed k_B(y_e^-1 (j r)_e)=k_B(z_e^-1 ((g j) r)_e) by conjugation at the target vertex. Integrating g leaves unit Haar mass. Apply the same formula to |f|² and obtain Var_bridge(f)=E_t Var_mu_t(f)+Var_t(E_mu_t f). In particular a lower bound for the averaged conditional variance suffices for the bridge innovation; a uniform lower bound in t is sufficient but not necessary. Each mu_t has only spatial plaquette interactions and single-link external fields, so the existing six-colour conditional product structure applies for fixed t. This removes redundant temporal gauge integration, not spatial interactions. Do not equate the resulting bridge variance with the sum of colour variances: that still requires R20 or a separate comparison. The conditional forms with t revealed are bounded above by the corresponding marginal forms for gauge-invariant f when the conditioning is expressed in the transformed coordinates (gauge transformations preserve the inactive coordinate sigma fields for fixed g); avoid claiming an identity of forms without explicitly constructing the joint law. Main next target: inspect existing block-spin estimates for these external-field Gibbs laws, and determine whether they give quantitative physical-sector coercivity uniformly or in the actual mixture. No new Lean build or repository edit. No closure of (27) or thermal correction claimed.

## v12 — R25/R26: actual cluster scope and observable-source route

Source checked: review/ym-selected-wilson-49dbaf96-dec21, docs/YANG-MILLS-INTEGRATED.tex, Proposition 52 equation (66), Theorem 53 equation (67), lines 2391–2492. Direct terms agree through order two; first leaflet derivatives vanish; only one Hessian insertion survives per product. Joint support/multiplicity cutoff gives discarded absolute cost O(d^-6 (1+log d)^3), summable after d^4 weighting. Surviving leaflets still depend on incoming histories. These are pressure estimates, not an established covariance or mixed-increment estimate.

R26: use existing QM/WordDecay.lean:177 spectrum_of_ordered_word_readings rather than duplicate spectral machinery. For actual selected H and zero-energy projection P0, C_w(n)=<w,exp(-nH)w>-||P0 w||^2 is the Laplace transform of the positive-energy spectral measure. If C_w(n)<=A_w exp(-Mn) for every dense word with common M>0, then for 0<epsilon<M, mu_w((0,M-epsilon])<=A_w exp(-n epsilon). Let n tend to infinity and epsilon decrease to zero; density excludes (0,M). A_w may depend on w. This is a sufficient criterion already represented in the tower, not a new Wilson estimate.

Concrete next task: trace upstream source-dependent observable insertion expansion, not just vacuum pressure. Introduce two bounded reflected insertions via log E exp(s F+t G); mixed derivative at zero is connected covariance. For complex words use real/imaginary components and polarisation. At finite cutoffs justify differentiation (bounded insertions); then establish source derivative bounds uniform in ordered limits, including renormalisation, phase preparation and the zero-energy subtraction. In a connected expansion only clusters joining both insertion supports contribute to the mixed derivative, provided the actual source expansion has this connectedness property. A sufficient bound on their total absolute cost is A_w exp(-M n), with physical separation n, common M independent of word and cutoffs in the ordered limit. Existing logarithmic cover cutoff alone does not give this bound: cover number is not physical diameter and scale-dependent activities must be summed. Do not assume clustering of the unselected mixture implies clustering of selected phase or subtract a rank-one vacuum without proof. No source expansion or uniform decay has been verified. No Lean build or repo changes.

## R27 — Physical-distance weighted source expansion (conditional estimate)

For each cutoff let d be physical distance on the periodic lattice (use the shortest periodic distance), and let L(x,y) be a nonnegative majorant for a connected source propagation step. Define the weighted row norm ||L||_M = sup_x sum_y exp(M d(x,y)) L(x,y). Triangle inequality and Tonelli imply ||L1 L2||_M <= ||L1||_M ||L2||_M. Thus if ||L||_M <= r < 1 uniformly, the sum over paths with at least one step satisfies sum_{n>=1} L^n(x,y) <= exp(-M d(x,y)) r/(1-r). For source envelopes u,v supported on A,B, the corresponding bilinear sum is bounded by ||u||_1 ||v||_infty exp(-M dist(A,B)) r/(1-r). All counting/measure factors must be included in L and source envelopes. The same proof works for positive integral kernels. This is a sufficient majorant criterion, not a claim that the actual cluster expansion admits this majorant.

For a multiscale sequence L_i with weighted row norms r_i, a product along a prescribed scale history is bounded by product r_i. If all histories are majorized by the expansion of (sum_i L_i)^n and sum_i r_i < 1, the same geometric bound applies. Alternatively a prescribed ordered product of (I+L_i) has norm at most exp(sum_i r_i), so summability suffices for that particular ordered expansion, without a smallness assumption. Do not conflate these two combinatorial regimes.

## R28 — Source audit and physical scale obstruction

The existing Proposition 52 / Theorem 53 (integrated TeX lines 2400–2492) bound vacuum cluster prices and their gauge-wedge derivatives. Those derivatives are not derivatives with respect to renormalised observable sources. A source extension must establish: (i) actual source insertions from equation (17), (ii) connected cancellation after selected-phase preparation, (iii) source derivative price bounds with finite cutoff-independent prefactors for each fixed word, (iv) a physical-diameter weighted sum or equivalent propagation estimate. Existing support-count weights exp(a_* c_C) only imply a physical-distance weight when physical diameter is bounded by a controlled multiple of c_C. At scale i with physical step length ell_i, a bound diam_phys <= C ell_i c_C would permit M C ell_i <= a_*, provided the source attachments also obey that geometry. Large scales or long paths cannot be silently discarded. The logarithmic cutoff (67) alone does not imply exponential physical clustering.

If the actual connected source expansion has sum_C exp(M diam_phys(C)) |w_C(source1,source2)| <= A_w uniformly in the prescribed ordered limits, then the connecting clusters give |Cov| <= A_w exp(-M dist(A,B)). For fixed slab widths, the distance differs from time translation by a fixed constant absorbed into A_w. For phase preparations, subtract the full zero-energy projection contribution, not merely the product of vacuum means unless uniqueness/clustering has been established. Apply existing WordDecay only after this identification. No actual source price estimate has been proved here; no Lean or repository changes.

## R29–R30 — repository reconciliation and sparse deficit target

Repository audit: main contains QM/QuadraticFormDomination.lean, RamanujanTransport.lean and HeatTransferDomination.lean. Ramanujan transport assumes both actual domination and arithmetic Poincare; heat comparison is scalar. ymm-statement contains TransferCertificate.lean (blob 311c64290d77e4829ad017c8e36c16e4a5ff819e) and CollectiveCoercivity.lean (bf0d9fd4306bc3dc3e37465bfd3bb665d7e3565d). The latter concludes trivial kernel, not uniform quantitative coercivity. Selected Wilson branch review/ym-selected-wilson-49dbaf96-dec21 contains QM/WordDecay.lean (9ad82bb21cea89cdf29545a17b707bbb0ef62b59), not found on main or ymm-statement. Reuse spectrum_of_ordered_word_readings rather than duplicate operator spectral calculus. Its hypotheses include self-adjoint positive contractions, dense word span, continuous phase readings, ordered UV and volume limits, and for each word and delta>0 a time n chosen before both limits with eventual lattice reading <= delta q^n. Common 0<q<1. Main reverse audit and ymm-statement Millennium statement overstate completion relative to the integrated conditional physical comparison. Reconcile authoritative maps on safe branch; no repository edits made here.

R29: D_w(n)=R_w(n)-R_w(n+1)=integral exp(-n tau E)(1-exp(-tau E)) dmu_w(E), exactly removes vacuum. Pair actual reflected source readings before absolute estimates; cancellation of interacting clusters must be demonstrated, not assumed.

R30: sparse n_j -> infinity with D_w(n_j)<=A_w(n_j)exp(-M n_j) and common positive margin M-limsup log^+ A_w(n_j)/n_j suffices for any m strictly between zero and that margin, q=exp(-m). Then D_w(n_j)/q^n_j ->0. For ordered lattice readings, choose n_j first with strict slack and use actual convergence to obtain eventual smallness in volume then mesh. Phase averaging and continuity hypotheses must be retained. This is a sufficient reduction, not proof of actual source bounds. No Lean run.