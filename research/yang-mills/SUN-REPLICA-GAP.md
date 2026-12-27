# A coupled SU(N) Wilson transfer bound at strong coupling

27 December 2026 · periodic-source follow-up. Paper argument with [exact finite checks](sun_replica_check.py). This is a finite-lattice result uniform in spatial volume at small bare β. The continuum mass-survival estimate remains open.

> **Status 2026-12-27 (later).** The transport chain from this argument's covariance bound to the
> spectral-gap form is now **machine-checked** and is **integrated into the full Clay assembly**: the
> single `0 sorry` theorem `QM.clay_millennium_complete` / `QM.clay_millennium_complete_generalG`
> (`YMClayComplete.lean`) proves existence (W0–W6 + the measure) **and** the mass gap
> (Δ = `casimirFund N = (N²−1)/(2N)`, the transfer spectral gap, the confinement scale), assembled across
> ~15 modules. See [`docs/YM-MASS-GAP-PAPER.md`](../../docs/YM-MASS-GAP-PAPER.md). The abstract covariance
> assembly (`covariance_bound_replica`), the transport to δ_G, and the replica→periodic-source hookup
> (`spectral_gap_of_margin`) are all `0 sorry`. **This note's own scope remains strong-coupling**: the
> transfer bound here holds for `|β| < log(15/14)/(4N)` (where `q < 1`), and the coupled-plaquette
> residual / SO(n),Sp(n) enumeration are the remaining scope items (paper §4).

## What is already in PACLAND

The following files are identical at main 78587a3b and periodic-source 17186441.

* [UnitaryGroupCompact.lean](../../pacland-proof/PaclandProof/QM/UnitaryGroupCompact.lean#L43-L99) provides compactness, topological group structure, normalized suNHaar and the Haar instance.
* [YMCoupledTwoPoint.lean](../../pacland-proof/PaclandProof/QM/YMCoupledTwoPoint.lean#L170-L179) proves suNHaar_isProbabilityMeasure. It is a lemma. In namespace QM with MeasureTheory open, use `haveI : IsProbabilityMeasure (suNHaar N) := suNHaar_isProbabilityMeasure N`. The [partitionFunction_pos proof](../../pacland-proof/PaclandProof/QM/YMCoupledTwoPoint.lean#L304-L316) already does so.
* [FullLattice.lean](../../pacland-proof/PaclandProof/QM/FullLattice.lean#L142-L175) supplies the plaquette holonomy, full link action, product Haar and partition function. The [two-slice transfer](../../pacland-proof/PaclandProof/QM/FullLattice.lean#L262-L305) integrates only the temporal plaquettes. The spatial weights below are required to reconstruct the full action.
* [AnimalsBound.lean](../../pacland-proof/PaclandProof/QM/AnimalsBound.lean#L510-L522) bounds a sum under an activity smallness hypothesis. That hypothesis must be verified for the actual interaction at the scale of use. The proof below derives a different smallness test directly from the bare action.
* The [latticeDist definition](../../pacland-proof/PaclandProof/QM/YMCoupledTwoPoint.lean#L35-L42) counts differing coordinates and is at most four. A bound in that distance alone cannot prove decay as time separation tends to infinity. Below time separation is the number of time steps on the shorter periodic arc.

## Statement

Use the specific PACLAND plaquette energy 1 − Re Tr, with **unnormalized trace**. Fix N ≥ 2, a spatial torus of side L ≥ 1 and a periodic time direction of length T. Allowing T independent of L is the rectangular extension of the same link action. Use independent normalized SU(N) Haar measures as the reference measure, tilted by the full Wilson Gibbs weight. Let

    p = 1 − exp(−4N |β|),       q = 15p.

For bounded real observables F,H on spatial links in two slices at cyclic time distance d ≥ 1, let A be the link support of F. Then

    |Cov(F,H)| ≤ 2 ‖F‖∞ ‖H‖∞ min(1, 6 |A| p q^(d−1)).

In particular, if 0 < |β| < log(15/14)/(4N), then q < 1. For the full symmetric transfer K defined below, every eigenvalue λ other than the simple Perron eigenvalue λ₀ satisfies

    |λ| / λ₀ ≤ q.

The normalized transfer has an absolute spectral gap of at least 1−q, independent of L. The decay rate is at least −log q per lattice time step. At β = 0 the transfer is rank one. This is a sufficient range, with no optimality claim.

## 1. Exact reconstruction of the coupled weight

Write S_s(U) for the sum over the three spatial plaquette orientations on a single slice U. Let B(U,V,W) be transferTwoSliceAction with temporal links W between U and V. The required kernel on the spatial product Haar space is

    K(U,V) = exp(−β S_s(U)/2) transferMatrix4D(β,U,V) exp(−β S_s(V)/2).

For every single field, the sum of B over all slabs plus the sum of S_s over slices is precisely wilsonActionOnLinks. Each spatial factor has two halves in the periodic product. Integrate W slab by slab using product Haar and Fubini. This yields the cyclic product of K with no assumption of independent Gibbs plaquettes. B(U,V,W) equals B(V,U,W⁻¹) by cyclicity and invariance of the real trace under inversion. Inversion preserves normalized Haar on the compact group. Thus K is symmetric, continuous, strictly positive pointwise and Hilbert–Schmidt. Normalization below divides by the single Perron value. Row normalization in transferMarkovKernel would change the problem.

## 2. The two-copy cancellation

Take independent copies U,V of the **entire coupled** Gibbs field. Twice the covariance equals the expectation of (F(U)−F(V))(H(U)−H(V)). For each plaquette P write w_P for the single-copy Boltzmann factor and h_P = w_P(U)w_P(V). Each h_P lies between two positive constants b and B with b/B = exp(−4N|β|), since the real trace lies in [−N,N]. Take the lower endpoint b, common to all plaquettes.

Given the two fields, mark plaquettes independently with probabilities 1−b/h_P, each at most p. Equivalently, the joint density for any marked set S against the two reference Haar products is

    Z⁻² ∏_{P in S}(h_P − b) ∏_{P outside S} b.

At fixed S join all boundary links of every marked plaquette, treating unused links as singleton components. If no component touches both supports, exchange the two copies on every component meeting A. This is an involution preserving reference Haar. Each marked factor is either exchanged in full or untouched. Every unmarked factor is constant. The F difference changes sign and the H difference is fixed. Hence that term integrates to zero. Bounding both differences by twice the corresponding sup norms proves the covariance estimate with the connection probability in place of the minimum.

## 3. Counting only a shortest connecting path

Each link lies on at most six plaquettes, including periodic degeneracies. A shortest marked chain from A to the other support has distinct plaquettes. After entering one via a link, it can leave via at most three other links. Leaving by the entering link would allow that plaquette to be skipped. At each exit at most five further plaquettes contain that link. All boundary links of a single plaquette have base times separated by at most one step. At least d plaquettes are therefore necessary.

Count only the first d plaquettes of a shortest chain. There are at most 6 |A| 15^(d−1) possibilities. For the choice of an entering link at a shared boundary use a fixed deterministic choice. Conditional independence given the fields bounds each distinct prefix probability by p^d. The union bound proves the statement. No summation over longer chains or prefactor depending on time extent is needed.

## 4. From periodic covariance to every transfer mode

Fix L first. The compact self-adjoint spectral theorem applies to K. Its norm is attained by an eigenvector, and taking absolute values in the quadratic form gives a positive eigenfunction φ for the norm λ₀. Strict kernel positivity makes the maximum simple and excludes −λ₀, since a real sign-changing function gives strict inequality on taking absolute values. The normalized φ is continuous and bounded below by a positive constant on this fixed compact slice space.

Take any real unit eigenfunction ψ for λ ≠ 0, λ ≠ λ₀. It is continuous by its integral equation and orthogonal to φ. Let F = ψ/φ, bounded at fixed L. Write R = K/λ₀ and M for multiplication by F. For fixed d ≥ 1 the periodic moment at times 0,d is

    Tr(M R^d M R^(T−d)) / Tr(R^T).

This follows by integrating the cyclic kernels in §1. As T tends to infinity, R^(T−d) converges in trace norm to the projection onto φ. Indeed the squares of the eigenvalues are summable, and each other ratio has modulus below 1. The one-point mean tends to zero and the covariance tends to

    ⟨Mφ, R^d Mφ⟩ = (λ/λ₀)^d.

Apply the bound for T > 2d, then take d-th roots and let d tend to infinity. The finite prefactor, including |A| ≤ 3L³ and the sup norm of F, drops out. This gives the same q for every L without a uniform lower bound on φ. The use of arbitrary bounded slice observables avoids inferring a spectral gap from one vanishing open-line expectation.

## 5. What the continuum argument still needs

The bare q approaches 15 as β grows. The estimate becomes vacuous on a weak-coupling trajectory. No physical continuum mass follows by substituting a running β into the small-β theorem.

A separate sufficient test for an exact blocked measure with product reference and real bounded local potentials V_P is available from the same swap. Replace p by p_P = 1−exp(−2 osc V_P) for each block interaction, with osc equal to supremum minus infimum. If all distinct connecting chains over a physical time separation t have total product weight at most C exp(−m t), the same proof gives covariance decay with that exponent. One way to certify it is to bound the supremum, over entering links, of

    Σ_{P containing the link} (|P|−1) p_P exp(m diam_time(P))

strictly below one, with a bounded terminal sum without the |P|−1 factor. Here P is the support of an interaction and diam_time is its physical temporal diameter. Along a chain the sum of diameters is at least the separation. Summing the resulting geometric majorant counts even more paths than required. Single-link terms can be absorbed into the reference measure.

This is a sufficient condition only. It requires the actual blocked interaction, control of the inserted observables under blocking, a common physical clock and a cutoff-uniform estimate. The existence of a counting theorem or a bound on a separate scalar mass does not verify those hypotheses. For unbounded or constrained blocked potentials the bounded-oscillation argument needs a new estimate. The general compact simple group and continuum reconstruction obligations remain separate.

## Replay and limits

Run `python sun_replica_check.py`. The script checks the exact action split and reversal with noncommuting quaternion subgroup samples in SU(2), SU(3) and SU(5), tests the incidence count, and enumerates a coupled binary model with nonzero covariance to verify cancellation at fixed masks. These finite checks test the argument's conventions. They do not replace the proof or a Lean build.
