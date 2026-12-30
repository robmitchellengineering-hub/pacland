# Cyclic ERH reconstruction validation

Independent container replay of the cyclic path of h_erh_cyclic.py on integers 2 through 99999 against SymPy isprime: 99998 controls, zero discrepancies, 2.491075502 seconds. This run does not independently substantiate earlier timing claims.

## Soundness
For odd n, write n-1=2^s d. Each tested prime base image a^d either equals 1 or reaches -1 at a stage j<s. Its cyclic subgroup then has order 2^(j+1) and unique involution -1. Exact membership tests maintain nested cyclic subgroups containing all previous images. At termination all composite bases up to the witness bound are products of tested prime bases, so their images lie in the final subgroup and pass the strong test. Under the applicable ERH Miller witness theorem this implies primality. For prime n, the 2-primary subgroup is cyclic, so membership cannot reject. No Lean verification claimed.

## Next
Expose a generic exact cyclic membership certificate, including the recovered exponent, and test adversarial noncyclic unit groups. Separate the arithmetic certificate from the ERH theorem dependency. Do not claim a reduction below the prime-generator count without a new theorem. Prior benchmarks and Qin–Sun bibliographic claims require independent replay/verification.
