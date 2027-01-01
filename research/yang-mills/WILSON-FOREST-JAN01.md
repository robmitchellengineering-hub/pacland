# Forest cuts on the actual Wilson array

1 January 2027. This is a mathematical argument for the finite Wilson law, with a separate Lean check of incidence and scale. No continuum rate is claimed.

## Which links to protect

Fix the family from `constructed` at upstream 319ecd5274241200b27bb5b143a59133fd670ea6. For one grid tuple in `PublicWilson.lean` (`smear`, `finiteMoment`), the integrand is a product of insertions. By `WilsonBridge.wilsonFamily` and `moment_eq` it uses `C.seen`, hence `C.O`, at those anchors. In `YM/Source/Local.lean`, a token of degree d has a fixed stencil S_d from `C.localSection d`. Protect, for each slot i separately,

    K_i = {(y,a) | y and y+e_a both belong to x_i + wrap(S_{d_i})}.

Take the union of these edge sets. Taking the induced edges of the union of sites could introduce extra edges between insertions. This is a sufficient support, possibly larger than the polynomial's minimal support. See `Family.localO`, `Family.invariant` and `Lattice.Agrees`. The public proofs in [WilsonIncidence.lean](openai/WilsonIncidence.lean) use exactly the two clauses of `WilsonRegularity`. For each fixed list the stencil diameter in physical units tends to zero. No uniformity in word length or preparation index is assumed.

For a reflected future pair put the reflected slots in F and the translated future slots in G. At fixed grid positions use the bilinear connected moment E[FG]−E[F]E[G]. Conjugations already belong to the reflected slots and coefficients. To cancel the disconnected product between integer lags, shift **the same underlying grid tuple and test** on the G side by the lag times the denominator along time. Use `Family.anchored` on G when the finitely many reference levels fit. Compact supports inside the cell with room for all shifts ensure that the mesh/test weights agree after reindexing, with no aliasing at the boundary. For fixed distinct reflected pairs choose a common smooth bump small enough for every shift before taking limits. Arbitrary separately chosen bumps from `wordTerm` need not have this property. This step concerns the common-plant route. A polynomial selector train can have extra cars in the separating interval.

## A normalized expansion with exact zeros

Let the periodic side be L ≥ 4, β ≥ 0. Use probability Haar and w(h)=exp[−β(1−Re tr(h)/dim)] ∈ [m,1], m=exp(−2β). Draw independent Wilson fields U,V. Given both, activate each face independently with probability

    1 − m²/(w_p(U) w_p(V)).

For an active set A the joint density against doubled Haar, including its probability, is

    Z⁻² ∏_{p∈A} (w_p(U)w_p(V)−m²) ∏_{p∉A} m².

In particular no product approximation of Wilson links occurs. Twice the covariance is the expectation of (F(U)−F(V))(G(U)−G(V)). Each fixed A has its own exact exchange symmetry. Join active faces sharing a link. Remove components not touching F for the purpose of drawing cuts, and call the remaining union R. If none touches G, swapping the copies on R and the F support kills the term, provided F and G have disjoint links. Unused links are free Haar coordinates.

**Forest separator.** More generally split the active factors between two sides with F only on the first and G only on the second. Include sources in computing the shared links. If the shared undirected edges form a forest, this term is zero. Fix both configurations on the shared links and integrate each side's private links. On the first side the resulting integral with insertion F(U)−F(V) is invariant under independent vertex gauges of the shared U and V. Indeed extend arbitrary vertex assignments to the whole graph and change private link variables by left and right multiplication. Each factor and each source is invariant. The gauge action is transitive on a forest, by fixing one root per tree and choosing child gauges recursively. Thus the integral is constant. Exchanging the two replicas negates this constant, so it vanishes. The proof also applies with additional fixed gauge-invariant interactions assigned to one side and counted in its incidence. No positivity of the inserted observable is needed.

Suppose the sources lie in separate time bands, with d₁ and d₂ empty temporal slabs on the two arcs between them. Count only slabs with both boundary slices clear of the sources. For each slab t project the active temporal plaquettes of R to their bottom spatial edges. If each arc has a slab whose projected graph is a forest, cut at those two bottom slices. Assign crossing faces to the side containing the top slice, and spatial faces on the cut to the other side. The common links are subsets of the two projected graphs. Assign every discarded component to the G side, since it shares no link with R or F. Hence the forest lemma applies. Therefore a surviving term needs a spatial cycle in R in **every slab of at least one arc**. The spatial torus has girth ≥ 4. Distinct slabs use distinct temporal faces. In particular

    |R| ≥ 4 min(d₁,d₂).

This also covers winding cycles. For the unrestricted mask the same necessary condition holds, but using R removes irrelevant distant cycles.

## An actual strong-coupling estimate and its limit

There are at most r=6|K_F| possible first faces touching F on the four-dimensional torus. The face adjacency degree is at most 20. Any union of k reachable faces is a disjoint collection of connected sets, with a distinct designated first face per component (choose the least in a fixed order). There are at most 2^r choices of designated roots, at most 2^k ordered size compositions, and at most 20^(2k) tree traversal records, since a depth-first walk from each root uses 2(size−1) steps and recovers the visited set. The probability that all k specified faces are active is at most p_*^k, p_*=1−exp(−4β), by conditional independence. Writing d=min(d₁,d₂), summing the replica difference only over surviving masks gives for 800 p_* < 1

    |Cov(F,G)| ≤ 2 ‖F‖∞ ‖G‖∞ 2^r (800 p_*)^(4d)/(1−800 p_*).

This couples all plaquettes and has a volume-independent rate in lattice units within its stated regime. The verified `beta_uniform` gives β → ∞ uniformly in the volume index. Thus the summability condition eventually fails. The norm and preparation costs would also have to be controlled. One cannot substitute the displayed rate into SampleSmall.

## Why a forest cut across the entire unrooted slice becomes rare

The following argument controls the actual mask, beyond the failure of the crude counting constant. For k specified temporal faces J in a single slab, deleting their weights gives a partition function Z_del. Exactly

    Pr(all J inactive) = exp(−4βk) (Z_del/Z)^2 ≤ exp(−2βk).

Here is a proof of the ratio bound. Write A,B for the spatial link configurations on neighboring slices. Before integrating temporal links, a gauge rotation of B by the temporal links gives the single-link kernel exp(−β)exp(β Re tr(A_e B_e*)/dim). Its exponential series consists of positive semidefinite kernels times nonnegative constants, since the real trace pairing is a real Gram kernel and integer powers are tensor powers. Deleting a face replaces that link kernel by 1. In the product over spatial links the full kernel minus exp(−βk) times the deleted kernel is positive semidefinite by expanding the k omitted factors and dropping their joint constant term. All series converge uniformly on the compact domain.

These kernels commute with the simultaneous spatial vertex gauge action by trace invariance. Integrating the temporal links is right projection onto gauge invariants, equal to compression on both sides by commutation. Multiplying on both sides by the square root of the within-slice spatial weight preserves the order. Thus the symmetric full and deleted one-step kernels satisfy T ≥ exp(−βk) T_del ≥ 0. They are bounded continuous kernels on a probability space, hence Hilbert–Schmidt. Periodic integration gives Z=Tr(T^L), Z_del=Tr(T_del T^(L−1)), using the Hilbert–Schmidt pairing. Pair the order inequality with the positive trace-class T^(L−1). This proves the claim without a first-eigenvalue assumption or a volume-limit interchange.

A slab contains r₀=L floor(L/2)^2 edge-disjoint elementary spatial squares in one orientation. A forest in the full projected mask must miss at least one edge of each. Union over the 4^r₀ choices and L time slabs to obtain

    Pr(any full projected slab is a forest) ≤ L (4 exp(−2β))^r₀.

By `forest_base_small` the base is eventually at most 1/2 and L grows at least as the denominator. This tends to zero even before taking the volume limit. It rules out a proof that expects abundant completely acyclic slabs in this mask. It does **not** give a lower bound on rooted connectivity or disprove decay. The surviving rooted, signed contributions still need physical-scale control.

## Independent finite check

Run `python3 -O check_wilson_forest.py`. For a spatial four-edge ring, four periodic time slices and group Z/2, this integrates all 16 temporal link configurations per slice, then computes the doubled mask by inclusion-exclusion. It checks nonnegativity, exact recombination, 15 forest kernels, 16 deletion inequalities, nine two-cut zeros and the full covariance against the two-eigenvalue answer for each of four rational weights. This is a diagnostic of the formulas only. The general argument above uses compact-group gauge invariance and the Wilson trace kernel.
