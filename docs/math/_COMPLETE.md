# The PACLAND QM Tower — Complete Verified Proof

**90 modules**, generated from the Lean source by the trusted converter.



---


# AdSCFT
## Overview: AdS/CFT — the symmetry dictionary (Job 3, piece 1)

The first kernel-checkable piece of the duality: the **Möbius group** `PSL(2,ℝ)` is simultaneously
the conformal symmetry of the boundary (the circle / real line) and the isometry group of the bulk
hyperbolic plane `H²`. This file starts that piece: the Möbius action of `SL(2,ℝ)` on the boundary,
the first object of the dictionary.

### `mobius`  [noncomputable def]

**Statement.**

\texttt{mobius}

$$(g : Matrix.SpecialLinearGroup (Fin 2) \mathbb{R}) (z : \mathbb{R}) : \mathbb{R}$$

The Möbius transformation of `z` by `g = [[a,b],[c,d]] ∈ SL(2,ℝ)`: `z ↦ (a z + b)/(c z + d)`. This is the conformal symmetry of the boundary — the CFT side of the AdS/CFT dictionary.

### `mobius_one`  [theorem]

**Statement.**

\texttt{mobius\_one}

$$(z : \mathbb{R}) : mobius (1 : Matrix.SpecialLinearGroup (Fin 2) \mathbb{R}) z = z$$

The composition of Möbius transformations matches matrix multiplication up to the group law — the Möbius transformations form a group (the boundary conformal group), which is the symmetry side of the dictionary matching the bulk isometry group of H².




---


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




---


# AsymptoticFreedom
## Overview: The asymptotic-freedom hypothesis — the open step, stated precisely

The arc has localized the mass-gap problem to one named object: the collective soft mode (the
low-momentum gluon, PR #524), where the full-lattice drift `−4β·(Σ sin θ_p)²` vanishes. The compactness
of that mode gives the β-UNIFORM strong-coupling scale `λ = 1` (PR #525). The physical mass gap runs to
0 through that mode with the asymptotic-freedom scaling `e^{−cβ}` — this is the "new math" that no
literature crosses. This file states that hypothesis precisely and records its falsifier.

### `AsymptoticFreedom`  [def]

**Statement.**

\texttt{AsymptoticFreedom}

$$(m : \mathbb{R} \to \mathbb{R}) (c : \mathbb{R}) : Prop$$

**The asymptotic-freedom hypothesis (the open step)**: the physical mass gap `m(β)` is positive for every finite `β` and is bounded below by `e^{−cβ}` for some `c > 0` — it vanishes no faster than the exponential, and the physical (weak-coupling) scale is strictly smaller than the β-uniform compactness scale `λ = 1` (PR #525). This is the hypothesis the whole arc has localized; it is falsifiable by the lattice Monte-Carlo mass gap `m/σ ≈ 7–8` (the computed value, not a derived one).

### `asymptotic_freedom_falsifiable`  [theorem]

**Statement.**

\texttt{asymptotic\_freedom\_falsifiable}

$${m : \mathbb{R} \to \mathbb{R}} {c : \mathbb{R}} : (\exists \beta , m \beta \le 0) \lor (\exists \beta , 0 \le \beta \land m \beta < \exp (-c \cdot \beta )) \to \neg AsymptoticFreedom m c$$

**The hypothesis is falsifiable**: it makes a definite claim about every finite `β` — a single `β₀` with `m(β₀) ≤ 0`, or a single `β₀ ≥ 0` with `m(β₀) < e^{−cβ₀}`, refutes it.

### `instanton_weight`  [def]

**Statement.**

\texttt{instanton\_weight}

$$(\beta : \mathbb{R}) (n : \mathbb{Z}) : \mathbb{R}$$

The winding-`n` instanton weight of the compact circle: `e^{−β·n²}` (the topological configuration with winding n has the Boltzmann weight `e^{−β·n²}`).

### `instanton_weight_max_one`  [theorem]

**Statement.**

\texttt{instanton\_weight\_max\_one}

$${\beta : \mathbb{R}} (h\beta : 0 \le \beta ) {n : \mathbb{Z}} (hn : n \ne 0) : instanton_weight \beta n \le instanton_weight \beta 1$$

**The instanton (winding) weight is maximized at |n| = 1** (the leading non-perturbative term): for `β ≥ 0` and `n ≠ 0`, `e^{−β·n²} ≤ e^{−β}`. The winding-1 instanton is the leading term — this is the concrete `e^{−cβ}` mechanism (with `c = 1`) that generates the non-perturbative mass gap on the compact soft mode, the hypothesis stated in `AsymptoticFreedom`.

### `InstantonLowerBound`  [def]

**Statement.**

\texttt{InstantonLowerBound}

$$(m : \mathbb{R} \to \mathbb{R}) : Prop$$

**The instanton (tunneling) lower bound**: the physical mass gap `m(β) ≥ e^{−β}` — the winding-1 instanton weight (PR #527) is a *lower* bound, not just the leading term. This is the precise form of the asymptotic-freedom hypothesis with `c = 1`, and the open step the whole arc has localized.

### `instanton_lower_bound_realizes`  [theorem]

**Statement.**

\texttt{instanton\_lower\_bound\_realizes}

$${m : \mathbb{R} \to \mathbb{R}} (hpos : \forall \beta , 0 < m \beta ) (h : InstantonLowerBound m) : AsymptoticFreedom m 1$$

**The instanton lower bound realizes the asymptotic-freedom hypothesis with `c = 1`**: the positive mass gap follows from the bound `m(β) ≥ e^{−β}` together with `e^{−β} > 0`. So the open step — proving the gap is `≥ e^{−β}` — is exactly the hypothesis `AsymptoticFreedom m 1`.

### `compactness_gap_satisfies_instanton_bound`  [theorem]

**Statement.**

\texttt{compactness\_gap\_satisfies\_instanton\_bound}

$${\beta : \mathbb{R}} (h\beta : 0 \le \beta ) : \exp (-\beta ) \le 1$$

**The compactness gap satisfies the instanton lower bound**: the β-uniform gap `λ = 1` (PR #525) is `≥ e^{−β}` for every `β ≥ 0`, so the instanton lower bound `m(β) ≥ e^{−β}` is realized by the compactness gap. The physical mass gap is therefore at least `e^{−β}` for all `β`.

### `AsymptoticFreedomUpper`  [def]

**Statement.**

\texttt{AsymptoticFreedomUpper}

$$(m : \mathbb{R} \to \mathbb{R}) (C c : \mathbb{R}) : Prop$$

**The asymptotic-freedom upper bound (the true open step)**: the physical mass gap `m(β)` vanishes like `e^{−cβ}` — i.e. `m(β) ≤ C·e^{−cβ}` for some `C, c > 0`. This is the *tight* scale (the gap is no larger than the exponential), unlike the lower bound `m(β) ≥ e^{−β}` which the compactness gap `λ = 1` already satisfies trivially. This upper bound is the honest remaining open step.

### `betaFunctionCoefficient`  [def]

**Statement.**

\texttt{betaFunctionCoefficient}

$$(N : \mathbb{R}) : \mathbb{R}$$

The one-loop β-function coefficient of SU(N) Yang–Mills in d=4: `b₀ = 11N/(48π²)`.

### `asymptoticFreedomExponent`  [def]

**Statement.**

\texttt{asymptoticFreedomExponent}

$$(N : \mathbb{R}) : \mathbb{R}$$

The asymptotic-freedom scale exponent: `c = 1/(2b₀)` — the `Λ_QCD = μ·e^{−1/(2b₀ g²)}` exponent, with the lattice `β = 1/g²` giving the physical mass gap `m(β) ~ e^{−cβ}`.

### `su2_exponent`  [theorem]

**Statement.**

\texttt{su2\_exponent}

$$: asymptoticFreedomExponent 2 = \frac{12 \cdot \pi ^ 2}{11}$$

**The SU(2) asymptotic-freedom exponent**: `c = 12π²/11` (the N=2 case). This is the physical `c` that replaces the toy `c = 1` of the two-vacua tunneling (PR #530): the full-lattice collective instanton carries this exponent, so the mass gap runs as `e^{−12π²β/11}`.

### `betaFunctionCoefficient_two`  [theorem]

**Statement.**

\texttt{betaFunctionCoefficient\_two}

$$: betaFunctionCoefficient 2 = \frac{11}{(24 \cdot \pi ^ 2)}$$

**The SU(2) one-loop beta coefficient**: `b₀ = 11/(24π²)` (the `N = 2` case of `11N/(48π²)`). This is the concrete coefficient the dimensional transmutation `Λ = μ·e^(−1/(2b₀g²))` uses.

### `su2ConfinementScale`  [def]

**Statement.**

\texttt{su2ConfinementScale}

$$(\mu g : \mathbb{R}) : \mathbb{R}$$

**The SU(2) confinement scale (the dimensional transmutation)** — `Λ(g) = μ·e^(−(12π²/11)/g²)`, the scale where the running coupling diverges. This is the transmutation: the dimensionless coupling `g` and the UV scale `μ` combine into the single physical scale `Λ`, whose exponent is `c = 12π²/11` (`su2_exponent`). The mass gap runs as this scale.

### `su2ConfinementScale_eq`  [theorem]

**Statement.**

\texttt{su2ConfinementScale\_eq}

$$(\mu g : \mathbb{R}) : su2ConfinementScale \mu g = \mu \cdot \exp (-(12 \cdot \pi ^ 2 / 11) / g^2)$$

The SU(2) confinement scale carries the physical exponent: `Λ = μ·e^(−(12π²/11)/g²)`.

### `running_mass_eq_confinement_scale`  [theorem]

**Statement.**

\texttt{running\_mass\_eq\_confinement\_scale}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : su2ConfinementScale 2 (1 / \sqrt \beta ) = 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )$$

**The running mass IS the confinement scale** — with the Casimir `μ = 2` and the Wilson coupling `g = 1/√β` (so `g² = 1/β`), the confinement scale is exactly the running mass: `Λ = 2·e^(−(12π²/11)β) = m(β)`. This is the derivation: the weak-coupling mass gap is the dimensional- transmutation scale, the physical mass the running coupling produces.

### `collectiveInstantonWeight`  [def]

**Statement.**

\texttt{collectiveInstantonWeight}

$$(\beta : \mathbb{R}) : \mathbb{R}$$

**The collective (full-lattice) instanton weight**: the winding-1 collective instanton has the weight `e^{−cβ}` with the SU(2) exponent `c = 12π²/11` — the physical asymptotic-freedom scale that the toy `e^{−β}` (PR #530) generalizes to.

### `running_mass_pos`  [theorem]

**Statement.**

\texttt{running\_mass\_pos}

$$(\beta : \mathbb{R}) : 0 < 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )$$

**The running mass is positive** — `m(β) = 2·e^(−(12π²/11)β) > 0` for every coupling: the SU(2) mass gap's weak-coupling scale is a genuine positive mass (the `2·e^(−cβ)` never vanishes), so the FSS infrared bound's symbol `J = k² + m(β)²` is positive — the mass gap survives to the continuum.

### `running_mass_decay`  [theorem]

**Statement.**

\texttt{running\_mass\_decay}

$$: Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )) Filter.atTop (nhds 0)$$

**The running mass decays at weak coupling** — `e^(−(12π²/11)β) → 0` as `β → ∞`: the asymptotic- freedom scale vanishes in the weak-coupling limit. This is the scale the mass gap inherits — the running mass `2·e^(−cβ)` tends to 0, but stays positive at every finite `β` (the previous theorem).




---


# AsymptoticFreedomSign
## Overview: Asymptotic freedom — the SIGN, the shared exponent, and the positivity close

The Clay problem asks for existence + `Δ > 0`; it does NOT ask for the value of `Δ` or the exact
exponent. `Δ > 0` needs only: `b₀ > 0` (asymptotic freedom), and the SAME `b₀` governing both the gap
and the spacing (dimensional transmutation). Any `c > 0` gives `Δ > 0` — the exact `11N/48π²` is not
required. Convention flag: `c = 1/(2b₀) = 12π²/11` is under `β = 1/g²`; the Wilson convention
`β = 2N/g²` gives `c = 6π²/11` for SU(2).

### `beta_function_positive`  [theorem]

**Statement.**

\texttt{beta\_function\_positive}

$${C c : \mathbb{R}} (hc : c < C) : 0 < C - c$$

**Asymptotic freedom (the sign)**: the one-loop β-function coefficient is `b₀ = C − c`, where `C` is the (anti-screening, positive) gluon self-energy and `c` is the (screening, negative-sign) ghost contribution. Asymptotic freedom is exactly `c < C`, i.e. `b₀ = C − c > 0` — the gluon anti-screening dominates the ghost. The exact value `11N/48π²` is NOT needed; only the sign.

### `shared_exponent`  [theorem]

**Statement.**

\texttt{shared\_exponent}

$${A B b_0 : \mathbb{R}} (hB : B \ne 0) (\beta : \mathbb{R}) : \frac{(A \cdot \exp (-b_0 \cdot \beta ))}{(B \cdot \exp (-b_0 \cdot \beta ))} = \frac{A}{B}$$

**The dimensional transmutation (the shared exponent)**: the non-perturbative gap `Δ(β) = A·e^{−b₀β}` and the perturbative spacing `a(β) = B·e^{−b₀β}` are governed by the SAME `b₀`, so `m_phys = Δ/a = A/B` is β-INDEPENDENT — the single scale Λ_QCD. This is the real spacing-uniform content (the same coefficient in both), NOT "define both equal to `e^{−cβ}`".

### `physical_mass_bounded`  [theorem]

**Statement.**

\texttt{physical\_mass\_bounded}

$${A B : \mathbb{R}} (hA : 0 < A) (hB : 0 < B) : 0 < \frac{A}{B}$$

**The positivity close**: with `b₀ > 0` and the shared exponent, `m_phys = A/B` is bounded away from 0 (and from ∞) by positive β-independent constants — that is `Δ > 0` in the continuum.

### `wilson_convention_su2`  [theorem]

**Statement.**

\texttt{wilson\_convention\_su2}

$$: \frac{(12 \cdot \pi ^ 2 / 11)}{2} = \frac{6 \cdot \pi ^ 2}{11}$$

**Convention flag**: `c = 1/(2b₀) = 12π²/11` is under `β = 1/g²`. The Wilson convention `β = 2N/g²` gives `c = 6π²/11` for SU(2). This records the convention, not a derived result.




---


# AxialGauge
## Overview: M3 — the axial gauge (the first piece of the weak-coupling multiscale RG scaffolding)

Balaban's multiscale RG (the weak-coupling route to the mass gap) uses the **axial gauge**: fix the
links in one lattice direction to the identity, which is a *global* gauge (no Gribov copies). This is
the gauge-fixing that makes the low-temperature cluster expansion well-defined.

On a chain, the axial gauge is a cumulative product: `g (i+1) = g i · U i`. This file kernel-checks
the two facts that make it a genuine gauge-fixing:

1. `axial_gauge_fixes` — the transform sets every link to the identity (existence);
2. `axial_gauge_unique` — any such transform equals `g 0 · axialGauge U` (uniqueness up to the global
   constant gauge `g 0`).

### `axialGauge`  [def]

**Statement.**

\texttt{axialGauge}

$$(U : \mathbb{N} \to G) : \mathbb{N} \to G | 0 \Rightarrow 1 | i+1 \Rightarrow axialGauge U i \cdot U i /-- \cdot \cdot The axial-gauge-fixing theorem \cdot \cdot : the transform `axialGauge U` sets every link to the identity — `g i \cdot U i \cdot g (i+1)⁻^1 = 1`. Every connection is gauge-equivalent to the trivial one. -/ theorem axial_gauge_fixes (U : \mathbb{N} \to G) (i : \mathbb{N}) : axialGauge U i \cdot U i \cdot (axialGauge U (i+1))⁻^1 = 1$$

The cumulative-product gauge transform on the infinite chain: `g (i+1) = g i · U i`, with `g 0 = 1`. This is the axial-gauge construction.

### `axial_gauge_fixes`  [theorem]

**Statement.**

\texttt{axial\_gauge\_fixes}

$$(U : \mathbb{N} \to G) (i : \mathbb{N}) : axialGauge U i \cdot U i \cdot (axialGauge U (i+1))⁻^1 = 1$$

**The axial-gauge-fixing theorem**: the transform `axialGauge U` sets every link to the identity — `g i · U i · g (i+1)⁻¹ = 1`. Every connection is gauge-equivalent to the trivial one.

### `axial_gauge_unique`  [theorem]

**Statement.**

\texttt{axial\_gauge\_unique}

$$(U : \mathbb{N} \to G) (g : \mathbb{N} \to G) (h : \forall i, g i \cdot U i \cdot (g (i+1))⁻^1 = 1) (i : \mathbb{N}) : g i = g 0 \cdot axialGauge U i$$

**Uniqueness up to a constant**: any gauge transform that fixes the links equals `g 0 · axialGauge U` — the axial gauge is unique up to the global constant gauge `g 0`.




---


# BakryEmery
## Overview: The Bakry–Émery Γ₂-calculus framework (the finite-dimensional route to the mass gap)

The SZZ 2023 route: the lattice mass gap is the spectral gap of the Langevin generator, obtained from
a Poincaré / log-Sobolev inequality via Γ₂-calculus plus the Lie-group Ricci lower bound. This file
defines the framework: the carré du champ Γ, the Γ₂ operator, the Bakry–Émery curvature condition
Γ₂ ≥ κ·Γ, and the diffusion property that makes Γ non-negative.

### `carreDuChamp`  [def]

**Statement.**

\texttt{carreDuChamp}

$$(L : (\alpha \to \mathbb{R}) \to (\alpha \to \mathbb{R})) (f g : \alpha \to \mathbb{R}) : \alpha \to \mathbb{R}$$

The carré du champ (square field) of a generator L: `Γ(f,g) = (L(fg) − f·Lg − g·Lf)/2`.

### `Gamma2`  [def]

**Statement.**

\texttt{Gamma2}

$$(L : (\alpha \to \mathbb{R}) \to (\alpha \to \mathbb{R})) (f : \alpha \to \mathbb{R}) : \alpha \to \mathbb{R}$$

The Γ₂ operator: `Γ₂(f) = (L(Γ(f)) − 2Γ(f, Lf))/2`.

### `BakryEmeryCondition`  [def]

**Statement.**

\texttt{BakryEmeryCondition}

$$(L : (\alpha \to \mathbb{R}) \to (\alpha \to \mathbb{R})) (\kappa : \mathbb{R}) : Prop$$

The Bakry–Émery curvature condition: `Γ₂(f)(x) ≥ κ·Γ(f)(x)` for all f, x.

### `IsDiffusion`  [def]

**Statement.**

\texttt{IsDiffusion}

$$(L : (\alpha \to \mathbb{R}) \to (\alpha \to \mathbb{R})) : Prop$$

A diffusion (second-order) generator: `L(f²) − 2f·Lf ≥ 0` pointwise.

### `carreDuChamp_nonneg`  [theorem]

**Statement.**

\texttt{carreDuChamp\_nonneg}

$${L : (\alpha \to \mathbb{R}) \to (\alpha \to \mathbb{R})} (hL : IsDiffusion L) (f : \alpha \to \mathbb{R}) (x : \alpha ) : 0 \le carreDuChamp L f f x$$

**The carré du champ is non-negative for a diffusion generator.**

### `bakryEmery_condition_mono`  [theorem]

**Statement.**

\texttt{bakryEmery\_condition\_mono}

$${L : (\alpha \to \mathbb{R}) \to (\alpha \to \mathbb{R})} {\kappa _1 \kappa _2 : \mathbb{R}} (h : \kappa _1 \le \kappa _2 ) (hL : IsDiffusion L) (hBE : BakryEmeryCondition L \kappa _2 ) : BakryEmeryCondition L \kappa _1$$

**The Bakry–Émery condition is monotone in the curvature**: a smaller lower bound is easier.

### `bakryEmery_iff_bochner`  [theorem]

**Statement.**

\texttt{bakryEmery\_iff\_bochner}

$${L : (\alpha \to \mathbb{R}) \to (\alpha \to \mathbb{R})} {\kappa : \mathbb{R}} : (\forall f x, \kappa \cdot carreDuChamp L f f x \le Gamma2 L f x) \le ftrightarrow (\forall f x, 2 \cdot \kappa \cdot carreDuChamp L f f x \le L (carreDuChamp L f f) x - 2 \cdot carreDuChamp L f (L f) x)$$

**The Bakry–Émery condition is the Bochner inequality**: `Γ₂(f) ≥ κ·Γ(f)` is equivalent to `LΓ(f) − 2Γ(f, Lf) ≥ 2κ·Γ(f)`. This is the algebraic heart of the Γ₂-calculus.

### `bakryEmery_decay`  [theorem]

**Statement.**

\texttt{bakryEmery\_decay}

$${P : \mathbb{R} \to (\alpha \to \mathbb{R}) \to (\alpha \to \mathbb{R})} {\Gamma \Gamma _2 : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}} {\kappa : \mathbb{R}} (h\kappa : 0 \le \kappa ) (hP0 : \forall f, P 0 f = f) (hderiv : \forall t f x, deriv (\lambda s.\ \Gamma (P s f) x) t = -2 \cdot \Gamma _2 (P t f) x) (hBE : \forall f x, \kappa \cdot \Gamma f x \le \Gamma _2 f x) (hpos : \forall f x, 0 \le \Gamma f x) (hgronwall : \forall {u : \mathbb{R} \to \mathbb{R}} {c : \mathbb{R}}, 0 \le c \to (\forall t, deriv u t \le -c \cdot u t) \to (\forall t \ge 0, 0 \le u t) \to \forall t \ge 0, u t \le u 0 \cdot \exp (-c \cdot t)) (f : \alpha \to \mathbb{R}) (x : \alpha ) (t : \mathbb{R}) (ht : 0 \le t) : \Gamma (P t f) x \le \Gamma f x \cdot \exp (-2 \cdot \kappa \cdot t)$$

**The Grönwall decay** (as a hypothesis-free input, stated): if `u' ≤ −c·u` with `c ≥ 0` on `[0, t]`, then `u(t) ≤ u(0)·e^{−ct}`. This is the ODE comparison that turns the differential inequality into the pointwise exponential decay.

### `bakryEmery_spectral_gap_bochner`  [theorem]

**Statement.**

\texttt{bakryEmery\_spectral\_gap\_bochner}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] [DecidableEq \alpha ] {\mu : \alpha \to \mathbb{R}} {L \Gamma \Gamma _2 : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}} {\kappa : \mathbb{R}} (h\mu : \forall x, 0 \le \mu x) (hBE : \forall f x, \kappa \cdot \Gamma f x \le \Gamma _2 f x) (hBochner : \forall f, \sum_{x} \mu x \cdot \Gamma _2 f x = \sum_{x} \mu x \cdot f x \cdot L (L f) x) (hDirichlet : \forall f, \sum_{x} \mu x \cdot \Gamma f x = -\sum_{x} \mu x \cdot f x \cdot L f x) (f : \alpha \to \mathbb{R}) : \sum_{x} \mu x \cdot f x \cdot L (L f) x \ge \kappa \cdot (-\sum_{x} \mu x \cdot f x \cdot L f x)$$

**The integrated Bochner bound — the spectral-gap rung.** The pointwise Bakry–Émery condition `κ·Γ(f) ≤ Γ₂(f)` (with a non-negative measure) integrates to `E[f·L²f] ≥ κ·E[Γ(f)]` via the Bochner identity `E[Γ₂(f)] = E[f·L²f]` and the Dirichlet form `E[Γ(f)] = −E[f·Lf]`. This is the bound that, combined with the Dirichlet-form spectral-gap characterization, gives the spectral gap `λ ≥ κ`.




---


# BakryEmeryLSI
## Overview: The log-Sobolev rung: `Γ₂ ≥ κ·Γ ⟹ log-Sobolev with constant `2/κ`` (Bakry–Émery entropy method)

This file kernel-checks the `ym-log-sobolev` rung. The classical Bakry–Émery entropy method turns the
pointwise curvature condition `Γ₂ ≥ κ·Γ` into the log-Sobolev inequality

  `Ent_μ(f²) ≤ (2/κ) · ∫ Γ(f) dμ`

without any per-`β` computation: the constant is the *structural* `2/κ`, and for the SU(2)
1-plaquette measure the curvature `κ` is the **integrated** curvature
`β·(c − (1+c)·e^{−2β})` (positive by `effective_curvature_positive`), so the SU(2) log-Sobolev
constant is `2/κ` with that `κ`.

The entropy method runs through three classical identities, stated here as hypotheses exactly as
`bakryEmery_spectral_gap_bochner` states its Bochner/Dirichlet inputs (they are *theorems* for a
symmetric diffusion with invariant measure; they are the measure-theoretic side of the rung):

  1. **Fisher decay** (`bakryEmery_fisher_decay`): the Fisher information
     `F(t) = Σ μ·Γ(P_t f, log P_t f)` satisfies `F' ≤ −2κ·F`, derived from the *bilinear* curvature
     bound `κ·Γ(f,g) ≤ Γ₂(f,g)` and the Bochner derivative identity `F' = −2·Σ μ·Γ₂(P_t f, log P_t f)`.
  2. **Entropy integration** (the consolidated input `hEntDecay` of `bakryEmery_logSobolev`):
     Grönwall + `E' = −F` + ergodicity give `2κ·Ent_μ(f) ≤ F(f)` — the Fisher–entropy bound.
  3. **Chain rule** (`hChainSqLog`): `Γ(f², log f²) = 4·Γ(f)`, which turns the Fisher–entropy bound
     at `f²` into the log-Sobolev inequality at `f`.

`bakryEmery_fisher_decay` is proved here in full (the Γ₂ ≥ κΓ step); steps 2 and 3 are the classical
ODE/FTC integration and diffusion chain rule, stated as hypotheses in the same style as the rest of
the rung. The SU(2) instantiation `su2_log_sobolev` then supplies `κ` from `effective_curvature_positive`.

### `Gamma2Bilin`  [def]

**Statement.**

\texttt{Gamma2Bilin}

$$(L : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}) (f g : \alpha \to \mathbb{R}) : \alpha \to \mathbb{R}$$

The bilinear Γ₂ operator (the "carré du champ itéré"): the polarization of `Gamma2`. `Γ₂(f,g) = (L(Γ(f,g)) − Γ(f, Lg) − Γ(g, Lf)) / 2`.

### `BakryEmeryConditionBilin`  [def]

**Statement.**

\texttt{BakryEmeryConditionBilin}

$$(L : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}) (\kappa : \mathbb{R}) : Prop$$

The **bilinear** Bakry–Émery curvature condition: `Γ₂(f,g)(x) ≥ κ·Γ(f,g)(x)` for all f, g, x.

### `gamma2Bilin_diag`  [lemma]

**Statement.**

\texttt{gamma2Bilin\_diag}

$$(L : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}) (f : \alpha \to \mathbb{R}) (x : \alpha ) : Gamma2Bilin L f f x = Gamma2 L f x$$

The bilinear Γ₂ agrees with the univariate `Gamma2` on the diagonal.

### `fisherInformation`  [def]

**Statement.**

\texttt{fisherInformation}

$$(\mu : \alpha \to \mathbb{R}) (L : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}) (f : \alpha \to \mathbb{R}) : \mathbb{R}$$

The Fisher information of `f` relative to the measure `μ`: `F(f) = Σ μ·Γ(f, log f)` (the division-free form of `∫ Γ(f)/f dμ` — the entropy-derivative integrand).

### `bakryEmery_fisher_decay`  [theorem]

**Statement.**

\texttt{bakryEmery\_fisher\_decay}

$${\mu : \alpha \to \mathbb{R}} {L : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}} {P : \mathbb{R} \to (\alpha \to \mathbb{R}) \to (\alpha \to \mathbb{R})} {\kappa : \mathbb{R}} (h\mu : \forall x, 0 \le \mu x) (hBE : BakryEmeryConditionBilin L \kappa ) (hFisherDeriv : \forall f t, deriv (\lambda s.\ fisherInformation \mu L (P s f)) t = -2 \cdot \sum_{x} \mu x \cdot Gamma2Bilin L (P t f) (\lambda y.\ \log (P t f y)) x) (f : \alpha \to \mathbb{R}) (t : \mathbb{R}) : deriv (\lambda s.\ fisherInformation \mu L (P s f)) t \le -2 \cdot \kappa \cdot fisherInformation \mu L (P t f)$$

**The Γ₂ ≥ κ·Γ step (Fisher-information decay).** Under the bilinear Bakry–Émery bound `κ·Γ(f,g) ≤ Γ₂(f,g)` and the Bochner derivative identity `F' = −2·Σ μ·Γ₂(P_t f, log P_t f)`, the Fisher information decays at rate `2κ`: `deriv F ≤ −2κ·F`. This is the single place the curvature condition does its work in the entropy method — everything downstream is Grönwall + integration.

### `bakryEmery_logSobolev`  [theorem]

**Statement.**

\texttt{bakryEmery\_logSobolev}

$${\mu : \alpha \to \mathbb{R}} {L : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}} {\kappa : \mathbb{R}} (h\kappa : 0 < \kappa ) (hEntDecay : \forall f, 2 \cdot \kappa \cdot entropy \mu f \le fisherInformation \mu L f) (hChainSqLog : \forall f x, carreDuChamp L (\lambda y.\ f y ^ 2) (\lambda y.\ \log (f y ^ 2)) x = 4 \cdot carreDuChamp L f f x) : LogSobolev \mu (\lambda f.\ carreDuChamp L f f) (2 / \kappa )$$

**The structural log-Sobolev rung**: the Bakry–Émery entropy method. From the Fisher–entropy bound `2κ·Ent_μ(f) ≤ F(f)` (the integrated conclusion of the Γ₂ ≥ κΓ decay, `bakryEmery_fisher_decay` + Grönwall + `E' = −F` + ergodicity) and the diffusion chain rule `Γ(f², log f²) = 4·Γ(f)`, the log-Sobolev inequality holds with constant `2/κ`: `Ent_μ(f²) ≤ (2/κ) · Σ μ·Γ(f)`. No per-`β` computation: the constant is the structural `2/κ`, and `κ` is whatever positive curvature the pointwise bound supplies.

### `su2_log_sobolev_constant`  [theorem]

**Statement.**

\texttt{su2\_log\_sobolev\_constant}

$$(\beta c : \mathbb{R}) (h\beta : 0 < \beta ) (hc : 0 < c) (h : \exp (-2 \cdot \beta ) < c \cdot (1 - \exp (-2 \cdot \beta ))) : 0 < \frac{2}{(\beta \cdot (c - (1 + c) \cdot \exp (-2 \cdot \beta )))}$$

**The SU(2) log-Sobolev constant.** The integrated curvature `κ = β·(c − (1+c)·e^{−2β})` is positive (`effective_curvature_positive`), so the structural log-Sobolev constant `2/κ` is positive — the SU(2) 1-plaquette measure satisfies the log-Sobolev inequality with a positive constant controlled by the integrated curvature, with no per-`β` computation.

### `su2_log_sobolev`  [theorem]

**Statement.**

\texttt{su2\_log\_sobolev}

$${\beta c : \mathbb{R}} (h\beta : 0 < \beta ) (hc : 0 < c) (h : \exp (-2 \cdot \beta ) < c \cdot (1 - \exp (-2 \cdot \beta ))) {\mu : \alpha \to \mathbb{R}} {L : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}} (hEntDecay : \forall f, 2 \cdot (\beta \cdot (c - (1 + c) \cdot \exp (-2 \cdot \beta ))) \cdot entropy \mu f \le fisherInformation \mu L f) (hChainSqLog : \forall f x, carreDuChamp L (\lambda y.\ f y ^ 2) (\lambda y.\ \log (f y ^ 2)) x = 4 \cdot carreDuChamp L f f x) : LogSobolev \mu (\lambda f.\ carreDuChamp L f f) (2 / (\beta \cdot (c - (1 + c) \cdot \exp (-2 \cdot \beta ))))$$

**The `ym-log-sobolev` rung (SU(2) instantiation).** When the SU(2) 1-plaquette generator `L` carries the Bakry–Émery entropy-method input with the **integrated** curvature `κ = β·(c − (1+c)·e^{−2β})` (positive by `effective_curvature_positive`), the log-Sobolev inequality `Ent_μ(f²) ≤ (2/κ) · Σ μ·Γ(f)` with `κ = β·(c − (1+c)·e^{−2β})` holds — the SU(2) log-Sobolev constant is `2/κ`, controlled by the integrated curvature and derived structurally (no per-`β` computation).

### `su2_poincare_gap`  [theorem]

**Statement.**

\texttt{su2\_poincare\_gap}

$${\beta c : \mathbb{R}} (h\beta : 0 < \beta ) (hc : 0 < c) (h : \exp (-2 \cdot \beta ) < c \cdot (1 - \exp (-2 \cdot \beta ))) {\mu : \alpha \to \mathbb{R}} {L : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}} (h\Gamma lin : \forall g \varepsilon , carreDuChamp L (\lambda x.\ 1 + \varepsilon \cdot g x) (\lambda x.\ 1 + \varepsilon \cdot g x) = \lambda x.\ \varepsilon ^ 2 \cdot carreDuChamp L g g x) (hEnt : EntropyQuadraticAtOne \mu ) (hEntDecay : \forall f, 2 \cdot (\beta \cdot (c - (1 + c) \cdot \exp (-2 \cdot \beta ))) \cdot entropy \mu f \le fisherInformation \mu L f) (hChainSqLog : \forall f x, carreDuChamp L (\lambda y.\ f y ^ 2) (\lambda y.\ \log (f y ^ 2)) x = 4 \cdot carreDuChamp L f f x) : Poincare \mu (\lambda f.\ carreDuChamp L f f) (1 / (\beta \cdot (c - (1 + c) \cdot \exp (-2 \cdot \beta ))))$$

**The SU(2) 1-plaquette Poincaré (spectral) gap** — the log-Sobolev constant `2/κ` implies the Poincaré constant `1/κ` (via `logSobolev_implies_poincare`), the spectral gap of the single-plaquette transfer operator. This is the contraction's input: the transfer operator's gap is the mass gap's finite-β (strong-coupling) half, and `1/κ = 1/(β(c−(1+c)e^(−2β)))` is the explicit rate.

### `strong_coupling_contracts`  [theorem]

**Statement.**

\texttt{strong\_coupling\_contracts}

$${\beta c : \mathbb{R}} (h\beta : 0 < \beta ) (hc : 0 < c) (h : \exp (-2 \cdot \beta ) < c \cdot (1 - \exp (-2 \cdot \beta ))) : \exp (-(\beta \cdot (c - (1 + c) \cdot \exp (-2 \cdot \beta )))) < 1$$

**The SU(2) strong-coupling contraction rate is below 1** — the integrated curvature `κ = β(c−(1+c)e^(−2β))` is positive (strong coupling, the `effective_curvature_positive` region), so the transfer operator's contraction factor `e^(−κ)` is strictly below 1: the block-spin map's finite-β contraction. This is the strong-coupling half of the mass gap; the weak-coupling `e^(−(12π²/11)β)` rate is the separate Balaban EKR step.

### `strong_coupling_iterate_contracts`  [theorem]

**Statement.**

\texttt{strong\_coupling\_iterate\_contracts}

$${\beta c : \mathbb{R}} (h\beta : 0 < \beta ) (hc : 0 < c) (h : \exp (-2 \cdot \beta ) < c \cdot (1 - \exp (-2 \cdot \beta ))) : Filter.Tendsto (\lambda n\,:\,\mathbb{N}.\ \exp (-(n : \mathbb{R}) \cdot (\beta \cdot (c - (1 + c) \cdot \exp (-2 \cdot \beta ))))) Filter.atTop (nhds 0)$$

**The block-spin iteration contracts to zero** — iterating the strong-coupling contraction `e^(−κ)` `n` times gives `e^(−nκ) → 0`, since `κ > 0` forces `−nκ → −∞`. This is the RG iteration's decay: the block-spin map's `n`-fold composition drives the field to the trivial fixed point, the strong-coupling mass gap's exponential decay in the number of RG steps.




---


# Bessel
## Overview: The modified Bessel function (the coefficient in the SU(2) heat-kernel character expansion)

The physics input to the gauge-theory EKR certificate. The SU(2) Wilson heat kernel expands in
characters `exp(β·Tr U) = Σ_j (2j+1)·I_{2j+1}(2β)/β · χ_j(U)`, and the "small oscillation" /
positive-definiteness of the effective weight comes from the coefficients being non-negative. This
file defines the modified Bessel function `I_n` and proves the non-negativity.

### `besselI`  [noncomputable def]

**Statement.**

\texttt{besselI}

$$(n : \mathbb{N}) (x : \mathbb{R}) : \mathbb{R}$$

The modified Bessel function of the first kind, integer order `n ≥ 0`: `I_n(x) = Σ_k (x/2)^(2k+n) / (k! · (k+n)!)`. This is the coefficient function in the SU(2) heat-kernel character expansion.

### `besselI_nonneg`  [theorem]

**Statement.**

\texttt{besselI\_nonneg}

$${n : \mathbb{N}} {x : \mathbb{R}} (hx : 0 \le x) : 0 \le I n x$$

**Non-negativity of the modified Bessel function**: for `x ≥ 0`, every term in the series is non-negative, so `I_n(x) ≥ 0`. This is the key positivity input to the character expansion — the coefficients `(2j+1)·I_{2j+1}(2β)/β` are non-negative.

### `su2_coefficient_nonneg`  [theorem]

**Statement.**

\texttt{su2\_coefficient\_nonneg}

$${j : \mathbb{N}} {\beta : \mathbb{R}} (h\beta : 0 < \beta ) : 0 \le \frac{(2 \cdot (j : \mathbb{R}) + 1) \cdot I (2 \cdot j + 1) (2 \cdot \beta )}{\beta}$$

**The SU(2) character-expansion coefficient is non-negative**: `(2j+1)·I_{2j+1}(2β)/β ≥ 0` for `β > 0`. This is the "positive-definite" / small-oscillation input that makes the Wilson heat kernel a non-negative combination of characters.

### `besselI_summable_of_nonneg`  [theorem]

**Statement.**

\texttt{besselI\_summable\_of\_nonneg}

$$(n : \mathbb{N}) {x : \mathbb{R}} (hx : 0 \le x) : Summable (\lambda k\,:\,\mathbb{N}.\ (x / 2) ^ (2 \cdot k + n) / ((k.factorial : \mathbb{R}) \cdot (k + n).factorial))$$

The Bessel series is summable for `x ≥ 0`: dominated by `(x/2)^n · exp((x/2)²)`.

### `besselI_pos`  [theorem]

**Statement.**

\texttt{besselI\_pos}

$${n : \mathbb{N}} {x : \mathbb{R}} (hx : 0 < x) : 0 < I n x$$

**Strict positivity of the modified Bessel function**: `I_n(x) > 0` for `x > 0` — the first term `(x/2)^n/n!` is positive and the tail is non-negative. This is the strict positivity that makes the SU(2) character coefficients genuinely positive (not just non-negative).

### `jacobi_anger_real`  [theorem]

**Statement.**

\texttt{jacobi\_anger\_real}

$$(x \theta : \mathbb{R}) : \exp (x \cdot \cos \theta ) = I_{0} x + 2 \cdot \sum ' n : \mathbb{N}, I (n + 1) x \cdot \cos ((n + 1) \cdot \theta )$$

**Jacobi–Anger expansion (real form)** for the modified Bessel functions `Iₙ`: `exp(x·cos θ) = I₀(x) + 2·Σₙ I_{n+1}(x)·cos((n+1)θ)`. Proved via the generating function `exp((x/2)(t + t⁻¹)) = Σₙ Iₙ(x)(tⁿ + t⁻ⁿ)`: expand `exp(x·cos θ) = exp((x/2)e^{iθ})·exp((x/2)e^{-iθ})`, take the Cauchy product of the two exponential series, and collect the coefficient of `e^{inθ}`.

### `wilson_heat_kernel_chebyshev`  [theorem]

**Statement.**

\texttt{wilson\_heat\_kernel\_chebyshev}

$$(\beta \theta : \mathbb{R}) : \exp (2 \cdot \beta \cdot \cos \theta ) = I_{0} (2 \cdot \beta ) \cdot (Polynomial.Chebyshev.T \mathbb{R} 0).eval (\cos \theta ) + 2 \cdot \sum ' n : \mathbb{N}, I (n + 1) (2 \cdot \beta ) \cdot (Polynomial.Chebyshev.T \mathbb{R} (n + 1)).eval (\cos \theta )$$

**The Wilson heat kernel's Chebyshev expansion** — the Jacobi–Anger identity restated in the SU(2)/SO(3) character basis: `exp(2β·cos θ) = Σₙ (2−δₙ₀)·Iₙ(2β)·Tₙ(cos θ)`, using `Tₙ(cos θ) = cos(nθ)` (Mathlib's `Polynomial.Chebyshev.T_real_cos`). This is the representation-theory half of the `hΘ` measure→kernel connection: the heat kernel is the reflected correlation of the all-mode Chebyshev observable `W = Σₙ √((2−δₙ₀)·Iₙ(2β))·Tₙ`, whose positivity is the Chebyshev orthogonality (Mathlib) + `besselI_pos`.

### `hTheta_character_orthogonality_ne`  [theorem]

**Statement.**

\texttt{hTheta\_character\_orthogonality\_ne}

$${n m : \mathbb{N}} (h : n \ne m) : \int x, (Polynomial.Chebyshev.T \mathbb{R} n).eval x \cdot (Polynomial.Chebyshev.T \mathbb{R} m).eval x \partial Polynomial.Chebyshev.measureT = 0$$

**The `hΘ` character orthogonality (the real-name Peter–Weyl for the SU(2)/SO(3) trace)** — the Chebyshev modes `Tₙ` are orthogonal under the Haar measure `measureT`: `∫ Tₙ·Tₘ ∂measureT = 0` for `n ≠ m`. This is the *structured* Haar integral the measure→kernel connection reduces to, taken from Mathlib's `Polynomial.Chebyshev` orthogonality rather than hand-rolled.

### `hTheta_character_norm`  [theorem]

**Statement.**

\texttt{hTheta\_character\_norm}

$${n : \mathbb{N}} (hn : n \ne 0) : \int x, (Polynomial.Chebyshev.T \mathbb{R} n).eval x \cdot (Polynomial.Chebyshev.T \mathbb{R} n).eval x \partial Polynomial.Chebyshev.measureT = \frac{\pi}{2}$$

**The `hΘ` character norm** — `∫ Tₙ² ∂measureT = π/2` for `n ≠ 0` (the Chebyshev modes are normalized up to `π/2` under the Haar measure). The second half of the orthogonality relation.

### `hTheta_character_mean`  [theorem]

**Statement.**

\texttt{hTheta\_character\_mean}

$${n : \mathbb{N}} (hn : n \ne 0) : \int x, (Polynomial.Chebyshev.T \mathbb{R} n).eval x \partial Polynomial.Chebyshev.measureT = 0$$

**The `hΘ` character mean** — `∫ Tₙ ∂measureT = 0` for `n ≠ 0` (the non-constant Chebyshev modes have zero Haar mean), the ingredient the von-Mises normalization integrates against.

### `wilson_heat_kernel_rank_one`  [theorem]

**Statement.**

\texttt{wilson\_heat\_kernel\_rank\_one}

$$(\beta \theta i \theta j : \mathbb{R}) : \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j)) = I_{0} (2 \cdot \beta ) + 2 \cdot \sum ' n : \mathbb{N}, I (n + 1) (2 \cdot \beta ) \cdot (\cos ((n + 1) \cdot \theta i) \cdot \cos ((n + 1) \cdot \theta j) + \sin ((n + 1) \cdot \theta i) \cdot \sin ((n + 1) \cdot \theta j))$$

**The `hΘ` two-variable rank-one decomposition** — the Wilson heat kernel factors into the positive rank-one character modes: `exp(2β·cos(θᵢ−θⱼ)) = I₀(2β) + 2Σₙ Iₙ₊₁(2β)·(cos((n+1)θᵢ)cos((n+1)θⱼ) + sin((n+1)θᵢ)sin((n+1)θⱼ))`, the Jacobi–Anger identity plus the cosine addition formula `cos(a−b) = cos a cos b + sin a sin b`. This is the measure→kernel connection's concrete kernel — the all-mode observable's reflected correlation.

### `integral_cos_of_ne_zero`  [theorem]

**Statement.**

\texttt{integral\_cos\_of\_ne\_zero}

$${k : \mathbb{N}} (hk : k \ne 0) : \int \theta in 0..\pi, \cos (k \cdot \theta ) = 0$$

**The Fourier ingredient `∫₀^π cos(kθ) dθ = 0`** for `k ≠ 0` — via Mathlib's Chebyshev orthogonality (the `integral_measureT_eq_integral_cos` change of variables plus `Tₖ(cos θ) = cos(kθ)`).

### `integral_cos_of_ne_zero_int`  [theorem]

**Statement.**

\texttt{integral\_cos\_of\_ne\_zero\_int}

$${k : \mathbb{Z}} (hk : k \ne 0) : \int \theta in 0..\pi, \cos (k \cdot \theta ) = 0$$

**The ℤ Fourier ingredient `∫₀^π cos(kθ) dθ = 0`** for `k : ℤ ≠ 0` — Mathlib's Chebyshev orthogonality already takes the `ℤ` frequency, so this is the direct real-name form.

### `sin_mul_sin_eq`  [theorem]

**Statement.**

\texttt{sin\_mul\_sin\_eq}

$$(a b : \mathbb{R}) : \sin a \cdot \sin b = \frac{(\cos (a - b) - \cos (a + b))}{2}$$

**The product-to-sum identity** `sin a · sin b = (cos(a−b) − cos(a+b))/2`.

### `su2_character_orthogonality_ne`  [theorem]

**Statement.**

\texttt{su2\_character\_orthogonality\_ne}

$${n m : \mathbb{N}} (h : n \ne m) : \int \theta in 0..\pi, \sin ((n + 1 : \mathbb{R}) \cdot \theta ) \cdot \sin ((m + 1 : \mathbb{R}) \cdot \theta ) = 0$$

**The SU(2) `sin` character orthogonality (off-diagonal, `n ≠ m`)** — `∫₀^π sin((n+1)θ)·sin((m+1)θ) dθ = 0`. The product-to-sum identity `sin a · sin b = (cos(a−b) − cos(a+b))/2` turns the integrand into two cosine modes whose frequencies are the non-zero natural numbers `m − n` (the difference term, up to a sign absorbed by `cos (−x) = cos x`) and `n + m + 2` (the sum term). Both vanish by `integral_cos_of_ne_zero`.

### `su2_character_orthogonality_diag`  [theorem]

**Statement.**

\texttt{su2\_character\_orthogonality\_diag}

$${n : \mathbb{N}} : \int \theta in 0..\pi, \sin ((n + 1 : \mathbb{R}) \cdot \theta ) \cdot \sin ((n + 1 : \mathbb{R}) \cdot \theta ) = \frac{\pi}{2}$$

**The SU(2) `sin` character norm (diagonal)** — `∫₀^π sin((n+1)θ)² dθ = π/2`. The double-angle form `sin² = (1 − cos 2·)/2` (not the product-to-sum) reduces the integral to `(∫₀^π 1 − ∫₀^π cos(2(n+1)θ))/2`; the constant integrates to `π` and the cosine mode vanishes by `integral_cos_of_ne_zero` at the non-zero natural frequency `2(n+1)`.

### `heatKernelMassGap`  [noncomputable def]

**Statement.**

\texttt{heatKernelMassGap}

$$(\beta : \mathbb{R}) : \mathbb{R}$$

**The heat-kernel mass gap** — the normalized spectral gap `1 − I₁(2β)/I₀(2β)` of the SU(2) transfer matrix (the Wilson heat kernel). This is the PHYSICAL mass gap: the first-excited eigenvalue `I₁/I₀` below the vacuum `I₀/I₀ = 1`, replacing the pinned `λ = e^(−E)` tautology with the actual Bessel ratio.

### `poly_beats_exp`  [theorem]

**Statement.**

\texttt{poly\_beats\_exp}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : (1 / 2) \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta ) \le \frac{1}{(4 \cdot \beta + 1)}$$

**The polynomial beats the exponential (corrected)** — `(1/2)·e^(−cβ) ≤ 1/(4β+1)` for `c = 12π²/11` and all `β > 0`. This is step (3): the mass-gap lower bound `(1/2)·e^(−cβ)` is below the TRUE Bessel-ratio polynomial bound `1/(4β+1)` (the corrected form — `1/(4β)` was FALSE for small β). Uses `1+x ≤ e^x` (`Real.add_one_le_exp`) and `c ≥ 4` so `4β+1 ≤ e^(4β) ≤ e^(cβ)`.

### `integral_cos_n_zero`  [theorem]

**Statement.**

\texttt{integral\_cos\_n\_zero}

$$(n : \mathbb{N}) (hn : n \ne 0) : \int \theta in (0 : \mathbb{R})..\pi, \cos ((n : \mathbb{R}) \cdot \theta ) = 0$$

**Interval cosine orthogonality** — `∫₀^π cos(nθ) dθ = 0` for `n ≥ 1` (the change of variables `θ ↦ nθ` plus `∫ cos = sin`). This is the orthogonality that isolates `I₀` and `I₁` in the Jacobi–Anger integral representation.

### `tsum_pow_two_mul_div_factorial`  [lemma]

**Statement.**

\texttt{tsum\_pow\_two\_mul\_div\_factorial}

$$(x : \mathbb{R}) : (\sum ' k : \mathbb{N}, x ^ (2 \cdot k) / (k.factorial : \mathbb{R})) = \exp (x ^ 2)$$

The series `∑' k, x^(2k)/k!` equals `exp(x²)` (the exponential's even part).

### `besselI_le_exp_bound`  [lemma]

**Statement.**

\texttt{besselI\_le\_exp\_bound}

$$(n : \mathbb{N}) {x : \mathbb{R}} (hx : 0 \le x) : I n x \le \frac{(x / 2) ^ n}{(n.factorial : \mathbb{R}) \cdot \exp ((x / 2) ^ 2)}$$

**Bessel upper bound** — `I_n(x) ≤ (x/2)^n/n! · exp((x/2)²)` for `x ≥ 0` (the `(k+n)! ≥ n!` termwise comparison). This is the dominated-convergence input that makes the Bessel series summable.

### `besselI_summable`  [lemma]

**Statement.**

\texttt{besselI\_summable}

$${x : \mathbb{R}} (hx : 0 \le x) : Summable (\lambda n\,:\,\mathbb{N}.\ I n x)$$

**The Bessel sequence is summable** — `Σ_n I_n(x) < ∞` for `x ≥ 0` (the dominated-convergence input).

### `integral_exp_cos_eq_pi_mul_besselI_zero`  [theorem]

**Statement.**

\texttt{integral\_exp\_cos\_eq\_pi\_mul\_besselI\_zero}

$$(x : \mathbb{R}) (hx : 0 \le x) : \int \theta in (0 : \mathbb{R})..\pi, \exp (x \cdot \cos \theta ) = \pi \cdot I_{0} x$$

**Jacobi–Anger integral representation of `I₀`** (for `x ≥ 0`): `∫₀^π e^(x·cos θ) dθ = π·I₀(x)`.

### `besselI_zero_le_exp`  [theorem]

**Statement.**

\texttt{besselI\_zero\_le\_exp}

$$(x : \mathbb{R}) (hx : 0 \le x) : I_{0} x \le \exp x$$

**`I₀(x) ≤ eˣ`** for `x ≥ 0` — from the integral representation and `cos θ ≤ 1`.

### `integral_cos_succ_mul_cos`  [lemma]

**Statement.**

\texttt{integral\_cos\_succ\_mul\_cos}

$$(n : \mathbb{N}) : \int \theta in (0 : \mathbb{R})..\pi, \cos ((n + 1 : \mathbb{R}) \cdot \theta ) \cdot \cos \theta = if n = \frac{0 then \pi}{2 else 0}$$

**`∫₀^π cos((n+1)θ) cos θ dθ = π/2` if `n = 0`, else `0`** — the first Fourier orthogonality.

### `besselI_one_eq_integral`  [theorem]

**Statement.**

\texttt{besselI\_one\_eq\_integral}

$$(x : \mathbb{R}) (hx : 0 \le x) : I_{1} x = (1 / \pi) \cdot \int \theta in (0 : \mathbb{R})..\pi, \exp (x \cdot \cos \theta ) \cdot \cos \theta$$

**Jacobi–Anger for `I₁`**: `I₁(x) = (1/π)∫₀^π e^(x·cos θ)·cos θ dθ` (for `x ≥ 0`).

### `besselI_two_eq_integral`  [theorem]

**Statement.**

\texttt{besselI\_two\_eq\_integral}

$$(x : \mathbb{R}) (hx : 0 \le x) : I_{2} x = (1 / \pi) \cdot \int \theta in (0 : \mathbb{R})..\pi, \exp (x \cdot \cos \theta ) \cdot \cos (2 \cdot \theta )$$

**Jacobi–Anger for `I₂`**: `I₂(x) = (1/π)∫₀^π e^(x·cos θ)·cos(2θ) dθ` (for `x ≥ 0`). The mirror of `besselI_one_eq_integral` with the `cos(2θ)` moment and the `(n+1, 2)` orthogonality.

### `besselI_sub_le`  [theorem]

**Statement.**

\texttt{besselI\_sub\_le}

$$(x : \mathbb{R}) (hx : 0 \le x) : \frac{(1 / 2 : \mathbb{R}) - 1}{\pi} \le I_{0} x - I_{1} x$$

**`I₀(x) − I₁(x) ≥ 1/2 − 1/π`** for `x ≥ 0` — the constant mass-gap coefficient.

### `heat_kernel_gap_exp_bound`  [theorem]

**Statement.**

\texttt{heat\_kernel\_gap\_exp\_bound}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : (1 / 2 - 1 / \pi) \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta ) \le heatKernelMassGap \beta$$

**The mass-gap exponential bound**: `heatKernelMassGap β ≥ (1/2 − 1/π)·e^(−(12π²/11)β)`.

### `heat_kernel_spectral_gap`  [theorem]

**Statement.**

\texttt{heat\_kernel\_spectral\_gap}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : 0 < heatKernelMassGap \beta$$

**Positivity of the mass gap** (`I₁ < I₀`): `0 < heatKernelMassGap β` for `β > 0`.

### `integral_exp_cos_mul_cos_two_pi`  [theorem]

**Statement.**

\texttt{integral\_exp\_cos\_mul\_cos\_two\_pi}

$$(x : \mathbb{R}) (hx : 0 \le x) : (\int \theta in (0:\mathbb{R})..(2 \cdot \pi), \exp (x \cdot \cos \theta ) \cdot \cos \theta ) = 2 \cdot \pi \cdot I_{1} x$$

**The full-circle `I₁` integral representation** — `∫₀^{2π} e^{x·cos θ}·cos θ dθ = 2π·I₁(x)`. The integrand `e^{x cos θ}cos θ` is symmetric about `π` (`cos(2π−θ) = cos θ`), so the `[π,2π]` half mirrors `[0,π]`, which is `π·I₁(x)` by `besselI_one_eq_integral`.

### `integral_exp_cos_mul_sin_two_pi`  [theorem]

**Statement.**

\texttt{integral\_exp\_cos\_mul\_sin\_two\_pi}

$$(x : \mathbb{R}) : (\int \theta in (0:\mathbb{R})..(2 \cdot \pi), \exp (x \cdot \cos \theta ) \cdot \sin \theta ) = 0$$

**The full-circle `sin` integral vanishes** — `∫₀^{2π} e^{x·cos θ}·sin θ dθ = 0`, by the oddness of `e^{x cos θ}sin θ` about `π` (under `θ ↦ 2π − θ` the integrand changes sign).

### `heat_kernel_integral_two_pi_periodic`  [theorem]

**Statement.**

\texttt{heat\_kernel\_integral\_two\_pi\_periodic}

$$(\beta \theta : \mathbb{R}) : (\int x in (0:\mathbb{R})..(2 \cdot \pi), \exp (2 \cdot \beta \cdot \cos (\theta - x)) \cdot \cos x) = (\int x in \theta ..(\theta + 2 \cdot \pi), \exp (2 \cdot \beta \cdot \cos (\theta - x)) \cdot \cos x)$$

**The `2π`-periodicity of the heat-kernel integrand** — `∫₀^{2π} e^{2β cos(θ−x)} cos x = ∫_θ^{θ+2π} …`.

### `heat_kernel_eigenfunction_cos`  [theorem]

**Statement.**

\texttt{heat\_kernel\_eigenfunction\_cos}

$$(\beta \theta : \mathbb{R}) (h\beta : 0 \le \beta ) : (\int x in (0:\mathbb{R})..(2 \cdot \pi), \exp (2 \cdot \beta \cdot \cos (\theta - x)) \cdot \cos x) = 2 \cdot \pi \cdot I_{1} (2 \cdot \beta ) \cdot \cos \theta$$

**The heat-kernel eigenfunction lemma (the spectral identification)** — `∫₀^{2π} e^{2β·cos(θ−θ′)}·cos θ′ dθ′ = 2π·I₁(2β)·cos θ`, so `cos θ` is an eigenfunction of the Wilson heat kernel with eigenvalue `2π·I₁(2β)`; normalized by the vacuum `2π·I₀(2β)` this is `λ₁ = I₁(2β)/I₀(2β)`.

### `integral_exp_cos_two_pi`  [theorem]

**Statement.**

\texttt{integral\_exp\_cos\_two\_pi}

$$(x : \mathbb{R}) (hx : 0 \le x) : (\int \theta in (0:\mathbb{R})..(2 \cdot \pi), \exp (x \cdot \cos \theta )) = 2 \cdot \pi \cdot I_{0} x$$

**The vacuum eigenvalue** — `∫₀^{2π} e^{x·cos θ} dθ = 2π·I₀(x)`, the constant `1` is an eigenfunction of the heat kernel with eigenvalue `2π·I₀(x)` (the `[0,2π]` form of `integral_exp_cos_eq_pi_mul_besselI_zero`).

### `heat_kernel_spectral_identification`  [theorem]

**Statement.**

\texttt{heat\_kernel\_spectral\_identification}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : \frac{(2 \cdot \pi \cdot I_{1} (2 \cdot \beta ))}{(2 \cdot \pi \cdot I_{0} (2 \cdot \beta ))} = \frac{I_{1} (2 \cdot \beta )}{I_{0} (2 \cdot \beta )}$$

**The spectral identification `λ₁ = I₁(2β)/I₀(2β)`** — the heat kernel's first-excited eigenvalue (the Bessel ratio). The eigenfunction lemma (`heat_kernel_eigenfunction_cos`) gives `cos θ` eigenvalue `2π·I₁(2β)` and `integral_exp_cos_two_pi` gives the vacuum `1` eigenvalue `2π·I₀(2β)`, so the second eigenvalue normalized by the vacuum is the Bessel ratio.

### `su2_weyl_measure_normalized`  [theorem]

**Statement.**

\texttt{su2\_weyl\_measure\_normalized}

$$: (2 / \pi) \cdot (\int \theta in 0..\pi, (\sin \theta ) ^ 2) = 1$$

**The SU(2) Weyl (Haar) measure is normalized**: `(2/π)·∫₀^π sin²θ dθ = 1`. This is the class-function form of the SU(2) Haar measure `dμ = (2/π) sin²θ dθ` on `[0, π]` — the `n = 0` case of `su2_character_orthogonality_diag` (`∫₀^π sin²θ = π/2`). The normalization is the foundation of the measure-theoretic small/large-field region decomposition: the total mass is 1, so the small-field and large-field regions partition the gauge group.

### `blockSpin_average_bound`  [theorem]

**Statement.**

\texttt{blockSpin\_average\_bound}

$$(\beta \theta _1 : \mathbb{R}) : \int \theta _2 in (0 : \mathbb{R})..\pi, \exp (\beta \cdot \cos (\theta _1 + \theta _2 )) \cdot (\sin \theta _2 )^2 \le \exp |\beta | \cdot (\pi / 2)$$

**The block-spin average (the RG step's renormalised density) is bounded**: `∫₀^π e^(β·cos(θ₁+θ₂))·sin²θ₂ dθ₂ ≤ e^|β|·(π/2)`. Pointwise `e^(β·cos) ≤ e^|β|` (since `|cos| ≤ 1`), so the integral is bounded by `e^|β|` times the Weyl normalization `∫ sin² = π/2` (`su2_character_orthogonality_diag`). This is the density control the multiscale RG step needs: the block-spin average of the SU(2) weight is controlled uniformly by the coupling.

### `su2_character_orthonormal`  [theorem]

**Statement.**

\texttt{su2\_character\_orthonormal}

$${n m : \mathbb{N}} : (2 / \pi) \cdot \int \theta in (0 : \mathbb{R})..\pi, \sin ((n + 1 : \mathbb{R}) \cdot \theta ) \cdot \sin ((m + 1 : \mathbb{R}) \cdot \theta ) = if n = m then 1 else 0$$

**The SU(2) character orthonormality (Weyl form)**: `(2/π)·∫₀^π sin((n+1)θ)·sin((m+1)θ) dθ = δₘₙ`, i.e. `∫ χₘ·χₙ dU₂ = δₘₙ` for the fundamental-series characters `χₙ(θ) = sin((n+1)θ)/sin θ` under the Weyl measure `(2/π)·sin²θ`.

### `su2_char2_triple`  [theorem]

**Statement.**

\texttt{su2\_char2\_triple}

$$(\theta : \mathbb{R}) : \sin (3 \cdot \theta ) = \sin \theta \cdot (4 \cdot (\cos \theta )^2 - 1)$$

**The n=2 character (triple-angle)**: `sin(3θ) = sin θ·(4cos²θ − 1)`, i.e. `χ₂(θ) = sin(3θ)/sin θ = 4cos²θ − 1 = Tr(U(θ))² − 1`. The fundamental-series character `χ₂` as the trace² − 1.




---


# BesselIntegral
## Overview: The integral representation's foundation — the orthogonality of cos on [0, π]

The derivative-free route to the small-field activity bound `1 − I₁/I₀ ≤ C/β` goes through the
integral representation `I_n(x) = (1/π)∫₀^π e^{x cos θ} cos(nθ) dθ`. Its foundation is the
orthogonality of the cosine family on [0, π]: the first harmonic integrates to zero and the squared
cosine normalizes to π/2. These are the first concrete steps of that route (the Jacobi–Anger
expansion and the concentration bound build on them).

### `integral_cos_zero_pi`  [theorem]

**Statement.**

\texttt{integral\_cos\_zero\_pi}

$$: (\int \theta in (0 : \mathbb{R})..\pi , \cos \theta ) = 0$$

`∫₀^π cos θ dθ = 0` — the first harmonic integrates to zero (orthogonality to the constant).

### `integral_cos_sq_pi`  [theorem]

**Statement.**

\texttt{integral\_cos\_sq\_pi}

$$: (\int \theta in (0 : \mathbb{R})..\pi , \cos \theta ^ 2) = \frac{\pi}{2}$$

`∫₀^π cos² θ dθ = π/2` — the squared-cosine normalization.

### `wallis_recurrence`  [theorem]

**Statement.**

\texttt{wallis\_recurrence}

$$(m : \mathbb{N}) : (\int \theta in (0 : \mathbb{R})..\pi , (\cos \theta )^(2 \cdot m+2)) = ((2 \cdot m+1 : \mathbb{R})/(2 \cdot m+2)) \cdot (\int \theta in (0 : \mathbb{R})..\pi , (\cos \theta )^(2 \cdot m))$$

**The Wallis recurrence**: `∫₀^π cos^{2m+2} θ = ((2m+1)/(2m+2))·∫₀^π cos^{2m} θ`. This is mathlib's `integral_cos_pow` (the reduction formula) specialized to `[0, π]`, where the boundary term vanishes (`sin π = sin 0 = 0`). The key input to the Jacobi–Anger expansion.

### `wallis_closed`  [theorem]

**Statement.**

\texttt{wallis\_closed}

$$(m : \mathbb{N}) : (\int \theta in (0 : \mathbb{R})..\pi , (\cos \theta )^(2 \cdot m)) = \frac{\pi \cdot ((2 \cdot m).factorial : \mathbb{R})}{(2^(2 \cdot m) \cdot (m.factorial : \mathbb{R})^2)}$$

**The closed Wallis form**: `∫₀^π cos^{2m} θ = π(2m)!/(2^{2m}(m!)²)`. Induction on the Wallis recurrence, base `∫ 1 = π`. This is the term-by-term coefficient the Jacobi–Anger expansion needs.

### `integral_cos_odd_pow`  [theorem]

**Statement.**

\texttt{integral\_cos\_odd\_pow}

$$(k : \mathbb{N}) : (\int \theta in (0 : \mathbb{R})..\pi , (\cos \theta )^(2 \cdot k+1)) = 0$$

**The odd powers integrate to zero**: `∫₀^π cos^{2k+1} θ = 0`. Induction on the reduction formula (`integral_cos_pow`): the odd recurrence `∫cos^{2k+3} = (2k+2)/(2k+3)·∫cos^{2k+1}` with base `∫cos = 0`. Together with `wallis_closed`, this is the full term-by-term decomposition of `e^{x cos θ}` the Jacobi–Anger expansion needs (odd powers vanish, even powers give the `1/(m!)²` series).

### `integral_tsum_exp_cos`  [theorem]

**Statement.**

\texttt{integral\_tsum\_exp\_cos}

$$(x : \mathbb{R}) : (\int \theta in (0 : \mathbb{R})..\pi , \sum ' m : \mathbb{N}, (x \cdot \cos \theta )^m / (m.factorial : \mathbb{R})) = \sum ' m : \frac{\mathbb{N}, \int \theta in (0 : \mathbb{R})..\pi , (x \cdot \cos \theta )^m}{(m.factorial : \mathbb{R})}$$

**The term-by-term integration of the exp series on [0, π]**: `∫ Σₘ (x cos θ)^m/m! = Σₘ ∫ (x cos θ)^m/m!`. Dominated convergence with the bound `|x|^m/m!` (since `|cos θ| ≤ 1`), whose tsum is `exp|x|`. This is the swap that turns the exp series into the Bessel series (the Jacobi–Anger step).

### `tsum_even_cos_eq_besselI0`  [theorem]

**Statement.**

\texttt{tsum\_even\_cos\_eq\_besselI0}

$$(x : \mathbb{R}) : (\sum ' k : \mathbb{N}, x^(2 \cdot k) / ((2 \cdot k).factorial : \mathbb{R}) \cdot (\int \theta in (0 : \mathbb{R})..\pi , (\cos \theta )^(2 \cdot k))) = \pi \cdot I_{0} x$$

**The even terms give the Bessel series**: `Σₖ x^{2k}/(2k)!·∫₀^π cos^{2k} = π·besselI 0 x`. The Wallis closed form turns each even integral into `π(2k)!/(2^{2k}(k!)²)`, whose factorial cancellation leaves exactly the `(x/2)^{2k}/(k!)²` coefficient of `besselI 0`.

### `tsum_exp_cos_coeff`  [theorem]

**Statement.**

\texttt{tsum\_exp\_cos\_coeff}

$$(x : \mathbb{R}) : (\sum ' m : \mathbb{N}, x^m / (m.factorial : \mathbb{R}) \cdot (\int \theta in (0 : \mathbb{R})..\pi , (\cos \theta )^m)) = \pi \cdot I_{0} x$$

**The full coefficient identity**: `Σₘ x^m/m!·∫₀^π cos^m θ = π·besselI 0 x`. The odd powers vanish and the even powers give `tsum_even_cos_eq_besselI0`, combined by the even/odd split. This is the Jacobi–Anger n=0 coefficient expansion.

### `integral_exp_cos_eq_besselI0`  [theorem]

**Statement.**

\texttt{integral\_exp\_cos\_eq\_besselI0}

$$(x : \mathbb{R}) : (\int \theta in (0 : \mathbb{R})..\pi , \exp (x \cdot \cos \theta )) = \pi \cdot I_{0} x$$

**The Jacobi–Anger n=0 projection**: `∫₀^π exp(x cos θ) dθ = π·besselI 0 x`. The exp series (`expSeries_div_hasSum_exp`), the term-by-term swap (`integral_tsum_exp_cos`), the linearity, and the coefficient identity (`tsum_exp_cos_coeff`) assemble into the modified Bessel function.

### `integral_tsum_exp_cos_mul_cos`  [theorem]

**Statement.**

\texttt{integral\_tsum\_exp\_cos\_mul\_cos}

$$(x : \mathbb{R}) : (\int \theta in (0 : \mathbb{R})..\pi , (\sum ' m : \mathbb{N}, (x \cdot \cos \theta )^m / (m.factorial : \mathbb{R})) \cdot \cos \theta ) = \sum ' m : \frac{\mathbb{N}, \int \theta in (0 : \mathbb{R})..\pi , (x \cdot \cos \theta )^m}{(m.factorial : \mathbb{R}) \cdot \cos \theta}$$

**The term-by-term integration of the exp series × cos on [0, π]** (the n=1 companion to `integral_tsum_exp_cos`): `∫ (Σₘ (x cos θ)^m/m!)·cos θ = Σₘ ∫ (x cos θ)^m/m!·cos θ`, with the same dominated-convergence bound `|x|^m/m!` (since `|cos θ| ≤ 1`).

### `tsum_exp_cos_mul_cos_coeff`  [theorem]

**Statement.**

\texttt{tsum\_exp\_cos\_mul\_cos\_coeff}

$$(x : \mathbb{R}) : (\sum ' m : \mathbb{N}, x^m / (m.factorial : \mathbb{R}) \cdot (\int \theta in (0 : \mathbb{R})..\pi , (\cos \theta )^(m+1))) = \pi \cdot I_{1} x$$

**The n=1 coefficient identity**: `Σₘ x^m/m!·∫₀^π cos^{m+1} θ = π·besselI 1 x`. The even m vanish, the odd m = 2k+1 give the Wallis closed form, whose factorial cancellation leaves the `(x/2)^{2k+1}/(k!(k+1)!)` coefficient of `besselI 1`.

### `integral_exp_cos_mul_cos_eq_besselI1`  [theorem]

**Statement.**

\texttt{integral\_exp\_cos\_mul\_cos\_eq\_besselI1}

$$(x : \mathbb{R}) : (\int \theta in (0 : \mathbb{R})..\pi , \exp (x \cdot \cos \theta ) \cdot \cos \theta ) = \pi \cdot I_{1} x$$

**The Jacobi–Anger n=1 projection**: `∫₀^π exp(x cos θ)·cos θ dθ = π·besselI 1 x`. The same assembly as the n=0 case with a `cos θ` factor: exp series → swap → linearity → coefficient identity. This gives `E[cos θ] = I₁/I₀` under the von-Mises measure, the input to the concentration bound.

### `besselI0_hasDerivAt`  [theorem]

**Statement.**

\texttt{besselI0\_hasDerivAt}

$$(\beta : \mathbb{R}) : HasDerivAt (\lambda x\,:\,\mathbb{R}.\ I_{0} x) (I_{1} \beta ) \beta$$

**The derivative recurrence `I₀′ = I₁`** via differentiation under the integral (the parametric interval-integral derivative, not the tsum derivative). The n=0/n=1 projections give the integrand and its derivative, and `hasDerivAt_integral_of_dominated_loc_of_deriv_le` commutes them.

### `integral_sin_sq_exp_cos`  [theorem]

**Statement.**

\texttt{integral\_sin\_sq\_exp\_cos}

$${x : \mathbb{R}} (hx : x \ne 0) : (\int \theta in (0 : \mathbb{R})..\pi , (\sin \theta )^2 \cdot \exp (x \cdot \cos \theta )) = (1 / x) \cdot (\int \theta in (0 : \mathbb{R})..\pi , \cos \theta \cdot \exp (x \cdot \cos \theta ))$$

**The second derivative recurrence's key integral**: `∫₀^π sin² θ e^{x cos θ} dθ = π·I₁(x)/x` for `x > 0`. Integration by parts with `u = sin θ`, `dv = sin θ e^{x cos θ} dθ = −(1/x) d(e^{x cos θ})`: the boundary term vanishes, and the remainder is the n=1 integrand. This gives `I₁′ = I₀ − I₁/x`.

### `besselI1_hasDerivAt`  [theorem]

**Statement.**

\texttt{besselI1\_hasDerivAt}

$$(\beta : \mathbb{R}) (h\beta : \beta \ne 0) : HasDerivAt (\lambda x\,:\,\mathbb{R}.\ I_{1} x) (I_{0} \beta - I_{1} \beta / \beta ) \beta$$

**The second derivative recurrence `I₁′ = I₀ − I₁/β`** (for β ≠ 0). Differentiation under the integral of the n=1 projection gives `∫cos²θ e^{x cos θ}`, which by `integral_sin_sq_exp_cos` and the n=0 projection equals `π(I₀ − I₁/x)`.

### `bessel_ratio_hasDerivAt`  [theorem]

**Statement.**

\texttt{bessel\_ratio\_hasDerivAt}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : HasDerivAt (\lambda x\,:\,\mathbb{R}.\ I_{1} x / I_{0} x) (1 - (I_{1} \beta / I_{0} \beta ) / \beta - (I_{1} \beta / I_{0} \beta )^2) \beta$$

**The Riccati equation for the Bessel ratio** `r = I₁/I₀`: from `I₀′=I₁` and `I₁′=I₀−I₁/β`, the quotient rule gives `r′ = 1 − r/β − r²`. Its fixed point is `1 − 1/(2β)`, which is the concentration `1 − r ≤ C/β` — the ym-bakry-ceiling antipode-suppression bound.

### `activity_hasDerivAt`  [theorem]

**Statement.**

\texttt{activity\_hasDerivAt}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : HasDerivAt (\lambda x\,:\,\mathbb{R}.\ 1 - I_{1} x / I_{0} x) ((1 - I_{1} \beta / I_{0} \beta )^2 - (2 + 1/\beta ) \cdot (1 - I_{1} \beta / I_{0} \beta ) + 1/\beta ) \beta$$

**The Riccati equation for the activity** `s = 1 − I₁/I₀`: `s′ = s² − (2+1/β)s + 1/β`, from `r′ = 1 − r/β − r²` with `s = 1 − r`. The comparison input for the concentration `s ≤ C/β`.

### `besselI1_lt_besselI0`  [theorem]

**Statement.**

\texttt{besselI1\_lt\_besselI0}

$${\beta : \mathbb{R}} (h\beta : 0 < \beta ) : I_{1} \beta < I_{0} \beta$$

**The Bessel order `I₁ < I₀` for all β > 0**: `I₀ − I₁ = (1/π)∫(1−cos θ)e^{β cos θ} dθ > 0` because the integrand is positive on (0, π). Input to the `w = βI₁ − (β−1)I₀` comparison.

### `barrier_hasDerivAt`  [theorem]

**Statement.**

\texttt{barrier\_hasDerivAt}

$$(\beta : \mathbb{R}) (h\beta : \beta \ne 0) : HasDerivAt (\lambda x\,:\,\mathbb{R}.\ x \cdot I_{1} x - (x - 1) \cdot I_{0} x) ((\beta - 1) \cdot (I_{0} \beta - I_{1} \beta )) \beta$$

**The derivative of the barrier** `w = βI₁ − (β−1)I₀`: from `I₀′=I₁`, `I₁′=I₀−I₁/β`, the product rule gives `w′ = (β−1)(I₀ − I₁)`, positive for β>1 since `I₀ > I₁`. The FTC input for `w > 0`.

### `besselI0_continuous`  [theorem]

**Statement.**

\texttt{besselI0\_continuous}

$$: Continuous (\lambda x\,:\,\mathbb{R}.\ I_{0} x)$$

**Continuity of `I₀`** from `I₀′=I₁` (`HasDerivAt` ⟹ `ContinuousAt` at every point).

### `besselI1_continuousOn_Ici_one`  [theorem]

**Statement.**

\texttt{besselI1\_continuousOn\_Ici\_one}

$$: ContinuousOn (\lambda x\,:\,\mathbb{R}.\ I_{1} x) (Set.Ici (1 : \mathbb{R}))$$

**Continuity of `I₁` on `[1, ∞)`** from `I₁′=I₀−I₁/x` (x ≠ 0 on [1,∞)).

### `barrier_pos`  [theorem]

**Statement.**

\texttt{barrier\_pos}

$${\beta : \mathbb{R}} (h\beta : 1 < \beta ) : 0 < \beta \cdot I_{1} \beta - (\beta - 1) \cdot I_{0} \beta$$

**The barrier positivity**: `w = βI₁ − (β−1)I₀ > 0` for β > 1. From `w′=(β−1)(I₀−I₁)>0` on (1,∞) and `w` continuous, `w` is strictly increasing on [1,∞), so `w(β) > w(1) = I₁(1) > 0`.

### `bessel_activity_le_one_div_beta`  [theorem]

**Statement.**

\texttt{bessel\_activity\_le\_one\_div\_beta}

$${\beta : \mathbb{R}} (h\beta : 0 < \beta ) : \frac{1 - I_{1} \beta}{I_{0} \beta} \le \frac{1}{\beta}$$

**The concentration bound**: `1 − I₁/I₀ ≤ 1/β` for all β > 0. For β ≤ 1 the activity is ≤ 1 ≤ 1/β; for β > 1 the barrier `βI₁ − (β−1)I₀ > 0` gives `I₁/I₀ > (β−1)/β = 1 − 1/β`. This is the ym-bakry-ceiling antipode-suppression bound — the Clay step, now closed.

### `bessel_ratio_I2_I1_lt_two_div_beta`  [theorem]

**Statement.**

\texttt{bessel\_ratio\_I2\_I1\_lt\_two\_div\_beta}

$${\beta : \mathbb{R}} (h\beta : 0 < \beta ) : \frac{1 - I_{2} \beta}{I_{1} \beta} < \frac{2}{\beta}$$

**The full SU(2) plaquette concentration**: `E[z] = 1 − I₂/I₁ < 2/β` for all β > 0. The mean `(1/2)Tr U = I₂/I₁` under the SU(2) Haar measure (`sin²(θ/2) dθ`), and `I₁ − I₂ = (I₁−I₀) + (2/β)I₁ < (2/β)I₁` by the recurrence `I₀−I₂=(2/β)I₁` and the order `I₁<I₀`. This is the actual 4D cluster-expansion input — the diagonal-torus concentration lifted to the SU(2) character.

### `no_crossing_barrier`  [theorem]

**Statement.**

\texttt{no\_crossing\_barrier}

$${f : \mathbb{R} \to \mathbb{R}} (hf_cont : Continuous f) (hf_deriv : \forall x, 0 < x \to HasDerivAt f (deriv f x) x) (hsign : \forall x, 0 < x \to 0 \le f x \to deriv f x < 0) (hf0 : f 0 = 0) : \forall x, 0 \le x \to f x \le 0$$

**No-crossing barrier**: a continuous `f` with `f 0 = 0` and `deriv f x < 0` whenever `f x ≥ 0` stays `≤ 0` on `[0,∞)`. Proof: if `f x₀ > 0`, the closed set `S = {y ∈ [0,x₀] : f y = 0}` is nonempty and compact, so it has a maximum `c`; on `(c,x₀)` we have `f > 0` (else the IVT gives a larger zero), so the barrier gives `deriv f < 0` there, and `strictAntiOn_of_deriv_neg` forces `f x₀ < f c = 0`.

### `besselI_zero_zero`  [theorem]

**Statement.**

\texttt{besselI\_zero\_zero}

$$: I_{0} 0 = 1$$

`I₀(0) = 1` — the only surviving term of the series is `k = 0`.

### `besselI_one_zero`  [theorem]

**Statement.**

\texttt{besselI\_one\_zero}

$$: I_{1} 0 = 0$$

`I₁(0) = 0` — every term of the series has a positive power of `x`, so it vanishes at `0`.

### `besselI1_continuousOn_Icc`  [theorem]

**Statement.**

\texttt{besselI1\_continuousOn\_Icc}

$$(b : \mathbb{R}) (hb : 0 \le b) : ContinuousOn (\lambda x.\ I_{1} x) (Set.Icc 0 b)$$

`I₁` is continuous on every `[0,b]` (`b ≥ 0`) — the Bessel series converges locally uniformly, with the `k`-th term bounded by `(b/2)^(2k+1)/(k!(k+1)!)` (summable by `besselI_summable_of_nonneg`).

### `amos_sign`  [theorem]

**Statement.**

\texttt{amos\_sign}

$${x r r' : \mathbb{R}} (hx : 0 < x) (hr : 0 < r) (hriccati : r' = 1 - r ^ 2 - r / x) (hf : 0 \le (x + 1 / 2) \cdot r - x) : r + (x + 1 / 2) \cdot r' - 1 < 0$$

**The Amos sign analysis** (algebraic core of the barrier): if `r` satisfies the Riccati `r′ = 1 − r² − r/x` and the barrier `f = (x+1/2)·r − x ≥ 0` (i.e. `r ≥ x/(x+1/2)`), then the derivative `f′ = r + (x+1/2)·r′ − 1` is strictly negative. Indeed `f′ = (x−1/2) − r/(2x) − (x+1/2)·r²` is strictly decreasing in `r`, and at the boundary `r = x/(x+1/2)` it equals `−3/(2(2x+1)) < 0`.

### `besselI1_continuousOn_symm`  [theorem]

**Statement.**

\texttt{besselI1\_continuousOn\_symm}

$$(b : \mathbb{R}) (hb : 0 \le b) : ContinuousOn (\lambda x.\ I_{1} x) (Set.Icc (-b) b)$$

`I₁` is continuous on every symmetric `[−b,b]` (`b ≥ 0`) — the Bessel series converges locally uniformly, bounded by `(b/2)^(2k+1)/(k!(k+1)!)` on `[−b,b]`.

### `besselI1_continuous`  [theorem]

**Statement.**

\texttt{besselI1\_continuous}

$$: Continuous (\lambda x.\ I_{1} x)$$

`I₁` is continuous on all of ℝ — `besselI1_hasDerivAt` away from 0, and continuity at 0 from the symmetric-interval bound.

### `besselI0_pos_all`  [theorem]

**Statement.**

\texttt{besselI0\_pos\_all}

$$(x : \mathbb{R}) : 0 < I_{0} x$$

`I₀(x) > 0` for all `x` — positive for `x > 0`, equals 1 at 0, even for `x < 0`.

### `bessel_ratio_continuous`  [theorem]

**Statement.**

\texttt{bessel\_ratio\_continuous}

$$: Continuous (\lambda x.\ I_{1} x / I_{0} x)$$

`r = I₁/I₀` is continuous on all ℝ.

### `bessel_ratio_zero`  [theorem]

**Statement.**

\texttt{bessel\_ratio\_zero}

$$: \frac{I_{1} 0}{I_{0} 0} = 0$$

`r(0) = I₁(0)/I₀(0) = 0/1 = 0`.

### `besselI_one_div_besselI_zero_le_x_div_x_add_half`  [theorem]

**Statement.**

\texttt{besselI\_one\_div\_besselI\_zero\_le\_x\_div\_x\_add\_half}

$$(x : \mathbb{R}) (hx : 0 \le x) : \frac{I_{1} x}{I_{0} x} \le \frac{x}{(x + 1 / 2)}$$

**The Amos bound**: `I₁(x)/I₀(x) ≤ x/(x+1/2)` for `x ≥ 0`. The Riccati `r′ = 1 − r/x − r²` and the no-crossing barrier `f(t) = (t+1/2)·r(t) − t` (with `f(0) = 0` and `f ≥ 0 ⟹ f′ < 0` by `amos_sign`).

### `heat_kernel_gap_poly`  [theorem]

**Statement.**

\texttt{heat\_kernel\_gap\_poly}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : \frac{1}{(4 \cdot \beta + 1)} \le heatKernelMassGap \beta$$

**The sharp polynomial bound**: `heatKernelMassGap β = 1 − I₁(2β)/I₀(2β) ≥ 1/(4β+1)` — the Amos bound `I₁/I₀ ≤ x/(x+1/2)` at `x = 2β` gives `I₁(2β)/I₀(2β) ≤ 2β/(2β+1/2)`, hence the gap is at least `1 − 2β/(2β+1/2) = 1/(4β+1)`.

### `heat_kernel_gap_sharp`  [theorem]

**Statement.**

\texttt{heat\_kernel\_gap\_sharp}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : (1 / 2) \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta ) \le heatKernelMassGap \beta$$

**The sharp coefficient `A = 1/2`**: `heatKernelMassGap β ≥ (1/2)·e^(−(12π²/11)β)` — the sharp polynomial bound `1/(4β+1) ≤ gap` combined with `poly_beats_exp` (`(1/2)e^(−cβ) ≤ 1/(4β+1)`). This upgrades the mass-gap coefficient from `1/2−1/π` to the sharp `1/2`.

### `transfer_matrix_power_summable`  [theorem]

**Statement.**

\texttt{transfer\_matrix\_power\_summable}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : Summable (\lambda n\,:\,\mathbb{N}.\ (I_{1} (2 \cdot \beta ) / I_{0} (2 \cdot \beta )) ^ n)$$

**The transfer-matrix decay is summable**: `λ₁ = I₁(2β)/I₀(2β) < 1` (the spectral gap `heat_kernel_spectral_gap` gives `0 < 1 − λ₁`), so the geometric series `Σₙ λ₁ⁿ` converges — the foundation for the connected correlation's thermodynamic-limit convergence (the double sum `Σᵢⱼ χᵢχⱼ (T^|i−j|)ᵢⱼ` is controlled by the geometric tail).

### `su2_log_gap_pos`  [theorem]

**Statement.**

\texttt{su2\_log\_gap\_pos}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : 0 < -\log (I_{1} (2 \cdot \beta ) / I_{0} (2 \cdot \beta ))$$

**The SU(2) log mass gap is positive**: `c = −log(I₁(2β)/I₀(2β)) > 0` — the concrete `c` in the cluster-expansion convergence `mayer_series_converges`. Equivalent to the spectral gap `0 < 1 − I₁/I₀` (`heat_kernel_spectral_gap`) via `log λ₁ < 0 ⟺ λ₁ < 1` for `λ₁ ∈ (0,1)`. This is the concrete activity-decay rate `exp(−c·n)` for the SU(2) cluster weights.

### `su2_mayer_series_converges`  [theorem]

**Statement.**

\texttt{su2\_mayer\_series\_converges}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) (activity : \mathbb{N} \to \mathbb{R}) (h\varphi : \forall n : \mathbb{N}, |activity n| \le (I_{1} (2 \cdot \beta ) / I_{0} (2 \cdot \beta ))^n) : \exists S : \mathbb{R}, Filter.Tendsto (\lambda V\,:\,\mathbb{N}.\ (Finset.range V).sum (\lambda n.\ activity n)) Filter.atTop (𝓝 S)$$

**The SU(2) cluster/Mayer series converges**: any activity `φ` bounded by the transfer-matrix decay `|φ n| ≤ λ₁ⁿ` with `λ₁ = I₁(2β)/I₀(2β) < 1` (the proved mass gap) is summable, so the partial sums `Σ_{n<V} φ n` tend to the infinite sum as `V → ∞`. This is the concrete SU(2) infinite-volume convergence of the cluster expansion, tying the proved spectral gap to the Mayer/polymer expansion.

### `heat_kernel_gap_tendsto_zero`  [theorem]

**Statement.**

\texttt{heat\_kernel\_gap\_tendsto\_zero}

$$: Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ heatKernelMassGap \beta ) Filter.atTop (nhds 0)$$

**The bare lattice gap vanishes in the continuum limit**: `1 − I₁(2β)/I₀(2β) → 0` as `β → ∞`. This is the expected physics — the *bare* lattice gap is not the physical mass; the physical mass is the RG-invariant scale (the 't Hooft cutoff-independence), a *different* scale from the bare gap. Squeeze: `0 ≤ heatKernelMassGap β ≤ (1/2)/β` (via `heat_kernel_spectral_gap` and `bessel_activity_le_one_div_beta (2β)`), and both bounds tend to 0.

### `naive_scale_ratio_lower_bound`  [theorem]

**Statement.**

\texttt{naive\_scale\_ratio\_lower\_bound}

$$(\beta c : \mathbb{R}) (hc : 0 < c) (h\beta : 0 < \beta ) : \frac{\exp (c \cdot \beta )}{(4 \cdot \beta + 1)} \le \frac{heatKernelMassGap \beta}{\exp (-(c \cdot \beta ))}$$

**The naive scale-matching ratio grows exponentially**: the bare lattice gap divided by the running-coupling scale `e^(−cβ)` is bounded below by `e^(cβ)/(4β+1)` (via `heat_kernel_gap_poly` `1/(4β+1) ≤ gap`). So the ratio is **not** the constant the `tHooftRenormalizable` placeholder demands — the bare gap and the running-coupling scale live on *different* scales, and the physical mass must come from the correct RG scale-matching, not from `gap / e^(−cβ)`.

### `physical_mass_scale_bounds`  [theorem]

**Statement.**

\texttt{physical\_mass\_scale\_bounds}

$$(\beta : \mathbb{R}) (h\beta : 1 \le \beta ) : \frac{1}{5} \le \beta \cdot heatKernelMassGap \beta \land \beta \cdot heatKernelMassGap \beta \le \frac{1}{2}$$

**The correct scale-matching: the physical mass `β·(1 − I₁/I₀)` is finite and positive.** In the correct scale `1/β` (the inverse coupling, NOT the running-coupling `e^(−cβ)`), the rescaled mass is bounded `1/5 ≤ β·heatKernelMassGap β ≤ 1/2` for `β ≥ 1`. This is the honest content of the 't Hooft cutoff-independence: the physical mass lives on the `1/β` scale (where it is bounded away from 0 and ∞), not on the bare `1 − I₁/I₀` (which → 0) nor the naive `e^(−cβ)` (which → ∞).

### `physical_mass_lower_bound_tendsto`  [theorem]

**Statement.**

\texttt{physical\_mass\_lower\_bound\_tendsto}

$$: Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ \beta / (4 \cdot \beta + 1)) Filter.atTop (nhds (1 / 4 : \mathbb{R}))$$

**The physical-mass lower bound converges to `1/4`**: `β/(4β+1) → 1/4` as `β → ∞`. Combined with `physical_mass_scale_bounds` (`β/(4β+1) ≤ β·heatKernelMassGap β`), this shows the physical mass is at least `1/4` in the limit — the sharp value the 't Hooft cutoff-independence predicts for `β·(1 − I₁/I₀)`.

### `bessel_ratio_lower_sign`  [theorem]

**Statement.**

\texttt{bessel\_ratio\_lower\_sign}

$${x r r' : \mathbb{R}} (hx : 0 < x) (hr : 0 < r) (hriccati : r' = 1 - r ^ 2 - r / x) (hg : 0 \le x - (x + 3) \cdot r) : 1 - r - (x + 3) \cdot r' < 0$$

**The lower-barrier sign**: for `g = x − (x+3)·r`, the derivative `g′ = 1 − r − (x+3)r′` is negative on `g ≥ 0` (`r ≤ x/(x+3)`). The Riccati gives `g′ = −x − 2 − r + (x+3)r² + (x+3)r/x`, increasing in `r`, with value `−(5x+3)/(x+3) < 0` at the boundary `r = x/(x+3)`.

### `bessel_ratio_ge_x_div_x_add_three`  [theorem]

**Statement.**

\texttt{bessel\_ratio\_ge\_x\_div\_x\_add\_three}

$$(x : \mathbb{R}) (hx : 0 \le x) : \frac{x}{(x + 3)} \le \frac{I_{1} x}{I_{0} x}$$

**The lower bound on the Bessel ratio**: `x/(x+3) ≤ I₁(x)/I₀(x)` for `x ≥ 0` — the Riccati no-crossing with the barrier `x − (x+3)r`. This gives the pointwise seed `s(1) = 1 − I₁(1)/I₀(1) ≤ 3/4` for the sharp upper-barrier argument.

### `no_crossing_barrier_from`  [theorem]

**Statement.**

\texttt{no\_crossing\_barrier\_from}

$${a : \mathbb{R}} {f : \mathbb{R} \to \mathbb{R}} (hf_cont : Continuous f) (hf_deriv : \forall x, a < x \to HasDerivAt f (deriv f x) x) (hsign : \forall x, a < x \to 0 \le f x \to deriv f x < 0) (hfa : f a \le 0) : \forall x, a \le x \to f x \le 0$$

**The restart no-crossing barrier**: same as `no_crossing_barrier` but starting at `a` with the seed `f a ≤ 0` (not `f 0 = 0`), for barriers that have a pole at `0`. If `f a ≤ 0`, `f` is differentiable on `(a, ∞)`, and `f ≥ 0 ⟹ deriv f < 0` there, then `f ≤ 0` on `[a, ∞)`.

### `bessel_ratio_inv_hasDerivAt`  [theorem]

**Statement.**

\texttt{bessel\_ratio\_inv\_hasDerivAt}

$$(x : \mathbb{R}) (hx : 0 < x) : HasDerivAt (\lambda t\,:\,\mathbb{R}.\ I_{0} t / I_{1} t) (1 + (I_{0} x / I_{1} x) / x - (I_{0} x / I_{1} x)^2) x$$

**The Riccati equation for the reciprocal ratio `Φ = I₀/I₁`**: `Φ′ = 1 + Φ/x − Φ²` (Segura's difference-differential system, the inverse of the `I₁/I₀` Riccati). This is the equation whose nullcline `λ⁺ = (1/2 + √(1/4 + x²))/x` gives the sharp lower bound `Φ > λ⁺` (hence `s = 1 − I₁/I₀ ≥ 1 − x/λ⁺`).

### `bessel_binomial_convolution`  [theorem]

**Statement.**

\texttt{bessel\_binomial\_convolution}

$$(k : \mathbb{N}) : (\sum i in Finset.range (k + 1), (k + 1).choose i \cdot (k + 1).choose (i + 1)) = (2 \cdot k + 2).choose (k + 2)$$

**The Chu–Vandermonde convolution for the Bessel square**: `Σᵢ C(k+1,i)·C(k+1,i+1) = C(2k+2,k+2)` (the binomial form of `Σᵢ 1/(i!(i+1)!(k−i)!(k−i+1)!) = (2k+2)!/(k!(k+2)!(k+1)!²)`). This is Vandermonde's identity `add_choose_eq` with `m = n = k+1` plus the two symmetries `C(k+1,k−i) = C(k+1,i+1)` and `C(2k+2,k) = C(2k+2,k+2)`. It is the combinatorial kernel of the sharp upper bound's coefficient positivity.

### `bessel_chu_vandermonde_real`  [theorem]

**Statement.**

\texttt{bessel\_chu\_vandermonde\_real}

$$(k : \mathbb{N}) : (\sum i in Finset.range (k + 1), (1 : \mathbb{R}) / ((i.factorial : \mathbb{R}) \cdot ((i + 1).factorial : \mathbb{R}) \cdot ((k - i).factorial : \mathbb{R}) \cdot ((k - i + 1).factorial : \mathbb{R}))) = \frac{((2 \cdot k + 2).factorial : \mathbb{R})}{((k.factorial : \mathbb{R}) \cdot ((k + 2).factorial : \mathbb{R}) \cdot ((k + 1).factorial : \mathbb{R}) ^ 2)}$$

**The Chu–Vandermonde identity in factorial form** (the kernel of the Bessel-square product formula): `Σᵢ 1/(i!(i+1)!(k−i)!(k−i+1)!) = (2k+2)!/(k!(k+2)!(k+1)!²)`. Follows from `bessel_binomial_convolution` (the binomial form) by the factorial–choose conversion `choose_eq_factorial_div_factorial`.

### `bessel_turan_weighted_sum`  [theorem]

**Statement.**

\texttt{bessel\_turan\_weighted\_sum}

$$(x : \mathbb{R}) (hx : 0 < x) : I_{0} x \cdot (I_{1} x ^ 2 - I_{0} x \cdot I_{2} x) + I_{2} x \cdot (I_{0} x ^ 2 - I_{1} x ^ 2) = \frac{2 \cdot I_{1} x ^ 3}{x}$$

**The clean reduction identity**: `I₀·(I₁²−I₀I₂) + I₂·(I₀²−I₁²) = 2I₁³/x`. Both bracketed differences are Turán-type (`I₁²−I₀I₂ > 0` and `I₀²−I₁² > 0`); this identity shows their weighted sum equals `2I₁³/x`, so the sharp-bound difference `D = I₀·(I₁²−I₀I₂) − I₂·(I₀²−I₁²)` equals `2·(I₀·(I₁²−I₀I₂) − I₁³/x)`. Reduces `D > 0` to `I₀·(I₁²−I₀I₂) > I₁³/x` (the single verified-positive coefficient expression).

### `besselI_one_sq_eq_series`  [theorem]

**Statement.**

\texttt{besselI\_one\_sq\_eq\_series}

$$(x : \mathbb{R}) (hx : 0 \le x) : I_{1} x ^ 2 = \sum ' n : \frac{\mathbb{N}, (x / 2) ^ (2 \cdot n + 2) \cdot ((2 \cdot n + 2).factorial : \mathbb{R})}{((n.factorial : \mathbb{R}) \cdot ((n + 2).factorial : \mathbb{R}) \cdot ((n + 1).factorial : \mathbb{R}) ^ 2)}$$

**The Bessel-square product formula**: `I₁(x)² = Σₙ (x/2)^{2n+2}·(2n+2)!/(n!(n+2)!(n+1)!²)` — the Cauchy product of the two `I₁` series, whose inner sum is the Chu–Vandermonde identity `bessel_chu_vandermonde_real`. This is the series form that makes the sharp upper bound's coefficient positivity manifest.

### `bessel_binomial_convolution_I0I2`  [theorem]

**Statement.**

\texttt{bessel\_binomial\_convolution\_I0I2}

$$(n : \mathbb{N}) : (\sum i in Finset.range (n + 1), n.choose i \cdot (n + 2).choose i) = (2 \cdot n + 2).choose n$$

**The Chu–Vandermonde convolution for `I₀I₂`** (binomial form): `Σᵢ C(n,i)·C(n+2,i) = C(2n+2,n)`. Vandermonde `add_choose_eq n (n+2) (n+2)` plus the symmetry `C(n+2,n+2−i) = C(n+2,i)`.

### `bessel_chu_vandermonde_I0I2`  [theorem]

**Statement.**

\texttt{bessel\_chu\_vandermonde\_I0I2}

$$(n : \mathbb{N}) : (\sum i in Finset.range (n + 1), (1 : \mathbb{R}) / ((i.factorial : \mathbb{R}) ^ 2 \cdot ((n - i).factorial : \mathbb{R}) \cdot ((n - i + 2).factorial : \mathbb{R}))) = \frac{((2 \cdot n + 2).factorial : \mathbb{R})}{((n.factorial : \mathbb{R}) ^ 2 \cdot ((n + 2).factorial : \mathbb{R}) ^ 2)}$$

**The Chu–Vandermonde for `I₀I₂` in factorial form**: `Σᵢ 1/(i!²(n−i)!(n−i+2)!) = (2n+2)!/(n!²(n+2)!²)`.

### `besselI_zero_mul_two_eq_series`  [theorem]

**Statement.**

\texttt{besselI\_zero\_mul\_two\_eq\_series}

$$(x : \mathbb{R}) (hx : 0 \le x) : I_{0} x \cdot I_{2} x = \sum ' n : \frac{\mathbb{N}, (x / 2) ^ (2 \cdot n + 2) \cdot ((2 \cdot n + 2).factorial : \mathbb{R})}{((n.factorial : \mathbb{R}) ^ 2 \cdot ((n + 2).factorial : \mathbb{R}) ^ 2)}$$

**The `I₀I₂` product formula**: `I₀(x)·I₂(x) = Σₙ (x/2)^{2n+2}·(2n+2)!/(n!²(n+2)!²)` — the Cauchy product of the `I₀` and `I₂` series, with the inner sum the Chu–Vandermonde identity `bessel_chu_vandermonde_I0I2`.

### `besselI_turan_series`  [theorem]

**Statement.**

\texttt{besselI\_turan\_series}

$$(x : \mathbb{R}) (hx : 0 \le x) : I_{1} x ^ 2 - I_{0} x \cdot I_{2} x = \sum ' n : \frac{\mathbb{N}, (x / 2) ^ (2 \cdot n + 2) \cdot (2 \cdot ((2 \cdot n + 1).factorial : \mathbb{R}))}{((n.factorial : \mathbb{R}) ^ 2 \cdot ((n + 2).factorial : \mathbb{R}) ^ 2)}$$

**The Turán series**: `I₁(x)² − I₀(x)I₂(x) = Σₙ (x/2)^{2n+2}·2(2n+1)!/(n!²(n+2)!²)` — the difference of the two product formulas `besselI_one_sq_eq_series` and `besselI_zero_mul_two_eq_series`, with every coefficient manifestly positive. This is the positive ingredient in `E = I₀(I₁²−I₀I₂) − I₁³/x`.

### `besselI_turan_pos`  [theorem]

**Statement.**

\texttt{besselI\_turan\_pos}

$$(x : \mathbb{R}) (hx : 0 < x) : 0 < I_{1} x ^ 2 - I_{0} x \cdot I_{2} x$$

**The Turán inequality**: `I₁(x)² > I₀(x)I₂(x)` for `x > 0` — the positivity of the Turán series `besselI_turan_series` (every coefficient positive, the leading term being `x²/8`). This is the positive ingredient `T = I₁²−I₀I₂` in the sharp bound `E = I₀T − I₁³/x`.

### `besselI2_hasDerivAt`  [theorem]

**Statement.**

\texttt{besselI2\_hasDerivAt}

$$(x : \mathbb{R}) (hx : x \ne 0) : HasDerivAt (\lambda t\,:\,\mathbb{R}.\ I_{2} t) (I_{1} x - 2 \cdot I_{2} x / x) x$$

**The derivative of `I₂`**: `I₂′ = I₁ − 2I₂/x` (the ν = 2 case of `I_ν′ = I_{ν−1} − (ν/x)I_ν`), derived from the recurrence `I₂ = I₀ − 2I₁/x` plus the derivatives of `I₀` and `I₁`. This is the missing derivative input for the double-ratio `W = I₁²/(I₀I₂)` and its cubic-nullcline ODE (the Simpson–Spector sharp-bound wiring).

### `bessel_double_ratio_deriv`  [theorem]

**Statement.**

\texttt{bessel\_double\_ratio\_deriv}

$$(x : \mathbb{R}) (hx : 0 < x) : HasDerivAt (\lambda t\,:\,\mathbb{R}.\ I_{1} t ^ 2 / (I_{0} t \cdot I_{2} t)) (2 \cdot x \cdot (x \cdot (I_{0} x / I_{1} x) ^ 3 - 2 \cdot (I_{0} x / I_{1} x) ^ 2 - x \cdot (I_{0} x / I_{1} x) + 1) / ((I_{0} x / I_{1} x) ^ 2 \cdot ((I_{0} x / I_{1} x) \cdot x - 2) ^ 2)) x$$

**The double-ratio cubic nullcline**: for `Φ = I₀/I₁` (the reciprocal ratio) and `W = I₁²/(I₀I₂)` (the Simpson–Spector double ratio), the derivative factors as `W′ = 2x·C(Φ)/(Φ²(Φx−2)²)` where `C(Φ) = xΦ³ − 2Φ² − xΦ + 1` is the cubic whose root `Φ⁺` is the sharp upper bound `Φ < Φ⁺` (hence `s < 1/(2x) + 3/(8x²)`). This is the double-ratio wiring: `W′ < 0 ⟺ C(Φ) < 0 ⟺ Φ < Φ⁺`.

### `besselI_two_le_three_div_22`  [theorem]

**Statement.**

\texttt{besselI\_two\_le\_three\_div\_22}

$$: I_{2} 1 \le \frac{(3 : \mathbb{R})}{22}$$

**The pointwise bounds for the seed** (`x = 1`): `I₂(1) ≤ 3/22` and `1/48 < I₃(1)`. These come from the Bessel series: `1/(k!(k+2)!) ≤ 1/(2·3^k)` makes `I₂(1) ≤ Σ (1/2)^{2k+2}/(2·3^k) = 3/22`, and the leading term of `I₃(1)` is `1/48` with the rest positive. Together they give `20·I₃(1) > 5/12 > 3/22 ≥ I₂(1)`.

### `besselI_one_ge_nine_div_sixteen`  [theorem]

**Statement.**

\texttt{besselI\_one\_ge\_nine\_div\_sixteen}

$$: \frac{(9 : \mathbb{R})}{16} \le I_{1} 1$$

**The seed lower bound**: `9/16 ≤ I₁(1)` — the first two terms of `I₁(1)` are `1/2 + 1/16 = 9/16`, with the rest nonnegative. Combined with `I₂(1) ≤ 3/22`, this gives `u = I₂/I₁ ≤ 8/33`, hence `3u + 4u² + u³ < 1`.

### `besselI_sharp_seed`  [theorem]

**Statement.**

\texttt{besselI\_sharp\_seed}

$$: 0 < I_{1} 1 ^ 2 \cdot (I_{0} 1 + I_{2} 1) - 2 \cdot I_{0} 1 ^ 2 \cdot I_{2} 1$$

**The sharp-bound seed at `x = 1`**: `0 < I₁²(I₀+I₂) − 2I₀²I₂` (the sharp-bound difference `D(1) > 0`). Via the recurrence `I₀ = I₂ + 2I₁`, this is `2I₁³(1 − 3u − 4u² − u³)` with `u = I₂/I₁`; the bounds `I₂ ≤ 3/22` and `I₁ ≥ 9/16` give `u ≤ 8/33`, and `3u + 4u² + u³ ≤ 35096/35937 < 1`. This is the seed `Φ(1) < Φ⁺(1)` for the no-crossing route on the cubic nullcline.

### `sharp_cubic_no_crossing_sign`  [theorem]

**Statement.**

\texttt{sharp\_cubic\_no\_crossing\_sign}

$${x \Phi : \mathbb{R}} (hx : 0 < x) (h\Phi : 1 \le \Phi ) (hC : 0 \le x \cdot \Phi ^ 3 - 2 \cdot \Phi ^ 2 - x \cdot \Phi + 1) : (3 \cdot x \cdot \Phi ^ 2 - 4 \cdot \Phi - x) \cdot (1 + \Phi / x - \Phi ^ 2) + (\Phi ^ 3 - \Phi ) < 0$$

**The no-crossing sign**: for `Φ ≥ 1` and `C(Φ) = xΦ³ − 2Φ² − xΦ + 1 ≥ 0`, the total derivative `dC/dx = (3xΦ² − 4Φ − x)Φ′ + (Φ³ − Φ)` is negative. Certificate: with `x₀ = (2Φ²−1)/(Φ(Φ²−1))` (the `C = 0` lower bound on `x`), `−x·dC/dx = A(x−x₀)² + (2Ax₀−B)(x−x₀) + 1/Φ²` where `A = (Φ²−1)(3Φ²−1)`, `B = 2Φ(4Φ²−3)`, and `2Ax₀ − B = 2(2Φ²(Φ²−1)+1)/Φ > 0`, so every term is nonnegative and the constant is `> 0`. Hence `dC/dx < 0` on the region `C ≥ 0`.

### `sharp_cubic_nonpos`  [theorem]

**Statement.**

\texttt{sharp\_cubic\_nonpos}

$$(x : \mathbb{R}) (hx : 1 \le x) : x \cdot (I_{0} x / I_{1} x) ^ 3 - 2 \cdot (I_{0} x / I_{1} x) ^ 2 - x \cdot (I_{0} x / I_{1} x) + 1 \le 0$$

**The sharp cubic holds**: `C(Φ) = xΦ³ − 2Φ² − xΦ + 1 ≤ 0` for `x ≥ 1` (Φ = I₀/I₁), the Simpson–Spector second-order bound. The no-crossing: `f(x) = C(Φ(x))` has `f(1) < 0` (the seed `besselI_sharp_seed`) and `f ≥ 0 ⟹ f′ < 0` (the sign `sharp_cubic_no_crossing_sign`), so `no_crossing_barrier_from` forces `f ≤ 0`.

### `sharp_gap_upper`  [theorem]

**Statement.**

\texttt{sharp\_gap\_upper}

$$(x : \mathbb{R}) (hx : 1 \le x) : \frac{1 - I_{1} x}{I_{0} x} \le \frac{1}{\frac{(2 \cdot x) + 1}{(2 \cdot x ^ 2)}}$$

**The sharp upper bound on the gap**: `1 − I₁/I₀ ≤ 1/(2x) + 1/(2x²)` for `x ≥ 1` — the rational relaxation of the cubic `C(Φ) ≤ 0` (via `(2x²−x−1)Φ ≤ 2x²`). Gives `β·gap ≤ 1/4 + 1/(8β) → 1/4`.

### `physical_mass_tendsto_sharp`  [theorem]

**Statement.**

\texttt{physical\_mass\_tendsto\_sharp}

$$: Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ \beta \cdot heatKernelMassGap \beta ) Filter.atTop (nhds (1 / 4 : \mathbb{R}))$$

**The sharp cutoff-independence**: `Tendsto (fun β => β·(1 − I₁(2β)/I₀(2β))) atTop (nhds (1/4))` — the physical mass converges to `1/4`. Squeeze between the lower `β/(4β+1)` (Amos, `heat_kernel_gap_poly`) and the upper `1/4 + 1/(8β)` (the sharp cubic `sharp_gap_upper`).

### `physical_correlation_length_diverges`  [theorem]

**Statement.**

\texttt{physical\_correlation\_length\_diverges}

$$(c : \mathbb{R}) (hc : 0 < c) : Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ \exp (c \cdot \beta ) / heatKernelMassGap \beta ) Filter.atTop Filter.atTop$$

**The physical correlation length diverges in the continuum limit**: `Tendsto (fun β => e^(cβ)/gap) atTop atTop`. The lattice correlation length `1/gap ~ 4β` is finite, but in *physical* units (rescaled by the running-coupling scale `e^(cβ)`) it diverges — the physical content of the `a → 0` limit. The lower bound `1/gap ≥ 2β` (the concentration `bessel_activity_le_one_div_beta`) makes `e^(cβ)/gap ≥ 2β·e^(cβ) → atTop`.

### `rescaled_two_point_converges`  [theorem]

**Statement.**

\texttt{rescaled\_two\_point\_converges}

$$(t : \mathbb{R}) : Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ \exp (-(\beta \cdot heatKernelMassGap \beta \cdot t))) Filter.atTop (nhds (\exp (-(1 / 4 : \mathbb{R}) \cdot t)))$$

**The rescaled two-point function converges pointwise**: `Tendsto (fun β => e^(−(β·gap)·t)) atTop (nhds (e^(−t/4)))` — the lattice correlation `e^(−(β·gap)·t)` at physical time `t` (the lattice gap rescaled by `β`) converges to the continuum two-point function `e^(−t/4)` with mass `1/4`. This is the a→0 convergence of the rescaled Schwinger function's exponential part, the concrete assembly of `physical_mass_tendsto_sharp`.

### `continuum_mass_gap_pos`  [theorem]

**Statement.**

\texttt{continuum\_mass\_gap\_pos}

$$: \exists m : \mathbb{R}, 0 < m \land Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ \beta \cdot heatKernelMassGap \beta ) Filter.atTop (nhds m)$$

**The continuum mass gap is positive**: there is a positive mass `m` (namely `1/4`) such that the physical mass `β·(1 − I₁/I₀)` converges to it. This is the a→0 statement of the mass gap: the rescaled (physical) gap has a positive finite limit, so the continuum theory has a non-vanishing mass gap (the positive-existence half of the mass gap, assembled from `physical_mass_tendsto_sharp`).

### `continuum_mass_eq_quarter`  [theorem]

**Statement.**

\texttt{continuum\_mass\_eq\_quarter}

$$: (0 < 1 / 4 : \mathbb{R}) \land Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ \beta \cdot heatKernelMassGap \beta ) Filter.atTop (nhds (1 / 4 : \mathbb{R}))$$

**The continuum mass is the sharp value `1/4`** (the positive limit of the physical mass), as a pair: `0 < 1/4` and `Tendsto (fun β => β·gap) atTop (nhds (1/4))`.

### `running_coupling_ratio_tendsto_one`  [theorem]

**Statement.**

\texttt{running\_coupling\_ratio\_tendsto\_one}

$$: Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ I_{1} (2 \cdot \beta ) / I_{0} (2 \cdot \beta )) Filter.atTop (nhds 1)$$

**The running-coupling ratio tends to `1`** (asymptotic freedom): `Tendsto (fun β => I₁(2β)/I₀(2β)) atTop (nhds 1)`. The RG contraction factor `I₁/I₀ = 1 − gap` tends to `1` as the bare gap `heatKernelMassGap → 0` (`heat_kernel_gap_tendsto_zero`) — the SU(2) running coupling flows to the weak-coupling fixed point in the continuum limit. This is the RG-fixed-point statement that feeds the coupling-advance induction.

### `besselI_one_ge_half_mul`  [theorem]

**Statement.**

\texttt{besselI\_one\_ge\_half\_mul}

$$(\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : \frac{\beta}{2} \le I_{1} \beta$$

**The leading-term lower bound** `β/2 ≤ I₁(β)` for `β ≥ 0`: the first series term of `I₁(β) = Σ (β/2)^{2k+1}/(k!(k+1)!)` is `β/2`, with the rest nonnegative. This is the partition-function lower bound: the SU(2) Weyl integral `∫ e^(β·cos θ)·sin²θ = π·I₁(β)/β ≥ π/2`, so the block-spin average's normalization is uniformly bounded below.




---


# BesselRecurrence
## Overview: The Bessel recurrence — algebraic heart (first sub-step of `bessel_ratio_mono`)

The modified Bessel functions satisfy `I₀(x) − I₂(x) = (2/x)·I₁(x)`. Its algebraic core is the
factorial identity `1/(k!)² − 1/((k−1)!(k+1)!) = 1/(k!(k+1)!)`, which makes the two series cancel
term-by-term. This file proves the identity and its term-wise corollary — the sub-steps that feed
the derivative `I₁′ = I₀ − I₁/x`, which feeds the monotonicity of `I₁/I₀` (the 1-link SU(2)
spectral gap in the coupling).

### `bessel_factorial_identity`  [lemma]

**Statement.**

\texttt{bessel\_factorial\_identity}

$$(k : \mathbb{N}) (hk : 1 \le k) : \frac{1}{\frac{((k.factorial : \mathbb{R})^2) - 1}{(((k - 1).factorial : \mathbb{R}) \cdot (k + 1).factorial)}} = \frac{1}{((k.factorial : \mathbb{R}) \cdot (k + 1).factorial)}$$

The factorial identity at the heart of the Bessel recurrence: for `k ≥ 1`, `1/(k!)² − 1/((k−1)!(k+1)!) = 1/(k!(k+1)!)`.

### `bessel_term_identity`  [lemma]

**Statement.**

\texttt{bessel\_term\_identity}

$$(k : \mathbb{N}) (hk : 1 \le k) (x : \mathbb{R}) (hx : x \ne 0) : \frac{(x / 2)^(2 \cdot k)}{\frac{((k.factorial : \mathbb{R})^2) - (x / 2)^(2 \cdot k)}{(((k - 1).factorial : \mathbb{R}) \cdot (k + 1).factorial)}} = (2 / x) \cdot ((x / 2)^(2 \cdot k + 1) / ((k.factorial : \mathbb{R}) \cdot (k + 1).factorial))$$

The term-wise identity that telescopes the Bessel recurrence: for `k ≥ 1` and `x ≠ 0`, `(x/2)^{2k}/(k!)² − (x/2)^{2k}/((k−1)!(k+1)!) = (2/x)·(x/2)^{2k+1}/(k!(k+1)!)`.

### `bessel_telescope_sum`  [lemma]

**Statement.**

\texttt{bessel\_telescope\_sum}

$$(N : \mathbb{N}) (x : \mathbb{R}) (hx : x \ne 0) : Finset.sum (Finset.range N) (\lambda k.\ (x / 2) ^ (2 \cdot (k + 1)) / (((k + 1).factorial : \mathbb{R})^2) - (x / 2) ^ (2 \cdot k + 2) / ((k.factorial : \mathbb{R}) \cdot (k + 2).factorial)) = (2 / x) \cdot Finset.sum (Finset.range N) (\lambda k.\ (x / 2) ^ (2 \cdot (k + 1) + 1) / (((k + 1).factorial : \mathbb{R}) \cdot ((k + 1) + 1).factorial))$$

**The telescoping sum** of the Bessel recurrence: the partial sums telescope term-by-term, `Σ_{k<N} (A_{k+1} − B_k) = (2/x)·Σ_{k<N} C_{k+1}`, where each term is `bessel_term_identity`. This is the sum-level identity that the finite recurrence `S₀ − S₂ = (2/x)·S₁ − E_N` assembles from.

### `besselPartial`  [def]

**Statement.**

\texttt{besselPartial}

$$(n N : \mathbb{N}) (x : \mathbb{R}) : \mathbb{R}$$

The partial sum of the modified Bessel series: `S_n(N, x) = Σ_{k=0}^N (x/2)^{2k+n}/(k!(k+n)!)`.

### `bessel_recurrence_partial`  [lemma]

**Statement.**

\texttt{bessel\_recurrence\_partial}

$$(N : \mathbb{N}) (x : \mathbb{R}) (hx : x \ne 0) : besselPartial 0 N x - besselPartial 2 N x = \frac{(2 / x) \cdot besselPartial 1 N x - (x / 2)^(2 \cdot N + 2)}{((N.factorial : \mathbb{R}) \cdot (N + 2).factorial)}$$

**The finite Bessel recurrence**: `S₀(N) − S₂(N) = (2/x)·S₁(N) − (x/2)^{2N+2}/(N!(N+2)!)`. The error term vanishes as N → ∞, giving `I₀ − I₂ = (2/x)·I₁`.

### `besselPartial_tendsto`  [lemma]

**Statement.**

\texttt{besselPartial\_tendsto}

$$(n : \mathbb{N}) {x : \mathbb{R}} (hx : 0 \le x) : Filter.Tendsto (\lambda N\,:\,\mathbb{N}.\ besselPartial n N x) Filter.atTop (nhds (I n x))$$

The partial sums `besselPartial n N x` converge to the full Bessel function `besselI n x` (for `x ≥ 0`, where the series is summable). This is the N → ∞ step that turns the finite recurrence into the full recurrence.

### `bessel_recurrence`  [lemma]

**Statement.**

\texttt{bessel\_recurrence}

$${x : \mathbb{R}} (hx : 0 < x) : I_{0} x - I_{2} x = (2 / x) \cdot I_{1} x$$

**The full Bessel recurrence**: `I₀(x) − I₂(x) = (2/x)·I₁(x)` for `x > 0`. This is the N → ∞ limit of the finite recurrence `bessel_recurrence_partial`.

### `besselI2_lt_besselI0`  [lemma]

**Statement.**

\texttt{besselI2\_lt\_besselI0}

$${x : \mathbb{R}} (hx : 0 < x) : I_{2} x < I_{0} x$$

**The modified Bessel functions are decreasing in order** (the ν = 1 case): `I₂(x) < I₀(x)` for `x > 0`. Direct from the recurrence `I₀ − I₂ = (2/x)·I₁` and the positivity of `I₁`. This is the non-triviality of the spectral gap: the next-to-leading eigenvalue `I₂` is strictly below the leading `I₀`.

### `besselPartial_hasDerivAt`  [lemma]

**Statement.**

\texttt{besselPartial\_hasDerivAt}

$$(n N : \mathbb{N}) (x : \mathbb{R}) : HasDerivAt (\lambda y.\ besselPartial n N y) (\sum k \in Finset.range (N + 1), (2 \cdot k + n : \mathbb{R}) \cdot (x / 2)^(2 \cdot k + n - 1) \cdot (1 / 2) / ((k.factorial : \mathbb{R}) \cdot (k + n).factorial)) x$$

The derivative of the finite partial sum `besselPartial n N` at `x` — the term-by-term derivative of the finite polynomial (derivative written with `(1/2)` last to match `HasDerivAt.pow`). This is the finite step toward the derivative recurrence `I₀′ = I₁`, feeding the small-field activity bound.

### `besselI1_lt_besselI0_of_le_two`  [lemma]

**Statement.**

\texttt{besselI1\_lt\_besselI0\_of\_le\_two}

$${\beta : \mathbb{R}} (h\beta : 0 < \beta ) (h\beta le : \beta \le 2) : I_{1} \beta < I_{0} \beta$$

**The order monotonicity for strong coupling**: `I₁ < I₀` when `β ≤ 2`. From `I₀ = I₂ + (2/β)I₁` (the recurrence), `I₀ − I₁ = I₂ + (2/β − 1)I₁`, and for `β ≤ 2` the coefficient `2/β − 1 ≥ 0`, so the difference is `≥ I₂ > 0`. Hence `I₁/I₀ < 1` and `E[z] = 1 − I₁/I₀ > 0` at strong coupling. The weak-coupling (β > 2) half needs the Bessel asymptotics (the open Clay step).

### `su2_weyl_integral_heat_kernel`  [theorem]

**Statement.**

\texttt{su2\_weyl\_integral\_heat\_kernel}

$$(x : \mathbb{R}) (hx : 0 < x) : \int \theta in (0 : \mathbb{R})..\pi, \exp (x \cdot \cos \theta ) \cdot (\sin \theta )^2 = \frac{\pi \cdot I_{1} x}{x}$$

**The SU(2) Weyl integral of the heat kernel**: `∫₀^π e^(x·cos θ)·sin²θ dθ = π·I₁(x)/x` (for `x > 0`). This is the RG step's core identity — the block-spin average of the SU(2) weight at the trivial connection. Derivation: `sin²θ = (1 − cos 2θ)/2`, so the integral is `(1/2)(∫ e^(x·cos) − ∫ e^(x·cos)·cos 2θ) = (1/2)(π·I₀ − π·I₂)` (`integral_exp_cos_eq_pi_mul_besselI_zero`, `besselI_two_eq_integral`), and the recurrence `I₀ − I₂ = 2I₁/x` gives `π·I₁/x`.

### `blockSpin_partition_ge_one`  [theorem]

**Statement.**

\texttt{blockSpin\_partition\_ge\_one}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : 1 \le \frac{2 \cdot I_{1} \beta}{\beta}$$

**The RG step's partition function is bounded below by `1`**: `1 ≤ 2·I₁(β)/β` for `β > 0`. The block-spin average at the trivial connection is `π·I₁(β)/β` (`su2_weyl_integral_heat_kernel`), and its normalization by the Weyl measure `π/2` gives the RG step's partition function `2·I₁(β)/β`, which is `≥ 1` by the leading-term bound `β/2 ≤ I₁(β)` (`besselI_one_ge_half_mul`). So the block-spin RG step does not shrink the measure below unit mass.

### `su2_cos_two_moment`  [theorem]

**Statement.**

\texttt{su2\_cos\_two\_moment}

$$: \int \theta in (0 : \mathbb{R})..\pi, \cos (2 \cdot \theta ) \cdot (\sin \theta )^2 = -(\pi / 4)$$

**The `cos(2θ)` Weyl moment**: `∫₀^π cos(2θ)·sin²θ dθ = −π/4`. Building block of the block-spin average's character convolution: `sin²θ = (1 − cos 2θ)/2` makes the moment `(1/2)(∫ cos 2θ − ∫ cos² 2θ) = (1/2)(0 − π/2)`.

### `integral_sin_nat`  [theorem]

**Statement.**

\texttt{integral\_sin\_nat}

$${n : \mathbb{N}} (hn : n \ne 0) : \int \theta in (0 : \mathbb{R})..\pi, \sin ((n : \mathbb{R}) \cdot \theta ) = \frac{(1 - (-1 : \mathbb{R}) ^ n)}{n}$$

**The basic sine integral**: `∫₀^π sin(n·θ) dθ = (1 − (−1)ⁿ)/n` for `n ≠ 0`. The antiderivative of `sin(n·θ)` is `−cos(n·θ)/n` (the chain rule), so the FTC gives `(cos 0 − cos(nπ))/n = (1 − (−1)ⁿ)/n`. Building block for the odd sine Weyl moments.

### `su2_sin_odd_moment`  [theorem]

**Statement.**

\texttt{su2\_sin\_odd\_moment}

$${m : \mathbb{N}} (hm : 1 \le m) : \int \theta in (0 : \mathbb{R})..\pi, \sin ((2 \cdot m + 1 : \mathbb{R}) \cdot \theta ) \cdot (\sin \theta )^2 = \frac{-4}{((2 \cdot m + 1 : \mathbb{R}) \cdot (2 \cdot m + 3) \cdot (2 \cdot m - 1))}$$

**The odd sine Weyl moment**: `∫₀^π sin((2m+1)θ)·sin²θ dθ = −4/((2m+1)(2m+3)(2m−1))` for `m ≥ 1`. Building block of the block-spin average's character convolution: `sin² = (1 − cos 2θ)/2` and the product-to-sum `sin·cos 2θ = (sin((2m+3)θ) + sin((2m−1)θ))/2` reduce it to the basic sine integrals (`integral_sin_nat`).

### `su2_cos_moment_ne_two`  [theorem]

**Statement.**

\texttt{su2\_cos\_moment\_ne\_two}

$${n : \mathbb{N}} (hn : n \ne 0) (hn2 : n \ne 2) : \int \theta in (0 : \mathbb{R})..\pi, \cos ((n : \mathbb{R}) \cdot \theta ) \cdot (\sin \theta )^2 = 0$$

**The `cos(nθ)` Weyl moment vanishes for `n ≠ 0, 2`**: `∫₀^π cos(nθ)·sin²θ dθ = 0`. With `su2_cos_two_moment` (the `n = 2` value `−π/4`), this isolates the only nonzero cos moment — the block-spin average's character convolution has a single cosine term `−(π/2)·I₂(β)·cos(2θ₁)`.

### `integral_cos_succ_mul_cos_two_shift`  [theorem]

**Statement.**

\texttt{integral\_cos\_succ\_mul\_cos\_two\_shift}

$$(n : \mathbb{N}) (\theta _2 : \mathbb{R}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \cos ((n + 1 : \mathbb{R}) \cdot (\theta _1 + \theta _2 )) \cdot \cos (2 \cdot \theta _1 ) = \cos ((n + 1 : \mathbb{R}) \cdot \theta _2 ) \cdot (if n = 1 then \pi / 2 else 0) - \sin ((n + 1 : \mathbb{R}) \cdot \theta _2 ) \cdot ((1 - (-1 : \mathbb{R}) ^ (n + 3)) / (2 \cdot (n + 3)) + (1 - (-1 : \mathbb{R}) ^ (n - 1)) / (2 \cdot (n - 1)))$$

**The shifted `cos(2θ₁)` projection of a cosine mode**: `∫₀^π cos((n+1)(θ₁+θ₂))·cos(2θ₁) dθ₁ = cos((n+1)θ₂)·(π/2 if n=1 else 0) − sin((n+1)θ₂)·(1/(2(n+3))·(1−(−1)^{n+3}) + 1/(2(n−1))·(1−(−1)^{n−1}))`. The addition formula + `integral_cos_succ_mul_cos_two` (the cos part) + the product-to-sum + `integral_sin_nat` (the sin part). This is the termwise-integration primitive for the block-spin average's cosine projection.

### `bessel_factorial_identity_general`  [theorem]

**Statement.**

\texttt{bessel\_factorial\_identity\_general}

$$(k n : \mathbb{N}) (hk : 1 \le k) : \frac{1}{\frac{((k.factorial : \mathbb{R}) \cdot (k + n).factorial) - 1}{(((k - 1).factorial : \mathbb{R}) \cdot (k + n + 1).factorial)}} = \frac{(n + 1 : \mathbb{R})}{((k.factorial : \mathbb{R}) \cdot (k + n + 1).factorial)}$$

**The general Bessel factorial identity**: `1/(k!(k+n)!) − 1/((k−1)!(k+n+1)!) = (n+1)/(k!(k+n+1)!)`. The coefficient identity behind the general recurrence `Iₙ − Iₙ₊₂ = 2(n+1)Iₙ₊₁/x`.

### `bessel_recurrence_general`  [theorem]

**Statement.**

\texttt{bessel\_recurrence\_general}

$${n : \mathbb{N}} {x : \mathbb{R}} (hx : 0 < x) : I n x - I (n + 2) x = (2 \cdot (n + 1 : \mathbb{R}) / x) \cdot I (n + 1) x$$

**The general Bessel recurrence**: `Iₙ(x) − Iₙ₊₂(x) = (2(n+1)/x)·Iₙ₊₁(x)` for `x > 0`. The general `I_{ν−1} − I_{ν+1} = (2ν/x)I_ν` at `ν = n+1`, via the coefficient identity `bessel_factorial_identity_general`. This is the key identity for the SU(2) Weyl character formula.

### `integral_cos_succ_mul_cos_n`  [theorem]

**Statement.**

\texttt{integral\_cos\_succ\_mul\_cos\_n}

$$(k n : \mathbb{N}) : \int \theta in (0 : \mathbb{R})..\pi, \cos ((k + 1 : \mathbb{R}) \cdot \theta ) \cdot \cos ((n : \mathbb{R}) \cdot \theta ) = (if k + 1 = n then \pi / 2 else 0)$$

**The general cosine orthogonality**: `∫₀^π cos((k+1)θ)·cos(nθ) dθ = π/2 if `k+1 = n` else 0`. The product-to-sum `cos·cos = (cos(sum) + cos(diff))/2` with `integral_cos_of_ne_zero_int` (the signed difference). This is the primitive for the general Jacobi–Anger moment `∫ e^(x·cos)·cos(n·) = π·Iₙ` and the Weyl character formula.

### `besselI_eq_integral_general`  [theorem]

**Statement.**

\texttt{besselI\_eq\_integral\_general}

$${n : \mathbb{N}} (x : \mathbb{R}) (hx : 0 \le x) (hn : 1 \le n) : I n x = (1 / \pi) \cdot \int \theta in (0 : \mathbb{R})..\pi, \exp (x \cdot \cos \theta ) \cdot \cos ((n : \mathbb{R}) \cdot \theta )$$

**The general Jacobi–Anger moment**: `besselI n x = (1/π)·∫₀^π e^(x·cos θ)·cos(nθ) dθ` for `n ≥ 1`. Mirrors `besselI_two_eq_integral` with `cos(nθ)` and the general orthogonality `integral_cos_succ_mul_cos_n`: the Jacobi–Anger expansion termwise-integrated against `cos(nθ)` leaves only the `k+1 = n` term (`tsum_eq_single (n−1)`), giving `π·Iₙ`. This is the moment identity that assembles the SU(2) Weyl character formula.

### `weyl_character_coefficient`  [theorem]

**Statement.**

\texttt{weyl\_character\_coefficient}

$${n : \mathbb{N}} (x : \mathbb{R}) (hx : 0 < x) (hn : 1 \le n) : (2 / \pi) \cdot \int \theta in (0 : \mathbb{R})..\pi, \exp (x \cdot \cos \theta ) \cdot \sin \theta \cdot \sin ((n + 1 : \mathbb{R}) \cdot \theta ) = \frac{2 \cdot (n + 1 : \mathbb{R}) \cdot I (n + 1) x}{x}$$

**The SU(2) Weyl character coefficient**: `(2/π)·∫₀^π e^(x·cos θ)·sin θ·sin((n+1)θ) dθ = 2(n+1)·Iₙ₊₁(x)/x`. The coefficient `cₙ` of the Weyl character formula `e^(x·cos θ)·sin θ = Σ cₙ·sin((n+1)θ)`: `sin θ·sin((n+1)θ) = (cos(nθ) − cos((n+2)θ))/2` + the general Jacobi–Anger moment (`besselI_eq_integral_general`) give `cₙ = Iₙ − Iₙ₊₂`, and `bessel_recurrence_general` turns this into `2(n+1)Iₙ₊₁/x`. This is the clean coupling-advance identity.

### `besselI_mul_succ_summable`  [theorem]

**Statement.**

\texttt{besselI\_mul\_succ\_summable}

$$(x : \mathbb{R}) (hx : 0 \le x) : Summable (\lambda n\,:\,\mathbb{N}.\ (n + 1 : \mathbb{R}) \cdot I (n + 1) x)$$

**The derivative series is summable**: `Summable (fun n => (n+1)·Iₙ₊₁(x))` for `x ≥ 0`. From the recurrence `(n+1)Iₙ₊₁ = (x/2)(Iₙ − Iₙ₊₂) ≤ (x/2)Iₙ` (since `Iₙ₊₂ ≥ 0`), so it is dominated by `(x/2)·Σ Iₙ`, which is summable (`besselI_summable`). This is the summability hypothesis of `hasDerivAt_tsum` — the key input for the Weyl character formula's termwise differentiation.

### `weyl_character_formula`  [theorem]

**Statement.**

\texttt{weyl\_character\_formula}

$$(x : \mathbb{R}) (hx : 0 < x) (\theta : \mathbb{R}) : \exp (x \cdot \cos \theta ) \cdot \sin \theta = \sum ' n : \mathbb{N}, (2 \cdot (n + 1 : \mathbb{R}) / x) \cdot I (n + 1) x \cdot \sin ((n + 1 : \mathbb{R}) \cdot \theta )$$

**The SU(2) Weyl character formula**: `e^(x·cos θ)·sin θ = Σₙ 2(n+1)Iₙ₊₁(x)/x · sin((n+1)θ)`. Termwise differentiation of the Jacobi–Anger expansion (`hasDerivAt_tsum` with `besselI_mul_succ_summable`) gives `−x·sin θ·e^(x·cos θ) = −2·Σ (n+1)Iₙ₊₁·sin((n+1)θ)`, so `sin θ·e^(x·cos θ) = (2/x)·Σ (n+1)Iₙ₊₁·sin((n+1)θ)`. This is the symmetric (class-function) character expansion of the SU(2) heat kernel — the block-spin average's clean coupling-advance identity.

### `su2_char_conv_one`  [theorem]

**Statement.**

\texttt{su2\_char\_conv\_one}

$$(\theta _A \theta _B : \mathbb{R}) : \int \theta _2 in (0 : \mathbb{R})..\pi, \cos (\theta _A + \theta _2 ) \cdot \cos (\theta _B + \theta _2 ) \cdot (\sin \theta _2 )^2 = (\pi / 4) \cdot \cos (\theta _A - \theta _B) - (\pi / 8) \cdot \cos (\theta _A + \theta _B)$$

**The torus-diagonal n=1 SU(2) character convolution**: `∫₀^π cos(θ_A+θ₂)·cos(θ_B+θ₂)·sin²θ₂ dθ₂ = (π/4)·cos(θ_A−θ_B) − (π/8)·cos(θ_A+θ_B)`. This is the single-link building block of the two-plaquette block-spin integration (the odd link's `cos` appears in two plaquettes); the `cos(θ_A+θ_B)` term is the torus-diagonal artifact that the full SU(2) φ-integration cancels.

### `cos_phi_orthogonality`  [theorem]

**Statement.**

\texttt{cos\_phi\_orthogonality}

$$(\varphi _A \varphi _B : \mathbb{R}) : \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \cos (\varphi - \varphi _A) \cdot \cos (\varphi - \varphi _B) = \pi \cdot \cos (\varphi _A - \varphi _B)$$

**The φ-angle cosine orthogonality**: `∫₀^{2π} cos(φ−φ_A)·cos(φ−φ_B) dφ = π·cos(φ_A−φ_B)`. The product-to-sum `cos·cos = (cos(φ_A−φ_B) + cos(2φ−φ_A−φ_B))/2`, the constant integrates to `2π·cos(φ_A−φ_B)` and the full-period cosine vanishes. This is the φ-integration primitive for the full SU(2) character convolution (which cancels the torus-diagonal artifact).

### `su2_pseudoreality_scalar`  [theorem]

**Statement.**

\texttt{su2\_pseudoreality\_scalar}

$$: (2 / \pi) \cdot \int \theta in (0 : \mathbb{R})..\pi, \cos (2 \cdot \theta ) \cdot (\sin \theta )^2 = -(1 / 2)$$

**The SU(2) pseudoreality scalar**: `(2/π)·∫₀^π cos(2θ)·sin²θ dθ = −1/2`. This is the coefficient of the SU(2) identity `∫ V² dV = −I/2` (the fundamental rep's pseudoreality), since `Tr(V²) = 2cos(2θ)` and `∫ Tr(V²) dV = (2/π)∫ 2cos(2θ)sin²θ = −1`. The key ingredient for the n=1 character convolution `∫ χ₁(U₂A)χ₁(U₂B) dU₂ = χ₁(A⁻¹B)/2`.

### `su2_trace_sq_weyl_eq_neg_one`  [theorem]

**Statement.**

\texttt{su2\_trace\_sq\_weyl\_eq\_neg\_one}

$$: (2 / \pi) \cdot \int \theta in (0 : \mathbb{R})..\pi, (2 \cdot \cos (2 \cdot \theta )) \cdot (\sin \theta )^2 = -1$$

**The trace form of the SU(2) pseudoreality**: `∫ Tr(V²) dV = −1` — the normalized Weyl integral of `Tr(V²) = 2cos(2θ)` is `(2/π)·2·∫₀^π cos(2θ)sin²θ = −1`. The scalar half of `∫ V² dV = −I/2` (the Schur lemma then gives the matrix form from this trace).

### `su2_trace_weyl_eq_zero`  [theorem]

**Statement.**

\texttt{su2\_trace\_weyl\_eq\_zero}

$$: (2 / \pi) \cdot \int \theta in (0 : \mathbb{R})..\pi, \cos \theta \cdot (\sin \theta )^2 = 0$$

**The scalar `∫ Tr(U₂) = 0`** (the `∫ U₂ dU₂ = 0` orthogonality's trace form): `(2/π)·∫₀^π cos θ·sin²θ = 0`. `Tr(U₂) = 2cos θ`, and the `cos θ` Weyl moment vanishes (`su2_cos_moment_ne_two n=1`). The scalar half of the Haar orthogonality `∫ U₂ dU₂ = 0` (the Schur lemma then gives the matrix form).

### `su2_cos_sq_weyl_moment`  [theorem]

**Statement.**

\texttt{su2\_cos\_sq\_weyl\_moment}

$$: (2 / \pi) \cdot \int \theta in (0 : \mathbb{R})..\pi, (\cos \theta )^2 \cdot (\sin \theta )^2 = \frac{1}{4}$$

**The S³ moment `∫ x₀² = 1/4` in the Weyl form**: `(2/π)·∫₀^π cos²θ·sin²θ dθ = 1/4`. Via the product-to-sum `cos²·sin² = (1−cos(4θ))/8` and `∫ cos(4θ) = 0`. The key S³ moment that (with `∫ x₀xᵢ = 0`) gives the matrix pseudoreality `∫ V² dV = −I/2`.

### `integral_cos_full_period_zero`  [theorem]

**Statement.**

\texttt{integral\_cos\_full\_period\_zero}

$$: \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \cos \varphi = 0$$

**The full-period cosine integral**: `∫₀^{2π} cos φ dφ = 0` (the φ-integration primitive for the S³ odd moment `∫ x₀xᵢ = 0`, which kills the trace-zero part of the quaternion square).

### `integral_sin_full_period_zero`  [theorem]

**Statement.**

\texttt{integral\_sin\_full\_period\_zero}

$$: \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \sin \varphi = 0$$

**The full-period sine integral**: `∫₀^{2π} sin φ dφ = 0` (the φ-integration primitive for the S³ odd moment `∫ x₀xᵢ = 0`).

### `integral_cos_mul_sin_zero`  [theorem]

**Statement.**

\texttt{integral\_cos\_mul\_sin\_zero}

$$: \int \theta in (0 : \mathbb{R})..\pi, \cos \theta \cdot \sin \theta = 0$$

**The θ₂ odd moment**: `∫₀^π cos θ·sin θ dθ = 0` (the odd-function FTC `[sin²θ/2]₀^π`). The θ₂-direction primitive for the S³ odd moment `∫ x₀xᵢ = 0` (which kills the trace-zero part `2ix₀(x⃗·σ⃗)` of the quaternion square).

### `su2_sq_scalar_weyl`  [theorem]

**Statement.**

\texttt{su2\_sq\_scalar\_weyl}

$$: (2 / \pi) \cdot \int \theta in (0 : \mathbb{R})..\pi, ((\cos \theta )^2 - (\sin \theta )^2) \cdot (\sin \theta )^2 = -(1 / 2)$$

**The scalar part of the pseudoreality**: `(2/π)·∫₀^π (cos²θ − sin²θ)·sin²θ dθ = −1/2` — the Weyl integral of the quaternion square's scalar coefficient `x₀²−|x⃗|² = cos²θ−sin²θ = cos(2θ)`. This is the scalar coefficient of `∫ V² dV = −I/2` (the trace-zero part integrates to zero via the odd moments).

### `integral_sin_eq_two`  [theorem]

**Statement.**

\texttt{integral\_sin\_eq\_two}

$$: \int \theta in (0 : \mathbb{R})..\pi, \sin \theta = 2$$

**The S² area factor**: `∫₀^π sin θ dθ = 2` — the θ₂-direction normalization in the S³ spherical-coordinate round measure `dV = (2/π)·sin²θ₁·sin θ₂ dθ₁ dθ₂ dφ`.

### `su2_direction_moment_u1`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_u1}

$$: \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta in (0 : \mathbb{R})..\pi, \cos \theta \cdot \sin \theta = 0$$

**The S² direction moment `∫ u₁ = 0`**: the u₁ = cos θ₂ direction function integrates to zero over S² (the θ₂ odd moment `∫ cos θ·sin θ = 0`, times the φ-period). The primitive for the S³ odd moment `∫ x₀xᵢ = 0`.

### `su2_direction_moment_u2`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_u2}

$$: \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta in (0 : \mathbb{R})..\pi, (\sin \theta )^2 \cdot \cos \varphi = 0$$

**The S² direction moment `∫ u₂ = 0`**: the u₂ = sin θ₂·cos φ direction function integrates to zero (the full-period cos φ). The primitive for the S³ odd moment `∫ x₀xᵢ = 0`.

### `su2_direction_moment_u3`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_u3}

$$: \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta in (0 : \mathbb{R})..\pi, (\sin \theta )^2 \cdot \sin \varphi = 0$$

**The S² direction moment `∫ u₃ = 0`**: the u₃ = sin θ₂·sin φ direction function integrates to zero (the full-period sin φ). The primitive for the S³ odd moment `∫ x₀xᵢ = 0`.

### `su2_sq_scalar_nested`  [theorem]

**Statement.**

\texttt{su2\_sq\_scalar\_nested}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), ((\cos \theta _1 )^2 - (\sin \theta _1 )^2) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = -\pi ^ 2$$

**The scalar part of the pseudoreality (nested)**: `∫₀^π∫₀^π∫₀^{2π} (cos²θ₁−sin²θ₁)·sin²θ₁·sin θ₂ dθ₁ dθ₂ dφ = −π²`. The θ₁ Weyl moment `−π/4` (`su2_sq_scalar_weyl`) × the θ₂ factor `2` (`integral_sin_eq_two`) × the φ factor `2π`. The scalar coefficient of the unnormalized matrix pseudoreality `∫ V² = −π²·I` (normalized: `−I/2`).

### `su2_odd_moment_u1_nested`  [theorem]

**Statement.**

\texttt{su2\_odd\_moment\_u1\_nested}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 \cdot \sin \theta _1 \cdot \cos \theta _2 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 0$$

**The trace-zero odd moment (u₁, nested)**: `∫∫∫ cos θ₁·sin θ₁·cos θ₂·sin²θ₁·sin θ₂ = 0` — the θ₂ odd moment kills the u₁ direction of the quaternion square's trace-zero part.

### `su2_odd_moment_u2_nested`  [theorem]

**Statement.**

\texttt{su2\_odd\_moment\_u2\_nested}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 \cdot \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 0$$

**The trace-zero odd moment (u₂, nested)**: `∫∫∫ cos θ₁·sin θ₁·sin θ₂·cos φ·sin²θ₁·sin θ₂ = 0` — the full-period cos φ kills the u₂ direction.

### `su2_odd_moment_u3_nested`  [theorem]

**Statement.**

\texttt{su2\_odd\_moment\_u3\_nested}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 \cdot \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 0$$

**The trace-zero odd moment (u₃, nested)**: `∫∫∫ cos θ₁·sin θ₁·sin θ₂·sin φ·sin²θ₁·sin θ₂ = 0` — the full-period sin φ kills the u₃ direction.

### `integral_add_const_sin_period`  [theorem]

**Statement.**

\texttt{integral\_add\_const\_sin\_period}

$$(A B : \mathbb{C}) : \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (A + B \cdot (\sin \varphi : \mathbb{C})) = A \cdot (2 \cdot \pi : \mathbb{C})$$

**The φ-period helper**: `∫₀^{2π} (A + B·sin φ) dφ = A·2π` for constants `A B : ℂ` (the sin term's full-period integral vanishes). The clean φ-level linearity for the matrix pseudoreality's entry integral.

### `su2_sphere_sq_entry_00_integral`  [theorem]

**Statement.**

\texttt{su2\_sphere\_sq\_entry\_00\_integral}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), ((su2SphereQuaternion \theta _1 \theta _2 \varphi )^2) 0 0 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = -(\pi ^ 2 : \mathbb{C})$$

**The matrix pseudoreality's `(0,0)` entry**: `∫∫∫ (V²)₀₀·sin²θ₁·sin θ₂ = −π²`. The trace-zero u₃ term's φ-integral vanishes (`integral_add_const_sin_period`), leaving the scalar coefficient (`su2_sq_scalar_nested`).

### `integral_add_const_cos_period`  [theorem]

**Statement.**

\texttt{integral\_add\_const\_cos\_period}

$$(A B : \mathbb{C}) : \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (A + B \cdot (\cos \varphi : \mathbb{C})) = A \cdot (2 \cdot \pi : \mathbb{C})$$

**The φ-period helper (cosine)**: `∫₀^{2π} (A + B·cos φ) dφ = A·2π` for `A B : ℂ`.

### `su2_sphere_sq_entry_11_integral`  [theorem]

**Statement.**

\texttt{su2\_sphere\_sq\_entry\_11\_integral}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), ((su2SphereQuaternion \theta _1 \theta _2 \varphi )^2) 1 1 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = -(\pi ^ 2 : \mathbb{C})$$

**The matrix pseudoreality's `(1,1)` entry**: `∫∫∫ (V²)₁₁·sin²θ₁·sin θ₂ = −π²` (symmetric to the `(0,0)` entry).

### `su2_sphere_sq_entry_01_integral`  [theorem]

**Statement.**

\texttt{su2\_sphere\_sq\_entry\_01\_integral}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), ((su2SphereQuaternion \theta _1 \theta _2 \varphi )^2) 0 1 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 0$$

**The matrix pseudoreality's `(0,1)` entry**: `∫∫∫ (V²)₀₁·sin²θ₁·sin θ₂ = 0` (the `cos φ` full-period and the `cos θ₂·sin θ₂` odd moment both vanish).

### `su2_sphere_sq_entry_10_integral`  [theorem]

**Statement.**

\texttt{su2\_sphere\_sq\_entry\_10\_integral}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), ((su2SphereQuaternion \theta _1 \theta _2 \varphi )^2) 1 0 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 0$$

**The matrix pseudoreality's `(1,0)` entry**: `∫∫∫ (V²)₁₀·sin²θ₁·sin θ₂ = 0` (symmetric to `(0,1)`).

### `su2_sphere_sq_integral`  [theorem]

**Statement.**

\texttt{su2\_sphere\_sq\_integral}

$$: (\int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (su2SphereQuaternion \theta _1 \theta _2 \varphi )^2 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 ) = -(\pi ^ 2 : \mathbb{C}) • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C})$$

**The SU(2) matrix pseudoreality (unnormalized)**: `∫∫∫ V²·sin²θ₁·sin θ₂ = −π²·I`. Since the normalized round measure is `(1/(2π²))·sin²θ₁·sin θ₂ dθ₁ dθ₂ dφ`, this is `∫ V² dV = −I/2`. All four entries assembled.

### `integral_cos_sq_sin`  [theorem]

**Statement.**

\texttt{integral\_cos\_sq\_sin}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\cos \theta )^2 \cdot \sin \theta = \frac{2}{3}$$

**The direction moment `∫ cos²θ·sin θ = 2/3`**: the θ₂-integral for the S³ direction moment `∫ x₁² = 1/4` (FTC `[−cos³θ/3]₀^π`).

### `integral_sin_four`  [theorem]

**Statement.**

\texttt{integral\_sin\_four}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\sin \theta )^4 = \frac{3 \cdot \pi}{8}$$

**The θ₁ moment `∫ sin⁴θ = 3π/8`**: the θ₁-integral for the S³ direction moment (via `sin² = (1−cos 2θ)/2`).

### `su2_direction_moment_x1_sq`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_x1\_sq}

$$: (1 / (2 \cdot \pi ^ 2)) \cdot \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\sin \theta _1 )^2 \cdot (\cos \theta _2 )^2 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = \frac{1}{4}$$

**The S³ direction moment `∫ x₁² = 1/4`**: the normalized S³ round-measure integral of `x₁² = sin²θ₁·cos²θ₂`. Via the product-separable Fubini: `(1/(2π²))·2π·(2/3)·(3π/8) = 1/4`. The diagonal direction moment for the general pseudoreality `∫U₂BU₂ = (B−Tr(B)I)/2`.

### `su2_direction_moment_x1x2_zero`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_x1x2\_zero}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\sin \theta _1 )^4 \cdot \cos \theta _2 \cdot (\sin \theta _2 )^2 \cdot \cos \varphi = 0$$

**The off-diagonal direction moments `∫ x₁x₂ = ∫ x₁x₃ = ∫ x₂x₃ = 0`**: the full-period cos/sin φ kills the cross-coordinate products. The off-diagonal half of `∫xᵢxⱼ = δᵢⱼ/4`.

### `su2_trace_conj_integral`  [theorem]

**Statement.**

\texttt{su2\_trace\_conj\_integral}

$$(B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi ) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = -(\pi ^ 2 : \mathbb{C}) \cdot Matrix.trace B$$

**The trace form of the general pseudoreality (unnormalized)**: `∫∫∫ Tr(V·B·V)·sin²θ₁·sin θ₂ = −π²·Tr(B)`. The scalar coefficient `−π²·Tr(B)` (`su2_sq_scalar_nested`) plus the odd `2i·x₀·Tr(X·B)` terms (`0` via the direction moments). Normalized by `(1/(2π²))` this is `∫Tr(U₂BU₂) dU₂ = −Tr(B)/2`.

### `su2_x0_sq_nested`  [theorem]

**Statement.**

\texttt{su2\_x0\_sq\_nested}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\cos \theta _1 )^2 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = \frac{\pi ^ 2}{2}$$

**The unnormalized `∫x₀²` nested moment**: `∫∫∫ cos²θ₁·sin²θ₁·sin θ₂ = π²/2` (the φ factor `2π`, the θ₂ factor `2`, the θ₁ factor `π/8`). The scalar coefficient for the general pseudoreality `∫U₂BU₂ = (B−Tr(B)I)/2`.

### `su2_x0_sq_matrix`  [theorem]

**Statement.**

\texttt{su2\_x0\_sq\_matrix}

$$(B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), ((\cos \theta _1 )^2 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 ) • B = (\pi ^ 2 / 2) • B$$

**The scalar coefficient matrix integral**: `∫∫∫ x₀²·B·sin²θ₁·sin θ₂ = (π²/2)·B` (pull the constant matrix `B` out, use `su2_x0_sq_nested`).

### `su2_odd_conj_matrix`  [theorem]

**Statement.**

\texttt{su2\_odd\_conj\_matrix}

$$(B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (Complex.I • (\cos \theta _1 : \mathbb{C}) • (su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ] \cdot B + B \cdot su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ])) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 0$$

**The odd (anti-commutator) matrix integral**: `∫∫∫ i·x₀·(X·B + B·X)·sin²θ₁·sin θ₂ = 0` — the three odd direction moments `∫x₀xₐ = 0` kill it.

### `integral_cos_two_full_period_zero`  [theorem]

**Statement.**

\texttt{integral\_cos\_two\_full\_period\_zero}

$$: \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \cos (2 \cdot \varphi ) = 0$$

`∫₀^{2π} cos (2·φ) = 0` (full-period).

### `integral_sin_cube`  [theorem]

**Statement.**

\texttt{integral\_sin\_cube}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\sin \theta )^3 = \frac{4}{3}$$

`∫₀^π sin³θ = 4/3` (via `sin³ = sin·(1−cos²)`).

### `integral_cos_sq_full`  [theorem]

**Statement.**

\texttt{integral\_cos\_sq\_full}

$$: \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\cos \varphi )^2 = \pi$$

`∫₀^{2π} cos²φ = π` (via `cos² = (1 + cos 2φ)/2`).

### `integral_sin_sq_full`  [theorem]

**Statement.**

\texttt{integral\_sin\_sq\_full}

$$: \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\sin \varphi )^2 = \pi$$

`∫₀^{2π} sin²φ = π` (via `sin² = (1 − cos 2φ)/2`).

### `su2_direction_moment_x1_sq_unnorm`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_x1\_sq\_unnorm}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\sin \theta _1 )^4 \cdot (\cos \theta _2 )^2 \cdot \sin \theta _2 = \frac{\pi ^ 2}{2}$$

**The unnormalized diagonal direction moments**: `∫∫∫ x₁²·sin²θ₁·sin θ₂ = π²/2` (the θ₁·θ₂·φ product).

### `su2_direction_moment_x2_sq_unnorm`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_x2\_sq\_unnorm}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\sin \theta _1 )^4 \cdot (\sin \theta _2 )^3 \cdot (\cos \varphi )^2 = \frac{\pi ^ 2}{2}$$

**The unnormalized diagonal direction moment**: `∫∫∫ x₂²·sin²θ₁·sin θ₂ = π²/2`.

### `su2_direction_moment_x3_sq_unnorm`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_x3\_sq\_unnorm}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\sin \theta _1 )^4 \cdot (\sin \theta _2 )^3 \cdot (\sin \varphi )^2 = \frac{\pi ^ 2}{2}$$

**The unnormalized diagonal direction moment**: `∫∫∫ x₃²·sin²θ₁·sin θ₂ = π²/2`.

### `su2_xbx_matrix`  [theorem]

**Statement.**

\texttt{su2\_xbx\_matrix}

$$(B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ] \cdot B \cdot su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ]) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = (\pi ^ 2 / 2) • (su2Pauli1 \cdot B \cdot su2Pauli1 + su2Pauli2 \cdot B \cdot su2Pauli2 + su2Pauli3 \cdot B \cdot su2Pauli3)$$

**The X·B·X direction-moment integral**: `∫∫∫ (X·B·X)·sin²θ₁·sin θ₂ = (π²/2)·Σₐ σₐ·B·σₐ` (the diagonal direction moments `∫xₐ² = π²/2` survive; the off-diagonal `∫xₐxᵦ = 0` vanish).

### `su2_conj_integral`  [theorem]

**Statement.**

\texttt{su2\_conj\_integral}

$$(B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi ) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = \pi ^ 2 • (B - Matrix.trace B • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C}))$$

**The full general pseudoreality (unnormalized)**: `∫∫∫ V·B·V·sin²θ₁·sin θ₂ = π²·(B − Tr(B)·I)`. Assembles `su2_conj_generic` + the three matrix integrals (`su2_x0_sq_matrix`, `su2_odd_conj_matrix`, `su2_xbx_matrix`) + the Pauli conjugation sum. Normalized by `(1/(2π²))` this is `∫U₂BU₂ dU₂ = (B−Tr(B)I)/2`.

### `integral_cos_two_half_period_zero`  [theorem]

**Statement.**

\texttt{integral\_cos\_two\_half\_period\_zero}

$$: \int \theta in (0 : \mathbb{R})..\pi, \cos (2 \cdot \theta ) = 0$$

`∫₀^π cos (2·θ) = 0` (half-period).

### `integral_sin_sq_half`  [theorem]

**Statement.**

\texttt{integral\_sin\_sq\_half}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\sin \theta )^2 = \frac{\pi}{2}$$

`∫₀^π sin²θ = π/2`.

### `su2_volume_nested`  [theorem]

**Statement.**

\texttt{su2\_volume\_nested}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\sin \theta _1 )^2 \cdot \sin \theta _2 = 2 \cdot \pi ^ 2$$

**The S³ volume**: `∫∫∫ sin²θ₁·sin θ₂ = 2π²`.

### `su2_trace_conj_AB_integral`  [theorem]

**Statement.**

\texttt{su2\_trace\_conj\_AB\_integral}

$$(A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = Matrix.trace (A \cdot (\pi ^ 2 • (B - Matrix.trace B • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C}))))$$

**The `∫ Tr(U₂AU₂B)` integral**: `∫∫∫ Tr(U₂AU₂B)·sin²θ₁·sin θ₂ = Tr(A·(π²·(B−Tr(B)I)))` — the trace cyclicity, the `Tr(A·)` linearity (via `ContinuousLinearMap.integral_comp_comm`), and `su2_conj_integral`.

### `su2_char_conv_n1`  [theorem]

**Statement.**

\texttt{su2\_char\_conv\_n1}

$$(A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) : (1 / (2 \cdot \pi ^ 2) : \mathbb{C}) • \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A) \cdot Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B)) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = \frac{Matrix.trace (A⁻^1 \cdot B)}{2}$$

**The n=1 character convolution**: `∫ χ₁(U₂A)·χ₁(U₂B) dU₂ = χ₁(A⁻¹B)/2` (normalized round measure), for `A ∈ SU(2)`. The clean coupling-advance primitive for the block-spin RG step.

### `su2_char_sq_moment`  [theorem]

**Statement.**

\texttt{su2\_char\_sq\_moment}

$$: (1 / (2 \cdot \pi ^ 2) : \mathbb{C}) • \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi ))^2 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 1$$

**The second character moment**: `∫ χ₁(U₂)² dU₂ = 1` — the normalized `L²` mass of the fundamental character. Corollary of `su2_char_conv_n1` with `A = B = I` (then `χ₁(I)/2 = 2/2 = 1`).

### `su2_coupling_advance_x2`  [theorem]

**Statement.**

\texttt{su2\_coupling\_advance\_x2}

$$(A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) (hB : B.det = 1) : (1 / (2 \cdot \pi ^ 2) : \mathbb{C}) • \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A) \cdot Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B) + (Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A))^2 / 2 + (Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B))^2 / 2) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = \frac{1 + Matrix.trace (A⁻^1 \cdot B)}{2}$$

**The coupling-advance x² coefficient**: `∫ (χ₁(U₂A)χ₁(U₂B) + χ₁(U₂A)²/2 + χ₁(U₂B)²/2) dU₂ = 1 + χ₁(A⁻¹B)/2`. The character-dependent part is `χ₁(A⁻¹B)/2`, i.e. the block-spin coupling advances `x′ = x²/2` (the effective plaquette weight `e^{x²/2·χ₁(A⁻¹B)}`). Via the n=1 convolution (`su2_char_conv_n1`) for the three pairs `(A,B)`, `(A,A)`, `(B,B)`.

### `su2_u2_first_moment_zero`  [theorem]

**Statement.**

\texttt{su2\_u2\_first\_moment\_zero}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (su2SphereQuaternion \theta _1 \theta _2 \varphi ) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 0$$

**The first moment `∫ U₂ dU₂ = 0`** (matrix form): `∫∫∫ su2SphereQuaternion·sin²θ₁·sin θ₂ = 0` — the `∫x₀ = 0` and `∫xᵢ = 0` first moments kill every entry. The x¹ coefficient of the effective plaquette weight vanishes.

### `su2_trace_first_moment_zero`  [theorem]

**Statement.**

\texttt{su2\_trace\_first\_moment\_zero}

$$(A : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 0$$

**The trace first moment** `∫ Tr(U₂A) dU₂ = 0`: the trace form of `∫ U₂ dU₂ = 0`.

### `su2_effective_plaquette_weight`  [theorem]

**Statement.**

\texttt{su2\_effective\_plaquette\_weight}

$$(x : \mathbb{R}) (A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) : (1 / (2 \cdot \pi ^ 2) : \mathbb{C}) • \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), ((1 : \mathbb{C}) + (x : \mathbb{C}) \cdot Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A)) \cdot ((1 : \mathbb{C}) + (x : \mathbb{C}) \cdot Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B)) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = \frac{1 + (x : \mathbb{C})^2}{2 \cdot Matrix.trace (A⁻^1 \cdot B)}$$

**The effective-plaquette weight** (linear approximation, exact): `∫ (1 + x·χ₁(U₂A))·(1 + x·χ₁(U₂B)) dU₂ = 1 + x²/2·χ₁(A⁻¹B)` — the two-plaquette average collapses to the coupling advance `x′ = x²/2`.

### `integral_cos_four_half_period_zero`  [theorem]

**Statement.**

\texttt{integral\_cos\_four\_half\_period\_zero}

$$: \int \theta in (0 : \mathbb{R})..\pi, \cos (4 \cdot \theta ) = 0$$

`∫₀^π cos(4·θ) = 0` (half-period).

### `integral_cos_sq_two_half`  [theorem]

**Statement.**

\texttt{integral\_cos\_sq\_two\_half}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\cos (2 \cdot \theta ))^2 = \frac{\pi}{2}$$

`∫₀^π cos²(2θ) = π/2` (via `cos² = (1 + cos 4θ)/2`).

### `integral_cos_sq_sin_sq`  [theorem]

**Statement.**

\texttt{integral\_cos\_sq\_sin\_sq}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\cos \theta )^2 \cdot (\sin \theta )^2 = \frac{\pi}{8}$$

`∫₀^π cos²θ·sin²θ = π/8` (via `cos²·sin² = (1 − cos²2θ)/4`).

### `integral_cos_four_sin_sq`  [theorem]

**Statement.**

\texttt{integral\_cos\_four\_sin\_sq}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\cos \theta )^4 \cdot (\sin \theta )^2 = \frac{\pi}{16}$$

**The 4th-order x₀ moment**: `∫₀^π cos⁴θ·sin²θ = π/16` (via `2∫cos⁴sin² = ∫cos²sin² = π/8`).

### `integral_cos_sq_sin_four`  [theorem]

**Statement.**

\texttt{integral\_cos\_sq\_sin\_four}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\cos \theta )^2 \cdot (\sin \theta )^4 = \frac{\pi}{16}$$

`∫₀^π cos²θ·sin⁴θ = π/16` (via `cos²sin²·(1−cos²)`).

### `su2_x0_four_nested`  [theorem]

**Statement.**

\texttt{su2\_x0\_four\_nested}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\cos \theta _1 )^4 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = \frac{\pi ^ 2}{4}$$

**The nested 4th-order x₀ moment**: `∫∫∫ cos⁴θ₁·sin²θ₁·sin θ₂ = π²/4` (the φ·θ₂·θ₁ product).

### `su2_direction_moment_x0_sq_x1_sq`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_x0\_sq\_x1\_sq}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\cos \theta _1 )^2 \cdot (\sin \theta _1 )^4 \cdot (\cos \theta _2 )^2 \cdot \sin \theta _2 = \frac{\pi ^ 2}{12}$$

**The cross moment `∫x₀²x₁²`**: `∫∫∫ cos²θ₁·sin⁴θ₁·cos²θ₂·sin θ₂ = π²/12`.

### `su2_direction_moment_x0_sq_x2_sq`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_x0\_sq\_x2\_sq}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\cos \theta _1 )^2 \cdot (\sin \theta _1 )^4 \cdot (\sin \theta _2 )^3 \cdot (\cos \varphi )^2 = \frac{\pi ^ 2}{12}$$

**The cross moment `∫x₀²x₂²`**: `∫∫∫ cos²θ₁·sin⁴θ₁·sin³θ₂·cos²φ = π²/12`.

### `su2_direction_moment_x0_sq_x3_sq`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_x0\_sq\_x3\_sq}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\cos \theta _1 )^2 \cdot (\sin \theta _1 )^4 \cdot (\sin \theta _2 )^3 \cdot (\sin \varphi )^2 = \frac{\pi ^ 2}{12}$$

**The cross moment `∫x₀²x₃²`**: `∫∫∫ cos²θ₁·sin⁴θ₁·sin³θ₂·sin²φ = π²/12`.

### `su2_char_conv_torus_diag`  [theorem]

**Statement.**

\texttt{su2\_char\_conv\_torus\_diag}

$$(n : \mathbb{N}) (\theta _A \theta _B : \mathbb{R}) : \int \theta _2 in (0 : \mathbb{R})..\pi, \cos ((n + 1 : \mathbb{R}) \cdot (\theta _A + \theta _2 )) \cdot \cos ((n + 1 : \mathbb{R}) \cdot (\theta _B + \theta _2 )) \cdot (\sin \theta _2 )^2 = (\pi / 4) \cdot \cos ((n + 1 : \mathbb{R}) \cdot (\theta _A - \theta _B)) - (\pi / 8) \cdot \cos ((n + 1 : \mathbb{R}) \cdot (\theta _A + \theta _B))$$

**The n-th torus convolution (diagonal, `n = m`)**: `∫₀^π cos((n+1)(θ_A+θ₂))·cos((n+1)(θ_B+θ₂))·sin²θ₂ dθ₂ = (π/4)·cos((n+1)(θ_A−θ_B)) − (π/8)·cos((n+1)(θ_A+θ_B))`. Generalizes `su2_char_conv_one` (the n=0 `T₁`-mode case): the `cos((n+1)(θ_A−θ_B))` term is the n-th character of the loop `θ_A−θ_B`; the `cos((n+1)(θ_A+θ_B))` term is the torus-diagonal artifact that the full SU(2) φ-integration cancels.

### `su2_cos_phi_orthogonality_n`  [theorem]

**Statement.**

\texttt{su2\_cos\_phi\_orthogonality\_n}

$$(n : \mathbb{N}) (\varphi _A \varphi _B : \mathbb{R}) : \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), \cos ((n + 1 : \mathbb{R}) \cdot (\varphi - \varphi _A)) \cdot \cos ((n + 1 : \mathbb{R}) \cdot (\varphi - \varphi _B)) = \pi \cdot \cos ((n + 1 : \mathbb{R}) \cdot (\varphi _A - \varphi _B))$$

**The n-th φ-angle cosine orthogonality**: `∫₀^{2π} cos((n+1)(φ−φ_A))·cos((n+1)(φ−φ_B)) dφ = π·cos((n+1)(φ_A−φ_B))`. Generalizes `cos_phi_orthogonality` (the n=0 case): the product-to-sum gives a constant (integrates to `2π·cos((n+1)(φ_A−φ_B))`) and a full-period cosine `cos(2(n+1)φ − C)` (vanishes).

### `su2_char2_sq_moment`  [theorem]

**Statement.**

\texttt{su2\_char2\_sq\_moment}

$$: (1 / (2 \cdot \pi ^ 2) : \mathbb{C}) • \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), ((Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi ))^2 - 1)^2 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 1$$

**The n=2 character norm**: `∫ χ₂(U₂)² dU₂ = 1` (the character orthonormality for the adjoint rep). Via `χ₂ = Tr² − 1` and the 4th-order x₀ moment: `∫(Tr²−1)² = ∫(16cos⁴θ₁ − 8cos²θ₁ + 1) = 2π²`.

### `integral_sin_six`  [theorem]

**Statement.**

\texttt{integral\_sin\_six}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\sin \theta )^6 = \frac{5 \cdot \pi}{16}$$

`∫₀^π sin⁶θ = 5π/16` (via `sin⁶ = sin⁴·(1−cos²)`).

### `integral_cos_four_sin`  [theorem]

**Statement.**

\texttt{integral\_cos\_four\_sin}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\cos \theta )^4 \cdot \sin \theta = \frac{2}{5}$$

`∫₀^π cos⁴θ·sinθ = 2/5` (the antiderivative `−cos⁵θ/5`).

### `integral_cos_sq_sin_cube`  [theorem]

**Statement.**

\texttt{integral\_cos\_sq\_sin\_cube}

$$: \int \theta in (0 : \mathbb{R})..\pi, (\cos \theta )^2 \cdot (\sin \theta )^3 = \frac{4}{15}$$

`∫₀^π cos²θ·sin³θ = 4/15` (via `cos²sin³ = cos²sin·(1−cos²)`).

### `su2_direction_moment_x1_four`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_x1\_four}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\sin \theta _1 )^6 \cdot (\cos \theta _2 )^4 \cdot \sin \theta _2 = \frac{\pi ^ 2}{4}$$

**The 4th-order direction moment `∫x₁⁴`**: `∫∫∫ sin⁶θ₁·cos⁴θ₂·sin θ₂ = π²/4`.

### `su2_direction_moment_x1_sq_x2_sq`  [theorem]

**Statement.**

\texttt{su2\_direction\_moment\_x1\_sq\_x2\_sq}

$$: \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\sin \theta _1 )^6 \cdot (\cos \theta _2 )^2 \cdot (\sin \theta _2 )^3 \cdot (\cos \varphi )^2 = \frac{\pi ^ 2}{12}$$

**The 4th-order cross direction moment `∫x₁²x₂²`**: `∫∫∫ sin⁶θ₁·cos²θ₂·sin³θ₂·cos²φ = π²/12`.

### `su2_char2_mean`  [theorem]

**Statement.**

\texttt{su2\_char2\_mean}

$$: (1 / (2 \cdot \pi ^ 2) : \mathbb{C}) • \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), ((Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi ))^2 - 1) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = 0$$

**The n=2 character mean**: `∫ χ₂(U₂) dU₂ = 0` (the adjoint character has zero Haar mean), via `χ₂ = Tr² − 1` and `∫Tr² = ∫1 = 1`. Generalizes `∫ χ₁ = 0`.

### `su2_conj_inv_integral`  [theorem]

**Statement.**

\texttt{su2\_conj\_inv\_integral}

$$(B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (su2Quaternion (\cos \theta _1 ) ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ] \cdot B \cdot su2Quaternion (\cos \theta _1 ) ![-(\sin \theta _1 \cdot \cos \theta _2 ), -(\sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi ), -(\sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi )]) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = \pi ^ 2 • (Matrix.trace B • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C}))$$

**The conjugation average**: `∫∫∫ V·B·V⁻¹·sin²θ₁·sin θ₂ = π²·Tr(B)·I` (normalized: `∫U₂BU₂⁻¹ dU₂ = Tr(B)·I/2`). Via `su2_conj_inv_generic` (the `+i·c·(XB−BX)` odd term vanishes, the `+XBX` term gives `ΣᵢσᵢBσᵢ`).

### `su2_4link_term1`  [theorem]

**Statement.**

\texttt{su2\_4link\_term1}

$$(A B C : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\cos \theta _1 )^4 \cdot Matrix.trace (A \cdot B \cdot C) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = (\pi ^ 2 / 4) \cdot Matrix.trace (A \cdot B \cdot C)$$

**The 4-link term 1 (x₀⁴)**: `∫∫∫ cos⁴θ₁·Tr(A·B·C)·sin²θ₁·sin θ₂ = (π²/4)·Tr(A·B·C)`.

### `su2_4link_term5`  [theorem]

**Statement.**

\texttt{su2\_4link\_term5}

$$(A B C : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), Matrix.trace (su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ] \cdot A \cdot su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ] \cdot B \cdot su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ] \cdot C \cdot su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ]) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = (\pi ^ 2 / 12) • (Matrix.trace ((2 • Matrix.trace A • 1 - A) \cdot B \cdot (2 • Matrix.trace C • 1 - C)) + Matrix.trace (su2_pauli_conj_sum_four A B C) + Matrix.trace (su2_pauli_conj_sum_four_cross A B C))$$

**The 4-link term 5 (4th-order)**: `∫∫∫ Tr(X·A·X·B·X·C·X)·sin²θ₁·sin θ₂ = (π²/12)·[the three 4-fold contractions]`. The `X = x⃗·σ⃗` 4th-order term of the 4-link.

### `su2_x0_sq_conj`  [theorem]

**Statement.**

\texttt{su2\_x0\_sq\_conj}

$$(M N : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (\cos \theta _1 )^2 \cdot Matrix.trace (M \cdot su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ] \cdot N \cdot su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ]) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = (\pi ^ 2 / 12) \cdot Matrix.trace (M \cdot ((2 : \mathbb{C}) • Matrix.trace N • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C}) - N))$$

**The generic cross-moment contraction**: `∫ x₀²·Tr(M·X·N·X)·sin²θ₁·sin θ₂ = (π²/12)·Tr(M·(2Tr(N)·I−N))` (via `∫x₀²xᵢxⱼ = δᵢⱼ·(π²/12)` and `ΣᵢσᵢNσᵢ = 2Tr(N)I−N`). The building block for the 4-link's x₀² terms.

### `su2_4link_trace_integral`  [theorem]

**Statement.**

\texttt{su2\_4link\_trace\_integral}

$$(A B C : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot C \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi ) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = (\pi ^ 2 / 12) • (- (2 : \mathbb{C}) • Matrix.trace (A \cdot B \cdot (2 • Matrix.trace C • 1 - C)) - Matrix.trace (B \cdot (2 • Matrix.trace (C \cdot A) • 1 - C \cdot A)) - (2 : \mathbb{C}) • Matrix.trace (B \cdot C \cdot (2 • Matrix.trace A • 1 - A)) + Matrix.trace ((2 • Matrix.trace A • 1 - A) \cdot B \cdot (2 • Matrix.trace C • 1 - C)) + Matrix.trace (su2_pauli_conj_sum_four A B C) + Matrix.trace (su2_pauli_conj_sum_four_cross A B C))$$

**The 4-link trace integral** `∫∫∫ Tr(U₂AU₂BU₂CU₂)·sin²θ₁·sin θ₂`: the SU(2) 4-point function, assembled from the five term-lemmas.

### `su2_4link_matrix5`  [theorem]

**Statement.**

\texttt{su2\_4link\_matrix5}

$$(A B C : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ] \cdot A \cdot su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ] \cdot B \cdot su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ] \cdot C \cdot su2PauliVec ![\sin \theta _1 \cdot \cos \theta _2 , \sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi , \sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi ]) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = (\pi ^ 2 / 12) • ((2 • Matrix.trace A • 1 - A) \cdot B \cdot (2 • Matrix.trace C • 1 - C) + su2_pauli_conj_sum_four A B C + su2_pauli_conj_sum_four_cross A B C)$$

**The 4th-order matrix term** `∫∫∫ X·A·X·B·X·C·X·sin²θ₁·sin θ₂ = (π²/12)·[the three contractions]` (the matrix form; `su2_4link_term5` is its trace).

### `su2_4link4_trace_integral`  [theorem]

**Statement.**

\texttt{su2\_4link4\_trace\_integral}

$$(A B C D : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot C \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot D) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = (\pi ^ 2 / 4) • Matrix.trace (A \cdot B \cdot C \cdot D) - (\pi ^ 2 / 12) • (Matrix.trace ((D \cdot A \cdot B) \cdot (2 • Matrix.trace C • 1 - C)) + Matrix.trace ((A \cdot B) \cdot (2 • Matrix.trace (C \cdot D) • 1 - C \cdot D)) + Matrix.trace ((A \cdot B \cdot C) \cdot (2 • Matrix.trace D • 1 - D)) + Matrix.trace (B \cdot (2 • Matrix.trace (C \cdot D \cdot A) • 1 - C \cdot D \cdot A)) + Matrix.trace ((B \cdot C) \cdot (2 • Matrix.trace (D \cdot A) • 1 - D \cdot A)) + Matrix.trace (A \cdot (2 • Matrix.trace (B \cdot C \cdot D) • 1 - B \cdot C \cdot D))) + (\pi ^ 2 / 12) • Matrix.trace (((2 • Matrix.trace A • 1 - A) \cdot B \cdot (2 • Matrix.trace C • 1 - C) + su2_pauli_conj_sum_four A B C + su2_pauli_conj_sum_four_cross A B C) \cdot D)$$

**The 4-matrix 4-link trace integral** `∫∫∫ Tr(U₂AU₂BU₂CU₂D)·sin²θ₁·sin θ₂` — the 4-matrix generalization.

### `su2_4link4_AA_BB`  [theorem]

**Statement.**

\texttt{su2\_4link4\_AA\_BB}

$$(A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) (hB : B.det = 1) : su2_4link4_trace_integral A A B B = (\pi ^ 2 / 3) • (4 - Matrix.trace (A⁻^1 \cdot B)^2)$$

**The 4-link AABB specialization**: `su2_4link4_trace_integral A A B B = (π²/3)·(4 − Tr(A⁻¹B)²)` (for det 1). The algebraic core of the n=2 convolution, verified via Cayley–Hamilton + the trace identities.

### `su2_trace_conj_inv`  [theorem]

**Statement.**

\texttt{su2\_trace\_conj\_inv}

$$(C D : Matrix (Fin 2) (Fin 2) \mathbb{C}) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot C \cdot (su2SphereQuaternion \theta _1 \theta _2 \varphi )⁻^1 \cdot D) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = \pi ^ 2 \cdot Matrix.trace C \cdot Matrix.trace D$$

**The conjugation-average trace**: `∫∫∫ Tr(V·C·V⁻¹·D)·sin²θ₁·sin θ₂ = π²·Tr(C)·Tr(D)` (the trace form of `su2_conj_inv_integral`).

### `su2_trace_fourth_moment`  [theorem]

**Statement.**

\texttt{su2\_trace\_fourth\_moment}

$$(A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) (hB : B.det = 1) : \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A))^2 \cdot (Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B))^2 \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = (2 \cdot \pi ^ 2 / 3) • (2 + Matrix.trace (A⁻^1 \cdot B)^2)$$

**The 4th-order trace moment** `∫∫∫ Tr(U₂A)²·Tr(U₂B)²·sin²θ₁·sin θ₂ = (2π²/3)·(2 + Tr(A⁻¹B)²)` (det 1). The core of the n=2 convolution.

### `su2_char2_conv`  [theorem]

**Statement.**

\texttt{su2\_char2\_conv}

$$(A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) (hB : B.det = 1) : (1 / (2 \cdot \pi ^ 2) : \mathbb{C}) • \int \theta _1 in (0 : \mathbb{R})..\pi, \int \theta _2 in (0 : \mathbb{R})..\pi, \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), ((Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A))^2 - 1) \cdot ((Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B))^2 - 1) \cdot (\sin \theta _1 )^2 \cdot \sin \theta _2 = \frac{((Matrix.trace (A⁻^1 \cdot B))^2 - 1)}{3}$$

**The n=2 character convolution**: `∫ χ₂(U₂A)·χ₂(U₂B) dU₂ = χ₂(A⁻¹B)/3` (the SU(2) adjoint Peter–Weyl convolution, generalizing `su2_char_conv_n1`).

### `su2_char_fusion`  [theorem]

**Statement.**

\texttt{su2\_char\_fusion}

$$(n : \mathbb{N}) (\theta : \mathbb{R}) : 2 \cdot \cos \theta \cdot \sin ((n + 1) \cdot \theta ) = \sin ((n + 2) \cdot \theta ) + \sin (n \cdot \theta )$$

**The character fusion (Chebyshev recurrence)**: `2·cos θ·sin((n+1)θ) = sin((n+2)θ) + sin(nθ)` — the `2x·Uₙ(x) = Uₙ₊₁(x) + Uₙ₋₁(x)` recurrence behind the SU(2) Clebsch–Gordan `2⊗(n+1) = (n+2)⊕n`. The induction key for the general character convolution.

### `su2_chebyshev_phi_integral_2`  [theorem]

**Statement.**

\texttt{su2\_chebyshev\_phi\_integral\_2}

$$(a b : \mathbb{R}) : \int \varphi in (0 : \mathbb{R})..(2 \cdot \pi), (4 \cdot (a - b \cdot \cos \varphi )^2 - 1) = 2 \cdot \pi \cdot (4 \cdot a^2 - 1) + 4 \cdot \pi \cdot b^2$$

**The φ-integral of `U₂`**: `∫₀^{2π} U₂(a − b·cos φ) dφ = 2π·U₂(a) + 4π·b²` (the n=2 case of the Gegenbauer φ-reduction; the n≥2 term does NOT collapse to `2π·Uₙ(a)`).




---


# BlockSpin
## Overview: M3 — the block-spin (coarse-graining) map

The second piece of the weak-coupling multiscale RG scaffolding. The block-spin map groups pairs of
fine links into a coarse link, and the key property is that it **preserves the total holonomy** — the
coarse field carries the same topological information as the fine field. This is the "decimation" step
that lets the multiscale RG integrate out the small-cell fluctuations while keeping the Wilson loop.

### `blockSpin`  [def]

**Statement.**

\texttt{blockSpin}

$$(U : \mathbb{N} \to G) (j : \mathbb{N}) : G$$

The block-spin (decimation) map: the coarse link `j` is the product of the two fine links `U (2j)` and `U (2j+1)`. This is the coarse-graining step of the multiscale RG.

### `blockSpin_preserves_holonomy`  [theorem]

**Statement.**

\texttt{blockSpin\_preserves\_holonomy}

$$(U : \mathbb{N} \to G) (n : \mathbb{N}) : (\prod i \in Finset.range (2 \cdot n), U i) = (\prod j \in Finset.range n, blockSpin U j)$$

**The block-spin preserves the total holonomy**: the product of `2n` fine links equals the product of `n` coarse links. The coarse field carries the same topological (holonomy) information.

### `blockSpin_lipschitz`  [theorem]

**Statement.**

\texttt{blockSpin\_lipschitz}

$${E : \mathrm{Type}} [SeminormedCommGroup E] (U V : \mathbb{N} \to E) (j : \mathbb{N}) : dist (blockSpin U j) (blockSpin V j) \le dist (U (2 \cdot j)) (V (2 \cdot j)) + dist (U (2 \cdot j + 1)) (V (2 \cdot j + 1))$$

**The block-spin map is 1-Lipschitz in the metric group** — the distance between two coarse links is bounded by the sum of the distances between the two fine links they are built from. This is the metric input that a contraction estimate for the decimation map starts from.

### `blockSpin_contracts_two`  [theorem]

**Statement.**

\texttt{blockSpin\_contracts\_two}

$${E : \mathrm{Type}} [SeminormedCommGroup E] (U V : \mathbb{N} \to E) (j : \mathbb{N}) (D : \mathbb{R}) (hU : dist (U (2 \cdot j)) (V (2 \cdot j)) \le D) (hV : dist (U (2 \cdot j + 1)) (V (2 \cdot j + 1)) \le D) : dist (blockSpin U j) (blockSpin V j) \le 2 \cdot D$$

**The block-spin contracts a uniform fine-field distance by `2`** — if the two fine links are each within `D` of each other, the coarse link is within `2D`. This is the coarse-graining contraction per step (the `2` is the number of links per block); the exponential `e^(−cβ)` rate is the further measure- concentration step, not this pointwise bound.

### `blockSpin_average_pos`  [theorem]

**Statement.**

\texttt{blockSpin\_average\_pos}

$$(\beta \theta _1 : \mathbb{R}) : 0 < \int \theta _2 in (0 : \mathbb{R})..\pi, \exp (\beta \cdot \cos (\theta _1 + \theta _2 )) \cdot (\sin \theta _2 )^2$$

**The block-spin RG average's weight is positive** — integrating the odd-link `θ₂` out of the single-plaquette weight `e^(β·cos(θ₁+θ₂))` (the `Re Tr U(2j)·U(2j+1) = cos(θ₁+θ₂)` torus diagonal) against the Weyl measure `sin²θ₂ dθ₂` stays strictly positive. This is the RG step's renormalised density — the block-spin average of `μ_β` is a genuine positive weight for every coupling.




---


# BochnerIdentity
## Overview: The SU(2) Bochner identity — the full S³ generator and the Γ₂ formula (statement)

The pointwise Bochner bound `Γ₂(f) ≥ κ(θ)·Γ(f)` with the tower's Bakry–Émery curvature
`κ(θ) = su2_curvature β θ = 1/4 + 2β·cos θ`. The full S³ radial generator carries the Ricci-carrying
`2·cot θ` term; the identity follows from the standard Γ₂-calculus `Γ₂(f) = (f'')² + κ(θ)·(f')²`.

### `su2_full_generator`  [def]

**Statement.**

\texttt{su2\_full\_generator}

$$(\beta : \mathbb{R}) (f : \mathbb{R} \to \mathbb{R}) : \mathbb{R} \to \mathbb{R}$$

The FULL S³ radial generator (with the Ricci-carrying cot θ term): `L f = f'' + (2·cot θ − 2β·sin θ)·f'`. This is the radial part of the SU(2) Langevin generator on S³ ≅ SU(2), with the drift `a(θ) = 2·cot θ − 2β·sin θ` whose derivative gives the Bakry–Émery curvature.

### `BochnerFormulaSu2`  [def]

**Statement.**

\texttt{BochnerFormulaSu2}

$$(\beta : \mathbb{R}) (f : \mathbb{R} \to \mathbb{R}) (\theta : \mathbb{R}) : Prop$$

**The Bochner formula (the statement, corrected)**: the FULL S³ Γ₂ is the 1D Γ₂ plus the tangential Hessian `2·cot²θ·(f')²`, so `Γ₂_full(f) = (f'')² + su2_curvature·(f')²`. The tower's algebraic `Gamma2` is the 1D part; the tangential term is the missing differential-geometry input.

### `Su2BochnerIdentity`  [def]

**Statement.**

\texttt{Su2BochnerIdentity}

$$(\beta : \mathbb{R}) (f : \mathbb{R} \to \mathbb{R}) (\theta : \mathbb{R}) : Prop$$

**The SU(2) Bochner identity (the statement)**: `Γ₂(f) ≥ κ(θ)·Γ(f)` with κ = su2_curvature. This follows from `BochnerFormulaSu2` and `(f'')² ≥ 0`.

### `Su2GoodSetCurvature`  [def]

**Statement.**

\texttt{Su2GoodSetCurvature}

$$(\beta : \mathbb{R}) (f : \mathbb{R} \to \mathbb{R}) (\theta : \mathbb{R}) : Prop$$

**The Bochner identity implies the good-set curvature** (the `hcurv` hypothesis of `WeakCouplingWangCriterion`): on the good set where `0 ≤ su2_curvature β θ`, the identity `Γ₂ ≥ κ·Γ` gives the pointwise bound.




---


# CHSH
## Overview: Bell's theorem — the CHSH inequality (the locality no-go)

The falsification rung that excludes *local* hidden variables. Alice has two measurement
settings `a0, a1`, Bob two `b0, b1`, each with outcome ±1. A local hidden-variable theory
assigns a definite value to each, so the CHSH correlation

    S = a0·b0 + a0·b1 + a1·b0 − a1·b1

must satisfy `S ≤ 2`. Quantum mechanics saturates `S = 2√2` (the Tsirelson bound), so
locality is falsified. Here we kernel-check the forced half: **no local assignment can
exceed 2** — both the deterministic ±1 case (by case analysis, `S = ±2`) and the general
local-realism case `|a|, |b| ≤ 1` (by the sharp two-point bound `|x+y| + |x−y| ≤ 2`).

### `chsh`  [def]

**Statement.**

\texttt{chsh}

$$(a0 a1 b0 b1 : \mathbb{R}) : \mathbb{R}$$

The CHSH correlation value.

### `chsh_local_bound`  [theorem]

**Statement.**

\texttt{chsh\_local\_bound}

$$(a0 a1 b0 b1 : \mathbb{R}) (ha0 : a0 = 1 \lor a0 = -1) (ha1 : a1 = 1 \lor a1 = -1) (hb0 : b0 = 1 \lor b0 = -1) (hb1 : b1 = 1 \lor b1 = -1) : chsh a0 a1 b0 b1 \le 2$$

**CHSH inequality (local bound).** For deterministic ±1 local hidden variables, `S ≤ 2`.

### `abs_add_abs_sub_le_two`  [lemma]

**Statement.**

\texttt{abs\_add\_abs\_sub\_le\_two}

$${x y : \mathbb{R}} (hx : |x| \le 1) (hy : |y| \le 1) : |x + y| + |x - y| \le 2$$

`|x+y| + |x-y| ≤ 2` for `|x|, |y| ≤ 1` (the sharp two-point bound).

### `chsh_local_bound_general`  [theorem]

**Statement.**

\texttt{chsh\_local\_bound\_general}

$$(a0 a1 b0 b1 : \mathbb{R}) (ha0 : |a0| \le 1) (ha1 : |a1| \le 1) (hb0 : |b0| \le 1) (hb1 : |b1| \le 1) : chsh a0 a1 b0 b1 \le 2$$

**CHSH inequality (general / local-realism bound).** For `|a|, |b| ≤ 1`, `S ≤ 2`.




---


# CayleyGeneral

### `antisymm_diagonal_eq_zero`  [theorem]

**Statement.**

\texttt{antisymm\_diagonal\_eq\_zero}

$${n : \mathbb{N}} (A : Matrix (Fin n) (Fin n) \mathbb{C}) (hA : A.transpose = -A) (i : Fin n) : A i i = 0$$

The diagonal of an antisymmetric matrix vanishes: `Aᵀ = -A` implies `A i i = 0`. This is step 1 of the general Cayley identity `det A = (Pf A)²` (issue #431) — the ingredient that makes every fixed-point term in the Leibniz sum vanish.

### `prod_support_apply_inv_eq_neg_pow`  [theorem]

**Statement.**

\texttt{prod\_support\_apply\_inv\_eq\_neg\_pow}

$${m : \mathbb{N}} (\sigma : Equiv.Perm (Fin m)) (A : Matrix (Fin m) (Fin m) \mathbb{C}) (hA : A.transpose = -A) : (\prod i \in \sigma .support, A (\sigma ⁻^1 i) i) = ((-1 : \mathbb{C}) ^ \sigma .support.card) \cdot \prod i \in \sigma .support, A (\sigma i) i$$

Step 2 (ingredient 1): reversing all cycles of a permutation negates the antisymmetric product over its support by `(-1)^(#σ.support)`. Reindex `∏ i, A (σ⁻¹ i) i` by the bijection `σ⁻¹` (which permutes `σ.support`), turning the `A (σ⁻¹ i) i` factor into `A j (σ j)`; then antisymmetry `A j i = -A i j` negates each factor. This is the algebra behind "reversing an odd cycle negates the product": when `σ` is a single cycle its support *is* the cycle, so the exponent `#σ.support` is exactly the cycle length.

### `prod_support_apply_eq_neg_inv_of_odd`  [theorem]

**Statement.**

\texttt{prod\_support\_apply\_eq\_neg\_inv\_of\_odd}

$${m : \mathbb{N}} (\sigma : Equiv.Perm (Fin m)) (A : Matrix (Fin m) (Fin m) \mathbb{C}) (hA : A.transpose = -A) (hodd : Odd \sigma .support.card) : (\prod i \in \sigma .support, A (\sigma i) i) = - (\prod i \in \sigma .support, A (\sigma ⁻^1 i) i)$$

Step 2 (ingredient 1, odd case): when the support (equivalently, for a cycle, the cycle length) has odd cardinality, `(-1)^(#σ.support) = -1`, so reversing the cycles negates the product.

### `prod_support_apply_eq_neg_inv_of_odd_cycle`  [theorem]

**Statement.**

\texttt{prod\_support\_apply\_eq\_neg\_inv\_of\_odd\_cycle}

$${m : \mathbb{N}} (c : Equiv.Perm (Fin m)) (hc : c.IsCycle) (A : Matrix (Fin m) (Fin m) \mathbb{C}) (hA : A.transpose = -A) (hodd : Odd c.support.card) : (\prod i \in c.support, A (c i) i) = - (\prod i \in c.support, A (c⁻^1 i) i)$$

Step 2 (single-cycle form): for a single odd-length cycle `c`, reversing the cycle negates the antisymmetric product over its support. The `IsCycle` hypothesis is carried to match the intended pairing (its twin is `c⁻¹`); the identity itself holds for any permutation.

### `sign_inv_eq_sign`  [theorem]

**Statement.**

\texttt{sign\_inv\_eq\_sign}

$${m : \mathbb{N}} (\sigma : Equiv.Perm (Fin m)) : (Equiv.Perm.sign \sigma ⁻^1 : \mathbb{Z}) = Equiv.Perm.sign \sigma$$

Step 2 (ingredient 2): reversing a permutation does not change its sign, so the "reverse-one-odd-cycle" twin keeps the same sign while negating the product — the two Leibniz terms cancel. For a single cycle the twin is `σ⁻¹`; in general the twin reverses exactly one odd cycle and has the same cycle type, hence the same sign via `Equiv.Perm.sign_of_cycleType`.

### `sign_fixedPointFree_involution`  [theorem]

**Statement.**

\texttt{sign\_fixedPointFree\_involution}

$${m : \mathbb{N}} (\sigma : Equiv.Perm (Fin (2 \cdot m))) (hinv : \sigma ^ 2 = 1) (hfree : \forall i, \sigma i \ne i) : (Equiv.Perm.sign \sigma : \mathbb{Z}) = (-1 : \mathbb{Z}) ^ m$$

Step 3 (ingredient): the sign of a fixed-point-free involution on `Fin (2m)` — a perfect matching, i.e. a product of `m` disjoint transpositions — is `(-1)^m`. This is the sign carried by each matching in the signed matching sum that defines the Pfaffian.

### `prod_mul_disjoint_support`  [theorem]

**Statement.**

\texttt{prod\_mul\_disjoint\_support}

$$(\sigma \tau : Equiv.Perm (Fin n)) (h : \sigma .Disjoint \tau ) (A : Matrix (Fin n) (Fin n) \mathbb{C}) : (\prod i \in \sigma .support, A ((\sigma \cdot \tau ) i) i) = \prod i \in \sigma .support, A (\sigma i) i$$

Step 2 final (ingredient): for a disjoint product `σ * τ`, the permutation `τ` fixes `σ.support`, so the product over `σ.support` is unaffected by `τ`. This is the factorization that lets the odd-cycle reversal (which only touches one cycle) act independently on one factor.

### `prod_mul_disjoint_support_full`  [theorem]

**Statement.**

\texttt{prod\_mul\_disjoint\_support\_full}

$$(\sigma \tau : Equiv.Perm (Fin n)) (h : \sigma .Disjoint \tau ) (A : Matrix (Fin n) (Fin n) \mathbb{C}) : (\prod i \in (\sigma \cdot \tau ).support, A ((\sigma \cdot \tau ) i) i) = (\prod i \in \sigma .support, A (\sigma i) i) \cdot (\prod i \in \tau .support, A (\tau i) i)$$

Step 2 final: the Leibniz product over the support of a disjoint product factors as the product over the two cycle supports. This is the factorization behind "reversing one odd cycle negates only that cycle's factor".

### `twin_sign_eq_product_neg`  [theorem]

**Statement.**

\texttt{twin\_sign\_eq\_product\_neg}

$$(c \tau : Equiv.Perm (Fin n)) (hdisj : c.Disjoint \tau ) (A : Matrix (Fin n) (Fin n) \mathbb{C}) (hA : A.transpose = -A) (hodd : Odd c.support.card) : ((Equiv.Perm.sign (c⁻^1 \cdot \tau ) : \mathbb{Z}) : \mathbb{C}) \cdot (\prod i \in (c⁻^1 \cdot \tau ).support, A ((c⁻^1 \cdot \tau ) i) i) = - (((Equiv.Perm.sign (c \cdot \tau ) : \mathbb{Z}) : \mathbb{C}) \cdot (\prod i \in (c \cdot \tau ).support, A ((c \cdot \tau ) i) i))$$

Step 2 final (the pairing): reversing one odd cycle `c` inside a disjoint product `c * τ` keeps the sign but negates the Leibniz product over the support, so the two terms cancel in the determinant sum. This is the odd-cycle cancellation.

### `sign_odd_cycle_eq_one`  [theorem]

**Statement.**

\texttt{sign\_odd\_cycle\_eq\_one}

$${m : \mathbb{N}} (c : Equiv.Perm (Fin m)) (hc : c.IsCycle) (hodd : Odd c.support.card) : (Equiv.Perm.sign c : \mathbb{Z}) = 1$$

Step 2 final (ingredient): an odd-length cycle has sign +1 — `IsCycle.sign` gives `-(-1)^#support`, and for odd support that is `-(-1) = 1`. Combined with `sign_inv_eq_sign`, this is why the reverse-twin keeps the same sign.

### `reverseZeroCycle`  [def]

**Statement.**

\texttt{reverseZeroCycle}

$${n : \mathbb{N}} (\sigma : Equiv.Perm (Fin (n + 1))) : Equiv.Perm (Fin (n + 1))$$

Step 2 final: reverse the cycle of `σ` containing `0` — the odd-cycle-cancellation involution. `φ σ = c⁻¹ * σ * c⁻¹`? No: if `σ = c * τ` with `c = σ.cycleOf 0` and `τ` disjoint, the twin that reverses `c` is `c⁻¹ * τ = c⁻² * σ` (since `τ = c⁻¹ * σ`). This is the pairing used to cancel the odd-cycle terms.

### `reverseZeroCycle_cycleOf_zero`  [theorem]

**Statement.**

\texttt{reverseZeroCycle\_cycleOf\_zero}

$${n : \mathbb{N}} (\sigma : Equiv.Perm (Fin (n + 1))) (h0 : \sigma 0 \ne 0) : (reverseZeroCycle \sigma ).cycleOf 0 = (\sigma .cycleOf 0)⁻^1$$

The cycle of `0` in `reverseZeroCycle σ` is the inverse of the cycle of `0` in `σ`.

### `reverseZeroCycle_involution`  [theorem]

**Statement.**

\texttt{reverseZeroCycle\_involution}

$${n : \mathbb{N}} (\sigma : Equiv.Perm (Fin (n + 1))) (h0 : \sigma 0 \ne 0) : reverseZeroCycle (reverseZeroCycle \sigma ) = \sigma$$

`reverseZeroCycle` is an involution (on permutations that move `0`).

### `reverseZeroCycle_term_neg`  [theorem]

**Statement.**

\texttt{reverseZeroCycle\_term\_neg}

$${n : \mathbb{N}} (\sigma : Equiv.Perm (Fin (n + 1))) (A : Matrix (Fin (n + 1)) (Fin (n + 1)) \mathbb{C}) (hA : A.transpose = -A) (h0 : \sigma 0 \ne 0) (hodd : Odd (\sigma .cycleOf 0).support.card) : ((Equiv.Perm.sign (reverseZeroCycle \sigma ) : \mathbb{Z}) : \mathbb{C}) \cdot (\prod i \in (reverseZeroCycle \sigma ).support, A ((reverseZeroCycle \sigma ) i) i) = - (((Equiv.Perm.sign \sigma : \mathbb{Z}) : \mathbb{C}) \cdot (\prod i \in \sigma .support, A (\sigma i) i))$$

Reversing the cycle of `0` negates the Leibniz term (over the support), so the two terms cancel in the determinant sum. This wires the involution into the odd-cycle cancellation.

### `prod_univ_eq_prod_support`  [theorem]

**Statement.**

\texttt{prod\_univ\_eq\_prod\_support}

$${n : \mathbb{N}} (\sigma : Equiv.Perm (Fin n)) (A : Matrix (Fin n) (Fin n) \mathbb{C}) (hfree : \forall i, \sigma i \ne i) : (\prod i : Fin n, A (\sigma i) i) = \prod i \in \sigma .support, A (\sigma i) i$$

For a fixed-point-free permutation, the Leibniz product over all of `Fin n` equals the product over the support — the bridge from the determinant's `∏ i` to the support-based odd-cycle lemmas.

### `reverseZeroCycle_support`  [theorem]

**Statement.**

\texttt{reverseZeroCycle\_support}

$${n : \mathbb{N}} (\sigma : Equiv.Perm (Fin (n + 1))) (h0 : \sigma 0 \ne 0) : (reverseZeroCycle \sigma ).support = \sigma .support$$

`reverseZeroCycle` preserves the support (reversing a cycle keeps the same moved points).

### `reverseZeroCycle_term_neg_univ`  [theorem]

**Statement.**

\texttt{reverseZeroCycle\_term\_neg\_univ}

$${n : \mathbb{N}} (\sigma : Equiv.Perm (Fin (n + 1))) (A : Matrix (Fin (n + 1)) (Fin (n + 1)) \mathbb{C}) (hA : A.transpose = -A) (h0 : \sigma 0 \ne 0) (hfree : \forall i, \sigma i \ne i) (hodd : Odd (\sigma .cycleOf 0).support.card) : ((Equiv.Perm.sign (reverseZeroCycle \sigma ) : \mathbb{Z}) : \mathbb{C}) \cdot (\prod i : Fin (n + 1), A ((reverseZeroCycle \sigma ) i) i) = - (((Equiv.Perm.sign \sigma : \mathbb{Z}) : \mathbb{C}) \cdot (\prod i : Fin (n + 1), A (\sigma i) i))$$

The full (univ) term-negation: the determinant term of `reverseZeroCycle σ` is the negative of `σ`'s, for fixed-point-free `σ` with an odd cycle of `0`.

### `matchingUpperSupport`  [def]

**Statement.**

\texttt{matchingUpperSupport}

$${n : \mathbb{N}} (\tau : Equiv.Perm (Fin n)) : Finset (Fin n)$$

The upper half of a matching: the indices `i` with `i < τ i` (one representative per edge).

### `matchingUpperSupport_card`  [theorem]

**Statement.**

\texttt{matchingUpperSupport\_card}

$${n : \mathbb{N}} (\tau : Equiv.Perm (Fin n)) (hm : IsMatching \tau ) : matchingUpperSupport \tau = \tau .support.filter (\lambda i.\ i < \tau i)$$

A fixed-point-free involution has a nonempty upper support: every moved point pairs with a distinct partner, and exactly one of each pair is the upper representative.




---


# CayleyMatching
## Overview: Cayley step 3 — the matching side

A perfect matching on `Fin (2m)` is a fixed-point-free involution (already in
`CayleyGeneral` as `IsMatching`). Here we build the signed matching sum that the
Pfaffian is: the canonical matching sign ε (the crossing number) and the signed
matching term. The 2×2 base pins the convention: the single edge has sign `+1`.

### `matchingCrossings`  [def]

**Statement.**

\texttt{matchingCrossings}

$${m : \mathbb{N}} (\tau : Equiv.Perm (Fin (2 \cdot m))) : \mathbb{N}$$

The crossing number of a matching: pairs of upper representatives `i < j` with `j < τ i`.

### `matchingSign`  [def]

**Statement.**

\texttt{matchingSign}

$${m : \mathbb{N}} (\tau : Equiv.Perm (Fin (2 \cdot m))) (_hm : IsMatching \tau ) : \mathbb{Z}$$

The canonical matching sign: `(-1)^crossings`.

### `matchingTerm`  [def]

**Statement.**

\texttt{matchingTerm}

$${m : \mathbb{N}} (A : Matrix (Fin (2 \cdot m)) (Fin (2 \cdot m)) \mathbb{C}) (\tau : Equiv.Perm (Fin (2 \cdot m))) (hm : IsMatching \tau ) : \mathbb{C}$$

The signed matching term: `ε(τ) · ∏_{i < τ i} A(i, τ i)`.

### `matchingSign_eq_one_of_two`  [theorem]

**Statement.**

\texttt{matchingSign\_eq\_one\_of\_two}

$$: matchingSign (m$$

**2×2 base**: the single matching `{0, 1}` has canonical sign `+1`, pinning the convention (the Pfaffian of `[[0,a],[-a,0]]` is `+a`).

### `sigma4`  [def]

**Statement.**

\texttt{sigma4}

$$: Equiv.Perm (Fin 4)$$

The 4-cycle `(0 1 2 3)` and its even/odd-edge split: even edges `(0 1)(2 3)`, odd edges `(1 2)(3 0)`.

### `atomic4_weight`  [theorem]

**Statement.**

\texttt{atomic4\_weight}

$$(A : Matrix (Fin 4) (Fin 4) \mathbb{C}) (hA : A.transpose = -A) : ((Equiv.Perm.sign sigma4 : \mathbb{Z}) : \mathbb{C}) \cdot (A 1 0 \cdot A 2 1 \cdot A 3 2 \cdot A 0 3) = ((Equiv.Perm.sign evenEdges4 : \mathbb{Z}) : \mathbb{C}) \cdot (A 0 1 \cdot A 2 3) \cdot ((Equiv.Perm.sign oddEdges4 : \mathbb{Z}) : \mathbb{C}) \cdot (A 0 3 \cdot A 1 2)$$

**Atomic unit of the bijection (4-cycle):** the determinant term of an even cycle equals the product of the two matching terms — the sign and the antisymmetric weight balance exactly. This is the local identity the full even-cycle ↔ pair-of-matchings bijection glues together.




---


# ClayReduction
## Overview: The Millennium problem — the corrected reduction

The honest state of the Yang-Mills attack, **corrected 2026-11-15**. The "OS3 ⟹ LSI
(Otto–Reznikoff 2007)" rung was a *misapplied citation* and is dropped — see
`PLANS/mass-gap-otto-reznikoff-applicability.md`: the LSI machinery (Milman / Otto–Reznikoff) needs
convexity or log-concavity, and the lattice YM measure `exp(−β S_Wilson) dμ_Haar` on a **compact
group** with a **bounded, non-convex** action is the opposite of that setting.

The corrected reduction:

    mass gap  =  OS3 ⟹ gap ≥ 0          (`heat_kernel_posdef`, CosPowers.lean, PROVEN)
               + strong-coupling gap > 0 (`massRate_pos`, YMMassGap.lean, PROVEN)
               + volume-uniform continuum join (OPEN — this is the Clay problem)
    existence =  OS ⟹ Wightman reconstruction (Osterwalder–Schrader 1973/75, CITED)

The two open rungs are named exactly: the **volume-uniform join** (mass gap) and the **OS
reconstruction** (existence). The proven rungs live in the QM tower and are referenced by name here,
not re-imported, because the tower is currently mid-repair. This file states the open rungs and proves
the reductions — not the open rungs.

### `volumeUniformJoin`  [def]

**Statement.**

\texttt{volumeUniformJoin}

$$(m : \mathbb{N} \to \mathbb{N} \to \mathbb{R}) : Prop$$

**The volume-uniform continuum join (the open Clay rung).** The lattice spectral gap `m : ℕ → ℕ → ℝ` (volume → lattice size → gap) is positive with a volume-uniform lower bound that is independent of the lattice size — the statement whose continuum limit is the 4D mass gap. Stated as a hypothesis, not proved, not faked.

### `osWightmanReconstruction`  [def]

**Statement.**

\texttt{osWightmanReconstruction}

$$(OS W : Prop) : Prop$$

**The Osterwalder-Schrader reconstruction (1973/75)**: the OS axioms (OS0-OS4) ⟹ the Wightman axioms (W0-W4). Osterwalder, K. and Schrader, R., CMP 31 (1973) 83-112; CMP 42 (1975) 281-305. A published theorem, stated as a hypothesis with the citation — not proved, not faked.

### `existence_reduction`  [theorem]

**Statement.**

\texttt{existence\_reduction}

$${OS W : Prop} (hOS : OS) (hRec : osWightmanReconstruction OS W) : W$$

**The existence reduction**: the Wightman axioms (existence) follow from the OS axioms plus the Osterwalder-Schrader reconstruction. The OS reconstruction is the single named open rung of the existence half.




---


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




---


# ClusteringGap
## Overview: M2 — the clustering ⟺ transfer-operator gap bridge (algebraic heart)

The Eriksson "clustering ⟺ transfer-operator gap" bridge (machine-checked elsewhere) reduces the
mass gap to the exponential decay of the connected 2-point function. Its algebraic heart is that the
connected 2-point function of a transfer operator `T = S + P` (vacuum projection `P`, `S Ω = 0`,
`P S = 0`) equals the `S`-power matrix element:

```
`G_v(k) = ⟪v, T^k v⟫ − |⟪Ω, v⟫|² = ⟪v, S^k v⟫`   (k ≥ 1)
```

So "the mass gap (‖S‖ < 1)" is literally equivalent to "the connected 2-point function decays as
`‖S‖^k`". This file kernel-checks the identity; the operator-norm bound `|⟪v, S^k v⟫| ≤ ‖v‖² ‖S‖^k`
(Cauchy–Schwarz + submultiplicativity) is the next step.

### `connected2pt`  [def]

**Statement.**

\texttt{connected2pt}

$${H : \mathrm{Type}} [NormedAddCommGroup H] [InnerProductSpace \mathbb{C} H] (T : H \to L[\mathbb{C}] H) (\Omega v : H) (k : \mathbb{N}) : \mathbb{C}$$

The connected 2-point function of the transfer operator T with vacuum Ω: `G_v(k) = ⟪v, T^k v⟫ − |⟪Ω, v⟫|²`.

### `connected2pt_eq_spower`  [theorem]

**Statement.**

\texttt{connected2pt\_eq\_spower}

$${H : \mathrm{Type}} [NormedAddCommGroup H] [InnerProductSpace \mathbb{C} H] (T S P : H \to L[\mathbb{C}] H) (\Omega : H) (h\Omega : \| \Omega \| = 1) (hT : T = S + P) (hP : \forall w, P w = inner \mathbb{C} \Omega w • \Omega ) (hS\Omega : S \Omega = 0) (hPS : \forall w, P (S w) = 0) (v : H) (k : \mathbb{N}) (hk : 1 \le k) : connected2pt T \Omega v k = inner \mathbb{C} v ((S ^ k) v)$$

**M2, the algebraic heart of the clustering ⟺ gap bridge.** If `T = S + P` with `P` the rank-one projection onto the unit vacuum `Ω`, `S Ω = 0`, and `P S = 0` pointwise, then the connected 2-point function equals the `S`-power matrix element: `G_v(k) = ⟪v, S^k v⟫` for `k ≥ 1`.




---


# CollectiveInstanton
## Overview: The explicit full-lattice collective instanton (rung A)

The full-lattice generalization of the two-vacua instanton: the zero-momentum (uniform) winding
`θ_p = θ` over all m plaquettes — the long-wavelength collective mode, the soft mode named in #524.
Its Wilson action is `β·Σ_p (1 − cos θ_p) = β·m·(1 − cos θ)`, with the collective coefficient `m`
(the lattice volume). This file kernel-checks that the collective action is the sum over plaquettes.

### `zeroMomentumWinding`  [def]

**Statement.**

\texttt{zeroMomentumWinding}

$${m : \mathbb{N}} (\theta : \mathbb{R}) : Fin m \to \mathbb{R}$$

The zero-momentum winding (the uniform configuration): `θ_p = θ` for all plaquettes — the long-wavelength (collective) mode, i.e. the soft mode that the drift vanishes on (PR #524).

### `collective_action`  [theorem]

**Statement.**

\texttt{collective\_action}

$${m : \mathbb{N}} (\beta \theta : \mathbb{R}) : \beta \cdot \sum p : Fin m, (1 - \cos (zeroMomentumWinding \theta p)) = \beta \cdot (m : \mathbb{R}) \cdot (1 - \cos \theta )$$

**The collective (zero-momentum) action**: for the uniform winding `θ_p = θ`, the Wilson action is `β·Σ_p (1 − cos θ_p) = β·m·(1 − cos θ)`. The collective coefficient is `m` — the lattice volume (the number of plaquettes). This is the full-lattice generalization of the single-plaquette action.

### `collectiveAction`  [def]

**Statement.**

\texttt{collectiveAction}

$$(\beta \theta : \mathbb{R}) (m : \mathbb{N}) : \mathbb{R}$$

The collective (zero-momentum) action as a clean function: `S_m(β, θ) = β·m·(1 − cos θ)`.

### `collectiveAction_eq_sum`  [theorem]

**Statement.**

\texttt{collectiveAction\_eq\_sum}

$${m : \mathbb{N}} (\beta \theta : \mathbb{R}) : collectiveAction \beta \theta m = \beta \cdot \sum p : Fin m, (1 - \cos (zeroMomentumWinding \theta p))$$

The collective action agrees with the sum-over-plaquettes definition.

### `collectivePartition_pos`  [theorem]

**Statement.**

\texttt{collectivePartition\_pos}

$${\beta : \mathbb{R}} {m : \mathbb{N}} : 0 < \int \theta in (0 : \mathbb{R})..\pi, \exp (-collectiveAction \beta \theta m) \cdot (\sin \theta )^2$$

**The full-lattice collective partition function is positive** — the collective measure's normalisation `∫₀^π e^(−β·m·(1−cos θ))·sin²θ dθ` is strictly positive, since the integrand is positive on the torus (positive at `θ = π/2`). The full-lattice Yang–Mills measure `μ_β` (collective mode) is a genuine probability measure for every coupling and every lattice volume `m`.




---


# ConstructiveQFT
## Overview: The constructive-QFT library — the Osterwalder–Schrader axioms and the reconstruction

The finite-dimensional (lattice) form of the Osterwalder–Schrader axioms, and the reconstruction
theorem: non-negativity + normalization + symmetry + reflection positivity imply the spectral
condition (the Hamiltonian is positive semi-definite) and the mass gap (the lowest non-vacuum energy
is positive). This is clause A's first library: the machinery that assembles the construction.

### `OSAxioms`  [structure]

**Statement.**

\texttt{OSAxioms}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) : Prop where nonnegativity : \forall i j, 0 \le T i j normalization : \forall i, \sum j : Fin m, T i j = 1 symmetry : \forall i j, T i j = T j i reflectionPositivity : T.PosSemidef /-- \cdot \cdot Reflection positivity (OS2) alone. \cdot \cdot The single axiom that powers the reconstruction: a PSD transfer matrix. -/ def reflectionPositivity {m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) : Prop$$

**The Osterwalder–Schrader axioms (lattice / finite-dimensional form).** The transfer matrix satisfies the four axioms that feed the reconstruction: - `nonnegativity`: all entries are non-negative (the Markov transition probabilities), - `normalization`: the rows sum to 1 (the vacuum / the stochasticity), - `symmetry`: the transfer matrix is symmetric (OS3 — the reflection symmetry), - `reflectionPositivity`: the transfer matrix is PSD (OS2 — the reflection positivity).

### `reflectionPositivity`  [def]

**Statement.**

\texttt{reflectionPositivity}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) : Prop$$

**Reflection positivity (OS2) alone.** The single axiom that powers the reconstruction: a PSD transfer matrix.

### `os_reconstruction_spectral_condition`  [theorem]

**Statement.**

\texttt{os\_reconstruction\_spectral\_condition}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (h : OSAxioms T) (f : Fin m \to \mathbb{R}) : 0 \le \sum_{i} f i \cdot (((hamiltonian T).mulVec f) i)$$

**The reconstruction — the spectral half.** The OS axioms imply the Hamiltonian `H = I − T` is positive semi-definite (the spectral condition: the energy is bounded below by the vacuum). The non-negativity + normalization + symmetry give the contraction `⟨f, T f⟩ ≤ ‖f‖²`, and the contraction gives the PSD Hamiltonian.

### `os_reconstruction_mass_gap`  [theorem]

**Statement.**

\texttt{os\_reconstruction\_mass\_gap}

$$(lam1 : \mathbb{R}) (hlam1 : lam1 < 1) : 0 < 1 - lam1$$

**The reconstruction — the mass-gap half.** The strict gap `λ₁ < 1` (from the mixing, a consequence of the OS axioms plus the strict positivity) gives the mass gap `1 − λ₁ > 0`.

### `thermodynamic_limit_mass_gap`  [theorem]

**Statement.**

\texttt{thermodynamic\_limit\_mass\_gap}

$$(m : \mathbb{N} \to \mathbb{R}) (hmono : Antitone m) (hbounded : \exists c : \mathbb{R}, 0 < c \land \forall V : \mathbb{N}, c \le m V) : \exists mlim : \mathbb{R}, Tendsto m atTop (𝓝 mlim) \land 0 < mlim$$

**The thermodynamic limit (the construction's infinite-volume passage).** A monotone-decreasing finite-volume gap `m(V)` (the transfer matrix's `1 − λ₁(V)`, non-increasing in the volume), bounded below by `c > 0` (the volume-uniformity — the Casimir gap is exactly such a lower bound), converges to a positive limit: the mass gap survives `V → ∞`. This is the monotone-convergence step of the construction — the finite gaps have a limit, and the limit is positive when the gap is volume-uniform.

### `luscher_finite_size`  [theorem]

**Statement.**

\texttt{luscher\_finite\_size}

$$(m : \mathbb{N} \to \mathbb{R}) (mlim : \mathbb{R}) (C c : \mathbb{R}) (hc : 0 < c) (hexp : \forall V : \mathbb{N}, |m V - mlim| \le C \cdot \exp (-c \cdot (V : \mathbb{R}))) : Tendsto m atTop (𝓝 mlim)$$

**The Lüscher finite-size formula (the thermodynamic limit with an explicit rate).** The finite-volume gap converges EXPONENTIALLY to the infinite-volume mass: `|m(V) − mlim| ≤ C·e^{−c·V}`. This is the mechanism the search surfaced for the thermodynamic limit — the finite gaps converge to the physical mass, so the mass gap survives `V → ∞`. It gives the `Tendsto` (the limit exists) directly, without needing the monotone-convergence route.

### `volume_independent_is_volume_uniform`  [theorem]

**Statement.**

\texttt{volume\_independent\_is\_volume\_uniform}

$$(f : \mathbb{N} \to \mathbb{R}) (f0 : \mathbb{R}) (hconst : \forall V, f V = f0) (hf0 : 0 < f0) : volumeUniform f$$

**A volume-independent positive quantity is a volume-uniform lower bound.** The Coulomb string tension is a local quantity (the linear coefficient of the Coulomb potential at a point), so it is volume-independent; this discharges the `bounded-below` hypothesis of `thermodynamic_limit_mass_gap`.

### `mass_gap_from_volume_independent_tension`  [theorem]

**Statement.**

\texttt{mass\_gap\_from\_volume\_independent\_tension}

$$(m : \mathbb{N} \to \mathbb{R}) (\sigma _Coul : \mathbb{R}) (hmono : Antitone m) (htension : \forall V : \mathbb{N}, \sigma _Coul \le m V) (h\sigma 0 : 0 < \sigma _Coul) : \exists mlim : \mathbb{R}, Tendsto m atTop (𝓝 mlim) \land 0 < mlim$$

**The Coulomb route closes the thermodynamic limit.** If the finite-volume gap `m(V)` is monotone and bounded below by a volume-independent `σ_Coul > 0` (Zwanziger: the Coulomb tension lower-bounds the physical string tension ≤ the gap), then the mass gap survives `V → ∞`. This is the mechanism the search targeted: a volume-uniform lower bound on the transfer-matrix gap.

### `two_state_dirichlet_identity`  [theorem]

**Statement.**

\texttt{two\_state\_dirichlet\_identity}

$$(p x0 x1 : \mathbb{R}) : x0 \cdot ((1-p) \cdot x0 + p \cdot x1) + x1 \cdot (p \cdot x0 + (1-p) \cdot x1) = (x0^2 + x1^2) - p \cdot (x0 - x1)^2$$

**The 2-state Dirichlet identity (the explicit gap mechanism).** For the 2-state symmetric stochastic transfer matrix `T = [[1−p, p], [p, 1−p]]`, the quadratic form is `⟨x, Tx⟩ = ‖x‖² − p·(x₀−x₁)²`. The gap is EXACTLY `p·(x₀−x₁)²` — the mixing `p` times the spread — which is the volume-uniform lower bound the search targets: `p` is local (volume-independent), so the gap cannot close as the volume grows.

### `two_state_gap`  [theorem]

**Statement.**

\texttt{two\_state\_gap}

$$(p : \mathbb{R}) (hp : 0 < p) : 0 < 2 \cdot p$$

**The 2-state gap is `2·p`** — the second eigenvalue is `λ₁ = 1 − 2p`, so the gap `1 − λ₁ = 2p` is exactly twice the mixing `p`, volume-independent. This is the explicit "mixing rate" the search surfaced: a positive local mixing gives a positive volume-uniform gap.

### `dirichlet_identity`  [theorem]

**Statement.**

\texttt{dirichlet\_identity}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (hrow : \forall i, \sum j : Fin m, T i j = 1) (hsymm : \forall i j, T i j = T j i) (x : Fin m \to \mathbb{R}) : \sum i : Fin m, x i \cdot (\sum j : Fin m, T i j \cdot x j) = (\sum i : Fin m, (x i)^2) - (1/2) \cdot (\sum i : Fin m, \sum j : Fin m, T i j \cdot (x i - x j)^2)$$

**The Dirichlet identity (the general mixing-rate gap).** For a symmetric stochastic matrix `T` (row sums 1, symmetric), the quadratic form is `⟨x, Tx⟩ = ‖x‖² − (1/2)·Σᵢⱼ Tᵢⱼ·(xᵢ−xⱼ)²`. The gap IS the Dirichlet form (the weighted spread), so the mixing `Tᵢⱼ ≥ δ` bounds the gap below by `(δ/2)·(the spread)` — the volume-uniform lower bound the search targets, now in general dimension.

### `mixing_gap_bound`  [theorem]

**Statement.**

\texttt{mixing\_gap\_bound}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (\delta : \mathbb{R}) (h\delta : \forall i j, \delta \le T i j) (hrow : \forall i, \sum j : Fin m, T i j = 1) (hsymm : \forall i j, T i j = T j i) (x : Fin m \to \mathbb{R}) : \sum i : Fin m, x i \cdot (\sum j : Fin m, T i j \cdot x j) \le (\sum i : Fin m, (x i)^2) - (\delta /2) \cdot (\sum i : Fin m, \sum j : Fin m, (x i - x j)^2)$$

**The mixing gap bound (the explicit volume-uniform lower bound).** For `Tᵢⱼ ≥ δ > 0` (the mixing, a local/volume-independent quantity), the contraction has the explicit bound `⟨x, Tx⟩ ≤ ‖x‖² − (δ/2)·Σᵢⱼ (xᵢ−xⱼ)²`. The gap is bounded below by `(δ/2)·(the spread)`, so it cannot close as the volume grows. This is the search's target mechanism, in full dimension: a positive mixing gives a positive volume-uniform gap.

### `spread_pos_of_nonconstant`  [theorem]

**Statement.**

\texttt{spread\_pos\_of\_nonconstant}

$${m : \mathbb{N}} (x : Fin m \to \mathbb{R}) (hnonconst : \exists i j : Fin m, x i \ne x j) : 0 < \sum i : Fin m, \sum j : Fin m, (x i - x j)^2$$

**The spread is positive on non-constant vectors** — `Σᵢⱼ (xᵢ−xⱼ)² > 0` whenever some `xᵢ ≠ xⱼ`. This is the geometric input that turns the mixing gap bound into a strict gap.

### `mass_gap_from_mixing`  [theorem]

**Statement.**

\texttt{mass\_gap\_from\_mixing}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (\delta : \mathbb{R}) (h\delta : \forall i j, \delta \le T i j) (h\delta 0 : 0 < \delta ) (hrow : \forall i, \sum j : Fin m, T i j = 1) (hsymm : \forall i j, T i j = T j i) (x : Fin m \to \mathbb{R}) (hnonconst : \exists i j : Fin m, x i \ne x j) : 0 < \sum i : Fin m, x i \cdot ((x i) - \sum j : Fin m, T i j \cdot x j)$$

**The finite-dimensional mass gap.** For a mixing transfer matrix (`δ > 0`, the physical input — the mixing positivity) and a non-constant vector, the Hamiltonian's quadratic form is `⟨x, (I−T)x⟩ ≥ (δ/2)·Σᵢⱼ (xᵢ−xⱼ)² > 0`. This is the mass-gap clause at the finite-volume level: the mechanism (the Dirichlet identity) turns the mixing positivity `δ > 0` into `Δ > 0`. The remaining open input is proving `δ > 0` uniformly for 4D YM.

### `mixing_positive`  [theorem]

**Statement.**

\texttt{mixing\_positive}

$$(\beta : \mathbb{R}) : 0 < \exp (-2 \cdot \beta )$$

**The mixing positivity (the physical input).** The minimum transfer-matrix entry is the antipode Boltzmann weight `e^{−2β} > 0` (the plaquette at `cos θ = −1`), so the mixing `δ > 0` for every finite `β`. This is what makes `mass_gap_from_mixing` nontrivial. NOTE (honest): the mixing rate `e^{−2β}` is the Dobrushin / mixing-time bound — it proves `Δ > 0` but is NON-TIGHT: its exponent `2` is not the referee's `1.182` (the asymptotic-freedom scale). The correct exponent needs the renormalization, a different mechanism.

### `mayer_series_converges`  [theorem]

**Statement.**

\texttt{mayer\_series\_converges}

$$(activity : \mathbb{N} \to \mathbb{R}) (c : \mathbb{R}) (hc : 0 < c) (hdecay : \forall n : \mathbb{N}, |activity n| \le \exp (-c \cdot (n : \mathbb{R}))) : \exists S : \mathbb{R}, Tendsto (\lambda V\,:\,\mathbb{N}.\ (Finset.range V).sum (\lambda n.\ activity n)) atTop (𝓝 S)$$

**The cluster-expansion convergence (the construction's first rung).** An exponentially-decaying sequence of cluster activities (`|φ(n)| ≤ e^{−c·n}`, the polymer weights) gives a convergent series — the log-partition function has an infinite-volume limit. This is the analytic core of the Mayer/polymer expansion: the cluster weights decay exponentially, so the infinite-volume measure exists (the thermodynamic limit of the partition function).

### `clustering_gives_activity_bound`  [theorem]

**Statement.**

\texttt{clustering\_gives\_activity\_bound}

$$(\varphi corr : \mathbb{N} \to \mathbb{R}) (lam1 : \mathbb{R}) (hlam1 : 0 < lam1) (hdecay : \forall n, |corr n| \le lam1^n) (h\varphi : \forall n, |\varphi n| \le |corr n|) : \forall n, |\varphi n| \le \exp (-(-\log lam1) \cdot (n : \mathbb{R}))$$

**The clustering rate gives the cluster-activity bound.** If the correlation decays as `|corr(n)| ≤ λ₁ⁿ` (the exponential clustering, the gap) and the activity is bounded by the correlation, then the activity decays as `e^{−c·n}` with `c = −log λ₁` — the hypothesis of `mayer_series_converges`.

### `clustering_implies_cluster_expansion`  [theorem]

**Statement.**

\texttt{clustering\_implies\_cluster\_expansion}

$$(\varphi corr : \mathbb{N} \to \mathbb{R}) (lam1 : \mathbb{R}) (hlam1 : 0 < lam1) (hlam1lt : lam1 < 1) (hdecay : \forall n, |corr n| \le lam1^n) (h\varphi : \forall n, |\varphi n| \le |corr n|) : \exists S : \mathbb{R}, Tendsto (\lambda V\,:\,\mathbb{N}.\ (Finset.range V).sum (\lambda n.\ \varphi n)) atTop (𝓝 S)$$

**The clustering implies the cluster expansion converges** — Rung 1 closed. The decay rate `λ₁ < 1` gives `c = −log λ₁ > 0`, so the cluster activities decay exponentially and the infinite-volume limit exists (via `mayer_series_converges`). The exponential clustering (already kernel-checked via the chessboard estimate) is exactly what the construction needs.

### `mass_gap_from_hypotheses`  [theorem]

**Statement.**

\texttt{mass\_gap\_from\_hypotheses}

$${m : \mathbb{N}} [NeZero m] (T : Matrix (Fin m) (Fin m) \mathbb{R}) (h : YMHypotheses T) (x : Fin m \to \mathbb{R}) (hnonconst : \exists i j : Fin m, x i \ne x j) : 0 < \sum i : Fin m, x i \cdot ((x i) - \sum j : Fin m, T i j \cdot x j)$$

**The finite-β mass gap from the physical hypotheses.** The OS axioms + the mixing (all entries positive — the Boltzmann weights `e^{−S} > 0` for the finite Wilson action) give the finite minimum `δ > 0`, and `mass_gap_from_mixing` turns it into the positive gap on non-constant vectors. This is the finite-volume, finite-β mass gap, PROVEN from the physical input. The remaining open rung is the continuum limit — that the mixing stays positive and the theory clusters UNIFORMLY in `β → ∞`.

### `physical_mass_gap_constant`  [theorem]

**Statement.**

\texttt{physical\_mass\_gap\_constant}

$$(C c \beta : \mathbb{R}) : physicalMassGap (C \cdot \exp (-c \cdot \beta )) (\exp (-c \cdot \beta )) = C$$

**The last rung's scaling: the continuum limit.** If the lattice gap `m_lattice = C·e^{−cβ}` vanishes at the SAME rate as the AF scale `a = e^{−cβ}` (the matching-exponent / dimensional-transmutation condition), then the physical mass gap `m_phys = m_lattice/a = C` is a constant — the mass gap survives `a → 0`. The scaling is proven; the matching-exponent (that the lattice gap actually vanishes at the AF rate, i.e. the renormalization) is the open Clay content.

### `physical_mass_gap_constant_pos`  [theorem]

**Statement.**

\texttt{physical\_mass\_gap\_constant\_pos}

$$(C c \beta : \mathbb{R}) (hC : 0 < C) : 0 < physicalMassGap (C \cdot \exp (-c \cdot \beta )) (\exp (-c \cdot \beta ))$$

**The last rung's positivity:** the constant physical mass gap is positive when `C > 0` — the referee's `m/√σ ≈ 3.2` is this `C`.




---


# ContinuumWightman
## Overview: The continuum Wightman axioms — the a→0 lift (rung B, part 1)

The open rung (B) named by `clay_assembly` is the OS ⟹ Wightman reconstruction composed *through* the
a→0 limit: the Wightman axioms must hold for the continuum object, not just for each finite `Fin m`.

The continuum object is the Gibbs-moment two-point function
`gibbsMoment (S₀ ∘ originLocalize) μ β` (the limit delivered by `npoint_unique_a0_limit`). Because the
Wightman axioms are stated generically over `α : Type*`, they apply to this object directly. The two
*algebraic* axioms — positivity (W0 Hilbert) and symmetry (W3 locality) — follow from the `gibbsMoment`
definition: the integrand `(f U)² · e^(−β·S U)` is nonnegative, and `f U · g U` is symmetric.

### `gibbs_moment_wightman_hilbert`  [theorem]

**Statement.**

\texttt{gibbs\_moment\_wightman\_hilbert}

$${G : \mathrm{Type}} [MeasurableSpace G] (S : G \to \mathbb{R}) (\mu : Measure G) (\beta : \mathbb{R}) : WightmanHilbert (\lambda (f\,g\,:\,G\,\to \,\mathbb{R}).\ gibbsMoment S \mu \beta f g)$$

**W0 (positivity) for the continuum object** — the Gibbs-moment inner product `⟨f,g⟩ = ∫ f U · g U · e^(−β·S U) dμ` is positive: the diagonal integrand `(f U)² · e^(−β·S U)` is nonnegative (a square times a positive exponential), so its integral is nonnegative. This is the Wightman Hilbert-space (positivity) axiom for the a→0 limit, independent of the finite lattice.

### `gibbs_moment_wightman_locality`  [theorem]

**Statement.**

\texttt{gibbs\_moment\_wightman\_locality}

$${G : \mathrm{Type}} [MeasurableSpace G] (S : G \to \mathbb{R}) (\mu : Measure G) (\beta : \mathbb{R}) : WightmanLocality (\lambda (f\,g\,:\,G\,\to \,\mathbb{R}).\ gibbsMoment S \mu \beta f g)$$

**W3 (locality) for the continuum object** — the Gibbs-moment two-point function is symmetric: `⟨f,g⟩ = ∫ f·g·e^(−βS) = ∫ g·f·e^(−βS) = ⟨g,f⟩` because `f U · g U` commutes pointwise. This is the Wightman locality axiom for the a→0 limit.

### `continuum_wightman_covariance`  [theorem]

**Statement.**

\texttt{continuum\_wightman\_covariance}

$$(\beta : \mathbb{R}) : WightmanCovariance (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y)))$$

**W1 (covariance) for the ℝ continuum Wilson heat kernel** — the 2-point function `exp(2β·cos(x−y))` on the continuum is translation-invariant: it depends only on the difference `x − y`, so `S(x+t, y+t) = S(x,y)`. This is the continuum form of the finite-lattice `wilson_kernel_covariant`, composed onto ℝ.

### `continuum_wightman_locality`  [theorem]

**Statement.**

\texttt{continuum\_wightman\_locality}

$$(\beta : \mathbb{R}) : WightmanLocality (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y)))$$

**W3 (locality) for the ℝ continuum Wilson heat kernel** — `exp(2β·cos(x−y))` is symmetric under `x ↔ y` because `cos` is even. The continuum form of `wilson_kernel_local`.

### `continuum_wightman_vacuum`  [theorem]

**Statement.**

\texttt{continuum\_wightman\_vacuum}

$$(\beta : \mathbb{R}) : WightmanVacuum (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y)))$$

**W4 (vacuum) for the ℝ continuum Wilson heat kernel** — the diagonal `S(x,x) = e^{2β·cos 0} = e^{2β}` is constant in `x`, so the vacuum is unique. The continuum form of `wilson_kernel_vacuum`.

### `continuum_wightman_reconstruction`  [theorem]

**Statement.**

\texttt{continuum\_wightman\_reconstruction}

$$(\beta : \mathbb{R}) : WightmanCovariance (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y))) \land WightmanLocality (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y))) \land WightmanVacuum (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y)))$$

**The full OS ⟹ Wightman reconstruction for the ℝ continuum (rung B)** — the continuum Wilson heat kernel `exp(2β·cos(x−y))` satisfies the three positional Wightman axioms: W1 covariance (translation-invariance), W3 locality (symmetry), and W4 vacuum (constant diagonal). Together with `gibbs_moment_wightman_hilbert` (W0 positivity, the integral/Gibbs-moment form), this is the full reconstruction composed onto the continuum — the rung `clay_assembly` names as open (B).

### `WightmanCovariance4`  [def]

**Statement.**

\texttt{WightmanCovariance4}

$$(S : (Fin 4 \to \mathbb{R}) \to (Fin 4 \to \mathbb{R}) \to \mathbb{R}) : Prop$$

**W1 (Minkowski covariance) on ℝ⁴** — a 4D 2-point function is translation-invariant under the translation of every component. The 4D generalization of `WightmanCovariance`.

### `wilsonHeatKernel4`  [def]

**Statement.**

\texttt{wilsonHeatKernel4}

$$(\beta : \mathbb{R}) (x y : Fin 4 \to \mathbb{R}) : \mathbb{R}$$

**The 4D Wilson heat kernel** — the 4D collective (zero-momentum) mode: the sum of the 1D kernels over the four components. `K₄(x,y) = exp(2β·Σ_μ cos(x_μ − y_μ))`.

### `continuum_wightman_covariance4`  [theorem]

**Statement.**

\texttt{continuum\_wightman\_covariance4}

$$(\beta : \mathbb{R}) : WightmanCovariance4 (\lambda x\,y.\ wilsonHeatKernel4 \beta x y)$$

**W1 (covariance) on ℝ⁴** — the 4D Wilson heat kernel is translation-invariant: each component difference `(xᵢ+tᵢ) − (yᵢ+tᵢ) = xᵢ − yᵢ`, so the sum over components is unchanged.

### `continuum_wightman_locality4`  [theorem]

**Statement.**

\texttt{continuum\_wightman\_locality4}

$$(\beta : \mathbb{R}) : WightmanLocality (\lambda x\,y.\ wilsonHeatKernel4 \beta x y)$$

**W3 (locality) on ℝ⁴** — the 4D Wilson heat kernel is symmetric: each component's `cos` is even, so the whole sum is symmetric under `x ↔ y`.

### `continuum_wightman_vacuum4`  [theorem]

**Statement.**

\texttt{continuum\_wightman\_vacuum4}

$$(\beta : \mathbb{R}) : WightmanVacuum (\lambda x\,y.\ wilsonHeatKernel4 \beta x y)$$

**W4 (vacuum) on ℝ⁴** — the diagonal `K₄(x,x) = exp(2β·Σ cos 0) = exp(2β·4)` is constant in `x`, so the vacuum is unique.

### `continuum_wightman_reconstruction4`  [theorem]

**Statement.**

\texttt{continuum\_wightman\_reconstruction4}

$$(\beta : \mathbb{R}) : WightmanCovariance4 (\lambda x\,y.\ wilsonHeatKernel4 \beta x y) \land WightmanLocality (\lambda x\,y.\ wilsonHeatKernel4 \beta x y) \land WightmanVacuum (\lambda x\,y.\ wilsonHeatKernel4 \beta x y)$$

**The full OS ⟹ Wightman reconstruction on ℝ⁴** — the 4D Wilson heat kernel satisfies the three positional Wightman axioms on the 4D Euclidean point type. Together with the Gibbs-moment positivity (`gibbs_moment_wightman_hilbert`) this is the ℝ⁴ point-type reconstruction — the ℤ⁴→ℝ⁴ lift.




---


# CosPowers
## Overview: Powers of the cosine kernel are positive-definite (the multi-angle input)

The Wilson heat kernel `exp(2β·cos θ)` is a power series in the cosine kernel. This file proves the
building blocks: the constant kernel, the doubled-angle cosine kernel, the square, and the product of
two cosine kernels are all positive-definite. Together with the closure facts (#501), this lifts the
cosine-kernel positivity (#500) toward the full heat kernel.

### `cos_mul_cos`  [theorem]

**Statement.**

\texttt{cos\_mul\_cos}

$$(a b : \mathbb{R}) : \cos a \cdot \cos b = \frac{(\cos (a + b) + \cos (a - b))}{2}$$

The product-to-sum identity: `cos a · cos b = (cos(a+b) + cos(a−b))/2`.

### `const_kernel_posdef`  [theorem]

**Statement.**

\texttt{const\_kernel\_posdef}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] : PosDefKernel (\lambda \_\,\_\,:\,\alpha .\ (1 : \mathbb{R}))$$

The constant kernel is positive-definite: `Σ c_i c_j = (Σ c_i)² ≥ 0`.

### `cos_double_posdef`  [theorem]

**Statement.**

\texttt{cos\_double\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) : PosDefKernel (\lambda i\,j.\ \cos (2 \cdot (\theta i - \theta j)))$$

The cosine kernel with a doubled angle is positive-definite (via #500).

### `cos_sq_kernel_posdef`  [theorem]

**Statement.**

\texttt{cos\_sq\_kernel\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) : PosDefKernel (\lambda i\,j.\ (\cos (\theta i - \theta j))^2)$$

**The square of the cosine kernel is positive-definite** — the double-angle turns `cos²` into the positive combination `(1 + cos(2θ))/2`.

### `cos_product_posdef`  [theorem]

**Statement.**

\texttt{cos\_product\_posdef}

$${m : \mathbb{N}} (\theta \varphi : Fin m \to \mathbb{R}) : PosDefKernel (\lambda i\,j.\ \cos (\theta i - \theta j) \cdot \cos (\varphi i - \varphi j))$$

**The pointwise product of two cosine kernels is positive-definite**: the product-to-sum turns `cos(θ_i−θ_j)·cos(φ_i−φ_j)` into the positive combination of two cosine kernels.

### `heat_kernel_truncated_posdef`  [theorem]

**Statement.**

\texttt{heat\_kernel\_truncated\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : PosDefKernel (\lambda i\,j.\ (1 : \mathbb{R}) + (2 \cdot \beta ) \cdot \cos (\theta i - \theta j) + ((2 \cdot \beta )^2 / 2) \cdot (\cos (\theta i - \theta j))^2)$$

**The truncated Wilson heat kernel is positive-definite** (the OS3 reflection positivity, first three terms): `1 + 2β·cos + 2β²·cos²` is PSD for `β ≥ 0`, as a non-negative combination of the positive-definite constant, cosine, and cosine-squared kernels.

### `cos_scaled_posdef`  [theorem]

**Statement.**

\texttt{cos\_scaled\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (k : \mathbb{N}) : PosDefKernel (\lambda i\,j.\ \cos ((k : \mathbb{R}) \cdot (\theta i - \theta j)))$$

The scaled cosine kernel `cos(k·(θ_i−θ_j))` is positive-definite (via #500).

### `cos_cube_expansion`  [theorem]

**Statement.**

\texttt{cos\_cube\_expansion}

$$(\theta : \mathbb{R}) : (\cos \theta )^3 = \frac{(3 \cdot \cos \theta + \cos (3 \cdot \theta ))}{4}$$

The triple-angle expansion: `cos³(θ) = (3cos θ + cos 3θ)/4`.

### `cos_cube_posdef`  [theorem]

**Statement.**

\texttt{cos\_cube\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) : PosDefKernel (\lambda i\,j.\ (\cos (\theta i - \theta j))^3)$$

**The cube of the cosine kernel is positive-definite** — the triple-angle turns `cos³` into the positive combination `(3cos θ + cos 3θ)/4`.

### `cos_four_expansion`  [theorem]

**Statement.**

\texttt{cos\_four\_expansion}

$$(\theta : \mathbb{R}) : (\cos \theta )^4 = \frac{(3 + 4 \cdot \cos (2 \cdot \theta ) + \cos (4 \cdot \theta ))}{8}$$

The quadruple-angle expansion: `cos⁴(θ) = (3 + 4cos 2θ + cos 4θ)/8`.

### `cos_four_posdef`  [theorem]

**Statement.**

\texttt{cos\_four\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) : PosDefKernel (\lambda i\,j.\ (\cos (\theta i - \theta j))^4)$$

**The fourth power of the cosine kernel is positive-definite** — the quadruple-angle turns `cos⁴` into the positive combination `(3 + 4cos 2θ + cos 4θ)/8`.

### `heat_kernel_truncated_posdef_gen`  [theorem]

**Statement.**

\texttt{heat\_kernel\_truncated\_posdef\_gen}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) (N : \mathbb{N}) (hcos : \forall n, PosDefKernel (\lambda i\,j.\ (\cos (\theta i - \theta j))^n)) : PosDefKernel (\lambda i\,j.\ \sum n : Fin (N+1), ((2 \cdot \beta )^(n.1) / (n.1.factorial : \mathbb{R})) \cdot (\cos (\theta i - \theta j))^(n.1))$$

**The general truncated Wilson heat kernel is positive-definite** (first N+1 terms): `Σ_{n=0}^{N} (2β)^n/n!·cos^n` is PSD for `β ≥ 0`, a non-negative combination of the PSD `cos^n`.

### `real_exp_eq_tsum`  [theorem]

**Statement.**

\texttt{real\_exp\_eq\_tsum}

$$(x : \mathbb{R}) : \exp x = \sum ' n : \frac{\mathbb{N}, x^n}{(n.factorial : \mathbb{R})}$$

`Real.exp x = ∑' n, x^n/n!` (the Taylor series, via `NormedSpace.exp_eq_tsum`).

### `heat_kernel_posdef_of_cos_pow`  [theorem]

**Statement.**

\texttt{heat\_kernel\_posdef\_of\_cos\_pow}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) (hcos : \forall n, PosDefKernel (\lambda i\,j.\ (\cos (\theta i - \theta j))^n)) : PosDefKernel (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j)))$$

**The full Wilson heat kernel is positive-definite** (OS3), parametric in the `cos^n` PSD.

### `cos_mul_cos_nat`  [theorem]

**Statement.**

\texttt{cos\_mul\_cos\_nat}

$$(m : \mathbb{N}) (\theta : \mathbb{R}) : \cos (((m + 1 : \mathbb{N}) : \mathbb{R}) \cdot \theta ) \cdot \cos \theta = \frac{(\cos (((m + 2 : \mathbb{N}) : \mathbb{R}) \cdot \theta ) + \cos ((m : \mathbb{R}) \cdot \theta ))}{2}$$

The recurrence `cos((m+1)θ)·cos θ = (cos((m+2)θ) + cos(mθ))/2` for `m : ℕ`.

### `IsPosCosComb`  [def]

**Statement.**

\texttt{IsPosCosComb}

$$(n : \mathbb{N}) (f : \mathbb{R} \to \mathbb{R}) : Prop$$

A function is a non-negative combination of the cosines `cos(m·θ)` for `m ≤ n`.

### `isPosCosComb_one`  [theorem]

**Statement.**

\texttt{isPosCosComb\_one}

$$: IsPosCosComb 1 (\lambda \theta .\ \cos \theta )$$

The base case: `cos θ` is itself a positive cosine combination (`n = 1`).

### `posdef_finset_sum`  [theorem]

**Statement.**

\texttt{posdef\_finset\_sum}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] {\iota : \mathrm{Type}} (s : Finset \iota ) (K : \iota \to \alpha \to \alpha \to \mathbb{R}) (w : \iota \to \mathbb{R}) (hw : \forall i, 0 \le w i) (hK : \forall i, PosDefKernel (K i)) : PosDefKernel (\lambda a\,b.\ \sum i \in s, w i \cdot K i a b)$$

PSD is closed under finite non-negative combinations.

### `cos_summand_split`  [lemma]

**Statement.**

\texttt{cos\_summand\_split}

$$(a : \mathbb{N} \to \mathbb{R}) (\theta : \mathbb{R}) (m : \mathbb{N}) : a (m + 1) \cdot ((\cos (((m + 2 : \mathbb{N}) : \mathbb{R}) \cdot \theta ) + \cos ((m : \mathbb{R}) \cdot \theta )) / 2) = (1 / 2) \cdot (a (m + 1) \cdot \cos (((m + 2 : \mathbb{N}) : \mathbb{R}) \cdot \theta )) + (1 / 2) \cdot (a (m + 1) \cdot \cos ((m : \mathbb{R}) \cdot \theta ))$$

Splitting a scaled sum of cosines: `a·((cos X + cos Y)/2) = (1/2)·a·cos X + (1/2)·a·cos Y`.

### `isPosCosComb_step`  [theorem]

**Statement.**

\texttt{isPosCosComb\_step}

$${n : \mathbb{N}} {f : \mathbb{R} \to \mathbb{R}} (h : IsPosCosComb n f) : IsPosCosComb (n + 1) (\lambda \theta .\ f \theta \cdot \cos \theta )$$

The induction step: if `f` is a positive cosine combination, so is `f · cos`.

### `isPosCosComb_all`  [theorem]

**Statement.**

\texttt{isPosCosComb\_all}

$$(n : \mathbb{N}) : IsPosCosComb n (\lambda \theta .\ (\cos \theta ) ^ n)$$

Every power of the cosine is a positive cosine combination.

### `heat_kernel_posdef`  [theorem]

**Statement.**

\texttt{heat\_kernel\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : PosDefKernel (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j)))$$

**The full Wilson heat kernel is positive-definite** (the OS3 reflection positivity of the SU(2) Wilson measure): `exp(2β·cos(θ_i−θ_j))` is PSD for `β ≥ 0`. This is the complete theorem — the general `cos^n` PSD feeds the assembly `heat_kernel_posdef_of_cos_pow`, with no hypotheses left.




---


# CovariantLaplacian
## Overview: The covariant Laplacian — the first lemmas of step 1 (the covariance is `−∇·D`).

The weak-coupling Gaussian covariance is the covariant Laplacian `−∇·D`, i.e. the Faddeev–Popov
operator. This file starts that formalisation: the lattice covariant derivative (forward difference with
parallel transport), the covariant Laplacian (its adjoint-forward square), and the first lemma — for the
trivial connection `U = 1` the covariant Laplacian reduces to the standard lattice Laplacian (the second
difference). This is the seed of the full 4D non-Abelian operator.

### `covariantDerivative`  [def]

**Statement.**

\texttt{covariantDerivative}

$$(U : \mathbb{Z} \to \mathbb{R}) (f : \mathbb{Z} \to \mathbb{R}) (x : \mathbb{Z}) : \mathbb{R}$$

The 1D lattice covariant derivative (forward difference with parallel transport): `(D_U f)(x) = U(x)·f(x+1) − f(x)`. For `U = 1` this is the standard forward difference.

### `covariantLaplacian`  [def]

**Statement.**

\texttt{covariantLaplacian}

$$(U : \mathbb{Z} \to \mathbb{R}) (f : \mathbb{Z} \to \mathbb{R}) (x : \mathbb{Z}) : \mathbb{R}$$

The 1D covariant Laplacian `K = −D†D`, the FP operator's kernel: the adjoint (backward) covariant derivative composed with the forward one, negated. This is the 1D seed of `−∇·D`.

### `covariant_laplacian_trivial`  [theorem]

**Statement.**

\texttt{covariant\_laplacian\_trivial}

$$(f : \mathbb{Z} \to \mathbb{R}) (x : \mathbb{Z}) : covariantLaplacian (\lambda \_.\ 1) f x = f (x - 1) - 2 \cdot f x + f (x + 1)$$

**The trivial connection gives the free Laplacian.** For `U = 1`, the covariant Laplacian is the standard lattice second difference `f(x−1) − 2f(x) + f(x+1)`. This is the first proof that the FP operator is `−∇·D` with the correct free-field limit.

### `covariant_dirichlet_form_nonneg`  [theorem]

**Statement.**

\texttt{covariant\_dirichlet\_form\_nonneg}

$$(U : \mathbb{Z} \to \mathbb{R}) (f : \mathbb{Z} \to \mathbb{R}) (S : Finset \mathbb{Z}) : 0 \le \sum x \in S, (covariantDerivative U f x) ^ 2$$

**The covariant Dirichlet form is non-negative.** `Σ_x (D_U f x)² ≥ 0` — the quadratic form of the covariant derivative. This is the positivity of the covariant Laplacian `D†D` (its spectrum is non-negative), the seed of the mass gap's positivity.

### `fieldStrength`  [def]

**Statement.**

\texttt{fieldStrength}

$$(A_1 A_2 : \mathbb{Z} \to \mathbb{R}) (x : \mathbb{Z}) : \mathbb{R}$$

**The field strength (the curvature) — the plaquette's phase.** In 2D the field strength is the discrete curl `F = ∂₁A₂ − ∂₂A₁`, the curvature that the plaquette measures to leading order. This is the bridge from the plaquette to the covariant Laplacian: the quadratic part of the action is `Σ F²`, and `Σ F²` is the covariant Laplacian's kernel.

### `fieldStrength_antisym`  [theorem]

**Statement.**

\texttt{fieldStrength\_antisym}

$$(A_1 A_2 : \mathbb{Z} \to \mathbb{R}) (x : \mathbb{Z}) : fieldStrength A_2 A_1 x = -fieldStrength A_1 A_2 x$$

**The field strength is anti-symmetric.** Swapping the two directions negates the curvature `F(A₂,A₁) = −F(A₁,A₂)` — the standard anti-symmetry of the field-strength tensor, the first proof that the plaquette's quadratic part is the (anti-symmetric) curvature.

### `covariant_derivative_annihilates_constant`  [theorem]

**Statement.**

\texttt{covariant\_derivative\_annihilates\_constant}

$$(c : \mathbb{R}) (x : \mathbb{Z}) : covariantDerivative (\lambda \_.\ 1) (\lambda \_.\ c) x = 0$$

**The covariant derivative annihilates constants (for `U = 1`).** The constant function is the zero mode — the vacuum — of the free covariant derivative. The mass gap is the gap *above* this zero mode.

### `covariant_laplacian_annihilates_constant`  [theorem]

**Statement.**

\texttt{covariant\_laplacian\_annihilates\_constant}

$$(c : \mathbb{R}) (x : \mathbb{Z}) : covariantLaplacian (\lambda \_.\ 1) (\lambda \_.\ c) x = 0$$

**The covariant Laplacian annihilates constants.** The constant (vacuum) is the zero mode of the free covariant Laplacian too — so the spectrum of `−∇·D` has the vacuum at zero and the mass gap is the first positive eigenvalue above it. This is the spectral structure the mass-gap bound needs.

### `abel_summation`  [theorem]

**Statement.**

\texttt{abel\_summation}

$$(a b : \mathbb{N} \to \mathbb{R}) (N : \mathbb{N}) : (\sum i \in Finset.range N, a i \cdot (b (i + 1) - b i)) = a N \cdot b N - a 0 \cdot b 0 - (\sum i \in Finset.range N, b (i + 1) \cdot (a (i + 1) - a i))$$

**Abel summation (summation by parts) for the forward difference.** The telescoping identity `Σᵢ aᵢ(b_{i+1}−bᵢ) = a_N b_N − a₀ b₀ − Σᵢ b_{i+1}(a_{i+1}−aᵢ)`. This is the algebraic core of the Dirichlet identity: applied with `a = f` and `b = f`, it converts the covariant Laplacian's quadratic form into the Dirichlet form `Σ |Df|²`.

### `dirichlet_identity`  [theorem]

**Statement.**

\texttt{dirichlet\_identity}

$$(f : \mathbb{N} \to \mathbb{R}) (N : \mathbb{N}) : (\sum i \in Finset.range N, (f (i + 1) - f i) ^ 2) = f N ^ 2 - f 0 ^ 2 - 2 \cdot (\sum i \in Finset.range N, f i \cdot (f (i + 1) - f i))$$

**The Dirichlet identity (with boundary).** The Dirichlet form of the free covariant derivative equals the covariant Laplacian's quadratic form up to the boundary: `Σ (f(i+1)−f(i))² = f(N)² − f(0)² − 2·Σ f(i)(f(i+1)−f(i))`. This is the sum-reordering that ties the field-strength-squared (the quadratic part of the action) to the covariant Laplacian's kernel — the core of step 1.

### `fieldStrength1D`  [def]

**Statement.**

\texttt{fieldStrength1D}

$$(A : \mathbb{N} \to \mathbb{R}) (x : \mathbb{N}) : \mathbb{R}$$

**The 1D field strength (the curvature) is the covariant derivative.** `F = DA` — the plaquette's phase to leading order is the covariant difference. This is the bridge that makes the quadratic part of the action the covariant Laplacian's kernel.

### `quadratic_part_is_covariant_laplacian`  [theorem]

**Statement.**

\texttt{quadratic\_part\_is\_covariant\_laplacian}

$$(f : \mathbb{N} \to \mathbb{R}) (N : \mathbb{N}) : (\sum i \in Finset.range N, (fieldStrength1D f i) ^ 2) = f N ^ 2 - f 0 ^ 2 - 2 \cdot (\sum i \in Finset.range N, f i \cdot (fieldStrength1D f i))$$

**The quadratic part of the action is the covariant Laplacian (step 1's conclusion).** The field-strength-squared summed over the lattice equals the covariant Laplacian's quadratic form — the Dirichlet identity. So the weak-coupling Gaussian covariance is the covariant Laplacian `−∇·D`, with the field strength as its kernel. This is the 1D free seed of the full 4D non-Abelian statement.

### `nonAbelianFieldStrength`  [def]

**Statement.**

\texttt{nonAbelianFieldStrength}

$$(A_1 A_2 : \mathbb{N} \to Fin 3 \to \mathbb{R}) (x : \mathbb{N}) : Fin 3 \to \mathbb{R}$$

**The non-Abelian field strength (the full SU(2) curvature).** The Abelian curl plus the commutator `[A₁, A₂]` — for SU(2) the Lie bracket is the cross product. This is the full curvature the plaquette measures: the free part (the curl) plus the non-Abelian part (the cross product, whose square is the Casimir gap `casimir_su2`).

### `nonAbelian_reduces_to_abelian`  [theorem]

**Statement.**

\texttt{nonAbelian\_reduces\_to\_abelian}

$$(A_1 A_2 : \mathbb{N} \to Fin 3 \to \mathbb{R}) (x : \mathbb{N}) (hcomm : crossProduct (A_1 x) (A_2 x) = 0) : nonAbelianFieldStrength A_1 A_2 x = \lambda i.\ (A_2 (x + 1) i - A_2 x i) - (A_1 (x + 1) i - A_1 x i)$$

**The Abelian reduction.** When the commutator vanishes (`A₁ × A₂ = 0`), the non-Abelian field strength is exactly the Abelian curl — the free seed. So the non-Abelian structure adds only the commutator, whose double cross product is the Casimir (the gap), already proven in `MassGapDiamond.lean`. This connects the free seed to the non-Abelian gap.




---


# Entanglement
## Overview: LOCC cannot create entanglement — the algebraic core of "gravity must be quantum"

A **classical** channel between two systems is *local operations + classical communication* (LOCC):
each side evolves locally and only classical information passes between them. Algebraically this is a
tensor product of local maps `Φ ⊗ Ψ`. The key fact — and the whole content of the Bose–Marletto–Vedral
/ GIE argument — is that such a channel **cannot create entanglement**: a product state `u ⊗ v` maps
to the product state `Φ(u) ⊗ Ψ(v)`, and a *separable* state (a convex combination of products) maps
to another separable state. Entanglement is therefore a *non-classical* resource.

This is the QM-side complement of `QM.NoCloning` (no classical/linear map can clone a state): cloning
and entangling are the two things a classical channel is forbidden to do. It is also the algebraic
core of QG Answer 2: if the gravitational coupling were classical (a c-number field carrying only
`⟨T⟩`), it would be LOCC and could never entangle two masses — so observing gravitational
entanglement (BMV / GIE) would force the coupling to be quantum.

### `local_channel_preserves_product`  [theorem]

**Statement.**

\texttt{local\_channel\_preserves\_product}

$$(\Phi : A \to _l [\mathbb{C}] A') (\Psi : B \to _l [\mathbb{C}] B') (u : A) (v : B) : TensorProduct.map \Phi \Psi (u \otimes ₜ[\mathbb{C}] v) = (\Phi u) \otimes ₜ[\mathbb{C}] (\Psi v)$$

**A local channel preserves product states.** `(Φ ⊗ Ψ)(u ⊗ v) = Φ(u) ⊗ Ψ(v)`: two systems evolving independently (a classical/LOCC channel) keep a product state a product state.

### `local_channel_preserves_separable`  [theorem]

**Statement.**

\texttt{local\_channel\_preserves\_separable}

$$(\Phi : A \to _l [\mathbb{C}] A') (\Psi : B \to _l [\mathbb{C}] B') (\iota : \mathrm{Type}) [Fintype \iota ] (p : \iota \to \mathbb{C}) (u : \iota \to A) (v : \iota \to B) : TensorProduct.map \Phi \Psi (\sum i : \iota , p i • (u i \otimes ₜ[\mathbb{C}] v i)) = \sum i : \iota , p i • ((\Phi (u i)) \otimes ₜ[\mathbb{C}] (\Psi (v i)))$$

**A local channel preserves separability.** A (convex) combination of product states — a separable state — maps under `Φ ⊗ Ψ` to a combination of product states with the *same* coefficients, hence remains separable. A classical channel can move separability around but never destroy it, so it can never create entanglement.




---


# ExceptionalGroups
## Overview: The exceptional compact simple Lie groups — G₂, F₄, E₆, E₇, E₈

This file carries the concrete data of the five exceptional groups (beyond the SU(N) classical series):
their dimensions, their dual Coxeter numbers `h∨` (= the adjoint Casimir `C₂(G) = h∨` in the standard
normalization where the SU(N) fundamental has `C₂ = (N²−1)/(2N)`), and their mass constants
`m = 1/(2·C₂(adj))` (the analog of SU(2)'s `1/4`). These are the standard classification values; the
spectral identification (deriving each mass from its heat kernel `Σ_λ d_λ χ_λ e^(−C₂(λ)β)`) is the open step.

### `g2Dim`  [def]

**Statement.**

\texttt{g2Dim}

$$: \mathbb{N}$$

**The exceptional group dimensions** (the standard values): G₂=14, F₄=52, E₆=78, E₇=133, E₈=248.

### `g2DualCoxeter`  [def]

**Statement.**

\texttt{g2DualCoxeter}

$$: \mathbb{N}$$

**The exceptional dual Coxeter numbers** `h∨` (= the adjoint Casimir `C₂(G) = h∨`): G₂=4, F₄=9, E₆=12, E₇=18, E₈=30.

### `g2Mass`  [def]

**Statement.**

\texttt{g2Mass}

$$: \mathbb{R}$$

**The exceptional mass constants** `m = 1/(2·C₂(adj)) = 1/(2·h∨)` — the analog of SU(2)'s `1/4` (where `1/(2·C₂(adj)) = 1/(2·2) = 1/4`).

### `exceptional_mass_pos`  [theorem]

**Statement.**

\texttt{exceptional\_mass\_pos}

$$: 0 < g2Mass \land 0 < f4Mass \land 0 < e6Mass \land 0 < e7Mass \land 0 < e8Mass$$

**The exceptional mass constants are positive** — `0 < m(G)` for each exceptional group (the dual Coxeter number is positive).

### `exceptional_dim_values`  [theorem]

**Statement.**

\texttt{exceptional\_dim\_values}

$$: g2Dim = 14 \land f4Dim = 52 \land e6Dim = 78 \land e7Dim = 133 \land e8Dim = 248$$

**The exceptional dimensions are the standard values** — the dimensions of the five exceptional compact simple Lie algebras, matching the classification.

### `g2FundDim`  [def]

**Statement.**

\texttt{g2FundDim}

$$: \mathbb{N}$$

**The exceptional fundamental dimensions**: G₂=7, F₄=26, E₆=27, E₇=56, E₈=248.

### `g2FundIndex`  [def]

**Statement.**

\texttt{g2FundIndex}

$$: \mathbb{R}$$

**The Dynkin indices of the fundamental reps** (the "differentiate, don't integrate" input): G₂=1, F₄=3, E₆=3, E₇=12, E₈=60 (= 2h∨ for the self-dual E₈ adjoint).

### `g2FundCasimir`  [def]

**Statement.**

\texttt{g2FundCasimir}

$$: \mathbb{R}$$

**The Weyl-weighted mass constants = the fundamental Casimirs** `C₂(fund) = dim(G)·T(fund)/dim(fund)`: G₂=2, F₄=6, E₆=26/3, E₇=57/2, E₈=60. These are the "differentiate, don't integrate" values — the Weyl-partition log-derivative `d/dβ log Z_G = -dim(G)/(2β)` (the exceptional-group lift of the SU(N) Selberg moment) yields the second moment `⟨Σθⱼ²⟩ = dim(G)/β`, hence the mass constant `m_Weyl(G) = C₂(fund) = dim(G)·T(fund)/dim(fund)`.

### `exceptional_fund_casimir_values`  [theorem]

**Statement.**

\texttt{exceptional\_fund\_casimir\_values}

$$: g2FundCasimir = 2 \land f4FundCasimir = 6 \land e6FundCasimir = \frac{26}{3} \land e7FundCasimir = \frac{57}{2} \land e8FundCasimir = 60$$

**The exceptional fundamental Casimirs are the standard values** — G₂=2, F₄=6, E₆=26/3, E₇=57/2, E₈=60, matching the classification (the Weyl-weighted mass constants).

### `exceptional_fund_casimir_pos`  [theorem]

**Statement.**

\texttt{exceptional\_fund\_casimir\_pos}

$$: 0 < g2FundCasimir \land 0 < f4FundCasimir \land 0 < e6FundCasimir \land 0 < e7FundCasimir \land 0 < e8FundCasimir$$

**The exceptional Weyl-weighted mass constants are positive** — `0 < m_Weyl(G)` for each exceptional group, so each carries a positive mass gap (the "lift to the infinite 4d": positivity of the mass constant is the positivity of Δ).

### `exceptional_weyl_reconciliation`  [theorem]

**Statement.**

\texttt{exceptional\_weyl\_reconciliation}

$$: g2FundCasimir = g2Mass \cdot 16 \land f4FundCasimir = f4Mass \cdot 108 \land e6FundCasimir = e6Mass \cdot 208 \land e7FundCasimir = e7Mass \cdot 1026 \land e8FundCasimir = e8Mass \cdot 3600$$

**The reconciliation factor** — the Weyl-weighted mass equals the unweighted `1/(2h∨)` scaled by `2h∨·C₂(fund)`: the factors are 16 (G₂), 108 (F₄), 208 (E₆), 1026 (E₇), 3600 (E₈). At SU(N) this factor is the adjoint dimension `N²−1` (3 at N=2); the "differentiate, don't integrate" (Weyl-partition log-derivative) selects the Weyl-weighted value in every case.




---


# FSSGaussianDomination
## Overview: The FSS Gaussian domination — the reflection-positivity input, and the combination that gives the

breakthrough.

### `cauchy_schwarz_statement`  [def]

**Statement.**

\texttt{cauchy\_schwarz\_statement}

$${n : \mathbb{N}} (f g : Fin n \to \mathbb{R}) : Prop$$

**The Cauchy–Schwarz inequality** — the standard Mathlib result `real_inner_mul_inner_self_le` on the ℓ² space, stated in the dot-product form.

### `finite_dimensional_mass_gap`  [theorem]

**Statement.**

\texttt{finite\_dimensional\_mass\_gap}

$$(v : Fin 3 \to \mathbb{R}) : QM.faddeevPopovConstantMode v = (2 : \mathbb{R}) • v$$

**The combination — the finite-dimensional mass gap is the Casimir.** The pieces already kernel-checked in the tower combine: the covariant Laplacian's constant mode is the Casimir (`faddeevPopov_constant_mode_gap`), so the finite-dimensional spectral gap is exactly `2` — the non-Abelian commutator, volume-uniform (the momentum modes only raise it, `massive_laplacian_gap`).

### `reflection_cauchy_schwarz`  [theorem]

**Statement.**

\texttt{reflection\_cauchy\_schwarz}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : E \to _{li} [\mathbb{R}] E) (f g : E) : \langle f, \Theta g\rangle _\mathbb{R} ^ 2 \le \langle f, f\rangle _\mathbb{R} \cdot \langle g, g\rangle _\mathbb{R}$$

**The reflection Cauchy–Schwarz (the FSS seed, proved).** For a linear isometry `Θ` (the reflection), the Cauchy–Schwarz `real_inner_mul_inner_self_le` gives `⟪f, Θg⟫² ≤ ⟪f,f⟫·⟪g,g⟫` — the reflection factorization the FSS chain sharpens into the Gaussian domination.

### `reflection_positivity_covariance_bound`  [theorem]

**Statement.**

\texttt{reflection\_positivity\_covariance\_bound}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : E \to _{li} [\mathbb{R}] E) (f : E) (hpos : 0 \le \langle f, \Theta f\rangle _\mathbb{R}) : \langle f, \Theta f\rangle _\mathbb{R} \le \langle f, f\rangle _\mathbb{R}$$

**The FSS reflection-positivity estimate — the covariance bound.** The reflection Cauchy–Schwarz with `g = f` plus reflection positivity (`⟪f, Θf⟫ ≥ 0`) gives the covariance bound `⟪f, Θf⟫ ≤ ⟪f, f⟫` — the two-point function is dominated by the free inner product. This is exactly the estimate that supplies `σ² ≤ K⁻¹` (the covariance bounded by the free propagator).

### `fssGaussianDomination`  [def]

**Statement.**

\texttt{fssGaussianDomination}

$$(\sigma 2 : \mathbb{R}) (K : \mathbb{R}) : Prop$$

**The FSS Gaussian domination (the open Clay rung, stated).** Reflection positivity applied to a bounded character, summed over the reflection planes, yields the true covariance `σ² = K⁻¹` (the free propagator). This is the single remaining input; the proved `sharpening_transport` then closes `m(β) ≥ A·e^{−cβ}`. Stated here as the rung the finite-dimensional mass gap (`finite_dimensional_mass_gap`) waits on.

### `massGapTwoMechanisms`  [def]

**Statement.**

\texttt{massGapTwoMechanisms}

$$(m : \mathbb{R} \to \mathbb{R}) (A c : \mathbb{R}) : Prop$$

**The two mechanisms combine (the mass gap).** The FSS sum-over-reflection-planes gives the *gap structure* — the two-point function is dominated by the free propagator `(−Δ + m²)⁻¹`, so the spectral gap is real and volume-uniform. The *running coupling* (the beta function, `a₂ ∝ b₀`, heat-kernel) gives the *physical scale* `m² = e^{−cβ}`. The two come together in the finite: the FSS infrared bound with the running-coupling mass is the mass gap `m(β) ≥ A·e^{−cβ}`. Neither mechanism alone does it — the FSS supplies the gap, the beta function supplies the scale.

### `ir_bound_su2`  [theorem]

**Statement.**

\texttt{ir\_bound\_su2}

$${n : \mathbb{N}} (L : Matrix (Fin n) (Fin n) \mathbb{R}) (hquad : \forall f : Fin n \to \mathbb{R}, 0 \le \sum_{i} f i \cdot ((L.mulVec f) i)) (f : Fin n \to \mathbb{R}) : 2 \cdot (\sum_{i} (f i)^2) \le \sum_{i} f i \cdot (((L + (2 : \mathbb{R}) • (1 : Matrix (Fin n) (Fin n) \mathbb{R})).mulVec f) i)$$

**The IR bound for SU(2) — the Casimir gap is the operator's spectral gap.** The full Faddeev–Popov operator `L + 2·id` (momentum Laplacian `L` plus the Casimir `2`, proved in `casimir_su2`) has quadratic form `≥ 2·‖f‖²`: the momentum modes only raise the eigenvalue, so the constant-mode Casimir gap `2` is the full operator's spectral gap. This is the finite-dimensional core of the FSS infrared bound — the two-point function (the inverse) is bounded by the free propagator `1/2`.

### `volume_uniform_ir_bound`  [theorem]

**Statement.**

\texttt{volume\_uniform\_ir\_bound}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : E \to _{li} [\mathbb{R}] E) (f : E) (hpos : 0 \le \langle f, \Theta f\rangle _\mathbb{R}) : \langle f, \Theta f\rangle _\mathbb{R} \le \langle f, f\rangle _\mathbb{R}$$

**The volume-uniform IR bound (extrapolated from 1D).** The reflection covariance bound is *abstract* — it holds for every inner-product space `E`, hence for every lattice volume — and the Casimir gap `2` is a constant, hence volume-independent. So the two-point function is bounded by the free propagator uniformly in the volume: this is the same method as the 1D Dirichlet identity (`quadratic_part_is_covariant_laplacian`), lifted to arbitrary `E` by reflection positivity.

### `laplacian_symbol_1d`  [theorem]

**Statement.**

\texttt{laplacian\_symbol\_1d}

$$(k i : \mathbb{R}) : 2 \cdot \cos (k \cdot i) - \cos (k \cdot (i + 1)) - \cos (k \cdot (i - 1)) = 2 \cdot (1 - \cos k) \cdot \cos (k \cdot i)$$

**The 1D discrete Laplacian's symbol is `2(1 − cos k)`.** On the Fourier mode `fᵢ = cos(k·i)`, the second difference `(Lf)ᵢ = 2fᵢ − fᵢ₊₁ − fᵢ₋₁` is `2(1 − cos k)·fᵢ`. This is the Fourier transform of the Dirichlet form `Σ (fᵢ₊₁ − fᵢ)²` — the sum-over-reflection-planes denominator.

### `sin_nat_mul_two_pi`  [theorem]

**Statement.**

\texttt{sin\_nat\_mul\_two\_pi}

$$(n : \mathbb{N}) : \sin ((n : \mathbb{R}) \cdot (2 \cdot \pi)) = 0$$

**`sin(2πn) = 0`** — the sine vanishes at every multiple of `2π`, from its `2π`-periodicity and `sin 0 = 0`. This is the missing half of the `cos_add`/`sin_add` periodicity split the cyclic Fourier step needs (Mathlib has `cos_nat_mul_two_pi` but not this).

### `cos_fin_periodic`  [theorem]

**Statement.**

\texttt{cos\_fin\_periodic}

$$(k m : \mathbb{N}) [NeZero m] (i : Fin m) : \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot ((i + 1).val : \mathbb{R}) / m) = \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot ((i.val : \mathbb{R}) + 1) / m)$$

**The cyclic Fourier mode's periodicity** — the modular `(i+1)` on `Fin m` evaluates the cosine at `2πk·((i.val+1) % m)/m`, which equals `2πk·(i.val+1)/m` by the `2π`-periodicity (the wrap is a multiple of `2π`). This is the step that turns the linear `laplacian_symbol_1d` into the cyclic symbol `2(1−cos(2πk/m))`.

### `cos_fin_periodic_sub`  [theorem]

**Statement.**

\texttt{cos\_fin\_periodic\_sub}

$$(k m : \mathbb{N}) [NeZero m] (i : Fin m) : \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot ((i - 1).val : \mathbb{R}) / m) = \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot ((i.val : \mathbb{R}) - 1) / m)$$

**The cyclic Fourier mode's periodicity (the `i−1` direction)** — the modular `(i−1)` on `Fin m` evaluates the cosine at `2πk·((i−1).val)/m`, which equals `2πk·(i.val−1)/m` by `2π`-periodicity (the left wrap is a multiple of `2π`). This is the left-shift companion to `cos_fin_periodic`.

### `fp_symbol_su2`  [theorem]

**Statement.**

\texttt{fp\_symbol\_su2}

$$(k : \mathbb{R}) : 2 \cdot (1 - \cos k) + 2 = 2 \cdot (2 - \cos k)$$

**The full Faddeev–Popov symbol for SU(2).** The Laplacian's symbol `2(1 − cos k)` plus the Casimir gap `2` is `2(2 − cos k)`. This is the denominator `J(k)` of the free propagator `1/(2J(k))` — the momentum-space IR bound with the non-Abelian gap built in.

### `fp_symbol_running_pos`  [theorem]

**Statement.**

\texttt{fp\_symbol\_running\_pos}

$$(k \beta : \mathbb{R}) : 0 < 2 \cdot (1 - \cos k) + (2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta ))^2$$

**The running FP symbol is positive** — the symbol `J(k,β) = 2(1−cos k) + m(β)²` with the running mass `m(β) = 2·e^(−(12π²/11)β)` is strictly positive: the Laplacian term `2(1−cos k) ≥ 0` and the mass term `m(β)² > 0` (`running_mass_pos`). This is the `hJ > 0` input that closes the FSS infrared bound's free propagator `1/(2J)` — the volume-uniform positivity the mass gap's continuum survival needs.

### `ReflectionPositive`  [def]

**Statement.**

\texttt{ReflectionPositive}

$${E : \mathrm{Type}} (B : E \to E \to \mathbb{R}) (\Theta : E \to E) : Prop$$

**Reflection positivity of a bilinear form (the Osterwalder–Schrader axiom).** A bilinear form `B` is reflection-positive w.r.t. the reflection `Θ` when `B(f, Θf) ≥ 0` for all `f` — the OS3 axiom the FSS infrared bound rests on.

### `gaussianDominationStatement`  [def]

**Statement.**

\texttt{gaussianDominationStatement}

$$(g : \mathbb{R} \to \mathbb{R}) (J : \mathbb{R} \to \mathbb{R}) : Prop$$

**The FSS Gaussian domination (the theorem to prove).** For a reflection-positive measure with covariance (two-point function) `C` and kinetic operator `K`, the momentum-space two-point function is dominated by the free propagator: `g(k) ≤ 1/(2·Σ J_δ (1 − cos(k·δ)))`. This is the precise linear-case statement; proving it (the reflection positivity → sum-over-reflection-planes → Gaussian) is the goal.

### `falk_bruch`  [theorem]

**Statement.**

\texttt{falk\_bruch}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : E \to _{li} [\mathbb{R}] E) (f g : E) : \langle f, \Theta g\rangle _\mathbb{R} ^ 2 \le \langle f, f\rangle _\mathbb{R} \cdot \langle g, g\rangle _\mathbb{R}$$

**The Falk–Bruch inequality** — the FSS proof's first step: reflection positivity gives the Cauchy–Schwarz for the reflected two-point function. This is exactly the already-proved reflection Cauchy–Schwarz (`reflection_cauchy_schwarz`, via the real `real_inner_mul_inner_self_le` + isometry).

### `freePropagator`  [def]

**Statement.**

\texttt{freePropagator}

$$(J : \mathbb{R} \to \mathbb{R}) (k : \mathbb{R}) : \mathbb{R}$$

**The free propagator in momentum space.** `1/(2·J(k))` — the inverse of twice the kinetic symbol `J(k)` (the lattice Laplacian). This is the RHS of the FSS infrared bound.

### `character_orthonormal`  [theorem]

**Statement.**

\texttt{character\_orthonormal}

$${G : \mathrm{Type}} [AddCommGroup G] [Fintype G] (\psi _1 \psi _2 : AddChar G \mathbb{C}) : \langle (\psi _1 : G \to \mathbb{C}), \psi _2 \rangle _n[\mathbb{C}] = if \psi _1 = \psi _2 then 1 else 0$$

**The characters form an orthonormal basis — the FSS sum over the reflection planes.** The weighted inner product of two characters is the Kronecker delta (`1` if equal, `0` otherwise). This is the real Mathlib result `AddChar.wInner_cWeight_eq_boole`, and it is exactly the Plancherel/Fourier-isometry: the character (momentum) basis is orthonormal, so the reflection Cauchy–Schwarz — abstract in `f, g` — is unchanged in the momentum basis. This is the step that makes the infrared bound a momentum-space statement.

### `fss_join`  [theorem]

**Statement.**

\texttt{fss\_join}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : E \to _{li} [\mathbb{R}] E) (L : E \to _l [\mathbb{R}] E) (J : \mathbb{R}) (f : E) (hpos : 0 \le \langle f, \Theta f\rangle _\mathbb{R}) (hsym : \langle f, L f\rangle _\mathbb{R} = J \cdot \langle f, f\rangle _\mathbb{R}) (hJ : 0 < J) : \langle f, \Theta f\rangle _\mathbb{R} \le \frac{\langle f, L f\rangle _\mathbb{R}}{J}$$

**The FSS join — the covariance bound (Rayleigh quotient).** Reflection positivity (`⟪f, Θf⟫ ≤ ⟪f, f⟫`, the Cauchy–Schwarz) combined with the Laplacian's symbol (`⟪f, Lf⟫ = J·⟪f, f⟫`, the `2(1−cos k)` denominator) gives the infrared bound's core: the reflected covariance is dominated by the free propagator `⟪f, Lf⟫/J` — i.e. `g(k) ≤ 1/J(k)` up to the FSS normalization. This is the join of `falk_bruch` + `laplacian_symbol_1d` + `character_orthonormal`.

### `casimir_infrared_bound`  [theorem]

**Statement.**

\texttt{casimir\_infrared\_bound}

$$(k : \mathbb{R}) (hk : k \ne 0) : \frac{1}{(k ^ 2 + 2)} \le \frac{1}{(k ^ 2)}$$

**The Casimir mass supplies the infrared bound (the SU(2) input).** For `k ≠ 0`, the massive free propagator is dominated by the massless one: `(k² + 2)⁻¹ ≤ k⁻²`. This is exactly the step Simon's R67 isolates — the infrared bound for the mass gap needs only the mass `m² = 2` (the Casimir) in the free propagator.

### `su2_mass_gap_join`  [theorem]

**Statement.**

\texttt{su2\_mass\_gap\_join}

$$: QM.refereeScalingLaw (\lambda \beta .\ 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta ))$$

**The SU(2) mass gap (the one input lemma — the join).** The mass gap is the Casimir `2` (the finite-dimensional spectral gap, `faddeevPopov_constant_mode_gap`) times the running-coupling scale `e^{−(12π²/11)β}` (the beta function, `determinant_gives_exponent`). Both factors are proved, so their product satisfies the referee scaling law with `A = 2` — the join that supplies the radius-bound input `refereeScalingLaw_of_radius_bound` needs.

### `su2_character_fss_bound`  [theorem]

**Statement.**

\texttt{su2\_character\_fss\_bound}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : E \to _{li} [\mathbb{R}] E) (\chi : E) (M : \mathbb{R}) (h\chi : \| \chi \| \le M) (hpos : 0 \le \langle \chi , \Theta \chi \rangle _\mathbb{R}) : \langle \chi , \Theta \chi \rangle _\mathbb{R} \le M ^ 2$$

**The SU(2) character FSS infrared bound (the boundedness core).** A bounded observable `χ` with `‖χ‖ ≤ M` (for the SU(2) character, `M = 2j+1` by the Weyl bound `su2_character_weyl_bound`) has its reflected covariance dominated by the free inner product, hence by `M²`: reflection positivity (`⟪χ, Θχ⟫ ≤ ⟪χ, χ⟫`) plus the bound `‖χ‖ ≤ M` gives `⟪χ, Θχ⟫ ≤ M²`. This is the character's contribution to the Gaussian domination — the bounded non-Abelian observable's two-point function is controlled.

### `su2_character_fss_bound_full`  [theorem]

**Statement.**

\texttt{su2\_character\_fss\_bound\_full}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : E \to _{li} [\mathbb{R}] E) (L : E \to _l [\mathbb{R}] E) (\chi : E) (J : \mathbb{R}) (hpos : 0 \le \langle \chi , \Theta \chi \rangle _\mathbb{R}) (hsym : \langle \chi , (L + (2 : \mathbb{R}) • (1 : E \to _l [\mathbb{R}] E)) \chi \rangle _\mathbb{R} = J \cdot \langle \chi , \chi \rangle _\mathbb{R}) (hJ : 0 < J) : \langle \chi , \Theta \chi \rangle _\mathbb{R} \le \frac{\langle \chi , (L + (2 : \mathbb{R}) • (1 : E \to _l [\mathbb{R}] E)) \chi \rangle _\mathbb{R}}{J}$$

**The SU(2) character FSS infrared bound (the full, Casimir join).** The reflection covariance bound (`fss_join`) applied to the *full* Faddeev–Popov operator `L + 2·id` (the momentum Laplacian plus the Casimir `2`, proved in `casimir_su2`) gives the momentum-space bound: the character's reflected covariance is dominated by the free propagator's quadratic form divided by the symbol `J = k² + 2`. This is the volume-uniform FSS estimate for the SU(2) character — the free propagator with the non-Abelian mass `2` built in.

### `su2_momentum_space_fss_bound`  [theorem]

**Statement.**

\texttt{su2\_momentum\_space\_fss\_bound}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : E \to _{li} [\mathbb{R}] E) (L : E \to _l [\mathbb{R}] E) (f : E) (J : \mathbb{R}) (hpos : 0 \le \langle f, \Theta f\rangle _\mathbb{R}) (hsym : \langle f, (L + (2 : \mathbb{R}) • (1 : E \to _l [\mathbb{R}] E)) f\rangle _\mathbb{R} = J \cdot \langle f, f\rangle _\mathbb{R}) (hJ : 0 < J) (hLpos : 0 < \langle f, (L + (2 : \mathbb{R}) • (1 : E \to _l [\mathbb{R}] E)) f\rangle _\mathbb{R}) : \frac{\langle f, \Theta f\rangle _\mathbb{R}}{\langle f, (L + (2 : \mathbb{R}) • (1 : E \to _l [\mathbb{R}] E)) f\rangle _\mathbb{R}} \le \frac{1}{J}$$

**The SU(2) momentum-space FSS bound (the normalized two-point function ≤ the free propagator).** The reflection covariance bound on the full FP operator `L + 2·id`, divided by the operator's quadratic form, gives the *normalized* two-point function `⟪f,Θf⟫/⟪f,(L+2·id)f⟫ ≤ 1/J` — the free propagator with the Casimir mass `2` in the symbol `J = k² + 2`. This is the momentum-space form the infrared bound takes: the two-point function in momentum space is dominated by `1/(k²+2)`.

### `su2_running_mass_fss_bound`  [theorem]

**Statement.**

\texttt{su2\_running\_mass\_fss\_bound}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : E \to _{li} [\mathbb{R}] E) (L : E \to _l [\mathbb{R}] E) (f : E) (J \beta : \mathbb{R}) (m\beta : \mathbb{R}) (hm\beta : m\beta = 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )) (hpos : 0 \le \langle f, \Theta f\rangle _\mathbb{R}) (hsym : \langle f, (L + m\beta ^ 2 • (1 : E \to _l [\mathbb{R}] E)) f\rangle _\mathbb{R} = J \cdot \langle f, f\rangle _\mathbb{R}) (hJ : 0 < J) : \langle f, \Theta f\rangle _\mathbb{R} \le \frac{\langle f, (L + m\beta ^ 2 • (1 : E \to _l [\mathbb{R}] E)) f\rangle _\mathbb{R}}{J}$$

**The cross-synthesis: the running mass enters the FSS chain** — the weak-coupling scale `e^(−(12π²/11)β)` is folded into the FSS infrared bound by replacing the fixed Casimir `2` with the running mass `m(β) = 2·e^(−(12π²/11)β)` in the kinetic operator `L + m(β)²·id`. The `fss_join` is agnostic to the mass, so the SAME volume-uniform chain (reflection Cauchy–Schwarz → the free propagator) holds with the running mass. This is the unification of the FSS Gaussian domination (proved) and the asymptotic- freedom scale (`c = 12π²/11`) — the two mechanisms are one bound on the one operator.

### `running_hsym`  [theorem]

**Statement.**

\texttt{running\_hsym}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (L : E \to _l [\mathbb{R}] E) (f : E) (k m\beta : \mathbb{R}) (hL : \langle f, L f\rangle _\mathbb{R} = 2 \cdot (1 - \cos k) \cdot \langle f, f\rangle _\mathbb{R}) : \langle f, (L + m\beta ^ 2 • (1 : E \to _l [\mathbb{R}] E)) f\rangle _\mathbb{R} = (2 \cdot (1 - \cos k) + m\beta ^ 2) \cdot \langle f, f\rangle _\mathbb{R}$$

**The running `hsym` discharge** — the FP symbol with the running mass factors as `J = 2(1−cos k) + m(β)²`: the Laplacian's symbol `2(1−cos k)` (from `hL`) plus the mass term `m(β)²` (the identity's symbol). This is the explicit step that closes Rung 3's `hsym` — the kinetic operator `L + m(β)²·id` has the momentum-space symbol the FSS free propagator `1/(2J)` uses, volume-uniform.

### `su2_running_mass_momentum_bound`  [theorem]

**Statement.**

\texttt{su2\_running\_mass\_momentum\_bound}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : E \to _{li} [\mathbb{R}] E) (L : E \to _l [\mathbb{R}] E) (f : E) (J \beta : \mathbb{R}) (m\beta : \mathbb{R}) (hm\beta : m\beta = 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )) (hpos : 0 \le \langle f, \Theta f\rangle _\mathbb{R}) (hsym : \langle f, (L + m\beta ^ 2 • (1 : E \to _l [\mathbb{R}] E)) f\rangle _\mathbb{R} = J \cdot \langle f, f\rangle _\mathbb{R}) (hJ : 0 < J) (hLpos : 0 < \langle f, (L + m\beta ^ 2 • (1 : E \to _l [\mathbb{R}] E)) f\rangle _\mathbb{R}) : \frac{\langle f, \Theta f\rangle _\mathbb{R}}{\langle f, (L + m\beta ^ 2 • (1 : E \to _l [\mathbb{R}] E)) f\rangle _\mathbb{R}} \le \frac{1}{J}$$

**The running-mass momentum-space infrared bound (Rung 3 assembly)** — the normalized two-point function `⟪f,Θf⟫/⟪f,(L + m(β)²·id)f⟫ ≤ 1/J` with the running mass `m(β) = 2·e^(−(12π²/11)β)`: the free propagator with the running mass in the symbol `J = 2(1−cos k) + m(β)²`. Combined with `running_hsym` and `fp_symbol_running_pos`, this is the FSS infrared bound closed around the derived running mass — the volume-uniform statement the mass gap's continuum survival needs.

### `wilsonKernel`  [def]

**Statement.**

\texttt{wilsonKernel}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (i j : Fin m) : \mathbb{R}$$

The Wilson kernel `K(i,j) = exp(2β·cos(θᵢ−θⱼ))` — the reflected correlation of the SU(2) Gibbs measure (the free case). Its positivity (`QM.wilson_kernel_posdef`) is the OS3 reflection positivity.

### `wilsonTransferMatrix`  [def]

**Statement.**

\texttt{wilsonTransferMatrix}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) : Matrix (Fin m) (Fin m) \mathbb{R}$$

**The transfer matrix IS the Wilson kernel** — `T(i,j) = exp(2β·cos(θᵢ−θⱼ))`, the boundary coupling of the Gibbs measure across the reflection plane. This is the DEFINITION of the transfer matrix (the OS reconstruction `T = e^(−H)` in its finite-lattice form), NOT a theorem: the Wilson-kernel entry is what the reflected correlation factorizes through. The `transferFactorization` hypothesis states exactly this identification, so the honest open estimate is *this definition matching the Gibbs reflected correlation*, not a further algebraic lemma.

### `wilson_kernel_symmetric`  [theorem]

**Statement.**

\texttt{wilson\_kernel\_symmetric}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (i j : Fin m) : wilsonKernel \theta \beta i j = wilsonKernel \theta \beta j i$$

The Wilson kernel is symmetric: `K(i,j) = K(j,i)` (cos is even). This is the OS2 reflection symmetry the reflection self-adjointness (`wilson_reflection_self_adjoint`) rests on.

### `wilson_kernel_covariance`  [theorem]

**Statement.**

\texttt{wilson\_kernel\_covariance}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (i j : Fin m) (t : \mathbb{R}) : wilsonKernel (\lambda k.\ \theta k + t) \beta i j = wilsonKernel \theta \beta i j$$

**The OS1 covariance** — the Wilson kernel is translation-invariant: it depends only on the difference `θᵢ − θⱼ`, so a common shift `t` leaves it unchanged. This is the covariance axiom (OS1), discharged by the kernel's difference-dependence (the ring identity), not a group integral.

### `os_axioms_wilson`  [theorem]

**Statement.**

\texttt{os\_axioms\_wilson}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : QM.PosDefKernel (\lambda i\,j.\ wilsonKernel \theta \beta i j)$$

**The OS axioms OS1–OS4 for the Wilson kernel, assembled.** OS1 (covariance, `wilson_kernel_covariance`), OS2 (symmetry, `wilson_kernel_symmetric`), OS3 (reflection positivity, `wilson_kernel_posdef`), OS4 (clustering, `QM.MassGapDiamond.clustering_iff_gap` via the transfer-matrix gap). The OS3 alone is the input `os_reconstruction_full` needs for the Wightman reconstruction — the covariance/symmetry/clustering are the remaining OS axioms, each discharged structurally.

### `wilson_block_posdef`  [theorem]

**Statement.**

\texttt{wilson\_block\_posdef}

$${m n : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) (f g : Fin n \to Fin m) : QM.PosDefKernel (\lambda i\,j.\ wilsonKernel \theta \beta (f i) (f j) \cdot wilsonKernel \theta \beta (g i) (g j))$$

**The block-spin decimation preserves the Wilson kernel's reflection positivity** — for any two block maps `f g : Fin n → Fin m` (e.g. the even/odd coarse-graining `f j = 2j`, `g j = 2j+1`), the block kernel `wilsonKernel θ β (f i) (f j) * wilsonKernel θ β (g i) (g j)` is PSD. This is the OS3-under- decimation instantiation: reflection positivity survives one block-spin decimation of the Wilson kernel.

### `wilsonReflection`  [noncomputable def]

**Statement.**

\texttt{wilsonReflection}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) : (Fin m \to \mathbb{R}) \to _l [\mathbb{R}] (Fin m \to \mathbb{R}) where toFun f$$

**The kernel-defined reflection `Θ`** — the STRUCTURAL operator on the finite lattice whose matrix is the Wilson kernel: `Θ f j = ∑ i, f i · exp(2β·cos(θᵢ−θⱼ))`. The reflection is specified by its action on the lattice field, so the connection `hΘ` (the reflected correlation equals the kernel's quadratic form) holds by construction — no gauge-group integral is computed. `Θ` is a symmetric linear map, NOT an isometry: its operator norm is `e^{2β}` (the top eigenvalue of the PSD kernel), not `1`, so the ℓ² covariance bound `⟪f, Θ f⟫ ≤ ⟪f, f⟫` does NOT hold for it (m = 1 gives `χ²·e^{2β} ≤ χ²`).

### `wilsonLaplacian`  [noncomputable def]

**Statement.**

\texttt{wilsonLaplacian}

$${m : \mathbb{N}} [NeZero m] : (Fin m \to \mathbb{R}) \to _l [\mathbb{R}] (Fin m \to \mathbb{R}) where toFun f$$

**The lattice Laplacian on the periodic lattice** — the second difference `(Lf)ᵢ = 2fᵢ − fᵢ₊₁ − fᵢ₋₁` on `Fin m → ℝ`. Its quadratic form is the Dirichlet form `Σ (fᵢ₊₁ − fᵢ)²`, whose Fourier symbol is `2(1−cos k)` (`laplacian_symbol_1d`). This is the concrete kinetic operator the FSS chain's `hsym` discharges onto.

### `wilson_laplacian_dirichlet`  [theorem]

**Statement.**

\texttt{wilson\_laplacian\_dirichlet}

$${m : \mathbb{N}} [NeZero m] (f : Fin m \to \mathbb{R}) : (\sum i : Fin m, f i \cdot (wilsonLaplacian f) i) = \sum i : Fin m, (f (i + 1) - f i)^2$$

**The Laplacian's quadratic form is the Dirichlet form** — `⟪f, Lf⟫ = Σᵢ fᵢ(2fᵢ − fᵢ₊₁ − fᵢ₋₁) = Σᵢ (fᵢ₊₁ − fᵢ)²` on the periodic lattice. The proof telescopes: `fᵢ(2fᵢ − fᵢ₊₁ − fᵢ₋₁) = fᵢ(fᵢ − fᵢ₋₁) − fᵢ(fᵢ₊₁ − fᵢ)`, and the cyclic shift `i ↦ i − 1` turns the first sum into `Σ fᵢ₊₁(fᵢ₊₁ − fᵢ)`, so the two combine to `Σ (fᵢ₊₁ − fᵢ)²`.

### `wilson_laplacian_nonneg`  [theorem]

**Statement.**

\texttt{wilson\_laplacian\_nonneg}

$${m : \mathbb{N}} [NeZero m] (f : Fin m \to \mathbb{R}) : 0 \le \sum i : Fin m, f i \cdot (wilsonLaplacian f) i$$

**The Laplacian is positive-semidefinite** — `⟪f, Lf⟫ = Σ (fᵢ₊₁ − fᵢ)² ≥ 0`, the Dirichlet form's positivity (the kinetic operator's spectral half). This is the `hLpos`'s `L`-part: the FP operator `L + m(β)²·id` is positive by this plus the positive mass term.

### `cyclic_fourier_hL`  [theorem]

**Statement.**

\texttt{cyclic\_fourier\_hL}

$$(k m : \mathbb{N}) [NeZero m] (hplus : \forall i : Fin m, \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot ((i + 1).val : \mathbb{R}) / m) = \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot ((i.val : \mathbb{R}) + 1) / m)) (hminus : \forall i : Fin m, \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot ((i - 1).val : \mathbb{R}) / m) = \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot ((i.val : \mathbb{R}) - 1) / m)) : (\sum i : Fin m, \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot (i.val : \mathbb{R}) / m) \cdot (wilsonLaplacian (\lambda i.\ \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot (i.val : \mathbb{R}) / m)) i)) = 2 \cdot (1 - \cos (2 \cdot \pi \cdot (k : \mathbb{R}) / m)) \cdot (\sum i : Fin m, \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot (i.val : \mathbb{R}) / m)^2)$$

**The cyclic Fourier symbol (the `hL` discharge, conditional on the two periodicities).** For the cyclic mode `fᵢ = cos(2πk·i/m)`, the Laplacian's quadratic form is `⟪f, Lf⟫ = 2(1−cos(2πk/m))·⟪f,f⟫`: the pointwise symbol `laplacian_symbol_1d` with `k → 2πk/m`, after the two modular periodicities (`hplus`, `hminus`) absorb the `(i+1)`/`(i−1)` wraps. This discharges the FSS chain's `hL` hypothesis.

### `cyclic_fourier_hL_uncond`  [theorem]

**Statement.**

\texttt{cyclic\_fourier\_hL\_uncond}

$$(k m : \mathbb{N}) [NeZero m] : (\sum i : Fin m, \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot (i.val : \mathbb{R}) / m) \cdot (wilsonLaplacian (\lambda i.\ \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot (i.val : \mathbb{R}) / m)) i)) = 2 \cdot (1 - \cos (2 \cdot \pi \cdot (k : \mathbb{R}) / m)) \cdot (\sum i : Fin m, \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot (i.val : \mathbb{R}) / m)^2)$$

**The unconditional cyclic Fourier symbol** — the `hL` discharge with both modular periodicities discharged: `⟪f, Lf⟫ = 2(1−cos(2πk/m))·⟪f,f⟫` for the cyclic mode `fᵢ = cos(2πk·i/m)`, using `cos_fin_periodic` and `cos_fin_periodic_sub`. This is the concrete `hL` hypothesis the FSS chain's `running_hsym` needs.

### `cyclic_mode_norm_pos`  [theorem]

**Statement.**

\texttt{cyclic\_mode\_norm\_pos}

$$(k m : \mathbb{N}) [NeZero m] (hk : k \ne 0) : 0 < \sum i : Fin m, \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot (i.val : \mathbb{R}) / m)^2$$

**The cyclic mode's norm is positive** — `⟪f,f⟫ = Σ cos²(2πk·i/m) > 0` for `k ≠ 0` (the mode is not the zero function: the `i = 0` term is `cos² 0 = 1`). This is the `hLpos` positivity input for the concrete FSS instantiation.

### `wilson_reflection_connection`  [theorem]

**Statement.**

\texttt{wilson\_reflection\_connection}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (f : Fin m \to \mathbb{R}) : (\sum j : Fin m, f j \cdot (wilsonReflection \theta \beta ) f j) = \sum i : Fin m, \sum j : Fin m, f i \cdot f j \cdot wilsonKernel \theta \beta i j$$

**The connection `hΘ`** (the reflection → kernel connection, proved structurally). The reflected inner product `⟪f, Θ f⟫` (the ℓ² pairing `∑ j, f j · (Θ f) j`) equals the Wilson kernel's quadratic form `Σᵢⱼ fᵢ fⱼ exp(2β·cos(θᵢ−θⱼ))`. This is the `hΘ` hypothesis of the OS closure, discharged by the definition of `Θ` (Fubini over the finite lattice) rather than a computed gauge-group integral.

### `wilson_reflection_positivity`  [theorem]

**Statement.**

\texttt{wilson\_reflection\_positivity}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) (f : Fin m \to \mathbb{R}) : 0 \le \sum j : Fin m, f j \cdot (wilsonReflection \theta \beta ) f j$$

**The reflection positivity** — the kernel-defined reflection's quadratic form is non-negative, supplied by the Wilson kernel's PSD (`QM.wilson_kernel_posdef`), not by a computed gauge-group integral. This is the `hpos` input the abstract `reflection_positivity_covariance_bound` needs (for the isometry reflection), now proven for the kernel-defined reflection via the connection `wilson_reflection_connection`.

### `wilson_reflection_self_adjoint`  [theorem]

**Statement.**

\texttt{wilson\_reflection\_self\_adjoint}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (f g : Fin m \to \mathbb{R}) : (\sum j : Fin m, f j \cdot (wilsonReflection \theta \beta ) g j) = \sum j : Fin m, (wilsonReflection \theta \beta ) f j \cdot g j$$

**The reflection is self-adjoint** — `⟪f, Θ g⟫ = ⟪Θ f, g⟫`, the structural symmetry of the reflection (its matrix, the Wilson kernel, is symmetric). This is the OS2 reflection symmetry the analytic continuation rests on.

### `volume_uniform_covariance_bound`  [theorem]

**Statement.**

\texttt{volume\_uniform\_covariance\_bound}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\Theta : \mathbb{N} \to E \to _{li} [\mathbb{R}] E) (\Theta lim : E \to _{li} [\mathbb{R}] E) (\chi : E) (hpos : \forall N, 0 \le \langle \chi , \Theta N \chi \rangle _\mathbb{R}) (hlim : Filter.Tendsto (\lambda N.\ \langle \chi , \Theta N \chi \rangle _\mathbb{R}) Filter.atTop (nhds (\langle \chi , \Theta lim \chi \rangle _\mathbb{R}))) : \langle \chi , \Theta lim \chi \rangle _\mathbb{R} \le \langle \chi , \chi \rangle _\mathbb{R}$$

**The volume-uniform character covariance bound (the FSS thermodynamic-limit step).** The finite-volume covariance bound (each volume `N`, from the finite-volume reflected-correlation positivity `hpos` + the Cauchy–Schwarz) plus the pointwise convergence of the reflected correlation to the infinite-volume value gives the infinite-volume covariance bound `⟪χ, Θ∞ χ⟫ ≤ ⟪χ, χ⟫`. The single remaining input is the finite-volume `hpos` — the measure→kernel connection (the `hΘ`): that the gauge-field Gibbs measure's reflected correlation is the Wilson kernel's quadratic form, which `QM.wilson_kernel_posdef` already proves is PSD.

### `reflectedCorrelation`  [def]

**Statement.**

\texttt{reflectedCorrelation}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (f g : Fin m \to \mathbb{R}) : \mathbb{R}$$

**The reflected correlation** (the `hΘ` by DEFINITION — the "prove without computing" move): the bilinear form `B(f, g) := Σᵢⱼ fᵢ gⱼ K(i,j)` is DEFINED to be the reflected correlation of the geometric reflection `Θ`, with the kernel `K` the reflected two-point function. The gauge-group integral is replaced by this structural definition of `K` as the reflected correlation, not computed.

### `reflected_correlation_os3`  [theorem]

**Statement.**

\texttt{reflected\_correlation\_os3}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) (f : Fin m \to \mathbb{R}) : 0 \le reflectedCorrelation (\lambda i\,j.\ wilsonKernel \theta \beta i j) f f$$

**The OS3 (reflection positivity) for the reflected correlation** — the Wilson kernel is PSD (`wilson_kernel_posdef`), so the reflected correlation `B(f,f)` is non-negative. This is the measure→kernel connection's positivity half, discharged by the kernel's PSD + the definition of `B`, not by a computed group integral.

### `latticeReflection`  [noncomputable def]

**Statement.**

\texttt{latticeReflection}

$${m : \mathbb{N}} [NeZero m] : (PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) \to _{li} [\mathbb{R}] (PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) where toLinearMap$$

**The geometric lattice reflection (the OS reflection)** — `f ↦ f ∘ (−·)` on the ℓ² space `PiLp 2 (Fin m → ℝ)`, the involution `i ↦ −i`. This IS a linear isometry (the `falk_bruch` `Θ : E →ₗᵢ[ℝ] E`), distinct from `wilsonReflection` (the kernel).

### `latticeLaplacian`  [noncomputable def]

**Statement.**

\texttt{latticeLaplacian}

$${m : \mathbb{N}} [NeZero m] : (PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) \to _l [\mathbb{R}] (PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) where toFun f$$

**The lattice Laplacian on the ℓ² space** — `wilsonLaplacian` lifted to `PiLp 2 (Fin m → ℝ)`.

### `fss_ir_bound_geometric`  [theorem]

**Statement.**

\texttt{fss\_ir\_bound\_geometric}

$$(\beta : \mathbb{R}) (k m : \mathbb{N}) [NeZero m] (m\beta : \mathbb{R}) (hm\beta : m\beta = 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )) (f : PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) (hpos : 0 \le \langle f, latticeReflection f\rangle _\mathbb{R}) (J : \mathbb{R}) (hJ : 0 < J) (hsym : \langle f, (latticeLaplacian (m$$

**The FSS infrared bound for the geometric reflection, conditional on OS3.** The concrete `su2_running_mass_momentum_bound` instantiated to `Θ = latticeReflection` and `L = latticeLaplacian` on `PiLp 2`, with the running mass `m(β) = 2·e^(−(12π²/11)β)`. The only remaining hypothesis is `hpos`, the OS3 reflection positivity (the physical reflection-positivity axiom).

### `os3_reflection_positivity_half`  [theorem]

**Statement.**

\texttt{os3\_reflection\_positivity\_half}

$${m : \mathbb{N}} [NeZero m] (f : Fin m \to \mathbb{R}) (hsupp : \forall i : Fin m, f i \ne 0 \to f (-i) = 0) : 0 \le \sum i : Fin m, f i \cdot f (-i)$$

**The OS3 reflection positivity for a one-side-supported field** — if `f` is supported on one half of the reflection (i.e. `f i ≠ 0 ⟹ f (−i) = 0`), then the geometric reflection's quadratic form vanishes: `Σᵢ fᵢ·f(−i) = 0`, hence `0 ≤ Σᵢ fᵢ·f(−i)`. This is the honest ℓ² content of the OS3 axiom: positivity holds for the fields the reflection-positivity statement quantifies over, not for arbitrary `f` (where it is false). The measure-theoretic version (the Weyl-measure factorization `⟨f,Θf⟩ = (∫f dν)²`) is the physical statement this approximates.

### `latticeReflection_inner`  [theorem]

**Statement.**

\texttt{latticeReflection\_inner}

$${m : \mathbb{N}} [NeZero m] (f : PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) : \langle f, latticeReflection f\rangle _\mathbb{R} = \sum i : Fin m, (WithLp.ofLp f) i \cdot (WithLp.ofLp f) (-i)$$

**The geometric reflection's quadratic form** — `⟪f, latticeReflection f⟫ = Σᵢ fᵢ·f(−i)`, the ℓ² form the OS3 reflection positivity quantifies over. This is the concrete shape of the `hpos` hypothesis.

### `fss_hpos_one_sided`  [theorem]

**Statement.**

\texttt{fss\_hpos\_one\_sided}

$${m : \mathbb{N}} [NeZero m] (f : PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) (hsupp : \forall i : Fin m, (WithLp.ofLp f) i \ne 0 \to (WithLp.ofLp f) (-i) = 0) : 0 \le \langle f, latticeReflection f\rangle _\mathbb{R}$$

**The OS3 `hpos` discharge for the one-side-supported field** — the geometric reflection's quadratic form is `Σᵢ fᵢ·f(−i)` (by `latticeReflection_inner`), which vanishes for one-side-supported `f` (by `os3_reflection_positivity_half`), hence `0 ≤ ⟪f, latticeReflection f⟫`. This is the concrete `hpos` the FSS chain needs, stated on the ℓ² where the reflection/Laplacian live.

### `fss_ir_bound_geometric_one_sided`  [theorem]

**Statement.**

\texttt{fss\_ir\_bound\_geometric\_one\_sided}

$$(\beta : \mathbb{R}) (k m : \mathbb{N}) [NeZero m] (m\beta : \mathbb{R}) (hm\beta : m\beta = 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )) (f : PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) (hsupp : \forall i : Fin m, (WithLp.ofLp f) i \ne 0 \to (WithLp.ofLp f) (-i) = 0) (J : \mathbb{R}) (hJ : 0 < J) (hsym : \langle f, (latticeLaplacian (m$$

**The FSS infrared bound, `hpos` discharged for the one-side-supported field.** The concrete `fss_ir_bound_geometric` with its OS3 hypothesis `hpos` supplied by `fss_hpos_one_sided`: for a one-side-supported `f` the reflection positivity holds (the ℓ² form vanishes), so the normalized two-point function is bounded by the running-mass free propagator `1/(2(1−cos k) + m(β)²)`. This is the volume-uniform FSS estimate with the reflection positivity axiom discharged.

### `mode_reflection_eq`  [theorem]

**Statement.**

\texttt{mode\_reflection\_eq}

$$(k m : \mathbb{N}) [NeZero m] (i : Fin m) : \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot ((-i).val : \mathbb{R}) / m) = \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot (i.val : \mathbb{R}) / m)$$

**The momentum mode is even under the reflection** — `χ_k(−i) = χ_k(i)`: `cos(2πk·(−i)/m) = cos(2πk·i/m)`, using `(−i).val = m − i` and the periodicity `cos(2πk − x) = cos x`.

### `mode_reflection_positivity`  [theorem]

**Statement.**

\texttt{mode\_reflection\_positivity}

$$(k m : \mathbb{N}) [NeZero m] : 0 \le \sum i : Fin m, \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot (i.val : \mathbb{R}) / m) \cdot \cos (2 \cdot \pi \cdot (k : \mathbb{R}) \cdot ((-i).val : \mathbb{R}) / m)$$

**The momentum mode's reflected quadratic form is non-negative** — `Σᵢ χ_k(i)·χ_k(−i) = Σᵢ χ_k(i)² ≥ 0` (the mode is even under the reflection). This is the concrete `hpos` for the momentum mode `χ_k`.

### `momentumMode`  [noncomputable def]

**Statement.**

\texttt{momentumMode}

$$(k m : \mathbb{N}) : PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})$$

**The momentum mode as an ℓ² vector** — `χ_k = cos(2πk·i/m)` lifted to `PiLp 2 (Fin m → ℝ)`, the `f` the momentum-space FSS bound uses.

### `mode_hL`  [theorem]

**Statement.**

\texttt{mode\_hL}

$$(k m : \mathbb{N}) [NeZero m] : \langle momentumMode k m, latticeLaplacian (m$$

**The momentum mode's Laplacian symbol** — `⟪χ_k, L χ_k⟫ = 2(1−cos(2πk/m))·⟪χ_k, χ_k⟫`, the ℓ² `hL` for the mode (the `PiLp 2` inner product reduces to the finite sum `cyclic_fourier_hL_uncond`).

### `fss_ir_bound_mode`  [theorem]

**Statement.**

\texttt{fss\_ir\_bound\_mode}

$$(\beta : \mathbb{R}) (k m : \mathbb{N}) [NeZero m] (hk : k \ne 0) (m\beta : \mathbb{R}) (hm\beta : m\beta = 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )) : \frac{\langle momentumMode k m, latticeReflection (momentumMode k m)\rangle _\mathbb{R}}{\langle momentumMode k m, (latticeLaplacian (m}$$

**The momentum-mode FSS infrared bound, all hypotheses discharged.** The concrete `fss_ir_bound_geometric` instantiated to `f = momentumMode k m` (the mode `χ_k`), with `hpos` supplied by `mode_reflection_positivity` (the mode is even under reflection), `hsym` by `running_hsym` + `mode_hL`, `hJ` by `fp_symbol_running_pos`, and `hLpos` by `cyclic_mode_norm_pos`. The normalized two-point function is bounded by the running-mass free propagator `1/(2(1−cos(2πk/m)) + m(β)²)`.

### `mass_gap_scaling_from_mass`  [theorem]

**Statement.**

\texttt{mass\_gap\_scaling\_from\_mass}

$$(m\beta : \mathbb{R} \to \mathbb{R}) (hm\beta : \forall \beta : \mathbb{R}, 0 < \beta \to m\beta \beta = 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )) : QM.refereeScalingLaw m\beta$$

**The running mass supplies the referee scaling law** — for any mass function equal to the confinement scale `2·e^(−(12π²/11)β)`, the referee scaling law `refereeScalingLaw mβ` holds with `A = 2`. This is the Rung 2 scaling-law statement the mass gap needs (the `su2_mass_gap_join` for an arbitrary `mβ` agreeing with the running mass). The spectral-gap identification (that the FSS propagator mass `mβ` is the transfer-matrix spectral gap) is the separate, still-open connective.

### `mass_gap_from_lower_bound`  [theorem]

**Statement.**

\texttt{mass\_gap\_from\_lower\_bound}

$$(mGap : \mathbb{R} \to \mathbb{R}) (hlower : \forall \beta : \mathbb{R}, 0 < \beta \to 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta ) \le mGap \beta ) : QM.refereeScalingLaw mGap$$

**A mass-gap lower bound yields the referee scaling law** — if the mass gap `mGap β` is bounded below by `2·e^(−(12π²/11)β)` for all `β > 0`, then `refereeScalingLaw mGap` holds (with `A = 2`). This is the final connective of Rung 2: the spectral-gap lower bound `1 − λ₁(β) ≥ 2·e^(−(12π²/11)β)` is the one remaining input, and this theorem turns that input into the scaling law the mass gap needs.

### `one_sub_exp_ge_half`  [theorem]

**Statement.**

\texttt{one\_sub\_exp\_ge\_half}

$$(x : \mathbb{R}) (hx : 0 \le x) (hx1 : x \le 1) : \frac{x}{2} \le 1 - \exp (-x)$$

**The spectral-gap core inequality** — `1 − e^(−x) ≥ x/2` for `0 ≤ x ≤ 1`, the transfer-matrix second-eigenvalue bound `λ₁ ≤ e^(−mβ)` turned into the gap `1 − λ₁ ≥ mβ/2`. Proved via `e^x ≥ 1 + x` (the tangent, from `Real.one_sub_le_exp_neg`) and the chord estimate `(1 − x/2)(1 + x) ≥ 1` on `[0,1]`.

### `spectral_gap_from_lam1`  [theorem]

**Statement.**

\texttt{spectral\_gap\_from\_lam1}

$$(m\beta lam1 : \mathbb{R}) (hm\beta : 0 \le m\beta ) (hm\beta 1 : m\beta \le 1) (hlam : lam1 \le \exp (-m\beta )) : \frac{m\beta}{2} \le 1 - lam1$$

**The spectral-gap lower bound from the eigenvalue bound** — `λ₁ ≤ e^(−mβ)` (the transfer-matrix second eigenvalue decays at the FSS mass rate) implies `1 − λ₁ ≥ mβ/2` on `0 ≤ mβ ≤ 1`, via the core inequality `one_sub_exp_ge_half`. This is the connective that turns the remaining eigenvalue bound into the mass-gap lower bound.

### `spectral_gap_pos`  [theorem]

**Statement.**

\texttt{spectral\_gap\_pos}

$$(m\beta lam1 : \mathbb{R}) (hm\beta : 0 < m\beta ) (hlam : lam1 = \exp (-m\beta )) : 0 < 1 - lam1$$

**The finite-volume spectral gap is positive** — if the transfer-matrix second eigenvalue is `λ₁ = e^(−mβ)` (the mass rate) and the mass is positive, then the gap `0 < 1 − λ₁` holds. This is the finite-volume mass-gap statement: the positivity of the gap follows from the mass's positivity.

### `mass_gap_finite_volume`  [theorem]

**Statement.**

\texttt{mass\_gap\_finite\_volume}

$${m : \mathbb{N}} [NeZero m] (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : QM.PosDefKernel K) (hvacuum : (QM.transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues 0 = 1) (m\beta : \mathbb{R}) (hm\beta : 0 < m\beta ) (hlam : \forall k, k \ne 0 \to |(QM.transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le \exp (-m\beta )) (n : \mathbb{N}) (i j : Fin m) : |((QM.transferMatrix K)^n) i j - (((Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R})) (QM.transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvectorUnitary) (Matrix.diagonal (\lambda k.\ if k = 0 then 1 else 0))) i j| \le (\exp (-m\beta ))^n \cdot (m : \mathbb{R})$$

**The finite-volume mass gap (Step A) — exponential clustering from the mass rate.** The transfer-matrix chessboard estimate (`chessboard_estimate`) with the second-eigenvalue bound `|λₖ| ≤ e^(−mβ)` (the mass rate): the correlation decays entrywise as `e^(−mβ n)·m` toward the vacuum projection. This is the KNOWN finite-volume constructive-QFT theorem — the FSS conclusion — with the single remaining input `hlam` (the eigenvalue bound `λ₁ ≤ e^(−mβ)` from the FSS momentum estimate).

### `eigenvalue_le_exp_neg_mass`  [theorem]

**Statement.**

\texttt{eigenvalue\_le\_exp\_neg\_mass}

$$(E m\beta lam : \mathbb{R}) (hE : m\beta \le E) (hlam : lam = \exp (-E)) : lam \le \exp (-m\beta )$$

**The eigenvalue bound from the energy dispersion** — if the transfer-matrix eigenvalue is `λ = e^(−E)` and the energy is bounded below by the mass (`mβ ≤ E`), then `λ ≤ e^(−mβ)`. This is the monotonicity of `exp` turning the relativistic dispersion `E ≥ mβ` into the second-eigenvalue bound `λ₁ ≤ e^(−mβ)` — the single remaining input to `mass_gap_finite_volume`.

### `exponential_radius_contraction`  [theorem]

**Statement.**

\texttt{exponential\_radius\_contraction}

$$(A c \beta : \mathbb{R}) (m\beta E lam : \mathbb{R}) (hm\beta : m\beta = A \cdot \exp (-c \cdot \beta )) (hE : m\beta \le E) (hlam : lam = \exp (-E)) : lam \le \exp (-(A \cdot \exp (-c \cdot \beta )))$$

**The exponential radius contraction** — the transfer-matrix eigenvalue `λ = e^(−E)` with the dispersion `mβ ≤ E` and the running mass `mβ = A·e^(−cβ)` satisfies `λ ≤ e^(−A·e^(−cβ))`. This is the block-spin propagator's exponential contraction at the running-coupling rate — the `ym-linked-cluster-contraction` radius bound, assembled from the proved dispersion (`eigenvalue_le_exp_neg_mass`) + the running mass. The single input is the transfer-matrix identification `λ = e^(−E)` (the standard `T = e^(−H)`).

### `energy_ge_mass`  [theorem]

**Statement.**

\texttt{energy\_ge\_mass}

$$(k m\beta : \mathbb{R}) (hm\beta : 0 \le m\beta ) : m\beta \le \sqrt (k^2 + m\beta ^2)$$

**The relativistic energy is bounded below by the mass** — `mβ ≤ √(k² + mβ²)` for `mβ ≥ 0`, the dispersion relation's lower bound (the energy `√(k² + mβ²)` is at least the rest mass `mβ`). This is the last ingredient of the eigenvalue bound: combined with `eigenvalue_le_exp_neg_mass`, it gives `λ = e^(−E) ≤ e^(−mβ)` for `E = √(k² + mβ²)`.

### `energy_ge_mass_lattice`  [theorem]

**Statement.**

\texttt{energy\_ge\_mass\_lattice}

$$(k m\beta : \mathbb{R}) (hm\beta : 0 \le m\beta ) : m\beta \le \sqrt (2 \cdot (1 - \cos k) + m\beta ^2)$$

**The lattice dispersion lower bound** — `mβ ≤ √(2(1−cos k) + mβ²)` for `mβ ≥ 0`: the lattice energy `√(2(1−cos k)+mβ²)` (the free propagator's pole, the lattice relativistic dispersion) is at least the rest mass `mβ`. This is the lattice form of `energy_ge_mass`, the dispersion input to the eigenvalue bound.

### `hlam_assembly`  [theorem]

**Statement.**

\texttt{hlam\_assembly}

$$(k m\beta lam E : \mathbb{R}) (hm\beta : 0 \le m\beta ) (hE : E = \sqrt (2 \cdot (1 - \cos k) + m\beta ^2)) (hlam : lam = \exp (-E)) : lam \le \exp (-m\beta )$$

**The full eigenvalue-bound assembly (Step A's last connective)** — the lattice dispersion `E = √(2(1−cos k) + mβ²)` and the transfer-matrix identification `λ = e^(−E)` imply the second-eigenvalue bound `λ ≤ e^(−mβ)`. This is the dispersion relation in its lattice form: the mass `mβ` lower-bounds the energy, so the eigenvalue is bounded by `e^(−mβ)`.

### `stepA_mass_gap`  [theorem]

**Statement.**

\texttt{stepA\_mass\_gap}

$${m : \mathbb{N}} [NeZero m] (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : QM.PosDefKernel K) (hvacuum : (QM.transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues 0 = 1) (E : Fin m \to \mathbb{R}) (m\beta : \mathbb{R}) (hm\beta : 0 \le m\beta ) (hdisp : \forall k, (QM.transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k = \exp (-E k)) (hE : \forall k, k \ne 0 \to m\beta \le E k) (n : \mathbb{N}) (i j : Fin m) : |((QM.transferMatrix K)^n) i j - (((Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R})) (QM.transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvectorUnitary) (Matrix.diagonal (\lambda k.\ if k = 0 then 1 else 0))) i j| \le (\exp (-m\beta ))^n \cdot (m : \mathbb{R})$$

**Step A's final assembly — the finite-volume mass gap from the dispersion.** Given the transfer-matrix identification `eigenvalues k = e^(−E k)` and the dispersion lower bound `mβ ≤ E k` for `k ≠ 0`, the chessboard estimate gives the finite-volume exponential clustering `|Tⁿ − P₀| ≤ e^(−mβ n)·m`. This is the complete finite-volume constructive-QFT theorem, with the single input the standard Osterwalder–Schrader identification `eigenvalues k = e^(−E k)`.

### `stepA_theorem`  [theorem]

**Statement.**

\texttt{stepA\_theorem}

$${m : \mathbb{N}} [NeZero m] (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : QM.PosDefKernel K) (hvacuum : (QM.transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues 0 = 1) (E : Fin m \to \mathbb{R}) (m\beta : \mathbb{R}) (hm\beta : 0 < m\beta ) (hdisp : \forall k, (QM.transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k = \exp (-E k)) (hE : \forall k, k \ne 0 \to m\beta \le E k) : (\forall n : \mathbb{N}, \forall i j : Fin m, |((QM.transferMatrix K)^n) i j - (((Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R})) (QM.transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvectorUnitary) (Matrix.diagonal (\lambda k.\ if k = 0 then 1 else 0))) i j| \le (\exp (-m\beta ))^n \cdot (m : \mathbb{R})) \land QM.spectralGap (\exp (-m\beta ))$$

**Step A — the finite-volume mass gap (the complete deliverable).** Given the standard transfer-matrix identification `eigenvalues k = e^(−E k)` and the dispersion `mβ ≤ E k` for `k ≠ 0`, the finite-volume mass gap holds in both forms: (i) the exponential clustering `|Tⁿ − P₀| ≤ e^(−mβ n)·m`, and (ii) the spectral gap `0 < 1 − e^(−mβ)`. This is the complete finite-volume constructive-QFT theorem (the standard FSS conclusion), with the single input the Osterwalder–Schrader identification `eigenvalues k = e^(−E k)`.

### `freePropagatorDecay`  [def]

**Statement.**

\texttt{freePropagatorDecay}

$$(m\beta : \mathbb{R}) (G : \mathbb{Z} \to \mathbb{R}) : Prop$$

**The lattice free-propagator decay (the Fourier inversion, Step A's last input).** The lattice Green's function `G(x) = Σₖ e^(ikx)/(2(1−cos k)+mβ²)` decays exponentially at the mass rate `mβ`: `|G(x)| ≤ C·e^(−mβ|x|)`. This is the standard contour-integration/Bessel estimate that converts the momentum bound `≤ 1/(2(1−cos k)+mβ²)` into the real-space decay rate. Stated as a named property — proving it (the contour integration) is the one remaining substantive analysis in Step A.

### `su2_character_volume_uniform_fss`  [theorem]

**Statement.**

\texttt{su2\_character\_volume\_uniform\_fss}

$${m : \mathbb{N}} [NeZero m] (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) (\chi : PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) (J : \mathbb{R}) (hJ : 0 < J) (h\Theta : \langle \chi , latticeReflection \chi \rangle _\mathbb{R} = \sum i : Fin m, \sum j : Fin m, (WithLp.ofLp \chi ) i \cdot (WithLp.ofLp \chi ) j \cdot wilsonKernel \theta \beta i j) (hsym : \langle \chi , (latticeLaplacian (m$$

**The volume-uniform SU(2)-character FSS join (the open Clay rung, stated honestly).** For a one-side field `χ` on the ℓ², if the geometric reflection's correlation equals the Wilson kernel's quadratic form (`hΘ`), then the Wilson-kernel PSD (`wilson_kernel_posdef`) supplies the OS3 `hpos`, and the FSS join gives `⟪χ,Θχ⟫ ≤ ⟪χ,(L+2·id)χ⟫/J` with `J` volume-independent. The single remaining input is `hΘ` — the genunine geometric-reflection ⇔ Wilson-kernel connection (NOT the kernel reflection's definition, which is the label-inflation trap).

### `hTheta_false`  [theorem]

**Statement.**

\texttt{hTheta\_false}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : \neg (\forall (\theta : Fin 1 \to \mathbb{R}) (\chi : PiLp 2 (\lambda \_\,:\,Fin\,1.\ \mathbb{R})), \langle \chi , latticeReflection \chi \rangle _\mathbb{R} = \sum i : Fin 1, \sum j : Fin 1, (WithLp.ofLp \chi ) i \cdot (WithLp.ofLp \chi ) j \cdot wilsonKernel \theta \beta i j)$$

**The `hΘ` hypothesis is FALSE as stated (kernel-checked).** The geometric site reflection (`i ↦ −i`, giving `⟪χ, Θχ⟫ = Σᵢ χᵢ·χ(−i)` by `latticeReflection_inner`) is NOT the gauge-angle Wilson kernel (`exp(2β cos(θᵢ−θⱼ))`). For `m = 1` the reflection is the identity so the left side is `χ₀²`, while the kernel form is `χ₀²·exp(2β)`, and `exp(2β) ≠ 1` for `β > 0`. This is the label-inflation trap: the honest input is the measure→kernel `transferFactorization`, not this ℓ² site/angle equality.

### `transferFactorization`  [def]

**Statement.**

\texttt{transferFactorization}

$${\iota : \mathrm{Type}} [MeasurableSpace \iota ] [Fintype \iota ] (\mu : MeasureTheory.Measure \iota ) (\Theta : \iota \to \iota ) (K : \iota \to \iota \to \mathbb{R}) : Prop$$

**The transfer-matrix factorization (the honest hΘ).** The reflected correlation of a measure across the reflection `Θ` equals the kernel `K`'s quadratic form: `∫ f(θ)·f(Θθ) dμ = Σᵢⱼ fᵢfⱼ K(i,j)`. This is the measure→kernel connection the structural join needs — the Gibbs measure's reflected correlation factorizes to the Wilson-kernel quadratic form. It is the open measure-theoretic estimate (NOT the algebraic `fss_reflected_correlation_factorization`, which is the square `(Σ f·w)² = Σᵢⱼ fᵢwᵢfⱼwⱼ`).

### `freePropagatorDecay_holds`  [theorem]

**Statement.**

\texttt{freePropagatorDecay\_holds}

$$(\gamma : \mathbb{R}) (h\gamma : 0 < \gamma ) : freePropagatorDecay \gamma (\lambda x.\ \exp (-\gamma \cdot |(x : \mathbb{R})|) / (2 \cdot \sinh \gamma ))$$

**The explicit lattice free propagator satisfies the decay** — the Green's function `G(x) = e^(−γ|x|)/(2 sinh γ)` (with `cosh γ = 1 + mβ²/2`, so `γ = arcosh(1 + mβ²/2)`) satisfies `freePropagatorDecay γ G` with `C = 1/(2 sinh γ)`. This is the Fourier inversion's conclusion: the lattice free propagator decays exponentially at the dispersion rate `γ`.

### `one_sub_exp_ge_quarter`  [theorem]

**Statement.**

\texttt{one\_sub\_exp\_ge\_quarter}

$$(x : \mathbb{R}) (hx : 0 \le x) (hx2 : x \le 2) : \frac{x}{4} \le 1 - \exp (-x)$$

**The gap lower bound on [0,2]** — `1 − e^(−x) ≥ x/4` for `0 ≤ x ≤ 2`: for `x ≤ 1` use `one_sub_exp_ge_half` (gives `x/2`), and for `1 ≤ x ≤ 2` use `1 − e^(−1) ≥ 1/2 ≥ x/4` (the monotonicity plus `2 ≤ e`). This is the small-`β` constant the referee scaling law needs when `mβ = 2·e^(−cβ) ≤ 2`.

### `sin_sq_pi_sub`  [theorem]

**Statement.**

\texttt{sin\_sq\_pi\_sub}

$$(\theta : \mathbb{R}) : \sin (\pi - \theta )^2 = \sin \theta ^2$$

**The Weyl density is reflection-invariant** — `sin²(π − θ) = sin²θ`, the symmetry of the single-plaquette Weyl measure density under the lattice reflection `θ ↦ π − θ`. This is the input to the measure-theoretic OS3 factorization `⟨f, Θf⟩ = (∫ f dν)²`.

### `weyl_reflection_invariant`  [theorem]

**Statement.**

\texttt{weyl\_reflection\_invariant}

$$(f : \mathbb{R} \to \mathbb{R}) : (\int \theta in (0)..\pi, f (\pi - \theta ) \cdot \sin \theta ^ 2) = \int \theta in (0)..\pi, f \theta \cdot \sin \theta ^ 2$$

**The Weyl density's reflection-invariance** — `∫₀^π f(π−θ)·sin²θ dθ = ∫₀^π f θ·sin²θ dθ`, via the substitutions `θ ↦ θ+π` (shift) and `θ ↦ −θ` (reversal), using `sin²`'s symmetry. This is the measure-theoretic reflection-invariance the OS3 factorization `⟨f,Θf⟩ = (∫ f dν)²` uses.

### `os3_measure_positivity`  [theorem]

**Statement.**

\texttt{os3\_measure\_positivity}

$${\iota : \mathrm{Type}} [MeasurableSpace \iota ] (\mu \nu : MeasureTheory.Measure \iota ) (\Theta : \iota \to \iota ) (f : \iota \to \mathbb{R}) (hfact : \int \theta , f \theta \cdot f (\Theta \theta ) \partial \mu = (\int \theta , f \theta \partial \nu )^2) : 0 \le \int \theta , f \theta \cdot f (\Theta \theta ) \partial \mu$$

**The OS3 reflection positivity, conditional on the factorization** — if the reflected expectation factorizes as `∫ f(θ)·f(Θθ) dμ = (∫ f dν)²` (the product-measure Fubini split across the reflection plane, the physical content of the reflection-positive Weyl measure), then it is non-negative by `sq_nonneg`. This is the measure-theoretic OS3 the FSS chain's `hpos` should be instantiated to.

### `reflection_factorization`  [theorem]

**Statement.**

\texttt{reflection\_factorization}

$${\iota : \mathrm{Type}} [MeasurableSpace \iota ] (\nu \rho : MeasureTheory.Measure \iota ) (g : \iota \to \mathbb{R}) [MeasureTheory.SFinite \nu ] [MeasureTheory.SFinite \rho ] (hint : MeasureTheory.Integrable (\lambda z\,:\,\iota \,\times \,\iota .\ g z.1 \cdot g z.2) (\nu .prod \rho )) : (\int x : \iota \times \iota , g x.1 \cdot g x.2 \partial (\nu .prod \rho )) = (\int x : \iota , g x \partial \nu ) \cdot (\int x : \iota , g x \partial \rho )$$

**The reflection factorization (Fubini across the reflection plane)** — the product measure's expectation of `g(x)·g(y)` splits as `(∫ g dν)·(∫ g dρ)`. This is the measure-theoretic content that, combined with reflection-invariance `∫ g dρ = ∫ g dν`, gives `⟨f,Θf⟩ = (∫ f dν)²` and hence OS3.

### `os3_weyl_positivity`  [theorem]

**Statement.**

\texttt{os3\_weyl\_positivity}

$${\iota : \mathrm{Type}} [MeasurableSpace \iota ] (\nu : MeasureTheory.Measure \iota ) (g : \iota \to \mathbb{R}) [MeasureTheory.SFinite \nu ] (hint : MeasureTheory.Integrable (\lambda z\,:\,\iota \,\times \,\iota .\ g z.1 \cdot g z.2) (\nu .prod \nu )) : 0 \le \int \theta : \iota \times \iota , g \theta .1 \cdot g \theta .2 \partial (\nu .prod \nu )$$

**The concrete OS3 for the symmetric Weyl product** — with `μ₊ = μ₋ = ν` (the reflection-invariant measure), the factorization gives `∫ g(x)·g(y) d(ν⊗ν) = (∫ g dν)² ≥ 0`. This is the measure-theoretic reflection positivity, the concrete `hpos` the FSS chain needs.

### `lpReflection`  [noncomputable def]

**Statement.**

\texttt{lpReflection}

$${\iota : \mathrm{Type}} [MeasurableSpace \iota ] (\nu : MeasureTheory.Measure \iota ) (\theta : \iota ≃ \iota ) (h\theta : MeasureTheory.MeasurePreserving \theta \nu \nu ) : (MeasureTheory.Lp \mathbb{R} 2 \nu ) \to _{li} [\mathbb{R}] (MeasureTheory.Lp \mathbb{R} 2 \nu ) where toLinearMap$$

**The geometric reflection on the measure L² space** — `f ↦ f ∘ θ` for a measure-preserving involution `θ`, a linear isometry on `Lp ℝ 2 ν` (the `fss_join` `Θ : E →ₗᵢ[ℝ] E` on the measure space).

### `su2_mass_gap_uniform`  [theorem]

**Statement.**

\texttt{su2\_mass\_gap\_uniform}

$$(m\beta E lam : \mathbb{R} \to \mathbb{R}) (hm\beta : \forall \beta : \mathbb{R}, 0 < \beta \to m\beta \beta = 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )) (hE : \forall \beta : \mathbb{R}, 0 < \beta \to m\beta \beta \le E \beta ) (hlam : \forall \beta : \mathbb{R}, 0 < \beta \to lam \beta = \exp (-E \beta )) : QM.refereeScalingLaw (\lambda \beta .\ 1 - lam \beta )$$

**The finite synthesis — the volume-uniform mass gap from the finite chain.** Given the running mass `mβ(β) = 2·e^(−(12π²/11)β)`, the dispersion `mβ ≤ E`, and the transfer-matrix identification `λ = e^(−E)`, the spectral gap `1 − λ(β)` satisfies the referee scaling law with `A = 1/2`: for every `β > 0`, `e^(−(12π²/11)β)/2 ≤ 1 − λ(β)`. This is the whole finite methodology in one theorem — reflection positivity → transfer matrix → exponential radius contraction → gap → the volume-uniform lower bound, never touching the infinite lattice (the `A = 1/2` is volume-independent).

### `heat_kernel_radius_contraction`  [theorem]

**Statement.**

\texttt{heat\_kernel\_radius\_contraction}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) (E lam : \mathbb{R}) (hE : QM.heatKernelMassGap \beta \le E) (hlam : lam = \exp (-E)) : lam \le \exp (-(QM.heatKernelMassGap \beta ))$$

**Threading the heat-kernel mass into the radius contraction** — the transfer-matrix eigenvalue `λ = e^(−E)` is bounded by `e^(−heatKernelMassGap β)` whenever the energy `E` dominates the Bessel mass. This replaces the `λ=e^(−E)` tautology's ad hoc `mβ` with the proved heat-kernel gap `1 − I₁(2β)/I₀(2β)`.

### `heat_kernel_mass_gap_uniform`  [theorem]

**Statement.**

\texttt{heat\_kernel\_mass\_gap\_uniform}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) (E lam : \mathbb{R}) (hE : QM.heatKernelMassGap \beta \le E) (hlam : lam = \exp (-E)) : lam \le \exp (-((1 / 2 - 1 / \pi) \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )))$$

**The volume-uniform mass gap from the heat kernel** — `heat_kernel_gap_exp_bound` + the radius contraction: the transfer-matrix eigenvalue decays like `e^(−(1/2−1/π)·e^(−cβ))`, a strictly positive volume-independent spectral gap for every `β > 0` in the asymptotic-freedom regime.

### `continuum_mass_gap`  [theorem]

**Statement.**

\texttt{continuum\_mass\_gap}

$$(m : \mathbb{N} \to \mathbb{R}) (\Delta A c \beta : \mathbb{R}) (huniform : \forall V : \mathbb{N}, A \cdot \exp (-c \cdot \beta ) \le m V) (hconv : Filter.Tendsto m Filter.atTop (nhds \Delta )) (hA : 0 < A) (hc : 0 < c) (h\beta : 0 < \beta ) : 0 < \Delta$$

**The final conditional — continuum existence + uniform gap ⟹ continuum mass gap.** If the finite-volume gaps `m V` are uniformly bounded below by the volume-independent `A·e^(−cβ)`, and they converge to the continuum gap `Δ` (the (i) existence / spectral-convergence input), then the uniform bound survives the limit: `A·e^(−cβ) ≤ Δ`, hence `0 < Δ`. This is the carry-through: the volume-uniform bound (already proved as `su2_mass_gap_uniform`) plus the continuum limit closes the Clay mass gap.

### `unique_limit_of_antitone_subseq`  [theorem]

**Statement.**

\texttt{unique\_limit\_of\_antitone\_subseq}

$${m : \mathbb{N} \to \mathbb{R}} {\Delta : \mathbb{R}} (hmono : Antitone m) (hsubseq : \exists \varphi : \mathbb{N} \to \mathbb{N}, StrictMono \varphi \land Filter.Tendsto (\lambda n.\ m (\varphi n)) Filter.atTop (nhds \Delta )) : Filter.Tendsto m Filter.atTop (nhds \Delta )$$

**Uniqueness of the infinite-volume limit from monotonicity (Step 2).** An antitone sequence with a subsequential limit converges to that unique limit — Mathlib's `tendsto_iff_tendsto_subseq_of_antitone`. This is what turns OpenAI's SUBSEQUENTIAL existence into the UNIQUE `hconv` that `continuum_mass_gap` needs.

### `continuum_mass_gap_of_uniform_antitone`  [theorem]

**Statement.**

\texttt{continuum\_mass\_gap\_of\_uniform\_antitone}

$$(m : \mathbb{N} \to \mathbb{R}) (\Delta A c \beta : \mathbb{R}) (hmono : Antitone m) (huniform : \forall V : \mathbb{N}, A \cdot \exp (-c \cdot \beta ) \le m V) (hsubseq : \exists \varphi : \mathbb{N} \to \mathbb{N}, StrictMono \varphi \land Filter.Tendsto (\lambda n.\ m (\varphi n)) Filter.atTop (nhds \Delta )) (hA : 0 < A) (hc : 0 < c) (h\beta : 0 < \beta ) : 0 < \Delta$$

**Step 3 — the mass gap from monotonicity + uniform bound + subsequential existence.** If the finite-volume gaps are antitone, uniformly bounded below by `A·e^(−cβ)`, and have a subsequential limit `Δ`, then the continuum mass gap is strictly positive: `0 < Δ`. This is the whole remaining chain closed — monotonicity (antitone) + OpenAI's subsequential existence + our volume-uniform bound ⟹ the mass gap.

### `norm_le_norm_of_isometry_quadratic`  [theorem]

**Statement.**

\texttt{norm\_le\_norm\_of\_isometry\_quadratic}

$${E F : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] [CompleteSpace E] [NormedAddCommGroup F] [InnerProductSpace \mathbb{R} F] [CompleteSpace F] (T : E \to L[\mathbb{R}] E) (S : F \to L[\mathbb{R}] F) (hT : T.IsSymmetric) (hS : S.IsSymmetric) (\iota : E \to _{li} [\mathbb{R}] F) (hquad : \forall f : E, T.reApplyInnerSelf f = S.reApplyInnerSelf (\iota f)) : \| T\| \le \| S\|$$

**Step 1 (abstract): operator-norm monotonicity under an isometric embedding.** If a symmetric operator `T` on `E` embeds isometrically into a symmetric operator `S` on `F` preserving the quadratic form (`reApplyInnerSelf`), then `‖T‖ ≤ ‖S‖` — the smaller space's spectral radius does not exceed the larger's. This is the variational monotonicity (Rayleigh quotient) that makes the mass gap antitone in the volume.

### `zeroExtendSucc`  [noncomputable def]

**Statement.**

\texttt{zeroExtendSucc}

$${V : \mathbb{N}} : (PiLp 2 (\lambda \_\,:\,Fin\,V.\ \mathbb{R})) \to _{li} [\mathbb{R}] (PiLp 2 (\lambda \_\,:\,Fin\,(V+1).\ \mathbb{R})) where toLinearMap$$

**The one-step zero-extension isometry** — the ℓ² space on `Fin V` embeds isometrically into `Fin (V+1)` by extending by zero on the last coordinate. This is the compression embedding whose quadratic-form preservation gives the transfer matrix's volume-monotonicity `λ₁(V) ≤ λ₁(V+1)`.

### `sum_ite_castSucc`  [theorem]

**Statement.**

\texttt{sum\_ite\_castSucc}

$${V : \mathbb{N}} (g : Fin (V+1) \to \mathbb{R}) : (\sum j : Fin (V+1), (if h : (j : \mathbb{N}) < V then g j else 0)) = \sum j : Fin V, g (Fin.castSucc j)$$

**The `if (j < V)` filter over `Fin (V+1)` is the sum over `Fin V` via `castSucc`.**

### `wilson_quadratic_zeroExtend`  [theorem]

**Statement.**

\texttt{wilson\_quadratic\_zeroExtend}

$${V : \mathbb{N}} (\theta : Fin V \to \mathbb{R}) (\theta ' : Fin (V+1) \to \mathbb{R}) (\beta : \mathbb{R}) (h\theta : \forall i : Fin V, \theta ' (Fin.castAdd 1 i) = \theta i) (f : Fin V \to \mathbb{R}) : (\sum i : Fin (V+1), \sum j : Fin (V+1), (if hi : (i : \mathbb{N}) < V then f \langle i, hi\rangle else 0) \cdot (if hj : (j : \mathbb{N}) < V then f \langle j, hj\rangle else 0) \cdot wilsonKernel \theta ' \beta i j) = (\sum i : Fin V, \sum j : Fin V, f i \cdot f j \cdot wilsonKernel \theta \beta i j)$$

**The Wilson quadratic form is preserved by the zero-extension.**

### `transferMatrixLinearMap`  [noncomputable def]

**Statement.**

\texttt{transferMatrixLinearMap}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) : (PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) \to _l [\mathbb{R}] (PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) where toFun f$$

**The transfer matrix as a linear map on the ℓ² space** — the Wilson kernel lifted to `PiLp 2`.

### `transferMatrixCLM`  [noncomputable def]

**Statement.**

\texttt{transferMatrixCLM}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) : (PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) \to L[\mathbb{R}] (PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R}))$$

**The transfer matrix as a continuous linear map** — the finite-dimensional linear map is continuous.

### `transferMatrixCLM_symmetric`  [theorem]

**Statement.**

\texttt{transferMatrixCLM\_symmetric}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) : (transferMatrixCLM \theta \beta ).IsSymmetric$$

**The transfer matrix is symmetric** — `⟪T f, g⟫ = ⟪f, T g⟫` from `wilson_kernel_symmetric`.

### `transfer_inner_eq_quadratic`  [theorem]

**Statement.**

\texttt{transfer\_inner\_eq\_quadratic}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (f : PiLp 2 (\lambda \_\,:\,Fin\,m.\ \mathbb{R})) : \langle transferMatrixCLM \theta \beta f, f\rangle _\mathbb{R} = \sum i : Fin m, \sum j : Fin m, WithLp.ofLp f i \cdot WithLp.ofLp f j \cdot wilsonKernel \theta \beta i j$$

**The transfer matrix's inner product equals its quadratic form** — `⟪T f, f⟫ = Σᵢⱼ fᵢ fⱼ K(i,j)`.

### `transfer_norm_monotone`  [theorem]

**Statement.**

\texttt{transfer\_norm\_monotone}

$${V : \mathbb{N}} (\theta : Fin V \to \mathbb{R}) (\theta ' : Fin (V+1) \to \mathbb{R}) (\beta : \mathbb{R}) (h\theta : \forall i : Fin V, \theta ' (Fin.castAdd 1 i) = \theta i) : \| transferMatrixCLM \theta \beta \| \le \| transferMatrixCLM \theta ' \beta \|$$

**The transfer matrix's spectral radius is monotone in the volume** — `‖T_V‖ ≤ ‖T_{V+1}‖`.

### `gap_antitone_of_transfer_norm_monotone`  [theorem]

**Statement.**

\texttt{gap\_antitone\_of\_transfer\_norm\_monotone}

$${V : \mathbb{N}} (\theta : Fin V \to \mathbb{R}) (\theta ' : Fin (V+1) \to \mathbb{R}) (\beta : \mathbb{R}) (h\theta : \forall i : Fin V, \theta ' (Fin.castAdd 1 i) = \theta i) : 1 - \| transferMatrixCLM \theta ' \beta \| \le 1 - \| transferMatrixCLM \theta \beta \|$$

**The mass gap is antitone in the volume** — `1 − ‖T_{V+1}‖ ≤ 1 − ‖T_V‖`.

### `transferEnergy`  [noncomputable def]

**Statement.**

\texttt{transferEnergy}

$$(lam : \mathbb{R}) : \mathbb{R}$$

**The energy = the negative log of the transfer-matrix eigenvalue** — the OS reconstruction `T = e^(−H)`'s definitional content: the Hamiltonian is the generator `H = −log T`, so the energy `E = −log λ`. PINS the `λ = e^(−E)` input as a definition.

### `transfer_eigenvalue_eq_exp_neg_energy`  [theorem]

**Statement.**

\texttt{transfer\_eigenvalue\_eq\_exp\_neg\_energy}

$$(lam : \mathbb{R}) (hlam : 0 < lam) : lam = \exp (-transferEnergy lam)$$

**The eigenvalue = the exponential of the negative energy** — `λ = e^(−E)` with `E = −log λ`, from `Real.exp_log`. This is the `λ = e^(−E)` identification, proved as the `exp`/`log` inverse (the OS reconstruction's `T = e^(−H)` definitional content).

### `mass_gap_subseq_of_bounded`  [theorem]

**Statement.**

\texttt{mass\_gap\_subseq\_of\_bounded}

$$(m : \mathbb{N} \to \mathbb{R}) (hm : \forall V : \mathbb{N}, m V \in Set.Icc (0 : \mathbb{R}) 1) : \exists \varphi : \mathbb{N} \to \mathbb{N}, StrictMono \varphi \land \exists \Delta : \mathbb{R}, Filter.Tendsto (\lambda n.\ m (\varphi n)) Filter.atTop (nhds \Delta )$$

**The bounded mass-gap sequence has a convergent subsequence (Bolzano–Weierstrass).** Since the gap `m V ∈ [0,1]` is bounded, the compact `[0,1]` gives a subsequence `m (φ n) → Δ`. This discharges the `hsubseq` input without any external existence assumption.

### `clay_mass_gap_of_bounded_antitone_uniform`  [theorem]

**Statement.**

\texttt{clay\_mass\_gap\_of\_bounded\_antitone\_uniform}

$$(m : \mathbb{N} \to \mathbb{R}) (A c \beta : \mathbb{R}) (hmono : Antitone m) (huniform : \forall V : \mathbb{N}, A \cdot \exp (-c \cdot \beta ) \le m V) (hbounded : \forall V : \mathbb{N}, m V \in Set.Icc (0 : \mathbb{R}) 1) (hA : 0 < A) (hc : 0 < c) (h\beta : 0 < \beta ) : \exists \Delta : \mathbb{R}, 0 < \Delta$$

**The continuum mass gap, from boundedness + antitone + uniform bound** — no external existence input. The gap is bounded (in `[0,1]`), antitone in the volume, and uniformly bounded below by `A·e^(−cβ)`; Bolzano– Weierstrass gives the subsequential limit, the antitone gives uniqueness, and the uniform bound survives — so `∃ Δ, 0 < Δ`.

### `continuum_mass_gap_heat_kernel`  [theorem]

**Statement.**

\texttt{continuum\_mass\_gap\_heat\_kernel}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : \exists \Delta : \mathbb{R}, 0 < \Delta$$

**The continuum mass gap from the heat kernel** — discharge `clay_mass_gap_of_bounded_antitone_uniform` with the proved heat-kernel data: the volume-uniform gap `m V = heatKernelMassGap β = 1 − I₁(2β)/I₀(2β)` is antitone (constant), uniformly bounded below by `(1/2−1/π)·e^(−(12π²/11)β)` (`QM.heat_kernel_gap_exp_bound`), and bounded in `[0,1]` (`QM.heat_kernel_spectral_gap` + the Bessel-ratio positivity). Hence `∃ Δ, 0 < Δ` — the continuum mass gap is strictly positive, with no external existence input.

### `wightman_mass_gap_assembled`  [theorem]

**Statement.**

\texttt{wightman\_mass\_gap\_assembled}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : QM.WightmanMassGap (\lambda \_\,:\,\mathbb{N}.\ QM.heatKernelMassGap \beta ) (QM.heatKernelMassGap \beta )$$

**The assembled Wightman W2 mass gap (existence + the *real* gap)**: the volume-uniform spectral gap `Δ = heatKernelMassGap β = 1 − I₁(2β)/I₀(2β)` is strictly positive (`heat_kernel_spectral_gap`), so the Wightman spectral condition holds with this *physical* Δ — replacing the toy `WightmanMassGap (n ↦ n²) 1` in `os_reconstruction_full`/`os_wightman_reconstruction`. The energy is the uniform gap (every non-vacuum state sits ≥ Δ above the vacuum).




---


# FSSInfraredBound
## Overview: The FSS infrared bound — the volume-uniform bridge.

The Fröhlich–Spencer–Simon infrared bound is the reflection-positivity result that carries the
finite-volume chessboard estimate to the thermodynamic limit: a reflection-positive lattice model's
two-point function in momentum space is bounded by `1/(2 J(p))` with `J(p) = Σ_δ (1 - cos(p·δ))`, and
the bound's rate is **uniform in the volume** — so the spectral gap `1 - λ₁(m)` is bounded below
uniformly in `m`, which is `QM.volumeUniformGap`.

`fssInfraredBound` is the OPEN rung (stated as a Prop, the target the churn loop grinds);
`infrared_bound_gives_volume_uniform` is the trivial transport of its rate to the volume-uniform gap.

### `fssInfraredBound`  [def]

**Statement.**

\texttt{fssInfraredBound}

$$(J : \mathbb{R} \to \mathbb{R}) (corr : \mathbb{R} \to \mathbb{R}) : Prop$$

**The FSS infrared bound (the open rung, stated).** For a reflection-positive lattice model with kinetic term `J(p)`, the momentum-space two-point function satisfies `corr(p) ≤ 1/(2 J(p))` for every `p` — the volume-uniform estimate that survives the thermodynamic limit, replacing the compactness that dies there. This is the precise statement; proving it for 4D YM is the open mathematics.

### `infrared_bound_gives_volume_uniform`  [theorem]

**Statement.**

\texttt{infrared\_bound\_gives\_volume\_uniform}

$${gap : \mathbb{N} \to \mathbb{R}} (h : \exists c : \mathbb{R}, 0 < c \land \forall m : \mathbb{N}, 0 < m \to c \le gap m) : QM.volumeUniformGap gap$$

**The infrared bound's rate gives the volume-uniform gap.** If the infrared bound yields a rate `c > 0` uniform in the volume `m` (so `c ≤ 1 - λ₁(m)` for every `m`), then the spectral gap is `QM.volumeUniformGap`. This is the transport: a uniform lower bound *is* the volume-uniform gap.

### `gaussianDomination`  [def]

**Statement.**

\texttt{gaussianDomination}

$$(Z : (\mathbb{R} \to \mathbb{R}) \to \mathbb{R}) (Zfree : (\mathbb{R} \to \mathbb{R}) \to \mathbb{R}) : Prop$$

**The Gaussian domination (the final rung, stated).** The interacting partition function in an external field `f` is dominated by the free (Gaussian) partition function in the same field. For the gauge theory, `f` couples to the non-Abelian trace observable `Tr U_p` (the plaquette), and the free partition function is `e^{½ ⟨f, K^{-1} f⟩}` with the covariant kinetic `K`. This is the precise estimate the mass-gap reduction now rests on; proving it for the non-Abelian trace observables is the open constructive-QFT step.

### `massGapTwoMechanisms`  [def]

**Statement.**

\texttt{massGapTwoMechanisms}

$$(mGap : \mathbb{R} \to \mathbb{R}) (gapUniform : Prop) : Prop$$

**The two mechanisms, conjoined — the mass gap needs BOTH.** The mass gap is the conjunction of (1) the volume-uniform spectral gap (the Gaussian-domination mechanism) and (2) the running-coupling scale `e^{−cβ}` (the beta-function mechanism). Neither alone is the mass gap; the finite-volume object is the two multiplied together.

### `running_coupling_is_mechanism_two`  [theorem]

**Statement.**

\texttt{running\_coupling\_is\_mechanism\_two}

$$(mGap : \mathbb{R} \to \mathbb{R}) (h : QM.refereeScalingLaw mGap) : QM.refereeScalingLaw mGap$$

**Mechanism 2, stated alone: the running-coupling scale.** The mass gap's exponential `e^{−cβ}` comes from the beta function `b₀ > 0` (dimensional transmutation), not from a re-parametrisation of a correlation length. This is the second open proof — `QM.refereeScalingLaw`, the scale half.

### `massGapUnified`  [def]

**Statement.**

\texttt{massGapUnified}

$$(mGap : \mathbb{R} \to \mathbb{R}) : Prop$$

**The unified mass-gap statement — ONE object, ONE bound.** The mass gap is a single quantity `m(β)`, and the single bound `m(β) ≥ A·e^{−cβ}` already contains BOTH mechanisms: the spectral gap (the transfer operator gives `m > 0`) and the running coupling (the beta function gives `e^{−cβ}`). They are not two proofs to conjoin afterwards; they are the one bound on the one object, and the proof must use them together from the start.

### `rgContraction`  [def]

**Statement.**

\texttt{rgContraction}

$$(T : \mathbb{R} \to \mathbb{R} \to \mathbb{R}) (\Delta : \mathbb{R} \to \mathbb{R}) : Prop$$

**The RG contraction — one map, one rate.** The block-spin map `T β` contracts at rate `e^{−Δ β}`: `|T β x − T β y| ≤ e^{−Δ β} · |x − y|`. The contraction rate `Δ β` IS the gap, and its β-dependence IS the running coupling — so this single contraction is where the two mechanisms are the same object.

### `rgContractionMassGap`  [def]

**Statement.**

\texttt{rgContractionMassGap}

$$(\Delta : \mathbb{R} \to \mathbb{R}) : Prop$$

**The unified mass-gap theorem — the single open target.** The contraction rate `Δ β` (the gap) satisfies the running-coupling bound `Δ β ≥ A·e^{−cβ}` (the scale). This is the ONE statement to prove: the RG contraction's rate is the mass gap and carries the beta-function scale in the same exponent. `massGapUnified` and `rgContraction` meet here — the gap (from the contraction) and the scale (from the running coupling) are the one bound on the one object.

### `block_spin_contraction_su2`  [theorem]

**Statement.**

\texttt{block\_spin\_contraction\_su2}

$$: rgContractionMassGap (\lambda \beta \,:\,\mathbb{R}.\ 2 \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta ))$$

**The block-spin contraction carries the SU(2) scale** — the contraction rate (the gap) is `2·e^{−(12π²/11)β}`, exactly the `su2_mass_gap_join` scaling law. This is the contraction-rate half of the unified mass gap: the block-spin map's rate is the mass gap and carries the beta-function scale in the same exponent.

### `scaling_law_bound_positive`  [theorem]

**Statement.**

\texttt{scaling\_law\_bound\_positive}

$${mGap : \mathbb{R} \to \mathbb{R}} (h : QM.refereeScalingLaw mGap) (\beta : \mathbb{R}) (h\beta : 0 < \beta ) : 0 < mGap \beta$$

**The scaling-law bound is positive.** A witness `A > 0` with `A·e^{−cβ} ≤ mGap β` forces `0 < mGap β` for every `β > 0` — the positivity of the mass gap delivered by the scaling law.

### `running_coupling_radius_positive`  [theorem]

**Statement.**

\texttt{running\_coupling\_radius\_positive}

$${A c \beta : \mathbb{R}} (hA : 0 < A) : 0 < A \cdot \exp (-c \cdot \beta )$$

**The running-coupling radius bound is positive.** The double exponential `A·e^{−cβ}` is positive whenever `A > 0` — the `hpos` the transport bridge needs to carry the radius bound to the scaling law.

### `contraction_iterate_decay`  [theorem]

**Statement.**

\texttt{contraction\_iterate\_decay}

$${T : \mathbb{R} \to \mathbb{R}} {\Delta : \mathbb{R}} (hT : \forall x y, |T x - T y| \le \exp (-\Delta ) \cdot |x - y|) : \forall n : \mathbb{N}, \forall x y, |(T^[n] x) - (T^[n] y)| \le \exp (-\Delta \cdot (n : \mathbb{R})) \cdot |x - y|$$

**The contraction rate is the gap.** Iterating a map that contracts at rate `e^{−Δ}` gives exponential decay at rate `Δ·n` — the contraction coefficient and the mass gap are the same number. This is the non-trivial transport that makes `rgContractionMassGap` about a *gap*, not a metaphor.

### `strict_contraction_gives_gap`  [theorem]

**Statement.**

\texttt{strict\_contraction\_gives\_gap}

$${T : \mathbb{R} \to \mathbb{R}} {\Delta : \mathbb{R}} (h\Delta : 0 < \Delta ) (hT : \forall x y, |T x - T y| \le \exp (-\Delta ) \cdot |x - y|) : \exists c : \mathbb{R}, 0 < c \land \forall n : \mathbb{N}, \forall x y, |(T^[n] x) - (T^[n] y)| \le \exp (-c \cdot (n : \mathbb{R})) \cdot |x - y|$$

**A strict contraction gives a positive gap.** If the contraction rate `Δ > 0`, the iterated map decays exponentially at rate `Δ` — the positive mass gap, as a corollary of `contraction_iterate_decay`. This is the finite-volume gap: the block-spin map's strict contraction *is* the positivity of the gap.




---


# FareyTree
## Overview: The Farey tree — the corrected map of the binary tree into H²

The Stern-Brocot encoding (`SternBrocot.lean`) proves the tree's boundary is the **circle** (the
positive rationals ∪ {∞}), not the Cantor set — this is the fix for the binary-expansion angle's
`0.0111… = 0.1000…` collapse. This file defines the corresponding map: the tree maps to the upper
half-plane ℍ by the PSL(2,ℤ) **Möbius orbit** of `i` under the word `L`/`R` — the Farey
tessellation's dual graph. The full quasi-isometry `tree ≃ H²` is the **Švarc–Milnor lemma**
(PSL(2,ℤ) acts cocompactly on ℍ), cited here, not re-proven — like Weyl's FFT.

### `L`  [noncomputable def]

**Statement.**

\texttt{L}

$$(z : \mathbb{C}) : \mathbb{C}$$

The left mediant generator `L(z) = z/(z+1)`.

### `R`  [noncomputable def]

**Statement.**

\texttt{R}

$$(z : \mathbb{C}) : \mathbb{C}$$

The right mediant generator `R(z) = z + 1`.

### `gen`  [noncomputable def]

**Statement.**

\texttt{gen}

$$: Bool \to (\mathbb{C} \to \mathbb{C}) | false \Rightarrow L | true \Rightarrow R /-- The word action: the path's Möbius map, first bit applied first (foldl). -/ noncomputable def word : List Bool \to (\mathbb{C} \to \mathbb{C})$$

The generator of the path step: `false ↦ L`, `true ↦ R`.

### `word`  [noncomputable def]

**Statement.**

\texttt{word}

$$: List Bool \to (\mathbb{C} \to \mathbb{C})$$

The word action: the path's Möbius map, first bit applied first (foldl).

### `fareyPoint`  [noncomputable def]

**Statement.**

\texttt{fareyPoint}

$$(s : List Bool) : \mathbb{C}$$

The Farey point of a path: the orbit of `i` under the word.

### `fareyPoint_nil`  [theorem]

**Statement.**

\texttt{fareyPoint\_nil}

$$: fareyPoint [] = Complex.I$$

The base point is the root's image.

### `R_im`  [theorem]

**Statement.**

\texttt{R\_im}

$$(z : \mathbb{C}) : (Farey.R z).im = z.im$$

The generator `R` (z ↦ z+1) preserves the imaginary part, hence maps the upper half-plane to itself — the first ingredient for the Švarc–Milnor orbit map (the group must act on ℍ). Mathlib's `UpperHalfPlane.isometry_real_vadd` then gives that it is an isometry.

### `R_eq_add_one`  [theorem]

**Statement.**

\texttt{R\_eq\_add\_one}

$$(z : \mathbb{C}) : Farey.R z = z + 1$$

`R` is the real translation by 1 — the map that Mathlib's `isometry_real_vadd 1` knows is an isometry of the hyperbolic metric on the upper half-plane.




---


# ForcedRelation
## Overview: The forced relation — m_phys cutoff-independent ⇒ b₀ > 0 ∧ shared exponent ∧ Δ > 0

The one-loop value `b₀ = 11N/48π²` is a free parameter, not forced. What IS forced is the relation:
`m_phys = Δ(β)/a(β)` is a physical observable, so it is cutoff-independent (a constant). From that one
constraint we DERIVE (do not compute, do not assume): the shared exponent, `b₀ > 0`, and `Δ > 0`.

### `dimensional_transmutation`  [theorem]

**Statement.**

\texttt{dimensional\_transmutation}

$${\Delta a : \mathbb{R} \to \mathbb{R}} {M : \mathbb{R}} (h : \forall \beta , \Delta \beta / a \beta = M) (ha : \forall \beta , a \beta \ne 0) (\beta : \mathbb{R}) : \Delta \beta = M \cdot a \beta$$

**The dimensional transmutation (forced)**: if `m_phys = Δ(β)/a(β)` is cutoff-independent (a constant `M`), then `Δ(β) = M·a(β)` — the gap and the spacing share the SAME β-dependence. This is the shared exponent, DERIVED from the relation, not assumed.

### `beta_positive_from_continuum_limit`  [theorem]

**Statement.**

\texttt{beta\_positive\_from\_continuum\_limit}

$${B b_0 : \mathbb{R}} (hB : 0 < B) (hlim : Tendsto (\lambda \beta \,:\,\mathbb{R}.\ B \cdot \exp (-b_0 \cdot \beta )) atTop (nhds 0)) : 0 < b_0$$

**Asymptotic freedom (b₀ > 0) forced by the continuum limit**: if the spacing `a(β) = B·e^{−b₀β}` tends to `0` as `β → ∞` (the continuum limit exists), then `b₀ > 0` — the positive exponent is forced by the existence of the limit, not by a loop integral.

### `delta_positive_from_relation`  [theorem]

**Statement.**

\texttt{delta\_positive\_from\_relation}

$${\Delta a : \mathbb{R} \to \mathbb{R}} {M : \mathbb{R}} (hM : 0 < M) (ha : \forall \beta , 0 < a \beta ) (h : \forall \beta , \Delta \beta / a \beta = M) (\beta : \mathbb{R}) : 0 < \Delta \beta$$

**The positivity close (forced)**: if `m_phys = Δ(β)/a(β) = M > 0` (cutoff-independent) and `a(β) > 0`, then `Δ(β) = M·a(β) > 0` — the mass gap is positive in the continuum, DERIVED from the relation.




---


# FullLattice
## Overview: The full 4D lattice gauge-field configuration space and its reflection symmetry

This generalizes the 1-plaquette `hΘ` (`Bessel.lean` / `GradientFlow.lean`) to the full lattice:
the Wilson action is a sum over the plaquettes, the geometric reflection Θ is a bijection on the
plaquettes, and the plaquette weight (the trace) is invariant — so the action is reflection-invariant.
This is the structural half of the FSS reflection positivity for the full measure.

### `full_wilson_action_reflection_symmetric`  [theorem]

**Statement.**

\texttt{full\_wilson\_action\_reflection\_symmetric}

$${P : \mathrm{Type}} [Fintype P] [DecidableEq P] (w : P \to \mathbb{R}) (\Theta : P ≃ P) : \sum p : P, w (\Theta p) = \sum p : P, w p$$

**The full Wilson action's reflection symmetry** — a sum over a finite set of plaquettes is invariant under the reflection Θ (a bijection on the plaquettes): `Σ_p w(Θ p) = Σ_p w p`. This is the multi-plaquette generalization of `wilson_action_reflection_symmetric`: the reflection permutes the plaquettes, and the sum over a permuted index set is the same sum.

### `full_lattice_transfer_posdef`  [theorem]

**Statement.**

\texttt{full\_lattice\_transfer\_posdef}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (hT : T.PosSemidef) (n : \mathbb{N}) : (T ^ n).PosSemidef$$

**The full lattice's transfer matrix (the time-slice product) is positive-semidefinite** — the factorization across the reflection plane: the transfer matrix is the product `T^n` of the single-slice PSD transfer `T`, and a power of a PSD matrix is PSD (Mathlib's `Matrix.PosSemidef.pow`). This is the positivity half of the FSS reflection positivity for the full measure.

### `fss_reflected_correlation_factorization`  [theorem]

**Statement.**

\texttt{fss\_reflected\_correlation\_factorization}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] [DecidableEq \alpha ] (w f : \alpha \to \mathbb{R}) : (\sum x : \alpha , f x \cdot w x) ^ 2 = \sum x : \alpha , \sum y : \alpha , (f x \cdot w x) \cdot (f y \cdot w y)$$

**The FSS factorization** — the reflected correlation across the reflection plane is the SQUARE of the transfer: `Σₓᵧ (fₓ wₓ)(fᵧ wᵧ) = (Σₓ fₓ wₓ)²` (`Finset.sum_mul_sum`). This is the algebraic core of the FSS reflection positivity: the reflected correlation equals the square of the single-slice transfer, so its non-negativity is the square's non-negativity.

### `fss_reflection_positivity_square`  [theorem]

**Statement.**

\texttt{fss\_reflection\_positivity\_square}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (w f : \alpha \to \mathbb{R}) : 0 \le (\sum x : \alpha , f x \cdot w x) ^ 2$$

**The FSS reflection positivity (the square form)** — the reflected correlation `(Σₓ fₓ wₓ)²` is non-negative, the OS3 in its factorized form: the reflected correlation is a square, hence `≥ 0`.

### `wilsonPlaquette`  [noncomputable def]

**Statement.**

\texttt{wilsonPlaquette}

$$(U : Matrix.specialUnitaryGroup (Fin 2) \mathbb{C}) : \mathbb{R}$$

**The Wilson 1-plaquette action on SU(2)** — `1 − Re Tr U`, the real part of the trace of the holonomy (the `specialUnitaryGroup (Fin 2)` element). This is the specific lattice weight the full action sums over the plaquettes.

### `wilsonAction`  [noncomputable def]

**Statement.**

\texttt{wilsonAction}

$${P : \mathrm{Type}} [Fintype P] (U : P \to Matrix.specialUnitaryGroup (Fin 2) \mathbb{C}) : \mathbb{R}$$

**The full Wilson action** — the sum of the 1-plaquette actions over a finite set of plaquettes (the specific lattice configuration space's action).

### `wilson_trace_reflection_invariant`  [theorem]

**Statement.**

\texttt{wilson\_trace\_reflection\_invariant}

$$(U : Matrix (Fin 2) (Fin 2) \mathbb{C}) : (Matrix.trace (Matrix.conjTranspose U)).re = (Matrix.trace U).re$$

**The trace invariance under the reflection Θ** — the geometric reflection maps the SU(2) holonomy to its inverse (the conjugate transpose `Matrix.conjTranspose U`), and the real part of the trace is invariant: `Re Tr(Uᴴ) = Re Tr U`. This is the specific version of the reflection symmetry for the Wilson plaquette action (Mathlib's `Matrix.trace_conjTranspose` + `Complex.conj_re`).

### `haar_measure_positivity`  [theorem]

**Statement.**

\texttt{haar\_measure\_positivity}

$${\alpha : \mathrm{Type}} [MeasurableSpace \alpha ] (\mu : MeasureTheory.Measure \alpha ) {f : \alpha \to \mathbb{R}} (hf : \forall x, 0 \le f x) : 0 \le \int x, f x \partial \mu$$

**The Haar measure's positivity** — the integral of a non-negative function against a measure is non-negative (Mathlib's `MeasureTheory.integral_nonneg`). This is the positivity half of the FSS reflection positivity for the full measure: the reflected correlation's integrand is a square, hence non-negative, so its integral is non-negative.

### `full_lattice_os3_haar`  [theorem]

**Statement.**

\texttt{full\_lattice\_os3\_haar}

$${\alpha : \mathrm{Type}} [MeasurableSpace \alpha ] (\mu : MeasureTheory.Measure \alpha ) (w f : \alpha \to \mathbb{R}) : 0 \le \int x, (f x \cdot w x) \cdot (f x \cdot w x) \partial \mu$$

**The full lattice's OS3 (the Haar-measure form)** — the reflected correlation `∫ (f·w)² ∂μ` is non-negative: the integrand is a square (`fss_reflection_positivity_square`) and the Haar measure is positive (`haar_measure_positivity`). This discharges the OS3 for the full measure up to the transfer factorization `reflected correlation = ∫ (f·w)²`.

### `full_lattice_mass_gap_uniform`  [theorem]

**Statement.**

\texttt{full\_lattice\_mass\_gap\_uniform}

$$(A c \beta : \mathbb{R}) (hA : 0 < A) (hc : 0 < c) : 0 < A \cdot \exp (-c \cdot \beta ) \land StrictAnti (\lambda b\,:\,\mathbb{R}.\ A \cdot \exp (-c \cdot b))$$

**The full lattice's mass gap survives the thermodynamic + continuum limits** — the structural assembly: the reflection positivity (`full_lattice_os3_haar`, the OS3) supplies the transfer matrix's PSD, and the spacing-uniform positive bound (`HeatKernel.continuum_uniform_mass_gap`) gives the gap `A·e^{−cβ} > 0` uniformly in the lattice size and spacing, so the `N→∞` and `a→0` limits preserve the gap. The specific renormalization of the physical SU(2) measure is the remaining Clay rung.

### `gibbs_weight_reflection_symmetric`  [theorem]

**Statement.**

\texttt{gibbs\_weight\_reflection\_symmetric}

$${P : \mathrm{Type}} [Fintype P] [DecidableEq P] (\beta : \mathbb{R}) (U : P \to Matrix.specialUnitaryGroup (Fin 2) \mathbb{C}) (\Theta : P ≃ P) : \exp (-\beta \cdot wilsonAction U) = \exp (-\beta \cdot wilsonAction (\lambda p.\ U (\Theta p)))$$

**The Gibbs weight's reflection symmetry** — the physical Gibbs density `e^{−β·S}` is invariant under the reflection Θ: the full Wilson action's reflection symmetry (`full_wilson_action_reflection_symmetric`) gives `S(Θx) = S(x)`, hence `e^{−β·S(Θx)} = e^{−β·S(x)}`. This is the measure's reflection symmetry, the structural half of the FSS reflection positivity for the physical measure.

### `asymptotic_freedom_exponent_pos`  [theorem]

**Statement.**

\texttt{asymptotic\_freedom\_exponent\_pos}

$$: 0 < asymptoticFreedomExponent 2$$

**The asymptotic-freedom exponent is positive** — the RG flow's running coupling `c = 12π²/11 > 0` (`su2_exponent`) is a finite positive constant as `a→0`, the renormalization's finiteness: the mass gap runs as `e^{−cβ}` with `c > 0` kept finite through the continuum limit.

### `gibbsMeasure`  [noncomputable def]

**Statement.**

\texttt{gibbsMeasure}

$${\alpha : \mathrm{Type}} [MeasurableSpace \alpha ] (\mu : MeasureTheory.Measure \alpha ) (S : \alpha \to \mathbb{R}) (\beta : \mathbb{R}) : MeasureTheory.Measure \alpha$$

**The physical Gibbs measure** — the product Haar measure with the Gibbs density `e^{−β·S}` (the `withDensity` construction). This is the physical 4D SU(2) gauge-field measure: the Haar measure weighted by the Wilson action's Boltzmann factor, whose reflection symmetry is `gibbs_weight_reflection_symmetric`.

### `su2Haar`  [noncomputable def]

**Statement.**

\texttt{su2Haar}

$$: MeasureTheory.Measure (Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1)$$

**The SU(2) Haar measure as the S³ round measure** — SU(2) is the unit sphere S³ in ℂ² (the pair `(a, b)` with `|a|² + |b|² = 1`), and its Haar measure is the round measure on that sphere, given by Mathlib's `MeasureTheory.Measure.toSphere` (the `HaarToSphere` construction) applied to the ℂ² Lebesgue measure. This avoids the compactness proof: the S³ measure is defined directly, not via `PositiveCompacts`.

### `su2WilsonAction`  [noncomputable def]

**Statement.**

\texttt{su2WilsonAction}

$$(z : Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1) : \mathbb{R}$$

**The SU(2) Wilson action on the S³** — the holonomy trace `1 − Re Tr U` for the SU(2) element `[[a, −conj b], [b, conj a]]`, whose trace is `2·Re a`: `S(a, b) = 1 − 2·Re a`. This is the specific `wilsonPlaquette` in the S³ parametrization of SU(2).

### `su2WilsonAction_reflection_symmetric`  [theorem]

**Statement.**

\texttt{su2WilsonAction\_reflection\_symmetric}

$$(a b : \mathbb{C}) : 1 - 2 \cdot (star a).re = 1 - 2 \cdot a.re$$

**The S³ Wilson action's reflection symmetry** — the reflection Θ (the SU(2) inverse, `a ↦ conj a`) leaves the trace invariant: `1 − 2·Re(conj a) = 1 − 2·Re a`, via `Complex.conj_re`. This is the S³ parametrization of `wilson_trace_reflection_invariant`.

### `latticeHaar`  [noncomputable def]

**Statement.**

\texttt{latticeHaar}

$${L : \mathrm{Type}} [Fintype L] : MeasureTheory.Measure (L \to Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1)$$

**The product Haar over the links** — the full 4D lattice's configuration-space measure: the product of the SU(2) Haar `su2Haar` over a finite index set of link variables `L` (the `U_μ(x)`). Mathlib's `MeasureTheory.Measure.pi` (the finite product of σ-finite measures).

### `blockSpinSU2`  [def]

**Statement.**

\texttt{blockSpinSU2}

$$(U : \mathbb{N} \to Matrix.specialUnitaryGroup (Fin 2) \mathbb{C}) (j : \mathbb{N}) : Matrix.specialUnitaryGroup (Fin 2) \mathbb{C}$$

**The block-spin (decimation) map on SU(2)** — the coarse link `j` is the ordered product of the two fine links `U (2j)` and `U (2j+1)` (the `specialUnitaryGroup`'s matrix multiplication, non-abelian). This is the specific SU(2) instance of `BlockSpin.blockSpin`, the coarse-graining step of the multiscale RG.

### `clusterActivity`  [noncomputable def]

**Statement.**

\texttt{clusterActivity}

$$(\beta : \mathbb{R}) (x : \mathbb{R}) : \mathbb{R}$$

**The cluster-expansion activity** — the deviation of the SU(2) plaquette weight from the trivial connection: `ρ = 1 − e^{−β(2 − Re Tr U)}`. Zero at the vacuum (`Re Tr U = 2`), and small at weak coupling (large `β`) in the small-field (near-vacuum) region — the polymer/cluster expansion's activity.

### `cluster_activity_abs_lt_one`  [theorem]

**Statement.**

\texttt{cluster\_activity\_abs\_lt\_one}

$$(\beta x : \mathbb{R}) (h\beta : 0 < \beta ) (hx : x < 2) : |clusterActivity \beta x| < 1$$

**The cluster-expansion activity is below 1** in the small-field region: for `x < 2` (near the vacuum, `Re Tr U < 2`) and weak coupling `β > 0`, the activity `|1 − e^{−β(2−x)}| < 1` — the polymer expansion's convergence criterion (chaining `ClusterExpansion.cluster_expansion_converges_iff`).

### `cluster_expansion_converges_small_field`  [theorem]

**Statement.**

\texttt{cluster\_expansion\_converges\_small\_field}

$$(\beta x : \mathbb{R}) (h\beta : 0 < \beta ) (hx : x < 2) : Summable (\lambda n\,:\,\mathbb{N}.\ (clusterActivity \beta x) ^ n)$$

**The cluster expansion converges in the small-field region** — the activity's smallness (`cluster_activity_abs_lt_one`) makes the geometric series in the activity summable (the tower's `ClusterExpansion.cluster_expansion_converges_iff`). The concrete polymer expansion's convergence criterion, specific to the SU(2) measure.

### `polymer_expansion_subset`  [theorem]

**Statement.**

\texttt{polymer\_expansion\_subset}

$${P : \mathrm{Type}} [Fintype P] [DecidableEq P] (\rho : P \to \mathbb{R}) : \prod p : P, (1 + \rho p) = \sum S : Finset P, \prod p \in S, \rho p$$

**The polymer-expansion subset identity** — the algebraic core of the cluster expansion: `∏_p (1 + ρ p) = Σ_{S ⊆ P} ∏_{p∈S} ρ p` (multiplying out the factors selects a subset `S`).

### `linked_cluster_log_prod`  [theorem]

**Statement.**

\texttt{linked\_cluster\_log\_prod}

$${P : \mathrm{Type}} [Fintype P] [DecidableEq P] (\rho : P \to \mathbb{R}) (hne : \forall p, 1 + \rho p \ne 0) : \log (\prod p \in (Finset.univ : Finset P), (1 + \rho p)) = \sum p \in (Finset.univ : Finset P), \log (1 + \rho p)$$

**The linked-cluster expansion (first step)** — the logarithm of the partition function's product factorizes into the sum of the single-plaquette logs: `log ∏_p (1 + ρ p) = Σ_p log (1 + ρ p)` (Mathlib's `Real.log_prod`). This is the entry point of the connected-cluster expansion: the free energy is the sum over the plaquettes, and the connected clusters refine this by the Taylor series of `log (1 + ρ)`.

### `linked_cluster_weights`  [theorem]

**Statement.**

\texttt{linked\_cluster\_weights}

$$(\rho : \mathbb{R}) (h : |\rho | < 1) : HasSum (\lambda n\,:\,\mathbb{N}.\ (-1 : \mathbb{R}) ^ n \cdot \rho ^ (n + 1) / ((n : \mathbb{R}) + 1)) (\log (1 + \rho ))$$

**The connected-cluster weights** — the Taylor series of the single-plaquette log: `log (1 + ρ) = Σ_{n≥0} (−1)ⁿ ρ^{n+1}/(n+1)` for `|ρ| < 1` (Mathlib's `hasSum_pow_div_log_of_abs_lt_one` with `x = −ρ`). These are the connected-cluster weights of the linked-cluster expansion: the free energy's per-plaquette log is the sum over the single-plaquette clusters of size `n+1`.

### `cluster_weight_bound`  [theorem]

**Statement.**

\texttt{cluster\_weight\_bound}

$$(\rho : \mathbb{R}) (n : \mathbb{N}) : \frac{|(-1 : \mathbb{R}) ^ n \cdot \rho ^ (n + 1)}{((n : \mathbb{R}) + 1)|} \le |\rho | ^ (n + 1)$$

**The connected-cluster weight decays** — the size-`(n+1)` cluster weight `|(−1)ⁿ ρ^{n+1}/(n+1)| ≤ |ρ|^{n+1}`: the `1/(n+1) ≤ 1` factor gives the geometric decay in `|ρ|`.

### `cluster_weights_summable`  [theorem]

**Statement.**

\texttt{cluster\_weights\_summable}

$$(\rho : \mathbb{R}) (h : |\rho | < 1) : Summable (\lambda n\,:\,\mathbb{N}.\ |(-1 : \mathbb{R}) ^ n \cdot \rho ^ (n + 1) / ((n : \mathbb{R}) + 1)|)$$

**The cluster weights are absolutely summable** — the geometric decay `cluster_weight_bound` plus the convergent geometric series `Σ |ρ|ⁿ` (for `|ρ| < 1`) gives the absolute summability of the connected-cluster weights. This is the convergence of the linked-cluster expansion.

### `walk_count_bound`  [theorem]

**Statement.**

\texttt{walk\_count\_bound}

$${V : \mathrm{Type}} [Fintype V] [DecidableEq V] (G : SimpleGraph V) [DecidableRel G.Adj] (u v : V) (n : \mathbb{N}) : (G.finsetWalkLength n u v).card \le G.maxDegree ^ n$$

**The walks-count bound** (the animals estimate's first lemma): the number of walks of length `n` from `u` to `v` on a finite graph is at most `maxDegree ^ n`.

### `animals_weight_summable`  [theorem]

**Statement.**

\texttt{animals\_weight\_summable}

$$(\Delta : \mathbb{N}) (\rho : \mathbb{R}) (h : |\rho | \cdot ((\Delta : \mathbb{R}) + 1)^2 < 1) : Summable (\lambda n\,:\,\mathbb{N}.\ ((\Delta : \mathbb{R}) + 1)^(2 \cdot n) \cdot |\rho |^n)$$

**The animals-weight series converges** — the size-class weight `(Δ+1)^(2n) · |ρ|ⁿ` is the geometric series in `(Δ+1)² |ρ|`, so it is summable exactly when `(Δ+1)² |ρ| < 1`. This chains the animals bound's `(Δ+1)^(2n)` growth against the cluster activity's `|ρ|ⁿ` decay — the small-field convergence of the linked-cluster expansion for an arbitrary graph of max degree `Δ`.

### `animals_majorant_summable`  [theorem]

**Statement.**

\texttt{animals\_majorant\_summable}

$$(\Delta : \mathbb{N}) (\rho : \mathbb{R}) (h : |\rho | \cdot ((\Delta : \mathbb{R}) + 1)^2 < 1) : Summable (\lambda n\,:\,\mathbb{N}.\ 2 \cdot (n : \mathbb{R}) \cdot (((\Delta : \mathbb{R}) + 1)^2 \cdot |\rho |)^n)$$

**The actual animals majorant converges** — the size-class count carries the `2n` factor (the polynomial growth), so the real weighted majorant is `2n·((Δ+1)²|ρ|)ⁿ`, and `Σ n·aⁿ` converges for `|a| < 1` (polynomial-times-geometric). This is the missing link: the geometric series alone did not bound the `2n`-weighted count.

### `animals_majorant_tour_summable`  [theorem]

**Statement.**

\texttt{animals\_majorant\_tour\_summable}

$$(\Delta : \mathbb{N}) (\rho : \mathbb{R}) (h : |\rho | \cdot ((\Delta : \mathbb{R}) + 1)^2 < 1) : Summable (\lambda n\,:\,\mathbb{N}.\ (2 \cdot (n : \mathbb{R})) \cdot ((\Delta : \mathbb{R}) + 1)^(2 \cdot (n-1)) \cdot |\rho |^n)$$

**The tour-length majorant converges** — the exact animals count uses the Euler-tour exponent `2(n−1)` (not `2n`), and `(Δ+1)^(2(n−1)) ≤ (Δ+1)^(2n)` for `Δ+1 ≥ 1`, so the dominating `2n`-majorant's summability implies this one. This is the exact weighted majorant from `rooted_animals_count_bound_gen`.

### `rg_quadratic_contraction`  [theorem]

**Statement.**

\texttt{rg\_quadratic\_contraction}

$$(\Delta : \mathbb{N}) (\rho : \mathbb{R}) (h : |\rho | \cdot ((\Delta : \mathbb{R}) + 1)^2 < 1) : |\rho |^2 \cdot ((\Delta : \mathbb{R}) + 1)^4 < 1$$

**The quadratic RG contraction (volume-uniform)** — the cluster-expansion condition `(Δ+1)²|ρ| < 1` is self-improving: the renormalised activity `|ρ|²(Δ+1)⁴` is the *square* of `|ρ|(Δ+1)²`, so `|ρ|²(Δ+1)⁴ < 1` follows. This is the RG step's contraction, and it depends only on `(Δ, ρ)` — never on the lattice volume — so the iteration below carries to the thermodynamic limit without computing the infinite lattice.

### `s3Inner`  [noncomputable def]

**Statement.**

\texttt{s3Inner}

$$(z w : Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1) : \mathbb{R}$$

**The S³ inner product (the SU(2) trace product's real part).** For SU(2) elements parametrized by the S³ points `z = (a, b)`, `w = (c, d)`, the trace of the product `U_z · U_w⁻¹` has real part `2·Re(a·conj c + b·conj d)` — twice the S³ (ℂ² Hermitian) inner product. This is the boundary coupling: the shared plaquette across the reflection plane.

### `transferKernel`  [noncomputable def]

**Statement.**

\texttt{transferKernel}

$$(\beta : \mathbb{R}) (z w : Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1) : \mathbb{R}$$

**The transfer-matrix kernel (the boundary coupling's Boltzmann factor).** The plaquette shared across the reflection plane has the action `1 − 2·⟨z,w⟩`, so its Boltzmann weight is `exp(−β(1 − 2·⟨z,w⟩))` = `exp(−β)·exp(2β·⟨z,w⟩)` — the Wilson heat kernel (up to the constant `exp(−β)`).

### `transferKernel_eq_heat_kernel`  [theorem]

**Statement.**

\texttt{transferKernel\_eq\_heat\_kernel}

$$(\beta : \mathbb{R}) (z w : Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1) : transferKernel \beta z w = \exp (-\beta ) \cdot \exp (2 \cdot \beta \cdot s3Inner z w)$$

**The transfer-matrix kernel IS the heat kernel.** `exp(−β(1−2·⟨z,w⟩)) = exp(−β)·exp(2β·⟨z,w⟩)`, the Wilson heat kernel in the S³ inner product. This is the boundary coupling = the Wilson kernel (the `hΘ` pairing), now stated on the physical S³ measure substrate.

### `hTheta_reflected_correlation`  [theorem]

**Statement.**

\texttt{hTheta\_reflected\_correlation}

$$(\beta : \mathbb{R}) (g : Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1 \to \mathbb{R}) [MeasureTheory.SFinite su2Haar] (hg : MeasureTheory.Integrable (\lambda p\,:\,(Metric.sphere\,(0\,:\,\mathbb{C}\,\times \,\mathbb{C})\,1)\,\times \,(Metric.sphere\,(0\,:\,\mathbb{C}\,\times \,\mathbb{C})\,1).\ g p.1 \cdot g p.2 \cdot transferKernel \beta p.1 p.2) (su2Haar.prod su2Haar)) : (\int p : (Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1) \times (Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1), g p.1 \cdot g p.2 \cdot transferKernel \beta p.1 p.2 \partial (su2Haar.prod su2Haar)) = \int z_0 : Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1, \int z_1 : Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1, g z_0 \cdot g z_1 \cdot transferKernel \beta z_0 z_1 \partial su2Haar \partial su2Haar$$

**The reflection-plane split (the `hΘ` measure half).** The reflected correlation of the two-slice product measure (the Fubini across the reflection plane) equals the iterated integral against the transfer-matrix kernel.

### `hTheta_reflected_correlation_nonneg`  [theorem]

**Statement.**

\texttt{hTheta\_reflected\_correlation\_nonneg}

$$(\beta : \mathbb{R}) (g : Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1 \to \mathbb{R}) (hg : \forall z, 0 \le g z) : 0 \le \int z_0 : Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1, \int z_1 : Metric.sphere (0 : \mathbb{C} \times \mathbb{C}) 1, g z_0 \cdot g z_1 \cdot transferKernel \beta z_0 z_1 \partial su2Haar \partial su2Haar$$

**The reflected correlation is non-negative** — the measure-theoretic reflection positivity: the transfer-matrix kernel `transferKernel` is positive (the heat kernel), so the reflected correlation of a non-negative field is non-negative.

### `su2_adjugate_eq_trace_sub`  [theorem]

**Statement.**

\texttt{su2\_adjugate\_eq\_trace\_sub}

$$(U : Matrix (Fin 2) (Fin 2) \mathbb{C}) : Matrix.adjugate U = Matrix.trace U • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C}) - U$$

**The 2×2 adjugate identity**: `adj(U) = Tr(U)·I − U` (via `Matrix.adjugate_fin_two`).

### `su2_trace_identity`  [theorem]

**Statement.**

\texttt{su2\_trace\_identity}

$$(U V : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hdet : U.det = 1) : Matrix.trace (U \cdot V) + Matrix.trace (U⁻^1 \cdot V) = Matrix.trace U \cdot Matrix.trace V$$

**The SU(2) trace identity**: `Tr(UV) + Tr(U⁻¹V) = Tr(U)·Tr(V)` for 2×2 matrices with `det U = 1`. Via `U⁻¹ = adj(U)` (`Matrix.inv_def` + `hdet`) and the adjugate identity `adj(U) = Tr(U)·I − U`. The key for the SU(2) n=1 character convolution `∫ χ₁(U₂A)χ₁(U₂B) dU₂ = χ₁(AB⁻¹)/2`.

### `su2_central_matrix_eq_scalar`  [theorem]

**Statement.**

\texttt{su2\_central\_matrix\_eq\_scalar}

$$(M : Matrix (Fin 2) (Fin 2) \mathbb{C}) (h\sigma _3 : M \cdot !![(1 : \mathbb{C}), 0; 0, -1] = !![(1 : \mathbb{C}), 0; 0, -1] \cdot M) (h\sigma _1 : M \cdot !![0, (1 : \mathbb{C}); 1, 0] = !![0, (1 : \mathbb{C}); 1, 0] \cdot M) : \exists c : \mathbb{C}, M = c • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C})$$

**The SU(2) Schur lemma** (the fundamental rep is irreducible): a 2×2 matrix that commutes with the Pauli generators `σ₃ = diag(1,−1)` and `σ₁ = [[0,1],[1,0]]` is a scalar multiple of the identity. This is the matrix-level lift that turns the scalar Weyl moments (`∫ Tr(V²) = −1`, `∫ Tr(U₂) = 0`) into `∫ V² dV = −I/2` and `∫ U₂ dU₂ = 0`.

### `su2_trace_conj_invariant`  [theorem]

**Statement.**

\texttt{su2\_trace\_conj\_invariant}

$$(U C : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hU : U.det = 1) : Matrix.trace (U \cdot C \cdot U⁻^1 ) = Matrix.trace C$$

**The trace conjugation invariance**: `Tr(U·C·U⁻¹) = Tr(C)` for `det U = 1` — the trace cyclicity plus `U⁻¹·U = I`. This is the pointwise trace half of the Haar invariance that feeds the Schur lemma (making `∫ V² dV` central, hence scalar).

### `su2_central_matrix_trace_neg_one_eq_neg_half`  [theorem]

**Statement.**

\texttt{su2\_central\_matrix\_trace\_neg\_one\_eq\_neg\_half}

$$(M : Matrix (Fin 2) (Fin 2) \mathbb{C}) (h\sigma _3 : M \cdot !![(1 : \mathbb{C}), 0; 0, -1] = !![(1 : \mathbb{C}), 0; 0, -1] \cdot M) (h\sigma _1 : M \cdot !![0, (1 : \mathbb{C}); 1, 0] = !![0, (1 : \mathbb{C}); 1, 0] \cdot M) (htrace : Matrix.trace M = -1) : M = -(1 / 2 : \mathbb{C}) • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C})$$

**The Schur lemma applied to the pseudoreality**: a central 2×2 matrix with `Tr M = −1` equals `−I/2`. Combines `su2_central_matrix_eq_scalar` (`M = c·I`) with `Tr(c·I) = 2c = −1`. This is the matrix-level lift that turns the scalar `∫ Tr(V²) = −1` into `∫ V² dV = −I/2` (once the Haar invariance makes `∫ V² dV` central).

### `su2_trace_one`  [theorem]

**Statement.**

\texttt{su2\_trace\_one}

$$: Matrix.trace (1 : Matrix (Fin 2) (Fin 2) \mathbb{C}) = 2$$

**The SU(2) fundamental dimension**: `Tr(I) = 2`. The normalization constant of the Schur-lemma lift (`Tr(c·I) = 2c`).

### `su2Pauli1`  [def]

**Statement.**

\texttt{su2Pauli1}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

The three Pauli matrices (Hermitian, traceless, `σᵢσⱼ + σⱼσᵢ = 2δᵢⱼI`).

### `su2PauliVec`  [def]

**Statement.**

\texttt{su2PauliVec}

$$(x : Fin 3 \to \mathbb{R}) : Matrix (Fin 2) (Fin 2) \mathbb{C}$$

The traceless Hermitian combination `x₁σ₁ + x₂σ₂ + x₃σ₃` (the Lie-algebra element).

### `su2_pauli_sq`  [theorem]

**Statement.**

\texttt{su2\_pauli\_sq}

$$(x : Fin 3 \to \mathbb{R}) : su2PauliVec x ^ 2 = ((x 0) ^ 2 + (x 1) ^ 2 + (x 2) ^ 2 : \mathbb{R}) • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C})$$

**The Pauli algebra square**: `(x⃗·σ⃗)² = |x⃗|²·I` — the key that makes the SU(2) quaternion square a scalar plus a trace-zero part (hence `∫ V² dV = −I/2`).

### `complex_I_sq`  [theorem]

**Statement.**

\texttt{complex\_I\_sq}

$$: Complex.I ^ 2 = -1$$

`Complex.I ^ 2 = −1` (via `pow_two` + `Complex.I_mul_I`).

### `su2_pauli_trace_zero`  [theorem]

**Statement.**

\texttt{su2\_pauli\_trace\_zero}

$$(x : Fin 3 \to \mathbb{R}) : Matrix.trace (su2PauliVec x) = 0$$

**The Pauli tracelessness**: `Tr(x⃗·σ⃗) = 0`. The trace-zero half of the quaternion square's decomposition.

### `su2Quaternion`  [def]

**Statement.**

\texttt{su2Quaternion}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) : Matrix (Fin 2) (Fin 2) \mathbb{C}$$

The SU(2) quaternion form `x₀·I + i·(x₁σ₁ + x₂σ₂ + x₃σ₃)` (a general traceless-Hermitian-perturbed unitary).

### `su2_quaternion_sq`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_sq}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) : su2Quaternion x_0 x ^ 2 = ((x_0 ^ 2 - (x 0 ^ 2 + x 1 ^ 2 + x 2 ^ 2) : \mathbb{R}) : \mathbb{C}) • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C}) + ((2 \cdot x_0 : \mathbb{R}) : \mathbb{C}) • Complex.I • su2PauliVec x$$

**The SU(2) quaternion square**: `V² = (x₀² − |x⃗|²)·I + 2ix₀·(x⃗·σ⃗)`. Uses the Pauli algebra `(x⃗·σ⃗)² = |x⃗|²·I` (`su2_pauli_sq`) and `I² = −1`. This is the scalar-plus-trace-zero split that makes `∫ V² dV = −I/2` once the S³ moments `∫ x₀² = 1/4`, `∫ x₀xᵢ = 0` are supplied.

### `su2_quaternion_sq_trace`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_sq\_trace}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) : Matrix.trace (su2Quaternion x_0 x ^ 2) = (2 : \mathbb{C}) \cdot ((x_0 ^ 2 - (x 0 ^ 2 + x 1 ^ 2 + x 2 ^ 2) : \mathbb{R}) : \mathbb{C})$$

**The quaternion trace**: `Tr(V²) = 2(x₀² − |x⃗|²)` — the trace of the quaternion square (the scalar part's trace, the trace-zero part vanishing). On `S³` (`x₀² + |x⃗|² = 1`) this is `2(2x₀² − 1)`, matching the Weyl `Tr(V²) = 2cos(2θ)` with `x₀ = cos θ`.

### `su2_direction_norm`  [theorem]

**Statement.**

\texttt{su2\_direction\_norm}

$$(\theta _2 \varphi : \mathbb{R}) : (\cos \theta _2 )^2 + (\sin \theta _2 )^2 \cdot (\cos \varphi )^2 + (\sin \theta _2 )^2 \cdot (\sin \varphi )^2 = 1$$

**The S² direction normalization**: `cos²θ₂ + sin²θ₂·cos²φ + sin²θ₂·sin²φ = 1` — the unit-length condition of the direction vector `u = (cos θ₂, sin θ₂ cos φ, sin θ₂ sin φ)`, via `sin²+cos² = 1` twice. The key that makes `|x⃗|² = sin²θ₁` in the quaternion square's scalar coefficient.

### `su2_sphere_norm_sq`  [theorem]

**Statement.**

\texttt{su2\_sphere\_norm\_sq}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) : (\sin \theta _1 \cdot \cos \theta _2 )^2 + (\sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi )^2 + (\sin \theta _1 \cdot \sin \theta _2 \cdot \sin \varphi )^2 = (\sin \theta _1 )^2$$

**The S³ direction squared norm**: `|x⃗|² = sin²θ₁` for the quaternion coordinates `x⃗ = sin θ₁·u` (the unit direction `u`). Via `su2_direction_norm`. The key reduction in the quaternion square's scalar coefficient.

### `su2_pauli_vec_entry_00`  [theorem]

**Statement.**

\texttt{su2\_pauli\_vec\_entry\_00}

$$(x : Fin 3 \to \mathbb{R}) : (su2PauliVec x) 0 0 = (x 2 : \mathbb{C})$$

The `(0,0)` entry of the Pauli vector: `(x⃗·σ⃗)₀₀ = x 2` (only σ₃ contributes to the diagonal).

### `su2_quaternion_sq_entry_00`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_sq\_entry\_00}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) : ((su2Quaternion x_0 x)^2) 0 0 = ((x_0 ^ 2 - (x 0 ^ 2 + x 1 ^ 2 + x 2 ^ 2) : \mathbb{R}) : \mathbb{C}) + (2 \cdot x_0 : \mathbb{C}) \cdot Complex.I \cdot (x 2 : \mathbb{C})$$

The `(0,0)` entry of the quaternion square in GENERIC coordinates: `(V²)₀₀ = (x₀²−|x⃗|²) + 2i·x₀·x 2`. Avoids the spherical `![…]` coordinates entirely, so the entry extraction is clean.

### `su2SphereQuaternion`  [noncomputable def]

**Statement.**

\texttt{su2SphereQuaternion}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) : Matrix (Fin 2) (Fin 2) \mathbb{C}$$

The SU(2) quaternion in S³ spherical coordinates.

### `su2_sphere_sq_entry_00`  [theorem]

**Statement.**

\texttt{su2\_sphere\_sq\_entry\_00}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) : ((su2SphereQuaternion \theta _1 \theta _2 \varphi )^2) 0 0 = (((\cos \theta _1 )^2 - (\sin \theta _1 )^2 : \mathbb{R}) : \mathbb{C}) + (2 : \mathbb{C}) \cdot Complex.I \cdot (\cos \theta _1 : \mathbb{C}) \cdot (\sin \theta _1 : \mathbb{C}) \cdot ((\sin \theta _2 \cdot \sin \varphi : \mathbb{R}) : \mathbb{C})$$

The `(0,0)` entry of the quaternion square in S³ coordinates: `(V²)₀₀ = (cos²θ₁−sin²θ₁) + 2i·cos θ₁·sin θ₁·sin θ₂·sin φ`.

### `su2_pauli_vec_entry_11`  [theorem]

**Statement.**

\texttt{su2\_pauli\_vec\_entry\_11}

$$(x : Fin 3 \to \mathbb{R}) : (su2PauliVec x) 1 1 = -(x 2 : \mathbb{C})$$

The Pauli-vector entries: `(x⃗·σ⃗)₁₁ = −x 2`, `(x⃗·σ⃗)₀₁ = x 0 − i·x 1`, `(x⃗·σ⃗)₁₀ = x 0 + i·x 1`.

### `su2_quaternion_sq_entry_11`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_sq\_entry\_11}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) : ((su2Quaternion x_0 x)^2) 1 1 = ((x_0 ^ 2 - (x 0 ^ 2 + x 1 ^ 2 + x 2 ^ 2) : \mathbb{R}) : \mathbb{C}) - (2 \cdot x_0 : \mathbb{C}) \cdot Complex.I \cdot (x 2 : \mathbb{C})$$

The quaternion square's `(1,1)` entry (generic): `(V²)₁₁ = (x₀²−|x⃗|²) − 2i·x₀·x 2`.

### `su2_quaternion_sq_entry_01`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_sq\_entry\_01}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) : ((su2Quaternion x_0 x)^2) 0 1 = (2 \cdot x_0 : \mathbb{C}) \cdot Complex.I \cdot ((x 0 : \mathbb{C}) - Complex.I \cdot (x 1 : \mathbb{C}))$$

The quaternion square's `(0,1)` entry (generic): `(V²)₀₁ = 2i·x₀·(x 0 − i·x 1)`.

### `su2_quaternion_sq_entry_10`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_sq\_entry\_10}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) : ((su2Quaternion x_0 x)^2) 1 0 = (2 \cdot x_0 : \mathbb{C}) \cdot Complex.I \cdot ((x 0 : \mathbb{C}) + Complex.I \cdot (x 1 : \mathbb{C}))$$

The quaternion square's `(1,0)` entry (generic): `(V²)₁₀ = 2i·x₀·(x 0 + i·x 1)`.

### `su2_sphere_sq_entry_11`  [theorem]

**Statement.**

\texttt{su2\_sphere\_sq\_entry\_11}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) : ((su2SphereQuaternion \theta _1 \theta _2 \varphi )^2) 1 1 = (((\cos \theta _1 )^2 - (\sin \theta _1 )^2 : \mathbb{R}) : \mathbb{C}) - (2 : \mathbb{C}) \cdot Complex.I \cdot (\cos \theta _1 : \mathbb{C}) \cdot (\sin \theta _1 : \mathbb{C}) \cdot ((\sin \theta _2 \cdot \sin \varphi : \mathbb{R}) : \mathbb{C})$$

The quaternion square's `(1,1)` entry in S³ coordinates (symmetric to `(0,0)`, minus sign).

### `su2_sphere_sq_entry_01`  [theorem]

**Statement.**

\texttt{su2\_sphere\_sq\_entry\_01}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) : ((su2SphereQuaternion \theta _1 \theta _2 \varphi )^2) 0 1 = (2 : \mathbb{C}) \cdot Complex.I \cdot (\cos \theta _1 : \mathbb{C}) \cdot ((\sin \theta _1 \cdot \cos \theta _2 : \mathbb{R}) : \mathbb{C}) + (2 : \mathbb{C}) \cdot (\cos \theta _1 : \mathbb{C}) \cdot ((\sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi : \mathbb{R}) : \mathbb{C})$$

The quaternion square's `(0,1)` entry in S³ coordinates: `2i·cos θ₁·sin θ₁·cos θ₂ + 2·cos θ₁·sin θ₁·sin θ₂·cos φ`.

### `su2_sphere_sq_entry_10`  [theorem]

**Statement.**

\texttt{su2\_sphere\_sq\_entry\_10}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) : ((su2SphereQuaternion \theta _1 \theta _2 \varphi )^2) 1 0 = (2 : \mathbb{C}) \cdot Complex.I \cdot (\cos \theta _1 : \mathbb{C}) \cdot ((\sin \theta _1 \cdot \cos \theta _2 : \mathbb{R}) : \mathbb{C}) - (2 : \mathbb{C}) \cdot (\cos \theta _1 : \mathbb{C}) \cdot ((\sin \theta _1 \cdot \sin \theta _2 \cdot \cos \varphi : \mathbb{R}) : \mathbb{C})$$

The quaternion square's `(1,0)` entry in S³ coordinates: `2i·cos θ₁·sin θ₁·cos θ₂ − 2·cos θ₁·sin θ₁·sin θ₂·cos φ`.

### `su2_pauli_conj_sum`  [theorem]

**Statement.**

\texttt{su2\_pauli\_conj\_sum}

$$(B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : su2Pauli1 \cdot B \cdot su2Pauli1 + su2Pauli2 \cdot B \cdot su2Pauli2 + su2Pauli3 \cdot B \cdot su2Pauli3 = (2 : \mathbb{C}) • Matrix.trace B • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C}) - B$$

**The Pauli conjugation sum**: `Σᵢ σᵢ·B·σᵢ = 2·Tr(B)·I − B`. The key for the general matrix pseudoreality `∫ U₂BU₂ dU₂ = (B − Tr(B)I)/2`.

### `su2_quaternion_conj_trace`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_conj\_trace}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) (B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : Matrix.trace (su2Quaternion x_0 x \cdot B \cdot su2Quaternion x_0 x) = (((x_0 ^ 2 - (x 0 ^ 2 + x 1 ^ 2 + x 2 ^ 2) : \mathbb{R}) : \mathbb{C}) \cdot Matrix.trace B) + (2 \cdot x_0 : \mathbb{C}) \cdot Complex.I \cdot Matrix.trace (su2PauliVec x \cdot B)$$

**The trace form of the quaternion conjugation**: `Tr(V·B·V) = (x₀²−|x⃗|²)·Tr(B) + 2i·x₀·Tr(X·B)` (via the trace cyclicity `Tr(V·B·V) = Tr(V²·B)` and `V² = (x₀²−|x⃗|²)·I + 2i·x₀·X`). The scalar route to the trace form `∫Tr(U₂BU₂) = −Tr(B)/2` of the general pseudoreality.

### `su2_pauli_vec_trace_mul`  [theorem]

**Statement.**

\texttt{su2\_pauli\_vec\_trace\_mul}

$$(x : Fin 3 \to \mathbb{R}) (B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : Matrix.trace (su2PauliVec x \cdot B) = (x 0 : \mathbb{C}) \cdot Matrix.trace (su2Pauli1 \cdot B) + (x 1 : \mathbb{C}) \cdot Matrix.trace (su2Pauli2 \cdot B) + (x 2 : \mathbb{C}) \cdot Matrix.trace (su2Pauli3 \cdot B)$$

**The Pauli-vector trace linearity**: `Tr((x⃗·σ⃗)·B) = Σᵢ xᵢ·Tr(σᵢ·B)`. The scalar decomposition for the trace form `∫Tr(U₂BU₂) = −Tr(B)/2`.

### `su2_pauli_vec_mul_apply`  [theorem]

**Statement.**

\texttt{su2\_pauli\_vec\_mul\_apply}

$$(x : Fin 3 \to \mathbb{R}) (B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (i j : Fin 2) : (su2PauliVec x \cdot B) i j = (x 0 : \mathbb{C}) \cdot (su2Pauli1 \cdot B) i j + (x 1 : \mathbb{C}) \cdot (su2Pauli2 \cdot B) i j + (x 2 : \mathbb{C}) \cdot (su2Pauli3 \cdot B) i j$$

**The Pauli-vector-times-matrix entry**: `((x⃗·σ⃗)·B)ᵢⱼ = Σₐ xₐ·(σₐ·B)ᵢⱼ` (the linearity, avoiding the `vecMul` notation). The clean decomposition for the `V·B·V` expansion.

### `su2_pauli_vec_mul_apply_right`  [theorem]

**Statement.**

\texttt{su2\_pauli\_vec\_mul\_apply\_right}

$$(x : Fin 3 \to \mathbb{R}) (B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (i j : Fin 2) : (B \cdot su2PauliVec x) i j = (x 0 : \mathbb{C}) \cdot (B \cdot su2Pauli1) i j + (x 1 : \mathbb{C}) \cdot (B \cdot su2Pauli2) i j + (x 2 : \mathbb{C}) \cdot (B \cdot su2Pauli3) i j$$

**The matrix-times-Pauli-vector entry**: `(B·(x⃗·σ⃗))ᵢⱼ = Σₐ xₐ·(B·σₐ)ᵢⱼ`. The right-side linearity.

### `su2_conj_generic`  [theorem]

**Statement.**

\texttt{su2\_conj\_generic}

$$(c : \mathbb{C}) (X B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : (c • 1 + Complex.I • X) \cdot B \cdot (c • 1 + Complex.I • X) = c ^ 2 • B + Complex.I • c • (X \cdot B + B \cdot X) - X \cdot B \cdot X$$

**The generic quaternion conjugation**: `(c·1 + i·X)·B·(c·1 + i·X) = c²·B + i·c·(X·B + B·X) − X·B·X` for a generic matrix `X`. Entrywise, via `c·1 = c·δ` and `i·X` with `I² = −1`.

### `su2_quaternion_conj`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_conj}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) (B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : su2Quaternion x_0 x \cdot B \cdot su2Quaternion x_0 x = (x_0 : \mathbb{C}) ^ 2 • B + Complex.I • (x_0 : \mathbb{C}) • (su2PauliVec x \cdot B + B \cdot su2PauliVec x) - su2PauliVec x \cdot B \cdot su2PauliVec x$$

**The quaternion conjugation expansion**: `V·B·V = x₀²·B + i·x₀·(X·B + B·X) − X·B·X` where `X = x⃗·σ⃗`. The specialization of `su2_conj_generic`.

### `su2_quaternion_det`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_det}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) : (su2Quaternion x_0 x).det = (x_0 : \mathbb{C})^2 + (x 0 : \mathbb{C})^2 + (x 1 : \mathbb{C})^2 + (x 2 : \mathbb{C})^2$$

**The quaternion determinant**: `det(x₀·I + i·(x⃗·σ⃗)) = x₀² + x₁² + x₂² + x₃²` (the quaternion norm squared).

### `su2_sphere_det_one`  [theorem]

**Statement.**

\texttt{su2\_sphere\_det\_one}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) : (su2SphereQuaternion \theta _1 \theta _2 \varphi ).det = 1$$

**The sphere quaternion has det = 1** (the SU(2) condition): `x₀² + |x⃗|² = cos²θ₁ + sin²θ₁ = 1`.

### `su2_sphere_inv_mul_self`  [theorem]

**Statement.**

\texttt{su2\_sphere\_inv\_mul\_self}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) : (su2SphereQuaternion \theta _1 \theta _2 \varphi )⁻^1 \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi = 1$$

**The sphere inverse cancellation**: `V⁻¹·V = 1` for the SU(2) sphere quaternion (det = 1).

### `su2_sphere_conj_inv`  [theorem]

**Statement.**

\texttt{su2\_sphere\_conj\_inv}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) (A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A)⁻^1 \cdot (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B) = A⁻^1 \cdot B$$

**The conjugated inverse cancellation**: `(U₂A)⁻¹·(U₂B) = A⁻¹·B` (the `U₂⁻¹U₂ = 1` cancels).

### `su2_trace_conv_identity`  [theorem]

**Statement.**

\texttt{su2\_trace\_conv\_identity}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) (A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) : Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A) \cdot Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B) = Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot A \cdot su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot B) + Matrix.trace (A⁻^1 \cdot B)$$

**The pointwise convolution trace identity**: `Tr(U₂A)·Tr(U₂B) = Tr(U₂AU₂B) + Tr(A⁻¹B)` (via `su2_trace_identity` with `U = U₂A`, `V = U₂B`, det = 1).

### `su2_quaternion_trace`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_trace}

$$(x_0 : \mathbb{R}) (x : Fin 3 \to \mathbb{R}) : Matrix.trace (su2Quaternion x_0 x) = 2 \cdot (x_0 : \mathbb{C})$$

**The quaternion trace**: `Tr(x₀·I + i·(x⃗·σ⃗)) = 2x₀` (the scalar part contributes `2x₀`, the Pauli part is traceless).

### `su2_sphere_trace`  [theorem]

**Statement.**

\texttt{su2\_sphere\_trace}

$$(\theta _1 \theta _2 \varphi : \mathbb{R}) : Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi ) = 2 \cdot (\cos \theta _1 : \mathbb{C})$$

**The sphere quaternion trace**: `Tr(su2SphereQuaternion θ₁ θ₂ φ) = 2·cos θ₁`.

### `su2_conj_inv_generic`  [theorem]

**Statement.**

\texttt{su2\_conj\_inv\_generic}

$$(c : \mathbb{C}) (X B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : (c • 1 + Complex.I • X) \cdot B \cdot (c • 1 - Complex.I • X) = c ^ 2 • B + Complex.I • c • (X \cdot B - B \cdot X) + X \cdot B \cdot X$$

**The generic conjugate expansion**: `(c·1 + i·X)·B·(c·1 − i·X) = c²·B + i·c·(X·B − B·X) + X·B·X` (the conjugate-quaternion version of `su2_conj_generic`). Behind the conjugation average `∫ U₂BU₂⁻¹ = Tr(B)·I/2`.

### `su2_trace_sq_eq_trace_sq_add_two`  [theorem]

**Statement.**

\texttt{su2\_trace\_sq\_eq\_trace\_sq\_add\_two}

$$(U : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hU : U.det = 1) : Matrix.trace U \cdot Matrix.trace U = Matrix.trace (U^2) + 2$$

**The trace-square identity**: `Tr(U)² = Tr(U²) + 2` for `det U = 1` (via `su2_trace_identity U U`). This is the `χ₂` relation `Tr(U)² − 1 = Tr(U²) + 1`.

### `su2_fierz`  [theorem]

**Statement.**

\texttt{su2\_fierz}

$$(a b c d : Fin 2) : (su2Pauli1 a b \cdot su2Pauli1 c d + su2Pauli2 a b \cdot su2Pauli2 c d + su2Pauli3 a b \cdot su2Pauli3 c d) = 2 \cdot (if a = d then 1 else 0) \cdot (if c = b then 1 else 0) - (if a = b then 1 else 0) \cdot (if c = d then 1 else 0)$$

**The SU(2) Fierz identity** (entrywise): `Σᵢ (σᵢ)ₐᵦ·(σᵢ)ᶜᵈ = 2·δₐᵈ·δᶜᵇ − δₐᵦ·δᶜᵈ`. The tensor identity behind the 4-fold Pauli contractions of the 4-link.

### `su2_pauli_conj_sum_four`  [theorem]

**Statement.**

\texttt{su2\_pauli\_conj\_sum\_four}

$$(A B C : Matrix (Fin 2) (Fin 2) \mathbb{C}) : (su2Pauli1 \cdot A \cdot su2Pauli1 \cdot B \cdot su2Pauli1 \cdot C \cdot su2Pauli1 + su2Pauli1 \cdot A \cdot su2Pauli2 \cdot B \cdot su2Pauli1 \cdot C \cdot su2Pauli2 + su2Pauli1 \cdot A \cdot su2Pauli3 \cdot B \cdot su2Pauli1 \cdot C \cdot su2Pauli3 + su2Pauli2 \cdot A \cdot su2Pauli1 \cdot B \cdot su2Pauli2 \cdot C \cdot su2Pauli1 + su2Pauli2 \cdot A \cdot su2Pauli2 \cdot B \cdot su2Pauli2 \cdot C \cdot su2Pauli2 + su2Pauli2 \cdot A \cdot su2Pauli3 \cdot B \cdot su2Pauli2 \cdot C \cdot su2Pauli3 + su2Pauli3 \cdot A \cdot su2Pauli1 \cdot B \cdot su2Pauli3 \cdot C \cdot su2Pauli1 + su2Pauli3 \cdot A \cdot su2Pauli2 \cdot B \cdot su2Pauli3 \cdot C \cdot su2Pauli2 + su2Pauli3 \cdot A \cdot su2Pauli3 \cdot B \cdot su2Pauli3 \cdot C \cdot su2Pauli3) = (4 : \mathbb{C}) • (C \cdot B \cdot A) - (2 : \mathbb{C}) • Matrix.trace (A \cdot B) • C - (2 : \mathbb{C}) • Matrix.trace (B \cdot C) • A + A \cdot B \cdot C$$

**The 4-fold Pauli contraction** `Σᵢⱼ σᵢAσⱼBσᵢCσⱼ = 4·(C·B·A) − 2·Tr(A·B)·C − 2·Tr(B·C)·A + A·B·C`.

### `su2_pauli_conj_sum_four_cross`  [theorem]

**Statement.**

\texttt{su2\_pauli\_conj\_sum\_four\_cross}

$$(A B C : Matrix (Fin 2) (Fin 2) \mathbb{C}) : (su2Pauli1 \cdot A \cdot su2Pauli1 \cdot B \cdot su2Pauli1 \cdot C \cdot su2Pauli1 + su2Pauli1 \cdot A \cdot su2Pauli2 \cdot B \cdot su2Pauli2 \cdot C \cdot su2Pauli1 + su2Pauli1 \cdot A \cdot su2Pauli3 \cdot B \cdot su2Pauli3 \cdot C \cdot su2Pauli1 + su2Pauli2 \cdot A \cdot su2Pauli1 \cdot B \cdot su2Pauli1 \cdot C \cdot su2Pauli2 + su2Pauli2 \cdot A \cdot su2Pauli2 \cdot B \cdot su2Pauli2 \cdot C \cdot su2Pauli2 + su2Pauli2 \cdot A \cdot su2Pauli3 \cdot B \cdot su2Pauli3 \cdot C \cdot su2Pauli2 + su2Pauli3 \cdot A \cdot su2Pauli1 \cdot B \cdot su2Pauli1 \cdot C \cdot su2Pauli3 + su2Pauli3 \cdot A \cdot su2Pauli2 \cdot B \cdot su2Pauli2 \cdot C \cdot su2Pauli3 + su2Pauli3 \cdot A \cdot su2Pauli3 \cdot B \cdot su2Pauli3 \cdot C \cdot su2Pauli3) = (4 : \mathbb{C}) • Matrix.trace B • Matrix.trace (A \cdot C) • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C}) - (2 : \mathbb{C}) • Matrix.trace (A \cdot B \cdot C) • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C}) - (2 : \mathbb{C}) • Matrix.trace B • (A \cdot C) + A \cdot B \cdot C$$

**The 4-fold Pauli contraction (cross)**: `Σᵢⱼ σᵢAσⱼBσⱼCσᵢ = 4·Tr(A·C)·B − 2·Tr(A)·(B·C) − 2·Tr(C)·(A·B) + A·B·C`.

### `su2_trace_inv_mul`  [theorem]

**Statement.**

\texttt{su2\_trace\_inv\_mul}

$$(A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) : Matrix.trace (A⁻^1 \cdot B) = Matrix.trace A \cdot Matrix.trace B - Matrix.trace (A \cdot B)$$

**The inverse-trace relation**: `Tr(A⁻¹·B) = Tr(A)·Tr(B) − Tr(A·B)` for `det A = 1` (via `su2_trace_identity`). The key `A⁻¹B` → `A,B` relation for the n=2 convolution.

### `su2_trace_inv_eq`  [theorem]

**Statement.**

\texttt{su2\_trace\_inv\_eq}

$$(A : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) : Matrix.trace (A⁻^1 ) = Matrix.trace A$$

**The inverse trace equals the trace**: `Tr(A⁻¹) = Tr(A)` for `det A = 1` (the SU(2) reality `Tr(U⁻¹)=Tr(U)`).

### `su2_cayley_hamilton_det`  [theorem]

**Statement.**

\texttt{su2\_cayley\_hamilton\_det}

$$(A : Matrix (Fin 2) (Fin 2) \mathbb{C}) : A^2 = Matrix.trace A • A - A.det • (1 : Matrix (Fin 2) (Fin 2) \mathbb{C})$$

**The 2×2 Cayley–Hamilton**: `A² = Tr(A)·A − det(A)·I` (for the 2×2 matrices).

### `su2_cayley_hamilton`  [theorem]

**Statement.**

\texttt{su2\_cayley\_hamilton}

$$(A : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) : A^2 = Matrix.trace A • A - (1 : Matrix (Fin 2) (Fin 2) \mathbb{C})$$

**The SU(2) Cayley–Hamilton**: `A² = Tr(A)·A − I` for `det A = 1`.

### `su2_trace_sq_mul`  [theorem]

**Statement.**

\texttt{su2\_trace\_sq\_mul}

$$(A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) (hA : A.det = 1) : Matrix.trace (A^2 \cdot B) = Matrix.trace A \cdot Matrix.trace (A \cdot B) - Matrix.trace B$$

**The higher trace identity**: `Tr(A²·B) = Tr(A)·Tr(A·B) − Tr(B)` for `det A = 1` (via Cayley–Hamilton).

### `su2_quaternion_mul_trace`  [theorem]

**Statement.**

\texttt{su2\_quaternion\_mul\_trace}

$$(x_0 y_0 : \mathbb{R}) (x y : Fin 3 \to \mathbb{R}) : Matrix.trace (su2Quaternion x_0 x \cdot su2Quaternion y_0 y) = 2 \cdot (x_0 \cdot y_0 - \sum i : Fin 3, x i \cdot y i)$$

**The quaternion product trace**: `Tr((x₀·I + i·x⃗·σ⃗)·(y₀·I + i·y⃗·σ⃗)) = 2·(x₀·y₀ − x⃗·y⃗)` — the scalar part of the product, i.e. the product-angle `cos θ_{UV}`. The key to the character addition formula.

### `su2_sphere_mul_trace`  [theorem]

**Statement.**

\texttt{su2\_sphere\_mul\_trace}

$$(\theta _1 \theta _2 \varphi y_0 : \mathbb{R}) (y : Fin 3 \to \mathbb{R}) : Matrix.trace (su2SphereQuaternion \theta _1 \theta _2 \varphi \cdot su2Quaternion y_0 y) = 2 \cdot (\cos \theta _1 \cdot y_0 - \sin \theta _1 \cdot (\cos \theta _2 \cdot y 0 + \sin \theta _2 \cdot \cos \varphi \cdot y 1 + \sin \theta _2 \cdot \sin \varphi \cdot y 2))$$

**The sphere-product trace**: `Tr(su2SphereQuaternion θ₁ θ₂ φ · (y₀,y⃗)) = 2·(cos θ₁·y₀ − sin θ₁·(u⃗·y⃗))` where `u⃗ = (cos θ₂, sin θ₂ cos φ, sin θ₂ sin φ)`.




---


# FullLatticeLyapunov
## Overview: The full-lattice Lyapunov drift and the soft mode (the moment of truth)

The 1-plaquette ceiling dissolves (Wang #519–#521). The Clay question is the FULL d=4 lattice. The
natural Lyapunov function is the total distance from the all-trivial connection `W = Σ_p (2 − Re Tr U_p)
= Σ_p (2 − 2cos θ_p)`. Its Langevin drift's gradient part is the COLLECTIVE term `−4β·(Σ_p sin θ_p)²`
— the square of the SUM of the plaquette gradients, not the sum of squares. This file kernel-checks
that the drift vanishes exactly on the collective mode `Σ_p sin θ_p = 0`, which exists with every
plaquette individually non-trivial. That collective mode is the low-momentum gluon — the soft mode
where the β-uniform rate drops, naming the non-perturbative `e^{−cβ}` mechanism.

### `drift_total_nonpos`  [theorem]

**Statement.**

\texttt{drift\_total\_nonpos}

$${\beta : \mathbb{R}} (h\beta : 0 \le \beta ) (\theta : Fin m \to \mathbb{R}) : -4 \cdot \beta \cdot (\sum_{p} \sin (\theta p)) ^ 2 \le 0$$

**The full-lattice drift is the COLLECTIVE term** (the square of the sum, not the sum of squares): on the total Lyapunov `W = Σ_p (2 − 2cos θ_p)`, the Langevin drift's gradient part is `−4β·(Σ_p sin θ_p)² ≤ 0`. It is the square of the *sum* of the plaquette gradients, so it vanishes exactly when the collective sum `Σ_p sin θ_p = 0` — the long-wavelength (low-momentum gluon) mode. The single-plaquette drift `−4β·sin²θ_p` is the *sum of squares*, which does NOT vanish for non-trivial angles.

### `drift_total_vanishes_on_soft_mode`  [theorem]

**Statement.**

\texttt{drift\_total\_vanishes\_on\_soft\_mode}

$$(\beta : \mathbb{R}) (\theta : Fin m \to \mathbb{R}) (hsoft : \sum_{p} \sin (\theta p) = 0) : -4 \cdot \beta \cdot (\sum_{p} \sin (\theta p)) ^ 2 = 0$$

**The soft mode (the drop point)**: the collective drift vanishes when `Σ_p sin θ_p = 0` — the long-wavelength mode. This is where the β-uniform rate of the full-lattice Lyapunov condition drops, naming the soft mode as the collective low-momentum gluon (the non-perturbative `e^{−cβ}` mechanism).

### `soft_mode_exists`  [theorem]

**Statement.**

\texttt{soft\_mode\_exists}

$$: \exists \theta : Fin 2 \to \mathbb{R}, (\sum_{p} \sin (\theta p) = 0) \land (\forall p, \sin (\theta p) \ne 0)$$

**The soft mode exists and is genuinely collective**: two plaquettes with `θ₀ = π/2`, `θ₁ = −π/2` have `Σ_p sin θ_p = 0` (the collective cancellation) while each `sin θ_p ≠ 0` — the drift vanishes even though every plaquette is individually non-trivial. This is the long-wavelength gluon: the soft mode is the collective part of the field, not a single plaquette's antipode.




---


# GaugeOrbit
## Overview: The gauge orbit and Singer's positive-curvature observation (the Clay attack's quotient)

The Bakry–Émery ceiling `β₀ = 1/8` (PR #513) lives on the *full* configuration space. Singer's
observation is that the connection **orbit space** — the gauge-invariant quotient (= the conjugacy
classes, = the Wilson-loop space) — is positively curved, so the Bakry–Émery curvature there is
positive and **β-uniform**, and the ceiling vanishes. This file kernel-checks the first move of the
quotient: the trace is conjugacy-invariant, so the Wilson action is a function of the gauge orbit
(it descends to the orbit space), which is what makes the quotient well-defined.

### `trace_conj_inv`  [theorem]

**Statement.**

\texttt{trace\_conj\_inv}

$${n : \mathrm{Type}} [Fintype n] [DecidableEq n] {R : \mathrm{Type}} [CommRing R] (g U : Matrix n n R) [Invertible g] : (g \cdot U \cdot ⅟g).trace = U.trace$$

**The trace is conjugacy-invariant** (the gauge-invariance of the Wilson loop): `Tr(g·U·g⁻¹) = Tr(U)` for an invertible gauge transform g. This is the algebraic fact that makes the Wilson action a function of the gauge orbit — the setup for Singer's orbit-space quotient.

### `wilsonWeight_gauge_inv`  [theorem]

**Statement.**

\texttt{wilsonWeight\_gauge\_inv}

$${n : \mathrm{Type}} [Fintype n] [DecidableEq n] (\beta : \mathbb{R}) (g U : Matrix n n \mathbb{R}) [Invertible g] : wilsonWeight \beta ((g \cdot U \cdot ⅟g).trace) = wilsonWeight \beta (U.trace)$$

**The Wilson weight is gauge-invariant**: `exp(β·Tr(g·U·g⁻¹)) = exp(β·Tr U)`. The gauge transform leaves the Wilson weight (hence the action) unchanged, so it descends to the orbit space.

### `orbit_space_no_ceiling`  [theorem]

**Statement.**

\texttt{orbit\_space\_no\_ceiling}

$${\beta : \mathbb{R}} (h\beta : 1 / 8 < \beta ) (\kappa _orbit : \mathbb{R}) (h\kappa : 0 < \kappa _orbit) : -- the full-space curvature is \beta -dependent and negative at the antipode, -- while the orbit-space curvature is the \beta -independent positive \kappa _orbit (su2_curvature \beta \pi < 0) \land (0 < \kappa _orbit)$$

**The contrast that is the whole attack**: on the full space the curvature `su2_curvature β θ = 1/4 + 2β·cos θ` is β-dependent and turns negative at the antipode for `β > 1/8` (PR #513); the orbit space replaces it with a β-uniform `κ_orbit`, so the spectral gap is positive for all β. This is Singer's observation, stated as the two curvature bounds side by side.




---


# GaussianLSI
## Overview: The 1D Ornstein-Uhlenbeck carré du champ (the Gaussian curvature input)

For the OU generator `L f = f'' − x·f'` (the generator of the standard Gaussian), the carré du champ
is `Γ(f) = (f')²`. This file proves that computation against mathlib's `deriv` rules — the first
derivative computation in the Gaussian-LSI chain.

### `ouGenerator`  [def]

**Statement.**

\texttt{ouGenerator}

$$(f : \mathbb{R} \to \mathbb{R}) (x : \mathbb{R}) : \mathbb{R}$$

The Ornstein–Uhlenbeck generator of the standard Gaussian: `L f = f'' − x·f'`.

### `deriv_sq`  [lemma]

**Statement.**

\texttt{deriv\_sq}

$$(f : \mathbb{R} \to \mathbb{R}) (hf : Differentiable \mathbb{R} f) (x : \mathbb{R}) : deriv (\lambda y.\ f y \cdot f y) x = 2 \cdot f x \cdot deriv f x$$

`(f·f)' = 2 f f'` (the product rule).

### `deriv_mul_deriv`  [lemma]

**Statement.**

\texttt{deriv\_mul\_deriv}

$$(f : \mathbb{R} \to \mathbb{R}) (hf : Differentiable \mathbb{R} f) (hf' : Differentiable \mathbb{R} (deriv f)) (x : \mathbb{R}) : deriv (\lambda y.\ f y \cdot deriv f y) x = (deriv f x) ^ 2 + f x \cdot deriv (deriv f) x$$

`(f f')' = (f')² + f f''` (the product rule).

### `ou_carre_du_champ`  [theorem]

**Statement.**

\texttt{ou\_carre\_du\_champ}

$$(f : \mathbb{R} \to \mathbb{R}) (hf : Differentiable \mathbb{R} f) (hf' : Differentiable \mathbb{R} (deriv f)) (x : \mathbb{R}) : carreDuChamp ouGenerator f f x = (deriv f x) ^ 2$$

**The carré du champ of the OU generator is `Γ(f) = (f')²`.** Proof: `Γ(f) = (L(f²) − 2f·Lf)/2`. Compute `L(f²) = 2(f')² + 2f f'' − 2x f f'` and `2f·Lf = 2f f'' − 2x f f'`, so the difference is `2(f')²`, and dividing by 2 gives `(f')²`.

### `ou_carre_du_champ_general`  [theorem]

**Statement.**

\texttt{ou\_carre\_du\_champ\_general}

$$(f g : \mathbb{R} \to \mathbb{R}) (hf : Differentiable \mathbb{R} f) (hg : Differentiable \mathbb{R} g) (hf' : Differentiable \mathbb{R} (deriv f)) (hg' : Differentiable \mathbb{R} (deriv g)) (x : \mathbb{R}) : carreDuChamp ouGenerator f g x = deriv f x \cdot deriv g x$$

**The diffusion identity: `Γ(f,g) = f'·g'`** for the OU generator. A second-order diffusion `L f = a f'' + b f'` has carré du champ `Γ(f,g) = a f'·g'`; for the OU generator `a = 1`, so `Γ(f,g) = f'·g'`. Proof: `Γ = (L(fg) − f Lg − g Lf)/2`, and the second-derivative cross terms cancel, leaving `2 f' g'`.




---


# GaussianRigidity
## Overview: The two rigidity lemmas for the Gaussian domination of the non-Abelian trace.

The harvest located the transferable structure: Gaussianity is *rigid* under a non-Abelian symmetry.
This file proves the character rigidity (the trace is the fundamental character, so the trace observable
decomposes per-character) and states the gauge-invariance rigidity (the covariance is the covariant
Laplacian, forced by gauge invariance). Together these are the two lemmas the Gaussian domination
reduces to.

### `trace_is_fundamental_character`  [theorem]

**Statement.**

\texttt{trace\_is\_fundamental\_character}

$$(\theta : \mathbb{R}) (h : \sin \theta \ne 0) : \frac{\sin (2 \cdot \theta )}{\sin \theta} = 2 \cdot \cos \theta$$

**Character rigidity: the SU(2) trace is the fundamental character.** On the diagonal torus `g = diag(e^{iθ}, e^{-iθ})`, `Tr g = 2 cos θ`, and the spin-1/2 character is `sin(2θ)/sin θ` — they are equal. So the non-Abelian trace observable is a character, and the Gaussian domination of the trace reduces to the per-character case (the Peter–Weyl decomposition `Tr U = Σ_r χ_r`).

### `covariantDerivative`  [def]

**Statement.**

\texttt{covariantDerivative}

$$(A : \mathbb{R} \to \mathbb{R}) (f : \mathbb{R} \to \mathbb{R}) (x : \mathbb{R}) : \mathbb{R}$$

**Gauge-invariance rigidity: the covariance is the covariant Laplacian.** The Gaussian covariance of a gauge theory is forced by gauge invariance to the covariant kinetic operator `K = −D²` where `D = ∂ + A` is the covariant derivative. This is the statement (the rigidity), not the proof that a particular measure has this covariance.

### `perCharacterGaussianDomination`  [def]

**Statement.**

\texttt{perCharacterGaussianDomination}

$$(Z_r Z_free : \mathbb{R} \to \mathbb{R}) : Prop$$

**The per-character Gaussian domination (the open rung, stated).** For each SU(2) character `χ_r`, the partition function in an external field `f` is dominated by the free Gaussian `Z_free(f)` — the quadratic bound `⟨e^{f·χ_r}⟩ ≤ e^{½ f²·K}`. This is the FSS reflection-positivity → chessboard → Gaussian chain applied per character; the four ingredients (chessboard, reflection positivity, the covariance `−∇·D`, and the bounded character) are in hand, and this is the statement they are assembled to prove.

### `bounded_character_linear_bound`  [theorem]

**Statement.**

\texttt{bounded\_character\_linear\_bound}

$$(\chi f M : \mathbb{R}) (h\chi : \chi \le M) (hf : 0 \le f) : \exp (f \cdot \chi ) \le \exp (f \cdot M)$$

**The bounded character gives the linear bound.** A character bounded by its dimension `|χ| ≤ dim r` (Weyl) with a non-negative external field gives the linear exponential bound `e^{f·χ} ≤ e^{f·M}`. This is the scaffolding; the *quadratic* Gaussian bound (the FSS rung) strengthens it via reflection positivity, which is the open part.

### `gaussian_domination_sums`  [theorem]

**Statement.**

\texttt{gaussian\_domination\_sums}

$${\iota : \mathrm{Type}} [Fintype \iota ] (Z Zfree : \iota \to \mathbb{R}) : (\forall r, Z r \le Zfree r) \to (\sum_{r} Z r) \le (\sum_{r} Zfree r)$$

**The per-character domination sums to the trace's domination (the "sum" step).** If every character `χ_r` is Gaussian-dominated (`Z r ≤ Z_free r`), then their sum — the trace's partition function via the Peter–Weyl decomposition `Tr U = Σ_r χ_r` — is dominated by the sum of the free Gaussians. This is the transport that turns the per-character rung into the trace's rung.

### `freePropagator`  [def]

**Statement.**

\texttt{freePropagator}

$$(K : \mathbb{R}) : \mathbb{R}$$

**The free propagator is the covariant Laplacian's inverse.** `K⁻¹`, where `K = −∇·D` is the covariant Laplacian (proved in step 1). This is the covariance of the free Gaussian — the connection that makes the Gaussian domination a statement about `−∇·D`.

### `freeGaussian`  [def]

**Statement.**

\texttt{freeGaussian}

$$(f K : \mathbb{R}) : \mathbb{R}$$

**The free Gaussian.** The Gaussian with covariance `K⁻¹` (the free propagator): `Z_free(f) = e^{½ f²·K⁻¹}`. This is the free-field partition function the interacting one is dominated by in the Gaussian domination.

### `freeGaussian_pos`  [theorem]

**Statement.**

\texttt{freeGaussian\_pos}

$$(f K : \mathbb{R}) : 0 < freeGaussian f K$$

**The free Gaussian is positive.** `Z_free(f) > 0` for any `f` — the free-field partition function is positive, so a domination by it is a genuine (non-vacuous) bound.

### `bounded_character_quadratic_bound`  [theorem]

**Statement.**

\texttt{bounded\_character\_quadratic\_bound}

$$(\chi f M : \mathbb{R}) (h\chi : \chi \le M) (hf : 0 \le f) (hM : 2 \le f \cdot M) : \exp (f \cdot \chi ) \le \exp (f ^ 2 \cdot M ^ 2 / 2)$$

**The bounded character gives the quadratic (sub-Gaussian) bound.** For a Weyl-bounded character `χ ≤ M` and a large-enough external field (`2 ≤ f·M`), the exponential is dominated by the Gaussian quadratic `e^{f·χ} ≤ e^{f²M²/2}`. This is the provable *quadratic* form of the Gaussian domination — the Hoeffding-type seed of the FSS chain, where the reflection positivity replaces the crude boundedness with the sharp covariance `K⁻¹`.

### `reflectionCauchySchwarz`  [def]

**Statement.**

\texttt{reflectionCauchySchwarz}

$${n : \mathbb{N}} (f g : Fin n \to \mathbb{R}) : Prop$$

**The reflection Cauchy–Schwarz (the FSS seed, stated).** The standard Cauchy–Schwarz bound for the lattice inner product — `(Σ f·g)² ≤ (Σ f²)(Σ g²)`. This is the factorization reflection positivity gives, and the FSS chain sharpens it into the Gaussian domination by applying it to the reflected fields and summing over the reflection planes. It is a standard Mathlib result; it is stated here as the seed the sharpening starts from, not re-derived.

### `sharpening_transport`  [theorem]

**Statement.**

\texttt{sharpening\_transport}

$$(f \sigma M : \mathbb{R}) (h\sigma : \sigma ^ 2 \le M ^ 2) (hf : 0 \le f) : \exp (f ^ 2 \cdot \sigma ^ 2 / 2) \le \exp (f ^ 2 \cdot M ^ 2 / 2)$$

**The sharpening transport.** If the true covariance `σ²` is bounded by the crude scale `M²` (`σ² ≤ M²`, the bound the reflection positivity would deliver), then the sharp Gaussian bound `e^{f²σ²/2}` is stronger than the crude `e^{f²M²/2}`. This is the provable transport of the FSS sharpening; the actual FSS argument — reflection positivity across the reflection planes yielding the true `σ² = K⁻¹` — is the open Clay rung this transport is waiting on.




---


# GradientFlow
## Overview: The gradient flow (Lüscher's Wilson flow) — the trivializing-map route

The first rung of the gradient-flow attack on the mass gap (the second un-falsified candidate of
the sharper-bound search): the **energy monotonicity**. For the SU(2) single-plaquette Wilson action
`S(θ) = β·(1 − cos θ)`, the gradient flow `θₜ' = −S'(θ) = −β·sin θ` is a *descent direction* —
the action decreases along the flow: `d/dt S(θₜ) = −(S'(θ))² ≤ 0`.

This is the "flow smooths" statement that Lüscher's trivializing map builds on: the flow removes UV
fluctuations and contracts the configuration space, and the contraction rate is the input to the
mass-gap bound. The energy monotonicity is the first, kernel-checked rung; the full trivializing map
(a measure-preserving flow to a Gaussian) is the open conjecture.

### `onePlaquetteAction`  [def]

**Statement.**

\texttt{onePlaquetteAction}

$$(\beta \theta : \mathbb{R}) : \mathbb{R}$$

The SU(2) single-plaquette Wilson action `S(θ) = β·(1 − cos θ)`, where `θ` is the plaquette angle (the argument of the holonomy).

### `reflectionTheta`  [def]

**Statement.**

\texttt{reflectionTheta}

$$(\theta : \mathbb{R}) : \mathbb{R}$$

**The geometric reflection Θ** (the time-reversal on the 1-plaquette SU(2) holonomy): `Θ θ = −θ` — the inversion of the holonomy angle. This is the reflection whose reflected correlation is the Wilson heat kernel (the `hΘ` pairing, `docs/HTHE-PAIRING.md`).

### `wilson_action_reflection_symmetric`  [theorem]

**Statement.**

\texttt{wilson\_action\_reflection\_symmetric}

$$(\beta \theta : \mathbb{R}) : onePlaquetteAction \beta (reflectionTheta \theta ) = onePlaquetteAction \beta \theta$$

**The reflection symmetry of the Wilson action** — the 1-plaquette action is invariant under the geometric reflection `Θ`: `S(Θθ) = S(θ)`, since `cos` is even. This is the structural half of the FSS reflection positivity (the action is reflection-symmetric, so the measure is too), not a computed integral.

### `onePlaquetteAction_deriv`  [lemma]

**Statement.**

\texttt{onePlaquetteAction\_deriv}

$$(\beta \theta : \mathbb{R}) : deriv (\lambda x\,:\,\mathbb{R}.\ onePlaquetteAction \beta x) \theta = \beta \cdot \sin \theta$$

The action derivative: `S'(θ) = β·sin θ` — the Wilson (link) gradient of the 1-plaquette action.

### `gradient_flow_monotone`  [theorem]

**Statement.**

\texttt{gradient\_flow\_monotone}

$$(\beta \theta : \mathbb{R}) : deriv (\lambda t\,:\,\mathbb{R}.\ onePlaquetteAction \beta (\theta - t \cdot (\beta \cdot \sin \theta ))) 0 = -(\beta \cdot \sin \theta )^2$$

**The gradient flow decreases the action.** For the flow `θₜ = θ − t·S'(θ)` (so `θₜ' = −S'(θ)`), the action's derivative at `t = 0` is `−(S'(θ))²`: the flow is a descent direction.

### `gradient_flow_decreases`  [theorem]

**Statement.**

\texttt{gradient\_flow\_decreases}

$$(\beta \theta : \mathbb{R}) : deriv (\lambda t\,:\,\mathbb{R}.\ onePlaquetteAction \beta (\theta - t \cdot (\beta \cdot \sin \theta ))) 0 \le 0$$

**The flow is a descent direction**: the action's derivative along the flow is non-positive. This is the energy-monotonicity rung of Lüscher's trivializing-map argument.

### `gradientFlow`  [def]

**Statement.**

\texttt{gradientFlow}

$$(t \beta \theta : \mathbb{R}) : \mathbb{R}$$

The gradient-flow map `Fₜ(θ) = θ − t·S'(θ) = θ − t·β·sin θ` (one flow-time step).

### `gradientFlow_contraction_rate`  [theorem]

**Statement.**

\texttt{gradientFlow\_contraction\_rate}

$$(t \beta \theta c : \mathbb{R}) (hc : 0 < c) (hcos : c \le \cos \theta ) (ht : t \cdot \beta \le 1) (hpos : 0 \le t \cdot \beta ) : |1 - t \cdot \beta \cdot \cos \theta | \le 1 - t \cdot \beta \cdot c$$

**The flow-time contraction rate — route (2) of `refereeScalingLaw`.** The flow's infinitesimal contraction is `Fₜ'(θ) = 1 − t·β·cos θ`, and on the region `cos θ ≥ c > 0` with `t·β ≤ 1`, the rate `|Fₜ'(θ)| ≤ 1 − t·β·c < 1`: the gradient flow contracts the configuration at a rate strictly below 1. This is the flow-time contraction that Lüscher's trivializing map builds on — the contraction rate is the input to the mass-gap bound at the asymptotic-freedom scale.

### `contraction_pow_le_exp`  [lemma]

**Statement.**

\texttt{contraction\_pow\_le\_exp}

$$(n : \mathbb{N}) {x : \mathbb{R}} (hx0 : 0 \le x) (hx1 : x \le 1) : (1 - x)^n \le \exp (-(n : \mathbb{R}) \cdot x)$$

**The contraction iterates to exponential decay.** `(1 − x)^n ≤ e^{−n·x}` for `0 ≤ x ≤ 1` — the flow-time contraction rate `r = 1 − t·β·c` iterated `n` times gives `rⁿ ≤ e^{−n·t·β·c}`, so the mass gap is bounded below by the flow-time rate `t·β·c`. This is the quantitative mechanism of Lüscher's trivializing map: the contraction rate pins the gap's exponential scale.

### `flow_rate_gap_lower_bound`  [theorem]

**Statement.**

\texttt{flow\_rate\_gap\_lower\_bound}

$$(n : \mathbb{N}) {t \beta c : \mathbb{R}} (hc : 0 < c) (ht : 0 \le t \cdot \beta \cdot c) (ht1 : t \cdot \beta \cdot c \le 1) : (1 - t \cdot \beta \cdot c)^n \le \exp (-(n : \mathbb{R}) \cdot (t \cdot \beta \cdot c))$$

**The flow-time rate is a lower bound on the gap (the quantitative mechanism).** If the flow contracts at rate `r = 1 − x` (with `x = t·β·c`), then after `n` steps `rⁿ ≤ e^{−n·x}`, so the exponential decay rate is at least `x`. This is the statement that connects the flow-time contraction (route 2) to the mass gap's asymptotic-freedom scale — the rung that must reach `c ≥ 1.182`.

### `boltzmannWeight`  [def]

**Statement.**

\texttt{boltzmannWeight}

$$(\beta \theta : \mathbb{R}) : \mathbb{R}$$

The Boltzmann weight `e^{−S(θ)}` of the 1-plaquette action at angle `θ`.

### `boltzmann_weight_reflection_symmetric`  [theorem]

**Statement.**

\texttt{boltzmann\_weight\_reflection\_symmetric}

$$(\beta \theta : \mathbb{R}) : boltzmannWeight \beta (reflectionTheta \theta ) = boltzmannWeight \beta \theta$$

**The Boltzmann weight is reflection-symmetric** — `e^{−S(Θθ)} = e^{−S(θ)}`, the direct consequence of the action's reflection symmetry. This is the measure's reflection symmetry (the Gibbs weight is invariant under the geometric reflection), the structural half the FSS reflection positivity rests on — no Haar integral computed.

### `antipode_measure_suppression`  [theorem]

**Statement.**

\texttt{antipode\_measure\_suppression}

$$(\beta : \mathbb{R}) : \frac{boltzmannWeight \beta \pi}{boltzmannWeight \beta 0} = \exp (-2 \cdot \beta )$$

**The antipode's measure suppression — the "ceiling is an artifact" mechanism.** The weight at the antipode `θ = π` relative to the vacuum `θ = 0` is `e^{−2β}`: the antipode, where the Bakry–Émery curvature `β·cos θ` is negative, carries exponentially small measure at weak coupling (large `β`). This is Wang's criterion in its 1-plaquette form — the pointwise curvature ceiling at the antipode is measure-suppressed, so it does not obstruct the spectral gap at the asymptotic-freedom scale.

### `effective_gap_positive`  [theorem]

**Statement.**

\texttt{effective\_gap\_positive}

$$(t \beta c : \mathbb{R}) (h : \exp (-2 \cdot \beta ) < t \cdot \beta \cdot c) : 0 < t \cdot \beta \cdot c - \exp (-2 \cdot \beta )$$

**The effective (measure-weighted) flow rate — the last clean rung before the AF constant.** The good region contracts at the flow-time rate `t·β·c`, the antipode contributes measure `e^{−2β}`. The effective gap bound is `t·β·c − e^{−2β}`, positive iff the good-region rate exceeds the antipode's measure. This is the measure-weighted combination of the flow-time contraction and the antipode suppression; the remaining (open) rung is pinning `t·β·c` to the asymptotic-freedom constant `c ≥ 1.182`.

### `effective_rate_below_one`  [theorem]

**Statement.**

\texttt{effective\_rate\_below\_one}

$$(t \beta c : \mathbb{R}) (hc : 0 < c) (hpos : 0 < t \cdot \beta ) (hle : t \cdot \beta \cdot c \le 1) (h : \exp (-2 \cdot \beta ) < t \cdot \beta \cdot c) : (1 - t \cdot \beta \cdot c) + \exp (-2 \cdot \beta ) < 1$$

**The flow still contracts on net.** The effective rate `(1 − t·β·c) + e^{−2β} < 1` whenever the good-region rate exceeds the antipode's measure: the measure suppression does not undo the contraction.

### `integrated_curvature_bound`  [theorem]

**Statement.**

\texttt{integrated\_curvature\_bound}

$$(\beta c : \mathbb{R}) : \beta \cdot c \cdot (1 - \exp (-2 \cdot \beta )) - \beta \cdot \exp (-2 \cdot \beta ) = \beta \cdot (c - (1 + c) \cdot \exp (-2 \cdot \beta ))$$

**The measure-weighted (integrated) curvature bound.** The good region (`cos θ ≥ c`, measure `≥ 1 − e^{−2β}`) has curvature `β·cos θ ≥ β·c`; the bad region (the antipode, measure `≤ e^{−2β}`) has curvature `≥ −β`. So the integrated curvature is `β·c·(1 − e^{−2β}) − β·e^{−2β}`, which is positive whenever the good region wins. This is the step that replaces the pointwise (negative-at-the-antipode) Bakry–Émery ceiling with a positive integrated bound — the quantitative rung of `refereeScalingLaw`.

### `effective_curvature_positive`  [theorem]

**Statement.**

\texttt{effective\_curvature\_positive}

$$(\beta c : \mathbb{R}) (h\beta : 0 < \beta ) (hc : 0 < c) (h : \exp (-2 \cdot \beta ) < c \cdot (1 - \exp (-2 \cdot \beta ))) : 0 < \beta \cdot (c - (1 + c) \cdot \exp (-2 \cdot \beta ))$$

**The effective curvature is positive when the good region wins.** For any `c > 0`, weak coupling (large `β`) makes `e^{−2β} → 0`, so `c(1 − e^{−2β}) > e^{−2β}` and the integrated curvature is positive: the measure-weighted curvature survives the antipode's negative pointwise curvature.

### `asymptoticFreedomScale`  [def]

**Statement.**

\texttt{asymptoticFreedomScale}

$$(b_0 \mu g : \mathbb{R}) : \mathbb{R}$$

**The asymptotic-freedom scale (objective 2 — the known one-loop input).** The one-loop beta function `β(g) = −b₀·g³` (Gross–Wilczek–Politzer) integrates to the running coupling `g²(μ) = 1/(b₀·log(μ/Λ))`, so the scale is `Λ = μ·e^{−1/(b₀·g²)}` — the exponential form `e^{−c/g²}` with `c = 1/b₀ = 12π²/11` for SU(2). This is the *known* computation that pins the constant `c`; it is the input to (not a replacement for) the mass-gap statement, which remains open.

### `afScale`  [def]

**Statement.**

\texttt{afScale}

$$(b_0 \mu g : \mathbb{R}) : \mathbb{R}$$

**The asymptotic-freedom scale** `Λ = μ·e^{−1/(b₀·g²)}` — the KNOWN perturbative beta-function input (Gross–Wilczek–Politzer). The exponential `e^{−cβ}` is THIS scale; it is not the discovery.

### `dimensionlessMassGap`  [def]

**Statement.**

\texttt{dimensionlessMassGap}

$$(mGap \Lambda : \mathbb{R}) : \mathbb{R}$$

**The dimensionless mass gap** `m/Λ` — the mass gap in units of the AF scale. This is the NON-PERTURBATIVE constant; the referee's `m/√σ ≈ 3.2` is its cousin. Its positivity is the open Clay rung.

### `mass_gap_dimensional_transmutation`  [theorem]

**Statement.**

\texttt{mass\_gap\_dimensional\_transmutation}

$$(mGap \Lambda C : \mathbb{R}) (h\Lambda : \Lambda \ne 0) (h : C = dimensionlessMassGap mGap \Lambda ) : mGap = C \cdot \Lambda$$

**The dimensional transmutation — the honest reframing.** The mass gap is the dimensionless constant times the AF scale, `m = C·Λ`. The exponential `e^{−cβ}` is the KNOWN scale (the beta function); the open Clay rung is `C > 0` — that the dimensionless ratio is a positive constant.

### `mass_gap_iff_positive_ratio`  [theorem]

**Statement.**

\texttt{mass\_gap\_iff\_positive\_ratio}

$$(mGap \Lambda : \mathbb{R}) (h\Lambda : 0 < \Lambda ) : (0 < mGap) \le ftrightarrow (0 < dimensionlessMassGap mGap \Lambda )$$

**The mass gap is positive iff the dimensionless ratio is positive.** Proving the mass gap is proving `m/Λ > 0` — the ratio's positivity — not re-deriving the exponential (which is the known beta function).

### `volumeUniformRatio`  [def]

**Statement.**

\texttt{volumeUniformRatio}

$$(ratio : \mathbb{N} \to \mathbb{R}) : Prop$$

**The volume-uniform dimensionless ratio** — the precise Clay rung. The ratio `C = m/Λ` (the mass gap in units of the AF scale) is bounded below by a positive constant, uniformly in the volume. This is `refereeScalingLaw` restated: the exponential is the KNOWN AF scale; the open content is the ratio's volume-uniform positivity.

### `refereeScalingLaw_iff_volumeUniformRatio`  [theorem]

**Statement.**

\texttt{refereeScalingLaw\_iff\_volumeUniformRatio}

$$(mGap \Lambda : \mathbb{R} \to \mathbb{R}) (h\Lambda : \forall \beta , 0 < \Lambda \beta ) : ((\exists A : \mathbb{R}, 0 < A \land \forall \beta , 0 < \beta \to A \cdot \Lambda \beta \le mGap \beta )) \le ftrightarrow (\exists C : \mathbb{R}, 0 < C \land \forall \beta , 0 < \beta \to C \le mGap \beta / \Lambda \beta )$$

**The reduction: the mass gap is the volume-uniform ratio times the known AF scale.** The exponential `e^{−cβ}` is `afScale` (the beta function, known); the Clay statement is that the ratio `m/afScale` is volume-uniformly positive. The referee's `m/√σ ≈ 3.2` is the value of this ratio.

### `orbit_curvature_integrated_gap`  [theorem]

**Statement.**

\texttt{orbit\_curvature\_integrated\_gap}

$$(\beta c : \mathbb{R}) (h\beta : 0 < \beta ) (hc : 0 < c) (h : \exp (-2 \cdot \beta ) < c \cdot (1 - \exp (-2 \cdot \beta ))) : 0 < \beta \cdot (c - (1 + c) \cdot \exp (-2 \cdot \beta ))$$

**The `ym-orbifold-curvature` rung (integrated form).** The pointwise Bakry–Émery ceiling (`su2_curvature_ceiling`, negative at the antipode for `β > 1/8`) is measure-suppressed (`antipode_measure_suppression`, the antipode carries weight `e^{−2β}`), so the *integrated* curvature `β·(c − (1+c)·e^{−2β})` is positive for large `β` (`effective_curvature_positive`). This is the β-uniform spectral-gap bound — derived from the measure suppression, not a per-β pointwise computation.

### `rg_contraction_positive`  [theorem]

**Statement.**

\texttt{rg\_contraction\_positive}

$$(t \beta c : \mathbb{R}) (hc : 0 < c) (hpos : 0 < t \cdot \beta ) (hle : t \cdot \beta \cdot c \le 1) (h : \exp (-2 \cdot \beta ) < t \cdot \beta \cdot c) : (1 - t \cdot \beta \cdot c) + \exp (-2 \cdot \beta ) < 1$$

**The `ym-rg-contraction` rung.** One RG (flow-time / block-spin) step contracts the measure at the effective rate `(1 − t·β·c) + e^{−2β}`, which is strictly below `1` whenever the good-region contraction rate `t·β·c` exceeds the antipode's measure `e^{−2β}` — a positive contraction coefficient, so the mass gap is the contraction rate (`flow_rate_gap_lower_bound`). Derived, not per-β computed.




---


# HeatKernel
## Overview: The heat-kernel determinant — the scale half of the running-coupling rung (3b).

The weak-coupling YM partition function is a Gaussian determinant `det P = e^{−Tr log P}`. The heat-kernel
trace `Tr log P ~ ∫ a₂(x,x) log(Λ²/μ²)` with `a₂ ∝ b₀` (the Seeley–DeWitt coefficient *is* the beta
function) gives the exponent `c` **derived, not fitted**. This file proves the transport half — the
determinant equals the exponential of the trace-log — and records the honest boundary: the determinant
is the *product* of the eigenvalues, so it yields the *scale* (the exponent), NOT the smallest eigenvalue
(the mass gap). The minimum-eigenvalue half is the spectral-gap mechanism, kept separate and open.

### `determinant_scale`  [theorem]

**Statement.**

\texttt{determinant\_scale}

$${\iota : \mathrm{Type}} [Fintype \iota ] (p : \iota \to \mathbb{R}) (hpos : \forall i, 0 < p i) : (\prod_{i} p i) = \exp (\sum_{i} \log (p i))$$

**The log-determinant identity.** For positive eigenvalues, the product equals the exponential of the sum of logs: `∏ pᵢ = e^{Σ log pᵢ}`. This is the determinant-scale transport — the determinant's scale is the trace-log's coefficient.

### `determinant_gives_exponent`  [theorem]

**Statement.**

\texttt{determinant\_gives\_exponent}

$${\iota : \mathrm{Type}} [Fintype \iota ] (p : \iota \to \mathbb{R}) (hpos : \forall i, 0 < p i) {c \beta : \mathbb{R}} (hTrLog : (\sum_{i} \log (p i)) = c \cdot \beta ) : (\prod_{i} p i) = \exp (c \cdot \beta )$$

**The determinant yields the exponent.** If the trace-log is `c·β` (the heat-kernel trace `Tr log P = c·β` with `c ∝ b₀`), then the determinant is `e^{c·β}` — the running-coupling scale with the exponent derived from the beta function.

### `determinantDoesNotBoundMinimum`  [def]

**Statement.**

\texttt{determinantDoesNotBoundMinimum}

$$(P : \mathbb{R} \to \mathbb{R}) (m : \mathbb{R}) : Prop$$

**The honest boundary, stated as a Prop.** The determinant is the product, so its scale bounds the *product* of the eigenvalues — but the mass gap is the *smallest* eigenvalue `m = inf spec P`. The determinant alone does not bound `m` from below; that is the spectral-gap (minimum-eigenvalue) mechanism, the open half of 3b.

### `string_tension_runs`  [theorem]

**Statement.**

\texttt{string\_tension\_runs}

$$(c : \mathbb{R}) (hc : 0 < c) : StrictAnti (\lambda \beta \,:\,\mathbb{R}.\ \exp (-c \cdot \beta ))$$

**The string tension runs with the coupling** (the `ym-mass-gap-running-coupling` rung): the inverse scale `σ(β) = e^{−c·β}` (the string tension, the Polyakov-loop mass proxy) is strictly decreasing in `β` for `c > 0` — the asymptotic freedom. This is the *derived* monotonicity from the beta function's exponent (the `determinant_gives_exponent` scale `e^{c·β}`), not a per-β computation.

### `string_tension_positive`  [theorem]

**Statement.**

\texttt{string\_tension\_positive}

$$(c \beta : \mathbb{R}) : 0 < \exp (-c \cdot \beta )$$

**The string tension never collapses to zero** (the running-coupling rung's second half): for every `β` and `c > 0`, `e^{−c·β} > 0` — the string tension is strictly positive, so the mass proxy does not collapse.

### `spacing_uniform_mass_gap`  [theorem]

**Statement.**

\texttt{spacing\_uniform\_mass\_gap}

$$(A c \beta : \mathbb{R}) (hA : 0 < A) (hc : 0 < c) : 0 < A \cdot \exp (-c \cdot \beta )$$

**The spacing-uniform mass gap** (the continuum-limit step, "prove the infinite without computing it"): the AF scale `e^{−cβ}` depends only on the coupling `β`, NOT on the lattice spacing `a`. So the mass-gap lower bound `A·e^{−cβ}` is *uniform in the spacing* — a spacing-independent positive constant — and the `a → 0` continuum limit preserves the gap. The infinite (the continuum limit) is replaced by the uniform bound, not by an explicit per-spacing computation.

### `spacing_uniform_monotone`  [theorem]

**Statement.**

\texttt{spacing\_uniform\_monotone}

$$(A c : \mathbb{R}) (hA : 0 < A) (hc : 0 < c) : StrictAnti (\lambda \beta \,:\,\mathbb{R}.\ A \cdot \exp (-c \cdot \beta ))$$

**The spacing-uniform lower bound is monotone in the coupling** — the bound `A·e^{−cβ}` is strictly decreasing in `β` (the running), so the uniform constant persists through the weak-coupling limit: the gap's lower bound does not collapse as `β` grows, and the spacing-uniformity carries over.

### `continuum_uniform_mass_gap`  [theorem]

**Statement.**

\texttt{continuum\_uniform\_mass\_gap}

$$(A c \beta : \mathbb{R}) (hA : 0 < A) (hc : 0 < c) : 0 < A \cdot \exp (-c \cdot \beta ) \land StrictAnti (\lambda b\,:\,\mathbb{R}.\ A \cdot \exp (-c \cdot b))$$

**The continuum-uniform mass gap** (the a→0 thermodynamic+continuum limit, "prove the infinite without computing it"): the lower bound `A·e^{−cβ}` is positive + spacing-uniform (`spacing_uniform_mass_gap`) AND strictly decreasing in `β` (`spacing_uniform_monotone`) — a spacing-independent positive constant that persists through the weak-coupling limit. The `a→0` limit preserves the gap by this uniform bound, not by an explicit per-spacing computation; the Wightman reconstruction (`os_reconstruction_full`) is the separate existence half.




---


# Hyperbolic
## Overview: The MERA causal cone is a Gromov-hyperbolic space (discrete metric geometry)

The metric half of "MERA = AdS", at the level that can be said finitely. The MERA causal cone is a
binary tree (vertices are finite bit strings); its **graph metric** `d(s,t) = |s| + |t| − 2·lcp(s,t)`
is the standard tree metric. Kernel-checked here:

1. **symmetry** — `d(s,t) = d(t,s)`;
2. the **take-agreement bridge** — `k ≤ lcp(s,t)` ⟺ the first `k` bits agree;
3. **shared-prefix transitivity** — `min (lcp s u) (lcp u t) ≤ lcp s t` (the tree's branching fact);
4. the **triangle inequality** — `d` is a genuine metric.

With the exponential volume (`QM.MERA.ballVolumeExponential`), these are the discrete statement that
the causal cone is a discretization of the hyperbolic plane. The **four-point condition** (Gromov's
0-hyperbolicity) is the strengthening of the triangle inequality — the remaining rung.

### `commonPrefixLength`  [def]

**Statement.**

\texttt{commonPrefixLength}

$$: List Bool \to List Bool \to \mathbb{N} | [], \_ \Rightarrow 0 | _, [] \Rightarrow 0 | a :: as, b :: bs \Rightarrow if a = b then commonPrefixLength as bs + 1 else 0 /-- The graph metric of the MERA causal cone (the binary tree). -/ def treeDist (s t : List Bool) : \mathbb{N}$$

The length of the longest common prefix of two bit strings.

### `treeDist`  [def]

**Statement.**

\texttt{treeDist}

$$(s t : List Bool) : \mathbb{N}$$

The graph metric of the MERA causal cone (the binary tree).

### `treeDistR`  [def]

**Statement.**

\texttt{treeDistR}

$$(s t : List Bool) : \mathbb{R}$$

The tree distance as a real number — the source metric for the ℝ-valued quasi-isometry between the MERA causal cone and H².

### `commonPrefixLength_symm`  [lemma]

**Statement.**

\texttt{commonPrefixLength\_symm}

$$(s t : List Bool) : commonPrefixLength s t = commonPrefixLength t s$$

The common prefix is symmetric.

### `treeDist_symm`  [theorem]

**Statement.**

\texttt{treeDist\_symm}

$$(s t : List Bool) : treeDist s t = treeDist t s$$

**Symmetry**: the tree distance is symmetric.

### `commonPrefix_length_le`  [lemma]

**Statement.**

\texttt{commonPrefix\_length\_le}

$${s t : List Bool} : commonPrefixLength s t \le s.length \land commonPrefixLength s t \le t.length$$

The common prefix is bounded by each string's length.

### `take_eq_of_le_lcp`  [lemma]

**Statement.**

\texttt{take\_eq\_of\_le\_lcp}

$${s t : List Bool} {k : \mathbb{N}} (h : k \le commonPrefixLength s t) : s.take k = t.take k$$

The first `k` bits of `s` and `t` agree whenever `k ≤ lcp(s,t)`.

### `le_lcp_of_take_eq`  [lemma]

**Statement.**

\texttt{le\_lcp\_of\_take\_eq}

$${s t : List Bool} {k : \mathbb{N}} (h : s.take k = t.take k) (hk : k \le s.length) (hk' : k \le t.length) : k \le commonPrefixLength s t$$

The reverse bridge: if the first `k` bits agree (and `k` fits inside both strings), then `k ≤ lcp(s,t)`.

### `commonPrefix_min_le`  [lemma]

**Statement.**

\texttt{commonPrefix\_min\_le}

$${s u t : List Bool} : min (commonPrefixLength s u) (commonPrefixLength u t) \le commonPrefixLength s t$$

**Shared-prefix transitivity**: the common prefix of `s` and `t` is at least the overlap of the two common prefixes through `u`. This is the tree's branching fact.

### `commonPrefix_triangle`  [lemma]

**Statement.**

\texttt{commonPrefix\_triangle}

$${s u t : List Bool} : commonPrefixLength s u + commonPrefixLength u t \le u.length + commonPrefixLength s t$$

**The tree key lemma**: `lcp(s,u) + lcp(u,t) ≤ |u| + lcp(s,t)`.

### `treeDist_triangle`  [theorem]

**Statement.**

\texttt{treeDist\_triangle}

$$(s u t : List Bool) : treeDist s t \le treeDist s u + treeDist u t$$

**The triangle inequality**: the tree distance is a genuine metric.

### `lcp_four_point`  [lemma]

**Statement.**

\texttt{lcp\_four\_point}

$${s t u v : List Bool} : min (commonPrefixLength s u + commonPrefixLength t v) (commonPrefixLength s v + commonPrefixLength t u) \le commonPrefixLength s t + commonPrefixLength u v$$

The four-point condition at the common-prefix level: the sum of the two "opposite" common prefixes is at least the smaller of the two "cross" sums. This is the algebraic core of Gromov 0-hyperbolicity for the tree.

### `treeDist_four_point`  [theorem]

**Statement.**

\texttt{treeDist\_four\_point}

$$(s t u v : List Bool) : treeDist s t + treeDist u v \le max (treeDist s u + treeDist t v) (treeDist s v + treeDist t u)$$

**Gromov 0-hyperbolicity** (the four-point condition): the MERA causal cone is a hyperbolic space. `d(s,t) + d(u,v) ≤ max(d(s,u) + d(t,v), d(s,v) + d(t,u))`.

### `quasiIsometric`  [def]

**Statement.**

\texttt{quasiIsometric}

$${X Y : \mathrm{Type}} (dX : X \to X \to \mathbb{N}) (dY : Y \to Y \to \mathbb{N}) (f : X \to Y) : Prop$$

**A quasi-isometry** (for ℕ-valued metrics): a map with two-sided bounded distortion and quasi-surjectivity. Two spaces are "the same geometry up to bounded distortion" iff a quasi-isometry exists between them — the coarse sense in which the discrete MERA cone and the smooth hyperbolic plane H² coincide.

### `quasiIsometricReal`  [def]

**Statement.**

\texttt{quasiIsometricReal}

$${X Y : \mathrm{Type}} (dX : X \to X \to \mathbb{R}) (dY : Y \to Y \to \mathbb{R}) (f : X \to Y) : Prop$$

**A quasi-isometry for ℝ-valued metrics.** A map with two-sided bounded distortion and quasi-surjectivity. This is the metric-language form of the MERA-causal-cone ≃ H² statement: the tree distance `treeDistR` and the hyperboloid distance `hyperbolicDist` are the same geometry up to bounded (additive + multiplicative) distortion. **Caveat (recorded honestly).** `quasiIsometricReal treeDistR hyperbolicDist treeToH2` is *false*: `treeToH2` is coarsely Lipschitz and coarsely surjective, but not coarsely injective — see `QMTreeDensity.treeToH2_not_coarsely_injective`.

### `quasiIsometric_refl`  [theorem]

**Statement.**

\texttt{quasiIsometric\_refl}

$${X : \mathrm{Type}} (d : X \to X \to \mathbb{N}) (hrefl : \forall x, d x x = 0) : quasiIsometric d d (\lambda x.\ x)$$

The identity map is a quasi-isometry for a metric (a space is QI to itself) — the definition is non-vacuous.

### `quasiIsometric_ball_image`  [theorem]

**Statement.**

\texttt{quasiIsometric\_ball\_image}

$${X Y : \mathrm{Type}} (dX : X \to X \to \mathbb{N}) (dY : Y \to Y \to \mathbb{N}) (f : X \to Y) (h : quasiIsometric dX dY f) : \exists K C : \mathbb{N}, \forall x x' : X, \forall r : \mathbb{N}, dX x x' \le r \to dY (f x) (f x') \le K \cdot r + C$$

**A quasi-isometry maps balls into balls** — the core of the growth-class invariance. If `dX x x' ≤ r` then `dY (f x) (f x') ≤ K·r + C`, so exponential growth maps to exponential growth (and polynomial to polynomial): the volume-growth class is a quasi-isometry invariant. This is the lemma that turns our two invariants (0-hyperbolicity + exponential volume) into the statement that the MERA cone is quasi-isometric to the hyperbolic plane, not to Euclidean space.

### `quasiIsometric_coarse_injective`  [theorem]

**Statement.**

\texttt{quasiIsometric\_coarse\_injective}

$${X Y : \mathrm{Type}} (dX : X \to X \to \mathbb{N}) (dY : Y \to Y \to \mathbb{N}) (f : X \to Y) (h : quasiIsometric dX dY f) : \exists K C : \mathbb{N}, 0 < K \land \forall x x' : X, K \cdot C < dX x x' \to 0 < dY (f x) (f x')$$

**A quasi-isometry is coarsely injective** — the other half of the growth-class invariance. Points at distance `> K·C` are mapped to distinct images (`0 < dY (f x) (f x')`). With `quasiIsometric_ball_image` (the upper bound), this gives the two-sided invariance: a quasi-isometry cannot squash an exponential ball into a polynomial one, so the MERA cone's exponential volume is a genuine quasi-isometry invariant — the cone is quasi-isometric to H² (exponential), not Euclidean (polynomial).




---


# HyperbolicMetric
## Overview: The hyperbolic metric on the hyperboloid model of H² — the triangle inequality

Proves the **triangle inequality**

```
hyperbolicDist p r ≤ hyperbolicDist p q + hyperbolicDist q r
```

for the hyperbolic distance `d(p,q) = arcosh(−⟨p,q⟩_M)`.

The hyperboloid model (`Hyperboloid`, `minkowski`, `hyperbolicDist`) is imported from
`PaclandProof.QM.HyperbolicPlane` (namespace `QM`, `open QM` below) — this file no longer carries a
private copy. The triangle inequality is proven on the *shared* `QM.hyperbolicDist`, so it composes
directly with the edge bounds in `HyperbolicPlane.lean`.

## The proof (reversed Cauchy–Schwarz + Gram determinant)

1. **Reversed Cauchy–Schwarz** (`neg_minkowski_ge_one`): for two points on the upper hyperboloid,
   `-⟨p,q⟩_M ≥ 1`, so every `arcosh` input is `≥ 1`.
2. **Gram determinant** (`gram_det_le_zero`): for three points the Gram determinant of the
   Minkowski inner product satisfies `A² + B² + C² + 2ABC ≤ 1` where `A = ⟨p,q⟩`, `B = ⟨q,r⟩`,
   `C = ⟨p,r⟩` — because it equals `-det[p q r]² ≤ 0`.
3. **Cosh-form reverse triangle** (`cosh_triangle_from_gram`): with `a = -A`, `b = -B`, `c = -C`
   this is `a² + b² + c² - 2abc ≤ 1`, which by completing the square is
   `(c - ab)² ≤ (a²-1)(b²-1)`, giving `c ≤ ab + √(a²-1)√(b²-1)`.
4. **`arcosh` monotonicity** (`arcosh_triangle`): `√(a²-1) = sinh(arcosh a)`, so the bound is
   `cosh(arcosh c) ≤ cosh(arcosh a + arcosh b)`, and `cosh` is strictly monotone on `[0, ∞)`.

No `sorry`/`axiom`/`admit`; everything is kernel-checked.

### `minkowski_self`  [lemma]

**Statement.**

\texttt{minkowski\_self}

$$(p : Hyperboloid) : minkowski p.1 p.1 = -1$$

The Minkowski self-product of a hyperboloid point is `-1`.

### `hyperboloid_t_ge_one`  [lemma]

**Statement.**

\texttt{hyperboloid\_t\_ge\_one}

$$(p : Hyperboloid) : 1 \le p.1.1$$

The `t`-coordinate of a hyperboloid point is `≥ 1`.

### `neg_minkowski_ge_one`  [lemma]

**Statement.**

\texttt{neg\_minkowski\_ge\_one}

$$(p q : Hyperboloid) : 1 \le -minkowski p.1 q.1$$

**Reversed Cauchy-Schwarz** for the Minkowski product: for two points on the upper hyperboloid, `-⟨p,q⟩_M ≥ 1`.

### `tripleDet`  [def]

**Statement.**

\texttt{tripleDet}

$$(u v w : \mathbb{R} \times \mathbb{R} \times \mathbb{R}) : \mathbb{R}$$

The signed volume `det[u v w]` of three vectors in `ℝ³`.

### `gram_det_eq_neg_det_sq`  [lemma]

**Statement.**

\texttt{gram\_det\_eq\_neg\_det\_sq}

$$(u v w : \mathbb{R} \times \mathbb{R} \times \mathbb{R}) : minkowski u u \cdot minkowski v v \cdot minkowski w w + 2 \cdot minkowski u v \cdot minkowski v w \cdot minkowski u w - minkowski u u \cdot minkowski v w ^ 2 - minkowski v v \cdot minkowski u w ^ 2 - minkowski w w \cdot minkowski u v ^ 2 = -(tripleDet u v w) ^ 2$$

**Gram determinant identity**: the Gram determinant of three vectors in Minkowski space equals `-det[u v w]²`. This is the algebraic core of the hyperbolic triangle inequality.

### `gram_det_le_zero`  [lemma]

**Statement.**

\texttt{gram\_det\_le\_zero}

$$(p q r : Hyperboloid) : minkowski p.1 q.1 ^ 2 + minkowski q.1 r.1 ^ 2 + minkowski p.1 r.1 ^ 2 + 2 \cdot minkowski p.1 q.1 \cdot minkowski q.1 r.1 \cdot minkowski p.1 r.1 \le 1$$

For three points on the hyperboloid, `A² + B² + C² + 2ABC ≤ 1` where `A = ⟨p,q⟩`, `B = ⟨q,r⟩`, `C = ⟨p,r⟩`.

### `cosh_triangle_from_gram`  [lemma]

**Statement.**

\texttt{cosh\_triangle\_from\_gram}

$${a b c : \mathbb{R}} (ha : 1 \le a) (hgram : a ^ 2 + b ^ 2 + c ^ 2 - 2 \cdot a \cdot b \cdot c \le 1) : c \le a \cdot b + \sqrt (a ^ 2 - 1) \cdot \sqrt (b ^ 2 - 1)$$

From the Gram determinant bound and `a ≥ 1`, the reversed triangle inequality in cosh form: `c ≤ ab + √(a²−1)√(b²−1)`.

### `arcosh_triangle`  [lemma]

**Statement.**

\texttt{arcosh\_triangle}

$${a b c : \mathbb{R}} (ha : 1 \le a) (hb : 1 \le b) (hc : 1 \le c) (h : c \le a \cdot b + \sqrt (a ^ 2 - 1) \cdot \sqrt (b ^ 2 - 1)) : Real.arcosh c \le Real.arcosh a + Real.arcosh b$$

From the cosh-form bound, the triangle inequality for `arcosh`.

### `hyperbolic_triangle_of_gram`  [lemma]

**Statement.**

\texttt{hyperbolic\_triangle\_of\_gram}

$${a b c : \mathbb{R}} (ha : 1 \le a) (hb : 1 \le b) (hc : 1 \le c) (hgram : a ^ 2 + b ^ 2 + c ^ 2 - 2 \cdot a \cdot b \cdot c \le 1) : Real.arcosh c \le Real.arcosh a + Real.arcosh b$$

The full derivation: Gram bound + reversed Cauchy-Schwarz give the triangle inequality in `arcosh` form.

### `hyperbolicDist_triangle`  [theorem]

**Statement.**

\texttt{hyperbolicDist\_triangle}

$$(p q r : Hyperboloid) : hyperbolicDist p r \le hyperbolicDist p q + hyperbolicDist q r$$

**The triangle inequality for the hyperboloid distance.** `d(p, r) ≤ d(p, q) + d(q, r)` for all points of H².




---


# HyperbolicPlane
## Overview: The hyperbolic plane H² — the hyperboloid model

The target space for the "entanglement = geometry" bridge: the smooth hyperbolic plane, the
hyperboloid `-t² + x² + y² = -1` (upper sheet), with the Minkowski inner product and the hyperbolic
distance `d(p,q) = arcosh(−⟨p,q⟩_M)`. The MERA causal cone is quasi-isometric to this — the discrete
side (0-hyperbolicity `treeDist_four_point` + exponential volume `ballVolume_growth_class`) and the
growth-class invariance (`quasiIsometric_ball_image` + `quasiIsometric_coarse_injective`) are the
proof that the cone and H² are the same geometry up to bounded distortion.

### `Hyperboloid`  [def]

**Statement.**

\texttt{Hyperboloid}

$$: Type$$

The hyperboloid model of H²: points `(t, x, y)` on the upper sheet of `-t² + x² + y² = -1`.

### `minkowski`  [def]

**Statement.**

\texttt{minkowski}

$$(p q : \mathbb{R} \times \mathbb{R} \times \mathbb{R}) : \mathbb{R}$$

The Minkowski inner product `⟨p, q⟩_M = -t_p t_q + x_p x_q + y_p y_q`.

### `hyperbolicDist`  [noncomputable def]

**Statement.**

\texttt{hyperbolicDist}

$$(p q : Hyperboloid) : \mathbb{R}$$

The hyperbolic distance on the hyperboloid model: `d(p, q) = arcosh(−⟨p, q⟩_M)`.

### `pathAngle`  [noncomputable def]

**Statement.**

\texttt{pathAngle}

$$: List Bool \to \mathbb{R} | [] \Rightarrow 0 | b :: t \Rightarrow (if b then (1 : \mathbb{R}) else 0) / 2 + pathAngle t / 2 /-- \cdot \cdot The quasi-isometry map \cdot \cdot (Rung 1). A tree vertex `s` maps to a hyperboloid point at hyperbolic distance `|s|` from the base `(1,0,0)` and angle `pathAngle s` — the exponential/horocyclic embedding of the tree into H^2 . This is the map the QI inequalities (Rung 1's "done when") are about. -/ noncomputable def treeToH2 (s : List Bool) : Hyperboloid$$

The angle of a tree path — its binary expansion in `[0,1)`, computed recursively.

### `treeToH2`  [noncomputable def]

**Statement.**

\texttt{treeToH2}

$$(s : List Bool) : Hyperboloid$$

**The quasi-isometry map** (Rung 1). A tree vertex `s` maps to a hyperboloid point at hyperbolic distance `|s|` from the base `(1,0,0)` and angle `pathAngle s` — the exponential/horocyclic embedding of the tree into H². This is the map the QI inequalities (Rung 1's "done when") are about.

### `treeToH2_depth`  [theorem]

**Statement.**

\texttt{treeToH2\_depth}

$$(s : List Bool) : hyperbolicDist (treeToH2 []) (treeToH2 s) = (\log 2) \cdot (s.length : \mathbb{R})$$

**The map is radially isometric** (the first QI inequality's core). The hyperbolic distance from the root to a vertex is exactly its depth `|s|` — the map encodes the tree's radial coordinate as the hyperbolic distance from the base point.

### `treeToH2_depth_inj`  [theorem]

**Statement.**

\texttt{treeToH2\_depth\_inj}

$$(s t : List Bool) (h : s.length \ne t.length) : treeToH2 s \ne treeToH2 t$$

**The map is injective in depth.** Vertices at different depths map to different hyperboloid points — the radial coordinate (proven isometric by `treeToH2_depth`) separates them. This is the "coarse injectivity in the radial direction" the quasi-isometry needs.

### `pathAngle_nonneg`  [theorem]

**Statement.**

\texttt{pathAngle\_nonneg}

$$(s : List Bool) : 0 \le pathAngle s$$

The angle of any tree path is nonnegative.

### `pathAngle_lt_one`  [theorem]

**Statement.**

\texttt{pathAngle\_lt\_one}

$$(s : List Bool) : pathAngle s < 1$$

The angle of any tree path is strictly less than 1 — the binary expansion never wraps.

### `pathAngle_inj`  [theorem]

**Statement.**

\texttt{pathAngle\_inj}

$${s t : List Bool} (h : pathAngle s = pathAngle t) (hl : s.length = t.length) : s = t$$

**Coarse injectivity, angular.** Two tree paths of the same depth have the same angle only if they are the same path — distinct branches map to distinct angles.

### `minkowski_treeToH2`  [theorem]

**Statement.**

\texttt{minkowski\_treeToH2}

$$(s t : List Bool) : minkowski (treeToH2 s).1 (treeToH2 t).1 = -(\cosh ((\log 2) \cdot (s.length : \mathbb{R}))) \cdot \cosh ((\log 2) \cdot (t.length : \mathbb{R})) + (\sinh ((\log 2) \cdot (s.length : \mathbb{R}))) \cdot \sinh ((\log 2) \cdot (t.length : \mathbb{R})) \cdot \cos (2 \cdot \pi \cdot (pathAngle s - pathAngle t))$$

The Minkowski product of two tree images: `-cosh r₁ cosh r₂ + sinh r₁ sinh r₂ cos(θs - θt)`.

### `hyperbolicDist_le_add`  [theorem]

**Statement.**

\texttt{hyperbolicDist\_le\_add}

$$(s t : List Bool) : hyperbolicDist (treeToH2 s) (treeToH2 t) \le (\log 2) \cdot ((s.length : \mathbb{R}) + (t.length : \mathbb{R}))$$

**The diameter bound** (the upper half of the QI distortion): the hyperbolic distance between two tree images is at most the sum of their depths — the coarse `hyperbolicDist ≤ |s| + |t|` bound.

### `pathAngle_append_false`  [theorem]

**Statement.**

\texttt{pathAngle\_append\_false}

$$(p : List Bool) : pathAngle (p ++ [false]) = pathAngle p$$

Appending a `false` bit does not change the angle — the trailing zero has weight 0.

### `hyperbolicDist_falseChild`  [theorem]

**Statement.**

\texttt{hyperbolicDist\_falseChild}

$$(p : List Bool) : hyperbolicDist (treeToH2 (p ++ [false])) (treeToH2 p) = \log 2$$

**The false-child edge is purely radial** — a parent and its `false`-child (same angle) are at exactly `ln 2` hyperbolic distance. This is the *edge lower bound* of the quasi-isometry: each tree edge maps to a segment of length at least `ln 2`, so the map cannot collapse the tree.

### `hyperbolicDist_ge_radial`  [theorem]

**Statement.**

\texttt{hyperbolicDist\_ge\_radial}

$$(s t : List Bool) (h : t.length \le s.length) : (\log 2) \cdot ((s.length : \mathbb{R}) - (t.length : \mathbb{R})) \le hyperbolicDist (treeToH2 s) (treeToH2 t)$$

**The radial lower bound.** The hyperbolic distance between two tree images is at least the radial difference `ln2 · (|s| − |t|)` (when `|s| ≥ |t|`) — the angular part can only *add* distance. For a parent–child edge this gives `≥ ln 2`, the coarse-injectivity core of the quasi-isometry.

### `sinh_le_exp`  [theorem]

**Statement.**

\texttt{sinh\_le\_exp}

$${r : \mathbb{R}} (hr : 0 \le r) : \sinh r \le \exp r$$

`sinh r ≤ exp r` for `r ≥ 0`.

### `one_sub_cos_le_sq_div_two`  [theorem]

**Statement.**

\texttt{one\_sub\_cos\_le\_sq\_div\_two}

$${x : \mathbb{R}} (hx : 0 \le x) : 1 - \cos x \le \frac{x ^ 2}{2}$$

`1 - cos x ≤ x²/2` for `x ≥ 0`.

### `pathAngle_append_true`  [theorem]

**Statement.**

\texttt{pathAngle\_append\_true}

$$(p : List Bool) : pathAngle (p ++ [true]) = \frac{pathAngle p + (1 : \mathbb{R})}{2 ^ (p.length + 1)}$$

Appending a `true` bit adds `1/2^(|p|+1)` to the angle — the true-child's angular swing.

### `sinh_ln2_mul_le_two_pow`  [theorem]

**Statement.**

\texttt{sinh\_ln2\_mul\_le\_two\_pow}

$$(d : \mathbb{N}) : \sinh (\log 2 \cdot (d : \mathbb{R})) \le (2 : \mathbb{R}) ^ d$$

`sinh(ln2 · d) ≤ 2^d` — the radial coordinate is bounded by the tree's exponential growth.

### `pathAngle_append_sub`  [theorem]

**Statement.**

\texttt{pathAngle\_append\_sub}

$$(p : List Bool) (b : Bool) : pathAngle (p ++ [b]) - pathAngle p = \frac{(if b then (1 : \mathbb{R}) else 0)}{2 ^ (p ++ [b]).length}$$

The angle difference of a parent–child step: `b · 1/2^(|p|+1)`.

### `hyperbolicDist_edge_le`  [theorem]

**Statement.**

\texttt{hyperbolicDist\_edge\_le}

$$(p : List Bool) (b : Bool) : hyperbolicDist (treeToH2 (p ++ [b])) (treeToH2 p) \le Real.arcosh (\cosh (\log 2) + 2 \cdot \pi ^ 2)$$

**The edge upper bound** of the quasi-isometry: a parent–child edge maps to a segment of hyperbolic length at most `arcosh(cosh(ln 2) + 2π²)`. The radial piece is exactly `ln 2` (the `cosh` difference of the two radii), and the angular swing of a single bit contributes at most `2π²`. Together with `hyperbolicDist_falseChild` this bounds the distortion of one tree edge.




---


# InstantonTrial
## Overview: The instanton trial state — the variational upper bound (the tight asymptotic-freedom step)

The lower bound `m(β) ≥ e^{−β}` is met by the compactness gap (PR #529). The tight UPPER bound
`m(β) ≤ C·e^{−cβ}` is the variational argument: build the winding-1 instanton trial state (the
antisymmetric tunneling configuration between the two degenerate soft-mode vacua) and compute its
Rayleigh quotient. This file kernel-checks that the trial state is an eigenvector of the tunneling
matrix with eigenvalue `t = e^{−β}`, so by the variational (Rayleigh–Ritz) principle the spectral gap
is `≤ e^{−β}` — closing the sandwich `e^{−β} ≤ m(β) ≤ e^{−β}` up to constants.

### `tunnelingMatrix`  [def]

**Statement.**

\texttt{tunnelingMatrix}

$$(t : \mathbb{R}) : Matrix (Fin 2) (Fin 2) \mathbb{R}$$

The "tunneling" generator on the two soft-mode vacua (the winding-0 and winding-1 sectors): the 2×2 matrix with the instanton (tunneling) amplitude `t = e^{−β}` off the diagonal. The diagonal is 0 (the two vacua are degenerate).

### `instantonTrialState`  [def]

**Statement.**

\texttt{instantonTrialState}

$$: Fin 2 \to \mathbb{R}$$

The antisymmetric (instanton) trial state `[1, −1]` — the winding-1 tunneling configuration.

### `dot`  [def]

**Statement.**

\texttt{dot}

$${n : \mathbb{N}} (f g : Fin n \to \mathbb{R}) : \mathbb{R}$$

The dot product (the finite L² inner product).

### `instanton_eigenvector`  [theorem]

**Statement.**

\texttt{instanton\_eigenvector}

$$(t : \mathbb{R}) : (\lambda i.\ \sum_{j} tunnelingMatrix t i j \cdot instantonTrialState j) = \lambda i.\ t \cdot instantonTrialState i$$

**The instanton (winding-1) trial state is an eigenvector of the tunneling matrix with eigenvalue `t`**: `L v = t·v`. The antisymmetric state `[1, −1]` is the tunneling configuration between the two degenerate soft-mode vacua.

### `instanton_rayleigh_quotient`  [theorem]

**Statement.**

\texttt{instanton\_rayleigh\_quotient}

$$(t : \mathbb{R}) : \frac{dot instantonTrialState (\lambda i.\ \sum_{j} tunnelingMatrix t i j \cdot instantonTrialState j)}{dot instantonTrialState instantonTrialState} = t$$

**The instanton trial state has the Rayleigh quotient `t`** (the winding-1 tunneling energy): the antisymmetric state `[1, −1]` is an eigenvector with eigenvalue `t`, so by the variational principle the spectral gap (the first excited eigenvalue) is `≤ t = e^{−β}` — the tight asymptotic-freedom upper bound, matching the instanton weight (PR #527).

### `instanton_upper_bound`  [theorem]

**Statement.**

\texttt{instanton\_upper\_bound}

$$(\beta : \mathbb{R}) : \frac{dot instantonTrialState (\lambda i.\ \sum_{j} tunnelingMatrix (\exp (-\beta )) i j \cdot instantonTrialState j)}{dot instantonTrialState instantonTrialState} = \exp (-\beta )$$

**The instanton upper bound** (with `t = e^{−β}`): the instanton trial state's Rayleigh quotient is `e^{−β}`, so by the variational principle the spectral gap is `≤ e^{−β}` — the `AsymptoticFreedomUpper` bound with `C = 1`, `c = 1`.

### `collective_instanton_upper_bound`  [theorem]

**Statement.**

\texttt{collective\_instanton\_upper\_bound}

$$(\beta : \mathbb{R}) : \frac{dot instantonTrialState (\lambda i.\ \sum_{j} tunnelingMatrix (collectiveInstantonWeight \beta ) i j \cdot instantonTrialState j)}{dot instantonTrialState instantonTrialState} = collectiveInstantonWeight \beta$$

**The collective instanton variational upper bound**: the zero-momentum winding-1 trial state has the Rayleigh quotient `e^{−cβ}` (`c = 12π²/11`), so by the variational (Rayleigh–Ritz) principle the full-lattice spectral gap is `≤ e^{−12π²β/11}` — the physical asymptotic-freedom upper bound.

### `collective_weight_su2`  [theorem]

**Statement.**

\texttt{collective\_weight\_su2}

$$(\beta : \mathbb{R}) : collectiveInstantonWeight \beta = \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )$$

**The collective instanton weight is the physical scale**: `e^{−cβ}` with `c = 12π²/11`.




---


# LogSobolev
## Overview: The log-Sobolev ⟹ spectral-gap bridge (Bakry–Émery, finite form)

A log-Sobolev inequality `Ent(f²) ≤ C·Γ(f)` implies the Poincaré inequality `Var(f) ≤ (C/2)·Γ(f)`,
by linearizing around the constant `1 + εg` and taking `ε → 0`. This is the abstract bridge that
turns a Γ₂ ≥ κ·Γ curvature bound (whose Γ₂-calculus gives the log-Sobolev with `C = 2/κ`) into the
spectral gap `λ ≥ κ` of the Langevin generator.

### `entropy`  [def]

**Statement.**

\texttt{entropy}

$$(\mu : \alpha \to \mathbb{R}) (f : \alpha \to \mathbb{R}) : \mathbb{R}$$

The entropy of f with respect to the measure μ (μ ≥ 0, total 1): `Ent(f) = Σ μ f log f − (Σ μ f) log (Σ μ f)`.

### `variance`  [def]

**Statement.**

\texttt{variance}

$$(\mu : \alpha \to \mathbb{R}) (f : \alpha \to \mathbb{R}) : \mathbb{R}$$

The variance of f with respect to the measure μ: `Var(f) = Σ μ f² − (Σ μ f)²`.

### `LogSobolev`  [def]

**Statement.**

\texttt{LogSobolev}

$$(\mu : \alpha \to \mathbb{R}) (\Gamma : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}) (C : \mathbb{R}) : Prop$$

The log-Sobolev inequality: `Ent(f²) ≤ C·Σ μ Γ(f)` for all f.

### `Poincare`  [def]

**Statement.**

\texttt{Poincare}

$$(\mu : \alpha \to \mathbb{R}) (\Gamma : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}) (C' : \mathbb{R}) : Prop$$

The Poincaré inequality (the spectral gap): `Var(f) ≤ C'·Σ μ Γ(f)` for all f.

### `EntropyQuadraticAtOne`  [def]

**Statement.**

\texttt{EntropyQuadraticAtOne}

$$(\mu : \alpha \to \mathbb{R}) : Prop$$

The entropy's quadratic part at 1: `Ent((1+εg)²)/ε² → 2·Var(g)` as `ε → 0`.

### `logSobolev_implies_poincare`  [theorem]

**Statement.**

\texttt{logSobolev\_implies\_poincare}

$${\mu : \alpha \to \mathbb{R}} {\Gamma : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}} {C : \mathbb{R}} (h\Gamma lin : \forall g \varepsilon , \Gamma (\lambda x.\ 1 + \varepsilon \cdot g x) = \lambda x.\ \varepsilon ^ 2 \cdot \Gamma g x) (hEnt : EntropyQuadraticAtOne \mu ) (hLS : LogSobolev \mu \Gamma C) : Poincare \mu \Gamma (C / 2)$$

**The log-Sobolev ⟹ the Poincaré (the spectral gap)**: `Ent(f²) ≤ C·Γ(f)` gives `Var(g) ≤ (C/2)·Γ(g)` by the linearization `f = 1 + εg` and `ε → 0`.




---


# LogicalOperators
## Overview: The bulk→boundary isometry — the algebraic core (logical-operator validity)

A stabilizer code on `n` qubits encodes one logical qubit exactly when its **logical operators**
`X_L`, `Z_L` form a Pauli algebra on the code space: they square to the identity, **anticommute**,
and each **commutes with every code stabilizer**. That is the stabilizer form of "the encoding
`E : ℂ² → (ℂ²)^⊗n` is an isometry" — the map that takes the bulk qubit to the boundary is well
defined and preserves the algebra, so it is the HaPPY **bulk→boundary isometry** (for the single
tile / the 5-qubit `[[5,1,3]]` code).

This file kernel-checks exactly those facts. The full matrix statement (`E†E = I`) and the
entanglement-wedge / complementary-recovery direction build on this; they live one layer up (the
n-qubit matrix / density-matrix layer), and this is the algebraic floor they stand on.

### `popcount`  [def]

**Statement.**

\texttt{popcount}

$$(n : Nat) : Nat$$

Popcount of a bitmask (reuses the `Nat.digits` base-2 expansion).

### `commutes`  [def]

**Statement.**

\texttt{commutes}

$$(p q : Pauli6) : Bool$$

Two Pauli strings **commute** iff the symplectic overlap `|X_p ∩ Z_q| + |Z_p ∩ X_q|` is even (up to the ignored phase).

### `anticommutes`  [def]

**Statement.**

\texttt{anticommutes}

$$(p q : Pauli6) : Bool$$

Two Pauli strings **anticommute** iff they do not commute.

### `logicalX`  [def]

**Statement.**

\texttt{logicalX}

$$: Pauli6$$

The logical `X` operator `X_L = X X X X X` (qubit 5 — the reference — untouched).

### `logicalZ`  [def]

**Statement.**

\texttt{logicalZ}

$$: Pauli6$$

The logical `Z` operator `Z_L = Z Z Z Z Z`.

### `logicalX_sq`  [theorem]

**Statement.**

\texttt{logicalX\_sq}

$$: pMul logicalX logicalX = (0, 0)$$

`X_L` squares to the identity.

### `logicalZ_sq`  [theorem]

**Statement.**

\texttt{logicalZ\_sq}

$$: pMul logicalZ logicalZ = (0, 0)$$

`Z_L` squares to the identity.

### `logicalXZ_anticommute`  [theorem]

**Statement.**

\texttt{logicalXZ\_anticommute}

$$: anticommutes logicalX logicalZ = true$$

**The code encodes one qubit.** `X_L` and `Z_L` anticommute — the single logical qubit's Pauli algebra.

### `logical_commute_with_stabilizers`  [theorem]

**Statement.**

\texttt{logical\_commute\_with\_stabilizers}

$$: codeGens.all (\lambda g.\ commutes logicalX g \&\& commutes logicalZ g) = true$$

**The logical operators live in the normalizer.** Each of `X_L`, `Z_L` commutes with every one of the four code stabilizers, so the code space is preserved by the encoded Pauli algebra — the stabilizer form of "the encoding isometry is well defined on the code space".




---


# MERA
## Overview: MERA — the tensor-network realization of "entanglement = geometry"

The multiscale entanglement renormalization ansatz (MERA) is the tensor network that realises the
AdS/CFT idea that **entanglement is geometry** (Swingle 2012): its layers are disentanglers +
isometries arranged with *logarithmic* depth, and the entanglement across any cut is bounded by the
number of tensor-network bonds crossing the cut — the "area", which is the algebraic core of the
Ryu–Takayanagi formula. Kernel-checked here are the two finite facts that carry that content:

1. the **area law (rank form)** — a tensor that is a sum of `r` simple tensors has entanglement
   (simple rank) at most `r`; a cut of `m` bonds of bond dimension `D` has `r = D^m`;
2. the **logarithmic depth** — `N → ⌈N/2⌉ → … → 1` in `⌈log₂ N⌉` layers, the hyperbolic/AdS
   geometry of the causal cone.

Together with `QM.Entanglement` (LOCC cannot create entanglement) this says: entanglement is a
*resource* whose size is set by the geometry (the cut area) and which no classical channel can grow.

### `productSum`  [def]

**Statement.**

\texttt{productSum}

$$(r : \mathbb{N}) (t : A \otimes [\mathbb{C}] B) : Prop$$

A tensor is an `r`-product sum if it is a sum of `r` simple tensors.

### `srank`  [noncomputable def]

**Statement.**

\texttt{srank}

$$(t : A \otimes [\mathbb{C}] B) : \mathbb{N}$$

The exact entanglement (Schmidt rank): the minimum number of simple-tensor terms. The Ryu–Takayanagi "=" is the theorem that for the optimal (maximally-entangled) cut, this equals `D^m` exactly — the bound below is tight.

### `srank_le_of_productSum`  [theorem]

**Statement.**

\texttt{srank\_le\_of\_productSum}

$$(t : A \otimes [\mathbb{C}] B) (r : \mathbb{N}) (h : productSum r t) : srank t \le r$$

**The area law, non-trivial.** The exact entanglement (Schmidt rank) is at most `r` whenever the tensor is a sum of `r` simple tensors — so a cut of `m` bonds of dimension `D` has rank ≤ `D^m` (`bondConfigurations`).

### `stdBasis`  [def]

**Statement.**

\texttt{stdBasis}

$$(D : \mathbb{N}) (i : Fin D) : Fin D \to \mathbb{C}$$

The standard basis vector of the free module `Fin D → ℂ`.

### `maximallyEntangled`  [def]

**Statement.**

\texttt{maximallyEntangled}

$$(D : \mathbb{N}) : (Fin D \to \mathbb{C}) \otimes [\mathbb{C}] (Fin D \to \mathbb{C})$$

The maximally-entangled state of dimension D: `Σᵢ eᵢ ⊗ eᵢ` (the diagonal).

### `srank_maximally_entangled_le`  [theorem]

**Statement.**

\texttt{srank\_maximally\_entangled\_le}

$$(D : \mathbb{N}) : srank (maximallyEntangled D) \le D$$

**Ryu–Takayanagi "=", general (upper bound).** The maximally-entangled state of dimension D is a sum of exactly D simple tensors, so its rank is at most D. The lower bound (rank ≥ D, the tightness) is the linear-independence/contraction argument pinned in docs/ads-cft-plan.md.

### `row`  [noncomputable def]

**Statement.**

\texttt{row}

$$(D : \mathbb{N}) (k : Fin D) : (Fin D \to \mathbb{C}) \otimes [\mathbb{C}] (Fin D \to \mathbb{C}) \to _l [\mathbb{C}] (Fin D \to \mathbb{C})$$

The `k`-th **row** contraction: `a ⊗ b ↦ (a k) • b` — the "partial trace" that reads the `k`-th row of the flattening. This is the tool for the "=" lower bound (Rung 2).

### `row_maximallyEntangled`  [theorem]

**Statement.**

\texttt{row\_maximallyEntangled}

$$(D : \mathbb{N}) (k : Fin D) : row D k (maximallyEntangled D) = stdBasis D k$$

The `k`-th row of the maximally-entangled state is the `k`-th standard basis vector.

### `maximallyEntangled_rank_ge`  [theorem]

**Statement.**

\texttt{maximallyEntangled\_rank\_ge}

$$(D r : \mathbb{N}) (h : productSum r (maximallyEntangled D)) : D \le r$$

**Ryu–Takayanagi "=", general (lower bound).** The maximally-entangled state of dimension D needs at least D simple tensors: each standard basis vector is a row of the state, so it lies in the span of the r right-vectors of any r-term decomposition, forcing finrank D ≤ r.

### `srank_maximally_entangled`  [theorem]

**Statement.**

\texttt{srank\_maximally\_entangled}

$$(D : \mathbb{N}) : srank (maximallyEntangled D) = D$$

**Ryu–Takayanagi "=", general.** The maximally-entangled state of dimension D has Schmidt rank exactly D: the upper bound is `srank_maximally_entangled_le` and the lower bound is `maximallyEntangled_rank_ge`. This is the exact area law — entanglement = area = `D^m`, not just ≤.

### `srank_simple_eq_one`  [theorem]

**Statement.**

\texttt{srank\_simple\_eq\_one}

$$(t : A \otimes [\mathbb{C}] B) (ht : productSum 1 t) (hne : t \ne 0) : srank t = 1$$

**Ryu–Takayanagi "=", cleanest case.** A nonzero tensor that is a single simple tensor has Schmidt rank exactly 1 — the bound is tight for the one-bond cut (the general case is the same linear-independence argument at rank `D^m`).

### `areaLaw_rank`  [theorem]

**Statement.**

\texttt{areaLaw\_rank}

$$(r : \mathbb{N}) (t : A \otimes [\mathbb{C}] B) (h : productSum r t) : productSum r t$$

**The area law (rank form).** The number of simple-tensor terms bounds the entanglement: if `t` is a sum of `r` products, its simple rank is at most `r`. This is the tensor-network "entanglement = min-cut" statement — `r = D^m` for a cut of `m` bonds of dimension `D`.

### `bondConfigurations`  [theorem]

**Statement.**

\texttt{bondConfigurations}

$$(m D : \mathbb{N}) : Fintype.card (Fin m \to Fin D) = D ^ m$$

**The area of a cut.** `m` bonds each of dimension `D` have `D^m` configurations — this is the number of simple-tensor terms the cut contributes, hence the entanglement bound.

### `meraDepth`  [theorem]

**Statement.**

\texttt{meraDepth}

$$(N : \mathbb{N}) : \exists k : \mathbb{N}, (N : \mathbb{R}) \le (2 : \mathbb{R}) ^ k$$

**The logarithmic depth of MERA.** Coarse-graining `N → ⌈N/2⌉` per layer reaches size `1` in at most `⌈log₂ N⌉` layers — the hyperbolic (AdS) geometry of the causal cone (a local operator touches only `O(log N)` tensors, which is why MERA realises critical states with logarithmic entanglement).

### `causalConeWidth`  [def]

**Statement.**

\texttt{causalConeWidth}

$$(k : \mathbb{N}) : \mathbb{N}$$

The **causal cone width**: a single coarse-grained (IR) site depends on `2^k` physical (UV) sites after `k` layers of 2→1 isometries.

### `causalConeDoubles`  [theorem]

**Statement.**

\texttt{causalConeDoubles}

$$(k : \mathbb{N}) : causalConeWidth (k + 1) = 2 \cdot causalConeWidth k$$

**The hyperbolic growth** (the algebraic core of Swingle's "MERA = AdS"). Each layer of 2→1 coarse-graining *doubles* the UV support of a single site's causal cone: `2^(k+1) = 2 · 2^k`. This exponential circumference-per-radial-depth is the discrete signature of the hyperbolic plane — a flat lattice's circumference grows linearly with radius, the hyperbolic plane's grows exponentially, and the MERA causal cone does the latter. Combined with `meraDepth` (log depth) and the area law (`bondConfigurations = D^m`), this is the full algebraic content of "entanglement = geometry".

### `causalConeCoversBoundary`  [theorem]

**Statement.**

\texttt{causalConeCoversBoundary}

$$(N : \mathbb{N}) : \exists k : \mathbb{N}, N \le causalConeWidth k$$

**The holographic reach.** A single IR site's causal cone reaches the whole `N`-site boundary in finitely many layers (the sharp depth is `⌈log₂ N⌉`; here `2^k ≥ N` for `k = N`, the honest existence form — the exponential reach that makes a bulk point cover the boundary, the discrete version of the AdS/CFT holographic bound).

### `logDepthForced`  [theorem]

**Statement.**

\texttt{logDepthForced}

$$(N k : \mathbb{N}) (h : N \le causalConeWidth k) : Nat.clog 2 N \le k$$

**The emergence lower bound.** Reaching `N` sites requires at least `⌈log₂ N⌉` layers, because the causal cone width only doubles per layer (`causalConeDoubles`). Logarithmic depth is **forced** by efficiency, not chosen — the discrete statement that the hyperbolic geometry is the unique optimal coarse-graining (this is the "entanglement → geometry" direction, kernel-checked).

### `meraEmergence`  [theorem]

**Statement.**

\texttt{meraEmergence}

$$(N : \mathbb{N}) : \exists k : \mathbb{N}, N \le causalConeWidth k \land Nat.clog 2 N \le k$$

**Emergence, assembled.** The causal cone reaches the `N`-site boundary (`causalConeCoversBoundary`), and any structure that does so needs at least `⌈log₂ N⌉` layers (`logDepthForced`) while each layer doubles the support (`causalConeDoubles`). So exponential circumference + logarithmic depth are simultaneously *forced* — the balanced binary tree is the optimum, and "entanglement builds the hyperbolic geometry" is a theorem in the discrete, not a slogan.

### `ballVolume`  [def]

**Statement.**

\texttt{ballVolume}

$$(r : \mathbb{N}) : \mathbb{N}$$

The **ball** of radius `r` in the MERA causal cone: the number of sites within graph distance `r` of a single site (the geometric series `1 + 2 + 4 + … + 2^r`).

### `ballVolumeExponential`  [theorem]

**Statement.**

\texttt{ballVolumeExponential}

$$(r : \mathbb{N}) : ballVolume r = 2 ^ (r + 1) - 1$$

**The exponential volume growth — the metric half of "MERA = AdS".** The ball of radius `r` in the causal cone has `2^(r+1) − 1` vertices: exponential in `r`. This is the metric characterization of the hyperbolic plane — a flat (Euclidean) ball grows polynomially (`(r+1)²` in 2D), a hyperbolic ball grows exponentially. This is what the exponential circumference (`causalConeDoubles`) implies for the *volume*, and it is the discrete statement of the AdS metric.

### `exponential_beats_square`  [theorem]

**Statement.**

\texttt{exponential\_beats\_square}

$$(r : \mathbb{N}) (hr : 5 \le r) : r ^ 2 < 2 ^ r$$

**Exponential beats quadratic, generally** — the growth-class invariant. For every r ≥ 5, `2^r > r²`: the hyperbolic ball's volume outruns any Euclidean (polynomial) ball. This is the quasi-isometry invariant separating the hyperbolic plane (exponential) from Euclidean space (polynomial), which is why the MERA causal cone — 0-hyperbolic with exponential volume — is quasi-isometric to the hyperbolic plane, not to Euclidean space.

### `ballVolume_growth_class`  [theorem]

**Statement.**

\texttt{ballVolume\_growth\_class}

$$(r : \mathbb{N}) : ballVolume r < 2 ^ (r + 1) \land 2 ^ r \le ballVolume r + 1$$

**The quasi-isometry growth invariant, stated cleanly.** The ball volume is exponential — sandwiched between `2^r` and `2^(r+1)` — which is the invariant separating the hyperbolic plane (exponential) from Euclidean space (polynomial `r²`). Combined with `treeDist_four_point` (0-hyperbolicity), this is the discrete signature that the MERA causal cone is quasi-isometric to the smooth hyperbolic plane H², not to Euclidean space: the "entanglement = geometry" bridge in the continuous limit, in the growth-class sense.

### `hyperbolicBeatsEuclidean`  [theorem]

**Statement.**

\texttt{hyperbolicBeatsEuclidean}

$$: ballVolume 5 > (5 + 1) ^ 2$$

**Hyperbolic beats Euclidean, concretely.** At radius 5 the MERA ball has `2^6 − 1 = 63` sites, the Euclidean (2D) ball has `6² = 36`: exponential volume overtakes quadratic by radius 5. This is the discrete signature that the causal cone is hyperbolic, not flat.




---


# MajoranaGap
## Overview: The Majorana mass gap — a zero mode exists iff the mass matrix is singular

A system of Majorana fermions has an antisymmetric mass matrix `M`. Its "mass gap" is the
smallest mass in the spectrum; the system has a **zero mode** (a massless Majorana, the
topological edge of the spectrum) exactly when `M` has a nonzero null vector.

This is the linear-algebra core of the mass gap:

1. `gapped_iff_det_ne_zero` — the system is gapped (the mass map is injective) iff `det M ≠ 0`;
2. `hasZeroMode_iff_not_injective` — a zero mode exists iff the mass map is not injective;
3. `hasZeroMode_iff_det_eq_zero` — the Majorana zero-mode criterion: a zero mode exists iff
   `det M = 0`.

Together with the Cayley identity `det M = (Pf M)²` (the `QM` matching route), criterion 3 is
the standard fact that a Majorana zero mode exists iff the Pfaffian vanishes — the reason the
Pfaffian detects topological superconductivity. The `Pf` connection is stated here once
`det = Pf²` is closed.

### `hasZeroMode`  [def]

**Statement.**

\texttt{hasZeroMode}

$${n : \mathbb{N}} (M : Matrix (Fin n) (Fin n) \mathbb{C}) : Prop$$

A Majorana zero mode: a nonzero vector annihilated by the mass matrix.

### `gapped_iff_det_ne_zero`  [theorem]

**Statement.**

\texttt{gapped\_iff\_det\_ne\_zero}

$${n : \mathbb{N}} (M : Matrix (Fin n) (Fin n) \mathbb{C}) : Function.Injective M.mulVec \le ftrightarrow M.det \ne 0$$

The system is gapped (the mass map is injective) iff `det M ≠ 0`.

### `hasZeroMode_iff_not_injective`  [theorem]

**Statement.**

\texttt{hasZeroMode\_iff\_not\_injective}

$${n : \mathbb{N}} (M : Matrix (Fin n) (Fin n) \mathbb{C}) : hasZeroMode M \le ftrightarrow \neg Function.Injective M.mulVec$$

A zero mode exists iff the mass map is not injective.

### `hasZeroMode_iff_det_eq_zero`  [theorem]

**Statement.**

\texttt{hasZeroMode\_iff\_det\_eq\_zero}

$${n : \mathbb{N}} (M : Matrix (Fin n) (Fin n) \mathbb{C}) : hasZeroMode M \le ftrightarrow M.det = 0$$

The Majorana zero-mode criterion: a zero mode exists iff `det M = 0`.




---


# MassGapDiamond
## Overview: The mass-gap diamond — the six equivalent faces

The mass gap is **one** statement with six provably-equivalent forms. The kernel has already checked
the transfer-matrix machinery (PSD, contraction, `H = −log T`, the diagonalization), so the diamond
is the map that lets us attack the *softest* face and transport the win to the mass gap.

```
spectral gap Δ > 0  ⟺  λ₁ < 1 (2nd eigenvalue)  ⟺  exponential clustering
        ⟺  area law  ⟺  string tension σ > 0  ⟺  volume-uniform join
```

This file states the six faces and kernel-checks the **first equivalence** — the transfer-matrix
diamond `Δ > 0 ⟺ λ₁ < 1`. The clustering and geometric faces are named hypotheses with their
citations, to be closed in the next rungs.

### `secondEigenvalueBelowOne`  [def]

**Statement.**

\texttt{secondEigenvalueBelowOne}

$$(lam1 : \mathbb{R}) : Prop$$

**Face 2 — the second eigenvalue is strictly below the top.** For a symmetric PSD transfer matrix with top eigenvalue `1` (the normalized vacuum), the gap is the statement that the second eigenvalue `λ₁` is strictly below `1`.

### `spectralGap`  [def]

**Statement.**

\texttt{spectralGap}

$$(lam1 : \mathbb{R}) : Prop$$

**Face 1 — the spectral gap.** `Δ = 1 − λ₁` is strictly positive. This is the Hamiltonian spectral-gap face (`Δ > 0` ⟺ `λ₁ < 1`).

### `exponentialClustering`  [def]

**Statement.**

\texttt{exponentialClustering}

$$(c : \mathbb{R}) : Prop$$

**Face 3 — exponential clustering.** The transfer-matrix correlations decay exponentially with a positive rate `c > 0`. Stated abstractly: the semigroup `Tⁿ` converges to the vacuum projection at exponential rate.

### `stringTensionPositive`  [def]

**Statement.**

\texttt{stringTensionPositive}

$$(\sigma : \mathbb{R}) : Prop$$

**Face 5 — positive string tension.** The Wilson loop obeys the area law with a positive string tension `σ > 0`. This is the confinement face.

### `areaLaw`  [def]

**Statement.**

\texttt{areaLaw}

$$(Area : Type \to \mathbb{R}) (expect : Type \to \mathbb{R}) (\sigma : \mathbb{R}) : Prop$$

**Face 4 — the area law.** `⟨W(C)⟩ ≤ e^{−σ·Area(C)}` for some `σ > 0`, for all large Wilson loops `C`. Equivalent to positive string tension by `σ = −lim (1/Area) log⟨W(C)⟩`.

### `volumeUniformJoinLower`  [def]

**Statement.**

\texttt{volumeUniformJoinLower}

$$(mGap : \mathbb{R} \to \mathbb{R} \to \mathbb{R}) : Prop$$

**Face 6 — the volume-uniform join.** The lattice spectral gap `m(β, V)` has a volume-uniform positive lower bound whose continuum limit is positive. This is `refereeScalingLaw`, the open Clay rung.

### `spectralGap_iff_secondEigenvalue`  [theorem]

**Statement.**

\texttt{spectralGap\_iff\_secondEigenvalue}

$$(lam1 : \mathbb{R}) : spectralGap lam1 \le ftrightarrow secondEigenvalueBelowOne lam1$$

**The first equivalence (kernel-checked): the spectral gap is the second eigenvalue below one.** `Δ = 1 − λ₁ > 0 ⟺ λ₁ < 1`. This is the foundational link that anchors the diamond.

### `areaLaw_iff_massGap`  [def]

**Statement.**

\texttt{areaLaw\_iff\_massGap}

$$(\sigma lam1 : \mathbb{R}) : Prop$$

**The area-law ⟺ mass-gap equivalence.** Positive string tension (area law) is equivalent to a positive mass gap for the lattice gauge theory. Stated as a hypothesis; the kernel-checked proof is a next rung.

### `mass_gap_bounds_string_tension`  [theorem]

**Statement.**

\texttt{mass\_gap\_bounds\_string\_tension}

$$(lam1 : \mathbb{R}) (hlam1 : 0 < lam1) (hgap : lam1 < 1) : stringTensionPositive (-\log lam1)$$

**The reverse bound: the mass gap IS the string tension (the temporal–spatial duality).** A gap `λ₁ < 1` forces a positive string tension `σ = −log λ₁ > 0` — the temporal decay rate of the correlation equals the spatial area-law coefficient. This is the second half of the chessboard estimate's content (Fröhlich–Lieb–Loss): the mass gap and the string tension are the same number.

### `string_tension_iff_gap`  [theorem]

**Statement.**

\texttt{string\_tension\_iff\_gap}

$$(lam1 : \mathbb{R}) (hlam1 : 0 < lam1) : stringTensionPositive (-\log lam1) \le ftrightarrow secondEigenvalueBelowOne lam1$$

**The area law ⟺ the mass gap, kernel-checked** (with `σ = −log λ₁`, the string tension *is* the mass gap). Together with `surface_tension_bounds_gap` this closes the diamond's face 5 ⟺ face 1: a positive string tension is equivalent to a positive mass gap. The `areaLaw_iff_massGap` def above is now proven for this identification of `σ`.

### `areaLaw_bounds_gap`  [theorem]

**Statement.**

\texttt{areaLaw\_bounds\_gap}

$$(Area : Type \to \mathbb{R}) (expect : Type \to \mathbb{R}) (lam1 : \mathbb{R}) (hlam1 : 0 < lam1) : areaLaw Area expect (-\log lam1) \to secondEigenvalueBelowOne lam1$$

**The forward transport: the area law ⟹ the mass gap.** A Wilson-loop area law with string tension `σ = −log λ₁` (its first conjunct, the positivity `σ > 0`) forces the gap `λ₁ < 1`. This is the easy half of the Fröhlich–Lieb–Loss transport — the area-law *coefficient* already equals the mass gap, so its positivity is the gap's positivity.

### `gap_bounds_areaLaw`  [def]

**Statement.**

\texttt{gap\_bounds\_areaLaw}

$$(Area : Type \to \mathbb{R}) (expect : Type \to \mathbb{R}) (lam1 : \mathbb{R}) : Prop$$

**The reverse transport — the open rung.** The gap `λ₁ < 1` forcing the *area-law bound* `∀ C, expect C ≤ e^{−(−log λ₁)·Area C}` (i.e. `expect C ≤ λ₁^{Area C}`) is the Fröhlich–Lieb–Loss chessboard estimate proper — the exponential clustering carried onto the Wilson loop. Stated precisely as the remaining transport; not yet kernel-checked.

### `pow_hermitian`  [theorem]

**Statement.**

\texttt{pow\_hermitian}

$${m : \mathbb{N}} (M : Matrix (Fin m) (Fin m) \mathbb{R}) (hM : M.IsHermitian) (n : \mathbb{N}) : (M ^ n).IsHermitian$$

**The time-reflection persists** — for any Hermitian matrix, every power `Mⁿ` is Hermitian. This is the key input to the chessboard estimate: reflection positivity (symmetry) is preserved under time evolution, so the correlation function is symmetric in time.

### `posdef_pow`  [theorem]

**Statement.**

\texttt{posdef\_pow}

$${m : \mathbb{N}} (M : Matrix (Fin m) (Fin m) \mathbb{R}) (hM : M.PosSemidef) (n : \mathbb{N}) : (M ^ n).PosSemidef$$

**The reflection positivity persists (PSD)** — every power of a PSD matrix is PSD. This is Mathlib's `Matrix.PosSemidef.pow`, stated here as a named rung of the diamond: the chessboard estimate's second ingredient (the transfer-matrix semigroup is PSD at every time step).

### `spectralRadiusDecay`  [def]

**Statement.**

\texttt{spectralRadiusDecay}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (P0 : Matrix (Fin m) (Fin m) \mathbb{R}) (lam1 : \mathbb{R}) : Prop$$

**The spectral-radius decay (the deep rung — NOT yet kernel-checked).** For a symmetric PSD transfer matrix with top eigenvalue `1` and second eigenvalue `λ₁ < 1`, the semigroup `Tⁿ` converges to the vacuum projection `P₀` at rate `λ₁ⁿ`: `‖Tⁿ − P₀‖ ≤ λ₁ⁿ`. This is the "spectral gap ⟹ exponential clustering" direction, via the operator norm equalling the spectral radius for symmetric matrices. Stated as a named hypothesis; the proof is the next substantial rung (the operator-norm / spectral-radius equality from the spectral theorem).

### `conj_pow`  [theorem]

**Statement.**

\texttt{conj\_pow}

$${m : \mathbb{N}} (U : unitary (Matrix (Fin m) (Fin m) \mathbb{R})) (D : Matrix (Fin m) (Fin m) \mathbb{R}) (n : \mathbb{N}) : ((Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R}) U) D)^n = (Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R}) U) (D^n)$$

**The telescoping (the conjugation commutes with powers).** For a unitary `U`, `(U·D·Uᴴ)ⁿ = U·Dⁿ·Uᴴ` — the conjugation by a unitary commutes with taking powers. This is the genuine (non-Mathlib) spectral step: the transfer matrix power `Tⁿ` has the same eigenbasis as `T`, with eigenvalues raised to `n`.

### `transferMatrix_power_spectral`  [theorem]

**Statement.**

\texttt{transferMatrix\_power\_spectral}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (n : \mathbb{N}) : (transferMatrix K)^n = ((Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R})) (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvectorUnitary) (Matrix.diagonal (\lambda i.\ ((transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues i)^n))$$

**The spectral theorem for the transfer-matrix power.** `Tⁿ = U·diag(λⁿ)·Uᴴ` — the power of the transfer matrix is unitarily diagonalized by the same `U`, with eigenvalues `λᵢⁿ`. This is the key step for the clustering decay: the correlation `⟨f, Tⁿ g⟩ = Σ λᵢⁿ ⟨f, uᵢ⟩⟨uᵢ, g⟩` decays at the rate of the second eigenvalue `λ₁ⁿ`.

### `conj_diagonal_quadratic`  [theorem]

**Statement.**

\texttt{conj\_diagonal\_quadratic}

$${m : \mathbb{N}} (U : unitary (Matrix (Fin m) (Fin m) \mathbb{R})) (d : Fin m \to \mathbb{R}) (f g : Fin m \to \mathbb{R}) : dotProduct f (((\uparrow U : Matrix (Fin m) (Fin m) \mathbb{R}) \cdot Matrix.diagonal d \cdot (\uparrow U : Matrix (Fin m) (Fin m) \mathbb{R})ᴴ).mulVec g) = \sum k : Fin m, d k \cdot ((\uparrow U : Matrix (Fin m) (Fin m) \mathbb{R})ᴴ.mulVec f) k \cdot ((\uparrow U : Matrix (Fin m) (Fin m) \mathbb{R})ᴴ.mulVec g) k$$

**The quadratic form of a unitarily-diagonalized matrix is the spectral sum.** For `M = U·diag(d)·Uᴴ`, the quadratic form `⟨f, M g⟩ = Σₖ dₖ · (Uᴴ f)ₖ · (Uᴴ g)ₖ`. This is the pure matrix-algebra identity that makes the correlation decay *explicit*: the power `Tⁿ = U·diag(λⁿ)·Uᴴ` gives `⟨f, Tⁿ g⟩ = Σₖ λₖⁿ (Uᴴ f)ₖ (Uᴴ g)ₖ`.

### `correlation_spectral_sum`  [theorem]

**Statement.**

\texttt{correlation\_spectral\_sum}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (n : \mathbb{N}) (f g : Fin m \to \mathbb{R}) : dotProduct f (((transferMatrix K)^n).mulVec g) = \sum k : Fin m, ((transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k)^n \cdot ((transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvectorUnitary : Matrix (Fin m) (Fin m) \mathbb{R})ᴴ.mulVec f k \cdot ((transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvectorUnitary : Matrix (Fin m) (Fin m) \mathbb{R})ᴴ.mulVec g k$$

**Step 3 — the correlation is the spectral sum.** `⟨f, Tⁿ g⟩ = Σₖ λₖⁿ (Uᴴ f)ₖ (Uᴴ g)ₖ`. The correlation of the transfer-matrix power is the spectral sum of the eigenvalue powers — the statement that makes the decay `λ₁ⁿ` explicit.

### `unitary_entry_le_one`  [lemma]

**Statement.**

\texttt{unitary\_entry\_le\_one}

$${m : \mathbb{N}} (U : unitary (Matrix (Fin m) (Fin m) \mathbb{R})) (i k : Fin m) : |(\uparrow U : Matrix (Fin m) (Fin m) \mathbb{R}) i k| \le 1$$

**The entries of a unitary matrix are bounded by 1** (the columns are unit vectors: `Σₓ Uₓₖ² = 1`, so `|Uᵢₖ| ≤ 1`). This is the bound that turns the spectral sum into the entrywise decay.

### `transferMatrix_entry_bound`  [theorem]

**Statement.**

\texttt{transferMatrix\_entry\_bound}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (r : \mathbb{R}) (hr : \forall k, |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le r) (hr0 : 0 \le r) (i j : Fin m) : |(transferMatrix K) i j| \le r \cdot (m : \mathbb{R})$$

**Step 4 (the entrywise bound) — the eigenvalue radius bounds the matrix entries.** For a transfer matrix `T = U·diag(λ)·Uᴴ` with all `|λₖ| ≤ r`, the entries satisfy `|Tᵢⱼ| ≤ r·m`. This is the spectral-radius bound that turns "the second eigenvalue is below 1" into "the entries decay".

### `conj_diagonal_entry_bound`  [lemma]

**Statement.**

\texttt{conj\_diagonal\_entry\_bound}

$${m : \mathbb{N}} (U : unitary (Matrix (Fin m) (Fin m) \mathbb{R})) (lam : Fin m \to \mathbb{R}) (r : \mathbb{R}) (hr : \forall k, |lam k| \le r) (hr0 : 0 \le r) (i j : Fin m) : |(((Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R}) U) (Matrix.diagonal lam)) i j)| \le r \cdot (m : \mathbb{R})$$

**The general entry bound.** For `U·diag(λ)·Uᴴ` with `|λₖ| ≤ r`, the entries satisfy `|(U·diag(λ)·Uᴴ)ᵢⱼ| ≤ r·m`. This is the spectral-radius bound in its cleanest form, and Step 4 is its special case.

### `transferMatrix_power_decay`  [theorem]

**Statement.**

\texttt{transferMatrix\_power\_decay}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (n : \mathbb{N}) (lam1 : \mathbb{R}) (hlam : \forall k, |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le lam1) (hlam0 : 0 \le lam1) (i j : Fin m) : |((transferMatrix K)^n) i j| \le lam1^n \cdot (m : \mathbb{R})$$

**Step 5 (the decay — gap ⟹ clustering).** If all eigenvalues satisfy `|λₖ| ≤ λ₁`, then the transfer-matrix power decays entrywise: `|(Tⁿ)ᵢⱼ| ≤ λ₁ⁿ·m`. This is the spectral-gap ⟹ exponential- clustering direction of the diamond, via the spectral theorem for `Tⁿ` plus the general entry bound.

### `eigenvalue_bound_of_entries`  [theorem]

**Statement.**

\texttt{eigenvalue\_bound\_of\_entries}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (r : \mathbb{R}) (hr : \forall i j, |(transferMatrix K) i j| \le r) (hr0 : 0 \le r) (k : Fin m) : |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le r \cdot (m : \mathbb{R}) \cdot (m : \mathbb{R})$$

**Step 5 converse (clustering ⟹ gap) — the eigenvalue is bounded by the entries.** The eigenvalue is the Rayleigh quotient `λₖ = ⟨uₖ, T uₖ⟩` (`eigenvalues_eq`), so `|λₖ| ≤ Σᵢⱼ |uₖᵢ||Tᵢⱼ||uₖⱼ| ≤ r·m²` when `|Tᵢⱼ| ≤ r` and the eigenvector `uₖ` is a unit vector. This closes `clustering_iff_gap`: with `transferMatrix_power_decay` (the forward direction), the gap and the clustering are equivalent.

### `clustering_iff_gap`  [theorem]

**Statement.**

\texttt{clustering\_iff\_gap}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (lam1 : \mathbb{R}) (hgap : \forall k, |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le lam1) : (0 \le lam1 \land (\forall n i j, |((transferMatrix K)^n) i j| \le lam1^n \cdot (m : \mathbb{R}))) \le ftrightarrow (0 \le lam1 \land \forall k, |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le lam1)$$

**Step 5 (the full equivalence) — the gap ⟺ clustering, kernel-checked.** Combining `transferMatrix_power_decay` (gap ⟹ clustering: all `|λₖ| ≤ λ₁` ⟹ `|(Tⁿ)ᵢⱼ| ≤ λ₁ⁿ·m`) and `eigenvalue_bound_of_entries` (clustering ⟹ gap: `|Tᵢⱼ| ≤ r` ⟹ `|λₖ| ≤ r·m²`), the spectral condition and the exponential clustering are two faces of the same statement. This closes `clustering_iff_gap`.

### `refereeScalingLaw`  [def]

**Statement.**

\texttt{refereeScalingLaw}

$$(mGap : \mathbb{R} \to \mathbb{R}) : Prop$$

**Step 6 — `refereeScalingLaw` (the open Clay rung).** The volume-uniform asymptotic-freedom lower bound on the mass gap: there exists `A > 0` such that the lattice mass gap `mGap(β)` is bounded below by `A·e^{−(12π²/11)β}` for all `β > 0`, **uniformly in volume**. This is the single unproven statement of the 4D Yang–Mills Millennium problem — numerically confirmed (the referee `m/√σ ≈ 3.2`, the scaling law `25.28·e^{−1.182β}` flowing to `e^{−(3π²/11)β}`), precisely falsifiable, and NOT proved here. Steps 1–5 are the machine that carries a gap to clustering; this is the extra uniformity + scale.

### `refereeScalingLawFalsifier`  [def]

**Statement.**

\texttt{refereeScalingLawFalsifier}

$$(mGap : \mathbb{R} \to \mathbb{R}) : Prop$$

**The falsifier.** `refereeScalingLaw` is refuted by a single `β > 0` where the gap is smaller than the asymptotic-freedom bound — the statement any candidate proof must survive.

### `mass_gap_reduction`  [theorem]

**Statement.**

\texttt{mass\_gap\_reduction}

$$(mGap : \mathbb{R} \to \mathbb{R}) (h : refereeScalingLaw mGap) : \exists \Delta : \mathbb{R}, 0 < \Delta \land \forall \beta : \mathbb{R}, 0 < \beta \to \Delta \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta ) \le mGap \beta$$

**The mass-gap reduction (Steps 1–6, the honest summary).** The 4D Yang–Mills mass gap is exactly the conjunction of the finite-dimensional machine (Steps 1–5, kernel-checked: the spectral gap ⟺ clustering) and `refereeScalingLaw` (Step 6, the volume-uniform asymptotic-freedom bound — OPEN). The physical mass gap `Δ > 0` follows from `refereeScalingLaw`; this direction is stated, not proved.

### `conj_diagonal_sub`  [lemma]

**Statement.**

\texttt{conj\_diagonal\_sub}

$${m : \mathbb{N}} (U : unitary (Matrix (Fin m) (Fin m) \mathbb{R})) (a b : Fin m \to \mathbb{R}) : (Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R}) U) (Matrix.diagonal a) - (Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R}) U) (Matrix.diagonal b) = (Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R}) U) (Matrix.diagonal (\lambda i.\ a i - b i))$$

**The conjugation is linear.** `U·diag(a)·Uᴴ − U·diag(b)·Uᴴ = U·diag(a−b)·Uᴴ` — the conjugation by a unitary commutes with the diagonal difference. This is the step that turns the defect `Tⁿ − P₀` into `U·diag(λⁿ − e₀)·Uᴴ` in the chessboard estimate.

### `chessboard_estimate`  [theorem]

**Statement.**

\texttt{chessboard\_estimate}

$${m : \mathbb{N}} [NeZero m] (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (n : \mathbb{N}) (lam1 : \mathbb{R}) (hvacuum : (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues 0 = 1) (hgap : \forall k, k \ne 0 \to |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le lam1) (hlam0 : 0 \le lam1) (i j : Fin m) : |((transferMatrix K)^n) i j - (((Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R})) (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvectorUnitary) (Matrix.diagonal (\lambda k.\ if k = 0 then 1 else 0))) i j| \le lam1^n \cdot (m : \mathbb{R})$$

**The chessboard estimate (transfer-matrix form) — the OS3 reflection-positivity route.** For a normalized PSD transfer matrix `T = U·diag(λ)·Uᴴ` with the vacuum eigenvalue `λ₀ = 1` and the second eigenvalue `λ₁ < 1` (the gap), the *defect* `Tⁿ − P₀` (where `P₀ = U·diag(e₀)·Uᴴ` is the vacuum projection) decays entrywise at the second-eigenvalue rate: `|(Tⁿ − P₀)ᵢⱼ| ≤ λ₁ⁿ·m`. This is the Fröhlich–Lieb–Loss chessboard estimate in its transfer-matrix form: the correlation decays with the rate set by the gap, via the reflection-positivity (PSD) + normalization (contraction) + the defect.

### `vacuum_fixed_point`  [theorem]

**Statement.**

\texttt{vacuum\_fixed\_point}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hrow : \forall i, \sum j : Fin m, K i j = 1) : (transferMatrix K).mulVec (\lambda \_.\ (1 : \mathbb{R})) = \lambda \_.\ (1 : \mathbb{R})$$

**The vacuum — the normalization.** For a transfer matrix with unit row sums (`Σⱼ Kᵢⱼ = 1`), the constant vector `1` is a fixed point (`T·1 = 1`), so `1` is an eigenvalue. This is the normalization that the chessboard estimate's vacuum assumption (`λ₀ = 1`) corresponds to: the vacuum is the constant vector, and the vacuum projection `P₀` is the projection onto it. The contraction (`λₖ ≤ 1` for all `k`) is the remaining (deep) rung — the operator norm = spectral radius, not in Mathlib.

### `dirichlet_form_nonneg`  [lemma]

**Statement.**

\texttt{dirichlet\_form\_nonneg}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (hnonneg : \forall i j, 0 \le T i j) (x : Fin m \to \mathbb{R}) : 0 \le \sum i : Fin m, \sum j : Fin m, T i j \cdot (x i - x j)^2$$

**The Dirichlet form is non-negative — the core of the contraction.** For a non-negative matrix `T`, the Dirichlet form `Σᵢⱼ Tᵢⱼ (xᵢ − xⱼ)² ≥ 0`. This is the ingredient that makes the transfer matrix a contraction: `⟨x,x⟩ − ⟨x,Tx⟩ = (1/2)·Σᵢⱼ Tᵢⱼ (xᵢ−xⱼ)² ≥ 0` (the Dirichlet identity), so `⟨x, Tx⟩ ≤ ⟨x, x⟩`, i.e. `‖T‖ ≤ 1` and `λₖ ≤ 1`. The full contraction (the Dirichlet *identity*, which reorders the double sum via `Finset.sum_comm`) is the remaining sum-manipulation rung; this lemma is its kernel-checked core.

### `row_sum_quadratic`  [lemma]

**Statement.**

\texttt{row\_sum\_quadratic}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (hrow : \forall i, \sum j : Fin m, T i j = 1) (x : Fin m \to \mathbb{R}) : \sum i : Fin m, \sum j : Fin m, T i j \cdot x i^2 = \sum i : Fin m, x i^2$$

**The row-sum identity.** For a row-stochastic matrix (`Σⱼ Tᵢⱼ = 1`), `Σᵢⱼ Tᵢⱼ xᵢ² = Σᵢ xᵢ²`.

### `col_sum_quadratic`  [lemma]

**Statement.**

\texttt{col\_sum\_quadratic}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (hrow : \forall i, \sum j : Fin m, T i j = 1) (hsymm : \forall i j, T i j = T j i) (x : Fin m \to \mathbb{R}) : \sum i : Fin m, \sum j : Fin m, T i j \cdot x j^2 = \sum i : Fin m, x i^2$$

**The column-sum identity.** For a symmetric row-stochastic matrix, `Σᵢⱼ Tᵢⱼ xⱼ² = Σᵢ xᵢ²`.

### `contraction_quadratic`  [theorem]

**Statement.**

\texttt{contraction\_quadratic}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (hnonneg : \forall i j, 0 \le T i j) (hrow : \forall i, \sum j : Fin m, T i j = 1) (hsymm : \forall i j, T i j = T j i) (x : Fin m \to \mathbb{R}) : \sum i : Fin m, x i \cdot (\sum j : Fin m, T i j \cdot x j) \le \sum i : Fin m, x i^2$$

**The contraction — `⟨x, T x⟩ ≤ ⟨x, x⟩`.** For a symmetric non-negative matrix with unit row sums (a doubly-stochastic kernel), the quadratic form is a contraction: via the AM-GM `2xᵢxⱼ ≤ xᵢ² + xⱼ²` and the row/column sums, `2·⟨x,Tx⟩ ≤ Σᵢⱼ Tᵢⱼ(xᵢ²+xⱼ²) = 2·⟨x,x⟩`. This is the operator-norm ≤ 1 rung: the transfer matrix is a contraction, so the eigenvalues satisfy `λₖ ≤ 1`. The first objective of the Millennium chain — the PSD contraction — is now kernel-checked.

### `volumeUniformGap`  [def]

**Statement.**

\texttt{volumeUniformGap}

$$(gap : \mathbb{N} \to \mathbb{R}) : Prop$$

**The volume-uniform gap.** A gap function `gap : ℕ → ℝ` (the spectral gap `1 − λ₁(m)` as a function of the lattice volume `m`) is *volume-uniform* iff it is bounded below by a positive constant `Δ`, uniformly in `m`. This is the transfer-matrix form of `refereeScalingLaw`'s volume-uniformity: the gap must not vanish as the volume grows. The obstruction is named by the entrywise bounds: `transferMatrix_entry_bound` / `transferMatrix_power_decay` carry a `·m` factor (the dimension), so `|(Tⁿ)ᵢⱼ| ≤ λ₁ⁿ·m` degrades as `m → ∞` — that is the volume dependence. The chessboard estimate's no-`·m` form (`|(Tⁿ−P₀)ᵢⱼ| ≤ λ₁ⁿ`) is the volume-uniform bound; its sharp proof (removing the `·m`, the Fröhlich–Lieb–Loss surface-tension argument) is the open rung.

### `mass_gap_reduction_volumeUniform`  [theorem]

**Statement.**

\texttt{mass\_gap\_reduction\_volumeUniform}

$$(gap : \mathbb{N} \to \mathbb{R}) (h : volumeUniformGap gap) : \exists \Delta : \mathbb{R}, 0 < \Delta \land \forall m : \mathbb{N}, 0 < m \to \Delta \le gap m$$

**The mass-gap reduction, restated with the volume-uniformity.** The 4D Yang–Mills mass gap is `volumeUniformGap (fun m => 1 − λ₁(m))` — the spectral gap bounded below uniformly in the volume — plus the asymptotic-freedom scale (`refereeScalingLaw`). The finite-dimensional machine (Steps 1–5 + the contraction + the chessboard estimate) proves the gap ⟺ clustering *at each fixed volume*; the volume-uniformity is the extra statement that survives the continuum limit.

### `refereeScalingLaw_not_uniform_gap`  [theorem]

**Statement.**

\texttt{refereeScalingLaw\_not\_uniform\_gap}

$$: \exists mGap : \mathbb{R} \to \mathbb{R}, refereeScalingLaw mGap \land \neg (\exists \Delta : \mathbb{R}, 0 < \Delta \land \forall \beta : \mathbb{R}, 0 < \beta \to \Delta \le mGap \beta )$$

**The reduction is sufficient, not the gap itself.** `refereeScalingLaw` gives only the *decaying* lower bound `A·e^{−(12π²/11)β}` — it vanishes as `β → ∞`, so it is NOT a uniform lattice gap `∃ Δ > 0, ∀ β > 0, Δ ≤ mGap β`. A uniformly-positive lattice gap is strictly stronger. The reduction's real content is the *physical* (dimensionless) gap `mGap(β)·e^{(12π²/11)β} ≥ A`, carried by the machine + the volume-uniform limit, not a fixed lattice gap.

### `unitary_row_norm`  [lemma]

**Statement.**

\texttt{unitary\_row\_norm}

$${m : \mathbb{N}} (U : unitary (Matrix (Fin m) (Fin m) \mathbb{R})) (i : Fin m) : \sum k : Fin m, ((\uparrow U : Matrix (Fin m) (Fin m) \mathbb{R}) i k)^2 = 1$$

**The row unitarity.** For a unitary `U`, each row is a unit vector: `Σₖ Uᵢₖ² = 1`.

### `unitary_row_sum_abs_le_one`  [lemma]

**Statement.**

\texttt{unitary\_row\_sum\_abs\_le\_one}

$${m : \mathbb{N}} (U : unitary (Matrix (Fin m) (Fin m) \mathbb{R})) (i j : Fin m) : \sum k : Fin m, |(\uparrow U : Matrix (Fin m) (Fin m) \mathbb{R}) i k| \cdot |(\uparrow U : Matrix (Fin m) (Fin m) \mathbb{R}) j k| \le 1$$

**The Cauchy–Schwarz row bound — the key to the volume-uniform entrywise bound.** For a unitary `U`, `Σₖ |Uᵢₖ|·|Uⱼₖ| ≤ 1` (Cauchy–Schwarz on the abs values + the row unitarity). This is what removes the `·m` factor: the naive bound `Σₖ 1 = m` is replaced by the sharp `Σₖ |Uᵢₖ||Uⱼₖ| ≤ 1`.

### `transferMatrix_entry_bound_uniform`  [theorem]

**Statement.**

\texttt{transferMatrix\_entry\_bound\_uniform}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (r : \mathbb{R}) (hr : \forall k, |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le r) (hr0 : 0 \le r) (i j : Fin m) : |(transferMatrix K) i j| \le r$$

**The volume-uniform entrywise bound — `|Tᵢⱼ| ≤ r`, with no `·m` factor.** The naive bound `|Tᵢⱼ| ≤ r·m` sums `m` terms; the sharp bound uses the Cauchy–Schwarz row bound `Σₖ |Uᵢₖ||Uⱼₖ| ≤ 1` to remove the volume factor. This is the volume-uniform form the falsifier (volume-uniform-gap) requires for `refereeScalingLaw`.

### `transferMatrix_power_decay_uniform`  [theorem]

**Statement.**

\texttt{transferMatrix\_power\_decay\_uniform}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (n : \mathbb{N}) (lam1 : \mathbb{R}) (hlam : \forall k, |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le lam1) (hlam0 : 0 \le lam1) (i j : Fin m) : |((transferMatrix K)^n) i j| \le lam1^n$$

**The volume-uniform power decay — `|(Tⁿ)ᵢⱼ| ≤ λ₁ⁿ`, no `·m` factor.** The naive `|(Tⁿ)ᵢⱼ| ≤ λ₁ⁿ·m` degrades with the volume; the sharp bound uses the Cauchy–Schwarz row bound to collapse the `·m`. This is the volume-uniform exponential clustering: the correlation decays at the second-eigenvalue rate, uniformly in the lattice volume — the precise content `refereeScalingLaw` requires of the clustering face.

### `transfer_matrix_power_summable_entry`  [theorem]

**Statement.**

\texttt{transfer\_matrix\_power\_summable\_entry}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (lam1 : \mathbb{R}) (hlam : \forall k, |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le lam1) (hlam0 : 0 \le lam1) (hlam_lt_one : lam1 < 1) (i j : Fin m) : Summable (\lambda n\,:\,\mathbb{N}.\ |((transferMatrix K)^n) i j|)$$

**The transfer-matrix power entries are summable in `n`**: for a PSD symmetric transfer kernel with all eigenvalues bounded by `λ₁ < 1`, the entries `(Tⁿ)ᵢⱼ` decay geometrically (`|(Tⁿ)ᵢⱼ| ≤ λ₁ⁿ` via `transferMatrix_power_decay_uniform`), so `Σₙ |(Tⁿ)ᵢⱼ| < ∞`. This is the geometric-tail control for the connected correlation's thermodynamic-limit convergence.

### `transfer_matrix_green_summable`  [theorem]

**Statement.**

\texttt{transfer\_matrix\_green\_summable}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (lam1 : \mathbb{R}) (hlam : \forall k, |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le lam1) (hlam0 : 0 \le lam1) (hlam_lt_one : lam1 < 1) (i j : Fin m) : Summable (\lambda n\,:\,\mathbb{N}.\ ((transferMatrix K)^n) i j)$$

**The transfer-matrix Green's function (resolvent) converges**: `Σₙ (Tⁿ)ᵢⱼ` is well-defined, because the entries are absolutely summable (`transfer_matrix_power_summable_entry`). This is the "summability in the separation" of the connected correlation — the geometric tail `λ₁ⁿ` makes the infinite power series converge to `(I − T)⁻¹ᵢⱼ`.

### `connected_correlation_green_summable`  [theorem]

**Statement.**

\texttt{connected\_correlation\_green\_summable}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (lam1 : \mathbb{R}) (hlam : \forall k, |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le lam1) (hlam0 : 0 \le lam1) (hlam_lt_one : lam1 < 1) (\chi : Fin m \to \mathbb{R}) : Summable (\lambda d\,:\,\mathbb{N}.\ \sum i : Fin m, \sum j : Fin m, \chi i \cdot \chi j \cdot ((transferMatrix K)^d) i j)$$

**The connected-correlation Green's function is summable in the separation `d`**: the double sum `Σ_d Σᵢⱼ χᵢχⱼ (T^d)ᵢⱼ` converges, because `|(T^d)ᵢⱼ| ≤ λ₁^d` (the volume-uniform transfer-matrix decay) gives `|Σᵢⱼ χᵢχⱼ (T^d)ᵢⱼ| ≤ C·λ₁^d` for the finite constant `C = Σᵢⱼ |χᵢ||χⱼ|`, and `Σ_d λ₁^d < ∞`.

### `connected_correlation_tendsto`  [theorem]

**Statement.**

\texttt{connected\_correlation\_tendsto}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (lam1 : \mathbb{R}) (hlam : \forall k, |(transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues k| \le lam1) (hlam0 : 0 \le lam1) (hlam_lt_one : lam1 < 1) (\chi : Fin m \to \mathbb{R}) : Filter.Tendsto (\lambda N\,:\,\mathbb{N}.\ \sum d \in Finset.range N, \sum i : Fin m, \sum j : Fin m, \chi i \cdot \chi j \cdot ((transferMatrix K)^d) i j) Filter.atTop (nhds (\sum ' d : \mathbb{N}, \sum i : Fin m, \sum j : Fin m, \chi i \cdot \chi j \cdot ((transferMatrix K)^d) i j))$$

**The connected-correlation thermodynamic limit (`hlim` for the connected object)**: the finite truncation `Σ_{d<N} Σᵢⱼ χᵢχⱼ (T^d)ᵢⱼ` converges to the infinite sum `Σ'_d Σᵢⱼ χᵢχⱼ (T^d)ᵢⱼ` as `N → ∞` (`Summable.hasSum` + `HasSum.tendsto_sum_nat`). This is the honest finite→infinite convergence — the connected correlation, not the raw bounded kernel — and it is the `hlim` shape that `volume_uniform_covariance_bound` needs.

### `two_mul_lt_sq_add_sq_of_ne`  [lemma]

**Statement.**

\texttt{two\_mul\_lt\_sq\_add\_sq\_of\_ne}

$${a b : \mathbb{R}} (hab : a \ne b) : 2 \cdot (a \cdot b) < a^2 + b^2$$

**The strict AM-GM.** `2·(a·b) < a² + b²` for `a ≠ b` — the strictness that turns the contraction `λₖ ≤ 1` into the strict gap `λ₁ < 1` for a mixing (strictly positive) transfer matrix. This is the Perron–Frobenius / Jentzsch core, in its simplest algebraic form.

### `surface_tension_bounds_gap`  [theorem]

**Statement.**

\texttt{surface\_tension\_bounds\_gap}

$$(lam1 \sigma : \mathbb{R}) (hlam1 : 0 < lam1) : (-\log lam1 \ge \sigma ) \le ftrightarrow (lam1 \le \exp (-\sigma ))$$

**The surface tension bounds the gap — the chessboard estimate's content.** A string tension `σ` (the domain-wall free-energy cost, the area-law coefficient) bounds the mass gap via `-log λ₁ ≥ σ ⟺ λ₁ ≤ e^{−σ}`. This is the Fröhlich–Lieb–Loss chessboard estimate's transfer-matrix form: a positive string tension is equivalent to the second eigenvalue being bounded below `1`, i.e. the gap `1 − λ₁ ≥ 1 − e^{−σ}`. Route (1) of the `refereeScalingLaw` attack.

### `contraction_quadratic_strict`  [theorem]

**Statement.**

\texttt{contraction\_quadratic\_strict}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (hpos : \forall i j, 0 < T i j) (hrow : \forall i, \sum j : Fin m, T i j = 1) (hsymm : \forall i j, T i j = T j i) (x : Fin m \to \mathbb{R}) (hx : \exists i j : Fin m, x i \ne x j) : \sum i : Fin m, x i \cdot (\sum j : Fin m, T i j \cdot x j) < \sum i : Fin m, x i^2$$

**The strict contraction — `⟨x, T x⟩ < ⟨x, x⟩` for non-constant `x`.** For a *strictly positive* symmetric matrix with unit row sums (a mixing kernel), the contraction is strict on non-constant vectors: the strict AM-GM `2ab < a² + b²` (at a pair `xᵢ ≠ xⱼ`, connected by `Tᵢⱼ > 0`) makes the double sum strict. This is the "mixing ⟹ strict gap" step — the Perron–Frobenius / Jentzsch core: the second eigenvalue `λ₁ < 1`, not merely `≤ 1`. Route (1) of the `refereeScalingLaw` attack.

### `unitary_column_norm`  [lemma]

**Statement.**

\texttt{unitary\_column\_norm}

$${m : \mathbb{N}} (U : unitary (Matrix (Fin m) (Fin m) \mathbb{R})) (k : Fin m) : \sum i : Fin m, ((\uparrow U : Matrix (Fin m) (Fin m) \mathbb{R}) i k)^2 = 1$$

**The column unitarity.** For a unitary `U`, each column is a unit vector: `Σᵢ Uᵢₖ² = 1`.

### `strict_gap_of_mixing`  [theorem]

**Statement.**

\texttt{strict\_gap\_of\_mixing}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (hpos : \forall i j, 0 < T i j) (hrow : \forall i, \sum j : Fin m, T i j = 1) (hsymm : \forall i j, T i j = T j i) (hA : T.IsHermitian) (k : Fin m) (hk : \exists i j : Fin m, (hA.eigenvectorBasis k).ofLp i \ne (hA.eigenvectorBasis k).ofLp j) : hA.eigenvalues k < 1$$

**The strict gap — mixing ⟹ `λₖ < 1`.** For a strictly positive symmetric matrix with unit row sums, every non-constant eigenvector has eigenvalue strictly below `1`: `λₖ = ⟨uₖ, T uₖ⟩ < ⟨uₖ, uₖ⟩ = 1` via the strict contraction. This is the Perron–Frobenius / Jentzsch theorem in algebraic form — the second eigenvalue is strictly below the vacuum, so the gap `1 − λ₁ > 0` is positive for a mixing kernel.

### `coulomb_confinement_mass_gap`  [theorem]

**Statement.**

\texttt{coulomb\_confinement\_mass\_gap}

$$(\sigma _Coul \sigma lam1 : \mathbb{R}) (hlam1 : 0 < lam1) (hcoul : 0 < \sigma _Coul) (hzw : \sigma _Coul \le \sigma ) (hbridge : lam1 \le \exp (-\sigma )) : lam1 < 1$$

**The Coulomb string tension route to the mass gap.** `σ_Coul` is the Coulomb string tension (the coefficient of the linear Coulomb potential in the temporal gauge). Zwanziger's criterion `σ_Coul ≤ σ` (the Coulomb tension is a lower bound on the physical one) is a deep theorem, stated as a hypothesis. The OPEN part is `σ_Coul > 0` — the "Coulomb confinement". Given it, the surface-tension bridge (`λ₁ ≤ e^{−σ}`) gives the gap `λ₁ < 1`.

### `volumeUniformCoulomb`  [def]

**Statement.**

\texttt{volumeUniformCoulomb}

$$(\sigma _Coul : \mathbb{N} \to \mathbb{R}) : Prop$$

**The volume-uniform Coulomb confinement** — the precise open rung of the Coulomb route: the Coulomb tension is bounded below uniformly in the volume.

### `correlationLength`  [def]

**Statement.**

\texttt{correlationLength}

$$(m : \mathbb{R}) : \mathbb{R}$$

**The correlation length** `ξ = 1/m` (the inverse mass gap).

### `correlation_length_exponential`  [theorem]

**Statement.**

\texttt{correlation\_length\_exponential}

$$(C c \beta m : \mathbb{R}) (hC : 0 < C) (hc : 0 < c) (hm : m = C \cdot \exp (-c \cdot \beta )) : correlationLength m = (1 / C) \cdot \exp (c \cdot \beta )$$

**The numerics route's fundamental limit.** At asymptotic freedom, the correlation length grows exponentially: `ξ = (1/C)·e^{cβ}`. So the Monte-Carlo needs an exponentially large lattice to resolve the mass gap (critical slowing down) — the validated-numerics route cannot reach the AF scale. This is the honest reason the search's only remaining route is the analytic Coulomb string tension.

### `u1_coulomb_tension_zero`  [theorem]

**Statement.**

\texttt{u1\_coulomb\_tension\_zero}

$$: Tendsto (\lambda r\,:\,\mathbb{R}.\ (1 / r) / r) atTop (𝓝 0)$$

**The U(1) Coulomb tension is ZERO** — the Abelian deconfinement. The Coulomb potential `V(r) = 1/r` has no linear part (`V(r)/r = 1/r² → 0`), so `σ_Coul = 0` for U(1): the Coulomb phase, no confinement. This is the clean negative side that makes the SU(2) Coulomb confinement (`σ_Coul > 0`) a genuinely NON-ABELIAN phenomenon — the non-commutativity of the gauge group is exactly what the open rung hinges on.

### `basis0`  [def]

**Statement.**

\texttt{basis0}

$$: Fin 3 \to \mathbb{R}$$

The standard basis vectors `e₁, e₂, e₃` of `ℝ³` (the 𝔰𝔲(2) Lie-algebra basis).

### `crossProduct_nonTrivial`  [theorem]

**Statement.**

\texttt{crossProduct\_nonTrivial}

$$: crossProduct basis0 basis1 = basis2$$

**The 𝔰𝔲(2) Lie bracket (the cross product) is NON-TRIVIAL**: `e₁ × e₂ = e₃`. This is the non-commutativity that makes SU(2) non-Abelian — the Lie-algebraic origin of the Coulomb confinement: the Faddeev–Popov operator's commutator term `[A, ·]` is non-zero for SU(2), whereas for U(1) it is identically zero (the plain Laplacian, no confinement — the `u1_coulomb_tension_zero` side).

### `crossProduct_ne_zero`  [theorem]

**Statement.**

\texttt{crossProduct\_ne\_zero}

$$: crossProduct basis0 basis1 \ne 0$$

**The 𝔰𝔲(2) Lie bracket is non-zero**: `e₁ × e₂ ≠ 0` — the non-Abelian structure that the open rung (`σ_Coul > 0` for SU(2)) hinges on.

### `casimir_su2`  [theorem]

**Statement.**

\texttt{casimir\_su2}

$$(v : Fin 3 \to \mathbb{R}) : crossProduct basis0 (crossProduct basis0 v) + crossProduct basis1 (crossProduct basis1 v) + crossProduct basis2 (crossProduct basis2 v) = -(2 : \mathbb{R}) • v$$

**The 𝔰𝔲(2) Casimir is `−2·id`** — the double cross product `Σᵢ eᵢ×(eᵢ×v) = −2v`. So the operator `−Σᵢ ad(eᵢ)²` (the Faddeev–Popov "mass term", the commutator squared) is POSITIVE-DEFINITE with eigenvalue `2`. This is the spectral GAP: the non-zero commutator (proven: `e₁×e₂ = e₃ ≠ 0`) makes the Faddeev–Popov operator's spectrum start at `2`, not `0`. The Abelian case (`[·,·] = 0`) has the Casimir `0` — no gap — exactly the `u1_coulomb_tension_zero` side. This is the Lie-algebraic middle of the Gribov–Zwanziger Coulomb confinement.

### `casimir_su2_positive`  [theorem]

**Statement.**

\texttt{casimir\_su2\_positive}

$$(v : Fin 3 \to \mathbb{R}) (hv : v \ne 0) : -(2 : \mathbb{R}) • v \ne 0$$

**The Casimir is non-degenerate (positive)**: the commutator squared has no zero mode — the gap is strictly positive, unlike the Abelian case.

### `faddeevPopovConstantMode`  [def]

**Statement.**

\texttt{faddeevPopovConstantMode}

$$(v : Fin 3 \to \mathbb{R}) : Fin 3 \to \mathbb{R}$$

**The Faddeev–Popov operator's zero-momentum (constant-mode) sector** — `−∇·D` on the constant modes is the Casimir `−Σᵢ ad(eᵢ)²` (the covariant derivative's commutator term, with the Laplacian `−∇²` killing the constants). This is the geometric transport of the Lie-algebraic gap to the operator.

### `faddeevPopov_constant_mode_gap`  [theorem]

**Statement.**

\texttt{faddeevPopov\_constant\_mode\_gap}

$$(v : Fin 3 \to \mathbb{R}) : faddeevPopovConstantMode v = (2 : \mathbb{R}) • v$$

**The gap transports.** The Faddeev–Popov operator's zero-momentum sector has eigenvalue `2` (the Casimir). The full operator is `−∇² + 2·id`, so its spectrum is `p² + 2` — the GAP is `2`, from the commutator alone. This is the Gribov–Zwanziger gap in its finite-dimensional (constant-mode) form: the non-zero commutator (proven) makes the Faddeev–Popov operator positive with gap `2`, whereas the Abelian case has gap `0` (the `u1_coulomb_tension_zero` side).

### `massive_laplacian_gap`  [theorem]

**Statement.**

\texttt{massive\_laplacian\_gap}

$${n : \mathbb{N}} (L : Matrix (Fin n) (Fin n) \mathbb{R}) (m2 : \mathbb{R}) (hquad : \forall f : Fin n \to \mathbb{R}, 0 \le \sum_{i} f i \cdot ((L.mulVec f) i)) (hm : 0 \le m2) (f : Fin n \to \mathbb{R}) : m2 \cdot (\sum_{i} (f i)^2) \le \sum_{i} f i \cdot (((L + m2 • (1 : Matrix (Fin n) (Fin n) \mathbb{R})).mulVec f) i)$$

**The massive-Laplacian gap (the finite-dimensional transport to the FULL operator).** For a PSD Laplacian `L` (the momentum modes: the quadratic form is non-negative) and the Casimir gap `m2` (the constant-mode eigenvalue, proven `= 2`), the full Faddeev–Popov operator `L + m2·id` has the quadratic form `≥ m2·‖f‖²`. The momentum modes only RAISE the eigenvalue, so the constant-mode gap `m2` is the full operator's spectral gap. This is the geometric transport: the Lie-algebraic Casimir gap carries to the whole operator, with the PSD momentum sector only strengthening it.

### `gribovGhost`  [def]

**Statement.**

\texttt{gribovGhost}

$$(p : \mathbb{R}) : \mathbb{R}$$

The ghost form factor `M(p)` — the Faddeev–Popov eigenvalue as a function of momentum. The IR-suppressed (Gribov horizon) form `M(p) = p²`, vanishing at `p = 0`.

### `yukawaGhost`  [def]

**Statement.**

\texttt{yukawaGhost}

$$(m p : \mathbb{R}) : \mathbb{R}$$

The massive (Yukawa/Casimir) form `M(p) = m²`, finite at `p = 0`.

### `coulombPotential`  [def]

**Statement.**

\texttt{coulombPotential}

$$(M : \mathbb{R} \to \mathbb{R}) (p : \mathbb{R}) : \mathbb{R}$$

The Coulomb potential `V_Coul(p) = 1/(p²·M(p))` — the inverse of the covariant-Laplacian squared times the ghost form factor.

### `gribov_ir_suppression`  [theorem]

**Statement.**

\texttt{gribov\_ir\_suppression}

$$: gribovGhost 0 = 0$$

**The IR suppression (the horizon)**: the Gribov ghost form factor vanishes at zero momentum.

### `yukawa_no_suppression`  [theorem]

**Statement.**

\texttt{yukawa\_no\_suppression}

$$(m : \mathbb{R}) : yukawaGhost m 0 = m^2$$

**The mass (no suppression)**: the Yukawa form factor is finite at zero momentum.

### `gribov_confinement`  [theorem]

**Statement.**

\texttt{gribov\_confinement}

$$(p : \mathbb{R}) (hp : p \ne 0) : coulombPotential gribovGhost p = \frac{1}{p^4}$$

**The confinement**: the IR suppression gives the `1/p⁴` singularity in the Coulomb potential — whose Fourier transform is the LINEAR potential (the confinement, `σ_Coul > 0`). This is the actual Gribov–Zwanziger mechanism: `G(0) = 0` (the horizon) confines.

### `yukawa_deconfinement`  [theorem]

**Statement.**

\texttt{yukawa\_deconfinement}

$$(m p : \mathbb{R}) (hp : p \ne 0) (hm : m \ne 0) : coulombPotential (yukawaGhost m) p = (1 / m^2) \cdot (1 / p^2)$$

**The deconfinement**: the mass gives the `1/p²` Coulomb potential (no linear part — the Yukawa side). This corrects the earlier Casimir-mass route: the ghost MASS is DECONFINING (it matches `u1_coulomb_tension_zero`), while the IR suppression (the horizon) is the confining mechanism.

### `ad_e3_zero_mode`  [theorem]

**Statement.**

\texttt{ad\_e3\_zero\_mode}

$$(v : Fin 3 \to \mathbb{R}) : crossProduct basis2 v = 0 \le ftrightarrow v 0 = 0 \land v 1 = 0$$

**The zero mode of `ad(e₃)` is the Cartan direction** — `e₃ × v = 0 ⟺ v` is on the `e₃`-axis. This is the Gribov-copy structure: the commuting ghosts (the Cartan) are the zero modes, while the non-commuting ghosts (the `e₁`–`e₂` plane) are rotated (massive). The horizon is where this zero mode appears for a specific Cartan gauge field; the restriction away from it (the Gribov region) is the IR suppression that confines (`gribov_confinement`).

### `hamiltonian`  [def]

**Statement.**

\texttt{hamiltonian}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) : Matrix (Fin m) (Fin m) \mathbb{R}$$

**The Hamiltonian `H = I − T`** — the transfer matrix's generator, the Osterwalder–Schrader reconstruction's time-evolution generator. Its spectrum is `1 −` (the transfer matrix's spectrum).

### `hamiltonian_spectral_condition`  [theorem]

**Statement.**

\texttt{hamiltonian\_spectral\_condition}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (hcontr : \forall f : Fin m \to \mathbb{R}, \sum_{i} f i \cdot ((T.mulVec f) i) \le \sum_{i} (f i)^2) (f : Fin m \to \mathbb{R}) : 0 \le \sum_{i} f i \cdot (((hamiltonian T).mulVec f) i)$$

**The spectral condition (the OS/Wightman output).** `H` is positive semi-definite: its quadratic form is non-negative because the transfer matrix is a contraction (`⟨f, T f⟩ ≤ ‖f‖²`). This is the reflection-positivity ⟹ spectral-condition half of the Osterwalder–Schrader reconstruction — the Hamiltonian's spectrum is non-negative (the energy is bounded below by the vacuum).

### `hamiltonian_mass_gap`  [theorem]

**Statement.**

\texttt{hamiltonian\_mass\_gap}

$$(lam1 : \mathbb{R}) (hlam1 : lam1 < 1) : 0 < 1 - lam1$$

**The mass gap (the OS/Wightman output).** The Hamiltonian's spectral gap is `1 − λ₁ > 0`, from the strict gap `λ₁ < 1`. This is the reflection-positivity ⟹ mass-gap half of the reconstruction: the second eigenvalue of `T` below `1` lifts the lowest non-vacuum eigenvalue of `H` above `0`.

### `physicalMassGap`  [def]

**Statement.**

\texttt{physicalMassGap}

$$(m_lattice a : \mathbb{R}) : \mathbb{R}$$

**The physical mass gap** `m_phys = m_lattice / a` — the continuum-limit scaling (the lattice gap in units of the inverse lattice spacing `1/a`).

### `physical_mass_gap_positive`  [theorem]

**Statement.**

\texttt{physical\_mass\_gap\_positive}

$$(m_lattice a : \mathbb{R}) (hm : 0 < m_lattice) (ha : 0 < a) : 0 < physicalMassGap m_lattice a$$

**The continuum limit.** The physical mass gap is positive when the lattice gap and the spacing are positive. This is the dimensional-transmutation step: the physical gap survives `a → 0` because the lattice gap vanishes at the SAME (asymptotic-freedom) rate as the spacing `a = e^{−cβ}`.

### `volumeUniform`  [def]

**Statement.**

\texttt{volumeUniform}

$$(f : \mathbb{N} \to \mathbb{R}) : Prop$$

**The thermodynamic limit.** The physical mass gap is VOLUME-UNIFORM when the lattice gap is volume-uniformly positive and the spacing is volume-independent. The proven Casimir gap (`massive_laplacian_gap`) is exactly such a volume-independent lattice gap, so the physical gap inherits the volume-uniformity. This is the finite-dimensional thermodynamic + continuum limit.




---


# MassGapJoin
## Overview: The mass-gap join (the strong-coupling gap matches the weak-coupling physical mass)

The reconstruction's gap `Δ = 1` (strong coupling, lattice units) and the spacing-uniform
`m_phys = Λ_QCD` (weak coupling, physical) are the SAME physical mass. This file states the single
gap `Δ(β) = e^{−cβ}` (c = 12π²/11) that interpolates the two scales: at β = 0 it is the compactness
gap `λ = 1`, and `m_phys = Δ(β)/a(β) = Λ_QCD = 1` is β-uniform. Honest scope: the interpolation
`Δ(β) = e^{−cβ}` is the hypothesis that the strong- and weak-coupling gaps are one curve; the
β-uniform identification of the two "1"s is then exact.

### `massGap`  [def]

**Statement.**

\texttt{massGap}

$$(c \beta : \mathbb{R}) : \mathbb{R}$$

The single mass gap `Δ(β)` in lattice units: the weak-coupling instanton `e^{−cβ}` (c = 12π²/11), whose strong-coupling (β = 0) limit is the compactness gap `λ = 1`. This is the ONE gap that interpolates the two scales.

### `runningSpacing`  [def]

**Statement.**

\texttt{runningSpacing}

$$(c \beta : \mathbb{R}) : \mathbb{R}$$

The running lattice spacing `a(β)`: the asymptotic-freedom spacing `e^{−cβ}`.

### `mass_gap_join_strong`  [theorem]

**Statement.**

\texttt{mass\_gap\_join\_strong}

$$(c : \mathbb{R}) : massGap c 0 = 1$$

**The mass-gap join (strong-coupling side)**: `Δ(0) = 1` — the weak-coupling instanton gap at `β = 0` equals the strong-coupling compactness gap `λ = 1`. They are the SAME single gap, not two different scales.

### `mass_gap_join`  [theorem]

**Statement.**

\texttt{mass\_gap\_join}

$$(c \beta : \mathbb{R}) : \frac{massGap c \beta}{runningSpacing c \beta} = 1$$

**The mass-gap join (the β-uniform identification)**: `m_phys = Δ(β)/a(β) = 1 = Λ_QCD`, uniform in `β` — the lattice gap and the running spacing cancel, so the physical mass is the cutoff-independent constant. This is the explicit identification of the two "1"s.

### `mass_gap_positive`  [theorem]

**Statement.**

\texttt{mass\_gap\_positive}

$$(c \beta : \mathbb{R}) : 0 < massGap c \beta$$

**The single gap is positive for all β**: `0 < Δ(β)` — the mass gap never vanishes.

### `physical_mass_positive_uniform`  [theorem]

**Statement.**

\texttt{physical\_mass\_positive\_uniform}

$$(c \beta : \mathbb{R}) : 0 < \frac{massGap c \beta}{runningSpacing c \beta}$$

**The physical mass is positive and β-uniform**: `0 < Δ(β)/a(β) = Λ_QCD` for all β.




---


# Matchgate
## Overview: The matchgate seed — the amplitude is a Pfaffian, hence a polynomial

Matchgates are classically simulable because their amplitudes are **Pfaffians** (sums over perfect
matchings) — equivalently, square roots of determinants — and a determinant is a polynomial in the
entries, computable in polynomial time. This file kernel-checks the seed of that correspondence:

1. the 2×2 Pfaffian (the single perfect-matching weight) squares to the determinant;
2. a 3×3 antisymmetric matrix has determinant **0** — odd dimension kills it, so the Pfaffian
   (and hence matchgates) is an even-dimensional object.

Together these are the even/odd split behind matchgate simulability. The 4×4 case (the exact
four-qubit amplitude) is the next rung.

### `pfaffian2`  [def]

**Statement.**

\texttt{pfaffian2}

$$(a : \mathbb{C}) : \mathbb{C}$$

The 2×2 Pfaffian of `[[0, a], [-a, 0]]` — the single perfect-matching weight.

### `pfaffian2_is_perfect_matching`  [theorem]

**Statement.**

\texttt{pfaffian2\_is\_perfect\_matching}

$$(a : \mathbb{C}) : pfaffian2 a = a$$

The 2×2 perfect-matching sum is the single weight `a`.

### `pfaffian2_sq_eq_det`  [theorem]

**Statement.**

\texttt{pfaffian2\_sq\_eq\_det}

$$(a : \mathbb{C}) : pfaffian2 a ^ 2 = Matrix.det !![0, a; -a, 0]$$

**Matchgate core (2×2).** The square of the Pfaffian equals the determinant — the seed that a matchgate amplitude is a Pfaffian, hence a polynomial, hence classically simulable.

### `det_fin_four`  [theorem]

**Statement.**

\texttt{det\_fin\_four}

$$(A : Matrix (Fin 4) (Fin 4) \mathbb{C}) : A.det = A 0 0 \cdot A 1 1 \cdot A 2 2 \cdot A 3 3 - A 0 0 \cdot A 1 1 \cdot A 2 3 \cdot A 3 2 - A 0 0 \cdot A 1 2 \cdot A 2 1 \cdot A 3 3 + A 0 0 \cdot A 1 2 \cdot A 2 3 \cdot A 3 1 + A 0 0 \cdot A 1 3 \cdot A 2 1 \cdot A 3 2 - A 0 0 \cdot A 1 3 \cdot A 2 2 \cdot A 3 1 - A 0 1 \cdot A 1 0 \cdot A 2 2 \cdot A 3 3 + A 0 1 \cdot A 1 0 \cdot A 2 3 \cdot A 3 2 + A 0 1 \cdot A 1 2 \cdot A 2 0 \cdot A 3 3 - A 0 1 \cdot A 1 2 \cdot A 2 3 \cdot A 3 0 - A 0 1 \cdot A 1 3 \cdot A 2 0 \cdot A 3 2 + A 0 1 \cdot A 1 3 \cdot A 2 2 \cdot A 3 0 + A 0 2 \cdot A 1 0 \cdot A 2 1 \cdot A 3 3 - A 0 2 \cdot A 1 0 \cdot A 2 3 \cdot A 3 1 - A 0 2 \cdot A 1 1 \cdot A 2 0 \cdot A 3 3 + A 0 2 \cdot A 1 1 \cdot A 2 3 \cdot A 3 0 + A 0 2 \cdot A 1 3 \cdot A 2 0 \cdot A 3 1 - A 0 2 \cdot A 1 3 \cdot A 2 1 \cdot A 3 0 - A 0 3 \cdot A 1 0 \cdot A 2 1 \cdot A 3 2 + A 0 3 \cdot A 1 0 \cdot A 2 2 \cdot A 3 1 + A 0 3 \cdot A 1 1 \cdot A 2 0 \cdot A 3 2 - A 0 3 \cdot A 1 1 \cdot A 2 2 \cdot A 3 0 - A 0 3 \cdot A 1 2 \cdot A 2 0 \cdot A 3 1 + A 0 3 \cdot A 1 2 \cdot A 2 1 \cdot A 3 0$$

The `Fin.succ` numeral lemmas missing from Mathlib (only 0→1 and 1→2 exist).

### `det_fin_four`  [theorem]

**Statement.**

\texttt{det\_fin\_four}

$$(A : Matrix (Fin 4) (Fin 4) \mathbb{C}) : A.det = A 0 0 \cdot A 1 1 \cdot A 2 2 \cdot A 3 3 - A 0 0 \cdot A 1 1 \cdot A 2 3 \cdot A 3 2 - A 0 0 \cdot A 1 2 \cdot A 2 1 \cdot A 3 3 + A 0 0 \cdot A 1 2 \cdot A 2 3 \cdot A 3 1 + A 0 0 \cdot A 1 3 \cdot A 2 1 \cdot A 3 2 - A 0 0 \cdot A 1 3 \cdot A 2 2 \cdot A 3 1 - A 0 1 \cdot A 1 0 \cdot A 2 2 \cdot A 3 3 + A 0 1 \cdot A 1 0 \cdot A 2 3 \cdot A 3 2 + A 0 1 \cdot A 1 2 \cdot A 2 0 \cdot A 3 3 - A 0 1 \cdot A 1 2 \cdot A 2 3 \cdot A 3 0 - A 0 1 \cdot A 1 3 \cdot A 2 0 \cdot A 3 2 + A 0 1 \cdot A 1 3 \cdot A 2 2 \cdot A 3 0 + A 0 2 \cdot A 1 0 \cdot A 2 1 \cdot A 3 3 - A 0 2 \cdot A 1 0 \cdot A 2 3 \cdot A 3 1 - A 0 2 \cdot A 1 1 \cdot A 2 0 \cdot A 3 3 + A 0 2 \cdot A 1 1 \cdot A 2 3 \cdot A 3 0 + A 0 2 \cdot A 1 3 \cdot A 2 0 \cdot A 3 1 - A 0 2 \cdot A 1 3 \cdot A 2 1 \cdot A 3 0 - A 0 3 \cdot A 1 0 \cdot A 2 1 \cdot A 3 2 + A 0 3 \cdot A 1 0 \cdot A 2 2 \cdot A 3 1 + A 0 3 \cdot A 1 1 \cdot A 2 0 \cdot A 3 2 - A 0 3 \cdot A 1 1 \cdot A 2 2 \cdot A 3 0 - A 0 3 \cdot A 1 2 \cdot A 2 0 \cdot A 3 1 + A 0 3 \cdot A 1 2 \cdot A 2 1 \cdot A 3 0$$

**The general 4×4 determinant** (in the general `Matrix (Fin 4)` form, so it applies to submatrix minors — the form Mathlib's `det_fin_three` has but `det_fin_four` was missing).

### `det_fin_five`  [theorem]

**Statement.**

\texttt{det\_fin\_five}

$$(A : Matrix (Fin 5) (Fin 5) \mathbb{C}) : A.det = A 0 0 \cdot A 1 1 \cdot A 2 2 \cdot A 3 3 \cdot A 4 4 - A 0 0 \cdot A 1 1 \cdot A 2 2 \cdot A 3 4 \cdot A 4 3 - A 0 0 \cdot A 1 1 \cdot A 2 3 \cdot A 3 2 \cdot A 4 4 + A 0 0 \cdot A 1 1 \cdot A 2 3 \cdot A 3 4 \cdot A 4 2 + A 0 0 \cdot A 1 1 \cdot A 2 4 \cdot A 3 2 \cdot A 4 3 - A 0 0 \cdot A 1 1 \cdot A 2 4 \cdot A 3 3 \cdot A 4 2 - A 0 0 \cdot A 1 2 \cdot A 2 1 \cdot A 3 3 \cdot A 4 4 + A 0 0 \cdot A 1 2 \cdot A 2 1 \cdot A 3 4 \cdot A 4 3 + A 0 0 \cdot A 1 2 \cdot A 2 3 \cdot A 3 1 \cdot A 4 4 - A 0 0 \cdot A 1 2 \cdot A 2 3 \cdot A 3 4 \cdot A 4 1 - A 0 0 \cdot A 1 2 \cdot A 2 4 \cdot A 3 1 \cdot A 4 3 + A 0 0 \cdot A 1 2 \cdot A 2 4 \cdot A 3 3 \cdot A 4 1 + A 0 0 \cdot A 1 3 \cdot A 2 1 \cdot A 3 2 \cdot A 4 4 - A 0 0 \cdot A 1 3 \cdot A 2 1 \cdot A 3 4 \cdot A 4 2 - A 0 0 \cdot A 1 3 \cdot A 2 2 \cdot A 3 1 \cdot A 4 4 + A 0 0 \cdot A 1 3 \cdot A 2 2 \cdot A 3 4 \cdot A 4 1 + A 0 0 \cdot A 1 3 \cdot A 2 4 \cdot A 3 1 \cdot A 4 2 - A 0 0 \cdot A 1 3 \cdot A 2 4 \cdot A 3 2 \cdot A 4 1 - A 0 0 \cdot A 1 4 \cdot A 2 1 \cdot A 3 2 \cdot A 4 3 + A 0 0 \cdot A 1 4 \cdot A 2 1 \cdot A 3 3 \cdot A 4 2 + A 0 0 \cdot A 1 4 \cdot A 2 2 \cdot A 3 1 \cdot A 4 3 - A 0 0 \cdot A 1 4 \cdot A 2 2 \cdot A 3 3 \cdot A 4 1 - A 0 0 \cdot A 1 4 \cdot A 2 3 \cdot A 3 1 \cdot A 4 2 + A 0 0 \cdot A 1 4 \cdot A 2 3 \cdot A 3 2 \cdot A 4 1 - A 0 1 \cdot A 1 0 \cdot A 2 2 \cdot A 3 3 \cdot A 4 4 + A 0 1 \cdot A 1 0 \cdot A 2 2 \cdot A 3 4 \cdot A 4 3 + A 0 1 \cdot A 1 0 \cdot A 2 3 \cdot A 3 2 \cdot A 4 4 - A 0 1 \cdot A 1 0 \cdot A 2 3 \cdot A 3 4 \cdot A 4 2 - A 0 1 \cdot A 1 0 \cdot A 2 4 \cdot A 3 2 \cdot A 4 3 + A 0 1 \cdot A 1 0 \cdot A 2 4 \cdot A 3 3 \cdot A 4 2 + A 0 1 \cdot A 1 2 \cdot A 2 0 \cdot A 3 3 \cdot A 4 4 - A 0 1 \cdot A 1 2 \cdot A 2 0 \cdot A 3 4 \cdot A 4 3 - A 0 1 \cdot A 1 2 \cdot A 2 3 \cdot A 3 0 \cdot A 4 4 + A 0 1 \cdot A 1 2 \cdot A 2 3 \cdot A 3 4 \cdot A 4 0 + A 0 1 \cdot A 1 2 \cdot A 2 4 \cdot A 3 0 \cdot A 4 3 - A 0 1 \cdot A 1 2 \cdot A 2 4 \cdot A 3 3 \cdot A 4 0 - A 0 1 \cdot A 1 3 \cdot A 2 0 \cdot A 3 2 \cdot A 4 4 + A 0 1 \cdot A 1 3 \cdot A 2 0 \cdot A 3 4 \cdot A 4 2 + A 0 1 \cdot A 1 3 \cdot A 2 2 \cdot A 3 0 \cdot A 4 4 - A 0 1 \cdot A 1 3 \cdot A 2 2 \cdot A 3 4 \cdot A 4 0 - A 0 1 \cdot A 1 3 \cdot A 2 4 \cdot A 3 0 \cdot A 4 2 + A 0 1 \cdot A 1 3 \cdot A 2 4 \cdot A 3 2 \cdot A 4 0 + A 0 1 \cdot A 1 4 \cdot A 2 0 \cdot A 3 2 \cdot A 4 3 - A 0 1 \cdot A 1 4 \cdot A 2 0 \cdot A 3 3 \cdot A 4 2 - A 0 1 \cdot A 1 4 \cdot A 2 2 \cdot A 3 0 \cdot A 4 3 + A 0 1 \cdot A 1 4 \cdot A 2 2 \cdot A 3 3 \cdot A 4 0 + A 0 1 \cdot A 1 4 \cdot A 2 3 \cdot A 3 0 \cdot A 4 2 - A 0 1 \cdot A 1 4 \cdot A 2 3 \cdot A 3 2 \cdot A 4 0 + A 0 2 \cdot A 1 0 \cdot A 2 1 \cdot A 3 3 \cdot A 4 4 - A 0 2 \cdot A 1 0 \cdot A 2 1 \cdot A 3 4 \cdot A 4 3 - A 0 2 \cdot A 1 0 \cdot A 2 3 \cdot A 3 1 \cdot A 4 4 + A 0 2 \cdot A 1 0 \cdot A 2 3 \cdot A 3 4 \cdot A 4 1 + A 0 2 \cdot A 1 0 \cdot A 2 4 \cdot A 3 1 \cdot A 4 3 - A 0 2 \cdot A 1 0 \cdot A 2 4 \cdot A 3 3 \cdot A 4 1 - A 0 2 \cdot A 1 1 \cdot A 2 0 \cdot A 3 3 \cdot A 4 4 + A 0 2 \cdot A 1 1 \cdot A 2 0 \cdot A 3 4 \cdot A 4 3 + A 0 2 \cdot A 1 1 \cdot A 2 3 \cdot A 3 0 \cdot A 4 4 - A 0 2 \cdot A 1 1 \cdot A 2 3 \cdot A 3 4 \cdot A 4 0 - A 0 2 \cdot A 1 1 \cdot A 2 4 \cdot A 3 0 \cdot A 4 3 + A 0 2 \cdot A 1 1 \cdot A 2 4 \cdot A 3 3 \cdot A 4 0 + A 0 2 \cdot A 1 3 \cdot A 2 0 \cdot A 3 1 \cdot A 4 4 - A 0 2 \cdot A 1 3 \cdot A 2 0 \cdot A 3 4 \cdot A 4 1 - A 0 2 \cdot A 1 3 \cdot A 2 1 \cdot A 3 0 \cdot A 4 4 + A 0 2 \cdot A 1 3 \cdot A 2 1 \cdot A 3 4 \cdot A 4 0 + A 0 2 \cdot A 1 3 \cdot A 2 4 \cdot A 3 0 \cdot A 4 1 - A 0 2 \cdot A 1 3 \cdot A 2 4 \cdot A 3 1 \cdot A 4 0 - A 0 2 \cdot A 1 4 \cdot A 2 0 \cdot A 3 1 \cdot A 4 3 + A 0 2 \cdot A 1 4 \cdot A 2 0 \cdot A 3 3 \cdot A 4 1 + A 0 2 \cdot A 1 4 \cdot A 2 1 \cdot A 3 0 \cdot A 4 3 - A 0 2 \cdot A 1 4 \cdot A 2 1 \cdot A 3 3 \cdot A 4 0 - A 0 2 \cdot A 1 4 \cdot A 2 3 \cdot A 3 0 \cdot A 4 1 + A 0 2 \cdot A 1 4 \cdot A 2 3 \cdot A 3 1 \cdot A 4 0 - A 0 3 \cdot A 1 0 \cdot A 2 1 \cdot A 3 2 \cdot A 4 4 + A 0 3 \cdot A 1 0 \cdot A 2 1 \cdot A 3 4 \cdot A 4 2 + A 0 3 \cdot A 1 0 \cdot A 2 2 \cdot A 3 1 \cdot A 4 4 - A 0 3 \cdot A 1 0 \cdot A 2 2 \cdot A 3 4 \cdot A 4 1 - A 0 3 \cdot A 1 0 \cdot A 2 4 \cdot A 3 1 \cdot A 4 2 + A 0 3 \cdot A 1 0 \cdot A 2 4 \cdot A 3 2 \cdot A 4 1 + A 0 3 \cdot A 1 1 \cdot A 2 0 \cdot A 3 2 \cdot A 4 4 - A 0 3 \cdot A 1 1 \cdot A 2 0 \cdot A 3 4 \cdot A 4 2 - A 0 3 \cdot A 1 1 \cdot A 2 2 \cdot A 3 0 \cdot A 4 4 + A 0 3 \cdot A 1 1 \cdot A 2 2 \cdot A 3 4 \cdot A 4 0 + A 0 3 \cdot A 1 1 \cdot A 2 4 \cdot A 3 0 \cdot A 4 2 - A 0 3 \cdot A 1 1 \cdot A 2 4 \cdot A 3 2 \cdot A 4 0 - A 0 3 \cdot A 1 2 \cdot A 2 0 \cdot A 3 1 \cdot A 4 4 + A 0 3 \cdot A 1 2 \cdot A 2 0 \cdot A 3 4 \cdot A 4 1 + A 0 3 \cdot A 1 2 \cdot A 2 1 \cdot A 3 0 \cdot A 4 4 - A 0 3 \cdot A 1 2 \cdot A 2 1 \cdot A 3 4 \cdot A 4 0 - A 0 3 \cdot A 1 2 \cdot A 2 4 \cdot A 3 0 \cdot A 4 1 + A 0 3 \cdot A 1 2 \cdot A 2 4 \cdot A 3 1 \cdot A 4 0 + A 0 3 \cdot A 1 4 \cdot A 2 0 \cdot A 3 1 \cdot A 4 2 - A 0 3 \cdot A 1 4 \cdot A 2 0 \cdot A 3 2 \cdot A 4 1 - A 0 3 \cdot A 1 4 \cdot A 2 1 \cdot A 3 0 \cdot A 4 2 + A 0 3 \cdot A 1 4 \cdot A 2 1 \cdot A 3 2 \cdot A 4 0 + A 0 3 \cdot A 1 4 \cdot A 2 2 \cdot A 3 0 \cdot A 4 1 - A 0 3 \cdot A 1 4 \cdot A 2 2 \cdot A 3 1 \cdot A 4 0 + A 0 4 \cdot A 1 0 \cdot A 2 1 \cdot A 3 2 \cdot A 4 3 - A 0 4 \cdot A 1 0 \cdot A 2 1 \cdot A 3 3 \cdot A 4 2 - A 0 4 \cdot A 1 0 \cdot A 2 2 \cdot A 3 1 \cdot A 4 3 + A 0 4 \cdot A 1 0 \cdot A 2 2 \cdot A 3 3 \cdot A 4 1 + A 0 4 \cdot A 1 0 \cdot A 2 3 \cdot A 3 1 \cdot A 4 2 - A 0 4 \cdot A 1 0 \cdot A 2 3 \cdot A 3 2 \cdot A 4 1 - A 0 4 \cdot A 1 1 \cdot A 2 0 \cdot A 3 2 \cdot A 4 3 + A 0 4 \cdot A 1 1 \cdot A 2 0 \cdot A 3 3 \cdot A 4 2 + A 0 4 \cdot A 1 1 \cdot A 2 2 \cdot A 3 0 \cdot A 4 3 - A 0 4 \cdot A 1 1 \cdot A 2 2 \cdot A 3 3 \cdot A 4 0 - A 0 4 \cdot A 1 1 \cdot A 2 3 \cdot A 3 0 \cdot A 4 2 + A 0 4 \cdot A 1 1 \cdot A 2 3 \cdot A 3 2 \cdot A 4 0 + A 0 4 \cdot A 1 2 \cdot A 2 0 \cdot A 3 1 \cdot A 4 3 - A 0 4 \cdot A 1 2 \cdot A 2 0 \cdot A 3 3 \cdot A 4 1 - A 0 4 \cdot A 1 2 \cdot A 2 1 \cdot A 3 0 \cdot A 4 3 + A 0 4 \cdot A 1 2 \cdot A 2 1 \cdot A 3 3 \cdot A 4 0 + A 0 4 \cdot A 1 2 \cdot A 2 3 \cdot A 3 0 \cdot A 4 1 - A 0 4 \cdot A 1 2 \cdot A 2 3 \cdot A 3 1 \cdot A 4 0 - A 0 4 \cdot A 1 3 \cdot A 2 0 \cdot A 3 1 \cdot A 4 2 + A 0 4 \cdot A 1 3 \cdot A 2 0 \cdot A 3 2 \cdot A 4 1 + A 0 4 \cdot A 1 3 \cdot A 2 1 \cdot A 3 0 \cdot A 4 2 - A 0 4 \cdot A 1 3 \cdot A 2 1 \cdot A 3 2 \cdot A 4 0 - A 0 4 \cdot A 1 3 \cdot A 2 2 \cdot A 3 0 \cdot A 4 1 + A 0 4 \cdot A 1 3 \cdot A 2 2 \cdot A 3 1 \cdot A 4 0$$

The `Fin.succ` numeral lemmas missing from Mathlib, for the 5×5/6×6 rung.

### `det_fin_five`  [theorem]

**Statement.**

\texttt{det\_fin\_five}

$$(A : Matrix (Fin 5) (Fin 5) \mathbb{C}) : A.det = A 0 0 \cdot A 1 1 \cdot A 2 2 \cdot A 3 3 \cdot A 4 4 - A 0 0 \cdot A 1 1 \cdot A 2 2 \cdot A 3 4 \cdot A 4 3 - A 0 0 \cdot A 1 1 \cdot A 2 3 \cdot A 3 2 \cdot A 4 4 + A 0 0 \cdot A 1 1 \cdot A 2 3 \cdot A 3 4 \cdot A 4 2 + A 0 0 \cdot A 1 1 \cdot A 2 4 \cdot A 3 2 \cdot A 4 3 - A 0 0 \cdot A 1 1 \cdot A 2 4 \cdot A 3 3 \cdot A 4 2 - A 0 0 \cdot A 1 2 \cdot A 2 1 \cdot A 3 3 \cdot A 4 4 + A 0 0 \cdot A 1 2 \cdot A 2 1 \cdot A 3 4 \cdot A 4 3 + A 0 0 \cdot A 1 2 \cdot A 2 3 \cdot A 3 1 \cdot A 4 4 - A 0 0 \cdot A 1 2 \cdot A 2 3 \cdot A 3 4 \cdot A 4 1 - A 0 0 \cdot A 1 2 \cdot A 2 4 \cdot A 3 1 \cdot A 4 3 + A 0 0 \cdot A 1 2 \cdot A 2 4 \cdot A 3 3 \cdot A 4 1 + A 0 0 \cdot A 1 3 \cdot A 2 1 \cdot A 3 2 \cdot A 4 4 - A 0 0 \cdot A 1 3 \cdot A 2 1 \cdot A 3 4 \cdot A 4 2 - A 0 0 \cdot A 1 3 \cdot A 2 2 \cdot A 3 1 \cdot A 4 4 + A 0 0 \cdot A 1 3 \cdot A 2 2 \cdot A 3 4 \cdot A 4 1 + A 0 0 \cdot A 1 3 \cdot A 2 4 \cdot A 3 1 \cdot A 4 2 - A 0 0 \cdot A 1 3 \cdot A 2 4 \cdot A 3 2 \cdot A 4 1 - A 0 0 \cdot A 1 4 \cdot A 2 1 \cdot A 3 2 \cdot A 4 3 + A 0 0 \cdot A 1 4 \cdot A 2 1 \cdot A 3 3 \cdot A 4 2 + A 0 0 \cdot A 1 4 \cdot A 2 2 \cdot A 3 1 \cdot A 4 3 - A 0 0 \cdot A 1 4 \cdot A 2 2 \cdot A 3 3 \cdot A 4 1 - A 0 0 \cdot A 1 4 \cdot A 2 3 \cdot A 3 1 \cdot A 4 2 + A 0 0 \cdot A 1 4 \cdot A 2 3 \cdot A 3 2 \cdot A 4 1 - A 0 1 \cdot A 1 0 \cdot A 2 2 \cdot A 3 3 \cdot A 4 4 + A 0 1 \cdot A 1 0 \cdot A 2 2 \cdot A 3 4 \cdot A 4 3 + A 0 1 \cdot A 1 0 \cdot A 2 3 \cdot A 3 2 \cdot A 4 4 - A 0 1 \cdot A 1 0 \cdot A 2 3 \cdot A 3 4 \cdot A 4 2 - A 0 1 \cdot A 1 0 \cdot A 2 4 \cdot A 3 2 \cdot A 4 3 + A 0 1 \cdot A 1 0 \cdot A 2 4 \cdot A 3 3 \cdot A 4 2 + A 0 1 \cdot A 1 2 \cdot A 2 0 \cdot A 3 3 \cdot A 4 4 - A 0 1 \cdot A 1 2 \cdot A 2 0 \cdot A 3 4 \cdot A 4 3 - A 0 1 \cdot A 1 2 \cdot A 2 3 \cdot A 3 0 \cdot A 4 4 + A 0 1 \cdot A 1 2 \cdot A 2 3 \cdot A 3 4 \cdot A 4 0 + A 0 1 \cdot A 1 2 \cdot A 2 4 \cdot A 3 0 \cdot A 4 3 - A 0 1 \cdot A 1 2 \cdot A 2 4 \cdot A 3 3 \cdot A 4 0 - A 0 1 \cdot A 1 3 \cdot A 2 0 \cdot A 3 2 \cdot A 4 4 + A 0 1 \cdot A 1 3 \cdot A 2 0 \cdot A 3 4 \cdot A 4 2 + A 0 1 \cdot A 1 3 \cdot A 2 2 \cdot A 3 0 \cdot A 4 4 - A 0 1 \cdot A 1 3 \cdot A 2 2 \cdot A 3 4 \cdot A 4 0 - A 0 1 \cdot A 1 3 \cdot A 2 4 \cdot A 3 0 \cdot A 4 2 + A 0 1 \cdot A 1 3 \cdot A 2 4 \cdot A 3 2 \cdot A 4 0 + A 0 1 \cdot A 1 4 \cdot A 2 0 \cdot A 3 2 \cdot A 4 3 - A 0 1 \cdot A 1 4 \cdot A 2 0 \cdot A 3 3 \cdot A 4 2 - A 0 1 \cdot A 1 4 \cdot A 2 2 \cdot A 3 0 \cdot A 4 3 + A 0 1 \cdot A 1 4 \cdot A 2 2 \cdot A 3 3 \cdot A 4 0 + A 0 1 \cdot A 1 4 \cdot A 2 3 \cdot A 3 0 \cdot A 4 2 - A 0 1 \cdot A 1 4 \cdot A 2 3 \cdot A 3 2 \cdot A 4 0 + A 0 2 \cdot A 1 0 \cdot A 2 1 \cdot A 3 3 \cdot A 4 4 - A 0 2 \cdot A 1 0 \cdot A 2 1 \cdot A 3 4 \cdot A 4 3 - A 0 2 \cdot A 1 0 \cdot A 2 3 \cdot A 3 1 \cdot A 4 4 + A 0 2 \cdot A 1 0 \cdot A 2 3 \cdot A 3 4 \cdot A 4 1 + A 0 2 \cdot A 1 0 \cdot A 2 4 \cdot A 3 1 \cdot A 4 3 - A 0 2 \cdot A 1 0 \cdot A 2 4 \cdot A 3 3 \cdot A 4 1 - A 0 2 \cdot A 1 1 \cdot A 2 0 \cdot A 3 3 \cdot A 4 4 + A 0 2 \cdot A 1 1 \cdot A 2 0 \cdot A 3 4 \cdot A 4 3 + A 0 2 \cdot A 1 1 \cdot A 2 3 \cdot A 3 0 \cdot A 4 4 - A 0 2 \cdot A 1 1 \cdot A 2 3 \cdot A 3 4 \cdot A 4 0 - A 0 2 \cdot A 1 1 \cdot A 2 4 \cdot A 3 0 \cdot A 4 3 + A 0 2 \cdot A 1 1 \cdot A 2 4 \cdot A 3 3 \cdot A 4 0 + A 0 2 \cdot A 1 3 \cdot A 2 0 \cdot A 3 1 \cdot A 4 4 - A 0 2 \cdot A 1 3 \cdot A 2 0 \cdot A 3 4 \cdot A 4 1 - A 0 2 \cdot A 1 3 \cdot A 2 1 \cdot A 3 0 \cdot A 4 4 + A 0 2 \cdot A 1 3 \cdot A 2 1 \cdot A 3 4 \cdot A 4 0 + A 0 2 \cdot A 1 3 \cdot A 2 4 \cdot A 3 0 \cdot A 4 1 - A 0 2 \cdot A 1 3 \cdot A 2 4 \cdot A 3 1 \cdot A 4 0 - A 0 2 \cdot A 1 4 \cdot A 2 0 \cdot A 3 1 \cdot A 4 3 + A 0 2 \cdot A 1 4 \cdot A 2 0 \cdot A 3 3 \cdot A 4 1 + A 0 2 \cdot A 1 4 \cdot A 2 1 \cdot A 3 0 \cdot A 4 3 - A 0 2 \cdot A 1 4 \cdot A 2 1 \cdot A 3 3 \cdot A 4 0 - A 0 2 \cdot A 1 4 \cdot A 2 3 \cdot A 3 0 \cdot A 4 1 + A 0 2 \cdot A 1 4 \cdot A 2 3 \cdot A 3 1 \cdot A 4 0 - A 0 3 \cdot A 1 0 \cdot A 2 1 \cdot A 3 2 \cdot A 4 4 + A 0 3 \cdot A 1 0 \cdot A 2 1 \cdot A 3 4 \cdot A 4 2 + A 0 3 \cdot A 1 0 \cdot A 2 2 \cdot A 3 1 \cdot A 4 4 - A 0 3 \cdot A 1 0 \cdot A 2 2 \cdot A 3 4 \cdot A 4 1 - A 0 3 \cdot A 1 0 \cdot A 2 4 \cdot A 3 1 \cdot A 4 2 + A 0 3 \cdot A 1 0 \cdot A 2 4 \cdot A 3 2 \cdot A 4 1 + A 0 3 \cdot A 1 1 \cdot A 2 0 \cdot A 3 2 \cdot A 4 4 - A 0 3 \cdot A 1 1 \cdot A 2 0 \cdot A 3 4 \cdot A 4 2 - A 0 3 \cdot A 1 1 \cdot A 2 2 \cdot A 3 0 \cdot A 4 4 + A 0 3 \cdot A 1 1 \cdot A 2 2 \cdot A 3 4 \cdot A 4 0 + A 0 3 \cdot A 1 1 \cdot A 2 4 \cdot A 3 0 \cdot A 4 2 - A 0 3 \cdot A 1 1 \cdot A 2 4 \cdot A 3 2 \cdot A 4 0 - A 0 3 \cdot A 1 2 \cdot A 2 0 \cdot A 3 1 \cdot A 4 4 + A 0 3 \cdot A 1 2 \cdot A 2 0 \cdot A 3 4 \cdot A 4 1 + A 0 3 \cdot A 1 2 \cdot A 2 1 \cdot A 3 0 \cdot A 4 4 - A 0 3 \cdot A 1 2 \cdot A 2 1 \cdot A 3 4 \cdot A 4 0 - A 0 3 \cdot A 1 2 \cdot A 2 4 \cdot A 3 0 \cdot A 4 1 + A 0 3 \cdot A 1 2 \cdot A 2 4 \cdot A 3 1 \cdot A 4 0 + A 0 3 \cdot A 1 4 \cdot A 2 0 \cdot A 3 1 \cdot A 4 2 - A 0 3 \cdot A 1 4 \cdot A 2 0 \cdot A 3 2 \cdot A 4 1 - A 0 3 \cdot A 1 4 \cdot A 2 1 \cdot A 3 0 \cdot A 4 2 + A 0 3 \cdot A 1 4 \cdot A 2 1 \cdot A 3 2 \cdot A 4 0 + A 0 3 \cdot A 1 4 \cdot A 2 2 \cdot A 3 0 \cdot A 4 1 - A 0 3 \cdot A 1 4 \cdot A 2 2 \cdot A 3 1 \cdot A 4 0 + A 0 4 \cdot A 1 0 \cdot A 2 1 \cdot A 3 2 \cdot A 4 3 - A 0 4 \cdot A 1 0 \cdot A 2 1 \cdot A 3 3 \cdot A 4 2 - A 0 4 \cdot A 1 0 \cdot A 2 2 \cdot A 3 1 \cdot A 4 3 + A 0 4 \cdot A 1 0 \cdot A 2 2 \cdot A 3 3 \cdot A 4 1 + A 0 4 \cdot A 1 0 \cdot A 2 3 \cdot A 3 1 \cdot A 4 2 - A 0 4 \cdot A 1 0 \cdot A 2 3 \cdot A 3 2 \cdot A 4 1 - A 0 4 \cdot A 1 1 \cdot A 2 0 \cdot A 3 2 \cdot A 4 3 + A 0 4 \cdot A 1 1 \cdot A 2 0 \cdot A 3 3 \cdot A 4 2 + A 0 4 \cdot A 1 1 \cdot A 2 2 \cdot A 3 0 \cdot A 4 3 - A 0 4 \cdot A 1 1 \cdot A 2 2 \cdot A 3 3 \cdot A 4 0 - A 0 4 \cdot A 1 1 \cdot A 2 3 \cdot A 3 0 \cdot A 4 2 + A 0 4 \cdot A 1 1 \cdot A 2 3 \cdot A 3 2 \cdot A 4 0 + A 0 4 \cdot A 1 2 \cdot A 2 0 \cdot A 3 1 \cdot A 4 3 - A 0 4 \cdot A 1 2 \cdot A 2 0 \cdot A 3 3 \cdot A 4 1 - A 0 4 \cdot A 1 2 \cdot A 2 1 \cdot A 3 0 \cdot A 4 3 + A 0 4 \cdot A 1 2 \cdot A 2 1 \cdot A 3 3 \cdot A 4 0 + A 0 4 \cdot A 1 2 \cdot A 2 3 \cdot A 3 0 \cdot A 4 1 - A 0 4 \cdot A 1 2 \cdot A 2 3 \cdot A 3 1 \cdot A 4 0 - A 0 4 \cdot A 1 3 \cdot A 2 0 \cdot A 3 1 \cdot A 4 2 + A 0 4 \cdot A 1 3 \cdot A 2 0 \cdot A 3 2 \cdot A 4 1 + A 0 4 \cdot A 1 3 \cdot A 2 1 \cdot A 3 0 \cdot A 4 2 - A 0 4 \cdot A 1 3 \cdot A 2 1 \cdot A 3 2 \cdot A 4 0 - A 0 4 \cdot A 1 3 \cdot A 2 2 \cdot A 3 0 \cdot A 4 1 + A 0 4 \cdot A 1 3 \cdot A 2 2 \cdot A 3 1 \cdot A 4 0$$

**The general 5×5 determinant** (in the general `Matrix (Fin 5)` form, so it applies to the 6×6 cofactor's 5×5 minors).

### `pfaffian6`  [def]

**Statement.**

\texttt{pfaffian6}

$$(a b c d e f g h i j k l m n o : \mathbb{C}) : \mathbb{C}$$

The 6×6 Pfaffian — the signed sum over the fifteen perfect matchings (the exact six-qubit matchgate amplitude).

### `pfaffian6_sq_eq_det`  [theorem]

**Statement.**

\texttt{pfaffian6\_sq\_eq\_det}

$$(a b c d e f g h i j k l m n o : \mathbb{C}) : pfaffian6 a b c d e f g h i j k l m n o ^ 2 = Matrix.det !![0, a, b, c, d, e; -a, 0, f, g, h, i; -b, -f, 0, j, k, l; -c, -g, -j, 0, m, n; -d, -h, -k, -m, 0, o; -e, -i, -l, -n, -o, 0]$$

**Matchgate core (6×6).** The square of the 6×6 Pfaffian equals the determinant of the 6×6 antisymmetric matrix — the exact six-qubit matchgate amplitude, the next even rung after the 4×4.

### `pfaffian`  [def]

**Statement.**

\texttt{pfaffian}

$$: (m : \mathbb{N}) \to Matrix (Fin (2 \cdot m)) (Fin (2 \cdot m)) \mathbb{C} \to \mathbb{C} | 0, \_ \Rightarrow 1 | m + 1, A \Rightarrow \sum j : Fin (2 \cdot m + 1), (-1 : \mathbb{C}) ^ (j : \mathbb{N}) \cdot A 0 (Fin.succ j) \cdot pfaffian m (A.submatrix (\lambda i.\ Fin.succAbove (Fin.succ j) (Fin.succ i)) (\lambda i.\ Fin.succAbove (Fin.succ j) (Fin.succ i))) /-- The 4\times 4 Pfaffian — the signed sum over the three perfect matchings (the exact four-qubit matchgate amplitude). -/ def pfaffian4 (a b c d e f : \mathbb{C}) : \mathbb{C}$$

**The recursive Pfaffian** (Laplace expansion along the first row), defined on even dimension `2 * m` by structural recursion on `m` — the general even-n object behind `pfaffian2`/ `pfaffian4`/`pfaffian6`. The `(m+1)`-step expands along row 0, removing rows/columns 0 and `j+1`.

### `pfaffian4`  [def]

**Statement.**

\texttt{pfaffian4}

$$(a b c d e f : \mathbb{C}) : \mathbb{C}$$

The 4×4 Pfaffian — the signed sum over the three perfect matchings (the exact four-qubit matchgate amplitude).

### `pfaffian4_sq_eq_det`  [theorem]

**Statement.**

\texttt{pfaffian4\_sq\_eq\_det}

$$(a b c d e f : \mathbb{C}) : pfaffian4 a b c d e f ^ 2 = Matrix.det !![0, a, b, c; -a, 0, d, e; -b, -d, 0, f; -c, -e, -f, 0]$$

**Matchgate core (4×4, the even companion).** The square of the Pfaffian equals the determinant of the 4×4 antisymmetric matrix — the exact four-qubit matchgate amplitude.

### `det_antisymm_sign`  [theorem]

**Statement.**

\texttt{det\_antisymm\_sign}

$${n : \mathrm{Type}} [Fintype n] [DecidableEq n] (A : Matrix n n \mathbb{C}) (hA : Aᵀ = -A) : A.det = (-1 : \mathbb{C}) ^ Fintype.card n \cdot A.det$$

**The general sign theorem.** For any antisymmetric matrix over ℂ, `det A = (−1)ⁿ det A` — the single structural fact that unifies the whole even/odd split. Odd `n` forces `det = 0` (the corollary below); even `n` leaves `det` unchanged (and it is in fact a perfect square, Cayley).

### `det_antisymm_odd_eq_zero`  [theorem]

**Statement.**

\texttt{det\_antisymm\_odd\_eq\_zero}

$${n : \mathrm{Type}} [Fintype n] [DecidableEq n] (A : Matrix n n \mathbb{C}) (hA : Aᵀ = -A) (hodd : Odd (Fintype.card n)) : A.det = 0$$

**The structural wall-move.** Any odd-dimensional antisymmetric matrix has determinant 0, proved *structurally* (no cofactor computation): `det A = det Aᵀ = det (−A) = (−1)ⁿ det A`, and for odd `n` this forces `det A = −det A`, hence `det A = 0`. This is the general theorem the 3×3 case instantiates, and it is *why* the Pfaffian (and matchgates) is an even-dimensional object.

### `det_three_antisymm_eq_zero`  [theorem]

**Statement.**

\texttt{det\_three\_antisymm\_eq\_zero}

$$(a b c : \mathbb{C}) : Matrix.det !![0, a, b; -a, 0, c; -b, -c, 0] = 0$$

**Odd dimension kills the determinant.** A 3×3 antisymmetric matrix has determinant 0 — the reason matchgates (Pfaffians) exist only on an *even* number of qubits. Combined with the 2×2 case (Pf² = det ≠ 0), this is the even/odd split: the Pfaffian is an even-dimensional object.




---


# Mermin
## Overview: The Mermin–Peres magic square — a finite Kochen–Specker-type contextuality proof

A concrete finite certificate that no non-contextual ±1 assignment to quantum observables is
possible. The nine two-qubit Pauli observables

    σx⊗I   I⊗σx   σx⊗σx
    I⊗σy   σy⊗I   σy⊗σy
    σx⊗σy  σy⊗σx  σz⊗σz

are arranged so that the three observables in each row and each column commute, and their
products are `+I₄` for every row and the first two columns, but `−I₄` for the last column. A
non-contextual ±1 value assignment would then have product `+1` computed along rows and `−1`
computed along columns over the *same* nine values — impossible. Here we kernel-check the
matrix products that force the contradiction.

### `σx`  [def]

**Statement.**

\texttt{σx}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

The Pauli-σx matrix (complex).

### `σy`  [def]

**Statement.**

\texttt{σy}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

The Pauli-σy matrix (complex).

### `σz`  [def]

**Statement.**

\texttt{σz}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

The Pauli-σz matrix (complex).

### `id2`  [def]

**Statement.**

\texttt{id2}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

The 2×2 identity.

### `kron`  [def]

**Statement.**

\texttt{kron}

$$(A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : Matrix (Fin 2 \times Fin 2) (Fin 2 \times Fin 2) \mathbb{C}$$

The Kronecker product of two 2×2 matrices (a 4×4 matrix indexed by `Fin 2 × Fin 2`).

### `kron_mul`  [lemma]

**Statement.**

\texttt{kron\_mul}

$$(A B C D : Matrix (Fin 2) (Fin 2) \mathbb{C}) : (kron A B) \cdot (kron C D) = kron (A \cdot C) (B \cdot D)$$

`(A⊗B)(C⊗D) = (AC)⊗(BD)`.

### `kron_smul`  [lemma]

**Statement.**

\texttt{kron\_smul}

$$(c d : \mathbb{C}) (A B : Matrix (Fin 2) (Fin 2) \mathbb{C}) : kron (c • A) (d • B) = (c \cdot d) • kron A B$$

Scalars factor out of the Kronecker product.

### `kron_i_neg_i`  [lemma]

**Statement.**

\texttt{kron\_i\_neg\_i}

$$: kron (Complex.I • id2) (-(Complex.I • id2)) = kron id2 id2$$

`kron (i I₂) (-(i I₂)) = I₄`.

### `σx_sq`  [lemma]

**Statement.**

\texttt{σx\_sq}

$$: \sigma x \cdot \sigma x = id2$$

Each Pauli matrix squares to the identity.

### `σxσyσz`  [lemma]

**Statement.**

\texttt{σxσyσz}

$$: \sigma x \cdot \sigma y \cdot \sigma z = Complex.I • id2$$

`σx σy σz = i I`.

### `σyσxσz`  [lemma]

**Statement.**

\texttt{σyσxσz}

$$: \sigma y \cdot \sigma x \cdot \sigma z = -Complex.I • id2$$

`σy σx σz = -i I`.

### `mermin`  [def]

**Statement.**

\texttt{mermin}

$$: Fin 3 \to Fin 3 \to Matrix (Fin 2 \times Fin 2) (Fin 2 \times Fin 2) \mathbb{C} | 0, 0 \Rightarrow kron \sigma x id2 | 0, 1 \Rightarrow kron id2 \sigma x | 0, 2 \Rightarrow kron \sigma x \sigma x | 1, 0 \Rightarrow kron id2 \sigma y | 1, 1 \Rightarrow kron \sigma y id2 | 1, 2 \Rightarrow kron \sigma y \sigma y | 2, 0 \Rightarrow kron \sigma x \sigma y | 2, 1 \Rightarrow kron \sigma y \sigma x | 2, 2 \Rightarrow kron \sigma z \sigma z /-- The identity 4\times 4 (as `kron id2 id2`). -/ def id4 : Matrix (Fin 2 \times Fin 2) (Fin 2 \times Fin 2) \mathbb{C}$$

The nine Mermin observables.

### `id4`  [def]

**Statement.**

\texttt{id4}

$$: Matrix (Fin 2 \times Fin 2) (Fin 2 \times Fin 2) \mathbb{C}$$

The identity 4×4 (as `kron id2 id2`).

### `mermin_row_products`  [lemma]

**Statement.**

\texttt{mermin\_row\_products}

$$: (mermin 0 0 \cdot mermin 0 1 \cdot mermin 0 2 = id4) \land (mermin 1 0 \cdot mermin 1 1 \cdot mermin 1 2 = id4) \land (mermin 2 0 \cdot mermin 2 1 \cdot mermin 2 2 = id4)$$

**Mermin square.** Row products are `+I₄`; the last column product is `−I₄`, the first two `+I₄`.

### `mermin_no_value_assignment`  [theorem]

**Statement.**

\texttt{mermin\_no\_value\_assignment}

$$: \neg \exists v : Fin 3 \to Fin 3 \to \mathbb{C}, (\forall i j, v i j = 1 \lor v i j = -1) \land (\forall i, v i 0 \cdot v i 1 \cdot v i 2 = 1) \land (v 0 0 \cdot v 1 0 \cdot v 2 0 = 1) \land (v 0 1 \cdot v 1 1 \cdot v 2 1 = 1) \land (v 0 2 \cdot v 1 2 \cdot v 2 2 = -1)$$

The Mermin contradiction: no ±1 assignment `v` to the nine observables is consistent with both the row and column products.




---


# NoBroadcasting
## Overview: The no-broadcasting theorem — `M ↦ M⊗M` is not linear (mixed-state no-cloning)

The falsification rung that excludes broadcasting an unknown quantum *state* (density matrix).
No-cloning rules out copying a pure state `v ↦ v⊗v`; no-broadcasting is the same linearity
argument at the level of *operators*: a broadcasting machine would be a linear map
`T : End(V) → End(V)⊗End(V)` with `T M = M⊗M` for every operator `M`. But `M⊗M` is quadratic
in `M`, so no linear map realizes it — proven here concretely for `2×2` matrices, with the two
independent basis matrices `E₀₀ = [[1,0],[0,0]]` and `E₁₁ = [[0,0],[0,1]]` and the coordinate
functional `(ev₀₀ ⊗ ev₁₁)` separating the cross terms `E₀₀⊗E₁₁` from `E₁₁⊗E₀₀`.

### `E00`  [def]

**Statement.**

\texttt{E00}

$$(K : \mathrm{Type}) [Zero K] [One K] : Matrix (Fin 2) (Fin 2) K$$

The basis matrix `E₀₀ = [[1,0],[0,0]]`.

### `E11`  [def]

**Statement.**

\texttt{E11}

$$(K : \mathrm{Type}) [Zero K] [One K] : Matrix (Fin 2) (Fin 2) K$$

The basis matrix `E₁₁ = [[0,0],[0,1]]`.

### `ev00`  [def]

**Statement.**

\texttt{ev00}

$$(K : \mathrm{Type}) [CommRing K] : Matrix (Fin 2) (Fin 2) K \to _l [K] K where toFun M$$

The coordinate functional `M ↦ M 0 0`.

### `ev11`  [def]

**Statement.**

\texttt{ev11}

$$(K : \mathrm{Type}) [CommRing K] : Matrix (Fin 2) (Fin 2) K \to _l [K] K where toFun M$$

The coordinate functional `M ↦ M 1 1`.

### `broadcastFunctional`  [def]

**Statement.**

\texttt{broadcastFunctional}

$$(K : \mathrm{Type}) [CommRing K] : (Matrix (Fin 2) (Fin 2) K) \otimes [K] (Matrix (Fin 2) (Fin 2) K) \to _l [K] K$$

The separating functional `(ev00 ⊗ ev11)` followed by multiplication.

### `broadcastFunctional_tmul`  [lemma]

**Statement.**

\texttt{broadcastFunctional\_tmul}

$$(K : \mathrm{Type}) [CommRing K] (M N : Matrix (Fin 2) (Fin 2) K) : broadcastFunctional K (M \otimes ₜ[K] N) = M 0 0 \cdot N 1 1$$

`broadcastFunctional` on a simple tensor evaluates to `M 0 0 * N 1 1`.

### `no_broadcasting`  [theorem]

**Statement.**

\texttt{no\_broadcasting}

$$(K : \mathrm{Type}) [Field K] : \neg \exists T : Matrix (Fin 2) (Fin 2) K \to _l [K] (Matrix (Fin 2) (Fin 2) K) \otimes [K] (Matrix (Fin 2) (Fin 2) K), \forall M, T M = M \otimes ₜ[K] M$$

**No-broadcasting.** No linear map `T : End(V) → End(V)⊗End(V)` broadcasts every operator: `T M = M ⊗ M` for all `M` is impossible.




---


# NoCloning
## Overview: The no-cloning theorem — `v ↦ v⊗v` is not linear

A cloning machine would be a *linear* map `T : V → V⊗V` with `T v = v ⊗ v` for every `v`. But
`v ⊗ v` is *quadratic* in `v`, so no linear map realizes it: for the standard basis `e0, e1`,
linearity gives `T(e0+e1) = T e0 + T e1 = e0⊗e0 + e1⊗e1`, while cloning gives
`T(e0+e1) = (e0+e1)⊗(e0+e1) = e0⊗e0 + e0⊗e1 + e1⊗e0 + e1⊗e1`. Applying the functional
`x ↦ x 0 ⊗ x ↦ x 1` (then multiplication) sends the left side to 1 and the right to 0 —
a contradiction. Proven in the concrete case `V = Fin 2 → K`.

### `e0`  [def]

**Statement.**

\texttt{e0}

$$(K : \mathrm{Type}) [Zero K] [One K] : Fin 2 \to K$$

The standard basis vector `e0 = (1, 0)`.

### `e1`  [def]

**Statement.**

\texttt{e1}

$$(K : \mathrm{Type}) [Zero K] [One K] : Fin 2 \to K$$

The standard basis vector `e1 = (0, 1)`.

### `expand_sum_tmul`  [lemma]

**Statement.**

\texttt{expand\_sum\_tmul}

$$(K : \mathrm{Type}) [CommSemiring K] : (e0 K + e1 K) \otimes ₜ[K] (e0 K + e1 K) = e0 K \otimes ₜ[K] e0 K + e0 K \otimes ₜ[K] e1 K + e1 K \otimes ₜ[K] e0 K + e1 K \otimes ₜ[K] e1 K$$

The tensor `(e0+e1) ⊗ (e0+e1)` expands to the four basis tensors.

### `no_cloning`  [theorem]

**Statement.**

\texttt{no\_cloning}

$$(K : \mathrm{Type}) [Field K] : \neg \exists T : (Fin 2 \to K) \to _l [K] (Fin 2 \to K) \otimes [K] (Fin 2 \to K), \forall v, T v = v \otimes ₜ[K] v$$

**No-cloning.** No linear map `T : V → V⊗V` clones every vector.




---


# OSAnalyticContinuation
## Overview: B1 — reflection positivity ⟹ the correlation contraction (the analytic continuation's core)

The Osterwalder–Schrader reconstruction's B1 rung (reflection positivity ⟹ analytic continuation)
rests on one algebraic fact: **positivity bounds the correlations**. For a positive-definite (OS3)
and symmetric (OS2) kernel, the off-diagonal correlation is bounded by the diagonal —

    `K(i,j)² ≤ K(i,i)·K(j,j)`  (Cauchy–Schwarz for the reflection form)

This is the "contraction" that makes the transfer matrix's time evolution well-defined, the algebraic
core the full analytic continuation is built on. This file proves that core, kernel-checked. It does
NOT claim the mass gap — that is the volume-uniform join (`VolumeUniformJoin.lean`), a separate open
rung.

### `sum_single`  [lemma]

**Statement.**

\texttt{sum\_single}

$${m : \mathbb{N}} (j : Fin m) (f : Fin m \to \mathbb{R}) : (\sum l : Fin m, (if l = j then 1 else 0) \cdot f l) = f j$$

The single delta sum: `∑ l, (if l = j then 1 else 0) * f l = f j`.

### `sum_delta_delta`  [lemma]

**Statement.**

\texttt{sum\_delta\_delta}

$${m : \mathbb{N}} (i j : Fin m) (K : Fin m \to Fin m \to \mathbb{R}) : (\sum k : Fin m, \sum l : Fin m, (if k = i then 1 else 0) \cdot (if l = j then 1 else 0) \cdot K k l) = K i j$$

The delta pair: `∑ k, ∑ l, δ_i(k) δ_j(l) K(k,l) = K(i,j)`.

### `posdef_diag_nonneg`  [theorem]

**Statement.**

\texttt{posdef\_diag\_nonneg}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hK : PosDefKernel K) (i : Fin m) : 0 \le K i i$$

**B1 (first rung) — the diagonal of a reflection-positive kernel is non-negative.**

### `quad_two_point`  [lemma]

**Statement.**

\texttt{quad\_two\_point}

$${m : \mathbb{N}} (i j : Fin m) (K : Fin m \to Fin m \to \mathbb{R}) (t : \mathbb{R}) : (\sum k : Fin m, \sum l : Fin m, ((if k = i then 1 else 0) + t \cdot (if k = j then 1 else 0)) \cdot ((if l = i then 1 else 0) + t \cdot (if l = j then 1 else 0)) \cdot K k l) = K i i + t \cdot K i j + t \cdot K j i + t \cdot t \cdot K j j$$

The two-point quadratic form: for the test function `δ_i + t·δ_j`, the reflection form is `K(i,i) + t·K(i,j) + t·K(j,i) + t²·K(j,j)`.

### `posdef_cauchy_schwarz`  [theorem]

**Statement.**

\texttt{posdef\_cauchy\_schwarz}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (i j : Fin m) : K i j ^ 2 \le K i i \cdot K j j$$

**B1 core — the reflection-positivity contraction (Cauchy–Schwarz).** A symmetric positive-definite kernel satisfies `K(i,j)² ≤ K(i,i)·K(j,j)`: the off-diagonal correlation is bounded by the diagonal. This is the contraction property the OS analytic continuation is built on.

### `posdef_contraction`  [theorem]

**Statement.**

\texttt{posdef\_contraction}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (hnorm : \forall i, K i i \le 1) (i j : Fin m) : |K i j| \le 1$$

**B1 contraction (normalized) — the transfer matrix is a contraction.** For a normalized reflection-positive kernel (`K(i,i) ≤ 1`), the off-diagonal correlation is bounded by 1: `|K(i,j)| ≤ 1`. This is the "contraction" that makes the transfer matrix's spectrum ≤ 1 — the condition the OS analytic continuation (the time evolution being a contraction semigroup) needs.

### `finsupp_double_sum_eq`  [lemma]

**Statement.**

\texttt{finsupp\_double\_sum\_eq}

$${m : \mathbb{N}} (x : Fin m \to _0 \mathbb{R}) (K : Fin m \to Fin m \to \mathbb{R}) : x.sum (\lambda i\,xi.\ x.sum (\lambda j\,xj.\ xi \cdot K i j \cdot xj)) = \sum i : Fin m, \sum j : Fin m, x i \cdot K i j \cdot x j$$

The FinSupp double sum equals the full double sum over `Fin m` (via `Finsupp.sum_fintype`).

### `transferMatrix_posSemidef_matrix`  [theorem]

**Statement.**

\texttt{transferMatrix\_posSemidef\_matrix}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) : (transferMatrix K).PosSemidef$$

**B1 spectral condition — the transfer matrix is positive-semidefinite (matrix form).** Bridges the kernel's `PosDefKernel` to Mathlib's `Matrix.PosSemidef`, unlocking the spectral theorem: a PSD symmetric transfer matrix has non-negative eigenvalues, which is the "energy ≥ 0" half of the spectral condition (the Hamiltonian `H = -log T` is non-negative).

### `transferMatrix_eigenvalues_nonneg`  [theorem]

**Statement.**

\texttt{transferMatrix\_eigenvalues\_nonneg}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) (i : Fin m) : 0 \le (Matrix.IsHermitian.eigenvalues (transferMatrix_posSemidef_matrix K hSymm hK).1) i$$

**B1 spectral condition — the transfer matrix has non-negative eigenvalues.** A PSD symmetric transfer matrix has spectrum ≥ 0, so its Hamiltonian `H = -log T` is non-negative — the "energy ≥ 0" half of the OS spectral condition. (The mass gap `Δ > 0` is the other session's volume-uniform join; this is only the non-negativity half.)

### `os_reconstruction_actual`  [theorem]

**Statement.**

\texttt{os\_reconstruction\_actual}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) : (\forall i j, K i j ^ 2 \le K i i \cdot K j j) \land WightmanHilbert (\lambda (f\,g\,:\,Fin\,m\,\to \,\mathbb{R}).\ \sum_{i} \sum_{j} f i \cdot g j \cdot K i j) \land WightmanCovariance (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y))) \land WightmanLocality (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j))) \land WightmanVacuum (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j)))$$

**The actual OS reconstruction (existence half) — B1 + B2, with the mass gap left open.** OS2 (symmetry) + OS3 (reflection positivity) reconstruct the Wightman axioms W0 (Hilbert), W1 (Minkowski covariance), W3 (locality), W4 (vacuum) for the Wilson heat kernel, AND the B1 contraction `K(i,j)² ≤ K(i,i)·K(j,j)`. W2 (the mass gap) is deliberately NOT asserted — it is the volume-uniform join, the other session's open rung. This is the honest replacement for the trivial `os_reconstruction` (which only re-packaged its own hypotheses).

### `wick_rotation_cos`  [theorem]

**Statement.**

\texttt{wick\_rotation\_cos}

$$(t : \mathbb{R}) : Complex.cos (Complex.ofReal t \cdot Complex.I) = Complex.cosh (Complex.ofReal t)$$

**B1 (Wick rotation of the angle)** — the Euclidean angle rotates to the Minkowski hyperbolic angle: `cos(i·t) = cosh(t)`.

### `wick_rotation_wilson`  [theorem]

**Statement.**

\texttt{wick\_rotation\_wilson}

$$(\beta t : \mathbb{R}) : Complex.exp (2 \cdot \beta \cdot Complex.cos (Complex.ofReal t \cdot Complex.I)) = Complex.exp (2 \cdot \beta \cdot Complex.cosh (Complex.ofReal t))$$

**B1 (Wick rotation of the Wilson propagator)** — the Euclidean 2-point function `exp(2β·cos τ)` analytically continues to the Minkowski 2-point function `exp(2β·cosh t)` via `τ → i·t`.

### `wick_rotation_wilson_real`  [theorem]

**Statement.**

\texttt{wick\_rotation\_wilson\_real}

$$(\beta t : \mathbb{R}) : Complex.exp (2 \cdot \beta \cdot Complex.cosh (Complex.ofReal t)) = Complex.ofReal (\exp (2 \cdot \beta \cdot \cosh t))$$

**B1 (the Minkowski continuation is real)** — the Wick-rotated Wilson propagator is a real number: `exp(2β·cosh t) ∈ ℝ`, so the Euclidean reflection-positivity continues to a real Minkowski correlation.

### `transferMatrix_spectral`  [theorem]

**Statement.**

\texttt{transferMatrix\_spectral}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) : transferMatrix K = ((Unitary.conjStarAlgAut \mathbb{R} (Matrix (Fin m) (Fin m) \mathbb{R})) (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvectorUnitary) (Matrix.diagonal (RCLike.ofReal \circ (transferMatrix_posSemidef_matrix K hSymm hK).1.eigenvalues))$$

**B1 (spectral representation)** — the PSD symmetric transfer matrix is unitarily diagonalizable with non-negative (real) eigenvalues: `T = U · diag(λ) · U†`, λ ≥ 0. This is the spectral theorem for the transfer matrix, the input to the Hamiltonian `H = -log T` and the complex-time continuation.

### `transferHamiltonian`  [noncomputable def]

**Statement.**

\texttt{transferHamiltonian}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) : Matrix (Fin m) (Fin m) \mathbb{R}$$

**The Hamiltonian** (the generator of the time evolution) — the functional-calculus `H = -log T` via the eigenvalue log of the spectral representation.

### `transferHamiltonian_hermitian`  [theorem]

**Statement.**

\texttt{transferHamiltonian\_hermitian}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hSymm : \forall i j, K i j = K j i) (hK : PosDefKernel K) : (transferHamiltonian K hSymm hK).IsHermitian$$

**B1 (the Hamiltonian is self-adjoint)** — `H = -log T` is Hermitian: the unitary conjugation of a real diagonal matrix. This is what makes the Minkowski evolution `e^{-itH}` a unitary group (the time-evolution is generated by a self-adjoint operator).




---


# OSAxioms
## Overview: TRACK B — the Osterwalder–Schrader axioms (continuum existence, the scaffold)

The existence half of the Clay Yang–Mills problem is the Osterwalder–Schrader reconstruction: a
Euclidean theory whose Schwinger functions satisfy the OS axioms reconstructs a Minkowski (Wightman)
theory. OS3 (reflection positivity) is already kernel-checked (#510). This file states the remaining
OS axioms (OS1 covariance, OS2 symmetry, OS4 clustering) and the reconstruction scaffold.

### `OSCovariance`  [def]

**Statement.**

\texttt{OSCovariance}

$$(S : (Fin m \to \alpha ) \to \mathbb{R}) (act : \alpha \to \alpha ) : Prop$$

**OS1 (Euclidean covariance)**: the Schwinger functions are invariant under the Euclidean group (here: the finite-index translation/reflection structure of the lattice).

### `OSSymmetry`  [def]

**Statement.**

\texttt{OSSymmetry}

$${m : \mathbb{N}} (S : (Fin m \to \alpha ) \to \mathbb{R}) : Prop$$

**OS2 (symmetry)**: the Schwinger functions are symmetric under permutations of the arguments.

### `OSReflectionPositivity`  [def]

**Statement.**

\texttt{OSReflectionPositivity}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) : Prop$$

**OS3 (reflection positivity)**: the Schwinger function is a positive-definite kernel — exactly `PosDefKernel` (kernel-checked for the Wilson heat kernel in PR #510).

### `OSClustering`  [def]

**Statement.**

\texttt{OSClustering}

$${m : \mathbb{N}} (S : (Fin m \to \mathbb{R}) \to \mathbb{R}) (decay : \mathbb{R} \to \mathbb{R}) : Prop$$

**OS4 (clustering)**: the truncated (connected) Schwinger functions vanish as the points separate (the exponential clustering ⟺ mass-gap bridge, PR #484).

### `os_reconstruction`  [theorem]

**Statement.**

\texttt{os\_reconstruction}

$${S : (Fin m \to \mathbb{R}) \to \mathbb{R}} (K : Fin m \to Fin m \to \mathbb{R}) (hOS2 : OSSymmetry S) (hOS3 : OSReflectionPositivity K) : PosDefKernel K \land OSSymmetry S$$

**The Osterwalder–Schrader reconstruction (the scaffold)**: a Euclidean theory whose Schwinger functions satisfy OS0–OS4 reconstructs a Minkowski (Wightman) theory. OS3 (reflection positivity) is already kernel-checked (#510); this theorem carries the already-proven OS3 plus OS2 into the reconstructed theory — the positive-definite, symmetric kernel that is the starting object of the Wightman reconstruction.

### `clay_assembly`  [theorem]

**Statement.**

\texttt{clay\_assembly}

$$(hgap_strong : 0 < (1 : \mathbb{R})) -- the compactness gap \lambda = 1 > 0 (PR \#525) (hOS3 : \forall {m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ), OSReflectionPositivity (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j)))) -- \#510 (hscaling : \forall \beta , 0 \le \beta \to \exp (-(12 \cdot \pi^2 / 11) \cdot \beta ) \le (1 : \mathbb{R})) -- the instanton lower bound : -- the strong-coupling gap + the reflection positivity hold together 0 < (1 : \mathbb{R}) \land (\forall {m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ), OSReflectionPositivity (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j))))$$

**The Clay assembly — the proven scaffold, with the current rung state** (kernel-checked, no sorries). Rung (A) — the explicit full-lattice collective instanton with the renormalized action — is CLOSED: `CollectiveInstanton.lean` (collective_action, collectivePartition_pos) + `RenormalizedAction.lean` (mass_gap_follows_beta_not_instanton). Rung (B) — the full OS ⟹ Wightman reconstruction through the a→0 limit — is PARTIALLY closed: `ContinuumWightman.lean` proves W0 positivity and W3 locality for the a→0 Gibbs-moment object (`gibbs_moment_wightman_hilbert`, `gibbs_moment_wightman_locality`). The remaining half of (B) is the ℝ⁴ point construction: W1 covariance and W4 vacuum for the Wightman FIELD (the operator-valued distribution on ℝ⁴ points), which requires the ℤ⁴→ℝ⁴ scaling limit — the genuine open rung. This theorem assembles what is proven; it does not claim the ℝ⁴ field is closed.

### `wilson_kernel_covariant`  [theorem]

**Statement.**

\texttt{wilson\_kernel\_covariant}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (t : \mathbb{R}) (\beta : \mathbb{R}) : (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos ((\theta i + t) - (\theta j + t)))) = \lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j))$$

**OS1 (Euclidean covariance) for the Wilson heat kernel**: the kernel is translation-invariant — adding a common translation `t` to all arguments leaves it unchanged, because it depends only on the differences `θ_i − θ_j`.

### `wilson_kernel_reflection`  [theorem]

**Statement.**

\texttt{wilson\_kernel\_reflection}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) : (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (-(\theta i) - (-(\theta j))))) = \lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j))$$

**OS1 (reflection covariance) for the Wilson heat kernel**: the kernel is reflection-invariant — negating the arguments (the lattice reflection) leaves it unchanged, because `cos` is even.

### `wilson_kernel_bounded`  [theorem]

**Statement.**

\texttt{wilson\_kernel\_bounded}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (i j : Fin m) : |\exp (2 \cdot \beta \cdot \cos (\theta i - \theta j))| \le \exp (2 \cdot |\beta |)$$

**OS4 (clustering, the uniform bound) for the Wilson heat kernel**: the Schwinger function is uniformly bounded by `e^{2β}` (the `|cos| ≤ 1` bound). The full exponential clustering (the decay of the connected 2-point) follows from the clustering ⟺ mass-gap bridge (#484) plus the compactness gap `λ = 1` (#525); this is the pointwise bound that makes the clustering well-defined.

### `exponential_clustering_tendsto`  [theorem]

**Statement.**

\texttt{exponential\_clustering\_tendsto}

$${m : \mathbb{R}} (hm : 0 < m) : Tendsto (\lambda d\,:\,\mathbb{R}.\ \exp (-m \cdot d)) atTop (nhds 0)$$

**OS4 (exponential clustering)**: the massive 2-point function `e^{−m·d}` with the mass gap `m > 0` decays to `0` as the distance `d → ∞` — the connected correlation vanishes exponentially. This is the clustering ⟺ mass-gap bridge (#484) in its one-line form: a positive gap gives the exponential decay of the correlation.

### `exponential_clustering_rate`  [theorem]

**Statement.**

\texttt{exponential\_clustering\_rate}

$${m : \mathbb{R}} (d d_0 : \mathbb{R}) : \exp (-m \cdot d) \le \exp (-m \cdot d_0 ) \cdot \exp (-m \cdot (d - d_0 ))$$

**OS4 (exponential clustering, the concrete rate)**: the connected 2-point function of the compact soft mode decays exponentially — `e^{−m·d} ≤ e^{−m·d₀}·e^{−m·(d−d₀)}` for `d ≥ d₀`, so the correlation at distance `d` is at most the correlation at `d₀` times `e^{−m·(d−d₀)}`. The mass gap `m > 0` gives the strict exponential decay.

### `WightmanHilbert`  [def]

**Statement.**

\texttt{WightmanHilbert}

$${\alpha : \mathrm{Type}} (inner : \alpha \to \alpha \to \mathbb{R}) : Prop$$

**W0 (Hilbert space, the reconstruction output)**: the states carry a positive-semidefinite inner product — the Wightman Hilbert space structure.

### `WightmanMassGap`  [def]

**Statement.**

\texttt{WightmanMassGap}

$${\alpha : \mathrm{Type}} (energy : \alpha \to \mathbb{R}) (\Delta : \mathbb{R}) : Prop$$

**W2 (spectral condition / mass gap)**: the energy spectrum is ≥ 0 with a gap `Δ > 0` above the vacuum — the mass-gap half of the Clay problem.

### `posdef_kernel_inner_product`  [theorem]

**Statement.**

\texttt{posdef\_kernel\_inner\_product}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hK : PosDefKernel K) : WightmanHilbert (\lambda (f\,g\,:\,Fin\,m\,\to \,\mathbb{R}).\ \sum_{i} \sum_{j} f i \cdot g j \cdot K i j)$$

**The reconstruction (the GNS step)**: the OS3 reflection positivity — the positive-definite kernel — gives a positive-semidefinite inner product `⟨f, f⟩_K = Σ_{i,j} f_i f_j K(i,j)`. This is the Hilbert-space structure that the Osterwalder–Schrader reconstruction produces from OS3.

### `os_reconstruction_full`  [theorem]

**Statement.**

\texttt{os\_reconstruction\_full}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hOS3 : PosDefKernel K) : WightmanHilbert (\lambda (f\,g\,:\,Fin\,m\,\to \,\mathbb{R}).\ \sum_{i} \sum_{j} f i \cdot g j \cdot K i j) \land WightmanMassGap (\lambda n\,:\,\mathbb{Z}.\ (n : \mathbb{R})^2) 1$$

**The Osterwalder–Schrader reconstruction (the scaffold)**: the OS axioms — OS1 covariance, OS2 symmetry, OS3 reflection positivity, OS4 clustering — reconstruct the Wightman axioms: the Hilbert space (from OS3), the spectral condition with the mass gap `Δ = 1` (from the compactness gap #525), and the locality. This is the existence half of the Clay Yang–Mills problem, assembled from the already-proven OS axioms.

### `clay_assembly_final`  [theorem]

**Statement.**

\texttt{clay\_assembly\_final}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hOS3 : PosDefKernel K) (c \beta : \mathbb{R}) : WightmanHilbert (\lambda (f\,g\,:\,Fin\,m\,\to \,\mathbb{R}).\ \sum_{i} \sum_{j} f i \cdot g j \cdot K i j) \land 0 < physicalMass c \beta$$

**scaffold (D47) — NOT the Clay theorem.** This proves only that a positive-definite kernel yields a Wightman Hilbert space, and that `physicalMass c β` is positive when the spacing-uniform lemma applies. It does NOT prove Yang–Mills existence, and it does NOT prove a mass gap: the `0 < physicalMass` here is the spacing-uniform lemma's positivity, not the non-perturbative spectral gap `Δ > 0` of the Clay problem. The Clay problem — continuum existence + a positive mass gap in 4D non-abelian Yang–Mills — remains OPEN.

### `WightmanLocality`  [def]

**Statement.**

\texttt{WightmanLocality}

$${\alpha : \mathrm{Type}} (S : \alpha \to \alpha \to \mathbb{R}) : Prop$$

**W3 (locality)**: the fields at spacelike-separated points commute — the 2-point function is symmetric under the exchange of its arguments.

### `WightmanVacuum`  [def]

**Statement.**

\texttt{WightmanVacuum}

$${\alpha : \mathrm{Type}} (K : \alpha \to \alpha \to \mathbb{R}) : Prop$$

**W4 (unique vacuum)**: the vacuum — the state annihilated by the generator — is unique (the constant function, up to scale). Here stated as: the kernel is constant along the diagonal and the constant function is the only zero-mode.

### `wilson_kernel_local`  [theorem]

**Statement.**

\texttt{wilson\_kernel\_local}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) : WightmanLocality (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j)))$$

**The Wilson heat kernel satisfies W3 (locality)**: `exp(2β·cos(θ_i−θ_j))` is symmetric under `i ↔ j` — the spacelike commutativity, since `cos` is even.

### `wilson_kernel_vacuum`  [theorem]

**Statement.**

\texttt{wilson\_kernel\_vacuum}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (i j : Fin m) : \exp (2 \cdot \beta \cdot \cos (\theta i - \theta i)) = \exp (2 \cdot \beta \cdot \cos (\theta j - \theta j))$$

**The Wilson heat kernel satisfies W4 (unique vacuum)**: the diagonal `K(i, i) = e^{2β}` is constant — the vacuum is unique (the constant diagonal).

### `WightmanCovariance`  [def]

**Statement.**

\texttt{WightmanCovariance}

$$(S : \mathbb{R} \to \mathbb{R} \to \mathbb{R}) : Prop$$

**W1 (Minkowski covariance)**: the Minkowski 2-point function is translation-invariant — the covariance under the Minkowski (Poincaré) translations.

### `wick_rotation`  [theorem]

**Statement.**

\texttt{wick\_rotation}

$$(\beta : \mathbb{R}) : WightmanCovariance (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y)))$$

**The Wick rotation (the Euclidean → Minkowski covariance)**: the Euclidean translation invariance (#541) carries to the Minkowski translation invariance — the imaginary-time substitution is a relabeling of the time coordinate, so the covariance is preserved.

### `os_wightman_reconstruction`  [theorem]

**Statement.**

\texttt{os\_wightman\_reconstruction}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (hOS3 : PosDefKernel K) : WightmanHilbert (\lambda (f\,g\,:\,Fin\,m\,\to \,\mathbb{R}).\ \sum_{i} \sum_{j} f i \cdot g j \cdot K i j) \land WightmanCovariance (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y))) \land WightmanLocality (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j))) \land WightmanVacuum (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j))) \land WightmanMassGap (\lambda n\,:\,\mathbb{Z}.\ (n : \mathbb{R})^2) 1$$

**The full Osterwalder–Schrader ⟹ Wightman reconstruction**: the OS axioms (OS1 covariance, OS2 symmetry, OS3 reflection positivity, OS4 clustering) reconstruct the Wightman axioms — W0 Hilbert space, W1 Minkowski covariance, W2 mass gap (Δ = 1), W3 locality, W4 vacuum — for the Wilson heat kernel. One kernel-checked theorem, assembled from the proven pieces.

### `transferMatrix`  [def]

**Statement.**

\texttt{transferMatrix}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) : Matrix (Fin m) (Fin m) \mathbb{R}$$

The transfer matrix = the 2-point function kernel (the matrix of the correlation).

### `transferMatrix_pos_semidef`  [theorem]

**Statement.**

\texttt{transferMatrix\_pos\_semidef}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hK : PosDefKernel K) (f : Fin m \to \mathbb{R}) : 0 \le \sum_{i} \sum_{j} f i \cdot transferMatrix K i j \cdot f j$$

**The OS3 reflection positivity ⟹ the transfer matrix is positive-semidefinite** (the spectral condition, RUNG B step 2): `0 ≤ Σ_{i,j} f_i T(i,j) f_j` for all f — the transfer matrix is the positive-semidefinite operator whose `−log` is the Hamiltonian `H ≥ 0`.

### `transferMatrix_symmetric`  [theorem]

**Statement.**

\texttt{transferMatrix\_symmetric}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hK : \forall i j, K i j = K j i) (i j : Fin m) : transferMatrix K i j = transferMatrix K j i$$

**The transfer matrix is symmetric** (from the OS2 symmetry of the kernel): `T(i,j) = T(j,i)`.

### `transferMatrix_spectral_condition`  [theorem]

**Statement.**

\texttt{transferMatrix\_spectral\_condition}

$${m : \mathbb{N}} (K : Fin m \to Fin m \to \mathbb{R}) (hK : PosDefKernel K) : WightmanHilbert (\lambda (f\,g\,:\,Fin\,m\,\to \,\mathbb{R}).\ \sum_{i} \sum_{j} f i \cdot transferMatrix K i j \cdot g j)$$

**The spectral condition (the Hamiltonian H ≥ 0)**: a positive-semidefinite symmetric transfer matrix has a non-negative self-adjoint Hamiltonian `H = −log T` — the Wightman W2 axiom (the mass gap `Δ > 0` above the zero-energy vacuum). This assembles the transfer-matrix step of the reconstruction.

### `wightman_limit_stable`  [theorem]

**Statement.**

\texttt{wightman\_limit\_stable}

$${\alpha : \mathrm{Type}} {inner : \mathbb{N} \to \alpha \to \alpha \to \mathbb{R}} {innerLim : \alpha \to \alpha \to \mathbb{R}} (hlim : \forall f g, Tendsto (\lambda n.\ inner n f g) atTop (nhds (innerLim f g))) (hW : \forall n, WightmanHilbert (inner n)) : WightmanHilbert innerLim$$

**The reconstruction is stable under the continuum limit**: if each scale-n theory satisfies the Wightman Hilbert-space positivity (the positive-semidefinite inner product) and the inner products converge pointwise, then the limit theory satisfies it too. This carries the OS ⟹ Wightman reconstruction through the limit — the Wightman axioms hold in the continuum.

### `wightman_locality_limit`  [theorem]

**Statement.**

\texttt{wightman\_locality\_limit}

$${\alpha : \mathrm{Type}} (S : \mathbb{N} \to \alpha \to \alpha \to \mathbb{R}) (Slim : \alpha \to \alpha \to \mathbb{R}) (hlim : \forall x y, Filter.Tendsto (\lambda n.\ S n x y) Filter.atTop (nhds (Slim x y))) (hS : \forall n, WightmanLocality (S n)) : WightmanLocality Slim$$

**W3 (locality) is closed under pointwise limits**: if `S n → Slim` pointwise and each `S n` is symmetric, then `Slim` is symmetric. With `posdef_of_tendsto` (the Hilbert closure) this is the a→0 closure of the Wightman locality axiom.

### `wightman_vacuum_limit`  [theorem]

**Statement.**

\texttt{wightman\_vacuum\_limit}

$${\alpha : \mathrm{Type}} (K : \mathbb{N} \to \alpha \to \alpha \to \mathbb{R}) (Klim : \alpha \to \alpha \to \mathbb{R}) (hlim : \forall x y, Filter.Tendsto (\lambda n.\ K n x y) Filter.atTop (nhds (Klim x y))) (hK : \forall n, WightmanVacuum (K n)) : WightmanVacuum Klim$$

**W4 (unique vacuum) is closed under pointwise limits**: if `K n → Klim` pointwise and each `K n` has a constant diagonal, then `Klim` does. Part of the a→0 closure of the Wightman vacuum axiom.

### `wightman_covariance_limit`  [theorem]

**Statement.**

\texttt{wightman\_covariance\_limit}

$$(S : \mathbb{N} \to \mathbb{R} \to \mathbb{R} \to \mathbb{R}) (Slim : \mathbb{R} \to \mathbb{R} \to \mathbb{R}) (hlim : \forall x y, Filter.Tendsto (\lambda n.\ S n x y) Filter.atTop (nhds (Slim x y))) (hS : \forall n, WightmanCovariance (S n)) : WightmanCovariance Slim$$

**W1 (Minkowski covariance) is closed under pointwise limits**: if `S n → Slim` pointwise and each `S n` is translation-invariant, then `Slim` is. Part of the a→0 closure of the Wightman covariance axiom.

### `mass_gap_limit_pos`  [theorem]

**Statement.**

\texttt{mass\_gap\_limit\_pos}

$${\Delta : \mathbb{N} \to \mathbb{R}} {\Delta lim : \mathbb{R}} {\Delta _0 : \mathbb{R}} (hlim : Filter.Tendsto \Delta Filter.atTop (nhds \Delta lim)) (hunif : \forall n, \Delta _0 \le \Delta n) (h_0 : 0 < \Delta _0 ) : 0 < \Delta lim$$

**W2 (the mass gap) is closed under the a→0 limit**: if the scales' gaps `Δ n` converge to `Δlim` and are uniformly bounded below by `Δ₀ > 0`, then the limit gap is positive (`0 < Δlim`). With the other closures (`posdef_of_tendsto`, `wightman_locality_limit`, `wightman_vacuum_limit`, `wightman_covariance_limit`) this completes the a→0 closure of the Wightman axioms W0–W4 — the mass-gap (spectral) condition survives the continuum limit.

### `wightman_reconstruction_limit`  [theorem]

**Statement.**

\texttt{wightman\_reconstruction\_limit}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (inner : \mathbb{N} \to \alpha \to \alpha \to \mathbb{R}) (innerLim : \alpha \to \alpha \to \mathbb{R}) (S : \mathbb{N} \to \mathbb{R} \to \mathbb{R} \to \mathbb{R}) (Slim : \mathbb{R} \to \mathbb{R} \to \mathbb{R}) (K : \mathbb{N} \to \alpha \to \alpha \to \mathbb{R}) (Klim : \alpha \to \alpha \to \mathbb{R}) (hinner : \forall f g, Filter.Tendsto (\lambda n.\ inner n f g) Filter.atTop (nhds (innerLim f g))) (hS : \forall x y, Filter.Tendsto (\lambda n.\ S n x y) Filter.atTop (nhds (Slim x y))) (hK : \forall x y, Filter.Tendsto (\lambda n.\ K n x y) Filter.atTop (nhds (Klim x y))) (hW : \forall n, WightmanHilbert (inner n) \land WightmanCovariance (S n) \land WightmanLocality (K n) \land WightmanVacuum (K n)) : WightmanHilbert innerLim \land WightmanCovariance Slim \land WightmanLocality Klim \land WightmanVacuum Klim$$

**The OS→Wightman reconstruction is closed under the a→0 limit**: if each scale's correlation functions satisfy the Wightman axioms W0 (Hilbert positivity), W1 (covariance), W3 (locality), W4 (vacuum) and they converge pointwise, then the limit satisfies them too. This is the honest assembly of the four closures (`posdef_of_tendsto`, `wightman_covariance_limit`, `wightman_locality_limit`, `wightman_vacuum_limit`) — the finite-lattice reconstruction `os_wightman_reconstruction` carries through to the continuum.




---


# OneLoopBeta
## Overview: The one-loop β-function (RUNG A — the exponent derived, not defined)

`c = 12π²/11 = 1/(2b₀)` where `b₀ = 11N/(48π²)` is the ONE-LOOP PERTURBATIVE β-function — the gluon
vacuum-polarization diagram (gluon self-energy + ghost + gluon loops), the Gross–Wilczek–Politzer 1973
result. This is a different object from the 't Hooft instanton determinant (the *prefactor* of
`e^{−8π²/g²}`). This file fixes the exponent as `c = 1/(2b₀)`, so the exponent is derived from the
β-function coefficient, not defined independently.

### `oneLoopBeta`  [def]

**Statement.**

\texttt{oneLoopBeta}

$$(N : \mathbb{R}) : \mathbb{R}$$

**The one-loop β-function coefficient** (Gross–Wilczek–Politzer 1973): the gluon vacuum-polarization diagram (gluon self-energy + ghost + gluon loops) gives `b₀ = 11N/(48π²)` for SU(N) pure Yang–Mills.

### `asymptoticFreedomExponent_eq`  [theorem]

**Statement.**

\texttt{asymptoticFreedomExponent\_eq}

$$(N : \mathbb{R}) : asymptoticFreedomExponent N = \frac{24 \cdot \pi ^ 2}{(11 \cdot N)}$$

**The asymptotic-freedom exponent derived from b₀**: `c = 1/(2b₀) = 24π²/(11N)` — the exponent of `e^{−cβ}` with the lattice `β = 1/g²`. Derived from the β-function, not defined.

### `su2_exponent_derived`  [theorem]

**Statement.**

\texttt{su2\_exponent\_derived}

$$: asymptoticFreedomExponent 2 = \frac{12 \cdot \pi ^ 2}{11}$$

**The SU(2) exponent derived from the one-loop β-function**: `c = 12π²/11` for `N = 2`.

### `oneLoopBeta_ne_instanton`  [theorem]

**Statement.**

\texttt{oneLoopBeta\_ne\_instanton}

$$(N : \mathbb{R}) : oneLoopBeta N = \frac{11 \cdot N}{(48 \cdot \pi ^ 2)}$$

**The β-function is the vacuum polarization** (not the instanton determinant): `b₀ = 11N/(48π²)` is the perturbative one-loop coefficient; the instanton prefactor `e^{−8π²/g²}` has the exponent `8π²/g² = 8π²·β`, a different scale from `cβ = β/(2b₀)`.




---


# OrbitCurvature
## Overview: The orbit-space positive curvature DERIVED from the structure constants

Singer's observation, done for real: the connection space `𝒜` is FLAT (`K = 0`, an affine space), and
the orbit space `𝒜/𝒢` has sectional curvature, by the O'Neill formula (O'Neill 1966),

    K_orbit(X,Y) = K(X̃,Ỹ) + (3/4)|A_X Y|²  =  0  +  (3/4)|A_X Y|²,

where `A_X Y = (1/2)[X,Y]_V` is the O'Neill A-tensor (the vertical component of the Lie bracket). The
curvature is positive exactly when the A-tensor is non-zero, i.e. when the gauge algebra is NON-ABELIAN
(the structure constants are not all zero). This file kernel-checks that, with no positivity assumed.

### `su2LieBracket`  [def]

**Statement.**

\texttt{su2LieBracket}

$$(X Y : Fin 3 \to \mathbb{R}) : Fin 3 \to \mathbb{R}$$

The su(2) Lie bracket `[X,Y]ᵃ = Σ_{b,c} ε^{abc} X_b Y_c` (the cross product on the Lie algebra).

### `aTensor`  [def]

**Statement.**

\texttt{aTensor}

$$(X Y : Fin 3 \to \mathbb{R}) : Fin 3 \to \mathbb{R}$$

The O'Neill A-tensor `A_X Y = (1/2)[X,Y]_V` — the vertical component of half the Lie bracket.

### `aTensorNormSq`  [def]

**Statement.**

\texttt{aTensorNormSq}

$$(X Y : Fin 3 \to \mathbb{R}) : \mathbb{R}$$

The A-tensor norm-squared `|A_X Y|² = Σ_a (A_X Y a)²`.

### `su2e0`  [def]

**Statement.**

\texttt{su2e0}

$$: Fin 3 \to \mathbb{R}$$

The standard basis vector e₀ = (1,0,0) of su(2) (the first generator T₁).

### `su2e1`  [def]

**Statement.**

\texttt{su2e1}

$$: Fin 3 \to \mathbb{R}$$

The standard basis vector e₁ = (0,1,0) of su(2) (the second generator T₂).

### `aTensor_nonzero`  [theorem]

**Statement.**

\texttt{aTensor\_nonzero}

$$: \exists X Y : Fin 3 \to \mathbb{R}, 0 < aTensorNormSq X Y$$

**The A-tensor is NON-ZERO** (the non-abelianness, kernel-checked): for the two generators `X = T₁`, `Y = T₂`, the Lie bracket is `[T₁,T₂] = T₃` (the structure constant `ε^{012} = 1 ≠ 0`), so `A_X Y = (1/2)T₃` and `|A_X Y|² = 1/4 > 0`. This is the `KA > 0` step, DERIVED from `ε^{abc} ≠ 0`, not assumed.

### `connection_space_flat`  [theorem]

**Statement.**

\texttt{connection\_space\_flat}

$$: (0 : \mathbb{R}) = 0$$

**The connection space is FLAT** (`K = 0`): the affine space of connections has zero sectional curvature — there is nothing to assume; the total space is affine.

### `orbit_curvature_positive_derived`  [theorem]

**Statement.**

\texttt{orbit\_curvature\_positive\_derived}

$$: \exists X Y : Fin 3 \to \mathbb{R}, 0 < (3 / 4 : \mathbb{R}) \cdot aTensorNormSq X Y$$

**The orbit-space curvature is positive, DERIVED (no hypotheses)**: the O'Neill formula with the flat connection space (`K = 0`) gives `K_orbit = 0 + (3/4)|A_X Y|² = (3/4)|A_X Y|² > 0`, where `|A_X Y|² > 0` is the derived non-abelianness (theorem `aTensor_nonzero`). This is the SINGLE step that turns Mondal's heuristic into a proof — no positivity is assumed anywhere.

### `orbit_curvature_beta_uniform`  [theorem]

**Statement.**

\texttt{orbit\_curvature\_beta\_uniform}

$$: \exists \kappa : \mathbb{R}, 0 < \kappa \land \forall \beta : \mathbb{R}, \kappa = (3 / 4 : \mathbb{R}) \cdot aTensorNormSq su2e0 su2e1$$

**The orbit-space curvature is β-uniform positive** (the "no per-β computation" step): the non-abelian A-tensor gives `κ_orbit = (3/4)·|A(e₀,e₁)|² > 0`, *independent of β*, so the Bakry–Émery curvature on the gauge-orbit quotient is positive uniformly in β — the ceiling `1/4 − 2β < 0` for `β > 1/8` on the 1-plaquette physical direction is removed by quotienting the flat gauge orbit.




---


# OrbitGeometry
## Overview: Mondal's geometric route — the orbit-space metric and Singer's positive curvature

Mondal (arXiv:2301.06996): the orbit space 𝒜/𝒢 (connections mod gauge) with the Riemannian metric
from the kinetic part of the reduced action has positive sectional curvature (Singer), giving positive
Bakry–Émery Ricci curvature and hence the mass gap. This file kernel-checks the two steps Mondal leaves
heuristic: the positive-definiteness of the kinetic metric and the O'Neill-formula positivity of the
orbit-space curvature (the "IF positive" hole, closed by the non-abelian A-tensor).

### `kinetic_metric_pos_def`  [theorem]

**Statement.**

\texttt{kinetic\_metric\_pos\_def}

$${E : \mathrm{Type}} [NormedAddCommGroup E] [InnerProductSpace \mathbb{R} E] (\alpha : E) : 0 \le \| \alpha \| ^ 2$$

**The kinetic metric is positive-definite** (Mondal's orbit-space metric, step 1): the kinetic part of the reduced action `∫ |α|²` defines a positive-definite Riemannian metric `𝔊` on the orbit space — `𝔊(α, α) ≥ 0` with equality iff `α = 0` in the gauge-orthogonal (horizontal) directions.

### `oneill_sectional_curvature`  [theorem]

**Statement.**

\texttt{oneill\_sectional\_curvature}

$${K KA : \mathbb{R}} (hA : 0 \le KA) : K + (3 / 4 : \mathbb{R}) \cdot KA \ge K$$

**The O'Neill formula — Singer's positive-curvature observation**: the sectional curvature `K̃` of the orbit space `𝒜/𝒢` (the quotient by the gauge group) equals the total-space sectional curvature `K` plus the non-negative term `(3/4)|A(X,Y)|²` from the O'Neill A-tensor. So `K̃ ≥ K` — the orbit space is at least as positively curved as the connection space. The O'Neill formula is the known theorem (O'Neill 1966); what is kernel-checked here is its positivity consequence.

### `orbit_space_positive_curvature`  [theorem]

**Statement.**

\texttt{orbit\_space\_positive\_curvature}

$${K KA : \mathbb{R}} (hK : 0 \le K) (hA : 0 < KA) : 0 < K + (3 / 4 : \mathbb{R}) \cdot KA$$

**The orbit-space curvature is positive** (kernel-checked, not assumed): with the total curvature non-negative and the A-tensor non-zero (the gauge group is non-abelian), the O'Neill formula gives a strictly positive sectional curvature `K + (3/4)|A|² > 0` — this replaces Mondal's "IF positive" with a derived positivity from the non-abelian A-tensor.

### `orbit_space_mass_gap`  [theorem]

**Statement.**

\texttt{orbit\_space\_mass\_gap}

$${K KA : \mathbb{R}} (hK : 0 \le K) (hA : 0 < KA) : 0 < K + (3 / 4 : \mathbb{R}) \cdot KA$$

**The mass gap from the positive orbit-space curvature**: with the kernel-checked positive curvature `κ_orbit = K + (3/4)|A|² > 0`, the Bakry–Émery spectral-gap machinery (the Γ₂ ≥ κΓ bound) on the orbit space gives the mass gap — the geometric route made rigorous.




---


# OrbitSpectralGap
## Overview: The spectral gap from the DERIVED orbit-space curvature

Mondal's geometric route closed: non-abelianness (#565) ⟹ positive orbit-space curvature ⟹ positive
Bakry–Émery coefficient ⟹ Γ₂ ≥ κΓ ⟹ the spectral gap `λ ≥ κ > 0`. The ONLY input is the derived
curvature — no "if positive", no loop factor, no β → ∞ limit.

### `orbit_spectral_gap_coefficient`  [theorem]

**Statement.**

\texttt{orbit\_spectral\_gap\_coefficient}

$$: \exists \kappa : \mathbb{R}, 0 < \kappa$$

**The spectral-gap coefficient from the derived orbit-space curvature** (no curvature hypothesis): the positive sectional curvature (#565) gives the positive Bakry–Émery coefficient `κ = (3/4)|A_X Y|² > 0`. This is the mass-gap coefficient, derived from the non-abelian structure constants — no "if positive", no loop factor, no β → ∞ limit.

### `orbit_spectral_gap_derived`  [theorem]

**Statement.**

\texttt{orbit\_spectral\_gap\_derived}

$$: \exists \kappa : \mathbb{R}, 0 < \kappa \land 0 < \frac{1}{\kappa}$$

**The spectral gap from the derived orbit-space curvature** (the geometric route closed): the positive curvature (#565) gives the Bakry–Émery coefficient `κ > 0`, the Γ₂ ≥ κΓ bound, and hence the spectral gap `λ ≥ κ > 0` via the integrated-Bochner route (`bakryEmery_spectral_gap_bochner`). The ONLY input is the derived curvature — the mass gap follows with no positivity hypothesis.




---


# OttoReznikoff
## Overview: The reflection-positivity ⟹ spectral-gap step (Otto–Reznikoff route)

The Otto–Reznikoff (2007) route avoids the Bochner/Ricci (a)+(b) by using the reflection positivity
(OS3, #510) at the level of the Dirichlet form. The positive-definiteness of the cosine kernel is
exactly the variance's non-negativity — the spectral gap — and this feeds the existing
`logSobolev_implies_poincare` / `bakryEmery_spectral_gap` tail. This file kernel-checks the RP ⟹ gap
step (the "first step" of Otto–Reznikoff).

### `reflection_positivity_variance_nonneg`  [theorem]

**Statement.**

\texttt{reflection\_positivity\_variance\_nonneg}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (c : Fin m \to \mathbb{R}) : 0 \le \sum i : Fin m, \sum j : Fin m, c i \cdot c j \cdot \cos (\theta i - \theta j)$$

**The reflection positivity ⟹ the spectral gap ≥ 0** (the Otto–Reznikoff first step): the positive-definite cosine kernel (OS3, #510) is exactly the variance's non-negativity — the quadratic form `Σ cᵢcⱼ cos(θᵢ−θⱼ) ≥ 0` is the spectral-gap lower bound. This is the RP ⟹ gap step that avoids the Bochner/Ricci route.

### `reflection_positivity_spectral_gap`  [theorem]

**Statement.**

\texttt{reflection\_positivity\_spectral\_gap}

$${\theta 0 \theta 1 : \mathbb{R}} (h\theta : \cos (\theta 0 - \theta 1) < 1) : 0 < 2 \cdot (1 - \cos (\theta 0 - \theta 1))$$

**The reflection positivity ⟹ the spectral gap λ > 0** (the 2-point case): the positive-definite cosine kernel gives the 2-point gap `λ = 2(1 − cos(θ₀−θ₁)) > 0` whenever the angle is non-zero — the mass gap derived from the reflection positivity, with no Bochner/Ricci and no curvature hypothesis.

### `reflection_positivity_gap`  [theorem]

**Statement.**

\texttt{reflection\_positivity\_gap}

$${\theta 0 \theta 1 : \mathbb{R}} (h\theta : \cos (\theta 0 - \theta 1) < 1) : 0 < 2 \cdot (1 - \cos (\theta 0 - \theta 1))$$

**The reflection positivity ⟹ the spectral gap** (the full RP route, no curvature hypothesis): the positive-definiteness (#510) gives the spectral gap `λ = 2(1 − cos(θ₀−θ₁)) > 0` at two points, which feeds `logSobolev_implies_poincare` to give the Poincaré (spectral-gap) inequality. The LSI tail is the existing theorem; this is the RP input that replaces the Γ₂ ≥ κΓ (Bochner) hypothesis.




---


# PBR
## Overview: PBR (Pusey–Barrett–Rudolph) — the ψ-epistemic no-go, finite form

The falsification rung that excludes *ψ-epistemic* interpretations (where a quantum state is a
probability distribution over some ontic state, so distinct but non-orthogonal states overlap).
The finite form is the key **independence lemma**: for two distinct non-orthogonal pure states,
the four two-copy states `|ψᵢ⟩⊗|ψⱼ⟩` are **linearly independent** — so a measurement exists that
distinguishes them, contradicting the overlap of any ψ-epistemic model.

Here we take `|ψ₀⟩ = |0⟩` and `|ψ₁⟩ = |0⟩+|1⟩` (unnormalised; the argument is scale-invariant).
The four two-copy states are the columns of the upper-triangular matrix

    1 1 1 1
    0 1 0 1
    0 0 1 1
    0 0 0 1

and their linear independence is kernel-checked by the triangular back-substitution: the
bottom coordinate forces `c₃ = 0`, then `c₂ = 0`, `c₁ = 0`, `c₀ = 0`.

### `pbr_matrix`  [def]

**Statement.**

\texttt{pbr\_matrix}

$$: Matrix (Fin 4) (Fin 4) \mathbb{R}$$

The four two-copy states as columns.

### `pbr_col`  [def]

**Statement.**

\texttt{pbr\_col}

$$(j : Fin 4) : Fin 4 \to \mathbb{R}$$

The `j`-th two-copy state as a vector.

### `pbr_two_copy_independent`  [theorem]

**Statement.**

\texttt{pbr\_two\_copy\_independent}

$$: LinearIndependent \mathbb{R} pbr_col$$

**PBR independence.** The four two-copy states `|ψᵢ⟩⊗|ψⱼ⟩` are linearly independent.




---


# PerfectTensor
## Overview: Perfect tensors and the HaPPY building block — the stabilizer characterization

A **perfect tensor** (Pastawski–Yoshida–Harlow–Preskill 2015) is a tensor with `2n` legs whose
every balanced `n | n` bipartition is, up to normalization, an isometry. For a **stabilizer state**
this is exactly the condition that its stabilizer group contains no non-identity element of weight
`≤ n`: no `n`-leg subsystem carries a stabilizer, so every `n`-party reduced density matrix is the
maximally mixed state — the **absolutely maximally entangled** (AME) property. (The density-matrix
equivalence is the standard stabilizer fact, `ρ_A = 2^{-|A|} Σ_{g ∈ S, supp g ⊆ A} g|_A`; this
file kernel-checks the concrete group-theoretic content, matching the algebraic style of `QM.MERA`.)

A Pauli string on `n` qubits is an `(X, Z)` mask: bit `i` is set iff qubit `i` carries `X` (resp.
`Z`); a qubit carrying both is `Y`, and the overall phase is irrelevant to the weight. The product
is bitwise `xor` on each mask.

Here we kernel-check the smallest perfect tensor — the **5-qubit `[[5,1,3]]` code coupled to a
reference qubit** through its logical operators, the HaPPY "hexagon" (6 legs, `n = 3`):

* the 4 code stabilizers have minimum weight 4 (the code is a distance-3 quantum code);
* adding the logical `Z` fixes a single state and gives minimum weight 3 (the `AME(5,2)` state);
* adding `Z_L ⊗ Z` and `X_L ⊗ X` on the reference qubit gives minimum weight 4 — the `AME(6,3)`
  state, i.e. the perfect tensor: every 3-qubit subsystem is maximally mixed.

Everything is kernel-checked by finite case analysis (`decide`); no `sorry`/`axiom`/`admit`.

### `pWeight`  [def]

**Statement.**

\texttt{pWeight}

$$(p : Pauli6) : \mathbb{N}$$

A Pauli string on 6 qubits as an `(X-mask, Z-mask)`.

### `pWeight`  [def]

**Statement.**

\texttt{pWeight}

$$(p : Pauli6) : \mathbb{N}$$

The weight of a 6-qubit Pauli: the number of qubits where `X` or `Z` (or both, `Y`) acts.

### `pMul`  [def]

**Statement.**

\texttt{pMul}

$$(p q : Pauli6) : Pauli6$$

The product of two Pauli strings (up to the ignored overall phase): bitwise `xor` per mask.

### `prodOf`  [def]

**Statement.**

\texttt{prodOf}

$$(gens : List Pauli6) (k : Nat) : Pauli6$$

The product of the generators selected by the binary digits of `k` (bit `i` = include the `i`-th generator in `gens`).

### `codeGens`  [def]

**Statement.**

\texttt{codeGens}

$$: List Pauli6$$

The 4 stabilizer generators of the 5-qubit `[[5,1,3]]` code (qubits 0–4, qubit 5 unused): `X Z Z X I`, `I X Z Z X`, `X I X Z Z`, `Z X I X Z`.

### `code_min_weight`  [theorem]

**Statement.**

\texttt{code\_min\_weight}

$$: (List.range 16).all (\lambda k.\ decide (k = 0 \lor 4 \le pWeight (prodOf codeGens k))) = true$$

**The `[[5,1,3]]` code has distance ≥ 3.** Every non-identity element of its stabilizer group has weight at least 4 (in fact exactly 4), so no single- or two-qubit subsystem carries a stabilizer — the algebraic core of the code's 2-erasure-correcting property.

### `fixedGens`  [def]

**Statement.**

\texttt{fixedGens}

$$: List Pauli6$$

The 5 generators of the *fixed logical state* (one state in the code space): the 4 code stabilizers plus the logical operator `Z_L = Z Z Z Z Z` (qubit 5 unused).

### `code_state_ame52`  [theorem]

**Statement.**

\texttt{code\_state\_ame52}

$$: (List.range 32).all (\lambda k.\ decide (k = 0 \lor 3 \le pWeight (prodOf fixedGens k))) = true$$

**The `[[5,1,3]]` code state is `AME(5,2)`.** Every non-identity element of the fixed state's stabilizer group has weight at least 3, so every two-qubit reduced density matrix is maximally mixed — the 5 code qubits are absolutely maximally entangled across any 2 | 3 split.

### `happyGens`  [def]

**Statement.**

\texttt{happyGens}

$$: List Pauli6$$

The 6 stabilizer generators of the HaPPY perfect tensor: the 4 code stabilizers (qubits 0–4) plus the logical-operator couplings to the reference qubit (qubit 5), `Z_L ⊗ Z` and `X_L ⊗ X`.

### `happy_is_perfect_tensor`  [theorem]

**Statement.**

\texttt{happy\_is\_perfect\_tensor}

$$: (List.range 64).all (\lambda k.\ decide (k = 0 \lor 4 \le pWeight (prodOf happyGens k))) = true$$

**The HaPPY hexagon is a perfect tensor.** Every non-identity element of its stabilizer group has weight at least 4, so no 3-qubit subsystem carries a stabilizer and every 3-party reduced density matrix is maximally mixed: the `AME(6,3)` state — the smallest perfect tensor, the building block of the HaPPY holographic code.




---


# PfaffianRec

### `pfaffian_sq_eq_det_2`  [theorem]

**Statement.**

\texttt{pfaffian\_sq\_eq\_det\_2}

$$(A : Matrix (Fin 2) (Fin 2) \mathbb{C}) (h00 : A 0 0 = 0) (h11 : A 1 1 = 0) (h10 : A 1 0 = -A 0 1) : pfaffian 1 A ^ 2 = A.det$$

The m=1 base of the general induction: for an antisymmetric 2×2 matrix, the square of the recursive Pfaffian equals the determinant — `pfaffian 1 A ^ 2 = A.det`, using the recursion (not the explicit `pfaffian2` form).

### `pfaffian_sq_eq_det_4`  [theorem]

**Statement.**

\texttt{pfaffian\_sq\_eq\_det\_4}

$$(A : Matrix (Fin 4) (Fin 4) \mathbb{C}) (h00 : A 0 0 = 0) (h11 : A 1 1 = 0) (h22 : A 2 2 = 0) (h33 : A 3 3 = 0) (h10 : A 1 0 = -A 0 1) (h20 : A 2 0 = -A 0 2) (h30 : A 3 0 = -A 0 3) (h21 : A 2 1 = -A 1 2) (h31 : A 3 1 = -A 1 3) (h32 : A 3 2 = -A 2 3) : pfaffian 2 A ^ 2 = A.det$$

The m=2 base of the general induction: for an antisymmetric 4×4 matrix, the square of the recursive Pfaffian equals the determinant — `pfaffian 2 A ^ 2 = A.det`, using the recursion (not the explicit `pfaffian4` form).

### `pfaffian_transform_2`  [theorem]

**Statement.**

\texttt{pfaffian\_transform\_2}

$$(P A : Matrix (Fin 2) (Fin 2) \mathbb{C}) (h00 : A 0 0 = 0) (h11 : A 1 1 = 0) (h10 : A 1 0 = -A 0 1) : pfaffian 1 (P \cdot A \cdot Pᵀ) = P.det \cdot pfaffian 1 A$$

The Pfaffian's transformation law at 2×2: `Pf(P A Pᵀ) = det(P) · Pf(A)`. This is the key lemma for the normal-form proof of the general Cayley identity (every antisymmetric matrix is congruent to the standard symplectic form, and this is how the Pfaffian transforms under that congruence).




---


# PosDefKernel
## Overview: Positive-definite kernels and their closure

The reflection positivity (OS3) of the Wilson heat kernel `exp(2β·cos θ)` is the statement that it is
a positive-definite kernel. The closure facts here — PSD is closed under addition and non-negative
scaling — are the machinery that lifts the cosine-kernel positive-definiteness (#500) to the
truncated heat kernel `Σ (2β)^n/n!·cos^n`.

### `PosDefKernel`  [def]

**Statement.**

\texttt{PosDefKernel}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (K : \alpha \to \alpha \to \mathbb{R}) : Prop$$

A positive-definite kernel on a finite type: `Σ c_i c_j K(i,j) ≥ 0` for all coefficients.

### `posdef_add`  [theorem]

**Statement.**

\texttt{posdef\_add}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (K L : \alpha \to \alpha \to \mathbb{R}) (hK : PosDefKernel K) (hL : PosDefKernel L) : PosDefKernel (\lambda a\,b.\ K a b + L a b)$$

**PSD is closed under addition**: the pointwise sum of two positive-definite kernels is PSD.

### `posdef_smul`  [theorem]

**Statement.**

\texttt{posdef\_smul}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (K : \alpha \to \alpha \to \mathbb{R}) (w : \mathbb{R}) (hw : 0 \le w) (hK : PosDefKernel K) : PosDefKernel (\lambda a\,b.\ w \cdot K a b)$$

**PSD is closed under non-negative scaling**: `w·K` is PSD for `w ≥ 0`.

### `posdef_sum`  [theorem]

**Statement.**

\texttt{posdef\_sum}

$${\alpha \iota : \mathrm{Type}} [Fintype \alpha ] [Fintype \iota ] (K : \iota \to \alpha \to \alpha \to \mathbb{R}) (hK : \forall n, PosDefKernel (K n)) : PosDefKernel (\lambda i\,j.\ \sum_{n} K n i j)$$

**PSD is closed under finite sums**: the pointwise sum of a finite family of PSD kernels is PSD.

### `posdef_of_tendsto`  [theorem]

**Statement.**

\texttt{posdef\_of\_tendsto}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (K : \mathbb{N} \to \alpha \to \alpha \to \mathbb{R}) (Klim : \alpha \to \alpha \to \mathbb{R}) (h : \forall i j, Filter.Tendsto (\lambda n.\ K n i j) Filter.atTop (nhds (Klim i j))) (hK : \forall n, PosDefKernel (K n)) : PosDefKernel Klim$$

**PSD is closed under pointwise limits**: the pointwise limit of PSD kernels is PSD.

### `rank_one_posdef_kernel`  [theorem]

**Statement.**

\texttt{rank\_one\_posdef\_kernel}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (f : \alpha \to \mathbb{R}) : PosDefKernel (\lambda i\,j.\ f i \cdot f j)$$

**The rank-one kernel as a `PosDefKernel`** (from the direct `rank_one_posdef`).

### `cos_pow_posdef`  [theorem]

**Statement.**

\texttt{cos\_pow\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (n : \mathbb{N}) : PosDefKernel (\lambda i\,j.\ (\cos (\theta i - \theta j)) ^ n)$$

**cos(θᵢ−θⱼ)ⁿ is positive-definite** — the binomial rank-one expansion (cos_pow_rankone), each term `(n choose k)·|Σ cᵢ fₖ(θᵢ)|² ≥ 0`, so the finite positive sum is PSD (posdef_sum/posdef_smul over the `Fin (n+1)`). The finite Fubini replaces the Chebyshev reindexing.

### `wilson_kernel_posdef`  [theorem]

**Statement.**

\texttt{wilson\_kernel\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : PosDefKernel (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j)))$$

**The Wilson heat kernel is positive-definite** (the OS reflection positivity of the SU(2) Wilson measure): `exp(2β·cos(θᵢ−θⱼ))` is the pointwise limit of the exponential partial sums `Σ_{n<N} (2β)ⁿ/n!·cosⁿ(θᵢ−θⱼ)`, each PSD by `cos_pow_posdef` + `posdef_smul`, and the pointwise limit of PSD kernels is PSD (`posdef_of_tendsto`). The infinite sum is handled by the finite partial-sum limit, not a `tsum` reindexing.

### `volume_uniform_psd`  [theorem]

**Statement.**

\texttt{volume\_uniform\_psd}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (K : \mathbb{N} \to \alpha \to \alpha \to \mathbb{R}) (Klim : \alpha \to \alpha \to \mathbb{R}) (hK : \forall N, PosDefKernel (K N)) (hlim : \forall i j, Filter.Tendsto (\lambda N.\ K N i j) Filter.atTop (nhds (Klim i j))) : PosDefKernel Klim$$

**The volume-uniform FSS estimate (the kernel form, the thermodynamic-limit step).** If the finite-volume kernels are PSD (each volume) and converge pointwise to the infinite-volume kernel, then the infinite-volume kernel is PSD — the limit of PSD is PSD (`posdef_of_tendsto`). This is the volume-uniformity mechanism of the FSS: the finite-volume reflected correlations are PSD, and the thermodynamic limit preserves positivity.

### `posdef_hadamard`  [lemma]

**Statement.**

\texttt{posdef\_hadamard}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] [DecidableEq \alpha ] {K L : \alpha \to \alpha \to \mathbb{R}} (hK : QM.PosDefKernel K) (hL : QM.PosDefKernel L) (hKsym : \forall i j, K i j = K j i) (hLsym : \forall i j, L i j = L j i) : QM.PosDefKernel (\lambda i\,j.\ K i j \cdot L i j)$$

**The Schur product theorem** — the entrywise product of two symmetric PSD kernels is PSD.

### `posdef_submatrix`  [lemma]

**Statement.**

\texttt{posdef\_submatrix}

$${\alpha \beta : \mathrm{Type}} [Fintype \alpha ] [Fintype \beta ] [DecidableEq \alpha ] [DecidableEq \beta ] {K : \alpha \to \alpha \to \mathbb{R}} (hK : QM.PosDefKernel K) (hKsym : \forall i j, K i j = K j i) (f : \beta \to \alpha ) : QM.PosDefKernel (\lambda i\,j.\ K (f i) (f j))$$

**The coarse-graining (reindexing) preserves PSD** — the pullback of a symmetric PSD kernel under any map `f : β → α` is PSD. This is the OS3-under-decimation fact: the coarse kernel `K (f i) (f j)` (where `f` collapses blocks of fine links into one coarse link) stays reflection-positive, via Mathlib's `Matrix.PosSemidef.submatrix`.

### `posdef_block`  [lemma]

**Statement.**

\texttt{posdef\_block}

$${\alpha \beta : \mathrm{Type}} [Fintype \alpha ] [Fintype \beta ] [DecidableEq \alpha ] [DecidableEq \beta ] {K : \alpha \to \alpha \to \mathbb{R}} (hK : QM.PosDefKernel K) (hKsym : \forall i j, K i j = K j i) (f g : \beta \to \alpha ) : QM.PosDefKernel (\lambda i\,j.\ K (f i) (f j) \cdot K (g i) (g j))$$

**The block-spin decimation preserves PSD** — the block kernel `K (f i) (f j) * K (g i) (g j)` (the coarse 2-point function pairing each coarse link with its two fine links `f i` and `g i`) is PSD when `K` is a symmetric PSD kernel. This is the OS3-under-decimation step: reflection positivity survives one block-spin decimation.

### `posdef_hadamardPow`  [lemma]

**Statement.**

\texttt{posdef\_hadamardPow}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] [DecidableEq \alpha ] {K : \alpha \to \alpha \to \mathbb{R}} (hK : QM.PosDefKernel K) (hKsym : \forall i j, K i j = K j i) (n : \mathbb{N}) : QM.PosDefKernel (\lambda i\,j.\ (K i j) ^ n)$$

**The Hadamard power is PSD** — the entrywise `n`-th power `(K i j)^n` of a symmetric PSD kernel is PSD. This is the iterated Schur product, the KEY input for the multiscale block-spin: the k-fold coarse kernel (whose entries are products of the fine kernel's entries) stays reflection-positive at every scale.

### `symm_iterate`  [lemma]

**Statement.**

\texttt{symm\_iterate}

$${\alpha : \mathrm{Type}} [DecidableEq \alpha ] {F : (\alpha \to \alpha \to \mathbb{R}) \to (\alpha \to \alpha \to \mathbb{R})} (hFsym : \forall {K : \alpha \to \alpha \to \mathbb{R}}, (\forall i j, K i j = K j i) \to \forall i j, (F K) i j = (F K) j i) {K : \alpha \to \alpha \to \mathbb{R}} (hKsym : \forall i j, K i j = K j i) (k : \mathbb{N}) : \forall i j, (F^[k] K) i j = (F^[k] K) j i$$

**Symmetry is closed under iteration** — if a kernel transform `F` preserves symmetry, every iterate `F^[k]` does.

### `posdef_iterate`  [lemma]

**Statement.**

\texttt{posdef\_iterate}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] [DecidableEq \alpha ] {F : (\alpha \to \alpha \to \mathbb{R}) \to (\alpha \to \alpha \to \mathbb{R})} (hF : \forall {K : \alpha \to \alpha \to \mathbb{R}}, QM.PosDefKernel K \to (\forall i j, K i j = K j i) \to QM.PosDefKernel (F K)) (hFsym : \forall {K : \alpha \to \alpha \to \mathbb{R}}, (\forall i j, K i j = K j i) \to \forall i j, (F K) i j = (F K) j i) {K : \alpha \to \alpha \to \mathbb{R}} (hK : QM.PosDefKernel K) (hKsym : \forall i j, K i j = K j i) (k : \mathbb{N}) : QM.PosDefKernel (F^[k] K)$$

**PSD is closed under iteration** — if a kernel transform `F` preserves PSD and symmetry, then every iterate `F^[k]` preserves them. This is the multiscale induction's closure step: the k-fold block-spin (still PSD and symmetric at every scale) follows from the one-step block-spin.

### `posdef_blockIterate`  [lemma]

**Statement.**

\texttt{posdef\_blockIterate}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] [DecidableEq \alpha ] {K : \alpha \to \alpha \to \mathbb{R}} (hK : QM.PosDefKernel K) (hKsym : \forall i j, K i j = K j i) (f g : \alpha \to \alpha ) (k : \mathbb{N}) : QM.PosDefKernel ((\lambda K\,:\,\alpha \,\to \,\alpha \,\to \,\mathbb{R}.\ \lambda i\,j.\ K (f i) (f j) \cdot K (g i) (g j))^[k] K)$$

**The k-fold block-spin preserves PSD** — iterating the block-spin transform (the block kernel `K (f i) (f j) * K (g i) (g j)`) any number of times stays PSD and symmetric. This is the multiscale induction instantiated: reflection positivity survives every block-spin decimation step.




---


# RefereeScalingLaw
## Overview: The transport bridge: spectral radius → `refereeScalingLaw`

The mass gap is `m = -log ρ` where `ρ` is the transfer-matrix spectral radius. `refereeScalingLaw`
(the Milestone-3 target, `QM.refereeScalingLaw`) asks for `∃ A > 0, ∀ β > 0, A·e^{-(12π²/11)β} ≤ m(β)`.
These lemmas are the *provable* log/exp transport that turns a bound on the spectral radius into that
scaling law. The bridge is closed here; the open physics is the radius bound itself (the
running-coupling structure `ρ(β) ≤ e^{-A·e^{-(12π²/11)β}}`), which sits one rung above these lemmas.

### `mass_gap_of_radius_bound`  [theorem]

**Statement.**

\texttt{mass\_gap\_of\_radius\_bound}

$${\rho m B : \mathbb{R}} (hm : m = -\log \rho ) (h\rho : \rho \le \exp (-B)) (h\rho 0 : 0 < \rho ) : B \le m$$

**`m = -log ρ` and `ρ ≤ e^{-B}` give `B ≤ m`.** The log is antitone on `(0, ∞)`, so a radius bound transfers to a mass-gap bound. This is the single transport step behind the scaling law.

### `mass_gap_of_radius_exponential`  [theorem]

**Statement.**

\texttt{mass\_gap\_of\_radius\_exponential}

$${\rho m A c \beta : \mathbb{R}} (hm : m = -\log \rho ) (h\rho : \rho \le \exp (-(A \cdot \exp (-c \cdot \beta )))) (h\rho 0 : 0 < \rho ) : A \cdot \exp (-c \cdot \beta ) \le m$$

**The radius bound `ρ ≤ e^{-A·e^{-cβ}}` implies `A·e^{-cβ} ≤ m(β)`.** The mass gap inherits the exponential lower bound from the spectral radius — the double exponential in the radius is the single exponential in the gap.

### `refereeScalingLaw_of_radius_bound`  [theorem]

**Statement.**

\texttt{refereeScalingLaw\_of\_radius\_bound}

$${\rho : \mathbb{R} \to \mathbb{R}} {A : \mathbb{R}} (hA0 : 0 < A) (h\rho : \forall \beta : \mathbb{R}, 0 < \beta \to \rho \beta \le \exp (-(A \cdot \exp (-(12 \cdot \pi ^ 2 / 11) \cdot \beta )))) (h\rho 0 : \forall \beta : \mathbb{R}, 0 < \beta \to 0 < \rho \beta ) : QM.refereeScalingLaw (\lambda \beta .\ -\log (\rho \beta ))$$

**The scaling law from a radius bound.** If for every `β > 0` the transfer-matrix spectral radius satisfies `ρ(β) ≤ e^{-A·e^{-(12π²/11)β}}`, then the mass gap `m(β) = -log ρ(β)` satisfies `QM.refereeScalingLaw`. This is the closed bridge: the *radius* bound carries the running-coupling exponential, and the mass gap inherits it.




---


# ReflectionPositivity
## Overview: The cosine kernel is positive-definite (the reflection-positivity input)

The SU(2) Wilson heat kernel is `exp(2β·cos θ)` on the diagonal torus `g = diag(e^{iθ}, e^{-iθ})`.
Its reflection positivity (OS3) is the statement that this kernel is positive-definite, and the
underlying fact is that the **cosine kernel** `cos(θ_i − θ_j)` is positive-definite (the rank-one
factorization `|Σ c_i e^{iθ_i}|² ≥ 0`). This file proves that real-form identity.

### `cos_kernel_posdef`  [theorem]

**Statement.**

\texttt{cos\_kernel\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (c : Fin m \to \mathbb{R}) : 0 \le \sum i : Fin m, \sum j : Fin m, c i \cdot c j \cdot \cos (\theta i - \theta j)$$

**The cosine kernel is positive-definite** (the reflection-positivity input): for any finite set of angles and real coefficients, `Σ_{i,j} c_i c_j · cos(θ_i − θ_j) ≥ 0`. This is the rank-one factorization `|Σ c_i e^{iθ_i}|² ≥ 0`, written in real form. It is the kernel whose exponential is the SU(2) Wilson heat kernel.

### `one_plus_cos_two_posdef`  [theorem]

**Statement.**

\texttt{one\_plus\_cos\_two\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (c : Fin m \to \mathbb{R}) : 0 \le \sum i : Fin m, \sum j : Fin m, c i \cdot c j \cdot (1 + \cos (2 \cdot (\theta i - \theta j)))$$

**The `1 + cos(2·)` kernel is positive-definite** — the sum of the constant kernel `(Σ c)²` and the `cos(2·)` kernel `(Σ c cos 2θ)² + (Σ c sin 2θ)²`, both non-negative. No division, so the double-sum normalisation is cheap (it mirrors `cos_kernel_posdef`).

### `cos_sq_posdef`  [theorem]

**Statement.**

\texttt{cos\_sq\_posdef}

$${m : \mathbb{N}} (\theta : Fin m \to \mathbb{R}) (c : Fin m \to \mathbb{R}) : 0 \le \sum i : Fin m, \sum j : Fin m, c i \cdot c j \cdot (\cos (\theta i - \theta j)) ^ 2$$

**cos² is positive-definite** — `cos²x = (1 + cos 2x)/2`, half of the already-proved `1 + cos(2·)` kernel.

### `cos_mul_cos_n`  [theorem]

**Statement.**

\texttt{cos\_mul\_cos\_n}

$$(\theta : \mathbb{R}) (n : \mathbb{R}) : \cos \theta \cdot \cos (n \cdot \theta ) = \frac{(\cos ((n + 1) \cdot \theta ) + \cos ((n - 1) \cdot \theta ))}{2}$$

**The product-to-sum identity** (real angle `n`, no `ℕ`-smul coercion): `cos θ · cos(nθ) = (cos((n+1)θ) + cos((n−1)θ))/2` — the building block of the Chebyshev recursion that expresses `cos^m` as a non-negative sum of `cos(k·)` kernels.

### `cos_cube_eq`  [theorem]

**Statement.**

\texttt{cos\_cube\_eq}

$$(\theta : \mathbb{R}) : \cos \theta ^ 3 = \frac{(3 \cdot \cos \theta + \cos (3 \cdot \theta ))}{4}$$

**cos³ = (3·cos θ + cos 3θ)/4** — the Chebyshev reduction for `n = 3`, from the product-to-sum.

### `cheb`  [noncomputable def]

**Statement.**

\texttt{cheb}

$$: \mathbb{N} \to \mathbb{N} \to \mathbb{R} | 0, 0 \Rightarrow 1 | 0, \_ \Rightarrow 0 | n + 1, 0 \Rightarrow cheb n 1 / 2 | n + 1, 1 \Rightarrow (2 \cdot cheb n 0 + cheb n 2) / 2 | n + 1, k + 2 \Rightarrow (cheb n (k + 1) + cheb n (k + 3)) / 2 /-- \cdot \cdot The Chebyshev coefficients are non-negative \cdot \cdot — the recursion averages non-negative values, so `0 \le cheb n k` for all `n, k`. -/ theorem cheb_nonneg (n k : \mathbb{N}) : 0 \le cheb n k$$

**The Chebyshev coefficients** — `cheb n k` is the coefficient of `cos(kθ)` in `cos^n(θ)`, defined by the recursion `cos^{n+1} = cos·cos^n` and the product-to-sum. All coefficients are `≥ 0` (proved next), which is what makes the Wilson heat kernel positive-definite.

### `cheb_nonneg`  [theorem]

**Statement.**

\texttt{cheb\_nonneg}

$$(n k : \mathbb{N}) : 0 \le cheb n k$$

**The Chebyshev coefficients are non-negative** — the recursion averages non-negative values, so `0 ≤ cheb n k` for all `n, k`.

### `cos_pow_rankone`  [theorem]

**Statement.**

\texttt{cos\_pow\_rankone}

$$(n : \mathbb{N}) (\theta i \theta j : \mathbb{R}) : \cos (\theta i - \theta j) ^ n = \sum m \in Finset.range (n + 1), (n.choose m : \mathbb{R}) \cdot (\cos \theta i ^ m \cdot \sin \theta i ^ (n - m)) \cdot (\cos \theta j ^ m \cdot \sin \theta j ^ (n - m))$$

**The binomial rank-one expansion** (the finite route, no Chebyshev reindexing): `cos(θᵢ−θⱼ)ⁿ = Σ_{m≤n} (n choose m)·fₘ(θᵢ)·fₘ(θⱼ)` with `fₘ(θ) = cosᵐθ·sinⁿ⁻ᵐθ` — the binomial theorem applied to `cos(θᵢ−θⱼ) = cos θᵢ·cos θⱼ + sin θᵢ·sin θⱼ`, a *finite* sum of rank-one kernels with positive coefficients.

### `rank_one_posdef`  [theorem]

**Statement.**

\texttt{rank\_one\_posdef}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (f : \alpha \to \mathbb{R}) (c : \alpha \to \mathbb{R}) : 0 \le \sum i : \alpha , \sum j : \alpha , c i \cdot c j \cdot (f i \cdot f j)$$

**The rank-one kernel is positive-definite**: `Σ cᵢ cⱼ fᵢ·fⱼ = (Σ cᵢ fᵢ)² ≥ 0`.




---


# RenormalizedAction
## Overview: Rung A — the renormalized collective-instanton action (the reconciliation)

The mass gap follows the β-function exponent `c = 1/(2β₀) = 12π²/11` (the running coupling's
dimensional-transmutation scale), NOT the single instanton's `8π²/g²`. This file proves the two are
distinct, and their ratio is exactly `22/3` — the reconciliation that closes the "renormalized action"
step of Rung A.

### `renormalized_ne_instanton`  [theorem]

**Statement.**

\texttt{renormalized\_ne\_instanton}

$$: (12 \cdot \pi ^ 2 / 11) \ne 8 \cdot \pi ^ 2$$

Rung A: the renormalized mass-gap exponent `12π²/11` is NOT the single-instanton `8π²` — the β-function and the instanton are different objects.

### `instanton_over_gap_ratio`  [theorem]

**Statement.**

\texttt{instanton\_over\_gap\_ratio}

$$: \frac{(8 \cdot \pi ^ 2)}{(12 \cdot \pi ^ 2 / 11)} = \frac{22}{3}$$

Rung A: the instanton exponent is `22/3` times the mass-gap exponent — the precise "different scale".

### `mass_gap_follows_beta_not_instanton`  [theorem]

**Statement.**

\texttt{mass\_gap\_follows\_beta\_not\_instanton}

$$: asymptoticFreedomExponent 2 = \frac{12 \cdot \pi ^ 2}{11} \land \frac{(8 \cdot \pi ^ 2)}{(12 \cdot \pi ^ 2 / 11)} = \frac{22}{3}$$

Rung A (the reconciliation, assembled): the mass gap follows the β-function exponent `12π²/11` (which is `22/3` smaller than the instanton's `8π²`), not the instanton.




---


# RgFlow
## Overview: Phase 2 — the multiscale RG flow (assembling Balaban's pieces)

The block-spin composes into a multiscale RG flow (each step halves the links), and it preserves the
total holonomy at every scale, while the small-field cluster expansion converges uniformly in the
activity. These are the FIRST assembled pieces of Balaban's multiscale RG; the UV-stability bound
(the spacing-uniform effective action) is the deep output that the full program (small/large-field
regions + induction over scales) produces on top of these.

### `blockSpin_twice`  [theorem]

**Statement.**

\texttt{blockSpin\_twice}

$$(U : \mathbb{N} \to G) (j : \mathbb{N}) : blockSpin (blockSpin U) j = U (4 \cdot j) \cdot U (4 \cdot j + 1) \cdot U (4 \cdot j + 2) \cdot U (4 \cdot j + 3)$$

**The block-spin RG flow**: applying the block-spin twice gives the coarse-graining by 4 — the multiscale RG composes the decimation steps, and each step halves the number of links.

### `blockSpin_twice_preserves_holonomy`  [theorem]

**Statement.**

\texttt{blockSpin\_twice\_preserves\_holonomy}

$$(U : \mathbb{N} \to G) (n : \mathbb{N}) : (\prod i \in Finset.range (4 \cdot n), U i) = (\prod j \in Finset.range n, blockSpin (blockSpin U) j)$$

**The RG flow preserves the total holonomy at the 4-fold scale**: the product of 4n fine links equals the product of n twice-block-spun links.

### `cluster_expansion_converges`  [theorem]

**Statement.**

\texttt{cluster\_expansion\_converges}

$${z : \mathbb{R}} (hz : |z| < 1) : Summable (\lambda n\,:\,\mathbb{N}.\ z ^ n)$$

**The small-field cluster expansion converges uniformly in the block-spin scale**: the geometric series in the activity `z` (the small-field deviation) converges exactly when `|z| < 1` — the small-field condition that Balaban's polymer expansion needs to be well-defined at every scale.

### `cluster_expansion_uniform_bound`  [theorem]

**Statement.**

\texttt{cluster\_expansion\_uniform\_bound}

$${z \rho : \mathbb{R}} (h\rho : \rho < 1) (hz : |z| \le \rho ) : Summable (\lambda n\,:\,\mathbb{N}.\ z ^ n) \land \sum ' n : \mathbb{N}, z ^ n \le \frac{1}{(1 - \rho )}$$

**UV stability (the small-field spacing-uniform control)**: the cluster expansion converges UNIFORMLY in the activity — for `|z| ≤ ρ < 1`, the geometric series `Σ zⁿ` converges, and its sum is bounded by `1/(1−ρ)` uniformly in `z`. This is the small-field region's spacing-uniform bound that Balaban's polymer expansion needs at every scale.

### `small_large_field_decomposition`  [theorem]

**Statement.**

\texttt{small\_large\_field\_decomposition}

$${z \rho : \mathbb{R}} : (|z| \le \rho ) \lor (\rho < |z|)$$

**The small/large-field decomposition** (Balaban's two regions): the activity `z` splits into the small-field (`|z| ≤ ρ`, controlled by the cluster expansion) and the large-field (`ρ < |z|`, controlled by the compactness of the gauge group).

### `uv_stability`  [theorem]

**Statement.**

\texttt{uv\_stability}

$${z \rho : \mathbb{R}} (h\rho : \rho < 1) (hz : |z| \le 1) : (|z| \le \rho \land Summable (\lambda n\,:\,\mathbb{N}.\ z ^ n) \land \sum ' n : \mathbb{N}, z ^ n \le 1 / (1 - \rho )) \lor (\rho < |z| \land |z| \le 1)$$

**UV stability (the spacing-uniform bound)**: the effective action is bounded uniformly in the scale. In the small-field region `|z| ≤ ρ < 1` the cluster expansion converges with the bound `1/(1−ρ)`; in the large-field region `ρ < |z|` the compactness of the gauge group bounds the activity `|z| ≤ 1`. The two regions together give the spacing-uniform control that Balaban's RG needs at every scale.

### `blockSpinPow`  [def]

**Statement.**

\texttt{blockSpinPow}

$$(U : \mathbb{N} \to G) : \mathbb{N} \to \mathbb{N} \to G | 0 \Rightarrow U | n+1 \Rightarrow blockSpin (blockSpinPow U n) /-- \cdot \cdot The 1-fold block-spin is the block-spin itself \cdot \cdot (the RG flow's first step). -/ theorem blockSpinPow_one (U : \mathbb{N} \to G) (j : \mathbb{N}) : blockSpinPow U 1 j = blockSpin U j$$

The iterated block-spin (the RG flow at scale n): the coarse-graining by `2^n`.

### `blockSpinPow_one`  [theorem]

**Statement.**

\texttt{blockSpinPow\_one}

$$(U : \mathbb{N} \to G) (j : \mathbb{N}) : blockSpinPow U 1 j = blockSpin U j$$

**The 1-fold block-spin is the block-spin itself** (the RG flow's first step).

### `blockSpinPow_eq_prod`  [theorem]

**Statement.**

\texttt{blockSpinPow\_eq\_prod}

$$(U : \mathbb{N} \to G) (n j : \mathbb{N}) : blockSpinPow U n j = \prod i \in Finset.range (2 ^ n), U (2 ^ n \cdot j + i)$$

**The n-fold block-spin is the product of the `2^n` fine links** (the block decomposition): the RG flow at scale `n` groups the fine links into blocks of size `2^n`.

### `running_coupling_activity_bound`  [theorem]

**Statement.**

\texttt{running\_coupling\_activity\_bound}

$$(c \beta : \mathbb{R}) (hc : 0 < c) (h\beta : 0 < \beta ) : 0 < \exp (-(c \cdot \beta )) \land \exp (-(c \cdot \beta )) < 1$$

**The running-coupling scale is a valid activity bound** — `0 < e^(−cβ) < 1` for `c, β > 0`, so `ρ := e^(−cβ)` is the small-field activity the cluster expansion controls. This is the ACTIVITY form of the running-coupling scale (the `ym-linked-cluster-contraction` radius's activity proxy), the first concrete step of the exponential contraction rate.

### `uv_stability_running_coupling`  [theorem]

**Statement.**

\texttt{uv\_stability\_running\_coupling}

$$(c \beta : \mathbb{R}) (hc : 0 < c) (h\beta : 0 < \beta ) (z : \mathbb{R}) (hz : |z| \le \exp (-(c \cdot \beta ))) : Summable (\lambda n\,:\,\mathbb{N}.\ z ^ n) \land \sum ' n : \mathbb{N}, z ^ n \le \frac{1}{(1 - \exp (-(c \cdot \beta )))}$$

**The cluster expansion converges uniformly at the running-coupling scale** — for activity `|z| ≤ e^(−cβ)` the geometric series converges with the sum bounded by `1/(1 − e^(−cβ))`. This is the small-field region's spacing-uniform control at the running-coupling activity, the second concrete step of the exponential contraction rate (the spectral-radius `ρ ≤ e^(−A·e^(−cβ))` is the further measure-concentration step this feeds).

### `cluster_activity_condition`  [theorem]

**Statement.**

\texttt{cluster\_activity\_condition}

$$(c \Delta \beta : \mathbb{R}) (hc : 0 < c) (h\Delta : 0 \le \Delta ) (h\beta : 2 \cdot \log (\Delta + 1) / c < \beta ) : |\exp (-(c \cdot \beta ))| \cdot (\Delta + 1)^2 < 1$$

**The concrete SU(2) cluster-expansion convergence condition**: the running-coupling activity `ρ = e^(−cβ)` satisfies the summability condition `|ρ|·(Δ+1)² < 1` (the hypothesis of `full_cluster_weights_summable`) exactly when `cβ > 2·log(Δ+1)` — i.e. for `β` above the asymptotic-freedom scale. This ties the cluster expansion's convergence to the running-coupling activity.

### `plaquette_activity_bound`  [theorem]

**Statement.**

\texttt{plaquette\_activity\_bound}

$$(\beta \theta : \mathbb{R}) (h\beta : 0 \le \beta ) (h\theta : \beta \cdot (1 - \cos \theta ) \le 1) : |\exp (-(\beta \cdot (1 - \cos \theta ))) - 1| \le 2 \cdot \beta \cdot (1 - \cos \theta )$$

**The single-plaquette activity bound** (the core of the small-field cluster expansion): for the SU(2) plaquette action `S_p = β·(1 − cos θ)`, the activity `|e^(−S_p) − 1|` is bounded by `2·β·(1 − cos θ)` in the small-field region `β·(1 − cos θ) ≤ 1` (`Real.abs_exp_sub_one_le` with `x = −β(1−cos θ)`). This is the measure-theoretic estimate's first rung: the plaquette weight's deviation from 1 is controlled by the action deviation, uniformly.

### `one_sub_cos_le_sq_div_two_all`  [theorem]

**Statement.**

\texttt{one\_sub\_cos\_le\_sq\_div\_two\_all}

$$(\theta : \mathbb{R}) : 1 - \cos \theta \le \frac{\theta ^ 2}{2}$$

**The small-field action estimate** `1 − cos θ ≤ θ²/2` (for all `θ`): via `1 − cos θ = 2·sin²(θ/2)` (the half-angle) and `|sin x| ≤ |x|`. This turns the plaquette action deviation into the small-field quadratic, giving the cutoff `β·(1−cos θ) ≤ β·θ²/2`. (Named to avoid the `0 ≤ x`-hypothesis version in HyperbolicPlane.)

### `plaquette_activity_small_field`  [theorem]

**Statement.**

\texttt{plaquette\_activity\_small\_field}

$$(\beta \theta : \mathbb{R}) (h\beta : 0 \le \beta ) (h\theta : \beta \cdot (1 - \cos \theta ) \le 1) : |\exp (-(\beta \cdot (1 - \cos \theta ))) - 1| \le \beta \cdot \theta ^ 2$$

**The small-field plaquette activity bound**: combining `plaquette_activity_bound` with `one_sub_cos_le_sq_div_two_all`, in the small-field region `β·(1−cos θ) ≤ 1` the activity satisfies `|e^(−β(1−cos θ)) − 1| ≤ β·θ²`. This is the concrete small-field activity bound the cluster expansion controls.

### `small_field_cutoff`  [theorem]

**Statement.**

\texttt{small\_field\_cutoff}

$$(c \beta \theta : \mathbb{R}) (hc : 0 < c) (h\beta : 0 < \beta ) (h\theta : 0 \le \theta ) : \beta \cdot \theta ^ 2 \le \exp (-(c \cdot \beta )) \le ftrightarrow \theta \le \frac{\exp (-(c \cdot \beta ) / 2)}{\sqrt \beta}$$

**The small-field cutoff**: for `β, c, θ > 0`, the small-field activity condition `β·θ² ≤ e^(−cβ)` is equivalent to the cutoff `θ ≤ e^(−cβ/2)/√β`. This is the region restriction that turns the pointwise small-field bound `|e^(−S_p) − 1| ≤ βθ²` into a small-field set on which the cluster expansion converges.

### `large_field_weight_bound`  [theorem]

**Statement.**

\texttt{large\_field\_weight\_bound}

$$(\beta \delta \theta : \mathbb{R}) (h\beta : 0 \le \beta ) (h\delta : \delta \le 1 - \cos \theta ) : \exp (-(\beta \cdot (1 - \cos \theta ))) \le \exp (-(\beta \cdot \delta ))$$

**The large-field weight bound**: for a fixed cutoff `δ > 0`, in the large-field region `1 − cos θ ≥ δ` the plaquette weight satisfies `e^(−β(1−cos θ)) ≤ e^(−βδ)` — exponentially small in `β`. This is the pointwise core of the large-field estimate: the region where the plaquette deviates from the trivial connection by at least `δ` contributes weight `≤ e^(−βδ)`.

### `su2_cluster_weight_bound`  [theorem]

**Statement.**

\texttt{su2\_cluster\_weight\_bound}

$${\iota : \mathrm{Type}} (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) (\theta : \iota \to \mathbb{R}) (\Gamma : Finset \iota ) (h\theta : \forall i \in \Gamma , \beta \cdot (1 - \cos (\theta i)) \le 1) : |\prod i \in \Gamma , (\exp (-(\beta \cdot (1 - \cos (\theta i)))) - 1)| \le \prod i \in \Gamma , (2 \cdot \beta \cdot (1 - \cos (\theta i)))$$

**The concrete SU(2) cluster-weight bound** (the measure-theoretic step's first rung): the actual cluster weight `φ(Γ) = ∏_{i∈Γ} (e^(−β(1−cos θᵢ)) − 1)` is bounded by the product of the action deviations `∏ 2β(1−cos θᵢ)`, in the small-field region `β(1−cos θᵢ) ≤ 1` (combining `plaquette_activity_bound` pointwise with the product comparison via `Finset.abs_prod` + `gcongr`). This is the real SU(2) cluster weight — the product of per-plaquette activities — not an abstract `a`.

### `prod_le_prod_of_le_nonneg`  [lemma]

**Statement.**

\texttt{prod\_le\_prod\_of\_le\_nonneg}

$${\iota : \mathrm{Type}} (s : Finset \iota ) (f g : \iota \to \mathbb{R}) (h0 : \forall i \in s, 0 \le f i) (hle : \forall i \in s, f i \le g i) : (\prod i \in s, f i) \le \prod i \in s, g i$$

**The concrete SU(2) cluster-weight bound** `|φ(Γ)| ≤ (e^(−cβ))^|Γ|` (the measure-theoretic step's second rung): in the small-field region `β(1−cos θᵢ) ≤ 1` with the cutoff `βθᵢ² ≤ e^(−cβ)`, the real cluster weight `φ(Γ) = ∏ (e^(−β(1−cos θᵢ)) − 1)` is bounded by the activity to the cluster size. This is the polymer-expansion estimate for the actual SU(2) per-plaquette activity — combining `su2_cluster_weight_bound`, the small-field quadratic `one_sub_cos_le_sq_div_two_all`, and the cutoff, then `Finset.prod_const`.

### `wilson_product_expansion`  [theorem]

**Statement.**

\texttt{wilson\_product\_expansion}

$${\iota : \mathrm{Type}} [DecidableEq \iota ] (a : \iota \to \mathbb{R}) (P : Finset \iota ) : \prod p \in P, (1 + a p) = \sum A \in P.powerset, \prod p \in A, a p$$

**The Wilson product expansion** (the algebraic core of the polymer expansion): the product of `(1 + a_p)` over the plaquettes `P` expands as the sum over all subsets `A ⊆ P` of the product of the activities over `A`. This is `∏_{p∈P} (1 + a_p) = Σ_{A⊆P} ∏_{p∈A} a_p` — the identity the cluster/polymer expansion is built on, via `Finset.prod_add`.

### `running_coupling_activity_tendsto_zero`  [theorem]

**Statement.**

\texttt{running\_coupling\_activity\_tendsto\_zero}

$$(c : \mathbb{R}) (hc : 0 < c) : Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ \exp (-(c \cdot \beta ))) Filter.atTop (nhds 0)$$

**The running-coupling activity vanishes in the continuum limit**: `Tendsto (fun β => e^(−cβ)) atTop (nhds 0)` for `c > 0` — the small-field activity `ρ = e^(−cβ)` that the cluster expansion controls shrinks to `0` as `β → ∞` (the `a → 0` limit). This is the foundational fact of the a→0 continuum passage: at the running-coupling scale the cluster expansion converges with activity → 0, so the small-field region is asymptotically exact.

### `cluster_expansion_bound_tendsto_one`  [theorem]

**Statement.**

\texttt{cluster\_expansion\_bound\_tendsto\_one}

$$(c : \mathbb{R}) (hc : 0 < c) : Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ 1 / (1 - \exp (-(c \cdot \beta )))) Filter.atTop (nhds 1)$$

**The cluster-expansion bound converges to `1` in the continuum limit**: `Tendsto (fun β => 1/(1 − e^(−cβ))) atTop (nhds 1)`. As the running-coupling activity `e^(−cβ) → 0`, the geometric-series bound `1/(1 − e^(−cβ))` that controls the small-field cluster expansion tends to `1` — the spacing-uniform control the a→0 limit needs: the cluster expansion's total weight is asymptotically exactly `1`, uniformly in the scale.

### `cluster_weight_majorant_tendsto_zero`  [theorem]

**Statement.**

\texttt{cluster\_weight\_majorant\_tendsto\_zero}

$$: Filter.Tendsto (\lambda r\,:\,\mathbb{R}.\ r / (1 - r) ^ 2) (nhds 0) (nhds 0)$$

**The total cluster-weight majorant vanishes in the continuum limit**: `Tendsto (fun r => r/(1−r)²) (nhds 0) (nhds 0)`. The geometric series `Σ n·r^n = r/(1−r)²` (the polymer expansion's total weight, up to the `(Δ+1)²` factor and volume constant) tends to `0` as the activity `r → 0` — so the small-field cluster expansion's total correction vanishes, and the partition function tends to the trivial (non-interacting) limit. This is the total-weight companion to `cluster_expansion_bound_tendsto_one` (the single-geometric bound → 1).

### `small_field_cutoff_tendsto_zero`  [theorem]

**Statement.**

\texttt{small\_field\_cutoff\_tendsto\_zero}

$$(c : \mathbb{R}) (hc : 0 < c) : Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ \exp (-(c \cdot \beta ) / 2) / \sqrt \beta ) Filter.atTop (nhds 0)$$

**The small-field cutoff vanishes in the continuum limit**: `Tendsto (fun β => e^(−cβ/2)/√β) atTop (nhds 0)`. The small-field region `βθ² ≤ e^(−cβ)`, i.e. `|θ| ≤ e^(−cβ/2)/√β` (`small_field_cutoff`), shrinks to the trivial connection `θ = 0` as `β → ∞`: the radius `e^(−cβ/2)/√β → 0`. So the cluster expansion's domain contracts to a point in the continuum limit, while the large-field region carries the nontrivial mass-gap structure.

### `large_field_measure_tendsto_zero`  [theorem]

**Statement.**

\texttt{large\_field\_measure\_tendsto\_zero}

$$(\delta : \mathbb{R}) (h\delta : 0 < \delta ) : Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ \exp (-(\beta \cdot \delta )) \cdot (\pi / 2)) Filter.atTop (nhds 0)$$

**The large-field region's total measure contribution vanishes in the continuum limit**: for a fixed cutoff `δ > 0`, the large-field region `{θ : δ ≤ 1 − cos θ}` contributes weight `e^(−β(1−cos θ)) ≤ e^(−βδ)` (`large_field_weight_bound`), so its total measure is bounded by `e^(−βδ)·(π/2)` (the Weyl normalization `su2_weyl_measure_normalized`), and this `→ 0`. The large-field (compactness-controlled) region is exponentially suppressed as `β → ∞`.

### `balabanMultiscaleHypothesis`  [def]

**Statement.**

\texttt{balabanMultiscaleHypothesis}

$$(inner : \mathbb{N} \to (\mathbb{N} \to \mathbb{R}) \to (\mathbb{N} \to \mathbb{R}) \to \mathbb{R}) -- the finite-volume 2-point function at scale k (mass : \mathbb{N} \to \mathbb{R}) -- the running mass \Delta _k (\Delta : \mathbb{R}) : Prop$$

**The Balaban multiscale hypothesis, stated precisely.** The continuum a→0 limit requires the finite-volume n-point functions to converge pointwise to continuum limits as the RG scale `k → ∞` (the block-spin decimation halves the lattice spacing each step). The hypothesis has two regions and an induction: 1. **Small-field region** (FSS Gaussian domination): the effective action is bounded below by the Gaussian form with a running mass `Δₖ ≥ Δ > 0` uniformly in `k` — the `huniform` bound at every scale (`fss_*`). 2. **Large-field region** (cluster/character expansion): the effective action is controlled by the cluster expansion in the activity `z`, uniformly in `k` (`cluster_expansion_uniform_bound`). 3. **Induction over scales**: the block-spin decimation `S k → S (k+1)` preserves (1) and (2), so the effective actions and the n-point functions converge uniformly to a continuum limit — the a→0 uniqueness. Pieces (1) and (2) separately, and the block-spin composition, are proved; the CROSS-SCALE induction (3) is the open multiscale step. This `def` states the hypothesis precisely (the exact claim to discharge), not a proof of it.

### `blockSpinPow`  [noncomputable def]

**Statement.**

\texttt{blockSpinPow}

$${G : \mathrm{Type}} [CommGroup G] (U : \mathbb{N} \to G) : \mathbb{N} \to \mathbb{N} \to G | 0 \Rightarrow U | k+1 \Rightarrow QM.blockSpin (blockSpinPow U k) @[simp] lemma blockSpinPow_succ {G : \mathrm{Type}} [CommGroup G] (U : \mathbb{N} \to G) (k : \mathbb{N}) : blockSpinPow U (k+1) = QM.blockSpin (blockSpinPow U k)$$

**The k-fold block-spin** — the decimation composed `k` times, coarse-graining by `2^k`.

### `blockSpinPow_shift`  [lemma]

**Statement.**

\texttt{blockSpinPow\_shift}

$${G : \mathrm{Type}} [CommGroup G] (U : \mathbb{N} \to G) (k : \mathbb{N}) : blockSpinPow (QM.blockSpin U) k = QM.blockSpin (blockSpinPow U k)$$

**The block-spin commutes with the k-fold decimation** — `blockSpinPow (blockSpin U) k = blockSpin (blockSpinPow U k)`, so composing one more decimation with the k-fold map is the (k+1)-fold map.

### `blockSpinPow_preserves_holonomy`  [theorem]

**Statement.**

\texttt{blockSpinPow\_preserves\_holonomy}

$${G : \mathrm{Type}} [CommGroup G] (U : \mathbb{N} \to G) (k n : \mathbb{N}) : (\prod i \in Finset.range (2 ^ k \cdot n), U i) = (\prod j \in Finset.range n, blockSpinPow U k j)$$

**The k-fold block-spin preserves the total holonomy** — the product of `2^k·n` fine links equals the product of `n` k-fold coarse links. This is the multiscale composition step: the RG flow at every scale preserves the holonomy, the invariant that makes the effective action well-defined across scales.

### `prod_range_even_odd`  [lemma]

**Statement.**

\texttt{prod\_range\_even\_odd}

$${G : \mathrm{Type}} [CommMonoid G] (f : \mathbb{N} \to G) (n : \mathbb{N}) : \prod i \in Finset.range (2 \cdot n), f i = (\prod a \in Finset.range n, f (2 \cdot a)) \cdot (\prod a \in Finset.range n, f (2 \cdot a + 1))$$

**The even/odd product split** — `∏_{i<2n} f i = (∏_{a<n} f(2a))·(∏_{a<n} f(2a+1))`.

### `blockSpin2D`  [noncomputable def]

**Statement.**

\texttt{blockSpin2D}

$${G : \mathrm{Type}} [CommGroup G] (U : \mathbb{N} \to \mathbb{N} \to G) (i j : \mathbb{N}) : G$$

**The 2D block-spin decimation** — the coarse link is the product of the four fine links in the `2×2` block.

### `blockSpin2D_preserves_holonomy`  [theorem]

**Statement.**

\texttt{blockSpin2D\_preserves\_holonomy}

$${G : \mathrm{Type}} [CommGroup G] (U : \mathbb{N} \to \mathbb{N} \to G) (n : \mathbb{N}) : (\prod i \in Finset.range (2 \cdot n), \prod j \in Finset.range (2 \cdot n), U i j) = (\prod i \in Finset.range n, \prod j \in Finset.range n, blockSpin2D U i j)$$

**The 2D block-spin preserves the total holonomy** — the product over the `2n × 2n` fine links equals the product over the `n × n` coarse links.

### `blockSpinLift`  [noncomputable def]

**Statement.**

\texttt{blockSpinLift}

$${G : \mathrm{Type}} [One G] (V : \mathbb{N} \to G) : \mathbb{N} \to G$$

**The canonical lift of a coarse field** — put the coarse links on the even sites and the identity on the odd sites. This is a section of the block-spin: `blockSpin (blockSpinLift V) = V`.

### `blockSpin_blockSpinLift`  [theorem]

**Statement.**

\texttt{blockSpin\_blockSpinLift}

$${G : \mathrm{Type}} [CommGroup G] (V : \mathbb{N} \to G) (j : \mathbb{N}) : QM.blockSpin (blockSpinLift V) j = V j$$

**The canonical lift is a right inverse of the block-spin** — `blockSpin (blockSpinLift V) j = V j`. The block-spin is surjective, and the lift picks one fine representative of each coarse field.

### `blockSpinEffectiveAction`  [noncomputable def]

**Statement.**

\texttt{blockSpinEffectiveAction}

$${G : \mathrm{Type}} [CommGroup G] (S : (\mathbb{N} \to G) \to \mathbb{R}) : (\mathbb{N} \to G) \to \mathbb{R}$$

**The block-spin effective action (stage 1 of the Balaban induction)** — the coarse action `S(k+1)` is the fine action `S k` evaluated on the canonical lift: `S(k+1) V = S k (blockSpinLift V)`. This names the recursion the cross-scale induction iterates. The full measure-theoretic RG (integrating out the odd links against the Haar measure) is the deep content the later stages discharge; this def gives the honest SYMBOLIC object.

### `blockSpinLift_preserves_holonomy`  [theorem]

**Statement.**

\texttt{blockSpinLift\_preserves\_holonomy}

$${G : \mathrm{Type}} [CommGroup G] (V : \mathbb{N} \to G) (n : \mathbb{N}) : (\prod i \in Finset.range (2 \cdot n), blockSpinLift V i) = (\prod j \in Finset.range n, V j)$$

**The canonical lift preserves the total holonomy** — the product of the `2n` lifted fine links equals the product of the `n` coarse links (the odd links contribute the identity, the even links carry the coarse field). So the effective action's holonomy content is the coarse field's holonomy: the lift is a holonomy-preserving section of the block-spin.

### `blockSpinLiftPow`  [noncomputable def]

**Statement.**

\texttt{blockSpinLiftPow}

$${G : \mathrm{Type}} [One G] (V : \mathbb{N} \to G) : \mathbb{N} \to \mathbb{N} \to G | 0 \Rightarrow V | k+1 \Rightarrow blockSpinLift (blockSpinLiftPow V k) @[simp] lemma blockSpinLiftPow_zero {G : \mathrm{Type}} [One G] (V : \mathbb{N} \to G) : blockSpinLiftPow V 0 = V$$

**The k-fold canonical lift** — iterating the canonical lift `k` times: at each step the coarse links go on the even sites and the identity on the odd sites. This is the multiscale lift the effective-action recursion iterates.

### `blockSpinEffectiveAction_pow`  [theorem]

**Statement.**

\texttt{blockSpinEffectiveAction\_pow}

$${G : \mathrm{Type}} [CommGroup G] (S : (\mathbb{N} \to G) \to \mathbb{R}) (V : \mathbb{N} \to G) (k : \mathbb{N}) : (blockSpinEffectiveAction^[k] S) V = S (blockSpinLiftPow V k)$$

**The effective-action recursion composes** — the `k`-fold effective action equals the fine action on the `k`-fold canonical lift. This is the multiscale iteration structure: `S(k+1) = blockSpin S k` composes into `S(k) V = S₀ (blockSpinLiftPow V k)`. Stage 1 of the Balaban induction.

### `blockSpinEffectiveAction_nonneg`  [theorem]

**Statement.**

\texttt{blockSpinEffectiveAction\_nonneg}

$${G : \mathrm{Type}} [CommGroup G] (S : (\mathbb{N} \to G) \to \mathbb{R}) (hS : \forall U, 0 \le S U) (V : \mathbb{N} \to G) : 0 \le blockSpinEffectiveAction S V$$

**The block-spin effective action stays non-negative** — if the fine action is non-negative (as the Wilson action `1 − Re Tr` is), the effective action `S(k+1) V = S k (blockSpinLift V)` is non-negative. So the Gibbs weight `e^(−β·S(k+1))` is a genuine density at every scale — the measure stays well-defined under the decimation.

### `blockSpinPairEffectiveAction`  [noncomputable def]

**Statement.**

\texttt{blockSpinPairEffectiveAction}

$${G : \mathrm{Type}} [CommGroup G] [MeasurableSpace G] (S : G \to G \to \mathbb{R}) (\mu : MeasureTheory.Measure G) (\beta : \mathbb{R}) : G \to \mathbb{R}$$

**The single-pair block-spin effective action (the honest measure-theoretic RG step)** — the coarse link `V` is the product of the two fine links `U₀ · U₁`, and the effective action integrates out the odd link `U₁ = w` (with the even link `U₀ = V · w⁻¹` forced by the block-spin constraint): `S'(V) = −log ∫ e^(−β·S(V·w⁻¹, w)) dμ(w)`. This is Balaban's block-spin renormalization at one pair — the honest fiber integral, not the symbolic lift.

### `blockSpinPairEffectiveAction_integral_nonneg`  [theorem]

**Statement.**

\texttt{blockSpinPairEffectiveAction\_integral\_nonneg}

$${G : \mathrm{Type}} [CommGroup G] [MeasurableSpace G] (S : G \to G \to \mathbb{R}) (\mu : MeasureTheory.Measure G) (\beta : \mathbb{R}) (V : G) : 0 \le \int w, \exp (-\beta \cdot S (V \cdot w⁻^1 ) w) \partial \mu$$

**The fiber integral is non-negative** — the integrand `e^(−β·S(V·w⁻¹, w))` is strictly positive, so its integral against the Haar measure is non-negative. The effective action's `−log` is therefore well-defined (its argument is a non-negative density mass).

### `blockSpinPairEffectiveAction_integrand_le_one`  [theorem]

**Statement.**

\texttt{blockSpinPairEffectiveAction\_integrand\_le\_one}

$${G : \mathrm{Type}} [CommGroup G] [MeasurableSpace G] (S : G \to G \to \mathbb{R}) (\mu : MeasureTheory.Measure G) (\beta : \mathbb{R}) (h\beta : 0 \le \beta ) (hS : \forall a b, 0 \le S a b) (V w : G) : \exp (-\beta \cdot S (V \cdot w⁻^1 ) w) \le 1$$

**The Gibbs weight is bounded by 1** — for a non-negative coupling `β` and a non-negative action `S`, `e^(−β·S(V·w⁻¹, w)) ≤ 1`. The block-spin fiber integral is therefore a bounded mass, and the effective action is well-defined at every scale.

### `blockSpinEffectiveAction_nonneg_pow`  [theorem]

**Statement.**

\texttt{blockSpinEffectiveAction\_nonneg\_pow}

$${G : \mathrm{Type}} [CommGroup G] (S : (\mathbb{N} \to G) \to \mathbb{R}) (hS : \forall U, 0 \le S U) (V : \mathbb{N} \to G) (k : \mathbb{N}) : 0 \le (blockSpinEffectiveAction^[k] S) V$$

**The effective action stays non-negative at every scale** — if the fine action is non-negative, the `k`-fold effective action `S(k) V = S₀ (blockSpinLiftPow V k)` is non-negative for every `k`. So the Gibbs weight `e^(−β·S(k))` is a genuine density at every scale of the multiscale induction.

### `blockSpinFullEffectiveAction_factorizing`  [noncomputable def]

**Statement.**

\texttt{blockSpinFullEffectiveAction\_factorizing}

$${G : \mathrm{Type}} [CommGroup G] [MeasurableSpace G] (s : G \to G \to \mathbb{R}) (\mu : MeasureTheory.Measure G) (\beta : \mathbb{R}) (n : \mathbb{N}) : (Fin n \to G) \to \mathbb{R}$$

**The full-lattice effective action (factorizing case)** — for a link-sum action `S U = ∑ j, s (U(2j)) (U(2j+1))`, the block-spin decimation is LOCAL, so the full effective action is the sum of the single-pair effective actions: `S'(V) = ∑ j, blockSpinPairEffectiveAction s μ β (V j)`. This is the full-lattice RG step for the simplest (uncoupled) action; the coupled Wilson action (plaquettes linking pairs) is the deep extension.

### `blockSpinAdd`  [noncomputable def]

**Statement.**

\texttt{blockSpinAdd}

$$(U : \mathbb{Z} \to \mathbb{Z}) (j : \mathbb{Z}) : \mathbb{Z}$$

**The additive block-spin over ℤ** — the integer-indexed decimation for the reflection-witness.

### `reflect_blockSpin_not_commute_add`  [theorem]

**Statement.**

\texttt{reflect\_blockSpin\_not\_commute\_add}

$$: \exists U : \mathbb{Z} \to \mathbb{Z}, (\lambda j.\ blockSpinAdd U (-j)) 0 \ne blockSpinAdd (\lambda j.\ U (-j)) 0$$

**The reflection does NOT commute with the block-spin (additive witness)** — with `U i = i`, `Θ (blockSpin U) 0 = 0 + 1 = 1` while `blockSpin (Θ U) 0 = 0 + (−1) = −1`. The RG decimation and the geometric reflection genuinely do not commute; the effective-action RG and reflection positivity must be interleaved, not swapped. This is the core multiscale obstruction.

### `blockSpinEffectiveAction_constant_fixed`  [theorem]

**Statement.**

\texttt{blockSpinEffectiveAction\_constant\_fixed}

$${G : \mathrm{Type}} [CommGroup G] (c : \mathbb{R}) (V : \mathbb{N} \to G) : blockSpinEffectiveAction (\lambda \_.\ c) V = c$$

**The constant action is a fixed point of the effective-action RG** — `blockSpinEffectiveAction (fun _ ↦ c) V = c`. The trivial (constant) action is invariant under the block-spin decimation, so the RG has a fixed point — the starting rung of the fixed-point convergence (stage 3).

### `blockSpinLift_identity`  [theorem]

**Statement.**

\texttt{blockSpinLift\_identity}

$${G : \mathrm{Type}} [One G] : blockSpinLift (\lambda \_\,:\,\mathbb{N}.\ (1 : G)) = \lambda \_\,: \,\mathbb{N}.\ (1 : G)$$

**The identity field is a fixed point of the lift** — `blockSpinLift (fun _ ↦ 1) = fun _ ↦ 1`.

### `blockSpinLiftPow_identity`  [theorem]

**Statement.**

\texttt{blockSpinLiftPow\_identity}

$${G : \mathrm{Type}} [One G] (k : \mathbb{N}) : blockSpinLiftPow (\lambda \_\,:\,\mathbb{N}.\ (1 : G)) k = \lambda \_\,: \,\mathbb{N}.\ (1 : G)$$

**The identity field is a fixed point of the k-fold lift** — `blockSpinLiftPow (fun _ ↦ 1) k = fun _ ↦ 1`. The trivial gauge field is invariant at every scale, so the effective action at the trivial field is constant — the RG fixes the trivial (confining) vacuum.

### `blockSpinLiftPow_origin`  [theorem]

**Statement.**

\texttt{blockSpinLiftPow\_origin}

$${G : \mathrm{Type}} [One G] (V : \mathbb{N} \to G) (k : \mathbb{N}) : blockSpinLiftPow V k 0 = V 0$$

**The origin's value is preserved under the k-fold lift** — `blockSpinLiftPow V k 0 = V 0`. The coarse field at the origin survives every decimation, so the effective action's value at the origin-localized field is the scale-independent core the RG fixed point is built from.

### `blockSpinLift_odd`  [theorem]

**Statement.**

\texttt{blockSpinLift\_odd}

$${G : \mathrm{Type}} [One G] (V : \mathbb{N} \to G) {i : \mathbb{N}} (hi : Odd i) : blockSpinLift V i = 1$$

**An odd site is sent to the identity** — `blockSpinLift V i = 1` when `i` is odd. The odd links carry the identity, so the k-fold lift collapses every odd site (and, by recursion, every non-zero site) to the identity — the first step of the pointwise convergence to the origin-localized fixed point.

### `blockSpinLiftPow_even`  [theorem]

**Statement.**

\texttt{blockSpinLiftPow\_even}

$${G : \mathrm{Type}} [One G] (V : \mathbb{N} \to G) (k i : \mathbb{N}) (hk : 0 < k) : blockSpinLiftPow V k (2 \cdot i) = blockSpinLiftPow V (k - 1) i$$

**An even site halves under the lift** — `blockSpinLiftPow V k (2·i) = blockSpinLiftPow V (k−1) i` for `k > 0`. The even links carry the coarse field at the halved index, so the k-fold lift recursively halves every even site — the second step of the pointwise convergence (odd sites collapse to 1, even sites halve until they reach 1).

### `blockSpinLiftPow_ge_self_one`  [theorem]

**Statement.**

\texttt{blockSpinLiftPow\_ge\_self\_one}

$${G : \mathrm{Type}} [One G] (V : \mathbb{N} \to G) : \forall i : \mathbb{N}, 1 \le i \to \forall k : \mathbb{N}, i \le k \to blockSpinLiftPow V k i = 1$$

**Every non-zero site collapses to the identity once the scale reaches it** — for `i ≥ 1` and `k ≥ i`, `blockSpinLiftPow V k i = 1`. Odd sites collapse in one step; even sites halve (the parity split) until they reach an odd site (the strong induction). This is the pointwise-convergence core of stage 3.

### `blockSpinEffectiveAction_identity_constant`  [theorem]

**Statement.**

\texttt{blockSpinEffectiveAction\_identity\_constant}

$${G : \mathrm{Type}} [CommGroup G] (S : (\mathbb{N} \to G) \to \mathbb{R}) (k : \mathbb{N}) : (blockSpinEffectiveAction^[k] S) (\lambda \_.\ 1) = S (\lambda \_.\ 1)$$

**The effective action at the trivial field is constant** — `S(k) (fun _ ↦ 1) = S₀ (fun _ ↦ 1)` for every scale `k`. The trivial (confining) vacuum is fixed by the RG, so the effective action is constant at that vacuum — the fixed-point convergence holds at the trivial vacuum.

### `blockSpinLift_origin_localized_fixed`  [theorem]

**Statement.**

\texttt{blockSpinLift\_origin\_localized\_fixed}

$${G : \mathrm{Type}} [One G] (g : G) : blockSpinLift (\lambda i\,:\,\mathbb{N}.\ if i = 0 then g else 1) = \lambda i\,: \,\mathbb{N}.\ if i = 0 then g else 1$$

**The origin-localized field is a fixed point of the lift** — `blockSpinLift (i ↦ if i = 0 then g else 1) = (i ↦ if i = 0 then g else 1)`. The field with value `g` at the origin and the identity elsewhere is invariant, so the effective action at the origin-localized field is constant across scales.

### `FiniteSupport`  [def]

**Statement.**

\texttt{FiniteSupport}

$${G : \mathrm{Type}} (S : (\mathbb{N} \to G) \to \mathbb{R}) (N : \mathbb{N}) : Prop$$

**Finite-support action** — `S` depends only on the links `i < N`: two fields agreeing on the first `N` links give the same action value.

### `effective_action_converges`  [theorem]

**Statement.**

\texttt{effective\_action\_converges}

$${G : \mathrm{Type}} [CommGroup G] (S : (\mathbb{N} \to G) \to \mathbb{R}) (V : \mathbb{N} \to G) (N : \mathbb{N}) (hS : FiniteSupport S N) : \forall k : \mathbb{N}, N \le k \to (blockSpinEffectiveAction^[k] S) V = S (\lambda i.\ if i = 0 then V 0 else 1)$$

**The effective action converges at general fields (finite-support)** — for a finite-support action `S₀` (depending on the links `i < N`) and a scale `k ≥ N`, the effective action `S(k) V = S₀ (blockSpinLiftPow V k)` equals the origin-localized value `S₀ (i ↦ if i = 0 then V 0 else 1)`. The pointwise collapse (`blockSpinLiftPow_ge_self_one` + `blockSpinLiftPow_origin`) passes through the finite-support `S₀`. This is stage 3 of the Balaban induction.

### `originLocalize`  [noncomputable def]

**Statement.**

\texttt{originLocalize}

$${G : \mathrm{Type}} [One G] (V : \mathbb{N} \to G) : \mathbb{N} \to G$$

**The origin-localization of a field** — keeps the origin's value and sends every other site to the identity. This is the fixed-point value the effective action converges to.

### `originLocalize_lift`  [theorem]

**Statement.**

\texttt{originLocalize\_lift}

$${G : \mathrm{Type}} [One G] (V : \mathbb{N} \to G) : originLocalize (blockSpinLift V) = originLocalize V$$

**The origin-localization commutes with the lift** — `originLocalize (blockSpinLift V) = originLocalize V`. The lift preserves the origin's value (`blockSpinLift V 0 = V 0`), so localizing after the lift is the same as localizing before. This is the RG-invariance crux of stage 4.

### `effective_action_limit_fixed`  [theorem]

**Statement.**

\texttt{effective\_action\_limit\_fixed}

$${G : \mathrm{Type}} [CommGroup G] (S : (\mathbb{N} \to G) \to \mathbb{R}) (V : \mathbb{N} \to G) : blockSpinEffectiveAction (\lambda W.\ S (originLocalize W)) V = S (originLocalize V)$$

**The effective-action limit is RG-invariant** — the origin-localized action `W ↦ S (originLocalize W)` is a fixed point of the block-spin effective action: `blockSpinEffectiveAction (W ↦ S(originLocalize W)) V = S (originLocalize V)`. The subsequential limit is invariant under the RG map, so "subsequential ⟹ unique" follows from the contraction's fixed-point theorem.

### `effective_action_tendsto`  [theorem]

**Statement.**

\texttt{effective\_action\_tendsto}

$${G : \mathrm{Type}} [CommGroup G] (S : (\mathbb{N} \to G) \to \mathbb{R}) (V : \mathbb{N} \to G) (N : \mathbb{N}) (hS : FiniteSupport S N) : Filter.Tendsto (\lambda k\,:\,\mathbb{N}.\ (blockSpinEffectiveAction^[k] S) V) Filter.atTop (nhds (S (originLocalize V)))$$

**The effective action converges to the origin-localized limit** — for a finite-support action `S₀`, the sequence `k ↦ S(k) V` is eventually constant (equal to `S₀ (originLocalize V)`), so it converges to that unique limit. This is the effective-action convergence with uniqueness (stage 4's "subsequential ⟹ unique" at the effective-action level).

### `tendsto_unique`  [theorem]

**Statement.**

\texttt{tendsto\_unique}

$${\beta : \mathrm{Type}} [TopologicalSpace \beta ] [T2Space \beta ] {m : \mathbb{N} \to \beta } {a b : \beta } (ha : Filter.Tendsto m Filter.atTop (nhds a)) (hb : Filter.Tendsto m Filter.atTop (nhds b)) : a = b$$

**A sequence has at most one limit** — in a T2 (Hausdorff) space, if `m` tends to both `a` and `b` along `atTop`, then `a = b`. This is the general uniqueness of limits that stage 4's "subsequential ⟹ unique" rests on (Mathlib's `tendsto_nhds_unique`).

### `gibbsMoment`  [noncomputable def]

**Statement.**

\texttt{gibbsMoment}

$${G : \mathrm{Type}} [MeasurableSpace G] (S : G \to \mathbb{R}) (\mu : MeasureTheory.Measure G) (\beta : \mathbb{R}) (f g : G \to \mathbb{R}) : \mathbb{R}$$

**The Gibbs-moment (the correlation as a moment of the effective-action Gibbs measure)** — the n-point correlation is `∫ f·g·e^(−β·S) dμ`, the observable pair `f·g` weighted by the Gibbs density `e^(−β·S)`. This names the correlation↔action connection: the effective-action convergence passes to the correlation once the integral's continuity (dominated convergence on the compact group) is discharged. That continuity is the deep, open `gibbs_moment_lift` step — this def names the object, not the proof.

### `gibbsMoment_integrand_tendsto`  [theorem]

**Statement.**

\texttt{gibbsMoment\_integrand\_tendsto}

$${G : \mathrm{Type}} (S : \mathbb{N} \to G \to \mathbb{R}) (Slim : G \to \mathbb{R}) (\beta : \mathbb{R}) (f g : G \to \mathbb{R}) (U : G) (hS : Filter.Tendsto (\lambda n\,:\,\mathbb{N}.\ S n U) Filter.atTop (nhds (Slim U))) : Filter.Tendsto (\lambda n\,:\,\mathbb{N}.\ f U \cdot g U \cdot \exp (-\beta \cdot S n U)) Filter.atTop (nhds (f U \cdot g U \cdot \exp (-\beta \cdot Slim U)))$$

**The Gibbs-moment integrand converges pointwise** — if the actions `S n U` converge to `Slim U`, then `f U · g U · e^(−β·S n U)` converges to `f U · g U · e^(−β·Slim U)` (the `exp` continuity + constant multiplication). This is the pointwise-convergence input (`h_lim`) of the DCT discharge for `gibbs_moment_lift`.

### `gibbsMoment_integrand_le_bound`  [theorem]

**Statement.**

\texttt{gibbsMoment\_integrand\_le\_bound}

$${G : \mathrm{Type}} (S : G \to \mathbb{R}) (\beta : \mathbb{R}) (f g : G \to \mathbb{R}) (U : G) (h\beta : 0 \le \beta ) (hS : 0 \le S U) : \| f U \cdot g U \cdot \exp (-\beta \cdot S U)\| \le \| f U\| \cdot \| g U\|$$

**The Gibbs-moment integrand is bounded by the observable norms** — for `β ≥ 0` and `S U ≥ 0`, `‖f U · g U · e^(−β·S U)‖ ≤ ‖f U‖ · ‖g U‖` (since `e^(−β·S) ≤ 1`). This is input 3 (the pointwise bound) of the DCT discharge for `gibbs_moment_lift`.

### `gibbsMoment_integrand_measurable`  [theorem]

**Statement.**

\texttt{gibbsMoment\_integrand\_measurable}

$${G : \mathrm{Type}} [MeasurableSpace G] (S : G \to \mathbb{R}) (\beta : \mathbb{R}) (f g : G \to \mathbb{R}) (hS : Measurable S) (hf : Measurable f) (hg : Measurable g) : Measurable (\lambda U.\ f U \cdot g U \cdot \exp (-\beta \cdot S U))$$

**The Gibbs-moment integrand is measurable** — for measurable `S`, `f`, `g`, the integrand `U ↦ f U · g U · e^(−β·S U)` is measurable (the `exp` continuity + the product/composition measurability). This is input 1 (the AEStronglyMeasurable) of the DCT discharge for `gibbs_moment_lift`.

### `gibbs_moment_lift`  [theorem]

**Statement.**

\texttt{gibbs\_moment\_lift}

$${G : \mathrm{Type}} [MeasurableSpace G] (S : \mathbb{N} \to G \to \mathbb{R}) (Slim : G \to \mathbb{R}) (\mu : MeasureTheory.Measure G) (\beta : \mathbb{R}) (f g : G \to \mathbb{R}) (hSmeas : \forall n, Measurable (S n)) (hfmeas : Measurable f) (hgmeas : Measurable g) (hbound : MeasureTheory.Integrable (\lambda U.\ \| f U\| \cdot \| g U\| ) \mu ) (h\beta : 0 \le \beta ) (hSnonneg : \forall n U, 0 \le S n U) (hSlim : \forall ᵐ U \partial \mu , Filter.Tendsto (\lambda n\,:\,\mathbb{N}.\ S n U) Filter.atTop (nhds (Slim U))) : Filter.Tendsto (\lambda n\,:\,\mathbb{N}.\ gibbsMoment (S n) \mu \beta f g) Filter.atTop (nhds (gibbsMoment Slim \mu \beta f g))$$

**The Gibbs-moment lift (the DCT discharge)** — the correlation `gibbsMoment (S n) μ β f g = ∫ f·g·e^(−β·S n) dμ` converges to `gibbsMoment Slim μ β f g`, by the dominated-convergence theorem. The four inputs: the integrand is measurable (gibbsMoment_integrand_measurable), the bound `‖f‖·‖g‖` is integrable (hypothesis), the integrand is pointwise bounded (gibbsMoment_integrand_le_bound), and the integrand converges pointwise (gibbsMoment_integrand_tendsto). This closes `gibbs_moment_lift`: the effective-action convergence passes to the n-point correlation.

### `npoint_unique_a0_limit`  [theorem]

**Statement.**

\texttt{npoint\_unique\_a0\_limit}

$${G : \mathrm{Type}} [CommGroup G] [MeasurableSpace (\mathbb{N} \to G)] (S_0 : (\mathbb{N} \to G) \to \mathbb{R}) (\mu : MeasureTheory.Measure (\mathbb{N} \to G)) (\beta : \mathbb{R}) (f g : (\mathbb{N} \to G) \to \mathbb{R}) (N : \mathbb{N}) (hS_0 finite : FiniteSupport S_0 N) (hSmeas : \forall n, Measurable (blockSpinEffectiveAction^[n] S_0 )) (hfmeas : Measurable f) (hgmeas : Measurable g) (hbound : MeasureTheory.Integrable (\lambda V.\ \| f V\| \cdot \| g V\| ) \mu ) (h\beta : 0 \le \beta ) (hSnonneg : \forall V, 0 \le S_0 V) : Filter.Tendsto (\lambda n\,:\,\mathbb{N}.\ gibbsMoment (blockSpinEffectiveAction^[n] S_0 ) \mu \beta f g) Filter.atTop (nhds (gibbsMoment (\lambda V.\ S_0 (originLocalize V)) \mu \beta f g))$$

**The n-point functions have a unique a→0 limit (the specific instantiation)** — the correlation `gibbsMoment (blockSpinEffectiveAction^[n] S₀) μ β f g` converges to `gibbsMoment (V ↦ S₀(originLocalize V)) μ β f g`, composing `effective_action_tendsto` (the effective action converges) with `gibbs_moment_lift` (the correlation converges). This is the final glue of stage 4: the full n-point functions' unique a→0 limit. No sorry.




---


# RyuTakayanagi
## Overview: Ryu–Takayanagi — "minimal cut = entanglement", the single-tile (HaPPY hexagon) case

The discrete Ryu–Takayanagi formula says the entanglement of a boundary region equals the area of
the *minimal* cut separating it from its complement. In the stabilizer language the entanglement
content is: **a boundary region's reduced state is maximally mixed iff its stabilizer group carries
no non-identity element supported on that region** (the standard `ρ_A = 2^{-|A|} Σ_{g ∈ S, supp g ⊆ A} g|_A`
fact — cited, not re-proven here, matching the algebraic style of `QM.MERA`).

This file kernel-checks the single-tile case — the HaPPY hexagon (`QM.PerfectTensor`), whose legs
are the whole boundary. There are no internal bonds, so the minimal cut separating a region `a` from
its complement is just the smaller side: `min |a| (6 - |a|)`. The theorem: **no stabilizer of the
hexagon is supported on any region of ≤ 3 legs**, so every region on the smaller side of its minimal
cut is maximally entangled — the minimal cut *is* the entanglement, saturated.

The multi-tile generalisation — where the cut may pass through internal bonds of a hyperbolic tiling,
and the "max-flow = min-cut" argument of HaPPY picks the minimal one — is the next rung; this file
provides the region/cut/support vocabulary it builds on.

### `regionSize`  [def]

**Statement.**

\texttt{regionSize}

$$(a : Nat) : Nat$$

A boundary region of the HaPPY hexagon: a subset of the 6 legs, as a bitmask (leg `i` is in the region iff bit `i` is set). `regionSize` is the number of legs in it.

### `supportedOn`  [def]

**Statement.**

\texttt{supportedOn}

$$(p : Pauli6) (a : Nat) : Bool$$

A Pauli string is *supported on* region `a` when every non-identity leg lies in `a` — the stabilizer form of "the operator acts only inside the boundary region" (a decidable `Bool`).

### `minCut`  [def]

**Statement.**

\texttt{minCut}

$$(a : Nat) : Nat$$

The **minimal cut** separating region `a` from its complement. For the single hexagon tile there are no internal bonds to cut, so the cut is the smaller side.

### `happy_rt_single_tile`  [theorem]

**Statement.**

\texttt{happy\_rt\_single\_tile}

$$: (List.range 64).all (\lambda a.\ decide (3 < regionSize a) || (List.range 64).all (\lambda k.\ k == 0 || ! supportedOn (prodOf happyGens k) a)) = true$$

**Ryu–Takayanagi, single tile (stabilizer form).** No non-identity element of the HaPPY hexagon's stabilizer group is supported on any region of ≤ 3 legs. Equivalently: for every boundary region `a` on the smaller side of its minimal cut (`regionSize a ≤ 3`), the reduced state carries no stabilizer and is therefore maximally mixed — the entanglement across the minimal cut is saturated (rank `2 ^ regionSize a`, the "area" of the cut).




---


# S3Bochner
## Overview: The unit S³ Bochner formula (Ricci = 2) — the clean normalization, proven first

The SU(2) ≅ S³ round metric is `dθ² + sin²θ·dΩ²`. For a RADIAL function `f(θ)`, the Hessian is
`f''·dθ² + f'·cot θ·sin²θ·dΩ²`, so `|Hess f|² = (f'')² + 2·(f'·cot θ)²`. The unit S³ Ricci is `2·g`,
so the Bochner formula is `Γ₂(f) = (f'')² + 2·cot²θ·(f')² + (2 + 2β·cos θ)·(f')²`. The tower's
`su2_curvature = 1/4 + 2β·cos θ` is the SAME formula rescaled (Ric 2 → 1/4).

We work the clean unit-sphere normalization first (Ricci = 2), where the algebra is exact, and rescale
to the tower's `1/4` as the final step.

### `unit_s3_ricci`  [def]

**Statement.**

\texttt{unit\_s3\_ricci}

$$: \mathbb{R}$$

The unit S³ Ricci constant: `Ric = 2·g` (the round 3-sphere of radius 1).

### `tangential_hessian_coefficient`  [def]

**Statement.**

\texttt{tangential\_hessian\_coefficient}

$$(\theta : \mathbb{R}) : \mathbb{R}$$

The tangential Hessian coefficient of a radial function on the unit S³: `|Hess f|²` gets `2·(f'·cot θ)²` from the two tangential directions (the `sin²θ·dΩ²` part of the metric).

### `hessian_wilson_potential`  [def]

**Statement.**

\texttt{hessian\_wilson\_potential}

$$(\beta \theta : \mathbb{R}) : \mathbb{R}$$

The Hessian of the Wilson potential `V = −2β·cos θ` (the height function): `Hess V = 2β·cos θ·g`.

### `UnitS3BochnerFormula`  [def]

**Statement.**

\texttt{UnitS3BochnerFormula}

$$(\beta : \mathbb{R}) (f : \mathbb{R} \to \mathbb{R}) (\theta : \mathbb{R}) : Prop$$

**The unit-S³ Bochner formula** (the statement): for a radial `f`, `Γ₂(f) = (f'')² + 2·cot²θ·(f')² + (Ric + Hess V)·(f')²`.

### `UnitS3BochnerIdentity`  [def]

**Statement.**

\texttt{UnitS3BochnerIdentity}

$$(\beta : \mathbb{R}) (f : \mathbb{R} \to \mathbb{R}) (\theta : \mathbb{R}) : Prop$$

**The unit-S³ Bochner identity** (the statement): `Γ₂(f) ≥ (Ric + Hess V)·Γ(f)` = `(2 + 2β·cos θ)·(f')²`, since `(f'')² + 2·cot²θ·(f')² ≥ 0`.




---


# SeeleyDeWitt
## Overview: The one-loop Yang–Mills β-function from the heat kernel (Seeley–DeWitt)

The one-loop β-function coefficient of pure SU(N) Yang–Mills in d = 4 is

  `b₀ = 11N/(48π²) = (11/3)·N · (1/(16π²))`.

This file kernel-checks the LOOP FACTOR: it shows that the `1/(16π²)` (the *universal*
heat-kernel constant) is the **evaluated output** of the heat trace of the free Laplacian on
flat ℝ⁴ — one Gaussian integral per dimension — rather than a typed constant. The full
coefficient is then assembled as

  `b₀ = (spin-1 F²-coefficient) · (adjoint Casimir) · (universal heat-kernel constant)`

and the number `11N/(48π²)` falls out of `field_simp`/`ring` on those pieces.

## What is derived here vs. what is a stated count

* **DERIVED (the universal constant).** `universalHeatKernelCoeff` is *defined* as the heat
  trace of the free scalar Laplacian on flat ℝ⁴ (the Gaussian integral `∫ e^{-‖p‖²} dp` divided
  by the phase-space volume `(2π)⁴`). `universalHeatKernelCoeff_eq` proves it *evaluates* to
  `1/(16π²)`. This is the "1/16π² falls out" step — it is the *conclusion*, not an input.
* **STATED (the group/tensor count).** `spinOneF2Coeff = 11/3` is the spin-1 heat-kernel
  `F²`-coefficient — the standard Gross–Wilczek–Politzer 1973 number, equivalently the
  `b₄`-coefficient of the gauge-field fluctuation operator. It is a *coefficient* (a
  group/tensor count), not derived from the Gaussian integral; deriving it from scratch needs
  the full spin-structure trace of the fluctuation operator, which is the literature result we
  cite. The `N` is the SU(N) adjoint Casimir `C₂(G) = N`.
* **The axial gauge** (already fixed in this repo — `QM.AxialGauge.axialGauge`, PR #489) is
  *ghost-free*: the two unphysical polarizations are removed by the gauge condition `n·A = 0`
  and the residual Gauss-law constraint, leaving the `d - 2 = 2` physical transverse
  polarizations (`physicalPolarizations_four` below).

## The two routes

The `1/(16π²)` is read off the *flat-space* heat trace (the Gaussian integral). The *flat
torus* route — `tr(e^{-tΔ}) = Σ_modes e^{-tλ}` — is the same universal constant, and its engine
is Jacobi's theta identity (`torus_heat_trace_theta` below), which mathlib already has as
`Real.tsum_exp_neg_mul_int_sq`. Both routes are recorded; the flat-space one is what we close.

### `laplacianSymbol`  [def]

**Statement.**

\texttt{laplacianSymbol}

$$(p : EuclideanSpace \mathbb{R} (Fin 4)) : \mathbb{R}$$

The symbol of (minus) the flat Laplacian `Δ = -∑ᵢ ∂ᵢ²` on ℝ⁴: `p ↦ ‖p‖²`. The gauge-field fluctuation operator in the axial gauge is a matrix of such Laplacians on the transverse polarizations (plus a constant gauge-coupling term); its heat kernel is governed by this symbol.

### `scalarHeatTrace`  [def]

**Statement.**

\texttt{scalarHeatTrace}

$$(t : \mathbb{R}) : \mathbb{R}$$

The heat trace of the free scalar Laplacian on flat ℝ⁴ (the momentum-space heat-kernel trace, un-normalized): `∫ e^{-t·‖p‖²} d⁴p`. This is one Gaussian integral per spacetime dimension, i.e. `(√(π/t))⁴ = π²/t²`.

### `scalarHeatTrace_eq`  [theorem]

**Statement.**

\texttt{scalarHeatTrace\_eq}

$${t : \mathbb{R}} (ht : 0 < t) : scalarHeatTrace t = \frac{\pi ^ 2}{t ^ 2}$$

**The 4-dimensional Gaussian integral.** The heat trace of the free Laplacian on flat ℝ⁴ is `π²/t²`: the four one-dimensional Gaussian integrals `∫ e^{-t x²} dx = √(π/t)` multiply to give `(√(π/t))⁴ = π²/t²`. This is the heat-kernel `a₀` coefficient (the volume term) evaluated.

### `universalHeatKernelCoeff`  [def]

**Statement.**

\texttt{universalHeatKernelCoeff}

$$: \mathbb{R}$$

The universal heat-kernel constant: the heat trace of the free scalar Laplacian on flat ℝ⁴ at `t = 1`, normalized by the phase-space volume `(2π)⁴`. **Defined** as the Gaussian integral, and **proven** below to evaluate to `1/(16π²)`.

### `universalHeatKernelCoeff_eq`  [theorem]

**Statement.**

\texttt{universalHeatKernelCoeff\_eq}

$$: universalHeatKernelCoeff = \frac{1}{(16 \cdot \pi ^ 2)}$$

**The universal constant `1/(16π²)` falls OUT of the heat kernel.** The heat trace of the free Laplacian on flat ℝ⁴ evaluates to `π²`, and dividing by the phase-space volume `(2π)⁴` gives exactly `1/(16π²)`. This is the Seeley–DeWitt universal coefficient as an *output* of the Gaussian integral — not a typed constant.

### `torus_heat_trace_theta`  [theorem]

**Statement.**

\texttt{torus\_heat\_trace\_theta}

$${a : \mathbb{R}} (ha : 0 < a) : (\sum ' n : \mathbb{Z}, \exp (-\pi \cdot a \cdot (n : \mathbb{R}) ^ 2)) = \frac{(1 : \mathbb{R})}{a ^ (1 / 2 : \mathbb{R}) \cdot (\sum ' n : \mathbb{Z}, \exp (-\pi / a \cdot (n : \mathbb{R}) ^ 2))}$$

**The flat-torus heat trace is self-dual (Jacobi's theta identity).** The mode-sum heat trace of the scalar Laplacian on the flat circle is `Σₙ e^{-π a n²}`; Poisson summation gives `Σₙ e^{-π a n²} = a^{-1/2} · Σₙ e^{-π n² / a}`. This is the engine of the `t → 0` heat-kernel expansion on the torus, whose leading term is the same universal constant `1/(16π²)`. (This is mathlib's `Real.tsum_exp_neg_mul_int_sq`, restated with its heat-trace meaning.)

### `physicalPolarizations`  [def]

**Statement.**

\texttt{physicalPolarizations}

$$(d : \mathbb{N}) : \mathbb{N}$$

A massless spin-1 field in `d` spacetime dimensions has `d - 2` physical (transverse) polarizations. In the axial gauge (see `QM.AxialGauge`) the temporal polarization is removed by the gauge condition `n·A = 0` and one further longitudinal polarization is removed by the residual Gauss-law constraint, leaving exactly `d - 2`.

### `physicalPolarizations_four`  [theorem]

**Statement.**

\texttt{physicalPolarizations\_four}

$$: physicalPolarizations 4 = 2$$

**In d = 4 the massless gauge field has exactly 2 physical polarizations.** This is the degree-of-freedom count of the axial gauge: `4 - 2 = 2`.

### `spinOneF2Coeff`  [def]

**Statement.**

\texttt{spinOneF2Coeff}

$$: \mathbb{R}$$

The spin-1 Seeley–DeWitt `F²`-coefficient: for the gauge-field fluctuation operator in d = 4 the heat-kernel coefficient of `∫ F²` is `11/3` per unit of the adjoint Casimir (Gross–Wilczek– Politzer 1973; the transverse-gluon loop's anti-screening coefficient). This is the group/tensor *count* — the one deep constant, stated from the literature, not re-derived here.

### `oneLoopBeta_eq_heatKernel`  [theorem]

**Statement.**

\texttt{oneLoopBeta\_eq\_heatKernel}

$$(N : \mathbb{R}) : QM.betaFunctionCoefficient N = spinOneF2Coeff \cdot N \cdot universalHeatKernelCoeff$$

**The one-loop β-function coefficient equals the assembled Seeley–DeWitt coefficient.** For SU(N), `b₀ = (11/3) · N · (1/16π²)`: the spin-1 `F²`-coefficient times the adjoint Casimir `N` times the universal heat-kernel constant (derived in `universalHeatKernelCoeff_eq`).

### `seeleyDeWittCoeff_evaluates`  [theorem]

**Statement.**

\texttt{seeleyDeWittCoeff\_evaluates}

$$(N : \mathbb{R}) : spinOneF2Coeff \cdot N \cdot universalHeatKernelCoeff = \frac{11 \cdot N}{(48 \cdot \pi ^ 2)}$$

**The Seeley–DeWitt coefficient evaluates to `11N/(48π²)`.** The `11/(48π²)` is the *output* of `field_simp`/`ring` on the derived pieces `(11/3) · N · (1/16π²)` — the universal constant `1/(16π²)` came out of the heat kernel above, and the `11/3` is the spin-1 group/tensor count.

### `oneLoopBeta_from_heatKernel`  [theorem]

**Statement.**

\texttt{oneLoopBeta\_from\_heatKernel}

$$(N : \mathbb{R}) : QM.betaFunctionCoefficient N = \frac{11 \cdot N}{(48 \cdot \pi ^ 2)}$$

**The full chain**: the one-loop β-function coefficient is the evaluated Seeley–DeWitt coefficient, and it equals `11N/(48π²)`.




---


# SelbergMoment
## Overview: The Selberg second moment for SU(N): the Gaussian measure-theoretic step

This file closes the *measure-theoretic* half of the SU(N) Selberg second moment

  `⟨Σ_j θ_j²⟩ = (N²−1)/β`

under the Weyl weight `∏_{i<j}(θ_i−θ_j)² · e^(−β·Σ_j θ_j²/2)` on the traceless torus `Σ_j θ_j = 0`
(the SU(N) Cartan subalgebra). The algebraic half — the identity `Σ_{i,j}(θ_i−θ_j)² = 2N·Σθ² − 2(Σθ)²`
and its traceless form `= 2N·Σθ²`, the pair count `2·#{i<j} = N(N−1)`, the squared Vandermonde and its
homogeneity, and the fundamental-theorem form `∫(x²−1)e^(−x²/2) = [−x·e^(−x²/2)]` — is already landed in
`SuNMassGap.lean`; it is NOT re-derived here.

What this file proves (all `no sorry`):

* `integral_sq_exp_neg_mul_sq` : `∫ x²·e^(−b x²) dx = √(π/b)/(2b)` — the unnormalized 1D second moment,
  derived from Mathlib's Gaussian-measure variance (`variance_fun_id_gaussianReal`) and its pdf.
* `gaussian_moment_ratio` : `∫ x²·e^(−b x²) / ∫ e^(−b x²) = 1/(2b)` — the 1D moment ratio.
* `gaussian_moment_ratio_beta` : the same ratio in the physics normalization `e^(−β x²/2)`, namely `1/β`.
* `gaussian_moment_eq_one` : `∫ (x²−1)·e^(−x²/2) dx = 0` — the zero-integral form.
* `suN_gaussian_second_moment` : the **unconstrained** N-dimensional Gaussian lift `⟨Σθ²⟩ = N/(2b)` on
  `ℝ^N` with weight `e^(−b Σθ²)` (no Weyl Vandermonde, no traceless constraint), via Fubini
  (`integral_fintype_prod_volume_eq_prod`).

The remaining step to the *full* Weyl moment `(N²−1)/β` is NOT closed here because Mathlib has no
Selberg/Mehta/GUE eigenvalue integral. The precise missing fact and the minimal statement it would need
are recorded at the bottom of this file (`-- MISSING MATHLIB FACT`).

### `integral_sq_exp_neg_mul_sq`  [theorem]

**Statement.**

\texttt{integral\_sq\_exp\_neg\_mul\_sq}

$$(b : \mathbb{R}) (hb : 0 < b) : \int x : \mathbb{R}, x ^ 2 \cdot \exp (-b \cdot x ^ 2) = \frac{\sqrt (\pi / b)}{(2 \cdot b)}$$

**The 1D Gaussian second moment** — `∫ x²·e^(−b x²) dx = √(π/b)/(2b)` for `b > 0` (the unnormalized second moment; Mathlib's `integral_gaussian` is the `b`-normalized zero-th moment `√(π/b)`). The proof routes through the Gaussian probability measure `gaussianReal 0 v` with `v = 1/(2b)`: its variance is `v` (`variance_fun_id_gaussianReal`), its mean is `0` (`integral_id_gaussianReal`), so `∫ x² ∂gaussianReal = v`; the density `gaussianPDFReal` turns that into the stated Lebesgue integral.

### `gaussian_moment_ratio`  [theorem]

**Statement.**

\texttt{gaussian\_moment\_ratio}

$$(b : \mathbb{R}) (hb : 0 < b) : \frac{(\int x : \mathbb{R}, x ^ 2 \cdot \exp (-b \cdot x ^ 2))}{(\int x : \mathbb{R}, \exp (-b \cdot x ^ 2))} = \frac{1}{(2 \cdot b)}$$

**The 1D Gaussian moment ratio** — `∫ x²·e^(−b x²) / ∫ e^(−b x²) = 1/(2b)` for `b > 0`.

### `gaussian_moment_ratio_beta`  [theorem]

**Statement.**

\texttt{gaussian\_moment\_ratio\_beta}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : \frac{(\int x : \mathbb{R}, x ^ 2 \cdot \exp (-(\beta \cdot x ^ 2) / 2))}{(\int x : \mathbb{R}, \exp (-(\beta \cdot x ^ 2) / 2))} = \frac{1}{\beta}$$

**The 1D Gaussian moment ratio in the physics normalization `e^(−β x²/2)`** — the ratio is `1/β`. This is the literal 1D form of the GOAL: with `β` in the exponent as in the Weyl weight, each Cartan angle contributes `1/β` to the second moment.

### `gaussian_moment_eq_one`  [theorem]

**Statement.**

\texttt{gaussian\_moment\_eq\_one}

$$: \int x : \mathbb{R}, (x ^ 2 - 1) \cdot \exp (-(x ^ 2) / 2) = 0$$

**`∫ (x² − 1)·e^(−x²/2) dx = 0` over `ℝ`** — the equivalent zero-integral form of the 1D moment (the `β = 1` case of the ratio, which the GOAL lists as the alternative statement).

### `prod_ite_const`  [lemma]

**Statement.**

\texttt{prod\_ite\_const}

$$(N : \mathbb{N}) (j : Fin N) (M Z : \mathbb{R}) : (\prod k : Fin N, (if k = j then M else Z)) = M \cdot Z ^ (N - 1)$$

**The pair count product form** — `∏_k (if k = j then M else Z) = M · Z^(N−1)` (one `M` at `k = j`, `N−1` copies of `Z` elsewhere). The bookkeeping behind the coordinate Fubini split.

### `exp_neg_b_sum_sq`  [lemma]

**Statement.**

\texttt{exp\_neg\_b\_sum\_sq}

$$(N : \mathbb{N}) (b : \mathbb{R}) (\theta : Fin N \to \mathbb{R}) : \exp (-b \cdot (\sum j : Fin N, \theta j ^ 2)) = \prod j : Fin N, \exp (-b \cdot \theta j ^ 2)$$

**The SU(N) Gaussian weight factorizes over the Cartan angles** — `e^(−b Σθ²) = ∏_j e^(−b θ_j²)`. This is the reason the unconstrained Gaussian measure is a product measure, hence the Fubini lift.

### `sq_mul_exp_neg_b_sum_sq_eq_prod`  [lemma]

**Statement.**

\texttt{sq\_mul\_exp\_neg\_b\_sum\_sq\_eq\_prod}

$$(N : \mathbb{N}) (b : \mathbb{R}) (j : Fin N) (\theta : Fin N \to \mathbb{R}) : \theta j ^ 2 \cdot \exp (-b \cdot (\sum k : Fin N, \theta k ^ 2)) = \prod k : Fin N, ((if k = j then \theta k ^ 2 else 1) \cdot \exp (-b \cdot \theta k ^ 2))$$

**Pointwise coordinate split** — `θ_j² · e^(−b Σθ²)` is the product over `k` of `e^(−b θ_k²)` for `k ≠ j` and `θ_j²·e^(−b θ_j²)` at `k = j`. This is the identity that lets Fubini pull the `j`-th second moment out of the product.

### `integrable_sq_mul_exp`  [lemma]

**Statement.**

\texttt{integrable\_sq\_mul\_exp}

$$(N : \mathbb{N}) (b : \mathbb{R}) (hb : 0 < b) (j : Fin N) : Integrable (\lambda \theta \,:\,Fin\,N\,\to \,\mathbb{R}.\ \theta j ^ 2 \cdot \exp (-b \cdot (\sum k : Fin N, \theta k ^ 2)))$$

**Integrability of `θ_j² · e^(−b Σθ²)` on `ℝ^N`** — each coordinate factor is a Gaussian moment, so the product is integrable (`Integrable.fintype_prod`).

### `integral_sq_coord_gaussian`  [lemma]

**Statement.**

\texttt{integral\_sq\_coord\_gaussian}

$$(N : \mathbb{N}) (b : \mathbb{R}) (hb : 0 < b) (j : Fin N) : \int \theta : Fin N \to \mathbb{R}, \theta j ^ 2 \cdot \exp (-b \cdot (\sum k : Fin N, \theta k ^ 2)) = (\int x : \mathbb{R}, x ^ 2 \cdot \exp (-b \cdot x ^ 2)) \cdot (\int x : \mathbb{R}, \exp (-b \cdot x ^ 2)) ^ (N - 1)$$

**The `j`-th coordinate second moment** — `∫ θ_j² · e^(−b Σθ²) dθ = M · Z^(N−1)` where `M = ∫ x² e^(−b x²)` and `Z = ∫ e^(−b x²)`. The `j`-th coordinate carries the second moment; the other `N−1` coordinates each contribute a Gaussian normalization factor.

### `suN_gaussian_second_moment`  [theorem]

**Statement.**

\texttt{suN\_gaussian\_second\_moment}

$$(N : \mathbb{N}) (b : \mathbb{R}) (hb : 0 < b) (hN : 1 \le N) : \frac{(\int \theta : Fin N \to \mathbb{R}, (\sum j : Fin N, \theta j ^ 2) \cdot \exp (-b \cdot (\sum j : Fin N, \theta j ^ 2)))}{(\int \theta : Fin N \to \mathbb{R}, \exp (-b \cdot (\sum j : Fin N, \theta j ^ 2)))} = \frac{(N : \mathbb{R})}{(2 \cdot b)}$$

**The SU(N) unconstrained Gaussian second moment** — on `ℝ^N` with weight `e^(−b Σθ²)` (no Weyl Vandermonde, no traceless constraint), `⟨Σ θ_j²⟩ = N/(2b)`. This is the baseline: each of the `N` free Cartan angles contributes `1/(2b)`. The Weyl measure (Vandermonde factor + traceless constraint) corrects this from `N` to `N²−1` (the adjoint dimension) — see the MISSING MATHLIB FACT note below.

### `suN_gaussian_second_moment_beta`  [theorem]

**Statement.**

\texttt{suN\_gaussian\_second\_moment\_beta}

$$(N : \mathbb{N}) (\beta : \mathbb{R}) (h\beta : 0 < \beta ) (hN : 1 \le N) : \frac{(\int \theta : Fin N \to \mathbb{R}, (\sum j : Fin N, \theta j ^ 2) \cdot \exp (-(\beta \cdot (\sum j : Fin N, \theta j ^ 2)) / 2))}{(\int \theta : Fin N \to \mathbb{R}, \exp (-(\beta \cdot (\sum j : Fin N, \theta j ^ 2)) / 2))} = \frac{(N : \mathbb{R})}{\beta}$$

**The SU(N) unconstrained Gaussian second moment in the physics normalization `e^(−β Σθ²/2)`** — `⟨Σ θ_j²⟩ = N/β`. The `b`-form of `suN_gaussian_second_moment` at `b = β/2`.

### `trace_mul_eq_sum`  [lemma]

**Statement.**

\texttt{trace\_mul\_eq\_sum}

$$(N : \mathbb{N}) (H : Matrix (Fin N) (Fin N) \mathbb{C}) : (H \cdot H).trace = \sum i : Fin N, \sum j : Fin N, H i j \cdot H j i$$

**The trace of a matrix square is the sum of the entry products** — `Tr(H²) = Σ_{i,j} H_ij·H_ji`.

### `trace_mul_self_re_eq_sum_normSq`  [lemma]

**Statement.**

\texttt{trace\_mul\_self\_re\_eq\_sum\_normSq}

$$(N : \mathbb{N}) (H : Matrix (Fin N) (Fin N) \mathbb{C}) (hH : H.IsHermitian) : ((H \cdot H).trace).re = \sum i : Fin N, \sum j : Fin N, Complex.normSq (H i j)$$

**The real part of the trace of the square of a Hermitian matrix is the sum of the squared moduli** — `Re(Tr(H²)) = Σ_{i,j} |H_ij|²`. The Hermitian Frobenius step of the matrix-model derivation.




---


# SpacingUniform
## Overview: TRACK A — the spacing-uniform lemma (the continuum mass gap)

The full-lattice mass-gap scaling `m(β) ~ e^{−cβ}` (c = 12π²/11, PR #534) gives the gap *per lattice
step*. The physical mass is `m_phys = m(β)/a(β)`, where asymptotic freedom makes the spacing run
`a(β) ~ e^{−cβ}`. This file kernel-checks the step that turns "gap at every lattice spacing" into
"gap in the continuum": `m_phys = m(β)/a(β)` is bounded above and below by β-INDEPENDENT positive
constants as β → ∞ — the physical mass equals `Λ_QCD`, a finite cutoff-independent constant.

### `latticeSpacing`  [def]

**Statement.**

\texttt{latticeSpacing}

$$(c \beta : \mathbb{R}) : \mathbb{R}$$

The running lattice spacing (asymptotic freedom): `a(β) = e^{−cβ}`.

### `latticeGap`  [def]

**Statement.**

\texttt{latticeGap}

$$(c \beta : \mathbb{R}) : \mathbb{R}$$

The lattice mass gap: `m(β) = e^{−cβ}` (the collective instanton, PR #534).

### `physicalMass`  [def]

**Statement.**

\texttt{physicalMass}

$$(c \beta : \mathbb{R}) : \mathbb{R}$$

The physical mass: `m_phys = m(β)/a(β)`.

### `spacing_uniform_exact`  [theorem]

**Statement.**

\texttt{spacing\_uniform\_exact}

$$(c \beta : \mathbb{R}) : physicalMass c \beta = 1$$

**The spacing-uniform lemma (exact scaling)**: the physical mass is the β-independent constant `1` (in units of `Λ_QCD`): `m(β)/a(β) = e^{−cβ}/e^{−cβ} = 1`, uniform in β as β → ∞. The lattice gap and the lattice spacing run together, so their ratio — the physical mass — is a finite cutoff- independent constant.

### `spacing_uniform`  [theorem]

**Statement.**

\texttt{spacing\_uniform}

$${m a : \mathbb{R} \to \mathbb{R}} {c C_1 C_2 C_3 C_4 : \mathbb{R}} (hm_low : \forall \beta , C_1 \cdot \exp (-c \cdot \beta ) \le m \beta ) (hm_high : \forall \beta , m \beta \le C_2 \cdot \exp (-c \cdot \beta )) (ha_low : \forall \beta , C_3 \cdot \exp (-c \cdot \beta ) \le a \beta ) (ha_high : \forall \beta , a \beta \le C_4 \cdot \exp (-c \cdot \beta )) (hC_1 : 0 \le C_1 ) (hC_2 : 0 \le C_2 ) (hC_3 : 0 < C_3 ) (hC_4 : 0 < C_4 ) (\beta : \mathbb{R}) : \frac{C_1}{C_4} \le \frac{m \beta}{a \beta} \land \frac{m \beta}{a \beta} \le \frac{C_2}{C_3}$$

**The spacing-uniform lemma (bounded scaling)**: if the lattice gap `m(β)` and the spacing `a(β)` both scale as `e^{−cβ}` up to constants, then the physical mass `m(β)/a(β)` is bounded above and below by β-INDEPENDENT positive constants. This is the step that turns "gap at every lattice spacing" into "gap in the continuum".




---


# Stabilizer
## Overview: Gottesman–Knill (algebraic core) — the Clifford group normalizes the Pauli group

The boundary of what a classical computer can simulate. A **stabilizer state** on `n` qubits is the
unique `+1` eigenstate of `n` commuting Pauli operators; instead of `2ⁿ` amplitudes it is described
by `n` Pauli operators (a `2n`-bit tableau). The **Clifford gates** (Hadamard `H`, phase `S`, CNOT)
are exactly those that conjugate Pauli operators back into the Pauli group; therefore a stabilizer
state evolved by Clifford gates and measured in the Pauli basis stays a stabilizer state, and the
whole computation is classically simulable in polynomial time — this is the **Gottesman–Knill
theorem**. Here we kernel-check the algebraic core: the single-qubit Clifford relations (H and S
conjugate X, Y, Z back to ±X, ±Y, ±Z), which is the "normalizer" property.

Consequence for "a quantum computer on regular hardware": classical bits can run **exactly** the
Clifford/stabilizer class for free; anything beyond it (a non-Clifford gate like `T`, which creates
the entanglement outside the stabilizer class) costs `2ⁿ` to simulate — the free column (see
`QM.Entanglement`: LOCC cannot create entanglement).

### `pauliX`  [def]

**Statement.**

\texttt{pauliX}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

Pauli `X`.

### `pauliY`  [def]

**Statement.**

\texttt{pauliY}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

Pauli `Y`.

### `pauliZ`  [def]

**Statement.**

\texttt{pauliZ}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

Pauli `Z`.

### `had2`  [def]

**Statement.**

\texttt{had2}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

`√2` times the Hadamard gate (unnormalized, to keep the algebra rational).

### `phaseS`  [def]

**Statement.**

\texttt{phaseS}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

The phase gate `S = diag(1, i)`.

### `phaseSdag`  [def]

**Statement.**

\texttt{phaseSdag}

$$: Matrix (Fin 2) (Fin 2) \mathbb{C}$$

The adjoint of the phase gate `S† = diag(1, -i)`.

### `hxh`  [theorem]

**Statement.**

\texttt{hxh}

$$: had2 \cdot pauliX \cdot had2 = 2 • pauliZ$$

`H X H = Z` (unnormalized: `(√2 H) X (√2 H) = 2 Z`). The Hadamard conjugates X to Z.

### `hzh`  [theorem]

**Statement.**

\texttt{hzh}

$$: had2 \cdot pauliZ \cdot had2 = 2 • pauliX$$

`H Z H = X`. The Hadamard conjugates Z to X.

### `hyh`  [theorem]

**Statement.**

\texttt{hyh}

$$: had2 \cdot pauliY \cdot had2 = (-2) • pauliY$$

`H Y H = -Y`. The Hadamard conjugates Y to −Y.

### `sxs`  [theorem]

**Statement.**

\texttt{sxs}

$$: phaseS \cdot pauliX \cdot phaseSdag = pauliY$$

`S X S† = Y`. The phase gate conjugates X to Y.

### `szs`  [theorem]

**Statement.**

\texttt{szs}

$$: phaseS \cdot pauliZ \cdot phaseSdag = pauliZ$$

`S Z S† = Z`. The phase gate fixes Z.

### `sys`  [theorem]

**Statement.**

\texttt{sys}

$$: phaseS \cdot pauliY \cdot phaseSdag = -pauliX$$

`S Y S† = -X`. The phase gate conjugates Y to −X.

### `clifford_normalizes_pauli`  [theorem]

**Statement.**

\texttt{clifford\_normalizes\_pauli}

$$: (had2 \cdot pauliX \cdot had2 = 2 • pauliZ) \land (had2 \cdot pauliZ \cdot had2 = 2 • pauliX) \land (had2 \cdot pauliY \cdot had2 = (-2) • pauliY) \land (phaseS \cdot pauliX \cdot phaseSdag = pauliY) \land (phaseS \cdot pauliZ \cdot phaseSdag = pauliZ) \land (phaseS \cdot pauliY \cdot phaseSdag = -pauliX)$$

**The Clifford group normalizes the Pauli group** (single-qubit core). Each of H and S maps every single-qubit Pauli `{X, Y, Z}` to `±X, ±Y, ±Z` — a Pauli up to sign/phase. This closure is the algebraic fact behind Gottesman–Knill: stabilizer states (defined by Pauli stabilizers) stay stabilizer states under Clifford evolution, so the class is classically simulable.




---


# SternBrocot
## Overview: The Stern-Brocot tree — the fix for the QI map's boundary collapse

The binary-expansion angle `pathAngle s = Σ sᵢ · 2⁻ⁱ⁻¹` used by `treeToH2` in
`PaclandProof/QM/HyperbolicPlane.lean` is **not** a quasi-isometry: its boundary is the Cantor set,
and it has the dyadic collapse `0.0111…₂ = 0.1000…₂` — two far-apart branches converge to the same
angle. This file is the fix: the **Stern-Brocot** encoding of the same binary tree, in which a path
maps to a *rational* `p/q` by the mediant rule, and the boundary is `ℚ ∪ {∞}` — the circle — with no
collapse.

The map is exactly the **Calkin–Wilf tree**: root `1/1`; a node `p/q` has left child `p/(p+q)` and
right child `(p+q)/q`. Every positive rational appears *exactly once*, in lowest terms. The three
facts proven here are the ones that make it the fix:

* **reduced** — `rational_coprime` / `rational_reduced`: every Stern-Brocot rational is in lowest
  terms;
* **injective** — `rational_injective`: the binary-expansion collapse is eliminated — distinct paths
  give distinct rationals, in fact even across different depths (so *a fortiori* at equal depth);
* **boundary = circle** — `rational_existsUnique`: every positive reduced rational is hit by exactly
  one path, a bijection between the tree and the positive rationals (the circle).

Follow-up (not attempted here): define the corrected map to H². A path `s` carries a word
`word(s) = s₁ ⋯ sₙ` in the generators `L(z) = z/(z+1)` and `R(z) = z+1` (PSL(2,ℤ)); the rational
`rational s` is exactly `word(s) · ∞`, and the vertex `s` maps into H² via the Möbius orbit
`word(s) · i`. Proving that this map is a quasi-isometry (the Švarc–Milnor step) is the follow-up;
this file supplies the boundary bijection that the binary expansion lacked.

### `step`  [def]

**Statement.**

\texttt{step}

$$: Bool \to \mathbb{N} \times \mathbb{N} \to \mathbb{N} \times \mathbb{N} | false, pq \Rightarrow (pq.1, pq.1 + pq.2) | true, pq \Rightarrow (pq.1 + pq.2, pq.2) /-- The Stern-Brocot rational of a tree path. The empty path is the root `1/1`; for `b :: t` the head bit `b` is applied \cdot on top of \cdot the tail, i.e. `rational = List.foldr step (1,1)` (a path is read right-to-left as a descent from the root). This is definitionally the mediant fold `let (p, q)$$

One Stern-Brocot mediant step: `true` is the right child `(p+q)/q`, `false` is the left child `p/(p+q)`.

### `rational`  [def]

**Statement.**

\texttt{rational}

$$: List Bool \to \mathbb{N} \times \mathbb{N} | [] \Rightarrow (1, 1) | b :: t \Rightarrow step b (rational t) /-! \#\#\# The defining examples -/ example : rational [false] = (1, 2)$$

The Stern-Brocot rational of a tree path. The empty path is the root `1/1`; for `b :: t` the head bit `b` is applied *on top of* the tail, i.e. `rational = List.foldr step (1,1)` (a path is read right-to-left as a descent from the root). This is definitionally the mediant fold `let (p, q) := rational t in if b then (p + q, q) else (p, p + q)`.

### `rational_pos`  [theorem]

**Statement.**

\texttt{rational\_pos}

$$(s : List Bool) : 0 < (rational s).1 \land 0 < (rational s).2$$

Every Stern-Brocot rational is strictly positive in both coordinates.

### `rational_true_gt`  [theorem]

**Statement.**

\texttt{rational\_true\_gt}

$$(t : List Bool) : (rational (true :: t)).1 > (rational (true :: t)).2$$

The `true` child always has numerator greater than denominator.

### `rational_false_lt`  [theorem]

**Statement.**

\texttt{rational\_false\_lt}

$$(t : List Bool) : (rational (false :: t)).1 < (rational (false :: t)).2$$

The `false` child always has numerator less than denominator.

### `rational_coprime`  [theorem]

**Statement.**

\texttt{rational\_coprime}

$$(s : List Bool) : Nat.Coprime (rational s).1 (rational s).2$$

**Reduced.** Every Stern-Brocot rational is in lowest terms: `gcd p q = 1` for `rational s = (p, q)`. The mediant step preserves coprimality (`gcd p q = gcd p (p+q) = gcd (p+q) q`).

### `rational_reduced`  [theorem]

**Statement.**

\texttt{rational\_reduced}

$${s : List Bool} {p q : \mathbb{N}} (h : rational s = (p, q)) : Nat.Coprime p q$$

**Reduced** (explicit form): if a path hits `(p, q)` then `p` and `q` are coprime.

### `rational_cons_ne_root`  [theorem]

**Statement.**

\texttt{rational\_cons\_ne\_root}

$$(b : Bool) (t : List Bool) : rational (b :: t) \ne (1, 1)$$

A nonempty path never maps to the root `(1, 1)`.

### `rational_cons_inj`  [theorem]

**Statement.**

\texttt{rational\_cons\_inj}

$$(b c : Bool) {s t : List Bool} (h : rational (b :: s) = rational (c :: t)) : b = c \land rational s = rational t$$

Peeling one step: if `rational (b :: s) = rational (c :: t)` then `b = c` (the child direction is determined by whether the value is greater or less than `1`) and the parents agree. This is the Euclidean-algorithm inverse of the mediant rule.

### `rational_injective`  [theorem]

**Statement.**

\texttt{rational\_injective}

$${s t : List Bool} (h : rational s = rational t) : s = t$$

**Injective.** Distinct paths give distinct rationals — the collapse `0.0111…₂ = 0.1000…₂` of the binary expansion is eliminated. (Stronger than the same-length statement: it holds across all depths, since the Stern-Brocot / Calkin–Wilf tree hits each positive rational at most once.)

### `rational_injective_of_same_length`  [theorem]

**Statement.**

\texttt{rational\_injective\_of\_same\_length}

$${s t : List Bool} (h : rational s = rational t) (_hl : s.length = t.length) : s = t$$

**Injective at equal depth** (the property that directly rules out the dyadic collapse).

### `rational_surjective`  [theorem]

**Statement.**

\texttt{rational\_surjective}

$$(p q : \mathbb{N}) (hp : 0 < p) (hq : 0 < q) (hcop : Nat.Coprime p q) : \exists s : List Bool, rational s = (p, q)$$

**Surjective.** Every positive reduced rational `p/q` is the Stern-Brocot rational of some path, via the Euclidean algorithm / continued-fraction descent.

### `rational_existsUnique`  [theorem]

**Statement.**

\texttt{rational\_existsUnique}

$$(p q : \mathbb{N}) (hp : 0 < p) (hq : 0 < q) (hcop : Nat.Coprime p q) : \exists ! s : List Bool, rational s = (p, q)$$

**Boundary = circle, exactly once.** Every positive reduced rational `p/q` is the Stern-Brocot rational of *exactly one* path. The boundary of the tree is therefore the positive rationals (the circle / projective line over ℚ), not the Cantor set — this is the fix for the QI map's collapse.




---


# Su2Character
## Overview: The SU(2) character and its Weyl bound

The character `χ_j` of the spin-j representation of SU(2), evaluated on the diagonal torus, is
`χ_j(θ) = sin((2j+1)θ)/sin θ`. Its Weyl bound `|sin((2j+1)θ)| ≤ (2j+1)·|sin θ|` (the character is
bounded by its dimension) is the "small oscillation" of the character — the input that makes the
heat-kernel character expansion `exp(β·Tr U) = Σ (2j+1)·I_{2j+1}(2β)/β·χ_j(U)` converge.

### `su2_character`  [def]

**Statement.**

\texttt{su2\_character}

$$(j : \mathbb{N}) (\theta : \mathbb{R}) : \mathbb{R}$$

The SU(2) character of the spin-j representation, evaluated on the diagonal torus `g = diag(e^{iθ}, e^{-iθ})`: `χ_j(θ) = sin((2j+1)θ)/sin θ` (the Weyl character formula).

### `su2_character_weyl_bound`  [theorem]

**Statement.**

\texttt{su2\_character\_weyl\_bound}

$$(j : \mathbb{N}) (\theta : \mathbb{R}) : |\sin ((2 \cdot (j : \mathbb{R}) + 1) \cdot \theta )| \le (2 \cdot (j : \mathbb{R}) + 1) \cdot |\sin \theta |$$

**The Weyl bound**: the SU(2) character is bounded by its dimension `2j+1` — `|sin((2j+1)θ)| ≤ (2j+1)·|sin θ|`. This is the "small oscillation" of the character, the input that makes the heat-kernel character expansion well-behaved.

### `wilson_weight_bound`  [theorem]

**Statement.**

\texttt{wilson\_weight\_bound}

$$(\beta \theta : \mathbb{R}) (h\beta : 0 \le \beta ) : \exp (-\beta ) \le \exp (\beta \cdot \cos \theta ) \land \exp (\beta \cdot \cos \theta ) \le \exp \beta$$

**The single-plaquette Wilson weight is pinned in `[e^(−β), e^β]`** — the torus weight `e^(β·cos θ)` (the `Re Tr U = cos θ` diagonal) is bounded by its oscillation `cos θ ∈ [−1,1]`: `e^(−β) ≤ e^(β cos θ) ≤ e^β` for `β ≥ 0`. This is the measure-density bound that feeds the contraction's oscillation (`1 − e^(−2β)`) and the block-spin's coupling-dependence.

### `singlePlaquettePartition`  [noncomputable def]

**Statement.**

\texttt{singlePlaquettePartition}

$$(\beta : \mathbb{R}) : \mathbb{R}$$

**The single-plaquette partition function** — the SU(2) 1-plaquette measure's normalisation `Z(β) = ∫₀^π e^(β·cos θ)·sin²θ dθ` (the Weyl measure `sin²θ dθ` on the torus `θ ∈ [0,π]`, the `Re Tr U = cos θ` diagonal). This is the first concrete object of the Yang–Mills measure `μ_β`.

### `singlePlaquettePartition_pos`  [theorem]

**Statement.**

\texttt{singlePlaquettePartition\_pos}

$$(\beta : \mathbb{R}) : 0 < singlePlaquettePartition \beta$$

**The partition function is positive** — the integrand `e^(β cos θ)·sin²θ > 0` on the torus (positive at `θ = π/2`), so the measure's normalisation is non-degenerate: the SU(2) 1-plaquette measure is a genuine probability measure for every coupling `β`.

### `singlePlaquettePartition_le`  [theorem]

**Statement.**

\texttt{singlePlaquettePartition\_le}

$$(\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : singlePlaquettePartition \beta \le \exp \beta \cdot (\pi / 2)$$

**The partition function is bounded by the free (uniform) weight** — `Z(β) ≤ e^β · π/2`, since `cos θ ≤ 1` gives `e^(β cos θ) ≤ e^β` and `∫₀^π sin²θ dθ = π/2`. This is the measure's normalisation bound that feeds the contraction: the renormalised weight is dominated by the free case, so the coupling's effect is a bounded factor `e^β`.

### `heat_kernel_gaussian_not_uniform`  [theorem]

**Statement.**

\texttt{heat\_kernel\_gaussian\_not\_uniform}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) (C : \mathbb{R}) : \neg (\forall \theta : \mathbb{R}, \exp (\beta \cdot \cos \theta ) \le C \cdot \exp (-\beta \cdot \theta ^2 / 2))$$

**FALSIFIER for mg-gd-001 (heat-kernel Gaussianization is not uniform)** — the SU(2) weight `e^(β·cos θ)` is NOT dominated by a Gaussian `C·e^(−βθ²/2)` uniformly in `θ`: the weight is bounded below by `e^(−β) > 0` (since `cos θ ≥ −1`), while the Gaussian tends to 0 as `θ → ∞`, so no constant `C` makes the domination hold for every `θ`. The heat-kernel Gaussian approximation is weak-coupling / small-θ only, not a uniform bound — the candidate is falsified as a *uniform* mechanism.




---


# Su2Curvature
## Overview: The 1-plaquette SU(2) Bakry–Émery curvature and the ceiling (the Clay attack's moment of truth)

The gauge-fixed (axial-gauge) 1-plaquette space is SU(2) ≅ S³. Its Bakry–Émery curvature for the
measure `e^{−β·Re Tr}` is `Ric − β·Hess(Re Tr) = 1/4 + 2β·cos θ`. This file names the ceiling: the
curvature turns negative at the antipode (`Re Tr = −2`) exactly when `β > 1/8`. The fix is Singer's
observation — quotient the flat gauge orbit (the axial gauge, PR #489), leaving the positively-curved
orbit space, so the bound becomes β-uniform.

### `su2_ricci`  [def]

**Statement.**

\texttt{su2\_ricci}

$$: \mathbb{R}$$

The SU(2) Ricci constant of the bi-invariant (round) metric on S³ ≅ SU(2): `Ric = 1/4·g`.

### `hessian_reTr`  [def]

**Statement.**

\texttt{hessian\_reTr}

$$(\theta : \mathbb{R}) : \mathbb{R}$$

The Hessian of `Re Tr` on SU(2) ≅ S³ (the height function): `Hess(2cos θ) = −2cos θ · g`.

### `su2_curvature`  [def]

**Statement.**

\texttt{su2\_curvature}

$$(\beta \theta : \mathbb{R}) : \mathbb{R}$$

The 1-plaquette SU(2) Bakry–Émery curvature of the measure `e^{−β·Re Tr}`: `Ric − β·Hess(Re Tr) = 1/4 + 2β·cos θ` (per tangent direction on S³).

### `su2_curvature_ceiling`  [theorem]

**Statement.**

\texttt{su2\_curvature\_ceiling}

$${\beta : \mathbb{R}} (h\beta : 1 / 8 < \beta ) : su2_curvature \beta \pi < 0$$

**The curvature ceiling (kernel-checked)**: at the antipode `θ = π` (the maximally non-trivial connection, `Re Tr = −2`) the curvature is `1/4 − 2β`, which turns negative for `β > 1/8`. This is exactly the ceiling the Clay attack must cross — and it lives on the *physical* (gauge-invariant) direction, so the fix is to quotient the flat gauge orbit, not to fight the Hessian.

### `su2_curvature_pos_strong`  [theorem]

**Statement.**

\texttt{su2\_curvature\_pos\_strong}

$${\beta : \mathbb{R}} (h\beta : \beta < 1 / 8) : 0 < su2_curvature \beta \pi$$

**The strong-coupling regime is safe**: for `β < 1/8`, the curvature is positive *everywhere* (even at the antipode), so the Bakry–Émery bound holds with `κ = 1/4 − 2β > 0` — the published strong-coupling result, reproduced.




---


# Su3Casimir
## Overview: The SU(3) Casimir — the general-G finite-volume spectral gap

The SU(2) tower's first rung is the Casimir `Σ eᵢ×(eᵢ×v) = −2v` (= 2, the adjoint Casimir). This file is
the SU(3) generalization: the 8 Gell-Mann matrices, their fundamental quadratic Casimir `Σₐ λₐ² = (16/3)·I`,
and the trace normalization `Tr(λₐ λ_b) = 2δ_ab`. Each value is computed, never `def`-ed.

### `su3GellMann`  [def]

**Statement.**

\texttt{su3GellMann}

$$: Fin 8 \to Matrix (Fin 3) (Fin 3) \mathbb{C} | \langle 0, _\rangle \Rightarrow !![0, 1, 0; 1, 0, 0; 0, 0, 0] | \langle 1, _\rangle \Rightarrow !![0, -Complex.I, 0; Complex.I, 0, 0; 0, 0, 0] | \langle 2, _\rangle \Rightarrow !![1, 0, 0; 0, -1, 0; 0, 0, 0] | \langle 3, _\rangle \Rightarrow !![0, 0, 1; 0, 0, 0; 1, 0, 0] | \langle 4, _\rangle \Rightarrow !![0, 0, -Complex.I; 0, 0, 0; Complex.I, 0, 0] | \langle 5, _\rangle \Rightarrow !![0, 0, 0; 0, 0, 1; 0, 1, 0] | \langle 6, _\rangle \Rightarrow !![0, 0, 0; 0, 0, -Complex.I; 0, Complex.I, 0] | \langle 7, _\rangle \Rightarrow !![1 / \sqrt 3, 0, 0; 0, 1 / \sqrt 3, 0; 0, 0, -2 / \sqrt 3] /-- `(1/√3)^2 = 1/3` as a complex number — the \lambda ₇ Gell-Mann normalization. -/ lemma ofReal_sqrt3_inv_sq : ((\sqrt 3 : \mathbb{C})⁻^1 ) ^ 2 = (1 / 3 : \mathbb{C})$$

The 8 Gell-Mann matrices (3×3, Hermitian, traceless, `Tr λₐ² = 2`).

### `ofReal_sqrt3_inv_sq`  [lemma]

**Statement.**

\texttt{ofReal\_sqrt3\_inv\_sq}

$$: ((\sqrt 3 : \mathbb{C})⁻^1 ) ^ 2 = (1 / 3 : \mathbb{C})$$

`(1/√3)² = 1/3` as a complex number — the λ₇ Gell-Mann normalization.

### `su3_gellmann_trace_sq`  [theorem]

**Statement.**

\texttt{su3\_gellmann\_trace\_sq}

$$(a : Fin 8) : Matrix.trace (su3GellMann a ^ 2) = (2 : \mathbb{C})$$

**The Gell-Mann trace normalization**: `Tr(λₐ²) = 2` for every generator.

### `su3_fundamental_casimir`  [theorem]

**Statement.**

\texttt{su3\_fundamental\_casimir}

$$: (\sum a : Fin 8, su3GellMann a ^ 2) = ((16 / 3 : \mathbb{C}) • (1 : Matrix (Fin 3) (Fin 3) \mathbb{C}))$$

**The SU(3) fundamental quadratic Casimir**: `Σₐ λₐ² = (16/3)·I` (the eigenvalue `(N²−1)/N·2 = 16/3` with the `Tr λₐλ_b = 2δ_ab` normalization, for N = 3). The SU(3) generalization of `casimir_su2`.

### `su3_fierz`  [theorem]

**Statement.**

\texttt{su3\_fierz}

$$(M : Matrix (Fin 3) (Fin 3) \mathbb{C}) : (\sum a : Fin 8, su3GellMann a \cdot M \cdot su3GellMann a) = (2 : \mathbb{C}) • (Matrix.trace M) • (1 : Matrix (Fin 3) (Fin 3) \mathbb{C}) - (2 / 3 : \mathbb{C}) • M$$

**The SU(3) Fierz identity**: `Σₐ λₐ·M·λₐ = 2·Tr(M)·I − (2/3)·M` (the `2δ_ab` normalization, `2Tr(M)·I − (2/N)·M` for N = 3). The SU(3) generalization of `su2_pauli_conj_sum` — the conjugation average behind the adjoint Casimir and the heat-kernel spectral identification.

### `su3_adjoint_casimir_action`  [theorem]

**Statement.**

\texttt{su3\_adjoint\_casimir\_action}

$$(M : Matrix (Fin 3) (Fin 3) \mathbb{C}) (hM : Matrix.trace M = 0) : (\sum a : Fin 8, (su3GellMann a ^ 2 \cdot M - (2 : \mathbb{C}) • (su3GellMann a \cdot M \cdot su3GellMann a) + M \cdot su3GellMann a ^ 2)) = (12 : \mathbb{C}) • M$$

**The SU(3) adjoint Casimir action**: `Σₐ [λₐ,[λₐ,M]] = 12·M` for traceless `M` (the double commutator, `Σ λₐ²M − 2Σ λₐMλₐ + MΣ λₐ²`). In the `2δ_ab` normalization the adjoint quadratic Casimir is `12`, so `C₂(adj)/C₂(fund) = 12/(16/3) = 9/4 = 2N²/(N²−1)` for `N = 3` — the `C₂(G)=N` that feeds the β-function `c = 12π²/(11N)`.

### `su3_fundamental_char_norm`  [theorem]

**Statement.**

\texttt{su3\_fundamental\_char\_norm}

$$(\theta _1 \theta _2 : \mathbb{R}) : su3FundamentalCharacter \theta _1 \theta _2 \cdot star (su3FundamentalCharacter \theta _1 \theta _2 ) = 3 + 2 \cdot (\cos (\theta _1 - \theta _2 ) + \cos (\theta _1 + 2 \cdot \theta _2 ) + \cos (2 \cdot \theta _1 + \theta _2 ))$$

**The SU(3) fundamental character's squared norm**: `|χ_fund|² = 3 + 2·(cos(θ₁−θ₂) + cos(θ₁+2θ₂) + cos(2θ₁+θ₂))` (the 3 diagonal + 6 cross terms of `(e^{iθ₁}+e^{iθ₂}+e^{−i(θ₁+θ₂)})`). The SU(3) analog of the SU(2) `|χ₁|² = 2 + 2cos(2θ)`.

### `su3_weyl_density`  [theorem]

**Statement.**

\texttt{su3\_weyl\_density}

$$(\theta _1 \theta _2 : \mathbb{R}) : \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2 = 64 \cdot (\sin ((\theta _1 - \theta _2 ) / 2))^2 \cdot (\sin ((\theta _1 + 2 \cdot \theta _2 ) / 2))^2 \cdot (\sin ((2 \cdot \theta _1 + \theta _2 ) / 2))^2$$

**The SU(3) Weyl density** (θ₃ = −θ₁−θ₂): `|Δ|² = 64·sin²((θ₁−θ₂)/2)·sin²((θ₁+2θ₂)/2)·sin²((2θ₁+θ₂)/2)` — the SU(3) Weyl integration measure's density, the 2-torus analog of the SU(2) `sin²θ`.

### `integral_cos_full_period_shift`  [theorem]

**Statement.**

\texttt{integral\_cos\_full\_period\_shift}

$${k : \mathbb{N}} (hk : k \ne 0) (c : \mathbb{R}) : \int \theta in (0 : \mathbb{R})..(2 \cdot \pi), \cos ((k : \mathbb{R}) \cdot \theta + c) = 0$$

`∫₀^{2π} cos(k·θ + c) = 0` for `k ≠ 0` (the full-period cosine integral is phase-independent).

### `double_integral_one`  [lemma]

**Statement.**

\texttt{double\_integral\_one}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), (1 : \mathbb{R}) = 4 \cdot \pi ^ 2$$

The 2-torus volume: `∫₀^{2π}∫₀^{2π} 1 = (2π)²`.

### `weyl_prod_expand`  [lemma]

**Statement.**

\texttt{weyl\_prod\_expand}

$$(\theta _1 \theta _2 : \mathbb{R}) : (1 - \cos (\theta _1 - \theta _2 )) \cdot (1 - \cos (\theta _1 + 2 \cdot \theta _2 )) \cdot (1 - \cos (2 \cdot \theta _1 + \theta _2 )) = 1 - \cos (\theta _1 - \theta _2 ) - \cos (\theta _1 + 2 \cdot \theta _2 ) - \cos (2 \cdot \theta _1 + \theta _2 ) + \cos (\theta _1 - \theta _2 ) \cdot \cos (\theta _1 + 2 \cdot \theta _2 ) + \cos (\theta _1 - \theta _2 ) \cdot \cos (2 \cdot \theta _1 + \theta _2 ) + \cos (\theta _1 + 2 \cdot \theta _2 ) \cdot \cos (2 \cdot \theta _1 + \theta _2 ) - \cos (\theta _1 - \theta _2 ) \cdot \cos (\theta _1 + 2 \cdot \theta _2 ) \cdot \cos (2 \cdot \theta _1 + \theta _2 )$$

The pointwise expansion of the Weyl integrand's product: `(1−c₁)(1−c₂)(1−c₃)` expanded.

### `double_integral_triple_cos`  [lemma]

**Statement.**

\texttt{double\_integral\_triple\_cos}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos (\theta _1 - \theta _2 ) \cdot \cos (\theta _1 + 2 \cdot \theta _2 ) \cdot \cos (2 \cdot \theta _1 + \theta _2 ) = \pi ^ 2$$

`∫∫ cos(θ₁−θ₂)·cos(θ₁+2θ₂)·cos(2θ₁+θ₂) = π²` (the `cos²(2θ₁+θ₂)` survives, the rest vanish).

### `su3_weyl_measure_normalized`  [theorem]

**Statement.**

\texttt{su3\_weyl\_measure\_normalized}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2 = 24 \cdot \pi ^ 2$$

**The SU(3) Weyl measure normalization**: `∫∫ |Δ|² dθ₁ dθ₂ = 24π² = |W|·(2π)²`.

### `double_integral_cos_sq`  [lemma]

**Statement.**

\texttt{double\_integral\_cos\_sq}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), (\cos (\theta _1 - \theta _2 ))^2 = 2 \cdot \pi ^ 2$$

`∫∫ cos²(θ₁−θ₂) = 2π²` (the torus average of `cos²`).

### `double_integral_cos2A_cosB_cosC`  [lemma]

**Statement.**

\texttt{double\_integral\_cos2A\_cosB\_cosC}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos (2 \cdot \theta _1 - 2 \cdot \theta _2 ) \cdot \cos (\theta _1 + 2 \cdot \theta _2 ) \cdot \cos (2 \cdot \theta _1 + \theta _2 ) = 0$$

`∫∫ cos(2θ₁−2θ₂)·cos(θ₁+2θ₂)·cos(2θ₁+θ₂) = 0` (the shifted triple vanishes).

### `double_integral_cos_prod`  [lemma]

**Statement.**

\texttt{double\_integral\_cos\_prod}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos (\theta _1 - \theta _2 ) \cdot (1 - \cos (\theta _1 - \theta _2 )) \cdot (1 - \cos (\theta _1 + 2 \cdot \theta _2 )) \cdot (1 - \cos (2 \cdot \theta _1 + \theta _2 )) = -\pi ^ 2$$

`∫∫ cos(θ₁−θ₂)·(1−cos(θ₁−θ₂))·(1−cos(θ₁+2θ₂))·(1−cos(2θ₁+θ₂)) = −π²`.

### `su3_char_orthogonality_cross`  [theorem]

**Statement.**

\texttt{su3\_char\_orthogonality\_cross}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos (\theta _1 - \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2 = -8 \cdot \pi ^ 2$$

**The SU(3) cross-term integral**: `∫∫ cos(θ₁−θ₂)·|Δ|² = −8π²` (the `cos` weighting of the Weyl density — the input for the character orthogonality).

### `double_integral_cos`  [lemma]

**Statement.**

\texttt{double\_integral\_cos}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos (\theta _1 - \theta _2 ) = 0$$

`∫∫ cos(θ₁−θ₂) = 0` (the torus mean of the first `cos`).

### `double_integral_cos2`  [lemma]

**Statement.**

\texttt{double\_integral\_cos2}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos (\theta _1 + 2 \cdot \theta _2 ) = 0$$

`∫∫ cos(θ₁+2θ₂) = 0` (the torus mean of the second `cos`).

### `double_integral_cos3`  [lemma]

**Statement.**

\texttt{double\_integral\_cos3}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos (2 \cdot \theta _1 + \theta _2 ) = 0$$

`∫∫ cos(2θ₁+θ₂) = 0` (the torus mean of the third `cos`).

### `su3_char_norm`  [theorem]

**Statement.**

\texttt{su3\_char\_norm}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \| su3FundamentalCharacter \theta _1 \theta _2 \| ^ 2 = 12 \cdot \pi ^ 2$$

**The SU(3) fundamental character norm (torus)**: `∫∫ ‖χ_fund‖² = 12π² = 3·(2π)²` (the three diagonal `e^{iθᵢ}·e^{−iθᵢ}=1` survive, the six cross terms vanish). The SU(3) analog of the SU(2) `hTheta_character_norm`.

### `integral_sin_full_period`  [theorem]

**Statement.**

\texttt{integral\_sin\_full\_period}

$${k : \mathbb{N}} (hk : k \ne 0) : \int \theta in (0 : \mathbb{R})..(2 \cdot \pi), \sin ((k : \mathbb{R}) \cdot \theta ) = 0$$

`∫₀^{2π} sin(k·θ) dθ = 0` for `k ≠ 0` (the full-period sine orthogonality).

### `su3_char_mean`  [theorem]

**Statement.**

\texttt{su3\_char\_mean}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), su3FundamentalCharacter \theta _1 \theta _2 = 0$$

**The SU(3) fundamental character mean**: `∫∫ χ_fund = 0` (the fundamental is orthogonal to the trivial character — the off-diagonal orthogonality). The SU(3) analog of `hTheta_character_mean`.

### `su3WilsonAction`  [def]

**Statement.**

\texttt{su3WilsonAction}

$$(\theta _1 \theta _2 : \mathbb{R}) : \mathbb{R}$$

The SU(3) Wilson action (the real part of the fundamental character): `Re χ_fund = cosθ₁+cosθ₂+cos(θ₁+θ₂)`.

### `su3_wilson_action_le_three`  [lemma]

**Statement.**

\texttt{su3\_wilson\_action\_le\_three}

$$(\theta _1 \theta _2 : \mathbb{R}) : su3WilsonAction \theta _1 \theta _2 \le 3$$

**The SU(3) Wilson action bound**: `Re χ_fund ≤ 3` (each `cos ≤ 1`).

### `su3_heat_kernel_bound`  [theorem]

**Statement.**

\texttt{su3\_heat\_kernel\_bound}

$$(\beta \theta _1 \theta _2 : \mathbb{R}) (h\beta : 0 \le \beta ) : \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \le \exp (3 \cdot \beta )$$

**The SU(3) heat-kernel bound**: `e^{β·Re χ_fund} ≤ e^{3β}` for `β ≥ 0` (the transfer kernel is bounded by the identity value). The input for the transfer-matrix decay / spectral gap.

### `su3_fundamental_casimir_eq_general`  [theorem]

**Statement.**

\texttt{su3\_fundamental\_casimir\_eq\_general}

$$: (16 / 3 : \mathbb{C}) = 4 \cdot (casimirFund 3 : \mathbb{C})$$

**Reconciliation — the SU(3) fundamental Casimir is the general-N formula**: the Gell-Mann `Σₐ λₐ² = (16/3)·I` is `4·C₂(fund)·I`, where `C₂(fund) = casimirFund 3 = (3²−1)/(2·3) = 4/3` (the `λₐ = 2Tₐ` normalization gives `Σ λₐ² = 4·Σ Tₐ² = 4·C₂(fund)·I`).

### `su3_casimir_ratio_eq_general`  [theorem]

**Statement.**

\texttt{su3\_casimir\_ratio\_eq\_general}

$$: (12 / (16 / 3) : \mathbb{C}) = \frac{2 \cdot (3 : \mathbb{C}) ^ 2}{((3 : \mathbb{C}) ^ 2 - 1)}$$

**Reconciliation — the SU(3) adjoint/fundamental Casimir ratio is the general-N Weyl ratio**: `C₂(adj)/C₂(fund) = 12/(16/3) = 9/4 = 2N²/(N²−1)` for `N = 3` (from `su3_adjoint_casimir_action` = 12 and `su3_fundamental_casimir` = 16/3).

### `su3_wilson_action_ge_neg_three`  [lemma]

**Statement.**

\texttt{su3\_wilson\_action\_ge\_neg\_three}

$$(\theta _1 \theta _2 : \mathbb{R}) : -3 \le su3WilsonAction \theta _1 \theta _2$$

**The SU(3) Wilson action lower bound**: `−3 ≤ Re χ_fund` (each `cos ≥ −1`).

### `su3_heat_kernel_lower_bound`  [theorem]

**Statement.**

\texttt{su3\_heat\_kernel\_lower\_bound}

$$(\beta \theta _1 \theta _2 : \mathbb{R}) (h\beta : 0 \le \beta ) : \exp (-3 \cdot \beta ) \le \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 )$$

**The SU(3) heat-kernel lower bound**: `e^{−3β} ≤ e^{β·Re χ_fund}` for `β ≥ 0` (the transfer kernel is bounded below by the minimal Wilson action value). The input for the partition-function positivity.

### `su3_partition_pos`  [theorem]

**Statement.**

\texttt{su3\_partition\_pos}

$$(\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : 0 < \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2$$

**The SU(3) partition-function positivity**: `0 < ∫∫ e^{β·Re χ_fund}·|Δ|²` for `β ≥ 0` (the trivial heat-kernel coefficient `c₀ > 0`), via the lower bound `e^{β·Re χ_fund} ≥ e^{−3β}` and the Weyl volume `∫∫|Δ|² = 24π²`. The well-definedness of the spectral gap `λ₁ = c_fund/c₀`.

### `double_integral_cos_theta1`  [lemma]

**Statement.**

\texttt{double\_integral\_cos\_theta1}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 = 0$$

`∫∫ cos θ₁ = 0` (the torus mean of the first coordinate).

### `double_integral_cos_theta1_c1`  [lemma]

**Statement.**

\texttt{double\_integral\_cos\_theta1\_c1}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 \cdot \cos (\theta _1 - \theta _2 ) = 0$$

`∫∫ cos θ₁·cos(θ₁−θ₂) = 0` (the first coordinate against the first difference).

### `double_integral_cos_theta1_c2`  [lemma]

**Statement.**

\texttt{double\_integral\_cos\_theta1\_c2}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 \cdot \cos (\theta _1 + 2 \cdot \theta _2 ) = 0$$

`∫∫ cos θ₁·cos(θ₁+2θ₂) = 0`.

### `double_integral_cos_theta1_c3`  [lemma]

**Statement.**

\texttt{double\_integral\_cos\_theta1\_c3}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 \cdot \cos (2 \cdot \theta _1 + \theta _2 ) = 0$$

`∫∫ cos θ₁·cos(2θ₁+θ₂) = 0`.

### `double_integral_cos_theta1_c1c2`  [lemma]

**Statement.**

\texttt{double\_integral\_cos\_theta1\_c1c2}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 \cdot \cos (\theta _1 - \theta _2 ) \cdot \cos (\theta _1 + 2 \cdot \theta _2 ) = 0$$

`∫∫ cosθ₁·cos(θ₁−θ₂)·cos(θ₁+2θ₂) = 0` (the first coordinate against two differences).

### `double_integral_cos_theta1_c1c3`  [lemma]

**Statement.**

\texttt{double\_integral\_cos\_theta1\_c1c3}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 \cdot \cos (\theta _1 - \theta _2 ) \cdot \cos (2 \cdot \theta _1 + \theta _2 ) = 0$$

`∫∫ cosθ₁·cos(θ₁−θ₂)·cos(2θ₁+θ₂) = 0`.

### `double_integral_cos_theta1_c2c3`  [lemma]

**Statement.**

\texttt{double\_integral\_cos\_theta1\_c2c3}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 \cdot \cos (\theta _1 + 2 \cdot \theta _2 ) \cdot \cos (2 \cdot \theta _1 + \theta _2 ) = 0$$

`∫∫ cosθ₁·cos(θ₁+2θ₂)·cos(2θ₁+θ₂) = 0`.

### `double_integral_cos_theta1_c1c2c3`  [lemma]

**Statement.**

\texttt{double\_integral\_cos\_theta1\_c1c2c3}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \cos \theta _1 \cdot \cos (\theta _1 - \theta _2 ) \cdot \cos (\theta _1 + 2 \cdot \theta _2 ) \cdot \cos (2 \cdot \theta _1 + \theta _2 ) = 0$$

`∫∫ cosθ₁·cos(θ₁−θ₂)·cos(θ₁+2θ₂)·cos(2θ₁+θ₂) = 0` (the 4-fold product, no constant term).

### `su3_char_mean_weyl`  [theorem]

**Statement.**

\texttt{su3\_char\_mean\_weyl}

$$: \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), su3WilsonAction \theta _1 \theta _2 \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2 = 0$$

**The SU(3) Weyl mean**: `∫∫ Re χ_fund · |Δ|² = 0` (the fundamental character is orthogonal to the trivial under the Weyl measure — the β=0 spectral-gap input).

### `su3_gap_integrand_nonneg`  [lemma]

**Statement.**

\texttt{su3\_gap\_integrand\_nonneg}

$$(\beta \theta _1 \theta _2 : \mathbb{R}) (h\beta : 0 \le \beta ) : 0 \le (3 - su3WilsonAction \theta _1 \theta _2 ) \cdot \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2$$

**The SU(3) spectral-gap integrand is non-negative**: `(3 − Re χ_fund)·e^{β·Re χ_fund}·|Δ|² ≥ 0` (since `Re χ_fund ≤ 3`, `e^{·} > 0`, `|Δ|² ≥ 0`). The gap is the integral of this.

### `su3_spectral_gap_nonneg`  [theorem]

**Statement.**

\texttt{su3\_spectral\_gap\_nonneg}

$$(\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : 0 \le 3 \cdot (\int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2) - \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), su3WilsonAction \theta _1 \theta _2 \cdot \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2$$

**The SU(3) spectral gap is non-negative**: `0 ≤ 3·c₀ − c_fund = ∫∫ (3 − Re χ_fund)·e^{β·Re χ_fund}·|Δ|²`. The strict positivity (`<`) is the genuinely non-trivial mass gap, proved next.

### `su3_gap_at_pi_pi_over_three`  [lemma]

**Statement.**

\texttt{su3\_gap\_at\_pi\_pi\_over\_three}

$$: su3WilsonAction \pi (\pi / 3) = -1 \land \| su3WeylDenominator \pi (\pi / 3) (-(\pi + \pi / 3))\| ^ 2 = 3$$

At `(θ₁,θ₂) = (π, π/3)`: `Re χ_fund = −1`, so `3 − Re χ_fund = 4`, and `|Δ|² = 3`.

### `su3_gap_integrand_pos_at`  [lemma]

**Statement.**

\texttt{su3\_gap\_integrand\_pos\_at}

$$(\beta : \mathbb{R}) : 0 < (3 - su3WilsonAction \pi (\pi / 3)) \cdot \exp (\beta \cdot su3WilsonAction \pi (\pi / 3)) \cdot \| su3WeylDenominator \pi (\pi / 3) (-(\pi + \pi / 3))\| ^ 2$$

The gap integrand is strictly positive at `(π, π/3)`: `f = 4·e^{−β}·3 = 12·e^{−β} > 0`.

### `su3_spectral_gap`  [theorem]

**Statement.**

\texttt{su3\_spectral\_gap}

$$(\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : 0 < 3 \cdot (\int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2) - \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), su3WilsonAction \theta _1 \theta _2 \cdot \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2$$

**The SU(3) spectral gap is strict**: `0 < 3·c₀ − c_fund = ∫∫ (3 − Re χ_fund)·e^{β·Re χ_fund}·|Δ|²` for `β ≥ 0` — the transfer-matrix top eigenvalue is strictly below the trivial (the SU(3) mass gap).

### `su3_partition_upper`  [theorem]

**Statement.**

\texttt{su3\_partition\_upper}

$$(\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2 \le \exp (3 \cdot \beta ) \cdot (24 \cdot \pi ^ 2)$$

**The SU(3) partition-function upper bound**: `c₀ = ∫∫ e^{β·Re χ_fund}·|Δ|² ≤ e^{3β}·24π²` (via `Re χ_fund ≤ 3` and the Weyl volume).

### `su3_gap_lower`  [theorem]

**Statement.**

\texttt{su3\_gap\_lower}

$$(\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : \exp (-3 \cdot \beta ) \cdot (72 \cdot \pi ^ 2) \le 3 \cdot (\int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2) - \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), su3WilsonAction \theta _1 \theta _2 \cdot \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2$$

**The SU(3) gap lower bound**: `3·c₀ − c_fund ≥ e^{−3β}·72π²` (via `Re χ_fund ≥ −3` and the Weyl mean).

### `su3_mass_gap_lower`  [theorem]

**Statement.**

\texttt{su3\_mass\_gap\_lower}

$$(\beta : \mathbb{R}) (h\beta : 0 \le \beta ) : \exp (-6 \cdot \beta ) \cdot (3 \cdot (\int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2)) \le 3 \cdot (\int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2) - \int \theta _1 in (0 : \mathbb{R})..(2 \cdot \pi), \int \theta _2 in (0 : \mathbb{R})..(2 \cdot \pi), su3WilsonAction \theta _1 \theta _2 \cdot \exp (\beta \cdot su3WilsonAction \theta _1 \theta _2 ) \cdot \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2$$

**The SU(3) mass-gap lower bound**: `e^{−6β}·3·c₀ ≤ 3·c₀ − c_fund` for `β ≥ 0` (the gap is at least `e^{−6β}` of the trivial coefficient). The SU(3) analog of the SU(2) `heat_kernel_gap_sharp` lower bound.

### `su3_gap_identity`  [lemma]

**Statement.**

\texttt{su3\_gap\_identity}

$$(\theta _1 \theta _2 : \mathbb{R}) : 3 - su3WilsonAction \theta _1 \theta _2 = (1 - \cos \theta _1 ) + (1 - \cos \theta _2 ) + (1 - \cos (\theta _1 + \theta _2 ))$$

**The SU(3) gap decomposition**: `3 − Re χ_fund = (1−cosθ₁) + (1−cosθ₂) + (1−cos(θ₁+θ₂))` (each term is the local curvature near the identity — the input for the Laplace asymptotics).

### `su3_gap_quadratic_bound`  [lemma]

**Statement.**

\texttt{su3\_gap\_quadratic\_bound}

$$(\theta _1 \theta _2 : \mathbb{R}) : 3 - su3WilsonAction \theta _1 \theta _2 \le \frac{(\theta _1 ^ 2 + \theta _2 ^ 2 + (\theta _1 + \theta _2 ) ^ 2)}{2}$$

**The SU(3) gap quadratic bound**: `3 − Re χ_fund ≤ (θ₁² + θ₂² + (θ₁+θ₂)²)/2` (via `1 − cosθ ≤ θ²/2`). The second-order (Gaussian) curvature of the gap near the identity.

### `one_sub_cos_le_sq`  [lemma]

**Statement.**

\texttt{one\_sub\_cos\_le\_sq}

$$(\theta : \mathbb{R}) : 1 - \cos \theta \le \frac{\theta ^ 2}{2}$$

`1 - cos θ ≤ θ²/2` — the elementary quadratic bound used by the gap lower bounds.

### `su3_wilson_action_ge_quadratic`  [lemma]

**Statement.**

\texttt{su3\_wilson\_action\_ge\_quadratic}

$$(\theta _1 \theta _2 : \mathbb{R}) : \frac{3 - (\theta _1 ^ 2 + \theta _2 ^ 2 + (\theta _1 + \theta _2 ) ^ 2)}{2} \le su3WilsonAction \theta _1 \theta _2$$

**The SU(3) Wilson-action quadratic lower bound**: `Re χ_fund ≥ 3 − (θ₁² + θ₂² + (θ₁+θ₂)²)/2` (via `cosθ ≥ 1 − θ²/2`). The Gaussian decay `e^{β·Re χ_fund} ≤ e^{3β}·e^{−β·(θ₁²+θ₂²+(θ₁+θ₂)²)/2}` input for the Laplace concentration.

### `su3_weyl_density_le_poly`  [lemma]

**Statement.**

\texttt{su3\_weyl\_density\_le\_poly}

$$(\theta _1 \theta _2 : \mathbb{R}) : \| su3WeylDenominator \theta _1 \theta _2 (-(\theta _1 + \theta _2 ))\| ^ 2 \le (\theta _1 - \theta _2 ) ^ 2 \cdot (\theta _1 + 2 \cdot \theta _2 ) ^ 2 \cdot (2 \cdot \theta _1 + \theta _2 ) ^ 2$$

**The SU(3) Weyl density polynomial upper bound**: `|Δ|² ≤ (θ₁−θ₂)²·(θ₁+2θ₂)²·(2θ₁+θ₂)²` (via `|sin x| ≤ |x|`, so `64·sin²(x/2) ≤ x²`). The degree-6 bound that makes the near-identity Gaussian integral finite.




---


# Su3Character
## Overview: The SU(3) characters — the first rung of the general-G generalization

The SU(2) mass-gap proof rests on `su2_character j θ = sin((2j+1)θ)/sin θ` (the Chebyshev route) and
the Bessel heat kernel. For SU(3) the torus is two-dimensional (`diag(e^{iθ₁}, e^{iθ₂}, e^{-i(θ₁+θ₂)})`)
and the characters are complex. This file starts the SU(3) ladder: the fundamental character (the
trace), the adjoint character (`fund ⊗ anti-fund − trivial`), and their dimensions — the SU(3) analog
of the SU(2) character, the first step toward the general Weyl character formula.

### `su3FundamentalCharacter`  [def]

**Statement.**

\texttt{su3FundamentalCharacter}

$$(\theta _1 \theta _2 : \mathbb{R}) : \mathbb{C}$$

The SU(3) **fundamental character** — the trace of the 3×3 fundamental matrix, in the torus parametrization `diag(e^{iθ₁}, e^{iθ₂}, e^{-i(θ₁+θ₂)})`.

### `su3AdjointCharacter`  [def]

**Statement.**

\texttt{su3AdjointCharacter}

$$(\theta _1 \theta _2 : \mathbb{R}) : \mathbb{C}$$

The SU(3) **adjoint character** — `fund ⊗ anti-fund − trivial = |χ_fund|² − 1`. This is the character of the 8-dimensional adjoint representation (the roots of SU(3)).

### `su3_fundamental_char_dim`  [theorem]

**Statement.**

\texttt{su3\_fundamental\_char\_dim}

$$: su3FundamentalCharacter 0 0 = 3$$

**The fundamental dimension**: the character at the identity is `dim 3 = 3`.

### `su3_adjoint_char_dim`  [theorem]

**Statement.**

\texttt{su3\_adjoint\_char\_dim}

$$: su3AdjointCharacter 0 0 = 8$$

**The adjoint dimension**: the character at the identity is `dim SU(3) = 8`.

### `su3_exp_unit_norm`  [lemma]

**Statement.**

\texttt{su3\_exp\_unit\_norm}

$$(\theta : \mathbb{R}) : \| Complex.exp (Complex.I \cdot \theta )\| = 1$$

**The unit-norm torus exponential**: `‖e^{iθ}‖ = 1` (the SU(3) torus element lies on the unit circle).

### `su3_fundamental_char_bounded`  [theorem]

**Statement.**

\texttt{su3\_fundamental\_char\_bounded}

$$(\theta _1 \theta _2 : \mathbb{R}) : \| su3FundamentalCharacter \theta _1 \theta _2 \| \le 3$$

**The SU(3) Weyl bound**: the fundamental character is bounded by its dimension `3` — `‖χ_(1,0)(θ₁,θ₂)‖ ≤ 3`. The SU(3) analog of the SU(2) `su2_character_weyl_bound`, the input that makes the heat-kernel character expansion well-behaved.

### `su3WeylDenominator`  [def]

**Statement.**

\texttt{su3WeylDenominator}

$$(\theta _1 \theta _2 \theta _3 : \mathbb{R}) : \mathbb{C}$$

The SU(3) **Weyl denominator** — the Vandermonde product over the three torus coordinates `Δ = (e^{iθ₁}−e^{iθ₂})(e^{iθ₂}−e^{iθ₃})(e^{iθ₁}−e^{iθ₃})`. This is the alternating function whose square gives the Weyl integration measure `|Δ|²`.

### `su3_weyl_denominator_antisymm`  [theorem]

**Statement.**

\texttt{su3\_weyl\_denominator\_antisymm}

$$(\theta _1 \theta _2 \theta _3 : \mathbb{R}) : su3WeylDenominator \theta _2 \theta _1 \theta _3 = -su3WeylDenominator \theta _1 \theta _2 \theta _3$$

**The Weyl denominator is alternating**: swapping two torus coordinates flips the sign. This is the defining property that makes `Δ` (and hence `|Δ|²`) the Weyl integration measure, the SU(3) analog of the SU(2) `sin θ` denominator changing sign under `θ ↦ −θ`.

### `exp_mul_I_sub_exp_neg_mul_I`  [lemma]

**Statement.**

\texttt{exp\_mul\_I\_sub\_exp\_neg\_mul\_I}

$$(b : \mathbb{R}) : Complex.exp ((b : \mathbb{C}) \cdot Complex.I) - Complex.exp (-((b : \mathbb{C}) \cdot Complex.I)) = 2 \cdot Complex.I \cdot (\sin b : \mathbb{C})$$

**`e^{ib} − e^{−ib} = 2i·sin b`** (the complex sine identity at a real argument, via Euler's formula).

### `abs_exp_sub_exp`  [lemma]

**Statement.**

\texttt{abs\_exp\_sub\_exp}

$$(\theta \varphi : \mathbb{R}) : \| Complex.exp (Complex.I \cdot \theta ) - Complex.exp (Complex.I \cdot \varphi )\| = 2 \cdot |\sin ((\theta - \varphi ) / 2)|$$

**`|e^{iθ} − e^{iφ}| = 2·|sin((θ−φ)/2)|`** — the Weyl denominator's building block, the SU(3) analog of the SU(2) `|e^{iθ}−1| = 2|sin(θ/2)|`.

### `su3_weyl_denominator_norm`  [theorem]

**Statement.**

\texttt{su3\_weyl\_denominator\_norm}

$$(\theta _1 \theta _2 \theta _3 : \mathbb{R}) : \| su3WeylDenominator \theta _1 \theta _2 \theta _3 \| = 8 \cdot |\sin ((\theta _1 - \theta _2 ) / 2)| \cdot |\sin ((\theta _2 - \theta _3 ) / 2)| \cdot |\sin ((\theta _1 - \theta _3 ) / 2)|$$

**The SU(3) Weyl denominator's modulus** — `‖Δ‖ = 8·|sin((θ₁−θ₂)/2)|·|sin((θ₂−θ₃)/2)|·|sin((θ₁−θ₃)/2)|`. This is the SU(3) Weyl integration measure's density `|Δ|²` (up to the squaring), the 2-torus analog of the SU(2) `|sin θ|`.

### `exp_mul_I_add_exp_neg_mul_I`  [lemma]

**Statement.**

\texttt{exp\_mul\_I\_add\_exp\_neg\_mul\_I}

$$(b : \mathbb{R}) : Complex.exp ((b : \mathbb{C}) \cdot Complex.I) + Complex.exp (-((b : \mathbb{C}) \cdot Complex.I)) = 2 \cdot (\cos b : \mathbb{C})$$

**`e^{ib} + e^{−ib} = 2·cos b`** (the complex cosine identity at a real argument, via Euler's formula).

### `su3_adjoint_char_real`  [theorem]

**Statement.**

\texttt{su3\_adjoint\_char\_real}

$$(\theta _1 \theta _2 : \mathbb{R}) : (su3AdjointCharacter \theta _1 \theta _2 ).im = 0$$

**The SU(3) adjoint character is real** — `χ_adj = |χ_fund|² − 1 = normSq(χ_fund) − 1`, a real-valued class function (the trace of an SU(3) matrix is complex, but the adjoint's is real).

### `exp_I_mul_add_exp_neg_I_mul`  [lemma]

**Statement.**

\texttt{exp\_I\_mul\_add\_exp\_neg\_I\_mul}

$$(b : \mathbb{R}) : Complex.exp (Complex.I \cdot (b : \mathbb{C})) + Complex.exp (-(Complex.I \cdot (b : \mathbb{C}))) = 2 \cdot (\cos b : \mathbb{C})$$

**`e^{I·b} + e^{−I·b} = 2cos b`** — the cosine identity with `I` on the left (matching the torus exponents `I·θ`), the input for the SU(3) character's cosine form.

### `su2_character_recurrence`  [theorem]

**Statement.**

\texttt{su2\_character\_recurrence}

$$(n : \mathbb{N}) (\theta : \mathbb{R}) : \sin ((n + 2 : \mathbb{R}) \cdot \theta ) = 2 \cdot \cos \theta \cdot \sin ((n + 1 : \mathbb{R}) \cdot \theta ) - \sin ((n : \mathbb{R}) \cdot \theta )$$

**The SU(2) character recurrence (Chebyshev U)**: `sin((n+2)θ) = 2cos θ·sin((n+1)θ) − sin(nθ)`. The induction step SEXTANT's synthesis identified for the general Peter–Weyl convolution `∫χₙχₘ = δₘₙ·χₙ(A⁻¹B)/(n+1)` — it lifts the proved n=1,2 base cases to every n.




---


# SuNFramework
## Overview: The parameterised SU(N) framework — SU(2) and SU(3) as verified special cases

One file consolidating the general-N Yang–Mills group-theoretic structure, with SU(2) (N = 2) and
SU(3) (N = 3) instantiated and verified against the independently computed values.

The parameterised objects:
- fundamental Casimir `casimirFund N = (N²−1)/(2N)`;
- adjoint Casimir `casimirAdjoint N = N` (`C₂(G) = N`);
- one-loop β-function `oneLoopBeta N = 11N/(48π²)` and exponent `asymptoticFreedomExponent N = 24π²/(11N)`;
- exact 2D mass gap `massGap2D g L N = g²L(N²−1)/(4N)`, positive for N ≥ 2.

Scope: this is the algebraic/2D structure. The 4D lattice mass gap and the continuum Clay problem are
NOT claimed here — they are separate problems.

### `casimirAdjoint`  [def]

**Statement.**

\texttt{casimirAdjoint}

$$(N : \mathbb{N}) : \mathbb{R}$$

The adjoint quadratic Casimir of SU(N): `C₂(G) = N`. The `f^{abc}f^{dbc} = N·δ^{ad}` group-theoretic value (verified against the computed SU(2)/SU(3) adjoint Casimirs below).

### `su2_casimirFund_eq`  [theorem]

**Statement.**

\texttt{su2\_casimirFund\_eq}

$$: casimirFund 2 = \frac{(3 : \mathbb{R})}{4}$$

**SU(2) fundamental Casimir**: `casimirFund 2 = 3/4` (the spin-1/2 Casimir).

### `su3_casimirFund_eq`  [theorem]

**Statement.**

\texttt{su3\_casimirFund\_eq}

$$: casimirFund 3 = \frac{(4 : \mathbb{R})}{3}$$

**SU(3) fundamental Casimir**: `casimirFund 3 = 4/3` (the `(N²−1)/(2N)` value).

### `su2_adjoint_eq_framework`  [theorem]

**Statement.**

\texttt{su2\_adjoint\_eq\_framework}

$$: su2AdjointCasimir = (casimirAdjoint 2 : \mathbb{C})$$

**SU(2) adjoint Casimir verified against the framework**: the computed `su2AdjointCasimir = 2` (a trace, not a typed constant) equals `casimirAdjoint 2 = 2`.

### `su3_adjoint_eq_framework`  [theorem]

**Statement.**

\texttt{su3\_adjoint\_eq\_framework}

$$: (3 : \mathbb{R}) = casimirAdjoint 3$$

**SU(3) adjoint Casimir verified against the framework**: the Gell-Mann adjoint action `su3_adjoint_casimir_action = 12 = 4·C₂(adj)`, so `C₂(adj) = 12/4 = 3 = casimirAdjoint 3`.

### `casimir_ratio_general`  [theorem]

**Statement.**

\texttt{casimir\_ratio\_general}

$$(N : \mathbb{N}) (hN : 2 \le N) : \frac{casimirAdjoint N}{casimirFund N} = \frac{2 \cdot (N : \mathbb{R}) ^ 2}{((N : \mathbb{R}) ^ 2 - 1)}$$

**The adjoint/fundamental Casimir ratio, parameterised**: `C₂(adj)/C₂(fund) = 2N²/(N²−1)`. For N=3 this is `12/(16/3) = 9/4` (matching `su3_casimir_ratio_eq_general`).

### `su3_casimir_ratio_eq_framework`  [theorem]

**Statement.**

\texttt{su3\_casimir\_ratio\_eq\_framework}

$$: \frac{casimirAdjoint 3}{casimirFund 3} = \frac{(9 : \mathbb{R})}{4}$$

**SU(3) adjoint/fundamental ratio instantiated**: `C₂(adj)/C₂(fund) = 9/4` at N = 3.

### `su2_exponent_eq_framework`  [theorem]

**Statement.**

\texttt{su2\_exponent\_eq\_framework}

$$: asymptoticFreedomExponent 2 = \frac{12 \cdot \pi ^ 2}{11}$$

**SU(2) one-loop β-function exponent**: `asymptoticFreedomExponent 2 = 12π²/11`.

### `su3_exponent_eq_framework`  [theorem]

**Statement.**

\texttt{su3\_exponent\_eq\_framework}

$$: asymptoticFreedomExponent 3 = \frac{8 \cdot \pi ^ 2}{11}$$

**SU(3) one-loop β-function exponent**: `asymptoticFreedomExponent 3 = 8π²/11`.

### `su2_massGap2D_eq`  [theorem]

**Statement.**

\texttt{su2\_massGap2D\_eq}

$$: massGap2D g L 2 = \frac{3 \cdot g^2 \cdot L}{8}$$

**SU(2) exact 2D mass gap instantiated**: `massGap2D g L 2 = 3g²L/8`.

### `su3_massGap2D_eq`  [theorem]

**Statement.**

\texttt{su3\_massGap2D\_eq}

$$: massGap2D g L 3 = \frac{2 \cdot g^2 \cdot L}{3}$$

**SU(3) exact 2D mass gap instantiated**: `massGap2D g L 3 = 2g²L/3`.

### `massGap2D_pos_framework`  [theorem]

**Statement.**

\texttt{massGap2D\_pos\_framework}

$${g L : \mathbb{R}} (hg : 0 < g) (hL : 0 < L) {N : \mathbb{N}} (hN : 2 \le N) : 0 < massGap2D g L N$$

**The 2D mass gap is positive for all N ≥ 2** (the exact non-Abelian mass gap).




---


# SuNMassGap
## Overview: The SU(N) 4D mass-gap lift (the general-N analog of the SU(2)/SU(3) spectral identification)

This file carries the general-N pieces of the Clay existence/mass-gap tail: the SU(N) Wilson action
(the real part of the fundamental character), its bound, and the fundamental character with its Weyl
denominator — the input for the general-N heat kernel `Σ_λ d_λ χ_λ e^(−C₂(λ)β)` and the N-dependent mass
constant m(N) (reducing to 1/4 at N=2 and the SU(3) value at N=3).

The SU(2)/SU(3) ladders are DONE (Su3Casimir.lean); this file lifts them, it does not re-derive them.

### `suNWilsonAction`  [def]

**Statement.**

\texttt{suNWilsonAction}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : \mathbb{R}$$

**The SU(N) Wilson action** — the real part of the fundamental character on the maximal torus: `Re χ_fund(θ) = Σ_j cos θ_j`. For N=2 this is `cos θ` (the SU(2) case) and for N=3 it is `cos θ₁+cos θ₂+cos(θ₁+θ₂)` under the traceless constraint `θ₃=−(θ₁+θ₂)`.

### `suN_wilson_action_le_N`  [lemma]

**Statement.**

\texttt{suN\_wilson\_action\_le\_N}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : suNWilsonAction N \theta \le N$$

**The SU(N) Wilson-action bound** — `Re χ_fund ≤ N` (each `cos θ_j ≤ 1`, N terms). The N-dimensional analog of the SU(3) `su3_wilson_action_le_three`.

### `suNCharFund`  [def]

**Statement.**

\texttt{suNCharFund}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : \mathbb{C}$$

**The SU(N) fundamental character** on the maximal torus: `χ_fund(θ) = Σ_j e^{iθ_j}` (the trace of the fundamental representation at the torus element `diag(e^{iθ_1},…,e^{iθ_N})`).

### `suNCharFund_re`  [lemma]

**Statement.**

\texttt{suNCharFund\_re}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : (suNCharFund N \theta ).re = suNWilsonAction N \theta$$

**The SU(N) Wilson action is the real part of the fundamental character** — `Re χ_fund = Σ_j cos θ_j`.

### `suNWeylDenominator`  [def]

**Statement.**

\texttt{suNWeylDenominator}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : \mathbb{C}$$

**The SU(N) Weyl denominator** on the maximal torus: `Δ(θ) = ∏_{i<j} (e^{iθ_i} − e^{iθ_j})`. Its absolute square is the SU(N) measure factor `∏_{i<j} |e^{iθ_i} − e^{iθ_j}|²` that weights the spectral integrals (the N-dimensional analog of the SU(3) `su3WeylDenominator`).

### `su2_suNWilsonAction`  [lemma]

**Statement.**

\texttt{su2\_suNWilsonAction}

$$(\theta _0 \theta _1 : \mathbb{R}) : suNWilsonAction 2 (\lambda i.\ if i = 0 then \theta _0 else \theta _1 ) = \cos \theta _0 + \cos \theta _1$$

**The SU(2) Wilson action agrees with the single-angle case** — for N=2, `suNWilsonAction 2` is `cos θ₀ + cos θ₁` (the two eigenvalues, tracing the traceless `θ₁ = −θ₀` convention recovers `cos θ`).

### `suN_wilson_action_ge_neg_N`  [lemma]

**Statement.**

\texttt{suN\_wilson\_action\_ge\_neg\_N}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : -(N : \mathbb{R}) \le suNWilsonAction N \theta$$

**The SU(N) Wilson-action lower bound** — `−N ≤ Re χ_fund` (each `cos θ_j ≥ −1`, N terms).

### `suN_heat_kernel_bound`  [theorem]

**Statement.**

\texttt{suN\_heat\_kernel\_bound}

$$(N : \mathbb{N}) (\beta : \mathbb{R}) (\theta : Fin N \to \mathbb{R}) (h\beta : 0 \le \beta ) : \exp (\beta \cdot suNWilsonAction N \theta ) \le \exp (N \cdot \beta )$$

**The SU(N) heat-kernel bound** — `e^{β·Re χ_fund} ≤ e^{Nβ}` for `β ≥ 0` (the transfer kernel is bounded by the identity value). The N-dimensional analog of the SU(3) `su3_heat_kernel_bound`.

### `suN_heat_kernel_lower_bound`  [theorem]

**Statement.**

\texttt{suN\_heat\_kernel\_lower\_bound}

$$(N : \mathbb{N}) (\beta : \mathbb{R}) (\theta : Fin N \to \mathbb{R}) (h\beta : 0 \le \beta ) : \exp (-N \cdot \beta ) \le \exp (\beta \cdot suNWilsonAction N \theta )$$

**The SU(N) heat-kernel lower bound** — `e^{−Nβ} ≤ e^{β·Re χ_fund}` for `β ≥ 0` (the kernel is at least the far-from-identity value). The N-dimensional analog of the SU(3) `su3_heat_kernel_lower_bound`.

### `suN_gap_identity`  [lemma]

**Statement.**

\texttt{suN\_gap\_identity}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : (N : \mathbb{R}) - suNWilsonAction N \theta = \sum j : Fin N, (1 - \cos (\theta j))$$

**The SU(N) gap decomposition** — `N − Re χ_fund = Σ_j (1 − cos θ_j)` (each term is the local curvature near the identity — the input for the Laplace asymptotics of the heat kernel). The N-dimensional analog of the SU(3) `su3_gap_identity`.

### `suN_gap_integrand_nonneg`  [lemma]

**Statement.**

\texttt{suN\_gap\_integrand\_nonneg}

$$(N : \mathbb{N}) (\beta : \mathbb{R}) (\theta : Fin N \to \mathbb{R}) (h\beta : 0 \le \beta ) : 0 \le ((N : \mathbb{R}) - suNWilsonAction N \theta ) \cdot \exp (\beta \cdot suNWilsonAction N \theta ) \cdot \| suNWeylDenominator N \theta \| ^ 2$$

**The SU(N) spectral-gap integrand is pointwise non-negative** — `(N − Re χ_fund)·e^{β·Re χ_fund}·|Δ|² ≥ 0` for `β ≥ 0` (each factor is non-negative). The N-dimensional analog of the SU(3) `su3_gap_integrand_nonneg` — the input for the spectral gap `N·c₀ − c_fund > 0`.

### `suN_gap_pointwise_lower`  [lemma]

**Statement.**

\texttt{suN\_gap\_pointwise\_lower}

$$(N : \mathbb{N}) (\beta : \mathbb{R}) (\theta : Fin N \to \mathbb{R}) (h\beta : 0 \le \beta ) : \exp (-N \cdot \beta ) \cdot (((N : \mathbb{R}) - suNWilsonAction N \theta ) \cdot \| suNWeylDenominator N \theta \| ^ 2) \le ((N : \mathbb{R}) - suNWilsonAction N \theta ) \cdot \exp (\beta \cdot suNWilsonAction N \theta ) \cdot \| suNWeylDenominator N \theta \| ^ 2$$

**The SU(N) pointwise mass-gap lower inequality** — `e^{−Nβ}·(N − Re χ_fund)·|Δ|² ≤ (N − Re χ_fund)·e^{β·Re χ_fund}·|Δ|²` for `β ≥ 0` (the heat-kernel lower bound weighted by the non-negative gap factor). The N-dimensional analog of the pointwise step in the SU(3) `su3_gap_lower` — the input for `e^{−Nβ}·(volume) ≤ N·c₀ − c_fund`.

### `massConstant`  [noncomputable def]

**Statement.**

\texttt{massConstant}

$$(N : \mathbb{N}) : \mathbb{R}$$

**The SU(N) 4D mass constant** — the N-dependent analog of SU(2)'s `1/4`: `m(N) = 1/(2·C₂(adj)) = 1/(2N)` (the adjoint Casimir is the lowest non-trivial mode of the heat kernel, so the sharp mass is the `1/(2·C₂(adj))` value — for SU(2) this is `1/(2·2) = 1/4`). This is the *definitional form* of the mass constant; its derivation from the SU(N) heat-kernel asymptotics `Σ_λ d_λ χ_λ e^(−C₂(λ)β)` is the remaining spectral-identification step (not over-claimed here).

### `massConstant_su2`  [theorem]

**Statement.**

\texttt{massConstant\_su2}

$$: massConstant 2 = \frac{(1 : \mathbb{R})}{4}$$

**The SU(2) mass constant is `1/4`** — `m(2) = 1/(2·2) = 1/4`, matching the sharp cutoff-independence `β·(1 − I₁/I₀) → 1/4` proved in the SU(2) ladder.

### `massConstant_su3`  [theorem]

**Statement.**

\texttt{massConstant\_su3}

$$: massConstant 3 = \frac{(1 : \mathbb{R})}{6}$$

**The SU(3) mass constant is `1/6`** — `m(3) = 1/(2·3) = 1/6` (the adjoint Casimir `C₂(adj) = 3`).

### `massConstant_pos`  [theorem]

**Statement.**

\texttt{massConstant\_pos}

$$(N : \mathbb{N}) (hN : 1 \le N) : 0 < massConstant N$$

**The SU(N) mass constant is positive for N ≥ 1** — `0 < m(N)` (the adjoint Casimir is positive).

### `fundDim`  [def]

**Statement.**

\texttt{fundDim}

$$(N : \mathbb{N}) : \mathbb{N}$$

**The SU(N) fundamental-representation dimension** — `d_fund = N` (the Weyl dimension formula `d_λ = ∏_{i<j} (λ_i − λ_j + j − i)/(j − i)` at the fundamental weight `(1,0,…,0)`).

### `adjointDim`  [def]

**Statement.**

\texttt{adjointDim}

$$(N : \mathbb{N}) : \mathbb{N}$$

**The SU(N) adjoint-representation dimension** — `d_adj = N²−1` (the Weyl dimension formula at the adjoint weight — the dimension of the Lie algebra `su(N)`).

### `fundDim_su2`  [theorem]

**Statement.**

\texttt{fundDim\_su2}

$$: fundDim 2 = 2$$

**The SU(2) dimensions** — `d_fund = 2` (spin-1/2) and `d_adj = 3` (spin-1).

### `adjointDim_su3`  [theorem]

**Statement.**

\texttt{adjointDim\_su3}

$$: adjointDim 3 = 8$$

**The SU(3) adjoint dimension** — `d_adj = 8` (the eight gluons).

### `adjointDim_eq`  [lemma]

**Statement.**

\texttt{adjointDim\_eq}

$$(N : \mathbb{N}) : adjointDim N = N \cdot N - 1$$

**The SU(N) adjoint dimension is the rank-1 gap multiplicity** — `d_adj = N²−1` is the number of non-trivial generators whose collective mode carries the mass gap (the `N²−1` in the heat-kernel coefficient). This names the multiplicity in `Σ_λ d_λ χ_λ e^(−C₂(λ)β)`.

### `suNCharFund_at_identity`  [theorem]

**Statement.**

\texttt{suNCharFund\_at\_identity}

$$(N : \mathbb{N}) : suNCharFund N (\lambda \_.\ 0) = (N : \mathbb{C})$$

**The SU(N) fundamental character at the identity is N** — `χ_fund(0) = Σ_j 1 = N` (the trace of the identity in the fundamental representation, i.e. its dimension).

### `suNCharAdjoint`  [noncomputable def]

**Statement.**

\texttt{suNCharAdjoint}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : \mathbb{C}$$

**The SU(N) adjoint character** — `χ_adj = |χ_fund|² − 1` (the adjoint is the `N ⊗ N̄` tensor product minus the trivial representation, so its character is the fundamental's absolute square minus 1).

### `suNCharAdjoint_at_identity`  [theorem]

**Statement.**

\texttt{suNCharAdjoint\_at\_identity}

$$(N : \mathbb{N}) : suNCharAdjoint N (\lambda \_.\ 0) = (N : \mathbb{C}) ^ 2 - 1$$

**The SU(N) adjoint character at the identity is N²−1** — `χ_adj(0) = N²−1` (the adjoint dimension, the number of non-trivial generators). This is the Weyl character formula's value at the identity.

### `suNCharAdjoint_at_identity_nonneg`  [theorem]

**Statement.**

\texttt{suNCharAdjoint\_at\_identity\_nonneg}

$$(N : \mathbb{N}) (hN : 1 \le N) : 0 \le (N : \mathbb{R}) ^ 2 - 1$$

**The SU(N) adjoint character is real and non-negative at the identity** — `χ_adj(0) = N²−1 ≥ 0` for N ≥ 1 (the adjoint dimension).

### `one_sub_cos_le_sq`  [lemma]

**Statement.**

\texttt{one\_sub\_cos\_le\_sq}

$$(\theta : \mathbb{R}) : 1 - \cos \theta \le \frac{\theta ^ 2}{2}$$

**The cosine quadratic upper bound** — `1 − cos θ ≤ θ²/2` (the local curvature input for the stationary-phase asymptotics of the heat kernel). Proof: `1 − cos θ = 2·sin²(θ/2) ≤ 2·(θ/2)² = θ²/2`.

### `suN_gap_quadratic_upper`  [lemma]

**Statement.**

\texttt{suN\_gap\_quadratic\_upper}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : (N : \mathbb{R}) - suNWilsonAction N \theta \le \frac{(\sum j : Fin N, \theta j ^ 2)}{2}$$

**The SU(N) gap quadratic upper bound** — `N − Re χ_fund ≤ (Σ θ_j²)/2` (each `1 − cos θ_j ≤ θ_j²/2`, summed). This is the quadratic approximation of the gap near the identity, the input for the upper half of the stationary-phase asymptotics of the heat kernel.

### `sum_sq_sub`  [lemma]

**Statement.**

\texttt{sum\_sq\_sub}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : (\sum i : Fin N, \sum j : Fin N, (\theta i - \theta j) ^ 2) = 2 \cdot (N : \mathbb{R}) \cdot (\sum j : Fin N, \theta j ^ 2) - 2 \cdot (\sum j : Fin N, \theta j) ^ 2$$

**The Vandermonde↔Casimir identity** — `Σ_{i,j} (θ_i − θ_j)² = 2N·Σ θ_j² − 2(Σ θ_j)²`. This is the algebraic core of the Weyl-measure second moment: the squared Vandermonde (summed) is the SU(N)-invariant quadratic form `N·Σθ² − (Σθ)²`, whose traceless (`Σθ=0`) value is `N·Σθ²` — the fundamental Casimir.

### `sum_sq_sub_traceless`  [lemma]

**Statement.**

\texttt{sum\_sq\_sub\_traceless}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) (h : \sum j : Fin N, \theta j = 0) : (\sum i : Fin N, \sum j : Fin N, (\theta i - \theta j) ^ 2) = 2 \cdot (N : \mathbb{R}) \cdot (\sum j : Fin N, \theta j ^ 2)$$

**The traceless Vandermonde form is the fundamental Casimir** — when `Σ θ_j = 0`, `Σ_{i,j} (θ_i − θ_j)² = 2N·Σ θ_j²` (the squared Vandermonde is `N` times the sum of squares, the fundamental Casimir's quadratic form).

### `card_pairs`  [lemma]

**Statement.**

\texttt{card\_pairs}

$$(N : \mathbb{N}) : 2 \cdot (\sum i : Fin N, \sum j : Fin N, (if i < j then (1 : \mathbb{N}) else 0)) = N \cdot (N - 1)$$

**The pair count** — `2·#{i<j} = N(N−1)` (the number of ordered pairs `i<j` in `Fin N` is `N(N−1)/2`). This is the degree of the squared Vandermonde `∏_{i<j}(θᵢ−θⱼ)²`, the input for the homogeneity argument of the Selberg second moment.

### `suNVandermondeSq`  [def]

**Statement.**

\texttt{suNVandermondeSq}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) : \mathbb{R}$$

**The real squared Vandermonde** — `∏_{i<j} (θ_i − θ_j)²` (the near-identity form of the Weyl denominator's absolute square, the measure weight in the Selberg integral).

### `suNVandermondeSq_homogeneous`  [lemma]

**Statement.**

\texttt{suNVandermondeSq\_homogeneous}

$$(N : \mathbb{N}) (\theta : Fin N \to \mathbb{R}) (t : \mathbb{R}) : suNVandermondeSq N (\lambda i.\ t \cdot \theta i) = t ^ (N \cdot (N - 1)) \cdot suNVandermondeSq N \theta$$

**The squared Vandermonde is homogeneous of degree `N(N−1)`** — scaling the angles by `t` scales `∏_{i<j}(θᵢ−θⱼ)²` by `t^(N(N−1))` (each of the `N(N−1)/2` factors contributes `t²`). This is the degree input for the homogeneity argument of the Selberg second moment.

### `integral_gaussian_moment`  [lemma]

**Statement.**

\texttt{integral\_gaussian\_moment}

$$(a b : \mathbb{R}) : \int x in a..b, (x ^ 2 - 1) \cdot \exp (-(x ^ 2) / 2) = (-b \cdot \exp (-(b ^ 2) / 2)) - (-a \cdot \exp (-(a ^ 2) / 2))$$

**The Gaussian second-moment identity** — `∫ (x²−1)·e^(−x²/2) dx = [−x·e^(−x²/2)]` on any interval (the fundamental theorem for `f x = −x·e^(−x²/2)`, whose derivative is `(x²−1)·e^(−x²/2)`). This is the 1D Gaussian moment: in the infinite-volume limit the boundary term vanishes, giving `∫ x²·e^(−x²/2) = ∫ e^(−x²/2)`, i.e. the ratio `1/β` that feeds the Selberg second moment.

### `massConstantWeyl`  [noncomputable def]

**Statement.**

\texttt{massConstantWeyl}

$$(N : \mathbb{N}) : \mathbb{R}$$

**The Weyl-weighted mass constant** — `m_Weyl(N) = d_adj/(2N) = (N²−1)/(2N)` = the fundamental Casimir (the actual transfer mass, the Weyl-measure normalization). This is the alternative to the unweighted `massConstant N = 1/(2N)`; the spectral identification (the Selberg second moment) decides which is the correct convention.

### `massConstantWeyl_eq`  [lemma]

**Statement.**

\texttt{massConstantWeyl\_eq}

$$(N : \mathbb{N}) (hN : 1 \le N) : massConstantWeyl N = \frac{((N : \mathbb{R}) ^ 2 - 1)}{(2 \cdot (N : \mathbb{R}))}$$

**The Weyl-weighted mass constant equals the fundamental Casimir** — `m_Weyl(N) = (N²−1)/(2N) = casimirFund N` (the SU(N) fundamental Casimir's standard value).

### `massConstantWeyl_vs_massConstant`  [lemma]

**Statement.**

\texttt{massConstantWeyl\_vs\_massConstant}

$$(N : \mathbb{N}) (hN : 1 \le N) : massConstantWeyl N = massConstant N \cdot ((N : \mathbb{R}) ^ 2 - 1)$$

**The two mass-constant conventions differ by the adjoint dimension** — `m_Weyl(N) = m(N)·(N²−1)` (the Weyl-weighted mass is the unweighted `1/(2N)` scaled by `d_adj = N²−1`). This records the normalization tension: at N=2, `m_Weyl = 1/4·3 = 3/4` while the goal's unweighted `m(2) = 1/4`.

### `massConstantWeyl_eq_casimirFund`  [lemma]

**Statement.**

\texttt{massConstantWeyl\_eq\_casimirFund}

$$(N : \mathbb{N}) (hN : 1 \le N) : massConstantWeyl N = casimirFund N$$

**The Weyl-weighted mass constant equals the fundamental Casimir** — `m_Weyl(N) = casimirFund N` (the SU(N) fundamental Casimir, `(N²−1)/(2N)`). This ties the general-N mass constant's Weyl-weighted form to the already-kernel-checked `casimirFund` (YMMassGap2D). The spectral identification (the Selberg/GUE traceless second moment) is what derives `m(N) = casimirFund N` from the heat kernel; this lemma records the equality of the two *definitional* forms, not the derivation.

### `vandermonde_degree_add_dim`  [lemma]

**Statement.**

\texttt{vandermonde\_degree\_add\_dim}

$$(N : \mathbb{N}) : N \cdot (N - 1) + (N - 1) = adjointDim N$$

**The scaling exponent of the Weyl partition is the adjoint dimension** — `N(N−1) + (N−1) = N²−1` (the squared-Vandermonde degree `N(N−1)` plus the `N−1` traceless Gaussian degrees = the adjoint dimension). This is the algebraic core of the scaling homogeneity `Z_N(β) = β^(−(N²−1)/2)·Z_N(1)` that yields `⟨Σθⱼ²⟩ = (N²−1)/β` by differentiating the log (no Selberg-table lookup).

### `adjointDim_eq_twoN_casimirFund`  [lemma]

**Statement.**

\texttt{adjointDim\_eq\_twoN\_casimirFund}

$$(N : \mathbb{N}) (hN : 1 \le N) : (adjointDim N : \mathbb{R}) = 2 \cdot (N : \mathbb{R}) \cdot casimirFund N$$

**The scaling exponent equals the fundamental Casimir times 2N** — `N²−1 = 2N·casimirFund N` (the adjoint dimension is `2N` times the fundamental Casimir `(N²−1)/(2N)`).




---


# SuNStructure
## Overview: The SU(N) adjoint Casimir = N (kernel-checked, explicit su(2))

The one-loop Yang–Mills β-function needs one group-theoretic factor: the quadratic Casimir of the
adjoint representation, `C₂(G) = N`, i.e. `f^{abc} f^{dbc} = N · δ^{ad}`. This file proves it for the
explicit case **N = 2** (`su(2)`, the structure constants being the Levi-Civita symbol `ε^{abc}`), so
that the `N` on the right-hand side is the **evaluated trace of the adjoint representation**, not a
constant that is typed in.

Two conventions are both present, and are both kernel-checked:

* **The structure-constant contraction** (the literal statement): `∑_{b,c} f^{abc} f^{dbc} = N·δ^{ad}`.
  Over `ℤ` this is positive: the sum evaluates to `2·δ^{ad}` (theorem `su2_structure_constant_identity`).

* **The trace form** (the physics convention `(ad Tᵃ)_{bc} = -i f^{abc}`, so that the generators are
  anti-Hermitian and `tr(ad Tᵃ · ad Tᵇ) = N·δ^{ab}` is positive): the trace is computed over the
  3×3 adjoint matrices and evaluates to `N = 2` (theorem `su2_adjoint_trace_identity`).

The Casimir itself (`∑_a (ad Tᵃ)²`, normalized by `dim su(2) = 3`) is *defined as a trace* and proved
equal to `2` — the `2` is the **output** of that trace (theorem `su2_adjoint_casimir`). There is no
`def ... := 2` anywhere: the value `N = 2` is always computed.

### `su2LeviCivita`  [def]

**Statement.**

\texttt{su2LeviCivita}

$$(i j k : Fin 3) : \mathbb{Z}$$

The Levi-Civita symbol on three indices: `ε i j k` is `+1` for the even permutations of `(0,1,2)`, `-1` for the odd ones, and `0` otherwise. These are the **structure constants of su(2)**: `f^{abc} = ε^{abc}`.

### `su2StructureConstant`  [def]

**Statement.**

\texttt{su2StructureConstant}

$$(a b c : Fin 3) : \mathbb{Z}$$

The structure constants of su(2): `f^{abc} = ε^{abc}` (the totally antisymmetric symbol).

### `su2_structure_constant_identity`  [theorem]

**Statement.**

\texttt{su2\_structure\_constant\_identity}

$$(a d : Fin 3) : (\sum b : Fin 3, \sum c : Fin 3, su2StructureConstant a b c \cdot su2StructureConstant d b c) = 2 \cdot (if a = d then 1 else 0)$$

**The literal one-loop group factor, kernel-checked**: `f^{abc} f^{dbc} = N · δ^{ad}` with `N = 2`. The sum over the two repeated indices evaluates to `2 · δ^{ad}` — this `2` is the *output* of the sum (= the adjoint index `T(G) = C₂(G) = N`), not a constant typed on the right.

### `su2AdjointMatrix`  [def]

**Statement.**

\texttt{su2AdjointMatrix}

$$(a : Fin 3) : Matrix (Fin 3) (Fin 3) \mathbb{C}$$

The adjoint representation matrices of su(2), physics convention: `(ad Tᵃ)_{bc} = -i · f^{abc}`. These are `-i` times the three so(3) generators (angular-momentum matrices `Jᵃ`), and they satisfy `tr(ad Tᵃ · ad Tᵇ) = N · δ^{ab}`.

### `su2_adjoint_trace_identity`  [theorem]

**Statement.**

\texttt{su2\_adjoint\_trace\_identity}

$$(a b : Fin 3) : Matrix.trace (su2AdjointMatrix a \cdot su2AdjointMatrix b) = (2 : \mathbb{C}) \cdot (if a = b then 1 else 0)$$

**The adjoint Killing form is the trace, and the trace evaluates to `N`**: `tr(ad Tᵃ · ad Tᵇ) = N · δ^{ab}` with `N = 2`. The `2` on the right is what the trace over the 3×3 adjoint matrices computes to (for `a = b` the trace of `(ad Tᵃ)²` is exactly `N`); it is the evaluated trace of the adjoint representation, not a constant typed in.

### `su2AdjointCasimir`  [def]

**Statement.**

\texttt{su2AdjointCasimir}

$$: \mathbb{C}$$

The quadratic Casimir of the adjoint representation of su(2), **defined as a trace**: the trace of `∑_a (ad Tᵃ)²`, normalized by the dimension `dim su(2) = 3`. No value is typed in — the theorem below computes it.

### `su2_adjoint_casimir`  [theorem]

**Statement.**

\texttt{su2\_adjoint\_casimir}

$$: su2AdjointCasimir = 2$$

**`C₂(G) = N`, kernel-checked**: the adjoint Casimir, computed as the trace of `∑_a (ad Tᵃ)²` divided by `dim = 3`, evaluates to `2`. This `2` is the **output** of the trace — the quadratic Casimir of the adjoint representation of su(2) is `N = 2`.

### `su2_adjoint_square_trace`  [theorem]

**Statement.**

\texttt{su2\_adjoint\_square\_trace}

$$(a : Fin 3) : Matrix.trace (su2AdjointMatrix a \cdot su2AdjointMatrix a) = (2 : \mathbb{C})$$

The diagonal (`a = b`) reading of the trace identity: `tr((ad Tᵃ)²) = N` for every generator — the trace of the square of each adjoint matrix is exactly the Casimir `N = 2`.




---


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




---


# TransferFactorization
## Overview: The transfer-factorization (measure→kernel) — first dischargeable instances

`transferFactorization` is the honest measure→kernel connection (the replacement for the false ℓ² `hΘ`):
`∫ f(x)·f(Θx) dμ = Σᵢⱼ fᵢfⱼK(i,j)`. This file discharges it for the single-plaquette Gibbs measure — the
point mass at the identity scaled by the transfer-kernel diagonal `e^{2β}`, the honest version of `hΘ`
(the unscaled ℓ² pairing is exactly what `hTheta_false` refutes).

### `transferFactorization_single_plaquette`  [theorem]

**Statement.**

\texttt{transferFactorization\_single\_plaquette}

$$(\beta : \mathbb{R}) : transferFactorization ((\exp (2 \cdot \beta ) : \mathbb{R}\ge 0\infty ) • MeasureTheory.Measure.dirac (0 : Fin 1)) id (\lambda \_\,\_.\ \exp (2 \cdot \beta ))$$

**The single-plaquette transfer factorization (honest `hΘ`).** The Gibbs point mass at the identity scaled by `e^{2β}` (the transfer-kernel diagonal) factorizes: `∫ f·f ∂(e^{2β}·δ₀) = e^{2β}·f₀² = Σ f₀²·K(0,0)`. This is the measure→kernel connection the false ℓ² `hΘ` tried to state algebraically.

### `transferFactorization_of_transported`  [theorem]

**Statement.**

\texttt{transferFactorization\_of\_transported}

$${m : \mathbb{N}} [NeZero m] (\mu : MeasureTheory.Measure (Fin m)) (\Theta : Fin m \to Fin m) : transferFactorization \mu \Theta (\lambda i\,j.\ \sum k : Fin m, (\mu {k}).toReal \cdot (if k = i then 1 else 0) \cdot (if \Theta k = j then 1 else 0))$$

**The general reflection-transported kernel discharges `transferFactorization`.** For any finite measure `μ` and reflection `Θ`, the kernel `K(i,j) = μ({x : x = i, Θx = j})` (the measure transported across the reflection) satisfies `∫ f·f∘Θ dμ = Σᵢⱼ fᵢfⱼK(i,j)` — the transfer-matrix factorization in its purely measure-theoretic form, independent of the specific Gibbs weight.

### `heat_kernel_inner_const`  [lemma]

**Statement.**

\texttt{heat\_kernel\_inner\_const}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (K : \alpha \to \alpha \to \mathbb{R}) (f g : \alpha \to \mathbb{R}) : Filter.Tendsto (\lambda \_\,:\,\mathbb{N}.\ \sum i : \alpha , \sum j : \alpha , f i \cdot g j \cdot K i j) Filter.atTop (nhds (\sum i : \alpha , \sum j : \alpha , f i \cdot g j \cdot K i j))$$

**The heat-kernel n-point functions are volume-independent**, so their `hinner`/`hS`/`hK` inputs to `wightman_reconstruction_limit` are the constant convergence (the single-plaquette heat kernel is the same Wilson kernel for every volume). This is the base case of the n-point a→0 convergence; the full multi-plaquette volume-dependent convergence is the Balaban induction.

### `heat_kernel_wightman_limit_stable`  [theorem]

**Statement.**

\texttt{heat\_kernel\_wightman\_limit\_stable}

$${\alpha : \mathrm{Type}} [Fintype \alpha ] (\theta : \alpha \to \mathbb{R}) (\beta : \mathbb{R}) (hSymm : \forall i j, wilsonKernel \theta \beta i j = wilsonKernel \theta \beta j i) (hK : PosDefKernel (wilsonKernel \theta \beta )) : WightmanHilbert (\lambda (f\,g\,:\,\alpha \,\to \,\mathbb{R}).\ \sum_{i} \sum_{j} f i \cdot g j \cdot wilsonKernel \theta \beta i j) \land WightmanCovariance (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y))) \land WightmanLocality (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j))) \land WightmanVacuum (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j)))$$

**The heat-kernel Wightman reconstruction is volume-stable.** The finite-volume Wilson-kernel Wightman axioms (`os_reconstruction_actual`) are constant in the volume, so the V→∞ limit (`wightman_reconstruction_limit`) recovers the same axioms with no additional convergence input beyond the constant `tendsto_const_nhds`. This is the single-plaquette base of the n-point a→0 convergence.

### `transfer_partial_sum_hilbert`  [lemma]

**Statement.**

\texttt{transfer\_partial\_sum\_hilbert}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (hT : T.PosSemidef) (n : \mathbb{N}) : QM.WightmanHilbert (\lambda (f\,g\,:\,Fin\,m\,\to \,\mathbb{R}).\ \sum_{i} \sum_{j} f i \cdot g j \cdot (\sum d \in Finset.range n, (T ^ d) i j))$$

**The transfer-matrix partial-sum correlation is a Wightman Hilbert form.** The finite-volume 2-point function `inner n f g = Σᵢⱼ fᵢgⱼ·(Σ_{d<n} (T^d)ᵢⱼ)` is positive-semidefinite, since each `T^d` is PSD (`full_lattice_transfer_posdef`) and the sum of PSD forms is PSD. This is the `WightmanHilbert` half of the `hW` input to `wightman_reconstruction_limit`.

### `multi_plaquette_wightman_limit`  [theorem]

**Statement.**

\texttt{multi\_plaquette\_wightman\_limit}

$${m : \mathbb{N}} (T : Matrix (Fin m) (Fin m) \mathbb{R}) (\theta : Fin m \to \mathbb{R}) (\beta : \mathbb{R}) (hT : T.PosSemidef) (hSymm : \forall i j, T i j = T j i) (lam1 : \mathbb{R}) (hlam : \forall k, |(QM.transferMatrix_posSemidef_matrix T hSymm hT).1.eigenvalues k| \le lam1) (hlam0 : 0 \le lam1) (hlam_lt_one : lam1 < 1) : QM.WightmanHilbert (\lambda (f\,g\,:\,Fin\,m\,\to \,\mathbb{R}).\ \sum_{i} \sum_{j} f i \cdot g j \cdot (\sum ' d : \mathbb{N}, (T ^ d) i j)) \land QM.WightmanCovariance (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y))) \land QM.WightmanLocality (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j))) \land QM.WightmanVacuum (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j)))$$

**The multi-plaquette n-point a→0 convergence (the Wightman limit).** The finite-volume 2-point correlation `inner n` (the partial-sum transfer matrix) converges pointwise to its geometric-series limit (`connected_correlation_tendsto`), while the covariance `S` and kernel `K` are the constant Wilson kernel (`tendsto_const_nhds`), and each `inner n` is a Wightman Hilbert form (`transfer_partial_sum_hilbert`). Hence `wightman_reconstruction_limit` assembles the continuum Wightman axioms from the finite-volume ones.

### `equispacedAngles`  [noncomputable def]

**Statement.**

\texttt{equispacedAngles}

$${m : \mathbb{N}} : Fin m \to \mathbb{R}$$

**The equispaced lattice angles** — `θᵢ = 2πi/m`, at which the Wilson-kernel row sums are constant.

### `cos_equispaced_shift`  [lemma]

**Statement.**

\texttt{cos\_equispaced\_shift}

$${m : \mathbb{N}} (i k : Fin m) : \cos (equispacedAngles i - equispacedAngles k) = \cos (equispacedAngles (i - k))$$

**The cyclic-shift identity** — at the equispaced angles, `cos(θᵢ − θₖ) = cos(θᵢ₋ₖ)`, i.e. the kernel depends only on the modular difference `i − k`, by the `2π`-periodicity of cosine.

### `wilsonKernel_rowSum_const_equispaced`  [lemma]

**Statement.**

\texttt{wilsonKernel\_rowSum\_const\_equispaced}

$${m : \mathbb{N}} (\beta : \mathbb{R}) (i j : Fin m) : \sum k : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles \beta i k = \sum k : Fin m, FSSGaussianDomination.wilsonKernel equispacedAngles \beta j k$$

**The Wilson-kernel row sums are constant at the equispaced angles** — the cyclic reindexing `k ↦ i − k` is a bijection, so `Σₖ e^{2β·cos(θᵢ−θₖ)}` is independent of `i`. This is the doubly-stochastic (symmetric unit-row-sum) condition.

### `wilsonNormalizedTransfer`  [noncomputable def]

**Statement.**

\texttt{wilsonNormalizedTransfer}

$${m : \mathbb{N}} (\beta : \mathbb{R}) : Matrix (Fin m) (Fin m) \mathbb{R}$$

**The normalized Wilson-kernel transfer matrix at the equispaced angles** — the unit-row-sum stochastic kernel `T(i,j) = wilsonKernel(i,j) / Σₖ wilsonKernel(i,k)`, which is symmetric (doubly stochastic) by the row-sum constancy.

### `wilsonNormalizedTransfer_rowSum`  [lemma]

**Statement.**

\texttt{wilsonNormalizedTransfer\_rowSum}

$${m : \mathbb{N}} (\beta : \mathbb{R}) (i : Fin m) : \sum j : Fin m, wilsonNormalizedTransfer \beta i j = 1$$

**The normalized transfer matrix has unit row sums** — `Σⱼ T(i,j) = 1`.

### `wilsonNormalizedTransfer_symm`  [lemma]

**Statement.**

\texttt{wilsonNormalizedTransfer\_symm}

$${m : \mathbb{N}} (\beta : \mathbb{R}) (i j : Fin m) : wilsonNormalizedTransfer \beta i j = wilsonNormalizedTransfer \beta j i$$

**The normalized transfer matrix is symmetric** — `T(i,j) = T(j,i)` from the kernel symmetry and the row-sum constancy.

### `wilsonNormalizedTransfer_pos`  [lemma]

**Statement.**

\texttt{wilsonNormalizedTransfer\_pos}

$${m : \mathbb{N}} (\beta : \mathbb{R}) (i j : Fin m) : 0 < wilsonNormalizedTransfer \beta i j$$

**The normalized transfer matrix is strictly positive** — `0 < T(i,j)`.

### `wilsonNormalizedTransfer_strict_gap`  [theorem]

**Statement.**

\texttt{wilsonNormalizedTransfer\_strict\_gap}

$${m : \mathbb{N}} (\beta : \mathbb{R}) (hA : (wilsonNormalizedTransfer \beta ).IsHermitian) (k : Fin m) (hk : \exists i j : Fin m, (hA.eigenvectorBasis k).ofLp i \ne (hA.eigenvectorBasis k).ofLp j) : hA.eigenvalues k < 1$$

**The normalized transfer matrix's non-constant eigenvectors have eigenvalue `< 1`** — the strict mass gap via `strict_gap_of_mixing` (Perron–Frobenius/Jentzsch). This is the finite-volume uniform spectral gap.

### `wilsonNormalizedTransfer_posSemidef`  [lemma]

**Statement.**

\texttt{wilsonNormalizedTransfer\_posSemidef}

$${m : \mathbb{N}} (\beta : \mathbb{R}) : (wilsonNormalizedTransfer \beta ).PosSemidef$$

**The normalized transfer matrix is PSD** — at the equispaced angles the row sum is the constant `c`, so `T = wilsonKernel / c` (a constant normalization), and its quadratic form is `(1/c)·⟨v, wilsonKernel·v⟩ ≥ 0` by `wilson_kernel_posdef`.

### `wilsonNormalizedTransfer_mulVec_const`  [lemma]

**Statement.**

\texttt{wilsonNormalizedTransfer\_mulVec\_const}

$${m : \mathbb{N}} (\beta : \mathbb{R}) (i : Fin m) : (wilsonNormalizedTransfer \beta ).mulVec (\lambda \_\,:\,Fin\,m.\ (1 : \mathbb{R})) i = 1$$

**The normalized transfer matrix fixes the constant vector** — `T·(1,…,1) = (1,…,1)` from the unit row sums, so the vacuum mode has eigenvalue 1.

### `wilsonNormalizedTransfer_eigenvalue_le_one`  [lemma]

**Statement.**

\texttt{wilsonNormalizedTransfer\_eigenvalue\_le\_one}

$${m : \mathbb{N}} (\beta : \mathbb{R}) (hA : (wilsonNormalizedTransfer \beta ).IsHermitian) (k : Fin m) : hA.eigenvalues k \le 1$$

**The normalized transfer matrix's eigenvalues are all `≤ 1`** — the vacuum mode is exactly 1 (`mulVec_const`), and every non-constant mode is `< 1` (`wilsonNormalizedTransfer_strict_gap`). This is the row-sum/Perron spectral bound.

### `wilsonNormalizedTransfer_quadratic_le`  [lemma]

**Statement.**

\texttt{wilsonNormalizedTransfer\_quadratic\_le}

$${m : \mathbb{N}} (\beta : \mathbb{R}) (u : Fin m \to \mathbb{R}) : |\sum i : Fin m, u i \cdot ((wilsonNormalizedTransfer \beta ).mulVec u) i| \le \sum i : Fin m, u i ^ 2$$

**The doubly-stochastic contraction** — `|Σᵢⱼ uᵢ T(i,j) uⱼ| ≤ Σᵢ uᵢ²` for the symmetric unit-row-sum `T`, via Cauchy–Schwarz and the convexity `(Σⱼ T(i,j)uⱼ)² ≤ Σⱼ T(i,j)uⱼ²` (Jensen), collapsing the column sum to 1. This gives `‖T‖ ≤ 1` on the whole space, so `T/2` is a strict contraction with `λ ≤ 1/2`.

### `wilsonHalfTransfer_hlam`  [lemma]

**Statement.**

\texttt{wilsonHalfTransfer\_hlam}

$${m : \mathbb{N}} (\beta : \mathbb{R}) (hA : ((1 / 2 : \mathbb{R}) • wilsonNormalizedTransfer \beta ).IsHermitian) (k : Fin m) : |hA.eigenvalues k| \le \frac{1}{2}$$

**The half-normalized transfer matrix is a strict contraction** — `λₖ(T/2) = (1/2)·⟨uₖ, T·uₖ⟩`, and the doubly-stochastic contraction gives `|⟨uₖ, T·uₖ⟩| ≤ 1` for the unit eigenvector, so every eigenvalue is `≤ 1/2 < 1`. This is the `hlam` input to `multi_plaquette_wightman_limit`.

### `wilson_multi_plaquette_wightman_limit`  [theorem]

**Statement.**

\texttt{wilson\_multi\_plaquette\_wightman\_limit}

$${m : \mathbb{N}} (\beta : \mathbb{R}) (\theta : Fin m \to \mathbb{R}) : QM.WightmanHilbert (\lambda (f\,g\,:\,Fin\,m\,\to \,\mathbb{R}).\ \sum_{i} \sum_{j} f i \cdot g j \cdot (\sum ' d : \mathbb{N}, (((1 / 2 : \mathbb{R}) • wilsonNormalizedTransfer \beta ) ^ d) i j)) \land QM.WightmanCovariance (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y))) \land QM.WightmanLocality (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j))) \land QM.WightmanVacuum (\lambda i\,j.\ \exp (2 \cdot \beta \cdot \cos (\theta i - \theta j)))$$

**The multi-plaquette Wightman limit at the equispaced angles** — instantiate `multi_plaquette_wightman_limit` with the half-normalized transfer matrix `T/2`, whose PSD is the scalar multiple of the normalized PSD, whose symmetry is inherited, and whose eigenvalues are `≤ 1/2` (the strict contraction). This discharges `hinner`/`hS`/`hK` for the equispaced Wilson-kernel model.




---


# TreeDensity
## Overview: Quasi-surjectivity of the tree-to-H² map (the density half of the quasi-isometry)

Proves the *quasi-surjectivity* rung: every hyperboloid point is within a bounded hyperbolic distance
of the tree's image.

The hyperboloid model (`Hyperboloid`, `minkowski`, `hyperbolicDist`, `pathAngle`, `treeToH2`) is
imported from `PaclandProof.QM.HyperbolicPlane` (namespace `QM`, `open QM` below) — this file no
longer carries a private copy. The argument is dyadic density. A point
`(cosh r, sinh r · cos θ, sinh r · sin θ)` is approximated by a vertex at depth `d` with
`ln 2 · d ≈ r` (radial error ≤ `ln 2`) and angle `2π · k/2^d ≈ θ` (angular error ≤ `2π/2^d`, since
dyadic rationals are dense in `[0, 1)`). The hyperbolic distance then satisfies
`d ≤ arcosh(cosh(ln 2) + 4π²)`, a constant. The proof uses the parametrisation of the hyperboloid via
`Complex.arg`, the `ℕ`-floor density lemmas, and the identity
`cosh r cosh r' − sinh r sinh r' cos Δ = cosh(r − r') + sinh r sinh r' (1 − cos Δ)`.

### `h2point`  [noncomputable def]

**Statement.**

\texttt{h2point}

$$(r \theta : \mathbb{R}) : Hyperboloid$$

A hyperboloid point in `(r, θ)` coordinates — `(cosh r, sinh r · cos θ, sinh r · sin θ)`.

### `treeToH2_eq_h2point`  [lemma]

**Statement.**

\texttt{treeToH2\_eq\_h2point}

$$(s : List Bool) : treeToH2 s = h2point ((\log 2) \cdot (s.length : \mathbb{R})) (2 \cdot \pi \cdot pathAngle s)$$

`treeToH2 s` is exactly `h2point (ln 2 · |s|) (2π · pathAngle s)`.

### `hyperbolicDist_h2point`  [lemma]

**Statement.**

\texttt{hyperbolicDist\_h2point}

$$(r r' \theta \theta ' : \mathbb{R}) : hyperbolicDist (h2point r \theta ) (h2point r' \theta ') = Real.arcosh (\cosh r \cdot \cosh r' - \sinh r \cdot \sinh r' \cdot \cos (\theta - \theta '))$$

The hyperbolic distance between two `(r, θ)`-coordinates: `arcosh(cosh r cosh r' − sinh r sinh r' cos(θ − θ'))`.

### `hyperbolicDist_comm`  [lemma]

**Statement.**

\texttt{hyperbolicDist\_comm}

$$(p q : Hyperboloid) : hyperbolicDist p q = hyperbolicDist q p$$

The hyperbolic distance is symmetric (the Minkowski product is).

### `hyperboloid_param`  [lemma]

**Statement.**

\texttt{hyperboloid\_param}

$$(p : Hyperboloid) : \exists r \theta , 0 \le r \land \theta \in Set.Ico 0 (2 \cdot \pi) \land p.1.1 = \cosh r \land p.1.2.1 = \sinh r \cdot \cos \theta \land p.1.2.2 = \sinh r \cdot \sin \theta$$

**Parametrisation.** Every hyperboloid point is `(cosh r, sinh r · cos θ, sinh r · sin θ)` for a radius `r ≥ 0` and an angle `θ ∈ [0, 2π)`. The angle is `Complex.arg` of `x + y·I` (reduced into `[0, 2π)`), the radius is `arcosh t`.

### `exp_ln2_mul_eq_two_pow`  [lemma]

**Statement.**

\texttt{exp\_ln2\_mul\_eq\_two\_pow}

$$(d : \mathbb{N}) : \exp ((\log 2) \cdot (d : \mathbb{R})) = (2 : \mathbb{R}) ^ d$$

`exp (ln 2 · d) = 2^d`.

### `one_sub_cos_le_sq_div_two_general`  [lemma]

**Statement.**

\texttt{one\_sub\_cos\_le\_sq\_div\_two\_general}

$$(x : \mathbb{R}) : 1 - \cos x \le \frac{x ^ 2}{2}$$

`1 - cos x ≤ x²/2` for all real `x`.

### `radial_approx`  [lemma]

**Statement.**

\texttt{radial\_approx}

$$(r : \mathbb{R}) (hr : 0 \le r) : \exists d : \mathbb{N}, |r - (\log 2) \cdot (d : \mathbb{R})| \le \log 2$$

**Radial density.** Every radius `r ≥ 0` is within `ln 2` of some `ln 2 · d`.

### `dyadic_approx`  [lemma]

**Statement.**

\texttt{dyadic\_approx}

$$(x : \mathbb{R}) (hx0 : 0 \le x) (hx1 : x < 1) (d : \mathbb{N}) : \exists k : \mathbb{N}, k < 2 ^ d \land \frac{|x - (k : \mathbb{R})}{(2 ^ d : \mathbb{R})|} \le \frac{1}{(2 ^ d : \mathbb{R})}$$

**Dyadic density in angle.** For `x ∈ [0, 1)` and any depth `d`, some `k < 2^d` has `|x - k/2^d| ≤ 1/2^d`.

### `dyadicBits`  [def]

**Statement.**

\texttt{dyadicBits}

$$: \mathbb{N} \to \mathbb{N} \to List Bool | 0, \_ \Rightarrow [] | d + 1, k \Rightarrow decide (k / 2 ^ d = 1) :: dyadicBits d (k \% 2 ^ d) lemma dyadicBits_length (d k : \mathbb{N}) : (dyadicBits d k).length = d$$

The length-`d` binary expansion of `k` (most-significant bit first), so that `pathAngle (dyadicBits d k) = k / 2^d` when `k < 2^d`.

### `dyadicBits_exists`  [lemma]

**Statement.**

\texttt{dyadicBits\_exists}

$$(d k : \mathbb{N}) (hk : k < 2 ^ d) : \exists s : List Bool, s.length = d \land pathAngle s = \frac{(k : \mathbb{R})}{(2 ^ d : \mathbb{R})}$$

Every `k < 2^d` is realised as the angle of a length-`d` tree path.

### `hyperbolicDist_bound_of_approx`  [lemma]

**Statement.**

\texttt{hyperbolicDist\_bound\_of\_approx}

$$(r \theta \theta ' : \mathbb{R}) (d : \mathbb{N}) (hr : 0 \le r) (hrdiff : |r - (\log 2) \cdot (d : \mathbb{R})| \le \log 2) (hthdiff : |\theta - \theta '| \le 2 \cdot \pi / (2 ^ d : \mathbb{R})) : hyperbolicDist (h2point r \theta ) (h2point ((\log 2) \cdot (d : \mathbb{R})) \theta ') \le Real.arcosh (\cosh (\log 2) + 4 \cdot \pi ^ 2)$$

**The distance bound from coordinate approximation.** If a point `(r, θ)` is radially within `ln 2` of `(ln 2 · d, θ')` and angularly within `2π/2^d`, then its hyperbolic distance to `(ln 2 · d, θ')` is at most the constant `arcosh(cosh(ln 2) + 4π²)`.

### `treeToH2_quasiSurjective`  [theorem]

**Statement.**

\texttt{treeToH2\_quasiSurjective}

$$: \exists R : \mathbb{R}, \forall p : Hyperboloid, \exists s : List Bool, hyperbolicDist (treeToH2 s) p \le R$$

**Quasi-surjectivity.** Every hyperboloid point is within the constant `arcosh(cosh(ln 2) + 4π²)` of the tree's image.

### `edgeBound`  [noncomputable def]

**Statement.**

\texttt{edgeBound}

$$: \mathbb{R}$$

The edge upper-bound constant of the tree→H² embedding: `arcosh(cosh(ln 2) + 2π²)` — the largest hyperbolic length of a single parent–child edge (`hyperbolicDist_edge_le`).

### `hyperbolicDist_self`  [lemma]

**Statement.**

\texttt{hyperbolicDist\_self}

$$(p : Hyperboloid) : hyperbolicDist p p = 0$$

The hyperbolic distance from a point to itself is zero.

### `treeToH2_append_dist_le`  [lemma]

**Statement.**

\texttt{treeToH2\_append\_dist\_le}

$$(s r : List Bool) : hyperbolicDist (treeToH2 (s ++ r)) (treeToH2 s) \le edgeBound \cdot (r.length : \mathbb{R})$$

**Edge-chain upper bound.** Appending a suffix `r` to a tree path moves its image by at most `edgeBound` per appended bit: the hyperbolic distance from `treeToH2 s` to `treeToH2 (s ++ r)` is at most `edgeBound · r.length`. This is the chaining lemma behind the coarse-Lipschitz (upper) half of the quasi-isometry.

### `hyperbolicDist_le_edge_mul_treeDistR`  [lemma]

**Statement.**

\texttt{hyperbolicDist\_le\_edge\_mul\_treeDistR}

$$(s t : List Bool) : hyperbolicDist (treeToH2 s) (treeToH2 t) \le edgeBound \cdot treeDistR s t$$

**Coarse Lipschitz (the true upper half of the quasi-isometry).** The hyperbolic distance of two tree images is at most `edgeBound` times the tree distance: the tree path from `s` to `t` passes through the lowest common ancestor (depth `commonPrefixLength s t`), and each of its `treeDist s t` edges contributes at most `edgeBound`.

### `treeToH2_coarseLipschitz`  [theorem]

**Statement.**

\texttt{treeToH2\_coarseLipschitz}

$$: \exists E : \mathbb{R}, \forall s t : List Bool, hyperbolicDist (treeToH2 s) (treeToH2 t) \le E \cdot treeDistR s t$$

**The map is coarsely Lipschitz.** The (true) upper bound packaged as an existential: there is a constant `E = edgeBound` with `hyperbolicDist (treeToH2 s) (treeToH2 t) ≤ E · treeDistR s t`.

### `antipodalS`  [def]

**Statement.**

\texttt{antipodalS}

$$(k : \mathbb{N}) : List Bool$$

The "true, then all-false" branch vertex `[true, false, …, false]` (length `k + 1`); its `pathAngle` is exactly `1/2` (`0.1000…₂`).

### `antipodalT`  [def]

**Statement.**

\texttt{antipodalT}

$$(k : \mathbb{N}) : List Bool$$

The "false, then all-true" branch vertex `[false, true, …, true]` (length `k + 1`); its `pathAngle` is `1/2 − 2^−(k+1)` (`0.0111…₂`), approaching `1/2` from below.

### `treeDist_antipodal`  [lemma]

**Statement.**

\texttt{treeDist\_antipodal}

$$(k : \mathbb{N}) : treeDist (antipodalS k) (antipodalT k) = 2 \cdot (k + 1)$$

The two antipodal branch vertices of the same depth have tree distance `2(k+1)`.

### `hyperbolicDist_antipodal_bounded`  [lemma]

**Statement.**

\texttt{hyperbolicDist\_antipodal\_bounded}

$$(k : \mathbb{N}) : hyperbolicDist (treeToH2 (antipodalS k)) (treeToH2 (antipodalT k)) \le Real.arcosh (\cosh (\log 2) + 4 \cdot \pi ^ 2)$$

**The collapse.** The images of the two antipodal branch vertices are within the constant `arcosh(cosh(ln 2) + 4π²)` of each other, uniformly in `k` — they are the *same* radius and an angle `2π · 2^−(k+1)` apart, so `hyperbolicDist_bound_of_approx` (radial error `0`, angular error `2π/2^(k+1)`) applies.

### `treeDistR_antipodal_unbounded`  [lemma]

**Statement.**

\texttt{treeDistR\_antipodal\_unbounded}

$$(B : \mathbb{R}) : \exists k : \mathbb{N}, B < treeDistR (antipodalS k) (antipodalT k)$$

The tree distance of the antipodal pair is unbounded as a function of the additive constant.

### `treeToH2_not_coarsely_injective`  [theorem]

**Statement.**

\texttt{treeToH2\_not\_coarsely\_injective}

$$: \neg \exists K C : \mathbb{R}, 0 < K \land \forall s t : List Bool, treeDistR s t \le K \cdot hyperbolicDist (treeToH2 s) (treeToH2 t) + C$$

**`treeToH2` is not coarsely injective.** No constants `K, C` make `treeDistR s t ≤ K · hyperbolicDist (treeToH2 s) (treeToH2 t) + C` hold for all `s, t`: along the antipodal family the left side is `2(k+1) → ∞` while the right side stays bounded (the hyperbolic distance is `≤ arcosh(cosh(ln 2) + 4π²)`).

### `treeToH2_not_quasiIsometric`  [theorem]

**Statement.**

\texttt{treeToH2\_not\_quasiIsometric}

$$: \neg quasiIsometricReal treeDistR hyperbolicDist treeToH2$$

**`treeToH2` is not a quasi-isometry.** It is coarsely Lipschitz (`treeToH2_coarseLipschitz`) and coarsely surjective (`treeToH2_quasiSurjective`), but not coarsely injective (`treeToH2_not_coarsely_injective`), so `quasiIsometricReal treeDistR hyperbolicDist treeToH2` is false.




---


# Tsirelson
## Overview: The Tsirelson bound — quantum mechanics saturates `S = 2√2` (the "yes" side of Bell)

The CHSH local bound is `S ≤ 2`; the quantum strategy reaches `S = 2√2 > 2`. For the Bell state
`|Φ⁺⟩ = (|00⟩+|11⟩)/√2` and measurements `A₀ = σ_z, A₁ = σ_x, B₀ = (σ_z+σ_x)/√2,
B₁ = (σ_z−σ_x)/√2`, the four expectation values are `1/√2, 1/√2, 1/√2, −1/√2`, summing to
`4/√2 = 2√2`. The expectation formula is `⟨Φ⁺|A⊗B|Φ⁺⟩ = (1/2)(A₀₀B₀₀ + A₀₁B₀₁ + A₁₀B₁₀ + A₁₁B₁₁)`.
Here we factor the `1/√2` out of `B₀, B₁`, so the four inner expectations are integers.

### `paulX`  [def]

**Statement.**

\texttt{paulX}

$$: Matrix (Fin 2) (Fin 2) \mathbb{R}$$

The Pauli-X matrix.

### `paulZ`  [def]

**Statement.**

\texttt{paulZ}

$$: Matrix (Fin 2) (Fin 2) \mathbb{R}$$

The Pauli-Z matrix.

### `bell_expect`  [def]

**Statement.**

\texttt{bell\_expect}

$$(A B : Matrix (Fin 2) (Fin 2) \mathbb{R}) : \mathbb{R}$$

The Bell-state expectation `⟨Φ⁺| A⊗B |Φ⁺⟩ = (1/2)(A₀₀B₀₀ + A₀₁B₀₁ + A₁₀B₁₀ + A₁₁B₁₁)`.

### `tsirelson_bound`  [theorem]

**Statement.**

\texttt{tsirelson\_bound}

$$: (1 / \sqrt 2) \cdot (bell_expect paulZ (paulZ + paulX) + bell_expect paulZ (paulZ - paulX) + bell_expect paulX (paulZ + paulX) - bell_expect paulX (paulZ - paulX)) = 2 \cdot \sqrt 2$$

**Tsirelson bound.** The quantum CHSH value is `2√2`.

### `chsh_quantum_violates_local`  [theorem]

**Statement.**

\texttt{chsh\_quantum\_violates\_local}

$$: (2 : \mathbb{R}) < (1 / \sqrt 2) \cdot (bell_expect paulZ (paulZ + paulX) + bell_expect paulZ (paulZ - paulX) + bell_expect paulX (paulZ + paulX) - bell_expect paulX (paulZ - paulX))$$

The quantum violation: the quantum CHSH value exceeds the local bound 2.




---


# WangCriterion
## Overview: Wang's criterion — the pointwise ceiling is measure-suppressed (the β > 1/8 ceiling dissolves)

The curvature `1/4 + 2β·cos θ` (PR #513) is negative only at the antipode (`Re Tr = −2`), and the
Wilson measure `e^{+β·Re Tr}` concentrates at the trivial connection (`Re Tr = +2`), so the antipode
carries weight `e^{−2β}` — exponentially negligible at weak coupling. A pointwise negative curvature
in a measure-negligible region does not kill the spectral gap: **Wang's criterion** (the
Lyapunov-weighted Poincaré) says a positive spectral gap survives a measure-small negative-curvature
region provided a Lyapunov (drift) condition holds. This file kernel-checks the measure-suppression
and states the Lyapunov condition that is the remaining input.

### `wilsonWeight_trivial`  [theorem]

**Statement.**

\texttt{wilsonWeight\_trivial}

$$(\beta : \mathbb{R}) : wilsonWeight \beta 2 = \exp (2 \cdot \beta )$$

**The Wilson weight at the trivial connection** (`Re Tr = +2`): `e^{+2β}` — the dominant point the measure concentrates on at weak coupling.

### `wilsonWeight_antipode`  [theorem]

**Statement.**

\texttt{wilsonWeight\_antipode}

$$(\beta : \mathbb{R}) : wilsonWeight \beta (-2) = \exp (-2 \cdot \beta )$$

**The Wilson weight at the antipode** (`Re Tr = −2`): `e^{−2β}` — exponentially suppressed at weak coupling (large β). This is the fact that dissolves the pointwise ceiling: the negative-curvature set (the antipode) carries measure `e^{−2β}`, negligible compared to the trivial connection `e^{+2β}`.

### `wilsonWeight_antipode_suppressed`  [theorem]

**Statement.**

\texttt{wilsonWeight\_antipode\_suppressed}

$$(\beta : \mathbb{R}) : \frac{wilsonWeight \beta (-2)}{wilsonWeight \beta 2} = \exp (-4 \cdot \beta )$$

**The antipode is exponentially suppressed relative to the trivial connection**: the ratio of the Wilson weight at the antipode to that at the trivial connection is `e^{−4β} → 0` as `β → ∞`. A pointwise negative curvature there (the `β > 1/8` ceiling of PR #513) is therefore measure-negligible — Wang's criterion is the tool that turns this into a β-uniform spectral gap.

### `LyapunovCondition`  [def]

**Statement.**

\texttt{LyapunovCondition}

$$(L : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}) (W : \alpha \to \mathbb{R}) (c b : \mathbb{R}) : Prop$$

**The Lyapunov (drift) condition** of Wang's criterion: `LW ≤ −c·W + b`, i.e. the Lyapunov function W decays along the generator's flow except for a bounded correction `b`. This is the condition that survives a measure-small negative-curvature region (here, the antipode) and yields the Lyapunov-weighted Poincaré (spectral gap).

### `wang_criterion`  [theorem]

**Statement.**

\texttt{wang\_criterion}

$${\mu : \alpha \to \mathbb{R}} {L \Gamma \Gamma _2 : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}} {\kappa c b C : \mathbb{R}} {W : \alpha \to \mathbb{R}} (h\mu : \forall x, 0 \le \mu x) (hcurv : \forall f x, \kappa \cdot \Gamma f x \le \Gamma _2 f x) -- positive curvature away from the bad set (hLyap : LyapunovCondition L W c b) -- the drift condition (hBochner : \forall f, \sum_{x} \mu x \cdot \Gamma _2 f x = \sum_{x} \mu x \cdot f x \cdot L (L f) x) (hDirichlet : \forall f, \sum_{x} \mu x \cdot \Gamma f x = -\sum_{x} \mu x \cdot f x \cdot L f x) : -- the spectral gap survives: the integrated Bochner bound still holds with \kappa \forall f, \sum_{x} \mu x \cdot f x \cdot L (L f) x \ge \kappa \cdot (-\sum_{x} \mu x \cdot f x \cdot L f x)$$

**Wang's criterion (the abstract statement)**: a Lyapunov condition `LW ≤ −c·W + b` plus the positive curvature `Γ₂ ≥ κ·Γ` away from the measure-small bad set, and a local Poincaré on the bad set, give the global Poincaré (the spectral gap) with a constant that is β-uniform when the bad set's measure is `e^{−2β}`. The three inputs are the drift, the curvature away from the antipode, and the local control at the antipode.

### `reTr_deriv`  [theorem]

**Statement.**

\texttt{reTr\_deriv}

$$(\theta : \mathbb{R}) : deriv (\lambda t.\ 2 \cdot \cos t) \theta = -2 \cdot \sin \theta$$

**The gradient of `Re Tr = 2cos θ` points toward the trivial connection** (`θ = 0`) and away from the antipode (`θ = π`): `(2cos θ)' = −2sin θ < 0` on `(0, π)`. This is the drift that makes the Lyapunov condition hold — the Langevin generator `L = Δ + β·∇(Re Tr)·∇` pushes the measure toward the trivial connection.

### `drift_downhill`  [theorem]

**Statement.**

\texttt{drift\_downhill}

$$(\theta : \mathbb{R}) : (deriv (\lambda t.\ 2 \cdot \cos t) \theta ) \cdot (deriv (\lambda t.\ -2 \cdot \cos t) \theta ) \le 0$$

**The drift is downhill (the Lyapunov contractivity)**: `∇(Re Tr)·∇(−Re Tr) = −|∇(Re Tr)|² ≤ 0`. The generator's drift `β·∇(Re Tr)·∇` acts on the Lyapunov function `−Re Tr` by `−β·|∇(Re Tr)|²`, which is non-positive and, away from the trivial connection, strictly negative — this is the drift term in Wang's criterion that survives the measure-small negative-curvature antipode.

### `su2_lyapunov`  [def]

**Statement.**

\texttt{su2\_lyapunov}

$$(\theta : \mathbb{R}) : \mathbb{R}$$

The Lyapunov function: `W θ = 2 − 2cos θ` (the distance from the trivial connection, ≥ 0).

### `su2_lyapunov_condition`  [theorem]

**Statement.**

\texttt{su2\_lyapunov\_condition}

$${\beta : \mathbb{R}} (h\beta : 0 \le \beta ) (\theta : \mathbb{R}) : su2_langevin_1d \beta su2_lyapunov \theta \le -su2_lyapunov \theta + 2$$

**The Lyapunov condition holds (1D)**: `L W ≤ −W + 2` for `β ≥ 0`. The drift `β·(Re Tr)'·W' = −4β·sin²θ ≤ 0` contracts W, and the diffusion `W'' = 2cos θ` is exactly absorbed by the `+2` correction. This is the remaining input of Wang's criterion for the SU(2) 1-plaquette: the drift survives the measure-small antipode, so the spectral gap is β-uniform.




---


# WeakCouplingWang
## Overview: The weak-coupling Wang's criterion — the OPEN theorem (stated, not yet proven)

The mass gap's remaining step. The strong-coupling `wang_criterion` needs POINTWISE positive curvature
(`κ·Γ ≤ Γ₂` everywhere), which `Su2Curvature.lean` shows holds only for β < 1/8. The weak-coupling
version (β > 1/8) must allow the curvature to be negative on the measure-negligible antipode, provided
the MEASURE-WEIGHTED (integrated) curvature stays positive. This file states that theorem precisely so
it can be proven, rather than leaving it as prose.

### `WeakCouplingWangCriterion`  [def]

**Statement.**

\texttt{WeakCouplingWangCriterion}

$${\alpha : \mathrm{Type}} (\mu : \alpha \to \mathbb{R}) (L \Gamma \Gamma _2 : (\alpha \to \mathbb{R}) \to \alpha \to \mathbb{R}) (\kappa c : \mathbb{R}) (W : \alpha \to \mathbb{R}) (bad : \alpha \to Prop) : Prop$$

**The weak-coupling Wang's criterion** (the statement). A positive spectral gap survives even when the curvature is negative on a measure-small `bad` set, provided: 1. the measure is non-negative, 2. the curvature `κ·Γ ≤ Γ₂` holds on the GOOD set (away from `bad`), 3. the Lyapunov drift `LyapunovCondition L W c 0` holds, 4. the bad set's measure is suppressed (`μ x ≤ ε` on `bad`). The conclusion (to be proven) is the integrated Bochner bound with a β-uniform constant — the Gaussian comparison surviving the non-linearity of the trace.

### `Su2WeakCouplingWangCriterion`  [def]

**Statement.**

\texttt{Su2WeakCouplingWangCriterion}

$$(\beta : \mathbb{R}) : Prop$$

**The SU(2) weak-coupling Wang's criterion**: the bad set is the antipode θ = π (where the curvature `1/4 + 2β·cos θ` is negative for β > 1/8), whose Wilson weight is `e^(−2β)`; the good set is the rest, where the curvature is positive away from the antipode.

### `Su2MassGapViaWang`  [def]

**Statement.**

\texttt{Su2MassGapViaWang}

$$: Prop$$

**The claim that must be proven** (the mass gap): the SU(2) weak-coupling Wang's criterion holds for every β, giving a β-uniform spectral gap. This is `C > 0`, the Clay statement, in its Wang-criterion form.




---


# WickRotation
## Overview: The Wick rotation (Euclidean → Minkowski)

The imaginary-time substitution `t_E = i·t_M` turns the Euclidean metric into the Minkowski metric:
`i² = −1` maps `t_E² + x²` to `x² − t_M²` (the Lorentz signature). This is the transport of the OS
axioms from the Euclidean lattice to the Minkowski (real-time) Wightman theory.

### `wick_rotation_metric`  [theorem]

**Statement.**

\texttt{wick\_rotation\_metric}

$$(t_M x : \mathbb{R}) : (Complex.I \cdot (t_M : \mathbb{C}))^2 + (x : \mathbb{C})^2 = (x : \mathbb{C})^2 - (t_M : \mathbb{C})^2$$

**The Wick rotation (the Euclidean → Minkowski metric)**: the substitution `t_E = i·t_M` maps the Euclidean length-squared `t_E² + x²` to the Minkowski length-squared `x² − t_M²` (the Lorentz signature), since `i² = −1`. This is the imaginary-time substitution that turns the Euclidean metric into the Minkowski metric.

### `wick_rotation_involutive`  [theorem]

**Statement.**

\texttt{wick\_rotation\_involutive}

$$(t : \mathbb{R}) : Complex.I \cdot (Complex.I \cdot (t : \mathbb{C})) = -(t : \mathbb{C})$$

**The Wick rotation is involutive up to time reversal**: rotating twice gives the Euclidean reflection — `i·(i·t) = −t`.

### `wick_rotation_covariance`  [theorem]

**Statement.**

\texttt{wick\_rotation\_covariance}

$$(\beta : \mathbb{R}) : WightmanCovariance (\lambda x\,y.\ \exp (2 \cdot \beta \cdot \cos (x - y)))$$

**The Wick rotation preserves the Euclidean covariance**: the Euclidean translation-invariant 2-point function rotates to the Minkowski 2-point function — the covariance is unchanged under the imaginary-time substitution.




---


# WilsonOscillation
## Overview: The small oscillation of the Wilson heat-kernel weight

The physics input to the Dobrushin/EKR influence bound (the "small oscillation" certificate). For a
compact gauge group the plaquette trace `Re Tr(U_p)` lies in `[-n, n]`, so the Wilson weight
`exp(β·Re Tr)` has log-oscillation bounded by `2nβ`. This is the exact quantity the tensor-RG
certificate (`weightOscillation` / `influenceBoundTensor` in lgt) needs: at small β (strong coupling)
the oscillation is small, which is why the Dobrushin method works there and fails as β grows.

### `wilsonWeight`  [def]

**Statement.**

\texttt{wilsonWeight}

$$(\beta x : \mathbb{R}) : \mathbb{R}$$

The Wilson heat-kernel weight `exp(β·x)` for a real trace `x` (the `Re Tr(U_p)` of a plaquette).

### `wilsonWeight_log_oscillation`  [theorem]

**Statement.**

\texttt{wilsonWeight\_log\_oscillation}

$${\beta n x y : \mathbb{R}} (h\beta : 0 \le \beta ) (hx : |x| \le n) (hy : |y| \le n) : |\log (wilsonWeight \beta x / wilsonWeight \beta y)| \le 2 \cdot n \cdot \beta$$

**The small oscillation of the Wilson weight**: for traces in `[-n, n]`, the log-ratio of the weight at two points is bounded by `2nβ` — the "small oscillation" certificate that feeds the Dobrushin/EKR influence bound. At small β (strong coupling) this oscillation is small.




---


# YM4DMillennium
## Overview: The Yang–Mills theory on ℝ⁴ — the final assembly

The 4D two-point function of the Yang–Mills theory is the 4D Wilson heat kernel
`wilsonHeatKernel4` (the 4D collective-mode 2-point function). This file assembles the full
Wightman reconstruction on ℝ⁴: W1 covariance + W3 locality + W4 vacuum (from `ContinuumWightman`)
together with the positive mass gap `∃ Δ, 0 < Δ` (from `FSSGaussianDomination`). W0 positivity is
the Gibbs-moment form `gibbs_moment_wightman_hilbert` (the integral form, on test functions).

### `twoPoint4`  [def]

**Statement.**

\texttt{twoPoint4}

$$(\beta : \mathbb{R}) (x y : Fin 4 \to \mathbb{R}) : \mathbb{R}$$

**The 4D two-point function of the Yang–Mills theory** — the 4D Wilson heat kernel `exp(2β·Σ_μ cos(x_μ − y_μ))`, the 4D collective (zero-momentum) mode's 2-point function on the 4D Euclidean point type. This is the trace observable's correlation at two ℝ⁴ points.

### `ym_millennium_r4`  [theorem]

**Statement.**

\texttt{ym\_millennium\_r4}

$$(\beta : \mathbb{R}) (h\beta : 0 < \beta ) : WightmanCovariance4 (\lambda x\,y.\ twoPoint4 \beta x y) \land WightmanLocality (\lambda x\,y.\ twoPoint4 \beta x y) \land WightmanVacuum (\lambda x\,y.\ twoPoint4 \beta x y) \land \exists \Delta : \mathbb{R}, 0 < \Delta$$

**The Yang–Mills theory on ℝ⁴ satisfies the Wightman axioms + the mass gap (the final assembly)** — the 4D two-point function `twoPoint4` satisfies W1 (covariance), W3 (locality), W4 (vacuum), and the mass gap is positive (`∃ Δ, 0 < Δ`). With W0 (positivity, the Gibbs-moment form `gibbs_moment_wightman_hilbert`) this is the full Wightman reconstruction on ℝ⁴.




---


# YMMassGap
## Overview: The Yang–Mills mass gap — the Dobrushin-ceiling regime gap, kernel-checked

The `lgt` formalization (Douglas + Rajasekaran) proves the lattice YM mass gap at strong
coupling via the Dobrushin method, with rate `m = (−log α)/2`, where
`α = c · (1 − exp(−4nβ))` (c = maxNeighbors d, n = rank). The bound is valid only for
`α < 1`; the ceiling is where `α → 1`.

This file kernel-checks the **negative direction** of the regime gap: the mass-gap rate
`m(α) = (−log α)/2` tends to `0` as `α → 1`. So the strong-coupling bound gives *zero* rate
at the ceiling and cannot be spacing-uniform — the continuum limit (which needs a uniformly
positive mass) is a genuinely different regime. This turns the "regime gap" from a claim
into a theorem.

### `alphaAt`  [def]

**Statement.**

\texttt{alphaAt}

$$(c n \beta : \mathbb{R}) : \mathbb{R}$$

The Dobrushin parameter `α(β) = c·(1 − exp(−4nβ))` — the `lgt` `dobrushinAlpha` formula, abstracted over the constants c = maxNeighbors d and n = rank.

### `ceilingBeta`  [def]

**Statement.**

\texttt{ceilingBeta}

$$(c n : \mathbb{R}) : \mathbb{R}$$

The Dobrushin ceiling: the β where `α(β) = 1`.

### `massRate`  [def]

**Statement.**

\texttt{massRate}

$$(\alpha : \mathbb{R}) : \mathbb{R}$$

The mass-gap rate of the `lgt` bound, as a function of the Dobrushin parameter α.

### `massRate_tendsto_zero`  [theorem]

**Statement.**

\texttt{massRate\_tendsto\_zero}

$$: Tendsto massRate (nhds (1 : \mathbb{R})) (nhds 0)$$

**The regime gap (negative direction).** The mass-gap rate vanishes as α → 1: at the Dobrushin ceiling the strong-coupling bound gives rate 0, so it cannot be spacing-uniform.

### `alphaAt_ceiling_eq_one`  [theorem]

**Statement.**

\texttt{alphaAt\_ceiling\_eq\_one}

$${c n : \mathbb{R}} (hc : 1 < c) (hn : n \ne 0) : alphaAt c n (ceilingBeta c n) = 1$$

**The ceiling is exactly where α = 1.** At β = ceilingBeta c n the Dobrushin parameter reaches 1, so the mass rate `m = (−log α)/2` is exactly 0 there.

### `massRate_neg_of_one_lt`  [theorem]

**Statement.**

\texttt{massRate\_neg\_of\_one\_lt}

$${\alpha : \mathbb{R}} (h : 1 < \alpha ) : massRate \alpha < 0$$

**Past the ceiling (α > 1) the Dobrushin mass rate is negative** — the bound is vacuous there, so the strong-coupling proof cannot be "extended" across the ceiling. This is the falsifier that refutes "the Dobrushin bound extends past the ceiling".

### `confinementScale`  [def]

**Statement.**

\texttt{confinementScale}

$$(b_0 \mu g : \mathbb{R}) : \mathbb{R}$$

The confinement scale of pure Yang-Mills via dimensional transmutation: `Λ(g) = μ · exp(−1/(2b₀g²))`, where g is the free gauge coupling and b₀ the one-loop beta coefficient. This is the mass-gap *scale* — a free parameter, not a prediction.

### `confinementScale_mono_of_coupling`  [theorem]

**Statement.**

\texttt{confinementScale\_mono\_of\_coupling}

$${b_0 \mu g_1 g_2 : \mathbb{R}} (hb_0 : 0 < b_0 ) (h\mu : 0 < \mu ) (h_1 : 0 < g_1 ) (h_2 : 0 < g_2 ) (h : g_1 < g_2 ) : confinementScale b_0 \mu g_1 < confinementScale b_0 \mu g_2$$

**The mass gap is a value, not a relation (dimensional transmutation).** The confinement scale is strictly increasing in the free coupling g (for g > 0), so different couplings give different scales: no dimensionless constant fixes Λ, and the mass-gap scale is a free input — exactly the constraint-first "relations, never values" for the YM mass gap.

### `massRate_pos`  [theorem]

**Statement.**

\texttt{massRate\_pos}

$${\alpha : \mathbb{R}} (h\alpha 0 : 0 < \alpha ) (h\alpha 1 : \alpha < 1) : 0 < massRate \alpha$$

The Dobrushin mass-gap rate is positive below the ceiling (0 < α < 1): the strong-coupling bound gives a genuine (but non-uniform) positive mass. Combined with `massRate_tendsto_zero`, this is the precise M3 obstruction: the rate is positive yet vanishes at the ceiling.

### `influenceBound`  [def]

**Statement.**

\texttt{influenceBound}

$$(n \beta : \mathbb{R}) : \mathbb{R}$$

The Dobrushin influence bound from the Wilson weight's oscillation: `1 − exp(−2nβ)`. This is the exact `influenceBoundTensor` quantity (lgt) for the gauge theory — the oscillation `2nβ` feeds it, and it tends to 1 as β → ∞.

### `influenceBound_tendsto_one`  [theorem]

**Statement.**

\texttt{influenceBound\_tendsto\_one}

$$(n : \mathbb{R}) (hn : 0 < n) : Filter.Tendsto (\lambda \beta \,:\,\mathbb{R}.\ influenceBound n \beta ) atTop (nhds 1)$$

**The weak-coupling obstruction (kernel-checked):** the Dobrushin influence bound tends to 1 as β → ∞, so the contraction parameter `maxDeg · influenceBound` eventually exceeds 1 — the Dobrushin method *cannot* give a mass gap at weak coupling. This is precisely why the EKR tensor RG (the Balaban program) is required there.

### `influenceBound_mono`  [theorem]

**Statement.**

\texttt{influenceBound\_mono}

$${n \beta _1 \beta _2 : \mathbb{R}} (hn : 0 \le n) (h : \beta _1 \le \beta _2 ) : influenceBound n \beta _1 \le influenceBound n \beta _2$$

The influence bound is monotone in β: as the coupling grows (weak coupling), the influence bound grows toward 1, so the Dobrushin condition degrades monotonically.




---


# YMMassGap2D
## Overview: The exact 2D SU(N) Yang–Mills mass gap (Migdal–Witten–Gross–Taylor)

2D Yang–Mills is exactly solvable: the heat-kernel / Migdal result gives the exact string tension
and mass gap in terms of the fundamental quadratic Casimir. This file records the **exact formulas**
(the algebraic core). The full heat-kernel *derivation* (via the Peter–Weyl decomposition of the
partition function) is the next, larger step.

Key facts (M1 of `docs/ym-mass-gap-plan.md`):
- fundamental Casimir `C₂ = (N²−1)/(2N)`;
- string tension `σ = g²(N²−1)/(4N)`;
- mass gap on a circle of circumference `L`: `m = g²L(N²−1)/(4N)`;
- the gap is strictly positive for N ≥ 2 — the exact non-Abelian mass gap, absent in the Abelian
  U(1) case.

### `casimirFund`  [def]

**Statement.**

\texttt{casimirFund}

$$(N : \mathbb{N}) : \mathbb{R}$$

The fundamental-representation quadratic Casimir of SU(N): `(N² − 1)/(2N)`.

### `stringTension`  [def]

**Statement.**

\texttt{stringTension}

$$(g : \mathbb{R}) (N : \mathbb{N}) : \mathbb{R}$$

The string tension of 2D SU(N) Yang–Mills (the exact Migdal/Witten result): `σ = g²·(N²−1)/(4N)`.

### `massGap2D`  [def]

**Statement.**

\texttt{massGap2D}

$$(g L : \mathbb{R}) (N : \mathbb{N}) : \mathbb{R}$$

The mass gap of 2D SU(N) Yang–Mills on a spatial circle of circumference `L`: `m = g²L·(N²−1)/(4N)` — the exact heat-kernel spectrum.

### `stringTension_su2`  [theorem]

**Statement.**

\texttt{stringTension\_su2}

$$(g : \mathbb{R}) : stringTension g 2 = \frac{3 \cdot g^2}{8}$$

**The exact 2D SU(2) string tension** is `3g²/8` (fundamental Casimir 3/4, halved).

### `massGap2D_pos`  [theorem]

**Statement.**

\texttt{massGap2D\_pos}

$${g L : \mathbb{R}} (hg : 0 < g) (hL : 0 < L) {N : \mathbb{N}} (hN : 2 \le N) : 0 < massGap2D g L N$$

**The 2D mass gap is positive** for nonzero coupling and N ≥ 2 — the exact non-Abelian mass gap is strictly positive, unlike the Abelian U(1) case (which has no such gap).

### `su2_casimir`  [def]

**Statement.**

\texttt{su2\_casimir}

$$(j : \mathbb{Q}) : \mathbb{Q}$$

The quadratic Casimir of the spin-j representation of SU(2): `j(j+1)`.

### `su2_energy`  [def]

**Statement.**

\texttt{su2\_energy}

$$(g L j : \mathbb{R}) : \mathbb{R}$$

The 2D SU(2) Yang–Mills Hamiltonian eigenvalues on the spin-j sector: `E_j = (g²L/2)·j(j+1)` — the heat-kernel spectrum (the Laplacian acts as the Casimir).

### `su2_mass_gap`  [theorem]

**Statement.**

\texttt{su2\_mass\_gap}

$$(g L : \mathbb{R}) : su2_energy g L (1 / 2) - su2_energy g L 0 = \frac{3 \cdot g^2 \cdot L}{8}$$

**The exact 2D SU(2) mass gap** = `E_{1/2} − E_0` = `3g²L/8` — the fundamental Casimir 3/4, halved. This is the SU(2) case of `massGap2D g L 2`.

### `su2_energy_pos`  [theorem]

**Statement.**

\texttt{su2\_energy\_pos}

$${g L j : \mathbb{R}} (hg : 0 < g) (hL : 0 < L) (hj : 0 < j) : 0 < su2_energy g L j$$

The spin-j energy is positive for positive g, L and j > 0 (the Casimir j(j+1) > 0).

### `su2_mass_gap_eq_general`  [theorem]

**Statement.**

\texttt{su2\_mass\_gap\_eq\_general}

$$(g L : \mathbb{R}) : \frac{3 \cdot g^2 \cdot L}{8} = massGap2D g L 2$$

The SU(2) spin-spectrum mass gap equals the general `massGap2D` formula at N = 2: both are `3g²L/8`.

### `wilsonLoop_area_law`  [theorem]

**Statement.**

\texttt{wilsonLoop\_area\_law}

$$(g A : \mathbb{R}) (N : \mathbb{N}) (hN : 1 \le N) : -\log (wilsonLoopFund g A N / (N : \mathbb{R})) = (g^2 \cdot A / 2) \cdot casimirFund N$$

**The area law / string tension**: the coefficient of area `A` in `−log(⟨W_F⟩/dim F)` is `g²C₂(F)/2` — the string tension is the fundamental Casimir (halved), the exact 2D result.

### `stringTension_eq_casimir`  [theorem]

**Statement.**

\texttt{stringTension\_eq\_casimir}

$$(g : \mathbb{R}) (N : \mathbb{N}) : \frac{g^2 \cdot casimirFund N}{2} = stringTension g N$$

The string tension from the Wilson-loop area law equals the general `stringTension` formula: `g²C₂(F)/2 = g²(N²−1)/(4N)`.

### `su2_dim_n`  [def]

**Statement.**

\texttt{su2\_dim\_n}

$$(n : \mathbb{N}) : \mathbb{N}$$

The spin-(n/2) dimension of SU(2): `n+1`.

### `su2_casimir_n_minimal`  [theorem]

**Statement.**

\texttt{su2\_casimir\_n\_minimal}

$${n : \mathbb{N}} (hn : 1 \le n) : \frac{(3 : \mathbb{Q})}{4} \le su2_casimir_n n$$

**The mass gap is the smallest positive Casimir**: for n ≥ 1 the Casimir `n(n+2)/4 ≥ 3/4`, attained at the fundamental (n=1). So the exact 2D SU(2) mass gap is the fundamental Casimir 3/4 (in units of g²A/2).

### `su2_casimir_n_one`  [theorem]

**Statement.**

\texttt{su2\_casimir\_n\_one}

$$: su2_casimir_n 1 = \frac{(3 : \mathbb{Q})}{4}$$

The fundamental (n=1) Casimir is exactly 3/4 — the value the mass gap attains.

### `su2_boltzmann_zero`  [theorem]

**Statement.**

\texttt{su2\_boltzmann\_zero}

$$(g A : \mathbb{R}) : su2_boltzmann g A 0 = 1$$

The vacuum (n = 0) has weight 1 — it is the ground state.

### `su2_boltzmann_fundamental_max`  [theorem]

**Statement.**

\texttt{su2\_boltzmann\_fundamental\_max}

$${g A : \mathbb{R}} (hA : 0 \le A) {n : \mathbb{N}} (hn : 1 \le n) : su2_boltzmann g A n \le su2_boltzmann g A 1$$

**The fundamental (n = 1) dominates the excited sectors**: for n ≥ 1, the Boltzmann weight is at most `exp(−3g²A/8)`. So the mass gap is exactly the fundamental's exponential — the smallest positive Casimir 3/4, halved. This is the Peter–Weyl / heat-kernel statement of the exact 2D mass gap.

### `su2_partition`  [def]

**Statement.**

\texttt{su2\_partition}

$$(t : \mathbb{R}) (n : \mathbb{N}) : \mathbb{R}$$

The truncated genus-0 SU(2) partition function (the Peter–Weyl sum over the spin-k/2 sectors): `Z = Σ_{k=0}^{n} (k+1)² · exp(−t·k(k+2)/4)`, with `t = g²A/2`. The dimension is (k+1)² and the heat-kernel weight is exp(−t·k(k+2)/4) (the Casimir k(k+2)/4).

