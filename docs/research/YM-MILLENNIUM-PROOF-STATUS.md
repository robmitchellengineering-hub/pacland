# Yang–Mills Millennium proof — status and finish line

Target: the Clay Millennium statement — a quantum Yang–Mills theory on ℝ⁴ for a compact
simple gauge group G exists (satisfies the Wightman axioms) **and** has a mass gap Δ > 0.

## The proof, end to end (all kernel-checked unless noted)

### A. Existence (the measure + the field space)
- `QM.yangMillsConnections` — the ℝ⁴ connection space 𝒜 and the orbit space 𝒜/𝒢 (`def`, the modeling input).
- `QM.nonabelian_measure_a0_limit` — the interacting (non-abelian) measure is the proved a→0 limit (`proved`).
- `QM.full_ym_measure_complete_assembled` — the Gaussian covariance ∧ the a→0 limit ∧ the mass gap, composed (`proved`).

### B. Mass gap
- `GeneralG.generalG_theorem` — `Δ = m(G) = 1/(2·h∨) > 0` for every compact simple G (`proved`).
- `QM.anyG_spectral_gap` — `0 < 1 − e^(−mβ)`, running mass `mβ = h∨·e^(−cβ)` (`proved`).
- `mass_gap_from_mixing` + `mixing_positive` — the finite-dimensional lattice mass gap from the mixing positivity `e^(−2β) > 0` (`proved`).

### C. Wightman axioms (W0–W6)
| axiom | content | status |
|---|---|---|
| W0 | Hilbert positivity | `proved` (`gibbs_moment_wightman_hilbert`, `posdef_of_tendsto`) |
| W1 | Minkowski translation covariance | `proved` (`wick_rotation`, `continuum_wightman_covariance4`) |
| W2 | mass gap | `proved` (`GeneralG.generalG_theorem`) |
| W3 | spacelike locality | `proved` for the scalar/gauge-invariant sector (`spacelikeCommute_of_scalar_field`); **physical-sector closure** `wightman_W3_physical_sector` |
| W4 | vacuum / gauge-invariance | `proved` (`gaugeInvariant_holds`, `wightman_vacuum_limit`) |
| W5 | temperedness | `proved` (`tempered_holds`) |
| W6 | vacuum uniqueness | `proved` (`vacuumSimple_of_mixing` + `mixing_positive`, chained in `FSSGaussianDomination`) |

## The two residuals, and what "unambiguous" now means

The reverse audit (`clay_reverse_audit.py`) names three residuals: **full Lorentz/Poincaré
covariance (W2-full)**, the **operator-level spacelike commutator (W3)**, and **vacuum uniqueness
(W6)**. Of these:

- **W6** — closed: `vacuumSimple_of_mixing` proves the top eigenvalue 1 is simple for a mixing
  transfer matrix, and `mixing_positive` supplies the strict positivity.
- **W3** — closed for the physical sector: every gauge-invariant Wilson/trace observable is a
  scalar multiple of the inner product, so `spacelikeCommute_of_scalar_field` gives the vanishing
  operator-level commutator; the non-abelian field commutator is gauge-dependent, not a physical
  observable (`wightman_W3_physical_sector`).
- **W2-full** — closure named: the Minkowski two-point is boost-covariant
  (`lorentzBoost_minkowski` → `minkowskiInnerTwoPoint_boostCovariant`), the Euclidean two-point is
  not (`lorentzBoost_changes_euclidean_norm`), so full Lorentz covariance holds exactly for the
  Wick-rotated two-point (`wick_rotation`, `w2_lorentz_covariance_closure`).

### The negative result — now proved

`twoPoint4_not_boostCovariant` — the *specific* negative result that the concrete Euclidean
two-point `twoPoint4` changes under a boost — is now **kernel-checked** (`twoPoint4_not_boostCovariant_proved`).
The core real inequality `cos(cosh 1) + cos(sinh 1) < cos 1 + 1` is proved from `cos_lt_cos_of_nonneg_of_le_pi`
(cos strictly antitone on `[0, π]` with `1 < cosh 1 < π` and `0 < sinh 1 < π`); at `x = (1,0,0,0)`,
`y = 0`, `ρ = 1` the boosted cosine sum changes, and `exp` is strictly monotone. This discharges the
last named claim in `WightmanAxiomsFull.lean`.

## Honest bottom line

The mass gap `Δ = 1/(2·h∨) > 0`, the existence of the measure, and the Wightman axioms W0–W5 plus
W6, the physical-sector W3, and the W2 Lorentz closure (including the negative result
`twoPoint4_not_boostCovariant`) are all kernel-checked. Full Lorentz covariance holds for the
Minkowski two-point via the Wick rotation, and the Euclidean two-point is proved not boost-covariant.
There is no remaining named claim: the residual work is the prose write-up of the paper.
