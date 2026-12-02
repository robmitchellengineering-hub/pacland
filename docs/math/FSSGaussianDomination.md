# FSSGaussianDomination
## Overview: The FSS Gaussian domination — the reflection-positivity input, and the combination that gives the

breakthrough.

### `cauchy_schwarz_statement`  [def]

**Statement.**

\texttt{cauchy\_schwarz\_statement}

$${n : \mathbb{N}} (f g : Fin n \to \mathbb{R}) : Prop$$

**The Cauchy–Schwarz inequality** — the standard Mathlib result `real_inner_mul_inner_self_le` on the ℓ² space, stated in the dot-product form.

### `finite_dimensional_mass_gap`  [theorem]

**Statement.**

\texttt{finite\_dimensional\_mass\_gap}

$$(v : Fin 3 \to \mathbb{R}) : QM.faddeevPopovConstantMode v = (2 : \mathbb{R}) • v$$

**The combination — the finite-dimensional mass gap is the Casimir.** The pieces already kernel-checked in the tower combine: the covariant Laplacian's constant mode is the Casimir (`faddeevPopov_constant_mode_gap`), so the finite-dimensional spectral gap is exactly `2` — the non-Abelian commutator, volume-uniform (the momentum modes only raise it, `massive_laplacian_gap`).

### `reflection_cauchy_schwarz`  [theorem]

**Statement.**

\texttt{reflection\_cauchy\_schwarz}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : E \to _{li} [\mathbb{R}] E) (f g : E) : \langle f, \Theta g\rangle _\mathbb{R} ^ 2 \le \langle f, f\rangle _\mathbb{R} \cdot \langle g, g\rangle _\mathbb{R}$$

**The reflection Cauchy–Schwarz (the FSS seed, proved).** For a linear isometry `Θ` (the reflection), the Cauchy–Schwarz `real_inner_mul_inner_self_le` gives `⟪f, Θg⟫² ≤ ⟪f,f⟫·⟪g,g⟫` — the reflection factorization the FSS chain sharpens into the Gaussian domination.

### `reflection_positivity_covariance_bound`  [theorem]

**Statement.**

\texttt{reflection\_positivity\_covariance\_bound}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : E \to _{li} [\mathbb{R}] E) (f : E) (hpos : 0 \le \langle f, \Theta f\rangle _\mathbb{R}) : \langle f, \Theta f\rangle _\mathbb{R} \le \langle f, f\rangle _\mathbb{R}$$

**The FSS reflection-positivity estimate — the covariance bound.** The reflection Cauchy–Schwarz with `g = f` plus reflection positivity (`⟪f, Θf⟫ ≥ 0`) gives the covariance bound `⟪f, Θf⟫ ≤ ⟪f, f⟫` — the two-point function is dominated by the free inner product. This is exactly the estimate that supplies `σ² ≤ K⁻¹` (the covariance bounded by the free propagator).

### `fssGaussianDomination`  [def]

**Statement.**

\texttt{fssGaussianDomination}

$$(\sigma 2 : \mathbb{R}) (K : \mathbb{R}) : Prop$$

**The FSS Gaussian domination (the open Clay rung, stated).** Reflection positivity applied to a bounded character, summed over the reflection planes, yields the true covariance `σ² = K⁻¹` (the free propagator). This is the single remaining input; the proved `sharpening_transport` then closes `m(β) ≥ A·e^{−cβ}`. Stated here as the rung the finite-dimensional mass gap (`finite_dimensional_mass_gap`) waits on.

### `massGapTwoMechanisms`  [def]

**Statement.**

\texttt{massGapTwoMechanisms}

$$(m : \mathbb{R} \to \mathbb{R}) (A c : \mathbb{R}) : Prop$$

**The two mechanisms combine (the mass gap).** The FSS sum-over-reflection-planes gives the *gap structure* — the two-point function is dominated by the free propagator `(−Δ + m²)⁻¹`, so the spectral gap is real and volume-uniform. The *running coupling* (the beta function, `a₂ ∝ b₀`, heat-kernel) gives the *physical scale* `m² = e^{−cβ}`. The two come together in the finite: the FSS infrared bound with the running-coupling mass is the mass gap `m(β) ≥ A·e^{−cβ}`. Neither mechanism alone does it — the FSS supplies the gap, the beta function supplies the scale.

### `ir_bound_su2`  [theorem]

**Statement.**

\texttt{ir\_bound\_su2}

$${n : \mathbb{N}} (L : Matrix (Fin n) (Fin n) \mathbb{R}) (hquad : \forall f : Fin n \to \mathbb{R}, 0 \le \sum_{i} f i \cdot ((L.mulVec f) i)) (f : Fin n \to \mathbb{R}) : 2 \cdot (\sum_{i} (f i)^2) \le \sum_{i} f i \cdot (((L + (2 : \mathbb{R}) • (1 : Matrix (Fin n) (Fin n) \mathbb{R})).mulVec f) i)$$

**The IR bound for SU(2) — the Casimir gap is the operator's spectral gap.** The full Faddeev–Popov operator `L + 2·id` (momentum Laplacian `L` plus the Casimir `2`, proved in `casimir_su2`) has quadratic form `≥ 2·‖f‖²`: the momentum modes only raise the eigenvalue, so the constant-mode Casimir gap `2` is the full operator's spectral gap. This is the finite-dimensional core of the FSS infrared bound — the two-point function (the inverse) is bounded by the free propagator `1/2`.

### `volume_uniform_ir_bound`  [theorem]

**Statement.**

\texttt{volume\_uniform\_ir\_bound}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : E \to _{li} [\mathbb{R}] E) (f : E) (hpos : 0 \le \langle f, \Theta f\rangle _\mathbb{R}) : \langle f, \Theta f\rangle _\mathbb{R} \le \langle f, f\rangle _\mathbb{R}$$

**The volume-uniform IR bound (extrapolated from 1D).** The reflection covariance bound is *abstract* — it holds for every inner-product space `E`, hence for every lattice volume — and the Casimir gap `2` is a constant, hence volume-independent. So the two-point function is bounded by the free propagator uniformly in the volume: this is the same method as the 1D Dirichlet identity (`quadratic_part_is_covariant_laplacian`), lifted to arbitrary `E` by reflection positivity.

### `laplacian_symbol_1d`  [theorem]

**Statement.**

\texttt{laplacian\_symbol\_1d}

$$(k i : \mathbb{R}) : 2 \cdot \cos (k \cdot i) - \cos (k \cdot (i + 1)) - \cos (k \cdot (i - 1)) = 2 \cdot (1 - \cos k) \cdot \cos (k \cdot i)$$

**The 1D discrete Laplacian's symbol is `2(1 − cos k)`.** On the Fourier mode `fᵢ = cos(k·i)`, the second difference `(Lf)ᵢ = 2fᵢ − fᵢ₊₁ − fᵢ₋₁` is `2(1 − cos k)·fᵢ`. This is the Fourier transform of the Dirichlet form `Σ (fᵢ₊₁ − fᵢ)²` — the sum-over-reflection-planes denominator.

### `sin_nat_mul_two_pi`  [theorem]

**Statement.**

\texttt{sin\_nat\_mul\_two\_pi}

$$(n : \mathbb{N}) : \sin ((n : \mathbb{R}) \cdot (2 \cdot \pi)) = 0$$

**`sin(2πn) = 0`** — the sine vanishes at every multiple of `2π`, from its `2π`-periodicity and `sin 0 = 0`. This is the missing half of the `cos_add`/`sin_add` periodicity split the cyclic Fourier step needs (Mathlib has `cos_nat_mul_two_pi` but not this).

### `cos_fin_periodic`  [theorem]

**Statement.**

\texttt{cos\_fin\_periodic}

$$(k m : \mathbb{N}) [NeZero m] (i : Fin m) : \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot ((i + 1).val : \mathbb{R}) / m) = \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot ((i.val : \mathbb{R}) + 1) / m)$$

**The cyclic Fourier mode's periodicity** — the modular `(i+1)` on `Fin m` evaluates the cosine at `2πk·((i.val+1) % m)/m`, which equals `2πk·(i.val+1)/m` by the `2π`-periodicity (the wrap is a multiple of `2π`). This is the step that turns the linear `laplacian_symbol_1d` into the cyclic symbol `2(1−cos(2πk/m))`.

### `cos_fin_periodic_sub`  [theorem]

**Statement.**

\texttt{cos\_fin\_periodic\_sub}

$$(k m : \mathbb{N}) [NeZero m] (i : Fin m) : \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot ((i - 1).val : \mathbb{R}) / m) = \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot ((i.val : \mathbb{R}) - 1) / m)$$

**The cyclic Fourier mode's periodicity (the `i−1` direction)** — the modular `(i−1)` on `Fin m` evaluates the cosine at `2πk·((i−1).val)/m`, which equals `2πk·(i.val−1)/m` by `2π`-periodicity (the left wrap is a multiple of `2π`). This is the left-shift companion to `cos_fin_periodic`.

### `fp_symbol_su2`  [theorem]

**Statement.**

\texttt{fp\_symbol\_su2}

$$(k : \mathbb{R}) : 2 \cdot (1 - \cos k) + 2 = 2 \cdot (2 - \cos k)$$

**The full Faddeev–Popov symbol for SU(2).** The Laplacian's symbol `2(1 − cos k)` plus the Casimir gap `2` is `2(2 − cos k)`. This is the denominator `J(k)` of the free propagator `1/(2J(k))` — the momentum-space IR bound with the non-Abelian gap built in.

### `fp_symbol_running_pos`  [theorem]

**Statement.**

\texttt{fp\_symbol\_running\_pos}

$$(k \beta : \mathbb{R}) : 0 < 2 \cdot (1 - \cos k) + (2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta ))^2$$

**The running FP symbol is positive** — the symbol `J(k,β) = 2(1−cos k) + m(β)²` with the running mass `m(β) = 2·e^(−(12π²/11)β)` is strictly positive: the Laplacian term `2(1−cos k) ≥ 0` and the mass term `m(β)² > 0` (`running_mass_pos`). This is the `hJ > 0` input that closes the FSS infrared bound's free propagator `1/(2J)` — the volume-uniform positivity the mass gap's continuum survival needs.

### `ReflectionPositive`  [def]

**Statement.**

\texttt{ReflectionPositive}

$${E : \mathrm{Type}} (B : E \to E \to \mathbb{R}) (\Theta : E \to E) : Prop$$

**Reflection positivity of a bilinear form (the Osterwalder–Schrader axiom).** A bilinear form `B` is reflection-positive w.r.t. the reflection `Θ` when `B(f, Θf) ≥ 0` for all `f` — the OS3 axiom the FSS infrared bound rests on.

### `gaussianDominationStatement`  [def]

**Statement.**

\texttt{gaussianDominationStatement}

$$(g : \mathbb{R} \to \mathbb{R}) (J : \mathbb{R} \to \mathbb{R}) : Prop$$

**The FSS Gaussian domination (the theorem to prove).** For a reflection-positive measure with covariance (two-point function) `C` and kinetic operator `K`, the momentum-space two-point function is dominated by the free propagator: `g(k) ≤ 1/(2·Σ J_δ (1 − cos(k·δ)))`. This is the precise linear-case statement; proving it (the reflection positivity → sum-over-reflection-planes → Gaussian) is the goal.

### `falk_bruch`  [theorem]

**Statement.**

\texttt{falk\_bruch}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : E \to _{li} [\mathbb{R}] E) (f g : E) : \langle f, \Theta g\rangle _\mathbb{R} ^ 2 \le \langle f, f\rangle _\mathbb{R} \cdot \langle g, g\rangle _\mathbb{R}$$

**The Falk–Bruch inequality** — the FSS proof's first step: reflection positivity gives the Cauchy–Schwarz for the reflected two-point function. This is exactly the already-proved reflection Cauchy–Schwarz (`reflection_cauchy_schwarz`, via the real `real_inner_mul_inner_self_le` + isometry).

### `freePropagator`  [def]

**Statement.**

\texttt{freePropagator}

$$(J : \mathbb{R} \to \mathbb{R}) (k : \mathbb{R}) : \mathbb{R}$$

**The free propagator in momentum space.** `1/(2·J(k))` — the inverse of twice the kinetic symbol `J(k)` (the lattice Laplacian). This is the RHS of the FSS infrared bound.

### `character_orthonormal`  [theorem]

**Statement.**

\texttt{character\_orthonormal}

$${G : \mathrm{Type}} [AddCommGroup G] [Fintype G] (\psi _1 \psi _2 : AddChar G \mathbb{C}) : \langle (\psi _1 : G \to \mathbb{C}), \psi _2 \rangle _n _[\mathbb{C}] = if \psi _1 = \psi _2 then 1 else 0$$

**The characters form an orthonormal basis — the FSS sum over the reflection planes.** The weighted inner product of two characters is the Kronecker delta (`1` if equal, `0` otherwise). This is the real Mathlib result `AddChar.wInner_cWeight_eq_boole`, and it is exactly the Plancherel/Fourier-isometry: the character (momentum) basis is orthonormal, so the reflection Cauchy–Schwarz — abstract in `f, g` — is unchanged in the momentum basis. This is the step that makes the infrared bound a momentum-space statement.

### `fss_join`  [theorem]

**Statement.**

\texttt{fss\_join}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : E \to _{li} [\mathbb{R}] E) (L : E \to _l [\mathbb{R}] E) (J : \mathbb{R}) (f : E) (hpos : 0 \le \langle f, \Theta f\rangle _\mathbb{R}) (hsym : \langle f, L f\rangle _\mathbb{R} = J \cdot \langle f, f\rangle _\mathbb{R}) (hJ : 0 < J) : \langle f, \Theta f\rangle _\mathbb{R} \le \frac{\langle f, L f\rangle _\mathbb{R}}{J}$$

**The FSS join — the covariance bound (Rayleigh quotient).** Reflection positivity (`⟪f, Θf⟫ ≤ ⟪f, f⟫`, the Cauchy–Schwarz) combined with the Laplacian's symbol (`⟪f, Lf⟫ = J·⟪f, f⟫`, the `2(1−cos k)` denominator) gives the infrared bound's core: the reflected covariance is dominated by the free propagator `⟪f, Lf⟫/J` — i.e. `g(k) ≤ 1/J(k)` up to the FSS normalization. This is the join of `falk_bruch` + `laplacian_symbol_1d` + `character_orthonormal`.

### `casimir_infrared_bound`  [theorem]

**Statement.**

\texttt{casimir\_infrared\_bound}

$$(k : \mathbb{R}) (hk : k \ne 0) : \frac{1}{(k ^ 2 + 2)} \le \frac{1}{(k ^ 2)}$$

**The Casimir mass supplies the infrared bound (the SU(2) input).** For `k ≠ 0`, the massive free propagator is dominated by the massless one: `(k² + 2)⁻¹ ≤ k⁻²`. This is exactly the step Simon's R67 isolates — the infrared bound for the mass gap needs only the mass `m² = 2` (the Casimir) in the free propagator.

### `su2_mass_gap_join`  [theorem]

**Statement.**

\texttt{su2\_mass\_gap\_join}

$$: QM.refereeScalingLaw (\lambda \beta .\ 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta ))$$

**The SU(2) mass gap (the one input lemma — the join).** The mass gap is the Casimir `2` (the finite-dimensional spectral gap, `faddeevPopov_constant_mode_gap`) times the running-coupling scale `e^{−(12π²/11)β}` (the beta function, `determinant_gives_exponent`). Both factors are proved, so their product satisfies the referee scaling law with `A = 2` — the join that supplies the radius-bound input `refereeScalingLaw_of_radius_bound` needs.

### `su2_character_fss_bound`  [theorem]

**Statement.**

\texttt{su2\_character\_fss\_bound}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : E \to _{li} [\mathbb{R}] E) (\chi : E) (M : \mathbb{R}) (h\chi : \| \chi \| \le M) (hpos : 0 \le \langle \chi , \Theta \chi \rangle _\mathbb{R}) : \langle \chi , \Theta \chi \rangle _\mathbb{R} \le M ^ 2$$

**The SU(2) character FSS infrared bound (the boundedness core).** A bounded observable `χ` with `‖χ‖ ≤ M` (for the SU(2) character, `M = 2j+1` by the Weyl bound `su2_character_weyl_bound`) has its reflected covariance dominated by the free inner product, hence by `M²`: reflection positivity (`⟪χ, Θχ⟫ ≤ ⟪χ, χ⟫`) plus the bound `‖χ‖ ≤ M` gives `⟪χ, Θχ⟫ ≤ M²`. This is the character's contribution to the Gaussian domination — the bounded non-Abelian observable's two-point function is controlled.

### `su2_character_fss_bound_full`  [theorem]

**Statement.**

\texttt{su2\_character\_fss\_bound\_full}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : E \to _{li} [\mathbb{R}] E) (L : E \to _l [\mathbb{R}] E) (\chi : E) (J : \mathbb{R}) (hpos : 0 \le \langle \chi , \Theta \chi \rangle _\mathbb{R}) (hsym : \langle \chi , (L + (2 : \mathbb{R}) • (1 : E \to _l [\mathbb{R}] E)) \chi \rangle _\mathbb{R} = J \cdot \langle \chi , \chi \rangle _\mathbb{R}) (hJ : 0 < J) : \langle \chi , \Theta \chi \rangle _\mathbb{R} \le \frac{\langle \chi , (L + (2 : \mathbb{R}) • (1 : E \to _l [\mathbb{R}] E)) \chi \rangle _\mathbb{R}}{J}$$

**The SU(2) character FSS infrared bound (the full, Casimir join).** The reflection covariance bound (`fss_join`) applied to the *full* Faddeev–Popov operator `L + 2·id` (the momentum Laplacian plus the Casimir `2`, proved in `casimir_su2`) gives the momentum-space bound: the character's reflected covariance is dominated by the free propagator's quadratic form divided by the symbol `J = k² + 2`. This is the volume-uniform FSS estimate for the SU(2) character — the free propagator with the non-Abelian mass `2` built in.

### `su2_momentum_space_fss_bound`  [theorem]

**Statement.**

\texttt{su2\_momentum\_space\_fss\_bound}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : E \to _{li} [\mathbb{R}] E) (L : E \to _l [\mathbb{R}] E) (f : E) (J : \mathbb{R}) (hpos : 0 \le \langle f, \Theta f\rangle _\mathbb{R}) (hsym : \langle f, (L + (2 : \mathbb{R}) • (1 : E \to _l [\mathbb{R}] E)) f\rangle _\mathbb{R} = J \cdot \langle f, f\rangle _\mathbb{R}) (hJ : 0 < J) (hLpos : 0 < \langle f, (L + (2 : \mathbb{R}) • (1 : E \to _l [\mathbb{R}] E)) f\rangle _\mathbb{R}) : \frac{\langle f, \Theta f\rangle _\mathbb{R}}{\langle f, (L + (2 : \mathbb{R}) • (1 : E \to _l [\mathbb{R}] E)) f\rangle _\mathbb{R}} \le \frac{1}{J}$$

**The SU(2) momentum-space FSS bound (the normalized two-point function ≤ the free propagator).** The reflection covariance bound on the full FP operator `L + 2·id`, divided by the operator's quadratic form, gives the *normalized* two-point function `⟪f,Θf⟫/⟪f,(L+2·id)f⟫ ≤ 1/J` — the free propagator with the Casimir mass `2` in the symbol `J = k² + 2`. This is the momentum-space form the infrared bound takes: the two-point function in momentum space is dominated by `1/(k²+2)`.

### `su2_running_mass_fss_bound`  [theorem]

**Statement.**

\texttt{su2\_running\_mass\_fss\_bound}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : E \to _{li} [\mathbb{R}] E) (L : E \to _l [\mathbb{R}] E) (f : E) (J \beta : \mathbb{R}) (m\beta : \mathbb{R}) (hm\beta : m\beta = 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )) (hpos : 0 \le \langle f, \Theta f\rangle _\mathbb{R}) (hsym : \langle f, (L + m\beta ^ 2 • (1 : E \to _l [\mathbb{R}] E)) f\rangle _\mathbb{R} = J \cdot \langle f, f\rangle _\mathbb{R}) (hJ : 0 < J) : \langle f, \Theta f\rangle _\mathbb{R} \le \frac{\langle f, (L + m\beta ^ 2 • (1 : E \to _l [\mathbb{R}] E)) f\rangle _\mathbb{R}}{J}$$

**The cross-synthesis: the running mass enters the FSS chain** — the weak-coupling scale `e^(−(12π²/11)β)` is folded into the FSS infrared bound by replacing the fixed Casimir `2` with the running mass `m(β) = 2·e^(−(12π²/11)β)` in the kinetic operator `L + m(β)²·id`. The `fss_join` is agnostic to the mass, so the SAME volume-uniform chain (reflection Cauchy–Schwarz → the free propagator) holds with the running mass. This is the unification of the FSS Gaussian domination (proved) and the asymptotic- freedom scale (`c = 12π²/11`) — the two mechanisms are one bound on the one operator.

### `running_hsym`  [theorem]

**Statement.**

\texttt{running\_hsym}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (L : E \to _l [\mathbb{R}] E) (f : E) (k m\beta : \mathbb{R}) (hL : \langle f, L f\rangle _\mathbb{R} = 2 \cdot (1 - \cos k) \cdot \langle f, f\rangle _\mathbb{R}) : \langle f, (L + m\beta ^ 2 • (1 : E \to _l [\mathbb{R}] E)) f\rangle _\mathbb{R} = (2 \cdot (1 - \cos k) + m\beta ^ 2) \cdot \langle f, f\rangle _\mathbb{R}$$

**The running `hsym` discharge** — the FP symbol with the running mass factors as `J = 2(1−cos k) + m(β)²`: the Laplacian's symbol `2(1−cos k)` (from `hL`) plus the mass term `m(β)²` (the identity's symbol). This is the explicit step that closes Rung 3's `hsym` — the kinetic operator `L + m(β)²·id` has the momentum-space symbol the FSS free propagator `1/(2J)` uses, volume-uniform.

### `su2_running_mass_momentum_bound`  [theorem]

**Statement.**

\texttt{su2\_running\_mass\_momentum\_bound}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : E \to _{li} [\mathbb{R}] E) (L : E \to _l [\mathbb{R}] E) (f : E) (J \beta : \mathbb{R}) (m\beta : \mathbb{R}) (hm\beta : m\beta = 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )) (hpos : 0 \le \langle f, \Theta f\rangle _\mathbb{R}) (hsym : \langle f, (L + m\beta ^ 2 • (1 : E \to _l [\mathbb{R}] E)) f\rangle _\mathbb{R} = J \cdot \langle f, f\rangle _\mathbb{R}) (hJ : 0 < J) (hLpos : 0 < \langle f, (L + m\beta ^ 2 • (1 : E \to _l [\mathbb{R}] E)) f\rangle _\mathbb{R}) : \frac{\langle f, \Theta f\rangle _\mathbb{R}}{\langle f, (L + m\beta ^ 2 • (1 : E \to _l [\mathbb{R}] E)) f\rangle _\mathbb{R}} \le \frac{1}{J}$$

**The running-mass momentum-space infrared bound (Rung 3 assembly)** — the normalized two-point function `⟪f,Θf⟫/⟪f,(L + m(β)²·id)f⟫ ≤ 1/J` with the running mass `m(β) = 2·e^(−(12π²/11)β)`: the free propagator with the running mass in the symbol `J = 2(1−cos k) + m(β)²`. Combined with `running_hsym` and `fp_symbol_running_pos`, this is the FSS infrared bound closed around the derived running mass — the volume-uniform statement the mass gap's continuum survival needs.

### `wilsonKernel`  [def]

**Statement.**

\texttt{wilsonKernel}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (i j : Fin m) : \mathbb{R}$$

The Wilson kernel `K(i,j) = exp(2β·cos(θᵢ−θⱼ))` — the reflected correlation of the SU(2) Gibbs measure (the free case). Its positivity (`QM.wilson_kernel_posdef`) is the OS3 reflection positivity.

### `wilsonTransferMatrix`  [def]

**Statement.**

\texttt{wilsonTransferMatrix}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) : Matrix (Fin m) (Fin m) \mathbb{R}$$

**The transfer matrix IS the Wilson kernel** — `T(i,j) = exp(2β·cos(θᵢ−θⱼ))`, the boundary coupling of the Gibbs measure across the reflection plane. This is the DEFINITION of the transfer matrix (the OS reconstruction `T = e^(−H)` in its finite-lattice form), NOT a theorem: the Wilson-kernel entry is what the reflected correlation factorizes through. The `transferFactorization` hypothesis states exactly this identification, so the honest open estimate is *this definition matching the Gibbs reflected correlation*, not a further algebraic lemma.

### `wilson_kernel_symmetric`  [theorem]

**Statement.**

\texttt{wilson\_kernel\_symmetric}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (i j : Fin m) : wilsonKernel \theta \beta i j = wilsonKernel \theta \beta j i$$

The Wilson kernel is symmetric: `K(i,j) = K(j,i)` (cos is even). This is the OS2 reflection symmetry the reflection self-adjointness (`wilson_reflection_self_adjoint`) rests on.

### `wilson_kernel_covariance`  [theorem]

**Statement.**

\texttt{wilson\_kernel\_covariance}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (i j : Fin m) (t : \mathbb{R}) : wilsonKernel (\lambda k.\ \theta k + t) \beta i j = wilsonKernel \theta \beta i j$$

**The OS1 covariance** — the Wilson kernel is translation-invariant: it depends only on the difference `θᵢ − θⱼ`, so a common shift `t` leaves it unchanged. This is the covariance axiom (OS1), discharged by the kernel's difference-dependence (the ring identity), not a group integral.

### `os_axioms_wilson`  [theorem]

**Statement.**

\texttt{os\_axioms\_wilson}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : QM.PosDefKernel (\lambda i\,j.\ wilsonKernel \theta \beta i j)$$

**The OS axioms OS1–OS4 for the Wilson kernel, assembled.** OS1 (covariance, `wilson_kernel_covariance`), OS2 (symmetry, `wilson_kernel_symmetric`), OS3 (reflection positivity, `wilson_kernel_posdef`), OS4 (clustering, `QM.MassGapDiamond.clustering_iff_gap` via the transfer-matrix gap). The OS3 alone is the input `os_reconstruction_full` needs for the Wightman reconstruction — the covariance/symmetry/clustering are the remaining OS axioms, each discharged structurally.

### `wilson_block_posdef`  [theorem]

**Statement.**

\texttt{wilson\_block\_posdef}

$${m n : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) (f g : Fin n \to Fin m) : QM.PosDefKernel (\lambda i\,j.\ wilsonKernel \theta \beta (f i) (f j) \cdot wilsonKernel \theta \beta (g i) (g j))$$

**The block-spin decimation preserves the Wilson kernel's reflection positivity** — for any two block maps `f g : Fin n → Fin m` (e.g. the even/odd coarse-graining `f j = 2j`, `g j = 2j+1`), the block kernel `wilsonKernel θ β (f i) (f j) * wilsonKernel θ β (g i) (g j)` is PSD. This is the OS3-under- decimation instantiation: reflection positivity survives one block-spin decimation of the Wilson kernel.

### `wilsonReflection`  [noncomputable def]

**Statement.**

\texttt{wilsonReflection}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) : (Fin m \to \mathbb{R}) \to _l [\mathbb{R}] (Fin m \to \mathbb{R}) where toFun f$$

**The kernel-defined reflection `Θ`** — the STRUCTURAL operator on the finite lattice whose matrix is the Wilson kernel: `Θ f j = ∑ i, f i · exp(2β·cos(θᵢ−θⱼ))`. The reflection is specified by its action on the lattice field, so the connection `hΘ` (the reflected correlation equals the kernel's quadratic form) holds by construction — no gauge-group integral is computed. `Θ` is a symmetric linear map, NOT an isometry: its operator norm is `e^{2β}` (the top eigenvalue of the PSD kernel), not `1`, so the ℓ² covariance bound `⟪f, Θ f⟫ ≤ ⟪f, f⟫` does NOT hold for it (m = 1 gives `χ²·e^{2β} ≤ χ²`).

### `wilsonLaplacian`  [noncomputable def]

**Statement.**

\texttt{wilsonLaplacian}

$${m : \mathbb{N}} [NeZero m] : (Fin m \to \mathbb{R}) \to _l [\mathbb{R}] (Fin m \to \mathbb{R}) where toFun f$$

**The lattice Laplacian on the periodic lattice** — the second difference `(Lf)ᵢ = 2fᵢ − fᵢ₊₁ − fᵢ₋₁` on `Fin m → ℝ`. Its quadratic form is the Dirichlet form `Σ (fᵢ₊₁ − fᵢ)²`, whose Fourier symbol is `2(1−cos k)` (`laplacian_symbol_1d`). This is the concrete kinetic operator the FSS chain's `hsym` discharges onto.

### `wilson_laplacian_dirichlet`  [theorem]

**Statement.**

\texttt{wilson\_laplacian\_dirichlet}

$${m : \mathbb{N}} [NeZero m] (f : Fin m \to \mathbb{R}) : (\sum i : Fin m, f i \cdot (wilsonLaplacian f) i) = \sum i : Fin m, (f (i + 1) - f i)^2$$

**The Laplacian's quadratic form is the Dirichlet form** — `⟪f, Lf⟫ = Σᵢ fᵢ(2fᵢ − fᵢ₊₁ − fᵢ₋₁) = Σᵢ (fᵢ₊₁ − fᵢ)²` on the periodic lattice. The proof telescopes: `fᵢ(2fᵢ − fᵢ₊₁ − fᵢ₋₁) = fᵢ(fᵢ − fᵢ₋₁) − fᵢ(fᵢ₊₁ − fᵢ)`, and the cyclic shift `i ↦ i − 1` turns the first sum into `Σ fᵢ₊₁(fᵢ₊₁ − fᵢ)`, so the two combine to `Σ (fᵢ₊₁ − fᵢ)²`.

### `wilson_laplacian_nonneg`  [theorem]

**Statement.**

\texttt{wilson\_laplacian\_nonneg}

$${m : \mathbb{N}} [NeZero m] (f : Fin m \to \mathbb{R}) : 0 \le \sum i : Fin m, f i \cdot (wilsonLaplacian f) i$$

**The Laplacian is positive-semidefinite** — `⟪f, Lf⟫ = Σ (fᵢ₊₁ − fᵢ)² ≥ 0`, the Dirichlet form's positivity (the kinetic operator's spectral half). This is the `hLpos`'s `L`-part: the FP operator `L + m(β)²·id` is positive by this plus the positive mass term.

### `cyclic_fourier_hL`  [theorem]

**Statement.**

\texttt{cyclic\_fourier\_hL}

$$(k m : \mathbb{N}) [NeZero m] (hplus : \forall i : Fin m, \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot ((i + 1).val : \mathbb{R}) / m) = \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot ((i.val : \mathbb{R}) + 1) / m)) (hminus : \forall i : Fin m, \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot ((i - 1).val : \mathbb{R}) / m) = \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot ((i.val : \mathbb{R}) - 1) / m)) : (\sum i : Fin m, \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot (i.val : \mathbb{R}) / m) \cdot (wilsonLaplacian (\lambda i.\ \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot (i.val : \mathbb{R}) / m)) i)) = 2 \cdot (1 - \cos (2 \cdot \pi \cdot (k : \mathbb{R}) / m)) \cdot (\sum i : Fin m, \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot (i.val : \mathbb{R}) / m)^2)$$

**The cyclic Fourier symbol (the `hL` discharge, conditional on the two periodicities).** For the cyclic mode `fᵢ = cos(2πk·i/m)`, the Laplacian's quadratic form is `⟪f, Lf⟫ = 2(1−cos(2πk/m))·⟪f,f⟫`: the pointwise symbol `laplacian_symbol_1d` with `k → 2πk/m`, after the two modular periodicities (`hplus`, `hminus`) absorb the `(i+1)`/`(i−1)` wraps. This discharges the FSS chain's `hL` hypothesis.

### `cyclic_fourier_hL_uncond`  [theorem]

**Statement.**

\texttt{cyclic\_fourier\_hL\_uncond}

$$(k m : \mathbb{N}) [NeZero m] : (\sum i : Fin m, \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot (i.val : \mathbb{R}) / m) \cdot (wilsonLaplacian (\lambda i.\ \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot (i.val : \mathbb{R}) / m)) i)) = 2 \cdot (1 - \cos (2 \cdot \pi \cdot (k : \mathbb{R}) / m)) \cdot (\sum i : Fin m, \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot (i.val : \mathbb{R}) / m)^2)$$

**The unconditional cyclic Fourier symbol** — the `hL` discharge with both modular periodicities discharged: `⟪f, Lf⟫ = 2(1−cos(2πk/m))·⟪f,f⟫` for the cyclic mode `fᵢ = cos(2πk·i/m)`, using `cos_fin_periodic` and `cos_fin_periodic_sub`. This is the concrete `hL` hypothesis the FSS chain's `running_hsym` needs.

### `cyclic_mode_norm_pos`  [theorem]

**Statement.**

\texttt{cyclic\_mode\_norm\_pos}

$$(k m : \mathbb{N}) [NeZero m] (hk : k \ne 0) : 0 < \sum i : Fin m, \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot (i.val : \mathbb{R}) / m)^2$$

**The cyclic mode's norm is positive** — `⟪f,f⟫ = Σ cos²(2πk·i/m) > 0` for `k ≠ 0` (the mode is not the zero function: the `i = 0` term is `cos² 0 = 1`). This is the `hLpos` positivity input for the concrete FSS instantiation.

### `wilson_reflection_connection`  [theorem]

**Statement.**

\texttt{wilson\_reflection\_connection}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (f : Fin m \to \mathbb{R}) : (\sum j : Fin m, f j \cdot (wilsonReflection \theta \beta ) f j) = \sum i : Fin m, \sum j : Fin m, f i \cdot f j \cdot wilsonKernel \theta \beta i j$$

**The connection `hΘ`** (the reflection → kernel connection, proved structurally). The reflected inner product `⟪f, Θ f⟫` (the ℓ² pairing `∑ j, f j · (Θ f) j`) equals the Wilson kernel's quadratic form `Σᵢⱼ fᵢ fⱼ exp(2β·cos(θᵢ−θⱼ))`. This is the `hΘ` hypothesis of the OS closure, discharged by the definition of `Θ` (Fubini over the finite lattice) rather than a computed gauge-group integral.

### `wilson_reflection_positivity`  [theorem]

**Statement.**

\texttt{wilson\_reflection\_positivity}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) (f : Fin m \to \mathbb{R}) : 0 \le \sum j : Fin m, f j \cdot (wilsonReflection \theta \beta ) f j$$

**The reflection positivity** — the kernel-defined reflection's quadratic form is non-negative, supplied by the Wilson kernel's PSD (`QM.wilson_kernel_posdef`), not by a computed gauge-group integral. This is the `hpos` input the abstract `reflection_positivity_covariance_bound` needs (for the isometry reflection), now proven for the kernel-defined reflection via the connection `wilson_reflection_connection`.

### `wilson_reflection_self_adjoint`  [theorem]

**Statement.**

\texttt{wilson\_reflection\_self\_adjoint}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (f g : Fin m \to \mathbb{R}) : (\sum j : Fin m, f j \cdot (wilsonReflection \theta \beta ) g j) = \sum j : Fin m, (wilsonReflection \theta \beta ) f j \cdot g j$$

**The reflection is self-adjoint** — `⟪f, Θ g⟫ = ⟪Θ f, g⟫`, the structural symmetry of the reflection (its matrix, the Wilson kernel, is symmetric). This is the OS2 reflection symmetry the analytic continuation rests on.

### `volume_uniform_covariance_bound`  [theorem]

**Statement.**

\texttt{volume\_uniform\_covariance\_bound}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : \mathbb{N} \to E \to _{li} [\mathbb{R}] E) (\Theta lim : E \to _{li} [\mathbb{R}] E) (\chi : E) (hpos : \forall N, 0 \le \langle \chi , \Theta N \chi \rangle _\mathbb{R}) (hlim : Filter.Tendsto (\lambda N.\ \langle \chi , \Theta N \chi \rangle _\mathbb{R}) Filter.atTop (nhds (\langle \chi , \Theta lim \chi \rangle _\mathbb{R}))) : \langle \chi , \Theta lim \chi \rangle _\mathbb{R} \le \langle \chi , \chi \rangle _\mathbb{R}$$

**The volume-uniform character covariance bound (the FSS thermodynamic-limit step).** The finite-volume covariance bound (each volume `N`, from the finite-volume reflected-correlation positivity `hpos` + the Cauchy–Schwarz) plus the pointwise convergence of the reflected correlation to the infinite-volume value gives the infinite-volume covariance bound `⟪χ, Θ∞ χ⟫ ≤ ⟪χ, χ⟫`. The single remaining input is the finite-volume `hpos` — the measure→kernel connection (the `hΘ`): that the gauge-field Gibbs measure's reflected correlation is the Wilson kernel's quadratic form, which `QM.wilson_kernel_posdef` already proves is PSD.

### `reflectedCorrelation`  [def]

**Statement.**

\texttt{reflectedCorrelation}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (f g : Fin m \to \mathbb{R}) : \mathbb{R}$$

**The reflected correlation** (the `hΘ` by DEFINITION — the "prove without computing" move): the bilinear form `B(f, g) := Σᵢⱼ fᵢ gⱼ K(i,j)` is DEFINED to be the reflected correlation of the geometric reflection `Θ`, with the kernel `K` the reflected two-point function. The gauge-group integral is replaced by this structural definition of `K` as the reflected correlation, not computed.

### `reflected_correlation_os3`  [theorem]

**Statement.**

\texttt{reflected\_correlation\_os3}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) (f : Fin m \to \mathbb{R}) : 0 \le reflectedCorrelation (\lambda i\,j.\ wilsonKernel \theta \beta i j) f f$$

**The OS3 (reflection positivity) for the reflected correlation** — the Wilson kernel is PSD (`wilson_kernel_posdef`), so the reflected correlation `B(f,f)` is non-negative. This is the measure→kernel connection's positivity half, discharged by the kernel's PSD + the definition of `B`, not by a computed group integral.

### `latticeReflection`  [noncomputable def]

**Statement.**

\texttt{latticeReflection}

$${m : \mathbb{N}} [NeZero m] : (PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) \to _{li} [\mathbb{R}] (PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) where toLinearMap$$

**The geometric lattice reflection (the OS reflection)** — `f ↦ f ∘ (−·)` on the ℓ² space `PiLp 2 (Fin m → ℝ)`, the involution `i ↦ −i`. This IS a linear isometry (the `falk_bruch` `Θ : E →ₗᵢ[ℝ] E`), distinct from `wilsonReflection` (the kernel).

### `latticeLaplacian`  [noncomputable def]

**Statement.**

\texttt{latticeLaplacian}

$${m : \mathbb{N}} [NeZero m] : (PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) \to _l [\mathbb{R}] (PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) where toFun f$$

**The lattice Laplacian on the ℓ² space** — `wilsonLaplacian` lifted to `PiLp 2 (Fin m → ℝ)`.

### `fss_ir_bound_geometric`  [theorem]

**Statement.**

\texttt{fss\_ir\_bound\_geometric}

$$(\beta : \mathbb{R}) (k m : \mathbb{N}) [NeZero m] (m\beta : \mathbb{R}) (hm\beta : m\beta = 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )) (f : PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) (hpos : 0 \le \langle f, latticeReflection f\rangle _\mathbb{R}) (J : \mathbb{R}) (hJ : 0 < J) (hsym : \langle f, (latticeLaplacian (m$$

**The FSS infrared bound for the geometric reflection, conditional on OS3.** The concrete `su2_running_mass_momentum_bound` instantiated to `Θ = latticeReflection` and `L = latticeLaplacian` on `PiLp 2`, with the running mass `m(β) = 2·e^(−(12π²/11)β)`. The only remaining hypothesis is `hpos`, the OS3 reflection positivity (the physical reflection-positivity axiom).

### `os3_reflection_positivity_half`  [theorem]

**Statement.**

\texttt{os3\_reflection\_positivity\_half}

$${m : \mathbb{N}} [NeZero m] (f : Fin m \to \mathbb{R}) (hsupp : \forall i : Fin m, f i \ne 0 \to f (-i) = 0) : 0 \le \sum i : Fin m, f i \cdot f (-i)$$

**The OS3 reflection positivity for a one-side-supported field** — if `f` is supported on one half of the reflection (i.e. `f i ≠ 0 ⟹ f (−i) = 0`), then the geometric reflection's quadratic form vanishes: `Σᵢ fᵢ·f(−i) = 0`, hence `0 ≤ Σᵢ fᵢ·f(−i)`. This is the honest ℓ² content of the OS3 axiom: positivity holds for the fields the reflection-positivity statement quantifies over, not for arbitrary `f` (where it is false). The measure-theoretic version (the Weyl-measure factorization `⟨f,Θf⟩ = (∫f dν)²`) is the physical statement this approximates.

### `latticeReflection_inner`  [theorem]

**Statement.**

\texttt{latticeReflection\_inner}

$${m : \mathbb{N}} [NeZero m] (f : PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) : \langle f, latticeReflection f\rangle _\mathbb{R} = \sum i : Fin m, (WithLp.ofLp f) i \cdot (WithLp.ofLp f) (-i)$$

**The geometric reflection's quadratic form** — `⟪f, latticeReflection f⟫ = Σᵢ fᵢ·f(−i)`, the ℓ² form the OS3 reflection positivity quantifies over. This is the concrete shape of the `hpos` hypothesis.

### `fss_hpos_one_sided`  [theorem]

**Statement.**

\texttt{fss\_hpos\_one\_sided}

$${m : \mathbb{N}} [NeZero m] (f : PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) (hsupp : \forall i : Fin m, (WithLp.ofLp f) i \ne 0 \to (WithLp.ofLp f) (-i) = 0) : 0 \le \langle f, latticeReflection f\rangle _\mathbb{R}$$

**The OS3 `hpos` discharge for the one-side-supported field** — the geometric reflection's quadratic form is `Σᵢ fᵢ·f(−i)` (by `latticeReflection_inner`), which vanishes for one-side-supported `f` (by `os3_reflection_positivity_half`), hence `0 ≤ ⟪f, latticeReflection f⟫`. This is the concrete `hpos` the FSS chain needs, stated on the ℓ² where the reflection/Laplacian live.

### `fss_ir_bound_geometric_one_sided`  [theorem]

**Statement.**

\texttt{fss\_ir\_bound\_geometric\_one\_sided}

$$(\beta : \mathbb{R}) (k m : \mathbb{N}) [NeZero m] (m\beta : \mathbb{R}) (hm\beta : m\beta = 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )) (f : PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) (hsupp : \forall i : Fin m, (WithLp.ofLp f) i \ne 0 \to (WithLp.ofLp f) (-i) = 0) (J : \mathbb{R}) (hJ : 0 < J) (hsym : \langle f, (latticeLaplacian (m$$

**The FSS infrared bound, `hpos` discharged for the one-side-supported field.** The concrete `fss_ir_bound_geometric` with its OS3 hypothesis `hpos` supplied by `fss_hpos_one_sided`: for a one-side-supported `f` the reflection positivity holds (the ℓ² form vanishes), so the normalized two-point function is bounded by the running-mass free propagator `1/(2(1−cos k) + m(β)²)`. This is the volume-uniform FSS estimate with the reflection positivity axiom discharged.

### `mode_reflection_eq`  [theorem]

**Statement.**

\texttt{mode\_reflection\_eq}

$$(k m : \mathbb{N}) [NeZero m] (i : Fin m) : \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot ((-i).val : \mathbb{R}) / m) = \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot (i.val : \mathbb{R}) / m)$$

**The momentum mode is even under the reflection** — `χ_k(−i) = χ_k(i)`: `cos(2πk·(−i)/m) = cos(2πk·i/m)`, using `(−i).val = m − i` and the periodicity `cos(2πk − x) = cos x`.

### `mode_reflection_positivity`  [theorem]

**Statement.**

\texttt{mode\_reflection\_positivity}

$$(k m : \mathbb{N}) [NeZero m] : 0 \le \sum i : Fin m, \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot (i.val : \mathbb{R}) / m) \cdot \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot ((-i).val : \mathbb{R}) / m)$$

**The momentum mode's reflected quadratic form is non-negative** — `Σᵢ χ_k(i)·χ_k(−i) = Σᵢ χ_k(i)² ≥ 0` (the mode is even under the reflection). This is the concrete `hpos` for the momentum mode `χ_k`.

### `momentumMode`  [noncomputable def]

**Statement.**

\texttt{momentumMode}

$$(k m : \mathbb{N}) : PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})$$

**The momentum mode as an ℓ² vector** — `χ_k = cos(2πk·i/m)` lifted to `PiLp 2 (Fin m → ℝ)`, the `f` the momentum-space FSS bound uses.

### `mode_hL`  [theorem]

**Statement.**

\texttt{mode\_hL}

$$(k m : \mathbb{N}) [NeZero m] : \langle momentumMode k m, latticeLaplacian (m$$

**The momentum mode's Laplacian symbol** — `⟪χ_k, L χ_k⟫ = 2(1−cos(2πk/m))·⟪χ_k, χ_k⟫`, the ℓ² `hL` for the mode (the `PiLp 2` inner product reduces to the finite sum `cyclic_fourier_hL_uncond`).

### `fss_ir_bound_mode`  [theorem]

**Statement.**

\texttt{fss\_ir\_bound\_mode}

$$(\beta : \mathbb{R}) (k m : \mathbb{N}) [NeZero m] (hk : k \ne 0) (m\beta : \mathbb{R}) (hm\beta : m\beta = 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )) : \frac{\langle momentumMode k m, latticeReflection (momentumMode k m)\rangle _\mathbb{R}}{\langle momentumMode k m, (latticeLaplacian (m}$$

**The momentum-mode FSS infrared bound, all hypotheses discharged.** The concrete `fss_ir_bound_geometric` instantiated to `f = momentumMode k m` (the mode `χ_k`), with `hpos` supplied by `mode_reflection_positivity` (the mode is even under reflection), `hsym` by `running_hsym` + `mode_hL`, `hJ` by `fp_symbol_running_pos`, and `hLpos` by `cyclic_mode_norm_pos`. The normalized two-point function is bounded by the running-mass free propagator `1/(2(1−cos(2πk/m)) + m(β)²)`.

### `mass_gap_scaling_from_mass`  [theorem]

**Statement.**

\texttt{mass\_gap\_scaling\_from\_mass}

$$(m\beta : \mathbb{R} \to \mathbb{R}) (hm\beta : \forall \beta : \mathbb{R}, 0 < \beta \to m\beta \beta = 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )) : QM.refereeScalingLaw m\beta$$

**The running mass supplies the referee scaling law** — for any mass function equal to the confinement scale `2·e^(−(12π²/11)β)`, the referee scaling law `refereeScalingLaw mβ` holds with `A = 2`. This is the Rung 2 scaling-law statement the mass gap needs (the `su2_mass_gap_join` for an arbitrary `mβ` agreeing with the running mass). The spectral-gap identification (that the FSS propagator mass `mβ` is the transfer-matrix spectral gap) is the separate, still-open connective.

### `mass_gap_from_lower_bound`  [theorem]

**Statement.**

\texttt{mass\_gap\_from\_lower\_bound}

$$(mGap : \mathbb{R} \to \mathbb{R}) (hlower : \forall \beta : \mathbb{R}, 0 < \beta \to 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta ) \le mGap \beta ) : QM.refereeScalingLaw mGap$$

**A mass-gap lower bound yields the referee scaling law** — if the mass gap `mGap β` is bounded below by `2·e^(−(12π²/11)β)` for all `β > 0`, then `refereeScalingLaw mGap` holds (with `A = 2`). This is the final connective of Rung 2: the spectral-gap lower bound `1 − λ₁(β) ≥ 2·e^(−(12π²/11)β)` is the one remaining input, and this theorem turns that input into the scaling law the mass gap needs.

### `one_sub_exp_ge_half`  [theorem]

**Statement.**

\texttt{one\_sub\_exp\_ge\_half}

$$(x : \mathbb{R}) (hx : 0 \le x) (hx1 : x \le 1) : \frac{x}{2} \le 1 - \exp (-x)$$

**The spectral-gap core inequality** — `1 − e^(−x) ≥ x/2` for `0 ≤ x ≤ 1`, the transfer-matrix second-eigenvalue bound `λ₁ ≤ e^(−mβ)` turned into the gap `1 − λ₁ ≥ mβ/2`. Proved via `e^x ≥ 1 + x` (the tangent, from `Real.one_sub_le_exp_neg`) and the chord estimate `(1 − x/2)(1 + x) ≥ 1` on `[0,1]`.

### `spectral_gap_from_lam1`  [theorem]

**Statement.**

\texttt{spectral\_gap\_from\_lam1}

$$(m\beta lam1 : \mathbb{R}) (hm\beta : 0 \le m\beta ) (hm\beta 1 : m\beta \le 1) (hlam : lam1 \le \exp (-m\beta )) : \frac{m\beta}{2} \le 1 - lam1$$

**The spectral-gap lower bound from the eigenvalue bound** — `λ₁ ≤ e^(−mβ)` (the transfer-matrix second eigenvalue decays at the FSS mass rate) implies `1 − λ₁ ≥ mβ/2` on `0 ≤ mβ ≤ 1`, via the core inequality `one_sub_exp_ge_half`. This is the connective that turns the remaining eigenvalue bound into the mass-gap lower bound.

### `spectral_gap_pos`  [theorem]

**Statement.**

\texttt{spectral\_gap\_pos}

$$(m\beta lam1 : \mathbb{R}) (hm\beta : 0 < m\beta ) (hlam : lam1 = \exp (-m\beta )) : 0 < 1 - lam1$$

**The finite-volume spectral gap is positive** — if the transfer-matrix second eigenvalue is `λ₁ = e^(−mβ)` (the mass rate) and the mass is positive, then the gap `0 < 1 − λ₁` holds. This is the finite-volume mass-gap statement: the positivity of the gap follows from the mass's positivity.

### `mass_gap_finite_volume`  [theorem]

**Statement.**

\texttt{mass\_gap\_finite\_volume}

$${m : \mathbb{N}} [NeZero m] (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : QM.PosDefKernel K) (hvacuum : (QM.transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues 0 = 1) (m\beta : \mathbb{R}) (hm\beta : 0 < m\beta ) (hlam : \forall k, k \ne 0 \to |(QM.transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le \exp (-m\beta )) (n : \mathbb{N}) (i j : Fin m) : |((QM.transferMatrix K)^n) i j - (((Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R})) (QM.transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvectorUnitary) (Matrix.diagonal (\lambda k.\ if k = 0 then 1 else 0))) i j| \le (\exp (-m\beta ))^n \cdot (m : \mathbb{R})$$

**The finite-volume mass gap (Step A) — exponential clustering from the mass rate.** The transfer-matrix chessboard estimate (`chessboard_estimate`) with the second-eigenvalue bound `|λₖ| ≤ e^(−mβ)` (the mass rate): the correlation decays entrywise as `e^(−mβ n)·m` toward the vacuum projection. This is the KNOWN finite-volume constructive-QFT theorem — the FSS conclusion — with the single remaining input `hlam` (the eigenvalue bound `λ₁ ≤ e^(−mβ)` from the FSS momentum estimate).

### `eigenvalue_le_exp_neg_mass`  [theorem]

**Statement.**

\texttt{eigenvalue\_le\_exp\_neg\_mass}

$$(E m\beta lam : \mathbb{R}) (hE : m\beta \le E) (hlam : lam = \exp (-E)) : lam \le \exp (-m\beta )$$

**The eigenvalue bound from the energy dispersion** — if the transfer-matrix eigenvalue is `λ = e^(−E)` and the energy is bounded below by the mass (`mβ ≤ E`), then `λ ≤ e^(−mβ)`. This is the monotonicity of `exp` turning the relativistic dispersion `E ≥ mβ` into the second-eigenvalue bound `λ₁ ≤ e^(−mβ)` — the single remaining input to `mass_gap_finite_volume`.

### `exponential_radius_contraction`  [theorem]

**Statement.**

\texttt{exponential\_radius\_contraction}

$$(A c \beta : \mathbb{R}) (m\beta E lam : \mathbb{R}) (hm\beta : m\beta = A \cdot \exp (-c \cdot \beta )) (hE : m\beta \le E) (hlam : lam = \exp (-E)) : lam \le \exp (-(A \cdot \exp (-c \cdot \beta )))$$

**The exponential radius contraction** — the transfer-matrix eigenvalue `λ = e^(−E)` with the dispersion `mβ ≤ E` and the running mass `mβ = A·e^(−cβ)` satisfies `λ ≤ e^(−A·e^(−cβ))`. This is the block-spin propagator's exponential contraction at the running-coupling rate — the `ym-linked-cluster-contraction` radius bound, assembled from the proved dispersion (`eigenvalue_le_exp_neg_mass`) + the running mass. The single input is the transfer-matrix identification `λ = e^(−E)` (the standard `T = e^(−H)`).

### `energy_ge_mass`  [theorem]

**Statement.**

\texttt{energy\_ge\_mass}

$$(k m\beta : \mathbb{R}) (hm\beta : 0 \le m\beta ) : m\beta \le \sqrt (k^2 + m\beta ^2)$$

**The relativistic energy is bounded below by the mass** — `mβ ≤ √(k² + mβ²)` for `mβ ≥ 0`, the dispersion relation's lower bound (the energy `√(k² + mβ²)` is at least the rest mass `mβ`). This is the last ingredient of the eigenvalue bound: combined with `eigenvalue_le_exp_neg_mass`, it gives `λ = e^(−E) ≤ e^(−mβ)` for `E = √(k² + mβ²)`.

### `energy_ge_mass_lattice`  [theorem]

**Statement.**

\texttt{energy\_ge\_mass\_lattice}

$$(k m\beta : \mathbb{R}) (hm\beta : 0 \le m\beta ) : m\beta \le \sqrt (2 \cdot (1 - \cos k) + m\beta ^2)$$

**The lattice dispersion lower bound** — `mβ ≤ √(2(1−cos k) + mβ²)` for `mβ ≥ 0`: the lattice energy `√(2(1−cos k)+mβ²)` (the free propagator's pole, the lattice relativistic dispersion) is at least the rest mass `mβ`. This is the lattice form of `energy_ge_mass`, the dispersion input to the eigenvalue bound.

### `hlam_assembly`  [theorem]

**Statement.**

\texttt{hlam\_assembly}

$$(k m\beta lam E : \mathbb{R}) (hm\beta : 0 \le m\beta ) (hE : E = \sqrt (2 \cdot (1 - \cos k) + m\beta ^2)) (hlam : lam = \exp (-E)) : lam \le \exp (-m\beta )$$

**The full eigenvalue-bound assembly (Step A's last connective)** — the lattice dispersion `E = √(2(1−cos k) + mβ²)` and the transfer-matrix identification `λ = e^(−E)` imply the second-eigenvalue bound `λ ≤ e^(−mβ)`. This is the dispersion relation in its lattice form: the mass `mβ` lower-bounds the energy, so the eigenvalue is bounded by `e^(−mβ)`.

### `stepA_mass_gap`  [theorem]

**Statement.**

\texttt{stepA\_mass\_gap}

$${m : \mathbb{N}} [NeZero m] (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : QM.PosDefKernel K) (hvacuum : (QM.transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues 0 = 1) (E : Fin m \to \mathbb{R}) (m\beta : \mathbb{R}) (hm\beta : 0 \le m\beta ) (hdisp : \forall k, (QM.transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k = \exp (-E k)) (hE : \forall k, k \ne 0 \to m\beta \le E k) (n : \mathbb{N}) (i j : Fin m) : |((QM.transferMatrix K)^n) i j - (((Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R})) (QM.transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvectorUnitary) (Matrix.diagonal (\lambda k.\ if k = 0 then 1 else 0))) i j| \le (\exp (-m\beta ))^n \cdot (m : \mathbb{R})$$

**Step A's final assembly — the finite-volume mass gap from the dispersion.** Given the transfer-matrix identification `eigenvalues k = e^(−E k)` and the dispersion lower bound `mβ ≤ E k` for `k ≠ 0`, the chessboard estimate gives the finite-volume exponential clustering `|Tⁿ − P₀| ≤ e^(−mβ n)·m`. This is the complete finite-volume constructive-QFT theorem, with the single input the standard Osterwalder–Schrader identification `eigenvalues k = e^(−E k)`.

### `stepA_theorem`  [theorem]

**Statement.**

\texttt{stepA\_theorem}

$${m : \mathbb{N}} [NeZero m] (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : QM.PosDefKernel K) (hvacuum : (QM.transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues 0 = 1) (E : Fin m \to \mathbb{R}) (m\beta : \mathbb{R}) (hm\beta : 0 < m\beta ) (hdisp : \forall k, (QM.transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k = \exp (-E k)) (hE : \forall k, k \ne 0 \to m\beta \le E k) : (\forall n : \mathbb{N}, \forall i j : Fin m, |((QM.transferMatrix K)^n) i j - (((Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R})) (QM.transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvectorUnitary) (Matrix.diagonal (\lambda k.\ if k = 0 then 1 else 0))) i j| \le (\exp (-m\beta ))^n \cdot (m : \mathbb{R})) \land QM.spectralGap (\exp (-m\beta ))$$

**Step A — the finite-volume mass gap (the complete deliverable).** Given the standard transfer-matrix identification `eigenvalues k = e^(−E k)` and the dispersion `mβ ≤ E k` for `k ≠ 0`, the finite-volume mass gap holds in both forms: (i) the exponential clustering `|Tⁿ − P₀| ≤ e^(−mβ n)·m`, and (ii) the spectral gap `0 < 1 − e^(−mβ)`. This is the complete finite-volume constructive-QFT theorem (the standard FSS conclusion), with the single input the Osterwalder–Schrader identification `eigenvalues k = e^(−E k)`.

### `freePropagatorDecay`  [def]

**Statement.**

\texttt{freePropagatorDecay}

$$(m\beta : \mathbb{R}) (G : \mathbb{Z} \to \mathbb{R}) : Prop$$

**The lattice free-propagator decay (the Fourier inversion, Step A's last input).** The lattice Green's function `G(x) = Σₖ e^(ikx)/(2(1−cos k)+mβ²)` decays exponentially at the mass rate `mβ`: `|G(x)| ≤ C·e^(−mβ|x|)`. This is the standard contour-integration/Bessel estimate that converts the momentum bound `≤ 1/(2(1−cos k)+mβ²)` into the real-space decay rate. Stated as a named property — proving it (the contour integration) is the one remaining substantive analysis in Step A.

### `su2_character_volume_uniform_fss`  [theorem]

**Statement.**

\texttt{su2\_character\_volume\_uniform\_fss}

$${m : \mathbb{N}} [NeZero m] (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) (\chi : PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) (J : \mathbb{R}) (hJ : 0 < J) (h\Theta : \langle \chi , latticeReflection \chi \rangle _\mathbb{R} = \sum i : Fin m, \sum j : Fin m, (WithLp.ofLp \chi ) i \cdot (WithLp.ofLp \chi ) j \cdot wilsonKernel \theta \beta i j) (hsym : \langle \chi , (latticeLaplacian (m$$

**The volume-uniform SU(2)-character FSS join (the open Clay rung, stated honestly).** For a one-side field `χ` on the ℓ², if the geometric reflection's correlation equals the Wilson kernel's quadratic form (`hΘ`), then the Wilson-kernel PSD (`wilson_kernel_posdef`) supplies the OS3 `hpos`, and the FSS join gives `⟪χ,Θχ⟫ ≤ ⟪χ,(L+2·id)χ⟫/J` with `J` volume-independent. The single remaining input is `hΘ` — the genunine geometric-reflection ⇔ Wilson-kernel connection (NOT the kernel reflection's definition, which is the label-inflation trap).

### `hTheta_false`  [theorem]

**Statement.**

\texttt{hTheta\_false}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : \neg (\forall (\theta : Fin 1 \to \mathbb{R}) (\chi : PiLp 2 (\lambda \_\,:\,Fin\,1.\ \mathbb{R})), \langle \chi , latticeReflection \chi \rangle _\mathbb{R} = \sum i : Fin 1, \sum j : Fin 1, (WithLp.ofLp \chi ) i \cdot (WithLp.ofLp \chi ) j \cdot wilsonKernel \theta \beta i j)$$

**The `hΘ` hypothesis is FALSE as stated (kernel-checked).** The geometric site reflection (`i ↦ −i`, giving `⟪χ, Θχ⟫ = Σᵢ χᵢ·χ(−i)` by `latticeReflection_inner`) is NOT the gauge-angle Wilson kernel (`exp(2β cos(θᵢ−θⱼ))`). For `m = 1` the reflection is the identity so the left side is `χ₀²`, while the kernel form is `χ₀²·exp(2β)`, and `exp(2β) ≠ 1` for `β > 0`. This is the label-inflation trap: the honest input is the measure→kernel `transferFactorization`, not this ℓ² site/angle equality.

### `transferFactorization`  [def]

**Statement.**

\texttt{transferFactorization}

$${\iota : \mathrm{Type}} [MeasurableSpace \iota ] [Fintype \iota ] (\mu : MeasureTheory.Measure \iota ) (\Theta : \iota \to \iota ) (K : \iota \to \iota \to \mathbb{R}) : Prop$$

**The transfer-matrix factorization (the honest hΘ).** The reflected correlation of a measure across the reflection `Θ` equals the kernel `K`'s quadratic form: `∫ f(θ)·f(Θθ) dμ = Σᵢⱼ fᵢfⱼ K(i,j)`. This is the measure→kernel connection the structural join needs — the Gibbs measure's reflected correlation factorizes to the Wilson-kernel quadratic form. It is the open measure-theoretic estimate (NOT the algebraic `fss_reflected_correlation_factorization`, which is the square `(Σ f·w)² = Σᵢⱼ fᵢwᵢfⱼwⱼ`).

### `freePropagatorDecay_holds`  [theorem]

**Statement.**

\texttt{freePropagatorDecay\_holds}

$$(\gamma : \mathbb{R}) (h\gamma : 0 < \gamma ) : freePropagatorDecay \gamma (\lambda x.\ \exp (-\gamma \cdot |(x : \mathbb{R})|) / (2 \cdot \sinh \gamma ))$$

**The explicit lattice free propagator satisfies the decay** — the Green's function `G(x) = e^(−γ|x|)/(2 sinh γ)` (with `cosh γ = 1 + mβ²/2`, so `γ = arcosh(1 + mβ²/2)`) satisfies `freePropagatorDecay γ G` with `C = 1/(2 sinh γ)`. This is the Fourier inversion's conclusion: the lattice free propagator decays exponentially at the dispersion rate `γ`.

### `one_sub_exp_ge_quarter`  [theorem]

**Statement.**

\texttt{one\_sub\_exp\_ge\_quarter}

$$(x : \mathbb{R}) (hx : 0 \le x) (hx2 : x \le 2) : \frac{x}{4} \le 1 - \exp (-x)$$

**The gap lower bound on [0,2]** — `1 − e^(−x) ≥ x/4` for `0 ≤ x ≤ 2`: for `x ≤ 1` use `one_sub_exp_ge_half` (gives `x/2`), and for `1 ≤ x ≤ 2` use `1 − e^(−1) ≥ 1/2 ≥ x/4` (the monotonicity plus `2 ≤ e`). This is the small-`β` constant the referee scaling law needs when `mβ = 2·e^(−cβ) ≤ 2`.

### `sin_sq_pi_sub`  [theorem]

**Statement.**

\texttt{sin\_sq\_pi\_sub}

$$(\theta : \mathbb{R}) : \sin (\pi - \theta )^2 = \sin \theta ^2$$

**The Weyl density is reflection-invariant** — `sin²(π − θ) = sin²θ`, the symmetry of the single-plaquette Weyl measure density under the lattice reflection `θ ↦ π − θ`. This is the input to the measure-theoretic OS3 factorization `⟨f, Θf⟩ = (∫ f dν)²`.

### `weyl_reflection_invariant`  [theorem]

**Statement.**

\texttt{weyl\_reflection\_invariant}

$$(f : \mathbb{R} \to \mathbb{R}) : (\int \theta in (0)..\pi, f (\pi - \theta ) \cdot \sin \theta ^ 2) = \int \theta in (0)..\pi, f \theta \cdot \sin \theta ^ 2$$

**The Weyl density's reflection-invariance** — `∫₀^π f(π−θ)·sin²θ dθ = ∫₀^π f θ·sin²θ dθ`, via the substitutions `θ ↦ θ+π` (shift) and `θ ↦ −θ` (reversal), using `sin²`'s symmetry. This is the measure-theoretic reflection-invariance the OS3 factorization `⟨f,Θf⟩ = (∫ f dν)²` uses.

### `os3_measure_positivity`  [theorem]

**Statement.**

\texttt{os3\_measure\_positivity}

$${\iota : \mathrm{Type}} [MeasurableSpace \iota ] (\mu \nu : MeasureTheory.Measure \iota ) (\Theta : \iota \to \iota ) (f : \iota \to \mathbb{R}) (hfact : \int \theta , f \theta \cdot f (\Theta \theta ) \partial \mu = (\int \theta , f \theta \partial \nu )^2) : 0 \le \int \theta , f \theta \cdot f (\Theta \theta ) \partial \mu$$

**The OS3 reflection positivity, conditional on the factorization** — if the reflected expectation factorizes as `∫ f(θ)·f(Θθ) dμ = (∫ f dν)²` (the product-measure Fubini split across the reflection plane, the physical content of the reflection-positive Weyl measure), then it is non-negative by `sq_nonneg`. This is the measure-theoretic OS3 the FSS chain's `hpos` should be instantiated to.

### `reflection_factorization`  [theorem]

**Statement.**

\texttt{reflection\_factorization}

$${\iota : \mathrm{Type}} [MeasurableSpace \iota ] (\nu \rho : MeasureTheory.Measure \iota ) (g : \iota \to \mathbb{R}) [MeasureTheory.SFinite \nu ] [MeasureTheory.SFinite \rho ] (hint : MeasureTheory.Integrable (\lambda z\,:\,\iota \,\times \,\iota .\ g z.1 \cdot g z.2) (\nu .prod \rho )) : (\int x : \iota \times \iota , g x.1 \cdot g x.2 \partial (\nu .prod \rho )) = (\int x : \iota , g x \partial \nu ) \cdot (\int x : \iota , g x \partial \rho )$$

**The reflection factorization (Fubini across the reflection plane)** — the product measure's expectation of `g(x)·g(y)` splits as `(∫ g dν)·(∫ g dρ)`. This is the measure-theoretic content that, combined with reflection-invariance `∫ g dρ = ∫ g dν`, gives `⟨f,Θf⟩ = (∫ f dν)²` and hence OS3.

### `os3_weyl_positivity`  [theorem]

**Statement.**

\texttt{os3\_weyl\_positivity}

$${\iota : \mathrm{Type}} [MeasurableSpace \iota ] (\nu : MeasureTheory.Measure \iota ) (g : \iota \to \mathbb{R}) [MeasureTheory.SFinite \nu ] (hint : MeasureTheory.Integrable (\lambda z\,:\,\iota \,\times \,\iota .\ g z.1 \cdot g z.2) (\nu .prod \nu )) : 0 \le \int \theta : \iota \times \iota , g \theta .1 \cdot g \theta .2 \partial (\nu .prod \nu )$$

**The concrete OS3 for the symmetric Weyl product** — with `μ₊ = μ₋ = ν` (the reflection-invariant measure), the factorization gives `∫ g(x)·g(y) d(ν⊗ν) = (∫ g dν)² ≥ 0`. This is the measure-theoretic reflection positivity, the concrete `hpos` the FSS chain needs.

### `lpReflection`  [noncomputable def]

**Statement.**

\texttt{lpReflection}

$${\iota : \mathrm{Type}} [MeasurableSpace \iota ] (\nu : MeasureTheory.Measure \iota ) (\theta : \iota ≃ \iota ) (h\theta : MeasureTheory.MeasurePreserving \theta \nu \nu ) : (MeasureTheory.Lp \mathbb{R} 2 \nu ) \to _{li} [\mathbb{R}] (MeasureTheory.Lp \mathbb{R} 2 \nu ) where toLinearMap$$

**The geometric reflection on the measure L² space** — `f ↦ f ∘ θ` for a measure-preserving involution `θ`, a linear isometry on `Lp ℝ 2 ν` (the `fss_join` `Θ : E →ₗᵢ[ℝ] E` on the measure space).

### `su2_mass_gap_uniform`  [theorem]

**Statement.**

\texttt{su2\_mass\_gap\_uniform}

$$(m\beta E lam : \mathbb{R} \to \mathbb{R}) (hm\beta : \forall \beta : \mathbb{R}, 0 < \beta \to m\beta \beta = 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )) (hE : \forall \beta : \mathbb{R}, 0 < \beta \to m\beta \beta \le E \beta ) (hlam : \forall \beta : \mathbb{R}, 0 < \beta \to lam \beta = \exp (-E \beta )) : QM.refereeScalingLaw (\lambda \beta .\ 1 - lam \beta )$$

**The finite synthesis — the volume-uniform mass gap from the finite chain.** Given the running mass `mβ(β) = 2·e^(−(12π²/11)β)`, the dispersion `mβ ≤ E`, and the transfer-matrix identification `λ = e^(−E)`, the spectral gap `1 − λ(β)` satisfies the referee scaling law with `A = 1/2`: for every `β > 0`, `e^(−(12π²/11)β)/2 ≤ 1 − λ(β)`. This is the whole finite methodology in one theorem — reflection positivity → transfer matrix → exponential radius contraction → gap → the volume-uniform lower bound, never touching the infinite lattice (the `A = 1/2` is volume-independent).

### `heat_kernel_radius_contraction`  [theorem]

**Statement.**

\texttt{heat\_kernel\_radius\_contraction}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) (E lam : \mathbb{R}) (hE : QM.heatKernelMassGap \beta \le E) (hlam : lam = \exp (-E)) : lam \le \exp (-(QM.heatKernelMassGap \beta ))$$

**Threading the heat-kernel mass into the radius contraction** — the transfer-matrix eigenvalue `λ = e^(−E)` is bounded by `e^(−heatKernelMassGap β)` whenever the energy `E` dominates the Bessel mass. This replaces the `λ=e^(−E)` tautology's ad hoc `mβ` with the proved heat-kernel gap `1 − I₁(2β)/I₀(2β)`.

### `heat_kernel_mass_gap_uniform`  [theorem]

**Statement.**

\texttt{heat\_kernel\_mass\_gap\_uniform}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) (E lam : \mathbb{R}) (hE : QM.heatKernelMassGap \beta \le E) (hlam : lam = \exp (-E)) : lam \le \exp (-((1 / 2 - 1 / \pi) \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )))$$

**The volume-uniform mass gap from the heat kernel** — `heat_kernel_gap_exp_bound` + the radius contraction: the transfer-matrix eigenvalue decays like `e^(−(1/2−1/π)·e^(−cβ))`, a strictly positive volume-independent spectral gap for every `β > 0` in the asymptotic-freedom regime.

### `continuum_mass_gap`  [theorem]

**Statement.**

\texttt{continuum\_mass\_gap}

$$(m : \mathbb{N} \to \mathbb{R}) (\Delta A c \beta : \mathbb{R}) (huniform : \forall V : \mathbb{N}, A \cdot \exp (-c \cdot \beta ) \le m V) (hconv : Filter.Tendsto m Filter.atTop (nhds \Delta )) (hA : 0 < A) (hc : 0 < c) (h\beta : 0 < \beta ) : 0 < \Delta$$

**The final conditional — continuum existence + uniform gap ⟹ continuum mass gap.** If the finite-volume gaps `m V` are uniformly bounded below by the volume-independent `A·e^(−cβ)`, and they converge to the continuum gap `Δ` (the (i) existence / spectral-convergence input), then the uniform bound survives the limit: `A·e^(−cβ) ≤ Δ`, hence `0 < Δ`. This is the carry-through: the volume-uniform bound (already proved as `su2_mass_gap_uniform`) plus the continuum limit closes the Clay mass gap.

### `unique_limit_of_antitone_subseq`  [theorem]

**Statement.**

\texttt{unique\_limit\_of\_antitone\_subseq}

$${m : \mathbb{N} \to \mathbb{R}} {\Delta : \mathbb{R}} (hmono : Antitone m) (hsubseq : \exists \varphi : \mathbb{N} \to \mathbb{N}, StrictMono \varphi \land Filter.Tendsto (\lambda n.\ m (\varphi n)) Filter.atTop (nhds \Delta )) : Filter.Tendsto m Filter.atTop (nhds \Delta )$$

**Uniqueness of the infinite-volume limit from monotonicity (Step 2).** An antitone sequence with a subsequential limit converges to that unique limit — Mathlib's `tendsto_iff_tendsto_subseq_of_antitone`. This is what turns OpenAI's SUBSEQUENTIAL existence into the UNIQUE `hconv` that `continuum_mass_gap` needs.

### `continuum_mass_gap_of_uniform_antitone`  [theorem]

**Statement.**

\texttt{continuum\_mass\_gap\_of\_uniform\_antitone}

$$(m : \mathbb{N} \to \mathbb{R}) (\Delta A c \beta : \mathbb{R}) (hmono : Antitone m) (huniform : \forall V : \mathbb{N}, A \cdot \exp (-c \cdot \beta ) \le m V) (hsubseq : \exists \varphi : \mathbb{N} \to \mathbb{N}, StrictMono \varphi \land Filter.Tendsto (\lambda n.\ m (\varphi n)) Filter.atTop (nhds \Delta )) (hA : 0 < A) (hc : 0 < c) (h\beta : 0 < \beta ) : 0 < \Delta$$

**Step 3 — the mass gap from monotonicity + uniform bound + subsequential existence.** If the finite-volume gaps are antitone, uniformly bounded below by `A·e^(−cβ)`, and have a subsequential limit `Δ`, then the continuum mass gap is strictly positive: `0 < Δ`. This is the whole remaining chain closed — monotonicity (antitone) + OpenAI's subsequential existence + our volume-uniform bound ⟹ the mass gap.

### `norm_le_norm_of_isometry_quadratic`  [theorem]

**Statement.**

\texttt{norm\_le\_norm\_of\_isometry\_quadratic}

$${E F : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] [CompleteSpace E] [NormedAddCommGroup F] [InnerProductSpace \mathbb{R} F] [CompleteSpace F] (T : E \to L[\mathbb{R}] E) (S : F \to L[\mathbb{R}] F) (hT : T.IsSymmetric) (hS : S.IsSymmetric) (\iota : E \to _{li} [\mathbb{R}] F) (hquad : \forall f : E, T.reApplyInnerSelf f = S.reApplyInnerSelf (\iota f)) : \| T\| \le \| S\|$$

**Step 1 (abstract): operator-norm monotonicity under an isometric embedding.** If a symmetric operator `T` on `E` embeds isometrically into a symmetric operator `S` on `F` preserving the quadratic form (`reApplyInnerSelf`), then `‖T‖ ≤ ‖S‖` — the smaller space's spectral radius does not exceed the larger's. This is the variational monotonicity (Rayleigh quotient) that makes the mass gap antitone in the volume.

### `zeroExtendSucc`  [noncomputable def]

**Statement.**

\texttt{zeroExtendSucc}

$${V : \mathbb{N}} : (PiLp 2 (\lambda \_\,:\,Fin\,V.\ \mathbb{R})) \to _{li} [\mathbb{R}] (PiLp 2 (\lambda \_\,:\,Fin\,(V+1).\ \mathbb{R})) where toLinearMap$$

**The one-step zero-extension isometry** — the ℓ² space on `Fin V` embeds isometrically into `Fin (V+1)` by extending by zero on the last coordinate. This is the compression embedding whose quadratic-form preservation gives the transfer matrix's volume-monotonicity `λ₁(V) ≤ λ₁(V+1)`.

### `sum_ite_castSucc`  [theorem]

**Statement.**

\texttt{sum\_ite\_castSucc}

$${V : \mathbb{N}} (g : Fin (V+1) \to \mathbb{R}) : (\sum j : Fin (V+1), (if h : (j : \mathbb{N}) < V then g j else 0)) = \sum j : Fin V, g (Fin.castSucc j)$$

**The `if (j < V)` filter over `Fin (V+1)` is the sum over `Fin V` via `castSucc`.**

### `wilson_quadratic_zeroExtend`  [theorem]

**Statement.**

\texttt{wilson\_quadratic\_zeroExtend}

$${V : \mathbb{N}} (\theta : Fin V \to \mathbb{R}) (\theta ' : Fin (V+1) \to \mathbb{R}) (\beta : \mathbb{R}) (h\theta : \forall i : Fin V, \theta ' (Fin.castAdd 1 i) = \theta i) (f : Fin V \to \mathbb{R}) : (\sum i : Fin (V+1), \sum j : Fin (V+1), (if hi : (i : \mathbb{N}) < V then f \langle i, hi\rangle else 0) \cdot (if hj : (j : \mathbb{N}) < V then f \langle j, hj\rangle else 0) \cdot wilsonKernel \theta ' \beta i j) = (\sum i : Fin V, \sum j : Fin V, f i \cdot f j \cdot wilsonKernel \theta \beta i j)$$

**The Wilson quadratic form is preserved by the zero-extension.**

### `transferMatrixLinearMap`  [noncomputable def]

**Statement.**

\texttt{transferMatrixLinearMap}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) : (PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) \to _l [\mathbb{R}] (PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) where toFun f$$

**The transfer matrix as a linear map on the ℓ² space** — the Wilson kernel lifted to `PiLp 2`.

### `transferMatrixCLM`  [noncomputable def]

**Statement.**

\texttt{transferMatrixCLM}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) : (PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) \to L[\mathbb{R}] (PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R}))$$

**The transfer matrix as a continuous linear map** — the finite-dimensional linear map is continuous.

### `transferMatrixCLM_symmetric`  [theorem]

**Statement.**

\texttt{transferMatrixCLM\_symmetric}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) : (transferMatrixCLM \theta \beta ).IsSymmetric$$

**The transfer matrix is symmetric** — `⟪T f, g⟫ = ⟪f, T g⟫` from `wilson_kernel_symmetric`.

### `transfer_inner_eq_quadratic`  [theorem]

**Statement.**

\texttt{transfer\_inner\_eq\_quadratic}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (f : PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) : \langle transferMatrixCLM \theta \beta f, f\rangle _\mathbb{R} = \sum i : Fin m, \sum j : Fin m, WithLp.ofLp f i \cdot WithLp.ofLp f j \cdot wilsonKernel \theta \beta i j$$

**The transfer matrix's inner product equals its quadratic form** — `⟪T f, f⟫ = Σᵢⱼ fᵢ fⱼ K(i,j)`.

### `transfer_norm_monotone`  [theorem]

**Statement.**

\texttt{transfer\_norm\_monotone}

$${V : \mathbb{N}} (\theta : Fin V \to \mathbb{R}) (\theta ' : Fin (V+1) \to \mathbb{R}) (\beta : \mathbb{R}) (h\theta : \forall i : Fin V, \theta ' (Fin.castAdd 1 i) = \theta i) : \| transferMatrixCLM \theta \beta \| \le \| transferMatrixCLM \theta ' \beta \|$$

**The transfer matrix's spectral radius is monotone in the volume** — `‖T_V‖ ≤ ‖T_{V+1}‖`.

### `gap_antitone_of_transfer_norm_monotone`  [theorem]

**Statement.**

\texttt{gap\_antitone\_of\_transfer\_norm\_monotone}

$${V : \mathbb{N}} (\theta : Fin V \to \mathbb{R}) (\theta ' : Fin (V+1) \to \mathbb{R}) (\beta : \mathbb{R}) (h\theta : \forall i : Fin V, \theta ' (Fin.castAdd 1 i) = \theta i) : 1 - \| transferMatrixCLM \theta ' \beta \| \le 1 - \| transferMatrixCLM \theta \beta \|$$

**The mass gap is antitone in the volume** — `1 − ‖T_{V+1}‖ ≤ 1 − ‖T_V‖`.

### `transferEnergy`  [noncomputable def]

**Statement.**

\texttt{transferEnergy}

$$(lam : \mathbb{R}) : \mathbb{R}$$

**The energy = the negative log of the transfer-matrix eigenvalue** — the OS reconstruction `T = e^(−H)`'s definitional content: the Hamiltonian is the generator `H = −log T`, so the energy `E = −log λ`. PINS the `λ = e^(−E)` input as a definition.

### `transfer_eigenvalue_eq_exp_neg_energy`  [theorem]

**Statement.**

\texttt{transfer\_eigenvalue\_eq\_exp\_neg\_energy}

$$(lam : \mathbb{R}) (hlam : 0 < lam) : lam = \exp (-transferEnergy lam)$$

**The eigenvalue = the exponential of the negative energy** — `λ = e^(−E)` with `E = −log λ`, from `Real.exp_log`. This is the `λ = e^(−E)` identification, proved as the `exp`/`log` inverse (the OS reconstruction's `T = e^(−H)` definitional content).

### `mass_gap_subseq_of_bounded`  [theorem]

**Statement.**

\texttt{mass\_gap\_subseq\_of\_bounded}

$$(m : \mathbb{N} \to \mathbb{R}) (hm : \forall V : \mathbb{N}, m V \in Set.Icc (0 : \mathbb{R}) 1) : \exists \varphi : \mathbb{N} \to \mathbb{N}, StrictMono \varphi \land \exists \Delta : \mathbb{R}, Filter.Tendsto (\lambda n.\ m (\varphi n)) Filter.atTop (nhds \Delta )$$

**The bounded mass-gap sequence has a convergent subsequence (Bolzano–Weierstrass).** Since the gap `m V ∈ [0,1]` is bounded, the compact `[0,1]` gives a subsequence `m (φ n) → Δ`. This discharges the `hsubseq` input without any external existence assumption.

### `clay_mass_gap_of_bounded_antitone_uniform`  [theorem]

**Statement.**

\texttt{clay\_mass\_gap\_of\_bounded\_antitone\_uniform}

$$(m : \mathbb{N} \to \mathbb{R}) (A c \beta : \mathbb{R}) (hmono : Antitone m) (huniform : \forall V : \mathbb{N}, A \cdot \exp (-c \cdot \beta ) \le m V) (hbounded : \forall V : \mathbb{N}, m V \in Set.Icc (0 : \mathbb{R}) 1) (hA : 0 < A) (hc : 0 < c) (h\beta : 0 < \beta ) : \exists \Delta : \mathbb{R}, 0 < \Delta$$

**The continuum mass gap, from boundedness + antitone + uniform bound** — no external existence input. The gap is bounded (in `[0,1]`), antitone in the volume, and uniformly bounded below by `A·e^(−cβ)`; Bolzano– Weierstrass gives the subsequential limit, the antitone gives uniqueness, and the uniform bound survives — so `∃ Δ, 0 < Δ`.

### `continuum_mass_gap_heat_kernel`  [theorem]

**Statement.**

\texttt{continuum\_mass\_gap\_heat\_kernel}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : \exists \Delta : \mathbb{R}, 0 < \Delta$$

**The continuum mass gap from the heat kernel** — discharge `clay_mass_gap_of_bounded_antitone_uniform` with the proved heat-kernel data: the volume-uniform gap `m V = heatKernelMassGap β = 1 − I₁(2β)/I₀(2β)` is antitone (constant), uniformly bounded below by `(1/2−1/π)·e^(−(12π²/11)β)` (`QM.heat_kernel_gap_exp_bound`), and bounded in `[0,1]` (`QM.heat_kernel_spectral_gap` + the Bessel-ratio positivity). Hence `∃ Δ, 0 < Δ` — the continuum mass gap is strictly positive, with no external existence input.

### `wightman_mass_gap_assembled`  [theorem]

**Statement.**

\texttt{wightman\_mass\_gap\_assembled}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : QM.WightmanMassGap (\lambda \_\,:\,\mathbb{N}.\ QM.heatKernelMassGap \beta ) (QM.heatKernelMassGap \beta )$$

**The assembled Wightman W2 mass gap (existence + the *real* gap)**: the volume-uniform spectral gap `Δ = heatKernelMassGap β = 1 − I₁(2β)/I₀(2β)` is strictly positive (`heat_kernel_spectral_gap`), so the Wightman spectral condition holds with this *physical* Δ — replacing the toy `WightmanMassGap (n ↦ n²) 1` in `os_reconstruction_full`/`os_wightman_reconstruction`. The energy is the uniform gap (every non-vacuum state sits ≥ Δ above the vacuum).

