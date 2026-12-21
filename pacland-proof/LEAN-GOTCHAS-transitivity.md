# Lean gotchas — general-n transitivity (persisted 2026-12-21)

These repeatedly blocked the symplectic-transitivity formalization. Each is a *tooling* gap, not a math wall.

## 1. Nested `if` inside `∑` won't reduce
`∑ x, if x = a then A else if b = x then B else 0` does **not** collapse to
`if a = b then A else 0` under `simp`. The fixes, in order of preference:
- `eq_comm` to rewrite `b = x` → `x = b`, so the two `if`s unify;
- `Finset.sum_ite_eq'` (simp lemma) once the summand is `if x = a then b else 0`;
- explicit `Finset.sum_eq_single k₀ (by intro b _ hbne; …) (by intro h; …)` with the
  "single nonzero term = k₀" argument (this is the one that works for permutation matrices).

## 2. `Matrix.mulVec_mulVec` direction
`M.mulVec (N.mulVec v) = (M * N).mulVec v`. To rewrite `(M * N).mulVec v` → `M.mulVec (N.mulVec v)`
use `rw [← Matrix.mulVec_mulVec]`.

## 3. `1.mulVec v = v` under `simp`
`simp` prefers `Matrix.mulVec_single` (→ `MulOpposite.op 1 • col 1 …`) over `Matrix.one_mulVec`.
Use `exact Matrix.one_mulVec v` (or `rw [Matrix.one_mulVec]`), and prove `col 1 default = Pi.single default 1`
via `by_cases hi <;> simp [Matrix.col_apply, Pi.single, hi]`.

## 4. `Matrix.IsSymm` vs the `∀ i j` form
Prove symmetry as `hB : ∀ i j, B j i = B i j` (via `simp [B]; split_ifs <;> simp_all`), then feed to
`simp [hB, …]` — the `Matrix.IsSymm` wrapper (`Bᵀ = B`) does **not** rewrite `B j i` in `simp`.

## 5. The general-field trap (why the stabilizer is the recursion)
The "symmetric `Y` with `Y·v = w`" needs `vᵀv ≠ 0` — true over ℝ, false over a general field (e.g. ℂ,
(1,i) has `vᵀv = 0`). Over a general field the `Sp(2l−2)`-stabilizer step is the genuine Witt recursion,
not a closed-form. The `x → e₁` reduction (diag + shear) is the tractable first half; `y → e₀` fixing `e₁`
is the induction.
