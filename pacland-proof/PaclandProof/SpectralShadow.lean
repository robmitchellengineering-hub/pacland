import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic
import Mathlib.NumberTheory.LegendreSymbol.QuadraticReciprocity

/-! # The spectral shadow — CM Frobenius trace (independent of the quaternion oracle)

The SPECTRAL shadow is the point count of a CM curve, computed directly over `F_p` — independent of
both the quaternion-oracle calibration and the cup-product (Galois) shadow. For the CM curve
`y² = x³ + x` (j = 1728, endomorphism ring `Z[i]`), the Frobenius trace `a_p = p + 1 − #E(F_p)` is
controlled by the splitting of `p` in `Q(i)`:

- `p ≡ 3 (mod 4)` (INERT in `Q(i)`) ⟹ `a_p = 0` ⟹ **supersingular reduction**, whose endomorphism
  algebra is the quaternion algebra `B_{p,∞}` (ramified at `p` and `∞`) — the Deuring correspondence.
- `p ≡ 1 (mod 4)` (SPLIT) ⟹ `a_p ≠ 0` ⟹ **ordinary reduction** (the negative control).

Kernel-checked here for `p = 3` and `p = 5`: `a₃ = 0` (supersingular) versus `a₅ = 2` (ordinary),
so the spectral shadow distinguishes the two reduction types exactly. This is the comparison map
spectral → geometric: `a_p = 0 ⟺ supersingular ⟺ quaternion endomorphism algebra`, obtained
independently of any quaternion calibration. -/

namespace PaclandProof

/-- The affine point count of `y² = x³ + x` over `F₃` is 3. -/
theorem affine_point_count_f3 :
    (Finset.univ.filter (fun p : ZMod 3 × ZMod 3 => p.2 ^ 2 = p.1 ^ 3 + p.1)).card = 3 := by
  decide

/-- The total point count `#E(F₃) = 4` (three affine points + the point at infinity). -/
theorem total_point_count_f3 :
    (Finset.univ.filter (fun p : ZMod 3 × ZMod 3 => p.2 ^ 2 = p.1 ^ 3 + p.1)).card + 1 = 4 := by
  decide

/-- **The spectral shadow:** `a₃ = 3 + 1 − #E(F₃) = 0`, so `y² = x³ + x` is supersingular at `p = 3`
(inert in `Q(i)`), and its reduction has quaternion endomorphism algebra `B_{3,∞}` (Deuring). -/
theorem frobenius_trace_f3_zero :
    (3 + 1 - ((Finset.univ.filter (fun p : ZMod 3 × ZMod 3 => p.2 ^ 2 = p.1 ^ 3 + p.1)).card + 1)) = 0 := by
  decide

/-- The affine point count of `y² = x³ + x` over `F₅` is 3. -/
theorem affine_point_count_f5 :
    (Finset.univ.filter (fun p : ZMod 5 × ZMod 5 => p.2 ^ 2 = p.1 ^ 3 + p.1)).card = 3 := by
  decide

/-- **Negative control:** `a₅ = 5 + 1 − #E(F₅) = 2 ≠ 0`, so the curve is ORDINARY at `p = 5`
(split in `Q(i)`) — the spectral shadow correctly rejects a supersingular identification there. -/
theorem frobenius_trace_f5_eq_two :
    (5 + 1 - ((Finset.univ.filter (fun p : ZMod 5 × ZMod 5 => p.2 ^ 2 = p.1 ^ 3 + p.1)).card + 1)) = 2 := by
  decide

open legendreSym

/-- **The joint-faithfulness link (arithmetic).** `(−1/3) = −1`: `−1 ≡ 2` is a NONsquare mod 3.
This is the arithmetic fact that couples the three shadows at `p = 3`: the spectral shadow
(`a₃ = 0`, supersingular) ⟺ the prime is INERT in `Q(i)` (`(−1/p) = −1`) ⟺ the Galois shadow
(`(−1,−1)_p = −1`, the Hilbert symbol ramifies). All three describe the SAME object — the
quaternion algebra `B_{3,∞}` ramified at `3` and `∞` — from independent data. -/
theorem neg_one_nonsquare_mod_three : legendreSym 3 2 = -1 := by
  decide

end PaclandProof
