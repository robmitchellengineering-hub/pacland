# Conditional height / norm constraint

See [MARKING-DEFICIT.md](MARKING-DEFICIT.md) for the scope correction and [CONIC.md](CONIC.md) for least-denominator reconstruction.

In the recovered three-dimensional rotation lattice Λ = 2Z³ + Z(1,1,1), the even coset has six shortest nonzero vectors ±2e_i, of squared norm 4, and the odd coset has eight shortest vectors of squared norm 3. Both cosets lie in the rotation space, not the discarded radical line.

Assume the quaternion is 1+v, where v is pure imaginary and belongs to Λ, and require prime norm. Since odd squares equal 1 modulo 8, every odd-coset v gives N(1+v) = 4 mod 8, never prime. Even-coset norms are 1 mod 4, and the least possible prime is 5, giving exactly 1±2i, 1±2j, 1±2k. This is a conditional arithmetic selection, not a derivation of unit real part or minimum height from the presentation. The integral even Clifford order is the index-two suborder described in README.md; it is not the even coset of Λ, and these generators belong to O0 rather than that suborder. Hamilton's rational algebra splits at all odd primes; p = 1 mod 4 is the criterion for x²+1 to split.

Even fixing the scalar part to 1 does not solve the height problem: for m=13*17*29, the quaternions 1+(2+2mk)i for k>=1 have the same reductions as 1+2i at all three target primes and distinct unbounded norms. This concerns individual rotations, not full exchange relations or independently imposed norm data. The alternative 11−4i in CONIC.md has scalar part 11, not 1.

Replay: `python3 height_constraint.py`.

Open: derive a marked arithmetic norm/height bound without assuming the desired generator, or obtain an independent marked rational rotation.
