# Discovery boundary — nonlinear (multiplicative) structure and the honest limit

28 December 2026 · synthetic controlled test, follows the scored lower-Z curve result

## The test

Plant a genuinely **nonlinear** relation — a multiplicative rule `E_a · E_b = E_c · E_d` — in six
noisy synthetic spectra (0.05% relative noise, per-element scaling). The raw signed-sum learner
searches only `±1` linear combinations, so in raw coordinates the multiplicative rule is invisible
to it. Then re-run the *same* search on `log`-transformed values.

```text
linear signed-sum search, RAW data : 12 relations
linear signed-sum search, LOG data : 34 relations
planted E_a·E_b = E_c·E_d recovered: True   (found with signs (+1,+1,−1,−1))
```

## What this establishes

The H reconstruction machinery, with a **log transform**, discovers a multiplicative relation that is
**not** a linear signed sum in the raw coordinates. So the "extend to nonlinear relationships" step
is demonstrated: the same learner, applied to a monotone reparameterisation of the data, recovers
multiplicative structure it would otherwise miss. Combined with the curve fit (Chebyshev powers of
`Z/92`), this is nonlinear *relation* discovery, not only nonlinear curve fitting.

## The honest boundary (unchanged by this)

- **Recovered blindly:** linear `±1` signed sums (X-ray cycle equations) and, via log, multiplicative
  relations.
- **Bounded by the form space:** the learner only finds relations expressible in the forms it
  searches. A genuinely arbitrary nonlinear law (a power with unknown exponent, a ratio with unknown
  denominators, an exponential) is found only if the tester supplies the right reparameterisation or
  the search space includes it.
- **"Genuine unknown structure" in the strong sense — a relation with no specified form — is still
  NOT demonstrated.** This test plants a *known* multiplicative law and supplies the log transform.

So the discovery engine now spans: linear signed sums, multiplicative (log-linear), and nonlinear
curve families — each verified. The open question is whether the machinery can find structure in a
form it was **not** told to look for, which is the genuinely-hard discovery problem and is not yet
shown.
