# H experimental moonshots — Dec 30 2026

Status: isolated experiment, not an H identification theorem or production Sextant deployment.
Base: research/h-sextant-integration-dec28 @ 753caafd3eeca5990a4e60930251b1aea5df463c.
Compiler: scripts/h-reconstruction/experimental_product_compiler.py @ 0b3598fcb6db12c26bb41b93fcb8b87de3cb5037.

## Research rule
Prioritise operational capabilities with potentially exponential savings against explicit enumeration, while comparing against efficient existing algorithms (GAP, normal forms, linear algebra, SAT). A successful black-box procedure can become usable before its deeper interpretation is understood; every capability needs explicit domain, certificate, negative control, and an out-of-domain response. Never infer universal validity from samples.

## Pilot 1: compile multiplication from basis probes
Assume marked vector coordinates V=F_2^d, identity zero, and oracle product x*y=x+y+B(x,y) for bilinear B. A hidden invertible linear coordinate change preserves this model. Probe each pair of basis vectors and XOR the two inputs from the oracle output to recover B(e_i,e_j). Extend bilinearly. Let W=span of B(e_i,e_j). If B(W,V)=B(V,W)=0 (checked on bases), both associations expand to x+y+z+B(x,y)+B(x,z)+B(y,z); inverse is x+B(x,x). This supplies a global group certificate for the compiled model. The d² probes determine the oracle exactly only given the stated model premise, or when independent exhaustive comparison is feasible. This is standard bilinear interpolation, not a claim of new general group theory.

## Executed benchmark
Run the committed Python script with -O, in a fetched-source fixture for the pinned H quotient implementation. Exit 0. 
| Model | d | Group order | Training queries | Held-out products | Exhaustive product comparisons | Image rank | Compile seconds | Mutation rejected |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| Actual H S4 quotient implementation, linear scramble | 10 | 1024 | 100 | 1024 | 1048576 | 6 | 0.0004 | yes |
| Synthetic class-two model, linear scramble | 36 | 68719476736 | 1296 | 1024 | 0 | 28 | 0.0297 | yes |
| Synthetic class-two model, linear scramble | 120 | 1329227995784915872903807060280344576 | 14400 | 1024 | 0 | 105 | 1.1438 | yes |

Timings are compiler only, not end-to-end enumeration comparisons. All model certificates passed; held-out checks and inverses passed. Mutation rejection is a targeted negative control on a checked product, not arbitrary corruption detection. Large models are synthetic; their family is known by construction and independent holdouts are not exhaustive. The method uses marked linear coordinates, not an arbitrary opaque encoding. Polynomial query cost vs explicit multiplication table size 4^d is not a proven speedup over efficient existing normal forms. No Mac or live Sextant runtime was modified.

## Next experiments and gates
1. **Blind coordinate discovery**: remove the supplied vector marking; obtain coordinates from group operations, order, commutator, quotient and independently certified generators. Test on shuffled opaque encodings and compare with GAP pc presentations. Reject incompatible cases rather than inventing a marking. Pass: reconstruct authentic H finite quotient and unfamiliar external groups, with explicit isomorphism certificate or obstruction; measure oracle calls/memory/wall-clock against efficient baselines.
2. **Quotient-to-lift compiler**: use multi-channel observations, commutator and central extension data to construct automorphisms and transporters without enumeration. Compare to existing verified H rank-35 lift artifacts, not redo solved lifts. Hold out fresh groups; exact image/relator/kernel verification; issue non-lift certificate only when justified.
3. **Adaptive measurement selection**: use distinct compatible candidates and find a minimum-cost distinguishing observable; compare random probes and greedy information gain. Pass: materially fewer probes on blinded candidate sets, and certificate of identification or declared ambiguity.
4. **Certified cross-field solver**: generate problem translations via verified maps (group-to-linear constraint, Lie algebra, invariant or polynomial representation). Transfer solution back and validate original constraints; compare direct GAP/SAT/linear methods. Pass: out-of-sample workload with substantial measured improvement; no general transfer without a proved correspondence.
5. **Law discovery and operational extrapolation**: identify low-degree laws in bounded families, predict new scales, falsify on adversarial seeds. If a law is certified under a domain premise, compile it into an executable Sextant primitive. No external mathematical conjecture is considered solved on empirical tests.
6. **Proof-carrying dispatcher**: choose representation/backend by measured workload; emit reproducible certificates, assumptions, evidence hash and fallback. Only promote through the integration ledger after independent replay. Keep failed experiments and boundaries.

Priority: 1 then 2/3. Treat H as a candidate representation/discovery framework, not a claim to solve all black-box group or inverse problems. 

## Pilot 2: recover coordinates from opaque group labels

Code: scripts/h-reconstruction/experimental_opaque_compiler.py @ 618e29747a884856789baf9244d2c01108439076. Executed Python -O with pinned fetched H source. Exit 0.

Unlike pilot 1, the solver receives only opaque random 192-bit token labels, equality/hash, multiplication, identity, uniform random sampling and the declared rank n. It receives no bit-coordinate map; the test harness uses a private injective token dictionary. Group premise: free class-two group on n involutions with elementary abelian centre W=Λ²V and V=F₂ⁿ, n≥2, commutator a∧b, d=n+n(n−1)/2. This is a narrow family (includes the actual 1024 quotient), not a universal black-box group algorithm.

Proof: any nonzero a∈V has kernel span(a) under x↦a∧x. Start with noncommuting a,b; collect random samples x whose [a,x] is outside the explicitly maintained elementary abelian span. Once n−1 independent commutators are found, a and selected samples form a basis of V. Enumerate 2^n representatives, one per quotient vector, and test x²=1. Central multiplication does not change squares since W is central of exponent two. In the promised family the original involutions give an involution basis, so a greedy GF(2) basis of qualifying masks recovers n independent involutions. Their pair commutators are a basis of W because the wedge of a basis is a basis. Thus sending standard involutions/commutators to the recovered generators is an isomorphism, under the stated family premise. Verify the centrality and order relations with the original oracle. The learned operation is the normal form and encode evaluates words in the original labels. With bounded random-sample budget it may reject even a compatible oracle. Query work O(2^n+n³+sample budget), storage O(2^n), subexponential in d=Θ(n²), not polynomial in d. Arbitrary opaque-group recognition and large arbitrary-label reverse decoding remain open here.

| Model | n | d | Multiplication queries during recovery | Random samples | Recovery seconds | Full product comparisons | Held-outs |
|---|---:|---:|---:|---:|---:|---:|---:|
| Actual H quotient | 4 | 10 | 148 | 4 | 0.0015 | 1048576 | 1024 |
| Independent D8 via dihedral law | 2 | 3 | 24 | 2 | 0.0002 | 64 | 1024 |
| Synthetic opaque | 8 | 36 | 1300 | 8 | 0.0088 | 0 | 1024 |
| Synthetic opaque | 15 | 120 | 82679 | 15 | 2.2385 | 0 | 1024 |

Small cases also have complete inverse label dictionaries and exact bijection. Actual H original marked word recovered through the new coordinates maps back to witness label 640. Negative control Q8 (same order as D8) rejected because involutions do not span quotient. Large cases have an exact forward isomorphism conditional on family premise and held-out product checks, not a general efficient reverse decoder. Timings from local fixture; no GAP executable in this environment, hence no GAP comparison yet. No Mac or production Sextant mutation. This is a structured group reconstruction using standard commutator/normal-form techniques; no literature novelty or speedup over efficient pc algorithms is claimed.

Next stop: obtain a bank of independent central separating measurement channels, rather than try exponentially many central words. For known linear central observations, certify their rank, decode the commutator images to recover quotient bits, strip the recovered quotient representative, then recover central bits by GF(2) inversion. Require exact forward/reverse agreement and explicit kernel ambiguity when rank deficient. Compare to GAP pc coordinate routines on Mac. Only then consider transfer to existing H lift/detector machinery.
