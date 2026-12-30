# A global determination of the marked projective representation

27 December 2026 · Presentation 0 · [Exact extension program](six_directions.py) · [36 liftable completions](six_directions.json)

## A theorem in based observables

Let ρ be **any** homomorphism from the recovered group G to SU(2). Write c(w) = (tr ρ(w)/2)², a projective observable. In the fixed based generators put

    X = [11,15]       Y = [19,−21]       Z = [−12,24]
    s = [10,12,14,−10,−12,−14].

Brackets here list letters in order, with negative numbers denoting inverses. Assume

1. c(X) = c(Y) = c(Z) = 9/25.
2. For each of XY, XZ, YZ the value of c is 81/625.
3. c(s) = 1, equivalently the paths [10,12,14] and [14,12,10] agree projectively.

**Then the projectivization of ρ is conjugate to that of ρ₂ on all of G.** No neighbourhood, equivariance, rationality of ρ, height bound or density hypothesis is used. The converse holds. In particular the seven observables determine the entire projective character, even for words of unbounded length. This is a conditional determination theorem. The seven readings have not been independently measured.

After conjugation the signed possibilities are exactly χρ₂ for χ in Hom(G,{±1}). There are 128 such characters by the rank calculation below. They give distinct signed conjugacy classes since the centralizer of the projective image is trivial. Already X and Y rotate about perpendicular axes with angles neither zero nor π in SO(3). Their common centralizer is trivial.

### Reduction to the six directions

Choose projective unit representatives of X,Y,Z with scalar −3/5. Each imaginary vector has length 4/5. For a pair the product scalar is 9/25 minus the dot product. Its absolute value is 9/25, so the dot product is zero or 18/25. The latter exceeds 16/25. Thus the axes are orthogonal. The two possible handednesses are retained.

A representation gives a connection on the raw graph by putting identity on the three tree edges and using the based generators elsewhere. Conversely tree gauge recovers a representation. The six outward letters at the central vertex

    11, −15     19, 21     −12, −24

form three pairs going to the three other vertices. Going out on the first member and back along the second gives X,Y,Z respectively, unchanged by based expansion. By rotating the common frame, each of the three loop values can be written as the square of a different (1+2u)/√5 with u a signed coordinate axis. Indeed the square is (−3+4u)/5. A separate gauge change at each outer vertex puts its two outward values at (1+2u)/√5 and (1−2u)/√5 projectively. To see this, prescribe the first edge using the right action at its endpoint. The fixed loop product determines the second. This uses all six directions once. It imposes no condition on any other edge.

## A stronger enumeration for the calibrated graph

Allow **any** bijection of the six outward edges with the directions 1±2i, 1±2j, 1±2k. The previous reduction gives a subset. The remaining 22 edges range over all real projective quaternions. Impose only the 36 flat projective square equations. Count assignments in this frame modulo the proper signed coordinate permutations. There are 24 such rotations. Any rotation preserving this six-element set belongs to that group. No graph relabelling is taken.

| Stage | Count |
|---|---:|
| Bijections up to rotation | 30 |
| Bijections admitting the next ten edges | 18 |
| Complete projective assignments | 288 |
| Projective assignments passing the reversal | 8 |
| Projective assignments lifting to signed flat connections | 36 |
| Liftable assignments passing the reversal | **1** |

The surviving assignment is in the orbit of the t = 2 solution. Its ten next edges have primitive norm 13 and its last twelve have primitive norm 17. **These two numbers were outputs.** Among the 36 liftable assignments an alternate selection rule gives the identical winner. Require the primitive norms on the last twelve edges individually to be primes congruent to 1 modulo 4. No list of candidate primes, common norm or upper bound is needed. This rule concerns a calibrated raw frame. It is not an invariant of arbitrary vertex gauge choices.

### Proof by real linear transport

All arithmetic is exact. Each square alternating two unknown letters with two known ones reads x a y b = 1 projectively. Hence y is proportional to conjugate(a) conjugate(x) conjugate(b). Account for negative letters by conjugation. This gives a real linear map T on four coordinates with TᵀT = dI, d = N(a)N(b) > 0. The transpose implements the inverse projectively.

Use the twelve applicable squares to transport one unknown root to the ten edges 1,4,8,10,13,14,17,18,23,28 on a spanning tree. For each remaining constraint, let P and R be the two path maps from the root, PᵀP = qI and RᵀR = uI. For a nonzero root v the equation TPv ∼ Rv forces

    (uTP ± √(dqu) R)v = 0.

Both signs are tested. Every required square root is checked to be an integer. Intersect each current subspace with both kernels, dropping zero spaces. Rational elimination computes the real nullspace dimensions exactly. All surviving spaces have dimension one, so primitive integral directions emerge without restricting the initial unknowns. A zero space gives no projective point.

The remaining components of opposite edges are (2,20,26), (6,16,27), (5,7,25), (3,9,22). Each has six squares and two surviving lines for each successful core. There are no constraints left between different triples. Direct multiplication checks all 36 squares on each of 18 × 2⁴ assignments. Each lift test solves a binary linear system with one sign per edge and one equation per face. Its coefficient rank is 18. A consistent assignment has 2¹⁰ signed lifts before fixing the three tree signs, hence 2⁷ signed based lifts. The exhaustive reversal check uses the raw path [10,−3,12,14,−10,−12,3,−14].

Only after this count does the program compare with the earlier family. At t = 2 the three loop numerators are (−3,0,0,4), (−3,−4,0,0), (−3,0,4,0), all with denominator 5. The signed solution satisfies the reversal. This proves the converse and identifies the unique survivor. ∎

## Scope and replay

The result singles out a representation within a specified observation class. It does not show that G forces those observations, make the joint map faithful, identify a universal source of all shadows, assign four distinct primes to the four bits or prove a Yang–Mills estimate. In particular the four triples all have the **same** recovered norm. The 36 records in the JSON are assignments modulo frame rotation, not a claim of 36 inequivalent unframed representations.

From this directory with Python 3.10+ and SymPy run

```sh
python3 verify.py
python3 six_directions.py
python3 six_directions.py --export | cmp - six_directions.json
```

Each record lists its six alphabet indices in outward order and its primitive projective values in raw edge order 1 through 28. The file records both tests. The proof is mathematical with a finite Python certificate. No Lean verification of this enumeration is claimed.
