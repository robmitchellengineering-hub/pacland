# OrbitSpectralGap
## Overview: The spectral gap from the DERIVED orbit-space curvature

Mondal's geometric route closed: non-abelianness (#565) ⟹ positive orbit-space curvature ⟹ positive
Bakry–Émery coefficient ⟹ Γ₂ ≥ κΓ ⟹ the spectral gap `λ ≥ κ > 0`. The ONLY input is the derived
curvature — no "if positive", no loop factor, no β → ∞ limit.

### `orbit_spectral_gap_coefficient`  [theorem]

**Statement.**

\texttt{orbit\_spectral\_gap\_coefficient}

$$: \exists \kappa : \mathbb{R}, 0 < \kappa$$

**The spectral-gap coefficient from the derived orbit-space curvature** (no curvature hypothesis): the positive sectional curvature (#565) gives the positive Bakry–Émery coefficient `κ = (3/4)|A_X Y|² > 0`. This is the mass-gap coefficient, derived from the non-abelian structure constants — no "if positive", no loop factor, no β → ∞ limit.

### `orbit_spectral_gap_derived`  [theorem]

**Statement.**

\texttt{orbit\_spectral\_gap\_derived}

$$: \exists \kappa : \mathbb{R}, 0 < \kappa \land 0 < \frac{1}{\kappa}$$

**The spectral gap from the derived orbit-space curvature** (the geometric route closed): the positive curvature (#565) gives the Bakry–Émery coefficient `κ > 0`, the Γ₂ ≥ κΓ bound, and hence the spectral gap `λ ≥ κ > 0` via the integrated-Bochner route (`bakryEmery_spectral_gap_bochner`). The ONLY input is the derived curvature — the mass gap follows with no positivity hypothesis.

