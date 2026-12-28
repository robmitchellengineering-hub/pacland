# Spectral predictions from sparse experimental readings

28 December 2026 · [Frozen protocol](XRAY-PROTOCOL.md) · [Predictions and recipes](XRAY-PREDICTIONS.csv) · [CLI](../../../../docs/H-OPERATIONS.md)

**Result.** From six experimental spectra with the transition names replaced
by identifiers, the learner found 15 signed relations on 19 lines. Their
span equals the full space of cycle equations on the corresponding ten
energy levels. Applying them to eight other elements yielded 57 withheld
predictions. Median absolute error was **1.002 eV**. One line, Dy L2M5,
missed the wider band. The archived replay requires the miss to remain
visible.

This is a finite test of the operational H machinery for recovering linear
properties under incomplete observation. It does not identify the marked
H group with an atomic system or settle its open measurements.

## Split and results

The [learner](../../../../src/pacland/h_circuits.py),
[training tables](../../../../docs/examples/h-xray-train.json), [scoring
code](xray_trial.py) and [protocol at a6404a90](https://github.com/robmitchellengineering-hub/pacland/commit/a6404a9048544493139df6fe38084be6249624e9)
were committed before fetching the eight [test tables](../../../../docs/examples/h-xray-targets.json).
The training elements were Mo, Sn, Gd, W, Au and Th. This was a
retrospective test on public data. Training spectra and the form of the
data were inspected during development.

| Element | Eligible direct | In learned model | Inputs | Predicted | Within 1× | Within 3× |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Ag | 18 | 14 | 9 | 5 | 5 | 5 |
| Xe | 11 | 11 | 8 | 3 | 1 | 3 |
| Ba | 17 | 14 | 8 | 6 | 5 | 6 |
| Dy | 21 | 15 | 8 | 7 | 5 | 6 |
| Ta | 23 | 17 | 8 | 9 | 8 | 9 |
| Pt | 33 | 19 | 9 | 10 | 7 | 10 |
| Pb | 39 | 19 | 9 | 10 | 9 | 10 |
| U-238 | 29 | 16 | 9 | 7 | 7 | 7 |
| **Total** | **191** | **125** | **68** | **57** | **47** | **56** |

**Coverage matters.** 66 eligible readings lie outside the learned model.
Uranium returned two mass numbers. The table above uses U-238. The
separate U-233 run has only KL2 and KL3, both needed as inputs. It adds
no predictions. Isotopes were never pooled. The lead HTML omitted the
blend column. The [NIST tab export](https://physics.nist.gov/cgi-bin/XrayTrans/search.pl?download=tab&element=Pb&lower=&units=eV&upper=)
identified the six blended rows excluded there.

The scaled-spectrum control had a median absolute error of 663.441 eV.
The learned recipe had smaller error on 56 of the 57 pairs. The exception
was Pt L2M5 (10.77 eV versus about 1.75 eV). Scaling an entire spectrum
by one factor is a simple control. This comparison is not a contest with
modern atomic structure calculations.

For a linear recipe with coefficients a, the combined radius is the sum
of |a| times the quoted input uncertainties plus the withheld uncertainty.
The bands use one and three times that quantity. They are descriptive
sensitivity tests. They are neither sigma levels nor independent coverage
probabilities. Actual peaks can shift or overlap and measurements can
share references, calibration and systematic errors.

## What the algorithm inferred

1. **Search.** Align columns by transition across the training tables,
   shuffle once with seed 814 and hide the names. Do not supply a shell
   graph or theoretical energies. Test 60,536 three- and four-term signed
   sums up to overall sign, with at least four complete training cases per
   sum. Retain a sum only if it closes within three summed uncertainties
   on every complete case. The threshold and support were selected on
   training data. All 15 surviving equations are used.
2. **Plan.** Let A contain those relation rows. Form a basis N of its
   rational nullspace. For available labels S the required count of
   exact coordinate readings is rank of N restricted to S. Fewer cannot
   recover every member of the model on S. Independent rows suffice by
   linear combination. The code verifies this using Sextant's
   [information gain](../../../../src/pacland/operational_reconstruction.py).
   Greedy independent row selection ordered by median training uncertainty
   gives a minimum total cost basis for those costs, by the basis exchange
   argument. It need not minimize prediction error. No withheld target
   values or uncertainties enter this selection. The returned recipes are
   checked by exact matrix multiplication.
3. **Independent check of the relation space.** Restore names and let D
   have a row with +1 at the first endpoint and −1 at the second. The
   [replay](verify_xray.py) checks AD = 0, rank(A) = 10 and rank(D) = 9,
   with 19 coordinates. Thus im(D) is contained in ker(A) and both have
   dimension nine. They are equal. Equivalently the learned relation
   space is ker(Dᵀ). This exact identity concerns the ideal linear
   model. The measured energies need not obey it exactly. The result
   does not establish unique recovery of a labelled graph from numbers.

## The dysprosium disagreement

The withheld prediction uses L3M5 + L2M4 − L3M4. Substituting the three
direct readings gives 6495.27 + 7247.80 − 6457.72 = **7285.35 eV**.
The [NIST Dy table](https://physics.nist.gov/cgi-bin/XrayTrans/search.pl?element=Dy&trans=All&units=eV)
reports **7277.2(13) eV** for L2M5. The 8.15 eV residual exceeds the
6.12 eV wider band. The theory column lists 7285.7(12) eV. It was
consulted for interpretation after scoring and was never an input.
The experimental source is [reference 44](https://physics.nist.gov/PhysRefData/XrayTrans/Html/refs.html).

The following are **post-hoc diagnostics**. They do not change the score.

* The L2−L3 spacing from M1 and from the K lines instead predicts
  7286.44 and 7285.94 eV. All three recipes share L3M5.
* In the 15-line supported Dy table the full system at multiplier three
  is inconsistent. Removing L2M5 admits 7284.13–7287.57 eV for that
  difference. Removing L3M5 instead admits 6490.54–6491.79 eV for L3M5.
  These are the only two single deletions that restore consistency.
  The remaining seven test spectra are jointly compatible at this setting.
* On all 21 eligible Dy readings **no single deletion suffices**. There
  are seven two-deletion possibilities. An exhaustive check of every
  singleton and pair independently verifies the search. These are
  sensitivity checks on an ideal level model. They do not justify editing
  the reference data.

The [balance checker](../../../../src/pacland/h_balance.py) translates
each interval for a difference into two directed upper bounds. A negative
cycle is an explicit contradiction. Otherwise shortest-path potentials
give a simultaneous assignment. Any repair must hit the exhibited cycle.
After each possible first deletion, a second contradiction gives the
candidates for the second deletion. This proves completeness for the
reported minimum sets of size one or two. Shortest paths in both directions
bound a missing difference sharply, with an unbounded result for disconnected
endpoints.

## Separate fluorescence study

The second [protocol](XRAY-TRANSFER.md) was recorded [before scoring](https://github.com/robmitchellengineering-hub/pacland/commit/1280ce197aca5097cdcca7811448169deaf9be1c).
The same learner and training spectra were applied to peak estimates in
[Fowler et al., tables 3–6](https://tsapps.nist.gov/publication/get_pdf.cfm?pub_id=931067).
The [snapshot](../../../../docs/examples/h-xray-peaks.json) lists peak
estimate and three quoted uncertainty terms in eV. Only supported
single-line assignments were scored. Exclude the unresolved L2M4+L1M2
features in Pr and Nd, the Tb L1M5+L3O1 feature and the question-marked
Tb L2M1 estimate. The uncertainty terms are combined in quadrature and
rounded upward to 0.01 eV.

| Spectrum | Inputs | Withheld | Absolute error in eV |
| --- | ---: | --- | ---: |
| Pr | 7 | L1M4 | 1.76 |
| Nd | 7 | L1M4 | 1.11 |
| Tb | 8 | None identifiable from the other seven | — |
| Ho | 8 | L1M4 and L3M1 | 0.79 and 0.74 |

Three of four fell inside one combined radius, all four within three.
The small number of testable lines limits the conclusion.

**Exploratory observation.** Fowler et al. discuss possible overlap of
the Lβ′ satellite and forbidden L2M5 feature. The separate satellite
entries are excluded from fitting and scoring. Comparing their centers
with L3M5 plus the L2−L3 spacing gives offsets of −11.85, −5.51, −8.59
and −7.84 eV for Pr, Nd, Tb and Ho respectively. Use the M4 spacing
where available and M1 otherwise. This suggests checking line assignment
and resolution in the original Dy spectrum. It does not identify that
feature. None of these four spectra is Dy.

## Reproduce

~~~sh
export PYTHONPATH=src
python3 -m pacland.sextant h demo circuits
python3 -m pacland.sextant h demo balance
python3 -m pacland.sextant verify h-xray
cd scripts/h-reconstruction/results/deck-prime-bridge
python3 verify_xray.py --json
python3 xray_report.py > /tmp/xray-review.csv
cmp XRAY-PREDICTIONS.csv /tmp/xray-review.csv
~~~

The CSV is rounded for inspection. The JSON retains rational arithmetic.
The CLI demonstration uses readable labels, while the archived test uses
the shuffled IDs. The NIST data source is [SRD 128](https://physics.nist.gov/PhysRefData/XrayTrans/Html/search.html).
Its [experimental methodology](https://physics.nist.gov/PhysRefData/XrayTrans/Html/experimental.html)
describes linked and rescaled observations. Use the exact query pattern
and exclusions in the protocol. No Lean verification or universal
identification of H is claimed.
