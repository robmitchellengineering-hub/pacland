# H adaptive conditional boundary projection and relative rate certificates

1 January 2027. Dot continuation from 9dbdb4a9, isolated research lane.
Mac integration and actual public source mapping remain separate.
This round turns the prior boundary Gram machinery into a targeted
selection and conditional outward-contraction tool. No proof of
continuum estimate B.

## 1. A monotone signed form update, rather than largest-tensor retention

Let G be the exact common boundary candidate Gram, Y_L,Y_R the mixed
observations, and N_L,N_R the replica norms. For a selected independent
basis S, write K=G[S,S], L=Y_L[S,:], R=Y_R[S,:]. Projected pair matrix
P=L* K^-1 R and residual Grams E_L=N_L−L*K^-1 L, E_R=N_R−R*K^-1 R.

A new feature j is first orthogonalized against S. Its exact squared
norm and remaining observation rows are
```
 d=G_jj−G_jS K^-1 G_Sj
 a=Y_L[j,:]−G_jS K^-1 L
 b=Y_R[j,:]−G_jS K^-1 R.
```
When d=0 the feature is dependent and must be skipped. Otherwise
the projected pairs gain a* b/d, and E_L,E_R lose respectively
a* a/d and b* b/d (rank-one updates). These follow from orthogonal
projection onto the newly added one-dimensional residual feature.

For a preparation bank with the same right source map I and signed
left map J (weights q,−(1+q),1 across lags), fix a positive rational
balance lambda. Certify a Hermitian lower form
```
 F = Herm(J* P I) − (lambda J* E_L J + I* E_R I/lambda)/2.
```
The error bound is the elementary Cauchy-Schwarz/AM-GM inequality
for the true residual pairing, valid for every complex preparation
coefficient simultaneously. The gain of adding candidate j is
EXACTLY
```
 F_new−F = (lambda aJ + bI)* (lambda aJ + bI)/(2 lambda d) >= 0.
```
This is not a statement that every projected signed numerator
monotonically improves, but the certified lower form does. Crucially
the signed source combination precedes the absolute bound. The
relative-drop reference form uses the analogous J0 at weights
(1,−1,0). Both forms improve in Loewner order at fixed balances
and any fixed valid PSD penalties.

If a form fails PSD, exact congruence returns a complex witness
direction c. The adaptive selector ranks unused independent
features by c*gain*c for the failed reference or signed-at-budget
form; it verifies the full matrix gains against recomputed exact
projections at each step. A large norm in an unrelated channel
is irrelevant. If all gains are zero, the algorithm independently
checks the full candidate span still fails that direction before
reporting the candidate-span obstruction. It does not infer there
can never be another observable outside the candidate bank.
This uses H's existing rank/measurement machinery for the actual
signed preparation objective.

## 2. Relative slack with the vacuum kernel retained

Let A be a certified lower form for the actual D0 and L a certified
lower form for q0 D0−D1 in the SAME units. If A>=0 then
L+eta A>=0 proves the rate q=q0+eta, provided q<1. This is a relative
certificate, not an absolute small-error threshold. It works if L
has slack already; it refuses an indefinite A as reference.

If A is singular, ordinary inversion of A is invalid. Split the
coefficient space into a principal positive complement of A and
its exact kernel; choose a basis of kernel via nullspace. In that
basis A=diag(Aplus,0), L=[[F,B],[B*,C]]. A finite nonnegative
slack exists precisely if C>=0 and B ker C=0. If C has a negative
direction, that kernel vector witnesses obstruction for every slack.
If z∈ker C but B z!=0, k=(0,z) and u=(−Bz,0) have k* A k=0,
k* L k=0, Re u*L k=−||Bz||². Therefore k+t u gives a negative
quadratic form for some sufficiently small t>0 at every finite
slack. No regularization may conceal either kernel obstruction.
With these conditions satisfied the remaining Schur complement is
F−B C^+ B*+eta Aplus (use exact independent principal columns,
not floating pseudoinverse). Rational PSD bisection brackets the
least admissible eta inside the supplied budget; the upper endpoint
is lifted and verified on the original pencil.

The selector tests q0 and q0+cap, with cap<1−q0, computes the
relative bracket when the budget passes, and otherwise chooses
a new measurement addressing the failed direction. The certificate
is on the supplied bank; the required continuum hypothesis is a
single positive margin for the actual full family, uniformly through
ordered limits. An exact finite gap at each cutoff does not suffice:
a scalar step s_D=1−1/D has finite rank one but eventually defeats
every fixed q<1. This control is explicitly enforced.

For measured Wilson blocks the adaptive-blocks mode adds a fixed
finite full-exponential-law Taylor penalty to BOTH signed and
reference lower forms in common unnormalized units. Let
Zupper=sqrt(N_L[Z,Z] N_R[Z,Z]), a basis-independent upper bound on
the true positive truncated partition. Multiply the previous
2 delta source product variation by Zupper, because the actual
normalized full-law forms can be compared in Z_trunc units.
For left source sup-norm vector l and right vector r, weighted
Cauchy-Schwarz gives the PSD error matrix
delta Zupper [sum(l) diag(l)+sum(r) diag(r)] per lag, weighted by
the absolute coefficient in the signed/reference combination.
This is fixed before selection, preserving monotonicity. It gives
an actual finite full-law sign for an explicit labelled source bank
when it passes; physical heat identification remains separate.

Controls: target selects the small relevant direction instead of
an irrelevant 10000-amplitude channel; exact relative rate 4/5
bracket for that finite model, rejected missing candidate. Complex
two-preparation bank with vacuum kernel, Schur slack 3/2,
negative kernel and imaginary cross obstructions. Actual weighted
two-cube source diagnostic and finite exponential SU2 shared
one-holonomy diagnostic with nonzero Taylor uncertainty pass.
Neither diagnostic's arbitrary source labels are asserted to be
the public heat-return lags.

## 3. Conditional interface projection with external field retained

Let X be the external boundary and Y a disjoint interface. The
block function F_a(x,y) is integrated over its interior only.
Use separable positive boundary measure ν_X⊗ν_Y from the labelled
weights, and choose test functions φ_i(y) solely on Y. Define
```
 G_ij = <φ_i,φ_j>_Y
 y_ia(x) = <φ_i,F_a(x,.)>_Y
 M_(i,a),(j,b)=<y_ia,y_jb>_X
 N_ab = <F_a,F_b>_(X,Y).
```
Do NOT project X. Measure N by two independent interior replicas
sharing both X and Y, with each boundary weight once. Measure M
with independent replicas of BOTH the interior AND interface Y,
sharing X only. The interface measure is repeated once per Y
replica, external weight once. The interface-source labels are
remapped with the replica. Then for independent selected Y Gram K,
the residual matrix is
```
 E_ab=N_ab−sum_(i,j selected) K^-1_ij M_(i,a),(j,b).
```
This is an exact L²(X×Y) norm of (1−P_Y)F, leaving exterior
functions intact. Validate all Grams PSD and exact dependent
feature relations: y_all=G[:,piv]K^-1 y_piv, thus the mixed-function
Gram transforms with the conjugate coefficient on its row. A
mutated dependent conditional moment is rejected.

For a second block G_b(y,z) with disjoint exterior Z and the same
conditional interface projection, the cross terms vanish pointwise
in x,z after integrating Y. For the signed partial contraction
sum_ab W_ab ∫_Y conj(F_a) G_b, the error is exactly contraction of
the two residual families. On their finite residual spans factor
the two Gram matrices using orthonormal residual bases. The
signed residual coefficient matrix has nuclear norm at most
sqrt(min(rank E_L,rank E_R,rank W) tr(W* E_L W E_R)).
Indeed each singular rank-one term contracts two unit L² functions,
with outward L²(X×Z) norm at most one by Cauchy-Schwarz in Y and
integration over disjoint X,Z. Triangle inequality over singular
terms yields the bound. This extends the previous scalar signed
quadratic bound to the retained outward boundary. It is not valid
for two arbitrary full-boundary projections that fail to act
pointwise on the common interface.

choose ranks candidates by the decrease of this signed outward
error bound, checking exact residual Loewner decreases on both
sides. The bound is monotone because the residual Grams decrease
in PSD order and the trace of products of PSD matrices is
nonnegative; rank bounds cannot increase. Zero immediate gain
is not asserted to exclude better unobserved combinations.

Actual weighted three-cube column: middle tube retains the left
external boundary X while compressing the right boundary Y.
The exact conditional replica Gram is evaluated, not inferred
from the prior product-rank check. Constant-only projection has
outward squared error exactly 225/549755813888, equal to the
certified bound, with a nonconstant external mode still present.
Adaptive selection adds the trace channel and proves zero
conditional residual. Complex nonorthogonal dependent feature
controls match direct tensor projection. This result now enables
true interface-only adaptive block merging in a finite patch.

## CLI and evidence
```
PYTHONPATH=src python3 -m pacland.sextant h demo adaptive-boundary
PYTHONPATH=src python3 -m pacland.sextant h adaptive-boundary input.json
PYTHONPATH=src python3 -m pacland.sextant h demo conditional-interface
PYTHONPATH=src python3 -m pacland.sextant h conditional-interface input.json
PYTHONPATH=src python3 -O -m pacland.sextant verify h-adaptive-boundary
PYTHONPATH=src python3 -O -m pacland.sextant verify h-conditional-interface
```
adaptive-boundary modes:
- relative-slack: reference,lower,cap, optional steps.
- adaptive: common Gram, left/right moments and norms, basis/channel
  labels, left_lags (three lists), right_bank, q,cap, optional
  initial,max_rank,fixed balances, PSD reference/signed penalties.
- adaptive-blocks: two actual project outputs with complete observed
  candidate data (now emitted automatically), same bank labels and
  rate budget; includes fixed full exponential cutoff penalties.
conditional-interface modes:
- conditional: gram,coefficient_gram,norm,labels,channels,selected.
  Mixed-function indices ordered (feature,channel).
- measure: n,external_edges,interface_edges,faces,basis,channels,
  external_faces,interface_faces. Finite weighted defining SU(n).
- choose: two measured interface outputs with disjoint exterior
  ownership, weights=real signed channel matrix, initial,
  target_squared,max_rank.

Thirteen exact scoped Sextant replays passed Python -O (two new,
eleven previous), both new CLI demos exercised. Written mathematical
arguments; no Lean replay, no Mac deployment. Mac still owns actual
public source lowering and action-moment formalization. The new
relative certificate and conditional glue offer a concrete next seam:
derive **uniform scale-to-scale residual/drop estimates for actual
physical Wilson blocks** with fixed rate budget, using the existing
positive occupation-tail control and *signed* typical-field channels.
Pointwise Gram rank closure or a finite test pass alone does not imply
the uniform q. No B or Millennium proof claim.
