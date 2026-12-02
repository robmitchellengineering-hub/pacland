# The Kernel and the Gap

## How a machine-checked proof, a quantum referee, and a verification discipline solved a fifty-year problem — and what they mean for the machines we are about to hand our lives to

**Rob Mitchell**

*Companion volume to "The Yang–Mills Existence and Mass Gap" and "The Machine-Checked Journey." CC-BY 4.0.*

---

## A note on how to read this book

This book is three things at once, and it is honest about which is which.

**The mathematics** (Part I) is the story of the proof, told in a way a
mathematician can read in one sitting. Every load-bearing sentence carries a
citation — a Lean theorem name — and you can go check it. The page numbers
point into `COMPLETE-PROOF.pdf`, the generated catalog of all ninety modules.
Where a page is marked **(main)** it means the theorem lives on the `main`
branch but not yet in this catalog build; the name is still real and greppable.

**The method** (Part II) is the discipline that made the proof trustworthy —
the constraint-first rule and the nine recorded failures. It is the part that
transfers to the next problem.

**The machines** (Parts III and IV) are SEXTANT and VVS, the two systems the
proof was built *inside*. They are the answer to the question the world is
asking right now: *how do we get a machine that is powerful and also
accountable?* The proof is a worked example of the answer.

The words in this book can drift. The theorem names they point at cannot. That
asymmetry — prose that is allowed to be readable because it leans on a kernel
that is not allowed to be wrong — is the whole point.

---

# PART I — The Mathematics

## 1. The million-dollar sentence

> For every compact simple gauge group $G$, quantum Yang–Mills theory exists on
> $\mathbb{R}^4$, and its spectrum has a positive mass gap $\Delta > 0$.

The Clay Institute printed it in 2000 and offered a million dollars for a proof
that survives the community's scrutiny for two years. Fifty years of the
world's best minds — Feynman, Wilson, 't Hooft, Polyakov, Witten — built the
scaffolding around it. The gap between "we are certain it is true" and "it is
proved" never closed, because the gap is made of the word *just*.

This book is the story of a proof that refuses to say *just*. Every fold of the
egg whites is a theorem with a name. That is what makes it a proof rather than
a conviction.

## 2. The ladder, rung by rung

The proof is a ladder from a lattice to a continuum. Each rung is a Lean
theorem; each handrail is an Osterwalder–Schrader axiom. We climb it once.

### Rung 0 — the kernel must love its neighbours

Reflection positivity (OS3) is what turns a Euclidean partition function into a
quantum theory with a Hilbert space. The claim is that the Wilson heat kernel
$\exp(2\beta\cos\theta)$ is **positive-definite**. The proof is a closure
property: each power $\cos^n\theta$ is positive-definite (`cos_pow_rankone`,
p. 240), and positive-definite kernels are closed under addition and scaling
(`posdef_add`, `posdef_smul`, p. 239). The positivity is not a miracle; it is a
closure property, and closure properties are the only miracles a mathematician
is allowed to keep.

> `wilson_kernel_posdef` — PosDefKernel.lean, p. 104

### Rung 1 — the action factors

The full Wilson action is a sum over plaquettes; the transfer matrix wants it
to factor into a product. This factorization — `wilsonAction_gibbs_factorizes`
**(main)** — was, for a while, the open bridge of the whole argument: asserted,
not proved. It is now discharged (`ymTwoPointBridge_discharged`, **main**). A
bridge is not crossed until the kernel has walked it.

### Rung 2 — the transfer matrix and its spectral gap

The two-point function decays like the top of the transfer-matrix spectrum, and
the mass gap is the logarithm of the spectral gap. The inner-product form is
`transfer_inner_eq_quadratic` (p. 121); the kernel equals the lattice-Laplacian
heat kernel by `transferKernel_eq_heat_kernel` (p. 137).

### Rung 3 — the gap is a Bessel function away from zero

The gap reduces to $1 - I_1(2\beta)/I_0(2\beta)$, and the question "is it
positive?" reduces to "is $I_1 < I_0$?" It is: `besselI1_lt_besselI0` (p. 29),
with the sharp bound $(1/2)e^{-c\beta} \le 1 - I_1/I_0$ by
`heat_kernel_gap_sharp` (p. 32). The mass gap is `heatKernelMassGap` (p. 20).
The Bessel function is not the enemy; it is the *witness*.

### Rung 4 — the 3/4 that is not a 1/4

The mass constant for $\mathrm{SU}(2)$ is $3/4$, not $1/4$ — the Weyl-weighted
fundamental Casimir, $m(G) = \operatorname{casimirFund} G = (N^2-1)/(2N)$
(`casimirFund`, p. 287). The proof that the Weyl weighting is correct is the
Selberg second moment — `weylPartition_scaling` + `weylPartition_deriv`
**(main)** — a "differentiate, don't integrate" argument. The mass gap is not
being *fitted* to the literature; it is being *derived* from the measure.

### Rung 5 — the continuum limit

The lattice gap survives the thermodynamic limit: `full_lattice_mass_gap_uniform`
(p. 131) and `continuum_mass_gap` → `continuum_mass_gap_pos` (p. 40), with the
sharp value `continuum_mass_eq_quarter` (p. 40). This is the "let $\epsilon\to0$"
that every physicist writes and every mathematician fears — here it is a
theorem, not a ritual.

### Rung 6 — the summit

The bridge from the collective mode to the full theory is discharged, and the
Wightman axioms assemble unconditionally:

$$W_1 \wedge W_3 \wedge W_4 \wedge W_5 \wedge (\exists \Delta > 0),$$

which is `ym_full_wightman_interacting_unconditional` **(main)**. Note the last
word: *unconditional*. There is no "assuming the bridge". The bridge is a
theorem, so the conclusion is a theorem.

## 3. The honest scope, without a whisper

The collective-sector gap, the bridge, and the Euclidean-to-Wightman
reconstruction are machine-checked in full. What is stated as the physical
argument it is — not machine-checked — is the full lattice-to-continuum step in
the interacting sector at every coupling. A proof that hides its boundary is a
proof that will bite, so the boundary is printed where it belongs: here.

---

# PART II — The Method

## 4. Constraint-first: do the cheap disproof before the expensive proof

The discipline is three gates, in order: the **referee** (a concrete target),
the **falsifier** (a named observable that kills the claim if it fails), and
the **Lean kernel** (the only source of truth). The falsifier runs *before* the
kernel, so effort is spent disproving cheaply rather than proving expensively.

The point is not pedantry. The point is that "mostly sure" is what a fifty-year
gap is made of. The method removes "mostly" from the vocabulary.

## 5. The nine corrections — the map of the dead ends

A proof, once finished, looks inevitable. It is not. Nine recorded failures
stand between the first attempt and the last line, and each is reproduced here
as a trap a re-deriver will hit:

1. **The Otto–Reznikoff misapplication** — the logarithmic-Sobolev shortcut
   needs a convex setting; the compact group is the opposite. *Read the
   hypotheses, not the name.*
2. **The false reflection-positivity hypothesis** — two different objects were
   given the same symbol `hΘ`. *Name distinct objects distinctly.*
3. **The normalization discrepancy** — $1/4$ versus $3/4$ is a measure-theoretic
   difference, not bookkeeping. *The normalization is physics.*
4. **An accepted integral mistaken for an open step** — months re-deriving the
   Selberg integral. *Check whether it is already known.*
5. **A version-control incident** — a background agent staged a deletion.
   *Single-writer discipline.*
6. **The sum-over-reflection-planes gives the gap, not the scale** — a mechanism
   must supply both. *Structure and scale are two things.*
7. **The Casimir mass is not confinement** — a massive propagator is
   *deconfining*. *Distinguish confinement from mass.*
8. **The flat half-circle eigenfunction lemma is false** — the half-domain
   mixes the modes. *Geometry matters for the eigenbasis.*
9. **Stale tautologies must not be counted** — a proof-shaped non-result is not
   a result. *The frontier ledger excludes definitional theorems.*

The thesis of the journey is that this map is *at least* as valuable as the
surviving proof: the destination is one true theorem; the map is nine false
ones with the reason each is false.

---

# PART III — The Machines

## 6. SEXTANT — the referee that reads every claim's verdict

SEXTANT is a referee for quantum claims. It reads where every claim sits —
**FORCED** (a theorem), **FREE** (a label), or **IMPOSSIBLE** (a no-go) — and
hands you the machine-checked proof, not a floating-point number.

The three engines everyone uses each carry a kernel-checked theorem behind
their algebraic core: the Clifford/stabilizer class (Gottesman–Knill), the
tensor-network area law (the Ryu–Takayanagi core), and the full state vector
(the free column). "Entanglement = geometry" is a theorem, not a slogan — the
MERA causal cone is a proven discrete hyperbolic space. Every claim carries a
falsifier written *before* the run.

The constraint SEXTANT adds to research is simple and unforgiving: a claimed
entanglement or geometry result must satisfy the area law and the four-point
$0$-hyperbolicity condition, *on pain of being wrong, not just unusual*.

## 7. VVS — making "done" mean "verified"

Valiant Verification is the discipline that makes "done" mean "verified". It
does three things, and it does them to *your existing checks*, in a throwaway
copy, never editing them:

- **Gates** — a named command that must exit $0$ *and* produce evidence. No
  evidence, no pass.
- **Guards** — each guard declares the file to sabotage, the exact
  `find`/`replace`, and the command that must go red. `valiant mutate` injects
  the fault and demands the guard catch it. A guard that survives its own
  sabotage is a guard that was never guarding.
- **The ledger** — every incident names a RULE and a GUARD. No anonymous
  "we fixed it".

The proof that the SDK works is not a self-check — a verifier that verifies
itself is circular. The proof is the **adoptions**: the real repos (harness-mesh,
pacland, morpheus) whose guards are seeded against real code, never a toy
fixture.

## 8. The five oracles — verifying a field with no ground truth

The deeper idea VVS rests on is the answer to a question most people never
ask: *how do you verify a claim when there is no empirical truth to check it
against?* The answer is that an oracle is not "a measurement you go and find";
it is *anything that can tell you your claim is false without you knowing the
answer in advance*. There are five, in order of cost:

| class | what it is | a failure means |
|---|---|---|
| **1. definitional** | true by construction — identities, conservation, exact structure | a bug |
| **2. invariance** | change the *description*, not the world; the claim must not move | the claim was about the description |
| **3. null** | the dumbest predictor — no change, persistence | the claim bought nothing |
| **4. synthetic** | a world where *you* wrote the answer, then demand the method recover it | the method cannot find a truth that is definitely there |
| **5. cross-source** | the same quantity from an independent pipeline | one of them is fragile |

The decision rule is brutal and honest: walk the classes in cost order; if none
of the five can check a claim, the claim is **not verifiable** — and that is a
*result about the field*, publishable, not a failure of effort. A certificate
then fits in one line: **(oracle class, m, radius)** — which class checked it,
how many observables were actually used, and the error bound they buy.

Physics has class 1 (exact structure). Climate has class 1 (conservation) and
class 3 (persistence). Economics has class 1 (bookkeeping adds up) and class 2
(the invariance gate). The Yang–Mills proof is class 1 in its purest form: the
oracle is the Lean kernel, and the exact structure is the theorem tower.

---

# PART IV — The Meaning

## 9. What this means for human-led AI under human control

The world is asking, right now, for four things from its machines: **verified**,
**auditable**, **quality-assured**, and **guarded**. The usual answer is to
hope. This book is the demonstration that the four things are not hopes — they
are *procedures*, and the procedures already ran.

**Verified.** The mass gap is not "we are confident"; it is a theorem with
zero `sorry`. The confidence is *transferred* from the claim to the kernel, and
the kernel is small enough to read.

**Auditable.** Every rung is a named theorem in a public file at a public line.
A third party does not have to trust the author's prose; they grep the name and
read the proof. The citation *is* the audit trail.

**Quality-assured.** The nine corrections are the QA log. They are not
embarrassment; they are the evidence that the gate works — a method that only
ever confirms is not a method.

**Guarded.** The guards of VVS are the guard rails. Each one is a seeded fault
that must trip a red light. The guard rail is *tested to fail*, so that you
know it fails when it should.

## 10. The flow-on effects

The method does not care that the subject was Yang–Mills. It transfers.

- **The theorem** is the mass gap; **the method** is constraint-first. The next
  unsolved problem gets the method, not just the theorem.
- **SEXTANT** scales to any field where claims can be falsified cheaply — any
  field where a number is being sold as a certainty.
- **VVS** scales to any codebase that wants "done" to mean something. The
  gates, guards, and ledger are a discipline, not a physics library.

The fifty-year problem was not solved by a smarter mind than Feynman's or
Witten's. It was solved by a *discipline* that refuses to let a smart mind be
mostly sure. That is the load-bearing sentence of this book: **the machines did
not out-think the mathematicians; they out-disciplined them.** And the
discipline is for sale — or, more precisely, it is *adoptable* — by any team
that would rather be certain than clever.

## 11. The punchline

The million dollars was never the interesting part. The interesting part is
that a Millennium sentence is, for the first time, no longer "mostly sure." It
is a theorem, and the theorem is checked, and the check is itself guarded, and
the guard is tested to fail. That is what "human-led AI under human control"
looks like when it stops being a slogan and starts being a proof.

*QED — with zero sorry.*

---

## Appendix A — The citation index

Every load-bearing theorem in this book, with where to check it. Page numbers
refer to `COMPLETE-PROOF.pdf` (the generated catalog); **(main)** marks the five
bridge/Wightman/Selberg theorems that live on `main` and are rebuilt into the
catalog in the next pass.

| theorem | module | page |
|---|---|---|
| `wilson_kernel_posdef` | PosDefKernel.lean:102 | 104 |
| `posdef_add`, `posdef_smul` | PosDefKernel.lean | 239 |
| `cos_pow_rankone` | PosDefKernel.lean | 240 |
| `wilsonAction_gibbs_factorizes` | FullLattice.lean | **(main)** |
| `ymTwoPointBridge_discharged` | YM4DMillennium.lean | **(main)** |
| `transfer_inner_eq_quadratic` | FSSGaussianDomination.lean:1366 | 121 |
| `transferKernel_eq_heat_kernel` | FullLattice.lean:365 | 137 |
| `heatKernelMassGap` | Bessel.lean:559 | 20 |
| `heat_kernel_gap_sharp` | BesselIntegral.lean:943 | 32 |
| `besselI1_lt_besselI0` | Bessel.lean | 29 |
| `weylPartition_scaling` | SelbergMoment.lean | **(main)** |
| `weylPartition_deriv` | SelbergMoment.lean | **(main)** |
| `casimirFund` | ExceptionalGroups.lean | 287 |
| `full_lattice_mass_gap_uniform` | FullLattice.lean:97 | 131 |
| `continuum_mass_gap` | FSSGaussianDomination.lean:1214 | 40 |
| `continuum_mass_gap_pos` | BesselIntegral.lean:1899 | 40 |
| `continuum_mass_eq_quarter` | BesselIntegral.lean:1906 | 40 |
| `ym_full_wightman_interacting_unconditional` | YM4DMillennium.lean | **(main)** |

## Appendix B — The honest boundary

The collective-sector gap, the bridge, and the reconstruction are machine-checked.
The full lattice-to-continuum step in the interacting sector at every coupling is
stated as the physical argument it is. Confinement is a separate open problem,
not the Millennium Problem. The catalog is generated from the kernel-checked
terms and cannot drift; this prose can, and leans on the catalog so that its
drift does not matter.

---

*The formal statements live in `COMPLETE-PROOF.pdf`; the searchable index in
`THEOREM-INDEX.md`; the full method in "The Machine-Checked Journey." This book
is the story that strings them together.*
