# Ordered Wilson returns and the same actor

Integration branch based on PACLAND a46922f4. External source examined at
yang-mills-group/OpenAI-YM-20261028 3456e5e75cf8d4cd558955a5c7638fba2d68f464.
This is a conditional proof with two Lean source modules awaiting compilation.
The previous recovery checks predate these files.

## Which data must survive extraction

Use Construction.lean, YangMills.constructed g hg b hb. Keep C before p.
For that p retain q_ext, S, F, L, Q, M, X together, including ordered,
core, reconstruction, actor axioms and trace exclusions. Fix one physical
tick τ > 0 and write q for the contraction, distinct from q_ext. For the
selected i take A = L.actors i. PublicView.view A uses A.momentum.region
and A.momentum.diagonal directly. This identifies the target measure without
choosing another representation. Retain the selected nontriviality witness.

| Source | What it supplies | Application still required |
|---|---|---|
| PublicWilson.WilsonFamily.Converges | Suitable separated tests, mesh first and then extracted volumes, unselected limit | Express each mixed return at each offset as such tests or controlled limits. Check contact terms at zero. |
| YM/EveryPhase/Barycenter.word_continuity and barycenter | Phase dependence and average of joint fields | Match adjoints, sums, translations and the exact phase measure. Verify compactness and full support on the chosen index space. |
| YM/EveryPhase/Decay.uniform_heat | Continuous diagonal heat reading on its stated words for positive times | Extend to the mixed family, prove density and handle zero time. The inverse-square bound alone cannot give a common exponential rate. |
| YM/EveryPhase/Projection.bHeat_pair | Heat quadratic form as an integral against actor momentum | Match bHeat at nτ to powers of the same T and confirm the energy convention and forward support. |
| PACLAND QM.PhaseGap | Spectral exclusion from mean drops | Supply hT, hs, hd, hC, uv, vol and margin. Only the three-return variant also requires shift. |
| ActorBand.lean | Dense diagonal or rate criterion for zero energy-band projection | Use (view A).energyMomentum and the same v, clock and reading identities. |

## Exact join

For a mixed label w, volume index L, mesh index k and integer offset n,
write x,y,z for R(w,L,k,n+j), j=0,1,2. Retain all cross terms.
The margin (x−2y+z)−(1−q)(x−y) equals q(x−y)−(y−z).
For each fixed w,n and ε>0 require margin ≥ −ε eventually in L and then
eventually in k. This permits a preparation-dependent onset. The rate q
is common. Intersect the three eventual suitability sets. Pass the affine
inequality to the row limits there. Apply PhaseGap with constant mesh rows
only AFTER this passage. The outer limit is the phase average of the
diagonal heat reading. This never uses a joint diagonal limit k=L.

For the three-return theorem at offset zero, prove the two shift equalities
in PhaseGap for one common label u across phases. A formal choice
T_i^(n/2) v_i(w) also needs an admissible shared preparation. For the
offset theorem prove the margin for each n directly. Both are sufficient.

## From the spectrum back to the public projection (paper argument)

Choose 0<q<1 and M=−log(q)/τ. If q=0 enlarge it after spectral exclusion.
For the same actor let μ be the public diagonal measure of v(w) and
t(p)=exp(−τ time(p)). Forward support puts t in [0,1] almost everywhere.
The heat pairing and semigroup law identify the successive drop D_n with
∫ t^n(1−t) dμ. Spectral exclusion for T gives D_n ≤ ‖v(w)‖² q^n by
functional calculus since the fixed space contributes zero.

For any 0<m<M put r=exp(−τm)>q. On B={0<time<m}, t≥r and 1−t>0.
If μ(B)>0 then c=∫_B(1−t)dμ>0 and D_n≥c r^n. This is exactly detect
in projection_zero_of_drop_rates. There is no assumed lower bound on
1−t near the vacuum. Density and the projection identities now give
E(B)=0. One may take m=M/2 for a positive gap, or exhaust (0,M) by
increasing bands. The zero-energy projection is handled separately by
forward support, translation spectral representation and vacuum uniqueness.
This argument avoids identifying a PACLAND Casimir eigenvalue with the
physical energy. Its heat identifications and functional calculus applications
remain paper steps across two toolchains.

## First physical test

Start with a mixed pair and its complex combinations. At q=1/2 and
T=diag(1/4,3/4), the preparations (1,1),(1,−1) each pass with margin 1/8.
Their difference fails with −1/4. This is a synthetic counterexample to
testing a spanning list individually. Test coefficients before extrapolating.
For actual ordered returns, target the signed combination qR0−(1+q)R1+R2
directly in (66)–(67) of the integrated draft. A remainder constant in lag
cancels. If the lag errors are e0,e1,e2, only q(e0−e1)−(e1−e2) matters.
A sufficient one-sided error budget is q|e0−e1|+|e1−e2|→0 in the ordered
limits when the reference margin is nonnegative. This does not establish
that estimate or identify the cluster insertions with the three returns.

## Replay

From pacland-proof run

    lake build PaclandProof.QM.OrderedReturns
    lake env lean CheckOrderedReturns.lean

In a scratch checkout of the external project containing Construction.lean,
copy research/yang-mills/openai/ActorBand.lean beside it, then run

    lake build Construction
    lake env lean ActorBand.lean

Keep the external 4.32 environment separate from PACLAND 4.35.
Run python3 research/yang-mills/check_ordered_returns.py -v from PACLAND.
Four exact rational regression tests passed locally. No Wilson data were
used. Neither Lean build ran in this environment. Do not promote the result
until both replay and the physical hypotheses above are discharged.

## Signed lag comparison: next integration rung (28 December)

For a fixed preparation and common normalization let R_j = A + B_j + e_j,
j=0,1,2. The linear margin L_q annihilates A exactly. If L_q(B)>=0,
then L_q(R)>= -q|e_0-e_1|-|e_1-e_2|. More generally a positive reference
margin can pay the signed error directly. This is an elementary paper
identity, not a Wilson estimate.

For a finite positive periodic ratio measure nu, L_q(R) is the integral
of z^n (1-z)(q-z). Its integrand is nonnegative on [0,q] and [1,infinity),
negative only on (q,1). Thus a sufficient estimate is extinction of
the weighted interior band integral of z^n(1-z)(z-q). No absolute
control of the reverse transitions is needed for this one-sided test.
For fixed n, endpoint strips of width delta inside (q,1) cost at most
delta times the total mass there (since z^n<=1 and each other factor<=1).
A uniform ordered bound on R_0 supplies that mass bound. Consequently
compact interior band extinction plus bounded R_0 suffices. If R_0
is not bounded, this endpoint argument requires a separate estimate.
This is consistent with the earlier ordered band criterion, not a
replacement for its hypotheses.

Do not apply the cancellation to log partition functions as if they
were additive terms of normalized returns. If R_j=N_j/Z with common
positive Z, the margin is L_q(N)/Z; a common multiplicative factor
cancels only if it occurs in both numerator and denominator. If
normalizations differ with lag, a separate ratio estimate is required.

Equations (66)-(67) concern flat scalar and coupling projection
comparisons across periods, not source-inserted lag differences.
Their explicit-path and tail arguments can be reused only after
constructing the source-dependent analogue with the same insertion,
adjoint, normalization and ordered extraction. The stationary
cylinder result (71) does not by itself provide this analogue.
The next concrete task is to locate the source-inserted cluster
expansion in the external construction and match the three lags,
then prove a signed interior-band bound or the margin itself.
Also check the existing WordDecay route: a common exponential rate
on a total family of individual words at arbitrarily late times
can avoid mixed estimates; a single three-reading diagonal test
cannot. No new physical gap or Lean verification is claimed here.

## Prefer the existing word endpoint (28 December, continuation)

Read QM/WordDecay.lean and QM/WilsonReturns.lean at this branch.
The exact existing endpoint is spectrum_of_ordered_word_readings:
for every w and delta>0 choose n before the ordered limits, and require
A(w,L,k,n)<=delta*q^n eventually L then k. A is a DROP, not a return.
Dense linear span suffices. The common q must be strictly between 0 and 1.
No mixed-word inequality or shared shift label is required. The proof
uses shifted_lower, vanish_of_small_readings and decay_on_span.
If the preparation limit is needed use WilsonReturns.triple_limit or
spectrum_iff_ordered_bands, preserving j,p,k order. Do not drop j.

Paper alternative to avoid equal-time contact: for any fixed positive
buffer b, use v_b(w)=exp(-b H)v(w) in the actual actor. Its linear span
is dense if the original span is dense: the bounded self-adjoint
exp(-b H) has zero kernel by the spectral theorem, hence dense range,
and continuity maps the original dense span densely into that range.
For common b across actors, buffered drops are integrals
exp(-2b E) exp(-n tau E)(1-exp(-tau E)) d mu_w(E).
If b is an integer multiple of tau, these are exactly original
positive-lag drops at n+2b/tau. No new operator or vacuum is chosen.
For a lattice ratio measure use z^(2b/tau) d nu for integer b/tau,
so all moments are shifted positive moments and mass is the original
positive-lag return. Require convergence and integrability at those
lags, and verify actual source geometry. This is not an assertion
that the external separated-test theorem already applies to every
word; that must be checked, including the point-preparation limit.

This removes zero-time contact from the target endpoint if the
positive-lag identification is available. It does not remove the
physical exponential estimate. In particular inverse-square bounds
cannot supply the small reading condition: for D_n=(n+1)^(-2),
D_n/q^n has a strictly positive infimum for each 0<q<1.
Prioritize a fixed positive buffer and one-word source-dependent
estimate before pursuing mixed Gram or all-offset inequalities.
No new Lean declaration is needed for the existing endpoint; the
buffer argument and its application are not kernel-checked here.

## External heat interface confirmed (28 December)

Inspected actual YM/EveryPhase/Projection.lean and Decay.lean at
yang-mills-group/YM 319ecd5274241200b27bb5b143a59133fd670ea6,
submissions/openai-20261028/submission/YM.
Projection.reaches gives Surjective (L.J i). Attachment.acts.scale
gives isometry, so J is unitary onto the OS chamber. bHeat is
J.adjoint.comp ((V.flow.E s).comp J). Consequently the semigroup
law and positivity/contraction transport from V.flow.E; verify the
exact OS field names before writing Lean. bHeat_pair holds for every
vector and every nonnegative s, using the actual momentum.diagonal.
cave gives cone support. bHeat_ground and bHeat_limit identify the
FULL zero-energy projection; do not substitute vacuum uniqueness.
Decay.uniform_heat is stated for SumOfWords S at strictly positive
s, without a finite w hypothesis. Thus continuity of buffered drops
follows by subtracting two such pairings and taking real parts.
The buffer uses bHeat itself, no independent H construction.

A second sufficient target is a common exponential rate for the
positive-energy residual of individual finite words, rather than
a drop. residual_pair gives nonnegative residual K_w(s) and
0<=D_n^(b)<=K_w(2b+n*tau). If K_w(s)<=C_w exp(-M s)
uniformly in phase, choose q strictly between exp(-M*tau) and 1
and apply WordDecay. The same argument works for a phase-averaged
bound. The existing inverse_square theorem only assumes finite w
and proves M_w/s^2; it does NOT prove this exponential bound.
An explicit countermodel to improving it by buffering is the
probability density 2E on (0,1): its low-energy mass is u^2 for
0<u<=1, yet every positive energy interval near zero has mass.
The buffered drop is asymptotic to 4*tau/(n*tau+2b)^3
by elementary Laplace integration, and cannot satisfy the common
exponential small-reading condition. This is a spectral example,
not a counterexample to Yang-Mills.

Next source task: trace the actual separated Wilson tests through
PublicWilson and the OS reconstruction to the positive-time
residual or drop; identify the source-inserted estimate that can
improve the low-energy shell bound to extinction. Existing
inverse_square proof can be reused after that improvement but
cannot supply it. No new external Lean compilation performed.

## Public Wilson interface
PublicWilson.lean at yang-mills-group/OpenAI-YM-20261028 3456e5e7 defines finiteMoment with the actual insertion N p tokens, Haar Wilson law and beta N p. Converges gives full mesh convergence for suitable compact separated tests, then volumeOrder convergence to unselected. Preserve mesh^(4*n), coupling and extraction. PublicTheory W1 cyclicVacuum gives density of all Schwartz words, not separated words. Positive buffering does not remove internal coincidences. Prefer a total family of OS chamber preparations, transported via the surjective isometric attachment. Check reflection, token adjoints, time normalization, phase continuity and barycenter, and OS norm density before using the ordered word endpoint. No new physical estimate or Lean verification.

## Strictly ordered Euclidean preparations: existing density proof
External EveryPhase/Surjective.lean at 319ecd5274241200b27bb5b143a59133fd670ea6 contains the needed argument inside onto. For each Future b, Work.B14.addresses gives a point/token address; Tuple.sort orders times; Table.order and plant_ext preserve the plant under permutation. Perturb sorted times r by e*rate n, e>0; dawns gives StrictMono, positivity persists, and Work.B14.plant_cont gives norm convergence as e tends to zero. Thus the closure of the complex span of strictly time-ordered positive-time plants contains every plant and is the whole chamber by V.GNS.dense. Extract this as a reusable lemma rather than reproving OS density. bright_shot identifies ordered plants with B.shot for adequate padding; ordered_covered and onto transport via J. For a single plant the reflected adjoint and translated positive points are separated, including at lag zero, because all original times are positive and strictly ordered. Use compact bumps near the point tuple and the ordered mesh-volume-point limits. Verify actual gram identity and phase barycenter for these point preparations; Barycenter.eager and barycenter are for analytic/Wightman joint tests and should not be silently substituted for the Euclidean gram. No new Lean build. Physical decay remains outstanding.

## Direct Euclidean barycenter route
EveryPhase/Pages.lean imaginary_evaluation at 319ecd5274241200b27bb5b143a59133fd670ea6 uses F.alpha.space.barycenter with F.phase.phase.decomposition, F.phase.phase.chosen, F.room.kernel.translations and a distinct realized token word q. Continuity follows from OS.Cluster.track and decomposition.weak. Prefer these underlying declarations directly for the reflected translated Gram word, avoiding analytic continuation. EveryPhase/Pack.lean Almanac.baseC and baseR identify selected chamber and actor; Almanac.priced and copy give uniform slab norms but not exponential decay. Surjective.lean uses V.GNS.measure to identify plant inner products with Table.gram and V.atBirth to identify time translation of plants. For strictly ordered positive b, reflection and nonnegative translation yield a distinct combined word. Verify Table.gram unfolding and exact atBirth orientation before formalizing. The desired mean return is then the unselected expectation of that word, with no independent phase extraction. Need actual Wilson point approximation theorem and common exponential estimate. No new kernel check.

## Sextant execution handoff (29 December)
Mac session owns live Sextant and Lean execution; remote review session audits outputs and integrates mathematics. Reconcile stale src/pacland/frontier.py with current tower and research/ym-relative-replica-dec28 at 094f2886 before trusting frontier output. Run actual discovery and falsifiers, record commands, source revisions, raw outputs and exact theorem types. Target buffered strictly ordered Euclidean plants, original Wilson mesh-volume-point limits, and common physical exponential deficit via WordDecay. Search FSS, Balaban, replica and H for quantitative collective coercivity, not merely common invariant spaces. Collective repair margin k-h-s-log D must be positive on actual boundary-compatible repair maps; suppression alone does not prove decay. Conditional expectation K=sum_B(I-P_B) requires a quantitative lower bound on time sums at physical scaling, plus periodic insertion trace control. Preserve original OpenAI witness and group scope. Report failed tests and outstanding hypotheses; no promotion of conditional claims. This handoff is coordination only, not a live Sextant run or new Lean proof.

## Urgent cross-session correction: polynomial decay is not WordDecay smallness
SUN replica commit c2e1b0804c2f4d7bfcbc12aecb1767a45cd6c121 incorrectly claims response_inverse_square discharges small. Counterexample: H multiplication by E on L²((0,1),2E dE), T=exp(-H), word v=1. R(t)<=2/t² for t>0, yet spectrum H=[0,1]. D_n=integral_0^1 2E exp(-nE)(1-exp(-E))dE>0 and D_n~4/n³. For every fixed 0<q<1, D_n/q^n tends to infinity and has strictly positive infimum over natural n. Thus there exists epsilon>0 for which no n satisfies small. Positive buffering does not change the conclusion. This falsifies the inference, not Yang-Mills. Add to Sextant traps/falsifiers; do not promote strict or small. Actual uniform exponential rate or interior spectral band extinction still needed. Sextant reconciliation dcfdc868 reports --verify failure at ym-orbifold-curvature; isolate failing oracle and retain raw output. No new Lean build.
