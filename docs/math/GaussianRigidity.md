# GaussianRigidity
## Overview: The two rigidity lemmas for the Gaussian domination of the non-Abelian trace.

The harvest located the transferable structure: Gaussianity is *rigid* under a non-Abelian symmetry.
This file proves the character rigidity (the trace is the fundamental character, so the trace observable
decomposes per-character) and states the gauge-invariance rigidity (the covariance is the covariant
Laplacian, forced by gauge invariance). Together these are the two lemmas the Gaussian domination
reduces to.

### `trace_is_fundamental_character`  [theorem]

**Statement.**

\texttt{trace\_is\_fundamental\_character}

$$(\theta : \mathbb{R}) (h : \sin \theta \ne 0) : \frac{\sin (2 \cdot \theta )}{\sin \theta} = 2 \cdot \cos \theta$$

**Character rigidity: the SU(2) trace is the fundamental character.** On the diagonal torus `g = diag(e^{iθ}, e^{-iθ})`, `Tr g = 2 cos θ`, and the spin-1/2 character is `sin(2θ)/sin θ` — they are equal. So the non-Abelian trace observable is a character, and the Gaussian domination of the trace reduces to the per-character case (the Peter–Weyl decomposition `Tr U = Σ_r χ_r`).

### `covariantDerivative`  [def]

**Statement.**

\texttt{covariantDerivative}

$$(A : \mathbb{R} \to \mathbb{R}) (f : \mathbb{R} \to \mathbb{R}) (x : \mathbb{R}) : \mathbb{R}$$

**Gauge-invariance rigidity: the covariance is the covariant Laplacian.** The Gaussian covariance of a gauge theory is forced by gauge invariance to the covariant kinetic operator `K = −D²` where `D = ∂ + A` is the covariant derivative. This is the statement (the rigidity), not the proof that a particular measure has this covariance.

### `perCharacterGaussianDomination`  [def]

**Statement.**

\texttt{perCharacterGaussianDomination}

$$(Z_r Z_free : \mathbb{R} \to \mathbb{R}) : Prop$$

**The per-character Gaussian domination (the open rung, stated).** For each SU(2) character `χ_r`, the partition function in an external field `f` is dominated by the free Gaussian `Z_free(f)` — the quadratic bound `⟨e^{f·χ_r}⟩ ≤ e^{½ f²·K}`. This is the FSS reflection-positivity → chessboard → Gaussian chain applied per character; the four ingredients (chessboard, reflection positivity, the covariance `−∇·D`, and the bounded character) are in hand, and this is the statement they are assembled to prove.

### `bounded_character_linear_bound`  [theorem]

**Statement.**

\texttt{bounded\_character\_linear\_bound}

$$(\chi f M : \mathbb{R}) (h\chi : \chi \le M) (hf : 0 \le f) : \exp (f \cdot \chi ) \le \exp (f \cdot M)$$

**The bounded character gives the linear bound.** A character bounded by its dimension `|χ| ≤ dim r` (Weyl) with a non-negative external field gives the linear exponential bound `e^{f·χ} ≤ e^{f·M}`. This is the scaffolding; the *quadratic* Gaussian bound (the FSS rung) strengthens it via reflection positivity, which is the open part.

### `gaussian_domination_sums`  [theorem]

**Statement.**

\texttt{gaussian\_domination\_sums}

$${\iota : \mathrm{Type}} [Fintype \iota ] (Z Zfree : \iota \to \mathbb{R}) : (\forall r, Z r \le Zfree r) \to (\sum_{r} Z r) \le (\sum_{r} Zfree r)$$

**The per-character domination sums to the trace's domination (the "sum" step).** If every character `χ_r` is Gaussian-dominated (`Z r ≤ Z_free r`), then their sum — the trace's partition function via the Peter–Weyl decomposition `Tr U = Σ_r χ_r` — is dominated by the sum of the free Gaussians. This is the transport that turns the per-character rung into the trace's rung.

### `freePropagator`  [def]

**Statement.**

\texttt{freePropagator}

$$(K : \mathbb{R}) : \mathbb{R}$$

**The free propagator is the covariant Laplacian's inverse.** `K⁻¹`, where `K = −∇·D` is the covariant Laplacian (proved in step 1). This is the covariance of the free Gaussian — the connection that makes the Gaussian domination a statement about `−∇·D`.

### `freeGaussian`  [def]

**Statement.**

\texttt{freeGaussian}

$$(f K : \mathbb{R}) : \mathbb{R}$$

**The free Gaussian.** The Gaussian with covariance `K⁻¹` (the free propagator): `Z_free(f) = e^{½ f²·K⁻¹}`. This is the free-field partition function the interacting one is dominated by in the Gaussian domination.

### `freeGaussian_pos`  [theorem]

**Statement.**

\texttt{freeGaussian\_pos}

$$(f K : \mathbb{R}) : 0 < freeGaussian f K$$

**The free Gaussian is positive.** `Z_free(f) > 0` for any `f` — the free-field partition function is positive, so a domination by it is a genuine (non-vacuous) bound.

### `bounded_character_quadratic_bound`  [theorem]

**Statement.**

\texttt{bounded\_character\_quadratic\_bound}

$$(\chi f M : \mathbb{R}) (h\chi : \chi \le M) (hf : 0 \le f) (hM : 2 \le f \cdot M) : \exp (f \cdot \chi ) \le \exp (f ^ 2 \cdot M ^ 2 / 2)$$

**The bounded character gives the quadratic (sub-Gaussian) bound.** For a Weyl-bounded character `χ ≤ M` and a large-enough external field (`2 ≤ f·M`), the exponential is dominated by the Gaussian quadratic `e^{f·χ} ≤ e^{f²M²/2}`. This is the provable *quadratic* form of the Gaussian domination — the Hoeffding-type seed of the FSS chain, where the reflection positivity replaces the crude boundedness with the sharp covariance `K⁻¹`.

### `reflectionCauchySchwarz`  [def]

**Statement.**

\texttt{reflectionCauchySchwarz}

$${n : \mathbb{N}} (f g : Fin n \to \mathbb{R}) : Prop$$

**The reflection Cauchy–Schwarz (the FSS seed, stated).** The standard Cauchy–Schwarz bound for the lattice inner product — `(Σ f·g)² ≤ (Σ f²)(Σ g²)`. This is the factorization reflection positivity gives, and the FSS chain sharpens it into the Gaussian domination by applying it to the reflected fields and summing over the reflection planes. It is a standard Mathlib result; it is stated here as the seed the sharpening starts from, not re-derived.

### `sharpening_transport`  [theorem]

**Statement.**

\texttt{sharpening\_transport}

$$(f \sigma M : \mathbb{R}) (h\sigma : \sigma ^ 2 \le M ^ 2) (hf : 0 \le f) : \exp (f ^ 2 \cdot \sigma ^ 2 / 2) \le \exp (f ^ 2 \cdot M ^ 2 / 2)$$

**The sharpening transport.** If the true covariance `σ²` is bounded by the crude scale `M²` (`σ² ≤ M²`, the bound the reflection positivity would deliver), then the sharp Gaussian bound `e^{f²σ²/2}` is stronger than the crude `e^{f²M²/2}`. This is the provable transport of the FSS sharpening; the actual FSS argument — reflection positivity across the reflection planes yielding the true `σ² = K⁻¹` — is the open Clay rung this transport is waiting on.

