# A quantitative bound on the actual phase drops and the limit of the argument

1 January 2027. **Estimate B remains open.** This calculation gives a restricted contraction for the unweighted phase mean, an inverse-cubic bound on drops, and a counterexample to deriving exponential decay solely from the cone and the commutator cancellations used here. The counterexample is a spectral model. It is not a Wilson theory.

## Which endpoint and which measures

[Mac ef64d878](https://github.com/robmitchellengineering-hub/pacland/commit/ef64d87881425adb2378099fcfba99b2d1b8c56f) reports a native Lean 4.32 pass for [MeanPhase.lean](openai/MeanPhase.lean). Its input avg needs one M>0 for the theory, simultaneously for every word and every lag n. The contraction factor there is exp(−M)². This route needs neither selector trains nor the CommonPlant conversion.

Use upstream 319ecd5274241200b27bb5b143a59133fd670ea6, the same F and Almanac L, and first fix a word w whose test functions have compact support. Use A=[(1,w)] in YM/EveryPhase/Polynomials.lean and Light.lean. At phase i take

* μᵢ = νletter L i A
* νᵢ = νletter L i (reverseP F.action.J A).

The latter is the spectral measure of the adjoint preparation by L.letters. It may differ from μᵢ. In particular it cannot simply be discarded in the commutator. Both measures are finite, and cave gives the forward cone E≥|k| for energy E and spatial momentum k.

Write d(E)=1−exp(−E). Put Dₙ(μ)=∫ exp(−nE)d(E) dμ, and let Dₙ without a measure denote the unweighted phase average of Dₙ(μᵢ). Set B₀ equal to the phase mean of D₀(μᵢ)+D₀(νᵢ). Here B₀ is a normalization, distinct from the open estimate B. By stands_cons and the zero operator on the empty sum, the forward vector equals the actor's word vector. A1Native.actor_pair at consecutive lags and exp(−nE)=exp(−E)ⁿ give Dₙ(μᵢ)=phaseDrop F L w n i. This is exactly the mean entering avg. A2Phase.phaseDrop_cont and the same calculation for the reversed word give integrability. One may also bound the two masses directly by Light.word_bound. The scalar bounds below apply at a single phase too.

## An explicit contraction at a given lag

EveryPhase.late gives one radius R for this word, valid at every phase. Choose r≥max(1,R). For any positive integer m, use the N=m³ points xₐ in the cubic array 2r·{0,…,m−1}³. Define u=1/(8rm). If

    32 B₀ ≤ N Dₙ,

then

    Dₙ₊₁ ≤ (1−c)Dₙ,        c = (1−exp(−u))/2 > 0.                 (1)

For example at n=0 when the two initial means agree, m=4 suffices. More generally this gives a common positive c for any class with a common r and a common upper bound on B₀/Dₙ. Zero forward drops persist by positivity. No condition on the dimension or Lie type of the fixed group enters. There is no claim of a common bound on those parameters over the full word and lag domain.

### Why the reverse measure helps

Let p(E)=∫₀¹ sin(tE) dt. Upstream Average.lean gives pulse_positive, pulse_lower and pulse_bounded. For E≥0,

    0 ≤ p(E) ≤ min(E,1) ≤ 2d(E),         p(E) ≥ E/π for E≤1.

The first upper bound uses sin(tE)≤tE≤E. The last step of the upper bound follows from exp(E)≥1+E. Define

    K(k) = Σₐ Σᵦ cos(k·(xₐ−xᵦ)) = |Σₐ exp(i k·xₐ)|² ≥ 0.

In Average.two_average, the forward and reversed terms have opposite spatial frequencies but the same sign. Taking real parts at xₐ−xᵦ, using the definitions of weighted and up and nonnegative energy, gives

    ∫ p(E) cos(k·(xₐ−xᵦ)) dμᵢ + ∫ p(E) cos(k·(xₐ−xᵦ)) dνᵢ = 0

for every a≠b. Indeed these separations exceed R. This uses Light.late, hence the actual operator locality through Polynomials.comm_expect. When a=b the two integrals sum to at most 2(D₀(μᵢ)+D₀(νᵢ)). Sum first, then drop the nonnegative reversed grid integral. The result is

    Qᵢ = ∫ p(E) K(k) dμᵢ ≤ 2N (D₀(μᵢ)+D₀(νᵢ)).

This cancellation concerns the summed commutator. No individual cross term is assumed nonnegative or zero.

### Cost of separating the translations

The array diameter is at most 4rm. On E≤u, every phase difference has absolute value at most 1/2 by the cone. Each cosine is at least 1/2, so K≥N²/2 and N²d(E)≤8p(E)K. On E>u one instead has d(E)≥d(u). Writing z=exp(−nE) gives in both cases

    d(u) N² z d(E) ≤ N² z d(E)² + 8 d(u) p(E) K.

The integral of z d(E)² is exactly Dₙ(μᵢ)−Dₙ₊₁(μᵢ). Integrating the inequality over momentum and then phase gives

    Dₙ−Dₙ₊₁ ≥ d(u) (Dₙ − 16 B₀/N).                          (2)

This proves (1). The phase average is taken before using the budget. No per-phase ratio or exchange with the mesh or volume limits is needed. In particular these are continuum actor estimates on the constructed hierarchy.

## An unconditional rate for compactly supported words

If D₀=0 all forward drops vanish. Otherwise they are strictly positive at every finite lag, since the multiplier exp(−nE) is strictly positive. Set yₙ=(B₀/Dₙ)^(1/3)≥1. Choose m=ceil(4yₙ). Then 32 B₀ ≤ m³ Dₙ and m≤5yₙ. Since 0<u≤1 and d(u)≥u/2, (1) gives

    Dₙ−Dₙ₊₁ ≥ Dₙ/(160 r yₙ).
    yₙ₊₁ ≥ yₙ + 1/(480 r).
    Dₙ ≤ B₀ (1 + n/(480 r))⁻³.                               (3)

For the middle step put a=1/(160 r yₙ) and use (1−a)^(−1/3)≥1+a/3. PulseRate.advance checks the polynomial inequality without real fractional powers. This concerns the **drop**, not the unprojected return. The normalization uses the two initial heat drops and removes all vacuum mass. An inverse-cubic order for drops can also be obtained from an inverse-square return bound by monotonicity and telescoping. Equation (2) retains an explicit charge relative to the initial drops, and identifies what is lost when the lag grows.

## Why this cannot finish B on its own

For any fixed finite array, dominated convergence gives Dₙ→0. If B₀>0, the budget 32 B₀≤N Dₙ must eventually fail, even for a gapped theory. Adapting m to the drop fixes the budget while driving u and c to zero. This diagnoses a loss in the proof.

There is also a direct counterexample to deducing a uniform c from the spectral inputs above. Take a single phase, μ=ν, and in spherical coordinates put E=|k|=s>0 with uniform angular probability and radial measure

    s sinc(s)⁴ ds,        sinc(s)=sin(s)/s,   sinc(0)=1.

It is finite at zero and infinity, lies on the forward cone, and has no zero atom. At spatial distance b>0 the spherical average of exp(i k·x) is sinc(bs), by integrating exp(i bs t) against dt/2 on [−1,1]. The odd time part of each transform at time t is therefore proportional to

    (1/b) ∫₀^∞ sinc(s)⁴ sin(ts) sin(bs) ds.

Let F(v) be the cosine transform of sinc⁴ on the positive half-line divided by π. Since sinc is the characteristic function of the uniform probability on [−1,1], Fourier inversion gives the fourfold convolution density

    F(v) = Σⱼ₌₀⁴ (−1)ʲ binom(4,j) (4+v−2j)₊³ / 96.

The formula follows by inclusion-exclusion for the volume of a clipped four-simplex followed by differentiation. In particular F is zero outside [−4,4]. The odd part is proportional to F(b−t)−F(b+t), so it vanishes for all |t|≤1 and b>5. This gives the off-diagonal cancellation used here, even before averaging over t.

Substituting v=ns and using n(1−exp(−v/n))≤v and |sinc|≤1, dominated convergence gives

    n³ Dₙ → ∫₀^∞ v² exp(−v) dv = 2,
    n⁴ (Dₙ−Dₙ₊₁) → ∫₀^∞ v³ exp(−v) dv = 6.

Hence the relative defect is asymptotic to 3/n. This shows the power in (3) is sharp for these inputs. It does not show a massless mode exists for Wilson Yang–Mills. Any completion needs additional interacting information excluding this low-energy behavior on the same actors.

## Replay and exact scope

Run the following with the PACLAND Lean 4.35 mathlib environment active and absolute LEAN_PATH entries.

    bash research/yang-mills/openai/run_packing.sh

[PulsePacking.lean](openai/PulsePacking.lean) checks the trigonometric array, scalar, charge and integration inequalities. [PulseMeasure.lean](openai/PulseMeasure.lean) checks the spectral argument given finite measures, the pointwise pulse bounds, the low-energy phase bound and the off-diagonal cancellations. [PulseMean.lean](openai/PulseMean.lean) checks the mean step and eventual budget failure given convergence. [PulseRate.lean](openai/PulseRate.lean) checks array size, gain and the cubic iteration in normalized variables. [PulseCheck.py](openai/PulseCheck.py) checks the cosine polynomial at selected rational offsets and the 4,032 ordered non-diagonal pairs in the 64-point array.

The identification with the upstream actor measures, support geometry, and the spectral counterexample are written proofs. The generic Lean modules do not import the full native submission. No conclusion is made for noncompact test supports by an unproved uniform approximation. The outstanding input to mean_phase_target remains one exponential factor strictly less than one independent of w and n.
