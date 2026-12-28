# Relative replica continuation — Dec 28
Base: PR #811, a62d3a60e0396c5dbd375300b40b9fb328d4a9dd. Read AGENTS and REVIEW-MAP; retain unified ledger rounds 1–24. This is paper-level work, not a Lean-verified physical estimate.

## Round 25: signed quotient
For finite preparation maps F,G, A=F*F and B=(F*G+G*F)/2, the exact signed certificate is qA-B PSD. It is equivalent to B annihilating ker A and the largest eigenvalue of A^{dagger/2} B A^{dagger/2} on supp A being <=q. Necessity of kernel compatibility follows from positivity and zero quadratic form on ker A. The stronger norm certificate q²F*F-G*G PSD is sufficient but unnecessary. These are finite tests, not uniform continuum evidence.

## Round 26: do not assume marked reflection positivity
Entrywise positive weights and PSD reflection kernels do not imply that subtracting a positive constant preserves PSD. Exact control: K=[[1,2],[2,4]] is PSD (rank one), all entries >=1; K-J=[[0,1],[1,3]] has determinant -1. Therefore the fixed-mark expansion of round 20 cannot inherit termwise reflection positivity merely by subtracting lower bounds. This is a counterexample to a generic inference, not a counterexample to Wilson-specific positivity.

## Round 27: relative replica covariance without marked reflection positivity
Use the normalized two-replica law and conditional independent marks with probability (h_e-b_e)/h_e, h_e=w_e(U)w_e(V), b_e>0. For disjoint supports A0,B0, write dF=F(U)-F(V), dH=H(U)-H(V). Fixed-mark swap cancellation (round 20) gives Cov(F,H)=1/2 E[conj(dF)dH 1_C], C the connecting mark event. Complex covariance convention is E[conj(F-EF)(H-EH)]. If P(C|U,V)<=epsilon uniformly, then
|Cov(F,H)| <= epsilon/2 E[|dF||dH|] <= epsilon sqrt(Var(F)Var(H)).
The last step uses independence of U,V and Cauchy-Schwarz. No termwise reflection positivity is needed. More generally, the same conclusion follows if E[1_C |dF|²]<=epsilon_F E|dF|² and the analogous bound for H, with coefficient sqrt(epsilon_F epsilon_H).
Round 21 weighted path criterion supplies a sufficient uniform conditional probability bound epsilon<=min(1, |A0| rho/(1-rho) exp(-Mt)), since each mark probability is uniformly bounded and marks conditionally independent. This improves the absolute sup-norm covariance estimate to a variance-relative one, valid for square-integrable observables by truncation. For stationary identical slice preparations with transfer representation, this is a relative return estimate; for periodic boundary projections it does NOT automatically identify the required denominator ||Fz||² or the selected continuum actor. A support prefactor that diverges with refinement also remains an obstacle. The actual blocked potential bound from rounds 21–22 remains unproved here.

Next: inspect whether periodic source preparations are differences of observables in a normalized two-replica measure with a variance denominator comparable to the near return; otherwise use ordered stationary-return convergence if available. Search existing sources before adding a new route. Do not claim gates D/E closed. No Lean build or physical computation this round.
