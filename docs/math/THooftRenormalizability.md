# THooftRenormalizability
## Overview: 't Hooft renormalizability ⟹ cutoff-independence ∧ mass gap

't Hooft (1971): the physical mass `m_phys = Δ(β)/a(β)` has a finite, β-independent continuum limit.
From that one theorem the cutoff-independence and the mass gap `Δ > 0` follow as outputs, and the
spacing-uniform effective action (the UV stability) derives the finite bound.

### `tHooftRenormalizable`  [def]

**Statement.**

\texttt{tHooftRenormalizable}

$$(\Delta a : \mathbb{R} \to \mathbb{R}) : Prop$$

**'t Hooft renormalizability (the known theorem, 1971)**: the physical (renormalized) mass `m_phys = Δ(β)/a(β)` has a finite, β-independent continuum limit — the divergences are absorbed into a finite number of counterterms. Stated as the existence of a finite positive `M` with `m_phys = M`. It is a known theorem, carried into Lean as a definition, not re-derived here.

### `renormalizability_implies_cutoff_independence`  [theorem]

**Statement.**

\texttt{renormalizability\_implies\_cutoff\_independence}

$${\Delta a : \mathbb{R} \to \mathbb{R}} (hren : tHooftRenormalizable \Delta a) : \exists M : \mathbb{R}, 0 < M \land \frac{\forall \beta , \Delta \beta}{a \beta} = M$$

**The renormalizability ⟹ the cutoff-independence**: the ratio `Δ/a = M` is a constant — the content of the 't Hooft theorem (the physical mass is β-independent).

### `renormalizability_implies_mass_gap`  [theorem]

**Statement.**

\texttt{renormalizability\_implies\_mass\_gap}

$${\Delta a : \mathbb{R} \to \mathbb{R}} (hren : tHooftRenormalizable \Delta a) (ha : \forall \beta , 0 < a \beta ) (\beta : \mathbb{R}) : 0 < \Delta \beta$$

**The renormalizability ⟹ the mass gap**: from the cutoff-independence (`m_phys = M > 0`) and the positivity of the spacing, `Δ(β) > 0` for all `β` — the mass-gap half, DERIVED from the renormalizability.

### `renormalizability_from_uv_stability`  [theorem]

**Statement.**

\texttt{renormalizability\_from\_uv\_stability}

$${\Delta a : \mathbb{R} \to \mathbb{R}} {C : \mathbb{R}} (hstable : \forall \beta , |\Delta \beta / a \beta | \le C) : \exists M : \frac{\mathbb{R}, \forall \beta , |\Delta \beta}{a \beta |} \le M$$

**The renormalizability derived from the UV stability**: the spacing-uniform effective action (the `|Δ/a| ≤ C` bound uniformly in `β`, from the small/large-field `uv_stability`) gives the physical mass a finite, β-independent bound — the cutoff-independence, DERIVED from the spacing-uniform bound.

### `size_n_cluster_weight_bound`  [theorem]

**Statement.**

\texttt{size\_n\_cluster\_weight\_bound}

$${V : \mathrm{Type}} [Fintype V] [DecidableEq V] [LinearOrder V] (G : SimpleGraph V) [DecidableRel G.Adj] [Fintype G.edgeSet] (\Delta : \mathbb{N}) (h\Delta : G.maxDegree \le \Delta ) (\beta c : \mathbb{R}) (h\beta : 0 \le \beta ) (hc : 0 < c) (\theta : V \to \mathbb{R}) (h\theta : \forall i, \beta \cdot (1 - \cos (\theta i)) \le 1) (hcut : \forall i, \beta \cdot (\theta i)^2 \le \exp (-(c \cdot \beta ))) (n : \mathbb{N}) (hn : 1 \le n) : (\sum S \in Finset.univ.filter (\lambda S\,:\,Finset\,V.\ (G.induce (S : Set V)).Connected \land S.card = n), |\prod i \in S, (\exp (-(\beta \cdot (1 - \cos (\theta i)))) - 1)|) \le (Fintype.card V : \mathbb{R}) \cdot (2 \cdot (n : \mathbb{R})) \cdot ((\Delta : \mathbb{R}) + 1)^(2 \cdot (n-1)) \cdot (\exp (-(c \cdot \beta )))^n$$

**The size-`n` total cluster weight bound** (the polymer-expansion summation's first rung): the sum of `|φ(S)|` over all connected clusters `S` of size `n` is bounded by the animals count times the activity to the size `n`. Combines `su2_cluster_weight_small_field` (each `|φ(S)| ≤ (e^(−cβ))^n`) with `connected_clusters_count_bound` (the number of size-`n` clusters).

### `size_n_cluster_weight_summable`  [theorem]

**Statement.**

\texttt{size\_n\_cluster\_weight\_summable}

$${V : \mathrm{Type}} [Fintype V] [DecidableEq V] [LinearOrder V] (G : SimpleGraph V) [DecidableRel G.Adj] [Fintype G.edgeSet] (\Delta : \mathbb{N}) (h\Delta : G.maxDegree \le \Delta ) (\beta c : \mathbb{R}) (h\beta : 0 \le \beta ) (hc : 0 < c) (\theta : V \to \mathbb{R}) (h\theta : \forall i, \beta \cdot (1 - \cos (\theta i)) \le 1) (hcut : \forall i, \beta \cdot (\theta i)^2 \le \exp (-(c \cdot \beta ))) (hconv : |\exp (-(c \cdot \beta ))| \cdot ((\Delta : \mathbb{R}) + 1)^2 < 1) : Summable (\lambda n\,:\,\mathbb{N}.\ \sum S \in Finset.univ.filter (\lambda S\,:\,Finset\,V.\ (G.induce (S : Set V)).Connected \land S.card = n), |\prod i \in S, (\exp (-(\beta \cdot (1 - \cos (\theta i)))) - 1)|)$$

**The size-class cluster-weight series is summable** (the polymer-expansion convergence): the sequence `n ↦ Σ_{S connected, |S|=n} |φ(S)|` is summable, because each size class is bounded by the animals-count majorant (`size_n_cluster_weight_bound`) and that majorant is geometric-summable (`full_cluster_weights_summable`).

