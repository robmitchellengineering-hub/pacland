# Frozen X-ray experiment

This retrospective test uses the NIST X-ray Transition Energies Database,
SRD 128. Select element, all transitions, eV. The data address is
`https://physics.nist.gov/cgi-bin/XrayTrans/search.pl?element=W&trans=All&units=eV`
with the chemical symbol substituted for W. Use the default mass entry.
Take the **experimental direct** column with the printed parenthesized
uncertainty digits. Exclude edges, missing direct values, blended lines
and direct entries flagged #, in that order. Exclude theoretical, combined
and vapor values. Preserve any missing targets in the report. No substitutions.

* Training elements are Mo, Sn, Gd, W, Au and Th.
* Test elements are Ag, Xe, Ba, Dy, Ta, Pt, Pb and U.
* Shuffle training labels with seed 814 and use the same mapping throughout.
  Fit on numerical columns without transition names. Allow incomplete tables.
* On training data explore support and tolerance. Freeze minimum support
  four and multiplier three here. Enumerate three or four distinct columns
  and signs up to simultaneous inversion. Require absolute signed sum at
  most three times the sum of quoted uncertainties on every eligible
  training row. Freeze all 15 resulting equations. No physical screening.
* For each test element supply only the available label set to the planner.
  Restrict to labels in the learned equations. Order them by median training
  uncertainty then anonymous ID. Take the first independent rows of the
  nullspace basis of the learned equations. Predict every remaining available
  supported line from those readings. No retraining, selection using target
  values or uncertainties, or dropping difficult predictions.
* For linear recipe coefficients a, define the prediction radius as
  sum of |a| times the input uncertainty. Report absolute residuals relative
  to prediction radius plus the withheld uncertainty at multipliers one
  and three. These are descriptive bands, not calibrated confidence levels.
* Compare to scaling each applicable training spectrum by the median
  target/training ratio over shared basis readings, then taking the
  median estimate across spectra. Report coverage, paired absolute errors
  in eV, medians and every miss beyond the wider band. Keep all runs.

The data source and some non-target spectra were inspected before the
test. This is an out-of-element split of one compilation. Shared
instruments, references and adjustments can correlate values. The
experiment tests the H algorithm on external observations. It does not
supply the outstanding H group measurements or prove a physical theory.
