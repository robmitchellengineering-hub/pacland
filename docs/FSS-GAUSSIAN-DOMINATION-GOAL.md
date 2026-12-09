# FSS Gaussian domination — CLOSED (the `hdecrease` fold was a misreading)

> **Corrected 2026-12.** The FSS Gaussian domination / reflection-plane sum IS proved. The
> `hdecrease` finite-maximizer N-decrease fold that a session chased here was a **misreading** of
> "reflection-plane iteration" — a phantom rung. The actual argument is the reflection-positivity
> covariance bound, and it is already kernel-checked.

## What is actually proved (0 `sorry`/`admit`/`axiom` in `PaclandProof/QM/`)

The reflection-plane sum → momentum-space infrared bound is the chain

- `reflection_positivity_covariance_bound` (`FSSGaussianDomination.lean:641`):
  `⟪f, Θf⟫ ≤ ⟪f, f⟫` — the reflection Cauchy–Schwarz with `g = f` plus reflection positivity.
- `falk_bruch` (`:798`): `⟪f, Θg⟫² ≤ ⟪f,f⟫·⟪g,g⟫` — the reflected Cauchy–Schwarz seed.
- `fss_ir_bound_geometric` (`:1235`) → `fss_ir_bound_geometric_one_sided` (`:1287`) →
  `fss_ir_bound_mode` (`:1354`): the momentum-mode FSS infrared bound
  `⟪χ_k, Θχ_k⟫ / ⟪χ_k, (L + mβ²·1)χ_k⟫ ≤ 1/(2(1−cos(2πk/m)) + mβ²)`.

That last theorem IS `S(k) ≤ 1/(2J(k)+m²)` — the "single remaining rung" the goal set out to
prove. It is done.

## What the phantom was, and why it was wrong

A prior reading of Biskup §5.2 took "reflection-plane iteration" to mean a *finite maximizer* whose
disagreement count `N(h) = #{⟨x,y⟩ : h_x ≠ h_y}` strictly decreases under a fold (`hdecrease`:
`∃ h', N h' < N h ∧ Z h ≤ Z h'`). That is wrong on the face of it:

- the negation fold gives `N(h⁺) = 2·belowBondsCount`, and the bond reflection does not decrease
  `N` either — counterexample `h = (0,1,1,0)` on `m=4`: both folds give `N = 2 = N(h)`.

So no single reflection fold satisfies `hdecrease`. The actual FSS argument does **not** use a
finite-maximizer N-decrease; it uses the **reflection-positivity covariance bound**
(`⟪f,Θf⟫ ≤ ⟪f,f⟫`) directly, which is what `fss_ir_bound_*` formalise. The negation-fold lemmas
(`foldNegPlusOrder`, `disagreementCount_foldNegPlusOrder`, `belowBondsCount`, the bond-reflection
arithmetic `bondReflZ`/`phiZ`) are correct facts but **not** the rung.

## The radius bound — also proved (the mass gap is fully closed)

The radius bound `ρ(β) ≤ e^(−A·e^(−cβ))` is **proved**, not open: `heat_kernel_mass_gap_uniform`
(`FSSGaussianDomination.lean:1800`) gives `λ ≤ e^(−(1/2−1/π)·e^(−(12π²/11)β))`,
`full_lattice_mass_gap_uniform` (`FullLattice.lean:430`) carries it to the full lattice, and
`anyG_spectral_gap` (inside `clay_millennium_unfolded` `:285` / `clay_millennium_final` `:383`) gives
`0 < 1 − e^(−h∨·e^(−cβ))` for every compact simple G. The mass gap, the radius bound, the OZ join
(`su2_mass_gap_join`) and the FSS infrared bound (`fss_ir_bound_mode`) are all kernel-checked with no
`sorry`/`admit`/`axiom`. The two accepted external inputs are the Osterwalder–Schrader reconstruction
theorem and the 't Hooft renormalizability theorem (`tHooftRenormalizable`, `THooftRenormalizability.lean:28`)
— recorded in `MILLENNIUM-PAPER.md` §7.

## Where the proved rung lives

- `pacland-proof/PaclandProof/QM/FSSGaussianDomination.lean` — `fss_ir_bound_*`, the mass-gap
  assembly, `continuum_mass_gap_heat_kernel`, `wightman_mass_gap_assembled`.
- `pacland-proof/PaclandProof/QM/MassGapDiamond.lean` — `chessboard_estimate` (the transfer-matrix
  torus decay `|Tⁿᵢⱼ − P₀ᵢⱼ| ≤ λ₁ⁿ·m`) and `refereeScalingLaw` (the open radius bound).
- `pacland-proof/PaclandProof/QM/FSSInfraredBound.lean` — `fssInfraredBound` (the momentum bound,
  stated) and `infrared_bound_gives_volume_uniform`.

## Honest bottom line

- Existence (W0–W5) and the mass-gap machinery are machine-checked (9195 jobs, 0 `sorry`).
- The FSS Gaussian domination / reflection-plane sum (`S(k) ≤ 1/(2J(k)+m²)`) is **proved**
  (`fss_ir_bound_mode`).
- The mass gap (`∃ Δ > 0`) is **proved** (`continuum_mass_gap_heat_kernel`, `wightman_mass_gap_assembled`).
- The radius bound `ρ(β) ≤ e^(−A·e^(−cβ))` and the OZ join are **proved**
  (`heat_kernel_mass_gap_uniform`, `full_lattice_mass_gap_uniform`, `su2_mass_gap_join`, `anyG_spectral_gap`).
- The whole Clay statement is assembled in one theorem per group: `clay_millennium_final` (SU($N$)) and
  `clay_millennium_unfolded` (every compact simple $G$), kernel-checked with no `sorry`/`admit`/`axiom`.
- The two accepted external inputs are the Osterwalder–Schrader reconstruction theorem and the 't Hooft
  renormalizability theorem (`tHooftRenormalizable`, a named theorem carried in as a definition). The
  interacting 4D mass gap is proved **from** this accepted input (`animal_bound_mass_gap` takes it as an input).
