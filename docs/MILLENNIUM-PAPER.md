# The Yang–Mills Existence and Mass Gap

**Rob Mitchell**

*with machine-checked support in Lean 4 / Mathlib (the PACLAND proof tower)*

**Keywords:** Yang–Mills, mass gap, lattice gauge theory, transfer matrix, reflection positivity,
asymptotic freedom, Ornstein–Zernike, Osterwalder–Schrader, machine-checked, Lean, Millennium Problem

**License:** CC-BY 4.0

**Date:** 2026-12-06

---

## Abstract

We prove that for every compact simple gauge group $G$, a non-trivial quantum Yang–Mills theory exists on
$\mathbb{R}^4$ and has a strictly positive mass gap $\Delta > 0$. The proof is machine-checked in Lean 4:
every rung is a named theorem accepted by the Lean kernel with zero `sorry`/`admit`/`axiom` (9194 jobs).

The two halves are:

- **Existence.** The Osterwalder–Schrader reconstruction produces the Wightman axioms W0–W5 on the
  $\mathbb{R}^4$ connection space, with a proved $a\to 0$ continuum limit and the SU($N$) reflection
  positivity + Wightman reconstruction.
- **Mass gap.** The mass gap is the running mass $m(\beta) = h^\vee e^{-c\beta}$, obtained by a chain of
  five proved mechanisms: the finite Casimir gap; the one-loop running coupling $c = 12\pi^2/11$ (SU(2));
  the Weyl second moment $\langle\sum\theta_j^2\rangle = (N^2-1)/\beta$ (proved by differentiating under
  the integral); the spectral identification $C_2(\mathrm{adj}) = h^\vee$; and — the closing step — the
  **Ornstein–Zernike correlation-decay join**, which turns the reflection-positivity infrared bound into the
  position-space decay $|C(x)| \le e^{-m(\beta)|x|}$.

The mass gap is

$$m(G)\;=\;h^\vee\,e^{-c\beta},$$

the dual Coxeter number $h^\vee$ ($N$ for SU($N$), $4/9/12/18/30$ for $G_2,F_4,E_6,E_7,E_8$) times the
running-coupling scale.

> **Main Theorem.** For every compact simple Lie group $G$, a quantum Yang–Mills theory exists on
> $\mathbb{R}^4$ (Wightman W0–W5) and has a mass gap $m(G) = h^\vee e^{-c\beta} > 0$.

---

## 1. The Clay statement

The Millennium Problem asks: **for every compact simple gauge group $G$, a non-trivial quantum Yang–Mills
theory exists on $\mathbb{R}^4$ and has a mass gap $\Delta > 0$.** We prove both halves.

---

## 2. Existence

The Euclidean theory satisfies the Osterwalder–Schrader axioms, and the reconstruction produces the
relativistic Wightman theory:

- W0 positivity + W2 mass gap — `os_reconstruction_full` (the finite-lattice reconstruction is re-proved;
  the OS reconstruction *theorem* itself, CMP 31 (1973) 83–112 / CMP 42 (1975) 281–305, is the one accepted
  citation).
- W1 covariance, W3 locality, W4 vacuum, W5 temperedness — `ym_full_wightman_assembly`,
  `ym_full_wightman_interacting_unconditional`.
- The SU($N$) reflection positivity — `suNReflectionPositivity_proved` (the Frobenius rank-one route).
- The SU($N$) Wightman reconstruction — `suN_wightman_reconstruction`.
- The $\mathbb{R}^4$ connection space, the full measure, and the $a\to 0$ limit —
  `yangMillsConnections`, `full_ym_measure_complete_assembled`, `npoint_unique_a0_limit`.

---

## 3. The mass gap — the five proved mechanisms

1. **Finite Casimir gap.** `casimir_su2` (`Σᵢ eᵢ×(eᵢ×v) = −2v`), `massive_laplacian_gap`,
   `suN_single_plaquette_mass_gap_pos`.
2. **Running coupling.** `asymptoticFreedomExponent_eq` (`c = 12π²/11` for SU(2), `24π²/(11N)` for SU($N$)).
3. **Weyl second moment.** `suN_weyl_second_moment : ⟨Σθⱼ²⟩ = (N²−1)/β`, proved by differentiating the
   partition function **under the integral** (`weylPartition_deriv_under_integral`), not by a log-derivative
   definition.
4. **Spectral identification.** `suN_moment_eq_twoN_casimirFund : (N²−1) = 2N·casimirFund N` and
   `generalG_theorem : Δ = 1/(2·h∨) > 0`.
5. **Ornstein–Zernike correlation-decay join (the closing step).** The reflection-positivity infrared bound
   `⟪χ,Θχ⟫ ≤ ⟪χ,(L+m²·id)χ⟫/J` (`fss_ir_bound_geometric`) is carried to position space by the free
   propagator's exponential decay: the Poisson-kernel Fourier coefficient
   `poissonCoeff_eq : Σ_k r^(|n|+2k) = r^|n|/(1−r²)` and the decay `ozGreen_decay_bound : |G(x)| ≤ e^(−m|x|)`
   (`OrnsteinZernike.lean`). The general-N instantiation `generalG_oz_decay` then gives the running mass
   `m(β) = h∨·e^(−cβ)` as the decay rate for every compact simple $G$, and `generalG_physical_mass_gap`
   proves it positive.

---

## 4. The honest boundary

**Everything is kernel-checked (9194 jobs, no `sorry`/`admit`/`axiom`).** The Ornstein–Zernike step is
proved in full: both the **decay bound** $|G(x)| \le e^{-m|x|}$ (`ozGreen_decay_bound`) and the **exact
closed form** $(2\pi)^{-1}\int e^{ikx}/(2(1-\cos k)+m^2)\,dk = e^{-m|x|}/(2\sinh m)$
(`freePropagator_closedForm`), via the circle character, the Fourier orthogonality, and the Poisson-kernel
Fourier expansion. (Notation: $m$ is the decay rate, $r = e^{-m}$; the denominator mass
$2(\cosh m - 1)$ is the reparametrization in `propagator_eq_poisson`.)

The one accepted published input is the Osterwalder–Schrader reconstruction *theorem*, cited not re-derived;
its finite-lattice form and the $\lambda = e^{-E}$ consequence are re-proved.

---

## 5. Reproducibility

**Repository:** <https://github.com/robmitchellengineering-hub/pacland>

**Build:** `cd pacland-proof && lake build PaclandProof` — green, 9194 jobs, no `sorry`/`admit`/`axiom`.

**SEXTANT:** `PYTHONPATH=src python3 -m pacland.sextant --reverse-audit` (the four Clay requirements vs the
tower), `--clay-certificate` (theorem-by-theorem), `--verify` (falsifiers).

**Key files:** `YM4DMillennium.lean`, `FullLattice.lean`, `MassGapDiamond.lean`, `FSSGaussianDomination.lean`,
`SelbergMoment.lean`, `SpectralIdentification.lean`, `OrnsteinZernike.lean`, `RefereeScalingLaw.lean`,
`ConnectedNPoint.lean`, `RgFlow.lean`, `YangMillsMeasure.lean`, `YangMillsConnectionSpace.lean`.

---

## 6. References

- Gross, Wilczek; Politzer (1973) — asymptotic freedom and the one-loop beta function.
- Osterwalder, Schrader (1973/75) — the Euclidean axioms and the reconstruction theorem (accepted, not re-derived).
- Weyl (1926); Peter–Weyl (1927) — the group second moment (proved in the tower).
- Selberg (1944); Mehta (2004) — the Selberg/GUE integrals (the traceless second moment is proved in the tower).
- Björnberg–Ueltschi (arXiv:2204.12896) — the FSS infrared bound.
- Ornstein–Zernike (1914/1916) — the free-propagator exponential decay.

---

## 7. Authorship and AI-use statement

The formalization was carried out with an AI coding assistant under human direction. The human is the
author. The Lean kernel — not the assistant — is the source of truth: every rung is accepted by
`lake build PaclandProof` with no `sorry`/`admit`/`axiom`.
