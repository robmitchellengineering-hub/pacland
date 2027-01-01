# Ordered periodic Wilson core: full signed bank without incidence-dimension loss

2 January 2027. Parent 5546c826, WILSON-REPLICA-WALSH-GAP-JAN02. Actual full periodic 4D face network, not a closed-book specialization. Written all-connected-simple-group result; exact continuous SU2 controls. The prior general scalar bound had a product of representation dimensions at *every incidence*. This round removes it, absorbs the remaining face dimension factors in actual Wilson character weights, and proves a volume-independent **unnormalized** full signed Fourier l² decay bound for two central face sources. Full Wilson partition normalization and coherent label summation remain open. Also a sharp obstruction to a pointwise conditional exterior domination. No Lean replay or B claim.

## 1. A single cyclic order for every periodic plaquette

On the L^4 periodic lattice (equal side lengths, L≥2, upstream L≥4), represent positive link e=(x,i) with canonical x∈{0,...,L−1}^4. Sort all links by

    (Σ_a x_a, wrap-first flag, i, x),
    wrap-first means x_i=L−1 precedes a nonwrapping link at equal sum.

For the plaquette in directions i<j at x, name its positive links a=(x,i), b=(x+e_i,j), c=(x+e_j,i), d=(x,j); its loop is a b c^-1 d^-1. If neither direction wraps, order is a,d,c,b; if only i wraps, b,a,d,c; if only j wraps, c,d,a,b; if both wrap, c,b,a,d. (Addition is periodic.) Each list is a cyclic rotation of either (a,b,c,d) or its reverse. When both wrap the equal side lengths are necessary for the indicated tie. This proves simultaneously for every face: choose its traversal orientation and cyclic starting point to obey the one global link order. Inversion-symmetric central weights and sources are unchanged by the face orientation reversal (equivalently permute dual irrep labels). No boundary strip or periodic seam discarded.

For each fixed representation assignment to the face lanes use ONE Hilbert representation slot per face/lane, not per incidence. On the global tensor product H_face, each link e applies the tensor product of representation matrices on its incident face slots and the identity on all others; inverse traversals apply the inverse matrices on their slots. In the consistent global order, taking the trace of their product is exactly the original product of face characters (trace of a tensor product, and each factor sees precisely its cyclically ordered loop). Haar integration of independent link pairs gives the trace of the product of the actual link averages. This applies even with arbitrary dense valence-six supports and all periodic wrapping faces. Source stencils beyond local central faces are not yet covered: arbitrary word loops need not admit this order.

## 2. Preserve the Walsh gap with actual inverse traversal operators

The order uses the physical same face slots, not dual slots for individual incidences. Therefore a link average with a mix of inverse and forward traversals is not generally an orthogonal projector. It is incorrect to replace it by P_s on these same ordered slots. For any fixed incidence swap mask s and one lane write

    T = ∫ R_+(g) ⊗ R_-(g^-1) dg,

where R_+ and R_- are tensor product unitary representations on the plus and minus traversal slots (an empty group of slots is trivial). Completely reduce each into irreducibles and multiplicity spaces. By Schur entry orthogonality the integral on an irreducible pair is zero unless they are equivalent, in which case it is the slot flip divided by dim π in equivalent orthonormal bases; it is identity on multiplicity spaces. It is selfadjoint. For connected compact simple G the only one-dimensional irrep is trivial: its derivative vanishes on the perfect Lie algebra, so the character is constant by connectedness. Thus on the independent trivial sectors the operator is identity; on their orthogonal complement its norm is ≤1/2. For the two lanes combined, let Q_s be the projection onto independent invariants of each sign subset in each lane, and let P_s be the same-slot all-positive Haar projector onto the combined lanes. Q_s≤P_s. The actual mixed operator T_s has

    T_s* T_s ≤ Q_s + (1/4)(1−Q_s) ≤ (1/4)1+(3/4)P_s.          (1)

For empty slots and one sign only this also holds (the one-sign operator is the usual projector).

Let J_j=2^-m Σ_s (−1)^(j·s) T_s. Exact operator Parseval from the previous round gives

    Σ_j J_j*J_j = average_s T_s*T_s ≤ (1/4)1+(3/4)average_s P_s.

By the uniform full-mask simple-group commutator bound on P_s (5546c826), for any nontrivial irrep tuple at a link,

    Σ_j J_j*J_j ≤ q_G,m 1,      q_G,m=1−3η_G,m/4<1.           (2)

The entire trivial tuple gives only the empty Fourier channel, exactly identity. No dimension, β, or traversal pattern enters η_G,m. Equation (2) handles actual orientation order, not an unproved partial-transpose positivity claim. For the hypercubic face-only network put q*=max_(1≤m≤6) q_G,m<1.

## 3. Global signed bank without D_inc

For any fixed face-lane irrep assignment, each edge has its own independent incidence swap mask in the doubled-prior expansion. By linearity and the global trace order, the complete normalized Fourier coefficient indexed by all incidence labels is the trace of the ordered product of the J_(e,j_e) on H_face. Let D_face=∏_(f,σ) dim π_(f,σ) and N_active=count of links incident to at least one nontrivial slot. Each J is embedded in the single H_face as identity on unaffected face slots. Iterate (2) on the columns of the identity in H_face. At trivial links the complete bank preserves norm, at a nontrivial link it contracts. Trace Cauchy-Schwarz gives

    ||C_hat_fixed||_l² ≤ D_face (q*)^(N_active/2).             (3)

Unlike the earlier arbitrary-wiring estimate, there is only ONE dπ factor per face lane. This applies on the full periodic lattice, not only book seams, and does not insert auxiliary degrees of freedom. Multiplying by the actual character coefficients now sums that dimension cost exactly: w=e^(−βℓ), w(1)=1, with aπ≥0, Σπ dπ aπ=1. For A=wO, where O is a finite central inversion-symmetric character polynomial, W(O)=Σπ dπ|oπ| and Σπ dπ|Aπ|≤W(O), using dimension multiplicativity of tensor products. The full exponential character sums converge absolutely under precisely this dimension weight. There is no incidence dimension or representation entropy loss in summing (3).

## 4. Separated odd central sources: unnormalized physical-distance decay

Mark two distinct faces p,r with odd tensors A_p(U)w(V)−w(U)A_p(V), A_r similarly. Unmarked factors use the actual w(U)w(V), all faces retained; no independent face denominator or active-set counting is needed. Group the representation tuples into orbits under exchanging the two labels at each face, before using (3). The set of nontrivial links is constant on each orbit. Local full-face swap changes orbit coefficients by + for vacuum faces and − for marked faces. The summed Fourier bank within an orbit therefore has even incidence degree at every unmarked face, odd at p,r. Simultaneously swapping the two Haar variables at one link makes its incidence degree even; at a completely trivial link only the empty label can occur. These assertions follow by changing variables in the independent mask sums, and hold restricted to each face-exchange orbit (not necessarily to one ordered label assignment).

The selected incidences form a bipartite graph of faces and links with even degree except p,r. In any nonzero orbit bank it has a path from p to r (each connected component of any finite graph has even total degree). Each link node on a simple such path is one of the nontrivial links. Let d_inc(p,r) be the minimum number of link nodes on a face-link path joining the two marked faces on the periodic lattice. It grows linearly with positive physical separation measured in lattice units, before wrapping distance is exhausted. Thus either the orbit bank vanishes or N_active≥d_inc. Triangle inequality in the complete l² coefficient space, summing actual dimension-weighted Wilson coefficients, gives

    ||C_hat||_l² ≤ 4 W(O_p) W(O_r) (q*)^[d_inc(p,r)/2].       (4)

Each source antisymmetric difference costs at most a factor 2 in this weight bound. This result is for the **full unnormalized exponential doubled Wilson source numerator**, no degree-two patch hypothesis, uniform in volume and β, valid for any connected compact simple G. If separation grows like a physical D-step distance at fixed nonzero continuum time, and W(O) grows at most polynomially in D, this suppresses its whole *unnormalized* incidence Walsh bank superpolynomially. This is a concrete global improvement on (5) in WILSON-REPLICA-WALSH-GAP-JAN02. It is NOT a normalized covariance bound: physical covariance is C(0)/(2Z_β²), C(0)=Σ C_hat, not ||C_hat||₂. The Z_β² is the actual full Wilson partition, often very small. We must still control coherent summation and the full physical exterior metric with that same denominator. They are not consequences of (4). Nor are generic smeared common preparations yet lowered to such local marks.

## 5. Exact obstruction to local pointwise relative normalization

At a real 4D lattice link, hold surrounding links fixed. The six staple paths can be assigned independent central ±1 holonomies in defining SU2 (each has its own off-link edge for L≥4). In each replica choose three staples identity and three minus identity, with the two signs opposite at one selected face in the replicas. Write u=Re tr(g)/2 and w(g)=exp[−β(1−u)]. At the unmasked conditional integral each replica's link density is a constant e^(−6β). Swap the link lane at just one mismatched incidence. The two lane staple counts become (4,2) and (2,4); hence

    Z_link,twisted / Z_link,unmasked
      = (∫ exp(2βu) dg)² ≥ p² exp(2β),
      p=Haar{u≥1/2}>0.

This follows from central symmetry for the second lane, and a fixed positive-measure spherical cap. Thus replacing the bare link contraction by a uniformly dominated *pointwise conditional exterior* metric is false even on the actual Wilson staples. This is not a counterexample to a full-law integrated bound: these are prescribed exterior configurations, not a statement of their probability under the actual law. A simpler exact representation obstruction exists too: at m=2, with defining/empty lane labels (ρ,1;1,ρ) and opposite orientations, the unmasked operator is zero (one Haar defining factor per lane), while switching one face yields a nonzero swap/d operator. Consequently the complete positive bank form cannot be relatively dominated by T_0*T_0 uniformly at a fixed label tuple. A successful normalization comparison must use actual exterior averaging, not these two local pointwise assertions.

## 6. Replay and next work

python3 -O research/yang-mills/check_replica_ordered_core.py passes: 59,640 periodic plaquettes on sides 2,3,4,5,7,9 with every wrap type; exact 48-point S³ moments through degree 7 (even moments checked, odd by orbit symmetry); mixed orientation Haar banks with actual continuous SU2 moments on valence 2,4,6 (up to degree six per lane), exact rational-scaled integer Parseval, PSD comparison and strict sampled bound; zero T0 vs nonzero switched operator; full closed cube trace 1/16 using single face-slot dimension 64 instead of incidence dimension 2^24; six-staple polynomial conditional ratio obstruction. Matrix integer calculation uses checked safe integer bounds; no floating eigengap claims.

The working target has changed: incidence-dimension loss removed globally, actual orientation issue resolved, representation summation has no remaining dπ factors, and the unnormalized full coupled source bank now has a physical distance rate. Do not re-prove these. Next use true reflection-positive exterior states and the actual Wilson partition to control the coherent signed bank relatively to the first physical drop. Pointwise conditional bounds are ruled out above; use integrated metric/normalization. Mac actual moment premises and pairWord source lowering remain separate. No native Lean replay or B closure.
