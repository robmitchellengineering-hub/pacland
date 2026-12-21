# Historical record · The reconstruction-level identification: precise obstruction

The earlier claims below are preserved for provenance. The current [review map](REVIEW-MAP.md) and [recovery log](../research/yang-mills/RECOVERY.md) supersede them. The Wilson spectral estimate remains open.

---

This records, precisely, why the "single theorem" identifying our mass-gap transfer with OpenAI's
`WightmanAxioms` cannot be written from our side. It is the last honest gap in the merge.

## The exact target

OpenAI's `WightmanAxioms.moments` (HeadlineSpec.lean:61) is discharged by `meets` (Fields/System.lean:129):

```
meets : R.operators.realizes W
realizes W := ∀ b : Sentence S, inner ℂ F.vacuum (F.vector b) = W.expect b
expect b   := W.W b.length (fun i => (b.get i).1)
```

So the identification required is, in types:

```
⟨Ω, φ(x₁,f₁) … φ(xₙ,fₙ) Ω⟩  =  W.W n (x₁,…,xₙ)
```

where `W.W n : MultilinearMap ℂ (Fin n → S.Union) (Distn (Points n))` — a ℂ-valued **distribution on
continuum spacetime points** `Points n`, produced by OpenAI's `continuum_with_position_tests` (the
finite-lattice → continuum scaling limit).

## The exact mismatch

| Side | Object | Type |
|---|---|---|
| ours | transfer matrix | `Matrix G G ℝ` — finite, ℝ-valued, on the discretized torus |
| theirs | n-point function | `W.W n : MultilinearMap ℂ (Fin n → S.Union) (Distn (Points n))` — ℂ-valued distribution on continuum points |

Our "moments" are finite sums $\sum_{g,h} T_{gh} v_g v_h$ over a finite group; theirs are distributions on
`Points n` (continuum Minkowski/Euclidean points). The two types are not merely unequal — they live on
different base objects (a finite set vs. a continuum of points), and the map between them **is** the
finite-lattice → continuum scaling limit.

## Why the reconstruction step blocks it

The `meets` field is the *Osterwalder–Schrader reconstruction*: it asserts that the reconstructed
Hilbert-space vectors (`F.vector b`, built by applying field operators to the vacuum) have inner products
equal to the Euclidean n-point `W.W n`. This reconstruction — building the operators and the continuum
n-point from the finite lattice and passing to the limit — is exactly the content of OpenAI's
`Continuum.lean` (`continuum_with_position_tests`) and `Headlines.lean`. Our finite transfer matrix has no
`Points`, no `Distn`, no `S.Union`, no field operators; to write the identification one must first
reproduce that reconstruction, which is the existence half itself.

## Conclusion (honest)

The reconstruction-level identification is **out of reach from our side**. The tractable sub-identification
we *can* state is the measure bridge (already proved): our Wilson weight/action equals OpenAI's
`price`/`bare` up to the coupling conversion, and our transfer matrix is the single-plaquette/torus heat
kernel of that same weight. That is the finite-level shared object. The finite → continuum identification
(the `meets`/`moments` step) is OpenAI's reconstruction and is what a human must verify — exactly the four
points enumerated in `WIGHTMAN-AXIOMS-WALKTHROUGH.md`.

## Addendum: the finite-level identification also needs the Weyl integration

The finite-level object is OpenAI's Wilson `law` and its `moment` (YM/Wilson/Law.lean):

```
Config G n := Links (Per n) G.El          -- a full group element per link
law G n β   := (prior G n).withDensity (weight β)
moment β F  := ∫ U, F U ∂(law G n β)       -- finite Euclidean expectation
```

Our transfer `groupKernelTransfer` lives on the *maximal torus* (angles θᵢ, a finite abelian group), while
their `law` lives on `Links` (a full group element U per link). Bridging the two is the **Weyl integration**
(reducing the full gauge group to its maximal torus), itself a theorem in OpenAI's construction.

So the full chain a "single theorem" must cross is three deep steps, each in OpenAI's content:

```
our torus matrix  --Weyl integration-->  their law (Links)  --scaling limit-->  their Surface.W (continuum)
  (ℝ, angles)                              (group els)                            (ℂ-valued distribution)
```

Both arrows are OpenAI's gauge-theory reconstruction (the torus reduction and the `continuum_with_position_tests`
scaling limit). The maximum machine-checked identification from our side is the **measure bridge** (already
proved): our Wilson weight/action equals their `price`/`bare` up to the coupling conversion. The two arrows
above are the sole remaining un-bridged steps.
