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

end PaclandProof
