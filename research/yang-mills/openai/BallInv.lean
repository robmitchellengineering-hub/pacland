import PublicWilson
import YM.Gauge.MatrixGroup

/-! Translation-invariance of chord balls (`htrans`, the metric half). `chord_ball_smul`
is the metric half: left translation of a chord ball is the image of the ball at the
identity under `y ↦ x·y`. The measure half `probHaar ((y ↦ x·y) '' s) = probHaar s`
follows from `preserve_two_sided` (the bijection is measure-preserving); it is the next
step and needs only the `MeasurePreserving → map_eq → preimage_image_eq` chain. -/
set_option autoImplicit false
set_option maxHeartbeats 2000000
noncomputable section
namespace YangMills.Pacland.WilsonAnimals
open MeasureTheory
open scoped Matrix.Norms.Frobenius

variable (g : GaugeGroup)
def core : YM.Gauge := ⟨g.n, g.image, g.imageClosed⟩

/-- Left translation of a chord ball: `{y | chord (x⁻¹·y) < r} = (y ↦ x·y) '' {y | chord y < r}`. -/
theorem chord_ball_smul (x : (core g).El) (r : ℝ) :
    {y : (core g).El | (core g).chord (x⁻¹ * y) < r} =
      (fun y : (core g).El => x * y) '' {y : (core g).El | (core g).chord y < r} := by
  ext y
  constructor
  · intro hy
    refine ⟨x⁻¹ * y, hy, ?_⟩
    simp
  · rintro ⟨w, hw, rfl⟩
    simpa using hw

end YangMills.Pacland.WilsonAnimals
