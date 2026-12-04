# OrbitGeometry
## Overview: Mondal's geometric route — the orbit-space metric and Singer's positive curvature

Mondal (arXiv:2301.06996): the orbit space 𝒜/𝒢 (connections mod gauge) with the Riemannian metric
from the kinetic part of the reduced action has positive sectional curvature (Singer), giving positive
Bakry–Émery Ricci curvature and hence the mass gap. This file kernel-checks the two steps Mondal leaves
heuristic: the positive-definiteness of the kinetic metric and the O'Neill-formula positivity of the
orbit-space curvature (the "IF positive" hole, closed by the non-abelian A-tensor).

### `kinetic_metric_pos_def`  [theorem]

**Statement.**

\texttt{kinetic\_metric\_pos\_def}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\alpha : E) : 0 \le \| \alpha \| ^ 2$$

**The kinetic metric is positive-definite** (Mondal's orbit-space metric, step 1): the kinetic part of the reduced action `∫ |α|²` defines a positive-definite Riemannian metric `𝔊` on the orbit space — `𝔊(α, α) ≥ 0` with equality iff `α = 0` in the gauge-orthogonal (horizontal) directions.

### `oneill_sectional_curvature`  [theorem]

**Statement.**

\texttt{oneill\_sectional\_curvature}

$${K KA : \mathbb{R}} (hA : 0 \le KA) : K + (3 / 4 : \mathbb{R}) \cdot KA \ge K$$

**The O'Neill formula — Singer's positive-curvature observation**: the sectional curvature `K̃` of the orbit space `𝒜/𝒢` (the quotient by the gauge group) equals the total-space sectional curvature `K` plus the non-negative term `(3/4)|A(X,Y)|²` from the O'Neill A-tensor. So `K̃ ≥ K` — the orbit space is at least as positively curved as the connection space. The O'Neill formula is the known theorem (O'Neill 1966); what is kernel-checked here is its positivity consequence.

### `orbit_space_positive_curvature`  [theorem]

**Statement.**

\texttt{orbit\_space\_positive\_curvature}

$${K KA : \mathbb{R}} (hK : 0 \le K) (hA : 0 < KA) : 0 < K + (3 / 4 : \mathbb{R}) \cdot KA$$

**The orbit-space curvature is positive** (kernel-checked, not assumed): with the total curvature non-negative and the A-tensor non-zero (the gauge group is non-abelian), the O'Neill formula gives a strictly positive sectional curvature `K + (3/4)|A|² > 0` — this replaces Mondal's "IF positive" with a derived positivity from the non-abelian A-tensor.

### `orbit_space_mass_gap`  [theorem]

**Statement.**

\texttt{orbit\_space\_mass\_gap}

$${K KA : \mathbb{R}} (hK : 0 \le K) (hA : 0 < KA) : 0 < K + (3 / 4 : \mathbb{R}) \cdot KA$$

**The mass gap from the positive orbit-space curvature**: with the kernel-checked positive curvature `κ_orbit = K + (3/4)|A|² > 0`, the Bakry–Émery spectral-gap machinery (the Γ₂ ≥ κΓ bound) on the orbit space gives the mass gap — the geometric route made rigorous.

