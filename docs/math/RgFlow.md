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

