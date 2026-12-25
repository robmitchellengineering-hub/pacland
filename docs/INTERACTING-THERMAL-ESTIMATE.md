# Interacting thermal estimate — recovered record (22 Dec 2026)

Recovered from the separate Yang–Mills stream (not the motive handover v50). Sources:
`PACLAND-Morning-Addendum-2026-12-22.md`, `PACLAND-6.3-Morning-Handoff-2026-12-22.md`,
`INTERACTING-ESTIMATE.md`, `YANG-MILLS-INTEGRATED-v5.pdf`; recovery branch
`review/ym-selected-wilson-49dbaf96-dec21`; upstream existence `yang-mills-group/YM` rev
`319ecd5274241200b27bb5b143a59133fd670ea6`. Recheck revisions before implementation.

## 1. The exact interacting thermal estimate

For the normalized transfer operator `S`:

```
log[Tr(S^K)/Tr(S^M)] ≤ K·M³ · [F_K(B) − F_M(B)]
```

with `F_d(B) = log Z_d(B)/d⁴`, `K = P_q·m`, `M = P_p·m`, `B = B_{N,p}`, both pressure terms at the same
bare coupling `B`. This is the *interacting* estimate (not free-field / independent-plaquette).

## 2. The exact pressure-correction identity

For the conventional Wilson normalization `Z_d(B) = ∫ exp(−B·V_d)`, `F'_d(B) = −E_{d,B}[V_d]/d⁴`, and
the stripped partition identity `J = exp(−s)·Z` (`log Z = s + log J`):

```
K·M³ · [F_K(B_p) − F_M(B_p)]
  = (M/K)³·(s_q + log J_q) − (K/M)·(s_p + log J_p) − (M/K)³·∫_{B_q}^{B_p} E_{K,b}[V_K] db
```

This separates the relative vacuum scalar, the stripped partition functions, and the exact coupling
correction; a common extensive scalar density cancels exactly.

## 3. Connection to the physical mass gap

With `T = exp(−τH)`, `R_j(v) = ⟨v, T^j v⟩`, a sufficient interacting estimate on the dense centered
observable-state span is

```
R_0 − 2R_1 + R_2 ≥ c_G (R_0 − R_1),   0 < c_G < 1
```

equivalently `(I−T)² ≥ c_G(I−T)`. This excludes transfer spectrum in `(1−c_G, 1)` and gives

```
Δ_G ≥ −log(1−c_G)/τ > 0
```

The vacuum sector must be identified correctly; the inequality alone does not prove vacuum uniqueness,
and it must hold on the *same* interacting continuum theory from the existence construction.

## 4. Connection to the prime / Gram-shadow work

The Gram-shadow identity `dim ker(MᵀM) − dim ker M = dim(im M ∩ (im M)⊥)` (v50 §63) shows a single Gram
form loses the arithmetic data over finite fields. The proposed lift: multiple complementary Wilson
observable constraints jointly exclude low-energy modes, via a **collective coercivity**

```
Σ_i H_i ≥ c·I,    c > 0, uniform in the continuum/volume limits
```

Finite-dimensional joint injectivity alone is insufficient; the quantitative lower bound and its relation
to the physical transfer operator must be established. Do not assume the prime and Wilson representations
are already identified.

## 5. Outstanding proof obligations

1. Signed short-range thermal cancellation.
2. Relative cross-period scalar-density control.
3. Control of renormalisation-history cluster contributions.
4. Collective exclusion of arbitrarily low positive-energy states.
5. Uniform quantitative transport from the prime obstruction mechanism, if applicable.
6. Verification against the integrated paper and actual theorem types.
7. The inverse-square spectral-band bound permits spectrum approaching zero — local fixed-block
   estimates do not automatically control collective variance.

## Status

The thermal inequality and pressure correction are recovered and the pressure correction is an exact
algebraic identity under the stated normalization. The prime obstruction is operational in its
finite-dimensional model; the prime-to-physical thermal transport is conditional. **No claim** that the
interacting estimate is closed uniformly, that the Millennium problem is completed, or that the common
object is identified. The Tower Index / Proof Map / Sextant registry remain the authoritative architecture.
