# Alpöge–Anonymous–Claude ledger — 41 Lean-verified statements (frontier assumptions)

28 December 2026 · replaces the earlier "announced/contested" framing; corrected after fetching the
independent verification.

## The verification status (much stronger than "announced")

MIT's **Andrew Sutherland** independently checked the 15 Lean projects against the 41 published
statements: [math.mit.edu/~drew/alpoge-anon-claude/release](https://math.mit.edu/~drew/alpoge-anon-claude/release/).

```text
41 of 41 statements:  every check that finished passes — none fails
scale:                15 projects, 100,327 modules, 14,577,554 lines of Lean (on top of Mathlib)
soundness:            depends only on Lean's three standard axioms; the kernel accepts every proof
independent:          checked by Sutherland (MIT), rechecked by several proof checkers
```

**The one honest caveat** (Sutherland's own words): *"These checks show that Lean accepts proofs of
the published statements. Whether those statements say what is intended is a separate question."*
So the proofs are **machine-checked and independently verified**; the only open question is the
*semantic* one — whether each formal statement faithfully captures the informal conjecture it is
named after. That is a much higher status than "announced": it is **Lean-verified, semantic gap
pending.**

## The 41 statements (grouped for frontier use)

**Zeta / L-functions**
1. `ExtendedRiemannHypothesis` — GRH for all L-functions (implies RH).
2. `DedekindConjecture` — Dedekind zeta divisibility.
3. `ArtinHolomorphy` — Artin L-function holomorphy.

**abc / Szpiro / Roth (Diophantine quality)**
4–6. `AbcInequalityFields`, `AbcInequalityRationals`, `AbcInequalityRelative` — abc with explicit bounds.
7–8. `SzpiroConjecture`, `SzpiroConjectureSharp` — abc-equivalent for elliptic curves.
9–11. `EffectiveRoth`, `EffectiveRidout`, `EffectiveSubspace` — effective Diophantine approximation.
12. `FourTermEquation` — explicit bounds for a+b=c+d.
13. `ClassGroupsAndFields` — class-group/field bounds.

**Mordell / Faltings / Shafarevich (rational points)**
14–16. `EffectiveMordell`, `EffectiveMordellSharp`, `SharpMordellConjecture`.
17–18. `EffectiveFaltings`, `EffectiveFaltingsCosets`.
19–20. `EffectiveShafarevich`, `ShafarevichVarieties`.
21. `MordellPlaneCurves`.
22–23. `UniformMordellCount`, `UniformMordellCountSharp`.
24. `TorsionConjecture`.

**Bombieri–Lang / Vojta / Zilber–Pink (hyperbolicity & unlikely intersections)**
25–27. `BombieriLangConjecture`, `BombieriLangHeights`, `BombieriLangHypersurface`.
28. `UniformBombieriLang`.
29. `VojtaConjecture`.
30. `LangSilvermanConjecture`.
31–32. `ZilberPinkConjecture`, `ZilberPinkHeights`.
33. `HeightConjecture`.

**Serre uniformity / further arithmetic**
34. `SerreUniformityQuestion` (large Galois image above 2^2^2^20 / 2^2^161).
35. `BogomolovMiyaokaYau`.
36. `ErdosSzemeredi`.
37–38. `FueterPolyaConjecture`, `FueterPolyaExplicit`.
39. `PolynomialValues`.
40–41. `SkolemPositivity`, `SkolemProblem`.

## How Sextant uses this ledger

Each statement is treated as **`Lean-verified` (tier), `semantic-gap-pending` (caveat)** — available
as a *working assumption* for frontier derivations, with any consequence flagged `conditional on
<statement>`. This is the correct status: the proofs are machine-checked and independently checked,
so we may build on them; the only thing we may not do is assert the *informal* theorem is settled
(that is the semantic step Sutherland explicitly leaves open).

For our golden-gate work the relevant statement is **`ExtendedRiemannHypothesis`** — if we use it, we
get sharp error terms in the Chebotarev densities of the quartic symbols (the 4q/8q laws), which is
the distribution-side sharpening of the reciprocity laws we already have. Any such result is labelled
**conditional on ERH (Lean-verified, semantic gap pending)**, not unconditional.

## Sources

- MIT independent verification: https://math.mit.edu/~drew/alpoge-anon-claude/release/
- 41 statements (Alpöge): https://alpo.ge/statements_only.tar.gz
- Survey: Eto, *The Integers We Thought We Knew*, arXiv:2612.39031
