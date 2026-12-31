# H odd-prime tangent control — the cube derivative is a pure 2-adic obstruction

Connects the dyadic finding to the odd-prime control, precisely. Replay:
`verify_odd_prime_joint_tangent_dec31.py` (exit 0), plus the direct check below.

## The cube derivative vanishes mod 2

The strict-cube derivative `M` (397 × 81) on the 81-dimensional deck centralizer has Smith
factors **all even**: 1024⁵⁵ · 2048⁸ · 4096⁴ · 20480 · 61440 · 122880 (70 nonzero, 11 zero).
Therefore `M ≡ 0 (mod 2)` — verified directly (`M % 2` is the zero matrix).

| field | strict-cube tangent (81-dim centralizer) |
|---|---|
| **F2** | **81** (the cube imposes *nothing* mod 2) |
| Q and every odd prime (3, 5, …) | **11** (rank 70) |

## What this means

- The cube's 70 constraints are **2-divisible**: they vanish mod 2 and only appear at odd
  primes. So the 2-adic ladder alone **cannot see the cube** — hence the dyadic conditions
  are underdetermined (growing family) regardless of how high the 2-power is.
- The **odd-prime control is exactly the cube**: at every odd prime it cuts the centralizer
  tangent to 11 dimensions. This is the "integral" (all-prime) condition the transporter must
  satisfy, and it is *invisible* to the 2-adic climb.

(Note: "46 over F2" in H-JOINT-ARITHMETIC-LIFT-DEC31.md is the *full* binary deck+cube kernel
in 1225 unknowns — a different object from this 81-coordinate strict-cube centralizer tangent.
The two are not the same space, so no "46−11 = 35" subtraction is claimed.)

## Next concrete computation

Lift the 11-dimensional odd-prime tangent to a common integral frame and exponentiate (the
finite nilpotent exponential, not a precision-bound climb) to test whether it yields an integral
unimodular cube-preserving transporter — or certify that the odd-prime tangent obstructs it.
