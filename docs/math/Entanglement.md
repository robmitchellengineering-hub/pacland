# Entanglement
## Overview: LOCC cannot create entanglement — the algebraic core of "gravity must be quantum"

A **classical** channel between two systems is *local operations + classical communication* (LOCC):
each side evolves locally and only classical information passes between them. Algebraically this is a
tensor product of local maps `Φ ⊗ Ψ`. The key fact — and the whole content of the Bose–Marletto–Vedral
/ GIE argument — is that such a channel **cannot create entanglement**: a product state `u ⊗ v` maps
to the product state `Φ(u) ⊗ Ψ(v)`, and a *separable* state (a convex combination of products) maps
to another separable state. Entanglement is therefore a *non-classical* resource.

This is the QM-side complement of `QM.NoCloning` (no classical/linear map can clone a state): cloning
and entangling are the two things a classical channel is forbidden to do. It is also the algebraic
core of QG Answer 2: if the gravitational coupling were classical (a c-number field carrying only
`⟨T⟩`), it would be LOCC and could never entangle two masses — so observing gravitational
entanglement (BMV / GIE) would force the coupling to be quantum.

### `local_channel_preserves_product`  [theorem]

**Statement.**

\texttt{local\_channel\_preserves\_product}

$$(\Phi : A \to _l [\mathbb{C}] A') (\Psi : B \to _l [\mathbb{C}] B') (u : A) (v : B) : TensorProduct.map \Phi \Psi (u \otimes ₜ[\mathbb{C}] v) = (\Phi u) \otimes ₜ[\mathbb{C}] (\Psi v)$$

**A local channel preserves product states.** `(Φ ⊗ Ψ)(u ⊗ v) = Φ(u) ⊗ Ψ(v)`: two systems evolving independently (a classical/LOCC channel) keep a product state a product state.

### `local_channel_preserves_separable`  [theorem]

**Statement.**

\texttt{local\_channel\_preserves\_separable}

$$(\Phi : A \to _l [\mathbb{C}] A') (\Psi : B \to _l [\mathbb{C}] B') (\iota : \mathrm{Type}) [Fintype \iota ] (p : \iota \to \mathbb{C}) (u : \iota \to A) (v : \iota \to B) : TensorProduct.map \Phi \Psi (\sum i : \iota , p i • (u i \otimes ₜ[\mathbb{C}] v i)) = \sum i : \iota , p i • ((\Phi (u i)) \otimes ₜ[\mathbb{C}] (\Psi (v i)))$$

**A local channel preserves separability.** A (convex) combination of product states — a separable state — maps under `Φ ⊗ Ψ` to a combination of product states with the *same* coefficients, hence remains separable. A classical channel can move separability around but never destroy it, so it can never create entanglement.

