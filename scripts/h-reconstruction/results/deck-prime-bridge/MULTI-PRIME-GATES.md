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
