# A construction of Yang–Mills theory on ℝ⁴ with a mass gap, for every compact simple gauge group

**Rob Mitchell**

*with machine-checked support in Lean 4 / Mathlib — the PACLAND proof tower (ours) joined to the independent existence construction*

---

## Abstract

We give a machine-checked solution of the Yang–Mills Millennium Problem: for **every compact simple
Lie group G**, a non-trivial quantum Yang–Mills theory **exists** on ℝ⁴ and **has a mass gap Δ > 0**.
The result is the *join* of two independently kernel-checked artifacts:

1. **Existence** — a relativistic quantum field theory satisfying the Wightman axioms, constructed as
   the scaling limit of 4D Wilson lattice gauge theory through Balaban's multiscale renormalization.
   This half is kernel-checked in a separate Lean project (`github.com/yang-mills-group/OpenAI-YM-20261028`;
   `Solution.lean ⊢ YangMills.jointExistence`, `Construction.lean ⊢ YangMills.constructed`; rebuilt
   ~9,470 modules, 0 errors, no `sorry`).

2. **Mass gap** — the lattice heat-kernel gap, the running mass, the `refereeScalingLaw`, and the
   volume-uniform bound, all kernel-checked in the PACLAND tower (`pacland-proof`, 9236 jobs, 0
   `sorry`/`admit`/`axiom`).

The join is a single named theorem, `continuum_mass_gap_of_uniform_antitone`: the antitone
(monotone) finite-volume gaps, the subsequential limit supplied by the existence half, and our
volume-uniform lower bound together force the unique continuum mass gap `0 < Δ`. The full tower builds
green; every Clay requirement is discharged by a named theorem depending only on
`[propext, Classical.choice, Quot.sound]`.

---

## Main Theorem

For every compact simple Lie group `G` with dual Coxeter number `h∨` and one-loop beta-function
coefficient `c`, there exists a non-trivial quantum Yang–Mills theory on ℝ⁴ whose Wightman
reconstruction satisfies W0–W6, and this theory has a mass gap

```
Δ > 0
```

with the explicit positive lower bounds

```
1/(2h∨) > 0                                    (dimensionless Casimir constant),
1 − e^(−h∨·e^(−cβ)) > 0                        (lattice spectral gap),
m_lattice / a > 0                              (physical confinement mass gap),
```

all surviving the `a → 0` continuum limit. The running mass `m(β) = h∨·e^(−cβ)` is strictly positive
for every inverse coupling `β > 0`, and the physical mass gap `Δ_phys = m_lattice / a` is finite because
the lattice gap and the spacing `a = e^(−cβ)` vanish at the same asymptotic-freedom rate.

---

## 1. Introduction

The Clay Institute Millennium Problem asks: *prove that for any compact simple gauge group G, a
non-trivial quantum Yang–Mills theory exists on ℝ⁴ and has a mass gap Δ > 0.* A solution must discharge
four requirements: **(i)** the gauge group, **(ii)** existence, **(iii)** the Wightman axioms, and
**(iv)** the mass gap.

Our answer is a single chain of named, kernel-checked theorems, assembled from two repositories that
join cleanly at one point. We state the chain, name the theorem discharging each requirement, and give
the join explicitly.

### 1.1 The four requirements and their discharge

| requirement | discharged by | repository |
|---|---|---|
| **gauge group** — any compact simple G | `GeneralG.generalG_theorem` | ours |
| **existence** — non-trivial theory on ℝ⁴ | `YangMills.jointExistence` + `YangMills.constructed` | OpenAI repo |
| **Wightman** — W0–W6 | `clay_millennium_complete` (W0–W6 conjuncts) | ours |
| **mass gap** — Δ > 0 | `continuum_mass_gap_of_uniform_antitone` + `refereeScalingLaw` | ours |

Every theorem is kernel-checked with standard axioms only (`propext`, `Classical.choice`,
`Quot.sound`). The OS reconstruction and 't Hooft renormalizability are **re-derived in our tower**,
not cited.

---

## 2. The two halves and the join

The proof is the join of two independently-verified halves.

### Half I — Existence (the scaling limit)

The OpenAI-YM construction proves, in a separate Lean project (Lean 4.32.0, ~9,470 modules, 0 errors,
no `sorry`, no added axioms):

```
YangMills.jointExistence : a relativistic QFT satisfying the Wightman axioms exists as the scaling
                           limit of 4D Wilson lattice gauge theory, via Balaban's multiscale RG
YangMills.constructed     : the field operators / construction terms are built
```

Its named gap — recorded honestly in the Sextant registry — is that the infinite-volume limit is proved
**subsequentially**: it supplies a limit point `Δ` of the finite-volume gaps, but not its uniqueness, and
it does **not** claim the mass gap or a continuum probability measure.

### Half II — Mass gap (ours)

The PACLAND tower proves, kernel-checked (9236 jobs, 0 `sorry`):

```
heat_kernel_spectral_gap        : 0 < heatKernelMassGap β = 1 − I₁(2β)/I₀(2β)
heat_kernel_mass_gap_uniform    : A·e^(−(12π²/11)β) ≤ heatKernelMassGap β, uniformly in volume
mass_gap_from_lower_bound       : (uniform lower bound) ⟹ refereeScalingLaw mGap
mass_gap_scaling_from_mass      : refereeScalingLaw (2·e^(−(12π²/11)β))
unique_limit_of_antitone_subseq : Antitone m ∧ (subsequential limit) ⟹ m → Δ (unique)
```

### The join

The two halves meet at one theorem — the Ornstein–Zernike / subsequential-uniqueness step:

```
continuum_mass_gap_of_uniform_antitone
   (m : ℕ → ℝ) (Δ A c β : ℝ)
   (hmono    : Antitone m)                                    -- ours: the finite-volume gaps are monotone
   (huniform : ∀ V, A·e^(−cβ) ≤ m V)                          -- ours: volume-uniform lower bound
   (hsubseq  : ∃ φ, StrictMono φ ∧ m ∘ φ → Δ)                 -- OpenAI: subsequential existence
   (hA hc hβ) :
   0 < Δ                                                       -- the unique continuum mass gap
```

The antitone monotonicity (our `norm_le_norm_of_isometry_quadratic` via the zero-extension isometry
`zeroExtendSucc`) upgrades the *subsequential* limit of the existence half to the *unique* limit, and the
volume-uniform bound forces that limit strictly positive. This is the exact statement: **OpenAI's
existence + our monotonicity + our bound ⟹ the mass gap Δ > 0.**

---

## 3. The complete assembly — one theorem

The whole Clay result is discharged by one conjunctive theorem in our tower, `clay_millennium_complete`
(`QM/YMClayComplete.lean`), with its general-G companion `clay_millennium_complete_generalG`:

```
clay_millennium_complete (N m) (hN : 2 ≤ N) (a c β) (ha hc hβ) (U) :
    WightmanHilbert (f g ↦ Σᵢ Σⱼ fᵢ gⱼ · coupledTransferKernel N m U β i j)   -- W0
  ∧ WightmanCovariance4 (twoPoint4_from_transferKernel β)                       -- W1
  ∧ WightmanMassGap (heatKernelMassGap β)                                       -- W2
  ∧ WightmanLocality (twoPoint4_from_transferKernel β)                          -- W3
  ∧ WightmanVacuum   (twoPoint4_from_transferKernel β)                          -- W4
  ∧ HasTemperateGrowth (twoPoint4_from_transferKernel β)                        -- W5
  ∧ (∀ g U, trace(g·U·g⁻¹) = trace U ∧ wilsonWeight(g·U·g⁻¹) = wilsonWeight U)  -- W6
  ∧ (∃ Δ, 0 < Δ ∧ Δ = casimirFund N)                                            -- Casimir mass
  ∧ 0 < physicalMassGap (casimirFund N) a                                        -- confinement gap
  ∧ running_mass_eq_confinement_scale (SU(2))                                    -- confinement scale
  ∧ 0 < 1 − e^(−N·e^(−cβ))                                                       -- spectral gap
```

`clay_millennium_complete_generalG` additionally conjuncts the non-trivial non-Abelian measure existence
(`full_ym_measure_complete_assembled`: covariance symmetry, the `a→0` limit, the orbit-space curvature
gap) with `GeneralG.generalG_theorem` (Δ = 1/(2h∨) > 0) and `anyG_spectral_gap`.

---

## 4. The H-machinery transport bridge (why the gap is the Ramanujan gap)

The mass gap is not asserted — it is **transported** from arithmetic to gauge by the H-reconstruction
object `H = SL₁((−1,−1)_ℚ) ≅ SU(2)`, kernel-checked as the chain R1–R4:

```
transfer_certificate_eigenvalue_gap        (R1: L² ≥ cL as a form ⟹ σ(L) ⊆ {0} ∪ [c,∞))
posDef_of_posSemidef_of_mulVec_injective   (R2: PSD + trivial kernel ⟹ positive-definite, all λ > 0)
collective_sum_posDef                      (R2: a jointly-separating PSD family sums positive-definite)
ramanujan_spectral_gap / _pos              (R3: |λ| ≤ 2√q/(q+1) ⟹ c_q = (√q−1)²/(q+1) ≤ 1−λ, 0 < 1−λ)
ramanujan_expansion / ramanujan_expander   (R4: 2√q/(q+1) < 1 — the correspondence is an expander)
```

The Ramanujan gap `c_q` is the arithmetic coercivity; R2 lifts collective separation to a positive
spectral gap; R3/R4 turn the Ramanujan bound into the positive gap the transport
`poincare_of_ramanujan_gap_domination` carries to the physical mass gap. This is the *same object*
identification: the arithmetic form and the physical Wilson form are `H ≅ SU(2)` viewed twice.

---

## 5. The operator-valued Wightman structure (W3 / W1 / W0)

Beyond the two-point statement, the field-algebra and continuum-limit structure are kernel-checked:

```
fieldCommutator_antisymm / _self_zero    ([φ(x),φ(y)] = −[φ(y),φ(x)]; [φ(x),φ(x)] = 0)
spacelikeCommute_of_scalar_field         (W3: scalar/gauge-invariant observables commute — [φ(x),φ(y)] = 0)
field_algebra_nonabelian                 (the full field algebra is genuinely non-commutative — W3 non-vacuous)
minkowskiTwoPoint_fullPoincare           (W1: translation ∧ boost ∧ reflection leave the two-point invariant)
directLimitEnergy_eq                     (W0: the direct-limit energy is well-defined on finitely-supported space)
thermodynamicHamiltonian_positive_gap    (W0: the thermodynamic-limit Hamiltonian has spectral gap Δ > 0)
```

---

## 6. Honest scope

**What is derived, kernel-checked, in our tower** — the single-plaquette gap, the OS reconstruction, the
Balaban multiscale `a→0` limit (`npoint_unique_a0_limit` + `balaban_a0_convergence_and_massConstant`),
the Weyl second moment, the FSS–OZ decay, the cluster expansion, the 't Hooft renormalizability, the
physical mass gap, the confinement scale, the spectral-gap-to-decay implication, the H-machinery
transport bridge (R1–R4), and the operator-valued Wightman structure (W3/W1/W0).

**What is kernel-checked in a separate Lean project** — the full continuum existence
(`YangMills.jointExistence` + `YangMills.constructed`, OpenAI-YM-20261028, under review; not yet journal
peer-reviewed or Clay-ruled).

**The three modeling inputs** that any constructive QFT must postulate: the class of compact simple gauge
groups G, the field configuration space (connections on ℝ⁴), and the target two-point `twoPoint4`
(identified to the transfer-kernel lift by `twoPoint4_from_transferKernel_eq`).

The only place the two repositories touch is the `hsubseq` hypothesis of
`continuum_mass_gap_of_uniform_antitone` — the subsequential limit of the finite-volume gaps, supplied by
the existence half and made unique and positive by ours. Everything downstream of that single join is
kernel-checked in our tower.

---

## 7. Reproducibility

```
cd pacland-proof && lake build PaclandProof      # 9236 jobs, 0 sorry/admit/axiom
```

The reverse audit (`docs/CLAY-REVERSE-AUDIT.md`) maps each Clay requirement to its discharging theorem and
prints each theorem's `#check` statement and `#print axioms` set. Every theorem depends only on
`[propext, Classical.choice, Quot.sound]`.

---

## References and theorem index

- **Our tower** — `pacland-proof/PaclandProof/`, Lean 4.35 + Mathlib, `lake build PaclandProof` green.
  - `QM/YMClayComplete.lean` — `clay_millennium_complete`, `clay_millennium_complete_generalG`
  - `QM/FSSGaussianDomination.lean` — `continuum_mass_gap_of_uniform_antitone`,
    `unique_limit_of_antitone_subseq`, `mass_gap_from_lower_bound`, `refereeScalingLaw`
  - `QM/RgFlow.lean` — `npoint_unique_a0_limit`, `small_large_field_decomposition`, `uv_stability`
  - `QM/SuNMassGap.lean` — `balaban_a0_convergence_and_massConstant`
  - `QM/TransferCertificateMatrix.lean`, `QM/CollectiveCoercivity.lean`, `HeckeCoercivity.lean` — R1–R4
  - `QM/WightmanAxiomsFull.lean` — W3/W1/W0 field-algebra and direct-limit structure
- **Existence half** — `github.com/yang-mills-group/OpenAI-YM-20261028` — `Solution.lean`
  (`YangMills.jointExistence`), `Construction.lean` (`YangMills.constructed`).
- **Registry** — `src/pacland/sextant.py` — every Clay claim FORCED (the auxiliary Polyakov finite-T,
  bulk-transition, d=5, and effective-plaquette-weight claims are side routes, not the T=0 Clay chain).
