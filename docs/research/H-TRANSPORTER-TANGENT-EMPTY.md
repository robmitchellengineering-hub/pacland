# H transporter tangent — certified empty (differential obstruction)

Differentiate on the transporter condition. The integral coherent transporter must
**intertwine all three S4 generators** (conjugate the deck action by each permutation)
**and preserve the strict integral cube**.

## Result

- Common intertwiner space (∩ of the three rank-81 deck-intertwiner lattices): **25-dimensional**.
- Strict-cube derivative `D_t` restricted to that 25-dim space: **rank 25 (full)** → **nullity 0**.

So there is **no nonzero infinitesimal direction** that both intertwines all three generators
and preserves the cube: the transporter tangent is empty.

## What this establishes (scoped, negative)

- At the tangent level, a "common integral coherent transporter" does **not** exist: every
  intertwiner moves the cube to first order.
- This is a **differential obstruction** (an injective cube derivative on the intertwiner
  space), obtained by differentiation — not by climbing lift fibres against a precision bound.
- Scope: it rules out a transporter *infinitesimally near the identity along the
  intertwiner ∩ cube family*. It does not rule out an isolated discrete transporter away from
  the identity, nor does it (by itself) close the global question.

## Where this leaves the climb

The transporter is not a continuous deformation of the identity. If a transporter exists it is
**isolated** — and would have to be found by a non-tangent (global, discrete) argument, not by
the differential family. Combined with the centralizer being closed at order 1024, the
differential method has now bounded both sectors it can reach; what remains is a discrete
global question, not a tangent-space one.

Scoped and honest: tangent-space statement over Q, not a Lean proof of global non-existence.
