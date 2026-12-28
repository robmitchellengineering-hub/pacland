import Mathlib

/-!
# The SU(N) transport — the same-theory attachment (Gate E)

The transport between PACLAND's `Matrix.specialUnitaryGroup (Fin n) ℂ` (the `Submonoid`
`unitaryGroup ⊓ ker det`) and the OpenAI `Gauge.El` carrier (`{u : ↥(unitaryGroup) // det u = 1}`), the
two Lean formulations of `SU(n) = U(n) ∩ {det = 1}`. This is the type-level half of the bridge between
the OpenAI existence witness (`constructed`) and PACLAND's gap (`casimirFund`). -/

noncomputable section

namespace QM

/-- The SU(n) transport: `{u : ↥(unitaryGroup) // det u = 1}` (the OpenAI `Gauge.El` shape) is equivalent
to `↥(specialUnitaryGroup)` (PACLAND's `SU(n) = U(n) ∩ ker det`). -/
def suN_transport (n : ℕ) [DecidableEq (Fin n)] [Fintype (Fin n)] :
    {u : ↥(Matrix.unitaryGroup (Fin n) ℂ) // Matrix.det u.val = 1} ≃ ↥(Matrix.specialUnitaryGroup (Fin n) ℂ) := by
  let e1 : {u : ↥(Matrix.unitaryGroup (Fin n) ℂ) // Matrix.det u.val = 1} ≃
           {u : Matrix (Fin n) (Fin n) ℂ // u ∈ Matrix.unitaryGroup (Fin n) ℂ ∧ Matrix.det u = 1} :=
    { toFun := fun u => ⟨u.val.val, u.val.property, u.property⟩,
      invFun := fun u => ⟨⟨u.val, u.property.1⟩, u.property.2⟩,
      left_inv := by intro u; rfl,
      right_inv := by intro u; rfl }
  let e2 : {u : Matrix (Fin n) (Fin n) ℂ // u ∈ Matrix.unitaryGroup (Fin n) ℂ ∧ Matrix.det u = 1} ≃
           ↥(Matrix.specialUnitaryGroup (Fin n) ℂ) := by
    refine Equiv.subtypeEquivRight (fun u => ?_)
    unfold Matrix.specialUnitaryGroup
    rw [Submonoid.mem_inf]
    rw [MonoidHom.mem_mker]
    rfl
  exact e1.trans e2

end QM

#print axioms QM.suN_transport
