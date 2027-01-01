# What the tower count buys on the coupled Wilson law

1 January 2027. The finite-law arguments below are mathematical proofs for review. The last section lists the portions separately checked by Lean. **Estimate B remains open.**

## Result and scope

For each fixed compact simple matrix gauge group of the public problem, two conclusions hold along the physical sequence.

* For each fixed source test, fields with a long connected set containing mostly exceptionally low or high action can be removed with vanishing absolute error. This applies even to the cutoff-dependent calibrated insertions and finite signed differences of their smeared products.
* For the positive two-copy mask of [Wilson forest cuts](WILSON-FOREST-JAN01.md), the active component from a specified source link reaches a specified target link **and** contains a projected spatial cycle in every temporal slab with probability tending to one. This strengthens the prior result for the unrestricted slab. Even the absolute replica difference for two scaled plaquettes has a positive lower bound on this event, at arbitrary separation.

The two conclusions are compatible. Action outside a fixed window is rare along long connected sets. Active faces in the mask are abundant inside the window. A proof based on a small probability of the necessary rooted connection in this mask therefore fails. This says nothing against a cancellation in its signed integral.

## Imports and conventions

The Sextant entry `ym-animal-bound-spectral` leads to `PaclandProof/QM/ConnectedNPoint.lean`. Its spectral theorem takes the eigenvalue identity as a premise. The mass-gap version takes renormalizability of the gap ratio. In `ClusterDecay.lean`, small activity times entropy is an input. The part we can apply directly is `QM.rooted_animals_count_bound_gen` from `AnimalsBound.lean`. We use the dissemination calculation of [the H gate analysis, §4](H-WILSON-GATES-JAN01.md) with a partial reduction of couplings and matched partition function powers. No gap theorem, independent plaquettes or factorization of the Wilson law is assumed.

Use upstream `319ecd5274241200b27bb5b143a59133fd670ea6`, `PublicTheory.lean`, `PublicWilson.lean` and `WilsonBridge.lean`. Write r for matrix size, d for real Lie dimension of the closed image, L ≥ 4 for periodic side and V=L⁴. Normalize link Haar measure to one. There are 4V links and 6V faces. For a face f with holonomy U_f put

    ℓ(g) = 1 − Re tr(g)/r = ‖I−g‖²_F/(2r),     X_f = β ℓ(U_f) ∈ [0,2β].
    Z_b = ∫ exp(−b Σ_f ℓ(U_f)) dHaar,           E_β = expectation under wilsonLaw.

We use β ≥ 2 and log β ≤ L. Write D for the denominator and P for the physical period, so L=PD. For the constructed family with `Makes`, `HierarchyBridge.regular` uses `YM/Pert/Asymptotics/RawAxis.lean` at m=N to give β/log D → s>0 uniformly in the volume index. Thus both conditions hold eventually. All group constants below may depend on the fixed matrix image.

## 1. Joint exponential moment on arbitrary sets of faces

There is C ≥ 1 independent of L, β and the set S such that

    E_β exp(½ Σ_{f∈S} X_f) ≤ C^|S|.                                    (1)

**Matching the powers of β.** In exponential coordinates at the identity, ℓ is quadratically comparable to the squared coordinate norm and Haar has smooth positive density. The quadratic part is positive definite because we work on the matrix image. Away from this chart ℓ is bounded below by a positive number by compactness. Comparing with balls and a Gaussian gives constants 0<c≤1 and A≥1 for b≥1 with

    Haar{ℓ ≤ 1/b} ≥ c b^(−d/2),            I_b = ∫ exp(−bℓ) ≤ A b^(−d/2).

Gauge fix a spanning tree. Conditional on the tree links choose vertex gauges setting those links to I. The remaining links are still independent Haar under the prior by left and right invariance. Restrict all 3V+1 remaining links to ℓ≤1/β. The Frobenius triangle inequality for a product of unitaries gives ℓ≤16/β on each face, including inverses. Consequently

    Z_β ≥ exp(−96V) (c β^(−d/2))^(3V+1).

For the upper bound on Z_(β/2), retain only temporal faces in slabs 0 through L−2. Condition on the temporal links. Integrate spatial links backwards from slice L−1. Each link then occurs in exactly one remaining factor, whose integral is I_(β/2) by Haar invariance. Thus

    Z_(β/2) ≤ I_(β/2)^[3(V−L³)],
    log(Z_(β/2)/Z_β) ≤ B₁ V + (d/2)(3L³+1) log β ≤ B₂ V.                (2)

The tree count in the lower bound is essential to this comparison. Restricting all 4V links would leave an extensive log β loss.

**Spreading the partial change.** Set the coefficient to β/2 on S and β elsewhere, with partition function Z(S). The left side of (1) is Z(S)/Z_β. Here are the details ensuring that arbitrary adjacent or overlapping faces are covered.

Slice along one coordinate. Let W_t be multiplication by within-slice weights and K_t the crossing kernel after integrating the links in the slicing direction in slab t. Before this integration the kernel on spatial configurations A,B is a product over edges e of

    exp(−b_e) exp(b_e Re tr(A_e B_e*)/r),         b_e ∈ {β/2,β}.

Each factor is positive semidefinite by the real Gram inner product, tensor powers and the exponential series. Integrating the transverse vertex variables on one argument gives the gauge-averaging orthogonal projection. The kernel commutes with that projection by simultaneous vertex invariance, so K_t is positive semidefinite. It is bounded and Hilbert–Schmidt. Kernel composition and the Hilbert–Schmidt trace pairing give the periodic integral as the trace of the cyclic product of W_t^(1/2) K_t W_(t+1)^(1/2).

Apply Schatten Hölder with L equal exponents. Split each K_t into square roots and apply Hölder with exponents 2L. If T(W,K)=Tr[(W^(1/2) K W^(1/2))^L], each factor's L-norm is at most

    [T(W_t,K_t) T(W_(t+1),K_t)]^(1/(2L)).

Indeed the squared singular values of W^(1/2) K^(1/2) are the eigenvalues of W^(1/2) K W^(1/2). The powers are trace class for L≥4. Each T repeats the indicated slice and slab coefficients throughout that coordinate. Taking logs gives an upper bound by the average log partition function after choosing a uniform slab and a uniform endpoint to repeat. The expected number of changed faces is preserved, separately for within-slice and crossing faces.

Repeat on all four axes, preserving previously obtained translation symmetries. Each final pattern is empty or contains at least V changed faces. Its probability of being nonempty is at most |S|/V and its partition function is at most Z_(β/2) since prices are nonnegative. Subtract log Z_β and apply (2). This proves (1) with C=exp(B₂), increasing B₂ to be nonnegative if needed.

## 2. The action range along long connected sets

Join faces sharing a link. The degree is at most 4(6−1)=20. An animal is a connected set of faces. The imported tower count gives at most 2n·21^[2(n−1)] ≤ 2·882^n animals of size n≥1 through a given face. By (1) and Markov's inequality,

    Pr(Σ_{f∈S} X_f ≥ n t) ≤ (C exp(−t/2))^n                  for |S|=n.

Take t=2 log(1764 C). The probability of any such animal at a given root and size is at most 2·2^(−n).

**The low end.** Given all other links, one link has density proportional to exp(−βH), where H is a sum of six smooth prices. Its Hessian is uniformly bounded on the compact group, independently of the other links by compactness of the six staples. At a minimizer the gradient vanishes. Integrating on a ball of radius proportional to β^(−1/2) there bounds the normalized conditional density above by B β^(d/2). The map from this link to any one incident face product preserves Haar. The upper small-ball bound in the same chart gives

    Pr(X_f ≤ ε | all links except a chosen link of f) ≤ A₀ ε^(d/2)      (3)

for 0<ε≤1. For a set of m faces with no common links pairwise, apply (3) successively. At each step the other events are measurable off the chosen link. This requires no conditional independence between the chosen links.

In particular the hypothesis βθ²≤exp(−cβ) in `RgFlow.su2_cluster_weight_small_field` implies X≤exp(−cβ)/2 in its defining SU(2) control. Its single-face probability is O(exp(−3cβ/2)). The tower's deterministic estimate on that set cannot be used as a typical-field estimate.

If at least n/4 faces in an animal are below ε, a greedy selection gives at least n/84 pairwise link-disjoint such faces. Union over at most 2^n subsets. Choose ε so A₀ ε^(d/2) ≤ 3528^(−84). Including the rooted count, the bad probability is at most 2·2^(−n). If at least n/4 faces exceed 4t the earlier high-average event occurs. Summing both estimates over all 6V roots and n≥h≥1 gives

    Pr(some animal of size n≥h has fewer than n/2 faces in [ε,4t])
        ≤ 48 V 2^(−h).                                                    (4)

The two events counted above are slightly more inclusive than required. No change of the Wilson measure or of its normalization is needed.

## 3. Passing (4) through the calibrated sources

Use `WilsonBridge.wilsonFamily` → `YM/Extraction/LatticeFamily.seen` → `Family.O` in `YM/Source/Construction.lean`. This part uses the constructed family's `Makes` data. An arbitrary `WilsonFamily` with continuous insertions need not have polynomial growth.

Fix a token of degree b, vector v, reference level r₀ and N≥r₀. Put T equal to its cutoff transfer data and v₀=T.terminal.symm v. In `YM/Source/Insertion.lean`, `Makes.calibrated` supplies `TransferData.Based`. Its `reads` gives the reference coordinate v, `back` propagates to increasing levels and `bare_coord` identifies the last coordinate with v₀. Thus

    ‖v₀‖₁ ≤ ‖v‖₁ ∏_{m=r₀}^{N−1} columns(m+1) ≤ ‖v‖₁ D^(1/16).

Indeed `YM/RG/History.lean`, `Calendar.Fits.logCost` bounds the log of a sum dominating columns(m+1) by log(block m)/J(m+1)². All other terms are nonnegative by the stage bounds, J≥4, and the block product from zero is D by `YM/Lattice/Scale.lean`. In fact the product is D^o(1) since J tends to infinity.

In `initial` the prefactor is D^b. The inverse threshold is at most √hatBeta=O(√(1+log D)) by the calendar formulas. In `YM/Labels/Reference.lean`, `Frame.scaled` raises that inverse to the second grade of each coordinate. Let g be the largest such grade in this fixed frame. In `YM/Source/Local.lean`, `SectionData.evalC` is a fixed linear map into polynomials on a finite stencil. Bound each basis polynomial by its sum of absolute coefficients since all matrix entries have modulus at most one. The triangle inequality gives, uniformly in positions, fields and p,

    ‖O(N,p,v)‖∞ ≤ B_v D^(b+1/16) (1+log D)^(g/2).                        (5)

For a fixed test of arity a, the mesh factor D^(−4a) in `PublicWilson.smear` times the number of grid tuples is P^(4a). The test is bounded. At each fixed physical period the sum of absolute costs is therefore at most polynomial in D. This holds also for finite sums, products on two copies, translations by fixed lags and coefficients q, −(1+q), 1 for the three-return combination qR_n−(1+q)R_(n+1)+R_(n+2) = qD_n−D_(n+1), with D_n=R_n−R_(n+1).

Use h=⌈√D⌉ in (4). For each such fixed expression the absolute error from dropping the exceptional fields in either replica is at most B D^k 2^(−⌈√D⌉) → 0, absorbing V=P⁴D⁴ and log powers into k. Equivalently, the ordered limit of the expression is unchanged by this truncation whenever it exists. Keep the original normalization. If using exact mask cancellations, perform those first and then truncate the surviving sum, whose mask indicators are bounded by one. A global truncation imposed before a local swap could break that symmetry.

Mesh is taken first, then volume, then any subsequent fixed-test approximation limits. This gives no estimate uniform in a moving word, bump or selector and no relative bound by D_n. In particular, a common microscopic representation of arbitrary actor words is not inferred from (5).

## 4. Differentiating the weights

For a bounded, fixed insertion f define Z_f(z) by integrating f times exp(−Σ_p (1+z_p) X_p) against the prior. Keep f fixed while changing the coefficients. For distinct faces in S, differentiation under this finite compact integral gives

    ∂_S Z_f(0) / Z_β = (−1)^|S| E_β[f ∏_{p∈S} X_p].

For forward steps u≥0 in these coordinates the corresponding mixed finite difference divided by Z_β is (−1)^|S| E_β[f ∏(1−exp(−uX_p))]. Since 0≤1−exp(−ux)≤ux≤2u exp(x/2) for x≥0, (1) bounds their absolute values by ‖f‖∞(2C)^|S| and ‖f‖∞(2uC)^|S| respectively. Summing the second over rooted connected supports of size n costs at most

    2 ‖f‖∞ (1764 u C)^n.

Thus small increments u≤1/(3528 C) are summable on these supports. These are derivatives or differences of the numerator with the original denominator fixed. Differentiating a normalized expectation introduces the denominator derivatives and connected correlations. The underlying interacting law can couple disconnected sets of marks. A product estimate for the marks alone does not force a connected path of marks between observables.

## 5. Rooted cycles are typical in the forest mask

Let U,U′ be independent Wilson fields. Conditionally close each face p independently with probability exp(−4β+X_p(U)+X_p(U′)), exactly the inactive probability of the positive two-copy expansion. For any k specified distinct faces S,

    Pr(S closed) = (E_β ∏_{p∈S} exp(X_p−2β))² ≤ (C² exp(−2β))^k.       (6)

This follows from X_p≤2β, hence X_p−2β≤X_p/2−β, and (1). It covers arbitrary slabs and orientations simultaneously.

**Cells.** Take the unit four-cube based at each site. It has 24 square faces, and each face belongs to four such cells. Call a cell good if all 24 faces are active. Within it the faces are connected by shared links. For example, the six faces based at the anchor are connected through the four outgoing edges, and any translated face can shed a transverse offset by crossing an incident side face. Adjacent cells share six faces. A good cell at time t includes the four temporal faces above its base spatial (1,2) square, whose projections form a cycle in slab t.

For k specified distinct bad cells choose one closed witness face per cell. There are at most 24^k choices and at least k/4 distinct witnesses. For C² exp(−2β)≤1, (6) gives

    Pr(all k cells bad) ≤ ρ^k,         ρ = 24 C^(1/2) exp(−β/2).            (7)

**A strip of fixed width.** Fix an integer K>2/s. Eventually L>K+1. From a chosen site run a strip of cells of length a+1≤L in a coordinate direction, with K columns in any other direction. Label rows 0,…,a and columns 0,…,K−1. The strip has distinct sites even when it wraps. Require full good initial and final rows. For each t require fewer than K bad cells in rows max(0,t−K),…,t taken together. A union bound gives failure probability at most

    2Kρ + L binom(K(K+1),K) ρ^K  → 0                                    (8)

at each fixed P by β/log D→s. An interval of at most K+1 rows then has a full good column. For t≥K at least one of the preceding K rows is entirely good. For smaller t use row zero. Inductively the root reaches some good cell in each row t by moving across that prior full row and along a full column. In the full last row it reaches column zero. The proof uses no independent percolation assumption.

Choose any two specified lattice links, allowed to move deterministically with D. Join their base sites by at most four such strips, each advancing by the positive residue of the required coordinate difference. Add a time strip of L rows from the first site. The union bound for these at most five strips tends to zero by (8). Good cells at the common endpoints connect their components, and contain active faces incident on the specified links. The time strip gives a cycle in every slab of that same component. This proves the claimed rooted result, uniformly over the chosen pair at each fixed P. It does not require a simultaneous event for all pairs.

**Absolute differences.** For a sharper diagnostic use two scaled plaquettes X_f,X_g at arbitrary separation. Their replica differences stay sizeable even on this rooted event. Choose T large enough that C exp(−T/2)≤1/8. For any 0≤a≤T and 0<δ≤1, the one-link density argument of (3) gives

    Pr(|X_f−a|≤δ) ≤ B_T δ

for large β. Indeed, near I the price has a nondegenerate minimum. In smooth local coordinates it is the squared radius, with bounded Haar density. The annulus has Haar mass bounded by a constant times β^(−d/2) times [(a+δ)^(d/2)−max(0,a−δ)^(d/2)]. This difference is O_T(δ) since d≥2. Multiply by the conditional density bound. Condition on U′ and use (1) on its tail above T. For B_T δ≤1/8, the chance that the absolute difference at f is ≤δ is at most 1/4, and likewise at g. With probability at least 1/2 both exceed δ. Intersect with the rooted event E for links of f and g and with the good-field event A of (4) for both copies. Their complements have probability o(1), so

    E[1_E 1_A |X_f(U)−X_f(U′)| |X_g(U)−X_g(U′)|] ≥ δ²(1/2−o(1)).

This lower bound concerns the absolute integrand **before** averaging within masks. It does not bound the absolute value of the signed integral from below. The diagnostic plaquettes depend on the cutoff and are not asserted to be a fixed continuum actor.

## 6. Verification and precise remaining obligation

[WilsonAnimals.lean](openai/WilsonAnimals.lean) imports the actual PACLAND count. With PACLAND's built library on LEAN_PATH run `lean -j 3 WilsonAnimals.lean`. Linux Lean 4.35.0 eb6cafb7, mathlib 56a00585. The local `AnimalsBound.lean` matched integration a6b61322 byte for byte. All eleven axiom queries passed, ten new and one imported. `straight` and `strip_cover` use [propext, Quot.sound]. The imported count, `hot_bound`, `rooted_sum`, `hot_root`, `increment_bound`, `increment_root`, `polynomial_tail`, `closed_single` and `closed_joint` use [propext, Classical.choice, Quot.sound]. No sorryAx.

The Lean probability arguments take `Moment`, including (1), where used. The partition function comparison, the Wilson instantiation, the small-ball arguments, source calibration bounds and assembly of the mask geometry remain mathematical arguments here. There is no native 4.32 replay claim. Run `python3 -O check_wilson_animals.py` for independent finite geometry checks on L=4,5 and enumeration of 344064 strip patterns with a full initial row. All 1418 satisfying the window condition passed reachability. Finite checks do not certify the asymptotic argument.

For `mean_phase_target` in [MeanPhase.lean](openai/MeanPhase.lean), the missing input remains `avg`. With D_n the phase mean of the drop, establish D_(n+1) ≤ exp(−M)² D_n for a single M>0 per constructed theory, every actor word and every lag. The estimate needed on the surviving signed contributions is relative at physical separation. Neither (4) nor (8) establishes it. The earlier PacketNative and CommonPlant native replay requests are separate.
