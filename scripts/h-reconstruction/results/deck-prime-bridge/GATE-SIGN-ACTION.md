# The gate lattice, the sign of a lift and the action of C

28 December 2026 · Presentation 0, with the fixed slope-2 projective map for the sign statements

## Which binary ambiguity does the determinant detect?

**Fix the signed value on generator 19 and require S₄ equivariance.**
The remaining two lifts differ by the unique nontrivial sign character of
the index-two gate lattice in torsion-free abelianization. Its exponent is
X modulo 2, equal to χ₅+χ₁₃. Generator 1 distinguishes the pair. Every
word in the three squared gates gives the same answer for both lifts.

This identifies a particular ambiguity. There is no choice between the
two lifts from the gate data alone. The independent path reflection in
[the prime marking](MARKING-DEFICIT.md) and the spin cover of S₄ in
[CENTRAL-SIGN](CENTRAL-SIGN.md) are different problems.

### Integral computation

Write (c,x,y,z) for the additive C,X,Y,Z coordinates, in the chart of
[ALL-ORDER-ACTION](ALL-ORDER-ACTION.md). The 36 by 25 exponent matrix E
has rank 21. The four normalized nullspace columns in
[cube_action.py](cube_action.py) are integral and the rows on labels
19,26,27,28 form the identity. Thus the map to ℤ⁴ is onto and identifies
the entire torsion-free abelianization, without a saturation assumption.

In this lattice use C and the logarithms I,J,K of the squared paths
[21,−19], [−12,24], [11,15]. The rows are

~~~text
C   1   0   0   0
I   0   0   1  −1
J   2  −2   1  −2
K   0   0   0   1
~~~

Their determinant is 2. Every row has even x, so they span exactly
the kernel of x mod 2. The new coordinates of an old row are

~~~text
c′ = c+x,     i = y+x/2,     j = −x/2,     k = y+z−x/2.
~~~

Generator 26, for example, needs the half-integer row (1,½,−½,−½).
The lattice defect concerns degree one. No isomorphism of integral
completions is inferred.

Keeping the full abelianization matters. Appending the four word rows
to E gives Smith entries 1 repeated 21 times and 2 repeated four times.
Thus the quotient by those four classes is (ℤ/2)⁴. Arbitrary twists
trivial on these anchors have 16 possibilities.

### Norms and equivariance

For a primitive quaternion numerator q of the calibrated lift, let χₚ be
the parity of the p-adic valuation of its norm. Norm is multiplicative.
A rational rescaling changes valuations by even integers. Thus χₚ
defines an additive mod-two character on words. The generator replay in
[gate_signs.py](gate_signs.py) gives the following on all 25 generators,
hence on every word.

~~~text
χ₅ = χ₁₇ = c mod 2
χ₁₃ = c+x mod 2
χ₅ + χ₁₃ = x mod 2
~~~

Every lift of the fixed projective representation differs from a reference
lift by a sign character. The binary kernel of the relation rows has 128
members. Adding the invariance constraints from the 24 stored S₄ word
substitutions leaves exactly 0, χ₅, χ₁₃ and χ₅+χ₁₃. The replay computes
the kernel before comparing it to these characters. This agrees with
[the signed holonomy calculation](FLAT-HOLONOMY.md).

Both characters vanish on I,J,K. Both take value 1 on C. Consequently
either sign on C leaves a pair differing by x mod 2. On generator 1
the deck mask is zero but x is odd. This also shows why the four deck
coordinates cannot by themselves recover this side of the sign choice.

| Lift relative to reference | Trace sign on 19 | Trace sign on 1 |
| --- | --- | --- |
| reference | + | − |
| χ₅ | − | − |
| χ₁₃ | − | + |
| χ₅+χ₁₃ | + | + |

Here the reference numerators are (17,−4,28,4) and (−1,2,−2,2).
The signed SU(2) trace of a unit quaternion is twice its scalar part.
It is invariant under conjugation. The table therefore needs marked
words and genuine signed readings, with no choice of spatial axes.
Unsigned rotations, absolute traces, and signs computed from the reference
model cannot select an external lift. The model makes no assertion that
the external system admits these readings.

After consistent sign constraints the candidates form an affine binary
space. Each nonconstant sign splits this space in half. Generator signs
separate all characters and their calibrated traces are nonzero. Greedily
conditioning on one side of a split therefore constructs an optimal
nonadaptive list of additional generator signs, assuming any generator
can be read and every sign has unit cost. The directions left after a
split do not depend on which side was observed.

## Transporting the action

This part assumes the rational graded theorem of ALL-ORDER-ACTION.
The [three squared logarithms](SQUARED-GATE-PATHS.md) freely generate the
closed Lie ideal given by c+x=0. The complementary element remains C.
For a presentation word the new normal form is exp(L) exp(c′ C), with
L in the completed free Lie algebra on I,J,K. In particular the old and
new C exponents of the J path are 2 and 0.

[gate_action.py](gate_action.py) computes D′(a)=[C,a] for a=I,J,K in
this ideal. At each degree the unknowns are corrections to the 24 free
logarithm components of generators other than 19, plus three corrections
to the derivation. Use the first 24 relators and the three anchor equations
requiring the gate paths to evaluate to exp(I), exp(J), exp(K). The
remaining 12 relators follow by the cube identities over ℚ and are also
checked explicitly.

The coefficient matrix on each homogeneous term has 24 exponent columns.
The last three columns sum, over each letter, its signed linear free row
times the preceding C power. For a negative letter subtract its C power
before using this rule, as dictated by the inverse normal form. The
derivation raises degree by at least two. All other products with a new
degree-n correction contribute only above degree n. The resulting fixed
27 by 27 rational matrix has determinant 64. This gives a unique
degree-by-degree algorithm. Each correction also passes a Dynkin Lie
membership check. For example the tensor coefficient of IIJ in D′(I)
is −1/8, and quartic corrections are nonzero.

### Separate check in the old coordinates

The verifier expresses each new path as (1+u) exp(kC) in the original
model and lets it act on the completed tensor algebra by the operator
T(f)=(1+u) exp(kD)(f). Then log T is computed by the series in T−1,
which raises degree by at least one. Substitute these three operators for
I,J,K in each computed tensor polynomial, apply to 1, and compare with
the original model. For generator images also compare the C exponents
after accounting for the old C component 2 of J. For a derivation image
the comparison is with D((log T)(1)), since D(1)=0.

All 36 relators, three anchors, 25 generator substitutions and three
derivation images were checked through degree seven. The routine registry
replay uses degree five. These are finite exact Python checks plus a
paper argument, with no new Lean verification.

~~~sh
export PYTHONPATH=src
python3 -m pacland.sextant h demo signs
python3 -m pacland.sextant h demo gate-action
python3 -m pacland.sextant verify h-gate-signs
python3 -m pacland.sextant verify h-gate-action
(cd scripts/h-reconstruction/results/deck-prime-bridge && python3 -c 'from gate_action import verify_transport; verify_transport(7)')
~~~
