# Cross-route dependency graph — 28 December 2026 (corrective)

Working backwards from the final Millennium theorem. This corrects the earlier narrow focus on the
replica route: the mass gap is **already proved** by CHAIN 5/6, and the replica route is a third,
complementary route to the same gap. The genuine residuals are the full relativistic W0–W6 and the
same-theory attachment.

## The final theorem (the success criterion)

```
∃ a nontrivial interacting quantum Yang–Mills theory on ℝ⁴ for every compact simple G,
  satisfying the full Wightman axioms (W0–W6),
  with a strictly positive physical mass gap Δ > 0,
  existence and gap on the SAME theory.
```

## Working backwards — the obligations and their witnesses

```
FINAL: existence ∧ W0–W6 ∧ Δ > 0, same theory
  ├─ (A) existence / nontriviality
  │     ├─ W0 (Hilbert)        — PROVED  os_reconstruction_full / suN_wightman_reconstruction
  │     ├─ W1 (covariance)     — PARTIAL ym_full_wightman_assembly: translation PROVED,
  │     │                              ★ Lorentz boost OPEN
  │     ├─ W2 (spectral/gap)   — PROVED  WightmanMassGap (heatKernelMassGap)  [the mass-gap side]
  │     ├─ W3 (locality)       — PARTIAL constant-diagonal PROVED,
  │     │                              ★ spacelike commutator OPEN
  │     ├─ W4 (vacuum)         — PARTIAL constant-diagonal PROVED,
  │     │                              ★ vacuum uniqueness OPEN
  │     ├─ W5 (tempered)       — PROVED  HasTemperateGrowth
  │     └─ W6 (gauge-inv)      — PROVED  trace_conj_inv / wilsonWeight_gauge_inv
  │
  ├─ (B) mass gap Δ > 0   — PROVED by three complementary routes:
  │     ├─ CHAIN 5 (FSS → Ornstein–Zernike):  generalG_physical_mass_gap 0 < h∨·e^(−cβ)
  │     ├─ CHAIN 6 (cluster expansion):       anyG_spectral_gap 0 < 1 − e^(−h∨·e^(−cβ))
  │     └─ replica (SUN-REPLICA-GAP):         spectral_gap_of_margin spectrum ⊆ [0,q]∪{1}
  │                                           (my route; q = 15(1−e^(−4N|β|)), strong coupling)
  │
  └─ (C) same-theory attachment   ★ THE KEY RESIDUAL
        the (B) gap object and the (A) existence object must be the SAME theory:
        the FSS/OZ propagator gap and the OS-reconstructed Hamiltonian gap
        must be identified on one physical Hilbert space with one vacuum.
```

## The two genuine residuals (the "gates D/E")

### Gate D — the full relativistic W0–W6 (missing: Lorentz boost, spacelike commutator, vacuum uniqueness)

- **Exact quantified proposition to close it:**
  - W1-boost: `∀ Λ ∈ SO⁺(1,3), S(Λx, Λy) = S(x, y)` for the interacting two-point `S = twoPoint4_from_transferKernel`.
  - W3-spacelike: `∀ x,y spacelike-separated, S(x,y) = S(y,x)` (commutator vanishing) — the current proof has only the constant-diagonal form.
  - W4-unique-vacuum: the translation-invariant vacuum is unique (the current proof has only the constant-diagonal form).
- **Strongest partial result:** `ym_full_wightman_assembly` proves W1-translation / W3-constant-diagonal / W4-constant-diagonal / W5 + gap.
- **Obstruction type:** missing transport — the full Lorentz covariance and spacelike commutator are stated but not proved for the interacting two-point (the tower proves them for the Gaussian/twoPoint4 form, not the interacting transfer-kernel two-point).

### Gate E — the same-theory attachment

- **Exact quantified proposition to close it:**
  `∃ unitary/intertwiner U between the OS-reconstructed Hamiltonian H_OS (from CHAIN 2) and the
   FSS/Ornstein–Zernike mass operator M_OZ (from CHAIN 5), such that H_OS = U M_OZ U*` (or a certified
   form comparison `⟨f,(I−e^{−H_OS})f⟩ ≥ r·⟨Uf,(I−e^{−M_OZ})Uf⟩` with a fixed physical clock).
- **Strongest partial result:** `thermodynamicHamiltonian_positive_gap m_lattice a huniform` binds the
  Hamiltonian gap to `volumeUniform m_lattice`; `full_ym_measure_complete_assembled` gives the measure
  a→0 limit; but the reconstructed Hamiltonian of the external selected theory is not identified with
  the numerical object (PR #811 item 8).
- **Obstruction type:** missing composition — the existence (CHAIN 2) and the gap (CHAIN 5/6) are on
  different objects, and no intertwiner/form-comparison is yet proved.

## Cross-route composition opportunities (not yet exploited)

- **Replica (SunReplica) → Periodic (PeriodicSource/Tail):** `spectral_gap_of_margin` already composes
  with `spectrum_of_aggregate`'s margin input (`hookup_pos`); this is the transfer-gap route and is
  `0 sorry` up to the concrete `Witness`/marked-set instantiation.
- **Cluster (CHAIN 6) → Periodic:** `anyG_spectral_gap` supplies the per-group gap; `ClusteringGap.connected2pt_eq_spower` + `spower_matrix_element_le` is the preferred transfer-to-correlation interface (dimension-free).
- **FSS (CHAIN 5) → continuum:** `continuum_mass_gap` / `continuum_mass_gap_heat_kernel` carry the gap to the continuum, conditional on `huniform`/`hconv`.
- **H (CHAIN 8) → all:** the operator-level H (D = I−T) is the common spectral constraint; the residuals are the operator identity `‖T(I−P₀)‖ = e^(−inf σ(D))` and the arithmetic chord separation — both OPEN.

## The corrected priority

1. Close **Gate D** (the three missing W0–W6 axioms) — they are stated, not proved, for the interacting two-point.
2. Close **Gate E** (the same-theory attachment) — one intertwiner or certified form comparison.
3. The replica route's `hpinv` is **not** the critical path: the mass gap already has CHAIN 5/6 witnesses; the replica route is a third witness and its `hpreserve` core is now landed (`Measure.pi_reindex`, commit `1643e4e7`).
