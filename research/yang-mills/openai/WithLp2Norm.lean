import Mathlib
import Mathlib.Analysis.InnerProductSpace.ProdL2

/-! The ℓ² product norm `‖(a,b)‖² = ‖a‖² + ‖b‖²` on `WithLp 2 (E × F)`, the key
fact for the block-map continuity in the Halmos (two-projector) assembly. The
default `Prod` carries the max norm (no inner product), so the adjoint/C*-identity
step requires this `WithLp 2` ℓ² wrapper. -/
open scoped ComplexOrder
namespace YangMills.Pacland.WilsonAnimals

theorem WithLp2_norm_sq {E F : Type*} [NormedAddCommGroup E] [NormedAddCommGroup F]
    [InnerProductSpace ℂ E] [InnerProductSpace ℂ F]
    (a : E) (b : F) :
    ‖(WithLp.toLp 2 (a, b) : WithLp 2 (E × F))‖ ^ 2 = ‖a‖ ^ 2 + ‖b‖ ^ 2 := by
  rw [← inner_self_eq_norm_sq (𝕜 := ℂ) (x := (WithLp.toLp 2 (a, b) : WithLp 2 (E × F)))]
  rw [WithLp.prod_inner_apply]
  rw [map_add RCLike.re]
  rw [inner_self_eq_norm_sq (𝕜 := ℂ) (x := a), inner_self_eq_norm_sq (𝕜 := ℂ) (x := b)]

end YangMills.Pacland.WilsonAnimals
