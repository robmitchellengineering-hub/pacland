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
