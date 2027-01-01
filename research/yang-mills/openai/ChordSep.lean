import PublicWilson
import YM.Gauge.MatrixGroup

/-! Separation of the chord metric, and the fact that the matrix Frobenius
seminorm is a genuine norm. Together with `chord_one`/`chord_inv`/`chord_triangle`
this gives the bi-invariant chord metric `d(x,y) = chord (x⁻¹·y)` its metric axioms
(the topology-compatibility half of the full `MetricSpace` remains). -/
set_option autoImplicit false
set_option maxHeartbeats 2000000
noncomputable section
namespace YangMills.Pacland.WilsonAnimals
open MeasureTheory
open scoped Matrix.Norms.Frobenius

/-- The matrix Frobenius seminorm is a genuine norm: `‖A‖ = 0` implies `A = 0`,
via the entry decomposition `‖A‖ = (Σ ‖A_ij‖²)^(1/2)` and the complex modulus. -/
theorem frobenius_eq_zero {r : ℕ} (A : Matrix (Fin r) (Fin r) ℂ) : ‖A‖ = 0 → A = 0 := by
  intro h
  rw [Matrix.frobenius_norm_def] at h
  have hsum : (∑ i, ∑ j, ‖A i j‖ ^ 2) = 0 := by
    have hpos : 0 ≤ ∑ i, ∑ j, ‖A i j‖ ^ 2 := by
      apply Finset.sum_nonneg; intro i _
      apply Finset.sum_nonneg; intro j _
      exact sq_nonneg _
    have hsqrt : Real.sqrt (∑ i, ∑ j, ‖A i j‖ ^ 2) = 0 := by
      simpa [Real.sqrt_eq_rpow] using h
    have hsq : (Real.sqrt (∑ i, ∑ j, ‖A i j‖ ^ 2)) ^ 2 = 0 := by rw [hsqrt]; norm_num
    simpa [Real.sq_sqrt hpos] using hsq
  apply Matrix.ext
  intro i j
  have h_ij2 : ‖A i j‖ ^ 2 = 0 := by
    exact (Finset.sum_eq_zero_iff_of_nonneg (fun j _ => sq_nonneg _)).mp
      ((Finset.sum_eq_zero_iff_of_nonneg (fun i _ => Finset.sum_nonneg (fun j _ => sq_nonneg _))).mp
        hsum i (Finset.mem_univ i)) j (Finset.mem_univ j)
  have h_ij : ‖A i j‖ = 0 := by exact (sq_eq_zero_iff.mp h_ij2)
  exact norm_eq_zero.mp h_ij

variable (g : GaugeGroup)
def core : YM.Gauge := ⟨g.n, g.image, g.imageClosed⟩

/-- Separation of the chord metric: `chord x = 0` iff `x = 1` (the identity).
This is the `eq_of_dist_eq_zero` axiom for the bi-invariant chord metric
`d(x,y) = chord (x⁻¹·y)`. -/
theorem chord_eq_zero_iff (x : (core g).El) : (core g).chord x = 0 ↔ x = 1 := by
  constructor
  · intro h
    have hsqrt : Real.sqrt (core g).repDim ≠ 0 :=
      (Real.sqrt_pos.2 (by exact_mod_cast (core g).dimPos)).ne'
    have hnorm : ‖(core g).mat x - (1 : (core g).Mat)‖ = 0 := by
      unfold YM.Gauge.chord at h
      rcases (div_eq_zero_iff.mp h) with hz | hz
      · exact hz
      · exact False.elim (hsqrt hz)
    have hmat : (core g).mat x = 1 := by
      exact sub_eq_zero.mp (frobenius_eq_zero ((core g).mat x - 1) hnorm)
    exact (core g).mat_injective (by rw [hmat, (core g).mat_one])
  · intro h
    rw [h]
    exact (core g).chord_one

end YangMills.Pacland.WilsonAnimals
