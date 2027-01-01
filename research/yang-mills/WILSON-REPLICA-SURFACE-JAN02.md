# Joint signed replica contraction on closed degree-two Wilson supports

2 January 2027. Resumes c1378532 (WILSON-REPLICA-HAAR-JAN02.md), not the earlier isolated-face estimates. The result below uses actual central Wilson character weights and the doubled Haar measure. All compact matrix groups are covered by the algebraic identity; the quantitative area estimate assumes connected compact Lie group. It is a theorem about a degree-two surface component of the centered active-face expansion, **not** the full four-dimensional normalized law or B. Written proofs; exact Python controls; no Lean replay.

## 1. Surface and source input

Let S be a finite connected closed orientable combinatorial surface made of lattice faces, with two distinct incident faces at every edge, one circular link at each vertex, and consistent opposite orientations across each shared edge. Write V,E,F for its vertex, edge and face counts, χ=V-E+F≤2. Use independent group-valued links with Haar probability on this surface, and a real inversion-symmetric central weight w_f on each face. Write w_f=Σ_π a_(f,π) χ_π. Wilson w_f=exp(-β price) has nonnegative coefficients and absolute uniform convergence as proved in the previous report. We allow central character-polynomial data and, by uniform approximation, bounded continuous central inversion-symmetric multipliers on the marked faces. For a marked face f let A_f=w_f O_f; its coefficients b_(f,π) need not be positive. Initially take character polynomials. Choose distinct marked faces p,r (not necessarily disjoint links).

The ordinary surface Schur contraction is

    Z_S(w) = Σ_π d_π^(V-E) ∏_f a_(f,π).                         (1)

Every link appears in two oppositely oriented traces, giving one matching irreducible label and a factor 1/d_π, and every vertex gives one free index. The face adjacency graph is connected so all labels agree. Replacing w by A at marked faces gives Z_p, Z_r, Z_pr. In particular the unnormalized doubled source numerator

    C_0 = 2(Z_S Z_pr - Z_p Z_r)                                (2)

uses exactly the same partition as its source moments. The normalized covariance is C_0/(2 Z_S²).

## 2. Joint swap twists: a connected-cover cancellation

Use the two-replica face tensor B_f=w_f(U_f)w_f(V_f) at an unmarked face, and the odd tensor

    B_f=A_f(U_f) w_f(V_f) - w_f(U_f) A_f(V_f)

at each of p,r. The WILSON-REPLICA-PARITY local Walsh coefficients are taken on the four independent swap bits at each face (or the length of that face). For a selected label S_f, swapping a link pair in its coefficient changes sign iff the link is in S_f. Integration over one shared link therefore kills the term unless the two incident labels agree there. Surviving labels can be identified with an edge subset J of the dual graph, with boundary ∂J={p,r} (odd degree exactly at marked faces).

Apply all local Walsh sums BEFORE absolute values. Swapping both local bits of one shared edge is a change of Haar integration variables. Integrating out this common bit leaves one relative twist t_e∈F₂ at each edge. The sign is (-1)^(J·t). Let C(t) be the integral of the face tensors glued with those relative twists. The exact integrated channel is

    L(J) = 2^(-E) Σ_{t∈F₂^E} (-1)^(J·t) C(t).                 (3)

This makes every coefficient a joint contraction, not a product of local norms. The graph of the lifted faces (f,σ) has an edge from (f,σ) to (g,σ+t_e). It is disconnected with two copies of the base iff t=δα for face bits α (unique mod a global flip); otherwise connected. This follows by transporting a bit along dual paths.

Schur orthogonality forces the same irrep on every connected component of this lifted graph. At each marked face the two-replica expansion is antisymmetric in its two irreps, with factor b_i a_j-a_i b_j. On a connected double cover i=j, so the factor vanishes BEFORE summing representations. For a disconnected cover change face sheet names by α; the odd marked factors gain (-1)^(α_p+α_r). Thus

    C(t) = 0                   if t is not a face coboundary,
         = (-1)^(α_p+α_r) C_0  if t=δα.                       (4)

The same character calculation gives the unmarked vacuum contraction for a non-coboundary twist:

    C_vac(t) = Σ_π d_π^[2(V-E)-b(t)] ∏_f a_(f,π)^2,            (5)

where b(t) counts vertices with odd sum of incident twists. There are 2E independent edge integrals; around each vertex the two index cycles are joined iff the monodromy is odd. A disconnected cover gives Z_S². In particular a connected cover with *no* branching (nontrivial torus holonomy) also cancels for the source tensors but generally NOT for vacuum. It is not enough to count branch defects.

Putting (4) into (3) and summing over face bits modulo a global flip proves the exact uniform-flow identity

    L(J) = C_0 2^(F-1-E)  if ∂J={p,r},
         = 0              otherwise.                         (6)

There are exactly 2^(E-F+1) solutions of the boundary constraint, by the rank of incidence of a connected graph; hence their sum is C_0. This observable does **not** attenuate with the length of an individual selected path at fixed surface. Every parity flow (including adding cycles) carries exactly the same signed value. A pointwise path penalty for these *individually integrated* labels, without a compensating global normalization or a surface-size penalty, would be the wrong target. This does not imply that the physical covariance is long range.

The derivation above is finite for polynomial weights. For continuous source multipliers approximate each A by central character polynomials uniformly: matrix-entry polynomials are dense, group averaging makes them central, and inversion symmetrization preserves uniform convergence. Finite Haar integration, the local Walsh transformation and source replacement are continuous in sup norm. Wilson exponential itself is the uniform limit of its positive character-polynomial Taylor sums. This proves (3),(4),(6) for the actual exponential and arbitrary bounded continuous central symmetric face sources, without a cutoff restriction. For (1) with source insertions on distinct faces and at least two remaining Wilson factors, the series is absolutely convergent by the coefficient estimates below, and one can use the same approximation or Cauchy-Schwarz.

## 3. Centering and actual active-face expansion

For any complete shared replica pair link, each odd source factor has conditional Haar integral zero: the two terms integrate to (∫A)(∫w)-(∫w)(∫A). This remains true separately for each local swap. The unmarked empty Walsh coefficient is centered by subtracting (∫w_f)^2 as in the previous report. Decompose every unmarked empty coefficient into its centered term plus scalar mean. For any proper subset of retained centered faces containing the two marks, connectedness of the dual graph gives an edge between the retained subset and its complement. The sole retained factor at that edge is centered (or an odd marked factor); it has zero full-pair marginal. Thus every proper centered retained subset containing the marks vanishes. The full-centered contraction equals the original uncentered one (6). No discarded vacuum constants are reinterpreted as the full partition.

This supplies an exact closed-component contraction in the *actual* four-dimensional centered Walsh expansion when the active component has degree two on every edge and both sources are odd central insertions on that component's faces. Extra inactive adjacent plaquettes contribute their scalar means; other edge-disjoint active components factor in the numerator. Components sharing higher-valence links or generic word stencils are not covered; nor is factorization of the original full Wilson denominator. This is a reusable special case of joint H tensor contraction.

### Partial degree-two skeleton inside a genuinely higher-valence support

There is a stronger, directly usable pruning consequence which does not require the full active network to be a surface. Consider any active face network in the full doubled expansion and fix the local swap bits. Retain only links with exactly two trace-face incidences and **no additional source/link factor**. Create the lifted face graph on (f,σ) by joining the lanes matched by the relative swap on these links only. At retained links Schur matches the two irreps, or their duals if the face orientations agree; the other (higher-valence) links are left as arbitrary invariant-projector contractions. No computation of the higher-valence projector is needed for the following zero test.

If the two lifted nodes of an odd central marked face belong to one component of this partial matching graph, its two irreps are forced to agree up to dual. Since w and A are inversion-symmetric their coefficients satisfy a_π=a_(π*), b_π=b_(π*). The antisymmetric source coefficient is zero in every allowed representation assignment. Therefore the entire fixed-twist contribution vanishes, regardless of higher-valence intertwiners elsewhere. The result holds for exact exponential weights by the same polynomial limit. An inconsistent twist cycle anywhere in a marked connected degree-two region triggers this zero test; inconsistent cycles in unmarked regions cannot be discarded on this argument. This is a genuine extension of the previous free-edge pruning to mixed-valence 4D active supports carrying such local central sources, not a pairwise matching rule at higher-valence links. It still does not lower generic pairWord stencils to local marks.

## 4. Physical-scale area bound for one such surface

Here assume G connected of positive dimension, faithful compact matrix image as in the upstream Wilson law. Use normalized Haar and price ℓ(g)=||g-1||_F²/(2r). Let w=e^(-β ℓ), β≥2, I=∫w, J₂=∫w², and

    R_π = a_π/(d_π I),          R_1=1.

All a_π≥0, and R_π≤1 from |χ_π|≤d_π. A direct all-group small-ball comparison yields a group-dependent κ>0 such that

    0 ≤ R_π ≤ 1-κ/β       for every nontrivial irrep π.          (7)

Proof (not relying on a single-plaquette tower gap). Let d(u,v)=sqrt(ℓ(u^-1 v)), a bi-invariant chord metric, ρ=1/sqrt β, p_β=w/I. Put D_f(g)=||f-R_g f||²₂ for right translation on Haar L² and E_β(f)=½∫p_β D_f. For h∈B(ρ/2), triangle inequality applied to R_h,R_v and integration over v∈B(ρ/2) give

    D_f(h) ≤ 4 e I / Haar(B(ρ/2)) * ∫ p_β D_f
           = 8 e I / Haar(B(ρ/2)) * E_β(f).

Indeed both v and v^-1 h belong to B(ρ), where p_β≥e^-1/I. Invariance preserves Haar in the second integral. The ambient Euclidean packing proof of SITE-MOMENT-JAN02 §1 gives I≤C_G Haar(B(ρ)) and Haar(B(ρ))≤5^d Haar(B(ρ/2)), d=2r² (cover the radius ρ ball by translates of ρ/2 balls). The ratio is bounded independently of β. Compact connected G has finite intrinsic geodesic diameter L_G, for the bi-invariant Riemannian norm from the faithful matrix image; chord length is bounded by curve length. Split a path from identity to any g into n≤(2 L_G+1)√β pieces of chord length≤ρ/2. Telescoping translations and Cauchy-Schwarz yield

    D_f(g) ≤ (2 L_G+1)^2 β * 8 e C_G 5^d E_β(f).

For Haar-mean-zero f, ∫ D_f(g)dg=2||f||², proving E_β(f)≥κ β^-1 ||f||² for κ=[4e C_G 5^d (2 L_G+1)^2]^-1 (decrease κ to ≤1 if needed). On each irreducible Peter-Weyl space the central convolution acts by R_π, by Schur, proving (7). This proof does not extend that rate to disconnected images; keep their algebraic identity and any separately proved local gap distinct.

Assume every unmarked face has the same w, and let P,Q be bounded continuous real symmetric central source functions at distinct faces with ||P||∞≤M_P, ||Q||∞≤M_Q. For F≥4 use

    Z_S / I^F = Σ_π d_π^χ R_π^F,
    |b_(f,π)/(d_π I)| ≤ M_f,
    Σ_π d_π² R_π² = J₂/I² ≤ 1/I.

The last inequality uses w≤1. All nontrivial contributions to Z_S, Z_p, Z_r, Z_pr, after dividing by I^F and the appropriate product of source bounds, are in absolute value at most

    ε_F = I^-1 (1-κ/β)^(F-4)
        ≤ e (1+2√2)^d β^(d/2) exp[-κ(F-4)/β].                (8)

Here χ≤2; retain two powers for Parseval and at least F-4 powers for uniform attenuation. The I lower bound follows from w≥e^-1 on B(ρ) and the ambient covering of the entire group by at most (1+2√2/ρ)^d translates of B(ρ). The trivial irrep term in Z_S/I^F is exactly one. The trivial terms in the source-replaced sums are the independent one-face means m_P and m_Q, and their product, all bounded by the stated source norms. Because Z_S/I^F≥1, the errors of normalized first moments relative to m_P,m_Q and of second moment relative to m_P m_Q are at most 2ε_F times their respective sup bounds. The actual first moments are bounded by the sup norms, so

    |Cov_S(P,Q)| ≤ 6 M_P M_Q ε_F.                              (9)

This is an area rate for the *isolated degree-two surface* at the actual running β, including all irreps on a connected compact simple G. At β=O(log D), if one such component spans a fixed nonzero physical separation and F≥cD, (8) beats every polynomial calibration cost in D. It is not a proof that the sum over such surfaces is negligible: (8) loses κ/β in the exponent while the number of possible connected surfaces may be exponential in F with fixed entropy constant. And (9) uses the surface denominator, not the full Wilson denominator. Higher-valence shared-link channels can carry additional invariants. Thus no estimate B follows. The result isolates an actual damping mechanism on individual degree-two components, and a precise reason that summing absolute component weights/path counts alone remains insufficient at running coupling. A signed or resummed higher-valence comparison is still required.

## 5. Exact replay and continuation

Run python3 -O research/yang-mills/check_replica_surface.py.

* Degree-two cube, w=2+u, A=u, u=Re quaternion. Exact Z=65537/1024, doubled source numerator C_0=1/8. All 4096 twist/label positions contract to 128 allowed flows each of weight 1/1024.
* 3x3 torus: an explicit non-coboundary twist with zero vertex branch count has a strictly positive vacuum contraction but identically zero odd-source contraction.
* Continuous SU(2) two-face pillow (opposite orientations), w=2+u and observable u/(2+u). Independent direct Q8 cubature of polynomials of degree at most two in each of eight quaternion variables is exact for continuous Haar (first and second moments checked). 16 source overlaps and 16 vacuum overlaps, all agree with general shared-link formulas, eight allowed channels each 1/4. This is not a finite-group substitution.
* Partial degree-two skeleton test: in two disjoint triangular regions linked only through unspecified higher-valence factors, 32/64 twists vanish with one marked region and 48/64 with both; cube 4064/4096 twists vanish before tensor contraction.
* 180 deterministic rational signed area-tail arithmetic checks. These test the source normalization inequalities, not the Lie-group comparison proof.

**Next:** integrate the degree-two elimination as a signed subroutine inside the full H intertwiner network, then contract stars/branching supports of degree≥3 with actual source stencils. The graph-cover argument relies precisely on degree two: at higher valence Haar averaging is an invariant projector, not pairwise Schur matching. Use the partial matching skeleton zero test before projecting higher-valence invariant channels, then determine whether the remaining signed terms cancel; do not treat a higher-valence projector as pairwise matching. Preserve disconnected vacuum background and original denominator. Mac continues the source exporter and three actual moment premises. No native Lean proof has been added and B remains open.
