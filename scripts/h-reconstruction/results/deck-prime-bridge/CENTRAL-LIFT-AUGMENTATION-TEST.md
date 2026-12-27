# Central lift augmentation test
Use the exact rational truncated Magnus quotient already constructed
through degree three. Let R be the 324 x 80 relation matrix in degrees
2 and 3. Let c be the unique radical line of the degree-two
commutator map on the four free linear variables.
For each free variable x_i, form [c,x_i] in the truncated tensor
algebra. Seek a common degree-two correction b with
[c+b,x_i] in rowspace(R) for all four i.
This is one simultaneous rational linear system: 16 unknown
quadratic coefficients plus independent relation coefficients in
each of four blocks. Equivalently project each commutator to the
quotient by R, concatenate the four vectors, and compare rank of
the correction matrix with its augmentation by the negative
commutator vector. Failure rules out a central Malcev lift.
Success only establishes an associative central lift through
degree three; require primitive b (or use logarithmic coordinates
and the three Lie degree-two corrections) for a Lie lift.
This is an executable specification, not a computed result.
No source matrix replay or Lean check performed this round.
