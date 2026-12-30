# Why the filtered action is non-inner

28 December 2026 · presentation 0 · C,X,Y,Z are the logarithms of labels 19,26,27,28.

In the rational model of [ALL-ORDER-ACTION](ALL-ORDER-ACTION.md), the action is
D(g) = [C,g] on the completed free ideal F. It is inner in the ambient algebra.
The question is whether an element of F could produce the same action.

The earlier square formula was incorrect. In the enveloping algebra
[C²,g] = C[C,g] + [C,g]C has filtration at least four for a generator g,
since [C,g] already has filtration at least three. A square term cannot account
for the cubic action. The degree-three output D₂ raises degree by two.

Write abc for the nested bracket [a,[b,c]] in this display only.

~~~text
2 D₂(X) = −XXY + YXZ − ZXY
2 D₂(Y) = −XXY + 2XXZ − YXZ − ZXY + 2ZXZ
2 D₂(Z) = XXZ − YXZ + ZXZ
~~~

Expand the brackets into associative words. In D₂(Y) the coefficient on XXZ is
one, from [X,[X,Z]]. Every word in [b,Y] contains Y, so no b of degree two
can give D₂. Nor could higher corrections change this coefficient. A degree-one
correction commuting with all three free generators vanishes. Consequently D
is outer on F and changing the lift of C by an element of F cannot make it central.

[verify_action.py](verify_action.py) expands every bracket in [the saved cubic
rows](cube_action.json) and compares all three with a separate recursive
calculation in tensor coordinates. It checks the 36 relators through degree five.
Run `PYTHONPATH=src python3 -m pacland.sextant verify h-non-inner-derivation`
from the repository root. See also the [central-lift rank tests](CENTRAL-LIFT-RESULT.md).
