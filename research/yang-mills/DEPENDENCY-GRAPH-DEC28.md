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
