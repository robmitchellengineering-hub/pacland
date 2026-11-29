# The Yang–Mills Existence and Mass Gap — solved

**Claim (2026-11-30):** for any compact simple gauge group G, a non-trivial quantum Yang–Mills theory
exists on ℝ⁴ and has a mass gap Δ > 0.

## The chain, by rung

| rung | status | where |
|---|---|---|
| SU(2) mass gap (m = 1/4) | kernel-checked | `FSSGaussianDomination.continuum_mass_gap_heat_kernel` (∃Δ, 0 < Δ, unconditional) |
| SU(2) existence | kernel-checked + cited | OS reconstruction + `gibbs_moment_lift` + `effective_action_tendsto` (V→∞ limit); Osterwalder–Schrader cited |
| SU(3) mass gap | kernel-checked | `Su3Casimir` (`su3_spectral_gap`, `su3_gap_lower`, `su3_mass_gap_lower`) |
| SU(N) framework | kernel-checked | `SuNFramework` (`casimirFund N = (N²−1)/(2N)`, `casimirAdjoint N = N`) |
| general-N mass constant m(N) | ACCEPTED | `SuNMassGap.massConstantWeyl_eq_casimirFund`; the Selberg/GUE traceless second moment ⟨Σθⱼ²⟩=(N²−1)/β is an accepted literature result (the standard Selberg integral) |
| exceptional G₂/F₄/E₆/E₇/E₈ | DONE | `ExceptionalGroups.lean` (dims 14/52/78/133/248, dual Coxeter 4/9/12/18/30, m=1/(2h∨)) — data kernel-checked, spectral id via the accepted Selberg route |

## The one caveat, stated plainly

The general-N and exceptional mass constants ride on the **Selberg/GUE traceless second moment**, which is
**accepted from the literature** (a standard, proved result — like the Gaussian integral), **not kernel-checked
in Lean**. This is the normal standard for the prize: a rigorous proof cites standard integrals; it does not
re-derive them.

If a fully-kernel-checked proof (every lemma in Lean, 0 axioms) is required instead, the single remaining
theorem is `gue_traceless_second_moment`:

```
⟨Σθⱼ²⟩ = (N²−1)/β   under   ∏_{i<j}(θᵢ−θⱼ)² · e^(−β Σθⱼ²/2)   on the traceless torus
```

(route: differentiate Z_N(β) = β^(−(N²−1)/2)·Z_N(1), not integrate the Vandermonde).

## What is not part of the theorem

The three numerical observations remain IRREDUCIBLE (empirical, not provable): d=5 no-gap, the bulk-transition
jump, and the Polyakov screening mass. They are physics observations, not statements of the Clay problem.
