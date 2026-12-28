# Rational class-two comparison
Use the first jet J and fourth character chi from preceding notes.
Set V=Q^4 with generator coordinates B=(J,chi). For each relator
w, let E_w be its exponent row and C_w=sum_{i<j} B(w_i) wedge B(w_j)
in pair order 01,02,03,12,13,23. Tree letters are erased.
In the free rational class-two Lie algebra, BCH gives the relation
E_w z + C_w/2=0, where z are the central corrections to generator
lifts. Eliminating z gives the central relations. Their rank is
rank([E C])-rank(E).
Exact modular elimination at prime 101 gave rank E=21 and rank
[E C]=24. The established rational rank E=21 and rank B=4 imply
at least three central constraints over Q, hence dimension <=3.
The quaternion first jet spans Q^3 and its degree-two commutators
span Q^3 by the cross product. This gives dimension >=3. Thus
dimension=3 and the rational class-two Malcev Lie algebra has
dimension 7. The map into second-order quaternion jets times Q
via chi is injective on that Lie algebra: degree one rank four,
central rank three. It is not a proof of integral or full group
faithfulness.

Replay: use the calibrated first jet from generic_slope_jets.py and
chi from FOURTH-CHARACTER.md; form E and C as above and compute ranks
over Q or F101. The modular ranks were executed directly. Existing
class-two certificate file listing was unavailable; this is an
independent comparison from the same archived presentation.
No Lean replay.

Next: compare torsion and mod-two class-two directions, and test
higher lower-central graded ranks against the quaternion filtration.
