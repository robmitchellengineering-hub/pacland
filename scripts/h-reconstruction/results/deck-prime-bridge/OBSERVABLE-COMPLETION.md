# The compact group determined by the specified H observations

27 December 2026. Recovered from the interrupted H session. See [loop classification](LOOP-FORCING.md), [exact polynomial checks](observable_completion.py) and [earlier integer-slope result](RESIDUAL-KERNEL.md).

## The object

Fix the marked group G of presentation 0 and let P be its pro-2 completion, with canonical map η. Retain as observations every finite 2-group quotient and every SU(2) representation satisfying the regular loop conditions in the classification. Equip the targets with their ordinary topologies. Define the observable compact group by closing the diagonal image of G in their product, keeping the marking.

Let T = ℝ ∖ {−1,0,1}. The answer in this category is

$$
 H_{\mathrm{obs}}\simeq P\times\prod_{t\in T}SU(2),
 \qquad g\longmapsto(\eta(g),(\rho_t(g))_{t\in T}).
$$

The product uses the product topology. If only the regular representations passing the reversal comparison are retained, this becomes P × SU(2), with the coordinate at t=2. If only δ and the single signed ρ₂ are retained, the answer is (ℤ/2)⁴ × SU(2). Including all central sign twists requires the corresponding sign characters, which P already contains. These are compact completions for specified observations. The marked maps have dense image. No injectivity of η or finite presentation of P is asserted.

## 1. Density of every regular slope

Write a=(1−t²)/(1+t²). The three specified based loop values X,Y,Z have scalar a and mutually perpendicular imaginary parts. In the regular range 0<|a|<1. The scalar part of XY is a².

Suppose the image is finite. Put α=2a, the trace of X. Both α and α²/2, the trace of XY, are algebraic integers by the root-of-unity eigenvalues. Every conjugate of α is real in [−2,2]. None can equal 0 or ±2, since the irreducible polynomial would then have a rational root and α would equal that root. Thus the algebraic integer β=α²/2−1 has all conjugates of absolute value strictly less than 1. Its integer norm forces β=0.

Only t=±1±√2 (independent signs) remain. For the based generator 12 the raw path is [−3,12], and its squared trace is

$$
 z=\frac{4(t+1)^2}{(1+t^2)(3t^2+2t+1)}.
$$

For roots of t²+2t−1 the primitive irreducible polynomial of z is 4z²−12z+1. For roots of t²−2t−1 it is 2z²−4z+1. Neither is monic, so z is not an algebraic integer. This contradicts finite image in all four cases.

The infinite closed image is a positive-dimensional compact Lie subgroup. A proper nonzero Lie subalgebra of the imaginary quaternions is a line because two independent vectors and their bracket span three dimensions. Such a line would be invariant under every adjoint rotation. X and Y each rotate through an angle different from zero and π, so each has its own unique invariant real line. The axes are perpendicular. This excludes a proper closure.

## 2. Independence of distinct parameters

If two family maps agree up to projective conjugation, lift the common rotation to SU(2). The signed maps differ by a sign character. By the binary sign calculation in the loop theorem its signs on X,Y,Z have product +1. The three scalars at either parameter coincide and are nonzero, so the three relative signs coincide. They must all be positive. The common scalar determines t², and the orientation of the ordered imaginary triple determines the sign of t. The parameters therefore agree.

Take finitely many distinct parameters and close the joint image to a compact Lie subgroup L. Its Lie algebra projects onto every copy of su(2). A subalgebra projecting onto all simple factors is either the full sum or relates two projections by a Lie algebra automorphism. Induct on the number of factors: if the projection onto the first n−1 is full, the kernel of that projection is an ideal in the last simple factor. It is either the whole last factor or zero. In the zero case the subalgebra is the graph of a surjection from the first n−1 factors to the last. The images of those summands are commuting ideals, so just one maps isomorphically. If the projection onto the first n−1 was already proper, retain its related pair.

Every automorphism of su(2) preserves its Killing form and cross product and is a proper rotation. Invariance of the Lie algebra under conjugation by L implies that a graph relation between two projections intertwines the adjoint representations of every element of G by that rotation. This is precisely the projective conjugacy just excluded. Hence the Lie algebra is full. Connectedness gives the full finite product. Basic open sets in the possibly infinite product use only finitely many factors, which proves density in the full product.

## 3. Join the finite shadows

For any finite quotient of G, the kernel has finite index. Its closure in any finite product of the regular SU(2) targets has finitely many cosets covering that connected product. A closed finite-index subgroup is open, hence the closure must be the whole product. Every coset of the kernel therefore has dense image there. Finite intersections of finite 2-group quotient constraints factor through a single finite 2-group quotient. All basic open sets of P times the matrix product are consequently met by the marked map.

The loop theorem says that every other regular representation is conjugate to a coordinate times a sign character. Such characters factor through P, so adding these further observations just adds graphs of continuous maps. Conversely any compact Hausdorff group densely marked by G, on which precisely these observations extend continuously and separate points, embeds into their product. Compactness makes its image closed, and density makes it exactly the same closure. This gives uniqueness with those hypotheses. An invisible normal subgroup is possible without separation.

## 4. Residual kernel visible at every other regular slope

Retain the notation π:G→C₂*C₂*C₂*C₂ and K=ker(π,ρ₂) from the deck note. The reversal word s belongs to K. At every other regular parameter its projective image is nonidentity, by the gcd calculation. In a finite product of other regular factors, the closure of the image of K is normal in the full product by density of G. Conjugate the image of s by elements supported in one factor and multiply by its inverse. This gives a nonconstant family supported there, through the identity. Its tangent contains a nonzero vector because the corresponding component of s is noncentral. Normality gives the entire simple Lie algebra at that factor. Repeating for each factor proves density. The same basic-open-set argument gives density in the full product of other regular factors.

The same finite-index argument on K shows that in the displayed compact group

$$
 \overline K=\overline{\eta(K)}\times\{1\}_{t=2}
       \times\prod_{t\in T,\ t\ne2}SU(2).
$$

This extends the earlier integer-slope result to all distinct regular real slopes. It allows simultaneous approximation in finitely many coordinates.

## 5. The exact remaining kernel question

The kernel of the compact map is the intersection of ker η and the kernels of the family. For a given word, vanishing of its three imaginary numerator polynomials is equivalent to projective identity at every regular slope. Normalized signed values are continuous across the real line and the family is trivial at t=0. Thus such a word has signed identity for every real parameter. An infinite set of distinct slopes detects the same kernel by polynomiality, although the compact topology depends on the coordinates retained.

The argument does not establish triviality of that intersection. Nor does it identify arbitrary sources of the shadows, for example G×A₅ has the same finite 2-group and SU(2) observations when pulled back from G. It does not give a distinct-prime marking to the four bits or establish the continuum Yang–Mills gap.

Replay with python3 verify.py, python3 loop_forcing.py and python3 observable_completion.py from this directory. The density and compact group arguments are paper proofs supported by exact polynomial arithmetic, without an RH hypothesis or a new Lean verification.
