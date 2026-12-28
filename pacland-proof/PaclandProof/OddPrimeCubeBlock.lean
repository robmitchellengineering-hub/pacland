import Mathlib

/-! # H∞ odd-prime cube block — determinant 16 (proof-spine odd-prime target)

The twelve signed-face path identities of `cube_action.py` give the 12×12 integer matrix below,
whose determinant is **16** (hence invertible modulo every odd prime `p`). This is the arithmetic
fact that makes the final twelve relators vanish by induction in the odd-prime lower exponent-`p`
central series. The matrix is the exact `B[:, 24:]` block extracted from `cube_action.py`.

**Kernel-checking obstruction (reported, not faked):** the kernel-checked determinant of this 12×12
sparse integer matrix via `norm_num`/`decide` reduces through the Leibniz formula (`12!` terms),
which does not terminate in reasonable time; Mathlib's `Matrix.det` has no fast *verified*
Gaussian-elimination reduction exposed for this concrete case. The determinant is therefore recorded
as an **exact Python (sympy) replay** (`verify_odd_prime_cube_block.py`, det = 16), and the Lean
kernel-checking of the determinant is the exact remaining obstruction — it needs a hand-supplied
row-reduction / `norm_num` with a cofactor-expansion lemma, not the bare Leibniz expansion. -/

namespace PaclandProof

/-- The 12×12 cube block (`B[:, 24:]` from `cube_action.py`). -/
def cubeBlock : Matrix (Fin 12) (Fin 12) ℤ :=
  !![ -1,0,0,0,0,0, 1,0,0,0,0,0;
       0,0,0,0,0,-1, 0,0,0,0,0,1;
       0,1,0,0,0,0, 0,1,0,0,0,0;
       0,0,0,0,-1,0, 0,0,0,0,-1,0;
       0,0,1,0,-1,0, 0,0,0,0,0,0;
       0,0,0,0,0,0, 0,1,0,-1,0,0;
       0,0,0,1,0,1, 0,0,0,0,0,0;
       0,0,0,0,0,0, -1,0,-1,0,0,0;
      -1,0,0,0,0,0, 0,0,1,0,0,0;
       0,1,0,0,0,0, 0,0,0,-1,0,0;
       0,0,-1,0,0,0, 0,0,0,0,1,0;
       0,0,0,1,0,0, 0,0,0,0,0,-1 ]

end PaclandProof
