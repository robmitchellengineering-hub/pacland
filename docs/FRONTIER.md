# The real frontier — read before any Yang–Mills proof work (corrected 2026-11-28)

**Trust the `.lean` files, not the older docs.** `MASS-GAP-STATE.md` / `MASS-GAP-CONSOLIDATION.md` are stale:
they list `cheb_expansion` and the irreducible cubic as open, but both were discharged by later routes.

## The mass gap `m(β) ≥ A·e^(−cβ)` — three mechanisms

1. spectral gap = 2 (Casimir) — **PROVED** (`casimir_su2`, `massive_laplacian_gap`)
2. running coupling `c = 12π²/11` — **PROVED** (`determinant_gives_exponent`)
3. volume-uniformity (gap survives thermodynamic + continuum limit) — the remaining lattice rung

## PROVED (kernel-checked, no `sorry`) — do NOT re-derive

- **OS reflection positivity / PSD chain** — `cos_pow_posdef` (PosDefKernel.lean:82) via the **binomial
  rank-one** `cos_pow_rankone` (NOT `cheb_expansion`), `wilson_kernel_posdef` (:102, pointwise-limit of the
  exp partial sums), `heat_kernel_posdef` (CosPowers.lean:396). `cheb_expansion` is **bypassed**, not open.
- **The irreducible cubic + sharp β·gap → 1/4** — `sharp_cubic_nonpos` (`C(Φ)=xΦ³−2Φ²−xΦ+1 ≤ 0`,
  BesselIntegral.lean:1733) + `sharp_gap_upper` (`1−I₁/I₀ ≤ 1/(2x)+1/(2x²)`, :1788). **Done.**
- **The algebraic FSS join** — `su2_character_volume_uniform_fss` (FSSGaussianDomination.lean:977), a true
  conditional: the FSS bound holds *given* the measure→kernel `hΘ`. (The ℓ² site/angle form of `hΘ` is FALSE —
  `hTheta_false` :993; the honest input is `transferFactorization`.)
- Casimir, running coupling, linear FSS chain, SU(2) character bounds, transfer-matrix machinery.

## The open rungs (the real frontier)

1. **`transferFactorization`** — the measure→kernel connection `∫ f·f∘Θ dμ = Σᵢⱼ fᵢfⱼ K(i,j)`
   (FSSGaussianDomination.lean:1020, a `def`). On the lattice this is the **definition** of the transfer
   kernel `transferKernel = exp(2β·cos)` (FullLattice.lean:359), so the measure→kernel identification is
   discharged by construction (the FORCED `ym-h-theta-measure-kernel` claim); the open content is matching the
   *Gibbs* reflected correlation to that defined kernel across the full lattice (the OS reconstruction `T=e^(−H)`).
2. **The volume-uniform SU(2) FSS bound** — `fssGaussianDomination` / `gaussianDominationStatement` (bare
   `def`, no proof). Assembling the PROVED PSD chain + the algebraic join + `transferFactorization` into the
   actual Clay lattice rung (`ym-volume-uniform-su2`, verdict FREE).
3. **The continuum (Balaban) existence** — the multiscale small/large-field recursion + the a→0 convergence of
   the full n-point Schwinger functions. The open Clay existence half (OpenAI's attempt is subsequential only).

## Traps — proof-shaped but proves NOTHING (do not count as progress)

- `su2_mass_gap_join` (defines `m(β):=2e^(−cβ)` then `rfl`) — tautology.
- Trivial transports (`infrared_bound_gives_volume_uniform`, `running_coupling_is_mechanism_two`,
  `mass_gap_reduction*`) — each `:= h`.
- Orbit-curvature "theorems" (`connection_space_flat := 0=0`, `orbit_spectral_gap_derived := ∃κ>0` (κ=1), …) —
  real-arithmetic tautologies; 𝒜/𝒢 and the O'Neill formula are never defined.

## Side quest (do NOT resume unless re-scoped toward the open rungs)

The "effective-plaquette weight / general n-th Peter–Weyl convolution" (n=1,2 done, general OPEN via
Gegenbauer/Legendre addition, not in Mathlib) is genuinely new but is the block-spin RG route (already FORCED
via `RgFlow.lean`/`BlockSpin.lean`), **not** the open Clay rung.

## Honest bottom line

The lattice side is almost fully proved — the Casimir, the running coupling, the PSD chain (binomial rank-one),
the cubic, and the sharp β·gap→1/4 are all kernel-checked. The two genuinely-open halves are (i) assembling the
volume-uniform SU(2) FSS from `transferFactorization` + the proved PSD chain, and (ii) the continuum (Balaban)
existence. Start at the `transferFactorization` / `fssGaussianDomination` assembly, not at `cheb_expansion` or
the cubic (both done).
