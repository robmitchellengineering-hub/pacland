# Historical record · A human-readable walkthrough of OpenAI's `WightmanAxioms`

The earlier claims below are preserved for provenance. The current [review map](REVIEW-MAP.md) and [recovery log](../research/yang-mills/RECOVERY.md) supersede them. The Wilson spectral estimate remains open.

---

This document explains, in mathematics rather than Lean field names, what each field of OpenAI's
`WightmanAxioms` structure asserts and how `YM.Nonperturbative.existence` derives them. It exists so a
mathematician can *verify* the existence half without reading all of the ~9,800-file formalization.

Source: `submissions/openai-20261028/submission/YM/Nonperturbative/HeadlineSpec.lean` (the structure) and
`Headlines.lean` (the `existence` theorem), Lean 4.32.0, mathlib rev `81a5d257`.

## The objects

- `A : Wightman S` — the Wightman data: a complex Hilbert space `A.operators.H`, a vacuum vector
  `A.operators.vacuum`, a dense domain `A.operators.domain`, field operators
  `A.operators.field x f v` (a test function `f` smeared at spacetime point `x` acting on `v`), and the
  vectors `A.operators.vector b` built from "sentences" `b`.
- `W : Surface S` — the Euclidean n-point functions: `W.W n` is a multilinear map
  `(Fin n → S.Union) → Distn (Points n)`, and `W.expect b` is the Euclidean expectation of a sentence.
- `A.action` — a unitary action of the Poincaré group on `H` (with a `V` and a spin/rotation `A.spin`).
- `A.momentum` — the energy–momentum (spectral measure).

## The thirteen fields, translated

| Field | Mathematical meaning | Standard axiom |
|---|---|---|
| `norm` | $\lVert \Omega \rVert = 1$ — the vacuum is a unit vector | W0 (normalization) |
| `dense` | the domain is dense in $H$ | W0 |
| `cyclic` | the domain is the span of the vectors built from the vacuum | W5 (cyclicity) |
| `tempered` | each field $x,f \mapsto \varphi(x,f)v$ is continuous in $f$ | W5 (temperedness) |
| `adjoints` | $\langle \varphi(x,f)v, w\rangle = \langle v, \varphi(Jx,\bar f)w\rangle$ — the field is symmetric under the Osterwalder–Schrader involution $J$ | OS (reflection) |
| `moments` | $\langle \Omega, \varphi(b)\Omega\rangle = W.\mathrm{expect}(b)$ — the Wightman n-point functions equal the Euclidean expectation | OS reconstruction core |
| `positive` | $W$ is reflection-positive (`wordsPositive`) | OS0 (positivity) |
| `localFields` | $\varphi(x,f)\varphi(y,g) = \varphi(y,g)\varphi(x,f)$ when $f,g$ are spacelike-separated | **W3 (locality)** |
| `symmetries` | the Poincaré action on the fields (covariance + unitary) | **W0 (unitary rep)** |
| `strong` | $g \mapsto A.\mathrm{action}.V(g)\,v$ is continuous (strong continuity) | W0 |
| `spectral` | the energy–momentum spectrum lies in the forward cone | **W1 (spectral)** |
| `forward` | the momentum measure vanishes outside the forward cone | W1 |
| `unique` | a translation-invariant vector is a multiple of $\Omega$ — the vacuum is unique | **W2 (unique vacuum)** |

So the full set covers W0 (unitary Poincaré representation: `norm`, `dense`, `symmetries`, `strong`), W1
(spectral condition: `spectral`, `forward`), W2 (unique vacuum: `unique`), W3 (spacelike commutator:
`localFields`), W5 (cyclicity + temperedness: `cyclic`, `tempered`), and the Osterwalder–Schrader core
(the Euclidean–Wightman identification: `moments`, `positive`, `adjoints`).

## How `existence` derives them

`Headlines.lean` defines the helper

```
private theorem wightman (H : A.Realizes W V h) : WightmanAxioms A W :=
  ⟨H.total.norm, H.total.everywhere, H.total.cyclic, H.total.temperate, H.adj, H.meets,
    A.operators.sees W H.meets A.J H.adj, H.localPairs, H.covariance, A.action.strong,
    H.spectral, H.forward, H.unique⟩
```

Each of the thirteen fields is discharged by one field of `Realizes` (the lattice data that says "this
Wilson family realizes the Wightman data"), plus three OS-reconstruction lemmas:
- `A.operators.sees W H.meets A.J H.adj` — the `moments` field: the Wightman n-point equals the Euclidean
  expectation (the Osterwalder–Schrader reconstruction theorem applied to this phase);
- `H.localPairs` — the `localFields` (spacelike commutator, W3);
- `H.covariance` — the `symmetries` (unitary Poincaré representation, W0).

The main theorem is then

```
theorem existence (G : Gauge) (hG : G.Simple) (b : ℝ) (hb : 0 < b) : WilsonExistence G hG b
```

It builds, for every simple compact gauge group `G` and positive coupling `b`, a Wilson family
(`R.family`), and for each extraction order `p` obtains a continuum table `S` whose
`Reconstruction.chosen` is exactly `WightmanAxioms` (via `wightman`). The result is the full
`WilsonExistence` — the existence half of the Millennium problem.

## What a verifier should check

1. That the `moments` field is a genuine Osterwalder–Schrader reconstruction (the `sees` lemma): the
   Euclidean n-point functions of the lattice *are* the Wightman n-point functions of the reconstructed
   Hilbert space, not an asserted identity.
2. That `localFields` (`H.localPairs`) really is the spacelike commutator for the *interacting*
   non-Abelian field, not the free field.
3. That `symmetries` (`H.covariance`) really gives the full unitary Poincaré representation, not a
   subgroup.
4. That `unique` (`H.unique`) is the uniqueness of the *translation-invariant* vacuum (not a weaker
   statement).

These four are the points the committee's checks flagged as inherited rather than independently re-derived,
and they are the substance a human must verify.
