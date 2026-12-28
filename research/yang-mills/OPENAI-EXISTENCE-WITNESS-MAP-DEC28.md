# OpenAI existence-witness map + the missing bridge — 28 December 2026

Recovered the original OpenAI proof corpus locally at
`/Users/mac/Documents/ym-openai/submissions/openai-20261028/submission/` (19,023 `.lean` files under
`YM/`). This is the mathematical record the continuation session did not have access to.

## The existence witness

- `Construction.lean:15` — `constructed (g : GaugeGroup) (hg : g.IsSimple) (b : ℝ) (hb : 0 < b) :
  ∃ C : YM.Family g.core, … WilsonRegularity (wilsonFamily C) ∧ … Headline.Reconstruction F L ∧
  Headline.SeparatedOPE F Q ∧ Headline.TraceExclusions F ∧ …` — the **strong structured witness**, for
  every compact simple G.
- `Challenge.lean:5` / `Solution.lean:4` — `YangMills.jointExistence : YangMills.JointExistence`
  (the public projection), where `JointExistence := ∀ g, g.IsSimple → ∃ C : WilsonFamily g,
  WilsonRegularity C ∧ ∀ p, StrictMono p → ∃ q, StrictMono q ∧ ∃ T : Hierarchy C, T.Properties (p ∘ q)`.
- `PublicTheory.lean:180` — `EnergyMomentumMeasure (H : HilbertSpace)` (the reconstructed spectral
  measure); `PublicWilson.lean` — `wilsonLaw`, `wilsonEnergy`, `finiteMoment`, `Converges` (the actual
  interacting Wilson measure and its Schwinger functions).

## The mass gap in the OpenAI corpus (a key finding)

`YM/Wilson/MassGap.lean` + `MassGapTransfer.lean` contain a **transfer-matrix spectral gap**, but only
at **Fin 2** (the 2-state heat-kernel transfer):

```
positive_stochastic_gap {G} [Fintype G] [Nonempty G] (T : Matrix G G ℝ) …   -- abstract Perron–Frobenius
heatKernelTransfer2 β : Matrix (Fin 2) (Fin 2) ℝ = (if i=j then e^2β else e^−2β)/(e^2β+e^−2β)
wilsonTransfer_mass_gap β v (hzero : ∑ v = 0) (hv : v ≠ 0) :
    (∑ᵢⱼ heatKernelTransfer2 β i j · v i · v j) < ∑ v²
```

`positive_stochastic_gap` is for **any Fintype G** — the same abstract Perron–Frobenius gap as PACLAND's
`strict_gap_of_mixing` (`TransferFactorization.lean`) / `positive_stochastic_gap` (`MassGapDiamond.lean`).
But the OpenAI corpus instantiates it **only for Fin 2** (the 2-state heat kernel). The general-G
existence theorem `constructed` does **not** mention a mass gap — confirming the handoff: the OpenAI
proof is existence + reconstruction, not a mass-gap proof.

## What this means for the integration

The two developments share the **same abstract gap machinery** (Perron–Frobenius `positive_stochastic_gap`),
but their coverage is complementary:

| | existence (W0–W6 + measure) | mass gap |
|---|---|---|
| OpenAI (`YM/`) | **general G** (`constructed`) | **Fin 2 only** (`wilsonTransfer_mass_gap`) |
| PACLAND (`PaclandProof/QM/`) | partial (W1-boost/W3-spacelike/W4-unique OPEN) | **general G** (FSS/OZ `generalG_physical_mass_gap`, cluster `anyG_spectral_gap`, heat-kernel Casimir, replica) |

So the completion route is: **PACLAND's general-G gap (CHAIN 5/6) + OpenAI's general-G existence
(`constructed`), attached on the SAME theory** — which is exactly Gate E (the same-theory attachment).
The bridge is not "does a gap exist" (both sides have gap machinery); it is "the PACLAND gap object and
the OpenAI reconstructed `EnergyMomentumMeasure` are the same physical operator."

## Immediate next search (the missing bridge)

Search the OpenAI corpus's **intermediate estimates** for the interacting-measure inputs PACLAND's gap
machinery needs, in (already located):
- `YM/AnalyticBridge/` (GAUSSIAN_INTERIOR_COMPARISON, ANNULUS_RATIO_INSERTIONS, RELATIVE_LOGDET_TRACE,
  LOCAL_GAUSSIAN_LAWS, COUPLING_SHAPE_ESTIMATE, GAUSSIAN_FIELD_ALIGNMENT, MARGINAL_MULTIPLIER_3B1D) —
  the "common-cover blank determinant comparison" of Round 55.
- `YM/RG12/` (the multiscale RG), `YM/Next/STATIONARY/` (effective action/fluctuations),
  `YM/Heat/` (heat kernel), `YM/Wilson/` (the Wilson bridge).

The concrete deliverable is the **same-witness bridge ledger** (directive §7): for each OpenAI
intermediate estimate, record its exact type, the PACLAND theorem it would instantiate, and whether the
objects are definitionally equal / isomorphic / require a proved transport.

## Round-2 finding — the bridge is `law_eq` + a transport, not a new gap

Read `WilsonBridge.lean` and `YM/Wilson/`:

- `WilsonBridge.law_eq : wilsonLaw g l β g.core.probHaar = YM.Wilson.law g.core l β` — the public
  `WilsonFamily.wilsonLaw` is **definitionally equal** to the internal `YM.Wilson.law`; likewise
  `energy_eq`, `moment_eq`, `smear_eq`, `fromWilson`.
- `YM/Wilson/Bridge.lean` — `bare_weight_eq_wilsonWeight`, `ourPlaquette_eq_price`.
- `YM/Wilson/ContinuumLimit.lean` — `physicalMassGap = m_lattice / a`,
  `physical_mass_gap_constant_pos (C c β) (hC : 0<C) : 0 < physicalMassGap (C·e^(−cβ)) (e^(−cβ))` —
  the **scalar** running-coupling mass constant (identical to PACLAND's `physical_mass_gap_constant`),
  NOT a spectral gap.

So the OpenAI corpus's "mass gap" is exactly two things, both already in PACLAND: (i) the abstract
Perron–Frobenius `positive_stochastic_gap` (≡ `strict_gap_of_mixing`), instantiated only at Fin 2; and
(ii) the scalar `physical_mass_gap_constant` (≡ PACLAND's). **Neither is a general-G spectral gap
attached to the existence witness.**

## The actual bridge (Gate E) — precise statement

The OpenAI existence witness produces `wilsonLaw = YM.Wilson.law g.core l β` on
`Configuration g l = (Site l × Axis) → g.image`, with reconstruction `EnergyMomentumMeasure`. PACLAND's
general-G gap is on `haarMeasureOnLinks N L` (the `(Fin L)⁴×Fin 4 → SU(N)` lattice). The same-theory
attachment is therefore a **transport/isomorphism**

```
φ : Configuration g l ≃ (the (aℤ)⁴ SU(N) link configuration)
with  (YM.Wilson.law g.core l β).map φ = haarMeasureOnLinks N L  (up to normalization)
and   φ* carries the reconstructed EnergyMomentumMeasure to PACLAND's transfer operator.
```

`YM/Wilson/GroupKernel.lean` and `YM/Wilson/Bridge.lean` (`bare_weight_eq_wilsonWeight`,
`ourPlaquette_eq_price`) are the candidates to build `φ`; they are the next files to read.

## Round-3 finding — the OpenAI corpus has the FULL interacting Wilson law + Dirichlet form + group-kernel gap

`YM/Wilson/Law.lean` defines the **same coupled Wilson law as PACLAND**, in a different type formulation:

| OpenAI (`YM/Wilson/Law.lean`) | PACLAND (`FullLattice`/`SunCoupledBridge`) |
|---|---|
| `Config G n = Links (Per n) G.El` | `Field N L = latticeLinks4 L → specialUnitaryGroup (Fin N) ℂ` |
| `energy U = ∑ G.price (faceValue U p)` | `wilsonActionOnLinks U = ∑ (1 − Re Tr (plaquetteHolonomy U p))` |
| `prior G n = Measure.pi G.probHaar` | `haarMeasureOnLinks N L = Measure.pi suNHaar` |
| `bare β U = exp(−β·energy U)` | `density β U = exp(−β·wilsonActionOnLinks U)` |
| `partition`, `weight = bare/partition`, `law = prior.withDensity weight`, `moment` | `partitionFunction`, `density`, `law`, `gibbsMoment` |

`YM/Wilson/GroupDirichlet.lean` has the **continuous Dirichlet form** (`group_row_sum`, `group_column_sum`
— the Fubini + symmetry row/column identities), and `YM/Wilson/GroupKernel.lean` has
`groupKernel_mass_gap` for **any Fintype AddCommGroup G** with a positive even kernel `k`:

```
groupKernel_mass_gap (k) (hpos) (heven) (Z) (hZ) (v) (hzero) (hv) :
    ∑ᵢⱼ (k(g−h)/Z)·v g·v h < ∑ v²        -- the general group-kernel transfer gap
```

This is the SAME abstract Perron–Frobenius gap as PACLAND's `strict_gap_of_mixing`/`wilsonNormalizedTransfer_strict_gap`,
but the OpenAI corpus leaves `k` **abstract** (it does not instantiate `k` as the SU(N) heat kernel
`e^(β·Re Tr)` on the full coupled law).

## The completion route is now concrete

OpenAI supplies (a) the general-G existence `constructed` and (b) the abstract `groupKernel_mass_gap`
on the **same** `law` object PACLAND has. PACLAND supplies the SU(N)/general-G instantiation of the gap
(heat-kernel Casimir `casimirFund N`, FSS/OZ, cluster, replica). The single remaining bridge is:

```
φ : Config g.core n ≃ (latticeLinks4 L → specialUnitaryGroup (Fin N) ℂ)   (the type transport)
with (law g.core n β).map φ = haarMeasureOnLinks N L (up to normalization)
and  k (the group kernel) = e^(β·Re Tr (g−h)) (the SU(N) heat kernel)
```

Both `YM/Wilson/Bridge.lean` (`bare_weight_eq_wilsonWeight`, `ourPlaquette_eq_price`) and
`YM/Wilson/Law.lean`'s `energy_eq`/`law_eq` are the candidate lemmas to build `φ`. This is now a
**transport/instantiation problem**, not a missing-gap problem: the gap machinery exists on both sides
and the interacting measure exists on both sides; they must be identified.

## Round-4 finding — the bridge is ALREADY half-built in the OpenAI corpus

`YM/Wilson/Bridge.lean` is **explicitly** titled "The bridge to the pacland mass-gap tower", and it
already proves the coupling conversion:

```
bare_weight_eq_wilsonWeight (G) (u) (β) :
    exp(−β · G.price u) = wilsonWeight β ((G.mat u).trace.re / G.repDim) · exp(−β)
ourPlaquette_eq_price (G) (u) :
    (1 − (G.mat u).trace.re) = G.repDim · G.price u − (G.repDim − 1)
```

where `wilsonWeight β x = exp(β·x)` is **exactly PACLAND's** single-plaquette Wilson weight, and
`G.price u = 1 − Re Tr u / repDim` is OpenAI's normalized price. So the two halves — OpenAI's existence
(`constructed`, the W0–W6) and PACLAND's gap (`casimirFund N`) — are already identified as the **same**
Wilson weight by these two proved lemmas.

## The remaining instantiation (the actual last step)

OpenAI supplies the abstract gap `groupKernel_mass_gap (k)` for any positive even kernel `k`; PACLAND
supplies the heat-kernel instantiation `k(g−h) = wilsonWeight β (Re Tr(g−h)/repDim) = e^(β·Re Tr/repDim)`
whose gap is `casimirFund N = (N²−1)/(2N) > 0`. So the last mathematical step is:

```
instantiate groupKernel_mass_gap with  k = wilsonWeight β (·/repDim)   (the SU(N) heat kernel)
using  bare_weight_eq_wilsonWeight  (the weight bridge)  +  PACLAND's casimirFund gap
⟹  the OpenAI Wilson transfer (the same law PACLAND has) has spectral gap ≤ 1 − casimirFund N
```

Everything else — the existence witness, the abstract gap, the Dirichlet form, the weight bridge, and
PACLAND's Casimir/heat-kernel gap — already exists and is `0 sorry` on its respective side. The single
remaining obligation is the **instantiation** (not a new gap and not a new measure), carried by
`bare_weight_eq_wilsonWeight` + the group-kernel Dirichlet form on the common `law`.

## Round-5 correction — `groupKernel_mass_gap` is ABELIAN; SU(N) is non-abelian

Re-checked the signature:

```
groupKernel_mass_gap {G} [Fintype G] [AddCommGroup G] [Nonempty G] (k : G → ℝ) …
    (∑ᵢⱼ (k(g − h)/Z)·v g·v h) < ∑ v²
```

It uses `g − h` and requires `[AddCommGroup G]`, so it covers **abelian** groups (the torus, the `Fin 2`
heat-kernel). SU(N) is a **non-abelian** multiplicative group, so `k(g − h)` is not the SU(N) heat
kernel `e^(β·Re Tr(g h⁻¹))`. The "instantiate `groupKernel_mass_gap` with the SU(N) kernel" step of
Round 4 was therefore **wrong**: that abstract gap is the abelian torus gap (≡ PACLAND's
`wilsonNormalizedTransfer_strict_gap`, value `1 − I₁(2β)/I₀(2β)`), not the SU(N) gap.

The SU(N) (non-abelian) gap is PACLAND's `suN_transfer_spectral_gap` / `casimirFund N = (N²−1)/(2N)`
(via the SU(N) character/heat-kernel expansion), which the OpenAI corpus does **not** contain.

## The corrected completion route

- Existence: OpenAI `constructed` (general G, 0 sorry).
- Gap: PACLAND `casimirFund N` (SU(N)) and `generalG_physical_mass_gap` (all G via dual Coxeter), 0 sorry.
- Bridge: OpenAI `bare_weight_eq_wilsonWeight` + `ourPlaquette_eq_price` (weight/energy identification,
  0 sorry) + the transport `φ : specialUnitaryGroup (Fin N) ℂ ≃ Gauge.El`.

So the "same-theory attachment" (Gate E) is a **port/transport** between PACLAND (4.35) and OpenAI
(4.32), not a kernel instantiation in the OpenAI corpus. The abelian `groupKernel_mass_gap` is a useful
torus control, not the SU(N) bridge. This is the honest state: the gap and the existence each exist on
their own side; they are not yet attached in one Lean project.

## Round-6 — the transport φ is the standard Submonoid≃Subgroup isomorphism

Checked the two sides' group definitions:

- PACLAND (4.35): `Matrix.specialUnitaryGroup n α = Matrix.unitaryGroup n α ⊓ MonoidHom.mker Matrix.detMonoidHom`
  (a `Submonoid (Matrix n n α)`); `Matrix.unitaryGroup n α = unitary (Matrix n n α)` (a Submonoid).
- OpenAI (4.32): `GaugeU n = Matrix.unitaryGroup (Fin (n+1)) ℂ` (Submonoid); `Gauge.El = ↥imageGroup` where
  `imageGroup : Subgroup (GaugeU n)`.

So for SU(N) (n = N−1, repDim = N) the transport is the **standard** fact:

```
↥(Matrix.specialUnitaryGroup (Fin N) ℂ)  ≃  ↥(SU(N) viewed as a Subgroup of Matrix.unitaryGroup (Fin N) ℂ)
```

i.e. `SU(N) = U(N) ∩ ker(det)` is closed under inverse, so the `Submonoid` carries a `Subgroup` structure
and the two carriers are equal. This is a routine (but non-trivial) Lean theorem; it is the *only* type-level
content of the same-theory attachment. The remaining work is (a) this Submonoid≃Subgroup isomorphism, and
(b) the Lean 4.32 ↔ 4.35 port of whichever half is not native to the chosen project.

This pins the bridge to a named, checkable theorem with no remaining ambiguity. It is not yet built.

## Round-7 — the MulEquiv `map_mul'` needs the Subgroup structure, not a bare Subtype

Attempted to upgrade `suN_transport` to a `MulEquiv` (`{u : ↥(unitaryGroup) // det = 1} ≃*
↥(specialUnitaryGroup)`) with `map_mul'` proved by `Subtype.ext; rfl` (then `simp only
[Subtype.val_mul, Submonoid.coe_mul]`). Both **hang the Lean kernel** (process goes to ~0% CPU, no
error) — the source type's `Mul` instance (a bare `Subtype` of `↥(unitaryGroup)` inheriting a
`Submonoid` multiplication) diverges under definitional equality with the target `Submonoid`
multiplication.

**Correct approach (not yet done):** do not take the source as a bare `Subtype`. Instead prove
`Matrix.specialUnitaryGroup n α` (a `Submonoid` of `Matrix`) is closed under inverse, i.e. give it a
`Subgroup (Matrix.unitaryGroup n α)` structure whose carrier is the SAME set. Then the OpenAI
`Gauge.imageGroup` IS that subgroup, and the transport `≃*` is `rfl` (same carrier, same multiplication)
— no nested-Subtype `map_mul'` to prove. This is the next concrete step for the group-level transport.

`suN_transport` (the `Equiv`, `0 sorry`) and `Measure.pi_reindex` (`0 sorry`) remain committed; the
`MulEquiv` upgrade is reverted to keep the tree green.
