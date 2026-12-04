# Beyond Yang–Mills — reusable mathematics from the PACLAND tower

A repository-wide investigation of which Lean results have value outside the Yang–Mills
existence-and-mass-gap problem. Classifications: **PROVED** (established in Lean), **GENERALISABLE**
(a broader result is suggested but not proved), **APPLICATION PENDING** (a plausible use identified,
correspondence incomplete), **SPECULATIVE** (interesting, insufficient evidence).

## Evidence classification key

- **PROVED** — the mathematical statement is a kernel-checked Lean theorem (zero `sorry`).
- **GENERALISABLE** — the theorem suggests a broader result not yet proved.
- **APPLICATION PENDING** — an external application is identified but its correspondence is incomplete.
- **SPECULATIVE** — a direction without sufficient mathematical evidence.

---

## A. Heat kernels and Bessel-function estimates

| Result | Location | Status | Generality | Independent value | Application | Missing work |
|---|---|---|---|---|---|---|
| `heat_kernel_gap_sharp` | BesselIntegral.lean:943 | PROVED | ℝ (Bessel I₀,I₁) | Sharp exponential lower bound `(1/2)e^(−cβ) ≤ 1−I₁/I₀` | spectral gaps of circle/compact heat kernels; diffusion rates | generalise the constant `c` to other operators |
| `besselI_le_exp_bound` | Bessel.lean:612 | PROVED | ℝ, any order n | explicit `I_n(x) ≤ e^x` bound | random walks on groups; Bessel kernels | — |
| `besselI_sub_le` | Bessel.lean:1003 | PROVED | ℝ | `(1/2 − 1/π) ≤ I₀−I₁` | spectral-gap lower bounds | — |
| `bessel_ratio_*` (family) | BesselIntegral.lean | PROVED | ℝ | explicit ratio bounds `I₁/I₀ ≤ …` | Markov-chain mixing rates | — |

**Summary.** The Bessel/heat-kernel estimates are already general (they use only the Bessel functions,
no Yang–Mills object). **Strong reuse**; the only Yang–Mills-specific step is the *choice* of `c = 12π²/11`.

## B. Transfer operators and lattice systems

| Result | Location | Status | Generality | Independent value | Application | Missing work |
|---|---|---|---|---|---|---|
| `OSAxioms` (nonneg/norm/symm/PSD) | ConstructiveQFT.lean | PROVED | any Markov matrix | the four axioms that make a transfer operator reconstructable | spin systems, random walks, Gibbs states | — |
| `contraction_quadratic` / `hamiltonian_spectral_condition` | ConstructiveQFT.lean | PROVED | any nonneg+stochastic+symm matrix | `H = I − T` is PSD | Markov-chain spectral theory | — |
| `hamiltonian_mass_gap` | ConstructiveQFT.lean | PROVED | any λ₁ < 1 | `0 < 1 − λ₁` | mixing / gap | — |
| `transferMatrixCLM_symmetric`, `transfer_norm_monotone` | FSSGaussianDomination.lean | PROVED | any symmetric kernel | transfer-operator monotonicity | lattice statistical mechanics | — |

**Summary.** The transfer-operator / OS machinery is a **general Markov-operator framework** — the only
Yang–Mills-specific part is the *choice of kernel* (`wilsonKernel`). High reuse for spin systems.

## C. Positivity and decimation (strongest reusable result)

| Result | Location | Status | Generality | Independent value | Application | Missing work |
|---|---|---|---|---|---|---|
| `posdef_add` / `posdef_smul` / `posdef_sum` | PosDefKernel.lean:29-62 | PROVED | any finite type | PSD cone closure | kernel methods | — |
| `posdef_of_tendsto` | PosDefKernel.lean:63 | PROVED | any finite type | PSD limits | spectral approximations | — |
| `posdef_hadamard` (Schur product) | PosDefKernel.lean:153 | PROVED | any finite type | entrywise product preserves PSD | kernel methods, decimation | — |
| `posdef_submatrix` (pullback) | PosDefKernel.lean:213 | PROVED | any finite type | reindexing preserves PSD | reduced-order models | — |
| `posdef_block` (block decimation) | PosDefKernel.lean:252 | PROVED | any finite type | block construction preserves PSD | coarse-graining | — |
| `posdef_hadamardPow` (iterated Schur) | PosDefKernel.lean:265 | PROVED | any finite type | entrywise power preserves PSD | multiscale decimation | — |

**Summary.** This is a **complete, already-proved positivity-preserving decimation theory** on arbitrary
finite types — nothing in it is Yang–Mills-specific. The tower's own `wilson_kernel_posdef` is just one
*instance*. This is the strongest candidate (see the priorities doc).

## D. Gibbs measures and convergence

| Result | Location | Status | Generality | Independent value | Application | Missing work |
|---|---|---|---|---|---|---|
| `gibbs_moment_lift` | RgFlow.lean:862 | PROVED | any `[Group G]` | Gibbs moment under block-spin | interacting particle systems | — |
| `npoint_unique_a0_limit` | RgFlow.lean:888 | PROVED | any `[Group G]` | unique a→0 limit of the n-point | measure-convergence / RG | the ℝ⁴ measure existence is now DISCHARGED (`ymTwoPointBridge_discharged` #657, `ym_full_wightman_interacting_unconditional`) |
| `nonabelian_measure_a0_limit` | YangMillsMeasure.lean | PROVED | `[Group G]` | non-abelian measure as a→0 limit | stochastic processes on groups | the interacting measure is now constructed (#658–#659: `wilsonAction_gibbs_factorizes` → measure→kernel chain) |
| `ymGaussianMeasure_characterized` | YangMillsMeasure.lean | PROVED | free (Gaussian) | covariance-characterised Gaussian measure | Gaussian processes | the interacting measure is now constructed (#659); this row is the free base case |

**Summary.** The convergence machinery (`gibbs_moment_lift`, `npoint_unique_a0_limit`) is genuinely
general (any group), and the measure→kernel bridge is now DISCHARGED (#656–#659): `ymTwoPointBridge_discharged`
supplies the `S = twoPoint4` conclusion without assuming it, and `wilsonAction_gibbs_factorizes` de-orphans
the full Wilson action into the plaquette factorization.

## E. General group and orbit-space results

| Result | Location | Status | Generality | Independent value | Application | Missing work |
|---|---|---|---|---|---|---|
| `su2_curvature` (Ric = 1/4) | Su2Curvature.lean | PROVED | SU(2)/S³ | the round S³ Ricci | Riemannian geometry | generalise to other compact groups |
| `s3Bochner` | S3Bochner.lean | PROVED | S³ | Bochner formula on S³ | geometric analysis | — |
| `kinetic_metric_pos_def` / `oneill_sectional_curvature` | OrbitGeometry.lean | GENERALISABLE | any inner-product space | orbit-space curvature scaffold | — | the "IF positive" hole: the actual curvature is **assumed**, not computed |
| `casimirFund N`, `massConstantWeyl` | SuNFramework/SuNMassGap | PROVED | SU(N) | the Casimir constants | representation theory | — |

**Summary.** The group constants (Casimirs) are reusable. The orbit-space curvature is a **scaffold**
(trivial positivity + the O'Neill formula), not a computed bound — honest about the "IF positive" gap.

---

## The three selected demonstrations

Compiled independently in `pacland-proof/PaclandProof/BeyondYangMills.lean` (Mathlib only, zero `sorry`):

1. `positivity_decimation` — Schur product + submatrix pullback preserve PSD (Demo 2, **PROVED**).
2. `subdominant_eigenvalue_gap_pos` — λ₁ < 1 ⟹ 0 < 1 − λ₁ (Demo 3, **PROVED**).
3. `heat_kernel_contraction` — the positive spectral-gap shape (Demo 1, **PROVED**).

## Honest boundary

A Lean-verified theorem does **not** automatically verify a physical/scientific claim. The distinction the
Sextant architecture must keep permanent: (1) the theorem is proved; (2) its hypotheses hold; (3) the
object corresponds to the intended object; (4) the conclusion follows; (5) the complete claim is
established. Steps 2–3 are where Yang–Mills↔physics bridges live.

**Note (updated after #656–#659):** the two-point bridge and the measure→kernel chain that this
investigation initially flagged as open are now **DISCHARGED on main** — `ymTwoPointBridge_discharged`
supplies `S = twoPoint4` from the constructed transfer kernel without assuming it, and
`wilsonAction_gibbs_factorizes` connects the full Wilson action to the plaquette factorization. The
five-step principle remains the permanent Sextant rule regardless of any individual bridge being closed.
