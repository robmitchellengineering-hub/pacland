# Rational cubic rank candidate
Repeated CUBIC-SOURCE-MOD101 elimination over floating point, then
scaled the resulting 324 x 80 relation matrix by 64 and rounded to
integers. Maximum deviation from integer after scaling 1.024e-12.
Exact BigInt fraction-free row elimination of reconstructed matrix
gave rank 27, quadratic rank 3, agreeing with F101.
This is strong evidence for degree-three Lie dimension 8, but not
a rational certificate: the coefficient reconstruction has not
been verified by exact substitution. Do not claim all five source
cubics survive until exact rational replay.
If rank 27 is certified, gr_3 is the full free three-generator
degree-three Lie space, and the five-dimensional quaternion kernel
is genuine extra structure. The current algebra is then a quotient,
not the complete rational graded model.
Next: replay using Fraction or exact rational arithmetic from the
archived presentation; extract explicit independent cubic words and
compare their images in higher quaternion jets. No Lean replay.
