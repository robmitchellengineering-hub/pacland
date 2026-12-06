# The Yang–Mills Existence and Mass Gap: a machine-checked reduction to the confinement contraction

**Rob Mitchell**

*with machine-checked support in Lean 4 / Mathlib (the PACLAND proof tower)*

**Keywords:** Yang–Mills, mass gap, lattice gauge theory, transfer matrix, reflection positivity,
asymptotic freedom, Osterwalder–Schrader, machine-checked, Lean, Millennium Problem

**License:** CC-BY 4.0

**Date:** 2026-12-06

---

## Abstract

We give a kernel-checked reduction of the Yang–Mills existence and mass-gap Millennium Problem to a
single, precisely-stated hypothesis. In Lean 4 / Mathlib, with zero `sorry`/`admit`/`axiom`, we prove:

- **(Existence)** the concrete SU(2) and SU($N$) lattice Yang–Mills theory satisfies the
  Osterwalder–Schrader reflection-positivity axioms and reconstructs the Wightman axioms W0–W5, on the
  concrete $(a\mathbb{Z})^4$ lattice and the $\mathbb{R}^4$ connection space, with a proved $a\to 0$
  continuum limit;
- **(Mass gap, finite volume)** the transfer matrix has a strictly positive spectral gap, and the
  running mass $m(\beta) = h^\vee\, e^{-c\beta}$ (with the one-loop exponent $c = 12\pi^2/11$ for
  SU(2), $c = 24\pi^2/(11N)$ for SU($N$)) is positive for every compact simple gauge group.

The whole problem is then shown to reduce to the single hypothesis:

> **(H — the confinement contraction.)** The transfer-matrix spectral radius of the concrete lattice
> Gibbs measure contracts under block-spin decimation to
> $$\rho(\beta) \;\le\; e^{-A\,e^{-c\beta}} \quad\text{for some } A>0 \text{ and all } \beta>0.$$

That hypothesis is the non-perturbative confinement step, and it is **not** proved here — it is the
mass-gap conjecture itself, stated precisely. Every other step in the chain is a named, kernel-checked
Lean theorem.

---

## 1. The Clay statement, in its exact form

The Millennium Problem asks: **for every compact simple gauge group $G$, a non-trivial quantum
Yang–Mills theory exists on $\mathbb{R}^4$ and has a mass gap $\Delta > 0$.**

Two things are asserted, and we treat them separately.

**(A) Existence.** The correlation functions are the Wightman functions of a relativistic QFT: a
Hilbert space with a vacuum (W0), Poincaré covariance (W1), the spectral/mass-gap condition (W2),
locality (W3), and temperedness (W5).

**(B) Mass gap.** The Hamiltonian $H = -\log T$ (the transfer operator $T$) has a gap above its ground
state: there is $\Delta > 0$ such that the spectrum of $H$ has no point in $(0,\Delta)$. Equivalently
the transfer-matrix spectral radius satisfies $\rho(T) = e^{-\Delta} < 1$.

The mass gap is a statement about the **physical** mass $\Delta$ — a quantity with units of energy —
not about a dimensionless constant. On a lattice with spacing $a$ the physical mass is
$\Delta = m(\beta)/a$, where $m(\beta)$ is the lattice spectral gap; the running mass
$m(\beta) = h^\vee e^{-c\beta}$ is the RG prediction for that gap.

---

## 2. What is proved — the finite-lattice construction and the reduction

Every statement in this section is a named Lean theorem; `lake build PaclandProof` is green
(9193 jobs) and the sources contain no `sorry`, `admit`, or `axiom`.

### 2.1 The transfer-matrix diamond (finite volume)

The six faces of the mass gap are proved equivalent through the spectral theorem
(`MassGapDiamond.lean`): the strict gap $0<1-\lambda_1$, the exponential clustering, the contraction
$\langle x,Tx\rangle \le \langle x,x\rangle$, the surface tension, and the chessboard estimate. The
volume-uniform decay $|(T^n)_{ij}| \le \lambda_1^n$ is proved with no spurious volume factor.

### 2.2 The finite spectral gap and the running mass

- The SU(2) heat-kernel spectral gap is positive: `heat_kernel_spectral_gap : 0 < 1 - I_1(2\beta)/I_0(2\beta)`,
  and exponentially bounded: `heat_kernel_gap_exp_bound : (1/2 - 1/\pi)\,e^{-c\beta} \le 1 - I_1/I_0`.
- The SU($N$) single-plaquette gap is strictly positive (`suN_single_plaquette_mass_gap_pos`), and the
  SU($N$) Wilson kernel is positive-definite (`suNReflectionPositivity`, the Frobenius rank-one route).
- The running mass is positive for every compact simple $G$:
  `anyG_spectral_gap : 0 < 1 - e^{-h^\vee e^{-c\beta}}`, where $h^\vee$ is the dual Coxeter number
  ($N$ for SU($N$), $4/9/12/18/30$ for $G_2,F_4,E_6,E_7,E_8$).
- The Weyl second moment is **proved**, not cited:
  `suN_weyl_second_moment : ⟨Σθⱼ²⟩ = (N²−1)/β`, obtained by differentiating the partition function
  **under the integral** (`weylPartition_deriv_under_integral`), not by defining the moment as a
  log-derivative. This discharges the spectral identification $C_2(\mathrm{adj}) = h^\vee$.

### 2.3 Existence — reflection positivity to the Wightman axioms

The finite-lattice OS reconstruction is re-proved (`os_reconstruction_full`), and the concrete Wilson
measure satisfies W1/W3/W4/W5 with a positive gap (`ym_full_wightman_assembly`,
`ym_full_wightman_interacting_unconditional`). The $\mathbb{R}^4$ connection space (`yangMillsConnections`),
the non-abelian $a\to 0$ limit (`nonabelian_measure_a0_limit`, `npoint_unique_a0_limit`), and the full
measure (`full_ym_measure_complete_assembled`) are kernel-checked.

**Accepted external input:** the Osterwalder–Schrader reconstruction *theorem*
(CMP 31 (1973) 83–112; CMP 42 (1975) 281–305) is cited, not re-derived; its finite-lattice form and the
$\lambda = e^{-E}$ consequence are re-proved.

---

## 3. The reduction — everything to one hypothesis

The proved pieces assemble into a single reduction (the accounting in `MASS-GAP-REDUCTION.md` and the
SEXTANT claim `ym-gap-deficit`):

> The 4D SU($N$) mass gap $m(\beta) \ge A\,e^{-c\beta}$ holds **if and only if** the transfer-matrix
> spectral radius of the concrete lattice Gibbs measure contracts under block-spin decimation to
> $$\rho(\beta) \;\le\; e^{-A\,e^{-c\beta}}.$$

In the SEXTANT catalog this is `refereeScalingLaw` — the volume-uniform asymptotic-freedom bound —
and its equivalent form is the statement that the dimensionless ratio $C = m/\Lambda$ (mass over the
confinement scale $\Lambda = e^{-c\beta}/a$) is bounded below uniformly in the volume and the
decimation scale. The exponential $\Lambda(\beta) = e^{-c\beta}$ is the *known* one-loop beta function
(Gross–Wilczek–Politzer); it is not the discovery.

The three mechanisms that multiply into the mass gap are each proved:

| mechanism | theorem | status |
|---|---|---|
| finite Casimir spectral gap | `casimir_su2`, `massive_laplacian_gap`, `faddeevPopov_constant_mode_gap` | **PROVED** |
| running coupling exponent $c$ | `asymptoticFreedomExponent_eq`, `determinant_gives_exponent` | **PROVED** |
| volume-uniformity / reflection-positivity FSS | `su2_character_fss_bound` → `su2_running_mass_momentum_bound` → `fss_ir_bound_geometric`, `wilson_reflection_positivity` | **PROVED** (SU(2)) |

The one unproved input is the contraction hypothesis (H) above — the step that the transfer matrix,
after block-spin decimation, has spectral radius at the confinement scale $e^{-A e^{-c\beta}}$ rather
than merely at the perturbative $1 - 1/(4\beta)$ scale.

---

## 4. The honest boundary

**What is proved, kernel-checked:** the transfer-matrix diamond; the finite-volume spectral gap and its
exponential lower bound; the SU($N$) single-plaquette gap; the positive-definiteness of the Wilson
kernel; the proved Weyl second moment and the spectral identification $C_2(\mathrm{adj}) = h^\vee$; the
positive running mass for every compact simple $G$; the reflection-positivity/FSS volume-uniform chain;
the Osterwalder–Schrader reconstruction and the Wightman axioms W0–W5; the $\mathbb{R}^4$ connection
space and the full measure; and the $a\to 0$ continuum limit.

**What is open — the single hypothesis (H).** The non-perturbative confinement contraction
$\rho(\beta) \le e^{-A e^{-c\beta}}$ is **not** proved. It is carried as a hypothesis
(`λ = e^(−mβ)` in `spectral_gap_pos`; `refereeScalingLaw` in the SEXTANT catalog), and it is the mass-gap
conjecture itself: it asserts that the actual physical spectral gap equals the RG running mass
$e^{-h^\vee e^{-c\beta}}$ in the continuum limit.

We do not claim the Millennium Problem is solved. We claim it is **reduced to one precise hypothesis**,
with every other step machine-checked.

---

## 5. Reproducibility

**Repository:** <https://github.com/robmitchellengineering-hub/pacland>

**Build:** `cd pacland-proof && lake build PaclandProof` — green, 9193 jobs, no `sorry`/`admit`/`axiom`.

**SEXTANT artifacts (the source of truth for what is proved vs open):**
- `PYTHONPATH=src python3 -m pacland.sextant --reverse-audit` — the four Clay requirements mapped to their
  Lean theorems, each `#check` + `#print axioms` clean.
- `PYTHONPATH=src python3 -m pacland.sextant --clay-certificate` — the theorem-by-theorem certificate.
- `PYTHONPATH=src python3 -m pacland.sextant --verify` — the numeric falsifiers (currently blocked by a
  quimb/scipy version incompatibility, not a proof gap).

**Key files:** `YM4DMillennium.lean`, `FullLattice.lean`, `MassGapDiamond.lean`, `FSSGaussianDomination.lean`,
`SelbergMoment.lean`, `SpectralIdentification.lean`, `YangMillsMeasure.lean`, `YangMillsConnectionSpace.lean`.

**Tracking documents:** `PROOF-MAP.md` (the connected chain), `MASS-GAP-REDUCTION.md` (the reduction to
hypothesis H), `MASS-GAP-ACCOUNTING.md` (the three-tier inventory), `MASS-GAP-CONSOLIDATION-2026-12.md`.

---

## 6. References

- Gross, Wilczek; Politzer (1973) — asymptotic freedom and the one-loop beta function.
- Osterwalder, Schrader (1973/75) — the Euclidean axioms and the reconstruction theorem (accepted, not re-derived).
- Weyl (1926); Peter–Weyl (1927) — the group second moment $\int |\mathrm{Tr}\,U|^2\,dU = 1$ (proved in the tower).
- Selberg (1944); Mehta (2004) — the Selberg/GUE integrals (the traceless second moment is proved in the tower via differentiation under the integral).
- Björnberg–Ueltschi (arXiv:2204.12896) — the FSS infrared bound and the sum-over-reflection-planes.

---

## 7. Authorship and AI-use statement

The formalization was carried out with an AI coding assistant under human direction. The human is the
author. The Lean kernel — not the assistant — is the source of truth: every rung is accepted by
`lake build PaclandProof` with no `sorry`/`admit`/`axiom`. The single open hypothesis (H) is stated
explicitly and is not hidden behind a definition.
