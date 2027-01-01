# Actual exponential Wilson fixed-patch contraction and the growing-box obstruction

1 January 2027. Dot continuation from 04393b55. This round investigates
a concrete route to the remaining signed inequality: can local
weak-coupling Wilson block gaps propagate simply from the quadratic
block data? We obtain a positive fixed-spatial-patch theorem for
the ACTUAL exponential Wilson transfer, valid for every compact
simple matrix-image group, and an exact growing-box obstruction
to extending its Gaussian spectrum uniformly. This is not B on
the constructed R4 theory. No native Lean replay.

## 1. Fixed spatial complex and exact gauge-fixed transfer

Let Γ be a fixed finite connected oriented spatial graph (E edges,
V vertices), filled by oriented face words. Assume flat holonomies
are all trivial after fixing a rooted spanning tree; a simply
connected face complex suffices. The group G is the faithful
compact matrix image in a unitary representation, with simple
Lie algebra, as in the public problem. Use
ℓ(U)=1−Re tr(U)/r with r the representation dimension. Its only
minimum is I. The Hessian near I uses the positive invariant
metric ||X||²=−Re tr(X²)/r on the actual Lie algebra:
ℓ(exp X)=||X||²/2+O(||X||³).

The full exponential Wilson transfer for this spatial patch is
W^(1/2) Kβ W^(1/2), with W=exp(−β Σ_spatial faces ℓ(U_f)).
The temporal-link slab kernel is gauge averaging of the independent
edge convolution kernels wβ(U)=exp(−βℓ(U)). Normalize each temporal
factor by Iβ=∫wβ, so pβ=wβ/Iβ; this removes exactly a common scalar
Iβ^E from the transfer eigenvalues and cannot change their ratios.
Positivity follows from the positive-type exponential of the real
matrix Gram kernel and the commuting gauge-average projection,
as in the actual Wilson slicing in WILSON-ANIMALS §1. W is not
discarded or replaced by a product of isolated plaquettes.

Fix a rooted spanning tree with V−1 edges. Conditional on its
link values, gauging tree links to I gives product Haar on
b=E−V+1 chord holonomies. Only simultaneous root conjugation remains.
The graph combinatorial map Q has one row per chord, namely
Q_e ξ = ξ_e + g_u(ξ)−g_v(ξ) for chord e:u→v,
where g_u is the signed sum on the tree path from root to u.
It maps infinitesimal edge increments to chord increments.
Its chord columns are identity, so Sigma=Q Q^T is positive definite.

There is an exact probabilistic kernel after based-gauge fixing.
For tree-fixed A, first set B_e=z_e A_e with independent z_e∼pβ.
Gauge the resulting tree back to identity with root fixed; its
vertex gauges h_u depend only on the tree increments z_T. The
output chord is h_u z_e A_e h_v^-1. Given z_T and the desired
output B, the chord noise is h_u^-1 B_e h_v A_e^-1 with unit Haar
Jacobian. Thus the based-gauge kernel is the integral over pβ tree
increments of the product of these chord pβ densities. Root
conjugation commutes with it and W. This description follows
directly from the coupled temporal gauge slab, not from a replacement
of the spatial action by independent plaquettes.

Let C be the signed face/chord incidence after tree fixing. The
full spatial face/edge incidence D1 satisfies D1=CQ (closed face
walks annihilate gradients). In chord coordinates X,
the spatial action has Hessian H=C^T C tensor the Lie metric.
A simply connected patch has H positive definite (abelianization
of flat relators kills H1). Both Hessian rank and flat uniqueness
are needed: a relator U^2=I can have full Hessian but nontrivial
flat representations.

## 2. Fixed-patch Hilbert–Schmidt weak-coupling limit

Here beta→∞ with Γ FIXED. In a Lie exponential chart, write
z=exp(ξ/sqrt beta). Standard local Haar coordinates and the
nondegenerate minimum of ℓ imply
Iβ∼c_G (2π/beta)^(dim G/2), and the law of ξ under pβ tends
to standard Gaussian in the invariant Lie metric. This follows by
dominated convergence: in a fixed small chart the price is bounded
above and below by constants times ||log z||², and on the
complement it has a strictly positive minimum. In particular the
scaled pβ density is uniformly bounded and converges uniformly on
every compact coordinate set. These facts hold for a disconnected
compact group too, since identity chart Haar mass has the
appropriate finite-component factor.

Given x=sqrt beta log A and y=sqrt beta log B in fixed compact
coordinate sets, the tree gauges have scaled logs tending to the
signed tree path sums of the independent Gaussian noises.
Conditionally, the scaled chord noises have density asymptotic
to the Gaussian at y_e−x_e−g_u+g_v. Integrating over the tree
noise, the resulting density tends to the Gaussian with covariance
Sigma=Q Q^T tensor identity on Lie coordinates. To justify the
conditional integration, first restrict scaled tree noises to
a compact set (uniform tightness from the preceding one-link
Laplace bound), use uniform coordinate convergence there, and
then use the uniform bound on the scaled chord densities to
remove the restriction. Conditional integral of tree densities
is one, so the scaled kernel has a constant sup bound
independent of beta at this FIXED graph.

Spatial W^(1/2) in scaled chord coordinates tends to
exp(−x^T H x/4). Flat uniqueness and positive Hessian give:
near identity, W is dominated in scaled coordinates by exp(−c||x||²);
outside the chart, W≤exp(−c' beta) by compactness. Unitarily
rescale chord Haar coordinates to Lebesgue (using square roots of
the Jacobians and zero extension outside the chart). The
transformed kernel on the chart is bounded by a constant times
exp(−c(||x||²+||y||²)) and converges pointwise to
```
 T∞(x,y)=exp(−x^T H x/4) G_Sigma(x−y) exp(−y^T H y/4)
```
where G_Sigma is the centered Gaussian probability density with
covariance Sigma tensor identity. The Haar chart-density constants
in the scaled kernel and change of measure cancel. The part of
the operator with either argument outside the chart has HS norm
tending to zero: the unscaled conditional chord kernel is bounded
by ||pβ||∞^b=O(beta^(b dim G/2)), whereas the spatial weight there
is exponentially small. Hence Hilbert–Schmidt, and therefore
operator-norm, convergence holds after the natural isometric
chart embedding (discarded outside components have vanishing
operator norm). All constants may depend on Γ. Choose an
Ad-invariant chart; simultaneous root conjugation acts as Ad
on the Lie variables. The operators commute with its orthogonal
averaging projection, so convergence holds on the gauge-invariant
subspaces as well.

## 3. Exact local positive contraction, including the singlet channel

Whiten coordinates by Sigma^(1/2) and diagonalize
Sigma^(1/2) H Sigma^(1/2), whose positive eigenvalues are h_j.
The oscillator factor for each of the dim G coordinates of
each mode is, up to a common scalar,
```
 k_h(x,y) = exp(−(x−y)^2/2 − h(x²+y²)/4).
```
For kernel exp(−a(x²+y²)+bxy), solving the Gaussian ground-state
ansatz exp(−c x²) gives c=√(a²−b²/4). Multiplying the ground
state by a polynomial of degree k, Gaussian integration shows
the leading coefficient is multiplied relative to ground by
[b/(2(a+c))]^k. The operator is selfadjoint; orthogonalizing
polynomials by degree therefore gives the Hermite eigenbasis
(dense after weighting by the Gaussian ground state). Here
a=(2+h)/4,b=1, so the one-quantum ratio equals
```
 r(h)=2/(h+2+sqrt(h(h+4)))=exp(−2 asinh(sqrt(h)/2)).
```
On the global gauge-invariant subspace the unique oscillator
ground state is invariant. Every degree-one excitation
transforms in the nontrivial adjoint Lie representation, which
has no invariant vector because the Lie algebra is simple.
There is a degree-two invariant, the radial second Hermite
polynomial in a softest mode, invariant under all Ad actions.
All oscillator ratios of total degree≥2 are at most r(h_min)^2.
Thus the nonvacuum/vacuum eigenvalue ratio on the invariant
subspace is EXACTLY r(h_min)^2. This applies to all compact
simple matrix-image G; their Lie metric changes the choice of
coordinates but not these graph oscillator stiffnesses.

Operator-norm convergence of compact selfadjoint transfers yields
convergence of the first two eigenvalues on the invariant subspace
(with multiplicity). The first is nonzero and simple in the limit;
for finite beta the strictly positive coupled kernel has a simple
positive Perron root. Consequently the fixed-patch lattice mass
(the negative log nonvacuum/vacuum ratio) tends to
```
       m∞(Γ)=4 asinh(sqrt(h_min)/2)>0.
```
Every q_local strictly between r(h_min)^2 and 1 is a genuine
one-step contraction rate for the actual exponential coupled
transfer at sufficiently large beta, on its Perron-normalized
vacuum heat-return space. In particular its D-step rate is
q_local^D for any physical denominator D with beta(D) eventually
large. This is a positive LOCAL signed drop estimate, not a
statement about the actual growing public 4D Wilson hierarchy.
We have not identified its finite periodic table of arbitrary
future sources with these vacuum returns.

A single spatial plaquette has b=1, Sigma=4, H=1, h=4; the
singlet limit ratio is (3−2 sqrt 2)^2≈0.0294373. Two adjacent
spatial squares give h_min=3, an interacting fixed graph rather
than two independent spatial weights. H can compute the exact
cycle/face maps and stiffness brackets:
```sh
PYTHONPATH=src python3 -m pacland.sextant h demo weak-patch
PYTHONPATH=src python3 -m pacland.sextant h weak-patch input.json
PYTHONPATH=src python3 -O -m pacland.sextant verify h-weak-patch
```
mode=patch takes vertices, oriented edge endpoint pairs, signed
1-based face words. mode=cubical takes 2D/3D open box cell counts.
The exact compiler checks D1=CQ, sufficient flat-uniqueness by
single unresolved chord relator peeling, H rank and brackets h_min
through rational PSD of H−h Sigma^-1. Full Hessian rank alone
does not certify nonabelian flat uniqueness; a square relator
repeated twice is a negative control. The optional numeric
SU2 full exponential one-plaquette cylinder test uses actual
Wilson character coefficients (Bessel ratios via the sine
character integral) and a finite character truncation. The
ratios at beta 4,16,64,256 are approximately .03912,.03119,
.02984,.02954 respectively. This is numerical evidence of the
limit, not a certified uniform-in-beta bound or proof.

## 4. Exact obstruction to merely propagating the local oscillator gap

The nonzero stiffnesses of Sigma^(1/2) C^T C Sigma^(1/2) equal
the nonzero eigenvalues of D1 D1^T = C Sigma C^T. Thus they
are the spatial curl stiffnesses on the physical coexact edge
space. For an open cubical box of N cells in each spatial
direction, a direct test gives
```
 h_min <= 20 / ((N+1)^2+1).
```
Proof: set f_j=(j+1)(N−j), j=0,...,N−1, zero at j=−1,N.
Use a 12-oriented face cochain ψ(x,y,z)=f_x f_y at all z,
and set other face components zero. This lies in range D1:
choose the y-edge cochain cumulative sum of ψ along x,
independent of z, and x/z edge cochains zero. Thus ψ is
orthogonal to ker D1^T (the zero eigenvalues cannot pollute
the positive Rayleigh test). D1^T ψ is the two in-plane
differences with Dirichlet ghost zeros; their squared norms
give twice the 1D quotient. Direct sums:
```
 sum_(j=-1)^(N-1)(f_(j+1)−f_j)^2 = N(N+1)(N+2)/3,
 sum_(j=0)^(N-1) f_j² = N(N+1)(N+2)((N+1)^2+1)/30.
```
Hence the stated bound; the exact test constructs ψ and its
curl preimage and replays all edge sums for six N values.

The limiting singlet oscillator mass on the growing spatial box
therefore satisfies
```
 m∞(N) <= 2 sqrt(h_min) <= 2 sqrt(20)/(N+1).
```
On a physical box N=PD the corresponding Gaussian physical mass
is at most 2 sqrt(20)/P, vanishing as P→∞. This is a bound on
the *fixed-patch limiting Gaussian family*, NOT an upper bound
on actual Wilson mass at beta~log D, N=PD. The fixed-graph
Laplace/HS proof has no uniformity in N. Its spatial Hessian
softens and its chart localization constants deteriorate.
Exchanging the order or extending the Gaussian comparison at
o(1/D) lattice-mass accuracy on all growing patches would thus
produce a zero physical mass in that comparison. It cannot be
the proposed proof of a uniform positive interacting gap.

This identifies a quantitative missing mechanism, not a further
formal criterion: local positive transfer gaps and all exact
quadratic/tangent constraints can coexist with the loss of a
uniform gap when the blocks grow. A physical positive gap would
require a genuinely non-quadratic interacting contribution at
order 1/D to the lattice gap, not merely a small correction to
the growing Gaussian soft modes. The H machinery has exact
weighted channels, normalized derivatives and boundary projection
error control; next use them to bound the **non-Gaussian
coarse transfer stiffness contribution** on the actual same Wilson
hierarchy. Neither the local exponential law theorem nor the
growing Gaussian obstruction establishes B or disproves Yang–Mills.

Fifteen exact scoped Sextant replays passed under Python -O. Six
exact box Rayleigh controls plus exact patch graph/flatness replay;
separate numerical SU2 cylinder diagnostic also ran. Written
Lie-group/HS theorem not native Lean checked. The actual public
source map and action-moment formalization remain with the Mac lane.
