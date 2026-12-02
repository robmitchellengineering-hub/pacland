# WeakCouplingWang
## Overview: The weak-coupling Wang's criterion — the OPEN theorem (stated, not yet proven)

The mass gap's remaining step. The strong-coupling `wang_criterion` needs POINTWISE positive curvature
(`κ·Γ ≤ Γ₂` everywhere), which `Su2Curvature.lean` shows holds only for β < 1/8. The weak-coupling
version (β > 1/8) must allow the curvature to be negative on the measure-negligible antipode, provided
the MEASURE-WEIGHTED (integrated) curvature stays positive. This file states that theorem precisely so
it can be proven, rather than leaving it as prose.

### `WeakCouplingWangCriterion`  [def]

**Statement.**

\texttt{WeakCouplingWangCriterion}

$${\alpha : \mathrm{Type}} (\mu : \alpha \to \mathbb{R}) (L \Gamma \Gamma _2 : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}) (\kappa c : \mathbb{R}) (W : \alpha \to \mathbb{R}) (bad : \alpha \to Prop) : Prop$$

**The weak-coupling Wang's criterion** (the statement). A positive spectral gap survives even when the curvature is negative on a measure-small `bad` set, provided: 1. the measure is non-negative, 2. the curvature `κ·Γ ≤ Γ₂` holds on the GOOD set (away from `bad`), 3. the Lyapunov drift `LyapunovCondition L W c 0` holds, 4. the bad set's measure is suppressed (`μ x ≤ ε` on `bad`). The conclusion (to be proven) is the integrated Bochner bound with a β-uniform constant — the Gaussian comparison surviving the non-linearity of the trace.

### `Su2WeakCouplingWangCriterion`  [def]

**Statement.**

\texttt{Su2WeakCouplingWangCriterion}

$$(\beta : \mathbb{R}) : Prop$$

**The SU(2) weak-coupling Wang's criterion**: the bad set is the antipode θ = π (where the curvature `1/4 + 2β·cos θ` is negative for β > 1/8), whose Wilson weight is `e^(−2β)`; the good set is the rest, where the curvature is positive away from the antipode.

### `Su2MassGapViaWang`  [def]

**Statement.**

\texttt{Su2MassGapViaWang}

$$: Prop$$

**The claim that must be proven** (the mass gap): the SU(2) weak-coupling Wang's criterion holds for every β, giving a β-uniform spectral gap. This is `C > 0`, the Clay statement, in its Wang-criterion form.

