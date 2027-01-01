# Signed boundary resummation and genuine higher-valence Wilson fusion

2 January 2027. Parent 6f2081fa, WILSON-REPLICA-SURFACE-JAN02.md. No repeat of the closed-surface identity. This round integrates *open degree-two patches into the remaining higher-valence core*, retaining boundary links and the original full Wilson partition. All-group written contraction and selection rules; independent exact continuous SU2 controls. No Lean replay or B claim.

## 1. Open-patch kernel on retained boundary holonomies

Let S be a connected orientable combinatorial 2-manifold face patch with F faces, genus g and b boundary circles (b≥1), with degree two at internal edges, one incident patch face at each boundary edge. Internal edges have NO external face or source factors in the particular active expansion being contracted. Boundary links can couple to arbitrarily high-valence exterior factors. The internal dual adjacency graph must be connected. This is an actual degree-two subnetwork, not an assumption that an arbitrary full four-dimensional Wilson patch has free internal edges.

For central symmetric face weights w_f=Σ a_(f,π) χ_π, integrate only internal Haar links and retain the boundary holonomies h_1,...,h_b, in the induced orientations. Schur matching across every internal edge forces a common irrep π. Integrating an internal edge identifies the two index strands and gives d_π^-1; each internal vertex contributes d_π and each boundary circle retains a character trace. Since boundary edges and vertices have equal counts, V_internal-E_internal=χ(S)-F. Thus the exact boundary tensor is

    K_S(h_1,...,h_b)
      = Σ_π d_π^χ(S) ∏_f [a_(f,π)/d_π] ∏_j χ_π(h_j).         (1)

This includes disks, cylinders, multiple boundary components and handles without summing over or integrating the exterior. Replace one local marked w by A=wO, with central inversion-symmetric bounded continuous O, to obtain K_A with the same formula. Multiple local replacements are possible. For polynomial weights the derivation is finite; for bounded continuous symmetric central sources use uniform approximation by averaged matrix polynomials, followed by the actual Haar integral. For F≥3 the relevant Wilson series with one source is absolutely summable by Parseval as below. The API surface_kernel in check_replica_branchcore.py implements (1) for finite exact character data.

## 2. Real centered Walsh resummation, no surface partition substitution

In the doubled active-face expansion of WILSON-REPLICA-HAAR-JAN02 define a centered unmarked factor W_f(s)-I_f², where W_f(s)=w_f(U_f^s)w_f(V_f^s) and I_f=∫ w_f. Its local Walsh coefficients are exactly r_f(S) from the preceding rounds. At one marked face use odd tensor A(U)w(V)-w(U)A(V); at that face the one-pair marginal also vanishes. Keep the boundary swap bits arbitrary.

Sum all consistent internal Walsh labels. Equivalently average the product of local centered tensors over common internal edge swap bits. At any internal edge the common swap is simply a relabeling of the two independent Haar variables, so after integration the answer is independent of every internal swap bit. Set these bits to zero, while retaining every boundary bit. Expand each centered factor as raw doubled weight minus scalar. In the equivalent expansion of the raw product as centered plus scalar, any nonempty proper centered face subset has a free internal edge against its complement (by connected dual adjacency). Its full-pair marginal is zero even with fixed boundary holonomies, so that term vanishes. With a mark, each proper subset containing the mark vanishes in exactly the same way. Therefore the effective signed patch tensors are

    E_S(h,k) = K_S(h)K_S(k) - ∏_f I_f²,                       (2)
    O_S(h,k) = K_A(h)K_S(k) - K_S(h)K_A(k).                    (3)

For a given boundary incidence swap pattern evaluate h,k using those swapped boundary links; keep the individual boundary links to allow arbitrary exterior source factors. The boundary Walsh coefficient is the exact Fourier average of (2) or (3) over those boundary bits. This is **sum before absolute values on a real active patch**, not a product of local norm estimates. The signed output can be substituted into any exterior contraction with matching boundary labels, by linearity. The original full denominator Z_global² remains untouched; in particular no division by the isolated surface partition is made.

For identical exponential Wilson w=e^(-βℓ), I=∫w, set Rπ=aπ/(dπ I). For connected compact G, use the proven small-ball comparison (previous round §4), 0≤Rπ≤1−κ_G/β for nontrivial π. Since |χπ(h)|≤dπ, the boundary traces in (1) cost at most dπ^b and χ+b=2−2g≤2. Thus for F≥3, with

    ε_F = I^-1(1−κ_G/β)^(F−3)
        ≤ e(1+2√2)^d β^(d/2) exp[−κ_G(F−3)/β],

we have uniformly over ALL boundary values, any genus or boundary count,

    |K_S/I^F − 1| ≤ ε_F,
    |K_A/I^F − m_O| ≤ ||O||∞ ε_F,   m_O=∫A/I.

For the marked kernel use |bπ/(dπ I)|≤||O||∞ and retain two powers of Rπ for Σ dπ²Rπ²=∫w²/I²≤I^-1. With M=||O||∞, the centered and odd blocks have the exact bounds

    ||E_S||∞ ≤ I^(2F) (2ε_F + ε_F²),                           (4)
    ||O_S||∞ ≤ I^(2F) M (4ε_F + 2ε_F²).                       (5)

The Fourier boundary coefficient is bounded by these same sup bounds (unit-modulus signs, normalized average). The volume-dependent factor is a *bare scalar inactive-face weight*, not a surface partition. A large unbranched manifold region can therefore be replaced by an exact small outward tensor before contracting any external high-valence edge. For F≥cD at β=O(log D), suppression relative to I^(2F) beats fixed polynomial source calibration costs in D. It does NOT dominate unrestricted exponential animal count or give a positive relative B margin, and it does not cover a densely branched support with no large manifold regions. Externally coupled internal edges must not be integrated using (1).

## 3. Genuine high-valence seam: the exact invariant projector trace

Take m disk pages glued along a common oriented simple boundary loop with L distinct links. Their interiors are disjoint and closed to external factors except at the seam. After (1), the uncentered page kernels depend only on the seam holonomy and have central character coefficients. Mark two distinct pages by odd central insertions as in (3). A page's character labels in the two lanes are (π_(f,0),π_(f,1)). Its scalar coefficient is a_i a_j for vacuum and b_i a_j−a_i b_j for odd source. A whole-face swap flips the latter sign. Each page can be oriented consistently around the seam because the weights are inversion-symmetric.

At seam edge e the swap mask s_e chooses one of the two labels for each page in lane zero, with the opposite labels in lane one. On the fixed tensor product of all 2m representation spaces, let P_s be the tensor product of the two orthogonal Haar invariant projectors, with tensor slots placed in page order. Haar integration of the two independent edge variables gives precisely P_s; then tracing the cyclic product of edge representation matrices gives

    C(s_1,...,s_L)
      = Σ_{π all lanes} (∏_f scalar_f) tr(P_(s_1)...P_(s_L)).  (6)

For finite polynomial data this is an exact joint contraction. Arbitrary full Wilson weights and continuous sources use uniform polynomial approximations before the Haar integral; no claim of an absolutely summable expansion in high-valence channels is needed. With an arbitrary invariant basis B_s and its metric Gram G_s, P_s=B_s G_s^-1 B_s*, so (6) can be evaluated as traces of products G_s^-1 B_s* B_t. This is the actual H intertwiner operation, not a pairwise Schur rule at degree three or above. A zero invariant space kills that assignment. For unmarked centered pages one subtracts their exact scalar terms (2); alternatively perform each subtracted contraction using a trivial-representation page and the appropriate scalar coefficient. That retains the actual signed numerator. Direct higher-valence twisted values reported below concern the uncentered page factors, before this subtraction, not a claim about every centered term.

### Fusion compatibility at a seam transition

Between adjacent masks s,t, let A be the set of pages whose lane is flipped (symmetric difference), B its complement. Simultaneously flipping all lanes leaves P_s unchanged, so A and B are exchangeable. Before the transition, the invariant spaces are Inv(A_0⊗B_0) and Inv(A_1⊗B_1), where A_i and B_i denote the tensor-product representations in those slots. After it, the pair becomes Inv(A_1⊗B_0), Inv(A_0⊗B_1). If A_0 and A_1 have no common irreducible constituent, the overlap is zero; the same for B_0,B_1.

Proof: write invariant vectors as equivariant maps A_i^*→B_i. Contract the common B_0 slots in the inner product of pre- and post-transition vectors. The contraction is an equivariant map between A_0^* and A_1^*, hence zero if their irreducible constituents are disjoint. The orthogonality applies to every basis vector (including arbitrary linear combinations), giving P_s P_t=0. Exchange A/B for the other condition. In particular if a *single* page is exceptional, its two irreps must be equal, irrespective of the multiplicities in the other pages' tensor products. An odd source on that page then cancels. The proof is independent of group and does not assume rank one.

**Degree three.** Modulo global swap, any nontrivial transition flips exactly one exceptional page. In a three-page book, if the two marked face swap profiles differ nonconstantly along the seam, some transition flips the relative source bit, so one marked page is exceptional, and the entire fixed-twist contribution is zero. Twists on the remaining unmarked page can survive. This is an exact new higher-valence zero rule, not the closed-degree-two proof.

**Degree four and above.** Two-versus-two transitions may instead match tensor-product representations without matching individual page labels. The general singleton rule no longer suffices. A genuinely signed new contraction follows below.

## 4. Exact higher-valence examples on an actual 4D square seam

Use one lattice square plus caps consisting of the other five faces of cubes in distinct transverse signed coordinate directions. The interiors are edge-disjoint; all share the original square's four boundary links. Use two caps as marked pages. The first positive Wilson Taylor cutoff at β=1, omitting its common scalar exp(-2), is w=2+u, u=Re quaternion, and mark A=u (O=u/(2+u)). Disk cap contracts to K=32+u/256 and K_A=u/256. The independent direct cap check fixes the four vertical links to identity and integrates the four upper edges. Each variable has degree at most 2; the eight signed-axis quaternions are exact continuous Haar cubature for this integrand. For each of eight boundary holonomies, all 32 face-subset products are checked; 64 pairs independently verify centered (2) and odd (3).

Three-page seam (two caps and base square): exact Z=268443649/131072 and untwisted doubled marked numerator 15/512. Formula (6) independently gives the same number. Using degree-two positive Wilson Taylor cutoff w=5/2+2u+u²/2 and its coupling derivative A=2+3u+u² verifies five marked-exceptional twists vanish term by term; the unmarked-only twist survives with exact nonzero rational value. All SU2 triple intertwiner invariants built from bracket powers were separately tested by 46 raising/lowering checks.

Four-page seam (three caps and base square): index pages 0,1,2,3; mark caps 0 and 1. For degree-one positive cutoff above, masks around seam (5,6,0,0) (bits by page index, so flip pages 0,2 on first edge and 1,2 on second) give

    C(0,0,0,0) = 2013298681/67108864,
    C(5,0,0,0) = 0,
    C(5,6,0,0) = -3/16384,
    C(3,5,0,0) = +3/16384.

Thus the unequal marked profiles DO survive at genuine degree-four seams, and their fixed-twist sum may be negative or positive. The source coefficients' signs cannot be removed before the invariant contractions, even though edge Haar projectors are positive. The negative example is independently checked by direct exact continuous SU2 cubature: group the last two unswapped links into one Haar variable per replica (now six Haar quaternions). Each has polynomial degree at most four; the 24-cell (eight signed axes and 16 half-hypercube vertices) matches all S³ moments through degree four, checked explicitly. All 24^6 configurations evaluated with integer quaternion coordinates and no floating-point sums. (6) with exact nonorthogonal four-valence invariant Grams agrees. Further K=1 and K=2 twist controls passed. These are exact cutoff calculations, not the full exponential value for those masks and not directly Walsh coefficients or a physical transfer inequality.

## 5. Replay and exact remaining work

Run python3 -O research/yang-mills/check_replica_branchcore.py and python3 -O research/yang-mills/check_replica_fusion.py. First script: 46 independent Lie derivative controls, all 256 cap subset values including boundary source values, 128 centered/odd pair controls, exact degree-three and continuous degree-four Haar values (including 24^6 evaluations). Second script constructs SU2 invariant spaces in Sym^n monomial basis by exact weight-zero raising kernels, Hermitian metric diag(1/binomial(n,k)), and multiplies Gram overlaps. All nine exact mixed-valence fusion controls PASS, including signed 2-versus-2 transitions.

New useful connection to B: compress the manifold regions of an active support into exact small signed interface tensors (4),(5) in the **original** numerator; then apply the seam fusion zero rules before evaluating any remaining high-valence contractions. Degree-four two-versus-two transitions cannot be bounded by the previous pairwise-copy cancellation rule. In actual 4D supports adjoining branch seams need not be common-loop books; trace formula (6) is the exact seam case, and the full H intertwiners are required at general junctions. The next research step is to identify a quantitative signed resummation controlling those surviving fusion networks (including densely branched configurations without large patches), not count individual absolute weights or assert a uniform local contraction. No B, source lowering, native Lean or full continuum result claimed.
