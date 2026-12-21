import Mathlib.NumberTheory.LegendreSymbol.QuadraticReciprocity
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.NumberTheory.Real.Irrational
import Mathlib.NumberTheory.Zsqrtd.Basic
import Mathlib.RingTheory.Algebraic.Defs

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

/-- The golden ratio φ = (1+√5)/2, the fundamental unit of Q(√5). -/
noncomputable def goldenRatio : ℝ := (1 + Real.sqrt 5) / 2

/-- **The period equation.** φ² = φ + 1 — the minimal polynomial x² − x − 1, whose discriminant is 5
(the same 5 as the mod-5 linkage). The defining equation of the golden ratio, the period of the
0-dimensional motive Q(√5). -/
theorem goldenRatio_sq : goldenRatio ^ 2 = goldenRatio + 1 := by
  unfold goldenRatio
  have h5 : (Real.sqrt (5 : ℝ)) ^ 2 = 5 := Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 5)
  nlinarith [h5]

/-- The square of √d in Z[√d] is the integer d. -/
theorem zsqrtd_sqrtd_sq (d : ℤ) : (Zsqrtd.sqrtd : Zsqrtd d) ^ 2 = Zsqrtd.ofInt d := by
  ext <;> simp [Zsqrtd.re_mul, Zsqrtd.im_mul, pow_two]

/-- **Frobenius = Legendre symbol (the linking number, defining form).** In Z[√d], the q-th power of
√d is congruent to `(d/q)·√d` modulo q — the Frobenius automorphism, whose sign is the Legendre
symbol. This is the *defining* content of the arithmetic-topology dictionary: the Legendre symbol IS
the linking number (the Frobenius in Gal(Q(√d)/Q) records how the "knot q" links the "knot d"). -/
theorem zsqrtd_frobenius (d q : ℕ) [Fact q.Prime] (hq2 : q ≠ 2) :
    (q : Zsqrtd (d : ℤ)) ∣ ((Zsqrtd.sqrtd : Zsqrtd (d : ℤ)) ^ q - (legendreSym q d : Zsqrtd (d : ℤ)) * (Zsqrtd.sqrtd : Zsqrtd (d : ℤ))) := by
  have hodd : q % 2 = 1 := (Nat.Prime.eq_two_or_odd (Fact.out : Nat.Prime q)).resolve_left hq2
  have hq : q = 2 * ((q - 1) / 2) + 1 := by omega
  have hpow : (Zsqrtd.sqrtd : Zsqrtd (d : ℤ)) ^ q = Zsqrtd.ofInt ((d : ℤ) ^ ((q - 1) / 2)) * (Zsqrtd.sqrtd : Zsqrtd (d : ℤ)) := by
    rw [hq, pow_add, pow_mul, zsqrtd_sqrtd_sq, pow_one]
    simp [map_pow, Zsqrtd.ofInt_eq_intCast]
  have heuler : (q : ℤ) ∣ (d : ℤ) ^ ((q - 1) / 2) - (legendreSym q d) := by
    have hE : ((d : ℤ) ^ ((q - 1) / 2) : ZMod q) = (legendreSym q d : ZMod q) := by
      have hE0 := legendreSym.eq_pow (p := q) (a := d)
      have hq2' : q / 2 = (q - 1) / 2 := by
        rw [hq]
        omega
      rw [hq2'] at hE0
      exact hE0.symm
    have hz : (((d : ℤ) ^ ((q - 1) / 2) - (legendreSym q d)) : ZMod q) = 0 := by
      simpa using sub_eq_zero.mpr hE
    exact (ZMod.intCast_zmod_eq_zero_iff_dvd ((d : ℤ) ^ ((q - 1) / 2) - (legendreSym q d)) q).mp (by exact_mod_cast hz)
  rw [hpow]
  rcases heuler with ⟨k, hk⟩
  refine ⟨(k : Zsqrtd (d : ℤ)) * (Zsqrtd.sqrtd : Zsqrtd (d : ℤ)), ?_⟩
  rw [← sub_mul]
  rw [Zsqrtd.ofInt_eq_intCast, ← Int.cast_sub, hk, Int.cast_mul]
  ac_rfl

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

/-- **Componentwise divisibility in Z[√d].** An integer `q` divides `⟨a, b⟩` in `Z[√d]` iff it
divides both components (since `(q : Z[√d]) * ⟨x, y⟩ = ⟨q·x, q·y⟩`). -/
theorem zsqrtd_intCast_dvd_iff {d : ℤ} (q : ℕ) (a b : ℤ) :
    (q : Zsqrtd d) ∣ (⟨a, b⟩ : Zsqrtd d) ↔ (q : ℤ) ∣ a ∧ (q : ℤ) ∣ b := by
  constructor
  · rintro ⟨y, hy⟩
    have hre : a = (q : ℤ) * y.re := by
      have h := congrArg (fun z : Zsqrtd d => z.re) hy
      simpa [Zsqrtd.re_mul] using h
    have him : b = (q : ℤ) * y.im := by
      have h := congrArg (fun z : Zsqrtd d => z.im) hy
      simpa [Zsqrtd.im_mul] using h
    exact ⟨⟨y.re, hre⟩, ⟨y.im, him⟩⟩
  · rintro ⟨⟨x, hx⟩, ⟨y, hy⟩⟩
    refine ⟨⟨x, y⟩, ?_⟩
    ext
    · simp [Zsqrtd.re_mul, hx]
    · simp [Zsqrtd.im_mul, hy]

/-- **The linking direction (Legendre symbol = linking number).** If 5 is a square mod an odd
prime `q` — i.e. `(5/q) = 1` — then `q` is NOT prime in `Z[√5]`: it *splits*. This is the
arithmetic-topology content: `(5/q) = 1` means the "knot q" unlinks from the "knot 5" (splits in
Q(√5)). Concretely, for a square root `a² ≡ 5 (mod q)`, `(a + √5)(a − √5) = a² − 5 ≡ 0 (mod q)`, so
`q` divides the product but neither factor (the `√5`-component is ±1), hence `q` is not prime. -/
theorem q_not_prime_of_five_square (q : ℕ) [Fact q.Prime] :
    IsSquare (5 : ZMod q) → ¬ Prime (q : Zsqrtd 5) := by
  intro h5
  rcases h5 with ⟨r, hr⟩
  let a : ℤ := r.val
  have hdvd : (q : ℤ) ∣ a * a - 5 := by
    have ha : (a : ZMod q) = r := by
      simp [a, ZMod.natCast_zmod_val r]
    have hsq : (a * a : ZMod q) = 5 := by
      calc
        (a * a : ZMod q) = (a : ZMod q) * (a : ZMod q) := by norm_cast
        _ = r * r := by rw [ha]
        _ = 5 := hr.symm
    have hz : ((a * a - 5) : ZMod q) = 0 := by
      simpa using sub_eq_zero.mpr hsq
    exact (ZMod.intCast_zmod_eq_zero_iff_dvd (a * a - 5) q).mp (by
      exact_mod_cast hz)
  have hnot_dvd_one : ¬ (q : ℤ) ∣ 1 := by
    intro hdiv
    rcases hdiv with ⟨k, hk⟩
    have hqeq : (q : ℤ) = 1 ∨ (q : ℤ) = -1 := Int.eq_one_or_neg_one_of_mul_eq_one hk.symm
    rcases hqeq with hq1 | hqneg
    · exact (Fact.out : Nat.Prime q).ne_one (Int.ofNat.inj hq1)
    · omega
  intro hprime
  have hdiv_prod : (q : Zsqrtd 5) ∣ ((⟨a, 1⟩ : Zsqrtd 5) * ⟨a, -1⟩) := by
    rcases hdvd with ⟨k, hk⟩
    refine ⟨(k : Zsqrtd 5), ?_⟩
    rw [zsqrtd_five_conj_mul a]
    rw [hk]
    ext <;> simp
  have hnot_left : ¬ (q : Zsqrtd 5) ∣ (⟨a, 1⟩ : Zsqrtd 5) := by
    intro hdiv
    have hcomp : (q : ℤ) ∣ a ∧ (q : ℤ) ∣ 1 := (zsqrtd_intCast_dvd_iff q a 1).mp hdiv
    exact hnot_dvd_one hcomp.2
  have hnot_right : ¬ (q : Zsqrtd 5) ∣ (⟨a, -1⟩ : Zsqrtd 5) := by
    intro hdiv
    have hcomp : (q : ℤ) ∣ a ∧ (q : ℤ) ∣ (-1 : ℤ) := (zsqrtd_intCast_dvd_iff q a (-1)).mp hdiv
    exact hnot_dvd_one ((dvd_neg.mp hcomp.2))
  rcases hprime.dvd_or_dvd hdiv_prod with hleft | hright
  · exact hnot_left hleft
  · exact hnot_right hright

/-- A nonsquare in `ZMod 5` is exactly `2` or `3`. -/
theorem not_isSquare_zmod5_iff (x : ZMod 5) : ¬ IsSquare x ↔ x = 2 ∨ x = 3 := by
  constructor
  · intro h
    have hnot : ¬ (x = 0 ∨ x = 1 ∨ x = 4) := mt (isSquare_zmod5_iff x).mpr h
    rw [not_or, not_or] at hnot
    fin_cases x
    · exact False.elim (hnot.1 (by decide : (0 : ZMod 5) = 0))
    · exact False.elim (hnot.2.1 (by decide : (1 : ZMod 5) = 1))
    · exact Or.inl rfl
    · exact Or.inr rfl
    · exact False.elim (hnot.2.2 (by decide : (4 : ZMod 5) = 4))
  · intro h
    rcases h with h2 | h3
    · subst x
      intro hs
      have h : (2 : ZMod 5) = 0 ∨ (2 : ZMod 5) = 1 ∨ (2 : ZMod 5) = 4 :=
        (isSquare_zmod5_iff (2 : ZMod 5)).mp hs
      rcases h with h0 | h1 | h4
      · exact (by decide : (2 : ZMod 5) ≠ 0) h0
      · exact (by decide : (2 : ZMod 5) ≠ 1) h1
      · exact (by decide : (2 : ZMod 5) ≠ 4) h4
    · subst x
      intro hs
      have h : (3 : ZMod 5) = 0 ∨ (3 : ZMod 5) = 1 ∨ (3 : ZMod 5) = 4 :=
        (isSquare_zmod5_iff (3 : ZMod 5)).mp hs
      rcases h with h0 | h1 | h4
      · exact (by decide : (3 : ZMod 5) ≠ 0) h0
      · exact (by decide : (3 : ZMod 5) ≠ 1) h1
      · exact (by decide : (3 : ZMod 5) ≠ 4) h4

/-- **The inert primes.** For a prime `q`, `(q/5) = −1` — i.e. `q` stays inert (does not split)
in `Q(√5)` — holds iff `q ≡ 2 (mod 5)` or `q ≡ 3 (mod 5)`. Together with the `+1` case this is the full
trichotomy: `q ≡ 1,4 (mod 5)` splits, `q ≡ 2,3 (mod 5)` stays inert, and `q = 5` ramifies. -/
theorem legendreSym_five_eq_neg_one_iff (q : ℕ) [Fact q.Prime] [Fact (5 : ℕ).Prime] :
    legendreSym 5 q = -1 ↔ (q : ZMod 5) = 2 ∨ (q : ZMod 5) = 3 := by
  rw [legendreSym.eq_neg_one_iff' (p := 5) (a := q)]
  exact not_isSquare_zmod5_iff (q : ZMod 5)

/-- The conjugation-norm identity in Z[√d]: `(a + √d)(a − √d) = a² − d`. -/
theorem zsqrtd_conj_mul (d a : ℤ) :
    ((⟨a, 1⟩ : Zsqrtd d) * ⟨a, -1⟩) = (Zsqrtd.ofInt (a * a - d) : Zsqrtd d) := by
  ext
  · simp [Zsqrtd.re_mul]
    ring
  · simp [Zsqrtd.im_mul]

/-- **The Legendre symbol = the linking number (general quadratic field).** If `d` is a square mod a
prime `q` — i.e. `(d/q) = 1` — then `q` is NOT prime in `Z[√d]`: it splits in `Q(√d)`. The `d = 5` case
is the golden field. This is the general arithmetic-topology statement: the Legendre symbol is the
mod-2 linking number, and `(d/q) = 1` means the knot-q unlinks from the knot-d. -/
theorem q_not_prime_of_d_square (d q : ℕ) [Fact q.Prime] :
    IsSquare (d : ZMod q) → ¬ Prime (q : Zsqrtd (d : ℤ)) := by
  intro hd
  rcases hd with ⟨r, hr⟩
  let a : ℤ := r.val
  have hdvd : (q : ℤ) ∣ a * a - (d : ℤ) := by
    have ha : (a : ZMod q) = r := by
      simp [a, ZMod.natCast_zmod_val r]
    have hsq : (a * a : ZMod q) = (d : ZMod q) := by
      calc
        (a * a : ZMod q) = (a : ZMod q) * (a : ZMod q) := by norm_cast
        _ = r * r := by rw [ha]
        _ = (d : ZMod q) := hr.symm
    have hz : ((a * a - (d : ℤ)) : ZMod q) = 0 := by
      simpa using sub_eq_zero.mpr hsq
    exact (ZMod.intCast_zmod_eq_zero_iff_dvd (a * a - (d : ℤ)) q).mp (by exact_mod_cast hz)
  have hnot_dvd_one : ¬ (q : ℤ) ∣ 1 := by
    intro hdiv
    rcases hdiv with ⟨k, hk⟩
    have hqeq : (q : ℤ) = 1 ∨ (q : ℤ) = -1 := Int.eq_one_or_neg_one_of_mul_eq_one hk.symm
    rcases hqeq with hq1 | hqneg
    · exact (Fact.out : Nat.Prime q).ne_one (Int.ofNat.inj hq1)
    · omega
  intro hprime
  have hdiv_prod : (q : Zsqrtd (d : ℤ)) ∣ ((⟨a, 1⟩ : Zsqrtd (d : ℤ)) * ⟨a, -1⟩) := by
    rcases hdvd with ⟨k, hk⟩
    refine ⟨(k : Zsqrtd (d : ℤ)), ?_⟩
    rw [zsqrtd_conj_mul]
    rw [hk]
    ext <;> simp
  have hnot_left : ¬ (q : Zsqrtd (d : ℤ)) ∣ (⟨a, 1⟩ : Zsqrtd (d : ℤ)) := by
    intro hdiv
    have hcomp : (q : ℤ) ∣ a ∧ (q : ℤ) ∣ 1 := (zsqrtd_intCast_dvd_iff q a 1).mp hdiv
    exact hnot_dvd_one hcomp.2
  have hnot_right : ¬ (q : Zsqrtd (d : ℤ)) ∣ (⟨a, -1⟩ : Zsqrtd (d : ℤ)) := by
    intro hdiv
    have hcomp : (q : ℤ) ∣ a ∧ (q : ℤ) ∣ (-1 : ℤ) := (zsqrtd_intCast_dvd_iff q a (-1)).mp hdiv
    exact hnot_dvd_one ((dvd_neg.mp hcomp.2))
  rcases hprime.dvd_or_dvd hdiv_prod with hleft | hright
  · exact hnot_left hleft
  · exact hnot_right hright

/-- **A concrete Hasse–Weil instance (the "RH for elliptic curves").** The curve `y² = x³ + x + 1`
over `F₅` has 8 affine points (9 counting the point at infinity). This is the first kernel-checked
instance of the "Riemann hypothesis for a curve over a finite field" — the proven stepping-stone to
the F₁ program (RH = the Weil conjecture for Spec Z over F₁). -/
theorem hasse_weil_f5_points :
    Fintype.card {p : ZMod 5 × ZMod 5 | p.2 ^ 2 = p.1 ^ 3 + p.1 + 1} = 8 := by
  decide

/-- The Hasse–Weil bound for the curve above: `|#E(F₅) − (5+1)| = |9 − 6| = 3 ≤ 2√5`. -/
theorem hasse_weil_f5_bound : |(9 : ℝ) - 6| ≤ 2 * Real.sqrt 5 := by
  norm_num
  nlinarith [Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 5), Real.sqrt_nonneg (5 : ℝ)]

/-- The curve `y² = x³ + x + 1` over `F₇` has 4 affine points (5 with the point at infinity). -/
theorem hasse_weil_f7_points :
    Fintype.card {p : ZMod 7 × ZMod 7 | p.2 ^ 2 = p.1 ^ 3 + p.1 + 1} = 4 := by
  decide

/-- The Hasse–Weil bound over F₇: `|5 − 8| = 3 ≤ 2√7`. -/
theorem hasse_weil_f7_bound : |(5 : ℝ) - 8| ≤ 2 * Real.sqrt 7 := by
  norm_num
  nlinarith [Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 7), Real.sqrt_nonneg (7 : ℝ)]

/-- The curve `y² = x³ + x + 1` over `F₁₁` has 13 affine points (14 with the point at infinity). -/
theorem hasse_weil_f11_points :
    Fintype.card {p : ZMod 11 × ZMod 11 | p.2 ^ 2 = p.1 ^ 3 + p.1 + 1} = 13 := by
  decide

/-- The Hasse–Weil bound over F₁₁: `|14 − 12| = 2 ≤ 2√11`. -/
theorem hasse_weil_f11_bound : |(14 : ℝ) - 12| ≤ 2 * Real.sqrt 11 := by
  norm_num

/-- **The trace formula (concrete, F₅).** The affine point count of `y² = x³+x+1` over F₅ equals
`q + Σχ(x³+x+1)`, where `χ` is the Legendre symbol (the linking number): 8 = 5 + 3. This is the
elementary trace formula behind the Hasse–Weil bound — the point count *is* a Legendre-symbol sum. -/
theorem trace_formula_f5 :
    (Fintype.card {p : ZMod 5 × ZMod 5 | p.2 ^ 2 = p.1 ^ 3 + p.1 + 1} : ℤ)
      = 5 + (∑ x : ZMod 5, if (x ^ 3 + x + 1 : ZMod 5) = 0 then (0 : ℤ) else if (x ^ 3 + x + 1 : ZMod 5) = 1 ∨ (x ^ 3 + x + 1 : ZMod 5) = 4 then 1 else -1) := by
  decide

/-- The trace formula over F₇: 4 = 7 + (−3). -/
theorem trace_formula_f7 :
    (Fintype.card {p : ZMod 7 × ZMod 7 | p.2 ^ 2 = p.1 ^ 3 + p.1 + 1} : ℤ)
      = 7 + (∑ x : ZMod 7, if (x ^ 3 + x + 1 : ZMod 7) = 0 then (0 : ℤ) else if (x ^ 3 + x + 1 : ZMod 7) = 1 ∨ (x ^ 3 + x + 1 : ZMod 7) = 2 ∨ (x ^ 3 + x + 1 : ZMod 7) = 4 then 1 else -1) := by
  decide

/-- The trace formula over F₁₁: 13 = 11 + 2. -/
theorem trace_formula_f11 :
    (Fintype.card {p : ZMod 11 × ZMod 11 | p.2 ^ 2 = p.1 ^ 3 + p.1 + 1} : ℤ)
      = 11 + (∑ x : ZMod 11, if (x ^ 3 + x + 1 : ZMod 11) = 0 then (0 : ℤ) else if (x ^ 3 + x + 1 : ZMod 11) = 1 ∨ (x ^ 3 + x + 1 : ZMod 11) = 3 ∨ (x ^ 3 + x + 1 : ZMod 11) = 4 ∨ (x ^ 3 + x + 1 : ZMod 11) = 5 ∨ (x ^ 3 + x + 1 : ZMod 11) = 9 then 1 else -1) := by
  decide
/-- The number of square roots of `0` in `ZMod q` (q prime) is exactly 1. -/
theorem card_sq_zero (q : ℕ) [Fact q.Prime] :
    Fintype.card {y : ZMod q | y ^ 2 = 0} = 1 := by
  have h : ∀ y : ZMod q, y ∈ ({0} : Finset (ZMod q)) ↔ y ∈ ({z : ZMod q | z ^ 2 = 0} : Set (ZMod q)) := by
    intro y
    simp [sq_eq_zero_iff]
  exact (Fintype.card_of_finset' ({0} : Finset (ZMod q)) h).trans (Finset.card_singleton (0 : ZMod q))

/-- A nonsquare in `ZMod q` (q prime) has no square root. -/
theorem card_sq_nonsquare (q : ℕ) [Fact q.Prime] {a : ZMod q} (ha : ¬ IsSquare a) :
    Fintype.card {y : ZMod q | y ^ 2 = a} = 0 := by
  have h : ∀ y : ZMod q, y ∈ (∅ : Finset (ZMod q)) ↔ y ∈ ({z : ZMod q | z ^ 2 = a} : Set (ZMod q)) := by
    intro y
    constructor
    · intro hy
      exact False.elim (by simpa using hy)
    · intro hy
      exact (ha ⟨y, by simpa [pow_two] using hy.symm⟩).elim
  exact (Fintype.card_of_finset' (∅ : Finset (ZMod q)) h).trans Finset.card_empty

/-- **A nonzero square in `ZMod q` (odd prime q) has exactly two square roots** — the crux of the
general trace formula (`#{y | y² = a} = 1 + (a/q)`). -/
theorem card_sq_square (q : ℕ) [Fact q.Prime] (hq2 : q ≠ 2) {a : ZMod q} (ha : IsSquare a) (ha0 : a ≠ 0) :
    Fintype.card {y : ZMod q | y ^ 2 = a} = 2 := by
  rcases ha with ⟨b, hb⟩
  have hb0 : b ≠ 0 := by
    intro hb0
    apply ha0
    rw [hb, hb0]
    simp
  have hbne : b ≠ -b := by
    intro h
    have h2b : (2 : ZMod q) * b = 0 := by
      have h' : b + b = 0 := by
        nth_rewrite 1 [h]
        simp
      simpa [two_mul] using h'
    have h2nz : (2 : ZMod q) ≠ 0 := by
      intro h2
      have hdvd : q ∣ 2 := (ZMod.natCast_eq_zero_iff 2 q).mp h2
      have hq1 : q = 1 ∨ q = 2 := (Nat.dvd_prime (Nat.prime_two)).mp hdvd
      rcases hq1 with hq1 | hq2'
      · exact (Fact.out : Nat.Prime q).ne_one hq1
      · exact hq2 hq2'
    exact hb0 (by
      have hz : (2 : ZMod q) = 0 ∨ b = 0 := mul_eq_zero.mp h2b
      exact hz.resolve_left h2nz)
  have hmem : ∀ y : ZMod q, y ∈ ({b, -b} : Finset (ZMod q)) ↔ y ∈ ({z : ZMod q | z ^ 2 = a} : Set (ZMod q)) := by
    intro y
    rw [Finset.mem_insert, Finset.mem_singleton, Set.mem_setOf_eq, hb]
    simpa [pow_two] using (sq_eq_sq_iff_eq_or_eq_neg (a := y) (b := b)).symm
  exact (Fintype.card_of_finset' ({b, -b} : Finset (ZMod q)) hmem).trans (by
    rw [Finset.card_insert_of_notMem (s := ({-b} : Finset (ZMod q))) (a := b)]
    · simp
    · intro hmem'
      exact hbne (Finset.mem_singleton.mp hmem'))

/-- **The general trace-formula kernel.** For an odd prime q, the number of square roots of `a` mod q
is `1 + (a/q)` — 0 for a nonsquare, 1 for `a = 0`, 2 for a nonzero square. This is the elementary
trace formula `#E_affine = q + Σχ(f(x))` behind the Hasse–Weil bound: the point count *is* a
Legendre-symbol (linking-number) sum. -/
theorem card_sq_eq_one_add_legendre (q : ℕ) [Fact q.Prime] (hq2 : q ≠ 2) (a : ℤ) :
    (Fintype.card {y : ZMod q | y ^ 2 = (a : ZMod q)} : ℤ) = 1 + legendreSym q a := by
  by_cases ha0 : (a : ZMod q) = 0
  · rw [ha0]
    rw [card_sq_zero q]
    rw [(legendreSym.eq_zero_iff (p := q) (a := a)).mpr ha0]
    norm_num
  · by_cases hsq : IsSquare (a : ZMod q)
    · rw [card_sq_square q hq2 hsq ha0]
      rw [(legendreSym.eq_one_iff (p := q) (a := a) ha0).mpr hsq]
      norm_num
    · rw [card_sq_nonsquare q hsq]
      rw [(legendreSym.eq_neg_one_iff (p := q) (a := a)).mpr hsq]
      norm_num

/-- **The golden ratio φ is algebraic over ℚ** — a root of `x² − x − 1`. This is the 0-dimensional
case of the period/shadow story: a period of a 0-dimensional motive is algebraic (the seed of ATG's
"period bounds"). -/
theorem goldenRatio_isAlgebraic : IsAlgebraic ℚ (goldenRatio : ℝ) := by
  refine ⟨Polynomial.X ^ 2 - Polynomial.X - 1, ?_, ?_⟩
  · intro hp
    have h := congrArg (fun p : Polynomial ℚ => p.coeff 2) hp
    norm_num [Polynomial.coeff_sub, Polynomial.coeff_X_pow, Polynomial.coeff_X, Polynomial.coeff_C, Polynomial.coeff_one] at h
  · have haeval : Polynomial.aeval (goldenRatio : ℝ) (Polynomial.X ^ 2 - Polynomial.X - 1 : Polynomial ℚ) = 0 := by
      simp [goldenRatio_sq]
    exact haeval

/-- **Strassen's algorithm — the 2×2 matrix product needs only 7 multiplications.** The four entries
`ae+bg, af+bh, ce+dg, cf+dh` are each computed from 7 products of linear combinations of the
entries. This is the tensor-rank-≤-7 content of the complexity column of arithmetic tensor geometry
(the matrix-multiplication tensor has rank ≤ 7). -/
theorem strassen_2x2 (R : Type*) [CommRing R] (a b c d e f g h : R) :
    (a * e + b * g = (a + d) * (e + h) + d * (g - e) - (a + b) * h + (b - d) * (g + h)) ∧
    (a * f + b * h = a * (f - h) + (a + b) * h) ∧
    (c * e + d * g = (c + d) * e + d * (g - e)) ∧
    (c * f + d * h = (a + d) * (e + h) - (c + d) * e + a * (f - h) + (c - a) * (e + f)) := by
  constructor
  · ring
  · constructor
    · ring
    · constructor
      · ring
      · ring

end PaclandProof
