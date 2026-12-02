import Mathlib.Analysis.CStarAlgebra.Matrix
import Mathlib.Analysis.Matrix.MeasurableSpace
import Mathlib.LinearAlgebra.UnitaryGroup
import Mathlib.MeasureTheory.Constructions.BorelSpace.Complex
import Mathlib.MeasureTheory.Measure.Haar.Basic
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
instance unitaryGroup_compactSpace (n : ℕ) : CompactSpace (Matrix.unitaryGroup (Fin n) ℂ) := by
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
instance specialUnitaryGroup_compactSpace (n : ℕ) :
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

/-- **SU(n) has continuous inversion.** The inverse on the special unitary group is `star`
(the matrix conjugate-transpose), and `star` is continuous: on the ambient matrices it is
`continuous_id.matrix_conjTranspose`, so on the subspace it is continuous by the induced topology.

(For `Matrix.unitaryGroup`, `ContinuousInv` — and indeed the whole `IsTopologicalGroup` — is
already inferred by `Mathlib.Topology.Algebra.Star.Unitary` from `ContinuousStar` on the matrices;
`specialUnitaryGroup` is a `Submonoid`, not a `unitary`, so it needs this instance.) -/
instance specialUnitaryGroup_continuousInv (n : ℕ) :
    ContinuousInv (Matrix.specialUnitaryGroup (Fin n) ℂ) where
  continuous_inv := continuous_induced_rng.mpr continuous_subtype_val.star

/-- **SU(n) is a topological group** — continuous multiplication (inherited from the matrix
`Submonoid`, via `Submonoid.continuousMul`) and the continuous inverse above. -/
instance specialUnitaryGroup_isTopologicalGroup (n : ℕ) :
    IsTopologicalGroup (Matrix.specialUnitaryGroup (Fin n) ℂ) where

/-- **The SU(N) Haar measure**, the (left-)invariant probability measure on the compact group
`Matrix.specialUnitaryGroup (Fin N) ℂ`, normalized so that the whole group `⊤` has measure `1`. -/
noncomputable def suNHaar (N : ℕ) :
    MeasureTheory.Measure (Matrix.specialUnitaryGroup (Fin N) ℂ) :=
  MeasureTheory.Measure.haarMeasure
    (⊤ : TopologicalSpace.PositiveCompacts (Matrix.specialUnitaryGroup (Fin N) ℂ))

end

end QM
