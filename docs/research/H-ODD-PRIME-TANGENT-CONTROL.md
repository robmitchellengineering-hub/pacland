# H odd-prime tangent control — the constraint that selects the integral transporter

Connects the dyadic finding (2-adic conditions underdetermined) to the odd-prime
control. Replay: `verify_odd_prime_joint_tangent_dec31.py` (exit 0).

## The two tangent dimensions

| field | strict cube/deck centralizer tangent |
|---|---|
| F2 (2-adic) | **46** |
| Q and **every odd prime** (3, 5, …) | **11** |

The character basis determinant factors as 2¹¹¹·3·5; Smith factors 1024⁵⁵·2048⁸·4096⁴·20480·61440·122880,
rank 70, nullity 11. At primes 3 and 5 (where the Q-basis is not invertible) fresh bases
both give rank 70 → nullity 11. So the tangent is **11-dimensional at every odd prime**.

## What this means for the climb

- The 2-adic ladder (previous finding) has a **46-dimensional** F2 tangent → its successful
  multi-bit jumps carry **9 free columns**, a growing fibre, hence *underdetermined* over
  2-powers alone.
- The odd-prime tangent is **11-dimensional** → the integral (all-prime) condition cuts the
  freedom by **35** independent linear constraints (46 − 11).
- The integral coherent transporter is therefore exactly the intersection
  **(2-adic lift) ∩ (11-dim odd-prime tangent)**. Neither side alone determines it; the joint
  condition is the "common integral coherent lift".

## Next concrete computation

Compute the 35 odd-prime obstruction rows (the mod-2 reduction of the odd-prime tangent
conditions) and apply them to the 2-adic lift fibres to shrink the 9-parameter dyadic family
to the 11-parameter integral family — then iterate the lift with both constraints jointly.

Scoped and honest: this is a *tangent-space* dimension, not a proof of global group dimension
or smoothness; no integral transporter is yet produced.
