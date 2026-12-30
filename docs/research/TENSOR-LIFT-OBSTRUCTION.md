# Tensor-preserving lift of the corrected S4 action — precise obstruction

29 December 2026. This pins down the ONE remaining structural obstruction (obligation 1) so the
next computation is well-posed. It is the integration session's own formulation, not a research
session handoff.

## The exact sequence

- V = F₂³⁵, S = 210-dim binary cubic stabiliser ⊂ End(V) = M₃₅(F₂). Basis: 210 vectors of length
  1225 (each a flattened 35×35 matrix), in
  `docs/research/H-INFINITY-BINARY-OBSTRUCTION-CORRECTED-QUOTIENT.json` (`basis`).
- The corrected Bockstein quotient is a surjection `Q : S → F₂¹²` with kernel K = ker Q of
  dimension 198. The quotient map is the 12×210 matrix `Q` in the same certificate.
- The deck group D = F₂⁴ acts on S (by conjugation) and on Q = F₂¹² (the corrected deck matrices).
- The replacement coherent S4 action on Q is stored as 3 adjacent-transposition 12×12 matrices in
  `docs/research/prime-observations/bockstein-fixed-section.json` (`generators`), convention
  "rows acting on column coordinates".

## What is verified (necessary condition)

For every subgroup H ≤ D, with F(H) = Q(S^H), a lift P of a quotient permutation p must satisfy

    M · F(H) = F(p(H)).

`verify_bockstein_fixed_section.py` checks this for all 24 permutations × 67 subgroups = 1608
conditions, plus 576 products and 384 deck relations — **all pass** for the replacement. So the
necessary condition is satisfied. The OLD archived section fails it (23/24 obstructed).

## What is OPEN (the lift)

Necessity is not sufficiency. The lift problem is: does there exist, for each transposition p, a
matrix P ∈ GL₃₅(F₂) such that
  (a) P normalises S:  P s P⁻¹ ∈ S for all s ∈ S  (nonlinear — conjugation),
  (b) P induces the given 12×12 matrix M on Q = S/K,
  (c) P intertwines the deck action:  P A_h = A_{p(h)} P for all 16 deck elements h.
Conditions (b) and (c) are linear in the 1225 entries of P; condition (a) is the nonlinear
conjugation-normalisation. This is a genuine group-cohomology lifting problem through the exact
sequence 0 → K → S → Q → 0 (K 198-dim), i.e. an obstruction in H²-type data for the S4 action
with coefficients in K.

## Exact data still needed to run the lift

The corrected 35×35 deck action `A_h` on V is required. The deck-action certificates currently on
disk are the OLD (uncorrected) form:
- `H-INFINITY-BINARY-OBSTRUCTION-DECK-ACTION.json` stores a 158×158 action (not 35×35) with
  `bad=3820`, `kernelErrors=100677` — the UNCORRECTED deck action, flagged in its own `scope` as
  needing transposition/descent verification.
- The corrected deck action on V=35 and on Q=12 must be re-derived from
  `H-INFINITY-BINARY-OBSTRUCTION-DECK-VERIFIED.json` (`results` masks + `ranks`) before a faithful
  linear solve.

## Next concrete computation (do not guess the data)

1. Reconstruct the corrected 35×35 deck action A_h (16 matrices) and the 12×12 deck action on Q.
2. Solve the LINEAR system (b)+(c) for each transposition p (GF(2) elimination over the 1225
   entries of P).
3. For each linear solution, test the NONLINEAR condition (a) (P s P⁻¹ ∈ S for the 210 basis s).
4. If a solution normalises S → lift exists at the binary level; then lift to an integral matrix
   (denominator) and test cubic-tensor preservation.

Honest status: the necessary fixed-subgroup condition is verified; the sufficient lift is NOT yet
established, and completing it requires the corrected 35×35 deck action, which is not cleanly
extracted yet. This is the single genuinely-open structural obstruction.
