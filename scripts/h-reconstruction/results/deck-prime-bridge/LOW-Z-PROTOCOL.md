# Lower atomic number follow-up

The first forecast file was frozen at [638442b2](https://github.com/robmitchellengineering-hub/pacland/commit/638442b2c8c2b551bb634d222225453695112969).
On the first 16 targets the constrained fit reduced pooled median absolute
error, but across Kr and Zr its mean error exceeded that of the independently
selected model. The largest miss was 53.82 eV at Kr KM3.

Treat that entire comparison as development information for this follow-up.
Several alternative power sets and denominators were explored after seeing
Kr and Zr. A weighted curve using powers 0, 1, 2, 4, 6 and 8 of t = Z/92,
divided by 1 − t²/2, improved errors on those cases. This is an empirical
shape choice. It does not follow from a physical law.

## Second freeze

Keep the original 14 fitting elements and their original equations. Fit
no coefficients on the first 16 test spectra. Predict all 19 channels at
Fe, Ni, Zn, Ge, Se, Rb, Sr, Y and Nb before retrieving the new tables.
The five fixed forecasts are the original constrained and independent
models, the revised shape with and without H constraints, and a control
using all powers 0 through 5 under the same new denominator, constraints
and weights. The revised fits use inverse uncertainty weights with the
same first quartile floor. Compare exactly the same observed rows for
all methods. The main comparison is the pooled median absolute error
of revised against original constrained. Also report means, paired wins,
worst errors and which control worked best. No selective switching.

Apply the [original filters](CURVE-PROTOCOL.md) to the direct column
regardless of error magnitude. Some first-round direct-column entries
turned out to be asterisk-marked interpolations. Keep them in the
as-specified table and repeat scoring without them. Record coverage and
missing forecasts. These are historical data, not a prospective experiment.
