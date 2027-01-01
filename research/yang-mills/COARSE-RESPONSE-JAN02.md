# A signed boundary derivative of the full Wilson transfer

2 January 2027. This uses the transfer in [the fixed-patch analysis](https://github.com/robmitchellengineering-hub/pacland/blob/dc81440a/docs/research/H-WEAK-PATCH-JAN01.md). The argument here works directly at finite β>0 on a connected finite spatial graph, including a periodic slice. It requires neither a weak-field expansion nor uniqueness of the flat orbit. This is a written derivation and a separate rational check. The sign in estimate B remains open.

## First mixed term at the identity

Use the faithful compact matrix image G with simple Lie algebra in the public problem. Write W for the product of the spatial Wilson weights and p for the normalized temporal edge weight exp(−βℓ)/I with I its Haar integral before normalization. On spatial link configurations let C be convolution by the product of p over edges, P the vertex gauge average and

    T = W^(1/2) P C W^(1/2).

C commutes with P by centrality. Denote the smooth kernel of T^t by K_t for integer t≥1. For edge Lie algebra elements v put x(s)_e=exp(s v_e). Consider two copies of this curve at the two ends of a slab of length 2t. Set

    f(z)=K_t(1,z),    g(z)=∂²_s K_t(x(s),z)|₀.
    C_t(v)=∂²_s ∂²_u log K_(2t)(x(s),x(u))|₀.

All functions are smooth on compact finite products. At the identity the first derivative in each end vanishes, even with the other end fixed. Indeed the independent gauge action at that end includes simultaneous conjugation, and each invariant linear functional on the simple Lie algebra vanishes. The first possible term involving both ends is therefore of bidegree (2,2). The log subtracts the disconnected term exactly. Self-adjointness and composition give

    C_t(v) = ‖g‖²/‖f‖² − ⟨f,g⟩²/‖f‖⁴
           = Var_{f² dz / ‖f‖²}(g/f).                                        (1)

The coefficient of s²u² in the Taylor expansion is C_t/4. The sign for the effective action −log K is reversed.

**Strictness.** This variance is strictly positive if some oriented cycle has nonzero signed sum of the v_e. It is zero for an infinitesimal vertex gauge variation. Both statements concern the exact interacting transfer.

To prove strictness, first note that C is injective. The single-edge kernel is a positive sum of tensor powers of the real matrix Gram kernel Re tr(UV*)/r, including every degree with positive coefficient. Zero quadratic form forces all polynomial moments against the input function to vanish, by expanding the powers in real entries. On the product use a multi-index of degrees, one per link. Real matrix-entry polynomials separate points and are dense by Stone–Weierstrass. The series converge absolutely and uniformly on the compact group. Thus T is injective on the gauge-invariant subspace since W is strictly positive and invariant.

Define the distribution L on smooth invariant functions by taking the second derivative along x(s) at zero. If g=α f, then (L−α ev₁)T^t=0. At t>1 this implies (L−α ev₁)T=0 by injectivity on the invariant subspace, since the latter functional is represented by a smooth invariant row. This uses no unbounded inverse on the whole Hilbert space.

For every invariant polynomial H, T has the smooth preimage
W^(−1/2) C⁻¹H of W^(1/2) H. Here C⁻¹ acts only on a finite-dimensional space of bounded degree per link. Indeed C preserves this space by translation, and injectivity makes the restriction onto. Its inverse preserves gauge invariance by commutation. For a cycle γ with signed sum V≠0 choose H=ℓ(holonomy_γ). Then H(1)=0 and LH=‖V‖² with ‖V‖²=−Re tr(V²)/r. Inverse edges are polynomial in the real entries. As W(1)=1, the test contradicts (L−α ev₁)T=0. Conversely, if every cycle sum vanishes, a spanning tree constructs vertex potentials realizing v as a gradient. The actual gauge orbit curve has the same tangent as x(s), and their second derivatives on the kernel agree because its first derivative is zero. This proves the zero case.

## What the spatial interaction contributes

For t=1 the endpoint factor W(x(s))^(1/2) adds only a constant to g/f. At the middle slice the variance in (1) is reweighted by W(z). Thus even at two steps the spatial interaction need not increase this mixed derivative. The following example tests that proposed monotonicity directly.

Use a single spatial square of four distinct edges, one plaquette, and defining SU(2). Normalize edge Haar to one and fix a tree. In the residual loop holonomy the invariant orthonormal basis consists of the real characters χ_n of dimension d=n+1. Omit scalar factors common to both derivatives. Put u=Re tr(z)/2 and expand exp(βu)=Σ c_n χ_n. Each edge convolution on χ_n has eigenvalue c_n/d by character orthogonality. There are four edges, so the row without W^(1/2) has expansion

    F(z) = Σ d (c_n/d)^4 χ_n(z),
    H(z) = Σ [n(n+2)/3] d (c_n/d)^4 χ_n(z).

Here H is minus its second derivative along a unit Lie direction on one edge. The multiplier follows by summing the squared weights n,n−2,…,−n. First use the plain inner product, then the one with density exp(βu). In either case compute ⟨H,H⟩/⟨F,F⟩−(⟨F,H⟩/⟨F,F⟩)². The weight in the second computation is the one central spatial layer of the two-step Wilson kernel. Boundary spatial weights give no mixed log derivative.

| β | Temporal factors only | Full square | Change from spatial weight |
|---|---:|---:|---:|
| 1 | 0.00004431168431 | 0.00003891226801 | −0.000005399416301 |
| 4 | 0.1175178271 | 0.02130535004 | −0.09621247705 |
| 8 | 0.6088046626 | 0.07815970288 | −0.5306449597 |

Run `python3 -O check_coarse_response.py`. The [check](check_coarse_response.py) uses rational enclosures for the exponential, with rounding only for display. Multiplication by 2u shifts χ_n to χ_(n+1)+χ_(n−1), omitting χ_(−1). The Taylor coefficients in the character basis are nonnegative. For terms of degree <m=201 the omitted sum of d c_n, counting all omitted Taylor contributions even to low n, is bounded by

    E = (β^m/m!) / (1−β/(m+1)).

This follows by evaluating the nonnegative character expansion at the identity. With b_n=d c_n, the absolute contribution of mode n to F is at most b_n⁴/d⁶. The extra multiplier in H still leaves the bound b_n⁴. As Σ b_n=e^β, each row is bounded by e^(4β) and each row error by 4 e^(3β) E. Telescoping the products of two rows and the optional central weight bounds each inner product error by 9·3^(8β) E for the integer β tested. The script sums the truncated products via χ_i χ_j=Σ χ_k over k=|i−j|,|i−j|+2,…,i+j, propagates the bounds through both ratios, checks interval widths below 10⁻¹⁸ and verifies strict negativity of the change at all three β.

**Implication for B.** The full mixed response is positive on non-gauge directions. Its spatial correction can have the opposite sign. This rules out a universal positive additive correction to this particular response from inserting spatial Wilson weights. It does not rule out a mass gap. A smaller response can mean weaker transmission. The response at one boundary configuration is not the signed common-preparation form. No conclusion on a uniform 1/D stiffness, the projected sign, or an all-volume rate follows from (1).
