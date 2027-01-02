import YM.Gauge.MatrixGroup
import Mathlib.Tactic.Group
import Mathlib.Tactic.Linarith

namespace YM.Gauge
variable (G : YM.Gauge)

-- Each side is read in bottom, up, reverse top, down order.
theorem step_chord (a b t u m : G.El) :
    G.chord (a*b*m) ≤ G.chord (a*t⁻¹) + G.chord (t*u*m) + G.chord (b*u⁻¹) := by
  have h := G.chord_triangle (a*t⁻¹) (t*b*m)
  have k := G.chord_triangle (t*(b*u⁻¹)*t⁻¹) (t*u*m)
  rw [show a*t⁻¹*(t*b*m) = a*b*m by group] at h
  rw [show t*(b*u⁻¹)*t⁻¹*(t*u*m) = t*b*m by group, G.chord_conj] at k
  linarith

theorem cube_price (a b c d e f g h i j k l : G.El) :
    G.price (a*(b*(c*d))) ≤ 5 * (G.price (e*(f*(g*h))) +
      G.price (a*j*e⁻¹*i⁻¹) + G.price (b*k*f⁻¹*j⁻¹) +
      G.price (c*l*g⁻¹*k⁻¹) + G.price (d*i*h⁻¹*l⁻¹)) := by
  let x := i*e*j⁻¹
  let y := j*f*k⁻¹
  let z := k*g*l⁻¹
  let w := l*h*i⁻¹
  have r := G.step_chord a (b*(c*d)) x (y*(z*w)) 1
  rw [mul_one,mul_one] at r
  have s := G.step_chord b (c*d) y (z*w) (y*(z*w))⁻¹
  rw [mul_inv_cancel, G.chord_one] at s
  have t := G.step_chord c d z w (z*w)⁻¹
  rw [mul_inv_cancel, G.chord_one] at t
  have u : G.chord (a*(b*(c*d))) ≤ G.chord (x*(y*(z*w))) +
      G.chord (a*x⁻¹) + G.chord (b*y⁻¹) + G.chord (c*z⁻¹) + G.chord (d*w⁻¹) := by
    linarith
  rw [show x*(y*(z*w)) = i*(e*(f*(g*h)))*i⁻¹ by unfold x y z w; group,
    G.chord_conj, show a*x⁻¹ = a*j*e⁻¹*i⁻¹ by unfold x; group,
    show b*y⁻¹ = b*k*f⁻¹*j⁻¹ by unfold y; group,
    show c*z⁻¹ = c*l*g⁻¹*k⁻¹ by unfold z; group,
    show d*w⁻¹ = d*i*h⁻¹*l⁻¹ by unfold w; group] at u
  have cs (p q r s t : ℝ) : (p+q+r+s+t)^2 ≤ 5*(p^2+q^2+r^2+s^2+t^2) := by
    linarith [sq_nonneg (p-q),sq_nonneg (p-r),sq_nonneg (p-s),sq_nonneg (p-t),
      sq_nonneg (q-r),sq_nonneg (q-s),sq_nonneg (q-t),sq_nonneg (r-s),
      sq_nonneg (r-t),sq_nonneg (s-t)]
  have v := (pow_le_pow_left₀ (G.chord_nonneg _) u 2).trans (cs _ _ _ _ _)
  simp only [G.chord_price] at v
  linarith
#print axioms step_chord
#print axioms cube_price
end YM.Gauge
