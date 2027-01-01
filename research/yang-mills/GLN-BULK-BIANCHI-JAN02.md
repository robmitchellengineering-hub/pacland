# Dense normalized Wilson components: mixed tilts, Bianchi repair and boundary entropy

2 January 2027. Parent 98a31adc (GLN-NORMALIZED-DELETION-JAN02). This round extends the actual normalized component analysis to an individual arbitrarily dense component and sums two additional classes by exact boundary encoding. The remaining shell-density window is quantified. No assumption that all bad-action configurations are rare, no substituted surface normalization and no B or native Lean claim.

## 1. GLN mining and actual input

Audited GLN pin 2e2c0bfdd88ec0fd0bc137d3b503558aeb2d7474. Additional source inspected: ForMathlib/Combinatorics/SurfaceMap/Contraction.lean blob 0764b1aee1620e75df4017c4ddded54b93f1d438, PlaneNet.exists_wordValue_eq_splice and MergesTo.cons (noncommutative ordered boundary word splicing); ForMathlib/Combinatorics/CardBound.lean blob fceb3c69a2ae868136264777e7bc587ca9ac844d, Set.CardLE.of_injOn and of_fibers; ForMathlib/Probability/SitePartition.lean at the same pinned commit. The surface word splicing suggests deriving exact gauge-adjusted local replacement words rather than treating plaquette products as commutative; the counting source suggests injective boundary codes rather than unrestricted animal entropy. No imported GLN theorem purports to give a Wilson Bianchi bound or Gibbs estimate. The construction below is in the actual Wilson law and needs only the earlier tree/grid, slab and site-fold proofs.

## 2. Mixed partial tilt and full deletion on the SAME measure

Retain notation: L=4n, V=L^4, beta≥2, log beta≤L, X_f=β price(U_f), w=exp(-X), I=∫w dHaar for a single group variable. D,T disjoint face sets. For any fixed 0≤α<1 define partition Z(D,T) with multiplier 0 on D, 1−α on T and 1 elsewhere. Set Y(D,T)=I^(|D|/2) Z(D,T)/Z.

The grid-cover argument of WILSON-PARTITION-TRANSPORT-JAN02 gives, for fixed c=1−α>0,

    I_(cβ) ≤ p exp(Aα),   I≥p exp(−1),
    Aα = d log(3d) + d²/(2c) + log(1+2/c),  d=2r²,

by splitting radius shells and bounding d log(k+1)≤dk≤c k²/2+d²/(2c). So I_(cβ)/I is bounded independently of β. Choose slab direction with |D∩slab|≤|D|/2, drop all other factors, use independent retained-face Haar coordinates, and bound the number of fractional-tilted retained factors by K=3(V−L³). As before,

    I^(|D|/2) Z(D,T) ≤ I^K exp[(Aα+1)K].

Tree lower and b≤BL give log Y(D,T)≤C0(α,G)V for ALL disjoint colored patterns. Site folding now copies two colors (deleted and partially tilted) and scalars I^(|D|/2); both colors have preserved total counts over the two copies. Square-root sharing of boundary weights gives exactly the earlier Gram Cauchy-Schwarz. Maximize log Y − a(|D|+|T|), spread a colored root on the existing n^4 grid, and use the all-pattern bound. This is the same proof as SiteMoment.spread on colored patterns; color-copy and scalar split must be implemented natively (not pretend the binary statement already handles colors).

Thus for fixed α<1 and group there is Kα≥1 such that

    E_μ exp(Σ_D X + α Σ_T X) ≤ Kα^(|D|+|T|) I^(-|D|/2).      (1)

In particular arbitrary fixed fractional tilts have uniform joint moments; this uses α strictly below 1 in T, and keeps the new deletion savings. On two independent actual Gibbs replicas, write Y_f=X_f(U)+X_f(V), a_f=I² exp(Y_f). Squaring (1),

    E[∏_D a_f exp(α Σ_T Y)] ≤ Kα^[2(|D|+|T|)] I^|D|.         (2)

The exact same law and partition denominator occurs here. This is not Hölder across an unproved modified exterior law. For α=49/50 one may take Aα=28d²+102.

## 3. Local non-Abelian Bianchi repair and supercritical sparse tilt

Fix an elementary cube adjacent to f. Gauge-transform the four opposite-plane vertices using the vertical links, so all four vertical links become identity. Let b_i be the four cyclic bottom edges, t_i the transformed cyclic top edges. Side holonomies are conjugate or inverse to b_i t_i^-1, and the top holonomy is conjugate to its original holonomy. Bi-invariant chord metric telescoping gives

    δ(1,∏ b_i) ≤ δ(1,∏ t_i) + Σ_i δ(b_i,t_i).

Here δ=sqrt(price) is the normalized chord from upstream. Cauchy-Schwarz on these five terms yields exact all-group inequality

    X_f ≤ 5 Σ_(g in the other five cube faces) X_g.            (3)

No linearization or commuting holonomy assumption. On a periodic L≥4 4D lattice each f belongs to four cubes; their sets of five other faces are pairwise disjoint (choose either sign in each of the two transverse axes). Consequently any cluster of at most four marked faces containing f leaves at least one cube whose other faces are unmarked. More generally, if a set Q has one such repair cube per f with overlap multiplicity at most J among witness neighbors N outside Q, summing (3) gives Σ_Q X≤5J Σ_N X. For any t<1+1/(5J), choose α<1 with t≤α(1+1/(5J)) and apply (1) with D empty:

    E exp(t Σ_Q X) ≤ Kα^(|Q∪N|).

This is a **true supercritical joint tilt**, including t=1, for geometrically repairable sparse holes. Therefore on such deletions one can strengthen the previous squared normalized bare factor to Kα^[2|Q∪N|] I^(2|Q|). This does not apply to every deletion: put a nonidentity holonomy on one link and all other links identity. Exactly the six incident plaquettes have positive action and their other cube constraints cannot all be retained. This gives an explicit six-face obstruction to a repair assumption on unrestricted sets.

## 4. Normalize dense-component absolute value without any volume penalty

Use exact connected identity of the previous round. For connected component γ containing distinct central marked faces p,r, let f=|γ|, b=|∂γ|, B=∂γ, N=f−2. Multiplying numerator and denominator by the actual omitted Wilson weights yields **exactly its normalized contribution to twice the covariance**:

    Cγ = E_{μ²}[ ΔP ΔQ ∏_(u∈γ\{p,r}) (1−a_u) ∏_(v∈B) a_v ].

This reformulation does not replace the exterior partition: it equals the deletion factor already established, by multiplication under the original probability. Let M=||P||∞||Q||∞, r0=1−I². For small I, r0≥1/2, and since each a≥I²,

    |1−a| ≤ r0 + a·1_{a>2−I²}.

Use the exact positive subset expansion of this bound on γ minus the marks. Define H adjacency on faces by intersection of their closed cube stars (each star has ≤21 faces, so degree ≤440). For a chosen bad subset A from the expansion, divide its connected H-components into:
- small far components, size at most 4, whose cube stars do not meet B;
- all large components, size ≥5;
- small near components, whose stars meet B.

Distinct components have disjoint stars. For each small far component Q choose clean cube for each marked face; witnesses avoid all other A and B by definition. Their union has at most 5|Q| faces, with overlap multiplicity ≤4. Consequently Σ_(Q∪N_Q)Y≥(1+1/20)Σ_QY. Set α=49/50, ε=1/50; α(1+1/20)>1+ε. On a bad face a>1, so replace a by a^(1+ε). Thus all small far factors together are bounded by I^[2(1+ε)|A_far|] exp(α Σ_TY), where T is their own faces and repair witnesses, |T|≤6|A_far|. Treat B and all other selected bad factors by the deletion part D, disjoint from T. Equation (2) yields

    E[∏_B a ∏_A a·1_bad]
      ≤ (Kα² I)^b (Kα^12 I^[2(1+ε)])^|A_far|
                       (Kα² I)^|A_other|.                    (4)

This is a uniform actual normalized bound, including rare signs when R_f negative.

## 5. Sum the bad subsets, then encode the exterior shell sharply

Use r0^(-|A|)≤2^|A| in the subset expansion. Ignoring incompatibility only as an upper bound, sum over all possible H-clusters by product of (1+weight) ≤ exp(sum weights). For each rooted size k an H-animal count ≤440^[2(k−1)] follows by a deterministic tree walk. Small far clusters k≤4: sum weights ≤N c1 I^[2(1+ε)]. Large k≥5: sum ≤N c2 I^5 for sufficiently small I. Small near clusters have a root in the union of closed stars of B, at most 21b possible roots; sum weights ≤b c3 I. Constants fixed per group/α; all counts independent of lattice size. Let I sufficiently small that c1 I^(2ε)+c2 I³≤1/2. Since r0^N≤exp(−I²N), the complete result is

    |Cγ| ≤ 4 M (K' I)^b exp[−I²(f−2)/2]                      (5)

where K'≥1 absorbs exp(c3 I). This is new volume decay of an INDIVIDUAL arbitrarily dense normalized component, with exact shell factor; no dimension factor, no division by bare full partition. It applies to local central face sources as before, any positive-dimensional compact matrix group at sufficiently large β. It is not yet a summability result for every component.

### Exact face-shell encoding and two additional summable classes

For the original edge-adjacency graph (degree≤20), fix root p and deterministic neighbor ordering. Breadth-first explore only accepted faces, marking every newly seen neighbor 1 if it lies in γ and 0 otherwise. For connected γ, exactly f−1 ones and b zeros occur: rejected vertices are precisely the shell. Given the same graph and root, the code recovers γ. Hence

    # rooted connected components of size f with shell b ≤ binom(f+b−1,b).

This is much sharper than counting 400^f for a small shell. With z=b/f, b≤20f and b>0,

    binom(f+b−1,b)(K'I)^b ≤ exp[f z log(H I/z)], H=21 e K'.

For small I, define z_low=I²/(16 log(1/I)), z_high=2H I. If 0≤z≤z_low, the count-weight exponent is ≤I² f/8 (continuous value at z=0), because the function z log(HI/z) is increasing up to HI/e and log(HI/z_low)≤2 log(1/I) eventually. If z≥z_high, it is nonpositive. Combining with (5) gives for either class an upper bound 4e M exp(−I² f/4) per (f,b). Summing over b≤20f and f≥d_pr gives ≤C M I^-4 exp(−I² d_pr/8), using a geometric sum after splitting the exponent. With I^-1 polynomial in β by the prior small-ball lower bound, β=O(log D), d_pr≥cD at fixed physical separation, this vanishes faster than every polynomial D calibration cost. In particular full-volume components with exactly zero or sufficiently tiny shell are now controlled as individual/summed class, while the previously shell-rich class threshold is substantially lowered to O(I).

**Remaining explicit window** z_low < b/f < z_high, unless earlier patch compression applies. In this window this absolute estimate cannot be summed directly: shell code entropy peak z≈I times volume beats exp(−I² f). Sparse repaired shells may improve their individual deletion factor, but one must handle their interactions with bad clusters and the coherent signed sum. The next productive target is normalized resummation of mesoscopic holes, retaining sign and actual Bianchi repair geometry. Do not infer B just from (5), and do not assert that all dense components are now eliminated. Generic calibrated pairWord source lowering and physical signed drop comparison still open.

## 6. Replay and source/verification boundary

python3 -O research/yang-mills/check_bulk_bianchi_repair.py:
- 4096 noncommuting S3 cube gauge transports, side word identities and exact price inequalities.
- 72,954 periodic small-cluster witness choices (four alternative cube shells pairwise disjoint, all sets of ≤4 marks); explicit six-face single-link star obstruction.
- Enumerated 1041 connected rooted sets on finite degree-four cylinder graph, injective boundary binary code and binomial counts.
- 96 colored deletion/partial tilt masks verify best slab count.

All pass. Exact finite controls support word orientation, geometry and coding, not the general compact-group integration or continuum inequalities. GLN source reads pinned; source paths provide reusable formalization templates, not an imported proof of Wilson dynamics. New native target: colored SiteMoment.spread adaptation, actual partial slab coefficients, cube gauge transformation and repair inequality using already verified chord_triangle, injective BFS boundary code. No Lean replay or Millennium claim.
