# Generic slope kernel: exact finite separation and residual nilpotence

27 December 2026. Continuation from f0c76da09ad1fc5a525b933c08ce8277c506a279.
Read DECK-ORIGIN-AND-KERNEL.md and holonomy_kernel.py first. The latter already
computes a symbolic gcd for the known witness; do not repeat that search.

## The generic quotient
Let Q_e(t) be the raw quaternion numerator in flat_holonomy.family, and expand
a based word w into raw edges using discover.tree and discover.sub. Write
L for the expanded length. Negative edges use conjugation. The product P_w
has four integer polynomial coordinates, each of degree at most 2L.
Every raw norm is strictly positive on the real line: the four seed scalar/vector
coefficient pairs (1+t-t²,t), (1+t,t), (1,t), (1+t,t(t-1)) have no simultaneous
real zero. All raw values at zero are +1. Thus normalized products are
real analytic on the entire real line, including the slopes excluded from
the nondegenerate chart. The positive polynomial face identities in
flat_holonomy.classify give the signed representations there as well.

The intersection N of all regular-slope signed kernels equals the kernel of
the projective quaternion representation over Q(t). Proof: projective identity
means the three imaginary polynomials vanish identically. The normalized
product is then a continuous scalar in {+1,-1}, equal to +1 at zero.
Conversely identity on infinitely many real slopes forces each polynomial
to vanish. No density or RH assumption is needed.

For any fixed word of raw length L, any 2L+1 distinct regular rational slopes
are sufficient to decide membership in N exactly. For a finite set of words
use the maximum expanded length. This is a finite-word bound, NOT a claim
that finitely many slopes separate all words. An exact gcd of the imaginary
polynomials gives every exceptional projectively trivial slope for a word
outside N. The deck kernel is imposed separately.

## A structural constraint on the invisible part
The Taylor expansion at zero gives a homomorphism into the group of
unit quaternions over Q[[t]] congruent to 1 modulo t. Normalization uses
the unique formal square root of the norm with constant coefficient 1.
Let U_n consist of elements congruent to 1 modulo t^n.
Multiplication shows [U_m,U_n] lies in U_(m+n), and the intersection of all
U_n is trivial. Each U_n/U_(n+1) embeds additively into Q^3 via the leading
imaginary coefficient (the unit norm equation makes its scalar part zero).
The finite jet quotients U_1/U_n are torsion-free nilpotent: if a nonidentity
element has first nonzero coefficient a at degree k<n, its m-th power has
coefficient ma, nonzero for positive m.

Consequently G/N is residually torsion-free nilpotent. In particular N
contains every torsion element and the intersection of the kernels of all
homomorphisms from G to torsion-free nilpotent groups. This is a necessary
constraint, not equality with that residual kernel. The family cannot
detect any element in the intersection of the lower central series.
The combined deck-and-family quotient embeds in D x (G/N); its residual
kernel is N intersect ker(delta). The generic quotient is torsion-free,
but the combined quotient need not be.

## Next exact computation
1. Extract jets of based generators to degree 1, then compare the rank
   with the known rational abelianization rank 4. A missing first-order
   direction is not evidence of a full kernel: test higher jets.
2. Compare successive jet kernels with the existing Magnus certificates,
   respecting lower central weights and marked generator coordinates.
3. Test the 17 free-section words from free_section.json symbolically.
   For each output the imaginary gcd, first nonzero jet and deck mask.
   A nonzero image for each generator does not prove injectivity on F17.
4. Include the independent free-product quotient pi from
   DECK-ORIGIN-AND-KERNEL.md, and distinguish its joint kernel from the
   generic slope kernel. Search for exact surviving words with independently
   certified nontriviality (integer character, free quotient or finite quotient).
5. If RH-derived operators are proposed, require an explicit representation
   or functor on these same marked generators and a separating witness.

Status: paper derivation from the existing family formulas; no new Python
replay or Lean check performed. No assertion of universal H uniqueness.
