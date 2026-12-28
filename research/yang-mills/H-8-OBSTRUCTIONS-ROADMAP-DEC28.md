# The H bridge's 8 named obstructions — the roadmap — 28 Dec

Source: Sextant `motive-spectral-gap` claim (`src/pacland/sextant.py` ~line 973), falsifier field.
The H machinery is a DISCOVERY/RECONSTRUCTION instrument; it does NOT hand over the mass gap. These
eight are the named obstructions on the arithmetic↔gauge bridge (the 'H' itself).

Kernel-checked halves (0 sorry): `MotivicSpectralGap.motive_spectral_gap_identification_holds`
(common-generator mechanism), `companion_charpoly`/`companion_trace_recurrence` (Cayley–Hamilton),
`frobenius_companion_trace_sq`/`elliptic_frobenius_trace_sq_neg` (signed trace), `phase_ambiguity_obstruction`,
`chord_le_arc`/`contraction_of_chord_separation`/`weighted_defect_le` (chord kernel),
`HeckeCoercivity.ramanujan_gap_pos`/`gap_of_ramanujan_bound` (c_q=(√q−1)²/(q+1)),
`QM.QuadraticFormDomination.poincare_of_quadratic_form_domination` (κ·E_a ≤ E_H ⟹ Poincaré gap).

The 8 OPEN obstructions:

1. **Operator-level identity unconstructed** — `‖T(s)(I−P₀)‖ = exp(−s·inf σ(D|ker D⊥))`; the actual
   Frobenius/Wilson = exp(itD)/exp(−sD) (the KK-theory functor) is not built.
2. **Unitarity ≠ positive gap** — multiplication by x on L²([0,1]) is unitary-flow with NO gap; any
   comparison must independently exclude low positive energies.
3. **Absolute-shtuka / spectral-projection route unformalized** — N(E)=τ(1_(0,E](D)) (Deninger/Weil).
4. **Kesten–McKay density-ratio falsifier** — (q+1)-regular tree root vs single-loop SU(2) Haar: density
   ratio q(q+1)/((q+1)²−qx²); radial multiplication has continuous spectrum, SU(2) heat is discrete, so
   NO unitary intertwining exists. Falsifies the naive dynamic identification.
5. **McKay finite-fusion gap ≠ Wilson mass** — affine E8 has finite gap 1−φ/2 but A∞ has none (energy
   1/N on the constant N-site vector); finite representation linkage does not transfer to a physical gap.
6. **Collective obstruction** — two Ising spins at strong coupling: each conditional gap = 1, collective
   gap → 0; uniform local gaps do not imply a collective gap.
7. **Strong-coupling boundary** — the projection-angle certificate L² ≥ (1−max Σ c_ef)L holds only for
   β < log(18/17)/4 ≈ 0.0143.
8. **Physical-transfer obstruction** — a Gibbs-sampler/block certificate cannot substitute for a physical
   transfer certificate; the bridge needs the ground-state transformed transfer form
   ≥ b(a)·(collective form) with `liminf b(a)γ(a)/a > 0`.

**Which structure is missing (the part repeatedly re-derived):** obstruction **8** — the ground-state
(Doob) transformed transfer-form comparison on the ACTUAL interacting Wilson measure, with the physical
scaling `b(a)γ(a)/a` bounded below. This is the same residual as `strict`/`small` (exponential decay or
interior-band extinction), the collective coercivity, and the edge-domination — all names for the one
unproved interacting estimate.

## What the H instrument is for (per the capability registry)

- `h observe` — route typed observations (tensor → Lie stabiliser; subset_ranks → K4 incidence; matrix →
  Eisenstein ring).
- `h tensor-stabilizer` — stabiliser of an n³ tensor (the Wilson-kernel PSD / reflection-positivity check,
  generalised): feed the transfer kernel, recover its symmetry algebra.
- `h cross-align` — verify two reconstructed structures align via an explicit map (24/24 S4; negative
  control rejects non-induced ones) — the tool for "is the arithmetic gap genuinely the same as the gauge gap".
- `h demo prime-triple` — the compatibility obstruction (672 pairwise-consistent → 240 common origin):
  pairwise-consistent finite-volume limits do NOT imply a unique limit — structurally the `hconv` obstruction.
- 12-step workflow `h_discovery_pipeline.discover_reconstruct` / `h_operator_pipeline.recover_operator_system`
  — feed operator/spectral observations (transfer eigenvalues, Bessel ratio), discover relations, reconstruct,
  rank the next measurement.

The instrument tells you WHICH structure is missing; it does not prove the gap.
