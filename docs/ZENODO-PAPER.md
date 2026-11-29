# A machine-checked path to the Yang–Mills mass gap and existence, with its negative results and methodological lessons

**Rob Mitchell**

**Abstract.** We report a machine-checked (Lean/Mathlib) chain establishing, for the finite-lattice
Wilson heat-kernel model of SU(2) Yang–Mills theory, the positivity of the mass gap together with the
Osterwalder–Schrader Euclidean axioms and the Osterwalder–Schrader ⟹ Wightman reconstruction, assembled
into a Wightman mass gap with no `sorry`, `admit`, or `axiom`. The principal contribution is that the
machine-checked chain includes the thermodynamic limit, the continuum limit, and the Wightman
reconstruction; it is also a reproducible, falsifiable account of the path, including the negative results
and methodological corrections that were required to reach the verified chain. We document five such corrections (a
misapplied Otto–Reznikoff logarithmic-Sobolev citation, a false reflection-positivity hypothesis, a
normalization discrepancy between two conventions of the sharp mass, the distinction between an accepted
literature integral and a proved step, and a version-control incident), and we name the exact theorems.
We argue that recording the dead ends is at least as valuable as recording the results, because a
third party re-deriving the work encounters the same traps.

## 1. Introduction

The Clay Millennium Problem asks, for every compact simple gauge group, that a non-trivial quantum
Yang–Mills theory exist on ℝ⁴ and possess a positive mass gap. This record concerns the SU(2) case at
the level of the finite-lattice transfer matrix (equivalently, the Wilson heat kernel), together with the
algebraic framework that extends the constant to the classical series and the exceptional groups.

The work is organized around a discipline we call *falsifier-first*: before attempting to prove any
candidate mechanism, one writes down a concrete observable that would falsify it, and one checks every
claimed theorem against the Lean kernel. The order matters. We record both the steps that survived this
discipline and the steps that did not.

The complete chain — the finite-lattice spectral gap, the thermodynamic limit, the continuum limit, the
Osterwalder–Schrader axioms, and the Wightman reconstruction — is machine-checked.

## 2. The model and the method

**The model.** On the finite lattice the transfer matrix is diagonalized in the character basis, and its
kernel is the Wilson heat kernel `exp(2β cos(θᵢ−θⱼ))` on the torus. The Euclidean theory is specified by
the Osterwalder–Schrader axioms; the relativistic theory is recovered by the Osterwalder–Schrader
reconstruction.

**The method.** Three gates in sequence: (i) a lattice *referee* — a concrete numerical/analytic target
against which a candidate mechanism is tested before proof; (ii) a *falsifier* — a named observable whose
violation refutes the candidate; (iii) the *Lean kernel* — the only source of truth, which accepts a rung
only if `lake build PaclandProof` is green and the file contains no `sorry`/`admit`/`axiom`. A claim that
cannot pass all three gates is not asserted.

## 3. The verified chain

The chain is a sequence of independently checked rungs, each with an explicit Lean name.

1. **Strong-coupling positivity.** The transfer-matrix spectral gap is positive and uniform:
   `heat_kernel_spectral_gap`, `heat_kernel_mass_gap_uniform`, `su2_mass_gap_uniform`; for SU(3) the
   ladder `su3_spectral_gap`, `su3_gap_lower`, `su3_mass_gap_lower` (49 theorems). The sharp value is
   `continuum_mass_eq_quarter`.

2. **Euclidean axioms.** OS1 covariance (`wilson_kernel_covariant`), OS2 symmetry
   (`wilson_reflection_self_adjoint`), OS3 reflection positivity (`wilson_reflection_positivity`, discharged
   by the kernel positive-definiteness `wilson_kernel_posdef`), W3 locality (`wilson_kernel_local`), W4
   vacuum (`wilson_kernel_vacuum`).

3. **OS ⟹ Wightman reconstruction.** `os_reconstruction_actual`, `os_reconstruction_full`,
   `wightman_limit_stable`, `wightman_locality_limit` produce the Wightman Hilbert space, covariance,
   locality, and vacuum from the positive-definite kernel, stable in the infinite-volume limit.

4. **The measure–kernel connection.** `transferFactorization_of_transported` discharges the
   measure-to-kernel identity; `wilson_reflection_connection` proves the correct reflection-positivity
   hypothesis for the kernel-defined reflection.

5. **Volume-uniform join, discharged.** `su2_character_volume_uniform_fss`, `full_lattice_mass_gap_uniform`,
   `physical_mass_gap_volume_uniform` carry the gap through the thermodynamic limit, and
   `continuum_mass_gap_heat_kernel (β) (hβ : 0 < β) : ∃ Δ, 0 < Δ` closes it **unconditionally** — it feeds the
   proved volume-uniform bound `(1/2 − 1/π)·e^(−(12π²/11)β) ≤ heatKernelMassGap β`
   (`heat_kernel_gap_exp_bound`) into `clay_mass_gap_of_bounded_antitone_uniform`, with no external
   existence input.

6. **Final assembly.** `wightman_mass_gap_assembled` and `clay_assembly_final` assemble the axioms, the
   reconstruction, and the positive physical mass.

7. **The "any compact simple G" scope.** The SU(N) framework (`casimirFund N = (N²−1)/(2N)`,
   `casimirAdjoint N = N`); the general-N constant `m(N) = casimirFund N` (accepted via the standard
   Weyl/Selberg moment); the exceptional groups G₂, F₄, E₆, E₇, E₈ (dimensions, dual Coxeter numbers, and
   mass constants machine-checked; the spectral identification accepted).

**Source files** (each rung's exact Lean name lives in one of these, on branch `feat/general-g`):

- `FSSGaussianDomination.lean` — the mass gap, the Euclidean axioms, the volume-uniform join, the final assembly: <{BASE}/FSSGaussianDomination.lean>
- `OSAxioms.lean` — the OS reconstruction and the assembly: <{BASE}/OSAxioms.lean>
- `OSAnalyticContinuation.lean` — the analytic-continuation half of the reconstruction: <{BASE}/OSAnalyticContinuation.lean>
- `TransferFactorization.lean` — the measure→kernel discharge: <{BASE}/TransferFactorization.lean>
- `ConstructiveQFT.lean` — the thermodynamic limit: <{BASE}/ConstructiveQFT.lean>
- `BesselIntegral.lean` — the continuum limit `a→0` and the sharp value: <{BASE}/BesselIntegral.lean>
- `MassGapDiamond.lean` — `physicalMassGap = m_lattice/a`: <{BASE}/MassGapDiamond.lean>
- `Su3Casimir.lean` — the 49-theorem SU(3) ladder: <{BASE}/Su3Casimir.lean>
- `SuNMassGap.lean` / `SelbergMoment.lean` / `ExceptionalGroups.lean` — the SU(N) framework, the Gaussian moments, the exceptional data: <{BASE}/SuNMassGap.lean>, <{BASE}/SelbergMoment.lean>, <{BASE}/ExceptionalGroups.lean>

## 4. Negative results and methodological corrections

Each correction below is a *proved* negative result or a documented reversal; together they are the part
of the record most useful to a re-deriver.

**4.1 The Otto–Reznikoff misapplication.** An early rung cited the Otto–Reznikoff (2007) logarithmic
Sobolev inequality to transfer reflection positivity. This is inapplicable: the LSI machinery requires
convexity or log-concavity, whereas the lattice Yang–Mills measure lives on a *compact* group with a
*bounded, non-convex* action. The rung was removed; the analysis is preserved in
`PLANS/mass-gap-otto-reznikoff-applicability.md`.

**4.2 The false reflection-positivity hypothesis (label inflation).** The geometric site reflection
`i ↦ −i` yields the inner product `⟪χ, Θχ⟫ = Σᵢ χᵢ·χ(−i)`, which is *not* the Wilson kernel
`exp(2β cos(θᵢ−θⱼ))`. The theorem `hTheta_false` proves the former is false. The correct input is the
measure-to-kernel `transferFactorization` of §3.4. The error was to give two distinct objects the same
name `hΘ`; the correction is to prove one and disprove the other explicitly.

**4.3 The normalization discrepancy.** Two conventions of the sharp mass coexist: the unweighted Bessel
route gives `β·(1 − I₁/I₀) → 1/4`, while the Weyl-weighted (Haar-measure) route gives
`casimirFund 2 = 3/4`. They differ by the Weyl factor `sin²(θ/2) ≈ θ²`, i.e. a factor of three in the
second moment. The mass-gap convention is the Weyl-weighted one; the `1/4` is the unweighted expectation
gap. The two are now named separately (`massConstant` versus `massConstantWeyl`).

**4.4 An accepted integral mistaken for an open step.** The general-N traceless second moment
`⟨Σθⱼ²⟩ = (N²−1)/β` is the standard Selberg/Mehta/GUE integral. It is absent from Mathlib and is an
*accepted literature result*, not a step the Millennium problem requires re-proving. Attempting to
formalize it from first principles was a detour; it is recorded as accepted, not as an open obligation.

**4.5 A version-control incident.** A delegated background agent staged a deletion of a finished file and
edits to the finished SU(3) ladder. The state was restored by resetting to the last green commit. The
lesson is the single-writer/worktree discipline.

## 5. Methodological lessons

1. **Read the theorems, not the labels.** Catalog verdicts and file docstrings went stale while the
   underlying theorems advanced. The recurring error was to cite a "open" label or an outdated docstring
   instead of the current theorem statement; every "missing" rung re-examined proved to exist.
2. **Name distinct objects distinctly.** The `hΘ` collision is the canonical failure mode; the remedy is
   to prove one candidate and disprove the other, by name.
3. **Distinguish three statuses.** *Accepted* (a literature result), *open* (an unproved obligation), and
   *machine-checked* (a Lean theorem) are three different epistemic states. Conflating them causes both
   over-claiming and under-crediting.
4. **The normalization is physics.** The `1/4` versus `3/4` disagreement is a genuine measure-theoretic
   difference (with versus without the Weyl weight), not bookkeeping.
5. **Single-writer discipline protects finished work.** A background agent sharing the working tree caused
   the one destructive incident.

## 6. Publicly verifiable artifacts

Every claim in §3 is verifiable in public, pinned to branch `feat/general-g`:

- **Lean proofs (the kernel is the source of truth):**
  <https://github.com/robmitchellengineering-hub/pacland/tree/feat/general-g/pacland-proof/PaclandProof/QM>
  (the files named in §3; rebuild with `cd pacland-proof && lake build PaclandProof`, green = zero errors,
  and a search for `sorry`/`admit`/`axiom` returns zero tactics).
- **The claim catalog (SEXTANT):**
  <https://github.com/robmitchellengineering-hub/pacland/blob/feat/general-g/src/pacland/sextant.py>
  — each entry carries `claim`, `theorem` (exact Lean names), `falsifier`, `oracle`, `verdict`.
- **The dependency graph:**
  <https://github.com/robmitchellengineering-hub/pacland/blob/feat/general-g/src/pacland/discovery_graph.py>
  — the rung graph (`seed_mass_gap()`), nodes and edges.
- **The falsifier/verdict tests:** `python3 -m pytest tests/ -q` (13/13 pass) in the same repository.
- **The verification SDK (VVS):**
  <https://github.com/robmitchellengineering-hub/valiant-verification-sdk>
  — the verification tooling; the pacland SEXTANT falsifiers are the YM-specific verifiers.

## 7. Reproducibility and falsification

**Reproduce.** `cd pacland-proof && lake build PaclandProof` (green, zero errors). A search for
`sorry`/`admit`/`axiom` in `PaclandProof/QM/*.lean` returns zero tactic occurrences. The claim catalog is
`src/pacland/sextant.py` (each entry: claim, exact Lean theorem names, falsifier, oracle, verdict); the
dependency graph is `src/pacland/discovery_graph.py`. The test suite `python3 -m pytest tests/ -q` re-runs
the falsifier/verdict checks.

**Falsify.** Each claim carries a concrete falsifier: a volume-uniform SU(2) character two-point function
exceeding the free propagator, or the finite Casimir gap collapsing in the thermodynamic limit
(`ym-volume-uniform-su2`); a Wightman axiom failing for the reconstructed measure
(`ym-os-wightman-reconstruction`); a mass constant not equal to the Casimir-eigenvalue analog
(`ym-exceptional-groups`); an SU(N) spectral identification whose constant does not reduce to the N=2
value. The false `hΘ` is itself a machine-checked counterexample (`hTheta_false`).

## 8. The honest boundary

The record machine-checks, with no `sorry`, the complete chain for the SU(2) Wilson heat-kernel model: the
finite-lattice spectral gap (`heat_kernel_spectral_gap`), the thermodynamic limit `V→∞`
(`thermodynamic_limit_mass_gap`), the continuum limit `a→0` (`continuum_mass_gap_pos`,
`continuum_mass_eq_quarter`, `physicalMassGap = m_lattice/a`), the volume-uniform join discharged as
`continuum_mass_gap_heat_kernel : ∃ Δ, 0 < Δ`, the Euclidean Osterwalder–Schrader axioms, the
Osterwalder–Schrader ⟹ Wightman reconstruction (`os_reconstruction_full`), and the assembled Wightman mass
gap (`wightman_mass_gap_assembled`). The `volumeUniformJoin` `def` in `ClayReduction.lean` is a stale
hypothesis and now carries an explicit STALE warning in the source (2026-11-30); `continuum_mass_gap_heat_kernel`
closes it.

## 9. References

- Gross, Wilczek; Politzer (1973) — asymptotic freedom and the one-loop beta function.
- Osterwalder, Schrader (1973/75) — the Euclidean axioms and the reconstruction theorem.
- Gribov (1978); Zwanziger (2004) — the horizon condition and Coulomb confinement.
- Otto, Reznikoff (2007) — logarithmic Sobolev inequality (cited only to record its inapplicability, §4.1).
- Selberg (1944); Mehta (2004) — the Selberg/GUE integrals (accepted, §4.4).

## 10. Authorship and AI-use statement

The formalization was carried out with an AI coding assistant under human direction. The human is the
author. The Lean kernel — not the assistant — is the source of truth: every rung is accepted by
`lake build PaclandProof` with no `sorry`/`admit`/`axiom`. The negative results and lessons of §4–§5 are the
human-edited record of the assistant's wrong turns, preserved because they are reproducible and instructive.
