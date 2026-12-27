# Generic norm parity reconciliation

Use the calibrated frame of generic_slope_jets.py. The raw edge norm
polynomials for seed types 1 and 4 coincide:
A=t^4-2t^3+2t^2+2t+1.
For seed 2, B=3t^2+2t+1; for seed 11, C=t^2+1.
Quaternion norm is multiplicative, and inversion preserves its
squareclass. Thus the generic projective norm squareclass factors
through the three parity counts of A,B,C in expanded based paths.
No irreducibility assumption on these polynomials is required.

Exact parity calculation in the standard 25-generator order gives
A mask 7207391, B mask 1381120, C mask 1381120.
The XOR of all four deck columns is 1381120, also chi mod 2.
The common first-jet mod-two column is 7924447.
A mask = 7924447 XOR 1381120.
Consequently generic norm squareclasses cannot increase the rank-five
linear binary observable span. This does not rule out other nonlinear
or higher-order readings of the generic quaternion representation.

Replay using the calibrated axes construction from generic_slope_jets.py:
for k in (1,2,11):
    mask = sum((sum((axes[e][0] in (1,4) if k==1 else
                     axes[e][0]==k) for e in tree(G)[x])%2)<<i
               for i,x in enumerate(G['generators']))
    print(mask)
Expected 7207391,1381120,1381120.

Class-two next step: compare the existing central commutator certificate
with the degree-two bracket induced by the first jet. The bracket is
2 cross product on Q^3 and therefore has rank three; the free-product
target has finite abelianization, hence its rational class-two quotient
is trivial. The integral character and binary characters are abelian
and contribute no commutator directions. Any additional rational
class-two directions in the existing certificate are invisible to
these particular truncations. Do not infer invisibility to the full
generic representation from this observation.

Status: exact XOR parity computation executed; class-two certificate
comparison not yet executed. No Lean replay.
