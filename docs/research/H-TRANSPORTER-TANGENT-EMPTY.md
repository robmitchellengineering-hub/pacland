# H transporter tangent — empty at the identity (per generator, certified)

Differentiate on the transporter condition. The integral coherent transporter lifts each S4
generator to an integral unimodular matrix that **intertwines the deck** (lies in the rank-81
deck-intertwiner lattice `L[g]`) **and preserves the strict integral cube**.

## Result

For **each** of the three S4 generators `(1,0,2,3)`, `(0,2,1,3)`, `(0,1,3,2)`:

- the strict-cube derivative `D_t` restricted to the 81-dimensional intertwiner lattice `L[g]`
  has **rank 81 (full)** → **nullity 0**.

So no nonzero intertwiner `X ∈ L[g]` preserves the cube to first order, for any generator.

## What this establishes (scoped, necessary condition)

- There is **no infinitesimal cube-preserving intertwiner**: at the identity linearization, the
  cube derivative is injective on every intertwiner lattice.
- This is a **necessary** check, not a certificate of global non-existence: a transporter, if it
  exists, is a **finite (cubic) solution** `t(P,P,P)=t` on `L[g]` — an isolated discrete point,
  not reachable by a first-order deformation of the identity.
- It is a differential obstruction obtained by differentiation (Smith/rank), not by climbing lift
  fibres against a precision bound.

## Where this leaves the climb

The transporter is not an infinitesimal object. Its existence is a **global discrete question**:
solve the cubic system `t(P,P,P)=t` on each 81-dim intertwiner lattice over ℤ (integral unimodular),
or certify no solution. The differential method has done all it can here (identity tangent is
empty on every generator); what remains is a finite search / global argument.

Scoped and honest: identity-linearization over Q, not a Lean proof of global non-existence.
