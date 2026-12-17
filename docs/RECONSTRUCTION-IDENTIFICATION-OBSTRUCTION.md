# The reconstruction-level identification: precise obstruction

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
