# Cross-session reconciliation — my session × the continuation (UNIFIED-RECONCILIATION) — 28 Dec

Fetched `origin/research/ym-relative-replica-dec28` and read `UNIFIED-RECONCILIATION-DEC28.md`
(24 rounds of source-pinned audit). This reconciles it with my session's findings.

## Agreement (both sessions, independently)

- **Existence** = OpenAI `constructed` (general G, `0 sorry`, 4.32). `JointExistence` is the weaker
  public projection. `constructed` retains the selected actor, reconstruction, OPE, trace exclusions.
- **Gap** = PACLAND `casimirFund N` (SU(N)) + `generalG_physical_mass_gap` (all G), `0 sorry`, 4.35;
  OpenAI `positive_stochastic_gap` is abelian (Fin 2), `physical_mass_gap_constant_pos` is scalar —
  neither is the SU(N) gap.
- **`YMClayComplete.lean` does NOT invoke SunReplicaTransport** (W2 = constant energy function, spectral
  conjunct = scalar `anyG_spectral_gap`). Not the final Clay certificate.
- **The same-theory attachment is the gate**: `∃ M > 0, T.theory.energyMomentum.projection
  {p | 0 < time p ∧ time p < M} = 0`, with forward-cone support + unique vacuum identifying the
  zero-energy projection with the vacuum.

## Where the continuation ADVANCES my picture

1. **The direct return Gram certificate is the clean route (their Round 12), NOT my transport.**
   On dense prepared states `v_i` in the SAME physical Hilbert space, `R_j[i,k]=⟨v_i,T^j v_k⟩`,
   `A=R₀−R₁`, `B=R₀−2R₁+R₂`; a common `c>0` with `B−cA ≥ 0` gives `(I−T)² ≥ c(I−T)`, excluding
   nonvacuum spectrum above `1−c`, mass `M ≥ −log(1−c)/τ`. This needs NO OpenAI↔PACLAND transport —
   it certifies the gap directly on the reconstructed transfer. My `suN_transport`/`map_mul'` is a
   *secondary* identification, not the critical path.
2. **The replica swap obligation (`hpreserve`/`hpinv`) is bypassable** (their Round 20): expand the
   marked product over FIXED subsets `S` (no configuration-dependent swap), so the swap is on a fixed
   coordinate subset (product-Haar invariant by `Measure.pi_reindex`) — the state-dependent `hpinv`
   disappears.
3. **The GENUINE remaining mathematical estimate** (their Round 21–22): the actual blocked Wilson
   potential decomposition with weighted row sum
   `sup_v Σ_{e ∋ v} (|e|−1) p_e exp(M·diam_time e) < 1`, `p_e = 1−exp(−2 osc V_e)`. This is the
   interacting-measure input neither side has verified; it is the real open obligation, not the
   transport and not a new gap.

## Corrected priority (my session)

1. **Direct return Gram certificate** (`B−cA ≥ 0` on dense prepared states) — the clean same-theory
   gap attachment; no transport needed.
2. **The blocked Wilson estimate** (`weighted row sum < 1`) — the genuine residual; search the OpenAI
   corpus's `YM/AnalyticBridge`/`RG12`/`STATIONARY` and PACLAND's `RgFlow`/`AnimalsBound` for it.
3. My `suN_mulEquiv`/`map_mul'` transport is **deprioritized** (a secondary identification; the direct
   certificate avoids it).

The mathematics is now fully triangulated across two sessions. The single genuine open estimate is the
blocked Wilson weighted-row-sum bound; the transport and the swap are not the blockers.

## Round 3 — the genuine residual is pinned to equations (54), (66), (67) + the collective estimate

Read `INTERACTING-ESTIMATE.md` at `a46922f4e12c5f1dd30d227b6fdb65dee105d6a4` (the Round-55 selected
source). It is a complete paper-level derivation of the interacting estimate, equations (27)–(67), with
the source-pinned OpenAI/RG lemmas (obfuscated names: `Repeat/Opera.Guide`, `Song/Embassy.token`,
`AnalyticNext/CONNECTED_ACTIVITY_JETS_E6/*`, `Rain/*`, `Cadre/Tassel.*`, etc.). Key content:

- **Blank-determinant comparison on a common cover** (new paper deduction): trace-log series split at
  `J=floor(ηs/2)`, both tails exponentially small in `s/B`, summable over `i≥h` — eliminates the
  determinant term in (54).
- **Casimir normalization recovered inside the construction**: a faithful representation with
  `D·slope < 1` at any predetermined displacement budget (changes the chosen input; no cross-representation
  continuum claim).
- **The scalar Lean statements** are only `neighbour_predictor`, `cylinder_deficit`, `cylinder_clock`,
  `thermal_input` (the 21-declaration checker covers through (44)).

**The genuine remaining work (explicitly NOT discharged, quoted from the source):**
1. "Camp.artistry supplies no control of the remaining signed short expression in (54). … The log
   determinant, local barony, short projections and short scalar values must still be controlled together."
2. "The remaining estimate concerns the signed difference of these sums on the true histories. The proof
   still needs the collective part of the original transfer return."
3. "A small union alone gives no bound on the difference. … retain the collective obligation of (27)."

So the blocked-Wilson weighted-row-sum bound (the "missing interacting estimate") decomposes into two
paper-level residuals: the **signed short cluster difference** (equations 54, 66, 67) and the **collective
observable comparison** ((27)'s collective part). These are the two things to prove — NOT the transport,
NOT the swap, NOT a new gap. The transport `suN_mulEquiv` (my O1) and the replica `hpreserve`/`hpinv` are
both now confirmed off the critical path.

## Round 4 — exact quantified propositions for the two residuals (the §7 gate-closers)

### Residual A — the signed short cluster difference (eqs 54, 66, 67)

**Exact proposition to close it** (with `p`, `q` the two periods, `i ≥ h` the blocked level, `d_i` the
blocking ratio, `leaflet`/`fringe`/`activity` the flat-cluster labels):

```
∃ C, ∀ ε, ∃ h₀, ∀ h ≥ h₀:
  | Σ_{leaflets L at level ≥ h} ( clusterValue_p(L) − clusterValue_q(L) ) | ≤ ε
  where clusterValue is the flat_cluster value (single differentiated position, flat two-jet, short
  cutoff 2 log d_i), the sum over the finite inner grouped cluster tuples (66), joint cutoff (67).
```

The source lemmas (already pinned in INTERACTING-ESTIMATE.md) that supply most of this: `flat_cluster`,
`Cadre/Tassel.collective`, `Armada.applies`, `Octet.postage`, `Mark.Alliance.furrow`, `Song.reconnects`,
`Jets.flat_critical`. The OPEN step is the *signed difference across the two periods' histories* — "a
small union alone gives no bound on the difference; check the dependence in leaflet, fringe and the
incoming activity labels."

### Residual B — the collective observable comparison ((27)'s collective part)

**Exact proposition to close it** (with `Q_j` the conditional-expectation projections of the parallel
six-colour refresh, `F_n = Σ_{j=1}^n f(X_j)` the centered time sums, `x = eigenvalue < 1`):

```
∃ Γ : ℝ⁺ → ℝ⁺, Γ(a) > 0, such that uniformly in n and spatial volume:
  Σ_j ‖(I − Q_j) F_n‖² ≥ Γ(a) ‖F_n‖²
⟹  γ (1+x)/(1−x) ≤ h_c (1−x²)/(1+x²)  ⟹  x ≤ 1 − aM  ⟹  mass ≥ M
```

The scalar Lean statements `neighbour_predictor`, `cylinder_deficit`, `cylinder_clock`, `thermal_input`
are the finite pieces; the OPEN step is the *uniform frame bound* `Σ_j ‖(I−Q_j)F_n‖² ≥ Γ(a)‖F_n‖²` on
the actual interacting conditional expectations (not the one-link marginal).

Both residuals are paper-level; neither is claimed proved. They are the two things to work next.

## Round 5 — the finite scalar machinery is 0-sorry at a46922f4 (43 theorems)

`a46922f4:pacland-proof/PaclandProof/QM/WilsonEstimate.lean` (namespace `QM.WilsonReturns`) has 43
theorem/lemma declarations with **0 `sorry`/`admit`/`axiom`** in source, checked by
`CheckWilsonEstimate.lean` (`#print axioms` for each). This is the finite machinery behind the
21-declaration checker through (44): `fold_double`, `coeff_second`, `response_second`, `middle_power`,
`wide_scalar`, `choose_window`, `response_inverse_square` (periodic); `row_chord`/`row_overlap`/
`cancel_spatial`/`coupled_form` (local comparison); `block_slope`/`block_clock`/`band_wide`/
`ordered_band_heat`/`ordered_band_quadratic` (cylinder); `vacuum_step`/`vacuum_truncate` (vacuum);
`descent_same_coupling`/`flat_kernel_error`/`reset_summation`/`weighted_reset_tail` (coupling);
`cover_row_product`/`cover_diagonal`/`cover_rate`/`flat_reset_balance`/`early_flat_tail` (cover);
`flat_cluster`/`cluster_price`/`neighbour_predictor`/`cylinder_deficit`/`cylinder_clock`/`thermal_input`
(the two residuals' finite pieces).

So the FINITE pieces of residuals A and B are **already 0-sorry**. The remaining work is purely the
ANALYTIC step in each: (A) the signed difference of cluster values ACROSS the two periods' histories,
and (B) the uniform frame bound `Σ_j ‖(I−Q_j)F_n‖² ≥ Γ(a)‖F_n‖²` on the ACTUAL interacting conditional
expectations. Neither is a missing finite scalar lemma.

**Branch reconciliation needed:** `WilsonEstimate.lean` (43 theorems) lives on the `a46922f4` commit,
not in this worktree; it must be merged with the transport (`suN_transport`, this branch) + certificate
+ gap (PACLAND main) + existence (OpenAI) into the single integration.

## Round 6 — branch reconciliation feasibility (same Lean 4.35.0, module-based)

`a46922f4` is Lean `v4.35.0` (same as this worktree). The 43-theorem `WilsonEstimate.lean` uses the
new module syntax (`module`, `public import`, `@[expose]`) and imports the sibling chain
`PaclandProof.QM.WilsonReturns` (which imports `PaclandProof.QM.WordDecay`). So the branch
reconciliation to bring the finite machinery into the integration is: checkout/cherry-pick
`WordDecay.lean` → `WilsonReturns.lean` → `WilsonEstimate.lean` (the module chain) into this branch,
then register in `PaclandProof.lean`. Same Lean version, so no port; only the module-system wiring and
possible conflicts with the existing old-style imports.

The `map_mul'` subagent (the transport refinement) was interrupted — it was still stuck on the same
kernel `isDefEq` divergence, which is now confirmed off the critical path.

## Round 7 — branch reconciliation is BLOCKED on the module-system syntax

Cherry-picked the 4-file chain (`PhaseGap` ← `WordDecay` ← `WilsonReturns` ← `WilsonEstimate`) from
`a46922f4` into this worktree and tried to build. **The `module`/`public import`/`@[expose] public
section` syntax hangs `lake env lean` / `lake build`** (process sits at ~0.1% CPU, no error, no output) —
the stable `v4.35.0` toolchain here does not build the module-system syntax (the `a46922f4` toolchain
says `v4.35.0` but must be a nightly with the module system). Reverted the files; tree is clean.

**So the branch reconciliation is not a clean cherry-pick.** To assemble the finite 43-theorem machinery
into the integration, one must EITHER (a) use the nightly 4.35.0/4.36 module-system toolchain that
`a46922f4` was built with, OR (b) mechanically port the four `module`-based files to the plain `import`
syntax (strip `module`, `public import`→`import`, `@[expose] public section`→`section`). Option (b) is
the low-risk path and is a small mechanical edit, not new mathematics.

## Round 8 — the mechanical `import` port does NOT fix the hang (deeper tooling incompatibility)

Ported the 4-file chain by stripping `module`, `public import`→`import`, `@[expose] public section`→`section`,
`@[expose]`→``. The ported `PhaseGap.lean` (base, with CStarAlgebra imports) STILL hangs `lake env lean`
(0.5% CPU, no error, no output). So the incompatibility is NOT the module-system keywords alone — the
`a46922f4` files use something else (a nightly-only elaboration feature) that the stable `v4.35.0` here
does not build. Reverted the port; tree clean.

**Conclusion:** the branch reconciliation genuinely requires the nightly `4.35.0`/`4.36` toolchain that
`a46922f4` was built with (option a), not a mechanical `import`-syntax port (option b). The finite
43-theorem machinery stays on `ym-selected-wilson-49dbaf96` until the nightly toolchain is available.

## Round — the `map_mul'` kernel hang is a TACTIC choice, not mathematics

Diagnosed: `rfl`/`simp` on `MulEquiv.map_mul'` between `↥(Subgroup of unitaryGroup)` and
`↥(specialUnitaryGroup)` DIVERGE (`isDefEq` loop on the nested Subgroup/Submonoid Mul instances). The
fix is `map_mul' := by intro x y; ext; simpa` — `ext` reduces to the underlying matrix equality and
`simpa` closes it, avoiding the `isDefEq` loop. Remaining errors are ordinary: `Matrix.det_inv` wrong
name; `rw [Matrix.specialUnitaryGroup]` must be `unfold` (it's a `def`); `toFun`/`invFun` need the
double `.val` (`u.val.val`). Subagent `ee3d3326` completing the 0-sorry `suN_mulEquiv`.

This is the first step of the ATTACHMENT (obstruction #8): the transport that identifies PACLAND's
`specialUnitaryGroup` with the OpenAI `Gauge.El`. Next after it: the Haar-uniqueness measure
identification `(suNHaar).map suN_mulEquiv = probHaar`, then the form comparison, then the full W0–W6
(Lorentz boost / spacelike commutator / vacuum uniqueness).
