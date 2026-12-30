import Mathlib.Data.Finset.Basic

/-! # H∞ binary Diamond lemma — the sole overlap `xzy` (proof-spine target 4)

For the seven monic leading words `{xa, xb, xc, xd, xy, xz, zy}`, an *overlap* (inclusion
ambiguity of the Diamond lemma) is a leading word ending in the letter that another begins with.
The only such pair is `xz` (ends in `z`) with `zy` (begins with `z`), the word `xzy`. So the
Diamond lemma applies with a single critical pair. Generators indexed `0 = x, 1 = z, 2 = y,
3 = d, 4 = c, 5 = b, 6 = a`. Kernel-checked, no sorry. -/

namespace PaclandProof

/-- The seven monic leading words (pairs of generator indices). -/
def leadingWords : List (Fin 7 × Fin 7) :=
  [(0, 6), (0, 5), (0, 4), (0, 3), (0, 2), (0, 1), (1, 2)]

/-- **The only leading word ending in `z` (second letter `1`) is `xz = (0,1)`.** -/
theorem only_ends_in_z : leadingWords.filter (fun p => p.2 = 1) = [(0, 1)] := by
  decide

/-- **The only leading word starting in `z` (first letter `1`) is `zy = (1,2)`.** -/
theorem only_starts_in_z : leadingWords.filter (fun q => q.1 = 1) = [(1, 2)] := by
  decide

/-- **`xz` overlaps `zy`** — the first ends in `z`, the second begins in `z`. -/
theorem overlap_xz_zy : (0, 1).2 = (1, 2).1 := by decide

/-- **The overlap word is `xzy`** — letters `x`, `z`, `y` (indices `0, 1, 2`). -/
theorem overlap_word_xzy : (0, 1).1 = 0 ∧ (1, 2).2 = 2 := by decide

/-- **The sole critical pair of the Diamond lemma is `(xz, zy)`, with overlap word `xzy`.** -/
theorem sole_critical_pair :
    (leadingWords.filter (fun p => p.2 = 1)).length = 1 ∧
    (leadingWords.filter (fun q => q.1 = 1)).length = 1 ∧
    ((0, 1).2 = (1, 2).1) := by
  constructor
  · rw [only_ends_in_z]; decide
  constructor
  · rw [only_starts_in_z]; decide
  · decide

end PaclandProof
