# Start here for the Yang–Mills paper

Read the checkpoint below on every restart and after a context reset. Update it **in place** on the working branch. Keep proof details in the source files and the [paper plan](ONE-HIERARCHY-PAPER-PLAN-DEC29.md). Older handoffs are history. If a newer commit changes the position, check its actual statement and update this checkpoint first.

## Two-session agreement · Round 1

Robert relays short messages. Use [PR #811](https://github.com/robmitchellengineering-hub/pacland/pull/811) for assignments and replies. Use pushed commits for code and reproducible evidence. On a reset, read the latest assignment and matching reply, then check the actual local worktree. An old summary can predate an unpushed fix.

- **Math session** owns the argument, exact statements, source comparison, proof drafts and decisions about new mathematical assumptions on `integration/ym-public-witness-dec29`. It reviews the first failure and supplies the next patch.
- **Mac session** owns native Lean 4.32 builds, local inspection, small type and tactic repairs, and evidence on `research/ym-sun-replica-dec27`. Preserve local work. Keep theorem statements and upstream sources fixed. Send mathematical obstructions back before changing the plan. If you already proved a result, show the declaration and axiom report and skip duplicate work.
- **One round at a time.** Check which revision each reply tested. Record the assignment SHA, the Mac branch and pushed SHA, Lean version, last passing stage, first error with context or axiom reports, exact edits, and the next question. Post the reply on #811 and give Robert the link or SHA. Never commit generated objects, giant logs or private environment data.

### Mac task now

From the PACLAND worktree, test the assignment in a fresh disposable copy of the extension files. This leaves pending edits and branch history untouched. If the assignment names a SHA, use that revision after fetching. In a Bash shell run

```bash
set -eo pipefail
git status --short --branch
git fetch origin integration/ym-public-witness-dec29
rev=$(git rev-parse FETCH_HEAD)
echo "Assignment $rev"
testdir=$(mktemp -d)
git archive "$rev" research/yang-mills/openai | tar -x -C "$testdir"
submission=/Users/mac/Documents/ym-openai/submissions/openai-20261028/submission
echo "Log directory $testdir"
bash "$testdir/research/yang-mills/openai/run_a1.sh" "$submission" all 2>&1 | tee "$testdir/round1.log"
```

The [runner](openai/run_a1.sh) checks key hashes, builds the required Lake modules, and tests the raw native identity first. It then runs the public adapter, followed by the selector and phase specialization. It stops on the first failure. If dependencies are already building, reuse that build before starting another. A missing dependency is a build report. A failed elaboration needs the first goal and expected and actual types. For fixes in the disposable copy, diff against the tested revision and save the patch on the working branch before cleanup. Integrate verified modules without overwriting newer work. Confirm the branch head after pushing.

```text
ROUND 1 | tested <assignment SHA> | Mac <branch>@<pushed SHA> | Lean <version>
PASS through <stage> | first failure <file:line or none>
<axiom output or first complete diagnostic, including expected and actual terms>
<patch or evidence path> | <one question for the math session>
```

## Live checkpoint · 29 December 2026

| Item | Current state |
|---|---|
| Goal | For each compact simple group, construct one nontrivial continuum theory and exclude a positive energy interval on that very theory. |
| Working branch | `research/ym-sun-replica-dec27` on the Mac. Last observed upstream base `9d239fb6`. Compare current local changes and origin before resuming. |
| Integration source | `integration/ym-public-witness-dec29`. Public endpoint at `ab31166a`, reading at `61aa890d`. Keep the working branch's copy of this checkpoint current after integration. |
| Already checked | [PublicGap.lean](openai/PublicGap.lean) supplies the ordered limits and the **conditional** projection theorem. [PublicReading.lean](openai/PublicReading.lean) turns the public reading into the difference of two heat integrals. |
| Active task | Run the supplied A1 and A2 candidates. [PhaseSelector.lean](openai/PhaseSelector.lean) passed independently on Lean 4.35. Native 4.32 replay pending. |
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

**A1. Proof supplied for native checking.** In [A1Native.lean](openai/A1Native.lean), `L.J i` maps the actor Hilbert space to the chamber Hilbert space. The upstream heat operator is `J.adjoint.comp ((V.flow.E s).comp J)`. The calculation is already in `YM.EveryPhase.bHeat_pair`. Use it at `x = (L.actors i).operators.vector w`, with `L.links i` and `L.cores i`, then take the real part. The key transport is

```lean
congrArg (fun A => actorMoment A w n) L.baseR.symm
```

This changes the actor inside a real-valued function. All dependent vectors stay in their native spaces. `YangMills.vector_eq` identifies the public vector, while the time coordinate and diagonal measure agree by definition. [A1Public.lean](openai/A1Public.lean) subtracts the two lags. Use the same `F,L,Q` from `YangMills.constructed` before `Solution.lean` discards the additional witnesses. The [pinned native project](https://github.com/yang-mills-group/YM/tree/319ecd5274241200b27bb5b143a59133fd670ea6/submissions/openai-20261028/submission) uses Lean 4.32.

**A1 passes** when `hierarchy_pair`, `heat_on_selected` and `reading_on_selected` compile with the stated types and their axiom reports have been reviewed. Preserve the arbitrary word, both lags including zero, actual selected point and physical unit.

**A2.1. Continuum selector.** [A2Phase.lean](openai/A2Phase.lean) is the native candidate. For positive lag use `uniform_heat` on the singleton polynomial `[(1,w)]`. At zero use `word_pair` and total spectral mass. The phase law is a full-support probability measure by `F.phase.phase.decomposition`. Let a be the selected point. Put

$$
t_j(i)=\max(0,1/(j+1)-d(i,a)),\qquad
D_j=\int t_j^2\,d\mu,\qquad
f(i)=R_i(w,n)-R_i(w,n+1).
$$

For continuous f, the normalized integral of the **whole** signed pair against this weight tends to f(a). The denominator is positive at every j. The error is bounded by the oscillation of f on the shrinking ball. See [the generic Lean replay](PHASE-SELECTOR-REPLAY.txt). Using a single common weight preserves the cancellation.

**A2.2. Open mathematical step for the math session.** Construct actual lists xs(j) from the Wilson algebra so that for some e(j) tending to zero,

$$
\left|D_j\,\mathrm{averaged}(T,\mathrm{xs}(j))-\int t_j^2 f\,d\mu\right|\le e(j)D_j.
$$

This sufficient condition feeds `identify_of_relative_error`. Absolute error tending to zero alone can fail after division by a shrinking D. Test whether the slot characters separate points using `YM/Phase/Mixture.lean` (`Spread.algebra`, `Out.onto`, `Out.weak`, `receives`). First approximate the amplitude t by finite star polynomials. Then prove that the products with the reflected, shifted preparation can be realized by separated tests with all coefficients and normalization tracked. A product of ground-compressed operators needs a projection or limiting argument between factors. Character separation alone supplies no such identity. Track any induced costs in B.

**Measurement controls.** Approximate the selected state by positive-time preparations. Use the selector on the entire reflected pair and turn the lag difference into finite lists of separated Wilson tests. See [the source guide for pages 13–17](https://github.com/robmitchellengineering-hub/pacland/blob/a46922f4e12c5f1dd30d227b6fdb65dee105d6a4/docs/INTEGRATED-PAPER-SOURCES.md). Check the vacuum word, a nonzero centered insertion and a mixed word with its adjoint. The public Wilson limit gives an average over phases. Prove why the outer preparation limit recovers the selected one.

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
