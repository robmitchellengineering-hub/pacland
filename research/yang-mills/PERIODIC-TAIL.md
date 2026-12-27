# Yang–Mills periodic returns | 27 December 2026

> **Status 2026-12-27 (later).** The "new spectral implication" this note reports is now extended to a
> checked transport from the coupled SU(N) covariance bound to `spectrum ⊆ [0,q]∪{1}` — see
> [`SunReplicaTransport.lean`](../../pacland-proof/PaclandProof/QM/SunReplicaTransport.lean) and
> [`docs/YM-MASS-GAP-PAPER.md`](../../docs/YM-MASS-GAP-PAPER.md). The sentence below — *"the common
> positive gap on the selected interacting four-dimensional Wilson family is still unproved"* — remains
> true for the continuum statement.

Start with the [13-page integrated paper](../../docs/YM-Periodic-Tail.pdf) and [LaTeX source](../../docs/YM-Periodic-Tail.tex). The [previous handoff](PERIODIC-GAP.md) maps the separate selected-phase, main and RG branches and exact construction inputs. The eight-page [earlier paper](../../docs/YM-Periodic-Gap.pdf) is archived on this branch.

**Status.** The new spectral implication has passed Lean. The common positive gap on the selected interacting four-dimensional Wilson family is still unproved. Do not report a Millennium solution on the basis of the word-specific estimate, the angular limit or an arbitrary stationary cylinder.

## What changed

The previous target was a signed five-reading inequality for every mixed preparation. [PeriodicTail.lean](../../pacland-proof/PaclandProof/QM/PeriodicTail.lean) now shows that a single positive aggregate tested at arbitrarily late admissible separations suffices. In Theorem 8 the finite error for each fixed preparation falls as 4qK/h. This keeps excited input levels. Only five fixed readings have to converge for that implication. The application uses the external construction and the mathematical arguments on pages 3–4. The standalone formal statements do not instantiate the external witness.

The positive sum in (12) includes an expanding dense list of **mixed** preparations. Give each fixed test an eventual positive weight floor. Keep the weights fixed across all separations of the experiment. Arbitrarily changing the list to hide a failing mode invalidates the implication. Use a separate experiment at each cutoff, with its original mesh, physical period and renormalised insertions.

On paper, the external low-energy bound and the selected-word argument give (16). The rate can be attained by a gapless spectral density. This is a counterexample to inferring the gap from this power estimate alone, not a counterexample to Yang–Mills.

## Next mathematical operation

1. Target equation (17) on page 12. For fixed group and external witness choose a candidate 0 < q < 1. Use the difference observable G and the signed source q times its h-shift minus its (h+1)-shift. Preserve the reflected adjoint and the sign. The source-free partition and the one-point terms cancel exactly.
2. Differentiate the interacting RG history with respect to both sources on that same torus. Keep their mixed derivative together through each scale, including terms where the two derivatives hit different factors. The constant part of the logarithm cancels. No estimate of the mixed sign follows from convexity, absolute bounds, or the one-point response. The admissible periods can grow before the late test. A fixed test near the midpoint may fail due to reversal.
3. Prove a nonnegative aggregate mixed derivative on cofinally many admissible cutoffs with unbounded h, one common q, and the fixed-time cover of Theorem 8. A loss of order 1/h fails. Alternatively use the compact-error estimate (9). If deriving a bound with errors, check that they can actually be absorbed by the signed margin. An absolute error tending to zero at a moving horizon is not sufficient by itself.

## Verification

Both local modules were recompiled in order using Lean 4.35.0 and the cached Mathlib revision 56a00585. Both returned exit code 0. The checks below were standalone, without rebuilding all of PACLAND or the external theory. For normal project replay run these commands from the repository root.

```sh
(cd pacland-proof && lake build PaclandProof.QM.PeriodicGap && lake env lean PaclandProof/QM/PeriodicTail.lean)
OPENBLAS_NUM_THREADS=1 python3 research/yang-mills/check_periodic_gap.py
OPENBLAS_NUM_THREADS=1 python3 research/yang-mills/check_periodic_tail.py
(cd docs && pdflatex -halt-on-error YM-Periodic-Tail.tex && pdflatex -halt-on-error YM-Periodic-Tail.tex)
```

For a measured mixed Gram sequence use `python3 research/yang-mills/check_periodic_tail.py --input readings.npz --q 0.8`. Input R has axes time, left preparation and right preparation. The mixed entries must be from one cutoff. The diagnostic uses zero additional M weights and reports unresolved ratios as NaN. It checks finite Hermitian matrices, a negative direction and Schur pivots. Its floating-point tolerances cannot certify a continuum conclusion.

After compiling the paper we additionally enumerated paths in periodic two-state systems. Starting from a site at +1 and its reflection at −1, the return lag is n+2. Two initial endpoint-index errors in test loops were corrected using the reflection identity. The direct mixed source coefficients and independent transfer calculation agreed at all 180 settings. Both signs occur. The 469 failed late tests below also concern candidate q values on finite controls. They are expected and distinct from script failures.

PDF SHA-256 `480d4ce47ea6db70aa99dd03aa8b9a8471bb41c1759261a000db9a5892699fea`.

### Axiom reports and tail test output

```text
'QM.PeriodicGap.pair_expansion' depends on axioms: [propext, Classical.choice, Quot.sound]
'QM.PeriodicGap.five_of_spectrum' depends on axioms: [propext, Classical.choice, Quot.sound]
'QM.PeriodicGap.cyclic_bound' depends on axioms: [propext, Classical.choice, Quot.sound]
'QM.PeriodicGap.split_domination' depends on axioms: [propext, Classical.choice, Quot.sound]
'QM.PeriodicGap.spectrum_of_ordered_five' depends on axioms: [propext, Classical.choice, Quot.sound]
'QM.PeriodicTail.fourth_drop' depends on axioms: [propext, Classical.choice, Quot.sound]
'QM.PeriodicTail.pair_square' depends on axioms: [propext, Classical.choice, Quot.sound]
'QM.PeriodicTail.finite_steps' depends on axioms: [propext, Classical.choice, Quot.sound]
'QM.PeriodicTail.finite_margin' depends on axioms: [propext, Classical.choice, Quot.sound]
'QM.PeriodicTail.spectrum_of_aggregate' depends on axioms: [propext, Classical.choice, Quot.sound]
Exact cases 816 late passes 347 late failures 469
Mixed, singular, shrinking-weight and 1000 exact gapless controls passed
Exact mixed source signs (negative, zero, positive) [145, 0, 35]
S3 beta 0.4 M 24  early 0.00754395  pre-midpoint 0.0152954  min margin 0.00326083
S3 beta 0.4 M 36  early 0.00754395  pre-midpoint 0.0153121  min margin 0.00326083
S3 beta 0.4 M 60  early 0.00754395  pre-midpoint 0.0153496  min margin 0.00326083
S3 beta 1.1 M 24  early 0.086751  pre-midpoint 0.185165  min margin 0.0178211
S3 beta 1.1 M 36  early 0.0867509  pre-midpoint 0.188526  min margin 0.0178211
S3 beta 1.1 M 60  early 0.0867509  pre-midpoint 0.192925  min margin 0.0178211
S3 beta 2.0 M 24  early 0.293609  pre-midpoint 0.566846  min margin 0.00293377
S3 beta 2.0 M 36  early 0.293369  pre-midpoint 0.571907  min margin 0.00293238
S3 beta 2.0 M 60  early 0.293369  pre-midpoint 0.576454  min margin 0.00293238
S3 beta 4.0 M 24  early 0.73344  pre-midpoint 0.947534  min margin 1.13637e-06
S3 beta 4.0 M 36  early 0.69749  pre-midpoint 0.956407  min margin 1.15342e-06
S3 beta 4.0 M 60  early 0.689381  pre-midpoint 0.96162  min margin 1.15691e-06
```
