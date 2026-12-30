# SU(2) bridge — H is wired into the Yang–Mills tower

26 December 2026 · Lean: `pacland-proof/PaclandProof/Su2QuaternionBridge.lean` (kernel-checked, no `sorry`)

## What was already true (the "machinery is shared" part)

The H-reconstruction's quaternionic core is **already formalized in the same Lean tower** as the
Yang–Mills proof:

| H result | Lean file |
|---|---|
| `SL₁(B=(−1,−1))` = norm-one quaternions ≅ SU(2) | `JointStabilizerQuaternion.lean` |
| six norm-5 generators `1+2i, 1+2j, 1+2k` | `PrimeNormQuaternion.lean` |
| operational-knowledge criterion (`ℓ = rᵀM` ⟹ determined) | `OperationalKnowledge.lean` |

and the Yang–Mills lattice chain realises SU(2) as unit quaternions (`su2Quaternion`,
`su2SphereMatrixEuclidean` in `QM.FullLattice.lean`). Both sit on `Mathlib.Algebra.Quaternion` — the
**same** Hamilton quaternions.

## What was *not* wired (the gap)

The H-reconstruction files import only Mathlib, and no `QM/*` file imports them — they are **parallel**
kernel-checked formalizations of the same SU(2), not connected by a theorem. `QM.FullLattice` defines
its own `su2Quaternion` rather than citing `slOne`.

## What this session added — the bridge

`Su2QuaternionBridge.lean` proves the missing link:

```lean
quaternionToMatrix q = [[a+bi, c+di], [−c+di, a−bi]]     -- q = a + bI + cJ + dK

quaternionToMatrix_det_eq_normSq : (quaternionToMatrix q).det = (Quaternion.normSq q : ℂ)
slOne_det_eq_one                 : slOne q → (quaternionToMatrix q).det = 1
```

The first is the fundamental identity **det = norm-square**; the second says the H-reconstruction's
norm-one quaternions (`SL₁(B)`) land exactly in **determinant-one 2×2 matrices** — the SU(2) condition
used by the Yang–Mills tower. This is the explicit bridge: H's calibration object *is* the Yang–Mills
gauge group.

## Still not wired (the honest remainder)

The bridge connects the **SU(2) core**. The larger H-structure — the four-bit deck `(ℤ/2)⁴`, the prime
dynamics `{5,13,17,29}`, the marking and its ℤ/2 reflection — is **not** yet connected to any
`QM/*` theorem. That is the next wiring step if the deck-and-prime layer is to feed the mass-gap chain.
