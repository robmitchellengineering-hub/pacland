# Actual Wilson reflection-cut projection errors on the physical scale

1 January 2027. Dot continuation from a768e75e. This is a mathematical
scale result on the *same* Wilson reflection cuts, not another assumed
finite rank. We remove a specific approximation obstacle to transferring
H's boundary score to common_plant_target. Estimate B itself is still open.
No native Lean replay of these new mathematical arguments.

## 1. Source seam and correct signed score

Use the actual site reflection cut in H-WILSON-GATES-JAN01 §1:
YM/Extraction/Banks.lean plane, YM/Extraction/Pairs.lean reflectedK
and at_cut, YM/Slice/Independent.lean and Gate.lean. Spatial links
on the two boundary slices form x. No plaquette meets the private links
of both halves. Let A(x,y) be the positive Wilson weight of the open
half (private links y), W(x) the purely boundary weight, with each
face owned exactly once. The reflected laws are identical given x.
Define unnormalized half functions
```
 Z_B(x)=∫ A(x,y) dy,     N_F(x)=∫ A(x,y) F(x,y) dy,
 Z=∫ W(x) Z_B(x)^2 dx.
```
All Haar measures normalized. Use real parts of complex Hilbert
inner products on L²(W dx), divided by Z for reflected returns.
For a fixed finite future preparation F and its one physical-unit
translate F1, with strict interior stems in both positions, the
source identities cited above give
R0=||N_F||²/Z, R1=Re<N_F,N_F1>/Z, R2=||N_F1||²/Z.
This is the existing reflected identity, not a new identification
of some tower scalar gap. The shifted construction is valid where
the finite supports fit; the ordered limits in that report ensure
this eventually for each fixed common preparation.

Let m=E_mu F=E_mu F1 by the finite translation identity.
Set X=(N_F−m Z_B)/sqrt(Z), Y=(N_F1−m Z_B)/sqrt(Z).
The common vacuum mean subtracts the same |m|² from all returns and
leaves D0=R0−R1, D1=R1−R2 unchanged. This centering removes an
irrelevant vacuum direction exactly, not by spectral fitting.
For a=(1+q)/2, b=(1−q)/2, 0<q<1, the signed defect is
```
 S(q)=qD0−D1
     = ||Y−a X||² − b² ||X||².
```
For any orthogonal boundary projection P, define the **one-sided**
score L_P(q)=||P(Y−a X)||²−b²||X||². Then exactly
```
 S(q)−L_P(q) = ||(1−P)(Y−a X)||² >= 0.       (1)
```
For a bank of preparations these are quadratic forms in the same
complex coefficients. This is more specific than the prior generic
two-block AM-GM bound. It requires only the projection of a single
signed target, and the exact initial norm. Projection enlargement
monotonically increases the score by a positive rank-one Gram
increment; no balance parameter is needed on this reflection seam.
Alternatively the compressed full signed form obeys
S(q)>=S_P(q)−b²|| (1−P)X||², since completing the residual square
leaves that term. The next section controls the precise residual in
(1) on the actual physical scale.

## 2. Complete local polynomial band: actual uniform degree/tail result

Let D be the denominator, P0 the physical period (to distinguish P0
from the projection), L=P0 D the side. At fixed P0 the actual public
family has beta=O(log D) (HierarchyBridge.regular, cited in
WILSON-ANIMALS-JAN01). For a face, t=Re tr(U_f)/r ∈[-1,1], so
w=e^(−2 beta) exp(beta(1+t)). Replace its positive exponential by
Taylor degree K as in PRIME-GATE-CANCELLATION-JAN01. Equivalently
under the conditional total occupation K_f ~ Pois(beta(1+t_f)),
the relative truncation loss is P(K_f>K | U). For K≥0 the exponential
Markov bound at parameter 1 yields uniformly in all fields
```
  P(K_f>K | U) <= exp(2 beta(e−1)−K).
```
Write a fixed calibrated source sup bound ||F||∞≤C D^a, using
WILSON-ANIMALS §3; increase C,a for a finite list of common source
terms and translates. Its degree in each individual link is bounded
by b0 independently of D for fixed tests. The base-point coefficients
are held fixed. This is the same matrix-entry polynomial evaluation
and calibration bound used in the earlier Wilson animal analysis.

For an accuracy power p≥1 choose integer
```
   ell = ceil(log_2 D),
   K = ceil(4 beta) + (a+p+5) ell.
```
Since e<3 and e>2, for each face the relative loss is ≤
2^(-(a+p+5)ell) ≤ D^(-(a+p+5)). Positive product truncation
A_K on the half obeys
```
  0 <= A−A_K <= δ A,    δ <= 6 P0^4 D^(-a-p-1)              (2)
```
by the union bound on at most 6L⁴ faces; cap δ at one when necessary.
**This is pointwise in boundary x and interior y**, with no
independence of the interacting link law.

For any bounded source H, denote N_H,K=∫ A_K H. Conditional Cauchy–
Schwarz applied to (2) yields
```
 |N_H−N_H,K|² <= δ² Z_B(x) ∫ A(x,y)|H(x,y)|² dy.
```
Integrate against the *same* W(x) and divide by Z:
```
 ||N_H−N_H,K||²_(W)/Z <= δ² E_mu |H|².                    (3)
```
The right-hand ordinary source moment is under the original coupled
Wilson law, not under a boundary product approximation. This bound
does not involve a ratio of unrelated half partition functions.

At L≥4 a spatial boundary link is incident on at most six faces.
In one occurrence the trace polynomial is linear in its matrix
entries or conjugates. For fixed K the half Taylor integral is
therefore an exact polynomial of degree ≤6K+b0 in EACH boundary
link (interior integration only changes coefficients). Finite sums
and the vacuum mean subtraction preserve this degree. Take P_K
orthogonal projection in the actual weighted boundary Hilbert space
onto the full tensor product of these local polynomial spaces.
N_H,K lies in that space, so the best approximation property and
(3) give
```
 ||(1−P_K)N_H||²_(W)/Z <= δ² E_mu |H|².                  (4)
```
This works for every compact matrix image of the public group,
including all compact simple groups, not just SU(N). The prime H
positive Haar integration and finite Gram machinery can evaluate
polynomial bands; the bound itself does not depend on sparse rank.
If the purely boundary weight W is also truncated, it has the same
pointwise relative product estimate. The common normalized polynomial
evaluation is covered by the previous positive cutoff bounds.
For (4) the projection metric is the exact boundary W; do not use an
unverified truncated-metric orthogonality in this formula.

For H=(F1−m)−a(F−m) the sup bound is at most 4 C D^a.
Combining (1), (2), (4):
```
 0 <= S(q)−L_{P_K}(q)
   <= 16 C² D^(2a) δ²
   <= 576 C² P0^8 D^(-2p-2).                            (5)
```
The final inequality is an explicit, scale-vanishing normalized signed
projection error on the ACTUAL cut, with only O(log D) degree per
boundary link for each fixed calibrated source cost. For a single
cutoff universal across all fixed source exponents choose e.g. an
extra (ell)^2 instead of (a+p+5)ell. This is not a dimension bound:
there are O(L³) boundary links and the product basis may be enormous.

## 3. Passing to B: what has and has not been discharged

Take mesh then volume at fixed smooth test bumps, then shrink bumps,
as in the original extraction seam. Equation (5) tends to zero
already in the first limit for each fixed source and period. Hence
the full arithmetic boundary band has no independent projection-error
obstruction to common_plant_target.bound. No uniform finite rank
or cutoff-independent boundary basis is needed to make this passage.
For a fixed common preparation with a *positive limiting D0*, the
error divided by D0 tends to zero. If limiting D0=0, then limiting
D1=0: the cut identity D0−D1=||X−Y||² gives D1≤0, and the verified
continuum heat shape gives D1≥0. The inequality is trivial on this
kernel. Thus do not demand a lower bound on finite-cutoff D0 for every
moving preparation, or a uniform relative band approximation over
all such moving vectors. What must be uniform is the q<1 used for
every FIXED continuum common preparation. Existing formal endpoints
then take dense spans and all lags.

**This discharges the complete-band projection approximation seam,
not the interacting sign.** The remaining positive physical
statement is that for one q<1 the projected lower form L_{P_K}(q)
has nonnegative limiting values on those preparations, or an
equivalent direct signed argument on the same reflected return.
Equation (5) controls the discarded remainder, not the projected
lower form. Adaptive selection may give a much smaller subspace,
but its residual needs separate evidence; (5) applies to the full
band or any space containing it. There is no claim that finite
rank stays bounded along the physical lattice, or that simply
computing more finite examples proves uniform positivity.

## 4. Centered raw derivative residuals on rooted animals

This extends (4) to distinct half-face marks and gives a uniform
summable **projection error** across rooted marked animals. It is
conditional on the actual joint action-moment estimate
E exp(.5 sum_(f∈S) X_f)≤C_G^|S| in WILSON-ANIMALS §1 (written proof,
native formalization outstanding) and the tower's checked rooted
count ≤2*882^n. The undifferentiated estimate (5) needs neither.

Use the conditional Poisson total occupations from the weighted
compiler. For log-beta differentiation of a single face, centered
mark Y_f=K_f−2 beta gives the differentiated original weight.
Fix source H and all beta values at the base point, differentiate in
distinct marked faces S contained in one open half (not boundary
metric), and freeze the boundary projection at that base. For scaling
u=epsilon/BetaScale, BetaScale=ceil(sqrt beta), beta≥4, the raw marked
half difference between full and truncated derivative is
```
 N_S−N_S,K = ∫ A H E_K[prod_(f∈S) u Y_f 1_{Acut^c}|U] dy .
```
Conditional Cauchy–Schwarz over K, the pointwise cutoff error δ,
and conditional independence give
```
 |E_K[prod uY_f 1_{Acut^c}|U]|²
 <= δ prod_(f∈S) u²(2 beta−X_f+X_f²).
```
Then apply the same interior Cauchy–Schwarz as in (3), without
assuming factorized fields. Use X²≤16 exp(X/2) and the actual
joint action moment. The truncated differentiated half still has
degree ≤6K+b0 per boundary link, since beta differentiation changes
coefficients, not polynomial degrees. Therefore for n=|S|
```
 ||(1−P_K) N_S||_(W)/sqrt(Z)
 <= sqrt(δ) ||H||∞ (epsilon sqrt(6 C_G))^n.               (6)
```
Here (2 beta+16)/BetaScale²≤6 at beta≥4. This is uniform in the
locations of all marked faces including those sharing links.
Choose epsilon≤1/(1764 sqrt(6 C_G)), so multiplying by the rooted
animal count gives ratio ≤1/2. Summing the residual NORMS of all
rooted connected marked supports of size≥h costs at most
4 sqrt(δ)||H||∞ 2^(-h) per root, at most 6 L⁴ roots.
For ||H||∞≤C D^a, choose the larger K with exponent
2(a+p+7)ell in the Poisson tail. Then even the entire-root sum is
O_{P0,C}(D^(-p-1)) for each fixed source. The occupation-tail CLI
now produces this explicit scaled mark and polynomial band budget.

This is a controlled derivative projection tail before normalization
division, not a claim that disconnected normalized cumulants vanish
in an interacting background. The quotient derivatives and signed
typical-field core still require their own connected estimate. The
positive cutoff bound concerns total occupations; it cannot be used
as a probability bound on absolute signed orientation sums.

## API and evidence
```sh
PYTHONPATH=src python3 -m pacland.sextant h demo reflection-band
PYTHONPATH=src python3 -m pacland.sextant h reflection-band input.json
PYTHONPATH=src python3 -O -m pacland.sextant verify h-reflection-band
```
mode=band uses beta,D,period,source_degree,source_power,accuracy_power
and constant. mode=rooted-derivative-band also takes action_moment_C,
minimum_size. mode=score accepts boundary-block project data,
unshifted/shifted source labels, q and optional selected feature bank,
max_rank, slack_cap. Check equal reflected vacuum means, then use the
exact one-sided centered score, select by failed direction. Data-level
reflection/source identity is a contract, not inferred from arbitrary
correlations.

Exact controls pass for a complex vacuum-centered model (ignores a
huge vacuum), unequal-mean rejection, actual finite reflected cube
block (source mean aligned only as a diagnostic; not claimed to be
the public time translate), nested positive Taylor half and exact
projection residual, explicit physical degree and all-root derivative
budgets. All fourteen scoped Sextant replays passed Python -O.
No Lean/native claim. The source degree, reflection identity and
calibration cost are reused from the written actual public seam.

Next concrete mathematics: **derive the sign on the typical projected
Wilson channels for one q per group**, not another approximation
interface. The complete local-band residual passage is established;
the unknown physical signed contraction has not been established.
Ask the Mac lane to formalize (3)-(6) and source polynomial degree/
reflection ownership in the native source, alongside the actual
uniform action-moment proof. No Millennium claim.
