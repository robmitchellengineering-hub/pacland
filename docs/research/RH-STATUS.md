# Riemann Hypothesis — status in Sextant (Lean-verified, semantic gap pending)

28 December 2026 · corrected after fetching the MIT independent verification (Drew Sutherland).

## The corrected status

RH (as part of `ExtendedRiemannHypothesis`) is **not** merely "announced". MIT's Andrew Sutherland
independently checked the Alpöge–Anonymous–Claude Lean projects:

```text
41 of 41 statements pass every check;  14,577,554 lines of Lean;  kernel-accepted;
depends only on Lean's three standard axioms.
```

Source: https://math.mit.edu/~drew/alpoge-anon-claude/release/

**The single remaining caveat** is semantic, in Sutherland's own words: *"whether those statements
say what is intended."* So the proof is machine-checked and independently verified; what is not yet
settled is whether the *formal* `ExtendedRiemannHypothesis` statement captures the *informal* RH.

## Sextant tier

```text
tier   : Lean-verified (independently checked by MIT) — NOT "announced", NOT "proved-informally"
caveat : semantic gap pending (formal statement ↔ informal conjecture)
use    : build on it, flag every consequence "conditional on ERH"
```

## The two prime questions (unchanged, and the honest link to our work)

```text
distribution  — how primes are spaced/counted   → ERH/RH, ζ-zeros, Chebotarev error terms
reciprocity   — order of algebraic numbers mod p → our golden-gate laws (mod-20, 4q/8q)
```

ERH (if used) sharpens the **distribution** side — the Chebotarev densities behind our quartic
symbols — but does not *replace* the reciprocity laws we proved. The full ledger of all 41
Lean-verified statements is in [ALPOGE-LEDGER.md](ALPOGE-LEDGER.md).
