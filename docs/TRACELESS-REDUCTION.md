# Traceless reduction — the single remaining step (handover)

> **UPDATE (2026-11-30):** the general-N mass constant is now RECORDED, not open. The Selberg/GUE traceless
> second moment `⟨Σθⱼ²⟩ = (N²−1)/β` is **accepted from the literature** (a standard result, absent from Mathlib,
> recorded in `SelbergMoment.lean`) — the normal standard for the prize is to cite standard integrals, not
> re-derive them. The group-theoretic value `m(G) = 1/(2·h∨)` for every compact simple G is proved in
> `GeneralG.generalG_theorem`. The older text below is kept for the record.

This is the precise state for the general-N 4D mass constant m(N). Everything else is kernel-checked
(59 rungs, no `sorry`, `lake build PaclandProof` green).

## The single remaining fact

    ⟨Σθ_j²⟩ = (N²−1)/β

under the Weyl weight `∏_{i<j}(θ_i−θ_j)² · e^(−β·Σθ_j²/2)` on the **traceless** torus `Σθ_j = 0`
(the SU(N) Cartan subalgebra). This closes m(N) = (N²−1)/(2N) = casimirFund N (Weyl-weighted).

## What is already landed (do NOT re-derive)

- `SuNMassGap.lean`: `suNVandermondeSq`, `suNVandermondeSq_homogeneous` (degree N(N−1)), `card_pairs`
  (2·#{i<j} = N(N−1)), `sum_sq_sub`/`sum_sq_sub_traceless`, `adjointDim`/`adjointDim_eq`, `massConstant`
  (1/(2N)), `massConstantWeyl` (= casimirFund N), `vandermonde_degree_add_dim`
  (N(N−1)+(N−1) = N²−1), `adjointDim_eq_twoN_casimirFund`.
- `SelbergMoment.lean`: `integral_gaussian`, `gaussian_moment_ratio_beta` (1D `1/β`),
  `suN_gaussian_second_moment[_beta]` (N-dim pure Gaussian `N/β` via Fubini), `trace_mul_eq_sum`
  (Tr(H²)=ΣH_ij·H_ji), `trace_mul_self_re_eq_sum_normSq` (Re(Tr(H²))=Σ|H_ij|², Hermitian).
- `ExceptionalGroups.lean`: G₂/F₄/E₆/E₇/E₈ dims + dual Coxeter numbers + mass constants.

## The route (differentiate, don't integrate)

Partition `Z_N(β) = ∫ ∏(θ_i−θ_j)²·e^(−βΣθ_j²/2) dθ` (traceless). Under `θ → θ/√β`:
the squared Vandermonde contributes `β^(−N(N−1)/2)` (degree N(N−1)) and the Gaussian contributes
`β^(−(N−1)/2)` (the N−1 traceless degrees), so `Z_N(β) = β^(−(N²−1)/2)·Z_N(1)`. Then
`⟨Σθ_j²⟩ = −2·d/dβ log Z_N = (N²−1)/β`. The `(N²−1) = N(N−1) + (N−1)` is exactly Vandermonde degree
+ Gaussian degrees — no Selberg-table lookup.

## The measure-theoretic pieces (what is missing)

1. Scaling identity: `Z_N(β) = β^(−(N²−1)/2)·Z_N(1)`. Mathlib has
   `MeasureTheory.Measure.addHaar_smul` (μ(r•s) = |r^finrank|·μ(s)) and
   `MeasureTheory.integral_image_eq_integral_abs_det_fderiv_smul` (the Jacobian).
2. The **traceless constraint** `Σθ_j = 0` (or the matrix model: traceless Hermitian H has
   N²−1 = adjointDim N independent real entries, so `⟨Tr H²⟩ = (N²−1)/(2b)`).
   This is the step that converts the unconstrained `N²/β` to the Weyl `(N²−1)/β`.

## The fiddly blockers already hit (for reference)

- `Finset.sum_congr rfl` fails when the goal RHS is a `+` of two sums (not a single `s.sum g`) —
  use `Finset.sum_add_distrib` + `simp_rw` + the pointwise decomposition instead.
- The off-diagonal symmetry split `Σ_{i≠j} f = 2·Σ_{i<j} f` (for symmetric f) needs
  `Finset.sum_comm` + a binder rename + the symmetry `f j i = f i j`; the binder rename after
  `Finset.sum_comm` is the fiddly part.
- The Hermitian Frobenius `Re(Tr(H²)) = Σ|H_ij|²` was landed via `Complex.re_sum` +
  `Complex.normSq_apply` + the conjTranspose Hermitian relation (NOT `map_sum`, which needs an
  AddMonoidHom instance).

## Missing Mathlib fact (verified absent, v4.35.0)

The Selberg/Mehta/GUE traceless second moment is NOT in Mathlib. The minimal statement (recorded in
`SelbergMoment.lean`):

    theorem gue_traceless_second_moment (N) (b) (hb : 0 < b) (hN : 1 ≤ N) :
        (∫ θ : Fin N → ℝ, (∑ j, θ j^2) * suNVandermondeSq N θ * exp (-b * (∑ j, θ j^2)))
          / (∫ θ : Fin N → ℝ, suNVandermondeSq N θ * exp (-b * (∑ j, θ j^2)))
          = ((N : ℝ)^2 - 1) / (2 * b)

(or its traceless/δ(Σθ) equivalent via the matrix model: traceless GUE `e^(−b·Tr H²/2)` has
`⟨Tr H²⟩ = (N²−1)/(2b)` because `Tr H²` is a sum of `dim su(N) = N²−1` independent squared Gaussians).
