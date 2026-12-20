import Mathlib.NumberTheory.LegendreSymbol.QuadraticReciprocity
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.NumberTheory.Real.Irrational
import Mathlib.NumberTheory.Zsqrtd.Basic

/-!
# The mod-5 linkage — the number↔geometry dictionary, first kernel-checked seed

Arithmetic topology: a prime is a knot, and the Legendre symbol is the mod-2 linking number.
Its first non-trivial instance is the prime 5: because `5 ≡ 1 (mod 4)`, quadratic reciprocity
collapses to the *equality* `(5/q) = (q/5)` — the residue of `q` mod 5 *is* the linking of the
"knot 5" with the "knot q". This file kernel-checks that equality on top of mathlib's
`quadratic_reciprocity_one_mod_four`.

(Next seed, not this file: `q ≡ 1 ∨ q ≡ 4 (mod 5) ⟺ 5 is a square mod q` — the splitting of the
golden field Q(√5), which needs the quadratic-residues-mod-5 characterisation.)
-/

namespace PaclandProof

open legendreSym

/-- **The mod-5 linkage.** For any odd prime `q`, `(5/q) = (q/5)`: 5 is a square mod `q` iff `q` is
a square mod 5. This is `quadratic_reciprocity_one_mod_four` at `p = 5`, with `5 % 4 = 1` discharged
by `norm_num`. -/
theorem legendreSym_five_eq (q : ℕ) [Fact q.Prime] [Fact (5 : ℕ).Prime] (hq : q ≠ 2) :
    legendreSym q 5 = legendreSym 5 q := by
  have h5 : (5 : ℕ) % 4 = 1 := by norm_num
  exact quadratic_reciprocity_one_mod_four h5 hq

/-- The squares in `ZMod 5` are exactly `0`, `1`, and `4`. -/
theorem isSquare_zmod5_iff (x : ZMod 5) : IsSquare x ↔ x = 0 ∨ x = 1 ∨ x = 4 := by
  constructor
  · rintro ⟨r, hr⟩
    rw [hr]
    fin_cases r <;> decide
  · intro h
    rcases h with h0 | h1 | h4
    · exact ⟨0, by rw [h0]; norm_num⟩
    · exact ⟨1, by rw [h1]; norm_num⟩
    · exact ⟨2, by rw [h4]; norm_num⟩

/-- A nonzero element of `ZMod 5` is a square iff it is `1` or `4`. -/
theorem isSquare_zmod5_ne_zero_iff (x : ZMod 5) (hx : x ≠ 0) : IsSquare x ↔ x = 1 ∨ x = 4 := by
  rw [isSquare_zmod5_iff x]
  constructor
  · intro h
    rcases h with h0 | h1 | h4
    · exact (hx h0).elim
    · exact Or.inl h1
    · exact Or.inr h4
  · intro h
    rcases h with h1 | h4
    · exact Or.inr (Or.inl h1)
    · exact Or.inr (Or.inr h4)

/-- **The golden-field splitting.** For an odd prime `q ≠ 5`, `(q/5) = 1` — i.e. `q` is a square mod 5,
which by the mod-5 linkage is exactly that `5` is a square mod `q`, i.e. `q` splits in `Q(√5)` — holds
iff `q ≡ 1 (mod 5)` or `q ≡ 4 (mod 5)`. -/
theorem legendreSym_five_eq_one_iff (q : ℕ) [Fact q.Prime] [Fact (5 : ℕ).Prime] (hq5 : q ≠ 5) :
    legendreSym 5 q = 1 ↔ (q : ZMod 5) = 1 ∨ (q : ZMod 5) = 4 := by
  have ha0 : (q : ZMod 5) ≠ 0 := by
    intro h
    have hdvd : 5 ∣ q := (ZMod.natCast_eq_zero_iff q 5).mp h
    exact hq5 ((Nat.dvd_prime_two_le (Fact.out : Nat.Prime q) (by norm_num : 2 ≤ 5)).mp hdvd).symm
  rw [legendreSym.eq_one_iff' (p := 5) (a := q) ha0]
  exact isSquare_zmod5_ne_zero_iff (q : ZMod 5) ha0

/-- **The Wilson loop is a knot, not a path — cyclic invariance of the trace.** The trace of a
product of matrices is invariant under cyclic permutation: `Tr((A·B)·C) = Tr((B·C)·A)`. This is the
"closed loop" content of the number↔geometry dictionary: a Wilson loop (the trace of a closed
holonomy) has no distinguished basepoint, so it is a *knot* in spacetime — the object arithmetic
topology maps to a prime. Extends the conjugation case (`QM.wilson_loop_gauge_invariant`) to the
general cyclic case. -/
theorem trace_cyclic (n : ℕ) (A B C : Matrix (Fin n) (Fin n) ℂ) :
    Matrix.trace ((A * B) * C) = Matrix.trace ((B * C) * A) := by
  calc
    Matrix.trace ((A * B) * C) = Matrix.trace (C * (A * B)) := Matrix.trace_mul_comm (A * B) C
    _ = Matrix.trace ((C * A) * B) := by rw [← Matrix.mul_assoc]
    _ = Matrix.trace (B * (C * A)) := Matrix.trace_mul_comm (C * A) B
    _ = Matrix.trace ((B * C) * A) := by rw [← Matrix.mul_assoc]

/-- **√5 is irrational** — the period of the 0-dimensional motive Q(√5) is not rational, so the
motive is a genuine degree-2 extension of Q. This is the `motive ↔ period` entry of the dictionary:
the number √5 (a "shadow") genuinely comes from geometry, not from Q. -/
theorem sqrt_five_irrational : Irrational (Real.sqrt (5 : ℝ)) := by
  exact (irrational_sqrt_natCast_iff (n := 5)).mpr (by
    rintro ⟨r, hr⟩
    have hle : r ≤ 2 := by
      by_contra h
      have h3 : 3 ≤ r := by omega
      have h9 : 9 ≤ r * r := Nat.mul_le_mul h3 h3
      nlinarith [hr, h9]
    interval_cases r <;> norm_num at hr)

/-- **The conjugation-norm identity in Z[√5].** `(a + √5)(a − √5) = a² − 5` — multiplying by the
conjugate kills the irrational part. This is the "period/norm" content of the motive Q(√5): the
norm of the quadratic integer `a + √5`. -/
theorem zsqrtd_five_conj_mul (a : ℤ) :
    ((⟨a, 1⟩ : Zsqrtd 5) * ⟨a, -1⟩) = (Zsqrtd.ofInt (a * a - 5) : Zsqrtd 5) := by
  ext
  · simp [Zsqrtd.re_mul]
    ring
  · simp [Zsqrtd.im_mul]

/-- The norm of `a + √5` in Z[√5] is `a² − 5`. -/
theorem zsqrtd_five_norm (a : ℤ) : Zsqrtd.norm (⟨a, 1⟩ : Zsqrtd 5) = a * a - 5 := by
  simp [Zsqrtd.norm]

end PaclandProof
