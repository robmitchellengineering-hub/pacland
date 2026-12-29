# H — authoritative integration ledger (START HERE)

Branch `research/h-sextant-integration-dec28` · 29 December 2026 · 72 Sextant claims.

This is the single entry point for continuing H work. Read it, the capability registry
(`H-CAPABILITY-REGISTRY.md`), and the master research document (`H-RELATIONAL-RENORMALISATION-MASTER.md`)
before doing anything. Later results correct earlier ones; do not register superseded claims.

## 1. Verified mathematical results (status key below)

| result | status | claim / file |
|---|---|---|
| joint-kernel separation: `ker(delta,rho,mu2) ⊊ ker(delta,rho)` — degree-2 Magnus ideal rank 601 / quotient 49, witness residual nonzero | replayed (Python exact) | `replay_joint_kernel_separation.py` |
| finite-bank 12Z: `B(∩ker(A,rho,UT4,S3)) = 12Z`, residual `m/gcd(m,12)` = `2^(r-2)` | replayed | `h-finite-bank-12Z`, `verify_finite_bank_12Z.py` |
| determinantal compatibility: `m \| D` (D = gcd of 2×2 minors) ⟺ equal projective labels; repairs (29,31,37)→45, (67,71,73)→30, (89,97,101)→30 | replayed | `h-prime-compatibility`, `verify_prime_compatibility.py` |
| higher-order compatibility: 4/5/6-prime joins need modulus 135 | replayed | `h-prime-higher`, `verify_prime_higher.py` |
| Pell arithmetic: T,U generate SL₂(Fp) at 5/17/19/23, order 2^(3r−4) mod 2ʳ; λ=3+2√2 root of x²−6x+1 | replayed | `h-pell-arithmetic`, `verify_pell_arithmetic.py` |
| Pell recurrence + norm-1 + corrected Hilbert dims [1,7,42,246,1435,8365,48756,284172] | **kernel-checked (Lean, 9047 jobs)** | `PaclandProof/PellArithmetic.lean` |
| prime 2/5/17/19/23 obstruction: 672→240, shape labels, 2^(r−k) ambiguity | replayed | `h-prime-triples`, `h-infinite-dihedral-ambiguity` |

**Status key:** *replayed* = exact Python certificate, independently executed · *kernel-checked* = Lean, no sorry/axiom · *conjectural* = explicitly open.

## 2. Callable Sextant operations

```sh
PYTHONPATH=src python3 -m pacland.sextant h demo prime-triple      # 672->240 obstruction
PYTHONPATH=src python3 -m pacland.sextant h demo prime-compatibility
PYTHONPATH=src python3 -m pacland.sextant h demo prime-higher
PYTHONPATH=src python3 -m pacland.sextant verify <claim>           # any of the 72 claims
```

Dispatcher ops (`h_tools.run`): `finite-bank`, `observation-capacity`, `discover-target`,
`prime-compatibility`, `prime-higher`, `prime-hierarchy`, `reconstruct-pipeline`, `observe`,
`tensor-stabilizer`, `incidence`, `cross-align`, `eisenstein`, `binary-obstruction`,
`stabilizer`, `hinfinity`, `gate`, and the earlier operator/spectral/measurement stack.

## 3. Deeper H questions — PRESERVED (Phase 6, open)

These are the research frontier, not integration work. Do not close them by assumption:

1. **Coherent S4 deck transports.** The 24 integral deck transports each individually exist (unimodular), but whether they compose to a *coherent* S4 action — and whether such corrections preserve the cubic and higher-order tensors — is **open**. Individual transport existence ≠ coherent composition ≠ tensor preservation (negative controls in PR #822).
2. **Prime-2 augmentation tail.** Whether the prime-2 augmentation filtration (35→25→9→0, graded 10,16,9) extends to stronger structures than the established integral module is **open**.
3. **Marking ambiguities.** Which additional observations distinguish the remaining marking ambiguities is **open**.
4. **Class-3 detection capacity.** UT4(F₂) determines B mod 4 (not 8); the class-3 *dihedral* D₁₆ determines B mod 8 — so nilpotency class is not the measure; the specific quotient is. Which class-≥3 quotients detect the third-order witness (beyond UT4) is **open**.
5. **Universal H (level C) — OPEN by design.** No claim here identifies H; the stabiliser is of the cubic *observation*, not H itself.

## 4. Known counterexamples / corrected errors

- Archived Hilbert recurrence errors 48762/284144 → corrected to 48756/284172.
- The earlier binary-obstruction deck-action was invalid (superseded by the corrected quotient + deck-verified certificates).
- The `rank-lower`/`complexity-deficit`/`entanglement-deficit` claims were downgraded FORCED→FREE (the cited `Paper.lem_hubs` theorem does not exist in the repo).

## 5. Ordered next actions

1. Phase 3 tail: expose the 1024-element S4 quotient, the 384-state marking decoder, and the integral deck gluing as explicit dispatcher ops (their logic exists in the research scripts).
2. Close the S4-deck-transport coherence question (construct or falsify a coherent action).
3. Determine which class-≥3 finite 2-group detects the third-order witness beyond UT4(F₂).

## Dispatcher-tail locations (next session, item 1)

The remaining ops to expose as callable dispatcher entries (scripts exist, not yet wired):
- 1024-element S4 quotient + ten-bit normal form: relational-geometry master §69–71; logic in
  `scripts/h-reconstruction/results/deck-prime-bridge/` (the multiplication tensor / commutator
  Fourier tensors).
- 384-state marking decoder: `scripts/h-reconstruction/results/deck-prime-bridge/marking_obstruction.py`
  (`operational(g, d)` computes the S4-invariant square/commutator signature over the deck fibres).
- integral deck gluing: `scripts/h-reconstruction/audit-dec23/gluing/gluing.py`,
  `scripts/h-reconstruction/audit-dec23/lift_gluing.py` (`load(i)`).
Each needs a thin module wrapper that accepts new inputs (a presentation + deck images), not a
canned demo, plus an independent replay and a negative control.

## Prime-2 filtration + Hilbert recurrence (item 4, preserved distinct)

Two separate results, deliberately kept distinct:

1. **Integral module identity `J³L = 2J²L`** (established by the research session, master doc §S104 /
   line 477): the rank-35 deck-action augmentation filtration, with "all subsequent dyadic layers".
   Status: **documented, not independently replayed here** — do not treat as kernel-checked until a
   replay exists.
2. **Hilbert recurrence `a_n = 7a_{n-1} − 7a_{n-2} + a_{n-3}`** → `[1,7,42,246,1435,8365,48756,284172]`,
   denominator `(1−t)(1−6t+t²)`, growth unit λ = 3+2√2. Status: **kernel-checked** (`PaclandProof/
   PellArithmetic.lean`, 9047 jobs) **and** independently replayed (`verify_pell_arithmetic.py`).

The distinction: the recurrence is *verified arithmetic*; its identification with the **actual group
algebra at every order is a separate open obligation** (the graded dimensions through degree 4 match;
degree ≥5 association is unproved). The integral identity `J³L = 2J²L` is a *module* result that does
**not** automatically extend to exterior squares / multiplication kernels / cubic tensors / higher
Magnus quotients (each needs a separate descent + filtration check).

Also preserved (PR #822 negative control): **529 of 576 selected integral transport composition
comparisons fail**, and the nonidentity selected representatives fail binary cubic-stabiliser
preservation — a *failure of the selected representatives*, **not** proof that no coherent corrected
action exists.

## Dispatcher-tail blocker (item 1, concrete condition)

The integral deck gluing script and its data have **drifted**:
- `scripts/h-reconstruction/audit-dec23/lift_gluing.py::load(i)` reads `gluing-{i}.json` with keys
  `M`, `B`, `sizes`, and calls `load(-1)` at import (so it is not importable as-is).
- The actual files are `gluing-witness-{0,8}.json` with keys `target`, `U` (no `M`/`B`/`sizes`).

Exposing "integral deck gluing" as a callable op requires the research session to reconcile the
script with the current data (what is the integral gluing *result* — the HNF transport, the Smith
factors, or the deck-action compatibility?) before a wrapper is meaningful. The 1024-element S4
quotient (relational-geometry §69–71) is likewise in the master doc, not a standalone script.
