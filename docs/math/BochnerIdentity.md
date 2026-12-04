# BochnerIdentity
## Overview: The SU(2) Bochner identity — the full S³ generator and the Γ₂ formula (statement)

The pointwise Bochner bound `Γ₂(f) ≥ κ(θ)·Γ(f)` with the tower's Bakry–Émery curvature
`κ(θ) = su2_curvature β θ = 1/4 + 2β·cos θ`. The full S³ radial generator carries the Ricci-carrying
`2·cot θ` term; the identity follows from the standard Γ₂-calculus `Γ₂(f) = (f'')² + κ(θ)·(f')²`.

### `su2_full_generator`  [def]

**Statement.**

\texttt{su2\_full\_generator}

$$(\beta : \mathbb{R}) (f : \mathbb{R} \to \mathbb{R}) : \mathbb{R} \to \mathbb{R}$$

The FULL S³ radial generator (with the Ricci-carrying cot θ term): `L f = f'' + (2·cot θ − 2β·sin θ)·f'`. This is the radial part of the SU(2) Langevin generator on S³ ≅ SU(2), with the drift `a(θ) = 2·cot θ − 2β·sin θ` whose derivative gives the Bakry–Émery curvature.

### `BochnerFormulaSu2`  [def]

**Statement.**

\texttt{BochnerFormulaSu2}

$$(\beta : \mathbb{R}) (f : \mathbb{R} \to \mathbb{R}) (\theta : \mathbb{R}) : Prop$$

**The Bochner formula (the statement, corrected)**: the FULL S³ Γ₂ is the 1D Γ₂ plus the tangential Hessian `2·cot²θ·(f')²`, so `Γ₂_full(f) = (f'')² + su2_curvature·(f')²`. The tower's algebraic `Gamma2` is the 1D part; the tangential term is the missing differential-geometry input.

### `Su2BochnerIdentity`  [def]

**Statement.**

\texttt{Su2BochnerIdentity}

$$(\beta : \mathbb{R}) (f : \mathbb{R} \to \mathbb{R}) (\theta : \mathbb{R}) : Prop$$

**The SU(2) Bochner identity (the statement)**: `Γ₂(f) ≥ κ(θ)·Γ(f)` with κ = su2_curvature. This follows from `BochnerFormulaSu2` and `(f'')² ≥ 0`.

### `Su2GoodSetCurvature`  [def]

**Statement.**

\texttt{Su2GoodSetCurvature}

$$(\beta : \mathbb{R}) (f : \mathbb{R} \to \mathbb{R}) (\theta : \mathbb{R}) : Prop$$

**The Bochner identity implies the good-set curvature** (the `hcurv` hypothesis of `WeakCouplingWangCriterion`): on the good set where `0 ≤ su2_curvature β θ`, the identity `Γ₂ ≥ κ·Γ` gives the pointwise bound.

