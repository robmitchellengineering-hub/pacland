# Free graded model persists to degree 6

27 December 2026 · extension of the other session's `graded_rank_exact.py` to degree 6

The rational graded Lie algebra of presentation 0, computed by sparse degree-lex echelon reduction
(57,348 ideal rows × 5,456 monomials, exact SymPy), gives homogeneous quotient dimensions and
independent-bracket counts:

```text
degree:        1   2   3    4     5      6
free-Lie dims: —   3   8   18    48    116
computed:      —   3   8   18    48    116    (bracket dimension 116 at degree 6)
```

**The free graded model (free Lie algebra on 3 generators ⊕ a central direction) persists to
degree 6.** Combined with the established non-inner cubic derivation D (`[C,Y] = W ≠ 0`), the
filtered object remains the semidirect product `F̂ ⋊ ℚC` — graded-freeness does not imply a central
splitting, and the non-inner action of C is the decisive datum.

Degree 7 (free-Lie dimension 312) is the next check if a first nonzero relation is sought; the
handoff's alternative is a normal-form proof that the residuals vanish at every order.
