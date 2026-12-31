# H dyadic climb — 2¹⁶ → 2¹⁷ obstruction (continued via sextant H machinery)

Run on the packaged `h_deck31` (the module-ized Dec-31 pipeline), using the connected
sextant H machinery rather than the original one-shot scripts.

## Test

`jump(H-JOINT-EXACT-DECK-MOD65536-DEC31.json, fixed_modulus=65536, target=131072=2^17)`
— the exact-deck ring solver (`h_exact_dyadic_jump_dec31.jump`), single bit beyond the
highest documented witness.

## Result

```
status=obstructed  pivots={'1': 225}  free=18
```

The specific mod-2¹⁶ witness (the 256 → 2¹⁶ multi-bit lift) has **no lift to 2¹⁷**:
the augmented linear congruence is inconsistent.

## What this establishes (negative, scoped)

- The documented "stable diagonal structure" (225 ones / 5 twos / 4 fours / 9 free) belongs
  to the **multi-bit jumps from distinct lower base sections** (8→64 … 256→2¹⁶), *not* to a
  single continuous 2-adic chain.
- A **particular** witness does **not** chain bit-by-bit: the 2¹⁶ witness fails at the next
  bit. To advance past 2¹⁶ one must (a) search the mod-256 fibre for a *different* base
  section whose lift continues, and/or (b) impose the **odd-prime controls** to select the
  base section — finite dyadic precision alone does not determine it.
- The 9 free columns in the successful multi-bit jumps (count `(t/m)^9·2^13`) are a growing
  family, so the 2-adic conditions by themselves are **underdetermined** — no unique
  transporter is forced without the odd-prime ("integral" = all-prime) constraints.

## Classification (the four-wall map)

This is the **underdetermined** wall, used: the deliverable is the *deficit* — the missing
constraint is the simultaneous odd-prime / integral condition, not more 2-power precision.

No integral transporter, no local-to-global claim, no Lean proof. Next: joint dyadic +
odd-prime control on the same marked candidates (the "common integral coherent lift").
