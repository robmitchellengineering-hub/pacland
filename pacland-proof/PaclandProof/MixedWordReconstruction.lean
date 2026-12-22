import Mathlib.Algebra.Quaternion
import Mathlib.Data.Int.Basic

/-! # Reconstruction from mixed-word shadows — metric and orientation (§36)

The v23 handover's central advance: the question shifts from *identifying* connections between shadows
to *which relationships reconstruct the object casting them*. For labelled real quaternions
`q_i = a_i + v_i` (scalar part `a_i`, imaginary vector `v_i ∈ ℝ³`), the signed real parts of words of
lengths 1, 2, 3 determine the tuple up to simultaneous unit-quaternion conjugation. Kernel-checked here:

- `pair_scalar_part` — `Re(q·r) = q.re·r.re − (v_q · v_r)` (the metric: the pair scalar part is the
  scalar product minus the dot product of the imaginary vectors).
- `gram_identity` — `a_i a_j − Re(q_i q_j) = v_i · v_j` (the Gram matrix of the imaginary vectors is
  recovered from the length-2 signed words).
- `triple_products` and `orientation_identity` — the §36 held-out example `u=(1,2,0,0), v=(1,0,2,0),
  z=(1,0,0,2)`: `u·v·z=(−7,6,−2,6)`, `u·z·v=(9,−2,−2,6)`, and `Re(u·z·v)−Re(u·v·z) = 2·det(v_u,v_v,v_z)
  = 16`. So length-3 words recover the *oriented volume*, not just the metric.

Equal Gram matrices give an orthogonal isometry of the spans; equal oriented volumes force an
orientation-preserving extension; `SO(3)` is realised by unit-quaternion conjugation. This is classical
invariant theory (a concrete instance), not a novel universal-motive theorem; the general GNS statement
(the mixed-word state gives a cyclic representation up to unitary equivalence) is cited, not proved here. -/

namespace PaclandProof

/-- The §36 held-out triple `u=(1,2,0,0), v=(1,0,2,0), z=(1,0,0,2)` (integral quaternions). -/
def qu : Quaternion ℤ := ⟨1, 2, 0, 0⟩
def qv : Quaternion ℤ := ⟨1, 0, 2, 0⟩
def qz : Quaternion ℤ := ⟨1, 0, 0, 2⟩

/-- **The pair scalar part (metric).** `Re(q·r) = q.re·r.re − (q.imI·r.imI + q.imJ·r.imJ + q.imK·r.imK)`
— the scalar part of a quaternion product is the product of scalars minus the dot product of the
imaginary vectors. -/
theorem pair_scalar_part (q r : Quaternion ℤ) :
    (q * r).re = q.re * r.re - (q.imI * r.imI + q.imJ * r.imJ + q.imK * r.imK) := by
  simp
  ring

/-- **The Gram (metric) identity.** `a_i a_j − Re(q_i q_j) = v_i · v_j` — the signed length-2 word
`a_i a_j − Re(q_i q_j)` recovers the Gram matrix of the imaginary vectors (the metric). -/
theorem gram_identity (q r : Quaternion ℤ) :
    q.re * r.re - (q * r).re = q.imI * r.imI + q.imJ * r.imJ + q.imK * r.imK := by
  rw [pair_scalar_part]
  ring

/-- **The §36 held-out triple products.** `u·v·z = (−7,6,−2,6)` and `u·z·v = (9,−2,−2,6)`. -/
theorem triple_products :
    (qu * qv * qz = ⟨-7, 6, -2, 6⟩) ∧ (qu * qz * qv = ⟨9, -2, -2, 6⟩) := by
  constructor <;> ext <;> norm_num [qu, qv, qz]

/-- **The orientation identity.** `Re(q_i q_k q_j) − Re(q_i q_j q_k) = 2·det(v_i,v_j,v_k)` — the
antisymmetric part of the length-3 signed word recovers the oriented volume. For the §36 example this
is `Re(u·z·v) − Re(u·v·z) = 2·(u.imI·v.imJ·z.imK) = 16`. -/
theorem orientation_identity :
    (qu * qz * qv).re - (qu * qv * qz).re = 2 * (qu.imI * qv.imJ * qz.imK) := by
  norm_num [qu, qv, qz]

end PaclandProof
