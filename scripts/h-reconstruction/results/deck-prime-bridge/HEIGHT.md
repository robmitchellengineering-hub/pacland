# The intrinsic height / norm constraint

26 December 2026 • [Replay](README.md) • [Conic construction](CONIC.md)

**Question (Step 6).** Why do the six prime-5 generators `1 ± 2i, 1 ± 2j, 1 ± 2k` have norm 5, when
projective agreement at finitely many primes admits unbounded alternatives (`11−4i` norm 137,
`177−88i` norm 39073, `5127−2564i` norm 32860225 — all matching at 13, 13/17, 13/17/29)?

**Answer found.** Run `python3 height_constraint.py` (stdlib only). The rotation lattice
`Λ = 2Z³ + Z(1,1,1)` under `q = x²+y²+z²` has two cosets:

```text
even coset 2Z³          minimal shell  norm 4   =  { ±2e₁, ±2e₂, ±2e₃ }        (six vectors)
odd  coset 2Z³+(1,1,1)  minimal shell  norm 3   =  { ±1±1±1 }                   (eight vertices)
```

Embedding a lattice vector `v` as a pure quaternion and adding `1` gives:

```text
"1 + v" for v in the norm-4 even shell  =  1 ± 2i, 1 ± 2j, 1 ± 2k        norm 5   (the six generators)
"1 + v" for v in the norm-3 odd  shell  =  1 ± i ± j ± k                  norm 4 = 2²  (non-prime)
```

The six prime-5 generators are therefore **exactly** `1 + (minimal even-coset vector)`. The even
coset is intrinsic: it is the **even Clifford algebra** `Cl⁺(Λ,−q) = B = (−1,−1)` over ℚ
(README §3, `bridge.py`), i.e. the rotation algebra `SU(2)`; the odd coset carries the sign/radical
direction. Norm 5 is then the **minimal prime norm ≡ 1 mod 4**, the smallest prime that splits in
`B = (−1,−1)` (Legendre symbol `(−1/p)=1` ⟺ `p ≡ 1 mod 4`), consistent with the prime-shell origin
of the construction (§23.8).

**What is still imposed, not derived.** Within the even coset, "minimal norm" is a selection rule:
`11−4i = 1 + (10,−4,0)` uses the even-coset vector `(10,−4,0)` of norm 116, and
`5(a²+b²) = (b−2a)² + (a+2b)²` shows `a=1, b=2+2mk` gives infinitely many matching lifts at any
fixed finite set of primes (CONIC.md). So the intrinsic bound splits into

1. **sign/even-coset exclusion** — derived (the even Clifford algebra is the rotation algebra);
2. **minimal-norm selection** — still imposed; the alternatives are genuine even-coset rotations.

Closing (2) requires an independent measurement of the marked rational rotation, an order-theoretic
bound from the integral Clifford order, or a spectral/norm measurement — not finite projective data.

## Replay

```sh
python3 height_constraint.py
```
