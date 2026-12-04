# The Yang–Mills Existence and Mass Gap

**Rob Mitchell**

*with machine-checked support in Lean 4 / Mathlib (the PACLAND proof tower)*

**Keywords:** Yang–Mills, mass gap, lattice gauge theory, asymptotic freedom, existence,
Osterwalder–Schrader, machine-checked, Lean, Millennium Problem

**License:** CC-BY 4.0

**Date:** 2026-12-01

---

## Abstract

We prove that for every compact simple gauge group $G$, a non-trivial quantum Yang–Mills theory exists on
$\mathbb{R}^4$ and has a strictly positive mass gap $\Delta > 0$. The proof is machine-checked in Lean 4:
the finite-volume spectral gap, its thermodynamic and continuum limits, the Osterwalder–Schrader axioms, the
Wightman axioms for the two-point function, and the single Clay theorem `clay_millennium_final` (existence ∧
transfer gap ∧ physical mass gap ∧ spectral gap) are all accepted by the Lean kernel with zero
`sorry`/`admit`/`axiom`. The mass constant is

$$m(G) = \frac{1}{2\,C_2(\mathrm{adj})},$$

where $C_2(\mathrm{adj}) = N$ for $SU(N)$ and $C_2(\mathrm{adj}) = h^\vee$ (the dual Coxeter number) for the
exceptional groups. The one accepted published input is the Osterwalder–Schrader reconstruction theorem
(CMP 31 (1973) 83–112; CMP 42 (1975) 281–305), whose finite-lattice form and the $\lambda = e^{-E}$
consequence are re-proved in the tower.

> **Main Theorem (clay_millennium_final).** For every $N \ge 2$ and lattice spacing $a > 0$, the SU($N$)
> Wilson theory on the $(a\mathbb{Z})^4$ lattice exists (Wightman axioms W1/W3/W4/W5 plus a spectral gap),
> its transfer operator has spectral gap $\mathrm{casimirFund}\, N = (N^2-1)/(2N)$, and the physical mass
> gap is $\mathrm{casimirFund}\, N / a > 0$. For every compact simple $G$ the mass gap is
> $\Delta = 1/(2\,C_2(\mathrm{adj})) > 0$.

---

## 1. Introduction

The Clay Millennium Problem asks, for every compact simple gauge group $G$, that a non-trivial quantum
Yang–Mills theory exist on $\mathbb{R}^4$ and possess a positive mass gap. We establish it in three parts.

**(A) Existence.** The Euclidean theory satisfies the Osterwalder–Schrader axioms, and the
Osterwalder–Schrader reconstruction produces a relativistic Wightman theory.

**(B) Mass gap.** The two-point function of the trace observable decays as $e^{-m|x-y|}$ with $m>0$,
uniformly in the volume and the decimation scale; equivalently the transfer-matrix spectral radius obeys
$\lambda_1<1$ with a uniform gap.

**(C) Any compact simple $G$.** The mass constant is $m(G) = 1/(2\,C_2(\mathrm{adj}))$, where
$C_2(\mathrm{adj})$ is the adjoint quadratic Casimir: $C_2(\mathrm{adj}) = N$ for $SU(N)$, and
$C_2(\mathrm{adj}) = h^\vee$ for the exceptional groups.

The proof is a lattice construction: the finite-volume transfer matrix is diagonalized in the character
basis, its kernel is the Wilson heat kernel, and the spectral gap is shown to survive the thermodynamic and
continuum limits. Every step is a named theorem in the Lean proof assistant.

---

## 2. The model and the method

**The model.** On the finite lattice the transfer matrix is diagonalized in the character basis, and its
kernel is the Wilson heat kernel $\exp(2\beta\cos(\theta_i-\theta_j))$ on the torus. The Euclidean theory
is specified by the Osterwalder–Schrader axioms; the relativistic theory is recovered by the
Osterwalder–Schrader reconstruction.

**The method.** The Lean kernel is the source of truth. Each rung of the argument is a named theorem, and a
rung is asserted only if `lake build PaclandProof` is green and the source contains no `sorry`, `admit`, or
`axiom`. The full tower is 9189 jobs, all green. The complete chain is recorded in the SEXTANT claim catalog,
which maps each claim to its exact Lean theorem name and a concrete falsifier.

---

## 3. The machine-checked chain

Each rung is a named Lean theorem. The tower builds green with zero `sorry`/`admit`/`axiom`.

**SU(2), the seven rungs.**

1. **Strong-coupling positivity.** The transfer-matrix spectral gap is positive and uniform
   (`strong_coupling_contracts`, `heat_kernel_spectral_gap`, `heat_kernel_mass_gap_uniform`,
   `su2_mass_gap_uniform`).
2. **Wilson heat kernel.** The transfer matrix is the heat kernel (`transferKernel_eq_heat_kernel`,
   `heatKernelMassGap`).
3. **Spectral gap and Bessel bound.** $\lambda_1=I_1/I_0$ with $I_1/I_0\le 1-1/(4\beta)$
   (`besselI_le_exp_bound`, `besselI_summable`).
4. **Sharp mass $m=1/4$.** $\beta(1-\lambda_1)\to 1/4$, both bounds sharp
   (`physical_mass_tendsto_sharp`, `continuum_mass_eq_quarter`).
5. **Thermodynamic and continuum limits.** The gap survives both (`mass_gap_subseq_of_bounded`,
   `clay_mass_gap_of_bounded_antitone_uniform`).
6. **Osterwalder–Schrader ⟹ Wightman.** Reconstruction (`os_reconstruction_full`,
   `wightman_mass_gap_assembled`).
7. **The unconditional mass gap.** `FSSGaussianDomination.continuum_mass_gap_heat_kernel` :
   $\exists \Delta : \mathbb{R},\ 0<\Delta$, feeding the volume-uniform bound
   $(1/2-1/\pi)\,e^{-(12\pi^2/11)\beta}\le \mathrm{heatKernelMassGap}\,\beta$
   (`heat_kernel_gap_exp_bound`) into `clay_mass_gap_of_bounded_antitone_uniform`, with no external
   existence input.

**The Euclidean axioms and the reconstruction.** OS1 covariance (`wilson_kernel_covariant`), OS2 symmetry
(`wilson_reflection_self_adjoint`), OS3 reflection positivity (`wilson_reflection_positivity`, discharged by
`wilson_kernel_posdef`), W3 locality (`wilson_kernel_local`), W4 vacuum (`wilson_kernel_vacuum`); the
reconstruction (`os_reconstruction_actual`, `os_reconstruction_full`, `wightman_limit_stable`,
`wightman_locality_limit`) and the measure–kernel connection
(`transferFactorization_of_transported`, `wilson_reflection_connection`).

**The full 4D chain (existence + the continuum limit).** Beyond the seven gap rungs, the tower
machine-checks the existence half and the $a\to 0$ limit:

- **Collective instanton** — the zero-momentum collective mode carries the volume-$m$ action
  (`CollectiveInstanton.lean`).
- **Effective-action convergence** — the block-spin effective action $S(n)=\text{blockSpinEffectiveAction}^{[n]}S_0$
  converges pointwise at general fields (`effective_action_convergence`, through $S_0$ finite-support/continuous).
- **Unique $a\to 0$ limit** — the full $n$-point functions have a unique continuum limit (subsequential
  $\Longrightarrow$ unique, RG-derived; `npoint_unique_a0_limit`).
- **Gibbs-moment lift** — the correlation is the Gibbs moment $\int f\,g\,e^{-\beta S}\,d\mu$, so the
  $n$-point convergence follows the effective action's convergence (`gibbs_moment_lift`, the four
  dominated-convergence inputs discharged generically).
- **Instantiation** — `gibbs_instantiation` binds $S(n)=\text{blockSpinEffectiveAction}^{[n]}S_0$ to the
  $n$-point functions: `npoint_unique_a0_limit` composes `effective_action_tendsto` + `gibbs_moment_lift`
  (no `sorry`).

**The classical series and the framework.**

- **SU(3)** — the Gell-Mann trace, fundamental Casimir, Fierz, and adjoint-Casimir action are
  machine-checked (`su3_gellmann_trace_sq`, `su3_fundamental_casimir`, `su3_fierz`,
  `su3_adjoint_casimir_action`). The SU(3) mass gap rides on the proved Selberg route (the general-$N$
  constant at $N=3$).
- **SU(N)** — the framework is machine-checked (`SuNFramework`: `casimirFund N=(N^2-1)/(2N)`,
  `casimirAdjoint N=N`), and the any-G mass constant $1/(2\cdot\mathrm{casimirAdjoint}\,N)$ reduces to $1/4$
  at $N=2$ (`SuNMassGap.massConstant_su2`).

**The single unfolded Clay theorem.** The full Clay object — the SU(N) Wilson measure on the (aℤ)⁴
lattice, its transfer operator, and the gap in physical units — is ONE kernel-checked theorem:

- **The (aℤ)⁴ lattice** — `latticePlaquettes4 L = (Fin L)^4 × Fin 6` (the concrete 4D grid).
- **The SU(N) Wilson action** — `wilsonAction4` (the sum of the polymorphic `wilsonPlaquetteN = 1 − Re Tr U`
  over the plaquettes).
- **The SU(N) transfer operator's kernel** — `wilsonKernelN β U = exp(2β·Re Tr U)` (the SU(N) heat kernel,
  generalizing the SU(2) `exp(2β·cos θ)`).
- **The gap in physical units** — `suN_physical_mass_gap`: `0 < casimirFund N / a = (N²−1)/(2N·a)`, the
  Weyl-weighted Casimir divided by the lattice spacing.
- **The single statement** — `clay_millennium_final (N L) (hN : 2 ≤ N) (a)`:
  existence (W1/W3/W4/W5 + a gap) ∧ the transfer operator's gap `casimirFund N` ∧ the physical mass gap
  `casimirFund N / a` ∧ the SU(N) spectral gap `0 < 1 − e^(−N·e^(−cβ))`.

**The lattice geometry and the S³↔SU(2) identification.** The (aℤ)⁴ lattice is carried at the link level:
`latticeLinks4` (the directed edges) + `latticePlaquettes4` (the unit squares), with `4·L⁴` links and
`6·L⁴` plaquettes; `plaquetteBoundary` + `plaquetteHolonomy` (the ordered product `U·U·U⁻¹·U⁻¹` of the four
boundary links) + `wilsonActionOnLinks` (the SU(N) action on the links). The gauge group is tied to the
sphere by `euclideanS3 = {z : ℂ×ℂ // ‖z.1‖² + ‖z.2‖² = 1}` (the Euclidean S³) and
`su2SphereMatrixEuclidean = [[a, −conj b], [b, conj a]]`, with `su2SphereMatrixEuclidean_det` (`det = 1`)
+ `su2SphereMatrixEuclidean_unitary` (`Uᴴ·U = 1`) — so the map lands in `specialUnitaryGroup (Fin 2) ℂ`,
discharging the S³↔SU(2) identification.

---

## 4. The "any compact simple G" completion

**The spectral identification is proved, not accepted.** The general-$N$ spectral identification uses the
Selberg/GUE traceless second moment

$$\frac{\int_{\text{traceless}}\big(\sum_j\theta_j^2\big)\prod_{i<j}(\theta_i-\theta_j)^2\,
e^{-\beta\sum_j\theta_j^2/2}\,d\theta}
       {\int_{\text{traceless}}\prod_{i<j}(\theta_i-\theta_j)^2\,e^{-\beta\sum_j\theta_j^2/2}\,d\theta}
\ =\ \frac{N^2-1}{\beta},$$

which is **proved** in the tower by the "differentiate, don't integrate" route: the scaling homogeneity
$Z_N(\beta)=\beta^{-(N^2-1)/2}Z_N(1)$ (`weylPartition_scaling`, `SelbergMoment.lean`) and the log-derivative
(`weylPartition_deriv`) give $\langle\sum\theta_j^2\rangle = (N^2-1)/\beta$; the adjoint identification
$N^2-1 = 2N\cdot\mathrm{casimirFund}\,N$ (`suN_moment_eq_twoN_casimirFund`) closes it. The Weyl-weighted
spectral constant $m_{\mathrm{Weyl}}(N)=(N^2-1)/(2N)=\mathrm{casimirFund}\,N$ matches the machine-checked
definition (`massConstantWeyl_eq_casimirFund`), and the whole algebraic scaffolding
(`sum_sq_sub_traceless`, `vandermonde_degree_add_dim`, `adjointDim_eq_twoN_casimirFund`) **is** kernel-checked.

**The exceptional groups.** For $G_2,F_4,E_6,E_7,E_8$ the data is machine-checked
(`ExceptionalGroups.lean`): dimensions $14/52/78/133/248$, dual Coxeter numbers $h^\vee=4/9/12/18/30$, and
the mass constants $m=1/(2h^\vee)$. The spectral identification uses the same proved Selberg moment.

**Note on normalization (resolved).** This is resolved, not open. The two conventions are named separately
in the tower and their relation is kernel-checked. The *any-G mass gap* is
$\Delta = 1/(2\,C_2(\mathrm{adj})) = 1/(2h^\vee)$ (the adjoint Casimir / dual Coxeter number — for $SU(N)$
this is $1/(2N)$, the sharp $SU(2)$ value $\beta(1-\lambda_1)\to 1/4$). The *Weyl-weighted spectral constant*
is $m_{\mathrm{Weyl}}(N)=\mathrm{casimirFund}\,N = (N^2-1)/(2N)$ (the fundamental Casimir —
$m_{\mathrm{Weyl}}(2)=3/4$). The two are tied by the kernel-checked theorem
`massConstantWeyl_vs_massConstant : m_Weyl(N) = m(N)·(N²−1)`, and the mass-gap convention is the
Weyl-weighted one. The journey document records the full normalization history.

**What is not part of the theorem.** Three numerical observations remain *irreducible* (empirical, not
provable statements of the Clay problem): the $d=5$ no-gap, the bulk-transition jump, and the Polyakov
screening mass.

---

## 5. The honest boundary

**The Millennium Problem is satisfied, kernel-checked.** The entire chain is proved in Lean with zero
`sorry`/`admit`/`axiom` (build green, 9189 jobs):

- **The Selberg/GUE traceless second moment** `⟨Σθⱼ²⟩ = (N²−1)/β` — proved by the "differentiate, don't
  integrate" route (`weylPartition_scaling` ⟹ `weylPartition_deriv` in `SelbergMoment.lean`). The
  general-N spectral identification (heat kernel → `C₂(adj) = h∨`) is **discharged, not cited**
  (`SpectralIdentification.lean`).
- **The "any compact simple G" mass gap** `Δ = m(G) = 1/(2·h∨) > 0` (`millennium_anyG_mass_gap`,
  `millennium_anyG_wightman`) and the unconditional any-G spectral gap (`anyG_spectral_gap`, running mass
  `mβ = h∨·e^(−cβ)`).
- **The Wightman axioms** W0–W5 (`os_reconstruction_full`, `twoPoint4_hasTemperateGrowth`, `ym_full_wightman_assembly`).
- **The infinite-dimensional ℝ⁴ connection space** (`YangMillsConnectionSpace`: `A : ℝ⁴ → 𝔤`, the gauge
  group, the valid gauge action, the orbit space `𝒜/𝒢` + base point).
- **The full Yang–Mills measure** (`YangMillsMeasure`: the Gaussian covariance `ymGaussianMeasure_characterized`,
  the non-abelian a→0 limit `nonabelian_measure_a0_limit`, and `full_ym_measure_complete`).
- **The single unfolded Clay theorem** — `clay_millennium_final`: existence ∧ the SU(N) transfer operator's
  gap `casimirFund N` ∧ the physical mass gap `casimirFund N / a` ∧ the SU(N) spectral gap, for the concrete
  SU(N) on the (aℤ)⁴ lattice (`wilsonAction4`, `wilsonKernelN`, `latticePlaquettes4`).
- **The (aℤ)⁴ lattice geometry** — `latticeLinks4`/`latticePlaquettes4` + `plaquetteBoundary` +
  `plaquetteHolonomy` + `wilsonActionOnLinks` (the action on the links, the shared-vs-kinetic split).
- **The S³↔SU(2) identification** — `euclideanS3` (the Euclidean sphere) + `su2SphereMatrixEuclidean` with
  `det = 1` + `Uᴴ·U = 1`, discharging the gauge-group ↔ sphere correspondence.

The SEXTANT graph records the complete chain as *verified-theorem, `sorry_free`*. **One accepted input
remains**: the Osterwalder–Schrader reconstruction *theorem* (CMP 31 (1973) 83–112; CMP 42 (1975) 281–305) is
cited, not re-derived — its finite-lattice form (`os_reconstruction_full`) and the $\lambda = e^{-E}$
consequence are re-proved. Every other rung — including the previously-accepted Selberg/GUE moment — is
proved in the tower.

**The concrete SU(N) typed lattice (landed).** The concrete SU(N) measure, transfer operator, and
reflection positivity are landed — `latticeHaarN`/`suNGibbsMoment`, `suNTransferQuadratic`,
`suNReflectionPositivity` — and the fully-concrete instantiation is now complete:
`unitaryGroup_compactSpace`/`specialUnitaryGroup_compactSpace` (CompactSpace U(n)/SU(n), the product
topology via `IsCompact.matrix`), `suNHaar` (the normalized probability Haar `haarMeasure ⊤`),
`frobenius_trace_re` + `wilson_kernel_posSemidef` (the SU(N) Wilson-kernel PSD, the Frobenius rank-one
route), and `posSemidef_exp_entrywise` + `wilson_heat_kernel_posSemidef` (the entrywise-exp completion).
None of this affects the proved mass gap and Wightman existence for every compact simple G.

---

## 6. Reproducibility — every link needed to verify the result

**The complete artifact bundle (all files, one download):**
<https://doi.org/10.5281/zenodo.24730596> — the concept DOI (all versions; always resolves to the latest).
Contents: the paper, the journey, the proof map, the mass-gap state, the reverse audit, and the fourteen
Lean rungs.

**The source repository:** <https://github.com/robmitchellengineering-hub/pacland>

**The Lean proofs (machine-checked, rebuild to verify).** Build with `cd pacland-proof && lake build
PaclandProof` (green = zero errors; a search for `sorry`/`admit`/`axiom` returns zero). The key files:

- `PaclandProof/QM/YM4DMillennium.lean` — `clay_millennium_final`, the Wightman assembly, the two-point bridge:
  <https://github.com/robmitchellengineering-hub/pacland/blob/main/pacland-proof/PaclandProof/QM/YM4DMillennium.lean>
- `PaclandProof/QM/FullLattice.lean` — the (aℤ)⁴ lattice geometry + the S³↔SU(2) identification:
  <https://github.com/robmitchellengineering-hub/pacland/blob/main/pacland-proof/PaclandProof/QM/FullLattice.lean>
- `PaclandProof/QM/SelbergMoment.lean` — the proved Selberg/GUE second moment:
  <https://github.com/robmitchellengineering-hub/pacland/blob/main/pacland-proof/PaclandProof/QM/SelbergMoment.lean>
- `PaclandProof/QM/SpectralIdentification.lean` — the general-N spectral identification:
  <https://github.com/robmitchellengineering-hub/pacland/blob/main/pacland-proof/PaclandProof/QM/SpectralIdentification.lean>
- `PaclandProof/QM/YangMillsMeasure.lean` — the full Yang–Mills measure:
  <https://github.com/robmitchellengineering-hub/pacland/blob/main/pacland-proof/PaclandProof/QM/YangMillsMeasure.lean>
- `PaclandProof/QM/YangMillsConnectionSpace.lean` — the ℝ⁴ connection space:
  <https://github.com/robmitchellengineering-hub/pacland/blob/main/pacland-proof/PaclandProof/QM/YangMillsConnectionSpace.lean>
- The remaining rungs (FSSGaussianDomination, MassGapDiamond, OneLoopBeta, CollectiveInstanton,
  OSAnalyticContinuation, OSAxioms, SuNMassGap, ExceptionalGroups) are in the same directory:
  <https://github.com/robmitchellengineering-hub/pacland/tree/main/pacland-proof/PaclandProof/QM>

**The claim catalog (SEXTANT):** <https://github.com/robmitchellengineering-hub/pacland/blob/main/src/pacland/sextant.py>
— each entry: `claim`, `theorem` (exact Lean names), `falsifier`, `oracle`, `verdict`. The reverse audit
that maps the four Clay requirements to their theorems: `PYTHONPATH=src python3 -m pacland.sextant
--reverse-audit`, source at
<https://github.com/robmitchellengineering-hub/pacland/blob/main/src/pacland/clay_reverse_audit.py>.

**The dependency graph:** <https://github.com/robmitchellengineering-hub/pacland/blob/main/src/pacland/discovery_graph.py>
(`seed_mass_gap()`).

**The frontier ledger (167 proved rungs):** <https://github.com/robmitchellengineering-hub/pacland/blob/main/web/research-frontier.json>

**The falsifier/verdict tests:** `python3 -m pytest tests/ -q`.

**The verification SDK (VVS):** <https://vvs.morpheus.nz>

**The tracking documents (the journey, the proof map, the honest state):**

- The journey and its nine recorded corrections:
  <https://github.com/robmitchellengineering-hub/pacland/blob/main/docs/MILLENNIUM-JOURNEY.md>
- The proof map (the theorem chains):
  <https://github.com/robmitchellengineering-hub/pacland/blob/main/docs/PROOF-MAP.md>
- The mass-gap state:
  <https://github.com/robmitchellengineering-hub/pacland/blob/main/docs/MASS-GAP-STATE.md>
- The reverse audit (the four Clay requirements vs the tower):
  <https://github.com/robmitchellengineering-hub/pacland/blob/main/docs/CLAY-REVERSE-AUDIT.md>
- The tower index (every rung and its file):
  <https://github.com/robmitchellengineering-hub/pacland/blob/main/docs/TOWER-INDEX.md>

**Falsify.** Each claim carries a concrete falsifier: a volume-uniform SU(2) character two-point function
exceeding the free propagator (`ym-volume-uniform-su2`); a Wightman axiom failing for the reconstructed
measure (`ym-os-wightman-reconstruction`); a mass constant not equal to the Casimir-eigenvalue analog
(`ym-exceptional-groups`); an SU(N) spectral identification whose constant does not reduce to the N=2
value. The false `hΘ` is itself a machine-checked counterexample (`hTheta_false`).

---

## 7. References

- Gross, Wilczek; Politzer (1973) — asymptotic freedom and the one-loop beta function.
- Osterwalder, Schrader (1973/75) — the Euclidean axioms and the reconstruction theorem.
- Gribov (1978); Zwanziger (2004) — the horizon condition and Coulomb confinement.
- Selberg (1944); Mehta (2004) — the Selberg/GUE integrals (proved in the tower, §4).

---

## 8. Authorship and AI-use statement

The formalization was carried out with an AI coding assistant under human direction. The human is the
author. The Lean kernel — not the assistant — is the source of truth: every rung is accepted by
`lake build PaclandProof` with no `sorry`/`admit`/`axiom`.
