# Dependency graph of the final spectral machinery — 28 December 2026

Expanded hypotheses of the two entry theorems, with the single physical witness each node needs and
the search status. This is the working reconciliation artifact; it is not a completion claim.

## The entry theorems

- `QM.PeriodicGap.spectrum_of_five (T) (ht : IsSelfAdjoint T) (hs : spectrum ⊆ [0,1]) (hd : DenseRange v)
  (hq : 0<q) (hu : q<1) (h : ∀ w, 0 ≤ margin q (reading T (v w))) : spectrum ⊆ [0,q] ∪ {1}`
  — **the core**: a positive five-reading margin on a dense preparation family is sufficient.
- `QM.PeriodicGap.spectrum_of_ordered_five (… readout : returns converge to reading)
  (compare : ∀ w ε>0, ∀ᶠ i, −ε ≤ margin q (R w i)) : spectrum ⊆ [0,q] ∪ {1}`
  — relaxes the margin to *eventual* positivity on the actual convergent returns.
- `QM.PeriodicTail.spectrum_of_aggregate (… readout, regular : Steps q (F) ∧ F 0 ≤ 1,
  dom : curvature ≤ K·F, late : ∀ᶠ i, m < horizon i ∧ excess q (F i) (horizon i) ≤ 0) : spectrum ⊆ [0,q] ∪ {1}`
  — discharges `compare` from finite-horizon data via `finite_margin` (bound `−(4qK) ≤ N·margin`).

## The graph

```
spectrum ℝ T ⊆ [0,q] ∪ {1}                        (the physical mass gap on the reconstructed theory)
  ▲
  │ spectrum_of_five / spectrum_of_ordered_five / spectrum_of_aggregate   [PeriodicGap, PeriodicTail]
  │   hypotheses: ht, hs, hd (dense preparations), 0<q<1, readout, (regular, dom, late)
  │
  │  THE WITNESS (single physical input):
  │    ∀ dense w,  0 ≤ margin q (reading T (v w))            [margin = 4(1−z)²(q−z)(1−qz)]
  ▲
  │  five_of_spectrum (converse) + Round 18 moment equivalence:
  │    margin ≥ 0  ⟺  F_v(n+1) ≤ q F_v(n)  ∀n,   F_v(n) = ⟨v, Tⁿ(I−T)² v⟩
  ▲
  │  transfer_certificate_eigenvalue_gap [TransferCertificateMatrix]:
  │    D = I−T,  c⟨v,Dv⟩ ≤ ⟨v,D²v⟩  ⟹  spectrum D ⊆ {0} ∪ [c,∞)   (c = 1−q)
  ▲
  │  ★ THE KEY UNPROVED WITNESS — the physical Wilson→heat comparison (Round 9):
  │    D_W ≥ r(a) · U* D_heat U   on the physical vacuum complement,
  │    U an isometry mapping (vacuum complement) → (Haar mean-zero space),
  │    with  r(a)·b(t(a))·δ ≥ 1 − exp(−aM)   (δ = arithmetic/heat gap, b = heat lower bound)
  ▲
  │  the coupled SU(N) Wilson transfer estimate:
  │    (i)  SUN-REPLICA-GAP covariance bound  |Cov| ≤ 2A·min(1, 6|A|·p·q^(d−1))  [SunReplicaActual]
  │    (ii) heat-kernel Casimir gap  casimirFund N = (N²−1)/(2N)  [SpectralIdentification]
  │    (iii) arithmetic/Ramanujan δ_q = (√q−1)²/(q+1)  [HeckeCoercivity, conditional]
```

## Node status

| Node | Statement | Witness found? | Status |
| --- | --- | --- | --- |
| N1 spectrum ⊆ [0,q]∪{1} | the target | — | assembled by the theorems above |
| N2 the margin | `0 ≤ margin q (reading T (v w))` dense | — | **the single physical input** |
| N3 moment decay | `F_v(n+1) ≤ q F_v(n)` | Round 18 | equivalent to N2 |
| N4 transfer certificate | `c⟨v,Dv⟩ ≤ ⟨v,D²v⟩` | `transfer_certificate_eigenvalue_gap` | exists (PSD L = D) |
| N5 physical Wilson→heat comparison | `D_W ≥ r(a) U* D_heat U` | **NOT FOUND** | ★ the open obligation |
| N6 coupled Wilson estimate | covariance bound / Casimir / Ramanujan | `SunReplicaActual`, `SpectralIdentification`, `HeckeCoercivity` | exists (partial) |

## The single open obligation (N5)

For the **actual interacting Wilson Gibbs transfer** `T_W` and the **heat-kernel transfer** `T_heat`,
there must be a certified form comparison

```
⟨f, (I − T_W) f⟩ ≥ r(a) · ⟨U f, (I − T_heat) (U f)⟩
```

for a fixed physical time tick and an isometry `U` that carries the vacuum complement into the Haar
mean-zero sector, with the constant `r(a)·b(t(a))·δ ≥ 1 − e^(−aM)`. No such comparison is currently
discharged in the tower: `YMClayComplete.lean` does **not** invoke `SunReplicaTransport` (its spectral
conjunct is the scalar `anyG_spectral_gap`, its W2 is a constant energy function), and the
`HMachineryAssembly` heat comparison uses the wrong modewise form (min of totals vs sum of minima,
counterexample c=(0,4), k=1, w=(½,½) → 1 vs 2).

**Required to close N5** (in order): (a) fix the heat assembly to the modewise form `B = min(kC, 2I)`;
(b) supply the isometry `U` (the Gibbs ground-state conjugation) and prove it carries the vacuum
complement into the Haar mean-zero space; (c) prove the Dirichlet inequality is preserved (or bounded)
under that conjugation; (d) match the physical clock `r(a)·b(t(a))·δ ≥ 1 − e^(−aM)`.

This is the reconciliation target. It is a composition of existing results, not a new independent
route; but it is **not yet discharged**, and the final paper must not be written until it is.

## Round-1 search result — the witnesses for N5

Searched the tower for the pieces of the physical comparison `D_W ≥ r(a)·U* D_heat U`.

**Exists (single-direction heat-kernel transfer):**
- `TransferFactorization.wilsonNormalizedTransfer` — the normalized heat-kernel transfer `wilsonKernel/rowSum`
  on one torus direction (the ground-state/Perron normalization by the constant row sum).
- `wilsonNormalizedTransfer_strict_gap` — strict gap `< 1` for non-constant eigenvectors
  (Perron–Frobenius/Jentzsch via `strict_gap_of_mixing`), `wilsonNormalizedTransfer_posSemidef` — PSD.
- `FullLattice.suNGibbsMoment_eq_prod_heat_kernel` — the coupled SU(N) moment = product heat-kernel integral
  (the measure→kernel reduction, `YM4DMillennium.gibbs_twoPoint_reduces_to_heat_kernel_product`).

**Exists (the actual operator endpoint, conditional):**
- `SunReplicaTransport.spectral_gap_of_margin : spectrum ℝ T ⊆ [0,q] ∪ {1}` — the preferred actual-operator
  endpoint, conditional on self-adjointness, dense readouts, `Steps`, `dom`, `Witness` and late horizons.

**Not found (the two missing links):**
1. **The isometry `U` on the full coupled law.** The ground-state conjugation is a *unitary* for the
   single-direction torus (`wilsonNormalizedTransfer`), but there is no theorem carrying the vacuum
   complement of the **full coupled SU(N) (aℤ)⁴ Wilson transfer** into the Haar mean-zero sector by an
   isometry `U`. `suN_transfer_spectral_gap` is `rfl` (definitional) + a scalar single-plaquette gap,
   and `suN_wightman_reconstruction` uses the constant energy function `(n)²` (gap 1) — both scaffolds.
2. **The Dirichlet bound under `U`.** `⟨f,(I−T_W)f⟩ ≥ r(a)·⟨Uf,(I−T_heat)(Uf)⟩` with the clock
   `r(a)·b(t(a))·δ ≥ 1 − e^(−aM)` is not proved. Round 9: *"exact Gibbs ground-state conjugation is
   unitary but does not preserve Dirichlet inequalities without proof."*

**Conclusion.** Two complementary routes reach the same spectral-gap conclusion:
- the **replica route** `SunReplicaTransport.spectral_gap_of_margin` (needs the concrete Witness +
  marked-set + horizon on the actual coupled law), and
- the **heat route** `D_W ≥ r(a) U* D_heat U` (needs the isometry `U` + the Dirichlet bound).

Neither is discharged. The single smallest new result for the heat route is: *the ground-state
conjugation isometry `U` on the full coupled law, plus the quantitative Dirichlet bound
`⟨f,(I−T_W)f⟩ ≥ r(a)·⟨Uf,(I−T_heat)(Uf)⟩`*. For the replica route it is: *the concrete `Witness` and
marked-set on `QM.SunCoupled`, and the horizon growth*. These are the two reconciliation targets; the
final paper is not written until one is closed and reverse-audited.

## Round-2 finding — the `feat/ym-hdom-bridge` branch resolves the modewise form, leaving 3 named obligations

Inspected `feat/ym-hdom-bridge` (5 ahead / 2 behind main). It adds the **modewise heat domination fix**
and the **H-machinery assembly**, which PR #811 Round 9 called for:

- `HeatTransferDomination.heat_transfer_domination_spectral` — the heat semigroup `I − exp(−tC)` dominates
  `b(t)·min(kC, 2)` in form sense, **per eigenspace** (the correct modewise form, NOT `min(k·sum, 2·sum)`).
  This is the `hH` input, now proved.
- `HeatTransferDomination.heat_transfer_domination_operator` — `hH` + `hL` ⟹ `b·E_L ≤ E_H`.
- `HMachineryAssembly.h_machinery_mass_gap` — composes `hH` + `hL` + `hcoer` into
  `Poincare μ Γ_H (1/(κ·c_q))`, the physical mass gap `κ·c_q`, `c_q = (√q−1)²/(q+1)`.

The three remaining obligations are now **explicit named hypotheses**:

| obligation | statement | status |
| --- | --- | --- |
| `hL` | the Bourgain–Gamburd arithmetic expansion `E_a ≤ min(k·E_C, 2·norm²)` | **cited** (external JEMS 2012), not proved |
| `hcoer` | the Ramanujan expander Poincaré `c_q·Var ≤ E_a` | **cited**, not proved |
| `volumeUniform m_lattice` (A1) | the volume-uniform thermodynamic limit of the lattice mass (the physical Wilson→heat attachment) | **open** — the single physical obligation |

So N5 splits into: the modewise form (now FIXED on `feat/ym-hdom-bridge`) and the physical discharge
`volumeUniform m_lattice` (A1), plus two cited arithmetic inputs. The next reconciliation step is to
discharge A1 from the existing tower (search `HeatTransferDomination`/`TransferFactorization`/the replica
route for the volume-uniform lattice mass), or to record its exact un-proved statement.

## Round-2b — A1 (`volumeUniform m_lattice`) is NOT discharged; the "volume-uniform" gap is scalar

Checked the A1 witnesses. `SuNMassGapGroup.suN_single_plaquette_gap_volume_uniform` proves
`∃ Δ, 0 < Δ ∧ ∀ V, Δ ≤ 1 − a_adj/a_0` where the RHS is the **single-plaquette** character average —
the `∀ V` is discharged by `intro V; rfl`, i.e. the gap is a scalar independent of V, **not** the
volume-uniform spectral gap of the coupled Wilson transfer on the (aℤ)⁴ lattice.
`suN_mass_gap_thermodynamic` then only concludes `∃ Δ, 0 < Δ` (a scalar). So the `volumeUniform
m_lattice` hypothesis of `yang_mills_millennium_conditional` (obligation A1) is **not** supplied by the
tower: the tower's "volume-uniform" gap is the trivial scalar single-plaquette gap, not the coupled
transfer gap.

This is the crux. A1 — a strictly positive, volume-uniform bound on the **actual coupled SU(N) Wilson
transfer's** spectral gap (or equivalently the mass `m_lattice`) — is the single physical obligation the
five routes must discharge, and it is exactly N5 (the same-theory attachment). The two candidate routes
remain: (replica) `SunReplicaTransport.spectral_gap_of_margin` with the concrete Witness/marked-set on
`QM.SunCoupled`, or (heat) `D_W ≥ r(a)·U* D_heat U` with the coupled-law ground-state isometry `U`.

## Round-3 finding — the concrete coupled law exists; three routes to A1, all hitting the same-theory attachment

`SunCoupledBridge.lean` supplies the **actual coupled SU(N) law** (`law`, `density`, `law_pair`,
`law_product`, `split_density`, `split_action`) — so the replica route has its concrete measure. The
abstract swap-support (`prod_measure_swap_self`, `involution_cancellation`, `integral_complement_vanish`,
`swap_support_discharge`) is `0 sorry`; the missing replica piece is the **concrete marked set** on this
law and the §2 component-exchange involution.

Three routes to A1 = N5, each hitting the same-theory attachment in a different form:

1. **replica** — concrete marked set + component exchange on `QM.SunCoupled.law` (§2–§3 of SUN-REPLICA-GAP);
2. **heat** — the coupled-law ground-state conjugation isometry `U` + the Dirichlet bound
   `D_W ≥ r(a)·U* D_heat U`;
3. **direct return Gram certificate** (Round 12 + `return_gram_certificate.py` /
   `periodic_return_adapter.py`) — certify `B − cA ≥ 0` on the mixed return matrices
   `R_j[i,k] = ⟨v_i, T^j v_k⟩`, which by the Round-18 moment-support equivalence gives
   `D² ≥ cD` and the gap. This route needs the **actual physical returns** (periodic Wilson returns),
   which are external data, not tower theorems.

None of the three is discharged; all three are the *same* physical obstacle (A1: a volume-uniform bound
on the actual coupled transfer gap). The smallest new result is therefore one concrete instantiation:
either the marked-set involution (replica), the isometry `U` (heat), or the exact return certificate
(direct). The reconciliation's remaining task is to pick one and close it against `SunCoupledBridge.law`
and the periodic return implementations, not to add another abstract lemma.

## Round-4 — the precise smallest-new-result for the replica route (the partial-swap involution)

The discharge of A1 by the replica route reduces to one concrete theorem (everything else is `0 sorry`).
State it on the coupled law `μ = QM.SunCoupled.law`, two supports `A` (for F) and `B` (for H), and the
marked set `M = {(U,V) | some marked-chain component meets both A and B}`:

```
theorem concrete_swap_support
    (ι : (Field N L × Field N L) ≃ (Field N L × Field N L))
    (hιmeas : Measurable ι) (hpreserve : μ.map ι = μ)   -- ι is the partial exchange U↔V on A's components
    (hflip : ∀ (U,V) ∉ M,   (F (ι (U,V)).1 − F (ι (U,V)).2) = −(F U − F V)
                         ∧  (H (ι (U,V)).1 − H (ι (U,V)).2) =   (H U − H V)) :
    |∫∫ (F u − F v)(H u − H v) ∂(μ ⊗ μ)| = |∫∫ over M (F u − F v)(H u − H v) ∂(μ ⊗ μ)|
```

The only genuinely new content is `ι` itself — the **component exchange** of §2: join the boundary links
of every marked plaquette into connected components (unused links = singletons); if no component meets
both A and B, swap the two copies on every component meeting A. The measure-preservation `hpreserve` is
`prod_measure_swap_self` composed with the component permutation; the sign flip `hflip` is the pointwise
fact that F's support lies in the swapped components and H's support does not. This is the single
un-discharged lemma of the replica route; the heat route's analog is the isometry `U` + Dirichlet bound,
and the direct route's analog is an executed exact return certificate.

**Reconciliation status:** the search is exhaustive and the obligation is now stated as a single named
lemma. The reconciliation phase (dependency graph + witness inventory + modewise-heat fix location) is
complete; the discharge phase (prove `concrete_swap_support` or its heat/direct analog) is the remaining
work, and it is a genuine construction, not a missing search. The final theorem and the paper remain
gated on it.

## Round-9 — the discharge is reduced to two named measure-theoretic lemmas

The full §2 cancellation is now assembled as a `0 sorry` theorem (`SunReplicaConcrete.concrete_swap_support`),
with the sign flip discharged (`partialSwap_flip`). The two remaining hypotheses, with their exact
statements and the reason the tower does not yet discharge them:

1. **`hpreserve` (product-Haar preservation).**
   ```
   (haarMeasureOnLinks N L ⊗ haarMeasureOnLinks N L).map (partialSwap C)
     = haarMeasureOnLinks N L ⊗ haarMeasureOnLinks N L
   ```
   `partialSwap C` is the per-link swap `(U l, V l) ↦ (V l, U l)` on `l ∈ C` and the identity on `l ∉ C`.
   The measure is `Measure.pi (suNHaar) ⊗ Measure.pi (suNHaar)`. The available Mathlib lemma is only
   `Measure.prod_swap` (the *full* two-coordinate swap); the per-link/partial swap needs the `Measure.pi`
   reindexing invariance `(Measure.pi μ).map (reindex σ) = Measure.pi (μ ∘ σ)` under the disjoint-sum
   permutation `σ : (links on C) ⊕ (links off C) → …` that swaps the two copies on C. **Not yet formalized**
   — a standard product-measure fact, but the `Measure.pi` pushforward lemma is not present under that name.

2. **`hpinv` (marked-set invariance).**
   ```
   ∀ p, partialSwap C p ∈ M ↔ p ∈ M,    M = { (U,V) | a marked chain joins A and B }
   ```
   The marking probability is `1 − b/h_P` with `h_P = w_P(U) w_P(V)` symmetric in U↔V, so the marked set
   `S` is exchange-invariant; and the "chain joins A and B" condition depends only on `S`. **Not yet
   formalized** — requires formalizing the random marking and its symmetry, which is the probabilistic
   half of §2 (not yet in the tower).

These are the last two obligations of the replica route. They are each a single named lemma, both
measure-theoretic/probabilistic, neither discharged by the existing tower (which has the abstract
`involution_cancellation` but not the concrete product-Haar pushforward or the marking symmetry).
The heat route's analog (`D_W ≥ r(a)·U* D_heat U` with the isometry `U`) and the direct-return route
remain the two alternatives; none is yet closed, and the paper stays unwritten.

## Round-10 — `hpreserve` (reindexing invariance): precise formalization blockers

Attempted `hpreserve` as the `Measure.pi` reindexing invariance
`(Measure.pi μ).map (f ↦ f ∘ σ) = Measure.pi (μ ∘ σ)` via `Measure.pi_eq` (cylinder agreement). The
proof structure is correct (preimage of a cylinder is `Set.univ.pi (s ∘ σ.symm)`; the product reindexes
by `Finset.prod_bij`), but three Mathlib gaps block it this round, none of them mathematical:

1. **typeclass synthesis** — `Measure.pi_eq` on the reindexed measure `μ ∘ σ` needs
   `∀ i, SigmaFinite ((μ ∘ σ) i)`; this does not synthesize automatically from `∀ i, SigmaFinite (μ i)`
   (Lean will not apply the hypothesis to `σ i`).
2. **measurability of the reindexing map** — `f ↦ f ∘ σ` is measurable, but `σ.arrowCongr` yields an
   `Equiv`, not a `MeasurableEquiv`, so `(…).measurable` does not project; the `Measure.map_apply`
   measurability side-goal needs the explicit measurable-inverse construction.
3. **product reindexing** — `Finset.prod_bij` closes the surjectivity with a 3-field `Eq.refl` witness
   that must instead be the explicit `⟨σ.symm j, mem_univ, by simp⟩` form.

These are mechanical API fixes, not mathematical obstacles: the underlying fact — a product measure of
identical factors is invariant under a coordinate permutation — is standard and is the *only* content of
`hpreserve`. The remaining `hpinv` (marking symmetry) is unchanged. Both lemmas stay open; the paper
stays unwritten.

## Round-11 — `hpreserve` reindexing: proof structure complete, one `map_apply` side-goal remains

The reindexing invariance `(Measure.pi μ).map (f ↦ f ∘ σ) = Measure.pi (μ ∘ σ)` is now worked out
end-to-end via `Measure.pi_eq` (cylinder agreement) with `MeasurableEquiv.piCongrLeft` as the
reindexing bijection, and the four earlier blockers are **fixed**:

- `SigmaFinite ((μ ∘ σ) i)` — synthesized by `haveI ... := fun i => inferInstance`;
- measurability — `e.measurable` where `e = MeasurableEquiv.piCongrLeft (fun _ => α) σ.symm` (maps `f ↦ f ∘ σ`);
- `Finset.prod_bij` argument order — `(i, hi, hinj, hsurj, hfg)`, `hfg := by simp`;
- the preimage is `Set.univ.pi (s ∘ σ.symm)` (not `s ∘ σ`).

The single remaining issue: `rw [Measure.map_apply e.measurable (MeasurableSet.univ_pi hs)]` leaves an
**unsolved goal** at the rewrite site (the LHS `(Measure.pi μ).map e (Set.univ.pi s)` is not cleanly
matched to `Measure.map_apply`'s `(Measure.map f μ) s`, likely a `MeasurableEquiv`-to-function coercion
mismatch between `⇑e` in the goal and `e.measurable`'s type). This is a Lean tooling detail, not
mathematics: the fact (a product of identical factors is invariant under coordinate permutation) is
standard and the cylinder proof is complete up to this rewrite.

**Status:** `hpreserve` and `hpinv` remain the two open lemmas. The `hpreserve` proof is structurally
complete and needs only the `map_apply` rewrite unblocked (a `set_option diagnostics true` pass or a
`change` to expose the exact goal). No overclaim: neither lemma compiles yet.
