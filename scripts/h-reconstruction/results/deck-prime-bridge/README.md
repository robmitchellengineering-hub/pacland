# PACLAND H • all five groups and the prime-5 comparison

## Current state (post-merge, Round 1–8)

The identification theorem is assembled in [H-IDENTIFICATION.md](H-IDENTIFICATION.md). One line:
**H = the operational group G with its dense realization ρ₂ : G → SU(2), determined up to the deck
reflection (5↔17)(13↔29); category = pro-2 completion or Tannakian; universal H∞ open (underdetermined).**

Key records, newest first:
- [H-IDENTIFICATION.md](H-IDENTIFICATION.md) — the assembled Step-8 theorem, per-clause provenance
- [UNIQUENESS.md](UNIQUENESS.md) — H pinned up to one ℤ/2 reflection; degenerate slopes collapse
- [CATEGORY.md](CATEGORY.md) — category = Ĝ₂ or Tannakian (faithfulness of (δ,ρ) fails)
- [THREE-OPEN.md](THREE-OPEN.md) — the three closing arguments and their constraints
- [SUPERSEDED.md](SUPERSEDED.md) — corrections to this session's earlier Rounds 2–4
- [MARKING-DEFICIT.md](MARKING-DEFICIT.md) — PR #806: S₄-symmetry, Legendre deficit, 96 residue classes
- [THREE-ROW.md](THREE-ROW.md) — the three-row theorem forcing t = 2
- [INTRINSIC-DECK.md](INTRINSIC-DECK.md) — the characteristic deck quotient and path decoder
- [FLAT-HOLONOMY.md](FLAT-HOLONOMY.md) — the dense SU(2) representation and t-selection

30 Sextant claims registered in `src/pacland/h_reconstruction.py`.

26 December 2026 | PR [804](https://github.com/robmitchellengineering-hub/pacland/pull/804) | audited head [a6b50ff3](https://github.com/robmitchellengineering-hub/pacland/tree/a6b50ff3a59bf37de838c6baf5634a8cbf2e03ba)

**Result.** The five filtered presentations give one group with a fixed map to the same four-bit deck group. A representative is presentation 0 with its stored deck map. The certificate gives mutually inverse generator substitutions. A lifted S4 action on this representative recovers a rational rotation space and a lattice whose norm-4 shell gives precisely the six unit-shifted norm-5 quaternions of the prime construction. The remaining question is whether the measured prime operations and deck marking arise from the same arithmetic construction. Universal uniqueness remains open.

## Update on the prime comparison

[Signed exchanges and deck action](EXCHANGES.md) supersedes the initial next steps below. All 444 calibrated exchange rows match. A linear obstruction and a positive construction on 91 translated copies of the four-bit space are now available.

## Replay

Work inside this directory in the PACLAND checkout. Use ordinary Python with assertions enabled. The main check uses only the Python 3.10+ standard library. Additional calculations were run with Python 3.12 and SymPy 1.14.0.

```sh
python3 verify.py
python3 discover.py > regenerated.json
cmp certificate.json regenerated.json
python3 integral.py
python3 integral.py --direct
python3 bridge.py
python3 exchange.py
```

The three inputs come from [the PR data directory](https://github.com/robmitchellengineering-hub/pacland/tree/a6b50ff3a59bf37de838c6baf5634a8cbf2e03ba/scripts/h-reconstruction/results/class2-quotient). The verifier pins their SHA-256 digests. To check the original files in a checkout, pass the absolute path to that directory as the sole argument of verify.py. The inputs are PACLAND-recovered-presentations.json, PACLAND-group-ring-filter.json and nq-pquot.g. The latter is read as text only. The verification scope excludes GAP execution and Lean kernel checking.

## 1. Why the two families appeared separate

The stored reference −1 has already had tree edges removed. For 0, 2, 8 and 10 the raw square words still include edges 3, 8 and 23. Deleting these gives precisely the 180 words in the GAP script, with generator positions converted to original edge labels. The independent replay checks all 72,000 entries of the stored Fox arrays, verifies that each relator has deck image zero and checks surjectivity.

A signed permutation after the tree is collapsed cannot match the two families' different relator lengths. Before collapse the directed corners recover four vertices with 10, 10, 10 and 26 incident directed edges. The search matches the cyclic square boundaries in both orientations, retaining inverse-edge pairs. An edge symmetry can move the chosen spanning tree. Transport each based loop by following the source tree to its edge, traversing the edge, returning along the tree, applying the symmetry, then collapsing the target tree. This permits words of length greater than one. For −1, use a signed identification with 0 and adjust the deck permutation using an automorphism of 0.

### Certificate semantics and proof

The generator list in certificate.json fixes the row order. A negative entry denotes the inverse of the positive edge label. For each index i, maps[i].forward sends 0 to i and maps[i].backward reverses it. For example, the 0 to 8 map starts with 1 ↦ −10 and 2 ↦ (−7,13,5). These are signed edge labels, never zero-based positions.

The verifier has no dependency on discovery. Each pair of substitutions composes to the identity by free reduction on every generator in both orders. Each sends the 36 relators to precisely the other multiset up to conjugation, inversion and cyclic permutation, with multiplicities. Hence it identifies the two normal closures and descends to an isomorphism. Equality of deck images on generators proves equality on the whole group. Composition through 0 verifies every ordered pair. Thus the deck kernels, functorial quotients, pro-2 completions and group cohomology rings are isomorphic. This does not certify an arbitrary previously selected matrix, correction term or ambient geometric realization.

The 24 additional substitutions on 0 induce the 24 coordinate permutations on the deck group. The verifier checks all 576 products as free words, so this gives a faithful S4 subgroup of automorphisms. Its action on the deck group distinguishes every member. No classification of all automorphisms is assumed.

## 2. Correcting the quotient claims

The maximal exponent-two quotient is elementary abelian of rank seven. In a group of exponent two, xy equals its inverse yx. The [GAP operation](https://docs.gap-system.org/doc/ref/chap47.html#s14) computes a quotient of bounded p-class. For p = 2 use P1 = G and P(n+1) = P(n)^2 [P(n),G]. The layers can contain squares and commutators. The reported successive base-two order increments are not automatically the dimensions of the ordinary lower central factors modulo 2. The isomorphisms above transfer any correct quotient computation to the other inputs at every depth, independently of the reported sizes.

The independent finite calculation in integral.py uses the seven-generator reduction. All relator exponent sums are even. Modulo P₃, the free second layer has seven squares and 21 commutators. Collection reduces the square coordinates by halving the exponent sums modulo two, and retains the 21 commutator parities. The relators are central in this quotient. They have rank seven in these 28 coordinates, leaving 21 and giving total order 2²⁸.

For the ordinary integral calculation, collect free class-two words as (a,c) with central multiplication correction a_j b_i for i < j. First include all commutators of each defining relator with each generator as central relations. The relators now commute with everything. A product of relators is in the commutator module exactly when its exponent vector is an integral syzygy of their abelianized rows. The unimodular left transform in Smith decomposition supplies a full integral basis of these syzygies. Collect their products as additional central relations and take Smith form again.

| Computation | All five inputs |
|---|---|
| Abelianization | Z⁴ ⊕ (Z/2)³ |
| Ordinary γ₂/γ₃ | Z³ ⊕ (Z/2)¹⁴ |
| Smith entries for commutators on 25 generators | 283 units, 14 twos, 3 zeros |
| Same on 7 generators after elimination | 4 units, 14 twos, 3 zeros |

The proposed class-two coproduct of four infinite cyclic and three order-two groups would have six free commutators and fifteen binary ones. It fails this test. Compare [the parallel constructor branch](https://github.com/robmitchellengineering-hub/pacland/blob/research/h-class2-constructor-dec26/docs/research/H-MAGNUS-QUADRATIC-QUOTIENT-DEC26.md), which independently finds a 17-dimensional binary commutator image in its Magnus model.

## 3. From the group action to the quaternion order

The script bridge.py uses rational row vectors, the word substitutions, and the integral Smith basis. On the four-dimensional rational abelianization it solves for an invertible intertwiner to the sign twist of the permutation representation, then checks all 24 matrices. A Hadamard basis splits this into the sign line L and a three-dimensional rotation space U.

The relation space of the rational alternating bracket is precisely L ∧ U. For each word, sum the wedges of its earlier and later signed letters projected to rational abelianization. This is twice the degree-two logarithmic term in the class-two model. Individual letters could have additional central coordinates, which cancel on the integral syzygies used above. The resulting rows have rank three in L ∧ U and vanish on ∧²U. Thus L is the radical of the bracket and ∧²U maps isomorphically to the rational commutator layer. The bracket itself lands in a separate central layer. It is not the Lie bracket of su(2).

On the quotient by L, the 24 rotations preserve the dot product. The invariance equations on 3 × 3 bilinear forms have rank eight. This forces the metric up to scale **for this lifted action**. Project the integral free homology lattice and normalize to its primitive positive integral quadratic form. Up to the displayed orthogonal coordinates the lattice is

    Λ = 2 Z³ + Z(1,1,1)
    q(x) = x₁² + x₂² + x₃²
    Gram rows = (4,0,2), (0,4,2), (2,2,3).

In the Clifford convention v² = −q(v), products of distinct orthonormal axes anticommute and square to −1. Thus the rational even Clifford algebra is the Hamilton algebra B = (−1,−1) over Q. Its norm-one real group is SU(2). See [Voight, Quaternion Algebras, ch. 22](https://jvoight.github.io/quat-book.pdf). This constructs an associated algebra. It does not identify the original discrete group with the compact group.

**Prime comparison.** The six norm-4 vectors of Λ are ±2 times the three axes. Embed them as pure quaternions and add 1. This explicitly chosen operation yields exactly 1 ± 2i, 1 ± 2j, 1 ± 2k, the unnormalized generators of §23.12. Their unital integral span is O₀ = Z + 2Zi + 2Zj + 2Zk. The integral even Clifford order is smaller. The code checks by exact Hermite forms and multiplication that

    Cl⁺(Λ,−q) = span_Z(1, all 36 ordered products of two generators)
               = {a + 2bi + 2cj + 2dk in O₀ | b+c+d even}.

Its index in O₀ is two. This equality concerns integral spans of products, not an assertion about generation of every element as a single word. A choice of orientation can reverse multiplication without changing the symmetric shell or the order. A different lift of the deck action has not been classified.

## 4. Initial work plan before the exchange replay

1. Replay the generator certificate against the pinned inputs and add it to Sextant. Replace the open cross-component claim. Retire the unrestricted class-two model and correct the lower 2-central terminology. Keep universal H open.
2. Test the arithmetic identification on data withheld from this construction. Freeze one orientation, lattice identification and labelling. Use the recovered shell to predict the actual marked 5–13 and 5–17 exchange permutations and sign data modulo the allowed changes of sign. Require one simultaneous intertwiner, with no independent refitting of each prime.
3. Derive the map from the arithmetic operations to the deck images of the 25 generators. The order-two torsion of the abelianization maps isomorphically onto the three-dimensional even-parity subspace of the deck group, verified for all five. A map factoring through the free abelianization alone fails. All 24 permutations lift, so the four coordinates do not by themselves name four primes. Treat 29 as a hypothesis until independently marked.
4. Specify the category of allowed arithmetic objects, marks and equivalences. Prove the comparison is independent of allowed choices or exhibit two different compatible lifts. Test whether additional prime operators force the algebraic group beyond its finite rotation subgroup. The existence of this S4 by itself does not force a continuous symmetry source.

This is an exact computational certificate with a mathematical derivation.
