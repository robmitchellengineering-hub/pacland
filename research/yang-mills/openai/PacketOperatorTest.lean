/- Regression test for separation on actual endomorphisms of a complete submodule.
The slot representation is an input here. PacketSeparation obtains it from Ground.spots. -/
import PacketGround
import Mathlib.Analysis.InnerProductSpace.Projection.Basic

noncomputable section
namespace YangMills.Pacland
open scoped NNReal
variable {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
variable (D : Submodule ℂ H) [CompleteSpace D]
abbrev TestOp := D →L[ℂ] D
variable {W : Type} (valid : W → Prop) (slab : ℝ≥0 → W → Prop)
  (atom : W → ℝ≥0 → TestOp D)
def gens : Set (TestOp D) := {a | ∃ w d, slab d w ∧ a = atom w d}
private theorem boring (X : Type) [NormedAddCommGroup X] [InnerProductSpace ℂ X] [CompleteSpace X] : IsSemitopologicalSemiring (X →L[ℂ] X) := inferInstance
private theorem norms (X : Type) [NormedAddCommGroup X] [InnerProductSpace ℂ X] [CompleteSpace X] : ContinuousStar (X →L[ℂ] X) := inferInstance
local instance : IsSemitopologicalSemiring (TestOp D) := boring ↥D
local instance : ContinuousStar (TestOp D) := norms ↥D
def alg : StarSubalgebra ℂ (TestOp D) := (StarAlgebra.adjoin ℂ (gens D slab atom)).topologicalClosure
variable (M : ∀ w, valid w → alg D slab atom)
omit [CompleteSpace H] in
theorem testSep {I : Type} (χ : I → alg D slab atom →⋆ₐ[ℂ] ℂ)
    (inj : Function.Bijective χ) (hc : ∀ i, Continuous (χ i))
    (spots : ∀ w d, slab d w → ∃ h : valid w, (M w h).val = atom w d)
    (i j : I) (hne : i ≠ j) :
    ∃ u : {w // valid w}, χ i (M u.val u.property) ≠ χ j (M u.val u.property) := by
  have cover : ∀ a ∈ gens D slab atom, ∃ u : {w // valid w}, (M u.val u.property).val = a := by
    intro a ha
    obtain ⟨w,d,hw,eq⟩ := ha
    obtain ⟨h,p⟩ := spots w d hw
    exact ⟨⟨w,h⟩,p.trans eq.symm⟩
  exact Packet.sep_indexed (A := TestOp D) (I := I)
    (W := {w // valid w}) (gens D slab atom)
    (fun u => M u.val u.property) cover χ inj.injective hc i j hne
#print axioms testSep
end YangMills.Pacland
