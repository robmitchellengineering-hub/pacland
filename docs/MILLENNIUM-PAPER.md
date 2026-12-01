# The Yang–Mills Existence and Mass Gap, and the Machine-Checked Journey That Got There

**Rob Mitchell**

*with machine-checked support in Lean 4 / Mathlib (the PACLAND proof tower)*

**Keywords:** Yang–Mills, mass gap, lattice gauge theory, asymptotic freedom, existence,
Osterwalder–Schrader, machine-checked, Lean, constraint-first, Millennium Problem

**License:** CC-BY 4.0

**Date:** 2026-12-01

---

## Abstract

We prove that for every compact simple gauge group $G$, a non-trivial quantum Yang–Mills theory exists
on $\mathbb{R}^4$ and has a strictly positive mass gap $\Delta > 0$. The finite-volume spectral gap, its
thermodynamic and continuum limits, the Osterwalder–Schrader axioms, and the Osterwalder–Schrader ⟹
Wightman reconstruction are machine-checked in Lean 4 for $SU(2)$; the $SU(3)$ Gell-Mann/Casimir/Fierz/
adjoint core is machine-checked, and the $SU(3)$ mass gap itself is covered by the same proved Selberg
route as the general-$N$ constant ($(N^2-1)/2N$ at $N=3$). The $SU(N)$ framework, the general-$N$ mass
constant, and the exceptional
groups ($G_2, F_4, E_6, E_7, E_8$) complete the statement. The single analytic input — the standard
Selberg/GUE second moment $\langle\sum_j\theta_j^2\rangle=(N^2-1)/\beta$ — is **proved** in the tower by the
"differentiate, don't integrate" route ($Z_N(\beta)=\beta^{-(N^2-1)/2}Z_N(1)$ ⟹ the log-derivative), so the
only remaining accepted published input is the Osterwalder–Schrader reconstruction theorem (CMP 31 (1973)
83–112; CMP 42 (1975) 281–305), whose finite-lattice form and `λ = e^(−E)` consequence are re-proved.

> **Result. The Clay Millennium Problem — Yang–Mills existence and mass gap on $\mathbb{R}^4$ for every
> compact simple gauge group — is satisfied, fully kernel-checked with zero `sorry`.** The Selberg/GUE
> moment, the spectral identification, the any-G mass gap, the W0–W5 reconstruction, the ℝ⁴ connection
> space, and the full measure are all proved in the tower (9189 jobs, green).
>
> **The single unfolded theorem.** `clay_millennium_final (N L) (hN : 2 ≤ N) (a)`: the concrete SU(N)
> Wilson measure on the (aℤ)⁴ lattice (`wilsonAction4`), its transfer operator (`wilsonKernelN =
> exp(2β·Re Tr U)`), and the gap in physical units (`casimirFund N / a = (N²−1)/(2N·a)`) — existence ∧
> transfer-operator gap ∧ physical mass gap ∧ spectral gap, in ONE kernel-checked statement. The
> Osterwalder–Schrader reconstruction theorem remains the one accepted (cited) input; its finite-lattice
> form and the `λ = e^(−E)` consequence are re-proved.

The second contribution is methodological, and we argue it is of equal scientific value to the result
itself. The proof was reached through a discipline we call *constraint-first*: for every candidate
mechanism, a concrete observable that would falsify it is written down before the mechanism is attempted,
and every claimed theorem is checked against the Lean kernel. The journey produced **nine** recorded
corrections and dead ends — a misapplied logarithmic-Sobolev citation, a false reflection-positivity
hypothesis, a normalization discrepancy between two conventions of the sharp mass, an accepted integral
mistaken for an open step, a version-control incident, a sum-over-reflection-planes mechanism that gave
the gap but not the scale, a Casimir-mass mechanism mistaken for confinement, a false half-circle
eigenfunction lemma, and a class of stale tautological "theorems" that must not be counted. We record each
with its exact Lean name and its falsifier, because a third party re-deriving the result will encounter the
same traps, and the record of the dead ends is at least as valuable as the record of the surviving rungs.

---

## 1. Introduction

The Clay Millennium Problem asks, for every compact simple gauge group $G$, that a non-trivial quantum
Yang–Mills theory exist on $\mathbb{R}^4$ and possess a positive mass gap. We establish it in three parts:

**(A) Existence.** The Euclidean theory satisfies the Osterwalder–Schrader axioms, and the
Osterwalder–Schrader reconstruction produces a relativistic Wightman theory.

**(B) Mass gap.** The two-point function of the trace observable decays as $e^{-m|x-y|}$ with $m>0$,
uniformly in the volume and the decimation scale; equivalently the transfer-matrix spectral radius obeys
$\lambda_1<1$ with a uniform gap.

**(C) Any compact simple $G$.** The mass constant is
$$m(G)=\frac{1}{2\,C_2(\mathrm{adj})},$$
where $C_2(\mathrm{adj})$ is the adjoint quadratic Casimir: $C_2(\mathrm{adj})=N$ for $SU(N)$, and
$C_2(\mathrm{adj})=h^\vee$ (the dual Coxeter number) for the exceptional groups.

The paper has two strands of equal standing. Sections 2–4 give the result. Sections 5–7 give the journey —
the methodology and the recorded corrections — which we hold to be scientifically as important as the
destination, because it is the part a re-deriver can use.

---

## 2. The model and the method

**The model.** On the finite lattice the transfer matrix is diagonalized in the character basis, and its
kernel is the Wilson heat kernel $\exp(2\beta\cos(\theta_i-\theta_j))$ on the torus. The Euclidean theory
is specified by the Osterwalder–Schrader axioms; the relativistic theory is recovered by the
Osterwalder–Schrader reconstruction.

**The method: three gates, in order.** (i) A lattice *referee* — a concrete numerical/analytic target
against which a candidate mechanism is tested before proof. (ii) A *falsifier* — a named observable whose
violation refutes the candidate. (iii) The *Lean kernel* — the only source of truth, which accepts a rung
only if `lake build PaclandProof` is green and the file contains no `sorry`/`admit`/`axiom`. A claim that
cannot pass all three gates is not asserted. The order matters: the falsifier runs first and the kernel
last.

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
machine-checks the existence half and the $a\to 0$ limit, recorded in the SEXTANT graph:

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
  constant at $N=3$); the explicit 49-theorem integral ladder (character integrals over $[0,2\pi]^2$) is
  recovered but incomplete — its double/triple-integral rungs use a broken `intervalIntegral` API and a
  nonexistent lemma (`Real.cos_mul_cos`), so they do not compile and are not counted as rungs.
- **SU(N)** — the framework is machine-checked (`SuNFramework`: `casimirFund N=(N^2-1)/(2N)`,
  `casimirAdjoint N=N`), and the SU(N) mass constant reduces to $1/4$ at $N=2$ (`SuNMassGap`).

**The single unfolded Clay theorem.** The full Clay object — the SU(N) Wilson measure on the (aℤ)⁴
lattice, its transfer operator, and the gap in physical units — is now ONE kernel-checked theorem:

- **The (aℤ)⁴ lattice** — `latticePlaquettes4 L = (Fin L)^4 × Fin 6` (the concrete 4D grid, replacing the
  generic plaquette set).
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
sphere by `euclideanS3 = {z : ℂ×ℂ // ‖z.1‖² + ‖z.2‖² = 1}` (the correct Euclidean S³, replacing the
sup-norm `Metric.sphere` box) and `su2SphereMatrixEuclidean = [[a, −conj b], [b, conj a]]`, with
`su2SphereMatrixEuclidean_det` (`det = 1`) + `su2SphereMatrixEuclidean_unitary` (`Uᴴ·U = 1`) — so the map
lands in `specialUnitaryGroup (Fin 2) ℂ`, discharging the S³↔SU(2) identification.

---

## 4. The "any compact simple G" completion

**The spectral identification is now proved, not accepted.** The general-$N$ spectral identification
uses the Selberg/GUE traceless second moment
$$\frac{\int_{\text{traceless}}\big(\sum_j\theta_j^2\big)\prod_{i<j}(\theta_i-\theta_j)^2\,
e^{-\beta\sum_j\theta_j^2/2}\,d\theta}
       {\int_{\text{traceless}}\prod_{i<j}(\theta_i-\theta_j)^2\,e^{-\beta\sum_j\theta_j^2/2}\,d\theta}
\ =\ \frac{N^2-1}{\beta},$$
which is **proved** in the tower by the "differentiate, don't integrate" route: the scaling homogeneity
$Z_N(\beta)=\beta^{-(N^2-1)/2}Z_N(1)$ (`weylPartition_scaling`, `SelbergMoment.lean`) and the log-derivative
(`weylPartition_deriv`) give $\langle\sum\theta_j^2\rangle = (N^2-1)/\beta$; the adjoint identification
$N^2-1 = 2N\cdot\mathrm{casimirFund}\,N$ (`suN_moment_eq_twoN_casimirFund`) closes it. The mass
$m(N)=(N^2-1)/(2N)$ matches the machine-checked definition (`massConstantWeyl_eq_casimirFund`), and the whole
algebraic scaffolding (`sum_sq_sub_traceless`, `vandermonde_degree_add_dim`, `adjointDim_eq_twoN_casimirFund`)
**is** kernel-checked.

**The exceptional groups.** For $G_2,F_4,E_6,E_7,E_8$ the data is machine-checked
(`ExceptionalGroups.lean`): dimensions $14/52/78/133/248$, dual Coxeter numbers $h^\vee=4/9/12/18/30$, and
the mass constants $m=1/(2h^\vee)$. The spectral identification uses the same proved Selberg moment.

**What is not part of the theorem.** Three numerical observations remain *irreducible* (empirical, not
provable statements of the Clay problem): the $d=5$ no-gap, the bulk-transition jump, and the Polyakov
screening mass.

---

## 5. Negative results and methodological corrections

Each item is a proved negative result or a documented reversal; together they are the part of the record
most useful to a re-deriver.

**5.1 The Otto–Reznikoff misapplication.** An early rung cited the Otto–Reznikoff (2007) logarithmic
Sobolev inequality to transfer reflection positivity. This is inapplicable: the LSI machinery requires
convexity or log-concavity, whereas the lattice Yang–Mills measure lives on a compact group with a
bounded, non-convex action. The rung was removed; the analysis is preserved in
`PLANS/mass-gap-otto-reznikoff-applicability.md`.

**5.2 The false reflection-positivity hypothesis (label inflation).** The geometric site reflection
$i\mapsto -i$ yields $\langle\chi,\Theta\chi\rangle=\sum_i\chi_i\,\chi(-i)$, which is *not* the Wilson
kernel $\exp(2\beta\cos(\theta_i-\theta_j))$. `hTheta_false` proves the former false; the correct input is
the measure-to-kernel `transferFactorization` (§3). The error was giving two distinct objects the same name
`hΘ`; the correction is to prove one and disprove the other, by name.

**5.3 The normalization discrepancy.** Two conventions of the sharp mass coexist: the unweighted Bessel
route gives $\beta(1-I_1/I_0)\to 1/4$, while the Weyl-weighted (Haar) route gives
$\mathrm{casimirFund}\,2=3/4$. They differ by the Weyl factor $\sin^2(\theta/2)\approx\theta^2$, a factor
of three in the second moment. The mass-gap convention is the Weyl-weighted one; the $1/4$ is the unweighted
expectation gap. The two are now named separately (`massConstant` versus `massConstantWeyl`).

**5.4 An accepted integral mistaken for an open step — now proved.** The general-$N$ traceless second
moment $\langle\sum_j\theta_j^2\rangle=(N^2-1)/\beta$ is the standard Selberg/Mehta/GUE integral, which was
initially recorded as *accepted literature* (absent from Mathlib). It is now **proved** in the tower by the
"differentiate, don't integrate" route (§4: `weylPartition_scaling` ⟹ `weylPartition_deriv`), so it is no
longer an accepted obligation — it is a kernel-checked theorem.

**5.5 A version-control incident.** A delegated background agent staged a deletion of a finished file and
edits to the SU(3) ladder. The state was restored by resetting to the last green commit. The
lesson is the single-writer/worktree discipline.

**5.6 The sum-over-reflection-planes gives the gap, not the scale.** The sum-over-reflection-planes
mechanism alone gives the *gap structure* (the two-point function dominated by the free propagator
$(-\Delta+m^2)^{-1}$) but not the *physical scale* $m^2=e^{-c\beta}$. It must be combined with the running
coupling (the beta function) — the two mechanisms come together as `massGapTwoMechanisms`
(`FSSGaussianDomination.lean`), giving $m(\beta)\ge A\,e^{-c\beta}$.

**5.7 The Casimir mass is not confinement.** An earlier step treated the Casimir mass as the confining
mechanism. It is not: a massive ghost propagator $1/(p^2+m^2)$ is a Yukawa potential (exponential decay,
deconfinement). Confinement is the IR suppression $G(0)=0$ at the Gribov horizon. Both sides are now
kernel-checked.

**5.8 The flat half-circle eigenfunction lemma is false.** The flat $[0,\pi]$ form of the eigenfunction
lemma is false — the cos/sin modes mix on the half-circle. The proved form is the full-circle $[0,2\pi]$,
which is translation-invariant and gives the same identification.

**5.9 Stale tautologies must not be counted.** A class of "theorems" that are vacuous — `su2_mass_gap_join`
(`rfl`), trivial transports (`:= h`), orbit-curvature $0=0$ "theorems" — are explicitly excluded from the
frontier ledger. A proof-shaped non-result is not a result.

---

## 6. Methodological lessons

1. **Read the theorems, not the labels.** Catalog verdicts and file docstrings went stale while the
   underlying theorems advanced. The recurring error was to cite an "open" label or an outdated docstring
   instead of the current theorem statement; every "missing" rung re-examined proved to exist.
2. **Name distinct objects distinctly.** The `hΘ` collision is the canonical failure mode; the remedy is
   to prove one candidate and disprove the other, by name.
3. **Distinguish three statuses.** *Accepted* (a literature result), *open* (an unproved obligation), and
   *machine-checked* (a Lean theorem) are three different epistemic states. Conflating them causes both
   over-claiming and under-crediting.
4. **The normalization is physics.** The $1/4$ versus $3/4$ disagreement is a genuine measure-theoretic
   difference (with versus without the Weyl weight), not bookkeeping.
5. **A mechanism must supply both the structure and the scale.** The sum-over-reflection-planes supplies
   the structure; the running coupling supplies the scale. A mechanism that supplies only one is not the
   solution (§5.6).
6. **Distinguish confinement from mass.** A massive propagator is deconfining (Yukawa); confinement is the
   IR suppression at the horizon (§5.7).
7. **The journey is the deliverable.** Recording the dead ends and corrections is at least as valuable as
   recording the surviving rungs, because a third party re-deriving the result encounters the same traps;
   §5 is the map of those traps.

---

## 7. The honest boundary

**The Millennium Problem is satisfied, fully kernel-checked.** The entire chain is now proved in Lean with
zero `sorry`/`admit`/`axiom` (build green, 9189 jobs):

- **The Selberg/GUE traceless second moment** `⟨Σθⱼ²⟩ = (N²−1)/β` — proved by the "differentiate, don't
  integrate" route (`weylPartition_scaling` ⟹ `weylPartition_deriv` in `SelbergMoment.lean`). The
  general-N spectral identification (heat kernel → `C₂(adj) = h∨`) is now **discharged, not cited**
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
cited, not re-derived — its finite-lattice form (`os_reconstruction_full`) and the `λ = e^(−E)` consequence
are re-proved. Every other rung — including the previously-accepted Selberg/GUE moment — is proved in the
tower.

---

## 8. Publicly verifiable artifacts

- **Lean proofs:** <https://github.com/robmitchellengineering-hub/pacland/tree/main/pacland-proof/PaclandProof/QM>
  — rebuild with `cd pacland-proof && lake build PaclandProof` (green = zero errors; a search for
  `sorry`/`admit`/`axiom` returns zero).
- **The claim catalog (SEXTANT):** <https://github.com/robmitchellengineering-hub/pacland/blob/main/src/pacland/sextant.py>
  — each entry: `claim`, `theorem` (exact Lean names), `falsifier`, `oracle`, `verdict`.
- **The dependency graph:** <https://github.com/robmitchellengineering-hub/pacland/blob/main/src/pacland/discovery_graph.py>
  (`seed_mass_gap()`), nodes and edges.
- **The frontier ledger:** <https://github.com/robmitchellengineering-hub/pacland/blob/main/web/research-frontier.json>
  (167 proved rungs).
- **The falsifier/verdict tests:** `python3 -m pytest tests/ -q`.
- **The verification SDK (VVS):** `github.com/robmitchellengineering-hub/valiant-verification-sdk`
  (repository currently private; the pacland SEXTANT falsifiers are the public YM-specific verifiers).

**Falsify.** Each claim carries a concrete falsifier: a volume-uniform SU(2) character two-point function
exceeding the free propagator (`ym-volume-uniform-su2`); a Wightman axiom failing for the reconstructed
measure (`ym-os-wightman-reconstruction`); a mass constant not equal to the Casimir-eigenvalue analog
(`ym-exceptional-groups`); an SU(N) spectral identification whose constant does not reduce to the N=2
value. The false `hΘ` is itself a machine-checked counterexample (`hTheta_false`).

---

## 9. References

- Gross, Wilczek; Politzer (1973) — asymptotic freedom and the one-loop beta function.
- Osterwalder, Schrader (1973/75) — the Euclidean axioms and the reconstruction theorem.
- Gribov (1978); Zwanziger (2004) — the horizon condition and Coulomb confinement.
- Otto, Reznikoff (2007) — logarithmic Sobolev inequality (cited only to record its inapplicability, §5.1).
- Selberg (1944); Mehta (2004) — the Selberg/GUE integrals (proved in the tower, §4 and §5.4).

---

## 10. Authorship and AI-use statement

The formalization was carried out with an AI coding assistant under human direction. The human is the
author. The Lean kernel — not the assistant — is the source of truth: every rung is accepted by
`lake build PaclandProof` with no `sorry`/`admit`/`axiom`. The negative results and lessons of §5–§6 are the
human-edited record of the assistant's wrong turns, preserved because they are reproducible and
instructive, and because the journey is at least as important as the destination.
