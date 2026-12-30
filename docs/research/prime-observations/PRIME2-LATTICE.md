# Prime 2: exact integral augmentation tower and quotient decoder

29 December 2026. Builds on #820 and the corrected binary obstruction
certificates already held in Sextant. This is an integral module result,
not an identification of universal H.

## 1. Exact augmentation recurrence on the actual lattice

Source: the sixteen 35×35 integral deck actions, blob
ee5acdb250bf5822d31fc89c07579bbf93a56cfc. Write L=Z^35 and
D=(Z/2)^4. Let J be the augmentation ideal of Z[D], acting on L.
For the four marked deck generators A_i define N_i=A_i-I.
They commute and satisfy N_i^2=-2N_i exactly.

Each J^k L is spanned by the columns of

    2^(k-|S|) product_{i in S} N_i,  1 <= |S| <= min(4,k).

This follows by reducing repeated occurrences with N_i²=-2N_i.
Signs do not affect the generated integral lattice. In general with r
commuting involutions, J^(r+1)L=2J^r L by repetition. Here the stabilization
is substantially earlier:

    J^3 L = 2 J^2 L.

Proof: all repeated-index cubic products are in 2J²L, and 2J²L is
contained in J³L by repeating an index. The four remaining distinct-index
triple products are even. Their halves are *integral* combinations of the
31-column HNF basis of J²L; the replay independently constructs the
coefficients and verifies each matrix identity. Thus the other inclusion
holds as well. Multiplying the equality by J inductively proves

    J^k L = 2^(k-2) J²L  for every k >= 2.

The source HNF matrices independently agree with this identity. This is
an exact all-order conclusion for **this integral module's augmentation
lattice**, not the discrete group's lower central series or mixed Lie
PBW/normal-form problem.

## 2. Smith structure and all 2-adic layers

| Lattice | Rational rank | Elementary divisors |
|---|---:|---|
| L | 35 | 35 × 1 |
| JL | 31 | 25 × 1, 6 × 2 |
| J²L | 31 | 9 × 1, 16 × 2, 6 × 4 |
| J³L | 31 | 9 × 2, 16 × 4, 6 × 8 |
| J^kL (k>=2) | 31 | 9 × 2^(k-2), 16 × 2^(k-1), 6 × 2^k |

Consequently L/JL = Z^4 ⊕ (Z/2)^6. The quotient JL/J²L has order 2^22
and exponent 2, hence is (Z/2)^22. All subsequent J^kL/J^(k+1)L for
k>=2 are (Z/2)^31. These are integral lattice quotients, not the
dimension of the reduction of J^kL in L/2L.

For a nonzero Smith elementary divisor 2^v, its image in L/2^m L has
size 2^max(m-v,0). Therefore the exact exponent (binary logarithm of
image size) at precision m is the sum over the corresponding Smith
valuation list. At J^kL with k>=2 this is

    9 max(m-k+2,0) + 16 max(m-k+1,0) + 6 max(m-k,0).

| Precision | log2 sizes of successive images J^k L in L/2^m L | Exact nilpotence index |
|---|---|---:|
| 2 | 35,25,9,0 | 3 |
| 4 | 70,56,34,9,0 | 4 |
| 8 | 105,87,65,34,9,0 | 5 |
| 16 | 140,118,96,65,34,9,0 | 6 |

For every m>=1, the last nonzero layer is J^(m+1)L, with log2 image
size 9, so the index is m+2. The archived replay evaluates m=1..8 by
independent modular unit elimination and iterative generation of the
lattice. The old binary filtration 35,25,9,0 is exactly recovered.
The recurrence and Smith values establish the formula beyond tested m.

This explains why higher 2-adic precision adds genuine structural
information even though the binary augmentation ideal dies at depth three.

## 3. When higher precision is NOT the right measurement

The five matrix-difference rank observations used in #820 correspond to
A_d-A_i for i=0,1,2,4,8. For an integral involution A, (A-I)²=-2(A-I),
so every integer vector in the saturation of im(A-I) is carried to
minus twice itself by A-I. Thus the saturation quotient is killed by
2 and the nonzero elementary divisors of A-I are only 1 or 2.
Multiplication by another integral deck action preserves Smith invariants.

The precise source result:
- mod 2: 12 profiles, ambiguous masks [7,11,13,14,15].
- mod 4: 13 profiles, ambiguous masks [7,11,13,14].
- mod 8,16 and higher: still 13 profiles for these fixed Smith observations.

Hence mod 4 separates mask 15, but more precision cannot resolve the
remaining four with the same invariant-factor observations. Measuring
directional information (entries, vector action) is necessary. This does
not say full entries at higher precision lack information.

## 4. A direct prime-2 decoder on the existing obstruction quotient

Read the corrected 210-coordinate stabiliser basis and Q: F2^210 -> F2^12,
and the 16 binary quotient maps M_g from the existing certificates.
Independently verify **all 3360** conjugations D_g X D_g of the 210 basis
matrices. Reconstruct every full transformed 35×35 binary matrix from its
free coordinates, and check Q of those coordinates equals M_g Q of the
original basis vector. This verifies descent of the stored conjugation
representation; it does not independently derive the original cubic
infinitesimal constraint matrix or prove nonlinear liftability.

The quotient augmentation has image rank 8, square zero, common fixed
dimension 9. All 4096 quotient vectors give this orbit census:

| Orbit size | Vectors |
|---|---:|
| 1 | 512 |
| 8 | 2048 |
| 16 | 1536 |

In particular the first coordinate basis vector e0 has a regular orbit.
With zero-based quotient coordinate ordering, read just output coordinates
(2,3,5,6) of M_g e0. The resulting four-bit vector identifies every one of
the 16 source deck masks. There are 117 four-coordinate choices that work;
four bits is necessary by counting, without a rank-profile side channel.

In packed binary notation (first measured bit is least significant):
encoder columns = [9,12,2,8], offset = 0;
decoder columns = [9,4,10,8]. XOR the decoder columns selected by the
measured bits to obtain the deck mask. The replay checks all sixteen
encoder/decoder cases. This is a useful exact prime-2 operational
measurement, requiring no mod-4 lift or prior rank readings.

## 5. Relationship to the existing two-adic stabiliser valuation certificate

The older ATG-TWO-ADIC-STABILIZER-VALUATIONS.json reports 1015 unit
invariant factors, 12 of valuation 1, rational rank 1027 and 1225 variables.
Taken as the stated valuation certificate, this implies a linear kernel
over Z/2^m of size 2^(198m+12) for m>=1, with the extra mod-2 directions
excluded from the reduction of mod-4 lifts. These are linear infinitesimal
constraints, not a nonlinear stabiliser lifting theorem. The full original
6545×1225 matrix is not recomputed in this package. The novel independent
replay here is the actual integral deck lattice and the actual binary
quotient-conjugation descent, not a reassertion of the old valuation data.

## 6. Sextant operations

* `h demo prime2-lattice` — actual deck lattice and quotient, first 8 precisions.
* `h demo prime2-augmentation` — accepts arbitrary 1–6 supplied commuting
  integer involution matrices (dimension <=50) and a precision request.
* `h prime2-decode input.json` — input `{"bits":[0,0,0,0]}`, four measured
  outputs in order (2,3,5,6) of M_g e0.
* `python scripts/h-reconstruction/verify_prime2_lattice.py`.
* `prime2-lattice.json` — exact computed Smith, finite precision and
  concrete quotient probe results.

The next operational target is the integral or nonlinear marked
transporter, with explicitly supplied candidates or a proved lifting
equation. This work does not imply all markings or the universal H are
already identified.
