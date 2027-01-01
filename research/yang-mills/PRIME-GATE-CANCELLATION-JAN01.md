# Prime H cancellation on the coupled Wilson array

1 January 2027 · Integration branch · Estimate B remains open

The useful arithmetic data are the four **real rotations** attached to the prime norms. Positive combinations of their powers give exact zero Fourier coefficients. This permits an explicit finite sum for all three normalized Wilson returns at once, with an error smaller than every inverse power of the mesh denominator for each fixed calibrated test. An independent exchange symmetry removes entire sectors before taking absolute values. The remaining terms have an explicit signed transfer formula.

The mathematical arguments below distinguish the gate integration from exchange symmetry and from physical decay. The last section records the exact checks.

## 1. A filter that works over the reals

I used the [gate table at 9e485f56](https://github.com/robmitchellengineering-hub/pacland/blob/9e485f568c192af89f1d6d34a388773ebbf4c5a6/src/pacland/h_gate.py) and the signed-axis convention of [H on Wilson cuts](H-WILSON-GATES-JAN01.md). For norms 5, 13, 17, 29 use (a,b)=(1,2),(3,2),(4,1),(5,2), respectively. Set z_p=(a+bi)²/p. These unit complex numbers have rational entries and are rotations on a quaternion circle.

**Countercheck.** At auxiliary prime 13 the squared norm-5 gate has modular order six. Over the reals the equally weighted mean of its powers from 0 to 5 is (451−418i)/9375. This rules out carrying over a zero from the residue cycle.

For a desired positive frequency m choose a power u of one of the four z_p with c=Re(u^m)<0. This search terminates. Already z_5 has infinite order because twice its real part is −6/5, which cannot be a rational algebraic integer. Thus powers of z_5^m are dense on the circle. Put masses

    −c/(1−c) at 1,       1/[2(1−c)] at u and at its inverse.

They are positive, have total one and kill both ±m. Convolve such rules to kill any prescribed finite band. Each coefficient is a product and one factor vanishes. No approximation to a root of unity, signed importance weights or assumption about modular equidistribution is needed. This construction also applies with a nonfaithful circle parametrization by simply using the integer frequencies in the parametrization.

For the first three frequencies together a smaller rule uses all four primes. Use a point and its inverse with half the indicated pair mass each.

| Norm p | Power of z_p | Real part | Pair mass |
|---|---|---|---|
| 5 | 1 | −3/5 | 375686125/1073473536 |
| 13 | 1 | 5/13 | 45026062783/178637916160 |
| 17 | 1 | 15/17 | 8080504447/29800106160 |
| 29 | 4 | −703919/707281 | 101544842779969614767/800709511017842011904 |

These masses integrate 1, x, 2x²−1, 4x³−3x to 1, 0, 0, 0 exactly. Inversion kills the sine terms. The product of this eight-point rule on two perpendicular quaternion circles integrates all degree ≤3 polynomials on SU(2). Indeed, for independent points (a,b),(c,d) the product has coordinates (ac,bc,ad,bd). Odd moments vanish, and the second moment matrix is I/4, as for uniform S³.

## 2. Positive finite integration for the public groups

Here is a construction for any polynomial degree k on the compact simple matrix image G in `PublicTheory.lean`. The general rule may require real group-dependent embeddings and weights. The small rational rule above is only the explicit degree-three SU(2) instance.

Work first on G⁰. Choose a root SU(2) homomorphism and a circle with nonzero derivative, as in the earlier H construction. The span of its adjoint orbit is an ideal and hence the full Lie algebra. Pick d conjugates with independent tangents, d=dim G. Denote their circle maps by h_j. Let ν be the law of the ordered product of the d circles with independent uniform angles. In local coordinates the product has invertible derivative at zero, so ν dominates a positive constant times Haar restricted to a symmetric identity neighborhood U.

Some convolution power dominates η times full probability Haar for η>0. Indeed the increasing powers of U exhaust the connected group, and compactness gives a finite covering power. The convolution of sufficiently many indicators of U is continuous and strictly positive everywhere by the open neighborhood factorization. Its minimum is positive. Writing this convolution minorization for ν and iterating the residual probability part, for any δ>0 a product of sufficiently many cycles has law σ with

    |σ(f)−Haar(f)| ≤ δ ‖f‖∞

for bounded f. These are auxiliary group products, with no identification of their step count with Euclidean time.

Let V_k be the real span of restrictions of polynomials of degree ≤k in the real and imaginary entries of the fixed representation. It contains 1 and is translation invariant. Use an orthonormal Haar basis collected into a column Φ with first coordinate 1. Write M=dim V_k. Then ‖Φ(g)‖²=M everywhere by translation invariance and integration. Fix δ≤1/(4M).

Each h_j is a circle representation with finitely many integral weights. Write J for the maximum absolute weight. A polynomial of degree ≤2k on the product restricts in each individual angle to frequencies of magnitude ≤2kJ. Replace each angle by the rule of §1 for that band. This gives a finite positive measure μ on gate words agreeing with σ on V_(2k). **To obtain exact Haar moments**, set

    B = μ(Φ Φᵀ),     v = Haar(Φ)−μ(Φ),     a = B⁻¹v.

Testing on unit vectors gives ‖B−I‖≤Mδ and ‖v‖≤√M δ. Thus ‖a‖≤2√M δ. Multiply each atom mass by 1+Φ(g)ᵀa, which lies in [1/2,3/2]. The new moments are μ(Φ)+Ba=Haar(Φ), including total mass one. This corrects for the fact that a finite product of circle projections need not be Haar. For G with several components use a uniform mixture over fixed coset representatives times this rule. Translates preserve V_k. The extra representatives are essential in that case.

A rule can be reduced to at most M nodes on the identity component by eliminating linear dependences among its Φ columns while preserving positivity and moments. This gives an existence and construction argument. The search for powers and the full lattice tensor contraction have no practical runtime guarantee here.

## 3. Why the normalization survives at physical mesh

Use the *same* lattice, coupling, Haar prior and insertions as in [Wilson animals §§1–3](WILSON-ANIMALS-JAN01.md), upstream 319ecd5274241200b27bb5b143a59133fd670ea6. Put D=mesh denominator, P=physical period, L=PD. Write t(g)=Re tr(g)/r for matrix size r. In each face weight use

    w(g)   = exp(−2β) exp(β(1+t(g))),
    w_K(g) = exp(−2β) Σ_{j=0}^K [β(1+t(g))]^j/j!.

For β≥0 and K≥4eβ, the relative error is at most 2^(−K). Indeed the exponential argument u is between 0 and 2β, and u^j/j! ≤ (eu/j)^j ≤ 2^(−j) for every j>K. Sum this tail and use exp(u)≥1. Both face weights are strictly positive. Writing W and W_K for their full products, with N=6L⁴, gives

    0 ≤ W−W_K ≤ δ W,      δ = N 2^(−K).

For any fixed signed observable f with ‖f‖∞≤B, the differences of the raw numerators and of the partition functions are bounded by BδZ and δZ. Since |numerator_K|≤B Z_K, the **normalized** error is ≤2Bδ, even if Z is tiny. Apply directly to the common signed three-return expression, keeping its coefficients and shared partition function.

Each link occurs in six faces. A fixed finite preparation and its reflected translates have polynomial degree per link bounded by some b independent of the mesh, from the fixed basis polynomials in `SectionData.evalC`. The coefficients and number of summands can depend on D. By the calibration argument in [Wilson animals §3](WILSON-ANIMALS-JAN01.md), the total absolute cost B grows at most polynomially at fixed tests and physical period. Use the same positive rule of §2 of degree 6K+b on every link for the numerator and denominator. Iterated polynomial exactness gives their truncated Haar integrals **exactly**, including terms sharing links. For

    K = ceil(4eβ + log²(D+1))

the normalized error beats every inverse power of D at fixed P. The calibrated trajectory has β=O(log D), so the required polynomial degree is O(log² D) for each fixed preparation. The mesh limit is taken before volume and any later fixed-test approximation. There is no assertion of uniformity for a word or selector changing with the mesh.

This is how the gates act on the actual weighted problem. Applying the raw unweighted gate average to a normalized Wilson observable would in general change its expectation. Here the rule integrates the weight together with the insertion, and the same rule integrates the denominator. In a circle expansion prior to the moment correction, individual nonzero frequencies in the band disappear. After correction it is the full Haar moment equality that guarantees cancellation. In particular, at a link a tensor without any invariant vector integrates to zero, since averaging a unitary representation projects onto its invariants. Neutral combinations can survive.

## 4. Exact exchange cancellation before absolute values

Use the finite rule above, with identical atoms and masses on all links. Let T be the symmetric time transfer matrix with square roots of spatial weights and slice prior masses at its two ends. Sum temporal links inside each slab. The temporal sum equals the Haar integral by the degree bound. The matrix is positive semidefinite. Before vertex averaging the crossing kernel is a product of positive kernels, since 1+t(AB*) is a constant plus a real Gram kernel and all Taylor coefficients are nonnegative. Temporal Haar averaging is the gauge projection commuting with that kernel by simultaneous gauge invariance. Evaluate the resulting positive kernel on the discrete spatial configurations and multiply on both sides by the positive diagonal factors. This argument uses the continuous projection **before** restricting the spatial variables. A discrete node set need not be stable under gauge rotations. The partition function is Tr(T^L).

In two identical copies write S for the exchange, P±=(I±S)/2 and U=T⊗T. A slab of h steps containing an insertion has matrix A. Its replica difference has matrix

    B = A⊗T^h − T^h⊗A.

Then SU=US and SB=−BS. Consequently P± U^n B P±=0. The other observable has the same exchange property on its own slab. The covariance identity 2 Cov(f,g)=E[(f−f′)(g−g′)] now cancels both same-parity sectors exactly. Only the opposite-parity terms on the two arcs remain. In particular, the leading symmetric vacuum pair cannot travel on both arcs. No probability of a rare connection is required. This symmetry holds for any identical copies. The prime rules make the finite evaluation compatible with the coupled law.

## 5. The signed remainder for the same preparation

Use one fixed common future preparation, with stencils strictly interior, and its reflected adjoint. The placement and ordered-limit requirements are described in [H on Wilson cuts §1](H-WILSON-GATES-JAN01.md). Choose a slab of h steps around the preparation and keep the two empty arcs of lengths a,b at lag zero with b≥2D. Translation by one unit shifts by D sites. With a common matrix A containing the full linear combination, the three returns are

    R_k = Tr(A* T^(a+kD) A T^(b−kD)) / Tr(T^L),       k=0,1,2.
    2h+a+b=L.

The conjugation and reflection give A*. Compact future supports allow room for both shifts at sufficiently large fixed period. One needs translates of the same preparation for this formula. Arbitrary separately chosen three tests would not suffice. In an orthonormal eigenbasis of T, with eigenvalues λ_i≥0, set

    x_i=λ_i^D,   y_j=λ_j^D,
    w_ij=|A_ij|² λ_i^a λ_j^(b−2D) / Tr(T^L) ≥ 0.

Then R_k=Σ w_ij x_i^k y_j^(2−k) with zeroth powers equal to one. One may rescale T and A by corresponding powers of a common scalar. For 0<q<1, the exact violation of the desired inequality is

    (R₁−R₂)−q(R₀−R₁) = Σ w_ij (y_j−x_i)(x_i−q y_j).                  (1)

Equal levels cancel. Pairs with x_i≥y_j or x_i≤q y_j have nonpositive sign. This includes the periodic return in the reverse direction. There is no need to divide by zero eigenvalues, assume a simple vacuum, or discard the backward arc.

For 0<ε<(1−q)/2, let H_ε be the sum of w_ij y_j² over pairs with y_j>0 and

    q+ε ≤ x_i/y_j ≤ 1−ε.

Completing the square inside this interval and bounding one small factor near either endpoint gives

    (1) ≤ ε(1−q) R₀ + (1−q)² H_ε / 4.                              (2)

This separates arbitrarily close levels from the interior. In particular, a large weight exactly at equality cannot itself violate the desired sign. If H_ε vanishes in the ordered limits for every fixed ε and common preparation at one q per theory, (2) suffices by boundedness of the limiting R₀ and then ε↓0. That condition may be stronger than necessary, since (1) retains negative terms. **No such bound on H_ε or on the full signed remainder has been obtained.** A Haar gate gap does not give a physical transfer gap.

The target from [CommonPlant.lean](openai/CommonPlant.lean) is `bound` with q=exp(−M)² and a single M>0. The verified [MeanPhase.lean](openai/MeanPhase.lean) endpoint requires `avg` on all actor words and lags. The finite calculation treats common preparations. It does not certify the pending native CommonPlant bridge or identify arbitrary moving sources.

## 6. Reproducing and auditing the claims

From the integration root with SymPy and a mathlib Lean environment, respectively, run

    PYTHONPATH=src python3 -m pacland.sextant verify h-prime-wilson-filter
    PYTHONPATH=src python3 -O research/yang-mills/check_prime_cancellation.py
    lean -j 3 research/yang-mills/openai/PrimeCancellation.lean

[The reusable Python filters](../../src/pacland/h_wilson_cancellation.py) use rational arithmetic. [The test](check_prime_cancellation.py) checks ±1 through ±128 using factored convolution, then 35 monomials through degree three on 64 SU(2) points. It tests an eight-site periodic SU(2) ring with kernel 2+x·y and insertion 1+x₀. This is the degree-one Taylor kernel at β=1 up to a constant. It is a nonabelian integration test, not a four-dimensional lattice simulation. The constant term tests the subtraction of the disconnected product.

Both same-parity traces vanish at each of three lags. The opposite-parity sum agrees with direct normalized covariance and the analytic transfer eigenvalues 2 and 1/4. Z=4194305/16384. For the three returns starting at lag one the drop ratio is 584/4681. At q=1/10 one positive pair gives a total residual 56791/83886100. At q=1/8 there is no positive pair and the residual is −441/67108880. Thus exact cancellation can coexist with violation of a proposed rate.

[PrimeCancellation.lean](openai/PrimeCancellation.lean) passed Linux Lean 4.35.0 with mathlib 56a00585. All twelve axiom reports were exactly [propext, Classical.choice, Quot.sound], with zero sorryAx. The declarations check filter weights and annihilation, the rational four-prime moments, parity toggling and vanishing matrix elements, normalized scalar error, the signed factorization and the interval bounds. The group construction, Wilson application, matrix representation and ordered-limit arguments are written mathematics. No Lean 4.32 replay or Millennium claim is made.

Sextant now respects explicit evidence status for the H and YM entries. In a scoped check over the eleven entries with status, the three exact computations ran, four previously recorded Lean entries retained their labels, and the three mathematical arguments plus estimate B were listed as pending. This does not replay those four earlier Lean proofs. The unrelated full-catalog run stopped at the Clifford check because the Python dependency `stim` was unavailable.
