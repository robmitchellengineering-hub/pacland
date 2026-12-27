# Recovering the arithmetic assignment from the squares

27 December 2026 · [Arithmetic verifier](palette_forcing.py) · [Local verifier](local_rigidity.py) · [Global trace theorem](LOOP-FORCING.md)

## The arithmetic result

Use the raw signed edges of presentation 0. Give each a projective integral Hamilton quaternion with **odd scalar and even imaginary coordinates**, of prime squared norm in the unordered set {5,13,17,29}. A reversed traversal takes the conjugate. Require that opposite sides of each face have the same norm, consecutive sides have different norms, and the face product is projectively scalar. No direction is prescribed. Repeated directions are allowed. In particular do not impose an assignment of primes to the deck or impose equivariance.

**Theorem.** Exactly 24 assignments exist on the fixed numbered graph. All are proper signed coordinate rotations of the family at t = 2. The induced projective representation is unique up to conjugation. The norms are forced as follows.

| Opposite-edge component | Unoriented raw labels | Norm |
|---|---|---:|
| A | 11,12,15,19,21,24 | 5 |
| C | 1,4,8,10,13,14,17,18,23,28 | 13 |
| Bit 0 | 2,20,26 | 17 |
| Bit 1 | 6,16,27 | 17 |
| Bit 2 | 5,7,25 | 17 |
| Bit 3 | 3,9,22 | 17 |

The same result holds for all prime norms **at most 29**, because the parity hypothesis forces the prime to be 1 modulo 4.

**Minimum-height corollary.** Allow arbitrarily large prime norms with the same parity and face conditions. Define the height of an assignment to be its largest edge norm. The least possible height is 17, attained by a unique projective assignment up to rotation. Indeed a triangle of adjacent components requires at least three distinct primes, so height is at least the third admissible prime, 17. The computed solution attains it. The enumeration also excludes any different solution through height 29. Minimality is an explicit selection principle. It is not a consequence of the abstract presentation alone.

### Exhaustive proof

1. Join opposite edges of all 36 squares. The resulting six components appear in the table. A and C are adjacent to each other and to every triple. No two triples are adjacent. Hence there are 4 × 3 × 2⁴ = 192 possible assignments of primes to components. The four triples can choose independently. This includes 24 assignments with just three prime colours.
2. Fix the positive scalar representative in each projective shell. Enumeration in the coordinate box of radius ⌊√p⌋ gives p+1 elements for each prime. For each ordered pair of distinct primes form both ordered product tables up to projective sign. Both tables are injective on pairs and have identical key sets, checked directly. Thus two consecutive known letters of a face force the other two, including their orientations.
3. Enumerate raw labels 1,11,15 in their respective shells for each ordered pair of colours on A and C. There are 63,216 three-edge choices. Propagate until either a conflict occurs or no more assignments change. The program checks that every consistent partial assignment reaches all 16 of these edges. This guarantees exhaustiveness without assuming a general confluence theorem.

| A norm / C norm | 5 | 13 | 17 | 29 |
|---|---:|---:|---:|---:|
| 5 | — | 36 | 12 | 36 |
| 13 | 12 | — | 84 | 12 |
| 17 | 12 | 12 | — | 12 |
| 29 | 12 | 12 | 12 | — |

4. For each surviving core and each triple, try both remaining primes and every direction on one edge. The program checks complete coverage after propagation. Take the Cartesian product across the four triples. All 24 successes have the displayed norms. Directly evaluate the 36 faces for each. Only after enumeration compare the set of assignments with the 24 rotations of the prior family. The sets agree. The signed family provides a lift. ∎

### Scope of the arithmetic recovery

The [archive reconstruction](DECK-ORIGIN-AND-KERNEL.md) documents the provenance of the old norm colours. This replay needs no stored prime order, exchange table, measured path, quaternion axis table or fourth edge colour. It derives a canonical answer in the stated arithmetic class. It is a second deduction from the squares under arithmetic assumptions, not an observation made outside the construction. In particular **a bijection assigning four different prime edge norms to the four bits is impossible in this class**. A separate external marking of bits by four primes is a different question and is still ambiguous.

## An independent local result with no arithmetic hypotheses

In the based presentation let the two projective comparisons be

    [10,12,14]     versus [14,12,10]
    [18,6,−21,−1]  versus [−1,6,−21,18].

**Proposition.** In a neighbourhood of ρ₂ in Hom(G,SU(2)), any representation passing both comparisons is conjugate to ρ₂. No invariance, edge integrality or loop-angle hypothesis is needed. The neighbourhood size is unspecified.

**Proof.** Use left perturbations exp(εvᵢ)qᵢ at the 25 based generators. A positive letter contributes the adjoint of its preceding prefix to the corresponding three columns of the word derivative. A negative letter contributes minus the adjoint of the prefix including that inverse. At a scalar word the three imaginary coordinates supply local defining equations. The signed words are all +1 at the reference representation, so near it the projective comparisons also use this chart. Adjoint matrices are rational since normalization divides the sandwich product by the squared norm.

The exact ranks in [local_rigidity.py](local_rigidity.py) are 68 for the 108 × 75 relation derivative, 70 after the first comparison, and 72 after both. The simultaneous conjugation tangent has dimension three, is annihilated by all rows, and therefore exhausts the last kernel. Select 72 independent scalar equations. Their local common zero set is a smooth three-manifold by the implicit function theorem. The conjugation orbit through the reference point lies in this manifold and its local parametrization has invertible derivative there. It contains a neighbourhood of the point in that manifold, proving the assertion.

The original differential kernel modulo conjugation has dimension four. This counts infinitesimal directions only. It gives no assertion that all integrate. An alternative set of four rows fixing the traces of g₁, g₁₀, g₁₄, g₁₈ also raises rank to 72. Their nonzero scalar parts make squared traces equally effective locally. ∎

## Replay

Run `python3 verify.py`, `python3 palette_forcing.py` and `python3 local_rigidity.py` in this directory with Python 3.10+ and SymPy. All products, comparisons and ranks are exact. These two certificates have not been checked in Lean.
