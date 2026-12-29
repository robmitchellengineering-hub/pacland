# Characteristic filtration obstruction (29 Dec)
Source checkpoint c25406ce. Exact GF(2) computations executed in research session; independent replay pending.
Inputs: H-INFINITY-BINARY-OBSTRUCTION-CORRECTED-QUOTIENT.json (blob 7643d3f1c5044f9503bfcbbe87e721d43afb7a80), prime-observations/bockstein-fixed-section.json.
S dimension 210, Q rank 12, K=ker Q dimension 198. All basis brackets lie in S. Define beta(x,k)=Q([x,k]). Left radical L dimension 206, right radical R dimension 182. R subset K subset L subset S. Q(L) basis masks [80,1048,32,70,362,2156,3238,2764]. Left quotient representatives S basis indices [131,132,133,143] (zero based), Q masks [8,72,76,3417].
For each prescribed generator D, D preserves Q(L), and its forced left quotient matrix A (column masks) is respectively [1,10,12,8], [1,2,8,4], [9,10,12,8].
Compressed tensor right image W basis packed as four 12-bit columns (decimal integers):
253299991248896,251513284853760,99368363360256,19791209299968,79852031967232,3023656976384,143761145331712,145547851726848,6047313952768,75316546502656,4947802324992,246496763052032,102422087860864,80633933628488,199979765818064,24548091397192.
Exhaustive GL(4,2) search for D W A=W yields eight actions per generator: [1,4,2,t], [1,2,6,t], [7,4,2,t] respectively, t=8..15. Each forced A is excluded. Since generators are involutions, inverse convention makes no difference for forced A. Any stabilizer-normalizing conjugation inducing D preserves beta and its radicals, so its left action is forced by S/L=(S/K)/(L/K). Contradiction. This excludes the prescribed replacement section, not all possible sections or H. Quotient-only covariance remains valid.
512 compatible triples tested without forced-action condition: 16 satisfy Coxeter relations, but none is a valid full lift.
Next: construct alternate quotient section with forced-action compatibility; independent replay and integration review required. No Lean verification claimed.
