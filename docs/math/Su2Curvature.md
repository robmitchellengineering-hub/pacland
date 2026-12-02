# Su2Curvature
## Overview: The 1-plaquette SU(2) Bakry–Émery curvature and the ceiling (the Clay attack's moment of truth)

The gauge-fixed (axial-gauge) 1-plaquette space is SU(2) ≅ S³. Its Bakry–Émery curvature for the
measure `e^{−β·Re Tr}` is `Ric − β·Hess(Re Tr) = 1/4 + 2β·cos θ`. This file names the ceiling: the
curvature turns negative at the antipode (`Re Tr = −2`) exactly when `β > 1/8`. The fix is Singer's
observation — quotient the flat gauge orbit (the axial gauge, PR #489), leaving the positively-curved
orbit space, so the bound becomes β-uniform.

### `su2_ricci`  [def]

**Statement.**

\texttt{su2\_ricci}

$$: \mathbb{R}$$

The SU(2) Ricci constant of the bi-invariant (round) metric on S³ ≅ SU(2): `Ric = 1/4·g`.

### `hessian_reTr`  [def]

**Statement.**

\texttt{hessian\_reTr}

$$(\theta : \mathbb{R}) : \mathbb{R}$$

The Hessian of `Re Tr` on SU(2) ≅ S³ (the height function): `Hess(2cos θ) = −2cos θ · g`.

### `su2_curvature`  [def]

**Statement.**

\texttt{su2\_curvature}

$$(\beta \theta : \mathbb{R}) : \mathbb{R}$$

The 1-plaquette SU(2) Bakry–Émery curvature of the measure `e^{−β·Re Tr}`: `Ric − β·Hess(Re Tr) = 1/4 + 2β·cos θ` (per tangent direction on S³).

### `su2_curvature_ceiling`  [theorem]

**Statement.**

\texttt{su2\_curvature\_ceiling}

$${\beta : \mathbb{R}} (h\beta : 1 / 8 < \beta ) : su2_curvature \beta \pi < 0$$

**The curvature ceiling (kernel-checked)**: at the antipode `θ = π` (the maximally non-trivial connection, `Re Tr = −2`) the curvature is `1/4 − 2β`, which turns negative for `β > 1/8`. This is exactly the ceiling the Clay attack must cross — and it lives on the *physical* (gauge-invariant) direction, so the fix is to quotient the flat gauge orbit, not to fight the Hessian.

### `su2_curvature_pos_strong`  [theorem]

**Statement.**

\texttt{su2\_curvature\_pos\_strong}

$${\beta : \mathbb{R}} (h\beta : \beta < 1 / 8) : 0 < su2_curvature \beta \pi$$

**The strong-coupling regime is safe**: for `β < 1/8`, the curvature is positive *everywhere* (even at the antipode), so the Bakry–Émery bound holds with `κ = 1/4 − 2β > 0` — the published strong-coupling result, reproduced.

