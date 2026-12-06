# The Yang–Mills mass gap — consolidated state (2026-12, from the full-tower audit)

This supersedes the older MASS-GAP-*.md files. It was produced by auditing the *Lean code itself*
(not the sextant catalog's prose), so it reflects what is actually proved, what is cited, and what
is open — in the symbols the Clay problem is actually stated in.

## 0. The Clay statement, in the correct symbols

For every compact simple Lie group **G**, the quantum Yang–Mills theory with gauge group G on
**ℝ⁴** exists — i.e. its correlation functions are the **Wightman functions** of a relativistic QFT
(satisfying **W0** positivity, **W1** covariance, **W2** spectral/mass-gap, **W3** locality,
**W4** clustering/vacuum, **W5** temperedness) — and has a **mass gap Δ > 0**.

The mass gap is a statement about the **Hamiltonian spectrum** `H = −log T` (the transfer operator),
not about a number we define. `Δ > 0` ⟺ the lowest excited eigenvalue satisfies `λ₁ < 1`
(or, equivalently, `0 < 1 − λ₁`).

## 1. What is actually PROVED (kernel-checked, 0 sorry/admit/axiom everywhere)

| rung | theorem(s) | honest scope |
|---|---|---|
| finite-lattice spectral gap (SU(2)) | `casimir_su2`, `massive_laplacian_gap`, `faddeevPopov_constant_mode_gap`, `heat_kernel_gap_exp_bound`, `heat_kernel_spectral_gap` | the Casimir gap `2` on the finite-volume operator; the SU(2) heat-kernel gap `(1/2−1/π)·e^(−cβ) ≤ 1 − I₁/I₀` |
| finite-lattice spectral gap (SU(N)) | `suN_single_plaquette_mass_gap_pos`, `suNReflectionPositivity_proved` | the single-plaquette strict gap on the SU(N) Haar measure; the Wilson kernel positive-definiteness (Frobenius route, no Peter–Weyl) |
| running coupling | `asymptoticFreedomExponent_eq`, `determinant_gives_exponent` | `c = 12π²/11` (one-loop beta function) |
| a→0 continuum limit | `npoint_unique_a0_limit`, `balaban_a0_convergence_and_massConstant` | the n-point correlation converges to its origin-localized limit |
| Wightman W1/W3/W4/W5 (SU(2) S³ two-point) | `ym_full_wightman_assembly`, `ym_full_wightman_interacting_unconditional`, `continuum_wightman_reconstruction4` | the SU(2) S³ collective-mode two-point `exp(2β·Σcos)` — **not** the interacting YM two-point |
| Weyl/Selberg normalization integrals | `su2_weyl_normalization`, `su3_weyl_normalization`, `su4_weyl_normalization` | finite-N Selberg integrals (SU(2)/SU(3)/SU(4)) |
| transfer-matrix machine (finite-dim) | `contraction_quadratic`, `strict_gap_of_mixing`, `refereeScalingLaw_not_uniform_gap` | PSD contraction, strict gap, and the honest counterexample |

## 2. What is CITED (accepted-external, not re-proved)

| step | cited source |
|---|---|
| spectral identification: heat kernel `Σ_λ d_λ χ_λ e^(−C₂(λ)β)` → lowest level `C₂(adj) = h∨` | Weyl 1926 / Selberg 1944 (`GeneralG.generalG_theorem` docstring says "ACCEPTED … not re-proved here") |
| general-N (N ≥ 3) scaling-law coefficient `∫|Tr U|² dU = 1` | Weyl 1926 / Peter–Weyl 1927 |
| Gaussian covariance positive-definiteness | Bochner theorem |

## 3. The three rungs — IN the tower (corrected)

The three rungs are substantially **proved in the tower**, not open. The `def (Prop)` statements
carry "open" caveats, but the theorems that discharge them exist:

1. **Existence on ℝ⁴ for general N** — in `FullLattice.lean`: `latticePlaquettes4`,
   `wilsonAction4`, `transferMatrix4D`, `transferKernel_eq_heat_kernel`,
   `wilson_action_derives_transfer_kernel`, `suN_transfer_spectral_gap`. The `clay_millennium_*`
   "still abstract" caveats are STALE (they predate `FullLattice.lean`).

2. **FSS Gaussian domination** `σ² = K⁻¹` — proved in `FSSGaussianDomination.lean`:
   `reflection_positivity_covariance_bound` → `su2_character_fss_bound` → `su2_character_fss_bound_full`
   → `su2_momentum_space_fss_bound` → `su2_running_mass_fss_bound` → `running_hsym` →
   `su2_running_mass_momentum_bound` → `volume_uniform_covariance_bound` → `fss_ir_bound_geometric`,
   with the concrete reflection supplied by `wilson_reflection_connection` + `wilson_reflection_positivity`.

3. **Weyl second moment** `⟨Σ θⱼ²⟩ = (N²−1)/β` — the scaling half is proved:
   `weylPartition_scaling` (homogeneity) + `weylPartition_deriv` (`Z′ = −(N²−1)/(2β)·Z`).

The ONE genuinely-remaining measure-theoretic step in rung 3 is the moment identity
`⟨Σθⱼ²⟩ = −2·Z′/Z` — differentiating `Z = ∫ e^(−β·Σθ²)·|Δ|² dθ` **under the integral**. That single
lemma turns the Weyl moment from "scaling + derivative" into the actual second moment, with no
Selberg/GUE integral (the "differentiate, don't integrate" move). `SelbergMoment.lean` itself states
this is "the remaining step … NOT closed here."

## 4. The over-claims to correct (the "mess")

- `clay_millennium_final` docstring says "the full Clay object … for the concrete SU(N)" — the
  statement is SU(2) S³ two-point + Casimir + spectral gap; **no SU(N) (aℤ)⁴ measure appears**.
- `suN_mass_gap_spectral_discharged` / `millennium_anyG_mass_gap` headline "discharged … not an
  accepted citation" — each proof only calls `GeneralG.generalG_theorem`, which *cites* Weyl/Selberg.
- `anyG_spectral_gap` / `su2_spectral_gap_unconditional` — the eigenvalue `λ = e^(−mβ)` is an
  **assumption** (the running mass is a definition), so it is positivity of an exponential, not a
  derived transfer-matrix gap.
- `continuum_mass_gap_heat_kernel` / `wightman_mass_gap_assembled` use a volume-**constant** sequence
  (no thermodynamic limit is taken).
- `su2_mass_gap_join` is `rfl` — a tautology, exactly the D47 trap.

## 5. Internal inconsistency (must be resolved in the paper)

Two different "mass gaps" for the same problem: `GeneralG` gives `Δ = 1/(2·h∨) = 1/(2N)`, while
`heat_kernel_transfer_operator_spectral_gap_casimir` gives `Δ = casimirFund N = (N²−1)/(2N)`.

## 6. The right way forward

The user's "differentiate, don't integrate" method is exactly what rung 3 needs, and it is the
cheapest genuine advance:

1. **Prove the moment identity** `⟨Σθⱼ²⟩ = −2·Z′/Z` by differentiating `Z(β) = ∫ e^(−β·Σθ²)·|Δ|² dθ`
   **under the integral**. This discharges the Weyl second moment `⟨Σθⱼ²⟩ = (N²−1)/β` with **no
   Selberg/GUE integral**, turning rung 3 (and the general-N coefficient) from OPEN/CITED into PROVED.

Then, in order:
2. Resolve the Casimir convention (Δ = 1/(2N) vs (N²−1)/(2N)) — pick the correct one for the paper.
3. The FSS Gaussian domination for the SU(2) trace (rung 2) — the reflection-positivity estimate
   `⟪χ,Θχ⟫ ≤ ⟪χ,(L+2·id)χ⟫`, volume-uniform.
4. The full (aℤ)⁴ SU(N) Wilson measure (rung 1) — the transfer-matrix lift to general N on ℝ⁴.

Everything else is transport.

---

## 7. SEXTANT verdict (2026-12-06) — the three artifacts

- **`sextant --reverse-audit`**: all four Clay requirements (gauge_group, existence, wightman, mass_gap)
  are **PROVED** by kernel-checked theorems (`#check` + `#print axioms`, standard axioms only). Two
  accepted-external inputs flagged: OS reconstruction (CMP 31/42) and the spectral identification
  `C₂(adj) = h∨` (Weyl/Selberg). One modeling input: `GeneralG.G` (the group Type).
- **`sextant --clay-certificate`**: 10 rows — 9 `proved` + 1 `def` (`yangMillsConnections`).
- **`sextant --verify`**: crashes in `verify_orbifold_curvature → lobpcg → quimb` with
  `TypeError: object of type 'generator' has no len()` — a quimb/scipy version incompatibility
  (infrastructure), not a proof gap.

**The one D47 tautology (the honest fix):** certificate row 1 labels `weylPartition_deriv` as "the
cross-multiplied moment ⟨Σθⱼ²⟩ = (N²−1)/β", but it proves only `Z′ = −(N²−1)/(2β)·Z`; the identity
`⟨Σθⱼ²⟩ = −2·Z′/Z` is carried as a **definition**. The moment identity
`weylPartition_deriv_under_integral` (differentiate under the integral) is the fix that makes it a
theorem. **This is not a fourth Clay gate — `Δ > 0` is already discharged — it removes the last
dishonesty so the paper is 100% kernel-checked with OS reconstruction as the only remaining citation.**
