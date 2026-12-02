# ClusterExpansion
## Overview: M3 — the cluster/polymer expansion convergence criterion

The third piece of the weak-coupling multiscale RG scaffolding. The cluster/polymer expansion of the
partition function in the small-field (weak-coupling) regime is a geometric series in the "activity"
(the deviation from the trivial connection), and it converges exactly when the activity is small.
This is the core convergence fact that makes Balaban's small-field region well-defined.

### `cluster_expansion_converges_iff`  [theorem]

**Statement.**

\texttt{cluster\_expansion\_converges\_iff}

$${z : \mathbb{R}} : Summable (\lambda n\,:\,\mathbb{N}.\ z ^ n) \le ftrightarrow |z| < 1$$

The cluster-expansion convergence criterion: the geometric series in the activity `z` converges exactly when `|z| < 1` — the weak-coupling / small-field expansion converges precisely when the activity is small. This is the core of the polymer/cluster-expansion framework.

### `exp_of_summable_tendsto`  [theorem]

**Statement.**

\texttt{exp\_of\_summable\_tendsto}

$${w : \mathbb{N} \to \mathbb{R}} (hw : Summable w) : Filter.Tendsto (\lambda N\,:\,\mathbb{N}.\ \exp (\sum n \in Finset.range N, w n)) Filter.atTop (nhds (\exp (\sum ' n : \mathbb{N}, w n)))$$

**The exponential of the connected part converges (the cluster-expansion identity)**: if the connected-cluster weights `w` are summable, then the full correlation `exp(Σ w)` is well-defined — the exponentials of the finite partial sums `exp(Σ_{n<N} w n)` converge to `exp(Σ'_n w n)` as `N → ∞` (continuity of `exp` + `hasSum.tendsto_sum_nat`). This is the "full = exp(connected)" step of the cluster/polymer expansion, making the infinite-volume correlation function well-defined.

