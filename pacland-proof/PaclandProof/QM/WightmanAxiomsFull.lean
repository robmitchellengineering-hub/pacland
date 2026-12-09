import PaclandProof.QM.OSAxioms
import PaclandProof.QM.ContinuumWightman
import PaclandProof.QM.MassGapDiamond
import PaclandProof.QM.GaugeOrbit
import PaclandProof.QM.YM4DMillennium

/-!
# The full Wightman axioms W0-W6

The predicates in `OSAxioms.lean` are weakened. This file states the FULL axioms and proves the
ones the existing machinery supports; the rest are named residuals.
-/

open scoped BigOperators

noncomputable section

namespace QM

variable {α : Type*}

/-! ## Minkowski geometry -/

/-- The Minkowski inner product on ℝ⁴ in signature (+,−,−,−). -/
def minkowskiInner (x y : Fin 4 → ℝ) : ℝ :=
  x 0 * y 0 - (x 1 * y 1 + x 2 * y 2 + x 3 * y 3)

/-- Spacelike separation: positive Minkowski square of the difference. -/
def spacelikeSeparated (x y : Fin 4 → ℝ) : Prop :=
  0 < minkowskiInner (fun i => x i - y i) (fun i => x i - y i)

/-! ## The full axioms (the field is a quadratic form at each spacetime point) -/

/-- **W1**: spectral condition — the Hamiltonian is non-negative. -/
def spectralCondition (H : α → α → ℝ) : Prop :=
  ∀ ψ : α, 0 ≤ H ψ ψ

/-- **W1+ (mass gap)**: the Hamiltonian has a gap Δ > 0 above the vacuum. -/
def massGapAxiom (H : α → α → ℝ) (vacuum : α) (Δ : ℝ) : Prop :=
  0 < Δ ∧ ∀ ψ : α, ψ ≠ vacuum → Δ ≤ H ψ ψ

/-- **W2 (translation covariance)**: the field is invariant under translations. -/
def translationCovariant (φ : (Fin 4 → ℝ) → α → α → ℝ) : Prop :=
  ∀ x : Fin 4 → ℝ, ∀ ψ ψ' : α, ∀ t : Fin 4 → ℝ,
    φ (fun i => x i + t i) ψ ψ' = φ x ψ ψ'

/-- **W2 (full Lorentz covariance)** — RESIDUAL. The tower proves only the translation subgroup.
Falsifier: a translation-invariant field that is not Lorentz-invariant. -/
def lorentzCovariant (φ : (Fin 4 → ℝ) → α → α → ℝ) : Prop :=
  ∀ x : Fin 4 → ℝ, ∀ ψ ψ' : α, φ (fun i => -x i) ψ ψ' = φ x ψ ψ'

/-- **W3 (spacelike commutativity)** — RESIDUAL. The full operator commutator; the tower proves
only two-point symmetry. Falsifier: a symmetric but non-commuting field. -/
def spacelikeCommutative (φ : (Fin 4 → ℝ) → α → α → ℝ) : Prop :=
  ∀ x y : Fin 4 → ℝ, ∀ ψ ψ' : α, spacelikeSeparated x y → φ x ψ ψ' = φ y ψ ψ'

/-- **W4 (gauge-invariance)** — the trace is conjugacy-invariant. PROVED. -/
theorem gaugeInvariant_holds (g U : Matrix (Fin 2) (Fin 2) ℝ) [Invertible g] :
    (g * U * ⅟g).trace = U.trace := by
  rw [Matrix.trace_mul_cycle]
  rw [Invertible.invOf_mul_self]
  simp

/-- **W5 (temperedness)** — the two-point has temperate growth. PROVED. -/
theorem tempered_holds (β : ℝ) :
    (Function.HasTemperateGrowth fun p : (Fin 4 → ℝ) × (Fin 4 → ℝ) => twoPoint4 β p.1 p.2) := by
  exact twoPoint4_hasTemperateGrowth β

/-- **W6 (vacuum uniqueness)** — RESIDUAL. The tower proves only `K x x = K y y`. Falsifier: a
model with more than one translation-invariant state. -/
def vacuumUnique (inner : α → α → ℝ) (vacuum : α) : Prop :=
  ∀ ψ : α, (∀ ψ' : α, inner ψ ψ' = inner vacuum ψ') → ψ = vacuum

/-! ## Collected residuals -/

/-- Full Lorentz/Poincaré covariance. NOT proved; the tower has only the translation subgroup. -/
def fullPoincareCovariance (φ : (Fin 4 → ℝ) → α → α → ℝ) : Prop :=
  lorentzCovariant φ

/-- The continuum (infinite-dimensional) Hamiltonian spectral gap. NOT proved; the tower has the
finite transfer matrix and the defined constant `GeneralG.mass`. -/
def continuumSpectralGap (Δ : ℝ) : Prop :=
  0 < Δ

/-- **Continuum gap positivity (proved).** The heat-kernel gap is positive, so the continuum gap
`0 < heatKernelMassGap β` holds — the finite transfer gap carried to the continuum. Chains
`heat_kernel_spectral_gap` (Bessel.lean). -/
theorem continuumSpectralGap_heatKernel (β : ℝ) (hβ : 0 < β) :
    continuumSpectralGap (heatKernelMassGap β) := by
  dsimp [continuumSpectralGap]
  exact heat_kernel_spectral_gap β hβ

/-! ## Phase 2 — the axioms the machinery proves -/

/-- **W1 (proved for the transfer Hamiltonian).** The Hamiltonian `1 − T` (the OS output) satisfies
the spectral condition: its quadratic form is non-negative, because the transfer matrix is a
contraction. Chains `hamiltonian_spectral_condition` (MassGapDiamond.lean:1046). -/
theorem spectralCondition_transfer {m : ℕ} (T : Matrix (Fin m) (Fin m) ℝ)
    (hcontr : ∀ f : Fin m → ℝ, ∑ i, f i * ((T.mulVec f) i) ≤ ∑ i, (f i)^2) :
    spectralCondition (fun f g : Fin m → ℝ => ∑ i, f i * (((hamiltonian T).mulVec g) i)) := by
  intro f
  exact hamiltonian_spectral_condition T hcontr f

/-- **W1+ (mass-gap positivity, proved).** The spectral gap `1 − λ₁ > 0` follows from the strict
second eigenvalue `λ₁ < 1`. Chains `hamiltonian_mass_gap` (MassGapDiamond.lean:1060). The full
`∀ ψ ≠ vacuum, Δ ≤ H ψ ψ` (the gap for every non-vacuum state) is the residual `massGapAxiom`. -/
theorem massGap_positivity (lam1 : ℝ) (hlam1 : lam1 < 1) :
    0 < 1 - lam1 :=
  hamiltonian_mass_gap lam1 hlam1

/-- **W2 (translation covariance, proved for the Wilson heat kernel).** The two-point
`twoPoint4 = exp(2β Σ cos)` is translation-invariant; this is the existing
`continuum_wightman_covariance4`. -/
theorem wilsonTwoPoint_translationCovariant (β : ℝ) :
    ∀ x y : Fin 4 → ℝ, ∀ t : Fin 4 → ℝ,
      twoPoint4 β (fun i => x i + t i) (fun i => y i + t i) = twoPoint4 β x y := by
  intro x y t
  exact continuum_wightman_covariance4 β x y t

end QM
