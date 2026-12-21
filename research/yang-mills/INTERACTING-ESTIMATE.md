# Quantitative work following the selected-phase theorem

The starting revision is 49dbaf96. Equations (27)–(31) refer to the integrated manuscript there. Retain that witness, its selected actor and its time unit.

## Source audit on the trajectory

The November Yang–Mills comparator adds perturbative matching. Its own description leaves the mass gap open. The pinned October source remains the existence input. In YM/RG/History.lean, Selected.steps pushes the full unnormalised density with a stochastic kernel and Selected.reaches fixes the coarsest beta to Calendar.bar. Calendar.Fits.delayed at zero implies bar > 1. The free parameter in the headline result is the blocking kernel penalty, so choosing that parameter small is not a strong-coupling estimate for the resulting interacting density. Rep.eval contains the path and activity factors. A local upper bound on a single conditional density is insufficient for (27).

The PACLAND off-diagonal test uses open lines. YMElitzur.lean explains how gauge averaging can make them vanish. A zero open-line average supplies no rate on all neutral probes. In the external source FullVolume/Strings.Cluster denotes convergence along grid sequences. ProjectorNext/REAL_REFLECTION_COMPRESSION/Comparison.Gap is a bound for a change of a cell test. Neither supplies long-distance decay of connected correlations.

## Productive input

YM/EveryPhase/Polynomials.finite requires compact support of each test in each word. YM/EveryPhase/Light.light_bound controls spectral mass on (0,u] by M_w u². Decay.inverse_square concerns the usual heat return after the full zero-energy projection is removed. For the response in (28) the filter is sech(E), stationary weight removed by 1−sech(E). A new argument is needed to bound its coefficients. Work with a countable spectral family and an honest positive mixture so one common threshold can be detected with one measure.

## Periodic estimates, 21 December continuation

At j ≥ 0 let n = 2^j and k ≥ 16 n². No cutoff spectrum in [0,1] is assumed for the ratios. The exact fold identity b(z²)(2−b(z)²) = b(z)² gives b(z)^4 ≤ b(z²). Also (1+z)(1−b(z)) ≤ (3/2)(1−z)². Hence C_k ≤ 3 ∫ z^(4n)(1−z)² dμ. Pairing powers about the middle yields (2n+1)z^n ≤ 1+z+⋯+z^(2n) even for z>1. Squaring after multiplication by 1−z gives

    (2n+1)^2 C_k ≤ 3 [R(2n) − 2 R(4n+1) + R(6n+2)].

This is direct on the coupled periodic trace (19). Use fixed times before the three limits. With P the zero-energy weight, a decreasing return and t²(R(t)−P) ≤ A give an eventual (k+1)² C_k ≤ 768 A + ε for k≥16. The constants use k+1≤64n². This applies to the upstream finite real-time words via a diagonal choice of preparations in Proposition 13. It does not assume that an OS point word is a compactly supported Minkowski field. The transfer and approximation steps are mathematical arguments in the manuscript. The power estimate follows in Lean from the explicit return hypotheses.

The dyadic index here is an integer time inside the same trace. It does not change the Wilson coupling or the external time unit. A positive threshold does not follow by taking kth roots of this estimate.

## Removing the full-slice minimum for local comparisons

Write u = wh, F(x) = ∫k(x,y)u(y) dμ(y). The transition densities of the interacting ground-state chain are p_x(y) = k(x,y)u(y)/F(x). Take a coupling γ with both marginals ν, supported on pairs with ∑_e ‖x_e−x'_e‖op ≤ D. The Wilson trace changes by at most that sum before the temporal integration. Thus for a = exp(BD), s = F(x')/F(x), the rows p,q satisfy sq ≤ ap and p ≤ asq. The shared spatial weight cancels exactly. Lean checks cancel_spatial, row_chord, row_overlap and coupled_form including integration on arbitrary equal-marginal comparisons with the indicated integrability assumptions.

With g = Pf one obtains E_γ(f) ≤ (1+cosh(BD)) ⟨f,(I−P²)f⟩. This costs no factor exponential in the number of plaquettes at fixed BD. The coupling remains local and its own form need not control total variance. The proof on paper uses this on spectral projections and the actual periodic trace, retaining the upper-index energy loss. It is insufficient to identify the two limits with a ground-state expectation.

## Recovering the Casimir normalisation inside the construction

HierarchyBridge.regular chooses 2*Pert.Asymptotics.b0. YM/Gauge/Colors defines the Lie metric by −Tr(XY)/d and slopeConstant = 11 C_A/(24π²). Family.beta is path.β N p N. Family.Makes.wilson.running and Schedule.scale give the same slope directly. For a faithful representation ρ of dimension d, ρ ⊕ ρ^⊗r is faithful and scales this form by (d+r d^r)/(d+d^r), since the differential is traceless. Thus one may choose a single faithful representation before applying the construction for which D times the slope is below 1 at any predetermined finite displacement budget D. This changes the chosen input. There is no claim that continuum theories agree across representations. It gives vanishing conditional variance of bounded physical-energy vectors under a fixed number of link refreshes, with no global spectral conclusion. The operator projection proof belongs in the integrated manuscript.

For (36), column i of D_C U restricted to the band lies at output transfer value above r^(1/m) t_i. Inequality (35) therefore gives the term (1−r^(2/m)t_i²) in its squared estimate. One may control the input loss by Jensen with t_i^(-2b) when L−2b≥2, retaining the same ensemble normalization. A sublinear logarithmic cost is not established for the required insertions. A bound that erased every finite energy would contradict the selected stress trace.

## Exact transfer to the original strictly ordered tests

At the same pinned revision, EveryPhase.Hot.vector_cooled identifies a heated vector tested against the Fourier transform of a compact momentum test with the attached joint field vector with multiplier exp(−Σ t_j k_j^0). Next/BOUNDARY/Core.Attachment.smears supplies the continuous joint field map. The Fourier support lies where each suffix momentum is in the forward cone, by translating that suffix in an adjoint word pairing. For strictly increasing positive heights the damping then decreases exponentially with the full joint momentum. A smooth conic extension and Fourier approximate identity recover the spatial point word as a single joint Schwartz vector, by Work/C23.shot_control, EveryPhase/Surjective.bright_shot and same_plant. At coincident time coordinates use only density, without claiming a uniform constant there.

Light.fee is proportional to R³ times the sum of the word and reversed-word masses. For compact joint tests this persists under approximation by sums of products with fixed support by Attachment.smears, also for the reversed words. For general joint Schwartz tests decompose into dyadic annuli in position space, sum the square-root bound on each energy projection and use rapid decay of the Schwartz seminorms of the pieces. Thus the original point word has positive spectral weight at most C_w u² below u, for 0<u≤1. Testing the clipped measures with continuous upper envelopes on [r,s] gives a direct ordered upper bound C_w (−log r)² on (27) for e^(−1)≤r<s<1. This is the same sequence used in (21). It controls every interior band but does not prove its weight is exactly zero. These new distributional arguments are on paper.

## Positive comparison for the original moments

For any fixed n and h the polynomial z^n(1−z^h)² dominates r^n(1−s^h)² on (r,s] and is nonnegative even on reversed pairs. If the limiting sequence R decreases to a plateau P, the limiting three-term difference is at most R(n)−P. Choose h finite after fixing a strict margin but before the ordered limits. Thus any C with r^n C > R(n)−P bounds the finite band eventually. The choice n = ceil(1/u) at r=exp(−u) gives (44), with exp(2) times the heat constant. The 21-declaration checker and replay cover the positive comparison and this time choice. No absence of weight at fixed u follows. The sharper coefficient in (42) uses the argument by continuous majorants on paper.

## Bounding the excited input by two cubes

Use the actual law, M=P_p m and K=P_q m with q<p, so b=(M−K)/2 is integral and K−2m≥2. For a slab U with kernel bounded by Λ S^m in absolute value, W_{K−2m}(U) ≤ Λ² Tr(S^K)/Tr(S^M) by nonnegativity of the three kernels in the trace integral. With F_d(B) = d^(-4) log Z_raw(d,d,d,d;B) and unnormalised Perron root λ on the same spatial M box,
log Tr(S^K)/Tr(S^M) ≤ log Z_raw(K,M,M,M;B) − (K/M) log Z_raw(M,M,M,M;B) ≤ KM³(F_K(B)−F_M(B)).
Indeed λ^M≤Tr Q^M. Hold three lengths fixed and use the monotonicity of the Schatten norms of the positive transfer along the remaining axis. Shorten each spatial length to K. This bounds (37) on exactly the same box, without a ground-state substitution. Both cubes use B=B_{N,p}.

The external Selected and partition_eq in YM/RG/History, FullVolume/Scalar.strips and saved, and UVExtension/Upland/Summit.winding identify what is accessible. At period q the bare coupling B_{N,q} may differ. The scalar v and the integral of mean plaquette cost in the coupling must be kept together. The tuning limit in Summit concerns E, K and fixed-level beta. It does not directly compare the divergent vacuum scalars across periods. Investigate cancellation with the exact pressure correction.

## Output margin and vacuum correction, equations (45)–(48)

For the original fixed preparation leave b = floor(m/8) blank steps at its start. The bound on the inverse terminal vector is subpolynomial by Work/D01.terminal_ball. The threshold inverse grows at most as the square root of the reference coupling. SourceInk.whole_scaled then bounds the full insertion by a polynomial in m. With A = S^b U this gives the pointwise domination |U| ≤ Λ S^(m−b), log Λ = O(log m).

Under the actual weights of (22), normalized by R = W_L(A), multiplying by t_k^(−2b) cancels the blank steps. Integration of the positive kernels gives R E[t_k^(−2b)] ≤ Λ² Tr(S^(M−2b))/Tr(S^M). Jensen and (35) give (47) simultaneously on all bands. The two-cube comparison above bounds that trace ratio with any shorter admissible K ≤ M−2b. The thermal route now needs the corrected pressure difference Δ = o(m^δ) at fixed periods, and separately the collective part (I−D_C)A. The fixed-level vacuum term cannot be discarded. Equations (45)–(48) are mathematical arguments in the paper, outside the local Lean check. The 21-declaration module checks through (44) with the stated hypotheses.
