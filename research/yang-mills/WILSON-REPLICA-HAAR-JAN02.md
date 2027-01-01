# Exact Haar contraction of signed Wilson replica channels — 2 January 2027

Continuation of WILSON-REPLICA-PARITY-JAN02.md @ 5b75c33a, checkpoint 5e3e5513. Canonical integration START-HERE now additionally records native ChordMetric.price_prod_four_le and face_price_le_sum_chords verified; do not repeat those on the Mac. This round acts on B. Same actual Wilson face price and central exponential, all compact simple matrix images, no continuum gap claim.

## 1. Centered face tensors: exact joint parity/free-edge pruning

Write w(g)=exp(-beta price(g)), I=∫w dHaar, J=∫w² dHaar. For one oriented face f with four distinct links (public L≥4), pair two independent Haar fields U,V and let W_f(s)=w(plaquette U^s)w(plaquette V^s), where s swaps pair coordinates linkwise. Define Fourier coefficients c_f(S)=2^-4 sum_s W_f(s) chi_S(s) as in the previous report. Odd S vanish.

Fix any one of the four links e, condition on all others, and integrate the two variables U_e,V_e independently. For each fixed swap s these two variables appear once each in separate holonomies, possibly reversed, multiplied on each side by fixed group elements. Bi-invariant probability Haar gives ∫_{U_e,V_e} W_f(s)=I², independent of the signs and other link values. Thus
    ∫_{U_e,V_e} c_f(S) = I² if S=empty, 0 otherwise.
Define r_f(S)=c_f(S)-1_{S=empty} I². EVERY centered coefficient (including the empty-labelled one) has zero conditional integral over ANY of its four full link pairs. Equivalently r_f is in the tensor product of the mean-zero L²(G×G) factors at all four links. It does NOT imply vanishing upon integrating just one replica variable, and does not claim that c_f(S) depends only on its selected label.

Expand the EXACT covariance formula from the previous report by c_f(empty)=I²+r_f(empty), while c_f(S)=r_f(S) for nonempty S. A term now has an active set T of centered faces (including potentially empty parity labels), with constant I² at all inactive faces. Keep source Fourier factors on their full stencil link sets K_F,K_G, and retain all XOR labels. If e lies outside K_F union K_G and occurs on exactly one active face, integrate its pair in that centered coefficient first. The entire term is zero. This is a genuine simultaneous support rule:
- every nonempty label is on an active face;
- odd source labels and even face labels must satisfy XOR=0 and there must be a selected-link connection between disjoint source supports;
- every full active link outside source supports has degree at least two in the active set.

This differs from applying the old forest lemma to selected labels: the free-edge proof uses the FULL four-link support and an expansion of the formerly unexpanded empty-labelled background. No assumption of gauge invariance of individual swapped factors after a partial swap. Detached even components need not vanish, and cannot just be removed from normalized weights. Denominator is the same original Z² and is not replaced by a constant product. This realizes the parity network as local centered tensor inputs to the existing H free-edge support and Haar contraction machinery, before absolute values. It works also with the positive polynomial cutoff, replacing I by ∫w_K. The same-denominator approximation error from the previous report is unchanged.

## 2. Exact Haar square norms for every local parity channel

For a single plaquette, reorient the independent Haar variables so that all four factors are positive (invert negative edges in both replicas; inversion commutes with pair swaps). Let W=W_f(+,+,+,+), and let R_s permute the pair coordinates. It is unitary on the doubled Haar L² space, and c(S)=2^-4 sum_s chi_S(s) R_s W is the orthogonal swap-character projection of W. Define
    C(s)=⟨W,R_s W⟩ = ∫ W_f(+) W_f(s).
Then ||c(S)||²=2^-4 sum_s chi_S(s) C(s).

Write the real central face weight as w=Σ_pi a_pi χ_pi with irreducible dimensions d_pi. For Wilson w this is absolutely uniformly convergent: the real trace is (χ_rho+χ_conjugate rho)/(2r), its powers expand with nonnegative tensor multiplicities, and the exponential coefficients are nonnegative. Evaluation at identity gives Σ d_pi a_pi=w(1)=1. Similarly for a positive Taylor cutoff (a finite character polynomial). J=Σ |a_pi|² by character orthogonality.

Let b(s) count transitions between consecutive swap bits around the plaquette (cyclic, so b=0,2,4). If b=0, all variables are exchanged or none, W is unchanged and C(s)=J². Otherwise the following exact formula holds:
    C(s)=Σ_pi |a_pi|^4 / d_pi^{b(s)}.
Proof for finite character sums: expand the two original trace factors and use conjugate character expansions for the two switched factors (w is real). Each pair-link Haar variable appears exactly once in one original and once in one conjugate switched trace, with the same orientation; Schur orthogonality identifies the two irreps, pairs the endpoint indices, and contributes 1/d. Because both swapped and unswapped links occur, all four trace irreps must coincide. There are 8 Haar variables and 8 factors 1/d. At each of the 4 vertices, if the neighboring swap bits match, the index identifications leave two independent index loops (factor d²); if they differ, the two pairings join into a single loop (factor d). Hence there are exactly 8-b independent index sums, giving d^{-b}. This count includes the alternating two-link pattern, which is not the same as a contiguous two-link swap. For infinite Wilson sums use uniform convergence and dominated integration.

Set K2=Σ |a_pi|^4/d_pi² and K4=Σ |a_pi|^4/d_pi⁴. The 16 masks have counts 2,12,2 at b=0,2,4. Direct Walsh sums give
    ||c(empty)||² = (J²+6K2+K4)/8,
    ||c(adjacent pair)||² = (J²-K4)/8,
    ||c(opposite pair)||² = (J²-2K2+K4)/8,
    ||c(all four)||² = (J²-2K2+K4)/8.
There are four adjacent pairs, two opposite pairs and one all-four label. Odd labels vanish and the eight squared norms add to J²=||W||². For r(empty) subtract I^4 from the first squared norm; all other squared norms are unchanged (constant component is orthogonal by the one-link integral).

These are genuine local Haar-integrated tensor norms, not norms under the interfering many-face Wilson law.

## 3. A further sharp limitation: isolated-face Haar L² averaging is not enough

For any irrep, |a_pi|=|∫ w conjugate χ_pi|≤d_pi I. It follows that 0≤K4≤K2≤I² J. On every positive-dimensional compact matrix group in scope, I²/J→0 as beta→∞. To see this without asymptotic Lie charts: the price is continuous, nonnegative and zero precisely at the identity. For any neighborhood N of identity of arbitrarily small Haar mass eta, c=min_{G\N} price>0. The open ball price<c/2 has positive Haar mass p. Then I≤sqrt(eta J)+e^(-beta c), while J≥p e^(-beta c). Thus limsup I/sqrt(J)≤sqrt(eta), and eta→0 using nonatomic Haar. This also accommodates finitely many connected components with positive-dimensional identity component. The group is not finite.

Consequently K2/J²,K4/J²→0, and for EVERY even label S,
    ||c(S)||² / J² → 1/8,
    ||r_f(S)||² / J² → 1/8.
Here I^4/J²→0 for the centered empty label. All seven nonempty channels have L² norm relative to the empty one tending to 1. In particular, isolated face averaging cannot yield a uniform local attenuation factor <1 at large beta by comparing these norms. This is stronger than the preceding pointwise flat-field obstruction (which could be dismissed as an exceptional configuration). It uses actual continuous Haar and the exact exponential Wilson weight. It is not a lower bound on the coupled signed aggregate, which may exhibit cancellations across shared links and vertices. It is NOT a counterexample to B.

## 4. Exact continuous SU(2) verification of the formulas

Script check_replica_haar.py @ 9fee1a46 uses actual SU(2) Haar for the degree-one Wilson Taylor cutoff at beta=1, w_K proportional to 2+Re(q), q a unit quaternion. Each of the eight quaternion variables occurs at most quadratically in W_f(+)W_f(s). The uniform eight signed coordinate axes ±1,±i,±j,±k have the same first and second moments as uniform S³ (explicitly checked). Product cubature is therefore EXACT for this integrand and for the conditional one-link integrals, rather than approximating SU(2) by a finite gauge group. It integrates all 16 masks, each with 8^8 cubature evaluations using exact int64 products/sums (max per term 81, total <2^31); final fractions exact. Independent direct quaternion word multiplication, not the character formula, supplies the overlap.

    C(0)=289/16, K2=1025/64, K4=4097/256.
    Norm² empty=33321/2048; adjacent=527/2048;
    opposite=all-four=521/2048.

All 16 mask overlaps, all 16 Walsh norms, odd vanishing and Parseval pass. Also 1,536 exact conditional label/link marginal checks pass. Run python3 -O research/yang-mills/check_replica_haar.py. Continuous SU(2) polynomial test supports the written general Schur identity; full exponential and arbitrary groups follow from the proof, not numerical quadrature. No new Lean replay here.

## 5. Next action and scope

Use the simultaneous support rule before H's exact invariant tensor contraction: enumerate active full-face no-free-edge supports carrying a selected parity path, with the original source stencil labels and the empty-labelled centered tensor as well. Compute joint contractions across shared links (not product local norm ratios). Compare the signed qR0-(1+q)R1+R2 on the same Wilson common preparation and physical time. Preserve all disconnected normalization contributions; no claim of a convergent absolute expansion at running beta. The result closes an algebraic pruning connection and eliminates an isolated Haar L² attenuation route; B itself and the source exporter remain open. Mac continues actual moment formalization (ChordMetric already verified).
