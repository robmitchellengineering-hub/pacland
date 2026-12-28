# Fixed comparison on historical energy conversions

The inputs are the 56 non-diagonal energy relationships in each edition
of the CODATA tables bundled by SciPy 1.17.0. Labels use a common shuffle
with seed 813. This is a retrospective evaluation on public data. The
extractor necessarily sees the names to align columns. The learner sees
only decimal strings indexed by numbers. The names and some sample values
were visible during source inspection. No claim of prospective blinding
is intended.

Train on 2006, 2010 and 2014. Use [these inputs](../../../../docs/examples/h-codata-train.json)
and [this learner](../../../../src/pacland/h_network.py). Assume a complete
directed ratio table. Infer reciprocal pairs and signed products on three
distinct representative edges. Recover vertices from triangle incidence.
Check that all training intervals simultaneously admit a ratio model.
Assume ordinary printed values are rounded to nearest, values with ellipses
are truncated and exact terminating values are point intervals.

## Freeze before evaluating the 2018 and 2022 tables

* The structural model uses 28 reciprocal pairs and 56 triangles. Read
  labels **1, 2, 4, 3, 6, 7, 5** in each target. Predict 49 others.
* The augmented model adds the sole surplus product **20 × 42 / 28 = 1**
  where numbers denote labels. Read **1, 2, 4, 3, 17, 5** in each target.
  Predict 50 others. Keep this model separate even if both succeed.
* Freeze each formal monomial returned by `fit` before accessing target
  values. Do not optimize the choice of labels on the target editions.
* Score individual overlap with each published decimal interval, maximum
  relative interval width (upper/lower − 1), and joint feasibility of all
  intervals under the fitted model. Count overlaps obtained by just
  carrying forward the 2014 printed intervals on the same withheld labels.
  Report failures. Compare the inferred endpoints to the withheld unit key
  up to one global reversal and a permutation of the eight nodes.

These records share physical definitions and fitted constants. This tests
the algorithm on data external to PACLAND. It does not supply independent
observations of the marked H group or 198 independent experiments.
