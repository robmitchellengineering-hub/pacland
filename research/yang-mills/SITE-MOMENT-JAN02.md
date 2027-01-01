# From one Wilson partition ratio to the joint action moment by site reflections

2 January 2027. This replaces the Schatten–Hölder dissemination in [Wilson animals §1](WILSON-ANIMALS-JAN01.md) on sides divisible by four. It also gives a compact-group ball argument requiring no asymptotic chart calculation. The public family has L=PD with 4 dividing P. The written argument below covers these sides. The Lean result is **conditional on three Wilson-specific inputs**, listed at the end.

## Statement

Use the exact `wilsonLaw` in upstream `PublicWilson.lean` at 319ecd5274241200b27bb5b143a59133fd670ea6, with the probability Haar of the matrix image. Let ℓ(g)=1−Re tr(g)/r, X_f=βℓ(U_f), V=L⁴, L=4n>0, β≥2 and log β≤L. Write Z_b for the full partition at coupling b. For every set S of distinct oriented faces (one orientation per square), write

    F(S) = E_β exp(½ Σ_{f∈S} X_f).

There are constants A,B≥0 depending only on the fixed image for which

    F(S) ≤ C^|S|,       C = exp(256(96+3A+4B)).

The constants are deliberately loose. This statement suffices for `WilsonAnimals.Moment` and hence the occupation estimate built on it. It is an upper bound on fluctuations and supplies no lower bound on the signed defect.

## 1. A single full tilt

Write dist(u,v)=‖u−v‖_F/√(2r), so dist(g,1)²=ℓ(g). This is a bi-invariant metric on the image. Let ρ=β^(−1/2), p=Haar(B(1,ρ)) for closed balls and b=−log p. The image lies in a real Euclidean space of dimension d=2r² after rescaling. A maximal subset of a radius-R ball with pairwise distances >ρ has at most (1+2R/ρ)^d points by disjoint ambient balls of radius ρ/2. The corresponding closed ρ-balls cover, and all have the same group mass p.

The diameter is at most √2. Thus b≤d log(1+2√(2β))≤BL for B=d(log(1+2√2)+1/2). For k≥0 the shell with kρ≤dist(g,1)<(k+1)ρ has mass ≤(2k+3)^d p. Consequently

    I = ∫ exp(−βℓ(g)/2) dg ≤ p Σ_{k≥0} (2k+3)^d exp(−k²/2) = p exp(A).

The convergent positive series defines exp(A), with no dependence on L or β. The same ball p therefore pays for the upper and lower estimates, even for a disconnected image.

* Lower bound. Fix a spanning tree. Conditional on its links under product Haar, gauge the tree to identity. The 3V+1 other links remain independent Haar. Restrict them to the ρ-ball. By the triangle inequality each face has price ≤16/β. There are 6V faces. Thus log Z_β≥−96V−(3V+1)b.
* Upper bound. In Z_(β/2) keep only temporal-spatial faces of slabs 0,…,L−2. Removing other factors increases the integral. Fix temporal links and integrate spatial links from the last slice backwards. At each integration the link belongs to a single remaining factor and gives I. Hence log Z_(β/2)≤3(V−L³)(A−b).

The full tilt has log F(all)=log Z_(β/2)−log Z_β≤(96+3A+4B)V. The cancellation of the extensive b terms is crucial. `PublicMoment.half_ratio` proves the exact full-tilt equality for the public law. `SiteMoment.total_cost` checks the volume arithmetic from the two partition estimates.

## 2. Site cuts only

Take an axis j with opposite site planes at p and p+L/2. A face along j is based at x_j and its mirror is based at 2p−x_j−1. For a face perpendicular to j the mirror is based at 2p−x_j. Holonomies transform by conjugation and possibly inversion, preserving the real trace. Retain the side 0<(p−x_j mod L)≤L/2. A perpendicular face exactly on either plane maps to itself. A crossing face belongs wholly to one slab.

Form S₊ by copying the retained pattern into the reflected half, and S₋ by copying the other half. The two counts sum to 2|S|. For the normalized tilted weights,

    F(S₊) = ∫ f²,        F(S) = ∫ fg,        F(S₋) = ∫ g².                 (1)

Here the outer integral uses just the product Haar of the two boundary slices. To see this, keep the links tangent to those slices as the boundary. The remaining links split into independent open halves under the prior, including links perpendicular to the planes on their respective sides. Identify the second half by reflection and invert reversed links. Haar is preserved. Allocate each boundary face's tilted weight equally by square root to the two halves. Allocate Z_β^(−1/2) to each. Integrating each half at fixed boundary gives f and g. The marked boundary faces occur in all three patterns, so the same boundary factors work for all three integrals. This explains precisely why a site cut works with arbitrary markings. No crossing interaction has been separated into a product of private factors.

The upstream file `YM/Slice/Independent.lean` has the product coordinates and `board` measure preservation. `YM/Slice/Gate.lean` has the site case `wall`. The strict-interior positivity theorem alone cannot swallow marked boundary faces. They must be split as above. The remaining Lean work here is the weighted pullback to those coordinates. `product_gram` handles the Fubini step once the products are supplied.

## 3. Disseminating a maximizer

Put a=256(96+3A+4B). Choose a pattern maximizing log F(S)−a|S| among all subsets. If empty, the maximum is zero. Otherwise take a marked root face. By (1), Cauchy–Schwarz and the count identity, the mean of the two copied scores dominates the original. Both copies must therefore also maximize.

From the root build an n×n×n×n grid, with stride 1 in axes parallel to the face and 2 in the other axes. To extend a filled grid by one layer along j, write o for the root coordinate, k for the last filled index and s for the stride. Reflect in the site plane p=o+sk+1. A parallel face has center o+k+1/2 and its copy has center o+k+3/2. A perpendicular face has center o+2k and its copy has center o+2k+2. The previous layers survive because sk+1≤L/2. Taking the corresponding maximizing copy fills the next layer. Repeat in every direction. There are n⁴ distinct faces in the resulting maximizing pattern.

Since all X_f≥0, F(T)≤F(all) for every T. The filled maximizer has score ≤(96+3A+4B)L⁴−a n⁴=0. This proves the joint estimate. There is no entropy factor growing with |S| beyond the constant C, and no analyticity assumption about the normalized partition function.

## 4. Verification boundary and handoff

* [SiteMoment.lean](openai/SiteMoment.lean) proves Gram Cauchy–Schwarz, equality of maximizing scores, box filling, joint-moment assembly, partition-cost algebra and the product-integral identity.
* [WilsonFold.lean](openai/WilsonFold.lean) implements the actual modular reflection including the different base of a reversed slab face, cardinality conservation and the geometric layer step on the four-torus.
* [PublicMoment.lean](openai/PublicMoment.lean) imports upstream PublicWilson and YM.Gauge.MatrixGroup. It proves normalization of the public law, reweighting, the full-tilt ratio, and the conditional `public_moment` on the same law. In particular the integrability and nonnegativity clauses are proved here.

The next formalization obligations are **FoldGram** in (1) for the specific tilted measures, the **tree lower bound** and the **slab upper bound**, including the choice of A,B,b above. These are proved on paper above. No unconditional Lean instance is claimed. The new Lean files print 17 clean axiom reports on Linux Lean 4.35.0 with the cached PACLAND library. No new native 4.32 replay. Use [the replay script](openai/run_site_moment.sh) with the PACLAND libraries on LEAN_PATH and the pinned upstream submission directory as its argument.
