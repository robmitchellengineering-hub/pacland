# Actual Wilson slice transfer and H occupation differential

2 January 2027. Continuation of a4f0f22f (WILSON-SHIFTED-BANK-JAN02). New written mathematical bridge: exact physical periodic transfer on the original Wilson law, positive occupation differential on its eigenstates, and a same-law source-spectral formula for Astra's signed filter. The finite S3 test is a control, not a proof for simple Lie groups or continuum. B remains open.

## 1. Source contract

Upstream yang-mills-group/YM @ 319ecd5274241200b27bb5b143a59133fd670ea6, submissions/openai-20261028/submission:
- YM/Wilson/Law.lean (89ac2a90f9b29bb36145a84001277dd579af7993): energy, prior, bare, partition, law, moment_formula. One positive-axis plaquette per face, no rescaled partition.
- YM/Gauge/MatrixGroup.lean (9db6c958d7502f354bb0562cec862ac6b7fd2364): faithful compact unitary image, normalized price p(g)=1-Re tr(g)/r, inverse and conjugation invariance, 0<=p<=2, normalized probHaar.
- PublicWilson.lean (ccf44de9da2ff0010c02be77deff03e447a720bc): same positive-axis plaquette and normalized Wilson law.
- source shift / finite RP / fixed-lag limits already derived in a4f0f22f. Remain on C returned by constructed.
- PACLAND research/h-wilson-occupations-jan01, src/pacland/h_wilson_occupations.py (507395741cc69c1b6f8c217100991cd015840fa1): positive Taylor variable 1+t, marks n-2 beta, normalized jets. Its current numerical implementation scoped to defining SU(n), bounded face banks. Do not extrapolate its existing total-law tail bound to arbitrary Fourier states.

## 2. Gauge-projected transfer on the same finite torus

Pick a time axis. A spatial slice X=G^E consists of the three spatial directions' oriented forward links, with product probability Haar dx. E is the NUMBER of spatial links in a slice and T is the number of time steps around the torus. The construction applies to the original isotropic L^4 torus (T=L, spatial periods L), as well as rectangular finite controls. Write spatial action V(x)=sum over spatial plaquettes p(holonomy). Temporal plaquette weight w_beta(g)=exp(-beta p(g)). Let
    M_beta f(x)=exp(-beta V(x)/2) f(x),
    Q_beta(x,y)=prod_e w_beta(x_e y_e^{-1}).
Let P be orthogonal averaging over the site gauge group on X: (P f)(x)=integral f(h.x) dh, (h.x)_e=h_start x_e h_end^{-1}.
The actual physical slice operator is
    K_beta = M_beta Q_beta P M_beta .
Its integral kernel is M_beta(x) M_beta(y) integral_h prod_e w_beta(x_e (h.y)_e^{-1}) dh.
Indeed the temporal plaquette with forward spatial edge e and temporal links h at its two vertices is x_e h_end y_e^{-1} h_start^{-1} up to orientation; price_inv and price_conj make this the same weight. Integrating all temporal links between each pair of adjacent slices yields this kernel. Every spatial plaquette is counted twice with coefficient one half. Fubini therefore gives EXACTLY
    Z_Wilson(beta)=Tr(K_beta^T),   T>=2,
and the cyclic integral of these kernels gives the original normalized law on the slices, retaining the correct gauge average. This is not the tensor product Q alone and not a heat-bath sampler.

Q commutes with P by simultaneous gauge invariance; M commutes because V is gauge invariant. Q is positive selfadjoint: write t(g)=Re tr(g)/r. The function 1+t is a nonnegative linear combination of characters of the trivial, defining and conjugate representations. Its powers decompose into characters with nonnegative coefficients, and w=e^(-2 beta) sum_n beta^n(1+t)^n/n! is their uniformly convergent positive-type sum for beta>=0. By Peter-Weyl convolution on an irrep pi has eigenvalue
    a_pi(beta)= e^(-2 beta)/d_pi * sum_(n>=0) c_(pi,n) beta^n/n!,
where (1+t)^n=sum_pi c_(pi,n) chi_pi, c>=0. Since the given representation is faithful, coefficients of its tensor powers together with the dual are a separating self-adjoint algebra containing constants; Stone-Weierstrass and Peter-Weyl imply every irrep occurs, so a_pi(beta)>0 for beta>0, including disconnected compact matrix groups. The total trace sum sum_pi d_pi^2 a_pi=w(1)=1 by nonnegative expansion at identity. Product Q is trace class with trace 1. P is an orthogonal projection commuting with Q, so K is positive trace class. The kernel is continuous and strictly pointwise positive on compact X. For beta>0, K is injective on the invariant Hilbert space (for nonzero invariant f, M f is invariant and nonzero, and every Q channel strictly positive). On its orthogonal complement it is zero. Compact positivity improvement gives a simple positive top eigenvalue lambda_0 and strictly positive ground state; other positive eigenvalues less than lambda_0, no uniform bound claimed. Exact trace of cyclic kernel integrals follows by Hilbert-Schmidt kernel multiplication (T>=2) and Fubini. No temporal-gauge fixing or missing temporal holonomy is used.

## 3. Actual reflected source = positive transition-weight bank

For any bounded continuous gauge-invariant source F supported strictly inside a slab of s time steps, form the kernel A_F(x,y) by integrating the original spatial and temporal variables within that slab, multiplying by F and splitting only the spatial boundary action in halves as in K. This construction accommodates the finite smeared sources of the prior round, including sums of complex terms of different arities, since each has a finite stencil and supports away from the two planes. At each cutoff fix a common slab containing the source support; translations move the entire slab by exact integer steps. Gauge invariance of the integrand, with integration over internal/temporal links, makes A_F invariant under independent gauge transformations of its two endpoints. It is Hilbert-Schmidt (bounded kernel on compact X x X), and
    |A_F(x,y)| <= ||F||_infty K^s(x,y),   ||A_F|| <= ||F||_infty lambda_0^s.
The operator norm follows by pointwise domination acting on |f| and the norm of K^s. Reversing the slab and conjugating its source gives the adjoint kernel, using inverse and conjugation invariance of every plaquette weight.

If the translated F slab and reflected conjugate slab are disjoint, choose the cyclic ordering so the two empty gaps contain g_j, r_j time steps (g_j+r_j=T-2s); for the step used in Astra's filter, g_j=g_0+2jD, r_j=r_0-2jD with D=1/a. Their actual finite periodic reading is
    R_j = Tr(A_F^* K^(g_j) A_F K^(r_j)) / Tr(K^T).
For a positive eigenbasis of the invariant slice K (beta>0), this is the absolutely convergent nonnegative sum
    R_j = sum_(i,k) |(A_F)_(ik)|^2 lambda_i^(g_j) lambda_k^(r_j) / Z_Wilson
        = sum_(i,k) weight_(ik) x_(ik)^j,
    weight_(ik)= |A_ik|^2 lambda_i^g0 lambda_k^r0 / Z_Wilson,
    x_(ik)=(lambda_i/lambda_k)^(2D).
All eligible gap exponents are nonnegative. The bound follows from HS norm of A_F and bounded powers; the equality is complex valid and real nonnegative. This gives actual finite Wilson moment coordinates for the signed polynomial filter, not just a Gram compression. Positive nodes x>1 are reverse and nodes near 1 may be EXCITED-to-EXCITED transitions, not necessarily small vacuum excitation energy. Thus the spectrum of the finite trace bank must not be identified with the continuum Hamiltonian. The prior RP reverse bound remains valid without any transfer estimates. The same physical clock and ordered extraction still have to be respected.

## 4. H occupation law for each physical transfer eigenstate (new differential)

Fix a cutoff and spatial volume, beta>0. Write Q=sum_alpha q_alpha P_alpha where alpha is a tuple of link irreps, q_alpha=prod_e a_(alpha_e), and P_alpha is the fixed product isotypic projection (no beta-dependent basis). For a normalized invariant eigenvector psi of K with eigenvalue lambda>0, put v=M psi. Then
    lambda=<v,Q v>=sum_alpha q_alpha ||P_alpha v||^2.
A nonnegative joint probability law on (alpha,n_1,...,n_E) is therefore
    p_psi(alpha,n) = ||P_alpha v||^2/lambda *
        prod_e [e^(-2 beta) c_(alpha_e,n_e) beta^(n_e)/(d_(alpha_e) n_e!)] .
This is the physical transfer state's occupation law: positive weights despite signed noncommutative network channels. It is not the total-occupation distribution under Wilson law itself. Conditional log derivative of q_alpha equals -2E+E[N|alpha]/beta, N=sum n_e. First moments are finite: coefficient derivatives correspond to continuous bounded derivative kernels, commute with fixed Fourier projections; their centered diagonal sums are absolutely convergent by boundedness of Q', while the positive occupation sums equal beta(q'_alpha+2E q_alpha). Differentiation on any compact beta interval away from 0 is valid in operator norm by uniform kernel bounds.

Differentiate the exact operator, not an approximate flow:
    K' = -(V K+K V)/2 + M Q' P M.
For an isolated positive differentiable eigenbranch lambda(beta), normalized psi(beta), Feynman-Hellmann gives
    beta lambda'/lambda = -beta <psi,V psi> -2E + E_psi N.
For a degeneracy use the restriction of K' to the degenerate eigenspace for differentiable branches, not an arbitrary eigenvector assigned a derivative. Equivalently for vacuum-relative dimensionless excitation g_i=log(lambda_0/lambda_i) along such a branch,
    beta g_i' = beta(<V>_i-<V>_0) + E_0 N-E_i N.                  (A)
The extensive background -2E CANCELS EXACTLY. This is an actual interacting physical transfer response, not a stochastic gap comparison. Physical energy at fixed a is g_i/a. H's centered occupation term n-2 beta is precisely the temporal term of the derivative (A); the spatial energy difference and state-dependent Fourier weights are indispensable.

The entire temporal occupation moment generating function also has an exact operator expression, on the frozen psi and M at beta:
    E_psi exp(tN)=exp(2 E beta (exp(t)-1)) *
         <v,Q_(beta exp(t)) v>/lambda.
This follows term by term from the positive series. Thus moments, factorial moments and multi-face temporal marks can be computed from a same-state Q deformation with no need to integrate independent continuum source densities. Gauge-invariance/normalization of the state is retained. This supplies a new H interface: a bank of positive isotypic occupation channels, physical eigenstate/Gram metric weights, spatial price expectation, signed vacuum subtraction, and certified truncation tails. The existing SU(n) occupation tool can supply bounded channel computations but does NOT yet construct the needed eigenstate weights or prove estimates uniform in volume.

## 5. What this does and does not buy at the endpoint

(A) makes a precise physical alternative available: prove a lower derivative inequality for the vacuum-relative microscopic gap, from the SIGNED spatial and temporal occupation differences, e.g. g_i' >= -kappa g_i on all competing lowest eigenbranches along the actual beta interval. With an independently proved uniform strong-coupling starting gap at beta_0 this would give g_i(beta)>=g_i(beta_0)e^(-kappa(beta-beta_0)). The required scaling is liminf g_i(beta(a))/a>0; an exponential differential bound is only enough if its constants meet that scaling. At crossings use a min over locally differentiable branches with the same bound, or a suitable one-sided derivative; do not assume global simplicity of excited eigenvalues. Neither the starting uniform estimate nor the signed inequality is established here.

There is a second actual identification issue: vacuum-only arguments do not justify dropping excited-to-excited terms in the periodic trace. With Khat=K/lambda_0, Ahat=A/lambda_0^s, and P0 the top projection, the nonnegative terms with k nonvac in the trace bank are bounded by
    ||Ahat||^2 Tr((I-P0) Khat^(r_j))/Tr(Khat^T)
because Khat^g<=I. This explains exactly what an estimate would need to control; the bound is generally not uniform. Counterexample to a uniform drop based on a gap alone: product of n independent two-level transfers diag(1,e^(-ma)), with fixed physical vacuum gap m. At time T=P/a the normalized excited thermal probability is
    1-(1+exp(-mP))^(-n).
Taking n=(P/a)^3 and mesh first gives limit 1 for every fixed P, despite the constant vacuum gap. This does not show a Wilson gap failure; even for a product, local observables may cancel exterior factors, so the correct application needs a LOCAL normalized source bound. It rules out deriving the needed ordered limit by global vacuum dominance solely from a uniform microscopic mass gap. Use exact trace weights or connected source cancellation before taking absolute values.

No new Lean replay. No uniform four-dimensional physical gap, endpoint smallness, or Millennium conclusion. Keep reg/h and the final same-actor transport. Mac formalization should package actual K, Q/P/M and trace; H mathematical lane should focus on the signed occupation difference in (A) and the normalized thermal trace contribution instead of repeating spectral criteria.

## 6. Exact finite nonabelian control

check_wilson_slice_occupation.mjs uses actual S3 permutation-representation Wilson law on a thin four-dimensional torus: three spatial periods 1, four time steps. There are three spatial loop commutator plaquettes per slice and three mixed temporal plaquettes per step. Spatial action is nonconstant; this is NOT a product of three independent single-plaquette kernels. Temporal links are explicitly summed, 216 states, 49 simultaneous conjugation orbits. z=4 (beta=3 log z); each original weight z^(trace-3); exact control works with common numerator and denominator (6*216*z^18 per transfer step), all derivatives include the common factor's logarithmic slope. Two times the log-z derivative avoids halves. Compare direct oriented plaquette enumeration with derivative from spatial anticommutator + temporal Fourier response; all 63,504 temporal terms, both gauge-averaged and invariant-subspace kernels, weighted Hermitian and 49 exact positive Bareiss pivots. Twelve exact Fourier value/derivative identities. 7932 positive matrix entries with distinct spatial energy, proving noncommutation. Compare 5,764,801 four-orbit cyclic paths against trace and normalized response numerator, and noncommuting trace source R_2. Z numerator 683484777645653420420203296855598912102552622688; R_2 numerator 2627272770194334105007183858702847957411730640704. Original Z includes common denominator to fourth power; reflected return is R_2/Z. PASS via JS BigInt, exact. Run node research/yang-mills/check_wilson_slice_occupation.mjs.

Independent continuation of the same exact test: all five cyclic separations t=0..4, each return numerator and its log-z derivative, match four-orbit path enumeration. For q=3/4 the normalized signed three-return defect R(2)-(1+q) R(1)+q R(0) and its derivative use the SAME partition and full derivative of Z. The exact residual numerator (4 Z times the residual, with Z the common integer numerator) is 24767786208912599163150407591489730096651612672, and the exact derivative numerator (8 Z^2 times log-z derivative) is -153999831817011761031936448235779911632328108088530263413136731595795758657717812556765661036544. The residual is positive at this test point, while its derivative is negative. This is a check of the signed differential, not a continuum certificate, and illustrates that a finite negative slope alone does not yield the endpoint sign. All ten return/derivative equalities and normalized signed derivative PASS.
