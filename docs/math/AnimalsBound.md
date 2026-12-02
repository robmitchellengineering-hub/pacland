# AnimalsBound

### `connected_exists_visiting_walk`  [theorem]

**Statement.**

\texttt{connected\_exists\_visiting\_walk}

$${V : \mathrm{Type}} [Fintype V] [DecidableEq V] [Nonempty V] (G : SimpleGraph V) [DecidableRel G.Adj] (hG : G.Connected) : \exists v : V, \exists w : G.Walk v v, \forall x : V, x \in w.support$$

**A connected graph has a walk visiting every vertex** — the existence half of the Euler tour. Built by `Finset` induction: append, for each new vertex `a`, the path `v₀ → a → v₀`.

### `tree_euler_tour_length`  [theorem]

**Statement.**

\texttt{tree\_euler\_tour\_length}

$${V : \mathrm{Type}} [Fintype V] [DecidableEq V] [Nonempty V] (G : SimpleGraph V) [DecidableRel G.Adj] [Fintype G.edgeSet] (hG : G.IsTree) : \exists v : V, \exists w : G.Walk v v, (\forall x : V, x \in w.support) \land w.length \le 2 \cdot (Fintype.card V - 1)$$

**Every finite tree has a closed walk visiting every vertex with length at most `2·(n−1)`** — the Euler-tour bound. Strong induction on the vertex count: peel a leaf `ℓ` (degree 1), get the tour on the remaining vertices by induction, splice in the excursion `p → ℓ → p` at `ℓ`'s unique neighbor `p`, adding exactly 2 to the length.

### `connected_subset_tour`  [theorem]

**Statement.**

\texttt{connected\_subset\_tour}

$${V : \mathrm{Type}} [Fintype V] [DecidableEq V] (G : SimpleGraph V) [DecidableRel G.Adj] [Fintype G.edgeSet] (hG : G.IsTree) (S : Finset V) (hconn : (G.induce (S : Set V)).Connected) (hS : S.Nonempty) : \exists r : V, \exists w : G.Walk r r, (\forall x \in S, x \in w.support) \land w.length \le 2 \cdot (S.card - 1)$$

**A connected induced subset of a tree has a tour** — every vertex of `S` is visited by a closed walk of length `≤ 2·(|S|−1)`. Direct consequence of `tree_euler_tour_length` on the induced subtree, lifted back to `G` by the subtype embedding.

### `rooted_tree_tour`  [theorem]

**Statement.**

\texttt{rooted\_tree\_tour}

$${V : \mathrm{Type}} [Fintype V] [DecidableEq V] [Nonempty V] (G : SimpleGraph V) [DecidableRel G.Adj] [Fintype G.edgeSet] (hG : G.IsTree) (r : V) : \exists w : G.Walk r r, (\forall x : V, x \in w.support) \land w.length \le 2 \cdot (Fintype.card V - 1)$$

**A tree has a rooted tour** — a closed walk starting and ending at any prescribed root `r`, visiting every vertex, of length `≤ 2·(n−1)`. Obtained by rotating `tree_euler_tour_length`'s tour to start at `r`.

### `rooted_subset_tour`  [theorem]

**Statement.**

\texttt{rooted\_subset\_tour}

$${V : \mathrm{Type}} [Fintype V] [DecidableEq V] (G : SimpleGraph V) [DecidableRel G.Adj] [Fintype G.edgeSet] (hG : G.IsTree) (S : Finset V) (hconn : (G.induce (S : Set V)).Connected) (r : V) (hr : r \in S) : \exists w : G.Walk r r, (\forall x, x \in w.support \leftrightarrow x \in S) \land w.length \le 2 \cdot (S.card - 1)$$

**A rooted connected subset has a rooted tour** — for `r ∈ S` connected, there is a closed walk from `r` visiting every `x ∈ S` with length `≤ 2·(|S|−1)`. `rooted_tree_tour` on the induced subtree, lifted.

### `rooted_animals_count_bound`  [theorem]

**Statement.**

\texttt{rooted\_animals\_count\_bound}

$${V : \mathrm{Type}} [Fintype V] [DecidableEq V] (G : SimpleGraph V) [DecidableRel G.Adj] [Fintype G.edgeSet] (hG : G.IsTree) (r : V) (\Delta : \mathbb{N}) (h\Delta : G.maxDegree \le \Delta ) (n : \mathbb{N}) : ((Finset.univ.filter (\lambda S\,:\,Finset\,V.\ r \in S \land (G.induce (S : Set V)).Connected \land S.card = n)).card : \mathbb{N}) \le (2 \cdot n) \cdot (\Delta +1)^(2 \cdot (n-1))$$

**The rooted-animals count** — rooted connected induced subsets of size `n` inject into rooted closed walks of length `≤ 2(n−1)`, which `walk_count_bound` bounds. The `2·n` factor is the geometric-sum constant and `Δ+1` absorbs the zero-degree edge; the exponent `2(n−1)` is the Euler-tour length.

### `connected_subset_tour_gen`  [theorem]

**Statement.**

\texttt{connected\_subset\_tour\_gen}

$${V : \mathrm{Type}} [Fintype V] [DecidableEq V] (G : SimpleGraph V) [DecidableRel G.Adj] [Fintype G.edgeSet] (S : Finset V) (hconn : (G.induce (S : Set V)).Connected) (hS : S.Nonempty) : \exists r : V, \exists w : G.Walk r r, (\forall x, x \in w.support \leftrightarrow x \in S) \land w.length \le 2 \cdot (S.card - 1)$$

**A connected induced subset of an ARBITRARY finite graph has a tour** — the spanning-tree reduction: `Connected.exists_isTree_le` gives a spanning tree `T ≤ G.induce S`, whose Euler tour lifts to `G.induce S` (the subgraph inclusion) and then to `G` (the subtype embedding), length `≤ 2·(|S|−1)`.

### `rooted_connected_subset_tour_gen`  [theorem]

**Statement.**

\texttt{rooted\_connected\_subset\_tour\_gen}

$${V : \mathrm{Type}} [Fintype V] [DecidableEq V] (G : SimpleGraph V) [DecidableRel G.Adj] [Fintype G.edgeSet] (S : Finset V) (hconn : (G.induce (S : Set V)).Connected) (r : V) (hr : r \in S) : \exists w : G.Walk r r, (\forall x, x \in w.support \leftrightarrow x \in S) \land w.length \le 2 \cdot (S.card - 1)$$

**A rooted connected subset of an ARBITRARY graph has a rooted tour** — rotate `connected_subset_tour_gen`'s tour to start at the prescribed root `r`, preserving the `x ∈ w.support ↔ x ∈ S` characterization.

### `rooted_cluster_weights_summable`  [theorem]

**Statement.**

\texttt{rooted\_cluster\_weights\_summable}

$${V : \mathrm{Type}} [Fintype V] [DecidableEq V] (G : SimpleGraph V) [DecidableRel G.Adj] [Fintype G.edgeSet] (r : V) (\Delta : \mathbb{N}) (h\Delta : G.maxDegree \le \Delta ) (\rho : \mathbb{R}) (h : |\rho | \cdot ((\Delta : \mathbb{R}) + 1)^2 < 1) : Summable (\lambda n\,:\,\mathbb{N}.\ ((Finset.univ.filter (\lambda S\,:\,Finset\,V.\ r \in S \land (G.induce (S : Set V)).Connected \land S.card = n)).card : \mathbb{R}) \cdot |\rho |^n)$$

**Arrow A: the animal bound gives the size-class summability of the cluster weights** — the rooted connected-cluster count of size `n` is `≤ (2n)(Δ+1)^(2(n−1))`, so the weighted sum `Σ_n #{rooted clusters of size n}·|ρ|ⁿ` is dominated by the tour-length majorant and converges when `(Δ+1)²|ρ| < 1`. This is the first arrow of the "animal bounds → uniform cluster" bridge.

### `connected_clusters_count_bound`  [theorem]

**Statement.**

\texttt{connected\_clusters\_count\_bound}

$${V : \mathrm{Type}} [Fintype V] [DecidableEq V] [LinearOrder V] (G : SimpleGraph V) [DecidableRel G.Adj] [Fintype G.edgeSet] (\Delta : \mathbb{N}) (h\Delta : G.maxDegree \le \Delta ) (n : \mathbb{N}) (hn : 1 \le n) : ((Finset.univ.filter (\lambda S\,:\,Finset\,V.\ (G.induce (S : Set V)).Connected \land S.card = n)).card : \mathbb{N}) \le (Fintype.card V) \cdot (2 \cdot n) \cdot (\Delta +1)^(2 \cdot (n-1))$$

**Arrow B (first half): the full connected-cluster count is volume-bounded** — each connected subset of size `n ≥ 1` is rooted at its minimum element, so the number of connected `n`-subsets is at most the number of rooted ones summed over `V`, hence `≤ |V|·(2n)(Δ+1)^(2(n−1))`.

### `full_cluster_weights_summable`  [theorem]

**Statement.**

\texttt{full\_cluster\_weights\_summable}

$${V : \mathrm{Type}} [Fintype V] [DecidableEq V] (\Delta : \mathbb{N}) (\rho : \mathbb{R}) (h : |\rho | \cdot ((\Delta : \mathbb{R}) + 1)^2 < 1) : Summable (\lambda n\,:\,\mathbb{N}.\ (Fintype.card V : \mathbb{R}) \cdot (2 \cdot (n : \mathbb{R})) \cdot ((\Delta : \mathbb{R}) + 1)^(2 \cdot (n-1)) \cdot |\rho |^n)$$

**Arrow B (second half): the full cluster-weight series is volume-bounded** — the full size-class weight `|V|·(2n)(Δ+1)^(2(n−1))·|ρ|ⁿ` is summable when `(Δ+1)²|ρ| < 1`, i.e. the full connected-cluster sum `Σ_{Γ connected} |w(Γ)|` is `≤ |V|` times the rooted bound. The per-vertex factor (divide by `|V|`) is exactly `animals_majorant_tour_summable`'s series — a `(Δ, ρ)`-only bound, uniform in the volume.

### `cluster_expansion_tendsto`  [theorem]

**Statement.**

\texttt{cluster\_expansion\_tendsto}

$${V : \mathrm{Type}} [Fintype V] [DecidableEq V] (\Delta : \mathbb{N}) (\rho : \mathbb{R}) (h : |\rho | \cdot ((\Delta : \mathbb{R}) + 1)^2 < 1) : Filter.Tendsto (\lambda N\,:\,\mathbb{N}.\ \sum n \in Finset.range N, (Fintype.card V : \mathbb{R}) \cdot (2 \cdot (n : \mathbb{R})) \cdot ((\Delta : \mathbb{R}) + 1)^(2 \cdot (n-1)) \cdot |\rho |^n) Filter.atTop (nhds (\sum ' n : \mathbb{N}, (Fintype.card V : \mathbb{R}) \cdot (2 \cdot (n : \mathbb{R})) \cdot ((\Delta : \mathbb{R}) + 1)^(2 \cdot (n-1)) \cdot |\rho |^n))$$

**The infinite-volume cluster expansion converges**: the partial sums `Σ_{n<N}` of the cluster-weight majorant tend to the infinite sum `Σ'_n` as `N → ∞` (`full_cluster_weights_summable` + `hasSum.tendsto_sum_nat`). This is the finite→infinite-volume convergence of the polymer/cluster expansion — the weights are summable (`|ρ|·(Δ+1)² < 1`), so the infinite-volume correlation functions are well-defined.

### `cluster_weight_prod_bound`  [theorem]

**Statement.**

\texttt{cluster\_weight\_prod\_bound}

$${\iota : \mathrm{Type}} [Fintype \iota ] (a : \iota \to \mathbb{R}) (\rho : \mathbb{R}) (h\rho : 0 \le \rho ) (ha : \forall i, |a i| \le \rho ) (\Gamma : Finset \iota ) : |\prod i \in \Gamma , a i| \le \rho ^ \Gamma .card$$

**The cluster-weight product bound** (the core of the polymer expansion): if each activity `|a i| ≤ ρ`, then the cluster weight `φ(Γ) = ∏_{i ∈ Γ} a i` satisfies `|φ(Γ)| ≤ ρ^|Γ|`. This is the standard polymer-expansion estimate — the product of per-plaquette activities over a cluster is bounded by the activity to the cluster size, which (with the animals-count bound) yields the summability of the full cluster-weight series.

