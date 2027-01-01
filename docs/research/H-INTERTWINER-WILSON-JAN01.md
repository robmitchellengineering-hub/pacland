# H higher-valence intertwiners and exact interacting Wilson channels

1 January 2027. Continuation of H-HEAT-DIFFERENTIAL-JAN01 on the isolated
Dot branch research/h-heat-differential-jan01 (parent af52dcf4).
Mac owns native integration and public Wilson source export. Here we
extend the reusable algebraic machinery rather than repeat its work.
The actual continuum estimate B remains open.

## 1. Differentiate the tensor representation, do not integrate each edge

For a compact group with a unitary representation U_i on each incident
factor (possibly a different representation, dual for inverse
orientation), normalized Haar averaging of the tensor representation
is the orthogonal projector onto its invariant vectors. This follows
from Haar invariance, idempotence and invariance under inversion.

If G is connected, its invariant vectors are precisely the common
kernel of the differentiated Lie actions
```
  A_X = sum_j I ⊗ ... ⊗ dU_j(X) ⊗ ... ⊗ I .
```
Indeed differentiation proves necessity; the exponential curves and
their products generate the connected group, proving sufficiency.
For a disconnected group additionally impose fixed-vector equations
for representatives generating its component action. For an inverse
matrix factor, use the dual derivative -M^T and the dual component
action C^(-T). The original matrix indices of U^-1 must be swapped
when querying in dual coordinates: (U^-1)[a,b] = U^dual[b,a].
Every query retains these labelled indices.

The exact compiler in src/pacland/h_intertwiners.py first eliminates
nonzero total diagonal weights. It then builds the sparse remaining
Lie-derivative equations and solves their exact common kernel. With
full kernel basis B and ambient invariant metric Gamma, the projector is
```
  P = B (B* Gamma B)^(-1) B* Gamma.
```
For an orthonormal representation Gamma is identity. A rational
nonorthonormal basis can instead supply a positive Hermitian Gram
matrix G, requiring M*G+GM=0 and C*GC=G. The tensor metric is the tensor
product of the factor metrics, and the dual metric is (G^-1)^T. The
Cartan-filtered coordinates are orthogonal to removed weight spaces in
this invariant metric; the active principal block suffices. This
retains rational exact bases from H rather than forcing square-root
orthonormalization of each finite Lie representation.

Built-in defining SU(n) uses the complexified Lie algebra generated
by adjacent elementary raising/lowering matrices and diagonal differences.
A general user-supplied representation accepts exact rational complex
generators and optional metrics/components. The supplied generators
must describe the actual representation and generate the indicated
group; this is not inferred from passing metric checks. In particular
we do not claim a library of highest-weight models for every G, or
a canonical identification with the public Wilson representation.

### CLI contract
```
PYTHONPATH=src python3 -m pacland.sextant h demo intertwiner
PYTHONPATH=src python3 -m pacland.sextant h intertwiner input.json
PYTHONPATH=src python3 -O -m pacland.sextant verify h-intertwiners
```
Built-in: {"mode":"su","n":3,"orientations":[1,1,1],
"queries":[{"left":[0,1,2],"right":[1,0,2]}],"certificate":true}.
Returns the invariant dimension and the exact labelled Haar entry -1/6
in the determinant channel. Optional certificate returns the active
states, kernel basis and inverse Gram; with nontrivial metric it also
returns the metric-weighted adjoint. The returned tensor basis is in
dual coordinates before swapping inverse endpoints.

Generic: {"mode":"supplied","representations":{"label":{"generators":
[...],"metric":[...],"components":[...]}},"factors":[{"rep":"label",
"orientation":1},...]}. Matrices are same-labelled across representations,
entries integers or quoted fractions or [real,imag] exact rational pairs.
metric defaults to identity; component list optional. Scope and exact
work limits are explicit. Query arrays are zero-based original matrix
indices. Modes character-moment and supplied-character-moment compute
normalized absolute or real trace moments using invariant dimensions,
with no symbolic integration. Absolute moments use the balanced tensor
and real moments expand the binomial mix of a representation and its dual.

Controls: 416 independent exact defining SU2 Haar entries (including
inverse swaps), using coordinate monomials on S3, plus explicit projector
idempotence/Hermitian/trace checks. SU2 balanced invariant ranks through
10 factors are 1,2,5,14,42. SU3,4,5 determinant and two-permutation
channels; SO3 epsilon tensor (entries +/-1/6), valence-four rank 3,
and 162 projector entries in independently transported nonorthogonal
rational bases; disconnected swap action and malformed generator rejection.
For real normalized trace, fourth/second-squared ratios are SU2 2,
SU3 3, SU4 7/2, SU5 3, SO3 defining 3. The SU4 determinant channel
changes the real Wilson fourth moment; do not substitute an SU2 constant.

## 2. Sparse spin-network contraction with source labels
```
PYTHONPATH=src python3 -m pacland.sextant h demo spin-network
PYTHONPATH=src python3 -m pacland.sextant h spin-network input.json
PYTHONPATH=src python3 -O -m pacland.sextant verify h-spin-network
```
Input {"n":3,"words":[{"edges":[1,-2,...],"closed":true},...],
"boundary":[{"word":0,"corner":0,"value":1},...]}.
Each closed word is a normalized defining trace; an open word with fixed
endpoints is a source matrix entry (unfixed indices are summed). Repeated
or reversed edges refer to the same integration variable. The program:
1. Gives each word corner a labelled index.
2. Eliminates opposite double edges by Schur gluing of endpoints and a
   factor 1/d. Unpaired defining edges vanish.
3. Compiles each remaining edge projector using the correct orientations.
4. Joins only active weight states with matching corner/source indices.
5. Contracts the sparse core with signed exact rational variable elimination,
   fusing the final join and sum without allocating a dense full tensor.

Free Schur loops contribute d; closed traces contribute 1/d. Fixed
boundary assignments do not count as free loops. Contradictory fixed
labels after gluing, zero edge invariants, and exact signed cancellations
return zero. Arbitrary real-character combinations and coefficients are
to be assembled externally as common weighted sums. This network
implementation currently specializes to defining SU(n); the general
intertwiner API exposes entries for other provided representations
rather than claiming that the arbitrary-source network is already wired.

### Actual overlapping-sheet interaction

For a cube excluding a distinguished base face, integrate the five
remaining oriented normalized traces over exterior edges while fixing
the base boundary holonomy. There are four interior vertex loops, eight
interior edges and five normalized traces. Its remaining oriented
boundary character coefficient is d^(4-8-5) times the unnormalized
trace, i.e. d^-8 times the normalized conjugate boundary trace. Thus
m such cube exteriors sharing only the base face boundary, each with
its base trace, have joint weight
```
  d^(-8m) E |chi(U)/d|^(2m)
  = d^(-10m) dim Inv(V^⊗m ⊗ (V*)^⊗m)
```
for a single irreducible representation V. The ratio to product single
cube weights is the invariant dimension, not one. For SU2 this yields
2 at m=2 and 5 at m=3. For SU3 and SU4 m=2 yields 2. This is oriented
trace data; real traces require the explicit character combinations
from section 1. In the SU2 defining case oriented trace is real.

Five *direct* sparse network contractions match the independent disk
formula, including the four higher-valence shared boundary edges.
SU2 double stack coefficient 1/524288 versus naive 1/1048576.
SU2 triple stack 5/1073741824, with valence six edges. SU3 double stack
2/3486784401 and SU4 double stack 1/549755813888. The higher-valence
edge tensors need 612, 18000, 7875 and 47824 sparse assignments in these
checks. Nine fixed open U U^-1 boundary entries form exactly the identity;
the SU3 three-forward source epsilon entry gives -1/6. Larger SU2 four
stack and SU3 three stack hit the explicit sparse work bound; no claim
of direct contraction for them. Their character moments remain available.

## 3. Combine H contraction and differential normalization on two cubes

The adjacent local SU2 two-cube subsystem has 11 distinct faces. Use
degree-one Taylor weights on the ten exterior faces and degree-two on
the shared face. For t_f=Re tr(U_f)/2,
```
 w_ext = (1+beta) + beta t_f
 w_shared = (1+beta+beta²/2)+(beta+beta²)t_f+(beta²/2)t_f².
```
There are 3*2^10=3072 coefficient occupation choices. Central parity
(-I) on each edge eliminates every term having odd incidence there.
Only six survive both for the denominator and for the fixed outer
face trace insertion (with different occupation choices).
The six denominator coefficients, listed by (total degree, shared
occupation, normalized Haar contraction) are exactly
```
 (0,0,1)
 (2,2,1/4)
 (6,1,1/1024) twice
 (10,0,1/262144)
 (12,2,1/524288).
```
The last is the higher-valence term from the overlapping-sheet
interaction above. The 10-face outer boundary is a single sphere.
The polynomial partition and insertion numerator are evaluated with
the identical normalizer. Using normalized-jets on three marked face
couplings gives eight mixed derivative coefficients equal to direct
symbolic differentiation of their ratio. At all couplings 1, the
opposite-B coupling response of trace at opposite-A is exactly
25039994880/7945088693686763641. Replacing the last shared term in
the partition by the factorized product changes the normalized
response. This is a negative mutation control (not claimed a law).
This is the first joined higher-valence, common-denominator, interacting
differential control in this H pipeline.

## 4. Consequence for the animal-bound strategy

There is no uniform exponential suppression **per repeated trace
factor** from Haar integration alone. For any fixed nontrivial unitary
matrix representation of a compact positive-dimensional Lie group,
t(g)=Re tr rho(g)/d is smooth with t(I)=1 and a local quadratic maximum.
On a ball of radius c/sqrt(m) in an identity chart t>=1-1/(4m)
for a sufficiently small fixed c. Hence |t|^(2m)>=1/2 by Bernoulli,
and Haar mass of the ball is at least c' m^(-dim G/2). Thus
E |t|^(2m)>=c'' m^(-dim G/2), excluding C a^m with fixed a<1.
The SU2 exact Catalan moment C_m/4^m illustrates the phenomenon.
The multiplicity entropy of a shared channel cannot be replaced by
products of independent sheets. A useful next step is a **weighted
Taylor/character occupation compiler and bound** keeping factorial
coupling weights, the exact invariant dimensions and the common
normalization through rooted connected supports; use derivative
cancellation before taking absolute values. The all-group compiler
lets us evaluate individual supplied representation channels, but
the uniform physical Wilson estimate requires an analytic sum and
RG control, not just computing more finite tensors.

All three new Sextant claims and four previous heat/differential claims
replay under python -O in the cloud. No native Lean replay or
unconditional B proof. Mac source bridge can use the labelled API
without duplicating the tensor solver. Do not infer physical decay
from the local Taylor truncations.
