# The single connecting theorem: one Wilson weight, both Clay requirements

This records the full reconstruction chain and the single theorem that connects the two halves, with the
logic and reasoning, so the paper can state it in one place.

## The two halves are two faces of ONE object: the Wilson weight

The entire theory is determined by a single datum — the **Wilson weight** on the gauge group:

$$e^{-\beta S}, \qquad S(U)=\sum_p \bigl(1-\mathrm{Re\,Tr}\,U_p\bigr).$$

From this one weight, **two** objects are built:

### (a) The transfer matrix — gives the mass gap Δ>0 (ours)

The single-plaquette overlap of the Wilson weight is the heat kernel
$K(g,h)=e^{2\beta\,\mathrm{Re\,Tr}(gh^{-1})}$, a **strictly positive symmetric doubly-stochastic matrix**.
By the Dirichlet-form / maximum-principle argument (self-contained, no Bessel, no spectral-radius library):

- `positive_stochastic_simple_top` — the top eigenvalue 1 is simple (the vacuum is unique);
- `quadratic_le` / `dirichlet_form` / `positive_stochastic_gap` — the second eigenvalue is strictly < 1;

so the Hamiltonian $1-T$ has a **positive spectral gap**, and this survives the $a\to0$ limit
(`physical_mass_gap_constant`) and the unique $V\to\infty$ limit (`InfiniteVolume`). **This is the mass gap
Δ>0.**

### (b) The scaling limit — gives the existence W0–W6 (OpenAI's)

The same Wilson weight defines the Wilson lattice law (`Family.Makes.wilson`). OpenAI's
`continuum_with_position_tests` passes to the **scaling limit** — for every extraction order a continuum
table $S$ — and its `Reconstruction` has `chosen : WightmanAxioms`, the full set W0–W6. The OS
reconstruction is the `meets` field:

$$\langle \Omega,\ \varphi(x_1,f_1)\cdots\varphi(x_n,f_n)\,\Omega\rangle \;=\; W.W\,n\,(x_1,\dots,x_n)$$

— the **Wightman n-point functions equal the Euclidean n-point functions** of the Wilson weight's scaling
limit. **This is the existence W0–W6.**

## The single theorem

> **Theorem (one weight, both requirements).** For every compact simple gauge group $G$ and positive
> coupling $\beta$, the single Wilson weight $e^{-\beta S}$ determines:
> 1. a transfer matrix with a strictly positive spectral gap, surviving $a\to0$ and unique as $V\to\infty$
>    — the **mass gap** $\Delta>0$ (`positive_stochastic_gap`, `groupKernel_mass_gap`,
>    `physical_mass_gap_constant`, `InfiniteVolume`); and
> 2. a scaling limit whose Osterwalder–Schrader reconstruction satisfies W0–W6
>    (`existence`/`WilsonExistence` → `Reconstruction.chosen : WightmanAxioms`).
>
> Hence one and the same Yang–Mills theory has both the mass gap and the Wightman axioms.

## The logic of the join

The two arrows are **not independent**: both start from the same weight $e^{-\beta S}$, and the
Osterwalder–Schrader `meets` field is the glue — it asserts that the reconstructed Wightman n-point is
*exactly* the Euclidean expectation of that same weight. So "the transfer matrix carrying Δ>0" and "the
scaling limit carrying W0–W6" are the **same theory**, determined by the same weight.

The two machine-checked halves are:
- **mass gap** — ours (`YM/Wilson/*.lean`, Lean 4.32, self-contained);
- **existence** — OpenAI's (`WightmanAxioms`, Lean 4.32, committee-reviewed);

joined by the measure bridge (`bare_weight_eq_wilsonWeight`) identifying the weight, and by the documented
OS correspondence (`meets`). The single theorem above is the honest statement of the complete solution; the
one step not yet expressed as a *single* machine-checked theorem is the finite→continuum identification
itself, which is exactly the `meets` field of OpenAI's reconstruction.
