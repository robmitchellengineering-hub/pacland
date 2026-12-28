# How to use H on the Wilson source calculation

29 December 2026 · For the session on research/ym-sun-replica-dec27 at b6c26dbb

**First deliverable** — one normalized mixed return at two lags computed independently from the same finite Wilson law, with the exact coefficient or first discrepancy recorded. Keep the current existence witness. Use H to test whether the reconstructed operator and the signed source expansion agree, then use the measured cancellation to choose which inequality to prove.

## 1. Replay the control before changing the model

Use the integration checkout for this script and the H code from a separate checkout. From the integration checkout with SymPy available, run

```sh
git fetch origin research/h-interval-validation-dec28
git worktree add --detach ../ym-h-tools-9c5c 9c5c3f703d1e578e029d6b693c34e7d89cf8f7d1
PYTHONPATH="$PWD/../ym-h-tools-9c5c/src" python3 research/yang-mills/check_ym_h_cube.py > /tmp/ym-h-cube.json
diff -u research/yang-mills/ym-h-cube.json /tmp/ym-h-cube.json
```

Reuse an existing pinned worktree if present. The H module is absent from the sun-replica base. The script imports the real `pacland.h_operator_pipeline.recover_operator_system` function directly. No CLI verdict is used.

The control enumerates all 4,096 link configurations on an open Z₂ Wilson cube. Each face has weight 1+t·flux with t=tanh β. The observables are opposite face fluxes. For each t we evaluate all 64 switch settings, verify exact inversion, then add a disconnected spectator whose partition factor triples. All 64 coefficients involving the spectator vanish. The covariance equals t⁴(1−t²)²/(1+t⁶)².

H receives 31 ordered moments through length four from the enumerated endpoint law. We check its two-dimensional cyclic candidate against 96 words of lengths five and six from a separate path sum, then perturb ATTTA by 1/10,000 and require rejection. The symmetric transfer here is boundary-normalized for one slab. Its powers represent the specified path test, with no identification as the physical vacuum transfer.

| t | Sum of absolute coefficients / absolute covariance | Same ratio with marked faces always active |
|---|---:|---:|
| 3/5 | 4.85 | 1 |
| 4/5 | 32.47 | 1 |
| 12/13 | 409.06 | 1 |

This is an exact finite diagnostic. The cancellation result has no implied extension to a nonabelian group, a larger graph or a continuum limit.

## 2. Prove the support identity first

Let E be the finite interaction labels. F(U) is the chosen **normalized** connected source observable with precisely U active, using the corresponding partition integral Z(U). For a covariance compute (Z_AB Z − Z_A Z_B)/Z², where the subscripts indicate insertions. Keep reflection, conjugation, time ordering and boundary conditions from the selected preparation. Require Z(U)>0. If using the return drop, prove cancellation of the disconnected term at the two lags, or retain its difference explicitly.

For S ⊆ E define W(S) = Σ_{U⊆S} (−1)^(|S|−|U|) F(U). This finite subset inversion already sums to F(E). It incorporates normalization before taking absolute values and avoids an assumption that every connected subset occurs just once in a logarithmic polymer series.

Let B consist of interactions confined to two disjoint bounded source neighborhoods. Keep B active and invert only the remaining switches. For S ⊆ E \ B the exact identity to formalize is

`W_B(S) = Σ_{U⊆S} (−1)^(|S|−|U|) F(B∪U) = Σ_{R⊆B} W(S∪R).`

Expand F(B∪U) by inversion. A term with outside part J ⊆ S has coefficient Σ_{J⊆U⊆S} (−1)^(|S|−|U|), equal to 1 for J=S and 0 otherwise. Consequently Σ_S |W_B(S)| ≤ Σ_S |W(S)|. This comparison is general. The ratio falling to 1 was specific to the cube. Suggested Lean targets are `source_mobius_reassemble`, `source_mobius_freeze`, and `source_mobius_freeze_l1`. These are proposed names.

For the product-Haar model prove two cancellation statements by factorization and toggle pairing. If even the full active graph separates the two sources, every subconfiguration does too, hence the covariance is zero. If an active component misses both marks, its partition factor cancels and toggling one label there kills the difference. Recheck these statements if the base measure, constraints or boundary conditions already couple components. Contract the two source regions separately and include all dependencies of the base measure. Never freeze a path joining the two sources. Bound the new degrees and the distance cost. Artificial mark vertices count toward size and require an explicit shift when applying `QM.rooted_support_tail`.

## 3. Move to the actual Wilson branch

1. Pin the group, representation, cutoff, volume, spacing, temporal boundary, action normalization, source word, physical lag and selected trajectory. Keep both lags on the same underlying law. Start with the smallest nontrivial SU(2) test allowed by that geometry, then a longer separation and a disjoint spectator. A changed boundary is a separate control.
2. Independently compute the link integral with sources and the transfer reading. Store Z, Z_A, Z_B, Z_AB, normalized return, signed lag difference, active support and any error enclosures. If the two answers disagree, minimize the failing word and check the time reflection, boundary halves and normalization before fitting a decay rate.
3. Use H for exact rational symmetric controls only. Its current API consumes tuple-keyed words, checks closure and returns a finite candidate. Use disjoint held-out words that include mixed insertions. If the span is not closed, record that fact and extend the observations. For complex or approximate Wilson data use the Hermitian Gram of reversed adjoint words, certified integration errors and interval bounds. Do not rationalize noisy readings to force closure. For periodic trace data retain both winding directions and justify any conversion to vector moments.
4. Compare the two groupings at each size, recording signed sums, absolute sums, maximum coefficient, number of supports and the first support where the proposed bound fails. Hold out a larger volume or separation. Use absolute residuals when covariance is zero. If the loss persists after freezing, isolate the largest offending support, large-field complement or wraparound contribution. Return that object to the proof session.

## 4. Decide what to prove from the results

A sufficient target is a volume-controlled bound on the normalized aggregate W_B(S), including its large-field contribution. An alternative is to bound the **sum of absolute weights at each size** directly, which avoids paying the worst-case count when most supports vanish. For example, if the size-n total is ≤ C_w r^n for n≥d+1 and 0<r<1 then the tail is ≤ C_w r^(d+1)/(1−r). Prove the estimate in the regime used for the limit. The finite inversion alone gives no such rate.

For the operator check, form the mixed return matrices R₀,R₁,R₂ on the same prepared family at a common physical step τ. Set A=R₀−R₁, B₂=R₀−2R₁+R₂. For a proposed c>0 test B₂−cA. Return an exact or rigorously enclosed negative direction and its word combination if it fails. A finite pass only prioritizes the next measurement. Require positive transfer, correct vacuum and time normalization, dense coverage and a uniform proof before deducing exclusion. Do not impose this stronger test on each finite periodic trace if only the continuum identity has been justified.

Prefer the existing WordDecay endpoint if a phase-mean bound C_w ρ^n at fixed physical step is available. Choose ρ<q₀<1. Preserve the common rate across the total family and bound prefactors through the ordered limits. Check continuity and full support, same actor and public energy projection for each compact simple group. Record missing inputs explicitly. Keep the H heat comparison as a separate conditional route until the common-space assumptions in HeatCapCheck.lean are instantiated.

## What to send back

Commit the smallest reproducible Wilson example, H inputs and raw outputs, the exact normalized source identity, and the first uncontrolled term with its dependence on scale. Update the session handoff and Sextant with distinct labels for a finite calculation, a proved implication and an actual Wilson estimate. The cube and the proposed general identity do not establish the mass gap.
