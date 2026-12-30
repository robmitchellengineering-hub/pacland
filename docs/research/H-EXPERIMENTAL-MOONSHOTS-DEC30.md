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

## Pilot 3: observation-driven polynomial reconstruction, inverse coordinates, and active ambiguity repair

Code: scripts/h-reconstruction/experimental_observation_compiler.py @ 68824283759670c699a9a29340cb8a9cc39ff1a5. Executed committed source with Python -O in pinned H source fixture, exit 0. Adds a substantially stronger conditional algorithm, not a general black-box solution.

Premises: same free class-two involution family of pilot 2 (n≥2, d=n+binom(n,2)), group oracle with opaque labels, known n, uniform sampling, and a bank of linear measurements L:W→F₂^h on elementary abelian centre W only, with full rank m=binom(n,2) for reconstruction. The detector bank in these tests is synthetic (random linear combinations of underlying central coordinates), even on the actual H quotient. Existing Sextant detector channels have not been shown to meet this premise.

### Mathematical construction
1. Use measured anchor commutators [a,x] to select n independent quotient directions b_i instead of enumerating their commutator span. In the promised free wedge family ker(a∧−)=span(a). A full-rank detector bank preserves independence. Bounded random sampling may reject a compatible oracle.
2. Calibrate L on c_ij=[b_i,b_j]; their span is W. Measure each square b_i² and solve for its coefficient vector s_i in this commutator basis.
3. For v∈F₂^n, q(v)=∑ v_i s_i+∑_(i<j) v_i v_j e_ij gives the square of a representative. Thus the linear coordinate functions x_i restricted to nonzero involution directions satisfy x_i²=x_i and x_ix_j=∑_t (s_t)_ij x_t. Exactly n nonzero involution directions exist in this family: in original involution coordinates q(v)=∑ v_i v_j e_ij=0 precisely when at most one coordinate is nonzero. They form a basis, so the coordinate functions on them are a basis of the split algebra F₂^n (pointwise multiplication).
4. Build multiplication matrices M_(x_i) of this n-dimensional algebra. They are commuting idempotents. Repeatedly split subspaces into images of M_i and I+M_i. The final n one-dimensional joint eigenspaces give binary evaluation patterns, exactly the involution directions. Evaluate representatives in the group and check squares, independence and centre relators. This replaces 2^n quotient enumeration with polynomial linear algebra. Under the family/measurement premises this certifies the recovered marked isomorphism.
5. For decoding, observe commutators of an arbitrary input with two independent involutions. The combined wedge maps have trivial common kernel; full central measurement rank makes the quotient vector uniquely recoverable by GF(2) solve. Strip the quotient representative and decode its central residual with L. Verify by encoding back to the original opaque token.
6. With a rank-deficient central detector and still-injective quotient measurements, compute the exact affine central ambiguity via ker(L). Produce distinct opaque candidates which have identical observed commutators and residual measurements. Select an available candidate detector nonzero on a kernel witness; its row raises rank. A rank-one defect requires one new independent detector. If no such available detector exists, remain ambiguous. No claim to synthesize a physical sensor. A deficient quotient observation map is rejected. Certificates use the explicit family and linearity premises; rank on generators alone cannot prove arbitrary-oracle sensor linearity.

For full-rank measurement access the construction is polynomial in n and bank size (bounded random search, matrix operations, O(n³) group products for centrality checks, O(n² h) calibration observations; additional polynomial work). Constructed normal form encodes words and decodes arbitrary opaque tokens. No enumeration of the group or quotient is required. Standard algebra/linear techniques combined in this pilot; literature novelty not established.

### Executed benchmark (final run)
| Model | d | Recovery products incl decoder calibration | Samples | Atomic measurement reads | Compile seconds | Exact reverse round trips | Product holdouts | Restored missing rank with one added detector |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| Actual H, synthetic sensors | 10 | 241 | 6 | 476 | 0.0005 | 1024 (all elements) | 1024 | yes |
| Synthetic | 36 | 1087 | 9 | 4176 | 0.0134 | 256 | 256 | yes |
| Synthetic | 120 | 5167 | 15 | 42262 | 0.1513 | 1024 | 1024 | yes |
| Synthetic | 300 | 18231 | 24 | 262132 | 1.2945 | 256 | 256 | yes |

Central ranks 6,28,105,276; quotient ranks 4,8,15,24, two anchors for every full-rank case. Rank-one defect tests gave exact two-candidate ambiguity; selecting one detector restored unique decoding on target and both candidates. Candidate selection used 1,3,3,2 atomic reads respectively. Combined roundtrip and product checks took 0.0848,0.2405,8.9804,13.5417 s. The 300-bit group has order 2^300≈2.037×10^90. Actual H all-element reverse test is not a repeat of pilot 2 all-pairs test, which already established full multiplication agreement. Synthetic heldouts are not exhaustive. 120-bit product query count is ~16x lower than pilot 2's 82679, with extra measurement calls (42262); not a fair unconditional wall-clock comparison or an efficient GAP baseline. Timing local fixture only; no Mac job/production deployment.

### Next gate: actual detector integration
Read existing H detector registry, determine domains and restrictions (central descendants, mod-2 characters, prime-specific and integral channels); calibrate genuinely exposed H observables on verified marked centre, prove their additive restrictions or cite their source identity, compute image rank and explicit kernel. Use independent observer selection on real detector bank, not direct coordinate access disguised as a measurement. If rank deficient, publish obstruction/witness and derive a mathematically legitimate missing sensor or accept ambiguity. Then benchmark against GAP efficient pc normal forms and target a fresh extension/lift workload rather than repeating rank-35 results. General family expansion and automation are separate experiments.

## Pilot 4 — real detector descent and operational repair (31 December)

Source basis: research/h-sextant-integration-dec28, detector modules h_detector.py/h_finite_bank.py and the marked index-0 quotient. Existing external permutation model reused verbatim from 043b8f51c2eff9599fde008775754400612fe7e5, copied to this isolated branch @ d6737b32. New code: experimental_native_detector_audit.py @ b2d36fc2bf89296b9c633e25d2b2a24a2ca399f8; experimental_native_detector_bridge.py @ 86c4214545498fab964c2384b53f56ee49317194. Both Python -O fixture runs exit 0 (SymPy 1.14.0). No native Mac or live Sextant change.

**New distinction and exact calculation.** A detector f on presentation P need not factor through p:P→Q (the order-1024 marked quotient). Representative-specific reads are not valid independent observations of Q. For a finite detector (or whole joint finite detector) f, construct a representative word r(q) for each q by marked generators. Images of the Schreier words r(q)s r(qp(s))^-1 generate N=f(ker p), normal in f(P). The largest quotient of f(P) descending through p is f(P)/N. An element q is invisible to this jointly descended detector iff f(r(q))∈N; correcting r(q) by a stored kernel word gives an explicit word in ker(f) mapping to q. This is exact joint information, not merely stacking individual ranks. The script verifies relators, Schreier witnesses, normality against marked generators, closure, and every nonzero central ambiguity witness. The finite detector bank uses native A/B dihedral readings reduced modulo rotation order m, native UT4, Q16 and SD16. No assertion that infinite A/B, rho or their joint bank with all S3 has the same rank.

| Bank | Rotation modulus | Order of f(ker p) | Raw descends? | Central rank / 6 |
|---|---:|---:|---|---:|
| A | 4 | 4 | no | 0 |
| B | 4 | 1 | yes | 1 |
| A | 8 | 8 | no | 0 |
| B | 8 | 2 | no | 1 |
| UT4 | — | 8 | no | 1 |
| Q16 | — | 2 | no | 1 |
| SD16 | — | 8 | no | 0 |
| A+B+UT4+Q16+SD16 | 4 | 128 | no | 1 |
| A+B+UT4+Q16+SD16 | 8 | 512 | no | 1 |

Only the edge 34 central bit (mask 32, quotient code 512) is resolved by the entire finite joint bank tested; 32 central candidates remain, with all 31 nonzero ambiguity witnesses explicitly replayed for both moduli. Example word (2,2) maps to quotient code 16 (edge 12), but A=B=identity even integrally, UT4=Q16=SD16=identity. The sixth power of generator 2 retains that code and also kills all S3 maps because every S3 element has order dividing six. Signed rho detects this word, so it is NOT a full-bank kernel witness. Raw rho itself cannot descend: generator 1 maps to Q identity but rho(1)=(-1,2,-2,2). No quotient of infinite rho computed; correlations between rho and other maps not resolved. Individual descending quotients of S3 images cannot detect Q's commutator centre (a 2-group quotient of a subgroup of S3 is abelian); this does not replace a joint-bank calculation.

**Operational repair without new synthetic measurement oracle.** The previous independent six-D4 regular permutation representation is used as the actual input representation (degree 48), not re-derived as a new result. On all 64 centre points B mod4 agrees with the last D4 channel's central action. The adaptive scheduler starts with that known channel. It computes an explicit missing central direction, selects the candidate D4 block action distinguishing it, and repeats. Selected channel indices [5,0,1,2,3,4]; kernel witness masks [1,2,4,8,16]; exactly five additional independent binary directions (minimum by rank). The compiler sees permutation tokens, multiplication, sample, identity and actual block-action observations; it never reads ten-bit code coordinates to decode. A complete finite token pool is used solely to provide uniform fixture sampling and exhaustive verification. It validates all 1024 arbitrary-label roundtrips, central rank 6/6 and quotient rank 4/4, preserved original marked witness code 640 through the reconstruction. Source calibration checks original marked generators and all 36 relators. These channels are known block projections on an existing representation, not independent external sensors on arbitrary H, and not newly produced by deriving five unknown physical measurements. The result is a working bridge for this particular mathematical representation.

Next: move beyond replaying known H. On fresh central extensions or group presentations, use the Schreier descent audit to identify actual measurable joint ambiguity and search for extra independent representations (GAP pc/quotient/automorphism backends on Mac, or exact D4 candidates in the bounded environment). Test transfer to a fresh lift or stabilizer task, certify both maps, compare efficient baseline runtime and cost. Keep rank-35 work separate, don't redo it. Production integration owner can expose a typed finite-detector descent / active measurement decoder from these experiments with scoped certificates after independent native replay.

## Pilot 5 — automatic representation discovery and certified extension lift (31 December)

Code: [experimental_representation_discovery.py @ dda7bed4](https://github.com/robmitchellengineering-hub/pacland/blob/dda7bed48d7644b69e03af942cb769444afd31e1/scripts/h-reconstruction/experimental_representation_discovery.py). Final Python -O fixture exit 0. Fresh synthetic marked class-two groups, including coupled non-product presentation; no repeat of rank-35 H lift. No GAP executable in shell, no native performance comparison.

### Capability and scope
Input is an explicit marked class-two elementary central extension, V=F2^n, W=F2^m, commutator b:Λ²V→W, square q:V→W with polar b. Group law in ordered normal form uses bilinear cross term from b and diagonal q(e_i). Neither class nor tensor is inferred from arbitrary opaque input. Test families hide direct-product extraspecial block structure by invertible coordinate changes on both V and W; a fourth input has overlapping pair commutators and radical-square obstruction. No original block basis supplied to discovery.

For each nonzero central character l∈W*, form scalar commutator b_l and quadratic q_l. The radical R_l=ker b_l has q_l linear on it. Kill exactly R_l∩ker q_l via lifts to central involutions in the l-central-character pushout, retaining one central bit and a quotient dimension k=rank b_l+δ, where δ=rank(q_l|R_l)∈{0,1}. Construct quotient normal form and actual homomorphism by change of basis and central residual, not by dropping arbitrary coordinates. Its regular representation has degree 2^(k+1). Lower bound in this specific class of quotient regular representations: cannot kill any vector with nonzero commutator or square for l. This isn't a lower bound on arbitrary permutation degree.

Enumerate all 2^m−1 characters, sort by degree cost, greedily select independent characters. Vector-matroid greedy theorem gives minimum sum of regular quotient degrees among complete central-character bases using this candidate class. If joint radical=0 and centre characters span, joint map is injective; this is tested via exact ranks. Decoder solves combined quotient linear map, strips its representative, solves central residual from independent characters, re-encodes to reject incompatible tuples. Thus operational bidirectional representation, not just an order invariant. Candidate enumeration exponential in m; matrix operations on each candidate polynomial; no all-group enumeration. We do not materialize huge regular permutations.

### Fresh executed benchmarks
| n,m | Group order | Candidates | Discovered degree | Scrambled coordinate-character basis degree | Compile seconds | Roundtrips | Product tests |
|---|---:|---:|---:|---:|---:|---:|---:|
| 4,2 | 64 | 3 | 16 | 40 | 0.0002 | 64 all | 384 generator checks |
| 26,8 | 17179869184 | 255 | 256 | 577792 | 0.0668 | 128 | 128 |
| 48,12 | 1152921504606846976 | 4095 | 672 | 14674427904 | 3.4681 | 128 | 128 |
| coupled 4,2 | 64 | 3 | 32 | — | — | 64 all | 4096 all pairs |

Largest model selected four rank-2, four rank-4, four rank-6 characters; degree = 4(8+32+128)=672. Baseline uses the supplied scrambled central-coordinate character basis, not GAP or an optimized representation. Ratio ~21.84 million in symbolic permutation degree only, NOT speedup or optimal arbitrary permutation degree. Coupled model selected two rank-2 detectors with δ=1, confirming square information beyond the commutator radical cannot be discarded. Larger holdouts are not exhaustive; algebraic homomorphism and injection certificates use explicit normal-form premises. 

### Lift solver
Given invertible quotient A, if b spans W then induced central C is forced by C b(e_i,e_j)=b(Ae_i,Ae_j), solved using the linear commutator image. Verify all pair relations, C invertible, C q(e_i)=q(Ae_i) for each basis element. Necessity follows from functoriality, sufficiency from the group presentation consisting of these relators, elementary central W and normal forms. Map each basis generator to the ordered-word representative of A e_i and centre by C. Triangular quotient/centre isomorphisms imply bijection. Any independent choice of central correction on each generator gives another lift, all 2^(nm) choices (provided A and C fixed). No need to enumerate those choices. This is solving a specified quotient lift, NOT computing the full automorphism group.

Three hidden product fixtures each accepted a known valid transvection, rejected an invertible symplectic transvection violating q with a specific square witness, and rejected a cross-block shear with explicit commutator witness. Positive lifts passed the listed product tests. For 60-bit group the lift family is parameterized by 576 free binary corrections, not instantiated exhaustively. Joint representation and lift results are independent capabilities that compose through the verified decoder. This applies to finite elementary central class-two groups, not the integral/rank-35 tensor lift.
 
Next experimental improvement: remove 2^m character search by finding rank-2/low-rank loci through tensor algebra or rank-metric search, compare with exhaustive optimum on bounded cases, then target actual GAP-generated independent presentation + fresh quotient automorphism, not only planted block data. Consider candidate generation, proof of optimality or explicit approximation, real backend cost and integration owner routing.

## Pilot 6 — tensor-atom discovery without full character enumeration (31 December)

Code: experimental_tensor_atom_discovery.py @ 38b3e840518c0eee069356971e0f1e89dab98042. Python -O executed successfully with previous pilot source; uses equivalent incremental basis elimination for the previous detector/decoder. No GAP executable here; no Mac or production change.

Goal: eliminate the 2^m central-character enumeration of pilot 5 for structured extensions, and refuse an optimality claim when direct-sum geometry is not certified. Input is explicit marked b,q tensor, not arbitrary opaque group. In an unknown direct sum of scalar-valued nondegenerate symplectic blocks V_i with distinct central basis directions w_i, b(v,V)=span{w_i : v_i≠0}. Consequently U(v)=ann(b(v,V)) is the span of the dual atom characters l_i whose component v_i=0. Neither block coordinates nor dual atoms supplied. Compute U(v) directly by contracting observed tensor and taking GF2 nullspace. Intersect sampled U(v), retaining intersections outside span of already found atoms, until single atoms isolated. No search over all characters. Sample in bounded doubling batches; return unknown if no certificate.

Why the candidate algorithm works in promised family: if every ordered pair i≠j has some U containing atom i and excluding j, plus each atom occurs at least once, any intersection containing at least one unfound atom and >1 atom can be strictly refined while retaining an unfound atom. Greedy intersection therefore finds all atoms. For independent uniform samples and block dimensions r_i, probability of separating ordered pair i,j on one sample is 2^(-r_i)(1−2^(-r_j)); for fixed maximum block rank r_max and min rank >=2 this is at least (3/4)2^(-r_max). Union bound over ordered pairs and missing atoms bounds failure; O(2^r_max log(m/ε)) samples suffice for success probability at least 1−ε, with polynomial subspace work. Thus avoids exponential dependence on centre rank m for bounded block rank; not a polynomial guarantee when block rank grows, nor a general tensor decomposition algorithm.

Deterministic acceptance independently checks selected characters form full basis, sum rank(b_l)=n, common radical zero, q_l vanishes on rad(b_l). These imply V→⊕V/rad(b_l) is isomorphism, each form factors solely through own summand, and any nonzero linear combination of atoms has alternating rank equal to sum of selected block ranks and square vanishes on combined radical. Its regular quotient cost is 2^(sum ranks+1). For any other full character basis, determinant nonzero ensures there is a matching of each basis vector to a distinct atom in its support; each vector's cost is at least that atom's. Hence cost of recovered basis is optimal among all complete binary-central-character regular quotient bases of pilot 5. No exhaustive search required for this certificate and no general minimum permutation degree claim. Compile actual detector maps and joint decoder, verify source roundtrips and product transfer. 

| n,m | Group bits | Nonzero character space | Contraction samples | Discovery seconds | Decoder compilation seconds | Certified degree | Reverse/product holdouts |
|---|---:|---:|---:|---:|---:|---:|---:|
| 4,2 | 6 | 3 | 16 | 0.0002 | 0.0001 | 16 | 64 all elements |
| 48,12 | 60 | 4095 | 128 | 0.0367 | 0.0848 | 672 | 32 |
| 144,36 | 180 | 68719476735 | 512 | 0.8004 | 2.5546 | 2016 | 16 |

Exact baseline in 12-centre case: exhaustive character enumeration 3.8136s, same precise atom set and degree; about 104x measured discovery-only wall-clock improvement on this fixture. 36-centre case not enumerated: optimality proved by structural certificate; group order 2^180, 12 blocks each of rank 2,4,6. Samples/character evaluations differ in cost, so no comparison of 512 probes to an executed 68-billion-query workload. Timings exclude synthetic fixture generation and heldout execution. Larger model checks sampled, exact maps under stated tensor premise. Coupled 64-element negative control refused direct-sum certificate after 128 samples; prior exhaustive method still gives degree32. No detection/recognition guarantee for arbitrary coupled tensors.

Next: go from separated atoms to overlapping tensor geometry. Extract central/adjoint algebra decompositions with exact rank and radical checks; decide whether coupled components can be factored into independent subproblems, or preserve explicit overlap obstructions. Test on independently obtained group presentation/automorphism data (GAP Mac) and measure end-to-end cost; do not artificially promote planted block benchmark into general algorithm claim.
