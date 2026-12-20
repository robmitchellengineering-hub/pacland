import Mathlib.NumberTheory.LegendreSymbol.QuadraticReciprocity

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

end PaclandProof
