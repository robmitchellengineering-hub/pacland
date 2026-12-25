import Mathlib.Algebra.Quaternion
import Mathlib.Basic.Real.Basic

/-!
# Joint tensor-stabilizer reconstruction — the quaternionic calibration theorem

The reconstruction engine's calibration theorem (quaternionic case, `B = (−1,−1)` = the Hamilton
quaternions `Quaternion ℝ`):

1. **Commutant**: a map `T : B → B` commuting with every right-multiplication `R_b(x) = x * b` is
   left multiplication by `T(1)`: `T(x) = T(1) * x`.
2. **Norm**: if `T = L_q` also preserves the norm-square, then `normSq q = 1`.
3. **Joint stabilizer** = `SL₁(B)` = `{q | normSq q = 1}` (the norm-one quaternions ≅ SU(2)).

Both steps are the `x = 1` specialisation of the two hypotheses, plus multiplicativity of `normSq`;
the theorem says the joint stabilizer of the right-regular action and the norm is precisely
`SL₁(B)`. This is the calibration against which the recovered signed left-multiplication
representation `S(q)` (with `S(q)ᵀS(q) = N(q)·Id`) and the norm-5 generators are tested.
-/

namespace PaclandProof

open Quaternion

/-- The right-multiplication operator `R_b(x) = x * b`. -/
def rightMul (b : Quaternion ℝ) : Quaternion ℝ → Quaternion ℝ := fun x => x * b

/-- The left-multiplication operator `L_q(x) = q * x`. -/
def leftMul (q : Quaternion ℝ) : Quaternion ℝ → Quaternion ℝ := fun x => q * x

/-- **Commutant**: any map commuting with every right multiplication is left multiplication by its
value at `1` (set `x = 1` in the commutation identity). -/
theorem right_mul_commutant_is_left_mul (T : Quaternion ℝ → Quaternion ℝ)
    (hcomm : ∀ x b, T (x * b) = T x * b) :
    ∀ x, T x = T 1 * x := by
  intro x
  calc
    T x = T (1 * x) := by rw [one_mul]
    _ = T 1 * x := hcomm 1 x

/-- **Norm**: a left-multiplication `L_q` that preserves the norm-square has `normSq q = 1`
(set `x = 1` and use `normSq 1 = 1`). -/
theorem normSq_eq_one_of_left_mul_preserves_normSq (q : Quaternion ℝ)
    (hnorm : ∀ x, Quaternion.normSq (q * x) = Quaternion.normSq x) :
    Quaternion.normSq q = 1 := by
  calc
    Quaternion.normSq q = Quaternion.normSq (q * 1) := by rw [mul_one]
    _ = Quaternion.normSq 1 := hnorm 1
    _ = 1 := by simp [Quaternion.normSq]

/-- `SL₁(B)`: the norm-one quaternions. -/
def slOne (q : Quaternion ℝ) : Prop := Quaternion.normSq q = 1

/-- **Joint stabilizer**: a map is in the joint stabilizer (commutes with all right multiplications
and preserves the norm-square) precisely when it is `L_q` for a norm-one `q`, i.e. `q ∈ SL₁(B)`. -/
theorem joint_stabilizer_is_slOne (T : Quaternion ℝ → Quaternion ℝ) :
    ((∀ x b, T (x * b) = T x * b) ∧ (∀ x, Quaternion.normSq (T x) = Quaternion.normSq x))
    ↔ (∃ q, slOne q ∧ T = leftMul q) := by
  constructor
  · intro h
    refine ⟨T 1, ?_, ?_⟩
    · have hT : ∀ x, T x = T 1 * x := right_mul_commutant_is_left_mul T h.1
      have hpres : ∀ x, Quaternion.normSq (T 1 * x) = Quaternion.normSq x := by
        intro x
        rw [← hT x]
        exact h.2 x
      exact normSq_eq_one_of_left_mul_preserves_normSq (T 1) hpres
    · funext x
      exact right_mul_commutant_is_left_mul T h.1 x
  · rintro ⟨q, hq, rfl⟩
    constructor
    · intro x b
      rw [leftMul, leftMul, mul_assoc]
    · intro x
      rw [leftMul]
      calc
        Quaternion.normSq (q * x) = Quaternion.normSq q * Quaternion.normSq x :=
          map_mul Quaternion.normSq q x
        _ = 1 * Quaternion.normSq x := by rw [hq]
        _ = Quaternion.normSq x := by rw [one_mul]

end PaclandProof
