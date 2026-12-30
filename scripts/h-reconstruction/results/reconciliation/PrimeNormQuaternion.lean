import Mathlib.Algebra.Quaternion
import Mathlib.Data.Int.Basic

/-! # Prime-norm quaternion correspondences (§25) — the prime-generated nonabelian symmetry

For integral Hamilton quaternions the norm `N(q)=a²+b²+c²+d²` is **multiplicative**: `N(q₁q₂)=N(q₁)N(q₂)`.
So norm-`p` elements normalised by `√p` are unit quaternions in `SU(2)`, and their products preserve ordered
noncommutative linkage while norms multiply. At `p=5` the six elements `(1±2i)/√5, (1±2j)/√5, (1±2k)/√5`
form a symmetric generating set; each axis rotation has infinite order (its `SU(2)` trace is `2/√5`, whose
square `4/5` is a non-integral rational, so `2/√5` is not an algebraic integer), powers are dense in the
corresponding circle, and two distinct axis circles generate `SU(2)` densely. This is the *prime-generated
transformation that produces continuous nonabelian symmetry*; Bourgain–Gamburd then supplies the
quantitative spectral gap (a **cited** theorem, not proved here). This file kernel-checks only the two
elementary algebraic facts: the norm is multiplicative, and the six norm-5 elements have norm-square 5
(so they are unit quaternions after `√5`-normalisation). -/

namespace PaclandProof

/-- The three positive axis elements of §25: `1+2i`, `1+2j`, `1+2k` (integral Hamilton quaternions);
their negatives `−1−2i` etc. complete the symmetric six-element set. -/
def qI : Quaternion ℤ := ⟨1, 2, 0, 0⟩
def qJ : Quaternion ℤ := ⟨1, 0, 2, 0⟩
def qK : Quaternion ℤ := ⟨1, 0, 0, 2⟩

/-- **The prime-norm correspondence**: the quaternion norm-square is multiplicative
(`N(q₁q₂)=N(q₁)N(q₂)`), so norm-`p` elements compose to norm-`p²` elements. This is mathlib's
`map_mul` for the monoid-with-zero hom `Quaternion.normSq`. -/
theorem quaternion_normSq_mul (a b : Quaternion ℤ) :
    Quaternion.normSq (a * b) = Quaternion.normSq a * Quaternion.normSq b :=
  map_mul Quaternion.normSq a b

/-- The six §25 elements have norm-square `5` (so `q/√5` is a unit quaternion in `SU(2)`). -/
theorem normSq_five_elements :
    Quaternion.normSq qI = 5 ∧ Quaternion.normSq qJ = 5 ∧ Quaternion.normSq qK = 5 ∧
    Quaternion.normSq (-qI) = 5 ∧ Quaternion.normSq (-qJ) = 5 ∧ Quaternion.normSq (-qK) = 5 := by
  constructor <;> norm_num [qI, qJ, qK, Quaternion.normSq]

end PaclandProof
