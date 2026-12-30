# Completing Yang–Mills with the H-search machinery — the plan and the exact gap

Three parallel research passes (YM gap map, H-machinery inventory, transport-bridge map) + direct
reading of the Lean tower. This file is the honest, single map of **what is proved, what is open, and
the concrete rungs that use the H-reconstruction machinery to close it.** Last verified 2026-12-23.

## 1. The honest state (not the over-optimistic headers)

The tower is real and large (`pacland-proof/PaclandProof/`, ~9206 jobs, zero `sorry`/`admit`/`axiom`
— verified directly, not just the docstring). But the *full* Clay problem is **not solved**, and the
files say so in three places that are easy to miss:

| side | status | the load-bearing facts |
|---|---|---|
| **lattice / single-plaquette mass gap** | PROVED | `heat_kernel_spectral_gap` (Bessel.lean), `heat_kernel_mass_gap_uniform` (FSSGaussianDomination.lean:1801), `anyG_spectral_gap` (ConnectedNPoint.lean:129) |
| **full 4D transfer-operator mass gap** (`refereeScalingLaw` = the confinement contraction `ρ(β) ≤ e^(−A·e^(−cβ))`) | **OPEN — this IS hypothesis H** | `ym-gap-deficit` is `IRREDUCIBLE` (sextant.py:842); `su2_mass_gap_join` is the D47 `rfl` tautology (PROOF-MAP.md:43); two inconsistent "mass gaps" coexist (`1/(2N)` vs `(N²−1)/(2N)`) |
| **continuum existence on ℝ⁴** | **OPEN** | `ym-region-decomposition` FREE, `ym-schwinger-convergence` FREE (sextant.py:644,653); `ymTwoPointBridge_discharged` is `twoPoint4 = twoPoint4` (YM4DMillennium.lean:266) |
| **transport bridge (arithmetic ↔ gauge)** | PROVED transports, **OPEN inputs** | `poincare_of_ramanujan_gap_domination` (RamanujanTransport.lean:33) has `hdom` and `hcoer` as hypotheses |

The single most precise missing object is: **the confinement contraction** — the actual 4D Wilson
transfer operator's spectral radius `ρ(β) ≤ e^(−A·e^(−cβ))` — plus the a→0/thermodynamic limit of the
interacting measure's correlators. These are the two genuinely-open Clay halves, both reduced to named
residuals, neither faked.

## 2. What the H-search actually delivered (the mechanism, not yet the number)

The H-reconstruction gives the **transport mechanism** that would close the confinement contraction.
Three kernel-checked pieces, one cited deep theorem:

1. **The arithmetic coercivity is a real positive number** — `ramanujan_gap_pos`
   (`HeckeCoercivity.lean:18`): `c_q = (√q−1)²/(q+1) > 0` (q=5 ⇒ ≈ 0.2546). This is the arithmetic-side
   gap that *survives* the Sato–Tate phase accumulation (§23.4–23.6 of the motive handoff).
2. **The transport is a proved one-sided domination** — `poincare_of_quadratic_form_domination`
   (`QuadraticFormDomination.lean:46`): `κ·E_a ≤ E_H` ∧ `c·Var ≤ E_a` ⟹ `Poincare μ Γ_H (1/(κ·c))`.
   Plus `heat_transfer_domination_scalar` (`HeatTransferDomination.lean:29`) with `κ = b(t) =
   (1−e^(−2t/k))/2`, `k = arccos(1/√5)²/2` — the norm-5 quaternion averaging.
3. **The certificate closes the gap from the coercivity** — `TransferCertificate.lean` (scalar core
   proved): `(I−T)² ≥ c_G(I−T) ⟹ Δ_G ≥ −log(1−c_G)/τ`.
4. **The deep theorem is Bourgain–Gamburd** (`δ > 0` on SU(2) from the six norm-5 generators) — *cited,
   not proved* (`PrimeNormQuaternion.lean:12`; `HeatTransferDomination.lean:16`).

So "everything we need" is present **as a mechanism** (structure + a positive `c_q` + the certificate
core). What is missing is the two **quantitative inputs** and the two **lifts**.

## 3. The exact missing inputs (verified against source, not prose)

The transport `poincare_of_ramanujan_gap_domination` needs **two** hypotheses discharged:

- **`hcoer : c·Var ≤ E_a`** — the arithmetic Poincaré. `c_q = (√q−1)²/(q+1)` is proved positive, but the
  bound `|λ| ≤ 2√q/(q+1)` feeding it is **cited** (Lubotzky–Phillips–Sarnak), and the actual expansion
  `δ > 0` (Bourgain–Gamburd) is **not formalized**.
- **`hdom : κ·E_a ≤ E_H`** — the *gauge Dirichlet form dominates the arithmetic form*. This is the
  physical interacting-Wilson comparison `log[Tr(S^K)/Tr(S^M)] ≤ K·M³·[F_K(B)−F_M(B)]`
  (`INTERACTING-THERMAL-ESTIMATE.md`), and it is **open**: the common object (arithmetic ↔ physical)
  is *not* identified.

Plus, on the certificate route, the transfer certificate is only the **scalar core**; the
operator/matrix lift and the thermodynamic (infinite-dimensional) limit are "the next rung"
(`TransferCertificate.lean:16`, `CollectiveCoercivity.lean` has trivial-kernel only, not `≥ c·I`).

## 4. The plan — ordered rungs (tractable first, deep last)

| rung | what | status / difficulty |
|---|---|---|
| **R1** | **operator/matrix lift of the transfer certificate** — scalar `x=0 ∨ c≤x` → eigenvalue gap of the symmetric matrix `L` under `L² ≥ cL`. | tractable — finite-dim linear algebra, uses `certificate_gap_scalar_of_nonneg` + the tower's eigenvalue API |
| **R2** | **quantitative collective coercivity** — `collective_coercivity` (trivial kernel) → `Σ H_i ≥ c·I` with positive `c` (compactness of the unit sphere / finite-dim spectral gap). | tractable — finite-dim |
| **R3** | **Ramanujan/arithmetic Poincaré instantiation** — discharge `hcoer` for the concrete correspondence algebra with `c_q` (needs LPS cited as an axiom-free import, or a proven finite-graph instance). | medium — needs the Ramanujan bound |
| **R4** | **Bourgain–Gamburd δ>0** — formalize the expansion of the six norm-5 generators on SU(2). | deep — a cited theorem, long formalization |
| **R5** | **the physical domination `hdom`** — prove `κ·E_a ≤ E_H` (the interacting Wilson comparison), i.e. identify the arithmetic and physical forms. | deepest — this is hypothesis H itself |
| **R6** | **thermodynamic limit** — replace compactness (Jentzsch fails) with the uniform BG gap to get the infinite-dimensional Hamiltonian gap. | deepest |

R1+R2 close the "scalar → operator" lift that `TransferCertificate.lean` and `CollectiveCoercivity.lean`
explicitly name as the next rung. R3+R4 close the arithmetic input. R5+R6 are the two Clay halves.

## 5. Honest bottom line

- The **mass gap is proved only at the lattice/single-plaquette level**. The **full 4D confinement
  contraction (`refereeScalingLaw`) is hypothesis H, open** — it is exactly what the H-machinery
  (Ramanujan `c_q` + Bourgain–Gamburd `δ` + the domination transport + the transfer certificate) is
  built to close.
- The **continuum existence on ℝ⁴** is open (`ym-region-decomposition`, `ym-schwinger-convergence`).
- The H-search gave the **mechanism and one real positive number** (`c_q`), not a finished theorem.
  "We have everything we need" is true *as machinery*; the remaining work is the quantitative lift
  (R1–R2) and the deep inputs (R4–R6).
- **Do not claim the Millennium problem is solved** until `ym-gap-deficit` flips IRREDUCIBLE → closed
  and `ym-region-decomposition` / `ym-schwinger-convergence` flip FREE → FORCED. Until then it is an
  honest reduction with named residuals.

## Appendix — R1 (the first rung) stated precisely, ready to formalize

The operator lift of the transfer certificate, finite-dimensional:

```lean
theorem transfer_certificate_eigenvalue_gap {m : ℕ} (L : Matrix (Fin m) (Fin m) ℝ)
    (hPSD : L.PosSemidef) {c : ℝ} (hc : 0 < c)
    (hcert : ∀ v : Fin m → ℝ, c * (v ⬝ᵥ (L *ᵥ v)) ≤ v ⬝ᵥ ((L * L) *ᵥ v)) :
    ∀ k : Fin m, hPSD.1.eigenvalues k = 0 ∨ c ≤ hPSD.1.eigenvalues k
```

Proof strategy (all ingredients identified): for the unit eigenvector `v = ⇑(hPSD.1.eigenvectorBasis k)`,
the eigenvector relation `hPSD.1.mulVec_eigenvectorBasis k : L *ᵥ v = λ • v` gives
`v ⬝ᵥ (L *ᵥ v) = λ` and `v ⬝ᵥ ((L*L) *ᵥ v) = λ²` (using `Matrix.dotProduct_smul`,
`Matrix.mulVec_mulVec`, `Matrix.mulVec_smul`, and the unit norm `v ⬝ᵥ v = 1` from
`(hPSD.1.eigenvectorBasis.orthonormal).1 k`). The certificate on `v` then reads `c·λ ≤ λ²`, and
`Matrix.PosSemidef.eigenvalues_nonneg hPSD k` gives `0 ≤ λ`; `certificate_gap_scalar_of_nonneg hc
hnonneg hquad` (already in `TransferCertificate.lean`) closes it. The only non-trivial bit is the
unit-norm `v ⬝ᵥ v = 1` (unfolding the `EuclideanSpace`/`PiLp` norm to `Matrix.dotProduct`); the rest
is straight `rw`/`simp`.
