# Periodic Wilson sources · 27 December 2026

> **Status 2026-12-27 (later).** The periodic-source criterion this note describes (a cofinal
> `δ_G ∈ (0,1)` at arbitrarily late admissible horizons) is now **landed in Lean at strong coupling for
> SU(N)**: see [`SunReplicaTransport.lean`](../../pacland-proof/PaclandProof/QM/SunReplicaTransport.lean)
> (`spectral_gap_of_margin`) and the working paper
> [`docs/YM-MASS-GAP-PAPER.md`](../../docs/YM-MASS-GAP-PAPER.md). The honest split (kernel-checked vs
> paper-argument vs open) is that paper's §5; the sentence in the Conclusion below — *"the cofinal
> positive lower bound on the selected four-dimensional interacting family remains unproved"* — still
> holds for the full continuum statement.

Read the [19-page paper](../../docs/YM-Periodic-Source.pdf) and [source](../../docs/YM-Periodic-Source.tex). Start on pages 14–18 for the new calculations. Earlier [tail](PERIODIC-TAIL.md) and [five-reading](PERIODIC-GAP.md) notes retain the history and the construction references. The earlier PDFs are preserved.

**Conclusion.** A lower bound can be measured on the same Wilson time circle with no guessed candidate mass. The cofinal positive lower bound on the selected four-dimensional interacting family remains unproved. The existence input and the same-phase identification are used as specified on page 3, without a new independent verification of the external construction. Do not claim a solution on the strength of a positive finite loss or the formal implication.

## Exact point to resume

At one admissible cutoff take the aggregate of (12), even h = 2s and the two boundaries of Proposition 11. Use the same weights across separations and the actual smeared slab with its temporal links intact. Let u and v be the two shifted differences, including square roots of the weights. Choose a boundary function b. Let w and t be any sequence of interior conditional updates applied respectively to u and v, preserving both boundary projections. In (22) the quantity to compare is

    2 <2w − t, b> − ||b||² − ||t||²  ≥  4 δ ||w||² .

Require ||w|| > 0 for the ratio. The real pairing includes every prepared component. The new Lean theorem `QM.PeriodicSource.relative` gives the comparison with q = 1 − δ. In (22) take the positive part in the numerator. A negative lower bound alone is inconclusive. To disprove a proposed sign at a cutoff use U < 0 in (20). The error is the observable width from that equation.

The next proof must find one δ in (0,1), allowed to depend on the group, for which this inequality is true with arbitrarily late h in every eventual set of admissible experiments. The cutoff, trial functions and number of updates can vary. Keep fixed-reading convergence, the cover of each mixed preparation and the selected actor. Page 18 proves the exact supremum formula on paper. No rate of convergence for the trial functions across different cutoffs is required.

A specific next calculation is to bound the two residual costs after conditioning alternately on the first and last interior slices, keeping the entire boundary. For an even circle with half length H and interior slices i < j, the update from the retained i to the retained j integrates its argument at z with density

    S^i(x,z) S^(j−i)(z,y) / S^j(x,y)

against spatial Haar, where x is the near endpoint and y the retained j slice. The opposite update uses the suffix ending at the far boundary. This is the operation in `four_d` of the test script. Keep the two estimates together under the original squared half-kernel weight and normalize the residual cost by ||w||². An absolute error small in lattice units can still dominate this denominator. The lower bound from the worst full-slice row in (21) degenerates when m exp(−2 B n_e) goes to zero. The near-minus-far loss in (19) is an alternative if direct estimates on the two costs are too large.

## Scope and pins

The branch `review/ym-periodic-gap-dec27` was based on `78587a3b5538936df78e90ef7b62ae543cb7f62a`. Earlier work on this branch ended at `a45bdd47ccc14adfe27f4cc20abf73967ff4e410`. Selected-phase input is [a46922f4](https://github.com/robmitchellengineering-hub/pacland/blob/a46922f4e12c5f1dd30d227b6fdb65dee105d6a4/docs/YANG-MILLS-INTEGRATED.pdf). The parallel `ymm-statement` head checked was `a02914eb3e285bbd2030d7385c92ef2efcb699af`.

* [PeriodicSource.lean](../../pacland-proof/PaclandProof/QM/PeriodicSource.lean) was checked standalone using Lean 4.35.0 and the cached Mathlib revision 56a00585, with the two earlier modules as dependencies. The abstract paired readings, projection identities and physical limit hypotheses are explicit. No full repository build or external kernel replay is claimed. The Wilson conditional factorisation, heat-bath convergence, fixed-slice estimate and (23) are paper arguments.
* [check_periodic_source.py](check_periodic_source.py) verifies two-sided trial errors by exact arithmetic in a binary half. It separately tests 36 one-loop S3 settings for both parities and 12 four-dimensional S3 settings at one spatial site with three coupled loops. For the latter it checks the full 216-state floating-point trace against an integer transfer on 49 gauge orbits with cleared scalar factors. Signs of the periodic differences use exact rational values. The trial intervals and the six relative estimates are numerical. The control group is finite. These are tests of algebra and of the implementation.
* PDF revision `ebdbc52ee71d8eeb7357b4761595c7832d7ac468` has SHA-256 `234822171390f9316db6bf88a6dd5d9f15b84872a5f0d9cd1a78e191a6ed3939`. Two TeX passes gave 19 pages with no overflow or warning. The earlier 18-page working copy was expanded with the threshold recovery calculation before the PDF was committed.

## Project replay

```sh
(cd pacland-proof && lake build PaclandProof.QM.PeriodicTail && lake env lean PaclandProof/QM/PeriodicSource.lean)
OPENBLAS_NUM_THREADS=1 python3 research/yang-mills/check_periodic_source.py
(cd docs && pdflatex -halt-on-error YM-Periodic-Source.tex && pdflatex -halt-on-error YM-Periodic-Source.tex)
```

## Recorded output

The 1+1 dimensional sweep details are omitted below. The script prints every case. In the 4D tests the number of updates counts switches after initially conditioning on slice 1.

```text
'QM.PeriodicSource.loss_balance' depends on axioms: [propext, Classical.choice, Quot.sound]
'QM.PeriodicSource.defect' depends on axioms: [propext, Classical.choice, Quot.sound]
'QM.PeriodicSource.width' depends on axioms: [propext, Classical.choice, Quot.sound]
'QM.PeriodicSource.preserve' depends on axioms: [propext, Classical.choice, Quot.sound]
'QM.PeriodicSource.of_score' depends on axioms: [propext, Classical.choice, Quot.sound]
'QM.PeriodicSource.relative' depends on axioms: [propext, Classical.choice, Quot.sound]
'QM.PeriodicSource.eventual_pass' depends on axioms: [propext, Classical.choice, Quot.sound]
'QM.PeriodicSource.spectrum_of_trials' depends on axioms: [propext, Classical.choice, Quot.sound]
Rational bounds by sign {-1: 114, 0: 18, 1: 12}
Periodic cases by (sign, odd) {(-1, 0): 17, (-1, 1): 16, (1, 0): 1, (1, 1): 2}
relative base 1.5 M 14 trial +0.6325257 exact +0.6327062
4D base 1.5 M 14 h 2 q 0.2 value -0.001217589 updates 1 bracket [-0.001217721, -0.001217441]
4D base 1.5 M 14 h 2 q 0.8 value +0.0125972 updates 1 bracket [+0.0125949, +0.01259903]
relative base 1.5 M 18 trial +0.6653528 exact +0.665355
4D base 1.5 M 18 h 2 q 0.2 value -0.0009677978 updates 1 bracket [-0.0009677996, -0.0009677961]
4D base 1.5 M 18 h 2 q 0.8 value +0.01337947 updates 1 bracket [+0.01337944, +0.01337949]
relative base 2.0 M 14 trial +0.3247113 exact +0.3272882
4D base 2.0 M 14 h 2 q 0.2 value -0.006540293 updates 1 bracket [-0.006561473, -0.006523537]
4D base 2.0 M 14 h 2 q 0.8 value +0.007044476 updates 1 bracket [+0.006980816, +0.007117316]
relative base 2.0 M 18 trial +0.4252801 exact +0.425609
4D base 2.0 M 18 h 2 q 0.2 value -0.004749816 updates 1 bracket [-0.004752025, -0.004748221]
4D base 2.0 M 18 h 2 q 0.8 value +0.011449 updates 1 bracket [+0.01144259, +0.01145677]
relative base 3.0 M 14 trial +0.09012831 exact +0.09950796
4D base 3.0 M 14 h 2 q 0.2 value -0.007507929 updates 1 bracket [-0.007667194, -0.007248453]
4D base 3.0 M 14 h 2 q 0.8 value -0.004308326 updates 1 bracket [-0.004551588, -0.004000512]
relative base 3.0 M 18 trial +0.1723768 exact +0.1756962
4D base 3.0 M 18 h 2 q 0.2 value -0.005759835 updates 1 bracket [-0.005797735, -0.005704144]
4D base 3.0 M 18 h 2 q 0.8 value -0.0008969089 updates 1 bracket [-0.0009668935, -0.0008233578]
4D finite cases by sign {-1: 8, 1: 4}
```
