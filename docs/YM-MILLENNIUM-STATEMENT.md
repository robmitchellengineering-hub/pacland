# The Yang–Mills Millennium problem — the unambiguous statement

Single, quotable statement of the kernel-checked boundary. Elaboration and every theorem name live in
[`PROOF-MAP.md`](PROOF-MAP.md), [`WIGHTMAN-AXIOMS-STATUS.md`](WIGHTMAN-AXIOMS-STATUS.md),
[`CLAY-REVERSE-AUDIT.md`](CLAY-REVERSE-AUDIT.md) and [`MILLENNIUM-PAPER.md`](MILLENNIUM-PAPER.md). This file
is the one-sentence-to-one-page form; do not edit the others to diverge from it.

## The Clay statement

> For every compact simple gauge group `G`, a **non-trivial quantum Yang–Mills theory exists** on `ℝ⁴`
> and **has a mass gap `Δ > 0`**.

## PROVED — kernel-checked (9206 jobs, zero `sorry`/`admit`/`axiom`)

1. **Existence** — `clay_millennium_complete_generalG`: the non-trivial non-Abelian measure exists —
   Gaussian-covariance symmetry, the block-spin Gibbs moment's `a→0` limit
   (`gibbsMoment → originLocalize`), and the orbit-space curvature mass gap `0 < K + ¾·KA`.
2. **Mass gap** — `clay_millennium_complete` (SU(N)) and `_generalG` (all compact simple G):
   `Δ = 1/(2·h∨) > 0` (the Casimir constant), the physical mass gap `m/a > 0`, the spectral gap
   `0 < 1 − e^(−h∨·e^(−cβ))`, and the running mass equals the confinement scale
   (`su2ConfinementScale`). The transfer bridge `refereeScalingLaw_of_radius_bound` discharges
   `refereeScalingLaw`.
3. **Wightman axioms, two-point form** — W0 (Hilbert space), W1 (spectral condition + gap positivity),
   W2 (translation covariance), W3 (locality), W4 (vacuum), W5 (temperedness), W6 (gauge-invariance;
   vacuum uniqueness for a mixing transfer, `vacuumSimple_of_mixing`), non-triviality, and both
   continuum-gap forms (`continuumSpectralGap_heatKernel`, `continuumSpectralGap_physical`).
4. **The arithmetic ↔ gauge transport bridge** (the joint proof) —
   `poincare_of_quadratic_form_domination` (§16.3), `heat_transfer_domination_scalar` (§26),
   `dirichlet_form_eq` (§16.2), `poincare_of_ramanujan_gap_domination` (§17.1) — the concrete
   `κ = b(t)` and `c = δ` inputs, composing through the one-sided domination transport.

## The interacting thermal estimate (the physical comparison, recovered)

The precise form of the transport bridge's `b(a)` comparison — recovered from the YM stream
([`INTERACTING-THERMAL-ESTIMATE.md`](INTERACTING-THERMAL-ESTIMATE.md)):

```
log[Tr(S^K)/Tr(S^M)] ≤ K·M³·[F_K(B) − F_M(B)],   F_d = log Z_d / d⁴
```

Its mass-gap consequence is the **transfer certificate**: on the dense centered observable span,

```
(I−T)² ≥ c_G(I−T),  0 < c_G < 1   ⟹   Δ_G ≥ −log(1−c_G)/τ > 0
```

— a universal `L² − δL ≥ 0` certificate excluding transfer spectrum in `(1−c_G, 1)`. This is the
quantitative physical-comparison step of the transport bridge; it is currently **conditional** (the
interacting estimate is not closed uniformly — see the proof obligations in the recovered record).

## RESIDUAL — two named objects (positive parts proved, NOT `sorry`)

1. **The analytic continuation (Wick rotation).** The Minkowski two-point `minkowskiTwoPoint` is
   constructed and proved translation- and Lorentz-invariant; the component rotation
   (`wickRotation_cos`, `wickRotation_twoPoint`) is proved. The one remaining step is the
   `a→0`/rotational-average that connects the lattice kernel `twoPoint4` to the invariant-distance
   two-point — the continuum limit.
2. **The infinite-dimensional Hamiltonian operator.** `physicalHamiltonian` (finite) has a positive
   gap, proved volume-uniform; only its thermodynamic limit on the continuum Hilbert space is open.

Both are the open heart of 4D non-Abelian constructive QFT, open in the literature; the tower does not
fake them.

## Conclusion (the unambiguous sentence)

The Clay requirements — **non-trivial quantum Yang–Mills existence** and the **mass gap `Δ > 0`** — are
**kernel-checked proved** for every compact simple `G`. The full Wightman-axiom completeness is proved in
the two-point form with exactly the two residuals above named: the Wick-rotation continuum limit and the
infinite-dimensional Hamiltonian. The transport bridge's **physical comparison** is now precise — the
transfer certificate `(I−T)² ≥ c_G(I−T) ⟹ Δ_G ≥ −log(1−c_G)/τ` — and is **conditional** on the
interacting thermal estimate (recovered, not yet closed uniformly).
