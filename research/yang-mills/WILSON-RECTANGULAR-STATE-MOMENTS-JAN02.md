# Long rectangular Wilson dissemination: two-sided physical occupation and spatial-action moments

2 January 2027. Descends from e44cc002 (actual finite-rank slice-transfer cutoff), f4d39397 (physical eigenstate derivative), and prior SITE-MOMENT-JAN02 / GLN-BULK-BIANCHI-JAN02. Written mathematics for all compact faithful matrix groups, and exact nonabelian/rectangular geometry controls. No new Lean replay. This round supplies both tails in the physical occupation law, uniform in spatial volume and for the entire near-top spectral subspace. It also replaces unbounded local action-score costs by explicit centered bounds. It does not prove B.

## 1. Rectangular extension of the actual-law action moment

Important scope: prior written half-temperature moment bound was on L^4 with L divisible by 4. Do not apply that result unchanged to a long cylinder. We first extend its proof, keeping the same Wilson plaquette action, product probability Haar and normalized partition. Let lengths L_j=4 n_j, n_j>=1, j=0..3, V=prod_j L_j, L_min=min_j L_j, beta>=2, log beta<=L_min. All estimates below are independent of aspect ratio.

Use the SAME bi-invariant normalized chord metric, b=-log Haar(B(1,beta^-1/2)), and constants A,B from SITE-MOMENT-JAN02 (d=2 (dim rho)^2). There b<=B L_min by the same ambient covering argument and I_{beta/2}<=exp(A-b). The spanning tree on the connected rectangle has 3V+1 free links; restricting these inside the beta^-1/2 ball after gauge-fixing gives log Z_beta>=-96V-(3V+1)b, just as in the equal-side proof (6V faces).

Keep only nonwrapping temporal-spatial faces in ANY axis j with base 0,...,L_j-2. There are K_j=3V(1-1/L_j). Exactly the same reverse-slice triangular Haar transport, valid for arbitrary three transverse periods, gives log Z_(beta/2)<=K_j(A-b); deleting the remaining weights increases the integral. Hence
    log(Z_(beta/2)/Z_beta)
       <= (96+3 A)V+(3V/L_j+1)b
       <= (96+3 A+4 B)V.
The last inequality uses b<=B L_min and L_min<=L_j and <=V. No comparison of unequal-aspect thermodynamic limits is assumed.

For an arbitrary face-set S put F(S)=E_beta exp(1/2 sum_S X_f), X=beta price. A site reflection perpendicular to axis j uses modulus L_j and planes at p,p+L_j/2. The product prior and square-root shared-boundary weights yield exactly the two-copy boundary Gram as in SITE-MOMENT-JAN02. The copied marked-set counts sum to 2|S|, so maximize log F(S)-a|S| with a=256(96+3 A+4 B). If a maximizer is nonempty, choose one root face and spread a rectangular grid of sizes n_j. Along each axis use stride 1 when parallel to the face, 2 otherwise, and reflecting site p=o+stride*k+1 as before. All old layers remain on the retained half because stride*k+1<=L_j/2; the last layer mirrors onto the next. Both copies maximize by the same Gram Cauchy-Schwarz and cardinal count. Iterating the independent coordinates yields prod_j n_j=V/256 DISTINCT marked faces. A filled maximizer has score<=0 by the full tilt bound and monotonicity F(S)<=F(all). Empty maximizer also has score 0. Thus on EVERY such rectangle,
    E_beta exp(1/2 sum_S X_f) <= C^|S|,
    C=exp(256(96+3A+4B)).                                  (R)
This is an actual normalized law theorem in written mathematics; it inherits the prior site-cut/unitary-ball arguments, whose Wilson-specific FoldGram and partition inputs remain unformalized in Lean. Existing SiteMoment.fill/spread use a uniform n; the native generalization is a dependent box prod_j Fin(n_j), same induction and volume factor 256. No new analytic premise is added for aspect ratio.

For distinct arbitrary weights 0<=a_f<=1/2, convexity of log moment in vector a and a convex combination of the vertices of [0,1/2]^S gives
    log E exp(sum a_f X_f) <= c sum a_f,  c=2 log C.       (WR)
Indeed choose independent Bernoulli weights b_f=1/2 with probability 2a_f, else zero; the average vector is a. Convexity (finite Hölder) and (R) imply the right-hand side, *without* a product independence claim for actions. This weighted sharpening is useful at arbitrarily small local deformation.

## 2. Positive marked temporal operators, including the lower tail

Fix the three spatial L_j satisfying the range above, beta, actual physical K=M Q P M, and lambda0 as in WILSON-SLICE-OCCUPATION-JAN02. For a set S of temporal plaquette/link positions let t_e be ANY real numbers with t_e>=-log 2 (positive t_e unrestricted). On the nonnegative joint Taylor-character law let
    h(n)=exp(sum_(e in S) t_e (n_e-2 beta)).
Let K_t be the positive marked operator obtained by inserting h in the temporal convolution Q. Despite negative t_e, h>=0 and the series is uniformly absolutely convergent for fixed finite t. Each Taylor convolution term is positive type and gauge commutes, so K_t is PSD, trace class, with a pointwise positive kernel. The state occupation identity is E_psi h=<psi,K_t psi>/<psi,K psi> (including general band vectors), as in the earlier positive-operator bridge.

At fixed boundary x,y and temporal gauge variable, the conditional n_e is Poisson with mean 2 beta-X_e. Thus the exact multiplicative kernel factor, BEFORE gauge integration, is
    exp( sum_e [2 beta (exp(t_e)-1-t_e) - (exp(t_e)-1) X_e] ).
For a lower-tail mark t_e<0 the action tilt coefficient a_e=1-exp(t_e) belongs to [0,1/2]. Positive t_e has a favorable nonpositive action factor, which may be dropped for an upper bound.

Repeat the SAME marked step at every time around an auxiliary periodic torus of length T divisible by 4, T>=log beta. Spatial sizes are fixed, so the transfer and its marking do not depend on T. By the exact cyclic kernel integral, not by a spectral identification between different spatial volumes,
    Tr(K_t^T)/Tr(K^T)
      = exp(T sum_e 2 beta (exp(t_e)-1-t_e))
          E_Wilson exp(-sum_(all time copies,e) (exp(t_e)-1) X_e)
      <= exp(T Phi(t)),
    Phi(t)=sum_e [2 beta (exp(t_e)-1-t_e)+c (1-exp(t_e))_+]. (T)
Apply (WR) to all distinct repeated marked faces after dropping favorable negative coefficients. For positive compact HS operator A with nonzero norm, ||A||^T<=Tr(A^T)<=||A||^(T-2) Tr(A²) for T>=2. Taking T-th roots along multiples of 4 gives exactly
    ||K_t|| / lambda0 <= exp(Phi(t)).
This is the new same-spatial-volume spectral-radius lift. There is no dimension or partition overhead and no assumption of domination of a thermal trace by the global vacuum *along the constructed mesh-first sequence*. The T->infinity proof is only an auxiliary operator inequality at fixed spatial cutoff and yields constants uniform in that cutoff; the source bank retains its actual periodic trace.

For normalized psi in the spectral subspace K>=eta lambda0, put g=-log eta>=0. Then
    log E_psi exp(sum t_e (n_e-2 beta)) <= g+Phi(t).        (M)
This uses eta once and holds for an entire slow band, with no simple-excited-eigenvalue premise. Unlike the monotone Poisson bound of e44cc002 it controls LOWER tails and arbitrary signed joint marks. When applied directly to the normalized periodic path law, the same conditional Poisson formula and (WR) give (M) with g=0, even for marked plaquettes across distinct times. A bounded source product's absolute contribution from an exceptional occupation event is at most its sup norm times that same event bound; no source denominator is substituted.

## 3. Two-sided centered tail and signed local mean

Take coefficients a_e with |a_e|<=1; V2=sum a_e², V1=sum |a_e|, V_pos=sum (a_e)_+, V_neg=sum (-a_e)_+. For real s with |s|<=log 2, Taylor remainder gives exp(s a)-1-s a<=s² a² (sup exp up to 2) and (1-exp(s a))_+<=|s a|. Write Y=sum a_e(n_e-2 beta). Equation (M) with t=s a gives, for 0<s<=log2,
    log E exp(s Y)<=g+2 beta s² V2+c s V_neg,
    log E exp(-s Y)<=g+2 beta s² V2+c s V_pos.
For V2>0, 0<=u<=4 beta V2 log2, Chernoff at s=u/(4 beta V2) gives
    P(Y>=c V_neg+u), P(Y<=-c V_pos-u)
       <= exp(g-u²/(8 beta V2)).
For u=0 use the trivial bound; above the displayed u range use the boundary s=log2 exponential bound. The result applies to spatially arbitrary sets of marked temporal links, any signs, and joint physical states. This gives absolute control of exceptional positive AND negative centered occupation fluctuations, with variance-scale proportional to |S| rather than |S|².

By Jensen, if 0<=g<=2 beta V2 (log2)^2,
    -c V_pos-2 sqrt(2 beta V2 g) <= E_psi Y
       <= c V_neg+2 sqrt(2 beta V2 g).
At g=0 use s->0; outside this range use s=log2 in the previous inequality. In particular the vacuum mean of each occupation lies in [2 beta-c,2 beta]. In any eigenstate with lambda_i/lambda0=exp(-g_i) near 1, the signed local mean difference satisfies
    |E_i Y-E_0 Y| <= c V1+2 sqrt(2 beta V2 g_i).          (SD)
No extensive uncentered background 2 beta per link appears. This bounds the exact signed temporal term in the local Feynman-Hellmann formula, not just the total exceptional occupations.

## 4. Simultaneous spatial action and temporal mark transfer

For spatial marked faces with 0<=b_f<=1/2 let D_b(x)=exp(1/2 sum b_f X_f(x)); it is bounded positive multiplication at fixed beta and lattice. The operator D_b K_t D_b is PSD/trace class. Each repeated trace step supplies one whole spatial factor exp(sum b_f X_f) per slice (the two square-root halves combine), plus the temporal factors already computed. All these are distinct faces. The weighted rectangular moment (WR) yields
    ||D_b K_t D_b||/lambda0 <= exp(Phi(t)+c sum b_f).     (ST)
This is a genuine mixed operator norm for physical H marked kernels, with the SAME transfer and coupling. It does not assert commutation or define a joint probability on noncommuting spatial/temporal spectral observables.

Set t=0. With E_eta the spectral projection K>=eta lambda0, K>=eta lambda0 E_eta in Loewner order. Congruence gives D_b K D_b>=eta lambda0 D_b E_eta D_b. Thus
    ||D_b E_eta||²<=eta^-1 exp(c sum b_f).
In particular, each normalized vector psi in that band has the joint spatial action bound
    log int |psi(x)|² exp(sum b_f X_f(x)) dHaar <= g+c sum b_f.
This also supplies honest centered local spatial moment estimates in the physical ground-state measure, without assuming the full interacting spectral gap or identifying a Euclidean conditional link law with the vacuum law. For 0<=d_f<=1 choose b_f=d_f/2 and use Jensen; E_psi sum d_f X_f<=2g+c sum d_f. Split positive/negative coefficients to get, for signed |d_f|<=1,
    |E_i sum d_f X_f-E_0 sum d_f X_f|<= c sum |d_f|+2g_i.
Both state expectations of positive action sums are nonnegative, which is why only one 2g_i term is needed on each side.

## 5. Relation to the actual gap derivative and remaining physical estimate

Vary selected time-homogeneous temporal/spatial couplings in a direction a_e,d_f at the isotropic base beta (not independent systems at two couplings). The prior exact Feynman-Hellmann formula reads
    beta partial_direction g_i
      = [E_i sum d_f X_f-E_0 sum d_f X_f] + [E_0 Y-E_i Y].
Use the actual repeated marked operators above, with the same ground and excited states; at degeneracy use the restriction of the derivative to the eigenspace. For g_i in the small range of (SD),
    |beta partial_direction g_i|
      <= c (sum |d_f|+sum |a_e|) + 2g_i + 2 sqrt(2 beta V2 g_i).
When no spatial marks are present omit 2g_i. For no temporal marks omit its square-root term. This is a volume-independent bound for fixed local directions and removes beta times the local oscillation bound. For the actual periodic source bank the two-sided centered tail similarly excludes exceptional selected occupations without treating their signed channels as absolute probability. The finite-rank approximation of e44cc002 makes these operators exact finite H Gram data with explicit cutoff error schedules.

BUT the constant term c per selected site does not tend to zero with g_i, and summing a global deformation over all spatial links produces an extensive bound. The physical signed estimate needs cancellation at that scale (or the actual local thermal source comparison). Even bounded local marks and a tiny gap alone cannot imply a response proportional to that gap: the positive two-state matrix [[1+epsilon,epsilon²],[epsilon²,1]] has relative gap tending to zero but ground and first-excited expectations of diag(0,1) differ by 1/sqrt(1+4 epsilon²), tending to one. Applying a bounded spatial diagonal tilt gives different first derivatives even for arbitrarily small gap; all exponential moments of that bounded mark are uniform. This is a mathematical obstruction to replacing cancellation by uniform tail bounds; not a Wilson counterexample. The new bounds therefore close a state-level control needed by H, but do not establish B or a global spectral gap. Any estimate used on the periodic source bank must also account for transitions between highly excited states with near-unit ratios. The auxiliary T->infinity in the operator proof does NOT exchange the target mesh and volume limits.

## 6. Exact checks and native boundary

check_wilson_rectangular_state_moments.mjs: 4 distinct rectangular aspect ratios, 27,768 old/new layer checks, 1,128 grid-injectivity checks, 7,896 fold count identities; exact nonabelian S3 thin torus positive Taylor polynomials with both negative and positive temporal occupations (s=1/2,3/2,1), 18 centered mark polynomial equalities, 216 states/49 gauge orbits, both marked and unmarked matrices exact positive Bareiss pivots. Four repeated trace comparisons with/without an explicit positive spatial diagonal multiplier, 186,624 complete slice-pair/temporal-gauge summations; direct and orbit-integrated traces equal exactly. All PASS. The thin S3 control checks algebra only, not (R)'s rectangular-moment analytic bound. Replay node research/yang-mills/check_wilson_rectangular_state_moments.mjs. Native tasks: rectangular generalization of SiteMoment.Box and fill/spread, actual FoldGram and partition proofs, then weighted convexity and repeated transfer trace limit. No new Lean replay. B remains OPEN; reg/h remain explicit.
