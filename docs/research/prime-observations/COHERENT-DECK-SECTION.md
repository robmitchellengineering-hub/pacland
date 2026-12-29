# Coherent integral S4 deck section (29 December 2026)

This research round builds on PR #822, head
8745519f8a50ae0d5b27cedeec0cb92fee0127e4. It closes the deck-module
coherence question, independently of the tensor lift. The integration
branch is left untouched for the Sextant session.

## Exact result

Let L=Z^35 with the stored action A_g of D=(Z/2)^4, indexed by four-bit
masks. Let E consist of the pairs (p,P) with p in S4 and P in GL(L)
such that P A_g = A_{p(g)} P for all g. Multiplication uses the usual
permutation composition p(q(i)) and ordinary matrix multiplication.

The extension 1 -> C_GL(L)(D) -> E -> S4 -> 1 splits.

The certificate coherent-deck-section.json stores three explicit
integer 35-by-35 matrices for (01), (12), (23). The verifier closes
these on S4 and independently checks the full 576 composition laws,
384 deck intertwining laws, and all 24 determinants. The 384 products
A_g P_p are distinct, so this also gives a faithful integral
representation of D semidirect S4 on L.

The 24 new representatives correct the particular representatives
from #822. Write C_p = P_new(p) P_old(p)^(-1). Each C_p is in the
integral deck centralizer (all 16 commutation tests checked). All
576 old composition defects P_old(p) P_old(q) P_old(pq)^(-1) are
in that centralizer; exactly 529 are nonidentity. The new defects
are all identity. Over Q the centralizer algebra is the direct
product of matrix algebras on the character spaces, of dimension
4^2 + 14*2^2 + 3^2 = 81. Integrality cuts out the lattice-preserving
subgroup of its units.

## Construction

Use the saturated character basis R from #822, T=4 R^-1. Character
dimensions are 4, fourteen copies of 2, and 3. For a permutation p,
a character-block matrix X_p gives P_p=R X_p T/4. The mod-4 gluing
equation R X_p T=0 mod 4 ensures integrality.

For each adjacent transposition, use the eight invertible liftable
block patterns modulo 2 from #822. Enumerating their 8^3 triples
against the Coxeter relations gives 16 compatible triples in
character coordinates. For each, fix an arbitrary valid mod-4 lift
X0 and write X=X0+2Y. The remaining gluing and Coxeter equations
are linear over F2 in 243 binary block entries (81 per generator).
Twelve of the 16 systems admit a solution. Four are inconsistent.
These are reductions in character-block coordinates, not reductions
of the original integral lattice matrices.

For a coherent mod-4 solution, choose orbit base characters of weights
0,1,2,3,4, respectively masks 0,1,3,7,15. Their stabilizers in S4 have
orders 24,6,4,6,24. Lift the adjacent transposition matrices of each
stabilizer to integer involutions in the prescribed residue classes;
search bounded entries and check the full stabilizer group law.
A successful solution was found with entries bounded by four in these
stabilizer matrices. (This bound concerns the search, not the resulting
35-dimensional matrices.) Lift a mod-4 coset transporter C_c for each
character c using elementary integer row operations. If r_c sends the
base character to c, define the block for p from c to p(c) by

  C_{p(c)} H(r_{p(c)}^(-1) p r_c) C_c^(-1),

where H is the exact stabilizer representation. The middle factors
multiply by the stabilizer law and the C factors cancel. The resulting
full character matrices satisfy the exact group law, agree with the
gluing residues, and thus yield integral deck matrices. The stored
three generators suffice to verify the result without rerunning the
search. No nonexistence assertion depends on the bounded integer search.

## Tensor and Bockstein boundary

The 210-dimensional binary cubic stabilizer from the corrected
quotient is tested by conjugation on its full stored basis. Only
the identity of the new section preserves it; all 23 nonidentity
elements have explicit failing basis indices in the replay output.

All 16 deck elements preserve the binary stabilizer (independently
replayed). Since the normalizer is a subgroup, A_g P_p normalizes
it if and only if P_p does. The intersection of this explicit
order-384 integral group with the binary stabilizer normalizer
therefore has exactly 16 elements: precisely the deck subgroup.

Consequently the 12-dimensional Bockstein obstruction does not
prevent existence of a coherent integral lift of the deck-module
permutations. Preservation of the stabilizer, and therefore descent
to the prescribed Bockstein quotient, is an additional obligation.
The new section is not a tensor lift. This result makes no claim
that every possible coherent section fails tensor preservation.
The order-384 integral semidirect product and the order-384 binary
quotient subgroup must not be identified through this section.

Next: seek centralizer-valued corrections to the coherent section
that preserve the binary stabilizer and induce the prescribed
action on Q. The corrections must satisfy the nonabelian cocycle
equation C_p * (P_p C_q P_p^-1) = C_pq. This replaces the former
general composition-defect problem with the tensor-constrained
section problem. A solution must subsequently verify the actual
cubic tensor and higher structures.

## Replay

From the repository root:

    PYTHONPATH=src python -O scripts/h-reconstruction/verify_coherent_deck_section.py

Exact Python replay, using source-pinned archive data from #822.
All checks passed. No Lean theorem or universal H identification
is asserted. The independent integration session can register a
deck-module coherence claim with this certificate.
