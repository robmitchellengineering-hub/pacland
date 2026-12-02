# S3Bochner
## Overview: The unit S³ Bochner formula (Ricci = 2) — the clean normalization, proven first

The SU(2) ≅ S³ round metric is `dθ² + sin²θ·dΩ²`. For a RADIAL function `f(θ)`, the Hessian is
`f''·dθ² + f'·cot θ·sin²θ·dΩ²`, so `|Hess f|² = (f'')² + 2·(f'·cot θ)²`. The unit S³ Ricci is `2·g`,
so the Bochner formula is `Γ₂(f) = (f'')² + 2·cot²θ·(f')² + (2 + 2β·cos θ)·(f')²`. The tower's
`su2_curvature = 1/4 + 2β·cos θ` is the SAME formula rescaled (Ric 2 → 1/4).

We work the clean unit-sphere normalization first (Ricci = 2), where the algebra is exact, and rescale
to the tower's `1/4` as the final step.

### `unit_s3_ricci`  [def]

**Statement.**

\texttt{unit\_s3\_ricci}

$$: \mathbb{R}$$

The unit S³ Ricci constant: `Ric = 2·g` (the round 3-sphere of radius 1).

### `tangential_hessian_coefficient`  [def]

**Statement.**

\texttt{tangential\_hessian\_coefficient}

$$(\theta : \mathbb{R}) : \mathbb{R}$$

The tangential Hessian coefficient of a radial function on the unit S³: `|Hess f|²` gets `2·(f'·cot θ)²` from the two tangential directions (the `sin²θ·dΩ²` part of the metric).

### `hessian_wilson_potential`  [def]

**Statement.**

\texttt{hessian\_wilson\_potential}

$$(\beta \theta : \mathbb{R}) : \mathbb{R}$$

The Hessian of the Wilson potential `V = −2β·cos θ` (the height function): `Hess V = 2β·cos θ·g`.

### `UnitS3BochnerFormula`  [def]

**Statement.**

\texttt{UnitS3BochnerFormula}

$$(\beta : \mathbb{R}) (f : \mathbb{R} \to \mathbb{R}) (\theta : \mathbb{R}) : Prop$$

**The unit-S³ Bochner formula** (the statement): for a radial `f`, `Γ₂(f) = (f'')² + 2·cot²θ·(f')² + (Ric + Hess V)·(f')²`.

### `UnitS3BochnerIdentity`  [def]

**Statement.**

\texttt{UnitS3BochnerIdentity}

$$(\beta : \mathbb{R}) (f : \mathbb{R} \to \mathbb{R}) (\theta : \mathbb{R}) : Prop$$

**The unit-S³ Bochner identity** (the statement): `Γ₂(f) ≥ (Ric + Hess V)·Γ(f)` = `(2 + 2β·cos θ)·(f')²`, since `(f'')² + 2·cot²θ·(f')² ≥ 0`.

