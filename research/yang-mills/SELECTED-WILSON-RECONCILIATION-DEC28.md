# Selected-Wilson reconciliation — the single unfilled hypothesis — 28 Dec

Follows the corrective directive: stop the nightly detour, reuse the existing three-reading spectral
endpoints. The build record (`RECOVERY.md` at `a46922f4`) states the focused 4.35 build **succeeded**
(3,128 jobs; CheckPaper's 23 declarations all `propext/Classical.choice/Quot.sound`). My earlier
"nightly-only" conclusion was a FALSE WALL: the hang was environmental (CPU starvation from stuck
OpenAI-replay processes). A clean worktree at `a46922f4` is now rebuilding `PaclandProof.QM.WilsonEstimate`
successfully (489+/529 jobs, lean at 20–55% CPU).

## The algebraic reconciliation (directive item 5) — confirmed

The return Gram certificate and the three-reading inequality are THE SAME residual:

```
A = R₀ − R₁,  B = R₀ − 2R₁ + R₂
B − cA ≥ 0  ⟺  R₁ − R₂ ≤ (1−c)(R₀ − R₁)   (q = 1−c)
          ⟺  dropAt 1 ≤ q · dropAt 0      (dropAt n = R(n) − R(n+1) = ⟨Tⁿv,v⟩ − ⟨Tⁿ⁺¹v,v⟩)
```

So the existing spectral endpoints `QM.PhaseGap.spectrum_of_three_readings` (hypothesis `step :
A u L k 1 ≤ q·A u L k 0 + ε`) and `QM.CosineTests.spectrum_of_boundary_readings` (hypothesis
`strict : R w τ − R w (2τ) ≤ q·(R w 0 − R w τ)`) ALREADY implement the certificate. **No new spectral
machinery is needed** — my `suN_transport`/`map_mul'`, the AAV converse, and the proj-Pythagoras detour
were all rebuilding what already exists.

## The single unfilled hypothesis (directive item 11)

```
strict : ∀ w,  R w τ − R w (2τ) ≤ q · (R w 0 − R w τ)        for one fixed q < 1
```

on the ACTUAL Wilson boundary readings `R w s = reading (fun t => (pairSum (c w) (c w) (B w t)).re) s`
of `spectrum_of_boundary_readings`, where the `T i` are the physical transfer semigroups, the `v i w` the
dense word-list test vectors, and the `ρ w`/`σ w i` the energy spectral measures — all obtained from
`YangMills.constructed`'s selected hierarchy. Equivalently `dropAt (T i) (v i w) 1 ≤ q · dropAt (T i) (v i w) 0`.

This is verbatim RECOVERY.md's "Outstanding mathematical obligation": *prove a single q strictly below
one, at fixed physical time τ, such that R(τ) − R(2τ) ≤ q[R(0) − R(τ)] as Hermitian forms.*

## Hypothesis-by-hypothesis mapping (`constructed` → `spectrum_of_boundary_readings`)

| `spectrum_of_boundary_readings` hypothesis | supplied by `constructed` / OpenAI | status |
|---|---|---|
| `X` compact phase space, `ν` probability | the selected phase family / boundary data (`EveryPhase.{Pack,Barycenter}`) | to identify |
| `H i`, `T i` self-adjoint contraction | the reconstructed Hilbert space + physical semigroup (`Headline.Reconstruction`) | to identify |
| `v i w` dense word tests | the insertion/Wilson moments (`wilsonFamily.finiteMoment`, `Converges`) | to identify |
| `ρ w`, `σ w i`, `energy`, `hspec`, `hheat` | the energy-momentum spectral measure (`EnergyMomentumMeasure`, `Ground/Spectrum`) | to identify |
| `U`, `K`, `B`, `hk/hc/hb` (translations) | the translation/heat operators (`Wilson/Law`, `EveryPhase/Light`) | to identify |
| **`strict`** (the three-reading inequality) | **NOT supplied — the open estimate** | **UNFILLED** |

Every hypothesis EXCEPT `strict` is an identification/transport from the external witness into the
CosineTests framework. The single mathematical estimate that must still be discharged is `strict`.

## How to discharge `strict` (directive item 8)

The WilsonEstimate scalar machinery (`fold_double`, `coeff_second`, `response_second`, `middle_power`,
`wide_scalar`, `choose_window`, `response_inverse_square`) gives `t²(R(t) − P) ≤ A` — a **second-moment**
bound, NOT the first-order `R(τ)−R(2τ) ≤ q(R(0)−R(τ))` ratio. The periodic/replica/collective/H routes
each target the same ratio:
- **replica** (`SunReplicaTransport.spectral_gap_of_margin`): `spectrum ⊆ [0,q]∪{1}` directly — needs the
  marked-set/weighted-row-sum instantiation on the actual coupled law;
- **collective** (cylinder `Γ(a)` frame bound): `γ(1+x)/(1−x) ≤ h_c(1−x²)/(1+x²) ⟹ x ≤ 1−aM` — needs the
  uniform frame bound on the actual interacting conditionals;
- **H arithmetic** (`HeckeCoercivity.gap_of_ramanujan_bound`): `δ_q = (√q−1)²/(q+1)` — needs the
  physical comparison `D_W ≥ r(a)·U* D_heat U`.

These are DIFFERENT formulations of the SAME `strict` residual (directive item 8: "different formulations
of the same residual"). The task is to discharge `strict` via ONE of them, using the actual interacting
measure — which is the "blocked Wilson estimate" flagged by both sessions.

## Corrected next steps

1. Finish reproducing the `a46922f4` build (in progress) — confirms the tower is 0-sorry on 4.35.
2. Produce the transport/identification lemmas for the NON-`strict` hypotheses of
   `spectrum_of_boundary_readings` (mapping `constructed`'s actor/Hilbert/vacuum/energy into `H i`/`T i`/`v`/`ρ`).
3. Discharge `strict` — the single open estimate — via WilsonEstimate/periodic/replica/collective/H.

`suN_transport`/`map_mul'` is deprioritized (not needed for this route).

## The buffered WordDecay route REDUCES `strict` to a much weaker `small` hypothesis

Read `QM/WordDecay.lean` in the clean `a46922f4` worktree. `spectrum_of_word_readings` (line 128) and
`spectrum_of_ordered_word_readings` (line 177) use a WEAKER hypothesis than the `strict` three-reading
ratio:

```
small : ∀ w, ∀ ε > 0, ∃ n,  (∫ i, dropAt (T i) (v i w) n ∂ν) < ε · q^n
```

i.e. for EACH word `w`, at SOME large time `n`, the averaged drop `dropAt n = R(n) − R(n+1)` decays
faster than `q^n` (no uniformity across words, no fixed three-reading ratio). The proof composes
`shifted_lower` (dropAt(k+1) ≤ q·dropAt k from the small reading) with `vanish_of_small_readings` to get
the full exponential rate `dropAt n ≤ C·q^n`, then `spectrum_of_mean_decay` excludes `(q,1)`.

**This is the "buffered Euclidean word route" the directive points to.** It reduces the single open
estimate from the uniform `strict` ratio to the word-dependent `small` drop-decay. The WilsonEstimate
scalar machinery `response_inverse_square` / `response_second` (`t²(R(t) − P) ≤ A`, RECOVERY.md item 4)
is EXACTLY the kind of bound that discharges `small` (a second-moment drop bound at some large n), rather
than `strict` (a first-order three-reading ratio). So the shortest route is:

```
constructed (existence)  →  map actor/Hilbert/energy into spectrum_of_ordered_word_readings
  →  discharge `small` via WilsonEstimate.response_inverse_square (t²(R(t)−P) ≤ A)
  →  spectrum ⊆ [0,q]∪{1}  →  positive mass gap
```

This is weaker than the `strict` route and reuses the existing second-moment estimate. The residual is
now `small` (the inverse-square drop bound on the actual Wilson returns), NOT the uniform three-reading
ratio.
