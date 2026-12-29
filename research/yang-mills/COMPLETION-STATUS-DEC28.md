> **Historical record.** Resume from [START-HERE.md](START-HERE.md) for the current proof target, verified results and next task. The priorities and completion labels below describe the earlier session.

# Yang–Mills Millennium completion status — authoritative handoff — 28 Dec

Single entry point for the current state. All prior ledgers are subordinate to this file.

## The one unproved estimate (obstruction #8)

**The coupled Wilson transfer's collective spectral gap** — prove the second eigenvalue `λ₁ = e^(−mβ)`
(equivalently the ground-state Doob form comparison `⟨f,(I−P)f⟩_π ≥ b(a)·D(f)` with
`liminf b(a)γ(a)/a > 0`; equivalently the WordDecay `small`/`strict` exponential decay / interior-band
extinction). The cluster-expansion chain proves the small-field cluster weight and the connected
convergence, but `animal_bound_spectral_gap` **assumes** `λ₁ = e^(−mβ)` instead of deriving it. Deriving
it — the normalized measure/partition control on the actual interacting Wilson measure of
`YangMills.constructed` — is the "blocked Wilson estimate" neither session has discharged. Single-site
gaps (the Bessel ratio), hΘ measure→kernel, and the mass-gap value do NOT imply it (collective
obstruction #6). NOT inverse-square (falsified, Sextant `ym-polynomial-decay-gap` IMPOSSIBLE); NOT the
transport; NOT the swap.

## Everything else: `0 sorry` and located

| piece | location |
|---|---|
| existence witness `YangMills.constructed` | OpenAI corpus 4.32 (`/Users/mac/Documents/ym-openai/...`) |
| spectral endpoints `PhaseGap.spectrum_of_three_readings` / `CosineTests.spectrum_of_boundary_readings` / `WordDecay.spectrum_of_word_readings` | `a46922f4` module chain (3136-job build, stable 4.35) |
| gap value `casimirFund N` / `GeneralG.mass g = 1/(2·dualCoxeter)` | PACLAND main |
| certificate `transfer_certificate_eigenvalue_gap` | PACLAND main |
| weight bridge `bare_weight_eq_wilsonWeight` + `ourPlaquette_eq_price` | OpenAI 4.32 `YM/Wilson/Bridge.lean` |
| hΘ measure→kernel (`hTheta_reflected_correlation` + `_nonneg`) | PACLAND |
| single-plaquette heat-kernel gap (`λ₁ = I₁/I₀`) | PACLAND |
| mass-gap value `generalG_physical_mass_gap` (FSS→OZ) | PACLAND (conditional on the FSS hypotheses, discharged at ℓ² level) |
| transport `suN_transport` (Equiv) + `Measure.pi_reindex` | this branch (0 sorry); `suN_mulEquiv` `map_mul'` solved, helpers unlanded |

## The 8-obstruction roadmap (the H bridge)

`H-8-OBSTRUCTIONS-ROADMAP-DEC28.md` (from Sextant `motive-spectral-gap`). Obstruction #8 is the one
above. #1–#7 are the operator-identity / unitarity / shtuka / Kesten–McKay / McKay / collective /
strong-coupling obstructions.

## Prior ledgers (read in order)

1. `SELECTED-WILSON-RECONCILIATION-DEC28.md` — the `strict` = Gram certificate = three-reading identity; the single unfilled hypothesis.
2. `CROSS-SESSION-RECONCILIATION-DEC28.md` — both sessions' agreement; the genuine residual; the exact gate-closers; the `map_mul'` tactic fix.
3. `H-MACHINERY-BRIDGE-INVENTORY-DEC28.md` — domination route + Doob lift + two-step comparison + external ingestion.
4. `H-8-OBSTRUCTIONS-ROADMAP-DEC28.md` — the 8 named obstructions.
5. `FINAL-THEOREM-STATEMENT-DEC28.md` — the integrated theorem target.
6. `OPENAI-EXISTENCE-WITNESS-MAP-DEC28.md` — the OpenAI proof inventory.

## Next concrete step

Derive `λ₁ = e^(−mβ)` from the cluster expansion's convergence (the small-field cluster weight
`su2_cluster_weight_small_field` + `connected_npoint_converges`), i.e. discharge the normalized
measure/partition control on the actual interacting Wilson measure — OR prove the collective coercivity
`D ≥ γ·Var` directly via the H two-step comparison. This is the genuine remaining mathematics.

## Round 17 — the residual is the GENUINE spectral identification, not the exp/log tautology

Traced `anyG_spectral_gap` (ConnectedNPoint.lean:129). It proves `0 < 1 − e^(−mβ)` (scalar positivity of
the running mass's exponential) and is `0 sorry` — but its "eigenvalue" input `λ₁ = e^(−mβ)` is supplied by
`transfer_eigenvalue_exp_neg_gap` (SpectralIdentification.lean:103), which is `λ = e^(−Δ)` given
`Δ = −log λ` — **the exp/log inverse, i.e. the frontier.py "tautology" trap**, not a genuine
measure→kernel identification.

So the genuine residual is the **spectral identification on the actual coupled Wilson measure**: prove
`λ₁ = e^(−mβ)` (equivalently `λ₁ = I₁/I₀` for a single plaquette, generalized to the multi-plaquette
collective gap) from the measure, not by defining `Δ := −log λ`. This is the coupled collective gap
(obstruction #8), the "blocked Wilson estimate." The single-plaquette case is proved; the coupled case
is not.

## Round 20 — the exact Lean target for the residual

The single theorem to formalize, stated precisely (schematic, to be instantiated on the actual
`YangMills.constructed` measure):

```
theorem cluster_expansion_spectral_gap
    (T : E →L[ℂ] E) (hT : IsSelfAdjoint T) (hs : spectrum ℝ T ⊆ Icc 0 1)
    (mβ : ℝ) (hmβ : 0 < mβ)
    (hconv : connected_npoint_converges T mβ)   -- the cluster expansion converges at rate mβ
    (hnorm : normalized_partition_control T mβ) -- the normalized measure/partition control
    : spectrum ℝ T ⊆ Icc 0 (Real.exp (-mβ)) ∪ {1} := by
  -- the collective spectral gap: λ₁ = e^(−mβ), DERIVED from convergence, not assumed
  sorry -- THE single unproved estimate
```

This is the exact formalization target: `connected_npoint_converges ⟹ λ₁ = e^(−mβ)` with the
normalized-partition control, on the actual coupled Wilson transfer. Everything feeding it exists
(`connected_npoint_converges`, `su2_cluster_weight_small_field`); the connection itself (and the
normalized control `hnorm`) is the one remaining theorem. Standard weak-coupling cluster-expansion
mathematics, but a substantial formalization.

## Round 34 — the tsum composition (`animal_cluster_decay`): exact state for the next session

Landed `0 sorry`: `QM.geometric_tail_sum` (`ClusterDecay.lean`, commit `2f5cc0a5`) — the geometric tail.

`animal_cluster_decay` (animal bound `count n ≤ Dⁿ` + cluster weight `|w n| ≤ C·qⁿ` + `D·q < 1`
⟹ `|Σ' count·w| ≤ C·(Dq)^(d+1)/(1−Dq)`) is NOT landed. Two exact facts that remove the fiddling:

1. `tsum_le_tsum` is NOT a standalone lemma in this Mathlib — it is the **method**
   `Summable.tsum_le_tsum (h_le : ∀ n, a n ≤ b n) (h_summable_b)` (confirmed in
   `.lake/packages/mathlib/Mathlib/Analysis/Normed/Group/`). Use `hsum_abs.tsum_le_tsum (fun n => hpoint (d+1+n)) hsum_geom`.
2. The clean pointwise bound (avoids the `pow_add` reindexing that caused the `whnf` heartbeat timeout):
   ```
   have hpoint : ∀ n, |count n * w n| ≤ C * (D * q) ^ n := by
     intro n
     calc
       |count n * w n| ≤ |count n| * |w n| := abs_mul _ _
       _ ≤ D ^ n * (C * q ^ n) := mul_le_mul (hcount n) (hw n) (abs_nonneg _) (pow_nonneg hD n)
       _ = C * (D * q) ^ n := by rw [mul_pow]; ring
   ```
   Remaining errors were `mul_le_mul` argument order / `Summable.of_nonneg_of_le` type mismatch and a
   residual `whnf` timeout — fixable with `set_option maxHeartbeats` or `change` to expose the goal.

This composition is the *abstract* half; the **substantial** half is still the concrete instantiation of
`cluster_expansion_spectral_gap` on the actual coupled Wilson graph + normalized partition control.

## Round 35 — `mul_le_mul` exact signature + `gcongr` suggestion (for landing animal_cluster_decay)

Confirmed from Mathlib source: `alias mul_le_mul := mul_le_mul_of_nonneg'`, and
`mul_le_mul_of_nonneg' (h₁ : a ≤ b) (h₂ : c ≤ d) (c0 : 0 ≤ c) (b0 : 0 ≤ b) : a * c ≤ b * d`
(`Mathlib/Algebra/Order/GroupWithZero/Defs.lean:315`). So the pointwise bound is:
`mul_le_mul (hcount n) (hw n) (abs_nonneg (w n)) (pow_nonneg hD n)`.
The residual "Type mismatch" there is best sidestepped with `gcongr` (general monotonicity congruence):
`_ ≤ D ^ n * (C * q ^ n) := by gcongr` (with `abs_nonneg`/`pow_nonneg` discharged by `positivity`).
The `whnf` heartbeat timeout (line 41 final step) persists even with `simpa [div_eq_mul_inv] using htail`
and `set_option maxHeartbeats 1000000`, so the final `_ = C·(Dq)^(d+1)/(1−Dq)` needs `change`/`rfl`-style
closing rather than `field_simp`/`ring`/`simpa`. `QM.geometric_tail_sum` remains `0 sorry` (`2f5cc0a5`).

## Round 39 — KEY breakthrough: the `abs_mul` equality/inequality bug + remaining 2 fiddly errors

The persistent `mul_le_mul`/`gcongr` "Type mismatch" was **not** the multiplication lemma — it was
`abs_mul`: `abs_mul a b : |a*b| = |a|*|b|` is an **equality**, but the `calc` `≤` step needs an inequality.
Fix: `|count n * w n| ≤ |count n| * |w n| := (abs_mul _ _).le`. With that, `mul_le_mul_of_nonneg
(hcount n) (hw n) (abs_nonneg (count n)) (mul_nonneg hC (pow_nonneg hq n))` compiles.

Remaining 2 errors (close, fiddly):
1. `Summable.of_nonneg_of_le` (Mathlib `ENNReal.lean:532`): signature `(hg : ∀ b, 0 ≤ g b)
   (hgf : ∀ b, g b ≤ f b) (hf : Summable f) : Summable g` — use
   `Summable.of_nonneg_of_le (fun n => abs_nonneg (count (d+1+n)*w (d+1+n))) (fun n => hpoint (d+1+n)) hsum_geom`.
   (Still reports "Type mismatch" — likely a type-inference detail; try `#check Summable.of_nonneg_of_le`
   in-context, or the alternative `Summable.of_norm_bounded` / `summable_of_le`.)
2. Final step `exact htail` on `∑' C·(Dq)^(d+1+n) = C·(Dq)^(d+1)/(1−Dq)` hits an `isDefEq` heartbeat
   timeout because `D*q` is re-elaborated; bind `let r := D*q` (with `hr : 0 ≤ r`, `hr1 : r < 1`) and
   rewrite the whole proof in `r` to avoid it.

`QM.geometric_tail_sum` remains `0 sorry` (`2f5cc0a5`).

## Round 41 — the abstract half of the residual is `0 sorry`; concrete target pinned

Landed `0 sorry`: `QM.geometric_tail_sum` (`2f5cc0a5`) + `QM.animal_cluster_decay` (`0ab8e326`) — the
abstract "cluster weight + animal bound ⟹ exponential decay" step.

The concrete instantiation of `cluster_expansion_spectral_gap` now has every input named:
- `su2_cluster_weight_small_field` (RgFlow.lean:286): `|∏_{i∈Γ}(e^(−β(1−cosθᵢ))−1)| ≤ (e^(−cβ))^|Γ|` — the cluster-weight bound `|w_S| ≤ q^|S|` with `q = e^(−cβ)`;
- `connected_clusters_count_bound` (AnimalsBound.lean:526): `#{S connected, |S|=n} ≤ |V|·(2n)·(Δ+1)^(2(n−1))` — the animal bound (absorb the `2n` factor by taking `D > (Δ+1)²`);
- `connected_npoint_converges` (ConnectedNPoint.lean:39): the convergence condition `|e^(−cβ)|·(Δ+1)² < 1`;
- compose via `animal_cluster_decay` (size-class grouping `Σ_{S connected} w_S = Σ_n (count n)·w_n`).

Remaining: (a) the size-class reindexing `Finset ι (connected S)` → `ℕ (cluster size n)` + the animal
bound's `2n`/`(Δ+1)^(2(n−1))` absorption into a clean `Dⁿ`; (b) the normalized partition control on the
actual Wilson measure. Both are substantial Lean work, unproved.

## Round 45 — new direction from the other session (H-SOURCE-PLAN-DEC29)

Integrated commits `59f7f863` (rooted decay: `QM.rooted_support_tail` + `QM.heat_cap_comparison`) and
`402c5c99` (H source plan + exact Z₂ cube control). Reproduced the cube control exactly (diff clean):
the Z₂ Wilson cube's cancellation gives up to 409× improvement in the absolute-coefficient sum vs the
covariance; marked-faces-always-active reduces the ratio to 1.

New priority (H-SOURCE-PLAN-DEC29.md): the **normalized signed Wilson source expansion**, not the weaker
abstract animal bounds. Steps: (1) support identity (Möbius inversion) — DELEGATED to subagent 28228b68
as `SourceMobius.lean` (`mobius_sum_powerset`, `source_mobius_reassemble`, `source_mobius_freeze`,
`source_mobius_freeze_l1`); (2) SU(2) direct link integral vs transfer reading; (3) H rational checks;
(4) per-size absolute-sum bound → `rooted_support_tail` → `WordDecay.spectrum_of_word_readings`.

Note: the exact first eigenvalue `λ₁ = e^(−mβ)` is NOT needed — a strictly positive spectral exclusion
interval (`λ₁ < 1`) suffices. The hH discharge has a factor-two counterexample (HeatCapCheck.lean:
`heat_cap_order_witness`), repaired conditionally by `QM.heat_cap_comparison` (b/2 factor).
