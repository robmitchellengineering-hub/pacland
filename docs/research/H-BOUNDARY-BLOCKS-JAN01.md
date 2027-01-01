# H boundary-conditioned reconstruction and certified signed block gluing

1 January 2027. Dot continuation from ce68ade0. Mac r5 reports all nine
previous exact checks pass natively, complex bridge @0cde6483, and
occupation-tail premise audit: WilsonAnimals.lean takes the actual
uniform action moment as a premise (written proof remains to formalize);
the rooted count is Lean-checked. B and lowering of actual public
pairWord to finite source terms remain open. This round builds the
boundary-compression capability, not an independent source exporter.

## 1. Reconstruct a block without evaluating every boundary field

Let x be labelled boundary links and y internal links. Write the
unnormalized block channels
```
   F_a(x)=∫ W_B(x,y) O_a(x,y) dHaar(y).
```
Z denotes the identity source. A shared boundary face weight W_S(x)>0
defines the common finite measure dν=W_S dHaar(x); shared faces must
be owned once, not duplicated between blocks. Choose boundary test
functions φ_i (explicit normalized traces and/or open matrix entries
with fixed source labels). H reconstructs the projections of ALL block
channels via measured exact Gram/moment/norm data:
```
   G_ij = <φ_i,φ_j>_ν
   Y_ia = <φ_i,F_a>_ν
   N_ab = <F_a,F_b>_ν .
```
G integrates boundary factors only. Y integrates the interior once with
the common boundary weight. N integrates two independent copies of all
interior links and one copy of the boundary (including its weight);
one source is conjugated. Thus the norms are obtained by the same
weighted occupation compiler using explicit replica link renaming,
not independently fitted normalization, sampling, or explicit
evaluation for every boundary field. Boundary basis dependencies are
eliminated by exact Gram pivots. With smaller positive definite Gram
K and corresponding Y rows, C=K^-1 Y are the projected coefficients.
The entire residual Gram is exactly
```
    E = N-C* K C = (<F_a-PF_a,F_b-PF_b>)_(a,b) .
```
Reject inconsistent Gram dependencies or negative residual Gram.
E_aa=0 proves exact reconstruction on that channel in L². Otherwise
E gives rigorous compression radii and residual relationships,
including off-diagonal phases. Data-level reconstruction accepts
complex rational Gram data independent of gauge group, conditional
on a true Hilbert Gram/moment/norm representation. Finite block
measurement currently uses the defining SU(n) weighted source compiler.

Interface:
```sh
PYTHONPATH=src python3 -m pacland.sextant h demo boundary-block
PYTHONPATH=src python3 -m pacland.sextant h boundary-block input.json
PYTHONPATH=src python3 -O -m pacland.sextant verify h-boundary-blocks
```
mode=project, fields n,boundary_edges,faces,basis,channels,boundary_faces.
Face/input term shapes as in H-WILSON-OCCUPATIONS-JAN01. Basis uses
only boundary links, channels uses the fixed source polynomial/network
terms (Z reserved). mode=compress supplies gram,moments,norm,labels,
channels directly. Output has K,C,E,N, selected basis indices, exact
channels, labelled metric signature and finite occupation tail.
No public pairWord mapping is inferred.

## 2. Signed two-block glue: quadratic error instead of linear

For two blocks sharing the full boundary with the SAME positive metric
and same projection P, the exact Hermitian pairing of channels is
```
    <F_a,G_b> = (C_L* K C_R)_ab + <r_a,s_b>,
    r=(I−P)F, s=(I−P)G .
```
The two cross terms vanish by orthogonality. Therefore the error of
the projected pairing is at most sqrt(E_L,aa E_R,bb), a product of
the discarded norms rather than linear errors times large block norms.
For a bilinear rather than Hermitian physical pairing, conjugate
the left source before gluing. The code uses the Hermitian pairing,
real part for scalar signed returns, and checks common metric signature
and absence of overlapping internal edges/face ownership.

For a whole signed source combination W_ab, combine before taking
the absolute value. Regard residual maps R_L,R_R as column maps.
Their cross Gram equals E_L^(1/2) J E_R^(1/2) for a contraction J
(obtain isometries on supports by polar decomposition). Hence
```
  |sum_ab W_ab <r_a,s_b>|
    <= ||E_L^(1/2) W E_R^(1/2)||_*
    <= sqrt(rankBound * tr(W* E_L W E_R)).
```
Here W has real rational signed coefficients, rankBound=min of the
ranks of E_L,E_R,W. This retains cancellations in the signed form.
It can be zero while every separate numerator has nonzero compression
error. Use exact rational square-root upper bounds. The normalized
interval divides by the same partition interval, only if its lower
endpoint is positive. The prior positive total-occupation tail bounds
the difference from full exponential finite Wilson ratios by 2δ times
the source sup-norm. It is not a bound on signed channel variation.

mode=glue accepts two project/compress outputs, optional q in (0,1) and
returns=[[leftC0,rightC0],[leftC1,rightC1],[leftC2,rightC2]]. Provides
pairwise intervals and a signed defect enclosure with coefficients
(q,−(1+q),1). The stored residual_bound_squared is an upper bound
on discarded-pair error squared, not a measurement of the actual error.

## 3. Whole common-preparation bank certificate

When the right source bank is common to three lags (actual source
exporter must justify this), form the signed left coefficient
map J using q,−(1+q),1 and right map I before bounding residuals.
Set A=J* E_L J, B=I* E_R I, and let S be the Hermitian part of
J* C_L* K C_R I. For every complex preparation coefficient vector c,
```
   |Re <R_L J c,R_R I c>| <= sqrt((c*Ac)(c*Bc))
                          <= c*(lambda A+lambda^-1 B)c / 2 .
```
Choose positive rational lambda from residual traces or explicit input.
If A or B is zero the error is exactly zero. Exact PSD of
S−(lambda A+lambda^-1 B)/2 certifies the signed inequality for
the whole finite bank at once, not just separate diagonal preparations.
A negative direction of the upper form is a robust finite violation.

For actual finite polynomial blocks with positive denominator interval,
divide a PSD lower form by the upper denominator endpoint. Add full-law
cutoff uncertainty as a diagonal form: if left/right source sup-norm
vectors at lag n are l_n,r, the 2δ product variation on c is bounded by
```
 delta sum_n |w_n| [ (sum l_n) diag(l_n) + (sum r) diag(r) ],
```
by weighted Cauchy-Schwarz and 2ab<=a²+b². Subtract this before
claiming a finite full-exponential-law sign. This preserves the
coefficients and the common denominator. The actual heat/source
identification and uniform limits remain necessary.

mode=heat-glue takes left,right,left_lags (three lists of source
channel names), right_channels, q, optional balance. Returns projected
signed Gram, signed residuals, lower/upper matrix forms and their
certificate status, including a complex negative test direction
when one is available. The input can be adapted from the Mac's
labelled common preparation bank rather than fitting a new model.

## 4. Partial composition, retain the next external boundary

For adjacent blocks with two disjoint interfaces X and Y, first
certify product metric and middle basis X_i times conj(Y_j).
No index-wise reshape without that check. With left coefficient L,
middle coefficient matrix M and right R, the first partial contraction
has coefficients (L* G_X M) on conjugate Y basis (report its
conjugate on original Y). Final scalar is L* G_X M G_Y R.
All internal edges/face ownership must be disjoint except interfaces;
each positive interface weight appears once.

For exact input reconstructions this recursion is exact. In general
these full-basis projections are NOT necessarily interface-only,
so do not use the quadratic shared-side residual bound inappropriately.
For partial contraction use Hilbert-Schmidt Cauchy-Schwarz:
```
 ||H-H_tilde||_2 <= eps_L ||M||_2 + ||L_tilde||_2 eps_M
```
(or the alternative decomposition reversing full/projected factors).
Then glue to the right similarly. The implementation takes the
minimum of two justified bounds. The coarse result retains its labelled
external basis coefficients and L² error. This is a finite building
block for recursion; a general multiscale process will also need
conditional interface-only projection and outward boundary compression.

mode=compose left,middle,right, optional selected source channels.
The middle basis has ordered product left basis_i times conjugate
right basis_j. It checks disjoint interface labels, exactly matching
face weights, basis products, and Kronecker Gram equality.

## 5. Actual weighted Wilson finite controls

Two adjacent SU2 cubes: separate the five exterior faces of each,
with degree-one Wilson Taylor weights, and put the shared degree-two
face in the common positive boundary metric. Use basis (1,t,t)
where t is normalized boundary plaquette trace. H identifies rank 2,
eliminates the duplicate and reconstructs Z, trace and trace² sources
on both blocks exactly, with zero replica residual. Direct unsplit
occupation compilation agrees on Z=2818703371/1048576 and the
normalized signed source expression. With constant-only compression
the finite signed source interval is
[2601188163/7399096366,2601188499/7399096282], containing the exact
unsplit signed value. This is an algebraic diagnostic of explicit
local sources, **not** an assertion that these three sources are
the continuum heat returns. A constructed signed source combination
has zero residual error while individual pair errors are positive.
The whole-preparation form enclosure, exact signed cancellation and
negative direction controls pass, as do complex/dependent/inconsistent
Gram and mismatched metric controls.

Three adjacent cubes in a column: split two disjoint shared faces as X
and Y, retain the four lateral faces of the middle cube, use degree-one
weights throughout. Direct whole-bank compiler would consider 65536
occupations, 8 surviving sectors. Reconstruct local ranks (2,4,2)
and glue twice, retaining the partial right interface. Exact coarse
coefficients [65537/64,4097/32768] and final partition
1099561967873/16777216. Exact outer source product also matches the
direct unsplit compiler. Constant-only compression enclosed the
direct value by the general Hilbert-Schmidt error. This is actual
recursive finite weighted contraction, not independent sheet multiplication.

## 6. What this enables and what is still missing

All eleven scoped Sextant claims pass under python -O (two new,
nine prior). The inequalities are written mathematics, not Lean replay.
The source bridge can consume these exact labelled Gram/moment blocks
after explicit public-source lowering; the Mac r5 real/complex update
does not itself provide that lowering. No physical mass-gap claim.

Next use **adaptive conditional interface projection**: select
boundary channels by their contribution to the signed residual Gram,
not their individual norm alone. Accumulate a certified scale-by-scale
relative lower form against D_0 (signed error divided by the common
physical normalizer), and use actual Wilson centered occupation animal
tails to eliminate exceptional sectors without bounding every typical
signed channel in absolute value. To close B we need a uniform positive
margin for all common preparations through mesh/volume/bump limits.
Local exact rank closure is not evidence that physical blocks have
uniform finite rank. Do not repeat the finite cube/model checks or
replace the physical bound by a finite rank test.
