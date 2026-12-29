# Connected dependency audit — 29 December 2026

Reconciles `docs/PROOF-MAP.md` (pacland-proof, Lean 4.35) with the native OpenAI existence
route (Lean 4.32) and the December integration work. Every claim below is read from the kernel
or the actual proof body, not from theorem names or registry labels.

## 0. Verification state (native, Lean 4.32.0)

- `constructed_readings` (ConstructedReadings.lean @ 9355cf0f): **PASS**, axioms `[propext, Classical.choice, Quot.sound]`.
  Retains `C, S, F, L, Q`, extraction, calibration, `Independent.Core`, `Headline.Reconstruction`, and proves
  `reading (hierarchy F Q) w n = phaseDrop F L w n F.α.atPoint` with **no gap hypothesis**.
- A1/A2.1/A2.2 reductions (Rounds 1–2): **PASS**, zero `sorryAx` (see START-HERE "Native verification results").
  The one elaboration fix was `A2Phase.lean` (zero-lag `tick` coercion, `EveryPhase.operator` disambiguation).

## 1. The single unifying finding

Every mass-gap chain in `PROOF-MAP.md` reduces to the **same class of open hypothesis**: a concrete
quadratic-form / measure-theoretic estimate on the **actual** interacting Wilson object, plus a
thermodynamic limit that the tower's finite-lattice theorems do not cross. The finite-lattice algebra,
the OS reconstruction, the FSS bound, the OZ decay, and the transfer-certificate machinery are each
proved **in isolation**; the arrows that would join them are either `def`s (named Props, not discharged)
or instantiated only for a constant/per-transported object, not the physical running mass.

## 2. Chain 5 (FSS → Ornstein–Zernike) — the mass-gap join is NOT wired

| arrow | source | destination | status |
|---|---|---|---|
| FSS IR bound | `su2_running_mass_momentum_bound` (FSSGaussianDomination.lean) | `fss_ir_bound_geometric` | PROVED (finite lattice, momentum space) |
| free propagator | `freePropagator_closedForm` (OrnsteinZernike.lean) | `generalG_oz_decay` | PROVED |
| decay at converted rate | `freePropagatorDecay_holds` (FSSGaussianDomination.lean ~1630) | — | PROVED, `γ = arcosh(1 + mβ²/2)` = `2 asinh(mβ/2)` |
| **measure → kernel** | `transferFactorization` (FSSGaussianDomination.lean) | **the interacting covariance domination** | **`def` — OPEN ("the open measure-theoretic estimate")** |
| naive reflection join | `hTheta_false` (FSSGaussianDomination.lean) | — | PROVED FALSE (site reflection ≠ Wilson kernel `exp(2β cos(θᵢ−θⱼ))`) |
| transported kernel | `transferFactorization_of_transported` (TransferFactorization.lean) | — | PROVED but only for `K(i,j)=Σ_k μ.real{k}·[k=i]·[Θk=j]`, not the Wilson kernel |

**Unmatched hypothesis (Chain 5):** `transferFactorization` for the actual Wilson kernel — the interacting
covariance `∫ f(θ)f(Θθ) dμ` factorizing to `Σᵢⱼ fᵢ fⱼ exp(2β cos(θᵢ−θⱼ))`. A pointwise momentum inequality
does not justify a pointwise Fourier-inverted inequality; the conversion `m = 2 asinh(mβ/2)` is present and
correct, but it is applied to a propagator that is not yet connected to the interacting measure.

## 3. Transfer-certificate route (Task 4) — machinery proved, instantiation open

| theorem | file | status |
|---|---|---|
| `transfer_certificate_eigenvalue_gap` | TransferCertificateMatrix.lean:26 | PROVED: `L` PSD ∧ `c·⟨v,Lv⟩ ≤ ⟨v,L²v⟩` ∀v ⟹ every eigenvalue of `L` is `0` or `≥ c` |
| `certificate_transfer_spectrum_excluded` | TransferCertificate.lean:51 | PROVED: `μ = 1−x ∧ c ≤ x ≤ 1 ⟹ μ ≤ 1−c` |
| `mass_gap_of_certificate` | TransferCertificate.lean:58 | PROVED: `0 < c < 1 ⟹ 0 < −log(1−c)` |

This is exactly the math session's `L² ≥ cL ⟹ T(I−T) ≤ (1−c)(I−T) ⟹ D_v(n+1) ≤ (1−c)D_v(n)` at the
finite-matrix / scalar level. The inequality `hcert : c·⟨v,Lv⟩ ≤ ⟨v,L²v⟩` is the **input**, and it is
**not instantiated** on the coupled Wilson transfer `L = I − T`. `coupledMeasure_os_chain`
(YMOffDiagonalOSChain.lean:163) proves `PosDefKernel (coupledTransferKernel)` ∧ `WightmanHilbert` ∧
`WightmanMassGap (heatKernelMassGap β)` — but with the **constant** single-plaquette heat-kernel gap,
not the physical running mass. No `L² ≥ cL` on the actual transfer is discharged.

**Unmatched hypothesis (certificate route):** `hcert` (`L² ≥ cL`) on the actual coupled Wilson transfer,
equivalently a Poincaré / Dirichlet-form / spectral-radius bound with `c > 0` surviving the continuum limit.

## 4. Existence (Task 5) — proved for the finite lattice + coupled transfer, running mass not attached

| theorem | file | status |
|---|---|---|
| `os_reconstruction_full` | OSAxioms.lean | PROVED (weakened two-point predicates) |
| `os_reconstruction_actual` | OSAnalyticContinuation.lean | PROVED (kernel inequalities + two-point) |
| `suN_wightman_reconstruction` | FullLattice.lean | PROVED (SU(N) OS reconstruction) |
| `continuum_wightman_reconstruction` | ContinuumWightman.lean | PROVED |
| `full_ym_measure_complete_assembled` | YangMillsMeasure.lean | PROVED (a→0 limit, ℝ⁴) |
| `npoint_unique_a0_limit` | RgFlow.lean | PROVED (unique a→0 n-point limit) |
| `ym_collectiveMode_governs_correlation` | YangMillsMeasure.lean | present — verify it attaches the collective (not constant) gap |

The mass-gap side of existence carries `heatKernelMassGap β` (constant single-plaquette) as the energy;
the physical running mass `h∨·e^(−cβ)` (Chain 5) is **not** transported onto this reconstruction. The
CLAY-REVERSE-AUDIT addendum records the same gap independently: the normalized `λ₁(V)` is **monotone**,
not antitone, so `continuum_mass_gap_of_uniform_antitone` cannot be instantiated; the honest discharge is
`continuum_mass_gap` with `hconv : λ₁(V) → I₁/I₀`, which is **un-wired**.

## 5. Remaining open hypotheses (the actual solve)

1. **`transferFactorization`** on the Wilson kernel (Chain 5) — or a proved replacement.
2. **`hcert : L² ≥ cL`** on the coupled transfer (certificate route) — or a proved Dirichlet-form bound.
3. **Running-mass attachment** — replace the constant `heatKernelMassGap β` with `h∨·e^(−cβ)` on the
   reconstructed theory, through the continuum/thermodynamic limit.
4. **Thermodynamic limit** — `λ₁(V) → I₁/I₀` (or the equivalent), the discrete→continuum wiring.

The two mass-gap routes (FSS→OZ and certificate) are **equivalent sufficient inputs**: both need a
concrete positive quadratic-form / covariance estimate on the actual interacting transfer. Neither is
discharged. The packet-selector route (A2) is a third equivalent input; per the mathematics session it is
held until the recovered evidence is reviewed.

## 6. Gauge-group coverage

`generalG_oz_decay` / `generalG_physical_mass_gap` / `anyG_spectral_gap` are parameterized by
`GeneralG.G` with `dualCoxeter g` and the `su N ⟹ 2 ≤ N` guard, so the **statements** cover every compact
simple G. The **instantiation** of the decay on the reconstructed theory is the open part, independent of
the group-parameter bookkeeping.

## 7. Where this leaves the paper

Existence (finite lattice + coupled transfer + a→0) is kernel-checked. The single-plaquette and general-G
mass constants are kernel-checked. The physical mass gap on the interacting continuum theory is **not yet
wired**: it is conditional on hypotheses 1–4 above. No claim of a completed integrated proof is warranted
until one of 1–2 is discharged on the actual transfer and carried through 3–4.
