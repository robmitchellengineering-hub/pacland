# MANDATORY USER OBJECTIVE — READ FIRST (29 December 2026)
Deliver ONE unconditional, unambiguous integrated proof and paper satisfying the Yang–Mills Millennium problem for EVERY compact simple gauge group G, with existence and positive physical mass gap on the SAME nontrivial continuum theory. This supersedes all exploratory priorities below.

Before new research reconcile latest branches, Tower Index, Proof Map, reverse audit and Sextant registry; inspect exact theorem types and dependencies of ALL existing gap proofs and both OpenAI and native existence routes. Select shortest viable completion route using actual evidence. Use Sextant and H to discharge actual missing hypotheses, not generate unrelated criteria. SU(2) is a control only; SU(N) alone is insufficient. W denotes observable words, not gauge group coverage.

Every round must close a necessary hypothesis, establish a required connection, or eliminate a genuinely incorrect route with evidence. No repeated equivalent spectral criteria, speculative roadmap accumulation, or isolated local calculations without a named dependency on final theorem. Record exact theorem, hypothesis discharged, remaining obligations, verification status and commit. If no obligation closed, say so plainly. Do not claim Lean verification without replay. Preserve other sessions' work; coordinate via PR811 and this checkpoint. Final deliverable is the completed integrated proof, not research notes.

---

# Start here for the Yang–Mills paper

Read the checkpoint below on every restart and after a context reset. Update it **in place** on the working branch. Keep proof details in the source files and the [paper plan](ONE-HIERARCHY-PAPER-PLAN-DEC29.md). Older handoffs are history. If a newer commit changes the position, check its actual statement and update this checkpoint first.

## Two-session agreement · Round 1 running, Round 2 staged

Robert relays short messages. Use [PR #811](https://github.com/robmitchellengineering-hub/pacland/pull/811) for assignments and replies. Use pushed commits for code and reproducible evidence. On a reset, read the latest assignment and matching reply, then check the actual local worktree. An old summary can predate an unpushed fix.

- **Math session** owns the argument, exact statements, source comparison, proof drafts and decisions about new mathematical assumptions on `integration/ym-public-witness-dec29`. It reviews the first failure and supplies the next patch.
- **Mac session** owns native Lean 4.32 builds, local inspection, small type and tactic repairs, and evidence on `research/ym-sun-replica-dec27`. Preserve local work. Keep theorem statements and upstream sources fixed. Send mathematical obstructions back before changing the plan. If you already proved a result, show the declaration and axiom report and skip duplicate work.
- **One round at a time.** Check which revision each reply tested. Record the assignment SHA, the Mac branch and pushed SHA, Lean version, last passing stage, first error with context or axiom reports, exact edits, and the next question. Post the reply on #811 and give Robert the link or SHA. Never commit generated objects, giant logs or private environment data.

### Native verification results · 29 Dec (Rounds 1–2 PASS, Lean 4.32.0, x86_64-apple-darwin24.6.0)

Round 1 (tested `0adf4fc3`) and Round 2 (tested `7074717c`) both passed the full native replay. All declarations carry axioms `[propext, Classical.choice, Quot.sound]` — **zero `sorryAx`**. Working branch `research/ym-sun-replica-dec27` @ `1e32b753` (A2Phase fix `5ea63a5e` rebased onto integration `98af531e`).

- **A1** (`A1Native`/`A1Public`): `actor_pair`, `selected_pair`, `hierarchy_pair`, `heat_on_selected`, `reading_on_selected`.
- **A2.1** (`PhaseSelector`): `selectMean_transfer`, `tent_mass`, `selectMean_limit`.
- **A2.2 reductions** (`A22Target/Bump/Packets/Diagonal/Native`): `identify_of_approx`, `sourceOfApprox`, `relative_of_budgets`, `point_terms`, `separated_points`, `budget_of_profile`, `term_of_limits`, `realize_list`, `samples_of_packets`, `preparation_schedule`, `relative_from_preparations`, `native_identify`, `train_term`, `wordTerm_limit`, `native_samples`.
- **A2Phase** (native, after fix): `phaseReturn_cont`, `selected_limit`, `identify_of_relative_error`.

The only elaboration fix was in `A2Phase.lean` (zero-lag `(tick 0 : ℝ) = 0` coercion, positive-lag `EveryPhase.operator` disambiguation). No statement changed.

### Current Mac task

**A2.2 construction reduces to one step.** `native_samples` shows the sample function `xs` and `SourceTest.identify` follow from `PacketBudget` — the single remaining input: construct `packets w n j : List (Train C.book)` (finite trains = character-product words with coefficients carrying `1/D_j`) such that the Stone–Weierstrass approximation

    |(packets w n j).map trainValue).sum * selectorMass j − numerator nativeData w n j| ≤ (1/(j+1)) · selectorMass j

holds eventually in `j`. All other seven construction steps are already native-verified (`train_term` via `Ground.arcs`, `wordTerm_limit`, `point_terms`/`separated_points`, `realize_list`/`samples_of_packets`, `preparation_schedule`). Construct `packets`; do not hide coefficient/normalization/separation costs.

**Selector-free route.** `QM.WordDecay.spectrum_of_ordered_word_readings` (in `pacland-proof/PaclandProof/QM/WordDecay.lean` at pinned `a46922f4`, removed from the current tree) is a self-contained direct criterion: dense word span + self-adjoint `0≤T≤1` + ordered finite-Wilson decay `∀δ ∃n ∀ᶠL ∀ᶠk A ≤ δ qⁿ` ⟹ `spectrum T ⊆ [0,q] ∪ {1}`. It bypasses the packet selector entirely; the remaining input is the same interacting estimate B plus `hd` (W1 density), `hs` (heat contraction). Formalize the connection before abandoning the A2 architecture.

[Round 2](openai/A22Target.lean) adds a typed A2.2 target and conditional reductions. [Public replay](A22-REPLAY.txt) covers four new modules. [Native draft](openai/A22Native.lean) connects them to the selected theory. After a successful Round 1, integrate any local fixes into a fresh extension copy first, then run the cached script **once**, only when idle. Use the Round 2 SHA on #811. The script calls no Lake build and compiles extensions serially with one worker. If an import is missing, report its name.

```bash
set -eo pipefail
git fetch origin integration/ym-public-witness-dec29
rev=$(git rev-parse FETCH_HEAD)
echo "$rev"
work=$(mktemp -d)
git archive "$rev" research/yang-mills/openai | tar -x -C "$work"
submission=/Users/mac/Documents/ym-openai/submissions/openai-20261028/submission
# If Round 1 needed fixes, apply the verified extension edits in this copy first.
bash "$work/research/yang-mills/openai/run_a22_cached.sh" "$submission" 2>&1 | tee "$work/round2.log"
```

### Round 1 diagnostic guide

- `A1Native.actor_pair` uses the symmetry of the complex equality before taking the real part. If inference stalls, give `x` type `(L.actors i).operators.H` and pass `(X := L.actors i) (V := L.chambers i)` to `bHeat`. Keep `tick` with its explicit real coercion. The upstream calls in `YM/EveryPhase/Decay.lean` use these same links and cores.
- At `hierarchy_pair`, isolate `(hierarchy F Q).theory.energyMomentum.diagonal` and the public fields vector first. Use `change` to expose `F.action.momentum.diagonal (((YangMills.fieldsOf F.action).vector w).1)`, then `YangMills.vector_eq F.action w`. Check clock equality by reduction. Keep `L.baseR.symm` inside scalar `congrArg`. If necessary annotate `A : YM.Boundary.Wightman S`.
- At lag zero, use `word_pair`, `momentum.at_pair MeasurableSet.univ` and `momentum.all`, as in `YM/EveryPhase/Light.lean`. If needed set `letI : IsFiniteMeasure (A.momentum.diagonal x) := A.momentum.finite x` locally and expand `Measure.real`. At positive lag use `uniform_heat L [(1,w)]` with strict positivity. For the singleton use `stands_cons`, `one_smul` then simplify the empty operator, as in `YM/EveryPhase/Vacuum.lean`.
- For phase instances try explicit types `IsProbabilityMeasure F.α.space.μ` and `F.α.space.μ.IsOpenPosMeasure` from `F.phase.phase.decomposition`. Preserve the actual measure. These are candidate repairs in case of a diagnostic. No speculative edits to the active replay.

### Round 1 recovery only, after checking no job is running

From the PACLAND worktree, test the assignment in a fresh disposable copy of the extension files. This leaves pending edits and branch history untouched. If the assignment names a SHA, use that revision after fetching. In a Bash shell run

```bash
set -eo pipefail
git status --short --branch
git fetch origin integration/ym-public-witness-dec29
rev=0adf4fc3fc12d98a554995116a0a7964dd731c28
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
| Working branch | `research/ym-sun-replica-dec27` on the Mac. Last observed upstream base `0adf4fc3`. Compare current local changes and origin before resuming. |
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

**A2.2. Exact interface, construction pending.** In [A22Target.lean](openai/A22Target.lean) the argument is `xs : Samples T`, meaning `Word T → ℕ → ℕ → List (Term C)` for the one public family C. The predicate `RelativeApprox T f xs` quantifies over w and n before choosing the error sequence. The native specialization `A22For F L Q xs` takes `f = phaseDrop F L` and `T = hierarchy F Q`. `SampleSmall T xs order M` binds B to that same xs. Construct actual lists xs(j) from the Wilson algebra so that for some e(j) tending to zero,

$$
\left|D_j\,\mathrm{averaged}(T,\mathrm{xs}(j))-\int t_j^2 f\,d\mu\right|\le e(j)D_j.
$$

This sufficient condition feeds `identify_of_relative_error`. Absolute error tending to zero alone can fail after division by a shrinking D. The proposed selector construction uses `YM/Phase/Mixture.lean` (`Spread.algebra`, `Out.onto`, `Out.weak`, `receives`). First approximate the amplitude t by finite star polynomials. Then prove that the products with the reflected, shifted preparation can be realized by separated tests with all coefficients and normalization tracked. A product of ground-compressed operators needs a projection or limiting argument between factors. Character separation alone supplies no such identity. Track any induced costs in B.

### A2.2 construction for the math session

**Keep the signed heat pair visible.** A scalar fit could build the desired mean into a coefficient. That would leave B completely unsupported. The following is a derivation plan. The named public lemmas passed Lean 4.35. The native glue and the packet construction need separate verification.

1. For fixed w and n at a, approximate `(L.J a) x` in norm by finite sums of `(L.chambers a).GNS.plant` on positive-time words. Use `GNS.whole`. Use the same coefficients at n and n+1. For any fixed preparation, `atBirth` and `GNS.measure` give the quadratic form as a finite sum of whole reflected words with right leg shifted by `travel`. Include conjugation on the left. The reflected and future legs are separated even at zero. Boundedness of each fixed heat operator gives convergence of these quadratic forms at a.
2. Each such signed sum u_l varies continuously in the phase by `YM.OS.Cluster.track`, `F.phase.phase.chosen` and `decomposition.weak`. [A22Diagonal.lean](openai/A22Diagonal.lean) proves `preparation_schedule`. For each j take the greatest l ≤ j with normalized selector mean within 1/(l+1) of u_l(a), defaulting to zero. Every fixed l eventually qualifies. Hence m(j) tends to infinity and the selected means approach the physical reading. No uniform preparation rate in the phase is needed. `relative_from_preparations` supplies the original relative-error interface when the Wilson errors against those normalized means vanish.
3. Approximate the weight t_j²/D_j separately by a polynomial in slot characters, to uniform accuracy 1/((j+1)(1+‖u_m‖∞)). This gives normalized product error at most 1/(j+1). For separation, equality on all whole-word M implies equality on all generators by `Ground.spots`, on the star algebra by the homomorphism laws, then on its closure by `Out.values`. Use `Out.onto` for injectivity. Replace adjoints using `Ground.star_mem`. Formalize the Stone–Weierstrass step. Keep the lag in the last reflected block of each monomial.
4. **The product limit already exists upstream.** In `YM/Ground/Moments.lean`, `Ground.arcs F.α.unselected F.phase.phase.still F.room.kernel q hline` gives eventual distinctness and convergence of the translated combined word to the ground matrix element of `starU`. For the r-th block choose time displacement r·m. Use `decomposition.ground` to identify this matrix element with the integral of the character product. This is a large-separation limit. Multiplication of expectations at finite separation is unjustified.
5. [A22Bump.lean](openai/A22Bump.lean) proves `separated_points` and `point_terms` on the public test type. They use normalized smooth bumps chosen from x and the separated locus before specifying the kernel. For each finite separated word use `S.smooth_read F.room.kernel.smooth` and `S.at_project` as in `HierarchyBridge.wilsonLimit`. The native draft `train_term` combines these steps.
6. [A22Packets.lean](openai/A22Packets.lean) chooses finite separations and then bump indices, accumulates signed sums and preserves a term-by-term origin relation. Two routes are available. A direct `PacketBudget` for the true numerator feeds `native_samples`. Alternatively, use the slower preparation schedule above, apply `realize_list` to the prepared packets with normalized tolerance 1/(j+1), then apply `relative_from_preparations`. The latter route need not meet the direct 1/(j+1) rate against the true reading.
7. Keep the coefficient cost, separation, bump radius and chosen preparation for B. Existence of some approximating lists does not bound those costs. The checked `sourceOfApprox` still requires an estimate for exactly the chosen lists.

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

## Parallel simplification: selector-free positive deficits (29 December)
Do not interrupt the Mac replay. A2.2 is sufficient, not necessary. Reuse the previously inspected WordDecay endpoint on the entire phase space, rather than paying for a shrinking selector. For each fixed positive-time finite GNS preparation b, let v_i(b) be its plant sum in chamber i and D_i(b,n)=<v_i(b), E_i(n)(1-E_i(1))v_i(b)>. This is nonnegative. The same coefficients and reflected words at both lags give a finite signed unselected Wilson reading by GNS.measure, atBirth and Resolution.barycenter. For each b,n continuity follows from distinct-word track and decomposition.weak, after checking the reflection and travel identities. The phase measure has full support. Strictly ordered plants have dense span in each chamber by the existing Surjective.lean proof. A common q in (0,1) and arbitrarily small normalized mean deficits at rate q^n therefore exclude (q,1) from the spectrum in EVERY phase by QM.WordDecay.spectrum_of_ordered_word_readings (or its mean-level lemma); transport via L.J and baseR to the public actor. Point-to-bump approximations require their own outer limit, or take the exact point expectation first and use the mean-level endpoint. No selector coefficients, D_j denominators or long train separations enter this route. It requires an actual common exponential smallness estimate for the unselected reflected preparations, not a bound on arbitrary scalar fits or individual unsigned terms. This is a parallel sufficient route, not a new proof of B. Keep the existing A1/A2 code and native replay unchanged. Next compare the exact GNS Gram signed source with the rooted support estimate, and check the chamber semigroup spectral adapter. No new Lean replay in this round.

### Direct averaged certificate: mathematical reduction
Inspected QM.WordDecay.spectrum_of_word_readings and spectrum_of_ordered_word_readings at a46922f4 (the file is not present at the integration branch head). For fixed common positive physical lag τ, set R_b(n)=∫ <v_i,E_i(nτ)v_i> dμ, D_b(n)=R_b(n)-R_b(n+1). A sufficient alternative to the long-time bound is R_b(n+2)-(1+q)R_b(n+1)+q R_b(n)≥0 for every n and dense preparation b, with 0<q<1 common. This is exactly D_b(n+1)≤q D_b(n). Induction gives D_b(n)≤D_b(0)q^n; to feed WordDecay.small choose q' strictly between q and 1, then (q/q')^n→0. Physical gap at least -log(q')/τ, and q' can approach q. A one-step inequality at n=0 on a dense linear subspace of preparations suffices if the bounded quadratic form is positive on its closure in the direct-integral Hilbert space or on all phase fibres; mere individual word tests at n=0 do not suffice. Prefer all n on the common dense word family to avoid this stronger density requirement.
For lattice spacing a and m(a) steps tending to τ/a, a microscopic certificate 1-c(a) must satisfy liminf m(a)*[-log(1-c(a))]>0. A bound c(a)=O(a²) alone does not yield this. Do not conflate physical time with stochastic sampler time. A direct sufficient finite-volume bound is liminf of the signed three-return combination ≥0 after mesh then volume, for fixed b,n,τ, with all three returns on the same normalized Wilson measure. No exact eigenvalue or independent normalization. This reduction is algebraic, not a new Lean replay or proof of the interacting bound. Next inspect tower certificates for a genuine bound on this signed combination; preserve all unmatched support contributions before taking absolute values.

### Collective estimate: physical blocking and moment diagnostic
The historical COMPLETION-STATUS-DEC28 ledger confirms the unresolved normalized coupled estimate. Do not use its obsolete exact-eigenvalue target or treat small-field product weights as a bound on the normalized source. For a fixed preparation, D(n)=∫ z^n(1-z)dσ(z), z∈[0,1], is a positive moment sequence (σ includes the phase average). Cauchy–Schwarz gives D(n+1)^2≤D(n)D(n+2). Hence nonzero consecutive ratios are nondecreasing and their limit is ess sup z under (1-z)dσ. Proof: the ratios are bounded by that supremum s; if their limit r<s, choose r<t<s, use D(n)≥t^n ρ([t,1]) and D(n)≤D(0)r^n, contradiction. Handle D(0)=0 or D(1)=0 separately (support at 1 or {0,1}). A finite set of low ratios therefore cannot certify a gap; the ratio is a lower diagnostic for the spectral edge, not an upper bound. Exact two-atom negative control ρ=(1-ε)δ_u+εδ_v, 0<u<q<v<1, passes any prescribed finite number of strict q-ratio tests for sufficiently small ε, but eventually fails. This applies to H reconstruction from finite readings.
Physical blocking target: for fixed τ>0 use a block length ℓ(a) with aℓ(a)→τ. If a normalized signed connected-source expansion at fixed b,n has a uniform bound |D_a(b,n)|≤C_b(a) r(a)^{floor(nτ/(aℓ(a)))}+e_a(b,n), require sup C_b(a)<∞, limsup r(a)<1, and e_a(b,n)→0 for each fixed n in the prescribed mesh/volume order. Then D(b,n)≤C_b r^{max(n-1,0)} (any r strictly between limsup r(a) and 1), enough for WordDecay with q'>r. This avoids requiring a microscopic cluster weight exp(-cβ) at each lattice cell. Derive the expansion on renormalized blocks with actual Wilson source, common Z and uniform large-field complement; none of those hypotheses is yet proved. Check whether existing Balaban block-spin lemmas supply this exact uniform bound, not merely convergence or scalar positivity. No new Lean build in this round. Mac assignment unchanged.

### RG audit and exact source transport
Read RgFlow.lean and ConnectedNPoint.lean at a46922f4. blockSpinEffectiveAction_pow/effective_action_converges are canonical section pullbacks, not marginalization. npoint_unique_a0_limit uses unnormalized gibbsMoment of these pullbacks. blockSpinPairEffectiveAction is a genuine pair fibre integral; blockSpinFullEffectiveAction_factorizing only covers independent pairs. connected_npoint_converges proves convergence of a specified absolute series on a finite graph under hcut, not equality to normalized interacting correlations. Do not cite these as a uniform physical blocking bound.
Exact counterexample to section/marginal equivalence: G=Z/2, coarse v=x*y, section (v,1), fine positive weights W(1,1)=1,W(-1,1)=1,W(1,-1)=1,W(-1,-1)=1/4. Section predicts uniform v; Haar fibre sums give masses 5/4 and 2, normalized probabilities 5/13 and 8/13. All weights are exp(-S) for nonnegative S. This is a generic RG control, not a Wilson counterexample.
Correct source-preserving RG: for fine probability P and coarse map B, Q=B_*P, define f_B=E_P[f|B] as a coarse function. For signed source f=q f0-(1+q)f1+f2, conditional expectation is linear, and ∫f dP=∫f_B dQ. Equivalently with unnormalized Haar fibres, W_B=∫W, N_B=∫W f, f_B=N_B/W_B wherever positive. Iterate numerator and denominator together; never replace f_B by evaluation on a canonical lift. For two source factors A,C, E[AC|B]=E[A|B]E[C|B]+Cov(A,C|B), so the conditional covariance is the exact discarded interaction. H should compare this residual on each scale and retain it as a source activity. A sufficient route is an absolute connected-support bound for these residual activities after normalization, with physical block contraction and uniform prefactors as above. This is an exact measure identity under existence of conditional expectations/disintegration, not a proved decay estimate. No new Lean replay. External background: Balaban large-field R operation (CMP 122, 175–202, 1989) concerns UV stability; Balaban–Imbrie–Jaffe abelian Higgs cluster estimates do not automatically transfer to pure 4D YM. Mac assignment unchanged.

### Multiscale covariance telescope (mathematical round)
For nested sigma fields F0⊇F1⊇...⊇FK, F0 containing A,C, define Ak=E[A|Fk], Ck=E[C|Fk], for square-integrable real sources. Conditional total covariance gives Cov(A,C|F{k+1})=E[Cov(A,C|Fk)|F{k+1}]+Cov(Ak,Ck|F{k+1}). Taking expectations and telescoping gives Cov(A,C)=Σ_{k<K} E[(Ak-A{k+1})(Ck-C{k+1})]+Cov(AK,CK). Cross-scale increments are orthogonal in L² by tower property. For complex sources conjugate the first factor. Each summand bounded by product of increment L² norms; for spatially separated sources this bound alone has no distance decay. If increments decompose into localized orthogonal components with support labels, only overlapping components contribute; approximate localization requires an explicit error estimate. A sufficient quantitative target at physical separation d is Σ_k |E[ΔAk ΔCk]|+|Cov(AK,CK)|≤C exp(-m d), uniformly in mesh and volume for each preparation. For heat deficits use two lagged reflected sources and subtract at the level of the telescope before absolute bounds; any identical terminal contribution cancels. Do not assume the terminal covariance vanishes: coarse variables may retain soft modes. This identity gives a rigorous H comparison target for exact finite block marginalizations, not a proof of localization or decay. Test with finite Z2 weighted control, then actual SU2 conditional integrals, retaining normalized weights. No new Lean replay. Mac assignment unchanged.

### Two-block angle route
FSSGaussianDomination.lean at a46922f4: reflection_measure_covariance_bound and wilson_kernel_contraction give non-strict norm control (latter assumes hTF, hsym); inverse_symbol_of_eigenvector is correct linear algebra, not a coupled spectral bound. TransferCertificate.lean absent at this pinned revision; do not infer its current type.
On centered L² of the actual normalized measure let P,Q be orthogonal conditional-expectation projections onto two retained boundary algebras (remove their common intersection, if nontrivial). Suppose ||PQ||≤r<1 on that complement. For u in ran P,v in ran Q, |<u,v>|≤r||u||||v||. Thus the addition map S(u,v)=u+v has ||S||²≤1+r; SS*=P+Q, hence <f,(2I-P-Q)f>≥(1-r)||f||². This is an exact collective two-block heat-bath Dirichlet estimate, independent of dimension. Equivalently alternating projection QP contracts by r. If actual physical transfer T satisfies I-T≥b(a)(2I-P-Q) on the nonvacuum subspace, then T≤[1-b(a)(1-r(a))]I there. Need b(a)(1-r(a)) at least order a for microscopic time, or positive uniform at fixed physical block time. This comparison is an independent missing hypothesis, not an identification of stochastic heat-bath and physical transfer. Conditional independence given common boundary gives PQ=projection onto that boundary, not necessarily vacuum. H target: reconstruct common boundary algebra and bound maximal correlation on its complement; finite moment samples give lower bounds on maximal correlation, not certified upper bounds. Possible sufficient bound: if joint boundary density relative to product marginals differs from 1 by at most r in L², the centered conditional operator has Hilbert-Schmidt norm ≤r by Cauchy–Schwarz. This must be proved uniformly on actual Wilson block marginals; no assumption of weak coupling implying it. No new Lean build; Mac assignment unchanged.

### Direct stationary boundary route (avoid sampler comparison)
For a symmetric positive integral transfer kernel K on slice measure λ with strictly positive normalized ground state ψ, Kψ=Λψ, Λ>0, define π(dx)=ψ(x)^2 λ(dx), P(x,dy)=K(x,y)ψ(y)/(Λψ(x)) λ(dy), assuming K pointwise nonnegative. Then P is Markov, reversible, and U:L²(π)→L²(λ), Uf=ψ f, is unitary with U P U⁻¹=K/Λ. The stationary two-time law J_m=π(dx)P^m(x,dy) has maximal centered correlation exactly ||P^m|| on L²_0(π). Thus if the actual Wilson physical slice transfer and selected stationary law are identified with these objects, a direct boundary contraction r<1 at m(a)a→τ gives physical spectral exclusion without a separate heat-bath comparison b(a). Require ground-state identification, gauge quotient, boundary conditions, physical time, and dense observable transport; periodic trace law is not automatically J_m. If J_m≥ε π⊗π as measures, P^m=εΠ+(1−ε)R with R stationary Markov, so ||P^m||_0≤1−ε. This minorization is sufficient but may be much stronger than needed and may fail uniformly in volume. Alternative: joint density h_m relative to π⊗π, ||h_m−1||_2≤r implies same contraction; global HS bound may grow with volume even for gapped independent product systems. Exact product diagnostic: N independent symmetric two-state chains with centered eigenvalue s∈(0,1), joint density ∏(1+s x_i y_i); ||h−1||²_2=(1+s²)^N−1 while maximal correlation remains s by Walsh diagonalization. Global minorization constant (1−s)^N also vanishes. Therefore prioritize tensorized/local conditional norm estimates rather than global density bounds. All statements mathematical derivations, not new Lean replay or proof on coupled Wilson law. Mac assignment unchanged.

### Local-to-global overlap budget (conditional mathematical criterion)
For bounded positive selfadjoint h_i, H=Σ_i h_i, assume h_i²≥g_i h_i, and for overlapping pairs {i,j}, h_i h_j+h_j h_i≥−η_ij(h_i+h_j), η_ij≥0. Nonoverlapping pairs commute and hence contribute nonnegatively. Summing yields H²≥Σ_i(g_i−Σ_{j~i}η_ij)h_i≥cH if c=inf_i(g_i−Ση)>0. Spectral calculus excludes (0,c); ker H=∩ker h_i. For projections g_i=1. Pair criterion: for projections P_i,P_j, if norm of P_iP_j minus projection onto intersection of ranges ≤η, then anticommutator≥−η(P_i+P_j), via two-subspace decomposition or lower spectral bound on P_i+P_j off common kernel. Alternative finite patch criterion: let patches A have uniform coverage m per site and uniform coverage l>0 per overlapping pair, at most l coverage for other pairs. If H_A²≥γ H_A, h_i²≤B h_i, then Σ_A H_A²≤l H²+(m−l)Σ_i h_i² (nonoverlap anticommutators nonnegative). Hence H²≥[mγ−(m−l)B]/l H for m≥l. Positive threshold γ>(1−l/m)B. Exact coverage required; cannot replace overlapping-pair coverage by inequality because anticommutators may be negative. H reconstruction target: exact local operator relations, overlap graph, common kernel, certified local spectral bounds, patch multiplicities. Neither criterion asserts physical Wilson H has such a decomposition or that constants meet threshold; must identify actual transfer deficit or compare with it on same Hilbert space and physical scale. No new Lean replay. Mac assignment unchanged.

### Casimir audit and ground-state form route
Read SpectralIdentification, AssemblyGap, YMOffDiagonalMassGap at a46922f4. heat_kernel_transfer_operator_spectral_gap_casimir concludes quadratic identity AND scalar Casimir positivity, not spectral exclusion; assembly_gap_two_sides proves two separate positive expressions, not equality assemblyGap. su2_mass_gap_uniform_unconditional still assumes hE. OffDiagonal torus reduction explicitly refuted; no reuse. For an actual finite spatial lattice Schrödinger Hamiltonian H=κΣ_e(-Δ_e)+V on compact group product with positive smooth normalized ground state ψ, Hψ=E0ψ, integration by parts yields <ψ f,(H−E0)ψ f>=κΣ_e∫|∇_e f|² ψ² dHaar. This is exact for smooth f, extends by form closure under standard hypotheses. Gauge-invariant sector requires ψ gauge invariant and f in physical domain. Thus the relevant gap is weighted Poincare for π=ψ² Haar, not unweighted Casimir gap. Sufficient approximate tensorization Varπ f≤CΣ_e Eπ Var(f|all other links) plus uniform conditional Poincare Var(f|rest)≤L E(|∇_e f|²|rest) gives gap≥κ/(CL). If conditional density ratio max/min≤R relative to Haar then L≤R/λ_Casimir by variance infimum over constants and comparison of energies. Need actual ground-state conditional law (not Euclidean single-plaquette conditional law), C,L uniform enough in volume and physical scaling, and Hamiltonian/transfer limit identification; KS anisotropic time-continuum generator not automatically exact isotropic Wilson log transfer. This is a conditional route, not a new proof of these estimates. Counterexample to positivity perturbation: H0=diag(0,1), V=diag(1−ε,0)≥0 for 0<ε<1, H0+V has gap ε despite H0 gap 1. No new Lean replay; Mac assignment unchanged.

### Half-space conditional law: finite-cutoff bound without circular gap assumption
For compact slice X with Haar probability λ, continuous strictly positive symmetric K, take b>0 continuous and ψ_N=K^N b/||K^N b||₂. At fixed finite cutoff and volume, compact positivity-improving K gives simple Perron eigenvector ψ and ψ_N→ψ (no uniform gap inferred). Open cylinder midpoint marginal is ψ_N² λ, by integrating two halves with identical boundary b. For configurations x,x' differing only on one spatial link, if sup_y |log K(x,y)−log K(x',y)|≤D_e, then e^(−D_e)≤(K g)(x)/(K g)(x')≤e^D_e for every nonnegative nonzero g. Hence conditional ground-state density oscillation ratio ≤exp(2D_e), uniformly in cylinder length, without assuming a physical gap. For Wilson temporal-gauge kernel with half spatial action at each end, bounded plaquette trace term oscillation ≤2B per plaquette (B coefficient of normalized real trace), in 3 spatial dimensions one link belongs to four spatial plaquettes and one forward temporal plaquette, so D_e≤6B. Gauge averaging preserves ratio when the same gauge variables are integrated on both sides; check actual boundary kernel and convention before using. Conditional Haar Poincare constant ≤exp(12B)/λ_Casimir. This is a crude local bound, not uniform physical coercivity; approximate tensorization and physical scaling remain open. Do not infer stationary selected continuum law from finite cylinder convergence without ordered limit identification. Prefer exact discrete Dirichlet form (1/2)∫|f(x)−f(y)|² J(dx,dy) to KS generator unless anisotropic limit established. No Lean replay. Mac assignment unchanged.

### SU2 staple response: exact differential bound and mixture obstruction
For Euclidean single-link conditional on all other links, SU2 quaternion u∈S³ has law ν_s∝exp(s·u) Haar, s includes coupling and oriented staples. Z(s)=2I1(|s|)/|s| with Z(0)=1. ∇log Z=E u, Hess log Z=Cov(u)≤I since |u|=1. KL(ν_s||ν_t)=log Z(t)−log Z(s)−∇log Z(s)·(t−s)≤|t−s|²/2; Pinsker gives TV≤min(1,|t−s|/2). More sharply along a segment use the actual Hessian: radial eigenvalue A'(r), transverse A(r)/r, A=I2/I1, A'=1−A²−3A/r, at r=0 both 1/4. This controls changes in normalized conditionals without exp(B) density loss, but staple perturbations can be O(B), so no uniform Dobrushin contraction follows. Gauge-align staples only with simultaneous observable transport. Crucial obstruction: ground-state midpoint single-link conditional after integrating half cylinders is a mixture of these Euclidean conditionals with posterior weights, not one ν_s. Mixture variance identity Varν f=E_s Varν_s f+Var_s Eν_s f. Even concentrated components can mix to create slow modes; must control second term. H should reconstruct posterior staple law and bound its contribution, or use direct signed Wilson source route instead. No new Lean replay or actual uniform estimate. Mac assignment unchanged. Reference DeGrand/DeTar Lattice Methods for QCD sec 7.2.1.

### Posterior mixture absorption
For midpoint link U and posterior staple S (conditional on fixed remaining slice), maximal correlation ρ gives Var(E[f(U)|S])≤ρ² Var(f(U)). Thus if each ν_s has Poincare constant L, Var(f)≤L/(1−ρ²) E|∇f|². This follows directly from total variance; see Liu Wong Kong Biometrika 81 (1994) 27–40, DOI 10.1093/biomet/81.1.27. Need uniform ρ bound or direct comparison on gauge-invariant observables; no sampler/physical time identification assumed. Exact obstruction even for conjugation-invariant SU2 observable: posterior S=±r e0 equiprobably, f(u)=u0=ReTr(u)/2. Conditional means ±A(r), within variance A'(r), hence explained fraction A(r)^2/(A(r)^2+A'(r))→1 as r→∞. Both components are conjugation invariant; symmetry alone does not remove the mixture obstruction. This is a hypothetical posterior control, not an actual Wilson posterior. For link observables trace alone is not invariant under independent endpoint gauge rotations; use trace of link times fixed return transporter, transforming the staple and return transporter together. Prioritize proving posterior concentration in gauge-invariant relative coordinates, or abandon this route if no uniform estimate follows. No new Lean replay. Mac assignment unchanged.

### Gauge quotient and mixed-loop reconstruction
For connected finite oriented graph choose rooted spanning tree. Recursively gauge tree links to identity with root gauge fixed; remaining E−V+1 chord holonomies are independent Haar coordinates under product Haar, by conditional left/right Haar invariance given tree links. Gauge invariant Wilson expectation becomes normalized integral over chord variables with each plaquette replaced by its exact ordered chord word; residual simultaneous conjugation retained. No factorization of interacting weights follows. SU2 two-loop negative control: A=i, B=i versus A=i,B=j in unit quaternions. Both individual normalized traces zero, but Re(AB)=−1 versus 0; hence individual loop characters cannot reconstruct mixed trace. For A=a0+a, B=b0+b, Re(AB)=a0 b0−a·b. For three loops Re(ABC)=a0 b0 c0−c0 a·b−a0 b·c−b0 a·c−(a×b)·c. Thus pair traces recover Gram and triple traces recover orientation; all such readings reconstruct a finite SU2 tuple up to simultaneous conjugation (Gram gives O(3), oriented triples select SO(3); rank<3 extend isometry with positive determinant). This is exact finite coordinate reconstruction, not a decay bound. H can use these invariants to aggregate source terms before absolute values; do not drop mixed traces or global winding chords. Reference DeGrand/DeTar sec 5.3.1; Batrouni NPB 208 (1982) 467–483 DOI 10.1016/0550-3213(82)90231-0. No new Lean replay. Next prioritize actual normalized signed source rather than more equivalent gap criteria.
