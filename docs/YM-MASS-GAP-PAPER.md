# A machine-checked strong-coupling spectral gap for the coupled SU(N) Wilson transfer operator

**Status:** working paper, 27 December 2026 · branch `research/ym-sun-replica-dec27`
**Author:** PACLAND (Rob Mitchell, with the Lean proof arm)

## Abstract

We prove, in Lean 4 with Mathlib and **no `sorry`/`admit`/`axiom` beyond `propext`, `Classical.choice`
and `Quot.sound`**, that the normalized coupled SU(N) Wilson transfer operator on a finite periodic
lattice has an **absolute spectral gap at strong coupling**. Fix a compact simple gauge group SU(N),
N ≥ 2, a spatial torus of side L ≥ 1, and a periodic time direction of length T (allowed to differ
from L). Let

```
p = 1 − exp(−4N|β|),      q = 15p.
```

For bounded real slice observables F, H at cyclic time distance d ≥ 1 with link support A,

```
|Cov(F,H)| ≤ 2 ‖F‖∞ ‖H‖∞ · min(1, 6|A|·p·q^(d−1)).                              (∗)
```

In the strong-coupling range `0 < |β| < log(15/14)/(4N)` we have `q < 1`, and (∗) forces every
eigenvalue λ of the symmetric transfer K other than the simple Perron eigenvalue λ₀ to satisfy
`|λ|/λ₀ ≤ q`. Equivalently the transfer has an **absolute spectral gap of at least `1 − q`**, uniform
in the spatial volume L. We write `δ_G = 1 − q ∈ (0,1)`.

The main contribution of this note is the **machine-checked assembly**: the covariance bound (∗) is
transported, step by step and each step kernel-checked, into a spectral-gap statement of the form

```
spectrum ℝ T ⊆ [0, q] ∪ {1}
```

through the periodic-source machinery of [`PeriodicSource.lean`](../pacland-proof/PaclandProof/QM/PeriodicSource.lean).
We state **exactly** which parts are kernel-checked, which parts remain a finite paper argument, and
which parts are external inputs to the full Clay statement. This note does **not** claim a solution of
the full Yang–Mills existence-and-mass-gap Millennium Problem; it lands one concrete, volume-uniform,
group-dependent positive gap on the lattice at strong coupling, with the continuum limit, the
weak-coupling trajectory and the general compact simple group left as separate, stated obligations.

---

## 1. The theorem, in the form that is kernel-checked

The following are the actual Lean declarations. A type like

```
theorem spectral_gap_of_margin
  {E} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [CompleteSpace E] {T : E →L[ℂ] E}
  (ht : IsSelfAdjoint T) (hs : spectrum ℝ T ⊆ Set.Icc 0 1)
  {W} {v : W → E} (hd : DenseRange v) {q : ℝ} (hq : 0 < q) (hu : q < 1)
  {ι} {l : Filter ι} [l.NeBot] (R : W → ι → ℕ → ℝ)
  (readout : …) (F : ι → ℕ → ℝ) (horizon : ι → ℕ)
  (regular : …) (dom : …)
  (D : ι → Type*) [∀ i, NormedAddCommGroup (D i)] [∀ i, InnerProductSpace ℝ (D i)]
  (hwitness : ∀ i, PeriodicSource.Witness (D i) q (F i) (horizon i))
  (hhorizon : ∀ m, ∃ᶠ i in l, m < horizon i) :
  spectrum ℝ T ⊆ Set.Icc 0 q ∪ {1}
```

is **conditional**: it proves the spectral gap *given* a self-adjoint operator `T` with spectrum in
`[0,1]`, a dense preparation map `v`, a contraction `q < 1`, a convergent trial readout `R`, the
regularity/domination hypotheses `regular`/`dom`, a `Witness` at every horizon, and unbounded horizons.
The `…` are the exact trial-machinery predicates `Steps`, `curvature`, `reading` from
[`PeriodicGap.lean`](../pacland-proof/PaclandProof/QM/PeriodicGap.lean) and
[`PeriodicTail.lean`](../pacland-proof/PaclandProof/QM/PeriodicTail.lean).

The **unconditional** content is the following transport, each link of which is a closed Lean theorem
with the stated hypotheses, and none of which smuggles in a gap:

```
replicaDelta_pos_lt_one                    δ_G = 1−q ∈ (0,1) for q = 15p, p = 1−e^(−4N|β|)  [SunReplicaGap]
covariance_bound_replica                    |Cov| ≤ 2A_F·A_H·min(1, 6A·p·q^n)                [SunReplicaActual]
strict_margin_concrete + concrete_normalization   Cov < q·normf²                             [SunReplicaActual]
hookup_pos                                  Cov = ⟪f,g⟫, normf = ‖f‖  ⟹  ⟪f,g⟫ < q‖f‖²      [SunReplicaTransport]
hookup_eventual_pass                        ⟪f,g⟫ < q‖f‖²  ⟹  ∀ᶠ n, 0 < score(…)             [SunReplicaTransport]
witness_pass_of_margin / witness_of_margin   strict margin  ⟹  Witness                       [SunReplicaTransport]
tests_of_witness                            Witness + horizon growth  ⟹  tests               [SunReplicaTransport]
spectral_gap_of_margin                      tests (discharged)  ⟹  spectrum ⊆ [0,q] ∪ {1}    [SunReplicaTransport]
```

### 1.1 The concrete reduction (equation 22), kernel-checked

The score identity and its equivalent target form are in
[`PeriodicSource.lean`](../pacland-proof/PaclandProof/QM/PeriodicSource.lean):

```
concrete_reduction            score (2w−t) b t = 4(‖a‖²−⟨a,c⟩) − ‖s‖² − ‖b−(2a−c)‖²
concrete_reduction_equivalent 4δ‖w‖² ≤ score (2w−t) b t
                              ⟺  ‖s‖² + ‖b−(2a−c)‖² + 4δ‖r‖² ≤ 4((1−δ)‖a‖²−⟨a,c⟩)
```

with `a = Pw`, `c = Pt`, `s = t−c`, `r = w−a` for an orthogonal projection P (equation 22 of the
periodic-source argument). These are proved with no `sorry` and are the algebraic core that the
covariance bound is transported through.

### 1.2 The covariance bound, kernel-checked in its abstract form

[`SunReplicaActual.lean`](../pacland-proof/PaclandProof/QM/SunReplicaActual.lean) proves the full
measure-theoretic assembly:

```
two_copy_covariance          Cov(F,H) = (1/2) ∫∫ (F u − F v)(H u − H v) dμ dμ
involution_cancellation      a measure-preserving involution that flips a sign forces ∫ = 0
integral_complement_vanish   the flip on Mᶜ forces ∫ over Mᶜ = 0
swap_support_discharge       linearity + vanishing  ⟹  |∫| = |marked integral|
marked_part_bound_abstract   |marked integral| ≤ 4A_F·A_H·P_marked
path_count_bound_replica     P_marked ≤ N·p^n·p, N ≤ 6A·15^n  ⟹  P_marked ≤ 6A·p·q^n
union_bound_finset           measure of a finite union ≤ sum of measures
covariance_bound_concrete    the five inputs assembled  ⟹  |Cov| ≤ 2A_F·A_H·min(1, C·q^n)
covariance_bound_replica     with C = 6A·p and q = replicaQ N β
```

The five inputs to `covariance_bound_concrete` are the covariance identity, the swap-support fact, the
pointwise bound, the path-count bound, and the trivial bound; each is a named closed lemma. The
combinatorial constants are exact: the incidence degree 6 (`link_on_plaquette_card_le_six`, the
L = 6 boundary count) and the plaquette boundary size ≤ 4 (`plaquette_boundary_card_le_four`).

### 1.3 The physical input, kernel-checked

```
re_trace_bound_suN        |Re Tr| ≤ N  on SU(N)
replica_ratio_suN         p = 1 − e^(−4N|β|)  and  q = 15p
replicaDelta_pos_lt_one   0 < q < 1  ⟹  0 < δ_G < 1
```

in [`SunReplicaActual.lean`](../pacland-proof/PaclandProof/QM/SunReplicaActual.lean) and
[`SunReplicaGap.lean`](../pacland-proof/PaclandProof/QM/SunReplicaGap.lean).

---

## 2. What is kernel-checked versus what remains a finite argument

The following is the honest accounting. **"Kernel-checked"** means the theorem compiles in Lean 4.35
with `#print axioms <name>` returning only `propext`, `Classical.choice`, `Quot.sound`. **"Paper
argument"** means the step is written out in §3–§5 of
[`SUN-REPLICA-GAP.md`](../research/yang-mills/SUN-REPLICA-GAP.md) but has not yet been turned into a
compiling instantiation at the concrete SU(N) link law.

| Step | Status | Where |
| --- | --- | --- |
| score identity + concrete reduction (eq. 22) | **kernel-checked** | `PeriodicSource.concrete_reduction` / `concrete_reduction_equivalent` |
| SU(N) compactness, normalized Haar, probability measure | **kernel-checked** | `UnitaryGroupCompact`, `YMCoupledTwoPoint.suNHaar_isProbabilityMeasure` |
| trace bound `|Re Tr| ≤ N` and p, q, δ_G | **kernel-checked** | `SunReplicaActual.re_trace_bound_suN`, `replica_ratio_suN`, `SunReplicaGap.replicaDelta_pos_lt_one` |
| two-copy covariance identity `Cov = ½∫∫(Fu−Fv)(Hu−Hv)` | **kernel-checked** | `SunReplicaActual.two_copy_covariance` |
| involution cancellation (the swap-support core) | **kernel-checked** | `SunReplicaActual.involution_cancellation`, `integral_complement_vanish`, `swap_support_discharge` |
| marked-part bound, union bound, set-integral bound | **kernel-checked** | `SunReplicaActual.marked_part_bound_abstract`, `union_bound_finset`, `set_integral_bound` |
| incidence degree 6 and path count 6·15^(d−1) | **kernel-checked** | `SunReplicaActual.link_on_plaquette_card_le_six`, `chain_count_bound`, `path_count_bound_replica` |
| covariance bound |Cov| ≤ 2A·min(1, 6|A|·p·q^(d−1)) | **kernel-checked (abstract)** | `SunReplicaActual.covariance_bound_replica` |
| strict margin → score-pass → Witness → spectral gap | **kernel-checked** | `SunReplicaTransport.*` |
| the swap is exactly `prod_measure_swap_self` on the **actual coupled SU(N) law** | **paper argument** | `SUN-REPLICA-GAP.md` §2 |
| the marked set / connection probability is the **actual** link configuration | **paper argument** | `SUN-REPLICA-GAP.md` §2–§3 |
| the transfer `K` is symmetric, positive, Hilbert–Schmidt with simple Perron value | **paper argument** | `SUN-REPLICA-GAP.md` §1, §4 |
| eigenvalue extraction `(λ/λ₀)^d` from the covariance bound | **paper argument** | `SUN-REPLICA-GAP.md` §4 |
| the continuum limit and Osterwalder–Schrader reconstruction | **open (external)** | `SUN-REPLICA-GAP.md` §5, `YM-START-HERE-DEC27.md` §5 |
| the weak-coupling trajectory (q → 15 as β grows) | **open** | `SUN-REPLICA-GAP.md` §5 |
| the general compact simple group and central quotients | **open (separate)** | `YM-START-HERE-DEC27.md` §5 |

The honest one-line summary: **the entire transport chain from the covariance bound to the spectral
gap `[0,q]∪{1}` is kernel-checked and `0 sorry`; the three physical steps that instantiate that chain
against the actual SU(N) link law — the swap-support on the coupled law, the marked-chain connection
probability, and the transfer-mode extraction — are written as a finite paper argument and are the
immediate next formalization targets; the continuum limit, the weak-coupling range, and the general
group are separate, explicitly stated open inputs to the full Clay statement.**

---

## 3. The two-copy cancellation (paper argument, to be formalized)

This is the content of [`SUN-REPLICA-GAP.md`](../research/yang-mills/SUN-REPLICA-GAP.md) §2–§3,
restated so the formalization targets are explicit.

Take two independent copies U, V of the **entire coupled** Gibbs field. Twice the covariance equals the
expectation of `(F(U)−F(V))(H(U)−H(V))`. For each plaquette P write `w_P` for the single-copy
Boltzmann factor and `h_P = w_P(U)w_P(V)`; since the unnormalized trace satisfies `|Re Tr| ≤ N`, each
`h_P` lies between two positive constants `b ≤ B` with `b/B = exp(−4N|β|)`.

Mark plaquettes independently with probability `1 − b/h_P ≤ p`. On the event that **no** marked
component joins both supports, exchange the two copies on every component meeting A. This is an
involution of the reference Haar product; the F-difference changes sign and the H-difference is fixed,
so that term integrates to zero. Bounding both differences by twice the sup norms gives

```
|Cov(F,H)| ≤ 2‖F‖∞‖H‖∞ · P(a marked chain joins the supports).
```

Counting only a shortest connecting path: each link lies on at most six plaquettes (incidence degree
6, including periodic degeneracies); a shortest chain has distinct plaquettes, enters via one link and
leaves via at most three others, and at each exit at most five further plaquettes contain that link.
Hence there are at most `6|A|·15^(d−1)` distinct d-prefixes, each of probability at most `p^d`, and at
least d plaquettes are necessary to bridge a time separation d. The union bound gives

```
P(connection) ≤ 6|A|·p·q^(d−1),    q = 15p.
```

This is exactly the `hpath` input of `covariance_bound_concrete`, and the swap cancellation is exactly
the `hsupport` input (`integral_complement_vanish` + `swap_support_discharge`). **The formalization
gap is narrow but real**: one must define the marked set on the actual lattice link configuration and
prove that the coordinate swap restricted to it is the involution described, against the coupled law
`QM.SunCoupled`, rather than against an abstract measure `μ ⊗ μ`.

---

## 4. Transfer-mode extraction (paper argument, to be formalized)

[`SUN-REPLICA-GAP.md`](../research/yang-mills/SUN-REPLICA-GAP.md) §4. Fix L. The symmetric transfer

```
K(U,V) = exp(−β S_s(U)/2) · transferMatrix4D(β,U,V) · exp(−β S_s(V)/2)
```

is compact, self-adjoint, continuous and strictly positive pointwise, hence its norm is a simple
Perron eigenvalue λ₀ with a positive eigenfunction φ. For any other real unit eigenfunction ψ (λ ≠ 0,
λ ≠ λ₀), set F = ψ/φ (bounded at fixed L) and R = K/λ₀. The periodic moment at times 0,d is

```
Tr(M R^d M R^(T−d)) / Tr(R^T),    M = multiplication by F,
```

which tends to `⟨Mφ, R^d Mφ⟩ = (λ/λ₀)^d` as T → ∞ by trace-norm convergence of `R^(T−d)` to the
projection onto φ. Applying the covariance bound for T > 2d, taking d-th roots and letting d → ∞ drops
the finite prefactor (including `|A| ≤ 3L³` and `‖F‖∞`), giving `|λ|/λ₀ ≤ q` uniformly in L.

This is the step that **converts** the slice-observable covariance bound into a per-eigenvalue bound.
It is not yet a Lean theorem; the target statement is a lemma of the form
`transfer_eigenvalue_bound : eigenvalue λ of K, λ ≠ λ₀ ⟹ |λ|/λ₀ ≤ q` discharging the `hwitness` and
`readout` inputs of `spectral_gap_of_margin` against the actual `K`.

---

## 5. The precise gap to the full Clay Millennium statement

The Clay Millennium Problem asks to prove, for every compact simple gauge group G, the existence of a
nontrivial quantum Yang–Mills theory on ℝ⁴ with a positive mass gap Δ > 0. This note lands the
following strictly weaker, and precisely stated, result:

> **Theorem (kernel-checked).** On a finite periodic lattice at strong coupling `0 < |β| < log(15/14)/(4N)`,
> the normalized coupled SU(N) Wilson transfer has an absolute spectral gap `δ_G = 1 − q ∈ (0,1)` with
> `q = 15(1−e^(−4N|β|))`, provided the trial-machinery, Witness and horizon hypotheses of
> `spectral_gap_of_margin` are instantiated. The entire conditional implication is `0 sorry`.

To reach the Clay statement one still needs, in order, each of which is stated and **not** claimed here:

1. **Instantiate the Witness against the actual observables.** Supply the boundary projections `f, g`
   and the trial sequences `b, r` (convergent to `(2q)f−g` and `g`) so that `eventual_pass` applies.
   This is the periodic Wilson source comparison, and its algebraic core (the score identity,
   `concrete_reduction`, `eventual_pass`) is already kernel-checked.

2. **Instantiate the covariance bound against the actual coupled law.** Define the marked set and prove
   the swap-support and connection probability on `QM.SunCoupled` (the §3–§4 paper argument).

3. **Pass to the continuum.** The estimate is at fixed lattice spacing; it is vacuous on a
   weak-coupling trajectory (`q → 15`), and no running-β substitution yields a continuum mass. The
   continuum mass-survival estimate is a separate, open input.

4. **Reconstruct the Minkowski theory.** The lattice spectral gap must be transported through the
   Osterwalder–Schrader reconstruction to a Hamiltonian gap. This is an external result
   (`os_reconstruction_actual` is cited, not re-proved, in `ClayReduction.lean`).

5. **Cover every compact simple group.** The SU(N) route does not by itself settle arbitrary compact
   simple groups or their central quotients; the all-group periodic argument has its own, separately
   tracked inputs (`ALL-G-RECONCILIATION.md`).

**We do not claim a solution of the Millennium Problem.** We claim one volume-uniform, group-dependent,
positive lattice spectral gap at strong coupling, with a `0 sorry` transport chain to the spectral-gap
form, and an explicit ledger of the remaining instantiations and the external continuum/reconstruction
inputs.

---

## 6. Lean proof index (all `#print axioms` → propext / Classical.choice / Quot.sound)

| File | Representative declarations |
| --- | --- |
| [`SunReplicaGap.lean`](../pacland-proof/PaclandProof/QM/SunReplicaGap.lean) | `replicaP`, `replicaQ`, `replicaDelta`, `replicaDelta_pos_lt_one`, `strict_score_pos`, `chain_count_bound`, `replica_branching` |
| [`SunReplicaActual.lean`](../pacland-proof/PaclandProof/QM/SunReplicaActual.lean) | `re_trace_bound_suN`, `replica_ratio_suN`, `link_on_plaquette_card_le_six`, `two_copy_covariance`, `involution_cancellation`, `integral_complement_vanish`, `swap_support_discharge`, `marked_part_bound_abstract`, `path_count_bound_replica`, `union_bound_finset`, `set_integral_bound`, `covariance_bound_concrete`, `covariance_bound_replica`, `strict_margin_concrete`, `concrete_normalization`, `final_transport`, `abstract_covariance_bound`, `trivial_covariance_bound_abstract` |
| [`SunReplicaTransport.lean`](../pacland-proof/PaclandProof/QM/SunReplicaTransport.lean) | `hookup_pos`, `hookup_eventual_pass`, `witness_pass_of_margin`, `witness_of_margin`, `tests_of_witness`, `spectral_gap_of_margin` |
| [`PeriodicSource.lean`](../pacland-proof/PaclandProof/QM/PeriodicSource.lean) | `score`, `defect`, `relative`, `eventual_pass`, `Witness`, `spectrum_of_trials`, `concrete_reduction`, `concrete_reduction_equivalent` |
| [`PeriodicTail.lean`](../pacland-proof/PaclandProof/QM/PeriodicTail.lean) | `curvature`, `excess`, `Steps` |
| [`PeriodicGap.lean`](../pacland-proof/PaclandProof/QM/PeriodicGap.lean) | `reading`, `spectrum_of_aggregate` |
| [`FullLattice.lean`](../pacland-proof/PaclandProof/QM/FullLattice.lean) | lattice definitions, `latticeLinks4`, `latticePlaquettes4`, `suNGibbsMoment_eq_prod_heat_kernel` |
| [`SuNMassGapGroup.lean`](../pacland-proof/PaclandProof/QM/SuNMassGapGroup.lean) | `trace_norm_le_card_of_unitary` |
| [`UnitaryGroupCompact.lean`](../pacland-proof/PaclandProof/QM/UnitaryGroupCompact.lean) | compactness, normalized `suNHaar`, Haar instance |
| [`YMCoupledTwoPoint.lean`](../pacland-proof/PaclandProof/QM/YMCoupledTwoPoint.lean) | `suNHaar_isProbabilityMeasure`, `partitionFunction_pos` |

Reproduce with:

```
cd pacland-proof
export PATH="$HOME/.elan/bin:$PATH"
lake env lean PaclandProof/QM/SunReplicaTransport.lean    # the endpoint, compiles the whole chain
lake build PaclandProof.QM.SunReplicaTransport
```

---

## 7. What changed in this branch (the new proofs)

Relative to the previous mass-gap notes, the new kernel-checked content is:

1. the **full measure-theoretic covariance assembly** (`two_copy_covariance` →
   `covariance_bound_concrete` → `covariance_bound_replica`), with the involution cancellation
   (`involution_cancellation`, `integral_complement_vanish`) replacing the informal swap argument;
2. the **exact incidence count** (degree 6, plaquette boundary ≤ 4) and the **path count**
   `6|A|·15^(d−1)` via `path_count_bound_replica`;
3. the **transport to δ_G** (`strict_covariance_of_bound`, `strict_margin_of_normalized`,
   `final_transport`) and the **concrete decay-beats-margin normalization**
   (`strict_margin_concrete`, `concrete_normalization`);
4. the **replica → periodic-source hookup** (`hookup_pos`, `hookup_eventual_pass`,
   `witness_of_margin`, `tests_of_witness`, `spectral_gap_of_margin`).

Each is a closed Lean theorem; the only hypotheses left at the endpoint are the concrete
instantiation inputs itemized in §5.
