# Signed Wilson replica parity — 2 January 2027

Continuation after c970e34d (moment transport). Canonical START-HERE and the actual upstream PublicWilson at 319ecd5274241200b27bb5b143a59133fd670ea6 control scope. This extends WILSON-FOREST-JAN01.md and the derivative-band report in a different direction: exact signed cancellation BEFORE taking absolute values, without assuming disconnected marks are independent. It is an all-compact-matrix-group algebraic identity and a concrete obstruction to bounding its local coefficients by action windows. B remains open.

## 1. Exact normalized replica exchange expansion

Use the actual finite Wilson prior (probability product Haar), face weight w_f(U)=exp(-beta price_f(U)), partition Z. For supported bounded complex sources F,G, bilinear covariance is exactly

    Cov_mu(F,G) = (1/(2 Z²)) ∫ (F(U)-F(V))(G(U)-G(V)) prod_f w_f(U)w_f(V) dHaar(U)dHaar(V).

Conjugation for a sesquilinear observable belongs in F; no positivity assumption on sources. For each link e choose a sign s_e in {±1}; s_e=-1 exchanges U_e,V_e. Write U^s,V^s for the exchanged pair. Each fixed sign configuration is a product-Haar preserving coordinate permutation. Therefore the integral equals its average over ALL independent swap signs. Crucially this averaging is under the doubled PRIOR, NOT an invariant linkwise swap of the interacting law.

Define the face function
    W_f(s) = w_f(U^s) w_f(V^s).
It depends only on the four oriented links E_f (for L≥4), and is invariant under reversing all four swap signs, because the replicas are completely exchanged on the face. Its local Walsh expansion is
    W_f(s) = sum_{S⊆E_f, |S| even} c_f(S) chi_S(s),
    c_f(S) = 2^(-|E_f|) sum_s W_f(s) chi_S(s),
    chi_S = prod_{e∈S} s_e.
Only 8 of 16 parity labels can be nonzero. Coefficients need not be positive.

Similarly F(U^s)-F(V^s)=sum_{A⊆K_F, |A| odd} Fhat(A) chi_A(s), and G difference has odd labels B on its actual stencil link support K_G. This uses exactly the protected slotwise support in WILSON-FOREST-JAN01; no extra induced edges between slots. Averaging the product yields the EXACT normalized identity

    Cov_mu(F,G)= 1/(2 Z²) ∫ sum_{A,B,(S_f):
             A xor B xor (xor_f S_f)=empty}
             Fhat(A) Ghat(B) prod_f c_f(S_f) dHaar².

Here all sets are subsets of the actual link index set; xor means symmetric difference. This identity includes all background faces, including those with S_f empty. It is not an expansion only in differentiated marks. No quotient/cumulant independence assumption is needed. All sums are finite at fixed cutoff, so commuting sums and integral is elementary.

### Exact connected selected-channel constraint

If K_F and K_G are disjoint, each surviving term has a path from A to B through nonempty chosen face labels S_f. Treat each S_f as a hyperedge on links, including its two-link or four-link possibilities. Suppose no such path. Let R be the union of components reachable from A, including isolated A links. R contains all A, no B. Every selected hyperedge lies wholly in or wholly outside R. Intersect the xor condition with R and count cardinality modulo 2. The contribution of A is odd, B is zero, and every S_f contributes even; contradiction. Thus a selected-link path survives, a finer constraint than connectivity of whole active plaquette supports.

This is a combinatorial signed expansion, not a positive random-cluster representation. A coefficient c_f(S) depends on ALL four field links, even when its label is a two-link subset; do not infer independence or a forest separator from the selected graph alone. In particular the prior forest lemma cannot simply be applied to its selected supports. Background closed parity channels also remain in the product. This is why the formula is useful for exact H network compression but not, by itself, exponential decay.

For each reflected pair in the common plant scheme, apply the identity at fixed grid anchors, respecting the same shifted test and conjugations as WILSON-FOREST. The disconnected mean cancels in qR0-(1+q)R1+R2, since coefficients sum to zero and the same shifted preparations preserve the mean. One can compute the signed score by combining these coefficients before integration and before absolute values. The native pairWord exporter and uniform sign still need verification.

## 2. Actual matrix trace supplies explicit even log channels

For a positive edge set A_e=(U_e+V_e)/2 and B_e=(U_e-V_e)/2 as matrices. Then U_e^s=A_e+s_e B_e and V_e^s=A_e-s_e B_e. For a negative edge use adjoints A_e*,B_e* since all input matrices are unitary. Expanding the actual ordered trace of a plaquette (no commutation of matrices) gives
    log W_f(s) = -2 beta + (2 beta/r) sum_{|S| even}
         Re tr(ordered product with B on S and A on E_f\S) chi_S(s).

The nonconstant log channels have size 2 or 4. Their modulus is at most 2 beta prod_{e∈S} ||B_e||_op, because ||A_e||_op≤1 and |tr M|≤r||M||_op. This is an exact, low-degree representation on the original matrix image, not a strong-coupling expansion in beta. H can compose these ordered products and then compute the eight face Fourier coefficients by an exact finite Walsh transform of their exponential weights. It gives a concrete candidate for exploiting cancellation/relative control after gauge averaging. The unaveraged product of B norms is NOT bounded by the physical plaquette action moments, as shown next.

## 3. Sharp obstruction: flat replicas can saturate raw local coefficients

Since exp(-4 beta)≤W_f(s)≤1 and chi_S has equally many + and - values for S nonempty,
    |c_f(S)| / c_f(empty) ≤ (1-exp(-4 beta))/(1+exp(-4 beta)) = tanh(2 beta).
Proof: split the sum into plus and minus halves; each average lies in [exp(-4 beta),1]; maximize their absolute difference divided by their sum at opposite endpoints.

This bound is SHARP already on the legitimate compact simple SU(2) matrix image, even when both entire original fields are flat. Take U all identity and V pure gauge V(x,a)=h(x) h(x+e_a)^(-1) with h=-I at one vertex and I elsewhere. Every original plaquette of U and V is identity; all original X_f vanish. A face containing that vertex has exactly two mixed central -I links. Exchanging neither or both leaves both holonomies identity; exchanging exactly one makes both holonomies -I, price 2 each. Hence W_f is 1 or exp(-4 beta) according to the parity of those two swap signs. Its sole nonconstant coefficient achieves the upper bound.

Thus even zero original action and all action-window bounds do NOT force small raw swap coefficient ratios or small linkwise B_e norms. Independent replica gauge freedom must be treated before estimating the physical contribution. At beta→∞ the sharp raw bound tends to 1; for beta=s log D+o(log D), s>1/4, [tanh(2 beta)]^D→1. No uniform physical contraction can follow in that regime merely by multiplying the sharp worst-case local ratio once per D-step path. Combinatorial counts would only worsen an absolute estimate. The flat example is a pointwise counterexample to this proposed implication, not a lower bound on actual averaged coefficients, not a counterexample to B or to Yang–Mills. Gauge integration and signed cancellations may strongly suppress these channels.

## 4. Finite polynomial realization / exact error

Use the positive Taylor face approximants from H-REFLECTION-PHYSICAL-BAND-JAN01. For beta≥0, define w_K=e^(-2 beta) sum_{k≤K} [beta(1+Re tr(U_f)/r)]^k/k!. Uniformly on configurations, 0≤w-w_K≤epsilon w with epsilon≤exp(2 beta(e-1)-K), capped at 1. Truncating each doubled face factor retains swap-evenness, and the source transforms are unchanged. The whole doubled product loses at most delta=min(1,12 L^4 epsilon) of its original positive weight, pointwise for every swap (union bound over both replicas). Consequently the difference in the unnormalized replicated covariance divided by the ORIGINAL 2Z² is at most 2 delta ||F||∞||G||∞. This follows directly from the replica difference bound 4||F||||G||. This uses the same denominator, not a fit. If evaluating a truncated normalization independently, propagate its known relative error separately.

Every truncated coefficient c_f(S) is a finite real matrix-entry polynomial in both replicas, degree at most K per original link variable in each individual w_K, or ≤2K per replica-link in the product. Walsh coefficients are signed rational linear combinations of the 16 swapped products. This gives exact inputs for the existing H intertwiners/Haar network machinery; retain the local ordered face words and XOR labels. Existing physical degree estimates yield K=O(log D) for each fixed source/test and fixed period. Cancellation constraint survives truncation exactly. No sparsity or bounded total network dimension is claimed.

Next research step: perform the actual gauge-invariant Haar contractions of these parity-labelled channels (including the empty-labelled background), with the labelled source exporter, and seek a uniform bound on the **signed** sum qR0-(1+q)R1+R2 after that averaging. Avoid pointwise coefficient attenuation / action-window implication eliminated above. Connect it to the exact same common-plant continuum limit. Do not substitute weak fixed-patch transfer, unrelated tower kernel or a different prior.

## 5. Evidence

`python3 -O research/yang-mills/check_replica_parity.py`, commit 9f87dd8d; explicit error checks remain active under -O:
- Periodic 2x2 Z/2 control, disjoint diagonal plaquette sources, weight 4 or 1: exact normalized covariance 14400/124609 from full 256 fields agrees with orbit-summed Fourier formula; 800 nonzero parity terms checked for necessary connection.
- Noncommutative Q8 (SU(2) quaternion subgroup) 80 doubled configurations, 20,480 swap masks; exact Fourier coefficient product equals direct mask averaging, with 4,136 connected surviving terms checked.
- Flat SU(2) central pair with beta=log 2, all original face prices 0, nonconstant/constant local Walsh ratio exactly 15/17=tanh(2 beta).
The 2x2 control is a finite model, not the periodic public hierarchy (use L≥4 in proof). Q8 tests are pointwise controls, not SU(2) Haar integration. All general statements above are written algebraic proofs. No Lean executable or native verification in this session. Estimate B remains open. Moment formalization is still in the previous checkpoint.
