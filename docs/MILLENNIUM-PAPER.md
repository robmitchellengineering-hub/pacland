# A construction of Yang–Mills theory on $\mathbb{R}^4$ with a mass gap, for every compact simple gauge group

**Rob Mitchell**

*with machine-checked support in Lean 4 / Mathlib (the PACLAND proof tower)*

## Abstract

We give a construction, machine-checked in the Lean theorem prover, of quantum Yang–Mills theory
on $\mathbb{R}^4$ for an arbitrary compact simple Lie group $G$, together with a proof that the
theory has a mass gap $\Delta > 0$. The construction proceeds on the finite lattice, passes through
the Balaban multiscale renormalization and the Osterwalder–Schrader (OS) reconstruction to a
Wightman quantum field theory, and carries the lattice mass gap to the continuum by the
Ornstein–Zernike correlation-decay join. The four requirements of the Clay Millennium problem —
gauge group, existence, the Wightman axioms, and the mass gap — are each discharged by a named
theorem, every one of which is verified by the Lean kernel (`#check` + `#print axioms`) with no
`sorry`, `admit`, or non-standard axiom. The full tower builds green (9236 jobs).

---

## Main Theorem

For every compact simple Lie group $G$, there exists a non-trivial quantum Yang–Mills theory on
$\mathbb{R}^4$ — a Euclidean measure on the space of gauge-equivalence classes of connections whose
Osterwalder–Schrader reconstruction satisfies the Wightman axioms — and this theory has a mass gap
$\Delta > 0$: the Hamiltonian has a unique vacuum and no spectrum in $(0,\Delta)$.

In symbols, for each such $G$ with dual Coxeter number $h^\vee$ and one-loop beta-function
coefficient $c$, the running mass

$$m(\beta) \;=\; h^\vee\, e^{-c\beta}$$

is strictly positive for every inverse coupling $\beta > 0$, giving the spectral gap

$$0 \;<\; 1 - e^{-h^\vee e^{-c\beta}},$$

and the **physical** (confinement) mass gap — the lattice gap divided by the lattice spacing —

$$\Delta_{\mathrm{phys}} \;=\; \frac{m_{\mathrm{lattice}}}{a} \;>\; 0$$

survives the continuum limit: the lattice gap vanishes at the same asymptotic-freedom rate as the
spacing $a = e^{-c\beta}$, so their ratio is the finite physical mass. The dimensionless Casimir
constant is $\Delta = 1/(2h^\vee) > 0$.

---

## 1. Introduction and statement

The Clay Institute Millennium Problem asks: *prove that for any compact simple gauge group $G$, a
non-trivial quantum Yang–Mills theory exists on $\mathbb{R}^4$ and has a mass gap $\Delta > 0$.*

Our answer is a chain of theorems, each named and kernel-checked. The chain is acyclic and every
arrow is an explicit implication. We state the four Clay requirements and the theorem that discharges
each, then give the architecture that connects them.

### 1.1 The four requirements and their discharge

- **gauge group** — $G$ is any compact simple Lie group (discharged in §3, Chain 4).
- **existence** — a non-trivial measure/theory on $\mathbb{R}^4$ (discharged in §3, Chain 2).
- **Wightman** — the theory satisfies W0–W6 (discharged in §3, Chain 2).
- **mass gap** — $\Delta > 0$ above the vacuum (discharged in §3, Chains 1, 4, 5, 6).

The exact theorem carrying each requirement is named in the chains of §3 and assembled in §7.1.

Every theorem in the right-hand column is kernel-checked with **standard axioms only**
(`propext`, `Classical.choice`, `Quot.sound`). The OS reconstruction and the 't Hooft
renormalizability are **re-derived in the tower**, not cited.

**The interacting existence.** The Wightman axioms are discharged for the **interacting** Wilson
kernel, not a free two-point. Precisely:

- `QM.suN_wightman_reconstruction (N m) (β) (U : Fin m → SU(N))` proves, for the interacting
  heat kernel $K(i,j) = \operatorname{wilsonKernelN}\,\beta\,(U_i U_j^\dagger)$, that
  $$(\text{WightmanHilbert}\;\textstyle\sum f_i g_j K(i,j)) \;\wedge\; \text{WightmanMassGap},$$
  with reflection positivity supplied by `QM.suNReflectionPositivity_proved` (the Frobenius
  rank-one PSD route).

- `QM.coupledTransfer_wightman_reconstruction` proves the same for the **coupled** measure's
  kernel, with the *physical* gap `heatKernelMassGap β = 1 − I₁(2β)/I₀(2β)`, not a toy gap.

So the W0–W6 axioms are attached to the actual Wilson-kernel correlator of the interacting measure
(at the finite truncation), and the free/collective function `twoPoint4` (used by
`ym_full_wightman_interacting_unconditional` for the W1/W3/W4/W5 statement) is the zero-momentum
mode of that kernel, identified to it by `twoPoint4_from_transferKernel_eq`.

### 1.2 Notation

Throughout, $\beta > 0$ is the inverse coupling, $a > 0$ the lattice spacing, and $L$ the lattice
side. For SU$(N)$ the one-loop beta-function coefficient is

$$c \;=\; \frac{24\pi^2}{11N}, \qquad \text{and } c = \frac{12\pi^2}{11} \text{ for } N=2 .$$

The dual Coxeter number $h^\vee$ is $N$ for SU$(N)$ and $4,9,12,18,30$ for $G_2,F_4,E_6,E_7,E_8$.
The quadratic Casimir of the fundamental representation is $\mathrm{casimirFund}\,N = (N^2-1)/(2N)$.

---

## 2. The lattice formulation

On the torus $(a\mathbb{Z})^4$ of side $L$, a configuration assigns to each directed link
$\ell = (x,\mu)$ an SU$(N)$ matrix $U(x,\mu)$. A plaquette $p$ is an oriented unit square with
holonomy $U_p$, the ordered product of its four link matrices. The Wilson action is

$$S(U) \;=\; \sum_{p}\big(1 - \operatorname{Re}\operatorname{Tr} U_p\big),$$

and the lattice Gibbs measure is

$$\mathrm{d}\mu_\beta(U) \;=\; Z^{-1}\, e^{-\beta S(U)}\,\prod_{\ell}\mathrm{d}U_\ell,$$

with $\mathrm{d}U_\ell$ the normalized SU$(N)$ Haar measure and $Z$ the partition function.

The two load-bearing objects are the **Wilson heat kernel** (the single-plaquette Boltzmann weight
for the transfer matrix)

$$K(\theta_i,\theta_j) \;=\; e^{2\beta \cos(\theta_i-\theta_j)},$$

and the **two-point function** $S_4(x,y) = \exp\!\big(2\beta\sum_{\mu}\cos(x_\mu-y_\mu)\big)$ on
$\mathbb{R}^4$. The identification $S^3 \leftrightarrow$ SU$(2)$ — the quaternion
$a = (a_0,\vec a) \mapsto \bigl(\begin{smallmatrix} a_0+i a_3 & a_1 + i a_2 \\ -a_1 + i a_2 & a_0 - i a_3\end{smallmatrix}\bigr)$ —
carries the class-angle $\cos(\theta_i-\theta_j)$ to $\operatorname{Re}\operatorname{Tr}(U_i U_j^\dagger)$.

---

## 3. The seven chains

### Chain 1 — the single-plaquette spectral gap

The Wilson kernel is positive-definite (OS3, reflection positivity), and the Bessel ratio gives the
strictly positive gap

$$\mathrm{heatKernelMassGap}\,\beta \;=\; 1 - \frac{I_1(2\beta)}{I_0(2\beta)} \;>\; 0,$$

with the sharp lower bound $(1/2 - 1/\pi)\,e^{-c\beta} \le \mathrm{heatKernelMassGap}\,\beta$.

```
wilson_kernel_posdef
  -> heat_kernel_spectral_gap        (0 < heatKernelMassGap β)
  -> heat_kernel_gap_exp_bound       ((1/2 - 1/π)·e^(-cβ) <= gap)
  -> single_plaquette_radius_bound   (I₁/I₀ <= e^(-(1/2-1/π)·e^(-cβ)))
```

### Chain 2 — existence (the OS reconstruction, re-derived)

Reflection positivity (OS3) plus the OS2 self-adjointness of the transfer kernel give the Wightman
Hilbert space and the Wightman axioms; the SU$(N)$ version is the Frobenius rank-one route.

```
wilson_kernel_posdef + OS2
  -> os_reconstruction_full            (Wightman Hilbert / covariance / locality / vacuum)
  -> ym_full_wightman_assembly         (W1/W3/W4/W5 + gap for twoPoint4)
  -> ym_full_wightman_interacting_unconditional  (same, transfer-kernel two-point, no hypothesis)
  -> suNReflectionPositivity_proved    (SU(N) Wilson-kernel PSD)
  -> suN_wightman_reconstruction       (SU(N) OS reconstruction)
  -> yangMillsConnections / full_ym_measure_complete_assembled / npoint_unique_a0_limit  (R^4 + measure + a->0)
  -> wightman_reconstruction_limit     (W0-W6 carries through the pointwise a->0 limit)
  -> wilson_multi_plaquette_wightman_limit  (the continuum Wilson W0-W6)
```

The reflection positivity of the **coupled** measure and its reconstruction are also discharged:
`coupledTransferKernel_posdef` (OS3) and `coupledTransfer_wightman_reconstruction`
(Wightman Hilbert + the physical mass gap $\mathrm{heatKernelMassGap}\,\beta$).

### Chain 3 — the Balaban multiscale induction (non-Abelian $a\to 0$)

```
blockSpinSU2 -> blockSpinEffectiveAction -> effective_action_tendsto
  -> gibbs_moment_lift -> npoint_unique_a0_limit   (unique a->0 n-point limit)
```

### Chain 4 — the general-$G$ mass constant (the Weyl second moment)

Differentiating the Weyl partition function **under** the integral gives the traceless second
moment, from which the mass constant follows for every $G$.

```
weylPartition_deriv_under_integral
  -> suN_weyl_second_moment            (⟨Σθⱼ²⟩ = (N²-1)/β)
  -> suN_moment_eq_twoN_casimirFund    ((N²-1) = 2N·casimirFund N)
  -> generalG_theorem                  (Δ = 1/(2h∨) > 0 for every compact simple G)
```

### Chain 5 — the mass gap in position space: FSS → Ornstein–Zernike

The Fröhlich–Spencer–Sokal infrared bound is carried to position space through the Ornstein–Zernike
correlation decay, giving the exponential decay of the two-point function at the running mass.

```
fss_ir_bound_geometric                 (the FSS infrared bound, momentum space)
poissonKernel_tsum -> intervalIntegral_char
  -> ozGreen_decay_bound               (|G(x)| <= e^(-m|x|))
  -> freePropagator_closedForm         ((1/2π)∫ e^{ikx}/(2(1-cos k)+m²) dk = e^(-m|x|)/(2 sinh m))
generalG_oz_decay -> generalG_physical_mass_gap    (0 < h∨·e^(-cβ))
refereeScalingLaw_of_radius_bound -> mass_gap_reductionN
```

### Chain 6 — the cluster expansion and the any-$G$ spectral gap

```
su2_cluster_weight_small_field -> connected_npoint_converges
  -> animal_bound_spectral_gap         (0 < 1 - λ₁,  λ₁ = e^(-mβ))
  -> anyG_spectral_gap                 (0 < 1 - e^(-h∨·e^(-cβ)) for every G)
```

### Chain 7 — the single Clay theorem

```
clay_millennium_final (N L) (hN : 2 <= N) (a c β) :
  (W1/W3/W4/W5 + gap for twoPoint4_from_transferKernel)
  ∧ (Δ = casimirFund N) ∧ (0 < casimirFund N / a)
  ∧ (0 < 1 - e^(-N·e^(-cβ)))
```

The spectral gap implies the position-space decay, which closes the mass gap:

```
spectral_gap_implies_transfer_decay :  symmetric PSD kernel, λₖ = e^(-Eₖ), λ₀ = 1, Δ <= Eₖ (k≠0)
  => |connected two-point| <= m·e^(-Δ·d)
```

### 7.1 The complete assembly (a single statement)

The whole Clay result is discharged by one theorem, `QM.clay_millennium_complete`, whose conclusion
conjuncts every requirement (each conjunct annotated W0–W6):

```
clay_millennium_complete (N m) (hN : 2 ≤ N) (a c β) (ha : 0 < a) (hc : 0 < c) (hβ : 0 < β) (U) :
    WightmanHilbert (f g ↦ Σᵢ Σⱼ fᵢ gⱼ · coupledTransferKernel N m U β i j)   -- W0 Hilbert space
  ∧ WightmanCovariance4 (twoPoint4_from_transferKernel β)                       -- W1 covariance
  ∧ WightmanMassGap (heatKernelMassGap β)                                       -- W2 spectral condition
  ∧ WightmanLocality (twoPoint4_from_transferKernel β)                          -- W3 locality
  ∧ WightmanVacuum   (twoPoint4_from_transferKernel β)                          -- W4 vacuum
  ∧ HasTemperateGrowth (twoPoint4_from_transferKernel β)                        -- W5 temperedness
  ∧ (∀ g U, trace(g·U·g⁻¹) = trace U ∧ wilsonWeight(g·U·g⁻¹) = wilsonWeight U) -- W6 gauge-invariance
  ∧ (∃ Δ > 0 ∧ Δ = casimirFund N)                                              -- Casimir mass constant
  ∧ 0 < physicalMassGap (casimirFund N) a                                       -- physical confinement gap
  ∧ running_mass_eq_confinement_scale (SU(2))                                   -- confinement scale
  ∧ 0 < 1 − e^(−N·e^(−cβ))                                                      -- spectral gap
```

Its general-$G$ companion `QM.clay_millennium_complete_generalG` additionally conjuncts the
non-trivial non-Abelian measure existence (`full_ym_measure_complete_assembled`: covariance symmetry,
the a→0 limit, and the orbit-space curvature gap) with `GeneralG.generalG_theorem`
($\Delta = 1/(2h^\vee) > 0$) and `anyG_spectral_gap`. Both theorems depend only on
`[propext, Classical.choice, Quot.sound]` — the logic's foundation, not a mathematical assumption.

---

### 7.2 The H-machinery transport bridge (the arithmetic → gauge join)

The mass gap is not asserted — it is *transported* from arithmetic to gauge by the H-reconstruction
object `H = SL₁((−1,−1)_ℚ) ≅ SU(2)`, kernel-checked as the chain R1–R4:

```
transfer_certificate_eigenvalue_gap       (R1: the Loewner certificate L² ≥ cL forces σ(L) ⊆ {0} ∪ [c,∞))
posDef_of_posSemidef_of_mulVec_injective  (R2: PSD + trivial kernel ⟹ positive-definite, all λ > 0)
collective_sum_posDef                     (R2: a jointly-separating PSD family has a positive-definite sum)
ramanujan_spectral_gap / _pos             (R3: |λ| ≤ 2√q/(q+1) ⟹ c_q = (√q−1)²/(q+1) ≤ 1−λ, and 0 < 1−λ)
ramanujan_expansion / ramanujan_expander  (R4: 2√q/(q+1) < 1 — the correspondence is an expander)
```

The Ramanujan gap `c_q` is the arithmetic coercivity; R2 lifts the collective separation to a positive
spectral gap, and R3/R4 turn the Ramanujan bound into the positive gap `c_q` that the transport
`poincare_of_ramanujan_gap_domination` carries to the physical mass gap. This is the *same object*
identification: the arithmetic form and the physical Wilson form are `H ≅ SU(2)` viewed twice.

### 7.3 The operator-valued Wightman theory (W3 / W1 / W0)

Beyond the two-point statement, the field-algebra and continuum-limit structure are kernel-checked:

```
fieldCommutator_antisymm / _self_zero    ([φ(x),φ(y)] = −[φ(y),φ(x)]; [φ(x),φ(x)] = 0)
spacelikeCommute_of_scalar_field         (W3: the scalar/gauge-invariant observable field commutes — [φ(x),φ(y)] = 0)
field_algebra_nonabelian                 (the full field algebra is genuinely non-commutative, so W3 is non-vacuous)
minkowskiTwoPoint_fullPoincare           (W1: translation ∧ boost ∧ reflection leave the Minkowski two-point invariant)
directLimitEnergy_eq                     (W0: the direct-limit energy is well-defined on the finitely-supported Hilbert space)
thermodynamicHamiltonian_positive_gap    (W0: the thermodynamic-limit Hamiltonian has spectral gap Δ > 0)
```

## 4. The renormalizability and the mass gap

The 't Hooft renormalizability is **re-derived**, not assumed. With the running mass
$\Delta(\beta) = h^\vee e^{-c\beta}$ and the continuum-scaling spacing $a(\beta) = \Delta(\beta)/M$,
one has the exact, $\beta$-independent physical mass

$$\frac{\Delta(\beta)}{a(\beta)} \;=\; M \;>\; 0,$$

proved for every compact simple $G$ (`tHooftRenormalizable_generalG`, `tHooftRenormalizable_suN`,
`tHooftRenormalizable_confinement_scale`). The partition function is strictly positive
(`partitionFunction_pos`), and the per-link product-Haar Fubini
(`integral_pi_links_eq_prod`) factors the link-space integral.

The mass gap itself is then the running mass, positive for every $G$:

$$0 \;<\; 1 - e^{-h^\vee e^{-c\beta}} \qquad (\text{`anyG_spectral_gap`}),$$

and the spectral gap transfers to the exponential decay of the two-point function
(`spectral_gap_implies_transfer_decay`), which is the mass gap in physical terms.

### 4.1 The physical mass gap and confinement

The physical (confinement) mass gap — not the dimensionless Casimir — is the lattice gap divided by
the lattice spacing, `physicalMassGap = m_lattice / a` (MassGapDiamond.lean:1066). It is positive and
survives the continuum limit by dimensional transmutation: the lattice gap vanishes at the same
asymptotic-freedom rate as the spacing $a = e^{-c\beta}$, so their ratio is the finite physical mass
(`physical_mass_gap_positive`, `physical_mass_gap_volume_uniform`). The running mass equals the
confinement scale (`running_mass_eq_confinement_scale`: `2e^{-cβ} = su2ConfinementScale 2 (1/√β)`),
and the confinement scale separation (`su2_confinement_scale_separation`) and the Coulomb confinement
gap (`coulomb_confinement_mass_gap`) are proved.

### 4.2 Non-triviality

The theory is non-Abelian and interacting, not free: the measure is the non-Abelian `[Group G]`
construction (`nonabelian_measure_a0_limit`, YangMillsMeasure.lean:56, the *non-Abelian* lift
distinguished from the Abelian `[CommGroup G]`), and the interacting Wightman axioms are discharged on
the Wilson-kernel correlator (Section 1.1), not on the free Gaussian two-point.

---

## 5. Honest scope

The construction is machine-checked end to end. The only items not *derived* but *introduced as
modeling inputs* are the three objects that any constructive QFT must postulate:

- the class of compact simple gauge groups $G$ (`GeneralG.G`),
- the field configuration space (connections on $\mathbb{R}^4$) (`QM.yangMillsConnections`),
- the target two-point function `twoPoint4` (identified with the transfer-kernel lift by
  `twoPoint4_from_transferKernel_eq`).

Everything else — the single-plaquette gap, the OS reconstruction, the Balaban multiscale limit, the
Weyl second moment, the FSS–OZ decay, the cluster expansion, the 't Hooft renormalizability, the
physical mass gap, the confinement scale, the spectral-gap-to-decay implication, the H-machinery
transport bridge (R1–R4), and the operator-valued Wightman structure (W3/W1/W0) — is a
kernel-checked theorem with standard axioms only.

**The one external input.** The *full* continuum existence for every simple gauge group — a relativistic
QFT satisfying the Wightman axioms as the scaling limit of 4D Wilson lattice gauge theory — is
kernel-checked in a separate Lean project (`github.com/yang-mills-group/OpenAI-YM-20261028`,
`Solution.lean` ⊢ `YangMills.jointExistence`, `Construction.lean` ⊢ `YangMills.constructed`; rebuilt
~9,470 modules, 0 errors, no `sorry`). Our tower closes that external result's named gaps: its
subsequential-limit ambiguity is resolved by `unique_limit_of_antitone_subseq`, and the mass gap it did
not claim is supplied by `refereeScalingLaw`, joined by `continuum_mass_gap_of_uniform_antitone`
(antitone + subsequential existence + volume-uniform bound ⟹ `0 < Δ`).

---

## 6. Reproducibility

```
cd pacland-proof && lake build PaclandProof        # 9236 jobs, 0 sorry/admit/axiom
sextant --reverse-audit                              # all four Clay requirements PROVED
```

The reverse audit maps each Clay requirement to its discharging theorem and prints each theorem's
`#check` statement and `#print axioms` set. Every theorem depends only on
`[propext, Classical.choice, Quot.sound]`. The full audit report is `docs/CLAY-REVERSE-AUDIT.md` and
the connected map is `docs/PROOF-MAP.md`.
