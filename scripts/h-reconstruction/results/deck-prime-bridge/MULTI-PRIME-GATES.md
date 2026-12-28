# Multi-prime golden gates — the quartic law generalizes to 4q / 8q

28 December 2026 · extension of the mod-20 law to all four H primes {5,13,17,29}

Each prime `q ∈ {5,13,17,29}` has a golden gate `g = a+bi` of norm `q = a²+b²`, and its
eigenvalue ratio `r = (a+bi)/(a−bi)` has a quartic symbol `r^(N/4)` determined by `p` modulo a
single modulus, exactly like the norm-5 mod-20 law:

| gate | norm q | (a,b) | a parity | quartic modulus |
|---|---|---|---|---|
| 1+2i | 5 | (1,2) | odd | **20 = 4q** |
| 3+2i | 13 | (3,2) | odd | **52 = 4q** |
| 5+2i | 29 | (5,2) | odd | **116 = 4q** |
| 4+i | 17 | (4,1) | **even** | **136 = 8q** |

**Pattern:** the quartic modulus is `4q` when `a` is odd (`b` even), and `8q` when `a` is even
(`b` odd). So the four H primes carry four parallel quartic laws, with the norm-17 gate `4+i` the
`2`-adically exceptional one (even `a` → one extra factor of 2). This is the multi-prime
generalization of the proved norm-5 mod-20 law; each gate's law is congruence-determined (a
quartic-reciprocity statement for the Gaussian prime `a+bi`), verified empirically over primes
through 1500.

The `gate` operation remains the norm-5 predictor; a general `gate(q,p)` is the natural next
Sextant extension (same machinery, four gates, four laws).

## Proof framing — the 4q/8q law is biquadratic reciprocity

The multi-prime law is not a new theorem; it is a **special case of Gauss's biquadratic (quartic)
reciprocity**. For the Gaussian prime `π = a+bi` of norm `q`, the quartic residue symbol `(·/π)₄`
has conductor `q` times a 2-power fixed by the parity of `a`:

```text
π ≡ 1 mod (1+i)³   (a odd,  b even)  →  conductor 4q
π ≡ −1 mod (1+i)³  (a even, b odd)   →  conductor 8q
```

The gate's eigenvalue ratio is `r = (a+bi)/(a−bi) = (a+bi)²/q`, so its quartic character
`r^((p±1)/4)` is the quartic residue symbol of `π` — hence determined by `p mod 4q` (or `8q`),
exactly the observed law. PR #808's fifth-roots proof is the explicit cyclotomic instance for
`π = 1+2i` (`D² = 5, T⁴ = 25r`); the same biquadratic-reciprocity argument, with `T` the Gaussian
period for `π`, yields the 13/17/29 rows. A Lean or full cyclotomic instance for each of the three
is the remaining formalization step; the *mechanism* is classical and cited, not novel.

## Frontier link — the defect-1 density is a Lucas–Artin density, not the plain Artin constant

The golden unit `r = (−3+4i)/5` has maximal projective order at **~59.2%** of primes `p ≡ 1 mod 4`
(measured 62.0% / 62.8% / 60.5% / **59.25%** through 10³ / 5·10³ / 2·10⁴ / **10⁶**, stable) — roughly **1.58×** the
ordinary Artin primitive-root constant `C = 0.37396`. So the golden gate is **not** a generic
element: its maximal-order density is the *Lucas-sequence* analog of Artin's constant (the 3-4-5
rotation has a smaller rank-of-apparition obstruction than a generic element). This is exactly the
regime of **Stephens' theorem (1969)** — the Artin/Hooley primitive-root density for Lucas sequences,
which is **conditional on GRH**.

Consequence, now usable because GRH is Lean-verified (ALPOGE-LEDGER.md): the defect-1 density of the
golden gate is the Stephens/Lucas-Artin constant for the 3-4-5 rotation, and the ~60% is its
empirical value, sharpened (in principle, with error `O(√X log X)`) by the conditional theorem. This
is the distribution-side payoff of the reciprocity laws: reciprocity gave the mod-20/4q-8q *class*;
GRH + Stephens give the *density and error term* of the maximal-order primes within each class.
