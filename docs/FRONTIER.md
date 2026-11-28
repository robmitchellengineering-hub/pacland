# The real frontier — read this before any Yang–Mills proof work

Audited 2026-11-28 against the tower. The definitive maps already exist — read them **first** (a prior
session worked a side-quest for ~50 rungs without reading them):

- `docs/MASS-GAP-STATE.md` — proved (A) / vacuous (B) / open (C), with exact lemma names.
- `docs/OPEN-RUNGS.md` — the two Clay halves stated precisely.
- `docs/MASS-GAP-CONSOLIDATION.md` — the 3-mechanism map (spectral gap / running coupling / volume-uniformity).

## The mass gap `m(β) ≥ A·e^(−cβ)` = 3 mechanisms

1. spectral gap = 2 (Casimir) — **PROVED** (`casimir_su2`, `massive_laplacian_gap`)
2. running coupling `c = 12π²/11` — **PROVED** (`determinant_gives_exponent`)
3. volume-uniformity (gap survives the thermodynamic + continuum limit) — **OPEN**

## The open rungs, in attack order

1. **`cheb_expansion`** — `cos^n(θ) = Σ_{k≤n} cheb n k · cos(kθ)` (the Chebyshev coefficient expansion).
   The FIRST open lemma. Its induction is a `Finset.sum` reindexing + the `k=0` boundary fold `cos(−θ)=cos θ`;
   it has resisted `sum_congr` (mismatched ranges), `mul_sum`+`ring_nf` (boundary unsolved), a 5-round subagent,
   and the complex-binomial alternative `cos^n = 2^(−n) Σ (n choose j) cos((2j−n)θ)`. Chebyshev T/U are already
   in Mathlib (`Polynomial.Chebyshev.T/U`); the coefficient recursion `cheb` + `cheb_nonneg` are already proved
   in `ReflectionPositivity.lean`.
2. **`cheb_expansion` ⟹ `cos_pow_posdef` ⟹ `PosDefKernel(exp(2β·cos))` ⟹ the covariance bound**
   `⟨χ_j, Θχ_j⟩_μ ≤ ⟨χ_j, χ_j⟩_μ` (via `posdef_sum` over the nonneg `cheb` coefficients + `posdef_kernel_inner_product`
   + `reflection_positivity_covariance_bound`). Everything in this chain except `cheb_expansion` is proved.
3. **The volume-uniform FSS bound** — `fssGaussianDomination` / `gaussianDominationStatement` are a bare `def`
   (no proof, no `sorry`). This is the Clay lattice rung (`ym-volume-uniform-su2 = FREE`).
4. **The sharp `β·gap → 1/4`** — the irreducible cubic `C(Φ) = xΦ³ − 2Φ² − xΦ + 1 < 0` (Φ = I₀/I₁), the
   Simpson–Spector/Segura second-order bound. Coefficient-wise Chu–Vandermonde route mapped in `BesselIntegral.lean`;
   the sharp comparison `I₀(I₁²−I₀I₂) > I₁³/x` is NOT proved.
5. **The continuum (Balaban) existence** — the multiscale small/large-field recursion + the a→0 convergence of
   the full n-point Schwinger functions. The open Clay existence half (OpenAI's attempt is subsequential only).

## Traps — proof-shaped but proves NOTHING (do not count as progress)

- `su2_mass_gap_join` (defines `m(β):=2e^(−cβ)` then `rfl`) — tautology.
- Trivial transports `infrared_bound_gives_volume_uniform`, `running_coupling_is_mechanism_two`, `mass_gap_reduction*` — each `:= h`.
- Orbit-curvature "theorems" (`connection_space_flat := 0=0`, `orbit_spectral_gap_derived := ∃κ>0` (κ=1), etc.) — real-arithmetic tautologies; 𝒜/𝒢 and the O'Neill formula are never defined.

## Side quest (do NOT resume unless it is re-scoped toward rung 1–3)

The "effective-plaquette weight / general n-th Peter–Weyl convolution" (last session, ~50 rungs, PRs #646–#647):
n=1,2 convolutions + the 4-link family + Fierz + conjugation average are genuinely new and kernel-checked, but
they are the block-spin RG route (already FORCED via `RgFlow.lean`/`BlockSpin.lean`), **not** the open Clay rung.
The general n-th convolution is open (Gegenbauer/Legendre addition, not in Mathlib), but discharging it does not
discharge rung 1–3.

## The honest bottom line

The lattice mass-gap half is proved. The two genuinely-open Clay halves are (i) the volume-uniform SU(2) FSS
(attack: `cheb_expansion` first), and (ii) the continuum (Balaban) existence. Start at `cheb_expansion`.
