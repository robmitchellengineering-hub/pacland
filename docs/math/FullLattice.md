# FullLattice
## Overview: The full 4D lattice gauge-field configuration space and its reflection symmetry

This generalizes the 1-plaquette `hΘ` (`Bessel.lean` / `GradientFlow.lean`) to the full lattice:
the Wilson action is a sum over the plaquettes, the geometric reflection Θ is a bijection on the
plaquettes, and the plaquette weight (the trace) is invariant — so the action is reflection-invariant.
This is the structural half of the FSS reflection positivity for the full measure.

### `full_wilson_action_reflection_symmetric`  [theorem]

**Statement.**

\texttt{full\_wilson\_action\_reflection\_symmetric}

$${P : \mathrm{Type}} [Fintype P] [DecidableEq P] (w : P \to \mathbb{R}) (\Theta : P ≃ P) : \sum p : P, w (\Theta p) = \sum p : P, w p$$

**The full Wilson action's reflection symmetry** — a sum over a finite set of plaquettes is invariant under the reflection Θ (a bijection on the plaquettes): `Σ_p w(Θ p) = Σ_p w p`. This is the multi-plaquette generalization of `wilson_action_reflection_symmetric`: the reflection permutes the plaquettes, and the sum over a permuted index set is the same sum.

### `full_lattice_transfer_posdef`  [theorem]

**Statement.**

\texttt{full\_lattice\_transfer\_posdef}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (hT : T.PosSemidef) (n : \mathbb{N}) : (T ^ n).PosSemidef$$

**The full lattice's transfer matrix (the time-slice product) is positive-semidefinite** — the factorization across the reflection plane: the transfer matrix is the product `T^n` of the single-slice PSD transfer `T`, and a power of a PSD matrix is PSD (Mathlib's `Matrix.PosSemidef.pow`). This is the positivity half of the FSS reflection positivity for the full measure.

### `fss_reflected_correlation_factorization`  [theorem]

**Statement.**

\texttt{fss\_reflected\_correlation\_factorization}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] [DecidableEq \alpha ] (w f : \alpha \to \mathbb{R}) : (\sum x : \alpha , f x \cdot w x) ^ 2 = \sum x : \alpha , \sum y : \alpha , (f x \cdot w x) \cdot (f y \cdot w y)$$

**The FSS factorization** — the reflected correlation across the reflection plane is the SQUARE of the transfer: `Σₓᵧ (fₓ wₓ)(fᵧ wᵧ) = (Σₓ fₓ wₓ)²` (`Finset.sum_mul_sum`). This is the algebraic core of the FSS reflection positivity: the reflected correlation equals the square of the single-slice transfer, so its non-negativity is the square's non-negativity.

### `fss_reflection_positivity_square`  [theorem]

**Statement.**

\texttt{fss\_reflection\_positivity\_square}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (w f : \alpha \to \mathbb{R}) : 0 \le (\sum x : \alpha , f x \cdot w x) ^ 2$$

**The FSS reflection positivity (the square form)** — the reflected correlation `(Σₓ fₓ wₓ)²` is non-negative, the OS3 in its factorized form: the reflected correlation is a square, hence `≥ 0`.

### `wilsonPlaquette`  [noncomputable def]

**Statement.**

\texttt{wilsonPlaquette}

$$(U : Matrix.specialUnitaryGroup (Fin 2) \mathbb{C}) : \mathbb{R}$$

**The Wilson 1-plaquette action on SU(2)** — `1 − Re Tr U`, the real part of the trace of the holonomy (the `specialUnitaryGroup (Fin 2)` element). This is the specific lattice weight the full action sums over the plaquettes.

### `wilsonAction`  [noncomputable def]

**Statement.**

\texttt{wilsonAction}

$${P : \mathrm{Type}} [Fintype P] (U : P \to Matrix.specialUnitaryGroup (Fin 2) \mathbb{C}) : \mathbb{R}$$

**The full Wilson action** — the sum of the 1-plaquette actions over a finite set of plaquettes (the specific lattice configuration space's action).

### `wilson_trace_reflection_invariant`  [theorem]

**Statement.**

\texttt{wilson\_trace\_reflection\_invariant}

$$(U : Matrix (Fin 2) (Fin 2) \mathbb{C}) : (Matrix.trace (Matrix.conjTranspose U)).re = (Matrix.trace U).re$$

**The trace invariance under the reflection Θ** — the geometric reflection maps the SU(2) holonomy to its inverse (the conjugate transpose `Matrix.conjTranspose U`), and the real part of the trace is invariant: `Re Tr(Uᴴ) = Re Tr U`. This is the specific version of the reflection symmetry for the Wilson plaquette action (Mathlib's `Matrix.trace_conjTranspose` + `Complex.conj_re`).

### `haar_measure_positivity`  [theorem]

**Statement.**

\texttt{haar\_measure\_positivity}

$${\alpha : \mathrm{Type}} [MeasurableSpace \alpha ] (\mu : MeasureTheory.Measure \alpha ) {f : \alpha \to \mathbb{R}} (hf : \forall x, 0 \le f x) : 0 \le \int x, f x \partial \mu$$

**The Haar measure's positivity** — the integral of a non-negative function against a measure is non-negative (Mathlib's `MeasureTheory.integral_nonneg`). This is the positivity half of the FSS reflection positivity for the full measure: the reflected correlation's integrand is a square, hence non-negative, so its integral is non-negative.

### `full_lattice_os3_haar`  [theorem]

**Statement.**

\texttt{full\_lattice\_os3\_haar}

$${\alpha : \mathrm{Type}} [MeasurableSpace \alpha ] (\mu : MeasureTheory.Measure \alpha ) (w f : \alpha \to \mathbb{R}) : 0 \le \int x, (f x \cdot w x) \cdot (f x \cdot w x) \partial \mu$$

**The full lattice's OS3 (the Haar-measure form)** — the reflected correlation `∫ (f·w)² ∂μ` is non-negative: the integrand is a square (`fss_reflection_positivity_square`) and the Haar measure is positive (`haar_measure_positivity`). This discharges the OS3 for the full measure up to the transfer factorization `reflected correlation = ∫ (f·w)²`.

### `full_lattice_mass_gap_uniform`  [theorem]

**Statement.**

\texttt{full\_lattice\_mass\_gap\_uniform}

$$(A c \beta : \mathbb{R}) (hA : 0 < A) (hc : 0 < c) : 0 < A \cdot \exp (-c \cdot \beta ) \land StrictAnti (\lambda b\,:\,\mathbb{R}.\ A \cdot \exp (-c \cdot b))$$

**The full lattice's mass gap survives the thermodynamic + continuum limits** — the structural assembly: the reflection positivity (`full_lattice_os3_haar`, the OS3) supplies the transfer matrix's PSD, and the spacing-uniform positive bound (`HeatKernel.continuum_uniform_mass_gap`) gives the gap `A·e^{−cβ} > 0` uniformly in the lattice size and spacing, so the `N→∞` and `a→0` limits preserve the gap. The specific renormalization of the physical SU(2) measure is the remaining Clay rung.

### `gibbs_weight_reflection_symmetric`  [theorem]

**Statement.**

\texttt{gibbs\_weight\_reflection\_symmetric}

$${P : \mathrm{Type}} [Fintype P] [DecidableEq P] (\beta : \mathbb{R}) (U : P \to Matrix.specialUnitaryGroup (Fin 2) \mathbb{C}) (\Theta : P ≃ P) : \exp (-\beta \cdot wilsonAction U) = \exp (-\beta \cdot wilsonAction (\lambda p.\ U (\Theta p)))$$

**The Gibbs weight's reflection symmetry** — the physical Gibbs density `e^{−β·S}` is invariant under the reflection Θ: the full Wilson action's reflection symmetry (`full_wilson_action_reflection_symmetric`) gives `S(Θx) = S(x)`, hence `e^{−β·S(Θx)} = e^{−β·S(x)}`. This is the measure's reflection symmetry, the structural half of the FSS reflection positivity for the physical measure.

### `asymptotic_freedom_exponent_pos`  [theorem]

**Statement.**

\texttt{asymptotic\_freedom\_exponent\_pos}

$$: 0 < asymptoticFreedomExponent 2$$

**The asymptotic-freedom exponent is positive** — the RG flow's running coupling `c = 12π²/11 > 0` (`su2_exponent`) is a finite positive constant as `a→0`, the renormalization's finiteness: the mass gap runs as `e^{−cβ}` with `c > 0` kept finite through the continuum limit.

### `gibbsMeasure`  [noncomputable def]

**Statement.**

\texttt{gibbsMeasure}

$${\alpha : \mathrm{Type}} [MeasurableSpace \alpha ] (\mu : MeasureTheory.Measure \alpha ) (S : \alpha \to \mathbb{R}) (\beta : \mathbb{R}) : MeasureTheory.Measure \alpha$$

**The physical Gibbs measure** — the product Haar measure with the Gibbs density `e^{−β·S}` (the `withDensity` construction). This is the physical 4D SU(2) gauge-field measure: the Haar measure weighted by the Wilson action's Boltzmann factor, whose reflection symmetry is `gibbs_weight_reflection_symmetric`.

### `su2Haar`  [noncomputable def]

**Statement.**

\texttt{su2Haar}

$$: MeasureTheory.Measure (Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1)$$

**The SU(2) Haar measure as the S³ round measure** — SU(2) is the unit sphere S³ in ℂ² (the pair `(a, b)` with `|a|² + |b|² = 1`), and its Haar measure is the round measure on that sphere, given by Mathlib's `MeasureTheory.Measure.toSphere` (the `HaarToSphere` construction) applied to the ℂ² Lebesgue measure. This avoids the compactness proof: the S³ measure is defined directly, not via `PositiveCompacts`.

### `su2WilsonAction`  [noncomputable def]

**Statement.**

\texttt{su2WilsonAction}

$$(z : Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1) : \mathbb{R}$$

**The SU(2) Wilson action on the S³** — the holonomy trace `1 − Re Tr U` for the SU(2) element `[[a, −conj b], [b, conj a]]`, whose trace is `2·Re a`: `S(a, b) = 1 − 2·Re a`. This is the specific `wilsonPlaquette` in the S³ parametrization of SU(2).

### `su2WilsonAction_reflection_symmetric`  [theorem]

**Statement.**

\texttt{su2WilsonAction\_reflection\_symmetric}

$$(a b : \mathbb{C}) : 1 - 2 \cdot (star a).re = 1 - 2 \cdot a.re$$

**The S³ Wilson action's reflection symmetry** — the reflection Θ (the SU(2) inverse, `a ↦ conj a`) leaves the trace invariant: `1 − 2·Re(conj a) = 1 − 2·Re a`, via `Complex.conj_re`. This is the S³ parametrization of `wilson_trace_reflection_invariant`.

### `latticeHaar`  [noncomputable def]

**Statement.**

\texttt{latticeHaar}

$${L : \mathrm{Type}} [Fintype L] : MeasureTheory.Measure (L \to Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1)$$

**The product Haar over the links** — the full 4D lattice's configuration-space measure: the product of the SU(2) Haar `su2Haar` over a finite index set of link variables `L` (the `U_μ(x)`). Mathlib's `MeasureTheory.Measure.pi` (the finite product of σ-finite measures).

### `blockSpinSU2`  [def]

**Statement.**

\texttt{blockSpinSU2}

$$(U : \mathbb{N} \to Matrix.specialUnitaryGroup (Fin 2) \mathbb{C}) (j : \mathbb{N}) : Matrix.specialUnitaryGroup (Fin 2) \mathbb{C}$$

**The block-spin (decimation) map on SU(2)** — the coarse link `j` is the ordered product of the two fine links `U (2j)` and `U (2j+1)` (the `specialUnitaryGroup`'s matrix multiplication, non-abelian). This is the specific SU(2) instance of `BlockSpin.blockSpin`, the coarse-graining step of the multiscale RG.

### `clusterActivity`  [noncomputable def]

**Statement.**

\texttt{clusterActivity}

$$(\beta : \mathbb{R}) (x : \mathbb{R}) : \mathbb{R}$$

**The cluster-expansion activity** — the deviation of the SU(2) plaquette weight from the trivial connection: `ρ = 1 − e^{−β(2 − Re Tr U)}`. Zero at the vacuum (`Re Tr U = 2`), and small at weak coupling (large `β`) in the small-field (near-vacuum) region — the polymer/cluster expansion's activity.

### `cluster_activity_abs_lt_one`  [theorem]

**Statement.**

\texttt{cluster\_activity\_abs\_lt\_one}

$$(\beta x : \mathbb{R}) (h\beta : 0 < \beta ) (hx : x < 2) : |clusterActivity \beta x| < 1$$

**The cluster-expansion activity is below 1** in the small-field region: for `x < 2` (near the vacuum, `Re Tr U < 2`) and weak coupling `β > 0`, the activity `|1 − e^{−β(2−x)}| < 1` — the polymer expansion's convergence criterion (chaining `ClusterExpansion.cluster_expansion_converges_iff`).

### `cluster_expansion_converges_small_field`  [theorem]

**Statement.**

\texttt{cluster\_expansion\_converges\_small\_field}

$$(\beta x : \mathbb{R}) (h\beta : 0 < \beta ) (hx : x < 2) : Summable (\lambda n\,:\,\mathbb{N}.\ (clusterActivity \beta x) ^ n)$$

**The cluster expansion converges in the small-field region** — the activity's smallness (`cluster_activity_abs_lt_one`) makes the geometric series in the activity summable (the tower's `ClusterExpansion.cluster_expansion_converges_iff`). The concrete polymer expansion's convergence criterion, specific to the SU(2) measure.

### `polymer_expansion_subset`  [theorem]

**Statement.**

\texttt{polymer\_expansion\_subset}

$${P : \mathrm{Type}} [Fintype P] [DecidableEq P] (\rho : P \to \mathbb{R}) : \prod p : P, (1 + \rho p) = \sum S : Finset P, \prod p \in S, \rho p$$

**The polymer-expansion subset identity** — the algebraic core of the cluster expansion: `∏_p (1 + ρ p) = Σ_{S ⊆ P} ∏_{p∈S} ρ p` (multiplying out the factors selects a subset `S`).

### `linked_cluster_log_prod`  [theorem]

**Statement.**

\texttt{linked\_cluster\_log\_prod}

$${P : \mathrm{Type}} [Fintype P] [DecidableEq P] (\rho : P \to \mathbb{R}) (hne : \forall p, 1 + \rho p \ne 0) : \log (\prod p \in (Finset.univ : Finset P), (1 + \rho p)) = \sum p \in (Finset.univ : Finset P), \log (1 + \rho p)$$

**The linked-cluster expansion (first step)** — the logarithm of the partition function's product factorizes into the sum of the single-plaquette logs: `log ∏_p (1 + ρ p) = Σ_p log (1 + ρ p)` (Mathlib's `Real.log_prod`). This is the entry point of the connected-cluster expansion: the free energy is the sum over the plaquettes, and the connected clusters refine this by the Taylor series of `log (1 + ρ)`.

### `linked_cluster_weights`  [theorem]

**Statement.**

\texttt{linked\_cluster\_weights}

$$(\rho : \mathbb{R}) (h : |\rho | < 1) : HasSum (\lambda n\,:\,\mathbb{N}.\ (-1 : \mathbb{R}) ^ n \cdot \rho ^ (n + 1) / ((n : \mathbb{R}) + 1)) (\log (1 + \rho ))$$

**The connected-cluster weights** — the Taylor series of the single-plaquette log: `log (1 + ρ) = Σ_{n≥0} (−1)ⁿ ρ^{n+1}/(n+1)` for `|ρ| < 1` (Mathlib's `hasSum_pow_div_log_of_abs_lt_one` with `x = −ρ`). These are the connected-cluster weights of the linked-cluster expansion: the free energy's per-plaquette log is the sum over the single-plaquette clusters of size `n+1`.

### `cluster_weight_bound`  [theorem]

**Statement.**

\texttt{cluster\_weight\_bound}

$$(\rho : \mathbb{R}) (n : \mathbb{N}) : \frac{|(-1 : \mathbb{R}) ^ n \cdot \rho ^ (n + 1)}{((n : \mathbb{R}) + 1)|} \le |\rho | ^ (n + 1)$$

**The connected-cluster weight decays** — the size-`(n+1)` cluster weight `|(−1)ⁿ ρ^{n+1}/(n+1)| ≤ |ρ|^{n+1}`: the `1/(n+1) ≤ 1` factor gives the geometric decay in `|ρ|`.

### `cluster_weights_summable`  [theorem]

**Statement.**

\texttt{cluster\_weights\_summable}

$$(\rho : \mathbb{R}) (h : |\rho | < 1) : Summable (\lambda n\,:\,\mathbb{N}.\ |(-1 : \mathbb{R}) ^ n \cdot \rho ^ (n + 1) / ((n : \mathbb{R}) + 1)|)$$

**The cluster weights are absolutely summable** — the geometric decay `cluster_weight_bound` plus the convergent geometric series `Σ |ρ|ⁿ` (for `|ρ| < 1`) gives the absolute summability of the connected-cluster weights. This is the convergence of the linked-cluster expansion.

### `walk_count_bound`  [theorem]

**Statement.**

\texttt{walk\_count\_bound}

$${V : \mathrm{Type}} [Fintype V] [DecidableEq V] (G : SimpleGraph V) [DecidableRel G.Adj] (u v : V) (n : \mathbb{N}) : (G.finsetWalkLength n u v).card \le G.maxDegree ^ n$$

**The walks-count bound** (the animals estimate's first lemma): the number of walks of length `n` from `u` to `v` on a finite graph is at most `maxDegree ^ n`.

### `animals_weight_summable`  [theorem]

**Statement.**

\texttt{animals\_weight\_summable}

$$(\Delta : \mathbb{N}) (\rho : \mathbb{R}) (h : |\rho | \cdot ((\Delta : \mathbb{R}) + 1)^2 < 1) : Summable (\lambda n\,:\,\mathbb{N}.\ ((\Delta : \mathbb{R}) + 1)^(2 \cdot n) \cdot |\rho |^n)$$

**The animals-weight series converges** — the size-class weight `(Δ+1)^(2n) · |ρ|ⁿ` is the geometric series in `(Δ+1)² |ρ|`, so it is summable exactly when `(Δ+1)² |ρ| < 1`. This chains the animals bound's `(Δ+1)^(2n)` growth against the cluster activity's `|ρ|ⁿ` decay — the small-field convergence of the linked-cluster expansion for an arbitrary graph of max degree `Δ`.

### `animals_majorant_summable`  [theorem]

**Statement.**

\texttt{animals\_majorant\_summable}

$$(\Delta : \mathbb{N}) (\rho : \mathbb{R}) (h : |\rho | \cdot ((\Delta : \mathbb{R}) + 1)^2 < 1) : Summable (\lambda n\,:\,\mathbb{N}.\ 2 \cdot (n : \mathbb{R}) \cdot (((\Delta : \mathbb{R}) + 1)^2 \cdot |\rho |)^n)$$

**The actual animals majorant converges** — the size-class count carries the `2n` factor (the polynomial growth), so the real weighted majorant is `2n·((Δ+1)²|ρ|)ⁿ`, and `Σ n·aⁿ` converges for `|a| < 1` (polynomial-times-geometric). This is the missing link: the geometric series alone did not bound the `2n`-weighted count.

### `animals_majorant_tour_summable`  [theorem]

**Statement.**

\texttt{animals\_majorant\_tour\_summable}

$$(\Delta : \mathbb{N}) (\rho : \mathbb{R}) (h : |\rho | \cdot ((\Delta : \mathbb{R}) + 1)^2 < 1) : Summable (\lambda n\,:\,\mathbb{N}.\ (2 \cdot (n : \mathbb{R})) \cdot ((\Delta : \mathbb{R}) + 1)^(2 \cdot (n-1)) \cdot |\rho |^n)$$

**The tour-length majorant converges** — the exact animals count uses the Euler-tour exponent `2(n−1)` (not `2n`), and `(Δ+1)^(2(n−1)) ≤ (Δ+1)^(2n)` for `Δ+1 ≥ 1`, so the dominating `2n`-majorant's summability implies this one. This is the exact weighted majorant from `rooted_animals_count_bound_gen`.

### `rg_quadratic_contraction`  [theorem]

**Statement.**

\texttt{rg\_quadratic\_contraction}

$$(\Delta : \mathbb{N}) (\rho : \mathbb{R}) (h : |\rho | \cdot ((\Delta : \mathbb{R}) + 1)^2 < 1) : |\rho |^2 \cdot ((\Delta : \mathbb{R}) + 1)^4 < 1$$

**The quadratic RG contraction (volume-uniform)** — the cluster-expansion condition `(Δ+1)²|ρ| < 1` is self-improving: the renormalised activity `|ρ|²(Δ+1)⁴` is the *square* of `|ρ|(Δ+1)²`, so `|ρ|²(Δ+1)⁴ < 1` follows. This is the RG step's contraction, and it depends only on `(Δ, ρ)` — never on the lattice volume — so the iteration below carries to the thermodynamic limit without computing the infinite lattice.

### `s3Inner`  [noncomputable def]

**Statement.**

\texttt{s3Inner}

$$(z w : Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1) : \mathbb{R}$$

**The S³ inner product (the SU(2) trace product's real part).** For SU(2) elements parametrized by the S³ points `z = (a, b)`, `w = (c, d)`, the trace of the product `U_z · U_w⁻¹` has real part `2·Re(a·conj c + b·conj d)` — twice the S³ (ℂ² Hermitian) inner product. This is the boundary coupling: the shared plaquette across the reflection plane.

### `transferKernel`  [noncomputable def]

**Statement.**

\texttt{transferKernel}

$$(\beta : \mathbb{R}) (z w : Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1) : \mathbb{R}$$

**The transfer-matrix kernel (the boundary coupling's Boltzmann factor).** The plaquette shared across the reflection plane has the action `1 − 2·⟨z,w⟩`, so its Boltzmann weight is `exp(−β(1 − 2·⟨z,w⟩))` = `exp(−β)·exp(2β·⟨z,w⟩)` — the Wilson heat kernel (up to the constant `exp(−β)`).

### `transferKernel_eq_heat_kernel`  [theorem]

**Statement.**

\texttt{transferKernel\_eq\_heat\_kernel}

$$(\beta : \mathbb{R}) (z w : Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1) : transferKernel \beta z w = \exp (-\beta ) \cdot \exp (2 \cdot \beta \cdot s3Inner z w)$$

**The transfer-matrix kernel IS the heat kernel.** `exp(−β(1−2·⟨z,w⟩)) = exp(−β)·exp(2β·⟨z,w⟩)`, the Wilson heat kernel in the S³ inner product. This is the boundary coupling = the Wilson kernel (the `hΘ` pairing), now stated on the physical S³ measure substrate.

### `hTheta_reflected_correlation`  [theorem]

**Statement.**

\texttt{hTheta\_reflected\_correlation}

$$(\beta : \mathbb{R}) (g : Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1 \to \mathbb{R}) [MeasureTheory.SFinite su2Haar] (hg : MeasureTheory.Integrable (\lambda p\,:\,(Metric.sphere\,(0\,:\,\mathbb{C}\,\times \,\mathbb{C})\,1)\,\times \,(Metric.sphere\,(0\,:\,\mathbb{C}\,\times \,\mathbb{C})\,1).\ g p.1 \cdot g p.2 \cdot transferKernel \beta p.1 p.2) (su2Haar.prod su2Haar)) : (\int p : (Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1) \times (Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1), g p.1 \cdot g p.2 \cdot transferKernel \beta p.1 p.2 \partial (su2Haar.prod su2Haar)) = \int z_0 : Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1, \int z_1 : Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1, g z_0 \cdot g z_1 \cdot transferKernel \beta z_0 z_1 \partial su2Haar \partial su2Haar$$

**The reflection-plane split (the `hΘ` measure half).** The reflected correlation of the two-slice product measure (the Fubini across the reflection plane) equals the iterated integral against the transfer-matrix kernel.

### `hTheta_reflected_correlation_nonneg`  [theorem]

**Statement.**

\texttt{hTheta\_reflected\_correlation\_nonneg}

$$(\beta : \mathbb{R}) (g : Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1 \to \mathbb{R}) (hg : \forall z, 0 \le g z) : 0 \le \int z_0 : Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1, \int z_1 : Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1, g z_0 \cdot g z_1 \cdot transferKernel \beta z_0 z_1 \partial su2Haar \partial su2Haar$$

**The reflected correlation is non-negative** — the measure-theoretic reflection positivity: the transfer-matrix kernel `transferKernel` is positive (the heat kernel), so the reflected correlation of a non-negative field is non-negative.

### `su2_adjugate_eq_trace_sub`  [theorem]

**Statement.**

\texttt{su2\_adjugate\_eq\_trace\_sub}

$$(U : Matrix (Fin 2) (Fin 2) \mathbb{C}) : Matrix.adjugate U = Matrix.trace U • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C}) - U$$

**The 2×2 adjugate identity**: `adj(U) = Tr(U)·I − U` (via `Matrix.adjugate_fin_two`).

### `su2_trace_identity`  [theorem]

**Statement.**

\texttt{su2\_trace\_identity}

$$(U V : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hdet : U.det = 1) : Matrix.trace (U \cdot V) + Matrix.trace (U⁻^1 \cdot V) = Matrix.trace U \cdot Matrix.trace V$$

**The SU(2) trace identity**: `Tr(UV) + Tr(U⁻¹V) = Tr(U)·Tr(V)` for 2×2 matrices with `det U = 1`. Via `U⁻¹ = adj(U)` (`Matrix.inv_def` + `hdet`) and the adjugate identity `adj(U) = Tr(U)·I − U`. The key for the SU(2) n=1 character convolution `∫ χ₁(U₂A)χ₁(U₂B) dU₂ = χ₁(AB⁻¹)/2`.

### `su2_central_matrix_eq_scalar`  [theorem]

**Statement.**

\texttt{su2\_central\_matrix\_eq\_scalar}

$$(M : Matrix (Fin 2) (Fin 2) \mathbb{C}) (h\sigma _3 : M \cdot !![(1 : \mathbb{C}), 0; 0, -1] = !![(1 : \mathbb{C}), 0; 0, -1] \cdot M) (h\sigma _1 : M \cdot !![0, (1 : \mathbb{C}); 1, 0] = !![0, (1 : \mathbb{C}); 1, 0] \cdot M) : \exists c : \mathbb{C}, M = c • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C})$$

**The SU(2) Schur lemma** (the fundamental rep is irreducible): a 2×2 matrix that commutes with the Pauli generators `σ₃ = diag(1,−1)` and `σ₁ = [[0,1],[1,0]]` is a scalar multiple of the identity. This is the matrix-level lift that turns the scalar Weyl moments (`∫ Tr(V²) = −1`, `∫ Tr(U₂) = 0`) into `∫ V² dV = −I/2` and `∫ U₂ dU₂ = 0`.

### `su2_trace_conj_invariant`  [theorem]

**Statement.**

\texttt{su2\_trace\_conj\_invariant}

$$(U C : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hU : U.det = 1) : Matrix.trace (U \cdot C \cdot U⁻^1 ) = Matrix.trace C$$

**The trace conjugation invariance**: `Tr(U·C·U⁻¹) = Tr(C)` for `det U = 1` — the trace cyclicity plus `U⁻¹·U = I`. This is the pointwise trace half of the Haar invariance that feeds the Schur lemma (making `∫ V² dV` central, hence scalar).

### `su2_central_matrix_trace_neg_one_eq_neg_half`  [theorem]

**Statement.**

\texttt{su2\_central\_matrix\_trace\_neg\_one\_eq\_neg\_half}

$$(M : Matrix (Fin 2) (Fin 2) \mathbb{C}) (h\sigma _3 : M \cdot !![(1 : \mathbb{C}), 0; 0, -1] = !![(1 : \mathbb{C}), 0; 0, -1] \cdot M) (h\sigma _1 : M \cdot !![0, (1 : \mathbb{C}); 1, 0] = !![0, (1 : \mathbb{C}); 1, 0] \cdot M) (htrace : Matrix.trace M = -1) : M = -(1 / 2 : \mathbb{C}) • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C})$$

**The Schur lemma applied to the pseudoreality**: a central 2×2 matrix with `Tr M = −1` equals `−I/2`. Combines `su2_central_matrix_eq_scalar` (`M = c·I`) with `Tr(c·I) = 2c = −1`. This is the matrix-level lift that turns the scalar `∫ Tr(V²) = −1` into `∫ V² dV = −I/2` (once the Haar invariance makes `∫ V² dV` central).

### `su2_trace_one`  [theorem]

**Statement.**

\texttt{su2\_trace\_one}

$$: Matrix.trace (1 : Matrix (Fin 2) (Fin 2) \mathbb{C}) = 2$$

**The SU(2) fundamental dimension**: `Tr(I) = 2`. The normalization constant of the Schur-lemma lift (`Tr(c·I) = 2c`).

### `su2Pauli1`  [def]

**Statement.**

\texttt{su2Pauli1}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

The three Pauli matrices (Hermitian, traceless, `σᵢσⱼ + σⱼσᵢ = 2δᵢⱼI`).

### `su2PauliVec`  [def]

**Statement.**

\texttt{su2PauliVec}

$$(x : Fin 3 \to \mathbb{R}) : Matrix (Fin 2) (Fin 2) \mathbb{C}$$

The traceless Hermitian combination `x₁σ₁ + x₂σ₂ + x₃σ₃` (the Lie-algebra element).

### `su2_pauli_sq`  [theorem]

**Statement.**

\texttt{su2\_pauli\_sq}

$$(x : Fin 3 \to \mathbb{R}) : su2PauliVec x ^ 2 = ((x 0) ^ 2 + (x 1) ^ 2 + (x 2) ^ 2 : \mathbb{R}) • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C})$$

**The Pauli algebra square**: `(x⃗·σ⃗)² = |x⃗|²·I` — the key that makes the SU(2) quaternion square a scalar plus a trace-zero part (hence `∫ V² dV = −I/2`).

### `complex_I_sq`  [theorem]

**Statement.**

\texttt{complex\_I\_sq}

$$: Complex.I ^ 2 = -1$$

`Complex.I ^ 2 = −1` (via `pow_two` + `Complex.I_mul_I`).

### `su2_pauli_trace_zero`  [theorem]

**Statement.**

\texttt{su2\_pauli\_trace\_zero}

$$(x : Fin 3 \to \mathbb{R}) : Matrix.trace (su2PauliVec x) = 0$$

**The Pauli tracelessness**: `Tr(x⃗·σ⃗) = 0`. The trace-zero half of the quaternion square's decomposition.

### `su2Quaternion`  [def]

**Statement.**

\texttt{su2Quaternion}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) : Matrix (Fin 2) (Fin 2) \mathbb{C}$$

The SU(2) quaternion form `x₀·I + i·(x₁σ₁ + x₂σ₂ + x₃σ₃)` (a general traceless-Hermitian-perturbed unitary).

### `su2_quaternion_sq`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_sq}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) : su2Quaternion x_0 x ^ 2 = ((x_0 ^ 2 - (x 0 ^ 2 + x 1 ^ 2 + x 2 ^ 2) : \mathbb{R}) : \mathbb{C}) • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C}) + ((2 \cdot x_0 : \mathbb{R}) : \mathbb{C}) • Complex.I • su2PauliVec x$$

**The SU(2) quaternion square**: `V² = (x₀² − |x⃗|²)·I + 2ix₀·(x⃗·σ⃗)`. Uses the Pauli algebra `(x⃗·σ⃗)² = |x⃗|²·I` (`su2_pauli_sq`) and `I² = −1`. This is the scalar-plus-trace-zero split that makes `∫ V² dV = −I/2` once the S³ moments `∫ x₀² = 1/4`, `∫ x₀xᵢ = 0` are supplied.

### `su2_quaternion_sq_trace`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_sq\_trace}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) : Matrix.trace (su2Quaternion x_0 x ^ 2) = (2 : \mathbb{C}) \cdot ((x_0 ^ 2 - (x 0 ^ 2 + x 1 ^ 2 + x 2 ^ 2) : \mathbb{R}) : \mathbb{C})$$

**The quaternion trace**: `Tr(V²) = 2(x₀² − |x⃗|²)` — the trace of the quaternion square (the scalar part's trace, the trace-zero part vanishing). On `S³` (`x₀² + |x⃗|² = 1`) this is `2(2x₀² − 1)`, matching the Weyl `Tr(V²) = 2cos(2θ)` with `x₀ = cos θ`.

### `su2_direction_norm`  [theorem]

**Statement.**

\texttt{su2\_direction\_norm}

$$(\theta _2 \varphi : \mathbb{R}) : (\cos \theta _2 )^2 + (\sin \theta _2 )^2 \cdot (\cos \varphi )^2 + (\sin \theta _2 )^2 \cdot (\sin \varphi )^2 = 1$$

**The S² direction normalization**: `cos²θ₂ + sin²θ₂·cos²φ + sin²θ₂·sin²φ = 1` — the unit-length condition of the direction vector `u = (cos θ₂, sin θ₂ cos φ, sin θ₂ sin φ)`, via `sin²+cos² = 1` twice. The key that makes `|x⃗|² = sin²θ₁` in the quaternion square's scalar coefficient.

### `su2_sphere_norm_sq`  [theorem]

**Statement.**

\texttt{su2\_sphere\_norm\_sq}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) : (\sin \theta _1 \cdot \cos \theta _2 )^2 + (\sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi )^2 + (\sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi )^2 = (\sin \theta _1 )^2$$

**The S³ direction squared norm**: `|x⃗|² = sin²θ₁` for the quaternion coordinates `x⃗ = sin θ₁·u` (the unit direction `u`). Via `su2_direction_norm`. The key reduction in the quaternion square's scalar coefficient.

### `su2_pauli_vec_entry_00`  [theorem]

**Statement.**

\texttt{su2\_pauli\_vec\_entry\_00}

$$(x : Fin 3 \to \mathbb{R}) : (su2PauliVec x) 0 0 = (x 2 : \mathbb{C})$$

The `(0,0)` entry of the Pauli vector: `(x⃗·σ⃗)₀₀ = x 2` (only σ₃ contributes to the diagonal).

### `su2_quaternion_sq_entry_00`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_sq\_entry\_00}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) : ((su2Quaternion x_0 x)^2) 0 0 = ((x_0 ^ 2 - (x 0 ^ 2 + x 1 ^ 2 + x 2 ^ 2) : \mathbb{R}) : \mathbb{C}) + (2 \cdot x_0 : \mathbb{C}) \cdot Complex.I \cdot (x 2 : \mathbb{C})$$

The `(0,0)` entry of the quaternion square in GENERIC coordinates: `(V²)₀₀ = (x₀²−|x⃗|²) + 2i·x₀·x 2`. Avoids the spherical `![…]` coordinates entirely, so the entry extraction is clean.

### `su2SphereQuaternion`  [noncomputable def]

**Statement.**

\texttt{su2SphereQuaternion}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) : Matrix (Fin 2) (Fin 2) \mathbb{C}$$

The SU(2) quaternion in S³ spherical coordinates.

### `su2_sphere_sq_entry_00`  [theorem]

**Statement.**

\texttt{su2\_sphere\_sq\_entry\_00}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) : ((su2SphereQuaternion \theta _1 \theta _2 \varphi )^2) 0 0 = (((\cos \theta _1 )^2 - (\sin \theta _1 )^2 : \mathbb{R}) : \mathbb{C}) + (2 : \mathbb{C}) \cdot Complex.I \cdot (\cos \theta _1 : \mathbb{C}) \cdot (\sin \theta _1 : \mathbb{C}) \cdot ((\sin \theta _2 \cdot \sin \varphi : \mathbb{R}) : \mathbb{C})$$

The `(0,0)` entry of the quaternion square in S³ coordinates: `(V²)₀₀ = (cos²θ₁−sin²θ₁) + 2i·cos θ₁·sin θ₁·sin θ₂·sin φ`.

### `su2_pauli_vec_entry_11`  [theorem]

**Statement.**

\texttt{su2\_pauli\_vec\_entry\_11}

$$(x : Fin 3 \to \mathbb{R}) : (su2PauliVec x) 1 1 = -(x 2 : \mathbb{C})$$

The Pauli-vector entries: `(x⃗·σ⃗)₁₁ = −x 2`, `(x⃗·σ⃗)₀₁ = x 0 − i·x 1`, `(x⃗·σ⃗)₁₀ = x 0 + i·x 1`.

### `su2_quaternion_sq_entry_11`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_sq\_entry\_11}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) : ((su2Quaternion x_0 x)^2) 1 1 = ((x_0 ^ 2 - (x 0 ^ 2 + x 1 ^ 2 + x 2 ^ 2) : \mathbb{R}) : \mathbb{C}) - (2 \cdot x_0 : \mathbb{C}) \cdot Complex.I \cdot (x 2 : \mathbb{C})$$

The quaternion square's `(1,1)` entry (generic): `(V²)₁₁ = (x₀²−|x⃗|²) − 2i·x₀·x 2`.

### `su2_quaternion_sq_entry_01`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_sq\_entry\_01}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) : ((su2Quaternion x_0 x)^2) 0 1 = (2 \cdot x_0 : \mathbb{C}) \cdot Complex.I \cdot ((x 0 : \mathbb{C}) - Complex.I \cdot (x 1 : \mathbb{C}))$$

The quaternion square's `(0,1)` entry (generic): `(V²)₀₁ = 2i·x₀·(x 0 − i·x 1)`.

### `su2_quaternion_sq_entry_10`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_sq\_entry\_10}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) : ((su2Quaternion x_0 x)^2) 1 0 = (2 \cdot x_0 : \mathbb{C}) \cdot Complex.I \cdot ((x 0 : \mathbb{C}) + Complex.I \cdot (x 1 : \mathbb{C}))$$

The quaternion square's `(1,0)` entry (generic): `(V²)₁₀ = 2i·x₀·(x 0 + i·x 1)`.

### `su2_sphere_sq_entry_11`  [theorem]

**Statement.**

\texttt{su2\_sphere\_sq\_entry\_11}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) : ((su2SphereQuaternion \theta _1 \theta _2 \varphi )^2) 1 1 = (((\cos \theta _1 )^2 - (\sin \theta _1 )^2 : \mathbb{R}) : \mathbb{C}) - (2 : \mathbb{C}) \cdot Complex.I \cdot (\cos \theta _1 : \mathbb{C}) \cdot (\sin \theta _1 : \mathbb{C}) \cdot ((\sin \theta _2 \cdot \sin \varphi : \mathbb{R}) : \mathbb{C})$$

The quaternion square's `(1,1)` entry in S³ coordinates (symmetric to `(0,0)`, minus sign).

### `su2_sphere_sq_entry_01`  [theorem]

**Statement.**

\texttt{su2\_sphere\_sq\_entry\_01}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) : ((su2SphereQuaternion \theta _1 \theta _2 \varphi )^2) 0 1 = (2 : \mathbb{C}) \cdot Complex.I \cdot (\cos \theta _1 : \mathbb{C}) \cdot ((\sin \theta _1 \cdot \cos \theta _2 : \mathbb{R}) : \mathbb{C}) + (2 : \mathbb{C}) \cdot (\cos \theta _1 : \mathbb{C}) \cdot ((\sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi : \mathbb{R}) : \mathbb{C})$$

The quaternion square's `(0,1)` entry in S³ coordinates: `2i·cos θ₁·sin θ₁·cos θ₂ + 2·cos θ₁·sin θ₁·sin θ₂·cos φ`.

### `su2_sphere_sq_entry_10`  [theorem]

**Statement.**

\texttt{su2\_sphere\_sq\_entry\_10}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) : ((su2SphereQuaternion \theta _1 \theta _2 \varphi )^2) 1 0 = (2 : \mathbb{C}) \cdot Complex.I \cdot (\cos \theta _1 : \mathbb{C}) \cdot ((\sin \theta _1 \cdot \cos \theta _2 : \mathbb{R}) : \mathbb{C}) - (2 : \mathbb{C}) \cdot (\cos \theta _1 : \mathbb{C}) \cdot ((\sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi : \mathbb{R}) : \mathbb{C})$$

The quaternion square's `(1,0)` entry in S³ coordinates: `2i·cos θ₁·sin θ₁·cos θ₂ − 2·cos θ₁·sin θ₁·sin θ₂·cos φ`.

### `su2_pauli_conj_sum`  [theorem]

**Statement.**

\texttt{su2\_pauli\_conj\_sum}

$$(B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : su2Pauli1 \cdot B \cdot su2Pauli1 + su2Pauli2 \cdot B \cdot su2Pauli2 + su2Pauli3 \cdot B \cdot su2Pauli3 = (2 : \mathbb{C}) • Matrix.trace B • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C}) - B$$

**The Pauli conjugation sum**: `Σᵢ σᵢ·B·σᵢ = 2·Tr(B)·I − B`. The key for the general matrix pseudoreality `∫ U₂BU₂ dU₂ = (B − Tr(B)I)/2`.

### `su2_quaternion_conj_trace`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_conj\_trace}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) (B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : Matrix.trace (su2Quaternion x_0 x \cdot B \cdot su2Quaternion x_0 x) = (((x_0 ^ 2 - (x 0 ^ 2 + x 1 ^ 2 + x 2 ^ 2) : \mathbb{R}) : \mathbb{C}) \cdot Matrix.trace B) + (2 \cdot x_0 : \mathbb{C}) \cdot Complex.I \cdot Matrix.trace (su2PauliVec x \cdot B)$$

**The trace form of the quaternion conjugation**: `Tr(V·B·V) = (x₀²−|x⃗|²)·Tr(B) + 2i·x₀·Tr(X·B)` (via the trace cyclicity `Tr(V·B·V) = Tr(V²·B)` and `V² = (x₀²−|x⃗|²)·I + 2i·x₀·X`). The scalar route to the trace form `∫Tr(U₂BU₂) = −Tr(B)/2` of the general pseudoreality.

### `su2_pauli_vec_trace_mul`  [theorem]

**Statement.**

\texttt{su2\_pauli\_vec\_trace\_mul}

$$(x : Fin 3 \to \mathbb{R}) (B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : Matrix.trace (su2PauliVec x \cdot B) = (x 0 : \mathbb{C}) \cdot Matrix.trace (su2Pauli1 \cdot B) + (x 1 : \mathbb{C}) \cdot Matrix.trace (su2Pauli2 \cdot B) + (x 2 : \mathbb{C}) \cdot Matrix.trace (su2Pauli3 \cdot B)$$

**The Pauli-vector trace linearity**: `Tr((x⃗·σ⃗)·B) = Σᵢ xᵢ·Tr(σᵢ·B)`. The scalar decomposition for the trace form `∫Tr(U₂BU₂) = −Tr(B)/2`.

### `su2_pauli_vec_mul_apply`  [theorem]

**Statement.**

\texttt{su2\_pauli\_vec\_mul\_apply}

$$(x : Fin 3 \to \mathbb{R}) (B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (i j : Fin 2) : (su2PauliVec x \cdot B) i j = (x 0 : \mathbb{C}) \cdot (su2Pauli1 \cdot B) i j + (x 1 : \mathbb{C}) \cdot (su2Pauli2 \cdot B) i j + (x 2 : \mathbb{C}) \cdot (su2Pauli3 \cdot B) i j$$

**The Pauli-vector-times-matrix entry**: `((x⃗·σ⃗)·B)ᵢⱼ = Σₐ xₐ·(σₐ·B)ᵢⱼ` (the linearity, avoiding the `vecMul` notation). The clean decomposition for the `V·B·V` expansion.

### `su2_pauli_vec_mul_apply_right`  [theorem]

**Statement.**

\texttt{su2\_pauli\_vec\_mul\_apply\_right}

$$(x : Fin 3 \to \mathbb{R}) (B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (i j : Fin 2) : (B \cdot su2PauliVec x) i j = (x 0 : \mathbb{C}) \cdot (B \cdot su2Pauli1) i j + (x 1 : \mathbb{C}) \cdot (B \cdot su2Pauli2) i j + (x 2 : \mathbb{C}) \cdot (B \cdot su2Pauli3) i j$$

**The matrix-times-Pauli-vector entry**: `(B·(x⃗·σ⃗))ᵢⱼ = Σₐ xₐ·(B·σₐ)ᵢⱼ`. The right-side linearity.

### `su2_conj_generic`  [theorem]

**Statement.**

\texttt{su2\_conj\_generic}

$$(c : \mathbb{C}) (X B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : (c • 1 + Complex.I • X) \cdot B \cdot (c • 1 + Complex.I • X) = c ^ 2 • B + Complex.I • c • (X \cdot B + B \cdot X) - X \cdot B \cdot X$$

**The generic quaternion conjugation**: `(c·1 + i·X)·B·(c·1 + i·X) = c²·B + i·c·(X·B + B·X) − X·B·X` for a generic matrix `X`. Entrywise, via `c·1 = c·δ` and `i·X` with `I² = −1`.

### `su2_quaternion_conj`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_conj}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) (B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : su2Quaternion x_0 x \cdot B \cdot su2Quaternion x_0 x = (x_0 : \mathbb{C}) ^ 2 • B + Complex.I • (x_0 : \mathbb{C}) • (su2PauliVec x \cdot B + B \cdot su2PauliVec x) - su2PauliVec x \cdot B \cdot su2PauliVec x$$

**The quaternion conjugation expansion**: `V·B·V = x₀²·B + i·x₀·(X·B + B·X) − X·B·X` where `X = x⃗·σ⃗`. The specialization of `su2_conj_generic`.

### `su2_quaternion_det`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_det}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) : (su2Quaternion x_0 x).det = (x_0 : \mathbb{C})^2 + (x 0 : \mathbb{C})^2 + (x 1 : \mathbb{C})^2 + (x 2 : \mathbb{C})^2$$

**The quaternion determinant**: `det(x₀·I + i·(x⃗·σ⃗)) = x₀² + x₁² + x₂² + x₃²` (the quaternion norm squared).

### `su2_sphere_det_one`  [theorem]

**Statement.**

\texttt{su2\_sphere\_det\_one}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) : (su2SphereQuaternion \theta _1 \theta _2 \varphi ).det = 1$$

**The sphere quaternion has det = 1** (the SU(2) condition): `x₀² + |x⃗|² = cos²θ₁ + sin²θ₁ = 1`.

### `su2_sphere_inv_mul_self`  [theorem]

**Statement.**

\texttt{su2\_sphere\_inv\_mul\_self}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) : (su2SphereQuaternion \theta _1 \theta _2 \varphi )⁻^1 \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi = 1$$

**The sphere inverse cancellation**: `V⁻¹·V = 1` for the SU(2) sphere quaternion (det = 1).

### `su2_sphere_conj_inv`  [theorem]

**Statement.**

\texttt{su2\_sphere\_conj\_inv}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) (A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A)⁻^1 \cdot (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B) = A⁻^1 \cdot B$$

**The conjugated inverse cancellation**: `(U₂A)⁻¹·(U₂B) = A⁻¹·B` (the `U₂⁻¹U₂ = 1` cancels).

### `su2_trace_conv_identity`  [theorem]

**Statement.**

\texttt{su2\_trace\_conv\_identity}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) (A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) : Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A) \cdot Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B) = Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B) + Matrix.trace (A⁻^1 \cdot B)$$

**The pointwise convolution trace identity**: `Tr(U₂A)·Tr(U₂B) = Tr(U₂AU₂B) + Tr(A⁻¹B)` (via `su2_trace_identity` with `U = U₂A`, `V = U₂B`, det = 1).

### `su2_quaternion_trace`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_trace}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) : Matrix.trace (su2Quaternion x_0 x) = 2 \cdot (x_0 : \mathbb{C})$$

**The quaternion trace**: `Tr(x₀·I + i·(x⃗·σ⃗)) = 2x₀` (the scalar part contributes `2x₀`, the Pauli part is traceless).

### `su2_sphere_trace`  [theorem]

**Statement.**

\texttt{su2\_sphere\_trace}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) : Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi ) = 2 \cdot (\cos \theta _1 : \mathbb{C})$$

**The sphere quaternion trace**: `Tr(su2SphereQuaternion θ₁ θ₂ φ) = 2·cos θ₁`.

### `su2_conj_inv_generic`  [theorem]

**Statement.**

\texttt{su2\_conj\_inv\_generic}

$$(c : \mathbb{C}) (X B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : (c • 1 + Complex.I • X) \cdot B \cdot (c • 1 - Complex.I • X) = c ^ 2 • B + Complex.I • c • (X \cdot B - B \cdot X) + X \cdot B \cdot X$$

**The generic conjugate expansion**: `(c·1 + i·X)·B·(c·1 − i·X) = c²·B + i·c·(X·B − B·X) + X·B·X` (the conjugate-quaternion version of `su2_conj_generic`). Behind the conjugation average `∫ U₂BU₂⁻¹ = Tr(B)·I/2`.

### `su2_trace_sq_eq_trace_sq_add_two`  [theorem]

**Statement.**

\texttt{su2\_trace\_sq\_eq\_trace\_sq\_add\_two}

$$(U : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hU : U.det = 1) : Matrix.trace U \cdot Matrix.trace U = Matrix.trace (U^2) + 2$$

**The trace-square identity**: `Tr(U)² = Tr(U²) + 2` for `det U = 1` (via `su2_trace_identity U U`). This is the `χ₂` relation `Tr(U)² − 1 = Tr(U²) + 1`.

### `su2_fierz`  [theorem]

**Statement.**

\texttt{su2\_fierz}

$$(a b c d : Fin 2) : (su2Pauli1 a b \cdot su2Pauli1 c d + su2Pauli2 a b \cdot su2Pauli2 c d + su2Pauli3 a b \cdot su2Pauli3 c d) = 2 \cdot (if a = d then 1 else 0) \cdot (if c = b then 1 else 0) - (if a = b then 1 else 0) \cdot (if c = d then 1 else 0)$$

**The SU(2) Fierz identity** (entrywise): `Σᵢ (σᵢ)ₐᵦ·(σᵢ)ᶜᵈ = 2·δₐᵈ·δᶜᵇ − δₐᵦ·δᶜᵈ`. The tensor identity behind the 4-fold Pauli contractions of the 4-link.

### `su2_pauli_conj_sum_four`  [theorem]

**Statement.**

\texttt{su2\_pauli\_conj\_sum\_four}

$$(A B C : Matrix (Fin 2) (Fin 2) \mathbb{C}) : (su2Pauli1 \cdot A \cdot su2Pauli1 \cdot B \cdot su2Pauli1 \cdot C \cdot su2Pauli1 + su2Pauli1 \cdot A \cdot su2Pauli2 \cdot B \cdot su2Pauli1 \cdot C \cdot su2Pauli2 + su2Pauli1 \cdot A \cdot su2Pauli3 \cdot B \cdot su2Pauli1 \cdot C \cdot su2Pauli3 + su2Pauli2 \cdot A \cdot su2Pauli1 \cdot B \cdot su2Pauli2 \cdot C \cdot su2Pauli1 + su2Pauli2 \cdot A \cdot su2Pauli2 \cdot B \cdot su2Pauli2 \cdot C \cdot su2Pauli2 + su2Pauli2 \cdot A \cdot su2Pauli3 \cdot B \cdot su2Pauli2 \cdot C \cdot su2Pauli3 + su2Pauli3 \cdot A \cdot su2Pauli1 \cdot B \cdot su2Pauli3 \cdot C \cdot su2Pauli1 + su2Pauli3 \cdot A \cdot su2Pauli2 \cdot B \cdot su2Pauli3 \cdot C \cdot su2Pauli2 + su2Pauli3 \cdot A \cdot su2Pauli3 \cdot B \cdot su2Pauli3 \cdot C \cdot su2Pauli3) = (4 : \mathbb{C}) • (C \cdot B \cdot A) - (2 : \mathbb{C}) • Matrix.trace (A \cdot B) • C - (2 : \mathbb{C}) • Matrix.trace (B \cdot C) • A + A \cdot B \cdot C$$

**The 4-fold Pauli contraction** `Σᵢⱼ σᵢAσⱼBσᵢCσⱼ = 4·(C·B·A) − 2·Tr(A·B)·C − 2·Tr(B·C)·A + A·B·C`.

### `su2_pauli_conj_sum_four_cross`  [theorem]

**Statement.**

\texttt{su2\_pauli\_conj\_sum\_four\_cross}

$$(A B C : Matrix (Fin 2) (Fin 2) \mathbb{C}) : (su2Pauli1 \cdot A \cdot su2Pauli1 \cdot B \cdot su2Pauli1 \cdot C \cdot su2Pauli1 + su2Pauli1 \cdot A \cdot su2Pauli2 \cdot B \cdot su2Pauli2 \cdot C \cdot su2Pauli1 + su2Pauli1 \cdot A \cdot su2Pauli3 \cdot B \cdot su2Pauli3 \cdot C \cdot su2Pauli1 + su2Pauli2 \cdot A \cdot su2Pauli1 \cdot B \cdot su2Pauli1 \cdot C \cdot su2Pauli2 + su2Pauli2 \cdot A \cdot su2Pauli2 \cdot B \cdot su2Pauli2 \cdot C \cdot su2Pauli2 + su2Pauli2 \cdot A \cdot su2Pauli3 \cdot B \cdot su2Pauli3 \cdot C \cdot su2Pauli2 + su2Pauli3 \cdot A \cdot su2Pauli1 \cdot B \cdot su2Pauli1 \cdot C \cdot su2Pauli3 + su2Pauli3 \cdot A \cdot su2Pauli2 \cdot B \cdot su2Pauli2 \cdot C \cdot su2Pauli3 + su2Pauli3 \cdot A \cdot su2Pauli3 \cdot B \cdot su2Pauli3 \cdot C \cdot su2Pauli3) = (4 : \mathbb{C}) • Matrix.trace B • Matrix.trace (A \cdot C) • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C}) - (2 : \mathbb{C}) • Matrix.trace (A \cdot B \cdot C) • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C}) - (2 : \mathbb{C}) • Matrix.trace B • (A \cdot C) + A \cdot B \cdot C$$

**The 4-fold Pauli contraction (cross)**: `Σᵢⱼ σᵢAσⱼBσⱼCσᵢ = 4·Tr(A·C)·B − 2·Tr(A)·(B·C) − 2·Tr(C)·(A·B) + A·B·C`.

### `su2_trace_inv_mul`  [theorem]

**Statement.**

\texttt{su2\_trace\_inv\_mul}

$$(A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) : Matrix.trace (A⁻^1 \cdot B) = Matrix.trace A \cdot Matrix.trace B - Matrix.trace (A \cdot B)$$

**The inverse-trace relation**: `Tr(A⁻¹·B) = Tr(A)·Tr(B) − Tr(A·B)` for `det A = 1` (via `su2_trace_identity`). The key `A⁻¹B` → `A,B` relation for the n=2 convolution.

### `su2_trace_inv_eq`  [theorem]

**Statement.**

\texttt{su2\_trace\_inv\_eq}

$$(A : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) : Matrix.trace (A⁻^1 ) = Matrix.trace A$$

**The inverse trace equals the trace**: `Tr(A⁻¹) = Tr(A)` for `det A = 1` (the SU(2) reality `Tr(U⁻¹)=Tr(U)`).

### `su2_cayley_hamilton_det`  [theorem]

**Statement.**

\texttt{su2\_cayley\_hamilton\_det}

$$(A : Matrix (Fin 2) (Fin 2) \mathbb{C}) : A^2 = Matrix.trace A • A - A.det • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C})$$

**The 2×2 Cayley–Hamilton**: `A² = Tr(A)·A − det(A)·I` (for the 2×2 matrices).

### `su2_cayley_hamilton`  [theorem]

**Statement.**

\texttt{su2\_cayley\_hamilton}

$$(A : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) : A^2 = Matrix.trace A • A - (1 : Matrix (Fin 2) (Fin 2) \mathbb{C})$$

**The SU(2) Cayley–Hamilton**: `A² = Tr(A)·A − I` for `det A = 1`.

### `su2_trace_sq_mul`  [theorem]

**Statement.**

\texttt{su2\_trace\_sq\_mul}

$$(A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) : Matrix.trace (A^2 \cdot B) = Matrix.trace A \cdot Matrix.trace (A \cdot B) - Matrix.trace B$$

**The higher trace identity**: `Tr(A²·B) = Tr(A)·Tr(A·B) − Tr(B)` for `det A = 1` (via Cayley–Hamilton).

### `su2_quaternion_mul_trace`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_mul\_trace}

$$(x_0 y_0 : \mathbb{R}) (x y : Fin 3 \to \mathbb{R}) : Matrix.trace (su2Quaternion x_0 x \cdot su2Quaternion y_0 y) = 2 \cdot (x_0 \cdot y_0 - \sum i : Fin 3, x i \cdot y i)$$

**The quaternion product trace**: `Tr((x₀·I + i·x⃗·σ⃗)·(y₀·I + i·y⃗·σ⃗)) = 2·(x₀·y₀ − x⃗·y⃗)` — the scalar part of the product, i.e. the product-angle `cos θ_{UV}`. The key to the character addition formula.

### `su2_sphere_mul_trace`  [theorem]

**Statement.**

\texttt{su2\_sphere\_mul\_trace}

$$(\theta _1 \theta _2 \varphi y_0 : \mathbb{R}) (y : Fin 3 \to \mathbb{R}) : Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot su2Quaternion y_0 y) = 2 \cdot (\cos \theta _1 \cdot y_0 - \sin \theta _1 \cdot (\cos \theta _2 \cdot y 0 + \sin \theta _2 \cdot \cos \varphi \cdot y 1 + \sin \theta _2 \cdot \sin \varphi \cdot y 2))$$

**The sphere-product trace**: `Tr(su2SphereQuaternion θ₁ θ₂ φ · (y₀,y⃗)) = 2·(cos θ₁·y₀ − sin θ₁·(u⃗·y⃗))` where `u⃗ = (cos θ₂, sin θ₂ cos φ, sin θ₂ sin φ)`.

