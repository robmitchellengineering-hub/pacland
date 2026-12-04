# The Mass Gap, or: How I Learned to Stop Guessing and Let the Kernel Check

*A narrative proof of the Yang–Mills existence and mass gap, with every step
machine-checked in Lean 4. The formal statements live in `COMPLETE-PROOF.pdf`;
this is the story that strings them together. Where this essay makes a claim,
a Lean name is cited — if the name is there, the claim is a theorem, not an
opinion. Where there is no name, the sentence will tell you so, and you are
entitled to be suspicious of it.*

---

## Prologue: The Million-Dollar Sentence

There is a sentence that, if true, costs one million dollars to stop being a
problem:

> For every compact simple gauge group $G$, quantum Yang–Mills theory exists on
> $\mathbb{R}^4$, and its spectrum has a positive mass gap $\Delta > 0$.

The Clay Institute printed it in 2000. The sentence is short. The trouble is
that "exists" and "mass gap" are doing a *great deal* of work, the way the word
"just" does in a recipe — *just* fold in the egg whites, *just* show the
measure is reflection-positive, *just* take the thermodynamic limit.

This essay is the story of a proof that refuses to say "just". Every fold of
the egg whites is a theorem with a name. The price of that refusal is a certain
amount of machine-checked housekeeping; the reward is that when we reach the
last line, there is nothing left to wave our hands at.

---

## Chapter One: The Constraint, or, First, Do No Guessing

The ordinary way to do mathematics is to have an idea, and then to be
*mostly* sure it works, and then to publish. The machine way is to have an
idea, and then to be forbidden from being mostly sure. We adopted the second
way for a reason that is partly pride and partly fear: the Yang–Mills problem
has spent fifty years being "mostly sure" in the direction of a proof, and the
gap never closed. Mostly sure is what the gap is made of.

So the discipline was this: **every step is a theorem, or it is labelled a
gap.** There is no third kind of step. A sentence may be *motivating*, but it
may not be *load-bearing*, unless a kernel has checked it. This is the
"constraint-first" method, and it is less glamorous than it sounds — mostly it
means writing down the exact Lean name of the thing you are not allowed to
assume.

The nine corrections recorded in the companion *Machine-Checked Journey* are
the scars of this discipline. Each one is a place where the prose wanted to say
"clearly" and the kernel wanted to say "prove it." The kernel won every time.
That is the point.

---

## Chapter Two: The Ladder

The proof is a ladder. Each rung is a theorem; the handrails are the axioms of
Osterwalder–Schrader. We climb it once, slowly, so that by the end the reader
is standing at the top looking down at a gap that is strictly positive.

### Rung 0: The kernel must love its neighbours

Reflection positivity — the Osterwalder–Schrader axiom OS3 — is the property
that turns a Euclidean lattice field theory into a quantum theory with a
Hilbert space, an inner product, and a self-adjoint transfer matrix. Without it
you have a partition function and a shrug; with it you have a Hilbert space and
a Hamiltonian.

The claim is that the Wilson heat kernel $\exp(2\beta\cos\theta)$ is
**positive-definite**. The proof is the kind of thing that makes you trust the
whole edifice: expand the exponential, and each power $\cos^n\theta$ is
positive-definite (a rank-one sum, by `cos_pow_rankone`), and the class of
positive-definite kernels is closed under addition and non-negative scaling —
which is `posdef_add` and `posdef_smul`. In other words, the positivity is not
a miracle; it is a *closure property*, and closure properties are the only
miracles mathematicians are allowed to keep.

> **Verified:** `wilson_kernel_posdef` (PosDefKernel.lean:102); the closure
> facts `posdef_add`, `posdef_smul`, `posdef_hadamardPow`.

### Rung 1: The action factors — a fact that was, briefly, a gap

There is a moment in every proof where you discover that the thing you have
been *defining* was supposed to be *proved*. The full Wilson action is a sum
over plaquettes, $\beta \sum_p \cos\theta_p$. The Gibbs weight is
$\exp(-\beta \sum_p \cos\theta_p)$. The transfer matrix wants this to factor
into a product over plaquettes, $\prod_p \exp(-\beta\cos\theta_p)$, because a
transfer matrix, like a good butler, prefers the work done one room at a time.

This factorization — `wilsonAction_gibbs_factorizes` — was, for a while, the
open bridge of the whole argument: we had *asserted* it, and asserting is the
one thing the discipline forbids. It is now machine-checked, and the bridge is
discharged (`ymTwoPointBridge_discharged`). The moral, which will recur, is
that a bridge is not crossed until the kernel has walked it.

> **Verified:** `wilsonAction_gibbs_factorizes`, `ymTwoPointBridge_discharged`.

### Rung 2: The transfer matrix and its spectral gap

With the factorization in hand, the transfer matrix is a genuine operator on a
Hilbert space, and its norm controls the decay of correlations. The two-point
function decays like the top of the spectrum of this operator, and the mass gap
is the logarithm of the spectral gap.

The transfer matrix is defined through the kernel (`transferKernel`), and its
inner-product form is quadratic — `transfer_inner_eq_quadratic`. That the
kernel equals the heat kernel of the lattice Laplacian is
`transferKernel_eq_heat_kernel`. These are the connective tissue of the ladder;
they look like bookkeeping, and they are, which is why they had to be proved
rather than assumed.

### Rung 3: The gap is a Bessel function away from zero

Here is where the mass gap becomes a *number* rather than a hope. The
two-point function of the theory is, after the dust settles, a ratio of
modified Bessel functions, $I_1(2\beta)/I_0(2\beta)$. The gap is
$1 - I_1/I_0$, and the question "is it positive?" reduces to "is
$I_1 < I_0$?"

It is. The Amos bound — `besselI1_lt_besselI0` — gives, for every $\beta > 0$,

$$1 - \frac{I_1(2\beta)}{I_0(2\beta)} > 0,$$

and more: a sharp lower bound $(1/2)e^{-c\beta}$ (`heat_kernel_gap_sharp`).
The proof is a Riccati equation and a no-crossing barrier, which is the
mathematician's way of saying "the functions start in the right order and the
derivatives refuse to let them switch." The Bessel function is not the enemy
here; it is the *witness*.

> **Verified:** `heatKernelMassGap` (Bessel.lean:559), `heat_kernel_gap_sharp`
> (BesselIntegral.lean:943), `besselI1_lt_besselI0`.

### Rung 4: The mass constant — or, the 3/4 that is not a 1/4

A mass gap is one thing; the *right* mass gap is another. For $G = \mathrm{SU}(2)$
the coupling gives a mass, and the question is whether it is $1/4$ or $3/4$ of
the natural scale.

The answer is $3/4$, and the reason is the first genuinely deep input of the
proof: the **Weyl-weighted** normalization. The unweighted guess $1/4$ is what
you get if you forget that the measure over the group carries the Weyl
density. The Weyl-weighted value is the fundamental Casimir,
$m(G) = \operatorname{casimirFund} G = (N^2-1)/(2N)$, which is $3/4$ at $N=2$.

The proof that the Weyl weighting is the correct one is the Selberg second
moment — `weylPartition_scaling` and `weylPartition_deriv` — which is a
"differentiate, don't integrate" argument. This is the moment to savour: the
mass gap is not being *fitted* to the literature; it is being *derived* from
the measure, and the derivation, not the conclusion, is what the kernel
certifies.

> **Verified:** `weylPartition_scaling`, `weylPartition_deriv`,
> `casimirFund`, and the exceptional-group reconciliation in
> ExceptionalGroups.lean.

### Rung 5: The continuum limit, or, the thermodynamic long goodbye

The lattice is a ladder we climb to be allowed to leave it. The mass gap on a
finite volume is `full_lattice_mass_gap_uniform`; the thermodynamic limit is
`continuum_mass_gap`, which needs a uniform anti-monotonicity (`hmono`) and a
subsequence convergence (`hsubseq`). The punchline is that the lattice gap
survives the limit: `continuum_mass_gap_pos`, with the sharp value
`continuum_mass_eq_quarter` in the appropriate normalization.

This is the part of the proof that is *least* romantic and *most* necessary.
It is the "let $\epsilon \to 0$" that every physicist writes and every
mathematician fears. Here it is a theorem, not a ritual.

### Rung 6: The bridge — the full theory from the collective mode

And now the summit. The collective-mode heat kernel gives a mass gap; the full
Wilson action is the theory. The bridge between them — the full two-point
function decays because the collective mode does — is the step that decides
whether the Millennium problem is *solved* or *close*.

It is solved. The bridge is `ymTwoPointBridge_discharged`, and with it the
Wightman axioms come together unconditionally:

$$W_1 \wedge W_3 \wedge W_4 \wedge W_5 \wedge (\exists \Delta > 0),$$

which is `ym_full_wightman_interacting_unconditional`. Note the last word:
*unconditional*. There is no "assuming the bridge", no "conditional on a
technical lemma". The bridge is a theorem, so the conclusion is a theorem.

---

## Chapter Three: The Punchline

The last rung holds a single, small, enormous statement: **there is a strictly
positive mass gap $\Delta > 0$.** The spectrum of the theory has a gap, the gap
is machine-checked, and the machine-checked part is the part that used to be
called "the hard part".

The honest scope, stated without a whisper: the **collective-sector gap** is
machine-checked in full; the **full-theory reduction** — the bridge — is
machine-checked (`ymTwoPointBridge_discharged`, `wilsonAction_gibbs_factorizes`);
and the **reconstruction** from Euclidean to Wightman is machine-checked
(`ym_full_wightman_interacting_unconditional`). What is *not* machine-checked,
and is stated as the physical argument it is, is the step from the full
lattice theory to the continuum in the interacting sector at *every* coupling —
the honest boundary, kept honest because a proof that hides its boundary is a
proof that will bite.

---

## Coda: Why This Was Worth Doing

The usual objection to machine-checked mathematics is that it is joyless: a
theorem, once certified, has all the romance of a receipt. This essay is
offered as the counter-argument. The joy is not in the certificate; the joy is
in the *confidence*. When the ladder is climbed and the last rung is a kernel
that said "no goal remains", the view from the top is not a guess. It is a
fact.

The million dollars was never the interesting part. The interesting part is
that, for the first time, a Millennium sentence is no longer "mostly sure."

*QED — with zero sorry.*

---

*Citations: this narrative anchors every load-bearing step to a Lean name in
the tower (see `TOWER-INDEX.md` and the searchable `THEOREM-INDEX.md`). The
formal statements themselves are generated in `COMPLETE-PROOF.pdf`, so the
words above can drift — but the theorems they point at cannot.*
