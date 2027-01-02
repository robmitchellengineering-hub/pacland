import CubeTransport
import PublicMoment
set_option maxHeartbeats 1200000
namespace YangMills.Pacland.WilsonAnimals.PublicMoment
variable (g : GaugeGroup) (l : ℕ+)
theorem aligned_cube (G : YM.Gauge) (a b c d e f g h i j k l : G.El) :
    G.price (a*(b*(c⁻¹*d⁻¹))) ≤ 5 * (G.price (e*(f*(g⁻¹*h⁻¹))) +
      G.price (a*(j*(e⁻¹*i⁻¹))) + G.price (b*(k*(f⁻¹*j⁻¹))) +
      G.price (c*(k*(g⁻¹*l⁻¹))) + G.price (d*(l*(h⁻¹*i⁻¹)))) := by
  have rev (a b c d : G.El) :
      G.price (a⁻¹*b*(c⁻¹)⁻¹*d⁻¹) = G.price (a*(d*(c⁻¹*b⁻¹))) := by
    rw [show a⁻¹*b*(c⁻¹)⁻¹*d⁻¹ = a⁻¹*(a*(d*(c⁻¹*b⁻¹)))⁻¹*(a⁻¹)⁻¹ by group,
      G.price_conj, G.price_inv]
  have q := G.cube_price a b c⁻¹ d⁻¹ e f g⁻¹ h⁻¹ i j k l
  rw [rev,rev] at q
  simpa only [mul_assoc] using q

theorem plaquette_cube (U : Configuration g l) (x : Site l) (i j k : Axis) :
    (core g).price (plaquette U x i j) ≤ 5 * (
      (core g).price (plaquette U (x + Pi.single k 1) i j) +
      (core g).price (plaquette U x i k) +
      (core g).price (plaquette U (x + Pi.single i 1) j k) +
      (core g).price (plaquette U (x + Pi.single j 1) i k) +
      (core g).price (plaquette U x j k)) := by
  let I : Site l := Pi.single i 1
  let J : Site l := Pi.single j 1
  let K : Site l := Pi.single k 1
  have h := aligned_cube (core g) (U (x,i)) (U (x+I,j)) (U (x+J,i)) (U (x,j))
    (U (x+K,i)) (U (x+K+I,j)) (U (x+K+J,i)) (U (x+K,j))
    (U (x,k)) (U (x+I,k)) (U (x+I+J,k)) (U (x+J,k))
  simpa only [plaquette, I,J,K, add_right_comm x (Pi.single k 1 : Site l),
    add_right_comm x (Pi.single j 1 : Site l) (Pi.single i 1)] using! h
#print axioms plaquette_cube
end YangMills.Pacland.WilsonAnimals.PublicMoment
