# Recovering the four-bit quotient and reading it from quaternion paths

26 December 2026 · [Unmarked computation](intrinsic_deck.py) · [Rank certificate](intrinsic_deck.json) · [Path computation](path_deck.py) · [Quaternion family](FLAT-HOLONOMY.md)

## What is intrinsic

For each operational group G, put X = Hom(G,F₂). For c in X let b(c) be the dimension over Q of first cohomology with the sign action g ↦ (−1)^c(g). Define

    Z = {c in X | b(c) = 0}
    D = {u + v | u,v in Z}
    P = D ∪ Z.

On all five input presentations, Z is an affine four-space disjoint from zero. D is its four-dimensional translation space and P is a five-space. **D is exactly the dual of the stored deck quotient.** For a character space V let K(V) be the common kernel of its characters. Every automorphism of G permutes X linearly and preserves b by functoriality. Thus K(D) and K(P) are characteristic in G. Evaluation onto the dual of V is surjective since any missing dimension would give a nonzero character vanishing on all of G.

This recovers the quotient up to isomorphism from the group, without choosing a deck map, a cell decomposition or primes. The construction does not give four canonically named coordinates. The following choice uses the supplied generators.

## Exact rank calculation

The input for recovery is the five explicit lists of GAP relators in [nq-pquot.g](../class2-quotient/nq-pquot.g). No GAP computation is requested. The exponent matrix over F₂ has rank 18, leaving 128 sign characters on 25 generators. For each c evaluate the relators on a crossed homomorphism f with f(gh)=f(g)+χ(g)f(h) and χ=(−1)^c. At a letter x with prefix sign s the coefficient of f(x) is s for x and −sχ(x) for its inverse. This gives a 36 by 25 rational matrix R. Assignments annihilating the relators descend through their normal closure. Principal crossed homomorphisms have dimension zero for the trivial character and one otherwise. Therefore

    b(c) = 25 − rank_Q R − [c ≠ 0].

Every presentation gives the same counts.

| b | 0 | 1 | 2 | 3 | 4 |
|---|---:|---:|---:|---:|---:|
| Number of characters | 16 | 48 | 62 | 1 | 1 |

The unique character with b=3 is deck parity. The three nonzero characters of minimum support on the given generators each have weight three. Taking their sum with parity gives a fourth character. These four form a basis of D. Their evaluations match all 125 stored generator labels after a permutation in each presentation. Changing generators can change this support rule. The definition of D does not use support.

The JSON stores characters as integers with bit i on GAP generator i+1, counting bits from zero. Its coordinates precede matching. The export path reads no marked data. Comparison uses the separate group-ring input only after computing all five outputs.

## A second characterization and the next cover

For a subspace V the rational first Betti number of K(V) equals the sum of b(c) over V. Indeed restriction identifies the sign-twisted cohomology with the corresponding eigenspace of H¹(K(V),Q) because averaging over the finite quotient is exact over Q. All the quotient characters are rational signs and these eigenspaces exhaust the space.

Exhaust the 11,811 four-spaces of X by reduced row echelon bases. Seven attain the maximum 35. D is the only one intersecting each of the other six in dimension three. Every other maximizer has one intersection of dimension three and five of dimension two among its peers. Thus the maximum alone is insufficient, but the intersection data distinguish D.

The seven nonzero cosets modulo D have b-sums 0 once and 24 six times. Consequently **P is the unique elementary abelian extension of the 16-sheet quotient to 32 sheets preserving b₁=35**. The other six give 59. Each nonzero coset modulo P adds 48. The 64-sheet elementary abelian refinements containing P therefore have b₁=83, and the full 128-sheet cover has b₁=179. These statements concern elementary abelian 2-quotients of G.

## Opposite edges and the arithmetic comparison

In each of the four uncollapsed square presentations, identify opposite unoriented edges transitively. The six classes have sizes 3,3,3,3,6,10. Counting traversals of a class modulo two gives a character on loops since each face crosses each class evenly. Compute on the based paths with their tree portions included. The four triples give the same four coordinate characters up to order. The six-edge class gives their sum. The ten-edge class lies in Z. All six generate P. Presentation −1 is already collapsed and is compared through the certified word maps.

For the t=2 assignment on presentation 0 the corresponding primitive quaternion norms are 17 on the four triples, 5 on the six edges and 13 on the ten. For rational projective quaternion values, prime valuation parity of the norm survives rescaling and adds on multiplication. All five presentations give χ₅=χ₁₇ equal to the character of b=3, with χ₁₃ in Z. Thus adjoining χ₁₃ to the deck gives exactly the characteristic 32-sheet quotient. This identifies a coset, not a unique representative of that coset or an intrinsically named prime.

## What this tells us about the five slopes

In presentation 0 let d be deck parity and e the ten-edge character. The norm polynomials F, B, C in the [family](FLAT-HOLONOMY.md) are constant on the ten-edge class, the union of four triples and the six-edge class respectively. On a based path returning to the centre, the latter two counts agree modulo two because every crossing changes sides. Hence for any rational t and prime p the norm character is

    (v_p(F) mod 2) e + (v_p(B C) mod 2) d.

Passing to primitive representatives only removes square factors from norms. Computing directly on all 25 generators gives the following nonzero characters for the five complete-exchange candidates.

| t | Primes giving d | Primes giving e |
|---|---|---|
| −3 | 5, 11 | 37 |
| −2 | 5 | 37 |
| −1/2 | 3, 5 | 13 |
| 2 | 5, 17 | 13 |
| 3 | 5, 17 | 13 |

Thus the unlabelled norm character space is the same plane throughout these five cases. Even the prime-labelled parity data coincide for 2 and 3. Recovering the intrinsic flag D ⊂ P does not independently justify the primitive product condition. An independently marked holonomy on the separating loop would test more than these characters.

## Reading a based path with three extra bits

Use the t=2 ordered quaternion edge steps in the fixed tetrahedral convention of [flat holonomy](FLAT-HOLONOMY.md). Start at the vertex of valence 26. For every step choose its primitive positive-real representative for reading the direction. The running quaternion product can retain its actual central sign. Write the tetrahedral vectors in order as

    (1,1,1), (1,−1,−1), (−1,1,−1), (−1,−1,1).

For every norm-17 step its vector part equals u_i × u_j for one ordered pair of distinct vertices. Reversal swaps i and j. Norms 5 and 17 cross the boundary of the central vertex, whereas norm 13 stays on the same side. The sum of the 5 and 17 valuation parities of the running product before the step therefore tells which side we are on.

* On a norm-17 step leaving the centre toggle bit j. On a returning step toggle bit i. Other steps contribute zero.
* Only store bits 0,1,2. Ignore toggles of bit 3. At a based return the sum of all four output bits equals χ₅ of the endpoint, so the last bit is determined.

For a proof, orient each of the twelve norm-17 edges outward. The opposite-edge triples are precisely the sets of ordered pairs with the same second index j. For each j all three unordered pairs of different first indices occur twice across the squares. Consequently a binary edge assignment supported on norm-17 steps and unchanged by path reversal respects the faces exactly when constant on each of those four triples. This explains the rule and recovers the entire four-dimensional space of such assignments. Using the other endpoint of the ordered pair violates 24 of 36 based relators.

The path checker uses the certified word maps and the original tree paths for the five presentations. It verifies all 125 generators and inverses, 180 relators and agreement with the intrinsic quotient. The word [−7,−14,20,1] gives quaternion +1 and mask 5. Products of its symmetry images exhibit all eight even masks at that very same endpoint. Any algorithm with only the exact running quaternion and an auxiliary state must distinguish at least eight final states there. Three auxiliary bits attain this lower bound. The bound counts persistent information beyond the exact product, with no other path history retained. It does not bound arithmetic workspace.

## Reproduction and scope

From this directory use Python 3.10+ and SymPy 1.14 with assertions enabled.

    python3 intrinsic_deck.py --export | tail -1 | cmp - intrinsic_deck.json
    python3 intrinsic_deck.py
    python3 complete_holonomy.py
    python3 path_deck.py

The GAP-only calculation is independent of the marked inputs at recovery time. The archived data may share provenance. The path test uses the already calibrated t=2 assignment and the certified transports. Neither argument establishes the uniqueness of the arithmetic model, a fourth prime or a faithful representation of G. The step decoder requires ordered edge data. A single final product still loses three bits. These are exact computations with mathematical arguments, without a Lean check.
