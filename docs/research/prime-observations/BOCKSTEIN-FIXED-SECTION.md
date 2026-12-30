# Bockstein quotient: obstruction to the archived section and a replacement
29 December 2026. Research continuation of PR #824 at
65fb02f5409ef6ecfaa6bb5bdf55eb415553ec83.

## Scope and exact result

Write V=F2^35, S for the stored 210-dimensional binary cubic stabilizer
inside End(V), and Q:S -> F2^12 for the corrected rank-12 Bockstein
quotient, in the stored free-coordinate basis. The deck action A of
D=F2^4 acts on S by conjugation and on Q by the archived deck matrices.

For every subgroup H <= D, define F(H) = Q(S^H), where S^H consists
of the matrices commuting with every A_h, h in H. This is the image
of the fixed space before quotienting; in characteristic two it may
be smaller than the fixed space of the quotient representation.

Suppose P in GL(V) intertwines the deck action for vertex permutation p,
normalizes S, and induces a specified quotient matrix M on Q. Then

    M F(H) = F(p(H))

for every H. Indeed conjugation by P is a bijection S^H -> S^p(H);
applying Q and using the specified descent gives equality. This
necessary condition applies to every putative integral transporter
reducing to P, independently of coherent composition.

**The archived S4 quotient section (H-INFINITY-BINARY-S4-LIFTS.json)
cannot be induced by any such transporter for any of its 23
nonidentity permutations.** This is not a failure of a chosen integral
representative. It excludes the prescribed nonidentity quotient action
itself at the binary stabilizer level.

For example p=(1,0,2,3), H=<mask 1>, p(H)=<mask 2>. The exact
source vector, prescribed image and an annihilating functional are

    v = [0,1,1,0,0,0,0,1,1,0,1,0]
    w = [1,1,1,0,0,0,1,1,1,1,0,1]
    n = [1,0,0,0,1,0,0,0,1,0,1,1]

v is in F(H); M_p v=w. The seven-dimensional F(p(H)) is annihilated
by n, but n*w=1. The verifier proves all assertions by finite exact
GF(2) elimination and checks the quotient convention by recomputing
the deck conjugation on every stored stabilizer basis vector.

The original abstract quotient section still satisfies its full S4
law and the deck semidirect relation. Those are insufficient for
descent from a stabilizer-normalizing integral action.

## Replacement quotient action

We constructed another coherent S4 action on Q satisfying all the
above fixed-subgroup constraints. The certificate
bockstein-fixed-section.json stores its three adjacent transposition
matrices in row storage acting on column coordinates.

Construction: enumerate all 67 subgroups of F2^4; compute their
projected fixed spaces F(H). For each adjacent transposition, solve the
linear equations

    M D_g = D_{p(g)} M,
    M F(H) <= F(p(H))

in 144 binary matrix entries. The exploratory exact elimination gave
17-dimensional solution spaces for each adjacent transposition and
the identity; exhausting 2^17 matrices per transposition gave 512
involutions in each. Search compatible triples for square, braid and
commutation relations. A triple exists. The stored certificate makes
the result directly replayable without repeating the search.

Exact replay expands the three generators and checks all 576 products,
all 384 deck relations, all 24*67=1608 fixed-subgroup covariance
conditions, and 384 distinct joint deck/S4 matrices. Thus the extra
fixed-space conditions do not obstruct every coherent quotient action.

**Scope:** this is a corrected quotient-level candidate only.
It has not been lifted to a normalizer of S in GL(35,F2), let alone
to an integral cubic-tensor transporter. No claim of universal H,
Lean formalization or a proof of tensor-preserving coherence is made.
The old 384-state abstract decoder remains valid in its own action
bank; it cannot be identified with an integral tensor lift through the
archived choice. The replacement may require its own decoder if used
as an observation bank.

Next: jointly solve for integral deck transporters which normalize S
and induce the replacement Q action (or some other admissible quotient
section), then check the actual cubic and higher tensors. The archived
prescribed section has been rigorously eliminated, so do not spend
further research searching for its integral lift.

## Exact replay

    PYTHONPATH=src python -O scripts/h-reconstruction/verify_bockstein_fixed_section.py

Verified successfully in the research executor. Source blobs are pinned
in the verifier. No edits to dispatcher or claim registry.
