# The FSS Gaussian domination — the one open rung (multi-session goal)

This is the single remaining hard step of the Yang–Mills mass gap. Goal id
`goal-fd6f16cb-70f3-48c7-b22c-1ad9eaf5affa`. Read this before working on it, and update it when a piece lands.

## The precise target

For the reflection-positive lattice Yang–Mills Gibbs measure `μ_Λ` (Wilson action
`S_Λ(U) = β Σ_p (1 − 1/N Re Tr U_p)`), with the two-point function `S(x,y) = ∫ φ_x φ_y dμ_Λ`, prove the
**FSS Gaussian domination**:

$$\widehat{S}(k) \;=\; \sum_x e^{-ikx} S(x) \;\le\; \frac{1}{2J(k) + m^2}, \qquad J(k)=\sum_{\delta}(1-\cos(k\cdot\delta)),$$

equivalently, the covariance operator `S` is dominated by the free propagator `(L + m²·id)⁻¹` in Loewner
order. In the tower this is the currently-unproved `def`:

- `FSSGaussianDomination.gaussianDominationStatement` (the bare statement — note it is FALSE for arbitrary `g,J`; it needs `g` = the interacting two-point function and `J` = the kinetic symbol).
- `FSSInfraredBound.fssInfraredBound` / `gaussianDomination` — the same, stated for the measure.

## The route (Falk–Bruch / FSS 1976)

1. **Reflection positivity (OS3)** — `wilson_reflection_positivity`, `suNReflectionPositivity_proved`. Proved.
2. **Reflection Cauchy–Schwarz** — `falk_bruch` (`⟪f, Θg⟫² ≤ ⟪f,f⟫·⟪g,g⟫`). Proved — but this only gives the CONTRACTION `⟪f,Θf⟫ ≤ ⟪f,f⟫` via `fss_join`.
3. **The reflection-plane sum** (the open step) — iterate the reflected Cauchy–Schwarz across the reflection hyperplanes and sum, to get the Gaussian domination `⟨e^{i(t,φ)}⟩ ≤ e^{−½(t, C₀ t)}` with `C₀ = (L+m²·id)⁻¹`.
4. **Differentiate twice** (the "differentiate, don't integrate" method) — the second derivative of the log-characteristic function at `t=0` is the two-point, giving `Ŝ(k) ≤ 1/(2J(k)+m²)`.

## What is already done

- **Reflected Cauchy–Schwarz (Falk–Bruch first step) — already proved** as `posdef_cauchy_schwarz`
  (OSAnalyticContinuation.lean:68): `K i j² ≤ K i i · K j j` for a symmetric PSD kernel, by the
  discriminant argument. This is the kernel form of `⟪f,Θg⟫² ≤ ⟪f,Θf⟫·⟪g,Θg⟫` with `K(i,j)=⟨eᵢ,Θeⱼ⟩`.
- (this session)

- `mode_eigenvector_pointwise` — the momentum mode is a POINTWISE Laplacian eigenvector (sharper than `mode_hL`).
- `inverse_apply_of_eigenvector` / `inverse_symbol_of_eigenvector` — a genuine eigenvector inverts: `A f = J·f ⟹ ⟪f, A⁻¹ f⟫ = ⟪f,f⟫/J` (the `1/J` the inverse bound needs).
- `free_propagator_saturates` — the free propagator saturates the domination.
- `infrared_bound_from_domination` — the trivial last transport (domination ⟹ massless infrared bound).

## The precise wall (named, not papered over)

`FSSGaussianDomination.reflectionPlaneSum` / `covarianceDominated` — the Loewner-order statement
`S ≤ (L+m²·id)⁻¹`. The reflection Cauchy–Schwarz gives only `⟪f,Θf⟫ ≤ ⟪f,f⟫`; for `J ≥ 1` the free
propagator `⟪f,f⟫/J` is strictly smaller, so the contraction does not imply the domination.

**The missing prerequisite:** the interacting YM Gibbs measure's two-point function
`S(x,y) = ∫ φ_x φ_y dμ_Λ` is NOT yet defined in the tower (there is `wilsonKernel` = the single-step
transfer matrix and `transferFactorization` as a `def`, but no `μ_Λ` with the two-point). **Step 0 of this
goal is to define `μ_Λ` and `S(x,y)`.**

## Next concrete steps (in order)

1. Define the interacting YM measure `μ_Λ` and its two-point function `S(x,y) = ∫ φ_x φ_y dμ_Λ`.
2. State the OS3 reflection positivity for `μ_Λ` (the measure-level analog of `wilson_reflection_positivity`).
3. Prove the 1D Falk–Bruch bound as a warm-up: for a reflection-positive 1D measure, `Ŝ(k) ≤ 1/(2(1−cos k))`.
4. Extend to the sum over the 4 directions δ, then to the full Gaussian domination.

## References

- J. Fröhlich, B. Simon, T. Spencer, *Infrared bounds, phase transitions and continuous symmetry breaking*, Comm. Math. Phys. **50** (1976) 79–95.
- H. Falk, L. Bruch, *Susceptibility of the spin-1/2 Heisenberg model*, Phys. Rev. **180** (1969) 442–444.
- The "differentiate, don't integrate" method already used for the Weyl second moment (`weylPartition_deriv_under_integral`) and the Ornstein–Zernike identity (`freePropagator_closedForm`).
