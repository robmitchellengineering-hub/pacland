import Mathlib
import PaclandProof.QM.FullLattice
import PaclandProof.QM.RgFlow

open Real
open scoped BigOperators

namespace QM

/-- **The normalized SU(N) two-point function** — the Gibbs expectation of the gauge-invariant trace
observable, the position-space correlation whose momentum-space bound is the FSS Gaussian domination.
`twoPointYM β x y = ⟨traceObservable x y⟩_β = Z⁻¹ ∫ traceObservable x y · e^(−β·S) dμ`. This is the object
`gaussianDominationStatement` must be instantiated on (the bare def is false for arbitrary g,J; this is the
specific g). -/
noncomputable def twoPointYM {N L : ℕ} [NeZero N] [NeZero L] (β : ℝ) (x y : latticeSite4 L) : ℝ :=
  gibbsMoment wilsonActionOnLinks (haarMeasureOnLinks (N := N) (L := L)) β
    (fun _ => 1) (traceObservable (N := N) (L := L) x y) / partitionFunction (N := N) (L := L) β

/-- **The momentum-space two-point function** — the discrete Fourier transform of `twoPointYM` along the
spatial directions at fixed time. This is the `g` that the FSS infrared bound `g(k) ≤ 1/(2J(k)+m²)` must
hold for. -/
noncomputable def twoPointYM_momentum {N L : ℕ} [NeZero N] [NeZero L] (β : ℝ) (k : Fin L) (t : Fin L) : ℝ :=
  ∑ x : Fin L, Real.cos (2 * Real.pi * (k.val : ℝ) * (x.val : ℝ) / L)
    * twoPointYM (N := N) (L := L) β (⟨x, t, t, t⟩ : latticeSite4 L) (⟨0, t, t, t⟩ : latticeSite4 L)

/-- **The FSS Gaussian domination for the SU(N) two-point function** — the precise target: the
momentum-space two-point is bounded by the free propagator `1/(2J(k)+m²)`. This is the statement the
reflection-plane sum must prove. -/
def fssGaussianDominationYM {N L : ℕ} [NeZero N] [NeZero L] (m : ℝ) : Prop :=
  ∀ (k : Fin L) (t : Fin L), 0 ≤ twoPointYM_momentum (N := N) (L := L) 0 k t →
    twoPointYM_momentum (N := N) (L := L) 0 k t ≤
      1 / (2 * (∑ μ : Fin 3, (1 - Real.cos (2 * Real.pi * (k.val : ℝ) / L))) + m ^ 2)

end QM
