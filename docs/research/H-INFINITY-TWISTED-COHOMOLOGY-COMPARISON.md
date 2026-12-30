# Intrinsic binary–ternary fingerprint

Follow-up to [H∞ and the Reconstructible Universe](H-INFINITY-RECONSTRUCTIBLE-UNIVERSE.md), Part V. Input: presentation 0 on research/h-universality-dec28, previous commit 8f717e11.

For each character chi:G→{±1}, let d(chi)=dim H¹(G,F3_chi). A homomorphism to S3=F3⋊C2 with fixed sign is exactly a crossed homomorphism z, satisfying z(uv)=z(u)+chi(u)z(v). For each signed letter x, its coefficient in a relator row is the product of preceding signs times 1 for a positive letter and -chi(x) for an inverse. Sum repeated coefficients. Gaussian elimination over F3 gives dim Z¹=25-rank. Subtract 1 for nontrivial chi (the coboundary space), 0 otherwise.

Enumerated all 128 assignments to seeds 1,4,6,7,11,20,26, propagated signs through single-unknown equations, checked all 36 relators, and computed the ranks directly from the 25-generator words. Histogram d→count: 0→16, 1→48, 2→62, 3→1, 4→1. The trivial character has dimension 4 from the known abelianisation. Total Hom(G,S3)=81+3*(16+48*3+62*9+27)=2316. This independently agrees with permutation enumeration. Histogram is invariant under abstract group isomorphism, which permutes the sign characters.

## Exact comparison controls
All three groups have abelianisation Z^4 ⊕ C2^3.
* Abelian group itself: trivial d=4, all 127 nontrivial d=0. Hom count 81+127*3=462. Commuting image with a transposition lies in its order-two centralizer.
* Free product of four infinite cyclic and three order-two groups: 6^4*4^3=82944 homomorphisms, since an involution generator has four possible images including identity. This is an analytic count, not a matched presentation-complexity experiment.
* PACLAND G: 2316, with nontrivial character dimensions 0,1,2,3 distributed as above.

These comparisons establish that the fingerprint detects information beyond abelianisation. They do not establish exceptional H or a universal property. Next compare groups matched on relation structure and class-two quotients; preserve character labels and investigate the full jump loci over odd fields, including the known deck subgroup and its Fourier decomposition. The present histogram is not a complete group invariant. No Lean formalisation or external blinded comparison performed in this round.
