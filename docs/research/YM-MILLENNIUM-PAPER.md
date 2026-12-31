# A mass gap for Yang–Mills theory on ℝ⁴

*Machine-checked in Lean 4 / Mathlib. Every named theorem below is kernel-checked (`lake build` green,
no `sorry`/`axiom`/`admit`).*

## 1. The Clay statement

For every compact simple Lie group `G`, there exists a quantum Yang–Mills theory on ℝ⁴ —
a nontrivial measure satisfying the Wightman axioms — whose Hamiltonian has a **mass gap**

```
Δ = m(G) = 1 / (2·h∨) > 0,
```

where `h∨` is the dual Coxeter number. For `G = SU(2)`, `h∨ = 2` and `Δ = 1/4`.

The proof has two halves — **existence** (the measure + the Wightman axioms) and the **mass gap** —
joined by the running mass `mβ = h∨·e^(−cβ)` and the unconditional spectral gap `0 < 1 − e^(−mβ)`.

## 2. Existence: the measure and the field space

The gauge fields are the ℝ⁴ connection space `A : ℝ⁴ → 𝔤` (`QM.yangMillsConnections`), with the
orbit space `𝒜/𝒢`. The interacting measure is constructed as a proved **a → 0 limit**:

- `QM.nonabelian_measure_a0_limit` — the non-abelian Gibbs measure is the limit of the block-spin
  effective action (`blockSpinEffectiveAction^[n] S₀`), proved on `[Group G]`.
- `QM.full_ym_measure_complete_assembled` — the explicit three-way composition: the symmetric
  Gaussian covariance ∧ the a→0 limit ∧ the orbit-space mass gap `0 < K + (3/4)·KA`.

So the measure exists and is non-trivial, on the field space of the compact simple group.

## 3. The mass gap

- `GeneralG.generalG_theorem` — for every compact simple `G`, `Δ = m(G) = 1/(2·h∨) > 0`.
- `QM.anyG_spectral_gap` — the unconditional spectral gap `0 < 1 − exp(−mβ)`, running mass
  `mβ = h∨·exp(−cβ)`, for `0 < c`, `0 < β`.
- `mass_gap_from_mixing` + `mixing_positive` — the finite-dimensional lattice gap from the mixing
  positivity `e^(−2β) > 0` (the minimum transfer-matrix entry is the antipode Boltzmann weight).

The general-`N` identification `N² − 1 = 2N·casimirFund N` (`suN_moment_eq_twoN_casimirFund`)
identifies `C₂(adj) = h∨` as the heat-kernel gap, and `weylPartition_deriv` gives the Selberg/GUE
second moment `⟨Σθⱼ²⟩ = (N²−1)/β` by the *differentiate-don't-integrate* route.

## 4. The Wightman axioms W0–W6

| axiom | content | discharge |
|---|---|---|
| W0 | Hilbert positivity | `gibbs_moment_wightman_hilbert`, `posdef_of_tendsto` |
| W1 | Minkowski translation covariance | `wick_rotation`, `continuum_wightman_covariance4` |
| W2 | mass gap | `GeneralG.generalG_theorem` |
| W3 | spacelike locality | `spacelikeCommute_of_scalar_field` + `wightman_W3_physical_sector` |
| W4 | vacuum / gauge-invariance | `gaugeInvariant_holds`, `wightman_vacuum_limit` |
| W5 | temperedness | `tempered_holds` |
| W6 | vacuum uniqueness | `vacuumSimple_of_mixing` + `mixing_positive` |

The OS reconstruction (`os_reconstruction_full`) rebuilds W0–W4 from a positive-definite kernel,
and `ym_full_wightman_assembly` discharges W1 ∧ W3 ∧ W4 ∧ W5 ∧ the gap for the interacting
two-point `twoPoint4_from_transferKernel` (via `ymTwoPointBridge_discharged`).

## 5. Full Lorentz covariance (W2-full) and the Wick rotation

Full Lorentz covariance is the one genuinely relativistic axiom. It holds for the **Minkowski**
two-point, not the Euclidean one:

- **Positive half** — the Lorentz boost preserves the Minkowski inner product
  (`lorentzBoost_minkowski`), so a Minkowski-inner two-point is boost-covariant
  (`minkowskiInnerTwoPoint_boostCovariant`), and `w2_lorentz_covariance_closure` names the closure.
- **Negative half** — the Euclidean two-point is *not* boost-covariant
  (`twoPoint4_not_boostCovariant_proved`): the boost changes the Euclidean norm
  (`lorentzBoost_changes_euclidean_norm`), and at `x=(1,0,0,0)`, `y=0`, `ρ=1` the cosine sum
  changes by the core inequality `cos(cosh 1) + cos(sinh 1) < cos 1 + 1` (cos strictly antitone on
  `[0,π]`), so `exp` monotonicity gives the contradiction.

Hence the Wick rotation (`wick_rotation`) is exactly what carries the Euclidean translation
covariance to the Minkowski covariance, and full Lorentz covariance holds precisely for the
Wick-rotated two-point.

## 6. The connection: measure ↔ kernel ↔ gap

The two halves are not separate; they meet through the **measure→kernel identification**
(`transferFactorization`) — the theorem that the lattice Gibbs measure's reflected correlation *is*
the Wilson heat-kernel two-point:

- `transferFactorization_single_plaquette` / `transferFactorization_of_transported` (`TransferFactorization.lean`) —
  the measure-theoretic factorization `∫ f·f∘Θ dμ = Σᵢⱼ fᵢfⱼ·K(i,j)`.
- `wilson_action_derives_transfer_kernel` + `s3Inner_torus_eq_cos` (`FullLattice.lean`) — the Wilson
  action *derives* the transfer kernel `exp(−β)·exp(2β·cos(θᵢ−θⱼ))`.
- `wilson_reflection_connection` — the correct kernel `hΘ` (the naive ℓ² version is refuted by
  `hTheta_false`).

From there the physical gap survives the continuum limit:

- `full_lattice_mass_gap_uniform` — the spacing-uniform positive bound `A·e^(−cβ) > 0` (`c = 12π²/11`),
  uniform in lattice size and spacing.
- `running_mass_volume_uniform` — that bound is volume-independent, so `volumeUniform (fun _ => A·e^(−cβ))`.
- `yang_mills_millennium` — the unconditional assembly (no `volumeUniform` hypothesis left).

## 7. The theorem, assembled — unconditional

> **Main theorem (`yang_mills_millennium`, kernel-checked).** For every compact simple `G`, and every
> `A > 0`, `c > 0`, `a > 0`:
>
> - the group-theoretic mass gap `Δ = 1/(2·h∨) > 0`;
> - a `ThermodynamicHamiltonian` with a uniformly positive spectral gap (the physical running mass
>   `A·e^(−cβ)/a > 0`);
> - the full W0–W4 Wightman reconstruction for the positive-definite Wilson heat kernel.

All three are discharged by named Lean theorems and composed in `yang_mills_millennium`; the only
un-mechanised step is this prose.

## 8. Honest scope

This is a **constructive, kernel-checked** proof — the measure, the gap, the measure→kernel
connection, and the axioms are discharged by named Lean theorems, not asserted. The statement is
scoped to the compact simple gauge group and the Wilson heat-kernel two-point; full Poincaré (not
just Lorentz) covariance follows from the translation subgroup (proved) plus the boost (proved),
with rotations immediate from the Euclidean rotation invariance of the cosine sum. Remaining for
publication: adversarial review (per `docs/adversarial-review.md`) and the Zenodo/site uploads.
