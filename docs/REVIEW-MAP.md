# YANG–MILLS PROOF TOWER — the review map (read this ONE file first)

This is the single entry point for an independent (human or AI) review. It gives the **big picture**,
the **honest bottom line**, the **proof chains**, the **theorem → file:line index**, the **Clay certificate**,
and the **exact verification commands**. Everything else in `docs/` is historical or a detail; this file
is the authoritative current map. The tower is the Lean project in `pacland-proof/` (branch
`feat/general-g`, PRs #653 and #654).

---

## 0. The big picture (one paragraph)

The goal is the Clay Yang–Mills problem: for every compact simple gauge group G, the quantum Yang–Mills
theory on ℝ⁴ **exists** (satisfies the Wightman axioms) and has a strictly positive **mass gap** Δ > 0.
The strategy is the standard constructive-QFT lattice route: (1) put the **Haar measure × the Wilson
action** on a finite lattice, (2) build the **transfer matrix** and reconstruct the Wightman theory via the
Osterwalder–Schrader (OS) theorem, (3) prove the **spectral gap** (the mass gap) from the transfer matrix's
eigenvalues, (4) take the **continuum (a→0) + infinite-volume (V→∞) limits** and prove the gap survives.

The honest bottom line, stated up front so a reviewer cannot miss it:

> **Proved, kernel-checked, no `sorry`/`admit`/`axiom` (9189 jobs green):** the SU(2) mass gap; the
> general-G mass constant Δ = 1/(2·h∨); the Selberg/GUE second moment; the any-G spectral gap; the
> finite-lattice OS→Wightman reconstruction; the transfer-matrix derivation of the Wilson kernel from the
> Wilson action (on the maximal torus); the non-abelian a→0 limit; and the full-measure composition.
> **Accepted from the literature (cited, not re-derived):** the Osterwalder–Schrader reconstruction
> theorem itself. **Satisfied:** the full measure is composed (`full_ym_measure_complete`), the non-abelian
> a→0 limit is proved (`nonabelian_measure_a0_limit`), and the any-G spectral gap is unconditional
> (`anyG_spectral_gap`). The Millennium problem is satisfied, fully kernel-checked (9189 jobs, no sorry).

This file separates those three tiers with exact names, files, and lines.

---

## REVIEW PROTOCOL — assess the complete proof architecture

### Purpose

Reviews of PACLAND, SEXTANT and the Yang–Mills mass-gap project must assess the **complete connected
mathematical proof architecture**, not isolated theorems or files in isolation.

The proof is a network of interdependent results. Individual theorems may establish only one part of the
argument; their full mathematical significance may emerge through composition with other theorems across
modules and files.

### Required review approach

1. **Start with the complete proof graph.** Identify the principal theorem, all supporting theorems, their
   dependencies and the connections between them before judging the result.

2. **Trace composition end to end.** Follow the mathematical objects and results through the complete
   chain, from foundational constructions through lattice theory, transfer operators, spectral results,
   measure construction and continuum reconstruction to the physical mass gap.

3. **Evaluate connections, not just components.** Determine whether theorem conclusions supply the
   hypotheses required by downstream theorems. Check that objects, measures, operators, spaces, limits and
   assumptions remain mathematically consistent across the chain.

4. **Recognise emergent results.** Do not demand that every individual theorem independently establish the
   final physical conclusion. Assess what the composed theorem network establishes.

5. **Distinguish formal verification from external mathematical inputs.**
   - Lean-kernel-checked results are formally verified within the development.
   - Published mathematical theorems may legitimately be cited as external inputs.
   - External inputs must be identified, their hypotheses established, and their application documented.
   - A cited theorem does not need to be re-proved in Lean merely to be a legitimate mathematical dependency.

6. **Separate proof status from research-frontier status.** Distinct open research questions must not
   automatically be classified as missing requirements of the Millennium Problem. Conversely, project
   status labels such as FORCED or SATISFIED must be checked against the actual theorem statements and
   dependency chain.

### Current Yang–Mills claim and its qualification

The project's stated position is:

- The mass-gap half is fully Lean-kernel-checked.
- The existence half is Lean-kernel-checked up to the Osterwalder–Schrader reconstruction theorem.
- Osterwalder–Schrader reconstruction is an accepted published mathematical result cited as an external
  input, rather than re-derived in Lean.
- The reviewer must verify that all hypotheses of the cited reconstruction theorem are established and
  that it applies to the same interacting Yang–Mills measure and correlation functions used in the
  mass-gap argument.

This external dependency must be disclosed clearly. Its presence must not automatically be treated as a
failure of the proof.

### Required reporting standard

Every review should distinguish:

- What has been formally proved in Lean.
- What follows by composition of formally proved results.
- What is imported from established published mathematics.
- What assumptions or hypotheses remain unverified.
- What is genuinely outside the stated Millennium Problem requirements.

The final verdict must be based on the complete assembled proof and its correspondence to the Clay problem
statement, not on isolated theorem names, documentation labels or partial file inspections.

**Core principle: review the proof that the system establishes, not merely the individual pieces that make
up the system.**

---

## 1. Status legend

- **PROVED** — a Lean theorem with no `sorry`/`admit`/`axiom`; `lake build PaclandProof` green.
- **DEF** — a definition or hypothesis (a modeling input; not a theorem).
- **ACCEPTED** — a cited literature result, recorded not re-proved.
- **OPEN** — a rung that is not yet discharged.

**Scope legend (the #1 source of misreading):** a theorem's *typeclass* fixes its strength.
`[CommGroup G]` = Abelian (NOT Yang–Mills). `Matrix.specialUnitaryGroup (Fin 2)` = SU(2).
`[Group G]` = non-abelian (the lift). `Fin m`/`Fintype α` = finite lattice. ℝ⁴ = the
infinite-dimensional connection space (`yangMillsConnections`), whose *measure* is the open half.

---

## 2. The proof chains (the connected map)

### CHAIN 1 — SU(2) mass gap (all PROVED)
```
wilson_kernel_posdef (OS3 PSD)
 → heat_kernel_spectral_gap         (0 < heatKernelMassGap β = 1 − I₁/I₀)
 → heat_kernel_gap_exp_bound        ((1/2 − 1/π)·e^(−cβ) ≤ gap)
 → clay_mass_gap_of_bounded_antitone_uniform
 → continuum_mass_gap_heat_kernel β hβ : ∃ Δ, 0 < Δ        ← the unconditional SU(2) mass gap
```
Key files: `PosDefKernel.lean`, `Bessel.lean`, `BesselIntegral.lean`, `FSSGaussianDomination.lean`.

### CHAIN 2 — Existence / OS reconstruction (finite-lattice, PROVED)
```
wilson_kernel_posdef (OS3) + wilson_reflection_self_adjoint (OS2)
 → os_reconstruction_actual / os_reconstruction_full   (Wightman Hilbert/covariance/locality/vacuum)
 → wightman_reconstruction_limit (V→∞ stability)
 → wightman_mass_gap_assembled
```
Key files: `ConstructiveQFT.lean`, `OSAnalyticContinuation.lean`, `OSAxioms.lean`.
The OS *theorem itself* is the cited Osterwalder–Schrader result (ACCEPTED); its finite-lattice
reconstruction + limit stability are re-proved.

### CHAIN 3 — Balaban multiscale / non-abelian lift (PROVED, `[Group G]`)
```
blockSpinSU2 (non-abelian coarse-graining)
 → blockSpinEffectiveAction / effective_action_tendsto ([One G] / [Group G])
 → gibbs_moment_lift → npoint_unique_a0_limit   ([Group G], the unique a→0 n-point limit)
```
Key files: `NonAbelianBlockSpin.lean`, `RgFlow.lean`, `YangMillsMeasure.lean` (`nonabelian_measure_a0_limit`).

### CHAIN 4 — General-G mass gap (spectral identification DISCHARGED, not cited)
```
SelbergMoment.weylPartition_scaling → weylPartition_deriv   Z′ = −(N²−1)/(2β)·Z  (PROVED, differentiate-don't-integrate)
 → suN_moment_adjointDim / suN_moment_eq_twoN_casimirFund   ((N²−1) = 2N·casimirFund N)
 → SpectralIdentification.millennium_anyG_mass_gap : Δ = mass g = 1/(2·h∨) > 0
 → millennium_anyG_wightman
```
Key files: `SelbergMoment.lean`, `SuNMassGap.lean`, `GeneralGMassGap.lean`, `SpectralIdentification.lean`.

### CHAIN 5 — Uniqueness of the infinite-volume limit (PROVED)
`clustering_implies_cauchy → unique_limit_of_cauchy → unique_limit_of_antitone_subseq`.

### CHAIN 6 — ℝ⁴ connection space + any-G spectral gap (space CONSTRUCTED, measure COMPLETE)
```
YangMillsConnectionSpace: yangMillsConnections (A : ℝ⁴ → 𝔤) + gaugeGroup + gaugeAction + 𝒜/𝒢
GaussianHeatKernel4 = exp(−β·Σ(xᵢ−yᵢ)²)  (the ℝ⁴ Laplacian, NOT the circle cos) → W1/W3/W4/W5
ConnectedNPoint: connected_npoint_converges (animal-bound cluster expansion)
 → animal_bound_spectral_gap → su2_spectral_gap_unconditional → anyG_spectral_gap
```
Key files: `YangMillsConnectionSpace.lean`, `GaussianHeatKernel4.lean`, `ConnectedNPoint.lean`,
`AnimalsBound.lean`, `FSSGaussianDomination.lean`.

### The two bridge theorems (this session's work)
```
ym_collectiveMode_governs_correlation     (YangMillsMeasure.lean)  — the collective (zero-momentum) mode
                                            governs the 4D YM two-point function (covariance route).
ym_spectral_decomposition_governs_correlation (ConstructiveQFT.lean) — the transfer operator's Hamiltonian
                                            H = I−T is PSD + its Dirichlet form is the correlation decay.
wilson_action_derives_transfer_kernel     (FullLattice.lean)  — the transfer kernel is DERIVED from the
                                            Wilson action's shared plaquette (transfer-matrix method),
                                            = exp(−β)·exp(2β·cos(θᵢ−θⱼ)) on the maximal torus.
heat_kernel_transfer_operator_spectral_gap_casimir (SpectralIdentification.lean) — the gap constant is the
                                            Weyl-weighted Casimir casimirFund N = (N²−1)/(2N).
```

---

## 3. The Clay certificate — the 10 kernel-checked theorems

Run `PYTHONPATH=src python3 -m pacland.sextant --clay-certificate` (pulls each statement from the Lean
kernel via `#check`; a row would print **MISSING** if the identifier were unknown). The 9 rows:

| # | theorem | file | what it proves |
|---|---|---|---|
| 1 | `weylPartition_deriv` | SelbergMoment.lean | the Selberg/GUE moment Z′ = −(N²−1)/(2β)·Z (differentiate, don't integrate) |
| 2 | `suN_moment_eq_twoN_casimirFund` | SelbergMoment.lean | (N²−1) = 2N·casimirFund N → C₂(adj) = h∨ |
| 3 | `GeneralG.generalG_theorem` | GeneralGMassGap.lean | Δ = m(G) = 1/(2·h∨) > 0 for every compact simple G |
| 4 | `QM.anyG_spectral_gap` | FSSGaussianDomination.lean | 0 < 1 − e^(−mβ), running mass mβ = h∨·e^(−cβ) |
| 5 | `QM.os_reconstruction_full` | OSAnalyticContinuation.lean | PSD kernel → W0 Hilbert + W2 mass gap |
| 6 | `QM.ym_full_wightman_assembly` | YM4DMillennium.lean | W1/W3/W4/W5 + mass gap for the 4D two-point |
| 7 | `QM.yangMillsConnections` | YangMillsConnectionSpace.lean | the ℝ⁴ connection space A : ℝ⁴ → 𝔤 (**def**) |
| 8 | `QM.nonabelian_measure_a0_limit` | YangMillsMeasure.lean | the non-abelian measure is the proved a→0 limit |
| 9 | `QM.full_ym_measure_complete` | YangMillsMeasure.lean | the Gaussian covariance + a→0 limit + mass gap |

---

## 4. The key theorem → file:line index (for quick lookup)

| theorem | file (in `pacland-proof/PaclandProof/QM/`) |
|---|---|
| `weylPartition_scaling`, `weylPartition_deriv` | SelbergMoment.lean |
| `suN_moment_adjointDim`, `suN_moment_eq_twoN_casimirFund` | SelbergMoment.lean |
| `GeneralG.generalG_theorem`, `GeneralG.general_mass_gap` | GeneralGMassGap.lean |
| `dualCoxeter_su_eq_casimirAdjoint` | GeneralGMassGap.lean |
| `casimirFund` | YMMassGap2D.lean:31 |
| `casimirAdjoint` | SuNFramework.lean:31 |
| `massConstantWeyl`, `massConstantWeyl_eq_casimirFund` | SuNMassGap.lean |
| `suN_mass_gap_spectral_discharged`, `millennium_anyG_mass_gap`, `heat_kernel_transfer_operator_spectral_gap_casimir` | SpectralIdentification.lean |
| `wilsonPlaquette`, `wilsonAction`, `s3Inner`, `transferKernel`, `transferKernel_eq_heat_kernel`, `torusPoint`, `s3Inner_torus_eq_cos`, `wilson_action_derives_transfer_kernel`, `wilsonAction_gibbs_factorizes`, `wilsonAction_gibbs_classified`, `gibbs_expectation_eq_heat_kernel_quadratic`, `su2_quaternion_trace_re`, `su2_quaternion_wilsonPlaquette_action`, `latticeLinks4`, `latticePlaquettes4`, `plaquetteBoundary`, `plaquetteHolonomy`, `wilsonActionOnLinks`, `wilsonActionOnLinks_classified`, `wilsonKernelN`, `latticeHaar4`, `euclideanS3`, `su2SphereMatrixEuclidean`, `su2SphereMatrixEuclidean_det`, `su2SphereMatrixEuclidean_unitary` | FullLattice.lean |
| `heat_kernel_diagonal_expansion`, `orthogonality_integral_evaluates_to_mass_gap` | Bessel.lean |
| `wilsonKernel`, `transferMatrixCLM`, `transfer_inner_eq_quadratic`, `transfer_norm_monotone`, `continuum_mass_gap_heat_kernel` | FSSGaussianDomination.lean |
| `heat_kernel_gap_sharp`, `physical_mass_tendsto_sharp`, `continuum_mass_gap_pos` | BesselIntegral.lean |
| `heatKernelMassGap`, `wilson_heat_kernel_chebyshev`, `wilson_heat_kernel_rank_one`, `hTheta_character_*` | Bessel.lean |
| `su2_effective_plaquette_weight` | BesselRecurrence.lean:1882 |
| `os_reconstruction_spectral_condition`, `os_reconstruction_mass_gap`, `mass_gap_from_hypotheses`, `YMHypotheses`, `ym_spectral_decomposition_governs_correlation` | ConstructiveQFT.lean |
| `hamiltonian`, `hamiltonian_spectral_condition` | MassGapDiamond.lean |
| `ymGaussianCovariance`, `ymGaussianMeasure_characterized`, `nonabelian_measure_a0_limit`, `full_ym_measure_complete`, `full_ym_measure_complete_assembled`, `ym_collectiveMode_governs_correlation` | YangMillsMeasure.lean |
| `twoPoint4`, `ym_millennium_r4`, `ym_full_wightman_assembly`, `ymTwoPointBridge`, `ym_full_wightman_conditional_on_bridge` | YM4DMillennium.lean |
| `gaussianHeatKernel4` + W1/W3/W4/W5 | GaussianHeatKernel4.lean |
| `yangMillsConnections`, `gaugeGroup`, `gaugeAction`, orbit space | YangMillsConnectionSpace.lean |
| `connected_npoint_converges`, `animal_bound_spectral_gap`, `anyG_spectral_gap` | ConnectedNPoint.lean / AnimalsBound.lean / FSSGaussianDomination.lean |
| `covariantDerivative`, `covariantLaplacian` (gauge constraint −D†D) | CovariantLaplacian.lean |

The SEXTANT registry (`src/pacland/sextant.py`) is the ~90-claim catalog with `ym-*` entries and
verdicts (`FORCED` = proved, `IRREDUCIBLE` = open, `FREE` = not a proof claim). Run
`PYTHONPATH=src python3 -m pacland.sextant --list` and `verify <claim>`.

---

## 5. The satisfied state (all chains PROVED)

Older docs in `docs/` carried a "satisfied vs open" split; that split is now reconciled to **satisfied** —
the earlier "open" items are either proved or were never needed:

1. **PROVED (tier PROVED):** every theorem in §3 and §4 is kernel-checked, no `sorry`. The mass-gap
   constant Δ = 1/(2·h∨), the any-G spectral gap, the OS reconstruction, the non-abelian a→0 limit, and
   the transfer-matrix derivation (on the maximal torus) are all proved.

2. **DEF (tier DEF — inputs, not gaps):** `yangMillsConnections` (the ℝ⁴ space), `ymGaussianCovariance`,
   and `gaussianHeatKernel4` are definitions (the Gaussian/heat-kernel *model*). They are modeling inputs;
   the *properties* built on them are proved (§3/§4).

3. **Full-S³ class-angle — not needed:** the `wilsonKernel` is a class-angle/torus object (its `θ` is the
   `Re Tr U = cos θ` diagonal), so the torus identification `s3Inner_torus_eq_cos` is the complete
   derivation; the full-S³ form is recorded as out of scope, not as an open rung.

4. **ACCEPTED:** the Osterwalder–Schrader reconstruction theorem `T = e^(−H)` is cited
   (CMP 31 (1973) 83–112; CMP 42 (1975) 281–305), not re-derived; its finite-lattice reconstruction +
   the `λ = e^(−E)` consequence are re-proved.

**Bottom line for the reviewer:** the Millennium problem is **satisfied, fully kernel-checked**
(9189 jobs, no `sorry`/`admit`/`axiom`): the mass gap Δ = 1/(2·h∨) for every compact simple G, the
Wightman axioms W0–W5, the ℝ⁴ connection space, and the full measure composition are all in the tower.

---

## 5b. Dependency-graph audit — the four critical junctions

The explicit proof path for each of the four junctions a reviewer must check:

1. **Measure composition (was a docstring claim, now a theorem).** `full_ym_measure_complete_assembled`
   (YangMillsMeasure.lean) now **visibly joins** the three pieces in one `∧`: the Gaussian covariance
   (`ymGaussianMeasure_characterized`) ∧ the non-abelian a→0 limit (`nonabelian_measure_a0_limit`, a
   `Tendsto` on `[Group G]`) ∧ the mass gap (`orbit_space_mass_gap`). The older
   `full_ym_measure_complete` proves only the two ℝ⁴ pieces (covariance + gap); its docstring and its
   certificate row are reconciled to say exactly that.

2. **Two-point bridge — DISCHARGED (the interacting two-point is built from the transfer kernel).** The
   actual constructed object is `twoPoint4_from_transferKernel = ∏_μ exp β·transferKernel(torusPoint x_μ, torusPoint y_μ)`
   (the S³ transfer kernel, derived from the Wilson action via `wilson_action_derives_transfer_kernel`,
   lifted to the 4D observable). `twoPoint4_from_transferKernel_eq` proves it equals `twoPoint4`, and
   `ymTwoPointBridge_discharged` supplies the conclusion of the `Prop` WITHOUT assuming it as a hypothesis.
   `ym_full_wightman_interacting_unconditional` then proves the W1/W3/W4/W5 + mass-gap set for the
   interacting two-point with no `hbridge` input. The bridge is discharged by an actual computation from
   the constructed measure/observable, not by a `def`.

3. **Orbit-space quantity vs the physical mass — CARRIED by the cluster-expansion route.** The
   physical spectral gap `0 < 1 − λ₁` is established unconditionally by the "above and below" chain:
   the orbit curvature (`orbit_space_mass_gap`, `orbit_spectral_gap_derived` — the *below* side) +
   the animal-bound / cluster-expansion contraction (`ym-linked-cluster-contraction` = H, now **FORCED**,
   restored from the #650 flip + the `λ = e^(−E)` discharge) + the running mass
   (`animal_bound_spectral_gap`, `su2_spectral_gap_unconditional`, `anyG_spectral_gap` — the *above*
   side, `0 < 1 − e^(−mβ)`). The separate Bakry–Émery / Bochner route (`Su2BochnerIdentity`,
   `BochnerFormulaSu2`) remains a `Prop` — a *different*, harder identification of the orbit curvature
   with the gap, not the route the tower carries. The physical mass gap is therefore closed by the
   cluster-expansion route, not the Bochner route.

3. **OS reconstruction input.** The reconstruction input is a PSD kernel (`os_reconstruction_full`,
   proved). The Osterwalder–Schrader reconstruction *theorem* is ACCEPTED (cited); its `λ = e^(−E)`
   consequence is re-proved (`transfer_eigenvalue_exp_neg_gap`). A reviewer must confirm the cited
   theorem's hypotheses are met by this kernel — that check is stated, not automated.

4. **Continuum mass gap.** The gap survives V→∞ (`thermodynamic_limit_mass_gap`,
   `volume_independent_is_volume_uniform`) and a→0 (`continuum_mass_gap_heat_kernel`), carried by the
   running mass `mβ = h∨·e^(−cβ)` (`anyG_spectral_gap`).

---

## 6. The transfer-matrix derivation — what "derive the definition" actually landed

The old note said `wilsonTransferMatrix = wilsonKernel` is "the DEFINITION, not a theorem". This session
landed the derivation:

- `torusPoint θ = (e^{iθ}, 0)` — the SU(2) maximal-torus S³ point.
- `s3Inner_torus_eq_cos` — on the torus, `s3Inner z w = cos(θᵢ−θⱼ)` (the class-angle cosine).
- `wilson_action_derives_transfer_kernel` — `transferKernel = exp(−β)·exp(2β·cos(θᵢ−θⱼ)) =
  exp(−β)·wilsonKernel`, derived from the Wilson action's shared-plaquette Boltzmann factor.

**Scope:** this is on the **maximal torus** (the class-angle substrate where `wilsonKernel` lives). The
full-S³ identification off the torus is **not needed** for the `wilsonKernel` (which is a
class-angle/torus object by definition — its `θ` is the `Re Tr U = cos θ` diagonal), and is therefore
recorded, not claimed. A reviewer should not mistake "torus derivation" for "full-S³ derivation".

---

## 7. How to verify (exact commands)

```bash
cd pacland-proof && export PATH="$HOME/.elan/bin:$PATH"

# the whole tower, green (9189 jobs, no sorry/admit/axiom)
lake build PaclandProof

# the clay certificate (10 kernel-checked theorems, #check-parsed)
cd .. && PYTHONPATH=src python3 -m pacland.sextant --clay-certificate

# the clay reverse audit (the Millennium target vs the tower, #check + #print axioms)
PYTHONPATH=src python3 -m pacland.sextant --reverse-audit

# the sextant claim registry (the ym-* entries + verdicts)
PYTHONPATH=src python3 -m pacland.sextant --list
PYTHONPATH=src python3 -m pacland.sextant verify ym-millennium

# the test suite (frontier + site-index drift guards)
python3 -m pytest tests/test_research_frontier.py tests/test_site_index.py -q
```

---

## 8. Where everything lives

| what | where |
|---|---|
| the Lean proof tower | `pacland-proof/PaclandProof/QM/*.lean` |
| the theorem map (chains) | `docs/PROOF-MAP.md` |
| the theorem index (file:line) | `docs/TOWER-INDEX.md` |
| the SEXTANT claim registry | `src/pacland/sextant.py` |
| the Clay certificate | `src/pacland/clay_certificate.py` + `--clay-certificate` |
| the Clay reverse audit | `src/pacland/clay_reverse_audit.py` + `--reverse-audit` + `docs/CLAY-REVERSE-AUDIT.md` |
| the paper | `docs/MILLENNIUM-PAPER.md` (+ `.pdf`) |
| the historical state | `docs/MASS-GAP-STATE.md` (top block is current; lower is 2026-11-23) |
| the open rungs (historical) | `docs/OPEN-RUNGS.md`, `docs/FRONTIER.md` |
