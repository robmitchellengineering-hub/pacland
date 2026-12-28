# Forecast before reading new spectra

This is a retrospective prediction test on public NIST SRD 128 records.
The target is a line energy in eV. The only new element input is its
atomic number. The transition set, model, forecasts for all 19 channels,
comparators and scoring policy are fixed before retrieving these tables.

## Data separation

Use the first [spectroscopy trial](XRAY-RESULT.md) as development data.
Its six fit spectra determine the 15 relations. The other eight elements
are now for development only. Hold each of these eight out in turn,
across all channels, while retaining the six relation-discovery elements.
Select settings by the median of eight per-element mean absolute errors.
Refit each selected model on all 14 elements, Z = 42 to 92.
Use U-238 only. The separate fluorescence data are excluded.

Commit all 19 × 16 predictions for each method, rounded to six decimals
in eV. The new elements are Kr, Zr, Ru, Pd, Cd, Te, Cs, Ce, Sm, Er,
Yb, Hf, Re, Ir, Hg and Bi. Kr and Zr test extrapolation below the
development range. No target observations, quoted uncertainties or
availability masks enter the forecast. Do not replace unavailable elements.

## Models

* Constrained curve. Normalize each fit's x range to t in [−1,1].
  Use Chebyshev polynomials of degrees 0 through d divided by 1−bt.
  The coefficients at each degree lie in the nullspace of the 15 learned
  relations. Fit observed entries only. Use d = 1 through 5, b = 0 or
  ±j/8 for j = 1 through 5, with either uniform weights or residuals
  divided by the quoted uncertainty floored at the positive first quartile
  of that fit. Select among the 110 candidates, rejecting deficient fits.
* Independent curve. Run the same search without the 15 relations,
  choosing common settings for all channels and separate coefficients.
  This is the primary comparison.
* Same settings. Drop the relations while keeping the selected constrained
  degree, bend and weights. This isolates the effect of the equations.
* Square-root line. Fit an affine function of Z to the square root of each
  channel's energy and square its prediction.
* Local line. Use the two bracketing development readings for each channel,
  or the nearest end pair outside its support.

## Scoring

Use the same direct experimental column, eV, no edges, no blends, no
direct # flags, as in [the first protocol](XRAY-PROTOCOL.md). For multiple
mass entries use the highest mass consistently. If a table omits blend
information check the tab export. Document exclusions and unscorable
predictions. Never score against theoretical, vapor or combined values.
No model gets to abstain selectively.

The primary comparison is pooled median absolute error across all
scorable forecasts. Also report mean absolute error, paired wins, worst
residuals and summaries for interpolation and extrapolation separately.
Show per-element results to expose dependence among lines in one
spectrum. Record any losses. No probability or discovery claim follows
from a small selected set of elements. If additional diagnostics are
developed after scoring, label them as exploratory.
