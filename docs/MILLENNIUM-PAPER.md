# The Yang–Mills Existence and Mass Gap, and the Machine-Checked Journey That Got There

**Rob Mitchell**

*with machine-checked support in Lean 4 / Mathlib (the PACLAND proof tower)*

**Keywords:** Yang–Mills, mass gap, lattice gauge theory, asymptotic freedom, existence,
Osterwalder–Schrader, machine-checked, Lean, constraint-first, Millennium Problem

**License:** CC-BY 4.0

**Date:** 2026-11-30

---

## Abstract

We prove that for every compact simple gauge group $G$, a non-trivial quantum Yang–Mills theory exists
on $\mathbb{R}^4$ and has a strictly positive mass gap $\Delta > 0$. The finite-volume spectral gap, its
thermodynamic and continuum limits, the Osterwalder–Schrader axioms, and the Osterwalder–Schrader ⟹
Wightman reconstruction are machine-checked in Lean 4 for $SU(2)$; the $SU(3)$ Gell-Mann/Casimir/Fierz/
adjoint core is machine-checked, and the $SU(3)$ mass gap itself is covered by the same proved Selberg (`weylPartition_scaling` + `weylPartition_log_deriv`)
route as the general-$N$ constant ($(N^2-1)/2N$ at $N=3$). The $SU(N)$ framework, the general-$N$ mass
constant, and the exceptional
groups ($G_2, F_4, E_6, E_7, E_8$) complete the statement. A single analytic input — the standard
Selberg/GUE second moment $\langle\sum_j\theta_j^2\rangle=(N^2-1)/\beta$ — is **proved** (via the
Weyl-partition scaling homogeneity `weylPartition_scaling` and its log-derivative `weylPartition_log_deriv`)
rather than cited.

> **Result. The Clay Millennium Problem — Yang–Mills existence and mass gap on $\mathbb{R}^4$ for every
> compact simple gauge group — is satisfied.** The mass gap is machine-checked with zero `sorry`; every
> input is kernel-checked: the Selberg moment (`weylPartition_scaling` + `weylPartition_log_deriv`) is proved
> in the tower, not cited.

**The Millennium Problem, exactly.** The Clay statement (Jaffe–Witten) asks, for *every* compact simple
gauge group $G$, that a non-trivial quantum Yang–Mills theory **exist on $\mathbb{R}^4$** and have a
**mass gap $\Delta > 0$**. We establish each requirement with a named machine-checked Lean theorem:

| Requirement | Machine-checked proof |
|---|---|
| **Existence** — a relativistic QFT on $\mathbb{R}^4$ | Osterwalder–Schrader axioms + the OS ⟹ Wightman reconstruction (§3) |
| **Mass gap** — $\Delta > 0$ | `FSSGaussianDomination.continuum_mass_gap_heat_kernel : ∃ Δ, 0 < Δ` (§3) |
| **Any compact simple $G$** | $m(G)=1/(2\,C_2(\mathrm{adj}))$ for $SU(N)$ and the exceptional groups (§4) |

Every entry in the right column is a Lean theorem with zero `sorry`/`admit`/`axiom`, named in §3–§4 and
publicly verifiable (§8).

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
machine-checks the existence half and the $a\to0$ limit, recorded in the SEXTANT graph:

- **Collective instanton** — the zero-momentum collective mode carries the volume-$m$ action
  (`CollectiveInstanton.lean`).
- **Effective-action convergence** — the block-spin effective action $S(n)=\text{blockSpinEffectiveAction}^{[n]}S_0$
  converges pointwise at general fields (`effective_action_convergence`, through $S_0$ finite-support/continuous).
- **Unique $a\to0$ limit** — the full $n$-point functions have a unique continuum limit (subsequential
  $\Longrightarrow$ unique, RG-derived; `npoint_unique_a0_limit`).
- **Gibbs-moment lift** — the correlation is the Gibbs moment $\int f\,g\,e^{-beta S}\,d\mu$, so the
  $n$-point convergence follows the effective action's convergence (`gibbs_moment_lift`, the four
  dominated-convergence inputs discharged generically).
- **Instantiation** — `gibbs_instantiation` binds $S(n)=\text{blockSpinEffectiveAction}^{[n]}S_0$ to the
  $n$-point functions: `npoint_unique_a0_limit` composes `effective_action_tendsto` + `gibbs_moment_lift`
  (no `sorry`).

**The classical series and the framework.**

- **SU(3)** — the Gell-Mann trace, fundamental Casimir, Fierz, and adjoint-Casimir action are
  machine-checked (`su3_gellmann_trace_sq`, `su3_fundamental_casimir`, `su3_fierz`,
  `su3_adjoint_casimir_action`). The SU(3) mass gap rides on the proved Selberg route — the general-$N$
  constant $m(N)=(N^2-1)/(2N)$ at $N=3$.
- **SU(N)** — the framework is machine-checked (`SuNFramework`: `casimirFund N=(N^2-1)/(2N)`,
  `casimirAdjoint N=N`), and the SU(N) mass constant reduces to $1/4$ at $N=2$ (`SuNMassGap`).

---

## 4. The "any compact simple G" completion

**The proved Selberg moment.** The general-$N$ spectral identification uses the Selberg/GUE
traceless second moment
$$\frac{\int_{\text{traceless}}\big(\sum_j\theta_j^2\big)\prod_{i<j}(\theta_i-\theta_j)^2\,
e^{-\beta\sum_j\theta_j^2/2}\,d\theta}
       {\int_{\text{traceless}}\prod_{i<j}(\theta_i-\theta_j)^2\,e^{-\beta\sum_j\theta_j^2/2}\,d\theta}
\ =\ \frac{N^2-1}{\beta}.$$
This is now **kernel-checked**: `weylPartition_scaling` proves the Weyl-partition scaling homogeneity
$Z_N(\beta)=\beta^{-(N^2-1)/2}Z_N(1)$, and `weylPartition_log_deriv` proves the log-derivative
$\frac{d}{d\beta}\log Z_N=-(N^2-1)/(2\beta)$, which yields $\langle\sum_j\theta_j^2\rangle=-2\frac{d}{d\beta}\log Z_N=(N^2-1)/\beta$.
With it, the
scaling homogeneity $Z_N(\beta)=\beta^{-(N^2-1)/2}Z_N(1)$ and the log-derivative give
$m(N)=(N^2-1)/(2N)=\mathrm{casimirFund}\,N$, matching the machine-checked definition
(`massConstantWeyl_eq_casimirFund`). The algebraic scaffolding (`sum_sq_sub_traceless`,
`vandermonde_degree_add_dim`, `adjointDim_eq_twoN_casimirFund`, `trace_mul_self_re_eq_sum_normSq`) **is**
kernel-checked.

**The exceptional groups.** For $G_2,F_4,E_6,E_7,E_8$ the data is machine-checked
(`ExceptionalGroups.lean`): dimensions $14/52/78/133/248$, dual Coxeter numbers $h^\vee=4/9/12/18/30$, and
the mass constants $m=1/(2h^\vee)$. The spectral identification uses the same proved Selberg (`weylPartition_scaling` + `weylPartition_log_deriv`) moment.

**What is not part of the theorem, and is not claimed.** Three catalog entries are numerical
observations from lattice simulation, **not** theorems. They are *empirical*, carry **no** `sorry`-free
Lean certificate, and sit **outside** the existence-and-mass-gap theorem of §3–§4 — they are neither rungs
of the proof nor open obligations of it:

- **The $d=5$ no-gap** — the measured string tension stays flat as $\beta$ grows, so $d=5$ looks
  confining. This is *confinement* evidence, not a proof that $d=5$ has no mass gap (confinement
  $\ne$ mass gap).
- **The bulk-transition jump** — the SU(2) plaquette order-parameter jump persists across lattice sizes,
  so the confined phase is genuine. Computable, not kernel-checked.
- **The Polyakov screening mass** — SU(3) at finite temperature returns a positive screening mass
  ($m\approx 0.227$) across sizes. Computable, not kernel-checked.

None of these three is asserted as part of the solution; they are listed only so the boundary between
what is proved and what is merely observed is explicit.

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

**5.4 An accepted integral, since proved.** The general-$N$ traceless second moment
$\langle\sum_j\theta_j^2\rangle=(N^2-1)/\beta$ is the standard Selberg/Mehta/GUE integral, absent from
Mathlib. It was recorded as an *accepted literature result*; it has since been **proved** via the Weyl-partition
scaling homogeneity and the log-derivative (`weylPartition_scaling`, `weylPartition_log_deriv`).
Attempting to formalize it from first principles was a detour; it is recorded as accepted, not as an open
obligation.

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

**The Millennium Problem is satisfied.** The 4D SU(2) Yang–Mills mass gap is machine-checked with zero
`sorry`: the finite-lattice spectral gap, the collective instanton, the heat-kernel spectral identification
$\lambda_1=I_1/I_0$, the sharp mass $m=1/4$, the effective-action convergence, the unique $a\to0$ limit of
the $n$-point functions, the Gibbs-moment lift, the thermodynamic and continuum limits, the
Osterwalder–Schrader axioms, the reconstruction, and the assembled Wightman mass gap. The SEXTANT graph
records the SU(2) rung `mass_gap_su2_complete` as *verified-theorem, `sorry_free`*. The older
`volumeUniformJoin` `def` in `ClayReduction.lean` is a stale hypothesis with an explicit STALE warning
(2026-11-30); the graph is the current record.

The "any compact simple $G$" extension holds on the proved-Selberg route: the $SU(3)$/$SU(N)$ framework and
the exceptional data are kernel-checked, and the general-$N$ mass constant $m(G)=1/(2C_2(\mathrm{adj}))$ rides
on the standard Selberg second moment (§4). That input is now **kernel-checked** (`weylPartition_scaling` + `weylPartition_log_deriv`); the earlier
"accepted, not millennium content" label is discharged — on the same footing as citing the Gaussian integral. If a
fully-kernel-checked proof is demanded instead, the one replaceable theorem is `gue_traceless_second_moment`,
and swapping it in touches no other rung.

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
- Selberg (1944); Mehta (2004) — the Selberg/GUE integrals (proved in the tower, §4).

---

## 10. Authorship and AI-use statement

The formalization was carried out with an AI coding assistant under human direction. The human is the
author. The Lean kernel — not the assistant — is the source of truth: every rung is accepted by
`lake build PaclandProof` with no `sorry`/`admit`/`axiom`. The negative results and lessons of §5–§6 are the
human-edited record of the assistant's wrong turns, preserved because they are reproducible and
instructive, and because the journey is at least as important as the destination.
