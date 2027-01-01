# Actual Wilson partition transport — 2 January 2027

Dependency: `PublicMoment.public_moment` on pinned upstream PublicWilson.lean (yang-mills-group/YM@319ecd5274241200b27bb5b143a59133fd670ea6). Continuation of GLN-WINNING-PRIORITIES-SITE-FOLD-JAN02.md. This is a concrete coordinate realization and a simpler explicit constant proof for the two remaining partition hypotheses, not a native Lean compilation or a proof of interacting estimate B. It specializes the existing written SITE-MOMENT-JAN02.md; do not redo its dissemination argument.

## 1. Explicit finite grid covering (replaces ambient ball-volume comparison)

Let r be the unitary matrix size and d=2r²≥1. Embed the compact image into R^d by real and imaginary coordinates divided by sqrt(2r). Euclidean distance on the image is the bi-invariant metric delta, satisfying delta(1,u)^2=price(u), delta≤sqrt(2)≤2. Fix beta≥2, rho=beta^(-1/2)≤1. Write p=probHaar(closed ball of radius rho at 1), b=-log p.

For any R≥0, set h=rho/d. Encode each point u with delta(1,u)≤R by the d integers floor((u_i-1_i)/h). Each coordinate code belongs to [-ceil(R/h),ceil(R/h)], so at most (2 ceil(R/h)+1)^d code values occur. Select one group element in each nonempty code fiber. Points in the same fiber differ by less than h in each coordinate, hence delta≤sqrt(d) h≤rho. Each fiber is therefore covered by one translated rho-ball, and Haar invariance gives

    Haar(ball(1,R)) ≤ (2 ceil(Rd/rho)+1)^d p.

No volume, smoothness or Lie-algebra charts are needed. In particular R=2 covers the group; its code count is at most (4d/rho+3)^d≤(7d/rho)^d. This proves p>0 and

    b ≤ d log(7d) + (d/2) log beta ≤ 8 d² L = B L

for L≥1 and log beta≤L, by log(7d)≤7d and d≥1. Also b≥0 since p≤1.

Set I=∫exp(-beta price(u)/2) dHaar(u). For k≥0, the shell k rho≤delta(1,u)<(k+1)rho has measure bounded by the grid count at R=(k+1)rho:

    Haar(shell k) ≤ (2d(k+1)+1)^d p ≤ (3d(k+1))^d p.

Its integrand is at most exp(-k²/2). Use log(k+1)≤k and dk≤k²/4+d² (square (k/2-d)^2≥0). Thus the shell contribution is bounded by p (3d)^d exp(d²) exp(-k²/4).
Since k²≥k for integer k≥0, sum the geometric majorant:
    sum exp(-k²/4) ≤ 1/(1-exp(-1/4)) ≤ 5.
The final inequality follows from exp(1/4)≥5/4. Hence

    I ≤ p exp(A), A=4d²+2,

using log(3d)≤3d and log5≤2. These loose explicit A and B avoid a separately defined convergent polynomial-Gaussian series. Since I>0 and p>0, log I≤A-b. Both constants are fixed by the representation, independent of beta and L, and sufficient for the already checked PublicMoment.public_moment. The grid estimate is valid even for disconnected compact subgroups. Native implementation may instead use the existing ambient packing if already proved.

## 2. Tree lower bound: explicit root/parent coordinates

Let V=L^4. Identify the torus sites with four canonical residues in [0,L). Root at the zero site. For each nonzero x, let a(x) be the least axis with x_a>0, and parent(x)=x-e_a. This uses no wrapped edge. The sum of canonical residues decreases by one, so recursion reaches the root. Edges (parent(x),a(x)) are all distinct since each has a distinct endpoint x. There are V-1 tree edges, hence 4V-(V-1)=3V+1 chord edges.

Given original U, define h(root)=1 and h(x)=h(parent(x))*U(parent(x),a(x)). The gauge-transformed field is

    W(x,a)=h(x)*U(x,a)*h(x+e_a)^(-1).

For tree edges W=1. Each face holonomy of W is h(x)*plaquette U(x,a,b)*h(x)^(-1) by telescoping, so the Wilson energy is unchanged. Crucially retain the original tree values as independent variables, not the transformed identity values. Conditional on those original tree values, every chord W(e) is a fixed left and right translate of U(e), and h depends only on tree variables. Each chord map preserves probability Haar; the whole map (tree U, chord U) -> (tree U, chord W) preserves the finite product Haar by Fubini. Its explicit inverse on chords is U(x,a)=h(x)^(-1)*W(x,a)*h(x+e_a).

Restrict every chord W(e) to the same rho-ball. This has exact prior mass p^(3V+1), without claiming independence under the interacting Wilson law. With tree W=1, bi-invariance and triangle inequality imply delta(1,plaquette W)≤4rho, hence each beta price ≤16. There are 6V faces. Integrating the lower bound on this measurable event yields

    Z_beta ≥ exp(-96V) p^(3V+1),
    log Z_beta ≥ -96V-(3V+1)b.

This is precisely the `lower` hypothesis, with b from section 1.

## 3. Slab upper bound: independent retained face coordinates

Take axis 0 as temporal; x=(t,z). Retain only faces (x,0,a) with a=1,2,3 and t=0,...,L-2. Delete all other factors from exp(-beta energy/2), increasing the integral since beta≥0 and price≥0. There are exactly m=3(L-1)L³=3(V-L³) retained faces.

Fix ALL temporal links T_t(z)=U((t,z),0), including the wrap links, and fix spatial links S_0(z,a) on the initial slice. The retained face variable is exactly the pinned upstream order

    P_t(z,a)=T_t(z) S_(t+1)(z,a) T_t(z+e_a)^(-1) S_t(z,a)^(-1).

For each t in increasing order the inverse is

    S_(t+1)(z,a)=T_t(z)^(-1) P_t(z,a) S_t(z,a) T_t(z+e_a).

This triangular map is a bijection between all noninitial spatial links and the retained face variables. Conditional on the previous slices and the temporal/initial coordinates, the new slice consists of independent Haar variables; each P_t is a left/right translate. Thus the change of coordinates preserves product Haar, by successive Fubini. Equivalently integrate last spatial slice backwards, with each pivot confined to one still-retained factor. This proves an EXACT identity for the relaxed partition:

    ∫ prod_retained exp(-beta price(P_t)/2) dprior = I^m.

The other coordinates integrate to one. Therefore

    Z_(beta/2) ≤ I^m ≤ exp(m(A-b)),
    log Z_(beta/2) ≤ 3(V-L³)(A-b).

This is exactly `upper`. This is NOT a factorization of the original interacting measure; dropping the other positive-action factors is used only for an upper bound.

## 4. Formalization order / acceptance

1. Prove the finite product-Haar translation lemma for coordinatewise left/right translations. Use it twice, once with tree variables as parameter and once in the triangular slab induction. Reuse upstream product coordinates if convenient, but don't change PublicWilson.
2. Explicit parent function using canonical ZMod values, recursion by sum of coordinates, prove tree count and gauge transform face equality. Apply event measure and energy bound to show lower.
3. Temporal slice partition and triangular inverse; prove exact retained-factor integral I^m, then upper by monotonicity. This is useful beyond the moment argument as an exact control of a relaxed Wilson law.
4. Prove grid-cover cardinality and Haar measure inequality via finite codes, real/imaginary coordinates, and geometric series bound. Export constants A=4d²+2, B=8d², b=-log p. No independent fitted constant.
5. Combine with site-fold proof from 8f9921f2, use actual PublicMoment.public_moment, then instantiate WilsonAnimals.Moment. The final Lean declaration must not take cuts/lower/upper as hypotheses. Check axiom report, no sorryAx, same upstream law and scaling (L=4n, beta≥2, log beta≤L).

## 5. Executable evidence

`python3 -O research/yang-mills/check_partition_transport.py` (script commit 2459ffa8):
- L=2: tree=15, chords=49, retained slab faces=24.
- L=4: tree=255, chords=769, retained slab faces=576.
- L=8: tree=4095, chords=12289, retained slab faces=10752.
- All exact tree inverses, face conjugacies, slab inverses and backward pivot ownership pass in noncommuting S3 controls.
- Exhaustive two-step S3 chain for fixed temporal links: all 216 spatial sequences produce 216 distinct (initial spatial link, retained faces) tuples, preserving uniform counting measure.

The proof of the compact-group Haar identity uses the argument above, not the finite control. Lean/lake were unavailable in this session; no new axiom report. B remains the independent signed interaction obstruction. Do not conflate the moment estimate, the relaxed partition factorization, or this finite test with a continuum mass gap.
