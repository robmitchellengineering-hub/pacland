import PublicWilson
import YM.Gauge.MatrixGroup

/-! Translation-invariance of chord balls (`htrans`, both halves). `chord_ball_smul`
is the metric half (left translation of a chord ball = the image of the ball at the
identity under `y ↦ x·y`); `chord_ball_measure_invariant` is the measure half
(`probHaar` of the translated ball = `probHaar` of the original), from
`preserve_two_sided` + `measure_preimage`. Together these supply the uniform ball mass
in the GLN grid covering. -/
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

/-- `htrans` (measure half): the chord balls are translation-invariant under
`probHaar`. With `chord_ball_smul` this supplies the uniform ball mass `hball` in the
GLN grid covering. -/
theorem chord_ball_measure_invariant (x : (core g).El) (r : ℝ) :
    (core g).probHaar {y : (core g).El | (core g).chord (x⁻¹ * y) < r} =
      (core g).probHaar {y : (core g).El | (core g).chord y < r} := by
  rw [chord_ball_smul g x r]
  let s : Set (core g).El := {y | (core g).chord y < r}
  have hmeas : NullMeasurableSet s (core g).probHaar := by
    exact (isOpen_lt ((core g).continuous_chord) continuous_const).measurableSet.nullMeasurableSet
  have hmp_inv : MeasurePreserving (fun y : (core g).El => x⁻¹ * y) (core g).probHaar (core g).probHaar := by
    simpa using ((core g).preserve_two_sided x⁻¹ 1)
  have h : (core g).probHaar ((fun y : (core g).El => x⁻¹ * y) ⁻¹' s) = (core g).probHaar s :=
    hmp_inv.measure_preimage hmeas
  have hpre : (fun y : (core g).El => x⁻¹ * y) ⁻¹' s = (fun y : (core g).El => x * y) '' s := by
    simpa [s] using (chord_ball_smul g x r)
  rw [hpre] at h
  simpa [s] using h

end YangMills.Pacland.WilsonAnimals
