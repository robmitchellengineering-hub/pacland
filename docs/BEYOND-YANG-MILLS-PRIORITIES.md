# Beyond Yang–Mills — research priority report

The three strongest reusable results, ranked by mathematical significance, strength of existing proof,
ease of independent verification, impact outside Yang–Mills, and additional work required.

## Rank 1 — Positivity-preserving decimation (strongest, already fully general)

**The result.** On any finite type, positive-definiteness survives the Schur product, the pullback
(reindexing), the block construction, and the iterated Schur power
(`posdef_hadamard`, `posdef_submatrix`, `posdef_block`, `posdef_hadamardPow`).

**Why it wins.**
- **Already proved and already general** — there is *no* Yang–Mills input in any of these theorems;
  they are pure finite-matrix/kernel facts. This is the rare case where the extracted result needs
  **no generalisation** to be reusable.
- **Broad impact** — kernel methods (machine learning), reduced-order models, numerical coarse-graining,
  spin systems, and any multiscale method that must preserve positivity.
- **Easy to verify** — the demonstrations are two lines against Mathlib's `Matrix.PosSemidef.hadamard`
  and `.submatrix`.

**Additional work.** Package it as a named library (a `PosDefDecimation` namespace) with the four
theorems and the cone-closure lemmas (`posdef_add/smul/sum/of_tendsto`) as a self-contained module.

## Rank 2 — General transfer-operator spectral gap (Markov-operator framework)

**The result.** The OS axioms (non-negativity, stochasticity, symmetry, reflection positivity) + the
Hamiltonian construction `H = I − T` give a spectral gap `0 < 1 − λ₁` whenever `λ₁ < 1`.

**Why it ranks second.**
- **Already general** — the `OSAxioms` structure and `contraction_quadratic` / `hamiltonian_spectral_condition`
  hold for any Markov matrix; the only Yang–Mills-specific step is the choice of kernel.
- **Directly applicable** to random walks, Markov-chain mixing, quantum spin systems, and Gibbs states —
  this is a standard spectral-gap toolkit.

**Additional work.** Lift it off the Yang–Mills files into a standalone `TransferOperator.lean` that
imports only Mathlib, and add the Perron–Frobenius / spectral-radius half so the gap bound is a *rate*,
not just a positivity statement.

## Rank 3 — Heat-kernel / Bessel spectral estimates

**The result.** Sharp exponential lower bounds on the Bessel spectral gap
`heat_kernel_gap_sharp`, the exponential bound `besselI_le_exp_bound`, and the ratio estimates
`bessel_ratio_*`.

**Why it ranks third.**
- **Already general** (Bessel functions only), and gives **explicit constants** — useful for convergence
  rates of diffusions, random walks on compact groups, and spectral gaps of circle/compact operators.
- The only Yang–Mills-specific step is the constant `c = 12π²/11` (asymptotic freedom).

**Additional work.** Generalise the constant to other compact groups / other generators, i.e. prove the
analogue of `heat_kernel_gap_sharp` for a general compact Lie group's heat kernel — this is the one that
would need new mathematics (a spectral-gap lower bound on an arbitrary compact group).

## Investment recommendation

1. **Do Rank 1 first** — it is already done and already general; packaging it is pure, low-risk value.
2. **Then Rank 2** — the Markov-operator framework is the natural "reusable tool" for the physics/math
   community and needs only a file lift + the spectral-radius rate.
3. **Rank 3 is the research bet** — the general-compact-group Bessel bound is where genuinely *new*
   mathematics lives, and it is the highest-risk/highest-reward generalisation.

## The Sextant architecture — separate assessment

Sextant's claim/evidence/dependency system is a candidate general **mathematical verification platform**,
but it must keep one permanent rule: **a Lean-verified theorem does not automatically verify a physical
claim.** The five-step distinction — (1) theorem proved, (2) hypotheses satisfied, (3) object corresponds
to the intended object, (4) conclusion follows, (5) complete claim established — must be a first-class
feature, not a note. Steps 2–3 are exactly where the Yang–Mills physics bridges live and are **not**
discharged by a green build. This is the single most important architectural finding of this investigation.
