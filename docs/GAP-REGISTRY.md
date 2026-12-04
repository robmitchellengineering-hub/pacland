# The gap registry — what "done" actually is, and what is still open

**Anti-drift record.** Read this before writing "CLOSED" anywhere. It names the gap between the
*theorem names* and the *statements they prove*, so no session over-claims again.

> **The one-liner:** the SU(2) **mass gap is proved** (sharp `A = 1/2`, `β·gap → 1/4`, gap-survival
> `Δ_phys > 0`). The **continuum existence half is NOT proved** — it rests on a *cited* Osterwalder–Schrader
> theorem plus a *named open hypothesis* (`balabanMultiscaleHypothesis`). "No sorry" is true; "no open
> hypotheses" is not.

---

## The verification (what the Lean actually says)

| the name | what it actually proves | verdict |
|---|---|---|
| `full_ym_measure_complete` | `(covariance is symmetric) ∧ (0 < K + ¾·KA)` — two easy facts | **misnomer** — the docstring claims it "composes the three pieces"; the statement doesn't |
| `small_large_field_decomposition` | `le_or_gt (|z|) ρ` — the law of trichotomy | **tautology**, not the measure-theoretic region split |
| `balabanMultiscaleHypothesis` | a `def … : Prop` — the cross-scale induction, *assumed*, not proved | **open hypothesis**, honestly labeled as such |
| `nonabelian_measure_a0_limit` | an abstract `[Group G]` transport — *if* the abstract action converges, *then* the Gibbs moment converges | **proved transport** (tier 4), not the actual X |

So the "CLOSED (9189 jobs, no sorry)" banner is technically true about `sorry`, but the chain depends on
`balabanMultiscaleHypothesis` — a named assumption, not a theorem.

---

## The four real gaps

| # | the gap | real Lean state | what closes it |
|---|---|---|---|
| **1** | the **n-joins** — Balaban's region decomposition (cross-scale induction) | `balabanMultiscaleHypothesis` (a `def Prop`); small/large-field pieces + block-spin composition proved, the induction is **open** | the Navier–Stokes pattern: numerical profile + interval-arithmetic **certificate** |
| **2** | the **symbols** — the full gauge-invariant **Schwinger functions** (a→0) | OS reconstruction is **cited**; the a→0 closure has 10 rungs; the full convergence is **open** | "both ends": prove the abstract transport (done) + construct the actual SU(2) measure + meet with a certificate |
| **3** | the **math** — the **general Peter–Weyl** (n-th character convolution) | n=1 (`su2_char_conv_n1`), n=2 (`su2_char2_conv`) proved; the general n is **open** | Gegenbauer/Chebyshev induction in Lean — a bounded, self-contained target |
| **4** | the **General-G** — SU(3)/SU(N) spectral identification + N-dependent mass | begun (`Su3Character`, `Su3Casimir`); **not complete** | active in another session — track, don't duplicate |

---

## The mapping to the plan (what to build)

1. **Gap 1** is the highest-leverage and the one the certificate method fits best — Balaban's RG is a
   numerical-profile + explicit-inequality problem, exactly the Navier–Stokes shape.
2. **Gap 3** is the cleanest bounded Lean target — the general Peter–Weyl is a finite, self-contained
   induction, the natural next rung after the other session's n=1,2.
3. **Gap 2** is downstream of 1 + 3 — you can't converge the full Schwinger functions until the region
   decomposition and the character convolution are done.
4. **Gap 4** is already owned — do not duplicate.

## The discipline this enforces

- **Never round a name up to a theorem.** `full_ym_measure_complete` ≠ the full measure; `small_large_field_decomposition` ≠ the region split; `balabanMultiscaleHypothesis` ≠ a proof.
- **"No sorry" is necessary, not sufficient.** A `def …Hypothesis` is an assumption with a name, not a proof.
- **Cite the hypothesis by name** when the chain depends on it. The prose can drift; the `def` cannot.
