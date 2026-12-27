# Exact rational cubic rank
Executed the algorithm of CUBIC-SOURCE-MOD101.md over Q using reduced
BigInt numerator/denominator pairs throughout, including all row
operations, truncated tensor multiplication and inverses.
Results: linear rank 21; free generators 24,26,27,28; all residual
linear coefficients zero; quadratic rank 3; combined rank 27.
The homogeneous degree-three quotient dimension is 64-(27-3)=40.
By rational Jennings/Quillen and PBW, the degree-three contribution
from lower degrees is binomial(6,3)+4*3=32. Hence dim L3=8.
Together with the previous central-direction argument, the free
three-generator Lie algebra maps isomorphically in degrees 1 (after
removing c), 2 and 3. All five cubic kernel directions of the
quaternion current map survive in L3. The proposed current algebra
is a proper graded quotient, not the full rational graded algebra.
This does not prove these directions vanish in the full quaternion
family; higher jets can detect elements whose leading jet vanishes.
Next: compute the higher-jet leading orders of explicit cubic
commutator combinations, and determine the degree-four source rank.
No Lean replay. Exact rational arithmetic executed, but standalone
replay script not yet committed.
