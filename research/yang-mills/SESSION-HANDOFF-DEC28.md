> **Historical record.** Resume from [START-HERE.md](START-HERE.md) for the current proof target, verified results and next task. The priorities and completion labels below describe the earlier session.

# YM Millennium — session handoff (sun-replica → relative-replica)

**From:** session `ym-sun-replica-work`, goal `goal-32a94b89`.
**For:** the other session (`research/ym-relative-replica-dec28`) and any future session.

## Where the work is

- Repo: `robmitchellengineering-hub/pacland`
- Branch: `research/ym-sun-replica-dec27` (pushed; latest `6810813b`)
- Worktree: `/Users/mac/Documents/DeepSeek/ym-sun-replica-work`
- Authoritative ledger: `research/yang-mills/COMPLETION-STATUS-DEC28.md` (in that branch)
- New Lean file: `pacland-proof/PaclandProof/QM/ClusterDecay.lean`

## What has been done (all committed, pushed)

1. **Full reconciliation** of both sessions' towers into one ledger (`COMPLETION-STATUS-DEC28.md`).
2. **Three `0 sorry` lemmas** in `ClusterDecay.lean` — the abstract half of the residual:
   - `QM.geometric_tail_sum` (`2f5cc0a5`): `Σ' C·r^(d+1+n) = C·r^(d+1)·(1−r)⁻¹`.
   - `QM.animal_cluster_decay` (`0ab8e326`): animal bound `|count n| ≤ Dⁿ` + cluster weight `|w n| ≤ C·qⁿ`, `D·q < 1` ⟹ `|Σ' count(d+1+n)·w(d+1+n)| ≤ C·(Dq)^(d+1)/(1−Dq)` — the polymer-expansion → exponential-decay step.
   - `QM.linear_le_exp_two` (`6810813b`): `2n ≤ 2ⁿ` for `n ≥ 1` — the absorption that folds the animal bound's `2n` factor into a clean `Dⁿ`.

## What the residual actually is (the single unproved estimate)

`cluster_expansion_spectral_gap`: prove the coupled Wilson transfer's spectral gap
`λ₁ = e^(−mβ)`, **derived** from the cluster expansion, not assumed via the exp/log tautology
(`transfer_eigenvalue_exp_neg_gap` in `SpectralIdentification.lean`).

Decomposition (all inputs `0 sorry` except the composition):
1. `su2_cluster_weight_small_field` (RgFlow.lean:286): `|∏(e^(−β(1−cosθᵢ))−1)| ≤ (e^(−cβ))^|Γ|` — cluster-weight bound.
2. `connected_clusters_count_bound` (AnimalsBound.lean:526): `#{S connected, |S|=n} ≤ |V|·(2n)·(Δ+1)^(2(n−1))` — animal bound.
3. `connected_npoint_converges` (ConnectedNPoint.lean:39): convergence `|e^(−cβ)|·(Δ+1)² < 1`.
4. `size_n_cluster_weight_summable` (THooftRenormalizability.lean:185): size-class summability — already proved.

Remaining (unproved, substantial):
- **(a) size-class assembly**: absorb the animal bound into `count n ≤ C·Dⁿ` (via `linear_le_exp_two`
  + `pow_mul`/`pow_add`), then compose with `animal_cluster_decay`. In-flight lemma:
  `animal_bound_absorbed` (`V·(2n)·(Δ+1)^(2(n−1)) ≤ V·(Δ+1)^(−2)·(2(Δ+1)²)^n`).
- **(b) polymer-expansion identity**: two-point function = `Σ_{S connected, S∋x,y} w_S`.
- **(c) normalized partition control**: the actual interacting Wilson measure's normalization.

## The tactic gotchas already solved (save the other session the pain)

- `abs_mul a b : |a·b| = |a|·|b|` is an **equality**; a `calc ≤` step needs `(abs_mul _ _).le`.
- `tsum_le_tsum` is the **method** `Summable.tsum_le_tsum (h_le) (h_summable)`, not a standalone lemma.
- `Summable.of_nonneg_of_le` signature: `(hg : ∀ b, 0 ≤ g b) (hgf : ∀ b, g b ≤ f b) (hf : Summable f)`.
- `mul_le_mul` = `mul_le_mul_of_nonneg' : a ≤ b → c ≤ d → 0 ≤ c → 0 ≤ b → a·c ≤ b·d`.
- `norm_tsum_le_tsum_norm` needs the **norm** `‖·‖`, convert from `abs` via `Real.norm_eq_abs`.
- `nlinarith` on `↑(n+1)` needs `push_cast` first (nat cast).

## The honest status

The Clay mass-gap **value** is proved; the abstract decay half is now `0 sorry`; the concrete
instantiation (a+b+c) is the genuinely remaining, substantial weak-coupling cluster-expansion
formalization. The paper (`docs/YM-MASS-GAP-PAPER.md`) must NOT be touched until the chain compiles `0 sorry`.
