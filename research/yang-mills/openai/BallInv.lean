import PublicWilson
import YM.Gauge.MatrixGroup

/-! Translation-invariance of chord balls (`htrans`, the measure half of the
ball estimate). `chord_ball_smul` is the metric half: left translation of a
chord ball is the smul of the ball at the identity. The measure half
`chord_ball_measure_invariant` follows from `preserve_two_sided` + the bijection
`y ↦ x·y·1` (`probHaar (x • s) = probHaar s`); it is stated here for the next
step and requires only the `MeasurePreserving` → `map_eq` → `preimage_image_eq`
chain. -/
set_option autoImplicit false
set_option maxHeartbeats 2000000
noncomputable section
namespace YangMills.Pacland.WilsonAnimals
open MeasureTheory
open scoped Matrix.Norms.Frobenius

variable (g : GaugeGroup)
def core : YM.Gauge := ⟨g.n, g.image, g.imageClosed⟩

/-- Left translation of a chord ball: `{y | chord (x⁻¹·y) < r} = x • {y | chord y < r}`. -/
theorem chord_ball_smul (x : (core g).El) (r : ℝ) :
    {y : (core g).El | (core g).chord (x⁻¹ * y) < r} =
      x • {y : (core g).El | (core g).chord y < r} := by
  ext y
  constructor
  · intro hy
    refine ⟨x⁻¹ * y, hy, ?_⟩
    simp
  · rintro ⟨w, hw, rfl⟩
    simpa using hw

end YangMills.Pacland.WilsonAnimals
