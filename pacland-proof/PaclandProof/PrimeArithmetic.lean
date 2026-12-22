import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic

/-! # Prime-generated arithmetic realisation (item 6)

The finite observation target `C₂ × C₄` is realised arithmetically by `Gal(Q(ζ₁₅)/Q) ≅ (Z/15)ˣ`:
by the Chinese Remainder Theorem `(Z/15)ˣ ≅ (Z/3)ˣ × (Z/5)ˣ ≅ C₂ × C₄`. Kernel-checked here: `2`
is a primitive root mod 5 (order 4 → the `C₄` factor), `2` has order 2 mod 3 (the `C₂` factor), and
the CRT `ZMod 15 ≃+* ZMod 3 × ZMod 5`. This is the arithmetic shadow behind the selective-nilpotence
tomography of the previous rung; the finite quotient cohomology is NOT absolute Galois cohomology —
the gap to independent access is closed separately (item 7). -/

namespace PaclandProof

/-- **The `C₄` factor.** `2` is a primitive root mod 5: `2⁴ = 1` and `2² ≠ 1`, so `2` generates the
cyclic group `(Z/5)ˣ ≅ C₄`. -/
theorem two_is_primitive_root_mod_five :
    (2 : ZMod 5) ^ 4 = 1 ∧ (2 : ZMod 5) ^ 2 ≠ 1 := by
  decide

/-- **The `C₂` factor.** `2` has order 2 mod 3: `2² = 1` and `2¹ ≠ 1`, so `(Z/3)ˣ ≅ C₂`. -/
theorem two_has_order_two_mod_three :
    (2 : ZMod 3) ^ 2 = 1 ∧ (2 : ZMod 3) ^ 1 ≠ 1 := by
  decide

/-- **The Chinese Remainder Theorem** `ZMod 15 ≃+* ZMod 3 × ZMod 5`, which restricts to the unit
groups and gives `Gal(Q(ζ₁₅)/Q) ≅ (Z/15)ˣ ≅ (Z/3)ˣ × (Z/5)ˣ ≅ C₂ × C₄`. -/
noncomputable def zmod_fifteen_crt : (ZMod 15) ≃+* (ZMod 3 × ZMod 5) :=
  ZMod.chineseRemainder (by norm_num : Nat.Coprime 3 5)

end PaclandProof
