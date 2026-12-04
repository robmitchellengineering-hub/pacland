# CollectiveInstanton
## Overview: The explicit full-lattice collective instanton (rung A)

The full-lattice generalization of the two-vacua instanton: the zero-momentum (uniform) winding
`θ_p = θ` over all m plaquettes — the long-wavelength collective mode, the soft mode named in #524.
Its Wilson action is `β·Σ_p (1 − cos θ_p) = β·m·(1 − cos θ)`, with the collective coefficient `m`
(the lattice volume). This file kernel-checks that the collective action is the sum over plaquettes.

### `zeroMomentumWinding`  [def]

**Statement.**

\texttt{zeroMomentumWinding}

$${m : \mathbb{N}} (\theta : \mathbb{R}) : Fin m \to \mathbb{R}$$

The zero-momentum winding (the uniform configuration): `θ_p = θ` for all plaquettes — the long-wavelength (collective) mode, i.e. the soft mode that the drift vanishes on (PR #524).

### `collective_action`  [theorem]

**Statement.**

\texttt{collective\_action}

$${m : \mathbb{N}} (\beta \theta : \mathbb{R}) : \beta \cdot \sum p : Fin m, (1 - \cos (zeroMomentumWinding \theta p)) = \beta \cdot (m : \mathbb{R}) \cdot (1 - \cos \theta )$$

**The collective (zero-momentum) action**: for the uniform winding `θ_p = θ`, the Wilson action is `β·Σ_p (1 − cos θ_p) = β·m·(1 − cos θ)`. The collective coefficient is `m` — the lattice volume (the number of plaquettes). This is the full-lattice generalization of the single-plaquette action.

### `collectiveAction`  [def]

**Statement.**

\texttt{collectiveAction}

$$(\beta \theta : \mathbb{R}) (m : \mathbb{N}) : \mathbb{R}$$

The collective (zero-momentum) action as a clean function: `S_m(β, θ) = β·m·(1 − cos θ)`.

### `collectiveAction_eq_sum`  [theorem]

**Statement.**

\texttt{collectiveAction\_eq\_sum}

$${m : \mathbb{N}} (\beta \theta : \mathbb{R}) : collectiveAction \beta \theta m = \beta \cdot \sum p : Fin m, (1 - \cos (zeroMomentumWinding \theta p))$$

The collective action agrees with the sum-over-plaquettes definition.

### `collectivePartition_pos`  [theorem]

**Statement.**

\texttt{collectivePartition\_pos}

$${\beta : \mathbb{R}} {m : \mathbb{N}} : 0 < \int \theta in (0 : \mathbb{R})..\pi, \exp (-collectiveAction \beta \theta m) \cdot (\sin \theta )^2$$

**The full-lattice collective partition function is positive** — the collective measure's normalisation `∫₀^π e^(−β·m·(1−cos θ))·sin²θ dθ` is strictly positive, since the integrand is positive on the torus (positive at `θ = π/2`). The full-lattice Yang–Mills measure `μ_β` (collective mode) is a genuine probability measure for every coupling and every lattice volume `m`.

