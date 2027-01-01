# Normalized deletion and connected replica resummation

2 January 2027. Parent b6cc9a39. This round targets the actual Wilson normalization, which previous complete signed Walsh estimates did not control. New written results: a uniform deletion estimate with a *vanishing bare-weight factor*, exact same-denominator connected-component resummation, and summable normalized contributions for two large classes of source-connected active components (sizable exterior shell or sufficient degree-two patch compression). All compact faithful matrix images, with positive-dimensional group for asymptotic smallness. Remaining dense, shell-poor, insufficiently compressible components and generic source lowering still open; no Lean replay or B claim.

## 1. Mining connection and source audit

External GLN audited pin 2e2c0bfdd88ec0fd0bc137d3b503558aeb2d7474, same as GLN-SHARP-WALSH-JAN02. Source paths read now:

- AutomorphicForms/UnramifiedPlaces/GaloisRepresentations/TensorPowerTrick.lean, blob a55a2d4d15a9963a7c39f8376069dcc4033d731e: UnramifiedPlaces.Join.exists_pow constructs arbitrarily high powers in the compared family from ProductsExactOff, then norm_le_one uses a uniform outer norm bound, and norm_eq_one uses inverse-conjugate comparison. **Important lesson:** one must establish actual normalized same-family product realization before using power arguments; cannot remove Z^-r by taking roots.
- GaussianModel/AbcAndZeta/NonTreeFunctional/Tensor/AsymptoticRestriction.lean, blob 7ab7dfe26ca680701ac4927255f16b90cc7cd3d9: ProductsInHull.trans adds error exponents, of_nsmul controls rounding with a zero element and arbitrarily small exponential slack. This models how to compose genuine relative estimates at the right accounting scale. It does not supply the Wilson normalization comparison.
- GaussianModel/AllRanks/Limit/IntersectionPositivity.lean, blob 59e5c555a5de21c1fd3fc5a8a16886009b65a6b4: nef_induction, re_num_mono and norm_num_le use positive semiring closure and a positive dominating integrand. The transferable approach is prove monotonicity *on the actual positive remaining Wilson weight*, not on individual signed intertwiner coefficients.
- ForMathlib/Probability/SitePartition.lean, blob b5138c94a3ae758b9832ee8cf8ad5be3e86c0fec: sitePartition_union gives meet of coordinate partitions, local permutations disjoint from support leave observations fixed. This informs tracking *complete* link stencils when resumming exterior components; the finite source is not itself a Gibbs result.

These are inspected source declarations, not newly imported or rebuilt, and no GLN arithmetic or geometric conclusion is substituted for Wilson inequalities. The main new mathematical result below builds on the earlier GLN-mining site-fold and triangular partition transport (c970e34d), including native-checked generic SiteMoment.spread and total_cost from the original Round 8. The source inspiration is normalization by genuine positive comparison, then additive cost accounting as in the GLN asymptotic machinery.

## 2. Deletion theorem: improve the normalization to a vanishing factor

Use the actual periodic Wilson law on equal sides L=4n>0, β≥2, log β≤L as in SITE-MOMENT-JAN02. Let V=L^4, set of all oriented faces Λ (one orientation per square, |Λ|=6V), w(g)=exp(−β price(g)), I=∫w dHaar ∈(0,1]. For any subset R of retained faces use the unnormalized partition integral

    Z_R = ∫ ∏_{f∈R} w(U_f) d(prior),
    Z = Z_Λ.

No other measure is substituted for the original Z. For deleted S define

    Y(S) = I^(|S|/2) Z_(Λ\S) / Z.                              (1)

Here is a substantially stronger input than a crude whole-volume partition comparison:

    Y(S) ≤ C_G^|S|,       I^|S| Z_(Λ\S)/Z ≤ (C_G sqrt(I))^|S|, (2)

where C_G may be taken exp[256(96+3A+4B)] with d=2r², A=4d²+2, B=8d² from WILSON-PARTITION-TRANSPORT-JAN02. Independent of β, volume, deletion geometry. Note the exponent 1/2 in Y: the factor I^(|S|/2) saved in (2) is essential below.

### Global bound for every deletion pattern, not a monotonicity assumption

For each axis a, choose its nonwrapping temporal slab T_a: all parallel temporal-spatial faces with base coordinate x_a∈[0,L−2], K=|T_a|=3(V−L³). Every face is in at most two of the four T_a. Given S, choose a with |S∩T_a|≤|S|/2. Removing all weights outside T_a from Z_(Λ\S) increases the integral (0<w≤1). The earlier triangular retained face map preserves product Haar, **also for any subset of T_a**, since unused independent face variables just carry factor 1. Consequently

    Z_(Λ\S) ≤ I^(K−|S∩T_a|),
    I^(|S|/2) Z_(Λ\S) ≤ I^K.

Let p=Haar(ball of price≤1/β), b=−log p. The tree lower estimate on the actual Z is Z≥exp(−96V) p^(3V+1). Also I≤∫exp(−βprice/2)≤p exp(A) and b≤BL by the earlier discrete-grid covering. Therefore

    log Y(S) ≤ K(A−b)+96V+(3V+1)b ≤ (96+3A+4B)V,              (3)

using SiteMoment.total_cost. This bound holds for EVERY S (the minimizing slab may depend on S); it is not assumed that the normalized deletion ratios are monotone.

### Dissemination on the normalized deletion law

Use exactly the earlier site cut, ownership and reflected copies, but a marked face receives weight 1 rather than exp(−βprice/2); geometry is unchanged. Boundary marks remain fixed, the shared boundary weight split equally in the Gram factors. Thus the three partition integrals satisfy site-copy Gram Cauchy-Schwarz. Multiplying by I^(|S|/2) preserves it because |S_+|+|S_-|=2|S|; divide all by the same Z. More precisely divide the half functions by sqrt(Z), and multiply the two half Gram factors by I^(|S_+|/4), I^(|S_-|/4), so their squares/cross term give exactly Y(S_+),Y(S),Y(S_-). Also Y(∅)=1 and all Y>0.

Use earlier site-grid Box/fill construction, and generic SiteMoment.spread with (3), a=256(96+3A+4B), n=L/4. It gives the first inequality (2), hence the second. No new native proof is claimed. The native implementation can reuse already checked spread directly, rather than from_total, which assumes monotone positive half-tilt mgf. Required actual premises are the same site-cut realization with coefficient 0, tree lower and slab upper (now subset version), plus the simple four-axis averaging.

For any infinite compact matrix image the normalized Haar has no atom at identity. Dominated convergence thus gives I→0 as β→∞ (price vanishes exactly at identity). For the doubled law,

    (I^|S| Z_(Λ\S)/Z)^2 ≤ (C_G² I)^|S|.                       (4)

This vanishing per-face price is the new useful relative normalization factor; not merely exp(constant × |S|). It applies to actual full-face deletion on the original Wilson sequence. For a finite group I need not tend to zero; (2),(4) still hold in their stated range but we do not assert eventual smallness for finite groups.

## 3. Exact connected component resummation in the ORIGINAL normalized law

Take distinct local central face observables P at p and Q at r, continuous and bounded. For patches below require finite symmetric central character-polynomial sources and set M=W(P)W(Q) with dimension-weighted character norm W; for the shell bound M=||P||∞||Q||∞ suffices. Write W_f=w(U_f)w(V_f). At unmarked faces decompose W_f=I²+R_f. At p,r use odd factors

    B_p=W_p(P(U_p)−P(V_p)),       B_r=W_r(Q(U_r)−Q(V_r)).

The physical doubled numerator divided by Z² is twice the actual normalized covariance. Expand over active centered faces, keeping both marks. Make components using FULL edge stencils: face adjacency means sharing an entire positive link (orientation irrelevant). They then depend on disjoint product Haar link pairs. If the two marks are in different components, exchange the two replicas on all links of just one marked component: centered unmarked factors are symmetric, its lone odd factor flips sign, hence zero. This also follows by summing the consistent Walsh labels. No absolute values precede cancellation.

For a connected face set γ containing p,r, define W_γ to be the integral of the product of the two marked odd tensors and all other centered R_f in γ, on its own full link support and bare product Haar. Its exterior shell ∂γ consists of faces NOT in γ that share a link with γ. Put S_γ=γ∪∂γ and R=Λ\S_γ. In any such term every shell face must be inactive and contributes I². All remaining active sets are allowed in R. Summing them before any absolute values gives the exact product of W_f over R and its independent integral Z_R². Exterior links in R share no link with γ. Even if some share vertices, product Haar is independent. Consequently the exact finite identity, with no convergence hypothesis or removed terms, is

    2 Cov_μ(P,Q)
      = Σ_{connected γ containing p,r}
         (W_γ / I^(2|γ|)) · ( I^|S_γ| Z_(Λ\S_γ) / Z )².      (5)

In particular no detached vacuum component factor is approximated or dropped: all are resummed into the partition on explicitly retained exterior faces. This is the required **actual normalized** operator comparison for each selected connected component, not a surface denominator. Combining (4),(5) replaces the whole-volume Z^-2 loss by the vanishing price per deleted face. New H operation: connected marked component resummation, normalized deletion price; exact code below. Free-edge/Schur pruning may still be done within W_γ.

## 4. Summable normalized contribution of ALL sufficiently shell-rich components

Write f=|γ|, b=|∂γ|, s=f+b. For any arbitrary subset A of faces, some axis occurs in at least |A|/2 of them. For that axis, choose one of L possible translated slab omissions containing at most a fraction 1/L of those faces. Discard all other interactions, using positivity, retain the subset inside that slab. Exact subset triangular transport gives

    Z_A ≤ I^[(1−1/L)|A|/2].                                    (6)

The exponent may be fractional because retained cardinality is at least the exponent and I≤1. No independence under interacting measure assumed. For W_γ use |B_p B_r|≤4 M W_p W_r and |R_f|≤W_f+I²; expand the latter positive factors. Each retained subset A⊆γ containing marks contributes I^[2(f−|A|)] Z_A². By (6),

    |W_γ| ≤ 4 M 2^f I^[(1−1/L)f].

Use (2) in the non-rescaled version Z_R²/Z²≤C_G^(2s) I^-s. The actual absolute summand in (5) is then bounded by

    4 M 2^f C_G^(2s) I^[b−f/L].                                (7)

This is valid with general high edge valence and no surface hypothesis. It is a **relative bound on the original interacting covariance contribution**, unlike the earlier unnormalized bank estimates. For every δ>0, if b≥δ f and L≥2/δ, exponent ≥δ f/2. Each face has at most 20 distinct edge-neighbors (four links, at most five others per link), hence s≤21 f.

Use a deterministic ordered depth-first traversal of a spanning tree: the number of connected f-face sets containing p is ≤20^[2(f−1)]≤400^f (the walk recovers the set), or the tower's existing verified rooted animal bound. Let d_pr be the minimum size of a connected face set containing both sources. Summing (7) over the **whole shell-rich class** yields

    ≤ 4 M Σ_{f≥d_pr} (800 C_G^42 I^(δ/2))^f.                  (8)

At β→∞ the base becomes <1/2, independent of volume, so this class has an actual normalized exponentially decaying contribution in lattice separation. At physical fixed separated central source positions d_pr≥cD, fixed δ and β→∞, this beats any fixed polynomial source calibration and the polynomial number of translates in fixed volume. No sum of unnormalized whole lattice weights used. This is not a bound on the complementary class with b/f→0.

## 5. Sum ALL surface-rich components, including attached branch junctions

Use earlier open/closed degree-two patch kernel (BRANCHCORE, SURFACE). Partition γ into k connected orientable manifold patches with internal links incident to exactly two faces within that patch and to NO other active/marked factors; patch boundaries may meet arbitrary higher-valence faces. Single-face disks allowed. Let patch area n, genus g, boundary count h. In the single-copy unmarked kernel retaining boundary holonomies, Schur formula has dimension power dπ^(χ+h)=dπ^(2−2g)≤dπ². Since Rπ=aπ/(dπ I)≤1 and Σ dπ² Rπ=1/I, uniformly in all boundary fields,

    |K_patch|/I^n ≤ I^-1.

With one marked replacement A=wP, use Σ dπ |Aπ|≤W(P) and |Rπ|≤1. With two marked faces in the same patch, also use |(wQ)_π|/(dπ I)≤||Q||∞≤W(Q). Thus the same estimate gains just W(P) or W(P)W(Q) for the marked replacements (not another I^-1). This bound uses nonnegative actual Wilson character coefficients, no connectedness or asymptotic Rπ gap assumption.

Integrate the internal links of the centered doubled patch. The earlier free-interior-edge argument kills every proper retained centered subset with marks; without marks only the all-empty subset can survive in addition to the full set. Thus a centered unmarked patch tensor is K(h)K(k)−I^(2n), and an odd-marked patch is the appropriate signed sum of two (or four, for both marks) products of kernels. Their uniform bare-relative sup bounds are ≤2/I² for unmarked, ≤2 W(P)/I² for one mark, ≤4 W(P)W(Q)/I² for two. Boundary couplings of these tensors need not factor. Integrating them on remaining link pairs under probability Haar gives the actual active-component bound

    |W_γ|/I^(2f) ≤ 2^(k+2) M I^(-2k).

Multiply by the genuine normalized deletion factor (4) in (5):

    |normalized summand| ≤ 2^(k+2) M C_G^(2s) I^(s−2k).      (9)

For the class having some such patch cover with 2k≤(1−δ)s (in particular k≤f/3 is sufficient with δ=1/3), exponent ≥δ f. Since k≤f, s≤21f, summing all such connected components is bounded by

    4 M Σ_{f≥d_pr} (800 C_G^42 I^δ)^f.                         (10)

This closes the formerly missing entropy/normalization comparison for an entire surface-rich class, not just a single isolated degree-two sheet. Large degree-two regions joined at genuine high-valence seams are allowed. No enumeration of individual patch covers is needed in the count: choose one admissible cover for each qualifying component; estimate once. Fixed δ>0 gives a decaying normalized class contribution as β→∞. The two bounds (8),(10) can partition classes disjointly or be used as an upper bound on their union, with no double-counting problem for an upper bound.

## 6. Remaining critical path and exact source distinction

The criterion can be made quantitative with a shrinking rather than fixed threshold: put δ_β=2 log(1600 C_G^42)/log(1/I), once I<1 and δ_β≤1. Along L=PD and β increasing at most logarithmically in D, the explicit lower small-ball bound on I ensures L≥2/δ_β eventually. Equations (8),(10) then have geometric base ≤1/2 (for (10) this threshold is more than sufficient). Consequently the normalized contribution from any component with b/f≥δ_β OR a patch cover satisfying 2k≤(1−δ_β)s is bounded by a decaying separation tail. The threshold tends to zero with β.

The remaining connected components have small relative exterior shell AND no patch cover with a positive saving s−2k≥δ_β s. They include dense fat branch cores. For these, neither (7) nor (9) supplies a decaying I-power. The universal 13/16 complete Walsh gap and dimension-free ordered global contraction from GLN-SHARP-WALSH are valuable for the remaining signed contraction, but cannot be applied as an l¹ contraction of W_γ or silently divided by Z². Need next exploit higher-valence fusion and positive boundary Gram on the compact/dense class, or find another legitimate normalized resummation. Do not claim (8),(10) exhaust all components. These are physical normalized covariance contributions for local central sources, not yet the general common-preparation three-return score; source exporter and calibrated higher word reduction still required. No B closure or new Lean verification. This is a genuine route improvement: full-volume partition overhead removed, and explicit classes summed absolutely with *actual normalized* decay. It pinpoints the remaining signed estimate more narrowly.

## 7. Exact replay and formalization

python3 -O research/yang-mills/check_normalized_replica_components.py:
- Actual continuous SU2 positive K=1 polynomial Wilson three-page book (two cube caps + original square), exact Haar character moments and previously independently cubature-verified cap-subset kernels. 2048 subset partitions, 512 marked subsets, Mobius transform gives two surviving connected components (marked caps with or without unmarked base). Their bare-normalized weights have opposite signs 1/134217728 and −1/2147483648. Direct same-law numerator 15/512 agrees with exact summed (5), normalized doubled covariance 503316480/72061992688435201. Detached nontrivial cube vacuum partition cancels in the actual exterior ratio. All 2048 deletion ratios in this control ≤1; NOT claimed universally.
- S3 noncommuting triangular chain: all 1296 fields, product Haar bijection and all eight retained subsets factor exactly. 
- 128 deterministic 4D deletion masks verify choosing the axis with at most half deleted faces in its slab.

Native Mac task: implement deletion function Y on PublicWilson.wilsonLaw's actual partition. Extend the retained slab bijection to subsets (already exact product-coordinate consequence); apply the four-axis cardinal bound; reuse tree/grid constants and SiteMoment.total_cost for global upper on log Y; use actual weighted site-fold with deleted price coefficient 0 and half-scalar factors, then existing SiteMoment.spread for (2). This is separate from WilsonAnimals.Moment half-tilt and may share all geometry. Export honest axiom report. Formalize connected resummation and shell/patch bounds after. No reliance on GLN headline or conditional tower theorem.
