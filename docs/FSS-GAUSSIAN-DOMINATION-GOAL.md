# The FSS Gaussian domination — the one open rung (multi-session goal)
## THE EXACT ARGUMENT (round 93, extracted from Biskup "Prague notes" §5.2-5.3)

The "reflection-plane sum" is a MAXIMIZER argument, not a literal sum. Full classical FSS chain:

**Gaussian domination (Thm 5.6):** for Z_L(h) = E exp{−β Σ_{x,y} J_xy |S_x−S_y + h_x−h_y|²}, we have Z_L(h) ≤ Z_L(0).

- Step 1 (reflected Cauchy-Schwarz, Lemma 5.3): Z_L(h)² ≤ Z_L(h⁺)·Z_L(h⁻), where h⁺ = h on the + half
  and ϑh on the − half (and h⁻ reversed). This is the reflected Cauchy-Schwarz for the inner product
  (f,g) ↦ E(f·ϑg) — i.e. our landed `weighted_cauchy_schwarz` (Θ = S² = the reflection).
- Step 2 (reflection-plane iteration / maximizer): let h⋆ maximise Z_L with MINIMAL N(h) = #{⟨x,y⟩ : h_x ≠ h_y}.
  If N > 0, a reflection plane through bonds crosses a differing bond, so min(N(h⁺), N(h⁻)) < N(h⋆);
  then Z(h⋆)² ≤ Z(h⋆⁺)Z(h⋆⁻) ≤ Z(h⋆⁺)Z(h⋆) ⟹ Z(h⋆) ≤ Z(h⋆⁺) ⟹ h⋆⁺ is a smaller-N maximizer, contradiction.
  Hence N(h⋆) = 0 (h⋆ constant), and Z(h+c)=Z(h) ⟹ Z_L(h) ≤ Z_L(0).  [THIS is the open rung]
- Step 3 (infrared bound): Z_L(h) = Z_L(0)·E e^{−2β⟨h,G⁻¹S⟩ − β⟨h,G⁻¹h⟩} ⟹ E e^{−2β⟨h,G⁻¹S⟩} ≤ e^{β⟨h,G⁻¹h⟩};
  expand to quadratic order ⟹ E⟨h,S⟩² ≤ (1/2β)⟨h, G_L h⟩ ⟹ ĉ(k) ≤ (ν/2β)/(1−Ĵ(k))  = our S(k) ≤ 1/(2J(k)+m²).

The tower already has Step 1 (`weighted_cauchy_schwarz`), Step 3's eigenvector/inverse-symbol machinery
(`mode_eigenvector_pointwise`, `inverse_symbol_of_eigenvector`), and the OS3. The OPEN rung is **Step 2**:
the finite maximizer/reflection-plane iteration `Z(h⋆) ≤ Z(h⋆⁺)` — a finite combinatorial argument (the
N(h) minimality + the reflected Cauchy-Schwarz), NOT a measure-theoretic black box. This is formalisable.
## PROGRESS (round 84-85) — the reflected Cauchy-Schwarz (step 1) is LANDED

`weighted_cauchy_schwarz` (FSSGaussianDomination.lean): for self-adjoint S, `(RCLike.re ⟪f, S²g⟫)² ≤
RCLike.re ⟪f, S²f⟫ · RCLike.re ⟪g, S²g⟫`, proved by `re_inner_le_norm` at the square root `(Sf, Sg)`.
This IS the reflected Cauchy-Schwarz (the FSS argument's step 1, the Θ-weighted bound), with `Θ = S²`
(the reflection). With `g = 1` it gives `(Re ⟨f⟩)² ≤ Re ⟨f, Θf⟩·μ.univ` — the reflected bound
`|⟨e^{i(t,φ)}⟩|² ≤ ⟨e^{i(t,φ−Θφ)}⟩·μ.univ`'s real-part form (the user's round-71 point: the FSS argument
needs the REAL-PART form, not the full-modulus form).

REMAINING: steps 2-4 of the FSS argument — instantiate for the characteristic function and run the
reflection-plane iteration (the chessboard estimate) → Gaussian domination → differentiate twice →
S(k) ≤ 1/(2J(k)+m²). The seed (step 1) is now kernel-checked; the chessboard estimate is the open core.
## UNBLOCKED (round 72-75) — the sharp Hermitian Cauchy-Schwarz is re_inner_le_norm

The seed that was blocked for ~25 rounds is landed as `reflection_cauchy_schwarz_complex`
(FSSGaussianDomination.lean, PR #711): `(RCLike.re ⟪f, Θg⟫)² ≤ RCLike.re ⟪f,f⟫ · RCLike.re ⟪g,g⟫`
for a linear isometry Θ, proved by Mathlib's `re_inner_le_norm` (the tight, constant-1 REAL-PART
Hermitian Cauchy-Schwarz `Re⟨x,y⟩ ≤ ‖x‖·‖y‖`) plus the isometry — no from-scratch complex-sesquilinear
algebra. This is the COMPLEX CONTRACTION (the complex analogue of the existing real
`reflection_cauchy_schwarz`/`falk_bruch` contraction `⟪f,Θg⟫² ≤ ⟪f,f⟫·⟪g,g⟫`), which is the FSS chain's
first step.

KEY CORRECTION: the FSS argument needs the REAL-PART form `Re⟨x,y⟩ ≤ ‖x‖·‖y‖` (re_inner_le_norm),
NOT the full-modulus form `‖⟨x,y⟩‖ ≤ ‖x‖·‖y‖` (inner_mul_inner_self_le). The earlier "sharp complex
Cauchy-Schwarz" detour was re-deriving the wrong (full-modulus) statement.

NEXT STEP: the reflected bound for the characteristic function |⟨e^{i(t,φ)}⟩|² ≤ ⟨e^{i(t,φ−Θφ)}⟩·μ.univ
(the Cauchy-Schwarz for the reflected form ⟨f,g⟩_Θ = ⟨f,Θg⟩, PSD via the OS3), then the reflection-plane
iteration (the chessboard estimate) → Gaussian domination → S(k) ≤ 1/(2J(k)+m²).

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

## IMPORTANT correction (round 44 — supersedes round 34)

The round-34 note ("complex Cauchy-Schwarz unneeded") was WRONG. The two-point function is real, but the
Gaussian domination `⟨e^{i(t,φ)}⟩ ≤ e^{−½(t,C₀t)}` is about the COMPLEX characteristic function, and its
reflected bound `|⟨e^{i(t,φ)}⟩|² ≤ ⟨e^{i(t,φ−Θφ)}⟩` uses the CONJUGATE, producing the DIFFERENCE `φ−Θφ`
(the derivative) whose symbol `|1−e^{ik·δ}|² = 2(1−cos k·δ)` is exactly the kinetic term. So the SHARP
complex Hermitian Cauchy–Schwarz `normSq(B x y) ≤ (B x x).re·(B y y).re` IS the key seed, and its
formalisation (phase-minimization) is the concrete next sub-rung that has resisted ~8 attempts.



The lattice YM two-point function is REAL (the Wilson kernel `exp(2β·Re Tr(U†V))` is real), so the
mass-gap bound `S(k) ≤ 1/(2J(k)+m²)` needs only the REAL reflected Cauchy–Schwarz (`posdef_cauchy_schwarz`
+ `cauchy_schwarz_psd_form`, both landed) — NOT the sharp complex Hermitian Cauchy–Schwarz. The earlier
"complex Cauchy–Schwarz seed" was a wrong turn; the complex version is for complex/quantum fields, which
do not occur here. The remaining hard step is the chessboard/reflection-plane iteration applied to the
REAL two-point function.

## The route (Falk–Bruch / FSS 1976) — the CLASSICAL single step

NOTE (self-correction): the Duhamel two-point function is a QUANTUM-spin-system object and does NOT apply
here. Lattice gauge theory (the Wilson action) is a CLASSICAL reflection-positive measure, so the FSS
infrared bound is the single **Gaussian-domination** step: reflection positivity ⟹
`⟨e^{i(t,φ)}⟩ ≤ e^{−½(t, C₀ t)}` with `C₀ = (L+m²·id)⁻¹`, then differentiate twice to get
`S(k) ≤ 1/(2J(k)+m²)`. The classical reference is Biskup's Prague notes / FSS 1976 (not the quantum
Björnberg–Ueltschi Duhamel transfer). Its first move — the reflected Cauchy–Schwarz — is LANDED
(`posdef_cauchy_schwarz`, `cauchy_schwarz_psd_form`).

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
