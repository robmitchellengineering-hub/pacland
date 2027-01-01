# Dimension-independent signed Walsh fusion contraction on dense Wilson links

2 January 2027. Parent 0146d6bb (WILSON-REPLICA-BRANCHCORE-JAN02.md). This round tackles the summed fusion operators, not another local scalar norm fit. It proves a uniform contraction of the COMPLETE Walsh bank of coupled Haar projectors at a nontrivial representation-labelled link, for every connected compact simple G, independent of the highest weights, β and lattice size. It also gives an exponentially small full signed Walsh bank on an entire book seam. The remaining difficulty is the contraction of general dense cores with their actual common-preparation sources and denominator. Written mathematical proof and independent exact SU2 controls; no Lean replay, no claim of B.

## 1. Complete link projector, not individual scalar Haar norm

Consider an active link with m face incidences (m≤6 in the four-dimensional hypercubic Wilson action, before additional source-word occurrences). At each face incidence f there are two fixed representation slots V_(f,0), V_(f,1), carrying irreducible unitary representations, dualized in both lanes if the face orientation requires it. Place all slots in the common metric tensor space

    H = ⊗_(f,σ) V_(f,σ).

For a swap mask s∈{0,1}^m, the two independent Haar link variables act on the slots A_s={(f,s_f)} and its complement respectively. Their Haar integral is the orthogonal projector P_s onto the invariants for the subgroup

    H_s = { (g on A_s, h on A_s^c): g,h∈G } ⊂ G^(2m).

All P_s act on the *same* H, with metric and slot order fixed. In particular P_s=P_(s xor all). This is the exact high-valence contraction used in the preceding seam calculation; no pairwise matching is assumed. Define the Fourier bank, including the empty label, and the positive average

    F_j = 2^-m Σ_s (-1)^(j·s) P_s,       A=F_0=2^-m Σ_s P_s.    (1)

The normalized transform is crucial. Odd |j| gives F_j=0. Each F_j is selfadjoint and -A≤F_j≤A. Orthogonality of the real Walsh characters implies the **operator-valued Parseval identity**

    Σ_j F_j* F_j = 2^-m Σ_s P_s² = A.                         (2)

No commutation of P_s is used. Different irreducible labels on the two replicas do not require a unitary permutation between unequal spaces: H_s is defined by its action on the actual fixed slots. This differs from comparing the uncontracted scalar face Walsh norms in WILSON-REPLICA-HAAR-JAN02, whose ratios tend to one. Here the contraction acts after the exact *joint* Haar projector is formed.

## 2. Non-Abelian slot isolation, quantitative and dimension independent

Assume G compact connected with simple non-Abelian Lie algebra. There is an integer C_G such that every g∈G is a product of at most C_G commutators. An elementary proof suffices here: for a finite set h_i∈G the images of 1−Ad(h_i) span the Lie algebra. Indeed their joint orthogonal complement is the common fixed space of Ad(G), the Lie algebra center, which is zero; finite-dimensionality chooses a finite set. The product map (X_i)↦∏_i [exp X_i,h_i] has surjective derivative at 0. The submersion theorem gives a neighborhood of identity in a bounded commutator product. Take a symmetric open neighborhood inside it. Its powers cover the connected group (their union is an open subgroup), and compactness gives one finite power covering G. This proves the asserted finite C_G without using any highest-weight estimate.

For any slot a=(f,σ), choose two lane subsets A_s,A_t whose intersection is exactly {a}: their choices agree at f and are opposite at every other incidence. A group commutator of a diagonal element supported on A_s and one supported on A_t is supported only on {a} and may take any commutator value there. (For m=1 the individual lane actions are already available.) Therefore every element of the full direct product G^(2m) is a product of at most

    N = 8 m C_G

elements of the subgroups H_s: isolate each of 2m slots by at most C_G commutators, each of length four. This bound is deliberately loose, independent of all representation dimensions.

Write P_* for projection onto the invariants of G^(2m). It is the product of the individual slot invariant projections. For irreps it is zero as soon as at least one slot is nontrivial, and is identity on the all-trivial one-dimensional assignment. For any v∈H and h∈H_s,

    ||(ρ(h)−1)v|| ≤ 2 ||(1−P_s)v||.

Telescoping a length-N word of unitary group elements and averaging over the full product gives

    ||(1−P_*)v|| ≤ 2N max_s ||(1−P_s)v||.

Set η=1/(4N² 2^m)>0. Since every P_s preserves the common invariant subspace and its complement,

    1−A ≥ η (1−P_*),                                        (3a)
    A|_(P_*⊥) ≤ (1−η)1,                                      (3b)
    ||F_j|_(P_*⊥)|| ≤ 1−η,                                    (3c)
    Σ_j ||F_j v||² ≤ (1−η)||v||²       for v⊥ran P_*.          (3d)

For (3a) use the average of ||(1−P_s)v||² and the maximum bound above. For (3c) use -A≤F_j≤A; (3d) is (2). Thus the complete Walsh map v↦⊕_j F_jv has norm at most sqrt(1−η) on every nontrivial irrep assignment, even on a six-valent dense link. **No growth with β, cutoff degree or irrep rank enters this constant.** Every individual nonzero projection P_s has norm one, so the averaging in (2),(3) is essential. The trivial assignment passes exactly through the empty label and must not be removed from the partition.

The algebraic projector and Parseval identities hold for any compact group. The dimension-independent nontrivial-sector bound above uses connected perfect G. For an Abelian control G=U(1), two face pairs with charges (1,1,-1,-1) yield P_s=1 for every mask in a nontrivial label assignment; no such bound follows. Do not extend (3) to disconnected compact images without a component-group audit.

## 3. Restricted masks: exactly identify the source cancellation of common modes

For any nonempty mask set M, assign a profile to every slot, namely its bits of membership in A_s for all s∈M. Group identical profiles into classes. The subgroup generated by the H_s, s∈M, equals the product of independent diagonal copies of G on those classes. Inclusion into that product is immediate. Conversely use iterated intersections of the A_s or their complements: a commutator of diagonal actions on two sets acts only on their intersection; bounded commutator generation as in §2 isolates any nonempty profile class in finitely many words. The common invariant projection of these masks is therefore the product of invariant projections on those profile classes.

For a closed-book seam with two odd central source marks, the class terms in the trace of this common projection cancel whenever their page profiles are distinct modulo global complement. Specifically exchange the representation lanes of all pages in a profile class (pages whose pair of slot profiles is the same). The product of invariant multiplicities of the two complementary slot classes is unchanged and vacuum coefficients are unchanged; the sign is reversed if exactly one odd marked page is in that class. Thus in the summed representation contraction the common invariant contribution is identically zero in that case. Individual terms of the common projection need not vanish. For a repeated finite sequence of such masks, the product off the common range has norm <1 uniformly over all irrep assignments: the same bounded-word proof applies to this generated subgroup, and if a block of length l includes all M, its norm-drop sum telescopes. In detail, writing v_j=P_(s_j)v_(j-1), D²=||v||²−||v_l||²=Σ||v_j−v_(j-1)||², every mask defect on v is at most sqrt(l)D. On the complement, the subgroup comparison gives ||v||≤2N_M sqrt(l)D. Hence a block contracts by sqrt(1−1/(4N_M² l)). This applies for any fixed block length and fixed mask set. It is not a statement that an arbitrary twist sequence must have many such repetitions. This gives a signed non-Abelian explanation of why merely having a partial shared invariant at a junction is not automatically a physical nondecaying mode.

## 4. Whole high-valence book-seam Fourier bank at physical length

Use the genuine common-loop book contraction from the previous round (m disk pages of independent interior, L common seam links). Let F_total be the sum of page areas, fixed coupling β. Mark two distinct pages with bounded finite central character-polynomial functions O_p,O_r. Use exact Wilson w=exp(−βℓ), I=∫w. Denote the uncentered local Wilson weights after disk contraction by k_f, and the source-replaced weights by a_f. Keep the original doubled **unnormalized** source numerators. On fixed page irrep labels, each edge swap mask is independent in the Fourier transform over all Lm incidence bits. Consequently the whole Fourier coefficient at boundary labels (j_1,...,j_L) is exactly the trace of the product F_(j_1)...F_(j_L), times the scalar page coefficients. This follows by distributing the L independent finite normalized Fourier sums in the trace formula of the preceding round.

For a nontrivial fixed assignment let D_H=dim H and q=1−η. Iterating (3d) on each column of the identity yields

    Σ_(j_1,...,j_L) ||F_(j_1)...F_(j_L)||_HS² ≤ D_H q^L.

The trace Cauchy-Schwarz inequality then gives an l² norm of the full scalar trace bank at most D_H q^(L/2). The all-trivial assignment has zero odd source coefficient, so it does not appear. This is a complete sum over the bank, with no factor counting the individual Walsh labels.

For a central character polynomial O define W(O)=Σ dπ |oπ|, which is submultiplicative by tensor-product decomposition and dimension multiplication. The exact Wilson exponential has nonnegative character coefficients aπ and Σ dπ aπ=w(1)=1. Hence Σ dπ |(wO)_π|≤W(O); also |aπ/dπ|≤I. Disk coefficient for n faces is aπ(aπ/dπ)^(n−1), and for one marked face replace the first aπ by the coefficient of wO. Their dimension-weighted absolute sums are at most I^(n−1), and W(O)I^(n−1), respectively. The two odd differences contribute at most a factor 4. Thus by the triangle inequality in the l² space of the *full signed coefficient bank* C_hat and the exact group bound above,

    ||C_hat||_l² ≤ 4 W(O_p) W(O_r) I^[2F_total−2m] q^(L/2).   (4)

All representation sums here converge absolutely in the dimension-weighted norm just used; the argument passes from character-polynomial approximation of the full exponential. Equation (4) is an unnormalized bound, relative to bare I^(2F_total), not an isolated-book partition substitution. At L≥cD and β=O(log D), m≤6, the prior Haar small-ball lower bound makes I^(-2m) only polynomial in β. For sources with W(O) growing at most as a fixed polynomial calibration in D, the complete seam Walsh bank is superpolynomially small. This is a genuinely uniform high-valence seam estimate on the full exponential Wilson law for connected G; the finite SU2 examples are not the proof.

Careful: the original all-unswapped numerator is C(0,...,0)=Σ C_hat, not an l² norm. Equation (4) does not bound that sum without either exterior l² control or signed cancellations. It does give a dual Hölder bound against any specified exterior label bank with bounded l² norm, using unchanged full normalization. We have not established such a bound for arbitrary exterior Wilson sources or generic pairWord.

## 5. Arbitrary dense branch wiring: exact contraction before closing the core

For fixed representation labels at every active face, a general active lattice support is a tensor network of the local P_s with indices contracted at face corners (and source insertions). The local Fourier transform over independent incidence masks factors link-by-link, producing precisely the F_(e,j_e) at every link. Eq. (2) implies the tensor product of these open complete Walsh maps has operator norm ≤∏_(nontrivial e) sqrt(1−η_(G,m_e)), independently of how many links have valence ≥3. All trivial slots retain their vacuum channel. Thus the attenuation mechanism does apply to dense branch links **before** contracting exterior wiring; no large degree-two patch is needed.

For a crude closed-core scalar estimate in the face-only case, let D_inc be the dimension product of all face-lane incidence slots across all links. Each face corner pairing is a metric identity tensor, Frobenius norm sqrt(dπ); reversing an orientation transposes/bends the appropriate wire, preserving Hilbert-Schmidt norm. The tensor of all corner pairings has norm sqrt(D_inc). The tensor of local Fourier operators has squared Frobenius norm summed over the whole bank ≤D_inc ∏_(nontrivial e)(1−η_e) by (2). Cauchy-Schwarz therefore gives for the full fixed-label scalar bank

    ||C_hat_fixed||_l² ≤ D_inc ∏_(nontrivial e) sqrt(1−η_e).    (5)

This is a valid dimension-independent contraction of the *normalized tensor bank* but a very coarse estimate of the bare scalar network: here D_inc contains dπ once per incidence, whereas on a closed book trace it appeared only once per page slot. It cannot simply be absorbed into partition normalization. General words can have additional tensors on the wires and must be lowered explicitly before applying a result. Equality restrictions and face parity labels may be imposed AFTER the complete l² bound (restricting the bank cannot increase its norm), but summing unrestricted signs or l¹ absolute values is a different operation.

This identifies the changed quantitative bottleneck: instead of trying to prove a uniform local norm ratio of raw face terms (known false), complete Walsh fusion provides uniform local l² attenuation. We must now prove a weight/metric comparison for the real exterior wiring of the full common-preparation three-return score, retaining the common global partition and vacuum sector. Neither multiplying D_inc factors nor counting all active animals absolutely closes B. This is the next specific connection, not a claimed mass gap.

## 6. Independent exact replay

Run python3 -O research/yang-mills/check_replica_walsh_gap.py. Reuses prior exact SU2 invariant bases from check_replica_fusion.py, but here constructs full metric projectors, verifies idempotence and selfadjointness, all signed Walsh matrices and operator Parseval, then certifies strict metric positive definiteness of (7/8)1−A on all sampled nontrivial assignments via exact rational LDL. Cases: valence 2,3,4 all tested (including all eight fundamental slots nontrivial at valence 4); two dense valence-six configurations with each face represented, including eight nontrivial slots; vacuum preserved. Zero global torus weights suffice because every projector annihilates the other global torus weights. A four-page label choice exhibits a common invariant for only two masks (0,5), yet no common invariant for all masks, and the three-fold complete-bank contraction is verified by iterating Σ F_j X F_j. Abelian control demonstrates perfectness essential. The computed 7/8 is only a certified upper bound for those finite samples, NOT the general constant. The general dimension-independent constant follows from §2. No native Lean replay yet.
