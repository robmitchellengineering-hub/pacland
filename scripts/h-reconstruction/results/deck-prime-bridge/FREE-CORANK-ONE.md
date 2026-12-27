# Presentation 0 has free corank one

For the marked discrete group G there is an epimorphism onto the integers. There is **no epimorphism onto a nonabelian free group**. Even the finite Heisenberg group of upper unitriangular 3 × 3 matrices over ℤ/4 is excluded as a quotient. Consequently the pro-2 completion has no continuous epimorphism onto a free pro-2 group of rank at least two.

This argument is independent of [the rational cubic obstruction](CENTRAL-LIFT-RESULT.md). It uses a finite target, so its conclusion does not extend automatically to maps to a free rational prounipotent group.

## Reproduce

Run `python free_corank_certificate.py` with SymPy and assertions enabled. The [script](free_corank_certificate.py) reads the [36 original words](../class2-quotient/PACLAND-recovered-presentations.json), erasing tree letters 3, 8 and 23. It verifies the following identities with exact arithmetic.

1. The exponent matrix E has 18 unit, three 2 and four zero Smith entries. The integral character matrix V obtained by normalizing the rational kernel at labels 19, 26, 27, 28 has integer entries and the identity on these labels. In particular any one of its columns maps G onto ℤ.
2. In Smith coordinates a character into ℤ/4 has zero entries at the 18 unit positions and even entries at the three 2 positions. Thus the characters modulo two that lift to ℤ/4 form a space of dimension four, exactly the reductions of the four columns of V.
3. Write a unitriangular matrix by its entries (x,y,z) at positions (12,23,13). The product has central coordinate z+z′+xy′. For any pair of characters u,v on the generators, let q(u,v) denote the central coordinates of the relators when the generator images are (u,v,0). The inverse of (x,y,0) is (−x,−y,xy). With arbitrary generator central entries h the equations become q(u,v)+Eh=0.
4. The script lists six subsets of the 36 relators. Their incidence matrix B satisfies BE = 0 modulo two. Hence Bq must vanish modulo two. On the four liftable characters Bq is bilinear by the product formula. The replay checks all ordered basis pairs, including the diagonal, to verify alternation modulo two.

In order CX, CY, CZ, XY, XZ, YZ for the six minors of the two character columns in the normalized basis, the map from minors to Bq modulo two has matrix

~~~text
0 0 0 0 0 1
0 0 1 0 1 1
0 1 0 1 0 0
1 0 1 0 0 0
1 1 0 0 0 0
1 1 1 0 0 0
~~~

Its determinant is odd. Therefore all six minors vanish, ruling out independent first and second coordinates modulo two. Direct evaluation also excludes all 210 ordered independent pairs, spanning 35 distinct binary planes.

## Consequences and scope

A surjection to the unitriangular group over ℤ/4 would give two independent coordinates modulo two, with lifts to ℤ/4, a contradiction. The two elementary unitriangular matrices at 12 and 23 generate this finite 2-group, since their commutator gives the 13 generator. Thus any free quotient on at least two generators would supply the forbidden quotient. The same argument applies to a continuous free pro-2 quotient because the image of the dense discrete group in a finite discrete quotient is surjective.

In fact every homomorphism from G to a discrete free group has cyclic or trivial image. A subgroup of a free group is free, as seen by taking the subgroup's covering graph of a bouquet of circles and contracting a spanning tree. A noncyclic image would itself be a forbidden free quotient. This concerns G itself and leaves room for free subgroups, finite-index phenomena and targets whose two binary coordinates do not lift. In particular the four-involution quotient is compatible with this result.
