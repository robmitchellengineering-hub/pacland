# Start here for the Yang–Mills paper

Read the checkpoint below on every restart and after a context reset. Update it **in place** on the working branch. Keep proof details in the source files and the [paper plan](ONE-HIERARCHY-PAPER-PLAN-DEC29.md). Older handoffs are history. If a newer commit changes the position, check its actual statement and update this checkpoint first.

## Live checkpoint · 29 December 2026

| Item | Current state |
|---|---|
| Goal | For each compact simple group, construct one nontrivial continuum theory and exclude a positive energy interval on that very theory. |
| Working branch | `research/ym-sun-replica-dec27` on the Mac. Last observed upstream base `9d239fb6`. Compare current local changes and origin before resuming. |
| Integration source | `integration/ym-public-witness-dec29`. Public endpoint at `ab31166a`. Keep the working branch's copy of this checkpoint current after integration. |
| Already checked | [PublicGap.lean](openai/PublicGap.lean) supplies the ordered limits and the **conditional** projection theorem. [PublicReading.lean](openai/PublicReading.lean) turns the public reading into the difference of two heat integrals. |
| Active task | **A1 below.** Identify those two integrals with the selected actor's heat returns. Then construct the signed Wilson tests. |
| Still open | The full `SourceTest.identify` and the interacting estimate `SourceTest.small`. External proof replay and group-scope audit remain separate checks. |
| Paper status | Conditional. A paper claiming the full result requires both inputs on one witness for every group in scope and a verified existence argument. |

## First five minutes

From the PACLAND worktree inspect the branch, pending changes and latest evidence. Preserve unfinished work.

```bash
git status --short --branch
git worktree list
git fetch origin research/ym-sun-replica-dec27 integration/ym-public-witness-dec29
git log -6 --oneline -- research/yang-mills pacland-proof/PaclandProof/QM
git log --left-right --cherry-pick --oneline HEAD...origin/integration/ym-public-witness-dec29
git grep -n -E 'reading_eq_heat_sub|bHeat_pair|SourceTest|public_gap' -- research/yang-mills pacland-proof || true
```

Check untracked files from status as well. If this is the first integration, bring in the missing commits from the integration branch in order. Skip equivalent work already present. Use a separate worktree if the current one has an active build or conflicting edits. Subsequent sessions should use the newest verified checkpoint on the working branch.

## A. Identify the measured return

**A1. Do this next.** In a separate extension module using the [native external project](https://github.com/yang-mills-group/YM/tree/319ecd5274241200b27bb5b143a59133fd670ea6/submissions/openai-20261028/submission), follow `Solution.lean` through `YangMills.constructed`. Retain the actual `F, L, Q`, family and extraction. Set `T = hierarchy F Q` and `i = F.α.atPoint`. First prove the following identity for a single arbitrary word and lag, in the project's actual types.

```text
heatReturn T w n =
  Re ⟪x, YM.EveryPhase.bHeat (L.J i) n x⟫
```

Here n is coerced to nonnegative real time. Transport the word vector x to the actor at i using `L.baseR`. Start with `#check` on `YangMills.vector_eq` and `YM.EveryPhase.bHeat_pair`. Inspect `HierarchyBridge.lean` for the definition of T and `PublicView.lean` for the diagonal measure. Use `L.links i` and `L.cores i` from `YM/EveryPhase/Pack.lean` as inputs to `bHeat_pair` in `YM/EveryPhase/Projection.lean`. Specialize at n and n+1, then use `reading_eq_heat_sub`. Prove this in the native project by adapting only the small public extension if needed. Keep the pinned external sources unchanged.

**Done when** the word, measure, time unit and actor agree in a checked statement or a complete auditable derivation. If Lean fails, save the exact expected and actual types plus the minimal failing command. A source citation alone leaves the formal step open.

**A2. Construct the measurements.** Approximate the selected state by positive-time preparations. Use the selector on the entire reflected pair and turn the lag difference into finite lists of separated Wilson tests. See [the source guide for pages 13–17](https://github.com/robmitchellengineering-hub/pacland/blob/a46922f4e12c5f1dd30d227b6fdb65dee105d6a4/docs/INTEGRATED-PAPER-SOURCES.md). Check the vacuum word, a nonzero centered insertion and a mixed word with its adjoint. The public Wilson limit gives an average over phases. Prove why the outer preparation limit recovers the selected one.

**Done when** there is an explicit `samples w n j` prescription and a proof of `SourceTest.identify` for the whole required family. Keep the sample formula independent of the unknown target reading. Passing three controls is useful evidence only.

## B. Prove the estimate for those same measurements

Use [the H source plan](H-SOURCE-PLAN-DEC29.md). Keep useful work on cancellation going while A is open. Bind any result to A2's exact normalization and sources before counting it toward the theorem.

1. Compare independent direct and transfer readings. Retain the partition functions, signed terms, time units and boundary conditions. Run the [Haar control](check_su2_haar_clock.py) once if its output is missing. The isolated SU(2) fundamental Wilson convolution at b=1 gives 0.4331274. The flat-circle ratio 0.6977747 is a negative control here.
2. Use H to locate the first disagreeing word or support. Check spectator cancellation, group signed endpoint contributions before taking absolute values and test a larger volume or separation. Save a failing example. A finite reconstruction cannot certify a continuum bound.
3. Prove `SourceTest.small` for one M>0 fixed per construction. For each word and δ>0 choose n **before** cutoffs. The signed measurement must be ≤ δ exp(−Mn) for arbitrarily late j, then arbitrarily late L, then arbitrarily fine k. When taking limits the order is mesh k, volume L, preparation j. Account for large fields, periodic wraparound, source costs and physical time.

**Done when** a proof supplies this bound or a rigorously equivalent sufficient estimate. A fitted exponential, a single-plaquette gap, polynomial decay and a positive gap at each cutoff all leave this step open.

## C. Assemble and write

Apply `YangMills.Pacland.assemble` to the same family, extraction and hierarchy. Verify the existence input separately in its native environment. Check group coverage, nontriviality, the physical spectral projection and all surviving hypotheses. Follow the six sections in the [paper plan](ONE-HIERARCHY-PAPER-PLAN-DEC29.md). Draft the conditional parts now. Keep the unconditional conclusion pending until every premise has a proof.

## Replay and recovery

The Mac source location previously supplied is `/Users/mac/Documents/ym-openai/submissions/openai-20261028/submission`. From the PACLAND root with its Lean 4.35 mathlib build available, run

```bash
submission=/Users/mac/Documents/ym-openai/submissions/openai-20261028/submission
(cd pacland-proof && bash ../research/yang-mills/openai/replay_public_gap.sh "$submission")
python3 research/yang-mills/check_su2_haar_clock.py
```

The replay checks the public definitions and seven PACLAND declarations. The full upstream construction uses Lean 4.32 and has a separate verifier. Do not rerun the whole tower to debug a local type mismatch.

**After each result, failed approach or imminent reset**, replace the checkpoint above with the current branch, last verified code commit, exact result, command and outcome, first missing statement, and next concrete action. Record local changes and running build logs if unfinished. Commit and push the checkpoint with the work, then verify the remote head. Keep Sextant's claim scope consistent with the evidence.

**If stuck**, preserve the smallest failing example and identify which of A1, A2 or B it blocks. Change the premise or method being tested before repeating a failed attempt. Reopen an older route only with a named theorem that supplies a missing input here or a verified reason to change the plan. A new session starts from this file.
