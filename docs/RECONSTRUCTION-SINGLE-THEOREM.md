# The return inequality on the reconstructed Wilson theory

This is the application proposed in [the paper](MILLENNIUM-PAPER.pdf), equations (5) and (6). The strict inequality below is open. The previous inference from sharing a local weight to sharing a continuum spectral gap is withdrawn in this review branch.

## Fix the objects once

Use [the pinned external submission](https://github.com/yang-mills-group/YM/tree/319ecd5274241200b27bb5b143a59133fd670ea6/submissions/openai-20261028/submission/YM). Start with an arbitrary compact simple gauge group. [The group quantifier](PROOF-MAP.md#which-results-cover-every-g) is already present in the Wilson construction. Choose a positive construction parameter, one Wilson family and one extraction. Retain the table, final data, phase space, measure, selected point, actors, words and translation generators from that witness. Do not choose a new subsequence per word.

| Source inside YM | Use |
|---|---|
| `Nonperturbative/Headlines.lean`, `HeadlineSpec.lean` | `existence`, `WilsonExistence`, `Reconstruction.chosen`, `characters` and `average`. The spectral and covariance statements belong to the acting fields. |
| `Ground/Spectrum.lean`, `EveryPhase/Pack.lean` | Compact metric character space, full support, common adjoint and spin conventions and selected identities `baseB`, `baseR`. |
| `Fields/System.lean`, `Fields/Star.lean` | The dense span of field words and the translation of a common word by covariance. Pair by reversing adjoints and concatenating. |
| `EveryPhase/Barycenter.lean`, `Light.lean` | `word_continuity`, `barycenter`, `word_pair`, `sum_pair` and `word_bound`. Uniform bounds on the norms of each fixed combination justify domination. |
| `EveryPhase/Polynomials.lean`, `Decay.lean` | `cov_operator_vac` realises translates on the vacuum. `char_cont` and `uniform_heat` supply continuity results for the specified external tests. Check the domains on any use for mixed sums. |
| `EveryPhase/Projection.lean`, `Extension.lean` | `bHeat_pair` uses the same energy projection measure. `Completed.light` and `heat` give polynomial bounds on their specified class of tests. |
| `Nonperturbative/HeadlineSpec.lean` | `TraceExclusions` and the external assessment's Theorem 7.1 give the nonzero centred trace in the selected theory. |

## Sufficient theorem to prove

Fix one physical time τ > 0. For each finite complex linear combination w of smeared words, let R_w(s) be the mean of the diagonal heat pairing at time s in that one family. At zero use the mean squared norm. For s > 0, take the real part of the unselected, smeared, real-time return distribution evaluated on translated words and integrate in t against s/[π(s²+t²)]. The spectral theorem and the forward cone give exactly the heat return. No comparison of unsmeared point values is needed.

**Target.** For each group there is an allowed choice of the above data and a real 0 < q < 1 such that for every w,

$$
 R_w(\tau)-R_w(2\tau) \le q\,[R_w(0)-R_w(\tau)] .
$$

For a word list let R(s) be the matrix obtained by polarising these quadratic forms. Write G₀ = R(0) − R(τ) and G₁ = R(τ) − R(2τ). The test is positive semidefiniteness of qG₀ − G₁. Coefficients may be complex, including directions coupling different word lengths. The estimate is required uniformly across lists. Time, q and extraction may depend on the group. Neither q nor the physical clock may depend on the test.

## What Lean now proves

Read the combined declaration [`QM.CosineTests.spectrum_of_boundary_readings`](../pacland-proof/PaclandProof/QM/CosineTests.lean) and its [type and dependencies](CLAY-REVERSE-AUDIT.md). The result is conditional. Its main inputs and their meaning in the proposed application are below.

| Lean data | Mathematical identification required |
|---|---|
| `T`, `v`, `hd`, `hC` and phase measure | Use the heat operator at the same physical time in every phase, a dense family of finite word combinations, continuous return moments and full support. |
| `a`, `c`, `hv`, `K`, `B`, `hk`, `hc`, `hb` | Take each combination apart. Use the adjoint of the left word and translate the right word. Read the phase pairing as a smeared distribution, with its continuous dependence and its unselected mean. |
| `σ`, `energy`, `hp`, `hspec`, `hheat` | The real-time and heat pairings must use the very same nonnegative energy and vector spectral measure. The generic theorem `QM.BoundaryReturns.word_heat` then proves (5) for complex combinations and handles time zero. |
| `ρ`, `moments`, `translations` | Average the energy measures and multiply by 1 − exp(−τE). The moments give the mean drops. Symmetric real-time translates multiply the original vector by cos(tE), so squared cosine sums give the translated tests. Pages 5–6 give the proof on paper. |
| `R`, `hR`, `strict` | The first two fix the three readings in terms of the unselected distribution. The last is **open** for the Wilson data. |

The theorem internally derives continuity of the differences, evaluates their means from the readings and applies the real-time test theorem to obtain the spectral inclusion. It requires no exact half-time heat shifts of words. For a failed heat test of size δ, any positive integer N satisfying (2N − 1)δ > Q(1) permits a failing sum of N cosines. Here Q(1) is q[R(0) − R(τ)] − [R(τ) − R(2τ)] for the unshifted word. The earlier bound N > 2M/δ also follows, with M the integral of |q − exp(−τE)| against ρ. The bound is existential. It gives no grid of times.

## Next checks

1. Instantiate the data above on the pinned external actor, or prove the identifications in a separately reviewed argument. The local Lean 4.35 project and external Lean 4.32 project are separate. In particular, verify mixed translated pairings and the two weighted moment identities for exactly the same combination.
2. Attack (6) by bounding the supremum of the generalised Rayleigh quotient on the support of G₀. Preserve a common physical clock and extraction. Track every constant as the word span grows. The alternative finite route uses `spectrum_of_three_readings` and the two ordered limits on page 4.
3. Apply the conclusion to the selected actor. Use spectral mapping to obtain the forbidden interval (0, −log(q)/τ). Check nonzero positive spectrum via the selected trace, cone and vacuum uniqueness. Keep the group arbitrary in this application and obtain independent review before a solution claim.

**What would refute a proposed q?** A word list and vector with strictly negative qG₀ − G₁ quadratic form after controlling errors in the limiting data. Remove null directions with proof, and retain the vector and bounds. A few positive matrices give no uniform upper bound. Failure of the common-phase route need not rule out a gap in one selected phase.

Keep the [recovery record](../research/yang-mills/RECOVERY.md) current. The historical [one-weight argument](https://github.com/robmitchellengineering-hub/pacland/blob/53f0753d6a7848ffb4e9f5fe20fe5a397ccc7dfb/docs/RECONSTRUCTION-SINGLE-THEOREM.md) is available for comparison.
