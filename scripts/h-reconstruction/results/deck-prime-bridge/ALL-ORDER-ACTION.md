# The rational filtered Lie algebra of presentation 0

This resolves the all-order question in [the earlier handoff](H-CENTRAL-LIFT-HANDOFF.md). The [finite certificate](cube_action.py) and [its output](cube_action.json) use presentation 0. The argument below is a paper proof with exact Python checks, without Lean verification.

Let M be the rational Malcev Lie algebra, modelled by the completed free Lie algebra on the generator logarithms modulo the closed ideal of the BCH relators. Write C,X,Y,Z for the logarithms with labels 19,26,27,28. Let F be the bracket-length completion of the free Lie algebra on X,Y,Z.

**Result.** M is the filtered semidirect product of F by a one-dimensional Lie algebra with generator C. Its action D raises degree by at least two. The associated graded Lie algebra is free on X,Y,Z plus one central line in degree one, in every degree. The filtered center is zero. This does not assert an embedding of the discrete group into its completion.

## 1. Why twelve of the equations follow at all orders

Keep the tree edges in the raw squares, setting their values to the identity during evaluation. A cyclic rotation of a face (a,b,c,d) gives a move replacing (a,b) by (−d,−c). Reversing a face changes the sign of its label. For each listed three-letter start there are two routes to the same end, on adjacent positions 12,23,12 and 23,12,23. For example (−10,−7,12) reaches (21,−25,14) by signed faces (1,31,−13) or (−19,25,−7).

Suppose all relators vanish through degree n−1. In the nilpotent quotient through degree n each relator is now central. The discrepancy between a path before and after one move is a conjugate of the signed relator, so in this quotient it is just that signed relator. Subtracting the signed face counts of the two routes gives a row annihilating the degree n errors. The twelve rows form B. The replay checks every path and verifies that the last twelve columns have determinant 16 in the stored order.

In the completed Lie algebra imposing only the first 24 relators, start at n=1 and apply the preceding argument. The last twelve errors vanish at each step by invertibility over the rationals. Separatedness gives their vanishing in the completion. No assertion about deleting discrete group relations or division by 2 in pro-2 groups is required.

## 2. Three quadratic leading relations

For the first 21 equations the exponent submatrix on the 21 labels outside C,X,Y,Z has determinant −32. Solve for their logarithms successively by degree. At degree n the coefficient of the new unknowns is this same matrix, since every nonlinear term containing a new unknown has degree above n. The result gives mutually inverse substitution and inclusion maps after imposing the first 21 equations, by uniqueness at every order.

For faces 22,23,24 the linear parts now vanish. Their degree-two terms, in columns [C,X], [C,Y], [C,Z], are

~~~text
2   -2    3
0   -1    1/2
2   -1    3/2
~~~

The determinant is 2. The script verifies equality in all 16 degree-two tensor coordinates and independently computes the same matrix by the Schur complement of the 24-variable conjugation system. Magnus increments and logarithms give the same quadratic leads here, since the residuals have zero linear terms and the coordinate change is the identity in degree one.

## 3. Constructing the action, including all higher corrections

Multiply the three log relations by the inverse matrix. They are now [C,x] = H_x(C,X,Y,Z), with H_x of order at least three. For an arbitrary assignment P of elements of F of order at least three to X,Y,Z, let D_P be the continuous derivation with these values. Evaluate each H in the semidirect product with [C,f] = D_P(f). Its value is in F. Denote the resulting triple by T(P).

If P and Q agree below degree n, the difference of the two derivations on a word of length r starts in degree n+r−1. In a bracket of length at least three, a changed occurrence of [C,x] has at least one further letter outside it, or the argument of C already has degree at least two. In either case the change starts in degree at least n+1. Thus T improves agreement by one degree. Iteration from zero defines a unique fixed point P in the complete filtration. This gives a map from M to the resulting semidirect product.

For the reverse map, in M the relations first give [C,x] = 0 modulo degree three. If [C,x] agrees with P_x below degree n, Jacobi gives the derivation rule for every bracket in X,Y,Z. Evaluating H in M therefore agrees with T(P) below degree n+1 by the same length estimate. Induction gives [C,x] = P_x in M. Inclusion of X,Y,Z and C now defines the inverse homomorphism. Both composites fix the generators. In particular there are no hidden higher relations in the free ideal. Its bracket lengths give the lower central filtration from degree two onward.

The resulting dimensions in degrees 1 through 8 are 4, 3, 8, 18, 48, 116, 312, 810. In degrees at least two these follow from the free Lie count on three letters. A direct calculation in the associative semidirect model also made all 36 relators vanish through degree seven. The induction above supplies the all-order conclusion independently of that numerical check.

## 4. The first term and its centralizer

Write abc for [a,[b,c]] in the following display only. The first term D₂ raises bracket length by two. Its coefficients in the stored basis are

~~~text
2 D₂(X) = −XXY + YXZ − ZXY
2 D₂(Y) = −XXY + 2XXZ − YXZ − ZXY + 2ZXZ
2 D₂(Z) = XXZ − YXZ + ZXZ
~~~

These are unchanged on passing from increments to logarithms because brackets with C already vanish in degree two. The XXZ term in D₂(Y) cannot come from an inner quadratic correction. A central element with nonzero C component is therefore impossible. An element with only an F component would lie in the center of a free Lie algebra after taking its lowest nonzero term, also impossible.

More precisely, the centralizer of C in M is spanned by C and log(g17). Faces 33,4,30,6,10,26 give [g19,g17]=1 by direct substitution. The additional direction has degree-one component 4C−X+Y−2Z. The [centralizer check](action_centralizer.py) verifies these substitutions and the finite coefficient facts in the following proof.

Put x=X, z=Z, u=X−Y+2Z, k=[x,z], and δ=2D₂ on the free associative algebra. The cubic formula gives δ(u)=0. Split δ into δ₀ preserving the u count and δ₁ increasing it by one. On each block of x,z letters, δ₀ is the commutator with k. It fixes u.

* On one block the kernel is precisely Q[k]. Using the lexicographic leading word xz of k, the leading word of a homogeneous commuting polynomial must commute with xz, hence be a power of xz. Subtract the corresponding power of k and repeat.
* With several blocks separated by u, the kernel of the sum of the block actions consists of words in k and u. To see this, take maximal first-block degree. Its coefficients on the first block must commute with k by examining degree two higher in that block. Thus the top part is a power of k tensored with a tail. Project the first block to the algebra with k central, zx=xz−k. Its basis is x^a z^b k^c by moving k right and z past x, with the only overlap kzx resolving both ways. This projection preserves degree with k of degree two and kills the first block action. The top tail must therefore be killed by the sum of the remaining block actions. Induct on the number of blocks, subtract the invariant top part, and descend in first-block degree.
* If a homogeneous polynomial is killed by δ, its part with fewest u letters is consequently a combination of words in k,u. At the next u count, project every block to the same algebra with k central. This kills the δ₀ contribution. In the remaining δ₁ contribution, replacing one k by δ₁(k) creates a new u. The coefficient of x on the left and z² on the right of this u is −1, checked by direct expansion. These two marked blocks are the only ones with nonzero x,z exponents. The unchanged powers of k on either side are retained in the basis. Each such output uniquely recovers its input word and the replaced k by joining the two marked blocks with one k. Terms with fewer x,z letters from reordering cannot contribute to this coefficient. Thus every input containing k has zero coefficient. The only remaining possibility in degree n is u^n.

The associative kernel is Q[u], so the Lie kernel is just Qu, as the free Lie algebra on u alone has no higher brackets. A commuting element in M can have its degree-one part removed using C and log(g17). Any nonzero remainder would have lowest degree at least two in F and be killed there by D₂, a contradiction. This proves the centralizer claim in the rational completion only.

## Replay

~~~sh
python cube_action.py > /tmp/cube_action.json
cmp cube_action.json /tmp/cube_action.json
python action_centralizer.py
~~~
