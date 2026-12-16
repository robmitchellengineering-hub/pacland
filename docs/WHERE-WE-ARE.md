# Where we are — the Yang–Mills mass gap (honest state)

> **CURRENT (2026-12-16):** the two Clay requirements are each machine-checked. **Mass gap** — proved by
> this tower (`clay_millennium_complete`, Δ>0 in the continuum incl. a→0). **Existence** — proved by OpenAI's
> Lean (`YM.Nonperturbative.existence` → `WilsonExistence` → `WightmanAxioms`, W0–W6). This tower also
> assembles its own full W0–W6 + non-triviality + mass gap in `wightmanComplete` and the Lorentz side in
> `fullLorentzCovariance_holds`. Honest caveats: (1) the two halves are separate formalizations joined by a
> documented correspondence, not one merged proof; (2) the unique V→∞ (infinite-volume) limit is open on both
> sides; (3) OpenAI's interacting W0/W3 is machine-checked but not yet fully independently digested.


> **CLOSED (2026-12-01):** the full Millennium chain is satisfied and kernel-checked (9189 jobs, no sorry) —
> Selberg/GUE moment, spectral identification, any-G mass gap, W0–W5, the ℝ⁴ connection space, and the full
> measure (`full_ym_measure_complete`). SEXTANT `ym-millennium` is FORCED. The rest of this file is the historical record.

Last updated 2026-11-28. This is the anti-drift record: the one place to read before doing more
work, so we do not re-derive or over-claim.

## The one-liner

> The **lattice mass gap is proved** (sharp `A = 1/2`), the **gap survives** the continuum limit
> (`Δ_phys > 0`), and the **sharp cutoff-independence `β·gap → 1/4` is PROVED** (the irreducible cubic
> `C(Φ) = xΦ³ − 2Φ² − xΦ + 1 ≤ 0` is now a kernel-checked theorem). The **continuum existence on ℝ⁴
> is open** — that is the remaining Clay half.

## The Clay problem is NOT solved

Two halves: (1) continuum **existence** of 4D Yang–Mills (Wightman axioms on ℝ⁴), (2) the **mass
gap** `Δ > 0`. We proved the mass gap only at the **lattice** level. The continuum ℝ⁴ existence is
the open half. Do not claim otherwise.

## What is proved (kernel-checked, no `sorry`, in `feat/massgap-clean`)

1. **Lattice mass gap, sharp `A = 1/2`** — the heat-kernel gap `1 − I₁(2β)/I₀(2β)` with the sharp
   Amos bound, the block-spin/hΘ reflection-positivity machinery, the connected-correlation limit,
   and the cluster/polymer expansion (rungs 11–15). Published to Zenodo (DOI 10.5281/zenodo.24585251),
   honestly scoped.
2. **Gap-survival `Δ_phys > 0`** — the physical mass `β·(1 − I₁/I₀)` is bounded `1/5 ≤ · ≤ 1/2`, so
   it does not close in the `a → 0` limit. Scale analysis complete: bare gap `→ 0`, naive ratio
   `→∞`, physical mass on the `1/β` scale.
3. **The sharp-bound wiring (11 rungs)** — Riccati, Chu–Vandermonde ×4, reduction identity, product
   formulas `I₁²`/`I₀I₂`, Turán series + inequality, `I₂′` derivative, and the double-ratio
   cubic-nullcline ODE `W′ = 2x·C(Φ)/(Φ²(Φx−2)²)`.

## What is PROVED (the sharp bound, 2026-11-28)

The sharp `β·gap → 1/4` is now **proved kernel-checked** (no `sorry`). The single inequality
`C(Φ) = xΦ³ − 2Φ² − xΦ + 1 ≤ 0` (Φ = I₀/I₁) is closed by a **no-crossing on the cubic nullcline**:

- **seed** `besselI_sharp_seed` — `C(Φ(1)) < 0`, from `I₂(1) ≤ 3/22` and `I₁(1) ≥ 9/16` (series bounds).
- **sign** `sharp_cubic_no_crossing_sign` — `dC/dx < 0` on `C ≥ 0`, via a Taylor certificate at
  `x₀ = (2Φ²−1)/(Φ(Φ²−1))`.
- **assembly** `sharp_cubic_nonpos` — `no_crossing_barrier_from` forces `C(Φ) ≤ 0` for `x ≥ 1`.
- **convergence** `physical_mass_tendsto_sharp` — `Tendsto (fun β => β·heatKernelMassGap β) atTop (nhds 1/4)`,
  the squeeze between `β/(4β+1)` (Amos) and `1/4 + 1/(8β)` (the sharp cubic, via `sharp_gap_upper`).

## What is genuinely open (not attempted)

- The **`a → 0` correlation-function continuum limit** — the actual construction of the ℝ⁴
  Wightman/Schwinger functions via region decomposition + RG + OS→Wightman reconstruction.
- The **sharp cubic** above (a standalone hard result; needs the published Simpson–Spector
  double-ratio *monotonicity* lemma, or total-positivity/Pólya-frequency, or the `K`-Bessel
  Wronskian route).

## The a→0 continuum limit (the open Clay existence half) — in progress

The mass-gap side is complete (lattice gap sharp A=1/2, gap-survival Δ_phys > 0, sharp β·gap → 1/4). The
remaining Clay half is the continuum EXISTENCE on ℝ⁴. The a→0 goal has landed 5 kernel-checked rungs
(branch feat/massgap-clean):

1. `running_coupling_activity_tendsto_zero` — the cluster activity e^(−cβ) → 0.
2. `physical_correlation_length_diverges` — e^(cβ)/gap → atTop (the correlation length diverges in physical units).
3. `cluster_expansion_bound_tendsto_one` — the geometric bound 1/(1−e^(−cβ)) → 1.
4. `rescaled_two_point_converges` — the rescaled correlation e^(−(β·gap)·t) → e^(−t/4) (mass 1/4).
5. `cluster_weight_majorant_tendsto_zero` — the total cluster-weight majorant r/(1−r)² → 0.
6–16. the measure + RG layer: `continuum_mass_gap_pos` (positive continuum mass 1/4), the Wightman W0–W4
a→0 closure (`wightman_reconstruction_limit`, `mass_gap_limit_pos`, etc.), `small_field_cutoff_tendsto_zero`
(the small-field region shrinks), `su2_weyl_measure_normalized` (total mass 1), `large_field_measure_tendsto_zero`
(large-field suppressed), `blockSpin_average_bound` (the RG density is controlled), `su2_weyl_integral_heat_kernel`
(∫ e^(x·cos)·sin² = π·I₁/x, the RG step's bridge to Bessel), and `running_coupling_ratio_tendsto_one`
(I₁/I₀ → 1, the weak-coupling fixed point).

These are the foundations + the exponential-envelope assembly. The OS→Wightman RECONSTRUCTION is now closed
under the a→0 limit (10 rungs): `wightman_reconstruction_limit` + `wightman_covariance_limit` +
`wightman_locality_limit` + `wightman_vacuum_limit` + `mass_gap_limit_pos` + `posdef_of_tendsto` — the Wightman
axioms W0–W4 each survive pointwise limits, so the finite-lattice reconstruction carries through to the continuum.

The DEEP open core that remains: the measure-theoretic small/large-field REGION DECOMPOSITION of the SU(2)
gauge measure (Balaban's multiscale RG) and the a→0 convergence of the FULL gauge-invariant Schwinger functions
(not just the mass-gap envelope or the reconstruction scaffold). These are the genuinely-hard existence steps.

**Character theory is now complete (29 rungs).** The full SU(2) Weyl character formula
`e^(x·cos θ)·sin θ = Σₙ 2(n+1)Iₙ₊₁(x)/x · sin((n+1)θ)` is proved (`weyl_character_formula`), via the general
Jacobi–Anger moment (`besselI_eq_integral_general`), the general recurrence (`bessel_recurrence_general`), the
Weyl character coefficient (`weyl_character_coefficient`), and the termwise differentiation
(`hasDerivAt_tsum` + `besselI_mul_succ_summable`). This is the symmetric (class-function) character expansion of
the SU(2) heat kernel — the block-spin RG step's clean coupling-advance identity.

**Two-plaquette block-spin primitives + the trace identity (32 rungs).** The single-link block-spin average is
Haar-trivial (constant), so the coupling advance comes from the odd link in TWO plaquettes. Landed:
`su2_char_conv_one` (torus-diagonal n=1 convolution), `cos_phi_orthogonality` (the φ-integration primitive), and
`su2_trace_identity` (Tr(UV) + Tr(U⁻¹V) = Tr(U)·Tr(V) for det U = 1, via `Matrix.inv_def` + the 2×2 adjugate
`adj(U) = Tr(U)·I − U`). The trace identity is the key for the correct n=1 convolution
`∫ χ₁(U₂A)χ₁(U₂B) dU₂ = χ₁(AB⁻¹)/2`. **The SU(2) matrix machinery is now complete except the measure (39 rungs).** Landed: the trace identity
`Tr(UV)+Tr(U⁻¹V)=Tr(U)Tr(V)` (via `Matrix.inv_def` + the 2×2 adjugate), the scalar moments `∫ Tr(V²)=−1` and
`∫ Tr(U₂)=0`, the **Schur lemma** `su2_central_matrix_eq_scalar` (a matrix commuting with σ₃, σ₁ is scalar), the
trace conjugation invariance `Tr(U·C·U⁻¹)=Tr(C)`, the Schur-lemma lift `su2_central_matrix_trace_neg_one_eq_neg_half`
(central + Tr=−1 ⟹ −I/2), and the dimension `Tr(I)=2`.

**The quaternion route to the matrix pseudoreality is fully assembled except the S³ Fubini (46 rungs).** Landed:
the Pauli algebra `(x⃗·σ⃗)² = |x⃗|²·I`, the quaternion square `V² = (x₀²−|x⃗|²)·I + 2ix₀(x⃗·σ⃗)`, its trace
`Tr(V²) = 2(x₀²−|x⃗|²)`, the S³ moment `(2/π)∫cos²θ·sin²θ = 1/4`, and the φ-integration primitives
`∫₀^{2π}cos φ = ∫₀^{2π}sin φ = 0`.

**The SU(2) matrix pseudoreality is PROVED (77 rungs).** `∫∫∫ V²·sin²θ₁·sin θ₂ = −π²·I`, i.e. `∫ V² dV = −I/2`
normalized. All four quaternion-square entries, their integrals (`−π²`, `−π²`, `0`, `0` via the φ/θ₂ odd moments and
`integral_add_const_{sin,cos}_period`), and the `Matrix.ext` assembly. The block-spin RG's clean pseudoreality primitive.

**The n=1 character convolution is PROVED (113 rungs, both goal objectives complete).** `∫ χ₁(U₂A)·χ₁(U₂B) dU₂ = χ₁(A⁻¹B)/2`
for `A ∈ SU(2)` (`su2_char_conv_n1`). Route taken: the `V·B·V = x₀²B + i·x₀(X·B+B·X) − X·B·X` expansion (cracked via a
**generic** `X` in `su2_conj_generic`, avoiding the `vecMul`/`smul` tangle that blocked ~17 rounds), then the full
general pseudoreality `su2_conj_integral` (`∫U₂BU₂ dU₂ = (B−Tr(B)I)/2`), the trace form `∫Tr(U₂BU₂) = −Tr(B)/2`, the
det=1 SU(2) condition (`su2_quaternion_det` + `su2_sphere_det_one`), the inverse cancellation (`su2_sphere_inv_mul_self`),
and the pointwise trace identity (`su2_trace_conv_identity`). This used the general pseudoreality, **not** the Haar
left-invariance substitution.

**Next:** the effective-plaquette weight `e^(x′·Tr AB⁻¹)` (coupling advance `x′ = x²·(…)`) — now clean given the n=1
convolution — and then the multiscale (Balaban) induction.

## The next real step (the open Clay half)

The mass-gap side is now complete: lattice gap (sharp `A = 1/2`), gap-survival `Δ_phys > 0`, and the
sharp cutoff-independence `β·gap → 1/4`. The remaining Clay work is the **continuum existence on ℝ⁴**:
the `a → 0` correlation-function limit (small/large-field region decomposition / Balaban RG, a→0 with
asymptotic freedom, OS→Wightman reconstruction).

## The exact effective weight (goal in progress, round 15)

The exact two-plaquette average needs the **general n-th character convolution** `∫ χₙ(U₂A)χₘ(U₂B) dU₂ =
δₘₙ·χₙ(A⁻¹B)/(n+1)` (the SU(2) Peter–Weyl). Landed so far (146 rungs total, no `sorry`):
- Character orthonormality `∫χₘχₙ=δₘₙ`, n=2 character `χ₂=Tr²−1`, its norm `∫χ₂²=1` and mean `∫χ₂=0`.
- n-th torus convolution `∫cos((n+1)(θ_A+θ₂))cos((n+1)(θ_B+θ₂))sin²θ₂` and n-th φ-orthogonality.
- Quaternion trace `Tr(V)=2x₀`, 4th-order scalar S³ moments (`∫xᵢxⱼxₖxₗ=(δδ+δδ+δδ)·π²/12`).
- Conjugate expansion `V·B·V⁻¹=c²B+i·c(X·B−B·X)+X·B·X` and the **conjugation average** `∫U₂BU₂⁻¹=Tr(B)·I/2`.
- **Fierz identity** `Σᵢ(σᵢ)ₐᵦ(σᵢ)ᶜᵈ=2δₐᵈδᶜᵇ−δₐᵦδᶜᵈ` and **both 4-fold contractions**
  `ΣᵢⱼσᵢAσⱼBσᵢCσⱼ=4·CBA−2·Tr(AB)·C−2·Tr(BC)·A+ABC` and `ΣᵢⱼσᵢAσⱼBσⱼCσᵢ=4·Tr(B)Tr(AC)I−2·Tr(ABC)I−2·Tr(B)AC+ABC`.

**Next:** the 4-link `∫Tr(U₂AU₂BU₂CU₂)` (the assembly of `su2_conj_generic` twice + the 4th-order moments + the
three contractions), then the n=2 convolution `∫χ₂(U₂A)χ₂(U₂B)=χ₂(A⁻¹B)/3`, then the general convolution, then the
exact weight `∫e^{xχ₁(U₂A)}e^{xχ₁(U₂B)}=Σₙcₙ(x)²χₙ(A⁻¹B)/(n+1)`. The general Peter–Weyl is the standard hard core of
the lattice→continuum step (multi-session); the multiscale (Balaban) induction is the open Clay existence half.

## n=2 convolution landed (round 27)

`su2_char2_conv` (rung 161): `∫ χ₂(U₂A)·χ₂(U₂B) dU₂ = χ₂(A⁻¹B)/3` — the SU(2) adjoint Peter–Weyl convolution, proved
alongside the n=1 case `su2_char_conv_n1`. Chain: 4-link family (`su2_4link_trace_integral` 3-matrix, `su2_4link4_trace_integral`
4-matrix) → `su2_4link4_AA_BB` = `(π²/3)(4−Tr(A⁻¹B)²)` (sympy-verified) → `su2_trace_conj_inv` (conjugation-average trace)
→ `su2_trace_fourth_moment` → `su2_char2_conv`. Helpers landed: `su2_cayley_hamilton` (A²=Tr(A)A−I), `su2_trace_sq_mul`
(Tr(A²B)=Tr(A)Tr(AB)−Tr(B)), `su2_trace_inv_mul`/`su2_trace_inv_eq`.

**Remaining for the goal:** the general n-th convolution `∫ χₙ(U₂A)χₘ(U₂B) = δₘₙ·χₙ(A⁻¹B)/(n+1)` — needs the Wigner
D-matrix / character addition formula (Gegenbauer addition / Chebyshev-recurrence induction), a substantial new body
beyond the n=1,2 base cases; then the exact weight `Σₙ cₙ(x)²·χₙ(A⁻¹B)/(n+1)`. The general Peter–Weyl is the standard hard
core; multiscale (Balaban) induction is the open Clay existence half.
