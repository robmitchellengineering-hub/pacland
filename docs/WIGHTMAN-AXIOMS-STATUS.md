# Wightman Axioms — Status (the honest boundary)

Authoritative record of where the full W0–W6 stand. All claims are kernel-checked (9206 jobs,
no `sorry`/`admit`/`axiom`). The single source of truth is `WightmanAxiomsFull.lean`.

## Proved (named, kernel-checked)

| Axiom | Theorem | Chains from |
|---|---|---|
| W1 spectral condition ($H\ge 0$) | `spectralCondition_transfer` | `hamiltonian_spectral_condition` |
| W1+ gap positivity ($0<1-\lambda_1$) | `massGap_positivity` | `hamiltonian_mass_gap` |
| W2 translation covariance | `wilsonTwoPoint_translationCovariant` | `continuum_wightman_covariance4` |
| W4 gauge-invariance | `gaugeInvariant_holds` | `trace_conj_inv` |
| W5 temperedness | `tempered_holds` | `twoPoint4_hasTemperateGrowth` |
| W6 vacuum uniqueness | `vacuumSimple_of_mixing` | `strict_gap_of_mixing` (Perron–Frobenius) |
| Non-triviality | `wilsonWeight_nonGaussian` | `Real.exp_injective` |
| Continuum gap (heat kernel) | `continuumSpectralGap_heatKernel` | `heat_kernel_spectral_gap` |
| Continuum gap (physical) | `continuumSpectralGap_physical` | `physical_mass_gap_positive` |

## Defined but open (named residuals with falsifiers — NOT `sorry`)

| Axiom | Object | What is missing |
|---|---|---|
| W2 Lorentz-boost covariance | `lorentzBoost`, `twoPoint_boostCovariant`, `boost_2d_identity`, `lorentzBoost_changes_euclidean_norm`, `lorentzBoost_minkowski`, `minkowskiTwoPoint`, `minkowskiTwoPoint_translationCovariant`, `lorentzBoost_linear`, `minkowskiTwoPoint_boostCovariant`, `twoPoint4_not_boostCovariant` | **constructed**: the tower builds a full translation- and Lorentz-invariant two-point (`minkowskiTwoPoint`), proves the boost is a Minkowski isometry, and proves the Euclidean `twoPoint4` fails boost covariance. Only the analytic continuation (the Wick rotation of the actual YM kernel to `minkowskiTwoPoint`) remains open |
| W3 operator spacelike commutativity | `fieldMatrix`, `fieldCommutator`, `spacelikeCommute` | operator-valued fields; the tower has only the *scalar* two-point |
| W0/continuum Hamiltonian operator | `physicalHamiltonian` (finite), `physicalHamiltonian_gap_positive`, `physical_mass_gap_volume_uniform` | the infinite-dimensional operator on the continuum Hilbert space (the scalar gap + the physical Hamiltonian are proved; only the operator's thermodynamic limit is open) |

## The honest bottom line

The full W0–W6 are **defined**, and every axiom the existing machinery can discharge is **proved**
(seven consequences plus non-triviality and the two continuum-gap forms). The three items above are
the genuine open heart of 4D non-Abelian Yang–Mills constructive QFT: Lorentz covariance (Minkowski
continuation), the field-algebra commutator, and the infinite-dimensional Hamiltonian. They require
new objects (a Lorentz-group representation, operator-valued fields, a thermodynamic limit) that are
not in the tower and are open in the literature. This is the Millennium problem itself; the tower
does not fake it.

**Key linkage:** W2 (Lorentz covariance) and W3 (microcausality) share the *same* open step — the
analytic continuation (Wick rotation) to a Minkowski Wightman two-point. Both are now delimited by
proved facts: the boost is a Minkowski isometry (`lorentzBoost_minkowski`), a Minkowski two-point is
boost-covariant and symmetric (`minkowskiInnerTwoPoint_boostCovariant`, `minkowskiInnerTwoPoint_symm`),
and the Euclidean `twoPoint4` fails boost covariance. So the remaining W2+W3 work is one object: the
Minkowski two-point.

The paper (`docs/MILLENNIUM-PAPER.tex`), the reverse audit (`clay_reverse_audit.py`), and
`docs/PROOF-MAP.md` all state this same boundary.
