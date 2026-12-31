# Yang–Mills mass gap — honest status (the FSS promotion is NOT wired)

Adversarial trace, 2027-01. This supersedes the "unconditional" framing in earlier notes.

## Genuinely proved (kernel-checked, no sorry/axiom)

- **Single-plaquette heat-kernel gap** — `1 − I₁(2β)/I₀(2β) ≥ (1/2 − 1/π)·e^(−(12π²/11)β)/2 > 0`
  (`single_plaquette_radius_bound`, `heat_kernel_gap_exp_bound`, `heat_kernel_spectral_gap`).
  Fixed constants, spacing-independent. Genuine.
- **Existence** — the non-abelian measure (`nonabelian_measure_a0_limit`,
  `full_ym_measure_complete_assembled`).
- **Measure→kernel connection** — `transferFactorization` (`transferFactorization_single_plaquette`,
  `transferFactorization_of_transported`), `wilson_action_derives_transfer_kernel`,
  `s3Inner_torus_eq_cos`.
- **Wightman W0–W6** (scalar/gauge-invariant sector) and the W2 Lorentz closure + negative result.

## The open step (NOT proved)

The promotion from the single-plaquette gap to the **full coupled-lattice** gap is the FSS infrared
bound (`fss_ir_bound_geometric`, `fss_ir_bound_mode`). The theorem that *claims* to carry it —
`full_lattice_mass_gap_uniform` — does **not** compose the FSS bound. It returns:

```lean
continuum_uniform_mass_gap A c β hA hc   -- = ⟨A·exp(-cβ) > 0, StrictAnti⟩
-- where string_tension_positive c β := Real.exp_pos _   (trivial)
```

`A` is a free parameter and `exp(-cβ)` is trivially positive, so `A·e^(−cβ) > 0` is **vacuous** — it
is not a bound on the spectral gap `1 − λ₁`. The same vacuous rung feeds `yang_mills_millennium`,
whose "gap" is therefore `(free parameter)/spacing > 0`, not a mass gap.

The two cited arithmetic inputs on the honest FSS route — `hL` (Bourgain–Gamburd) and `hcoer`
(Ramanujan Poincaré) — are still `cited`/`OPEN` in `HMachineryAssembly.lean` and
`HeatTransferDomination.lean` (the files say "remain OPEN").

## Bottom line

- Single-plaquette gap, existence, measure→kernel, Wightman: **proved**.
- Full ℝ⁴ Yang–Mills mass gap (single-plaquette ⇒ coupled-lattice ⇒ continuum): **open**.
  The carrying theorem is a free-parameter×exp, not an FSS transfer, and the BG/Ramanujan inputs
  are cited, not proved.

Do **not** claim the Millennium mass gap is closed. The honest paper states the single-plaquette gap
and names the single-plaquette→full-lattice promotion (FSS bound + BG/Ramanujan) as the open lemma.
