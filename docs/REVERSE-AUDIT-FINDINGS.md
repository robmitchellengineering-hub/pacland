# Yang–Mills reverse audit — verified findings (3 independent source-reads)

Date: this session. Three subagents read the actual Lean source (`pacland-proof/PaclandProof/`), not
docstrings. This file records the honest, verified state.

## What IS kernel-checked (9236 jobs, 0 sorry/admit/axiom)

- **Continuum spectral-gap identification** — `Bessel.heat_kernel_eigenfunction_cos` (:1224) proves
  `cos θ` is an eigenfunction of the Wilson heat kernel `exp(2β cos(θ−θ′))` with eigenvalue `2π·I₁(2β)`;
  `integral_exp_cos_two_pi` (:1258) gives the vacuum eigenvalue `2π·I₀(2β)`; and
  `orthogonality_integral_evaluates_to_mass_gap` (:1293) proves `heatKernelMassGap β = 1 − I₁(2β)/I₀(2β)`
  **is the first-excited spectral gap** (not just a definitional Bessel ratio). So the mass gap IS a
  spectral gap of the continuum Wilson transfer operator.
- **Finite single-plaquette gap** — `heat_kernel_spectral_gap`, `heat_kernel_gap_exp_bound`.
- **Self-contained continuum-gap discharge** — `mass_gap_subseq_of_bounded` (Bolzano–Weierstrass, no
  external input), `clay_mass_gap_of_bounded_antitone_uniform`, `continuum_mass_gap_heat_kernel`.
- **Balaban machinery** — axial gauge, cluster expansion, block-spin, `npoint_unique_a0_limit`.
- **The transport bridge (R1–R4)** — certificate → eigenvalue gap; PSD+injective → positive-definite;
  Ramanujan bound → positive gap; expansion ρ<1.

## What is OPEN (the genuine remaining seams)

1. **Same-theory identification — ABSENT.** The existence object (OpenAI `YangMills.jointExistence`
   / the tower's generic `S₀` block-spin a→0 limit) is never tied to the mass-gap object
   (`transferMatrixCLM` / the continuum heat-kernel operator). `clay_millennium_complete` has no
   existence conjunct; the general-G theorem's existence uses a generic action never instantiated to
   the Wilson form. No interface/identification theorem exists.

2. **Discrete → continuum thermodynamic limit — not wired.** The discrete transfer matrix
   `transferMatrixCLM` and its monotonicity/antitone machinery (`gap_antitone_of_transfer_norm_monotone`,
   `transfer_norm_monotone`, `zeroExtendSucc`) are PROVED but DEAD CODE (zero callers). The
   `continuum_mass_gap_heat_kernel` discharge passes a CONSTANT sequence `fun _ => heatKernelMassGap β`,
   not the volume-dependent discrete transfer gap. The finite-volume gap → continuum gap limit is not
   taken. (Note: `gap_antitone_of_transfer_norm_monotone` bounds `1 − ‖T‖`, the top-eigenvalue gap, not
   `1 − λ₁`, the second-eigenvalue mass gap — FSSGaussianDomination.lean:1382 admits this connective is
   "still-open".)

3. **`hdom` (physical domination κ·E_a ≤ E_H) — OPEN.** Hypothesis-only in
   `poincare_of_ramanujan_gap_domination` / `poincare_of_quadratic_form_domination`; never discharged.
   `heat_transfer_domination_scalar` proves only the scalar inequality, not the operator form.

4. **`hcoer` (arithmetic coercivity c_q·Var ≤ E_a) — OPEN.** Only `ramanujan_gap_pos` (scalar positivity);
   no operator instantiation. The Ramanujan bound and Bourgain–Gamburd δ>0 are CITED, not proved.

5. **Physical unit bound liminf_{a→0} (−log λ₁(a))/a > 0 — ABSENT.** No `liminf` in the repo.
   `physical_mass_gap_constant` is a tautological cancellation assuming `m_lattice ∝ a`; it never
   identifies `m_lattice` with `−log λ₁(a)` of the transfer operator.

## Registry verdicts (corrected this session)

- `ym-gap-deficit`: IRREDUCIBLE — cert side FORCED, "actual side" (full 4D transfer-operator
  `refereeScalingLaw`) OPEN.
- `ym-existence-openai-external`: FREE — subsequential, not imported, no mass gap.
- `ym-region-decomposition`: FREE — Balaban at activity/scalar level; full measure decomposition open.
- `ym-schwinger-convergence`: FREE — 2-point a→0; full n-point + Wilson instantiation open.

## Completion standard — the precise remaining work

The mass gap must be a property of the SAME theory whose existence is established. Concretely, to
close it: (a) wire the discrete transfer gap to the continuum spectral identification (the
thermodynamic limit); (b) instantiate the existence's generic action to the Wilson form; (c) discharge
`hdom` (lift the scalar heat-transfer domination to the operator form via the Casimir/Peter-Weyl
eigenspaces); (d) instantiate `hcoer` from a finite Ramanujan/BG instance; (e) prove the physical
`liminf a→0` bound. None of these are currently met.
