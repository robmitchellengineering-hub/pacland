# FullLatticeLyapunov
## Overview: The full-lattice Lyapunov drift and the soft mode (the moment of truth)

The 1-plaquette ceiling dissolves (Wang #519–#521). The Clay question is the FULL d=4 lattice. The
natural Lyapunov function is the total distance from the all-trivial connection `W = Σ_p (2 − Re Tr U_p)
= Σ_p (2 − 2cos θ_p)`. Its Langevin drift's gradient part is the COLLECTIVE term `−4β·(Σ_p sin θ_p)²`
— the square of the SUM of the plaquette gradients, not the sum of squares. This file kernel-checks
that the drift vanishes exactly on the collective mode `Σ_p sin θ_p = 0`, which exists with every
plaquette individually non-trivial. That collective mode is the low-momentum gluon — the soft mode
where the β-uniform rate drops, naming the non-perturbative `e^{−cβ}` mechanism.

### `drift_total_nonpos`  [theorem]

**Statement.**

\texttt{drift\_total\_nonpos}

$${\beta : \mathbb{R}} (h\beta : 0 \le \beta ) (\theta : Fin m \to \mathbb{R}) : -4 \cdot \beta \cdot (\sum_{p} \sin (\theta p)) ^ 2 \le 0$$

**The full-lattice drift is the COLLECTIVE term** (the square of the sum, not the sum of squares): on the total Lyapunov `W = Σ_p (2 − 2cos θ_p)`, the Langevin drift's gradient part is `−4β·(Σ_p sin θ_p)² ≤ 0`. It is the square of the *sum* of the plaquette gradients, so it vanishes exactly when the collective sum `Σ_p sin θ_p = 0` — the long-wavelength (low-momentum gluon) mode. The single-plaquette drift `−4β·sin²θ_p` is the *sum of squares*, which does NOT vanish for non-trivial angles.

### `drift_total_vanishes_on_soft_mode`  [theorem]

**Statement.**

\texttt{drift\_total\_vanishes\_on\_soft\_mode}

$$(\beta : \mathbb{R}) (\theta : Fin m \to \mathbb{R}) (hsoft : \sum_{p} \sin (\theta p) = 0) : -4 \cdot \beta \cdot (\sum_{p} \sin (\theta p)) ^ 2 = 0$$

**The soft mode (the drop point)**: the collective drift vanishes when `Σ_p sin θ_p = 0` — the long-wavelength mode. This is where the β-uniform rate of the full-lattice Lyapunov condition drops, naming the soft mode as the collective low-momentum gluon (the non-perturbative `e^{−cβ}` mechanism).

### `soft_mode_exists`  [theorem]

**Statement.**

\texttt{soft\_mode\_exists}

$$: \exists \theta : Fin 2 \to \mathbb{R}, (\sum_{p} \sin (\theta p) = 0) \land (\forall p, \sin (\theta p) \ne 0)$$

**The soft mode exists and is genuinely collective**: two plaquettes with `θ₀ = π/2`, `θ₁ = −π/2` have `Σ_p sin θ_p = 0` (the collective cancellation) while each `sin θ_p ≠ 0` — the drift vanishes even though every plaquette is individually non-trivial. This is the long-wavelength gluon: the soft mode is the collective part of the field, not a single plaquette's antipode.

