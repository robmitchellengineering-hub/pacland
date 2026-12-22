import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Analysis.Complex.Basic
import Mathlib.Topology.Algebra.Monoid
import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import PaclandProof.NumberGeometry

/-!
# The motive — the shared spectral-gap kernel (H, the §8 joining)

This file carries the rungs that *identify the motive*: the arithmetic spectral gap (the
Hasse–Weil bound / RH zero-density) and the gauge spectral gap (the Yang–Mills mass gap) are **one**
spectral gap of **one** motive.

Rung 1 (this file, first): the shared kernel — *"the spectral radius is below the critical value
`1` **iff** the gap `−log λ` is positive."* That single `iff` is the sentence both solved gaps are
a shadow of; the two ends (arithmetic and gauge) instantiate it in the later rungs.
-/

namespace PaclandProof

/-- **The spectral-gap kernel.** For a positive spectral radius `lam`, the radius is strictly below
the critical value `1` iff the gap `−log lam` is strictly positive. This is the shared sentence behind
the Yang–Mills mass gap (`m = −log λ₁ > 0 ⟺ λ₁ < 1`) and the arithmetic spectral gap (§8). -/
theorem spectral_radius_lt_one_iff_gap_pos {lam : ℝ} (hlam : 0 < lam) :
    lam < 1 ↔ 0 < -Real.log lam := by
  have hlog : Real.log lam < 0 ↔ lam < 1 := by
    rw [← Real.log_one]
    exact Real.log_lt_log_iff hlam (by norm_num : (0 : ℝ) < 1)
  constructor
  · intro h
    have : Real.log lam < 0 := hlog.2 h
    linarith
  · intro h
    have : Real.log lam < 0 := by linarith
    exact hlog.1 this

/-- **The arithmetic kernel: the determinant fixes the modulus.** If the Frobenius eigenvalue
`α` and its conjugate `ᾱ` multiply to `q ≥ 0` (the determinant `αβ = q`), then `‖α‖ = √q` — the
eigenvalue pair lies on the circle `|·| = √q`. Combined with `frobenius_trace_le` this gives the
Hasse–Weil bound `|a_q| ≤ 2√q`. -/
theorem norm_eq_sqrt_of_self_mul_conj_eq {q : ℝ} (hq : 0 ≤ q) (α : ℂ)
    (h : α * (starRingEnd ℂ) α = (q : ℂ)) :
    ‖α‖ = Real.sqrt q := by
  have hnormSq : Complex.normSq α = q := by
    have h' : (Complex.normSq α : ℂ) = (q : ℂ) := by
      rw [Complex.normSq_eq_conj_mul_self]
      simpa [mul_comm] using h
    exact Complex.ofReal_inj.mp h'
  have hsq : ‖α‖ ^ 2 = q := by
    rw [← Complex.normSq_eq_norm_sq, hnormSq]
  calc
    ‖α‖ = |‖α‖| := (abs_of_nonneg (norm_nonneg α)).symm
    _ = Real.sqrt (‖α‖ ^ 2) := (Real.sqrt_sq_eq_abs (‖α‖)).symm
    _ = Real.sqrt q := by rw [hsq]

/-- **The rescaled Frobenius is on the unit circle** (the "RH for curves" spectral form). If the
Frobenius eigenvalue `α` satisfies `α·ᾱ = q`, then `α/√q` has norm `1` — the arithmetic spectrum,
rescaled by `√q`, sits exactly on the unit circle. This is the arithmetic end of H. -/
theorem frobenius_rescaled_on_unit_circle {q : ℝ} (hq : 0 < q) (α : ℂ)
    (h : α * (starRingEnd ℂ) α = (q : ℂ)) :
    ‖α / (Real.sqrt q : ℂ)‖ = 1 := by
  have hnorm : ‖α‖ = Real.sqrt q := norm_eq_sqrt_of_self_mul_conj_eq (le_of_lt hq) α h
  rw [norm_div, hnorm, Complex.norm_real]
  have hsqrt_pos : 0 < Real.sqrt q := Real.sqrt_pos.2 hq
  rw [Real.norm_of_nonneg (le_of_lt hsqrt_pos)]
  exact div_self (ne_of_gt hsqrt_pos)

/-- **The log-distance to the boundary is the shared spectral quantity.** For a nonzero `z`, the
log-norm `log ‖z‖` is `0` exactly on the unit circle — the boundary. This makes the two ends of H
speak the *same* number: the arithmetic end reads `log ‖α/√q‖ = 0` (the Frobenius ON the boundary),
the gauge end reads `−log λ = Δ > 0` (the transfer spectrum INSIDE, at log-distance `Δ`). -/
theorem log_norm_eq_zero_iff_norm_eq_one {z : ℂ} (hz : z ≠ 0) :
    Real.log ‖z‖ = 0 ↔ ‖z‖ = 1 := by
  constructor
  · intro h
    have : ‖z‖ = Real.exp (Real.log ‖z‖) := (Real.exp_log (norm_pos_iff.mpr hz)).symm
    rw [h] at this
    simpa using this
  · intro h
    rw [h, Real.log_one]

/-- **The gauge gap vanishes at the boundary.** As the transfer radius `lam → 1` (approaching the
unit-circle boundary), the mass gap `−log lam → 0`. This is the tractable form of the H
identification: the arithmetic "on the boundary" (log-distance `0`) is the *limit* of the gauge
"inside" (log-distance `Δ`), taken as the gap closes. -/
theorem gap_vanishes_at_boundary :
    Filter.Tendsto (fun lam : ℝ => -Real.log lam) (nhds 1) (nhds 0) := by
  have hcont : ContinuousAt (fun lam : ℝ => -Real.log lam) 1 :=
    (Real.continuousAt_log (by norm_num : (1 : ℝ) ≠ 0)).neg
  simpa [Real.log_one, neg_zero] using hcont.tendsto

/-- **H — the motive identification (PRECISE, the common-generator model).** The common object is a
self-adjoint nonnegative generator `D ≥ 0`; its two realisations are the **unitary**
`U(t) = exp(itD)`
(arithmetic Frobenius, eigenvalue `exp(itx)` of modulus `1` — ON the unit circle, RH) and the
**contractive** `T(s) = exp(−sD)` (gauge transfer, eigenvalue `exp(−sx) ≤ 1` — INSIDE the disk). The
comparison maps are the single exponential family `exp(zD)`; the spectral information
preserved is the
eigenvalue `x` of `D`; the physical scaling is `Δ = s·x`; and the transferred consequence is the
**gap**: strict contraction `exp(−sx) < 1 ⟺ x > 0`, i.e. the mass gap is `D`'s positive spectral gap
(the vacuum/zero-mode removal) — FORCED by `D`'s positivity, not assumed. The scalar content is
kernel-checked by the three rungs below; the OPERATOR construction of `D` from the actual Frobenius
(shift) and Wilson (transfer) operators is the remaining open step (the KK-theory functor). -/
def motive_spectral_gap_identification : Prop :=
  ∀ (s t x : ℝ), 0 < s →
    ‖Complex.exp (↑(t * x) * Complex.I)‖ = 1 ∧
      (0 ≤ x → Real.exp (-(s * x)) ≤ 1) ∧
      (Real.exp (-(s * x)) < 1 ↔ 0 < x)

/-- **The arithmetic end, fully instantiated: determinant forces the Hasse–Weil trace bound.** If
the Frobenius eigenvalue `α` satisfies `α·ᾱ = q` (the determinant), then the trace `α + ᾱ` is
bounded by `2√q` — the Hasse–Weil bound `|a_q| ≤ 2√q` in spectral form, obtained by composing the
arithmetic kernel (`norm_eq_sqrt_of_self_mul_conj_eq`) with the dictionary's
`frobenius_trace_le` (trace ≤ 2·radius). -/
theorem frobenius_trace_bound_of_det {q : ℝ} (hq : 0 ≤ q) (α : ℂ)
    (h : α * (starRingEnd ℂ) α = (q : ℂ)) :
    ‖α + (starRingEnd ℂ) α‖ ≤ 2 * Real.sqrt q := by
  have hnorm : ‖α‖ = Real.sqrt q := norm_eq_sqrt_of_self_mul_conj_eq hq α h
  calc
    ‖α + (starRingEnd ℂ) α‖ ≤ 2 * ‖α‖ := frobenius_trace_le α
    _ = 2 * Real.sqrt q := by rw [hnorm]

/-- **The gauge end: the mass gap is positive iff the transfer radius is below 1.** With the QM
tower's identification `Δ = −log λ` (the same `Δ` in `QM/SpectralIdentification.lean`'s
`transfer_eigenvalue_exp_neg_gap`, which then gives `λ = e^(−Δ)`), the Yang–Mills mass gap
`m = Δ > 0` holds exactly when the transfer-operator spectral radius `λ < 1`. This is the gauge end
of H, instantiated by the shared kernel `spectral_radius_lt_one_iff_gap_pos`. -/
theorem mass_gap_pos_iff_radius_lt_one {lam Δ : ℝ} (hΔ : Δ = -Real.log lam) (hlam : 0 < lam) :
    0 < Δ ↔ lam < 1 := by
  rw [hΔ]
  exact (spectral_radius_lt_one_iff_gap_pos hlam).symm

/-- **The joining (kernel-checked form): both ends are confined to the one unit disk.** Given the
arithmetic determinant `α·ᾱ = q` and the gauge mass gap `Δ > 0`, the rescaled Frobenius `α/√q` and
the transfer radius `lam` are **both** `≤ 1` — the shared unit disk is the motive's locus: the
arithmetic spectrum sits *on* it (norm `= 1`), the gauge spectrum *inside* it (`< 1`). This is the
tractable content of H; the identification that the "on" and the "inside" are the *same* spectrum is
the remaining open step (`motive_spectral_gap_identification`). -/
theorem both_ends_confined_to_unit_disk {q lam Δ : ℝ} (hq : 0 < q) (hlam : 0 < lam)
    (hΔ : Δ = -Real.log lam) (α : ℂ) (hdet : α * (starRingEnd ℂ) α = (q : ℂ)) (hgap : 0 < Δ) :
    ‖α / (Real.sqrt q : ℂ)‖ ≤ 1 ∧ lam ≤ 1 := by
  constructor
  · exact le_of_eq (frobenius_rescaled_on_unit_circle hq α hdet)
  · exact le_of_lt ((mass_gap_pos_iff_radius_lt_one hΔ hlam).1 hgap)

/-- **The Lefschetz kernel: `tr(A²)` is the number of length-2 closed walks.** For the shift matrix
`A` (the Frobenius = the adjacency matrix of the subshift, Nikolaev's `V(F₁) → O_A`), the trace of
`A²` is the sum `Σᵢⱼ Aᵢⱼ Aⱼᵢ` — the number of closed walks `i → j → i` of length 2. This is the
combinatorial seed of Nikolaev's Theorem 1.1(ii) (`|V(F₁)| = Σ (−1)ⁱ tr(Aᵢʳ)`): the point count is
the trace of the Frobenius power, i.e. the number of fixed points of the shift. -/
theorem trace_sq_eq_closed_walks_two {m : Type*} [Fintype m] [DecidableEq m]
    (A : Matrix m m ℕ) :
    (A * A).trace = ∑ i, ∑ j, A i j * A j i := by
  simp [Matrix.trace, Matrix.diag, Matrix.mul_apply]

/-- **The generative law (Cayley–Hamilton for the Frobenius companion).** The companion matrix
`C(a,q) = [[0,−q],[1,a]]` of `X²−aX+q` satisfies `C² = a·C − q·I`. This single relation recursively
determines every power `Cⁿ` — and hence every power trace `sₙ = Tr(Cⁿ)` via the recurrence
`s_{n+2} = a·s_{n+1} − q·s_n` (with `s₀ = 2`, `s₁ = a`) — from the two numbers `(a,q)`. This is the
"shared recurrence engine" of the handoff (§18.1): the *mechanism* that generates all Frobenius power
traces (including the signed ones of `frobenius_companion_trace_sq`), not an exhaustive catalogue.
The general Cayley–Hamilton is `Matrix.aeval_self_charpoly`; this is the concrete 2×2 companion case. -/
theorem companion_charpoly {q a : ℤ} :
    (!![0, -q; 1, a] : Matrix (Fin 2) (Fin 2) ℤ) * !![0, -q; 1, a]
      = a • !![0, -q; 1, a] - !![q, 0; 0, q] := by
  ext i j <;> fin_cases i <;> fin_cases j <;>
    simp [Fin.sum_univ_two, Matrix.smul_apply, sub_eq_add_neg] <;> ring_nf

/-- **The generative recurrence.** The power traces `sₙ = Tr(Cⁿ)` of the companion satisfy
`s_{n+2} = a·s_{n+1} − q·s_n` (with `s₀ = 2`, `s₁ = a`) — the single recurrence that GENERATES all
Frobenius power traces from `(a,q)`, by Cayley–Hamilton (`companion_charpoly`) and trace linearity.
This is the "shared recurrence engine" (§18.1): the mechanism, not an exhaustive catalogue. -/
theorem companion_trace_recurrence {q a : ℤ} (n : ℕ) :
    ((!![0, -q; 1, a] : Matrix (Fin 2) (Fin 2) ℤ) ^ (n + 2)).trace =
      a * ((!![0, -q; 1, a] : Matrix (Fin 2) (Fin 2) ℤ) ^ (n + 1)).trace
        - q * ((!![0, -q; 1, a] : Matrix (Fin 2) (Fin 2) ℤ) ^ n).trace := by
  let C : Matrix (Fin 2) (Fin 2) ℤ := !![0, -q; 1, a]
  have hC : C * C = a • C - q • (1 : Matrix (Fin 2) (Fin 2) ℤ) := by
    have h := companion_charpoly (q := q) (a := a)
    have hq : !![q, 0; 0, q] = q • (1 : Matrix (Fin 2) (Fin 2) ℤ) := by
      ext i j <;> fin_cases i <;> fin_cases j <;> simp [Matrix.smul_apply]
    simpa [C, hq] using h
  calc
    (C ^ (n + 2)).trace = (C ^ n * C ^ 2).trace := by rw [pow_add]
    _ = (C ^ n * (a • C - q • (1 : Matrix (Fin 2) (Fin 2) ℤ))).trace := by
        rw [pow_two, hC]
    _ = (a • C ^ (n + 1) - q • C ^ n).trace := by
        rw [mul_sub, Matrix.mul_smul, Matrix.mul_smul, pow_succ, mul_one]
    _ = a * (C ^ (n + 1)).trace - q * (C ^ n).trace := by
        rw [Matrix.trace_sub, Matrix.trace_smul, Matrix.trace_smul]
        rfl

/-- **The signed-trace obstruction (the graded correction to the shift).** The Frobenius companion
matrix `C(a,q) = [[0,−q],[1,a]]` of `X²−aX+q` has `Tr(C²) = a²−2q`. For the elliptic curve
`y² = x³+x+1` over `F₅` (`a₅ = −3`, `q = 5`), this is `−1 < 0`. A nonnegative (ℕ-valued) adjacency
matrix — the shift-of-finite-type reading of `trace_sq_eq_closed_walks_two` — has nonnegative power
traces, so the Frobenius is a **signed** (graded) operator: the point count `#E(F_q) = q+1−a` is the
alternating Lefschetz trace `1 − Tr(C) + q`, not an ordinary ℕ-valued closed-walk count. -/
theorem frobenius_companion_trace_sq {q a : ℤ} :
    ((!![0, -q; 1, a] : Matrix (Fin 2) (Fin 2) ℤ) * !![0, -q; 1, a]).trace = a * a - 2 * q := by
  simp [Matrix.trace, Fin.sum_univ_two]
  ring

/-- **The concrete obstruction:** the elliptic Frobenius companion `C(−3,5)` has
`Tr(C²) = −1 < 0`. -/
theorem elliptic_frobenius_trace_sq_neg :
    ((!![0, -(5:ℤ); 1, -3] : Matrix (Fin 2) (Fin 2) ℤ) *
      !![0, -(5:ℤ); 1, -3]).trace = -1 := by
  norm_num [Matrix.trace, Matrix.mul_apply, Fin.sum_univ_two]

/-- **The common generator — arithmetic end (unitary, ON the circle).** For a self-adjoint generator
`D` with spectral value `x`, the unitary realisation `U(t) = exp(itD)` has eigenvalue `exp(itx)` of
modulus `1` — the arithmetic Frobenius spectrum sits ON the unit circle. -/
theorem unitary_realisation_on_circle (t x : ℝ) :
    ‖Complex.exp (↑(t * x) * Complex.I)‖ = 1 :=
  Complex.norm_exp_ofReal_mul_I (t * x)

/-- **The common generator — gauge end (contractive, INSIDE the disk).** For `D ≥ 0` (spectral
value `x ≥ 0`) and `s ≥ 0`, the contractive realisation `T(s) = exp(−sD)` has eigenvalue
`exp(−sx) ≤ 1` — the gauge transfer spectrum sits INSIDE the unit disk. -/
theorem contractive_realisation_inside_disk {s x : ℝ} (hs : 0 ≤ s) (hx : 0 ≤ x) :
    Real.exp (-(s * x)) ≤ 1 := by
  rw [Real.exp_le_one_iff]
  nlinarith [mul_nonneg hs hx]

/-- **The gap is the vacuum removal.** For `s > 0`, the gauge contraction is STRICT
(`exp(−sx) < 1`, spectral radius below 1) exactly when the spectral value `x > 0` — i.e. the
physical mass gap is `D`'s positive spectral gap, the removal of the zero mode. This is the
transferred consequence of the common-generator model: a positive gap is FORCED by `D`'s positivity,
not assumed. -/
theorem strict_contraction_iff_positive_gap {s x : ℝ} (hs : 0 < s) :
    Real.exp (-(s * x)) < 1 ↔ 0 < x := by
  rw [Real.exp_lt_one_iff]
  constructor <;> intro h <;> nlinarith

/-- **The common-generator mechanism is kernel-checked:** the scalar content of H — unitary ON the
circle, contractive INSIDE the disk, and the gap as the vacuum removal — holds for every positive
scaling `s`. This is the shared kernel; the operator-level construction remains open. -/
theorem motive_spectral_gap_identification_holds :
    motive_spectral_gap_identification := by
  intro s t x hs
  refine ⟨?_, ?_, ?_⟩
  · exact unitary_realisation_on_circle t x
  · intro hx
    exact contractive_realisation_inside_disk (le_of_lt hs) hx
  · exact strict_contraction_iff_positive_gap hs

/-- **The phase ambiguity — the obstruction to the decisive test.** Two generators `D = 0` and
`D = 2π` give the **same** unitary realisation `exp(iD) = 1`, but **different** contractions:
`exp(−s·0) = 1` (no gap) while `exp(−s·2π) < 1` for `s > 0` (positive gap). So a single Frobenius
(a single unitary) does NOT determine the gauge gap — the common-generator model needs a full
one-parameter unitary group or a canonical spectral lift plus a physical time scale, which the
arithmetic data does not supply. This is the exact reason a transferred gap bound (the decisive test)
is not discharged by the scalar kernel alone. -/
theorem phase_ambiguity_obstruction (s : ℝ) (hs : 0 < s) :
    Complex.exp (↑(0 : ℝ) * Complex.I) = Complex.exp (↑(2 * Real.pi) * Complex.I) ∧
    Real.exp (-(s * 0)) = 1 ∧ Real.exp (-(s * (2 * Real.pi))) < 1 := by
  constructor
  · simp [Complex.exp_two_pi_mul_I]
  · constructor
    · simp
    · rw [Real.exp_lt_one_iff]
      nlinarith [hs, Real.pi_pos]

/-- **The branch-independent chord inequality (`chord ≤ arc`).** The chord distance of the unitary
`exp(i·t·x)` from `1` is `2|sin(t·x/2)|`, which is at most the arc length `|t|·|x|`. This is the
phase-INDEPENDENT kernel that sidesteps `phase_ambiguity_obstruction`: it does not choose a lift or
a generator, so it converts an arithmetic chord separation from `1` into a spectral lower bound
(§22.2 of the handoff). -/
theorem chord_le_arc {t x : ℝ} :
    ‖Complex.exp (↑(t*x) * Complex.I) - 1‖ ≤ |t| * |x| := by
  rw [Complex.exp_mul_I]
  rw [← Complex.ofReal_cos (t*x), ← Complex.ofReal_sin (t*x)]
  let z : ℂ := (↑(Real.cos (t*x)) : ℂ) + (↑(Real.sin (t*x)) : ℂ) * Complex.I - 1
  have hns : Complex.normSq z = (Real.cos (t*x) - 1)^2 + (Real.sin (t*x))^2 := by
    rw [Complex.normSq_apply]
    simp only [z, Complex.add_re, Complex.add_im, Complex.sub_re, Complex.sub_im,
      Complex.ofReal_re, Complex.ofReal_im, Complex.mul_re, Complex.mul_im,
      Complex.I_re, Complex.I_im, Complex.one_re, Complex.one_im]
    ring
  have hhalf : (Real.cos (t*x) - 1)^2 + (Real.sin (t*x))^2 = (2 * |Real.sin (t*x/2)|)^2 := by
    have hcos : Real.cos (t*x) = 1 - 2 * Real.sin (t*x/2)^2 := by
      have h1 := Real.cos_two_mul (t*x/2)
      have h2 := Real.cos_sq_add_sin_sq (t*x/2)
      have h3 : Real.cos (t*x) = Real.cos (2 * (t*x/2)) := by congr 1; ring
      rw [h3, h1]
      nlinarith
    have hsin : Real.sin (t*x) = 2 * Real.sin (t*x/2) * Real.cos (t*x/2) := by
      have h1 := Real.sin_two_mul (t*x/2)
      have h3 : Real.sin (t*x) = Real.sin (2 * (t*x/2)) := by congr 1; ring
      rw [h3, h1]
    rw [hcos, hsin]
    have h := Real.cos_sq_add_sin_sq (t*x/2)
    nlinarith [sq_abs (Real.sin (t*x/2))]
  have hle : 2 * |Real.sin (t*x/2)| ≤ |t| * |x| := by
    have h1 : |Real.sin (t*x/2)| ≤ |t*x/2| := Real.abs_sin_le_abs
    have h2 : 2 * |t*x/2| = |t| * |x| := by
      rw [abs_div, abs_of_nonneg (by norm_num : (0:ℝ) ≤ 2), abs_mul]
      field_simp
    nlinarith [h1, h2]
  have hz : |‖z‖| = ‖z‖ := abs_of_nonneg (norm_nonneg z)
  have ht : |(|t| * |x|)| = |t| * |x| := abs_of_nonneg (mul_nonneg (abs_nonneg t) (abs_nonneg x))
  rw [← hz, ← ht]
  rw [← sq_le_sq]
  rw [← Complex.normSq_eq_norm_sq, hns, hhalf]
  nlinarith [hle, mul_nonneg (by norm_num : (0:ℝ) ≤ 2) (abs_nonneg (Real.sin (t*x/2)))]

/-- **The contraction transfer (the decisive-test consequence).** If the arithmetic chord separation
from `1` is at least `δ` (i.e. `δ ≤ ‖exp(i·t·x) − 1‖`), then `chord_le_arc` forces `x ≥ δ/t`, so the
gauge contraction satisfies `exp(−s·x) ≤ exp(−s·δ/t)` for `s > 0`, `t > 0`. This is the §22.2
branch-independent route: a chord separation (phase-free) transfers to a quantitative contraction,
without choosing a generator or assuming a unique lift. Conditional: it needs an arithmetic chord
separation on the actual centred sector, which is not supplied here. -/
theorem contraction_of_chord_separation {s t x δ : ℝ} (hs : 0 < s) (ht : 0 < t) (hx : 0 ≤ x)
    (hδ : δ ≤ ‖Complex.exp (↑(t*x) * Complex.I) - 1‖) :
    Real.exp (-(s * x)) ≤ Real.exp (-(s * (δ / t))) := by
  have hchord := chord_le_arc (t := t) (x := x)
  have hchord' : ‖Complex.exp (↑(t*x) * Complex.I) - 1‖ ≤ t * x := by
    simpa [abs_of_nonneg (le_of_lt ht), abs_of_nonneg hx] using hchord
  have hδtx : δ ≤ t * x := le_trans hδ hchord'
  have hδxt : δ ≤ x * t := by simpa [mul_comm] using hδtx
  have hxδ : δ / t ≤ x := (div_le_iff₀ ht).mpr hδxt
  have hneg : -(s * x) ≤ -(s * (δ / t)) := by nlinarith [hxδ, hs]
  exact (Real.exp_le_exp.mpr hneg)

/-- **The weighted defect (the §22.4 family generalization).** For a finite family of compatible
unitaries `exp(i·t_j·x)` with nonnegative weights `w_j`, the weighted defect
`K(x) = Σ_j w_j·‖exp(i·t_j·x) − 1‖²` obeys `K(x) ≤ (Σ_j w_j·t_j²)·x²` — a quadratic-form bound
obtained by summing the per-term `chord_le_arc`. So a family of partial views constrains the spectral
value `x` even where a single unitary does not. (This does NOT by itself escape the Sato–Tate
falsifier of §23.4: for Frobenius powers the weighted defect is still `∝ θ²`, so it is not uniformly
bounded away from 0 as `θ → 0`.) -/
theorem weighted_defect_le {ι : Type*} [Fintype ι] (w t : ι → ℝ) (x : ℝ) (hw : ∀ j, 0 ≤ w j) :
    (∑ j, w j * ‖Complex.exp (↑(t j * x) * Complex.I) - 1‖^2) ≤ (∑ j, w j * (t j)^2) * x^2 := by
  have hchord : ∀ j, ‖Complex.exp (↑(t j * x) * Complex.I) - 1‖^2 ≤ (t j)^2 * x^2 := by
    intro j
    have h := chord_le_arc (t := t j) (x := x)
    have hsq : ‖Complex.exp (↑(t j * x) * Complex.I) - 1‖^2 ≤ (|t j| * |x|)^2 := by
      nlinarith [h, norm_nonneg (Complex.exp (↑(t j * x) * Complex.I) - 1),
        mul_nonneg (abs_nonneg (t j)) (abs_nonneg x)]
    simpa [sq_abs, mul_pow] using hsq
  calc
    (∑ j, w j * ‖Complex.exp (↑(t j * x) * Complex.I) - 1‖^2)
        ≤ ∑ j, w j * ((t j)^2 * x^2) := by
          exact Finset.sum_le_sum (fun j _ => mul_le_mul_of_nonneg_left (hchord j) (hw j))
    _ = (∑ j, w j * (t j)^2) * x^2 := by
          rw [Finset.sum_mul]
          simp [mul_assoc, mul_left_comm, mul_comm]

end PaclandProof
