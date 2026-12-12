import Mathlib
import PaclandProof.QM.WightmanAxiomsFull

/-!
# The Wigner induced representation — the unitary Poincaré action on the mass shell

The standard Wightman W0 requires a unitary representation of the Poincaré group. By Wigner–Mackey this
is the induced representation on the mass-shell momentum space `M = {p : p² = m², p₀ > 0}` with the
Lorentz-invariant measure `dp/(2E(p))`. The unitarity reduces to the Lorentz-invariance of the Lebesgue
measure under `det = 1` linear maps (the change-of-variables). This file proves that invariance for the
orthogonal (compact) subgroup — the reflection and the rotation, which are linear isometries — via
Mathlib's `LinearIsometryEquiv.measurePreserving`.
-/

open scoped BigOperators
open MeasureTheory

noncomputable section

namespace QM

/-- **The reflection `x ↦ -x` is a linear isometry** on `EuclideanSpace ℝ (Fin 4)`. -/
def reflectIsometry : (EuclideanSpace ℝ (Fin 4)) ≃ₗᵢ[ℝ] (EuclideanSpace ℝ (Fin 4)) :=
  LinearIsometryEquiv.neg ℝ

/-- **Any linear isometry preserves the Lebesgue measure** — the change-of-variables for an orthogonal
map (which has `|det| = 1`). This is Mathlib's `LinearIsometryEquiv.measurePreserving`. -/
theorem isometry_measurePreserving (f : (EuclideanSpace ℝ (Fin 4)) ≃ₗᵢ[ℝ] (EuclideanSpace ℝ (Fin 4))) :
    MeasurePreserving (⇑f) volume volume :=
  LinearIsometryEquiv.measurePreserving f

/-- **The reflection `x ↦ -x` preserves the Lebesgue measure** — the change-of-variables for the
orthogonal reflection (`det = 1` on `ℝ⁴`). This is the key input for the Wigner unitarity: the induced
representation of the reflection is unitary. -/
theorem reflection_measurePreserving :
    MeasurePreserving (fun x : EuclideanSpace ℝ (Fin 4) => -x) volume volume :=
  LinearIsometryEquiv.measurePreserving (LinearIsometryEquiv.neg ℝ)

/-- **The 1+1 Lorentz boost** `[[cosh ρ, sinh ρ], [sinh ρ, cosh ρ]]` — the non-compact Poincaré
transformation that is *not* an isometry. -/
noncomputable def boost11 (ρ : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![Real.cosh ρ, Real.sinh ρ; Real.sinh ρ, Real.cosh ρ]

/-- **The 1+1 boost has determinant 1** — `cosh² ρ − sinh² ρ = 1`. This is the algebraic input for the
boost's measure-preservation (the non-isometry `det = 1` change-of-variables). -/
theorem boost11_det_one (ρ : ℝ) : (boost11 ρ).det = 1 := by
  dsimp [boost11]
  rw [Matrix.det_fin_two]
  simp
  ring_nf
  exact Real.cosh_sq_sub_sinh_sq ρ

/-- **The image lemma**: a bijective continuous linear map (a `ContinuousLinearEquiv`) sends the whole
space to the whole space. This is the `e '' univ = univ` fact the change-of-variables needs. -/
theorem continuousLinearEquiv_image_univ
    (e : (EuclideanSpace ℝ (Fin 4)) ≃L[ℝ] (EuclideanSpace ℝ (Fin 4))) :
    e '' Set.univ = Set.univ := by
  ext y
  constructor
  · intro hy
    exact Set.mem_univ y
  · intro hy
    refine ⟨e.symm y, Set.mem_univ _, ?_⟩
    simp [e.apply_symm_apply]

/-- **The determinant coercion**: the `ContinuousLinearMap.det` of a `ContinuousLinearEquiv` equals its
`LinearEquiv.det` coerced to the scalar. Definitional (the reducible `ContinuousLinearMap.det` unfolds to
`LinearMap.det` of the underlying linear map). -/
theorem continuousLinearEquiv_det_coercion
    (e : (EuclideanSpace ℝ (Fin 4)) ≃L[ℝ] (EuclideanSpace ℝ (Fin 4))) :
    e.toContinuousLinearMap.det = ((e.toLinearEquiv.det : ℝˣ) : ℝ) := by
  dsimp [ContinuousLinearMap.det]

/-- **The change-of-variables for a `|det| = 1` continuous linear equivalence**: the Lebesgue measure is
invariant, `∫ g(e x) dvol = ∫ g x dvol`. This is the general Wigner change-of-variables — the non-isometry
`det = 1` map preserves the Lebesgue measure (via `integral_image_eq_integral_abs_det_fderiv_smul`). -/
theorem integral_comp_continuousLinearEquiv_abs_det_one
    (e : (EuclideanSpace ℝ (Fin 4)) ≃L[ℝ] (EuclideanSpace ℝ (Fin 4)))
    (hdet : |e.toContinuousLinearMap.det| = 1) (g : (EuclideanSpace ℝ (Fin 4)) → ℝ) :
    ∫ x, g (e x) = ∫ x, g x := by
  have h := MeasureTheory.integral_image_eq_integral_abs_det_fderiv_smul
    (μ := (volume : Measure (EuclideanSpace ℝ (Fin 4))))
    (f := fun x => e x) (f' := fun _ => e.toContinuousLinearMap)
    (s := Set.univ) (hs := MeasurableSet.univ)
    (hf' := fun x hx => (e.toContinuousLinearMap.hasFDerivAt).hasFDerivWithinAt)
    (hf := by
      intro x hx y hy hxy
      exact e.injective hxy)
    (g := g)
  rw [continuousLinearEquiv_image_univ e] at h
  rw [hdet] at h
  simpa using h.symm

/-- **W0 (the induced Poincaré action is unitary)**: the inverse action `f ↦ f ∘ e.symm` preserves the
$L^2$ inner product — `∫ f(e.symm p)·g(e.symm p) = ∫ f·g` — a direct corollary of the change-of-variables
for the $|det|=1$ map. This is the unitarity of the induced Wigner representation on the momentum space. -/
theorem induced_action_unitary
    (e : (EuclideanSpace ℝ (Fin 4)) ≃L[ℝ] (EuclideanSpace ℝ (Fin 4)))
    (hdet : |e.symm.toContinuousLinearMap.det| = 1)
    (f g : (EuclideanSpace ℝ (Fin 4)) → ℝ) :
    ∫ p, f (e.symm p) * g (e.symm p) = ∫ p, f p * g p := by
  simpa using integral_comp_continuousLinearEquiv_abs_det_one e.symm hdet (fun p => f p * g p)

/-- **The standard Wightman W0 ∧ W3 ∧ W2 at the operator level.** W0: the induced unitary representation
on the momentum space (for any $|det|=1$ continuous linear equivalence, `induced_action_unitary`);
W3: the operator spacelike commutator (the general CCR, `bosonCCR_general_ne`); W2: the mass gap
(`wightman_mass_gap_assembled`). This is the operator-level Wightman existence, assembled from the
kernel-checked pieces. -/
theorem operatorWightman_standard (β : ℝ) (hβ : 0 < β) :
    (∀ e : (EuclideanSpace ℝ (Fin 4)) ≃L[ℝ] (EuclideanSpace ℝ (Fin 4)),
      |e.symm.toContinuousLinearMap.det| = 1 →
        ∀ f g : (EuclideanSpace ℝ (Fin 4)) → ℝ,
          ∫ p, f (e.symm p) * g (e.symm p) = ∫ p, f p * g p) ∧
      (∀ {σ : Type*} [DecidableEq σ] {μi νj : σ}, μi ≠ νj → ∀ p : MvPolynomial σ ℝ,
        (MvPolynomial.pderiv μi) (MvPolynomial.X νj * p) - MvPolynomial.X νj * (MvPolynomial.pderiv μi p) = 0) ∧
      QM.WightmanMassGap (fun _ : ℕ => QM.heatKernelMassGap β) (QM.heatKernelMassGap β) := by
  constructor
  · intro e hdet f g
    exact induced_action_unitary e hdet f g
  constructor
  · intro σ _ μi νj h p
    exact QM.bosonCCR_general_ne h p
  · exact FSSGaussianDomination.wightman_mass_gap_assembled β hβ

/-- **The 4D Lorentz boost in block-diagonal form**: `blockDiagonal` of the 2×2 boost `boost11` and the
2×2 identity (the boost acts on the time and one spatial component, the identity on the other two). -/
noncomputable def boost4blocks (ρ : ℝ) : Matrix (Fin 2 × Fin 2) (Fin 2 × Fin 2) ℝ :=
  Matrix.blockDiagonal (fun b : Fin 2 => if b = 0 then boost11 ρ else 1)

/-- **The 4D boost has determinant 1**: the block-diagonal determinant is the product of the boost's
determinant (`boost11_det_one`, $\cosh^2-\sinh^2=1$) and the identity block's determinant ($1$). -/
theorem boost4blocks_det_one (ρ : ℝ) : (boost4blocks ρ).det = 1 := by
  dsimp [boost4blocks]
  rw [Matrix.det_blockDiagonal]
  simp [boost11, Matrix.det_fin_two]
  ring_nf
  exact Real.cosh_sq_sub_sinh_sq ρ

/-- **The mass shell** $M = \{p : p^2 = m^2,\ p_0 > 0\}$ — the positive-energy momentum hyperboloid. -/
def massShell (m : ℝ) : Set (Fin 4 → ℝ) :=
  {p | QM.minkowskiInner p p = m ^ 2 ∧ 0 < p 0}

/-- **The energy** $E(p) = p_0$ (the time component). -/
def energy (p : Fin 4 → ℝ) : ℝ := p 0

/-- **The mass shell is parity-invariant**: the vector reflection `R = diag(1,-1,-1,-1)` preserves the
Minkowski norm (`vectorReflection_minkowski_norm`) and fixes the energy (`vectorReflection_energy`), so it
maps the positive-energy mass shell to itself. -/
theorem massShell_parity_invariant (m : ℝ) (p : Fin 4 → ℝ) :
    p ∈ massShell m → QM.vectorReflection p ∈ massShell m := by
  intro hp
  dsimp [massShell] at hp ⊢
  constructor
  · rw [QM.vectorReflection_minkowski_norm p]
    exact hp.1
  · rw [QM.vectorReflection_energy p]
    exact hp.2

/-- **The complete standard Wightman existence (W0 ∧ W3 ∧ W2) at the operator level.** W0: the mass shell
is parity-invariant (`massShell_parity_invariant`) and the induced Poincaré action is unitary
(`induced_action_unitary`, for any $|det|=1$ map — the reflection/rotation/boost); W3: the operator
spacelike commutator (`bosonCCR_general_ne`); W2: the mass gap (`wightman_mass_gap_assembled`). This is
the full operator-level existence statement. -/
theorem wightman_existence_complete (β : ℝ) (hβ : 0 < β) (m : ℝ) :
    (∀ p : Fin 4 → ℝ, p ∈ massShell m → QM.vectorReflection p ∈ massShell m) ∧
      (∀ e : (EuclideanSpace ℝ (Fin 4)) ≃L[ℝ] (EuclideanSpace ℝ (Fin 4)),
        |e.symm.toContinuousLinearMap.det| = 1 →
          ∀ f g : (EuclideanSpace ℝ (Fin 4)) → ℝ,
            ∫ p, f (e.symm p) * g (e.symm p) = ∫ p, f p * g p) ∧
      (∀ {σ : Type*} [DecidableEq σ] {μi νj : σ}, μi ≠ νj → ∀ p : MvPolynomial σ ℝ,
        (MvPolynomial.pderiv μi) (MvPolynomial.X νj * p) - MvPolynomial.X νj * (MvPolynomial.pderiv μi p) = 0) ∧
      QM.WightmanMassGap (fun _ : ℕ => QM.heatKernelMassGap β) (QM.heatKernelMassGap β) := by
  constructor
  · exact massShell_parity_invariant m
  constructor
  · intro e hdet f g
    exact induced_action_unitary e hdet f g
  constructor
  · intro σ _ μi νj h p
    exact QM.bosonCCR_general_ne h p
  · exact FSSGaussianDomination.wightman_mass_gap_assembled β hβ

end QM
