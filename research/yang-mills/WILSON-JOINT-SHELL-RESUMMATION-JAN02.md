# Joint shell/bad repair and canonical signed independent-hole resummation

2 January 2027. Parent dbc247bf. This round substantially narrows the remaining intermediate-density class in the original normalized generic source bank and gives a canonical exact resummation of its dominant isolated-shell degrees of freedom. It does NOT yet estimate the signed resummed source expectation; B remains open. Written mathematics and exact finite controls, no new Lean replay.

## 1. Actual dependencies and notation

Use the actual Wilson-law mixed colored moment theorem and non-Abelian cube price inequality of 1f9e0133 (GLN-BULK-BIANCHI-JAN02.md), together with the generic source component expansion dbc247bf (WILSON-GENERIC-SOURCE-BANK-JAN02.md). In the geometric/running range L=4n>=4, beta>=2, log beta<=L, for disjoint face sets D,T, fixed alpha=49/50, I=integral exp(-beta price) dHaar, Y_f=X_f(U)+X_f(V) on two independent actual Wilson replicas,
    E[ product_D a_f exp(alpha sum_T Y_f) ] <= K_alpha^(2(|D|+|T|)) I^|D|,
    a_f=I² exp(Y_f), X_f=beta price(U_f).
These are previously WRITTEN original-normalized estimates, not an additional new Lean theorem. The physical source F,G can be any bounded complex functions of disjoint finite link supports (conjugate one factor when needed). Write M=||F||∞||G||∞, gamma the active faces in their common component of the augmented face graph (source hyperedges both retained), f=|gamma|, B its exact exterior face shell, b=|B|. Then
    2 Cov(F,G)= sum_gamma C_gamma,
    C_gamma=E_[mu²][Delta F Delta G product_gamma (1-a_f) product_B a_f].
This is the actual original law, not a face-subset normalization. Source supports may have several disconnected pieces; each is attached to its whole labelled source vertex.

Let H be the FACE graph of intersecting closed cube stars, each star consists of a face and the other five faces in each of its four incident cubes; at most 21 faces. H degree <=440. Ordinary face edge-adjacency graph has degree <=20. These graphs are used only for combinatorics, not a replacement physical measure.

## 2. Joint repair of shell and rare interior factors

The earlier bound treated all B as unrestricted deletions and repaired only small far bad subsets. This unnecessarily charged every isolated shell face I rather than I². Repair B and bad A TOGETHER.

Put r0=1-I²>=1/2 for small I. Since a_f>=I², |1-a_f|<=r0+a_f 1_(a_f>2-I²). Thus
    |C_gamma| <= 4 M r0^f sum_(A subset gamma) r0^(-|A|)
                      E[ product_B a_f product_A a_f 1_bad(f) ].
Here A is the selected bad set in the positive subset expansion of the inequality, not the actual entire set of bad faces. Let J=A union B and split J into H-components Q. Stars of distinct components are disjoint. For every small Q (m=|Q|<=4), each face f in Q has four disjoint possible cube-witness sets of five other faces. At most m-1<=3 of those sets can meet Q\{f}; no witness can meet another component of J since intersection of closed stars would join them in H. Choose a clean cube for each face of Q. Every witness outside Q is used at most four times. The non-Abelian chord Bianchi inequality X_f<=5 sum_(cube-other) X gives
    sum_(Q union N_Q) Y >= (1+1/20) sum_Q Y,
    |Q union N_Q|<=6m.
For A faces, a_f>2-I²>=1 on the selected event, so bound a_f by a_f^(1+epsilon), epsilon=1/50. B faces need no such event. Since alpha(1+1/20)>1+epsilon, the whole small component's marked factors are bounded above by
    I^(2m+2 epsilon |A intersect Q|) exp(alpha sum_(Q union N_Q) Y).
For large components m>=5 simply use deletion factors a_f, dropping indicators. The T union of all small repaired stars is disjoint from D union of large components, and the individual repaired stars disjoint from one another. Apply the SAME mixed estimate once, not Holder across separately normalized laws. Absorb r0^(-|A|)<=2^|A|. For C=2 max(1,K_alpha^12), obtain
    |C_gamma| <= 4 M r0^f sum_(A subset gamma) product_(Q comp_H(A union B)) omega(Q),
    omega(Q) = C^m I^(2m+2 epsilon |A intersect Q|)   if m<=4,
               C^m I^m                               if m>=5.        (1)
This treats shell and bad interactions uniformly. In particular a single isolated B face has weight C I², never C I; an isolated bad A face has additional small factor I^(2 epsilon); the first possibly unrepaired cluster requires at least five faces. The six-face link-star obstruction is respected. This improves the actual normalized bound at the precise shell geometry where the old entropy was too large.

## 3. Joint rooted encoding without f^4 placement entropy

For fixed local support size s=|A_F|+|A_G|, b<=20 f+6s, so f+b <= c_s f for f>=1 with c_s=22+6s. Fix deterministic orders of all neighbors in both graphs. Breadth-first explore gamma plus the two source vertices, starting at F; accept good faces, bad A faces and the G vertex; reject precisely B faces. Number the first discoveries of face vertices. At the FIRST discovered member of each H-component of J, record its discovery slot, then its rooted H-animal shape and A/B color at each vertex. Every vertex of J is eventually discovered (all A in gamma, all B adjacent to gamma or one of its source vertices). Decode a rooted shape using a deterministic DFS spanning-tree tour of length 2(m-1) and ordered neighbor indices; the color list in first-visit order recovers the face memberships. At later discoveries of already described vertices, their color is known. At any new face not a root slot and not already assigned a color, accept as ordinary gamma. Source G always accepted. Consequently this code reconstructs gamma, A, B exactly: follow the same BFS, allowing accepted A vertices to explore even when described earlier by an H-animal. Any inconsistent code is ignored. This is an injective variable-root H encoding, not a claim that roots occupy an arbitrary f^4 ball.

There are <=c_s f slots; each either unused or contains one rooted H-animal/color record. Count of records at size m <=440^(2(m-1)) 2^m, with precisely one record for singleton B and one for singleton A. Sum weighted codes by (1+W)^ceil(c_s f), or take integer c_s as above. No separate b-sum needed. Allowing incompatible specifications only overcounts positive bounds. For any FIXED u>0 weighting B faces by u and v>0 weighting singleton-B clusters by v,
    W(u,v) <= C u v I² + O_(u,v,G)(I^(2+2epsilon)).
All other records have small-order power: singleton A exponent 2+2epsilon; small size 2–4 exponent >=4; large size>=5 exponent >=5; their exponentially bounded shape counts sum for sufficiently small I. Hence for fixed f, the corresponding weighted sum of (1) is at most
    4 M exp[(-1+c_s C u v+o(1)) I² f].                       (2)
The constants depend only on group and fixed stencil sizes, not the torus, cutoff, tuple placements or beta in the sufficiently large regime.

## 4. Actual contribution of the shrinking window

Three direct consequences of (2) and its weighted variants:

(a) HIGH shell threshold improves from order I to order I². Set u=2, v=1. For b>=K I² f, K=(2 c_s C+2)/log 2, divide by 2^b. For sufficiently small I, the total for this class at fixed f is <=4M exp(-I² f/4).

(b) LOW isolated shell threshold. Let k0(B) be the number of singleton components of B in H. For each A, the count k of singleton-B components of A union B is <=k0(B). Choose u=1 and v=(4 c_s C)^-1<1, then restrict k0(B)<=delta I² f where delta=1/(4 log(1/v)). Since v^k>=v^(delta I² f), multiply the bound by exp(delta log(1/v) I² f). This leaves a strictly negative exponent <=-I² f/4 for sufficiently small I. Thus ALL shells with few isolated sites are controlled, even shell-rich clusters in the old intermediate window.

(c) Nonisolated shell faces and marked bad subsets can be sharply restricted. Weight each B face in a component of J with size>=2 by I^-1/4, and each A face (any component) by I^-epsilon, leaving singleton B unweighted. Then W<=C I²+o(I²): small non-singletons have exponent at least 2(2-1/4)=3.5, singleton A exponent 2+epsilon, large components exponent >=(3/4) m>=3.75. If B face is nonisolated in B, it necessarily belongs to a non-singleton component of J. Thus the weighted comparison penalizes h=b-k0(B) by exp[-(1/4)log(1/I) h], and |A| by exp[-epsilon log(1/I)|A|]. Taking K1=(c_s C+2)/epsilon suffices to control the class h>=K1 I² f/log(1/I) by <=4M exp(-I² f/4). Also the terms of the UPPER-BOUND subset expansion with |A| above that same threshold have the same summable estimate. The latter is not a statement that the entire original source contribution vanishes whenever a configuration has many physically bad sites; A is a subset-expansion index.

All these estimates sum in f>=d with <=constant M I^-2 exp(-I² d/4); no volume overhead, same source graph. d>=cD-O(1) for actual separated physical stencils; I^-1 polynomial in beta, beta=O(log D), and calibrated source amplitudes/tuple counts polynomial in D, so the controlled contributions vanish on the actual generic fixed smears in mesh-first limit at fixed sufficiently large period, and then in volume limit. The original B signed three-return bank inherits these bounds by finite linearity; mean-product terms cancel by translation and sum of coefficients zero.

Thus the only potentially nonnegligible shell class left by these absolute estimates satisfies, for fixed constants,
    delta I² < b/f < K I²,
    k0(B) > delta I² f,
    b-k0(B) < K1 I² f / log(1/I).
Compared to the earlier I²/log(1/I)<b/f<O(I) interval, density is now confined to ORDER I² and almost every shell face is isolated in H. There is also a small selected-bad-set bound for the unresolved terms of the expansion. This is a real narrower contribution of the original normalized source expectation, not an equivalent gap hypothesis.

## 5. Show every such isolated shell hole is genuinely fillable; canonical complete class

Ordinary face-edge neighbors of a square f belong to its H-neighborhood. Proof: pick one adjacent elementary cube and its four side squares. Every edge-neighbor of f shares one of its edges, hence is either the corresponding side square or edge-adjacent to it. If coplanar on the opposite side, the side square still shares the edge and their closed cube stars intersect (the side square and the coplanar neighbor are perpendicular faces in an elementary cube). The chosen four side squares themselves are in the closed cube star and form a connected ring through their vertical edges. Equivalently, all edge-neighbors of f can be joined to one another inside the graph of its edge-neighbors, not using f. This remains true for nondegenerate periodic L>=4. Every face incident to a fixed link is H-adjacent to the other five incident faces.

Let J0 be all singleton H-components of B. For b in J0, every ordinary face-neighbor of b is outside B; a connected ring in the neighbors joins any neighbor of b to an active face neighbor, remaining outside B. Such active neighbor exists: if b touches gamma, immediate; if it touches only a source hyperedge, there are five other faces containing that same source link, H-adjacent and hence not in B. They therefore lie in gamma. It follows that EVERY face-neighbor of b is in gamma. Thus b can be filled without exposing new exterior faces. This is stronger than assuming a hypothetical free hole family.

Define saturated core Q=gamma union J0, with both source vertices still included, and residual shell R=B\J0. All R's H-components have size>=2. Q is connected and has exact shell R. Moreover Q is precisely the common component obtained by deleting R in the augmented graph: no path can leave Q without crossing R. Therefore saturation is canonical, and not a choice of order of hole filling.

For fixed saturated Q,R let
    P = {face f in Q : f has no H-neighbor in R}.
(Only faces, not the two source vertices, may be deleted.) The original J0 is H-independent and subset of P. Conversely, let J be ANY H-independent subset of P. Every face-neighbor of each f in J is in Q (otherwise in R, contradiction), and outside J. If a path in Q uses f, replace its passage between ordinary face neighbors by the connected side-ring detour. If the path enters f from a source vertex, use the corresponding neighbor sharing the source link; such neighbor is in Q and not J, and then use the same ring. Both source vertices remain connected. Consequently Q\J remains connected, and every removed face touches the remaining core. Each residual shell face r in R still touches the core: its original adjacent active face or source cannot be removed, since any face neighbor of r is H-adjacent to R and hence not in P. Hence shell(Q\J)=R union J exactly. J consists of precisely the singleton H-components of that shell, while components in R unchanged. Filling recovers Q,R. We have a bijection of ALL ordinary connected source components in a canonical saturated class with the independent subsets of P. No choice of independent-hole positions or conditional geometry hidden.

Group the full exact sum before taking absolute values. For each class (Q,R), suppress the source vertices in products over faces and obtain
    C_[Q,R] = E_[mu²][Delta F Delta G
                   product_(Q\P)(1-a_f) product_R a_f Phi_P(a)],
where
    Phi_P(a) = sum_(J subset P, H-independent) product_J a_f product_(P\J)(1-a_f)
             = sum_(E' subset E(H[P])) (-1)^|E'| product_(v incident to E') a_v.     (3)
Proof of second equality: expand product over H-edges of (1 - indicator both endpoints chosen). The formal Bernoulli choice weights a and 1-a sum to one on every unconstrained vertex, while vertices incident to chosen forbidden edges must be selected. This is a finite multiaffine polynomial identity, valid for arbitrary REAL a, including a>1 where there is no positive probability interpretation. Do NOT divide by 1-a, discard signs or replace the original Wilson law. All singleton hole terms in P disappear exactly. The remaining marks are unions of edges, with no singleton. This is a canonical, general-source implementation target for H signed normalized jets, refining the previous free_holes optional Boolean lemma (which assumed an already fixed free family). Here the set of admissible holes is explicitly a hard-core independence constraint, and all its overlap corrections are retained exactly.

Important limitation: resummation also cancels the leading interior damping on P. It is not legitimate to keep r0^|P| after doing (3). For constant a=I² (flat configurations), Phi_P is the probability of no adjacent selected vertices of independent Bernoulli(I²). For decreasing events in a product law, their intersection probability is at least product of probabilities (prove positive association by induction on coordinates using the conditional covariance formula and monotonicity). Thus Phi_P >= (1-I^4)^|E(H[P])| >= exp(-440 I^4 |P|) for small I. This rules out imposing a uniform exp(-c I² |P|) bound on this resummed POLYNOMIAL alone. It does not contradict a source-local mass gap: the signed Delta F Delta G and actual full-law expectation may cancel, and at identical flat configurations they vanish. The surviving required nonabelian estimate is genuinely signed at (3), not another unsigned shell entropy argument. In a full torus saturated class with R empty, P is the whole face bank; the class contains most near-full active configurations before taking signs. Do not claim all large connected components have been bounded.

## 6. Exact control and scope

node research/yang-mills/check_joint_shell_resummation.mjs. On actual nondegenerate periodic 4^4 geometry, 1536 faces, 30720 edge-neighbor inclusions in H and 30720 side-ring attachments; all four cube witness sets disjoint. 70 complete two-source connected cases with randomly sparse/clustered excluded faces, 8769 colored marks, exact BFS encoding/decoding, 136 joint small-cluster clean witness choices, 70 saturations and 106 filled singleton holes, 280 independent-removal saturation roundtrips. Independent BigInt computation of (3) on 24 six-vertex induced H graphs, including a>1: both sums equal exactly. All PASS. These validate combinatorial identities and finite algorithms, not physical convergence by numerical extrapolation.

Mac/Astra next: implement (1) and colored discovery encoding alongside prior SiteMoment.spread/World Wilson geometry; use new canonical saturated source bank (3) to estimate SIGNED no-singleton marks jointly with the actual local nonabelian source tensor, retaining R and original denominator. Exact polynomial has finite subset expansions, potentially large; do not change law to simplify. Earlier generic exporter still needs actual chosen C coefficient and test-value snapshots for numerical runs. Native CommonPlant and PacketNative are verified conditional on B; no fresh Lean claim, no Millennium proof.
