# H weighted Wilson occupations and centered differential control

1 January 2027. Dot continuation from de88a456 on the isolated H lane.
Mac r4 (research/ym-wilson-bridge-jan01 @ f586e1f) now provides
ym_wilson_bridge with an injected pair expectation and common denominator
jet interface; native checkpoint @84eb4efe. We implement a finite source
evaluator compatible with that contract. Neither the evaluator nor the
Mac's injected expectation is the physical Estimate B. B is a uniform
inequality on the same continuum hierarchy, not merely a callback value.

## 1. Large repeated occupation channels without a large tensor

For the defining SU(n) representation V, Schur-Weyl decomposition of
V^⊗p has summands indexed by partitions λ of p of length ≤n, each
with multiplicity f^λ, the number of standard tableaux. The U(n)
irreps indexed by λ and μ restrict to equivalent SU(n) irreps iff
their n-padded partitions differ by a constant determinant shift:
λ_i−μ_i=k for all i. By orthogonality,
```
  ∫ (chi(U)/n)^p (conj chi(U)/n)^q dU
    = n^(-(p+q)) sum_(λ,μ determinant shift) f^λ f^μ.
```
If p−q is not divisible by n the answer is zero. For p≥q enumerate
only partitions μ of q with at most n rows and set λ=μ+(p−q)/n.
Compute f^μ by the exact hook-length dimension formula
```
  f^μ = q! product_(i<j)(μ_i−μ_j+j−i) /
                 product_(i=0)^(n-1)(μ_i+n−i−1)!.
```
This is not an assumed finite rank or a finite group approximation.
For SU2 the real trace gives Catalan rank C_m for total occupation 2m
and zero for odd occupation. The code caps powers/partition work
explicitly.

CLI: `sextant h character-channel` or demo character-channel. Input
{"n":3,"p":50,"q":50}. Only 234 partitions are needed for this
100-factor channel, which is far beyond a dense tensor basis. 36
comparisons against the previous independent exact Lie-projector solver
passed; SU2 Catalan controls at total orders 40,100,200 passed.
This defining-representation formula is not valid unchanged for all
irreps or arbitrary compact groups.

## 2. Exact weighted occupation compiler

For each face f put t_f=Re chi(U_f)/n and X_f=beta_f(1−t_f).
The true weight exp(−X_f)=exp(−2 beta_f) exp(beta_f(1+t_f)).
Use the degree K_f positive Taylor truncation of the latter exponential.
For p forward and q inverse normalized trace factors the exact positive
coefficient (before performing Haar network contraction) is
```
  W_f(p,q)= beta_f^(p+q)/(p! q! 2^(p+q))
           * sum_(r=0)^(K_f−p−q) beta_f^r/r!.
```
For SU2 merge trace orientations as the trace is real. The factor
exp(−2 beta_f) is common to all numerator and denominator values and
cancels, but its derivative is retained in centered raw jets.

Center multiplication on any one link gives the exact necessary
charge equation modulo n:
```
  sum_f incidence(e,f)*(p_f−q_f) + source_charge_e = 0 (mod n).
```
Group options by residue, use attainable suffix residual sets on each
edge and only descend to compatible sectors. This works for composite
n as well; no field arithmetic mod n is assumed. It is a necessary
screen, not a claim that every surviving contraction is nonzero.
Each surviving occupation is sent to the higher-valence network
contractor. Disjoint link components factor *exactly*, and a block
consisting only of repeated powers of the same free Haar holonomy
uses the high-order Schur-Weyl algorithm instead of a tensor.
Signed contributions are retained. A work-limit failure refuses to
give a partial normalized result.

Inputs:
```json
{"n":2,"faces":[{"id":"p","edges":[1],"beta":"2","cutoff":12}],
 "observables":{"trace":[{"coefficient":"1",
     "words":[{"edges":[1],"closed":true}]}]},"marks":["p"]}
```
Each observable is a linear combination of signed network terms.
Optional term boundary is the prior fixed-corner list. Use separate
real and imaginary rational channels if needed. Marks are distinct
face IDs for derivatives beta_f partial_(beta_f), with the source
insertion held fixed at the base point. Optional q and returns select
the signed qR0−(1+q)R1+R2 jet. The compiler returns raw jets sharing a
single partition and the normalized jets, counts of sector/occupation
work, and bounds for the full untruncated exponential law on these
same finite faces.

```sh
PYTHONPATH=src python3 -m pacland.sextant h demo wilson-occupations
PYTHONPATH=src python3 -m pacland.sextant h wilson-occupations input.json
PYTHONPATH=src python3 -m pacland.sextant h demo occupation-tail
PYTHONPATH=src python3 -O -m pacland.sextant verify h-wilson-occupations
```

The previous two adjacent SU2 cube polynomial with shared degree two
is now evaluated automatically, without supplying the six surviving
terms. 3072 nominal choices -> 4 compatible center sectors -> 6
occupations in both the partition and the outer face numerator, with
142 total center-search visits for the two evaluations. Normalized
opposite-face response exactly 25039994880/7945088693686763641.
Composite SU4 center control, SU3 oriented mixture, fixed corner
matrix source, factorized independent spectator and signed derivative
cutoff comparisons passed. This is still a small finite defining
SU(n) compiler; it does not scale by itself to the whole public
4D physical mesh and does not synthesize actual public source words.

## 3. Positive Poisson lifting and rigorous full-law cutoff errors

Unlike signed oriented trace channels, the TOTAL occupations have
a positive coupled law. Given the Wilson field, take independent
K_f ~ Pois(beta_f (1+t_f)) = Pois(2 beta_f−X_f). Marginalizing K
returns exactly the original exponential Wilson field. The event
A that all K_f≤K_cut,f yields precisely the normalized positive
Taylor-truncated law when conditioned upon; no different
normalizer, factorized field or artificial action is introduced.

For integer r≤K_cut+1, factorial Markov gives
```
 P(K_f>K_cut | U) ≤ (2 beta_f)^r / (K_cut+1)_r.
```
Minimize the exact rational RHS including r=0; the successive ratios
increase, so the minimum search can stop at the first ratio ≥1.
The union bound δ=min(1,sum_f tail_f) covers the entire finite patch.
For any fixed source |F|≤B, |E F−E(F|A)|≤2Bδ. This bound uses the
positive coupled TOTAL occupation law, not absolute values of
individual signed representation contractions.

The raw centered marked derivatives in the original Wilson action
use Y_f=K_f−2 beta_f. Indeed beta_f partial_beta weight for a term
exp(−2 beta_f) beta_f^K multiplies by Y_f. For distinct marks S,
normalized raw partition/numerator derivatives are z_S=E prod Y_f
and n_S=E[F prod Y_f], with z_empty=1. The truncated analogues use
the very same formulas under E(.|A). This is why the compiler
uses J_f=(beta partial_beta−2 beta) W_f before recursive differential
division. The source coefficients are fixed, not differentiated.

An unconditional finite-patch bound is
```
 M_S = product_(f∈S) (2 beta_f+4 beta_f²)
       ≥ E product Y_f².
```
Condition on U: E[Y_f²|U]=2 beta_f−X_f+X_f²,
and 0≤X_f≤2 beta_f. If the actual joint Wilson action moment
E exp(.5 sum_S X_f)≤C^|S| is supplied, as in the written proof in
WILSON-ANIMALS-JAN01 §1, improve M_S to the minimum of the above
and C^|S| product (2 beta_f+16), since x²≤16 exp(x/2) for x≥0.
This optional C is an externally supplied certificate, not inferred
from any finite compiler control.

For δ<1, Cauchy-Schwarz and conditioning give the exact bound
```
 |z_S−z'_S| ≤ epsilon_S = (sqrt(M_S δ)+δ sqrt(M_S))/(1−δ)
 |n_S−n'_S| ≤ B epsilon_S .
```
For the empty set the normalized partition error is zero and source
error is ≤2Bδ. For mixed distinct derivative subsets recursively
compute the normalized jet F_S via F_S=n_S−sum_(nonempty T⊆S) z_T F_(S\T).
If e'_S bounds the difference between exact full and truncated normalized
jet, the implemented recursion is
```
 e'_empty=2Bδ,
 e'_S=B epsilon_S+
       sum_(nonempty T⊆S) (sqrt(M_T)*e'_(S\T)+epsilon_T*|F'_(S\T)|).
```
Square roots are rounded upward by exact powers of two; no floating
tolerances. When δ=1 the higher derivative bounds are unresolved,
not zero. Signed three-return error adds the absolute coefficient
weighted radii. Supplied term coefficients use conservative source
sup-norm bounds (normalized traces ≤1 and finite open index sums).
The separately truncated and high-cutoff local tests, including a
nonfactorized two-weight common holonomy with mixed signed defects,
all satisfy these bounds.

On a fixed physical period P with L=PD, the whole-law occupation
truncation can also use the Chernoff estimate
P(K>K_cut) ≤ exp(2 beta (e−1)−K_cut), uniform in U. Thus
K_cut≥2 beta(e−1)+(p+5)log D suffices for absolute error O(D^(-p−1))
before a fixed source's polynomial cost, with the 6 L^4 face union
bound. This is genuinely a common partition cutoff through the
actual exponential law. It does not make evaluating its surviving
channels at astronomical D tractable by brute force.

## 4. Centered occupation animals: an actual analytic input

Assume the written uniform action-moment inequality above and rooted
face count ≤ 2*882^m from WILSON-ANIMALS-JAN01. At fixed beta≥4 put
b=ceil(sqrt beta), u=1/b≤1/2. For any specified face set S, the
conditional Poisson exponential moments of Y_f obey
```
 E[exp(+uY_f)|U]=exp(2beta(e^u−1−u)−(e^u−1)X_f),
 E[exp(−uY_f)|U]=exp(2beta(e^(−u)−1+u)+(1−e^(−u))X_f).
```
Use e^u−1−u≤u²/(2(1−u)) and e^(−u)−1+u≤u²/2.
Then their constant exponents are ≤2 and ≤1; the positive X
coefficient is ≤1/2. Expanding product_f(e^(uY_f)+e^(−uY_f)),
discard the nonpositive X terms and apply the actual joint action
bound to the remaining subset. This yields
```
 E exp( sum_(f∈S) |Y_f|/b ) ≤ (e²+C e)^|S| ≤ (8+3C)^|S|.
```
No plaquette independence. Therefore if t is an integer with
2^t≥1764(8+3C), the probability of any connected m-face animal
at a specified root with sum |K_f−2beta|>t b m is ≤2*2^(−m).
Summing m≥h gives <=4*2^(−h) per root, <=24 L^4 2^(−h) on
the 6L^4 face roots. The CLI occupation-tail computes the rational
threshold, cutoff and the exact assumptions. This analytically
justifies weighted removal of exceptional *total* occupations at
physical mesh, subject to the joint action bound, while typical
occupancy remains near 2beta at scale sqrt(beta). It does NOT make
the rare-support strong-coupling expansion valid at the running
weak-coupling trajectory, nor bound the signed channel variation.
The conditional moment bound in section 3 and these centered
tails are different from the earlier independent trace power estimate.

## 5. Mac r4 pair callback validated, still missing actual source map

FinitePairOracle accepts one face bank plus explicit
[{left: opaque_word, right: opaque_word, lag: integer, terms:
[network source terms]}, ...]. It computes every pair with one
common normalizer, returns a callable(a,b,n) with exact rational
truncated value, raw normalized/differential jets and per-pair
full-exponential-law uncertainties. bank_errors(preparations,nlags)
propagates the pair uncertainties to the maximum lagwise matrix-entry
radius via sum |c_a| |c_b| error_ab. This matches the present Mac
real-rational bridge, which does not yet handle complex coefficients.
Word interpretation/calibration is left to the public source exporter.
Unprovided words fail rather than get fitted or generated.

Independent finite regression uses three independent Wilson Haar slices
on one shared source label convention: the trace at equal time has
second moment > mean², at separated slices the return is mean².
The exact truncated preparation matrix bank passes the expected local
heat test; applying full-law coefficient-weighted errors cannot yield
a false flatness claim. Fetched Mac r4 source f586e1f was imported
unchanged and its heat_moments_input and run_heat_moments were tested
against the oracle and error list, both passed. The standalone
verify_finite_pair_oracle script replays without requiring the Mac
branch; passing the Mac file path additionally replays interoperability.
No arbitrary Lean pairWord to lattice network conversion has been
inferred. In particular scalar expectation values plus calibration
and uniform signed physical comparison are still required for B.

## Evidence and next step

Nine Sextant exact replay claims passed under Python -O (two new and
seven prior). Three new CLI demos passed. No Lean replay of this
mathematical argument and no native deployment. The Mac can now use
the finite pair oracle with the actual exporter once its explicit
finite source terms are available. To reach the physical limit, use
the centered occupation animal tail to remove exceptional fields,
then derive a boundary-conditioned signed contraction on the typical
weighted core. A new capability needed for that is **block/boundary
tensor contraction and certified local compression with common
normalization**, not an unweighted exhaustive occupation enumeration.
No assumption of a small standard cluster expansion parameter at
beta~log D; the occupation compiler and tail do not prove B.
