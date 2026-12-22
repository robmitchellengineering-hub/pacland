import Mathlib.Algebra.Module.LinearMap.Defs
import Mathlib.Algebra.Module.Submodule.Basic
import Mathlib.LinearAlgebra.Quotient.Basic
import Mathlib.LinearAlgebra.Basis.VectorSpace
import Mathlib.LinearAlgebra.Dimension.DivisionRing

/-! # Operational knowledge criterion — the full finite-dimensional duality

The H-reconstruction directive's item 2 (completeness direction). For observations `Mc = b`, the
surviving ambiguity is `N = ker(M)`, and a linear property `ℓ` is uniquely determined iff `ℓ|N = 0`
iff `ℓ ∈ RowSpace(M)`. Kernel-checked here is the **backward** direction — `ker f ≤ ker ℓ ⟹ ℓ`
factors through `f` (i.e. `ℓ = g ∘ f`, so `ℓ` is a linear combination of the observation rows) —
together with the forward direction, giving the full equivalence. The proof is the first isomorphism
theorem (`f.quotKerEquivRange : V/ker f ≃ range f`) plus the extension of a map on a subspace to the
whole space (`LinearMap.exists_extend`, fields are self-injective). -/

namespace PaclandProof

set_option maxHeartbeats 800000

variable {R V W : Type} [Field R] [AddCommGroup V] [Module R V] [AddCommGroup W] [Module R W]

/-- **Backward direction (completeness).** If `ℓ` vanishes on the kernel of the observation `f`
(`ker f ≤ ker ℓ`), then `ℓ` factors through `f` — there is `g` with `ℓ = g ∘ f`, i.e. `ℓ` is in the
row space of the observation. This is the finite-dimensional duality `(ker f)⊥ = range(f†)`. -/
theorem operational_knowledge_backward (f : V →ₗ[R] W) (ℓ : V →ₗ[R] R)
    (h : LinearMap.ker f ≤ LinearMap.ker ℓ) :
    ∃ g : W →ₗ[R] R, ℓ = g.comp f := by
  let ℓ' : V ⧸ (LinearMap.ker f) →ₗ[R] R := Submodule.liftQ (LinearMap.ker f) ℓ h
  let e := f.quotKerEquivRange
  let g' : (LinearMap.range f) →ₗ[R] R := ℓ'.comp e.symm.toLinearMap
  rcases LinearMap.exists_extend g' with ⟨g, hg⟩
  use g
  ext v
  have hm : f v ∈ (LinearMap.range f) := ⟨v, rfl⟩
  have hgv : g (f v) = ℓ v := by
    calc
      g (f v) = g ((LinearMap.range f).subtype ⟨f v, hm⟩) := rfl
      _ = g' ⟨f v, hm⟩ := by
          change (g.comp (LinearMap.range f).subtype) ⟨f v, hm⟩ = g' ⟨f v, hm⟩
          rw [hg]
      _ = ℓ' (e.symm ⟨f v, hm⟩) := rfl
      _ = ℓ' (Submodule.Quotient.mk v) := by
          apply congrArg ℓ'
          have he : e (Submodule.Quotient.mk v) = ⟨f v, hm⟩ := by rfl
          rw [← he]
          exact e.symm_apply_apply (Submodule.Quotient.mk v)
      _ = ℓ v := Submodule.liftQ_apply (LinearMap.ker f) ℓ v
  simpa [hgv] using hgv.symm

/-- **The operational knowledge criterion (full).** `ℓ` factors through the observation `f` iff `ℓ`
vanishes on the ambiguity `ker f` — the equivalence `ℓ ∈ RowSpace(f) ⟺ ℓ|N = 0`. -/
theorem operational_knowledge_criterion (f : V →ₗ[R] W) (ℓ : V →ₗ[R] R) :
    (∃ g : W →ₗ[R] R, ℓ = g.comp f) ↔ LinearMap.ker f ≤ LinearMap.ker ℓ := by
  constructor
  · rintro ⟨g, hg⟩ v hv
    change ℓ v = 0
    rw [hg, LinearMap.comp_apply, LinearMap.mem_ker.mp hv, map_zero]
  · exact operational_knowledge_backward f ℓ

end PaclandProof
