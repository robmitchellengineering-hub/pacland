import Mathlib.Analysis.CStarAlgebra.Matrix
import Mathlib.LinearAlgebra.UnitaryGroup
import Mathlib.Topology.Algebra.Star.Unitary

/-! # The compactness of U(n) and SU(n)

The unitary group `Matrix.unitaryGroup (Fin n) ℂ` and the special unitary group
`Matrix.specialUnitaryGroup (Fin n) ℂ` are compact. The proof uses the canonical **product topology**
on the matrices (not a matrix norm, which is scoped/ambiguous): every entry of a unitary matrix lies in
the closed unit ball (`entry_norm_bound_of_unitary`), so the matrix space is compact (`IsCompact.matrix`),
and the unitary/`det = 1` conditions are closed (`isClosed_unitary`, `Continuous.matrix_det`).

This closes Item 1 of the concrete-SU(N) goal — the `CompactSpace` instance that
`MeasureTheory.Measure.haarMeasure` needs. -/

open scoped Matrix

namespace QM

noncomputable section

/-- **The unitary group U(n) is compact** — a closed subset of the compact set of matrices with entries in
the closed unit ball (the product topology, via `IsCompact.matrix`). -/
theorem unitaryGroup_compactSpace (n : ℕ) : CompactSpace (Matrix.unitaryGroup (Fin n) ℂ) := by
  let K : Set ℂ := Metric.closedBall 0 1
  have hKmat : IsCompact (K.matrix : Set (Matrix (Fin n) (Fin n) ℂ)) :=
    IsCompact.matrix (isCompact_closedBall (0 : ℂ) (1 : ℝ))
  have hsub : (Matrix.unitaryGroup (Fin n) ℂ : Set (Matrix (Fin n) (Fin n) ℂ)) ⊆ K.matrix := by
    intro U hU i j
    simpa [K, Metric.mem_closedBall, dist_eq_norm] using entry_norm_bound_of_unitary hU i j
  have hclosed : IsClosed (Matrix.unitaryGroup (Fin n) ℂ : Set (Matrix (Fin n) (Fin n) ℂ)) :=
    isClosed_unitary
  exact isCompact_iff_compactSpace.mp (hKmat.of_isClosed_subset hclosed hsub)

/-- **The special unitary group SU(n) is compact** — the closed `det = 1` subset of the compact U(n). -/
theorem specialUnitaryGroup_compactSpace (n : ℕ) :
    CompactSpace (Matrix.specialUnitaryGroup (Fin n) ℂ) := by
  let K : Set ℂ := Metric.closedBall 0 1
  have hKmat : IsCompact (K.matrix : Set (Matrix (Fin n) (Fin n) ℂ)) :=
    IsCompact.matrix (isCompact_closedBall (0 : ℂ) (1 : ℝ))
  have hsub : (Matrix.specialUnitaryGroup (Fin n) ℂ : Set (Matrix (Fin n) (Fin n) ℂ)) ⊆ K.matrix := by
    intro U hU i j
    have hU' : U ∈ Matrix.unitaryGroup (Fin n) ℂ := (Matrix.mem_specialUnitaryGroup_iff.mp hU).1
    simpa [K, Metric.mem_closedBall, dist_eq_norm] using entry_norm_bound_of_unitary hU' i j
  have hdet : IsClosed ((MonoidHom.mker (Matrix.detMonoidHom (n := Fin n) (R := ℂ)) :
      Set (Matrix (Fin n) (Fin n) ℂ))) := by
    change IsClosed ((fun A : Matrix (Fin n) (Fin n) ℂ => A.det) ⁻¹' {1})
    exact isClosed_singleton.preimage (Continuous.matrix_det continuous_id)
  have hclosed : IsClosed (Matrix.specialUnitaryGroup (Fin n) ℂ :
      Set (Matrix (Fin n) (Fin n) ℂ)) := by
    rw [show (Matrix.specialUnitaryGroup (Fin n) ℂ : Set (Matrix (Fin n) (Fin n) ℂ)) =
        (Matrix.unitaryGroup (Fin n) ℂ : Set (Matrix (Fin n) (Fin n) ℂ)) ∩
          (MonoidHom.mker (Matrix.detMonoidHom (n := Fin n) (R := ℂ)) :
            Set (Matrix (Fin n) (Fin n) ℂ)) by rfl]
    exact isClosed_unitary.inter hdet
  exact isCompact_iff_compactSpace.mp (hKmat.of_isClosed_subset hclosed hsub)

end

end QM
