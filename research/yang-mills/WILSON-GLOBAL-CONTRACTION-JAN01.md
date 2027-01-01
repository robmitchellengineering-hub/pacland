# Direct contraction of the actual gauge-projected Wilson transfer: obstruction

1 January 2027. Dot research branch, based on integration 4fd95de8. Native report de8fd59d / PR #811 confirms CommonPlant and PacketNative; do not reopen their checked assembly. We test a different possible way to obtain B directly from positivity of the actual Wilson transfer rather than a tower scalar gap. **B is still open.**

## Exact finite Wilson statement

Use the Wilson law, normalized link Haar measure, and the slicing construction in WILSON-ANIMALS-JAN01.md §1 and PRIME-GATE-CANCELLATION-JAN01.md §4. The group is any nontrivial compact simple matrix image G, dimension d, represented by r by r unitaries. Write L=PD for periodic spatial side, V=L³, and ell(g)=||I-g||_F²/(2r). Define the crossing kernel on spatial configurations A,B by

    K(A,B) = ∫ product_(oriented positive spatial edges uv)
                 exp[-β ell(A_uv* h_u B_uv h_v*)] ∏_u dh_u.

Reversing the orientation convention gives the same argument. The full time transfer kernel is T(A,B)=W(A)^(1/2) K(A,B) W(B)^(1/2), where W is the strictly positive within-slice Wilson weight. This is the coupled gauge-projected transfer, not a product replacement of it. K and T are positive continuous and symmetric, and invariant under separate spatial gauge transformations of the arguments. The gauge integral is exactly over the temporal links in one slab. The factor W includes all spatial faces, not an approximation or discarded interaction.

For each fixed G choose g in its matrix image with ell(g)>0 and let gamma=ell(g)/36. Then for all sufficiently large β (uniform in L≥4) there exist A,B with

    log [ T(A,A) T(B,B) / T(A,B)^2 ] ≥ gamma β V.             (1)

The bound also holds for K. Multiplication by any strictly positive factor separately on each argument leaves the cross ratio unchanged, so this applies also after a ground-state transform or row normalization.

### Proof of (1)

A is identically I. Select plaquettes in the 1,2 directions based at (2i,2j,z), 0≤i,j<floor(L/2), 0≤z<L. Their vertices and edges are pairwise disjoint, including in the periodic graph. There are m=L floor(L/2)^2≥V/9. Define B as I except one positive edge of each selected plaquette, set to g. Its selected holonomies are g or g inverse. For every choice of temporal vertex variables h, the spatial gauge transform C=(h_u B_uv h_v*) has conjugate holonomies on those faces. The Frobenius triangle inequality for a product of four unitaries followed by Cauchy–Schwarz gives

    Σ_(e in boundary of f) ell(C_e) ≥ ell(g)/4.

Sum over the edge-disjoint faces. Hence K(A,B)≤exp(-β m ell(g)/4)≤exp(-β gamma V). This estimate holds inside the integral, not by independent-plaquette assumptions.

For the diagonals, choose every h within Frobenius distance β^(-1/2) of I. Smooth Haar coordinates give this set mass at least c_G β^(-d/2) for β≥β_0. For any spatial configuration U the inequality
||U_uv* h_u U_uv h_v*−I||_F≤||h_u−I||_F+||h_v−I||_F≤2β^(-1/2)
gives β ell≤2/r per edge. There are 3V edges. Therefore both K(A,A) and K(B,B) are at least exp(-6V/r) (c_G β^(-d/2))^V. Taking logs in the cross ratio gives lower bound
V[2 gamma β−d log β+2 log c_G−12/r], which is at least gamma β V for sufficiently large β. The W factors cancel identically. QED.

This proof uses only compact unitary group geometry and the actual Wilson integrand. No central element is required, and no restriction to SU(N). It also gives a direct obstruction to a pointwise rank-one product comparison with volume-independent multiplicative constants.

## What this does to contraction arguments

For strictly positive continuous functions define the projective distance
d_H(f,g)=log sup(f/g)−log inf(f/g). Let tau be the best global one-step Lipschitz coefficient of T in this distance, even when restricted to spatial-gauge-invariant functions. Equation (1) implies

    tau ≥ (exp(gamma β V/2)−1)/(exp(gamma β V/2)+1)
        ≥ 1−2 exp(-gamma β V/2).                            (2)

Here is the elementary two-column proof so no contraction theorem is needed. Put a=T(A,A), b=T(A,B)=T(B,A), e=T(B,B), all positive. Use two nonnegative continuous gauge-invariant functions u,v with disjoint supports in shrinking neighborhoods of the two gauge orbits, each normalized to have Haar mass one. The orbits are disjoint since their selected face holonomies have different conjugacy classes. By continuity and separate gauge invariance, Tu and Tv evaluated at A,B tend to the respective columns (a,b) and (b,e). Set f_t=k exp(t)u+v+δ and f_0=k u+v+δ, for k=sqrt(e/a) and δ>0. Their projective distance is at most |t|, since all summands are nonnegative. At t=0 the derivative of log(Tf_t(A)/Tf_t(B)), as δ decreases and the neighborhoods shrink, is
ka/(ka+b)−kb/(kb+e)=(sqrt(ae)−b)/(sqrt(ae)+b).
The absolute difference of the two log ratios is bounded above by d_H(Tf_t,Tf_0). Apply the definition of tau, let t→0, then δ→0 and shrink the neighborhoods. Equation (1) gives (2). Gauge invariance does not avoid the bad directions. The same argument with nonsymmetric row/column scaling uses the square root of the same cross ratio.

At fixed physical period P, D→∞, L=PD and β/log D→s>0. For all large D the lower bound in (2) raised to D tends to 1: D exp(-gamma β (PD)^3/2)→0. Thus merely iterating the best *global one-step projective contraction guarantee* cannot supply a uniform physical q<1 at D steps. This is **not** a lower bound on the contraction coefficient of T^D itself. It is not a claim about the actual Hilbert-space gap, and does not rule out a strong contraction of T^D or a weighted/local/signed argument.

## A positive but inadequate finite-volume bound

For comparison K is everywhere between exp(-6βV) and 1 since ell≤2 and there are 3V spatial edges. If h>0 is a Perron eigenfunction of the strictly positive compact continuous transfer, its ground-state Markov kernel has conditional density proportional to K(A,B) W(B)^(1/2) h(B). Normalizing the latter two factors alone defines a probability nu, independent of A. Since the row denominator is at most the integral of those factors, P(A,dB)≥exp(-6βV) nu(dB). This is a genuine coupled finite-cutoff minorization. Iterating the associated oscillation contraction gives (1−exp(-6βV))^D, which tends to one, not a usable uniform physical bound. This positive estimate and (2) explain why simply improving constants in a worst-case one-step proof is not the required physical argument.

## Relation to B

The obstruction is relevant to one concrete attempted route to common_plant_target.bound: replacing the full signed difference with a uniform positivity-based transfer contraction. It eliminates that one-step global route on the actual gauge-projected kernel. Our B configurations are high-action fields, and prior Wilson animal bounds may remove their neighborhoods in particular *weighted* insertions. Nothing here rules out a proof after weighted truncation. In particular we have not controlled the positive interior transfer-ratio band from PRIME-GATE-CANCELLATION-JAN01.md §5, nor proved a denominator-preserving cancellation for the typical-field remainder. Those are still the tasks; do not substitute the finite-cutoff minorization for B.

No theorem statement changed. No native 4.32 or Lean 4.35 replay claimed. The plaquette packing was checked by enumerating all anchor vertices/edges for L=3..19, verifying distinctness and m≥L³/9. The rest is written mathematics for independent review. No gap, no Millennium claim.
