# H applied to interacting Wilson data: signed spectral, differential and surface machinery

1 January 2027. Isolated extension based on main afd3cdbd. H's existing
spectral reconstruction assumes a normalized finite atomic measure and a
supplied rank; the mixed-word and star-operator solvers require a closed
cyclic representation. H's ambiguity bank proves finite observations can
leave the top spectral point undetermined. Those are useful building
blocks, not a mass-gap algorithm by themselves. The actual YM native
endpoints common_plant_target and mean_phase_target are clean per Mac
de8fd59d; B remains open on the same constructed hierarchy.

## 1. Matrix heat-moment certificates
Commands:
```
PYTHONPATH=src python3 -m pacland.sextant h demo heat-moments
PYTHONPATH=src python3 -m pacland.sextant h heat-moments input.json
PYTHONPATH=src python3 -O -m pacland.sextant verify h-heat-moments
```
Supply returns as R_0,R_1,... in one fixed labelled preparation bank:
R_n[a,b] = <x_a,T^n x_b>. Entries exact integers/quoted fractions or pairs
[real,imag] for complex rationals. Optional error gives an externally
certified entrywise bound (per realified entry, one common bound or a list
per lag). q is a rational in (0,1). Depth k requires through R_(2k+2);
the default uses the maximum complete depth. Extra lags are not used.

Differences D_n=R_n-R_(n+1) remove the vacuum without a subtraction of
independently fitted vacuum values. For a selfadjoint positive contraction T,
let Y=(1-T)^(1/2) X, with X the preparation column map. Then D_n=Y* T^n Y.
For block polynomials p(T)Y, define H_ij=D_(i+j) and S_ij=D_(i+j+1),
0<=i,j<=k. H,S,H-S must be positive semidefinite. The required localizer is
qH-S. Exact rational congruence returns a coefficient vector v with
v*(qH-S)v<0 if negative; the coefficients denote positive-time translates
of the same preparations, not a separate fitted model. Realification
preserves the Hermitian quadratic form and returns complex coefficients.
Entrywise interval bounds propagate by the maximum row sum; a negative
upper-form witness or nonnegative lower matrix certifies the corresponding
finite test under the supplied errors. Otherwise the result is unresolved.

**Exact flatness, not assumed finite rank.** Under the actual heat-moment
representation, rank H_k = rank H_(k-1) says the span of T^i Y columns
through k is already the span through k-1. Applying T preserves that span.
Hence qH_k-S_k>=0 proves the rate on its entire T-invariant generated
span, including all lags. The same statement is trivial when rank H_k=0.
It says nothing about unseen preparations or uniform cutoff limits.
Exact flatness is disabled for nonzero radii. Passing a nonflat bank returns
finite_bank_pass, never an all-lag claim. The necessary heat checks do not
assert a representing measure exists.

Controls: each separate diagonal in a 2-preparation pencil passes q=2/3,
but the joint combination fails (eigenvalue 3/4); the complex frame also
fails. A single return bank with drop weights 99/100 at s=1/4 and 1/100 at
s=7/8 passes the first triple at q=1/2. Depth 1 finds a negative
preparation via an exact signed polynomial (demo witness -25/104,1).
Depth 2 gives rank pair (2,2) and a flat certificate at q=9/10. Three
existing H finite-moment ambiguity controls do not falsely certify.
Uncertainty and 80 independent principal-minor controls pass. The
prior prime-H SU(2) ring data pass q=1/8 for the initial triple but fail
the necessary heat-moment conditions at depth 2, correctly distinguishing
a thermal periodic return from a diagonal heat semigroup. The forward
vacuum limit of that specific model gives a flat one-level certificate.

## 2. Differentiation of *normalized* interacting observables
```
PYTHONPATH=src python3 -m pacland.sextant h demo normalized-jets
PYTHONPATH=src python3 -m pacland.sextant h normalized-jets input.json
PYTHONPATH=src python3 -O -m pacland.sextant verify h-normalized-jets
```
Input: marks (distinct named coupling coordinates), denominator (2^k
rational derivatives of Z at one base point, indexed by subset mask),
numerators (named jets of unnormalized insertions on the same law).
Optional q and returns=[R0,R1,R2] output the signed defect qR0-(1+q)R1+R2.
Each bit means one derivative in that coordinate, no repeated derivative.
All entries of normalized returns are computed by exact differential
division, not independent integration or a fitted normalization:
```
    Z_empty F_S = N_S - sum_nonempty T⊆S Z_T F_(S\T).
```
This is the product rule for square-free mixed derivatives; recursion in
subset order is triangular. Multiplying by Z replays all raw derivatives.
The signed combination commutes with this division with the same Z.
If a spectator block factors independently from all numerator jets and Z,
its coefficients cancel identically; the output identifies directions
absent through the supplied jet order. It never infers zero to all orders
or a uniform analytic tail from a finite derivative.

Actual polynomial SU(2) transfer ring control: 3 marked bonds, common
degree-one Taylor weight w=1+β(1+x.y), three insertion lags, and signed
defect. All 32 coefficients match independent symbolic differentiation of
the normalized rational function. A factorized spectator cancels in all
8 mixed coefficients, while changing one raw derivative breaks
cancellation. This specifically addresses the denominator terms in
WILSON-ANIMALS-JAN01 §4. It is not a new proof of continuum mixing.

## 3. Closed Wilson surface channel; a real interacting control
```
PYTHONPATH=src python3 -m pacland.sextant h demo surface-weights
PYTHONPATH=src python3 -m pacland.sextant h surface-weights input.json
PYTHONPATH=src python3 -O -m pacland.sextant verify h-wilson-cube-jets
PYTHONPATH=src python3 -O -m pacland.sextant verify h-surface-weights
```
The prime-gate integration module is carried verbatim from the YM
integration branch (22626ece research round); it is not a new gate proof.

Exact closed elementary cube in a 4D lattice (local subsystem):
6 faces, 12 oriented links, each link used by exactly two faces. Take
the polynomial Wilson truncation at Taylor degree one on each face,
w_f=1+β_f(1+t_f), t_f=Re tr(U_f)/2 in defining SU(2).
For any nonempty proper subset of the six faces a boundary edge occurs
once; its integrand is odd under U_e -> -U_e and integrates to zero.
The entire six-face subset survives. The 64-node prime H rule reproduces
all monomials through degree 3, and contraction of the six exact quaternion
face tensors gives the closed coefficient κ=1/1024. Explicitly the integer
tensor contraction is 16384, multiplied by 4^(-12). Thus the exact
partition function and numerator for t_0 are
```
Z = product_f (1+β_f) + κ product_f β_f,
N = (β_0/4) product_{f≠0}(1+β_f)
    + κ(1+β_0) product_{f≠0} β_f.
```
The numerator follows the same parity rule except for the repeated
face 0 (t_0² integrates to 1/4 and then no other face can be selected).
This preserves the coupling and the shared denominator. At all β_f=1,
the derivative of N/Z in the coupling of the opposite face is
61440/4295098369 > 0. Deleting the closed surface term makes this
derivative zero. This is a genuinely coupled local example, not an
independent-plaquette fit. Eight exact mixed derivatives match direct
symbolic differentiation. This truncated open cube cannot determine
the 4D continuum rate.

General orientation solver: input a list of oriented cyclic faces,
each given by signed edge IDs. Every edge must occur exactly twice and
with opposite signs, or the routine rejects it. Union-find gluing of
the oriented endpoints yields V,E,F and the number C of surface
components. For one irreducible unitary representation of dimension d,
the Schur orthogonality contraction on an oriented sheet identifies
one index per vertex and contributes d^-1 per integrated edge.
The normalized trace contributes d^-1 per face. Therefore the
oriented closed coefficient is d^(V-E-F) = d^(χ-2F).
For a selfdual representation the real character is the character
itself. For a non-selfdual irrep expansion of the real trace gives
2^-F times the sum over choices of R and its conjugate. Orthogonality
forces the same choice on each connected component; exactly 2^C
assignments survive. Weight is consequently 2^(C-F)d^(χ-2F).
This argument works for irreducibles of any compact group; it does
not identify reducible public representation weights with a single
irrep, and does not cover edges of degree >2, boundary insertions,
or arbitrary branching. Tested cube against direct tensor arithmetic,
three tori, disjoint surfaces, malformed boundary and orientation.

## What to build next (specific seam)
H now has a path from exact prime-gate weighted tensors to common
denominator differential jets, and from common-preparation heat
readings to certificates/negative Krylov witnesses. Use closed
surface weights to eliminate boundary-parity sectors and identify
surviving weighted sheet contributions before absolute values.
The next real capability is the analogous exact **higher-valence
intertwiner contraction** on edges with >2 incident representation
factors (including repeated Taylor orders and sources), with boundary
labels and checks of rank/marking consistency. Then combine local
weights with rooted animal tails in the actual public Wilson law.
A bound must be relative to D_0 and uniform on the physical
mesh/volume sequence; a dimension factor for closed sheets alone or
finite bank pass does not do this. The current H machinery cannot
supply B without that additional mathematical estimate. Do not
claim the general H or YM Millennium problem closed.

Evidence: all three CLI demos and the four named Sextant replay
claims passed with python -O in a sparse cloud checkout. The exact
formulas are mathematical arguments, not Lean replay. No Mac build,
production deployment, active integration branch change, or proof of B.
