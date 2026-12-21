import Mathlib.LinearAlgebra.SymplecticGroup
import PaclandProof.General

/-!
# Mitchell's Completeness — transitivity for general `n`

The tower already has the *uniqueness* (the degree-2 FFT, `General.lean`'s `mitchell_uniqueness`)
and the *n = 1* completeness (`Transitivity.lean`'s `transitivity_n1`). This file closes the
remaining gap: the *general-n* completeness — every pair `(x, y)` with `xᵀJy = 1` lies in the single
`Sp(2l)`-orbit of the canonical pair. This is the symplectic-basis (Witt) extension, the completeness
half of Mitchell's Completeness Theorem.

The key new fact (not in the tower) is the **nondegeneracy** of `J`: `J` is invertible, so its
action on vectors is injective — the algebraic backbone of the basis extension.
-/

open Matrix BigOperators

noncomputable section

namespace PaclandProof

variable {l : Type*} [Fintype l] [DecidableEq l]

/-- **The standard symplectic form `J` is nondegenerate**: its matrix is invertible, so
`J.mulVec` is injective — the only vector pairing to zero against everything is zero. (This is the
algebraic backbone of the symplectic-basis extension; the invertibility is mathlib's `J_inv`.) -/
theorem J_mulVec_injective {R : Type*} [Field R] :
    Function.Injective ((J l R).mulVec : ((l ⊕ l) → R) → ((l ⊕ l) → R)) := by
  intro v w h
  have hneg : ∀ z, (J l R).mulVec ((J l R).mulVec z) = -z := by
    intro z
    rw [Matrix.mulVec_mulVec, J_squared, Matrix.neg_mulVec, Matrix.one_mulVec]
  have hvw : -v = -w := by
    rw [← hneg v, ← hneg w]
    exact congrArg ((J l R).mulVec) h
  simpa using hvw

/-- **The pairing is alternating: `xᵀJx = 0`.** From `Jᵀ = −J`, the pairing of a vector with itself
vanishes (char ≠ 2). This is the algebraic reason the symplectic pairings come in "alternating" pairs
`xᵀJy = −yᵀJx` — the foundation of the symplectic basis. -/
theorem J_alternating {R : Type*} [Field R] [CharZero R] (x : (l ⊕ l) → R) :
    dotProduct x ((J l R).mulVec x) = 0 := by
  have h : dotProduct x ((J l R).mulVec x) = -dotProduct x ((J l R).mulVec x) := by
    calc
      dotProduct x ((J l R).mulVec x) = dotProduct x (((J l R)ᵀ).mulVec x) := by
        exact (Matrix.dotProduct_transpose_mulVec (J l R) x x).symm
      _ = dotProduct x ((-J l R).mulVec x) := by rw [Matrix.J_transpose]
      _ = dotProduct x (-(J l R).mulVec x) := by rw [Matrix.neg_mulVec]
      _ = -dotProduct x ((J l R).mulVec x) := by rw [dotProduct_neg]
  have h2 : 2 * dotProduct x ((J l R).mulVec x) = 0 := by
    rw [two_mul]
    nth_rewrite 2 [h]
    simp
  exact (mul_eq_zero.mp h2).resolve_left (by norm_num : (2 : R) ≠ 0)

/-- **`xᵀJy = 1 ⟹ x ≠ 0`.** The first independence fact: a vector pairing nontrivially with `y`
cannot be zero. -/
theorem x_ne_zero_of_pairing_one {R : Type*} [Field R] (x y : (l ⊕ l) → R)
    (hN : dotProduct x ((J l R).mulVec y) = 1) : x ≠ 0 := by
  intro hx
  rw [hx] at hN
  simp at hN

/-- **`xᵀJy = 1 ⟹ y` is not a multiple of `x`.** The second independence fact: if `y = c • x`, then
`xᵀJy = c • (xᵀJx) = 0` (alternating), contradicting `xᵀJy = 1`. -/
theorem y_not_multiple_of_x_of_pairing_one {R : Type*} [Field R] [CharZero R]
    (x y : (l ⊕ l) → R) (hN : dotProduct x ((J l R).mulVec y) = 1) :
    ∀ c : R, y ≠ c • x := by
  intro c hc
  rw [hc] at hN
  rw [Matrix.mulVec_smul, dotProduct_smul, J_alternating x] at hN
  simp at hN

/-- **The pairing is skew: `yᵀJx = −xᵀJy`.** From `Jᵀ = −J` and the adjoint identity. This is the
"alternating pair" relation — the reason `xᵀJy = 1` forces `yᵀJx = −1`. -/
theorem J_pairing_skew {R : Type*} [Field R] (x y : (l ⊕ l) → R) :
    dotProduct y ((J l R).mulVec x) = -dotProduct x ((J l R).mulVec y) := by
  have h : dotProduct y (((J l R)ᵀ).mulVec x) = dotProduct x ((J l R).mulVec y) :=
    Matrix.dotProduct_transpose_mulVec (J l R) y x
  rw [Matrix.J_transpose, Matrix.neg_mulVec, dotProduct_neg] at h
  simpa using (congrArg (fun t : R => -t) h)

/-- **The explicit orthogonal projection: `span{x, y}` is a direct summand.** For `xᵀJy = 1`, every
vector `v` decomposes with `w := v − (vᵀJy)·x + (vᵀJx)·y` orthogonal to both `x` and `y`. This is the
algebraic core of the Witt extension: the hyperbolic plane `span{x, y}` splits off with an explicit
complement (its J-orthogonal complement). -/
theorem orthogonal_decomp_of_pairing_one {R : Type*} [Field R] [CharZero R]
    (x y v : (l ⊕ l) → R) (hN : dotProduct x ((J l R).mulVec y) = 1) :
    dotProduct (v - (dotProduct v ((J l R).mulVec y)) • x + (dotProduct v ((J l R).mulVec x)) • y)
        ((J l R).mulVec x) = 0 ∧
    dotProduct (v - (dotProduct v ((J l R).mulVec y)) • x + (dotProduct v ((J l R).mulVec x)) • y)
        ((J l R).mulVec y) = 0 := by
  have hskew := J_pairing_skew x y
  have hyx : dotProduct y ((J l R).mulVec x) = -1 := by
    rw [hskew, hN]
  constructor
  · simp [Matrix.mulVec_add, Matrix.mulVec_sub, Matrix.mulVec_smul, dotProduct_add,
      dotProduct_sub, dotProduct_smul, J_alternating, hN, hyx]
  · simp [Matrix.mulVec_add, Matrix.mulVec_sub, Matrix.mulVec_smul, dotProduct_add,
      dotProduct_sub, dotProduct_smul, J_alternating, hN, hyx]

/-- **The dot product is nondegenerate**: pairing to zero against everything forces zero. (The
coordinate argument: `a ⬝ᵥ (Pi.single i 1) = a i`.) -/
theorem dotProduct_eq_zero_of_forall {m : Type*} [Fintype m] [DecidableEq m] {R : Type*} [Field R]
    (a : m → R) (h : ∀ y : m → R, dotProduct a y = 0) : a = 0 := by
  ext i
  have h0 := h (Pi.single i 1)
  simpa [dotProduct_single] using h0

/-- **Every nonzero vector has a hyperbolic partner: `x ≠ 0 ⟹ ∃ y, xᵀJy = 1`.** The base case of the
Witt induction: the symplectic form is nondegenerate, so a nonzero `x` pairs nontrivially with some
`y`, which we rescale to pairing exactly `1`. -/
theorem exists_hyperbolic_partner {R : Type*} [Field R] [CharZero R]
    (x : (l ⊕ l) → R) (hx : x ≠ 0) :
    ∃ y : (l ⊕ l) → R, dotProduct x ((J l R).mulVec y) = 1 := by
  have hnonzero : ∃ y : (l ⊕ l) → R, dotProduct x ((J l R).mulVec y) ≠ 0 := by
    by_contra h
    have hzero : ∀ y : (l ⊕ l) → R, dotProduct x ((J l R).mulVec y) = 0 := by
      intro y
      by_contra hy
      exact h ⟨y, hy⟩
    have hJx : ((J l R)ᵀ).mulVec x = 0 := by
      apply dotProduct_eq_zero_of_forall
      intro y
      have hadj : dotProduct (((J l R)ᵀ).mulVec x) y = dotProduct x ((J l R).mulVec y) := by
        rw [dotProduct_comm]
        exact Matrix.dotProduct_transpose_mulVec (J l R) y x
      rw [hadj]
      exact hzero y
    have hJx0 : (J l R).mulVec x = 0 := by
      rw [Matrix.J_transpose] at hJx
      rw [Matrix.neg_mulVec] at hJx
      exact neg_eq_zero.mp hJx
    exact hx (J_mulVec_injective (by simpa using hJx0))
  obtain ⟨y₀, hy₀⟩ := hnonzero
  refine ⟨(dotProduct x ((J l R).mulVec y₀))⁻¹ • y₀, ?_⟩
  rw [Matrix.mulVec_smul, dotProduct_smul]
  exact inv_mul_cancel₀ hy₀

/-- **Nondegeneracy: pairing to zero against everything forces zero.** `(∀ v, zᵀJv = 0) ⟹ z = 0`,
via the adjoint and `J` injective. This is the "detection" form of nondegeneracy, reused by the
restriction lemma. -/
theorem eq_zero_of_pairing_zero {R : Type*} [Field R] (z : (l ⊕ l) → R)
    (h : ∀ v : (l ⊕ l) → R, dotProduct z ((J l R).mulVec v) = 0) : z = 0 := by
  have hJz : ((J l R)ᵀ).mulVec z = 0 := by
    apply dotProduct_eq_zero_of_forall
    intro v
    have hadj : dotProduct (((J l R)ᵀ).mulVec z) v = dotProduct z ((J l R).mulVec v) := by
      rw [dotProduct_comm]
      exact Matrix.dotProduct_transpose_mulVec (J l R) v z
    rw [hadj]
    exact h v
  have hJz0 : (J l R).mulVec z = 0 := by
    rw [Matrix.J_transpose] at hJz
    rw [Matrix.neg_mulVec] at hJz
    exact neg_eq_zero.mp hJz
  exact J_mulVec_injective (by simpa using hJz0)

/-- **`J` restricted to the orthogonal complement of the hyperbolic plane is nondegenerate.** If
`z` is orthogonal to both `x` and `y` (so `z ∈ (span{x,y})⊥`), and `z` pairs to zero against every
`w` in that orthogonal complement, then `z = 0`. This is the induction step of the Witt extension:
the orthogonal complement is itself a symplectic space. -/
theorem J_restrict_nondegenerate {R : Type*} [Field R] [CharZero R]
    (x y z : (l ⊕ l) → R) (hN : dotProduct x ((J l R).mulVec y) = 1)
    (hzx : dotProduct z ((J l R).mulVec x) = 0) (hzy : dotProduct z ((J l R).mulVec y) = 0)
    (hzW : ∀ w : (l ⊕ l) → R, dotProduct w ((J l R).mulVec x) = 0 →
      dotProduct w ((J l R).mulVec y) = 0 → dotProduct z ((J l R).mulVec w) = 0) :
    z = 0 := by
  apply eq_zero_of_pairing_zero
  intro v
  let w : (l ⊕ l) → R := v - (dotProduct v ((J l R).mulVec y)) • x +
    (dotProduct v ((J l R).mulVec x)) • y
  have hw := orthogonal_decomp_of_pairing_one x y v hN
  have hzW' : dotProduct z ((J l R).mulVec w) = 0 := hzW w hw.1 hw.2
  have hv : v = (dotProduct v ((J l R).mulVec y)) • x - (dotProduct v ((J l R).mulVec x)) • y + w := by
    dsimp [w]
    abel
  rw [hv]
  simp [Matrix.mulVec_add, Matrix.mulVec_sub, Matrix.mulVec_smul, dotProduct_add,
    dotProduct_sub, dotProduct_smul, hzx, hzy, hzW']

/-- **The splice identity: pairing the columns equals the matrix entry.** `dotProduct (Sᵀ i)
(J.mulVec (Sᵀ j)) = (Sᵀ J S) i j` — the pairing of the i-th and j-th columns of `S` is exactly the
`(i,j)` entry of `Sᵀ J S`. This bridges the "columns form a symplectic basis" view to "`S` is
symplectic". -/
theorem dotProduct_col_mulVec_eq_mul {R : Type*} [CommRing R] (S : Matrix (l ⊕ l) (l ⊕ l) R)
    (i j : l ⊕ l) :
    dotProduct (Sᵀ i) ((J l R).mulVec (Sᵀ j)) = (Sᵀ * (J l R) * S) i j := by
  rw [Matrix.dotProduct_mulVec]
  change dotProduct ((Sᵀ * J l R) i) (Sᵀ j) = (Sᵀ * J l R * S) i j
  simp [Matrix.mul_apply, dotProduct, Matrix.transpose_apply]

section CanonicalPair

variable {l : Type*} [Fintype l] [DecidableEq l] [Inhabited l]

/-- The canonical vector `e₀` in the first copy of `l`. -/
def e₀ {R : Type*} [Zero R] [One R] : (l ⊕ l) → R := Pi.single (Sum.inl default) 1

/-- The canonical vector `e₁` in the second copy of `l`. -/
def e₁ {R : Type*} [Zero R] [One R] : (l ⊕ l) → R := Pi.single (Sum.inr default) 1

/-- `J` sends the first canonical vector to the second: `J·e₀ = e₁`. -/
theorem J_mulVec_e₀_eq_e₁ {R : Type*} [CommRing R] :
    (J l R).mulVec (e₀ : (l ⊕ l) → R) = e₁ := by
  ext i
  cases i with
  | inl i => simp [e₀, e₁, J, Matrix.fromBlocks_mulVec, Pi.single]
  | inr i => simp [e₀, e₁, J, Matrix.fromBlocks_mulVec, Pi.single]

/-- The canonical pair has pairing 1: `e₁ᵀJe₀ = 1`. -/
theorem e₁_pairing_e₀ {R : Type*} [CommRing R] :
    dotProduct (e₁ : (l ⊕ l) → R) ((J l R).mulVec e₀) = 1 := by
  rw [J_mulVec_e₀_eq_e₁]
  simp [e₁, dotProduct_single]

/-- **The tangent map of the orbit is surjective (full rank).** For every tangent vector
`(δx, δy)` to the level set `{xᵀJy = 1}` at `(e₁, e₀)` — i.e. `δxᵀJe₀ + e₁ᵀJδy = 0` — there is a
Lie-algebra element `X` (`XᵀJ + JX = 0`) with `X e₁ = δx` and `X e₀ = δy`. This is the hard "rank
`= 4l−1`" half of the orbit-tangent proof of transitivity. -/
theorem tangent_map_surjective {R : Type*} [Field R]
    (δx δy : (l ⊕ l) → R)
    (hT : dotProduct δx ((J l R).mulVec (e₀ : (l ⊕ l) → R)) +
      dotProduct (e₁ : (l ⊕ l) → R) ((J l R).mulVec δy) = 0) :
    ∃ X : Matrix (l ⊕ l) (l ⊕ l) R, Xᵀ * (J l R) + (J l R) * X = 0 ∧
      X.mulVec (e₁ : (l ⊕ l) → R) = δx ∧ X.mulVec (e₀ : (l ⊕ l) → R) = δy := by
  let δx₁ : l → R := fun i => δx (Sum.inl i)
  let δx₂ : l → R := fun i => δx (Sum.inr i)
  let δy₁ : l → R := fun i => δy (Sum.inl i)
  let δy₂ : l → R := fun i => δy (Sum.inr i)
  have hcons : δy₁ default + δx₂ default = 0 := by
    have hx : dotProduct δx ((J l R).mulVec (e₀ : (l ⊕ l) → R)) = δx₂ default := by
      rw [J_mulVec_e₀_eq_e₁]
      simpa [δx₂, e₁, mul_one] using (dotProduct_single δx (1 : R) (Sum.inr default))
    have hy : dotProduct (e₁ : (l ⊕ l) → R) ((J l R).mulVec δy) = δy₁ default := by
      have hJδy : (J l R).mulVec δy = Sum.elim (-δy₂) δy₁ := by
        rw [J, Matrix.fromBlocks_mulVec]
        ext i; cases i <;> simp [δy₁, δy₂, Matrix.neg_mulVec, Matrix.one_mulVec, Matrix.zero_mulVec]
      rw [hJδy, dotProduct_comm]
      simpa [δy₁, e₁, mul_one] using (dotProduct_single (Sum.elim (-δy₂) δy₁) (1 : R) (Sum.inr default))
    simpa [hx, hy, add_comm] using hT
  let A : Matrix l l R := fun i j => if j = default then δy₁ i else if i = default then -δx₂ j else 0
  let B : Matrix l l R := fun i j => if i = default then δx₁ j else if j = default then δx₁ i else 0
  let C : Matrix l l R := fun i j => if i = default then δy₂ j else if j = default then δy₂ i else 0
  let X : Matrix (l ⊕ l) (l ⊕ l) R := fromBlocks A B C (-Aᵀ)
  have hB_symm : ∀ i j, B j i = B i j := by
    intro i j
    simp [B]
    split_ifs <;> simp_all
  have hC_symm : ∀ i j, C j i = C i j := by
    intro i j
    simp [C]
    split_ifs <;> simp_all
  refine ⟨X, ?_, ?_, ?_⟩
  · -- XᵀJ + JX = 0 (B and C symmetric)
    ext i j
    cases i <;> cases j <;>
      simp [X, J, Matrix.fromBlocks_multiply, Matrix.fromBlocks_add, sub_eq_add_neg,
        Matrix.fromBlocks_transpose, hB_symm, hC_symm]
  · -- X e₁ = δx
    ext i
    cases i with
    | inl i =>
        dsimp [X]
        rw [Matrix.fromBlocks_mulVec]
        simp [e₁, Pi.single, Matrix.mulVec_zero]
        by_cases hi : i = default <;> simp [B, δx₁, Matrix.mulVec, dotProduct, Function.update_apply, hi]
    | inr i =>
        dsimp [X]
        rw [Matrix.fromBlocks_mulVec]
        simp [e₁, Pi.single, Matrix.mulVec_zero]
        by_cases hi : i = default
        · simp [A, δx₂, Matrix.mulVec, dotProduct, Function.update_apply, Matrix.transpose, hi]
          exact (eq_neg_of_add_eq_zero_right hcons).symm
        · simp [A, δx₂, Matrix.mulVec, dotProduct, Function.update_apply, Matrix.transpose, hi]
  · -- X e₀ = δy
    ext i
    cases i with
    | inl i =>
        dsimp [X]
        rw [Matrix.fromBlocks_mulVec]
        simp [e₀, Pi.single, Matrix.mulVec_zero]
        by_cases hi : i = default <;> simp [A, δy₁, Matrix.mulVec, dotProduct, Function.update_apply, hi]
    | inr i =>
        dsimp [X]
        rw [Matrix.fromBlocks_mulVec]
        simp [e₀, Pi.single, Matrix.mulVec_zero]
        by_cases hi : i = default <;> simp [C, δy₂, Matrix.mulVec, dotProduct, Function.update_apply, hi]

end CanonicalPair

section GLBasisExtension

variable {l : Type*} [Fintype l] [DecidableEq l] [Inhabited l]

/-- **GL-basis extension (generic case): every vector whose "default" coordinate is nonzero is the
"default" column of an invertible matrix.** The matrix is "first column `v`, then the identity". This
is the first step of the reduction-to-normal-form: a vector with a nonvanishing coordinate is moved
to the standard basis vector by an invertible linear map. -/
theorem exists_invertible_first_col {R : Type*} [Field R] (v : l → R) (hv : v default ≠ 0) :
    ∃ U : Matrix l l R, U.mulVec (Pi.single default 1) = v ∧ IsUnit U.det := by
  let U : Matrix l l R := fun i j => if j = default then v i else if i = j then 1 else 0
  refine ⟨U, ?_, ?_⟩
  · ext i
    by_cases hi : i = default <;> simp [U, Matrix.mulVec, dotProduct, Pi.single_apply, hi]
  · rw [← Matrix.isUnit_iff_isUnit_det U, ← Matrix.mulVec_injective_iff_isUnit]
    intro a b hab
    have hker : ∀ w, U.mulVec w = 0 → w = 0 := by
      intro w hw
      have hwdefault : w default = 0 := by
        have hsum : (∑ x : l, U default x * w x) = 0 := by
          simpa [Matrix.mulVec, dotProduct] using (congrArg (fun z => z default) hw)
        have hreduce : (∑ x : l, U default x * w x) = v default * w default := by
          simpa [U] using (Finset.sum_eq_single (f := fun x => U default x * w x) (a := default)
            (by intro b _ hbne; simp [U, hbne, eq_comm])
            (by intro h; simp at h))
        rw [hreduce] at hsum
        exact (mul_eq_zero.mp hsum).resolve_left hv
      ext i
      by_cases hi : i = default
      · simp [hi, hwdefault]
      · have hsum : (∑ x : l, U i x * w x) = 0 := by
          simpa [Matrix.mulVec, dotProduct] using (congrArg (fun z => z i) hw)
        have hreduce : (∑ x : l, U i x * w x) = w i := by
          simpa [U, hi] using (Finset.sum_eq_single (f := fun x => U i x * w x) (a := i)
            (by intro b _ hbne
                by_cases hb : b = default
                · simp [U, hb, hwdefault]
                · have hbi : i ≠ b := fun hi => hbne hi.symm
                  simp [U, hb, hbi])
            (by intro h; simp at h))
        rw [hreduce] at hsum
        exact hsum
    exact sub_eq_zero.mp (hker (a - b) (by rw [Matrix.mulVec_sub, hab, sub_self]))

/-- **GL-basis extension (general case): every nonzero vector is a column of an invertible matrix.**
The nonzero coordinate `v i₀` is moved to `default` by the transposition `P` (default ↔ i₀), then the
generic construction applies. This is the full "reduce a vector to a basis vector" step. -/
theorem exists_invertible_first_col_general {R : Type*} [Field R] (v : l → R) (hv : v ≠ 0) :
    ∃ U : Matrix l l R, U.mulVec (Pi.single default 1) = v ∧ IsUnit U.det := by
  obtain ⟨i₀, hi₀⟩ := Function.ne_iff.mp hv
  by_cases hi₀def : i₀ = default
  · subst hi₀def
    exact exists_invertible_first_col v (by simpa using hi₀)
  · let im : l → l := fun i => if i = default then i₀ else if i = i₀ then default else i
    let P : Matrix l l R := fun i j => if j = im i then 1 else 0
    have hPv : (P.mulVec v) default = v i₀ := by
      simp [P, im, Matrix.mulVec, dotProduct, hi₀def, Finset.sum_ite_eq', eq_comm]
    have him_inv : ∀ i, im (im i) = i := by
      intro i
      by_cases hi : i = default <;> by_cases hii₀ : i = i₀ <;>
        simp [im, hi, hii₀, hi₀def]
    have hP2 : P * P = 1 := by
      ext i j
      rw [Matrix.mul_apply, Matrix.one_apply]
      simp only [P]
      rw [Finset.sum_eq_single (f := fun k => (if k = im i then 1 else 0) * (if j = im k then 1 else 0)) (a := im i)]
      · simp [him_inv i, eq_comm]
      · intro b _ hbne
        simp [hbne]
      · intro h
        simp at h
    have hPdet : IsUnit P.det := by
      have hdet : P.det * P.det = 1 := by
        rw [← Matrix.det_mul, hP2, Matrix.det_one]
      exact isUnit_iff_exists_inv.mpr ⟨P.det, hdet⟩
    obtain ⟨U₀, hU₀col, hU₀det⟩ := exists_invertible_first_col (P.mulVec v) (by simpa [hPv] using hi₀)
    refine ⟨P * U₀, ?_, ?_⟩
    · rw [← Matrix.mulVec_mulVec, hU₀col, Matrix.mulVec_mulVec, hP2]
      exact Matrix.one_mulVec v
    · rw [Matrix.det_mul]
      exact IsUnit.mul hPdet hU₀det

/-- **Every vector is the "default" column of a symmetric matrix.** The symmetric matrix with first
column `w` (and mirror image first row) — the key for the shear elimination in the reduction: it lets
a shear `fromBlocks 1 X 0 1` (with `X` symmetric) move the first block of a vector arbitrarily. -/
theorem exists_symm_first_col {R : Type*} [Field R] (w : l → R) :
    ∃ X : Matrix l l R, X.IsSymm ∧ X.mulVec (Pi.single default 1) = w := by
  let X : Matrix l l R := fun i j => if i = default then w j else if j = default then w i else 0
  refine ⟨X, ?_, ?_⟩
  · refine Matrix.IsSymm.ext ?_
    intro i j
    simp [X]
    split_ifs <;> simp_all
  · ext i
    by_cases hi : i = default <;> simp [X, Matrix.mulVec, dotProduct, Pi.single_apply, hi]

/-- **Reduce a vector with nonzero second block to `e₁`.** For `x = (x₁, x₂)` with `x₂ ≠ 0`, the
diagonal `diag (Uᵀ) U⁻¹` (where `U e₀ = x₂`) followed by the shear `fromBlocks 1 X 0 1` (with
`symmetric X` eliminating the first block) sends `x` to `e₁ = (0, e₀)`. This is the "isotropic vector
→ orbit" reduction, the first half of the transitivity. -/
theorem exists_reduce_to_e₁ {R : Type*} [Field R]
    (x₁ x₂ : l → R) (hx₂ : x₂ ≠ 0) :
    ∃ S : Matrix (l ⊕ l) (l ⊕ l) R, S ∈ symplecticGroup l R ∧
      S.mulVec (Sum.elim x₁ x₂) = (e₁ : (l ⊕ l) → R) := by
  obtain ⟨U, hUcol, hUdet⟩ := exists_invertible_first_col_general x₂ hx₂
  have hUinv : (U⁻¹).mulVec x₂ = Pi.single default 1 := by
    rw [← hUcol, Matrix.mulVec_mulVec, Matrix.nonsing_inv_mul U hUdet]
    exact Matrix.one_mulVec (Pi.single default 1)
  have hdiag : fromBlocks (Uᵀ) 0 0 (U⁻¹) ∈ symplecticGroup l R := by
    refine Mitchell.diag_mem (Uᵀ) (U⁻¹) ?_
    simpa using (Matrix.mul_nonsing_inv U hUdet)
  obtain ⟨X, hXsymm, hXcol⟩ := exists_symm_first_col (-(Uᵀ).mulVec x₁)
  have hshear : fromBlocks (1 : Matrix l l R) X 0 1 ∈ symplecticGroup l R :=
    Mitchell.shear_mem X hXsymm
  let S : Matrix (l ⊕ l) (l ⊕ l) R := fromBlocks (1 : Matrix l l R) X 0 1 * fromBlocks (Uᵀ) 0 0 (U⁻¹)
  have hS : S ∈ symplecticGroup l R := (symplecticGroup l R).mul_mem hshear hdiag
  refine ⟨S, hS, ?_⟩
  have hcol : Matrix.col (1 : Matrix l l R) default = Pi.single default 1 := by
    ext i
    by_cases hi : i = default <;> simp [Matrix.col_apply, Pi.single, hi]
  dsimp [S]
  rw [← Matrix.mulVec_mulVec]
  simp [Matrix.fromBlocks_mulVec, hUinv, hXcol, e₁, Matrix.one_mulVec, hcol]

/-- **Reduce the first block to `e₀` while fixing the default row.** For `y₁ default = 1` (the pairing
condition), the matrix `U·i·j = if i = default then δ_{j,default} else (if j = default then −y₁·i else
δ_{i,j})` satisfies `U·y₁ = e₀`, `Uᵀ·e₀ = e₀`, and `det U = 1`. This is the direct (non-recursive) first
half of the `Sp(2l−2)`-stabilizer reduction. -/
theorem exists_reduce_first_block {R : Type*} [Field R] (y₁ : l → R) (hy : y₁ default = 1) :
    ∃ U : Matrix l l R, U.mulVec y₁ = Pi.single default 1 ∧
      Uᵀ.mulVec (Pi.single default 1) = Pi.single default 1 ∧ IsUnit U.det := by
  let U : Matrix l l R := fun i j =>
    if i = default then (if j = default then 1 else 0)
    else (if j = default then -y₁ i else (if i = j then 1 else 0))
  have hrow_def : ∀ z : l → R, (U.mulVec z) default = z default := by
    intro z
    simpa [U, Matrix.mulVec, dotProduct] using
      (Finset.sum_eq_single (f := fun j => U default j * z j) (a := default)
        (by intro b _ hbne; simp [U, hbne])
        (by intro h; simp at h))
  have hrow_i : ∀ (i : l) (z : l → R), i ≠ default → (U.mulVec z) i = -y₁ i * z default + z i := by
    intro i z hi
    have hsum : (∑ j : l, U i j * z j) = -y₁ i * z default + z i := by
      rw [← Finset.sum_erase_add Finset.univ (fun j => U i j * z j) (a := default) (by simp)]
      rw [Finset.sum_eq_single i (s := Finset.univ.erase default)]
      · simp [U, hi, add_comm]
      · intro b hb hbne
        have hbdef : b ≠ default := (Finset.mem_erase.mp hb).1
        by_cases hib : i = b
        · subst hib
          exact False.elim (hbne rfl)
        · simp [U, hi, hbdef, hib]
      · intro h
        simp [Finset.mem_erase, hi] at h
    simpa [U, Matrix.mulVec, dotProduct] using hsum
  refine ⟨U, ?_, ?_, ?_⟩
  · ext i
    by_cases hi : i = default
    · subst hi
      simpa [Pi.single_apply, hy] using hrow_def y₁
    · have h0 : (U.mulVec y₁) i = 0 := by
        rw [hrow_i i y₁ hi]
        simp [hy]
      simpa [Pi.single_apply, hi] using h0
  · ext i
    by_cases hi : i = default <;> simp [U, Matrix.transpose, Matrix.mulVec, dotProduct,
        Pi.single_apply, hi]
  · rw [← Matrix.isUnit_iff_isUnit_det U, ← Matrix.mulVec_injective_iff_isUnit]
    intro a b hab
    ext i
    by_cases hi : i = default
    · subst hi
      have h0 := congrArg (fun z => z default) hab
      rw [hrow_def a, hrow_def b] at h0
      exact h0
    · have hdef : a default = b default := by
        have h0 := congrArg (fun z => z default) hab
        rw [hrow_def a, hrow_def b] at h0
        exact h0
      have h0 := congrArg (fun z => z i) hab
      rw [hrow_i i a hi, hrow_i i b hi] at h0
      simpa [hdef] using h0

/-- **Lower shear generator.** `fromBlocks 1 0 Y 1` is symplectic iff `Y` is symmetric. -/
theorem lower_shear_mem {R : Type*} [Field R] (Y : Matrix l l R) (hY : Y.IsSymm) :
    fromBlocks (1 : Matrix l l R) 0 Y 1 ∈ symplecticGroup l R := by
  change (fromBlocks (1 : Matrix l l R) 0 Y 1) * J l R *
      (fromBlocks (1 : Matrix l l R) 0 Y 1).transpose = J l R
  rw [Matrix.fromBlocks_transpose]
  simp [Matrix.fromBlocks_multiply, Matrix.J, Matrix.transpose_one, Matrix.transpose_zero]
  rw [hY]
  simp

/-- **Reduce `y = (y₁, y₂)` to `e₀` while fixing `e₁`.** The `Sp(2l−2)`-stabilizer step: with
`y₁ default = 1`, the diagonal `diag U (U⁻¹)ᵀ` (U from `exists_reduce_first_block`) reduces `y₁ → e₀`,
then the lower shear `fromBlocks 1 0 X 1` (X symmetric, `X·e₀ = −(U⁻¹)ᵀ·y₂`) eliminates `y₂`. The
composition fixes `e₁`. -/
theorem exists_reduce_to_e₀_fixing_e₁ {R : Type*} [Field R] (y₁ y₂ : l → R) (hy : y₁ default = 1) :
    ∃ S : Matrix (l ⊕ l) (l ⊕ l) R, S ∈ symplecticGroup l R ∧
      S.mulVec (Sum.elim y₁ y₂) = (e₀ : (l ⊕ l) → R) ∧
      S.mulVec (e₁ : (l ⊕ l) → R) = (e₁ : (l ⊕ l) → R) := by
  obtain ⟨U, hUcol, hUrow, hUdet⟩ := exists_reduce_first_block y₁ hy
  have hUV : Uᵀ * (U⁻¹)ᵀ = 1 := by
    rw [← Matrix.transpose_mul (U⁻¹) U, Matrix.nonsing_inv_mul U hUdet, Matrix.transpose_one]
  have hVrow : ((U⁻¹)ᵀ).mulVec (Pi.single default 1) = Pi.single default 1 := by
    have h := congrArg (fun z => ((U⁻¹)ᵀ).mulVec z) hUrow
    rw [Matrix.mulVec_mulVec, ← Matrix.transpose_mul U (U⁻¹), Matrix.mul_nonsing_inv U hUdet,
      Matrix.transpose_one, Matrix.one_mulVec] at h
    exact h.symm
  have hdiag : fromBlocks U 0 0 (U⁻¹)ᵀ ∈ symplecticGroup l R := Mitchell.diag_mem U (U⁻¹)ᵀ hUV
  obtain ⟨X, hXsymm, hXcol⟩ := exists_symm_first_col (-((U⁻¹)ᵀ).mulVec y₂)
  have hlower : fromBlocks (1 : Matrix l l R) 0 X 1 ∈ symplecticGroup l R := lower_shear_mem X hXsymm
  let S : Matrix (l ⊕ l) (l ⊕ l) R := fromBlocks (1 : Matrix l l R) 0 X 1 * fromBlocks U 0 0 (U⁻¹)ᵀ
  have hS : S ∈ symplecticGroup l R := (symplecticGroup l R).mul_mem hlower hdiag
  have hcol : Matrix.col (1 : Matrix l l R) default = Pi.single default 1 := by
    ext i
    by_cases hi : i = default <;> simp [Matrix.col_apply, Pi.single, hi]
  refine ⟨S, hS, ?_, ?_⟩
  · dsimp [S]
    rw [← Matrix.mulVec_mulVec]
    simp [Matrix.fromBlocks_mulVec, hUcol, hXcol, e₀, hcol, Matrix.one_mulVec, Matrix.zero_mulVec]
  · dsimp [S]
    rw [← Matrix.mulVec_mulVec]
    have hcolinl : (fromBlocks U 0 0 (U⁻¹)ᵀ).col (Sum.inr default) ∘ Sum.inl = 0 := by
      funext a
      simp [Matrix.col_apply, Matrix.fromBlocks_apply₁₂]
    have hVrow' : ∀ val, U⁻¹ default val = (Pi.single default 1 : l → R) val := by
      intro val
      have h := congrArg (fun z => z val) hVrow
      simpa [Matrix.mulVec, dotProduct, Matrix.transpose_apply, Pi.single_apply,
        Finset.sum_ite_eq'] using h
    ext i
    cases i <;> simp [Matrix.fromBlocks_mulVec, e₁, Pi.single_apply, hcolinl, hVrow',
      Matrix.mulVec_zero, Matrix.one_mulVec, Matrix.zero_mulVec]

/-- **`e₁ᵀ J y = y₁ default`**: pairing `e₁` against `J·(y₁,y₂)` reads off the first block's
default coordinate. -/
theorem e₁_dot_J_mulVec {R : Type*} [Field R] (y₁ y₂ : l → R) :
    dotProduct (e₁ : (l ⊕ l) → R) ((J l R).mulVec (Sum.elim y₁ y₂)) = y₁ default := by
  have hJy : (J l R).mulVec (Sum.elim y₁ y₂) = Sum.elim (-y₂) y₁ := by
    rw [J, Matrix.fromBlocks_mulVec]
    ext i; cases i <;> simp [Matrix.neg_mulVec, Matrix.one_mulVec, Matrix.zero_mulVec]
  rw [hJy, dotProduct_comm]
  simpa [e₁, mul_one] using (dotProduct_single (Sum.elim (-y₂) y₁) (1 : R) (Sum.inr default))

/-- **General-n transitivity.** The symplectic group acts transitively on `{xᵀJy = 1}`: given
`xᵀJy = 1`, there is a symplectic `S` with `S·x = e₁` and `S·y = e₀` (equivalently, `S⁻¹`
carries the
canonical pair to `(x,y)`). So all shadows are ONE orbit of ONE motive. -/
theorem transitivity_gen {R : Type*} [Field R] [CharZero R]
    (x y : (l ⊕ l) → R) (hN : dotProduct x ((J l R).mulVec y) = 1) :
    ∃ S : Matrix (l ⊕ l) (l ⊕ l) R, S ∈ symplecticGroup l R ∧
      S.mulVec x = (e₁ : (l ⊕ l) → R) ∧ S.mulVec y = (e₀ : (l ⊕ l) → R) := by
  let x₁ : l → R := x ∘ Sum.inl
  let x₂ : l → R := x ∘ Sum.inr
  by_cases hx₂ : x₂ ≠ 0
  · -- generic case: x₂ ≠ 0
    obtain ⟨T₁, hT₁, hx⟩ := exists_reduce_to_e₁ x₁ x₂ hx₂
    have hx' : T₁.mulVec x = (e₁ : (l ⊕ l) → R) := by
      simpa [x₁, x₂] using hx
    have hpair : dotProduct (e₁ : (l ⊕ l) → R) ((J l R).mulVec (T₁.mulVec y)) = 1 := by
      rw [← hx']
      exact Mitchell.pairing_invariant T₁ hT₁ x y ▸ hN
    have hy₁ : (T₁.mulVec y ∘ Sum.inl) default = 1 := by
      have h := e₁_dot_J_mulVec (T₁.mulVec y ∘ Sum.inl) (T₁.mulVec y ∘ Sum.inr)
      have hdecomp : T₁.mulVec y = Sum.elim (T₁.mulVec y ∘ Sum.inl) (T₁.mulVec y ∘ Sum.inr) := by
        funext i; cases i <;> rfl
      rw [← hdecomp] at h
      exact h.symm.trans hpair
    obtain ⟨T₂, hT₂, hy₀, he₁⟩ :=
      exists_reduce_to_e₀_fixing_e₁ (T₁.mulVec y ∘ Sum.inl) (T₁.mulVec y ∘ Sum.inr) hy₁
    refine ⟨T₂ * T₁, (symplecticGroup l R).mul_mem hT₂ hT₁, ?_, ?_⟩
    · rw [← Matrix.mulVec_mulVec, hx']
      exact he₁
    · rw [← Matrix.mulVec_mulVec]
      simpa using hy₀
  · -- x₂ = 0: swap with J
    have hx₁ne : x₁ ≠ 0 := by
      intro h
      have hx₂eq : x₂ = 0 := not_ne_iff.mp hx₂
      have hxzero : x = 0 := by
        rw [show x = Sum.elim x₁ x₂ by funext i; cases i <;> rfl]
        simp [h, hx₂eq]
      have hN0 : dotProduct x ((J l R).mulVec y) = 0 := by
        simp [hxzero]
      rw [hN0] at hN
      exact zero_ne_one hN
    -- J x = (0, x₁), whose second block x₁ ≠ 0
    have hJx : (J l R).mulVec x = Sum.elim (-x₂) x₁ := by
      rw [J, Matrix.fromBlocks_mulVec]
      ext i; cases i <;> simp [x₁, x₂, Matrix.neg_mulVec, Matrix.one_mulVec, Matrix.zero_mulVec]
    obtain ⟨T₁, hT₁, hJx₁⟩ := exists_reduce_to_e₁ (-x₂) x₁ hx₁ne
    have hJx₁' : T₁.mulVec ((J l R).mulVec x) = (e₁ : (l ⊕ l) → R) := by
      simpa [hJx] using hJx₁
    have hJ : (J l R) ∈ symplecticGroup l R := Mitchell.J_mem
    have hpair :
        dotProduct (e₁ : (l ⊕ l) → R) ((J l R).mulVec (T₁.mulVec ((J l R).mulVec y))) = 1 := by
      rw [← hJx₁']
      exact Mitchell.pairing_invariant T₁ hT₁ ((J l R).mulVec x) ((J l R).mulVec y) ▸
        (Mitchell.pairing_invariant (J l R) hJ x y ▸ hN)
    have hy₁ : (T₁.mulVec ((J l R).mulVec y) ∘ Sum.inl) default = 1 := by
      have h := e₁_dot_J_mulVec (T₁.mulVec ((J l R).mulVec y) ∘ Sum.inl)
        (T₁.mulVec ((J l R).mulVec y) ∘ Sum.inr)
      have hdecomp : T₁.mulVec ((J l R).mulVec y) =
          Sum.elim (T₁.mulVec ((J l R).mulVec y) ∘ Sum.inl)
            (T₁.mulVec ((J l R).mulVec y) ∘ Sum.inr) := by
        funext i; cases i <;> rfl
      rw [← hdecomp] at h
      exact h.symm.trans hpair
    obtain ⟨T₂, hT₂, hy₀, he₁⟩ :=
      exists_reduce_to_e₀_fixing_e₁ (T₁.mulVec ((J l R).mulVec y) ∘ Sum.inl)
        (T₁.mulVec ((J l R).mulVec y) ∘ Sum.inr) hy₁
    refine ⟨T₂ * T₁ * (J l R),
      (symplecticGroup l R).mul_mem ((symplecticGroup l R).mul_mem hT₂ hT₁) hJ, ?_, ?_⟩
    · rw [← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec]
      rw [hJx₁']
      exact he₁
    · rw [← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec]
      simpa using hy₀

end GLBasisExtension

end PaclandProof
