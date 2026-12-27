# The residual kernel is not finitely generated

27 December 2026 · Continuation of [the deck and kernel splitting](DECK-ORIGIN-AND-KERNEL.md) at `95f0d0e3`. All words here use the based generators of presentation 0. The other four presentations inherit the statements by transport of the maps.

## Result

Keep the [flat family](FLAT-HOLONOMY.md) ρₜ and the quotient π onto the free product of four involutions. Write

    N = ker ρ₂,      J = ker(δ,ρ₂),      K = ker(π,ρ₂),      R = ℤ[1/1105].

We have K ⊆ J ⊆ N, and J ≅ K ⋊ F₁₇. The splitting alone only gave infinitude of K.

**Theorem.** For each L in {K,J,N} and every integer n ≥ 1, the abelian group γₙ(L)/γₙ₊₁(L) admits a quotient isomorphic to the additive group R³. Here γ₁(L) = L and γₙ₊₁(L) = [L,γₙ(L)]. In particular none of K, J or N is finitely generated. The lower central series of each decreases strictly at every finite stage.

The identification of the quotient with R³ is up to an R-basis. We do not identify the full abelianization, claim an equality of embedded lattices, decide finite *normal* generation in G or assert trivial intersection of the lower central series.

## 1. Finding an additive measurement

The presentation is fixed while t varies. A raw edge is the quaternion polynomial in [flat_holonomy.py](flat_holonomy.py) divided by its positive Euclidean length. Each polynomial is nonzero near 2. At 2 its squared length is 5, 13 or 17. Tree paths give the based generators. The 36 signed face products are scalar polynomial identities. Their unnormalised values at 0 are +1, and the factors never vanish for real t, so the sign is positive. In particular evaluation on a word is independent of its representative in G.

For x in N write ρ₂₊ᵤ(x) = 1 + u D(x) + O(u²). Then D is additive on N by the product rule, and

    D(g x g⁻¹) = Ad(ρ₂(g)) D(x)          (g in G).

Use the three imaginary coordinates of a quaternion. For a polynomial numerator q the right logarithmic derivative is Im(q′ conjugate(q))/normSq(q). This eliminates square roots even for a single generator. Normalization only changes the scalar part before the imaginary projection.

Let w = [−7,−14,20,1] denote the four-letter seed and use the commutator xyx⁻¹y⁻¹. The shorter witness z = [w,g₁] is in K because ρ₂(w) = 1 and π(g₁) = 1. In based letters it is [−7,−14,20,1,−20,14,7,−1]. Direct evaluation gives

    3757 D(z) = (−1872, 2304, 4176).

Two further words in K have scaled columns (1872,−2304,4176) and (2304,1872,4176). [lower_central_jets.py](lower_central_jets.py) lists the words and verifies the three columns independently using polynomial multiplication. The determinant after scaling all columns by 3757 is 73,604,505,600. In particular D(K) spans ℚ³. This uses derivatives of the **representation** at 2, without differentiating any membership condition in K.

## 2. Why finite generators are impossible

Let A(x) = [11] x [11]⁻¹ and B(x) = [−15,−13,−27] x [−15,−13,−27]⁻¹, with the bracketed lists here denoting words. They preserve all three normal subgroups. Put (X,f,Z) = D. At t=2 the conjugating numerators are (−7,20,20,16) and (−7,−20,20,−16), both of norm squared 1105. Their adjoint middle rows give

    1105 f(Ax) =   576 X(x) − 207 f(x) + 920 Z(x)
    1105 f(Bx) = − 576 X(x) − 207 f(x) − 920 Z(x).

Consequently f(A(x)B(x)) = (−414/1105) f(x). Since 371(−414) + 139(1105) = 1, define

    T(x) = (A(x)B(x))^371 x^139.

Then f(T(x)) = f(x)/1105. This is a word operation, with no need for T to be a homomorphism. Starting at z yields the strictly positive values 2304/(3757·1105ⁿ) for every n ≥ 0. On any finitely generated group a rational additive character has bounded denominators, by clearing denominators on the generators. The displayed values contradict that conclusion. This proves the finite-generation assertion independently of the argument below.

The [standalone Lean module](../../../../pacland-proof/PaclandProof/ResidualKernel.lean) checks the implication from an additive coordinate, the two displayed rows and the witness value. Its abstract section lemma also verifies that lifting all 17 free generators gives an injective section. The concrete adjoint and word checks are in [residual_jet.py](residual_jet.py) and [free_deck.py](free_deck.py).

## 3. All lower central degrees

Write u = t−2. Products of elements with expansions starting at degrees a and b have commutator

    [1 + uᵃ v + O(uᵃ⁺¹), 1 + uᵇ w + O(uᵇ⁺¹)]
        = 1 + uᵃ⁺ᵇ (v w − w v) + O(uᵃ⁺ᵇ⁺¹).

Indeed subtract the two products in opposite orders and multiply on the right by the two inverses in the commutator order. The leading imaginary coefficient is 2 v × w. Induction gives ρ₂₊ᵤ(x) = 1 + uⁿ Dₙ(x) + O(uⁿ⁺¹) on γₙ(L). This defines an additive character into three coordinates, zero on γₙ₊₁(L). It transforms under conjugation by g in G by the same Ad(ρ₂(g)), since γₙ(L) is characteristic in a normal subgroup.

At each degree, write the **entire word** with unnormalised polynomial numerator q, using conjugates for inverse letters. Its value q(2) is a positive integer scalar whose square is a product of 5, 13 and 17. All imaginary coefficients below n vanish. Therefore Dₙ is the integer coefficient of uⁿ in the imaginary part divided by that scalar. This proves the containment in R³ without introducing powers of 2 from a Taylor expansion of the normalization.

The determinant from §1 proves full rational span in degree one. If the spans in degrees 1 and n are both ℚ³, their cross products span ℚ³ by bilinearity and the three coordinate basis identities. Commutators realize those products with the factor 2, so the span is full at n+1.

For the integral statement take the 24 images of generator 11 under the certified substitutions. Let Uᵢ be their rotations at 2. Direct rational matrix addition in the checker gives

    1105 Σ Uᵢ = −7272 I,        (−463)(−7272) − 3047·1105 = 1.

The rotations act on Dₙ(γₙ(L)) by conjugation inside G. Summing the rotated vectors and using the displayed integer combination gives division of the **whole vector** by 1105. Thus the image is an R-submodule of R³. The localization R of ℤ is a principal ideal domain. For example any ideal is generated by its intersection with ℤ after extending scalars, since its denominators are units. A submodule of R³ is free of rank at most three by projection onto a coordinate, splitting off a generator of the image ideal, and induction on the remaining coordinates. Full rational span forces rank three. The resulting quotient is R³ as claimed. ∎

This says more than unbounded lower central length. Even the abelian factors at arbitrarily deep levels require infinitely many generators. The direct checks through degree eight below are tests of the formula. The induction is what proves the unrestricted statement.

## 4. What can see this kernel?

**Proposition.** For every integer t ≥ 3, ρₜ(K) is dense in SU(2). For any finite collection of distinct such t, the simultaneous image is dense in the full product. This is a statement about possible representations. It does not choose a physical slope or mark any prime.

Write a = 1+t−t². Generators 1 and 10 have numerators (a,t,−t,t) and (a,−t,−t,t). The squared trace is 4a²/(a²+3t²). If integral, then a²+3t² divides 4a², hence divides 12 because gcd(a,t)=1 and gcd(a²+3t²,a²) divides 3. But a²+3t² > 12. A finite-order unitary has algebraic-integer trace, so neither element has finite order. Their two axes differ. The closures of their powers contain the two circles, whose tangent vectors and bracket span the imaginary quaternions. This gives density of ρₜ(G).

For the raw numerator of the based w the first two imaginary coordinates sum to

    2t(t−2)(t+1)² (5t⁴+2t³−12t²−6t−1).

It is strictly positive for t ≥ 3, as seen by expanding in t−3. The axis of generator 1 has its first two coordinates summing to zero. Hence ρₜ(w) does not commute with ρₜ(g₁). They cannot anticommute either, since the scalar part of g₁ is nonzero and conjugation preserves it. Thus ρₜ(z) is noncentral. The closure of ρₜ(K) is normal in SU(2). It contains the conjugacy class of this noncentral element. Differentiating that class after translating it to the identity gives a nonzero tangent vector, whose rotations span the Lie algebra. This proves the one-factor statement.

For simultaneous separation, take the closed image of K in a finite product and its Lie algebra V. Each coordinate projection is onto at Lie-algebra level: the projected group is compact and dense, hence surjective, and the differential of a surjective Lie group homomorphism is surjective. V is stable under the diagonal tuple of adjoint rotations given by generator 1. In coordinate t the two nontrivial complex eigenvalues are a conjugate pair whose sum is 4a²/(a²+3t²) − 2. These sums are strictly increasing for t ≥ 3 since |a|/t = t−1−1/t increases. For a chosen coordinate apply to V the polynomial in that operator consisting of (X−1) times the quadratic factors for all the other pairs. It kills all other coordinates, and is invertible on the plane perpendicular to the chosen axis. Thus V contains that plane supported on that single coordinate. Brackets give the axis. Doing this in every coordinate gives the whole Lie algebra, and connectedness gives the full product. ∎

In particular a single word in K can simultaneously approximate any prescribed finite list of SU(2) values at those slopes while remaining exactly invisible at slope 2 and under π. Approximation is not exact interpolation.

## 5. Replay and next calculation

From the repository root run

```sh
(cd pacland-proof && lake env lean PaclandProof/ResidualKernel.lean)
cd scripts/h-reconstruction/results/deck-prime-bridge
python3 verify.py
python3 deck_origin.py
python3 free_deck.py
python3 free_deck.py --export | cmp - free_section.json
python3 residual_jet.py
python3 lower_central_jets.py
```

Lean 4.35.0 checked the standalone module using the cached Mathlib environment. The five axiom reports contain only subsets of propext, Classical.choice and Quot.sound. No full PACLAND build or Lean formalisation of the concrete quaternion calculations is claimed. The exact Python checks cover the zeroth and first order relators, both adjoint rows, the 24-rotation sum, the polynomial identities, 28 sample slopes and 63 truncated bracket identities through degree eight. The group and analytic arguments above are paper proofs.

The next question is how much of K survives **every** coefficient. Intersect the kernels of the full family, keeping π fixed. A polynomial identity in the parameter would certify such a word. It would still require an independent proof that the word is nontrivial in G. The first derivative alone cannot answer this. No independent prime marking was found by this computation.
