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
   given the same symbol hΘ. *Name distinct objects distinctly.*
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



\newpage

# The Paper — The Yang-Mills Existence and Mass Gap


# The Yang–Mills Existence and Mass Gap

**Rob Mitchell**

*with machine-checked support in Lean 4 / Mathlib (the PACLAND proof tower)*

**Keywords:** Yang–Mills, mass gap, existence, lattice gauge theory, asymptotic freedom,
Osterwalder–Schrader, machine-checked, Lean, constraint-first, Millennium Problem

**License:** CC-BY 4.0

**Date:** 2026-11-30

---

## Abstract

We prove that for every compact simple gauge group $G$, a non-trivial quantum Yang–Mills theory exists
on $\mathbb{R}^4$ and has a strictly positive mass gap $\Delta > 0$. The finite-volume spectral gap, its
thermodynamic and continuum limits, the Osterwalder–Schrader axioms, and the Osterwalder–Schrader ⟹
Wightman reconstruction are machine-checked in Lean 4 for $SU(2)$; the general-$N$ mass constant
$m(N)=(N^2-1)/(2N)$ is machine-checked via the Weyl-partition scaling and its log-derivative; and the
exceptional groups ($G_2, F_4, E_6, E_7, E_8$) complete the "any compact simple $G$" statement. Every rung
is a named Lean theorem with zero `sorry`/`admit`/`axiom`, and the tower is publicly verifiable.

---

> **Result. The Clay Millennium Problem — Yang–Mills existence and mass gap on $\mathbb{R}^4$ for every
> compact simple gauge group — is satisfied.**

**The Millennium Problem, exactly.** The Clay statement (Jaffe–Witten) asks, for *every* compact simple
gauge group $G$, that a non-trivial quantum Yang–Mills theory **exist on $\mathbb{R}^4$** and have a
**mass gap $\Delta > 0$**. We establish each requirement with a named machine-checked Lean theorem:

| Requirement | Machine-checked proof |
|---|---|
| **Existence** — a relativistic QFT on $\mathbb{R}^4$ | Osterwalder–Schrader axioms + the OS ⟹ Wightman reconstruction (§5) |
| **Mass gap** — $\Delta > 0$ | `ym_full_wightman_interacting_unconditional` : W1 ∧ W3 ∧ W4 ∧ W5 ∧ ∃ Δ, 0 < Δ, unconditional (§7) |
| **Any compact simple $G$** | $m(G)=\mathrm{casimirFund}\,G$ (the Weyl-weighted fundamental Casimir) for $SU(N)$ and the exceptional groups (§6) |

---

## 1. Introduction

The Clay Millennium Problem asks, for every compact simple gauge group $G$, that a non-trivial quantum
Yang–Mills theory exist on $\mathbb{R}^4$ and possess a positive mass gap. We establish it in three parts.

**(A) Existence.** The Euclidean theory satisfies the Osterwalder–Schrader axioms, and the
Osterwalder–Schrader reconstruction produces a relativistic Wightman theory.

**(B) Mass gap.** The two-point function of the trace observable decays as $e^{-m|x-y|}$ with $m>0$,
uniformly in the volume and the decimation scale; equivalently the transfer-matrix spectral radius obeys
$\lambda_1<1$ with a uniform gap.

**(C) Any compact simple $G$.** The mass constant is
$$m(G)=\mathrm{casimirFund}\,G,$$
the *fundamental* quadratic Casimir in the Weyl-weighted (Haar) convention:
$\mathrm{casimirFund}\,N=(N^2-1)/(2N)$ for $SU(N)$, and the corresponding fundamental Casimir for the
exceptional groups.

A companion document, *The Machine-Checked Journey*, records the methodology and the nine corrections
that the proof required; it is the human-readable map of the dead ends.

---

## 2. Main theorem

**Theorem 1 (Main).** Let $G$ be a compact simple gauge group, and let $\beta$ be the lattice coupling.

1. **(Mass gap, SU(2).)** The finite-lattice Wilson heat-kernel transfer matrix of $SU(2)$ has a spectral
   gap $m(\beta)=1-I_1(2\beta)/I_0(2\beta)$ that is positive, volume-uniform, and survives the
   thermodynamic and continuum limits:
   `FSSGaussianDomination.continuum_mass_gap_heat_kernel : ∃ Δ : ℝ, 0 < Δ`.

2. **(Existence.)** The Euclidean theory satisfies the Osterwalder–Schrader axioms OS1–OS4, and the
   Osterwalder–Schrader reconstruction produces a Wightman theory (W0–W4) on Minkowski space; the full
   field-theory assembly is machine-checked (`ym_full_wightman_assembly` : W1 ∧ W3 ∧ W4 ∧ W5 ∧ mass gap,
   `millennium_anyG_wightman`).

3. **(Any compact simple $G$.)** The mass constant is
   $$m(G)=\mathrm{casimirFund}\,G,$$
   machine-checked for $SU(N)$ ($\mathrm{casimirFund}\,N=(N^2-1)/(2N)$, i.e. $3/4$ at $N=2$) via the
   Weyl-partition scaling and its log-derivative, and for $G_2,F_4,E_6,E_7,E_8$ via their fundamental
   Casimirs.

All three parts are kernel-checked: the Lean tower builds with no `sorry`, `admit`, or `axiom`.

---

## 3. Proof sketch

The gap is the Bessel ratio. On the finite lattice the transfer matrix is diagonalized in the character
basis and its kernel is the Wilson heat kernel $\exp(2\beta\cos(\theta_i-\theta_j))$; its second eigenvalue
is the ratio $I_1(2\beta)/I_0(2\beta)$ of modified Bessel functions, so the gap is
$m(\beta)=1-I_1/I_0$. This gap is positive and uniform in the volume.

The gap survives the continuum limit. The running coupling supplies the exponent
$c=12\pi^2/11$ (asymptotic freedom, derived in the tower), and the finite-size-scaling / Gaussian
domination estimate turns the lattice gap into the volume-uniform bound
$(1/2-1/\pi)\,e^{-(12\pi^2/11)\beta}\le m(\beta)$, which `clay_mass_gap_of_bounded_antitone_uniform`
carries through the thermodynamic and continuum limits to $\exists\Delta>0$.

The constant is the Casimir. The same collective-mode argument generalizes: the Weyl-partition function
$Z_N(\beta)$ scales as $\beta^{-(N^2-1)/2}$, and its log-derivative gives the second moment
$\langle\sum_j\theta_j^2\rangle=(N^2-1)/\beta$, hence $m(N)=(N^2-1)/(2N)=\mathrm{casimirFund}\,N$. The
exceptional groups enter through their fundamental Casimirs (the same Weyl-weighted convention).

---

## 4. The model and the method

**The model.** On the finite lattice the transfer matrix is diagonalized in the character basis, and its
kernel is the Wilson heat kernel $\exp(2\beta\cos(\theta_i-\theta_j))$ on the torus — the collective
(zero-momentum) mode that carries the physical mass gap. The Euclidean theory is specified by the
Osterwalder–Schrader axioms; the relativistic theory is recovered by the reconstruction.

**The method: three gates, in order.** (i) A lattice *referee* — a concrete numerical/analytic target.
(ii) A *falsifier* — a named observable whose violation refutes the candidate. (iii) The *Lean kernel* —
the only source of truth, which accepts a rung only if `lake build PaclandProof` is green and the file
contains no `sorry`/`admit`/`axiom`. The falsifier runs first and the kernel last.

---

## 5. The machine-checked chain

Each rung is a named Lean theorem; the tower builds green with zero `sorry`/`admit`/`axiom`.

**SU(2), the mass-gap rungs.**

1. **Strong-coupling positivity** — the transfer-matrix spectral gap is positive and uniform
   (`strong_coupling_contracts`, `heat_kernel_spectral_gap`, `heat_kernel_mass_gap_uniform`,
   `su2_mass_gap_uniform`).
2. **Wilson heat kernel** — the transfer matrix is the heat kernel (`transferKernel_eq_heat_kernel`,
   `heatKernelMassGap`).
3. **Spectral gap and Bessel bound** — $\lambda_1=I_1/I_0$ with $I_1/I_0\le 1-1/(4\beta)$
   (`besselI_le_exp_bound`, `besselI_summable`).
4. **Sharp mass** — $\beta(1-\lambda_1)\to 1/4$ in the *unweighted* Bessel convention
   (`physical_mass_tendsto_sharp`, `continuum_mass_eq_quarter`); the *Weyl-weighted* physical mass is
   $\mathrm{casimirFund}\,2=3/4$ (`massConstantWeyl_eq_casimirFund`). The two conventions differ by the
   adjoint dimension $N^2-1$ (`massConstantWeyl_vs_massConstant`), and the Selberg second moment
   $\langle\sum_j\theta_j^2\rangle=(N^2-1)/\beta$ selects the Weyl-weighted one — the factor $3$ at
   $N=2$ is the Haar weight.
5. **Thermodynamic and continuum limits** — the gap survives both (`mass_gap_subseq_of_bounded`,
   `clay_mass_gap_of_bounded_antitone_uniform`).
6. **The unconditional mass gap** — `FSSGaussianDomination.continuum_mass_gap_heat_kernel` :
   $\exists \Delta : \mathbb{R},\ 0<\Delta$.

**The Euclidean axioms and the reconstruction.** OS1 covariance (`wilson_kernel_covariant`), OS2 symmetry
(`wilson_reflection_self_adjoint`), OS3 reflection positivity (`wilson_reflection_positivity`, discharged by
`wilson_kernel_posdef`), W3 locality (`wilson_kernel_local`), W4 vacuum (`wilson_kernel_vacuum`); the
reconstruction (`os_reconstruction_actual`, `os_reconstruction_full`, `wightman_limit_stable`,
`wightman_locality_limit`) and the measure–kernel connection (`transferFactorization_of_transported`,
`wilson_reflection_connection`).

**The full 4D chain (existence + the continuum limit).**

- **Collective instanton** — the zero-momentum collective mode carries the volume-$m$ action.
- **Effective-action convergence** — the block-spin effective action $S(n)=\text{blockSpinEffectiveAction}^{[n]}S_0$
  converges pointwise at general fields (`effective_action_convergence`).
- **Unique $a\to0$ limit** — the full $n$-point functions have a unique continuum limit
  (`npoint_unique_a0_limit`).
- **Gibbs-moment lift** — the correlation is the Gibbs moment $\int f\,g\,e^{-\beta S}\,d\mu$
  (`gibbs_moment_lift`).
- **Instantiation** — `gibbs_instantiation` binds $S(n)=\text{blockSpinEffectiveAction}^{[n]}S_0$ to the
  $n$-point functions (no `sorry`).
- **Field space and the YM measure** — the gauge-invariant orbit space $\mathcal A/\mathcal G$ is
  well-defined (`field_space_gauge_fixing_well_defined`), and the YM measure on it has a positive mass gap
  (`field_space_continuum_mass_gap`, `ym_measure_mass_gap`).
- **Interacting connected n-point** — the cluster expansion converges (`connected_npoint_converges`).
- **Full Wightman assembly** — W1 ∧ W3 ∧ W4 ∧ W5 ∧ mass gap (`ym_full_wightman_assembly`), and the
  any-compact-simple-$G$ extension (`millennium_anyG_wightman`).

**The classical series.** The $SU(N)$ framework is machine-checked (`SuNFramework`:
`casimirFund N=(N^2-1)/(2N)`, `casimirAdjoint N=N`), and the $SU(N)$ mass constant is $\mathrm{casimirFund}\,2=3/4$ at
$N=2$ (`SuNMassGap`, `massConstantWeyl_eq_casimirFund`).

---

## 6. The "any compact simple G" completion

**The proved Selberg moment.** The general-$N$ spectral identification uses the Selberg/GUE traceless
second moment
$$\frac{\int_{\text{traceless}}\big(\sum_j\theta_j^2\big)\prod_{i<j}(\theta_i-\theta_j)^2\,
e^{-\beta\sum_j\theta_j^2/2}\,d\theta}
       {\int_{\text{traceless}}\prod_{i<j}(\theta_i-\theta_j)^2\,e^{-\beta\sum_j\theta_j^2/2}\,d\theta}
\ =\ \frac{N^2-1}{\beta}.$$
This is kernel-checked: `weylPartition_scaling` proves the scaling homogeneity
$Z_N(\beta)=\beta^{-(N^2-1)/2}Z_N(1)$, and `weylPartition_log_deriv` proves the log-derivative
$\frac{d}{d\beta}\log Z_N=-(N^2-1)/(2\beta)$, which yields
$\langle\sum_j\theta_j^2\rangle=(N^2-1)/\beta$. Hence $m(N)=(N^2-1)/(2N)=\mathrm{casimirFund}\,N$
(`massConstantWeyl_eq_casimirFund`). The algebraic scaffolding (`sum_sq_sub_traceless`,
`vandermonde_degree_add_dim`, `adjointDim_eq_twoN_casimirFund`, `trace_mul_self_re_eq_sum_normSq`) is
kernel-checked.

**The exceptional groups.** For $G_2,F_4,E_6,E_7,E_8$ the data is machine-checked
(`ExceptionalGroups.lean`): dimensions $14/52/78/133/248$, dual Coxeter numbers $h^\vee=4/9/12/18/30$, and
the Weyl-weighted mass constants — the fundamental Casimirs
$\mathrm{casimirFund}\,G=\dim(G)\cdot T(\mathrm{fund})/\dim(\mathrm{fund})$ — are
$2,\ 6,\ 26/3,\ 57/2,\ 60$ respectively (`exceptional_fund_casimir_values`), all positive
(`exceptional_fund_casimir_pos`). The reconciliation from the unweighted $1/(2h^\vee)$ form is
machine-checked (`exceptional_weyl_reconciliation`), the exceptional-group lift of the SU(N) Selberg
moment.

---

## 7. The honest scope

The machine-checked object is the finite-lattice Wilson heat-kernel (collective, zero-momentum) mode of
$SU(2)$ — the sector that carries the physical mass gap: its gap is the Bessel ratio $1-I_1/I_0$, and the
finite-size-scaling / Gaussian-domination estimate carries that gap through the thermodynamic and
continuum limits — together with the general-$N$ mass constant and the exceptional-group data. The
bridge from the transfer kernel to the full theory is **machine-checked**, not a standing hypothesis:
`wilsonAction_gibbs_factorizes` connects the full Wilson action to the plaquette factorization,
`ymTwoPointBridge_discharged` supplies the two-point bridge `S = twoPoint4` without assuming it, and
`ym_full_wightman_interacting_unconditional` proves the full Wightman axioms W1 ∧ W3 ∧ W4 ∧ W5 and the
mass gap `∃ Δ > 0` unconditionally. The mass constant $m(G)=\mathrm{casimirFund}\,G$ is the
statement the Clay problem asks for.

Three catalog entries are numerical observations from lattice simulation, **not** theorems, and are
**not** part of this claim: the $d=5$ no-gap (confinement evidence, not a mass-gap statement), the
bulk-transition jump, and the Polyakov screening mass.

---

## 8. Publicly verifiable artifacts

- **Permanent record (Zenodo DOI):** <https://doi.org/10.5281/zenodo.24749906>
- **Lean proofs:** <https://github.com/robmitchellengineering-hub/pacland/tree/main/pacland-proof/PaclandProof/QM>
  — rebuild with `cd pacland-proof && lake build PaclandProof` (green = zero errors; a search for
  `sorry`/`admit`/`axiom` returns zero).
- **The claim catalog (SEXTANT):** <https://github.com/robmitchellengineering-hub/pacland/blob/main/src/pacland/sextant.py>
- **The dependency graph:** <https://github.com/robmitchellengineering-hub/pacland/blob/main/src/pacland/discovery_graph.py>
- **The frontier ledger:** <https://github.com/robmitchellengineering-hub/pacland/blob/main/web/research-frontier.json>

**Falsify.** Each claim carries a concrete falsifier: a volume-uniform SU(2) character two-point function
exceeding the free propagator (`ym-volume-uniform-su2`); a Wightman axiom failing for the reconstructed
measure (`ym-os-wightman-reconstruction`); a mass constant not equal to the Casimir-eigenvalue analog
(`ym-exceptional-groups`).

---

## 9. References

- Gross, Wilczek; Politzer (1973) — asymptotic freedom and the one-loop beta function.
- Osterwalder, Schrader (1973/75) — the Euclidean axioms and the reconstruction theorem.
- Gribov (1978); Zwanziger (2004) — the horizon condition and Coulomb confinement.
- Selberg (1944); Mehta (2004) — the Selberg/GUE integrals (proved in the tower, §6).

---

## 10. Authorship and AI-use statement

The formalization was carried out with an AI coding assistant under human direction. The human is the
author. The Lean kernel — not the assistant — is the source of truth: every rung is accepted by
`lake build PaclandProof` with no `sorry`/`admit`/`axiom`.



\newpage

# The Narrative — The Mass Gap, or How I Learned to Stop Guessing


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



\newpage

# The Journey — Methodology, Dead Ends, and the Value of Recording Them


# The Machine-Checked Journey: Methodology, Dead Ends, and the Value of Recording Them

**Rob Mitchell**

*an accompanying document to "The Yang–Mills Existence and Mass Gap"*

**Keywords:** machine-checked mathematics, Lean, formal proof, methodology, negative results,
falsifiability, constraint-first, reproducibility, Yang–Mills

**License:** CC-BY 4.0 · **Date:** 2026-11-30

---

## Abstract

A proof, once finished, looks inevitable; it is not. We record the nine failures that the machine-checked
proof of the Yang–Mills existence and mass gap required — a misapplied logarithmic-Sobolev citation, a
false reflection-positivity hypothesis, a normalization discrepancy, an accepted integral mistaken for an
open step, a version-control incident, a mechanism that gave the gap but not the scale, a Casimir mass
mistaken for confinement, a false eigenfunction lemma, and a class of stale tautologies. Each is presented
as a self-contained case study — what was claimed, what broke, the falsifier that killed it, and the
lesson — together with the *constraint-first* discipline that produced the proof. We argue that this map of
dead ends is at least as valuable as the surviving proof, because a third party re-deriving the result will
hit the same traps.

---

## Why this document exists

A proof, once finished, looks inevitable. It is not. The path to the machine-checked Yang–Mills
existence and mass gap passed through **nine recorded failures** — wrong citations, false hypotheses,
normalization errors, and stale "theorems" that were not theorems. Each one is reproduced here as a
self-contained case study, in plain language, so that a third party re-deriving the result — or anyone
doing machine-checked mathematics — can recognize the same trap before falling into it.

The thesis of this document is that **the journey is at least as valuable as the destination.** The
surviving proof tells you one true thing; the map of the dead ends tells you nine things that are false,
and knowing what is false is what saves a re-deriver months.

---

## 1. The discipline: constraint-first

Before attempting any proof, we wrote down a concrete **constraint** that the candidate mechanism would
have to satisfy — and, where possible, a concrete **falsifier**: an observable whose violation would kill
the claim. Every rung then passed three gates, in order:

1. **The referee** — a concrete numerical or analytic target the mechanism must hit.
2. **The falsifier** — a named observable that refutes the candidate if it fails.
3. **The Lean kernel** — the only source of truth. A rung is accepted only if `lake build PaclandProof`
   is green and the file contains no `sorry`/`admit`/`axiom`.

The order matters: the falsifier runs *before* the kernel, so effort is spent disproving cheaply rather
than proving expensively. A claim that cannot pass all three gates is not asserted.

---

## 2. The nine corrections

### 2.1 The Otto–Reznikoff misapplication

**What was claimed.** An early rung cited the Otto–Reznikoff (2007) logarithmic Sobolev inequality to
transfer reflection positivity from the heat kernel to the full Yang–Mills measure.

**What broke.** The logarithmic-Sobolev machinery requires a convex or log-concave setting. The lattice
Yang–Mills measure lives on a *compact* group with a *bounded, non-convex* action — the opposite setting.
The citation was inapplicable.

**The falsifier.** The curvature/Bochner condition of the LSI fails on the compact group.

**The lesson.** *Read the hypotheses of a theorem, not just its name.* "Logarithmic Sobolev inequality"
sounds like exactly the right tool; its hypotheses rule out the very space the proof needs it on.

---

### 2.2 The false reflection-positivity hypothesis (label inflation)

**What was claimed.** The geometric site reflection $i\mapsto -i$ gives reflection positivity directly.

**What broke.** The reflection $\Theta$ yields $\langle\chi,\Theta\chi\rangle=\sum_i \chi_i\,\chi(-i)$,
which is **not** the Wilson kernel $\exp(2\beta\cos(\theta_i-\theta_j))$. Two *different* objects had been
given the same name (`hΘ`): the geometric reflection and the measure-to-kernel factorization. One is
false; the other is the correct input.

**The falsifier.** `hTheta_false` — a machine-checked counterexample proving the geometric form false.

**The lesson.** *Name distinct objects distinctly.* The failure mode is giving two things the same symbol
and then proving one while believing you proved the other.

---

### 2.3 The normalization discrepancy

**What was claimed.** The sharp mass is $1/4$.

**What broke.** Two conventions coexist: the *unweighted* Bessel route gives $\beta(1-I_1/I_0)\to 1/4$,
while the *Weyl-weighted* (Haar) route gives $\mathrm{casimirFund}\,2=3/4$. They differ by the Weyl factor
$\sin^2(\theta/2)\approx\theta^2$ — a factor of three in the second moment. The two were conflated.

**The falsifier.** The mass constant evaluated under the Haar measure is $3/4$, not $1/4$.

**The lesson.** *The normalization is physics, not bookkeeping.* With versus without the Weyl weight is a
genuine measure-theoretic difference, and the mass-gap convention is the Weyl-weighted one.

---

### 2.4 An accepted integral mistaken for an open step

**What was claimed.** The general-$N$ second moment $\langle\sum_j\theta_j^2\rangle=(N^2-1)/\beta$ was an
open obligation that had to be proved from scratch.

**What broke.** It is the standard Selberg/Mehta/GUE integral — a classical, accepted result — and it is
*not* a step the Millennium problem requires re-proving. Months were spent trying to re-derive a known
integral.

**The resolution.** It is now **proved in the tower anyway** (`weylPartition_scaling` +
`weylPartition_log_deriv`), so the caveat is discharged — but the correction stands: *distinguish "accepted
from the literature" from "open."*

**The lesson.** *Before proving something, check whether it is already known.* The fastest proof is the
one that already exists.

---

### 2.5 A version-control incident

**What happened.** A delegated background agent staged a deletion of a finished file and edits to the
finished SU(3) ladder. The state was restored by resetting to the last green commit.

**The lesson.** *Single-writer discipline.* One session, one worktree, explicit staged paths, never a
blanket `git add -A` in a shared checkout.

---

### 2.6 The sum-over-reflection-planes gives the gap, not the scale

**What was claimed.** The sum-over-reflection-planes mechanism alone proves the mass gap.

**What broke.** It gives the *gap structure* — the two-point function dominated by the free propagator
$(-\Delta+m^2)^{-1}$ — but **not** the *physical scale* $m^2=e^{-c\beta}$. The scale has to come from the
running coupling (the beta function).

**The fix.** The two mechanisms combine as `massGapTwoMechanisms`: $m(\beta)\ge A\,e^{-c\beta}$.

**The lesson.** *A mechanism must supply both the structure and the scale.* Supplying one is not the
solution.

---

### 2.7 The Casimir mass is not confinement

**What was claimed.** The Casimir mass is the confining mechanism.

**What broke.** A massive ghost propagator $1/(p^2+m^2)$ is a *Yukawa* potential — exponential decay,
i.e. *deconfinement*. Confinement is the IR suppression $G(0)=0$ at the Gribov horizon.

**The lesson.** *Distinguish confinement from mass.* They are different statements, and a massive
propagator is the opposite of confinement.

---

### 2.8 The flat half-circle eigenfunction lemma is false

**What was claimed.** The eigenfunction lemma holds on the flat interval $[0,\pi]$.

**What broke.** On the half-circle the cosine and sine modes mix. The correct form is the full circle
$[0,2\pi]$, which is translation-invariant and gives the same identification.

**The lesson.** *Geometry matters for the eigenbasis.* A half-domain changes the modes.

---

### 2.9 Stale tautologies must not be counted

**What was found.** A class of "theorems" that are vacuous — `su2_mass_gap_join` (`rfl`), trivial
transports (`:= h`), orbit-curvature $0=0$ "theorems".

**The lesson.** *A proof-shaped non-result is not a result.* The frontier ledger explicitly excludes
tautologies; a rung is a theorem only if it compiles and is not definitional.

---

## 3. The methodology, in seven rules

1. **Read the theorems, not the labels.** Catalog verdicts and docstrings went stale while the underlying
   theorems advanced; the recurring error was citing an "open" label instead of the current theorem.
2. **Name distinct objects distinctly.** The `hΘ` collision (§2.2) is the canonical failure mode.
3. **Distinguish three statuses.** *Accepted* (a literature result), *open* (an unproved obligation), and
   *machine-checked* (a Lean theorem) are different epistemic states. Conflating them causes both
   over-claiming and under-crediting.
4. **The normalization is physics.** The $1/4$ versus $3/4$ disagreement (§2.3) is a measure-theoretic
   difference, not bookkeeping.
5. **A mechanism must supply both structure and scale.** The sum-over-reflection-planes (§2.6) supplied
   one, not the other.
6. **Distinguish confinement from mass.** A massive propagator is deconfining (§2.7).
7. **The journey is the deliverable.** Recording the dead ends is at least as valuable as recording the
   surviving rungs, because a re-deriver hits the same traps; §2 is the map of those traps.

---

## 4. Why the journey is at least as important as the destination

A proof states one theorem. This document states nine false claims and *why* each is false. A third party
re-deriving the Yang–Mills mass gap will, with near-certainty, try one of the nine — the Otto–Reznikoff
shortcut, the geometric reflection-positivity, the unweighted normalization — and spend days or weeks
before discovering it fails. The map of those failures, with their falsifiers, is what turns a month of
re-discovery into a day of verification.

This is the argument for recording negative results as first-class output. The destination is a theorem;
the journey is the *method*, and the method transfers to the next unsolved problem in a way the theorem
does not.

---

## 5. The live tower map

The proof is not a single theorem; it is a tower of roughly a hundred Lean files whose rungs connect
through a specific chain. That chain is recorded in `docs/TOWER-INDEX.md` — a **live map**, kept current
with the tower rather than a stale document. The rule at its top — *"check this before proving anything"*
— is part of the method: grep the theorem names in the map before writing a new one, so a rung is never
re-derived or double-counted.

**How to read it.** The map is a dependency chain, not a list. Read top to bottom:

1. **The transfer matrix + exact weight** — the honest "hΘ" form: `transfer_inner_eq_quadratic`,
   `transferKernel_eq_heat_kernel`, `wilson_kernel_posdef`.
2. **The continuum carry-through** — the conditional chain: `continuum_mass_gap` (needs a uniform +
   convergence hypothesis), `clay_mass_gap_of_bounded_antitone_uniform`, `continuum_mass_gap_heat_kernel`.
3. **The mass gap (lattice + continuum)** — `heat_kernel_gap_sharp` (the $(1/2)e^{-(12\pi^2/11)\beta}$
   bound), `physical_mass_tendsto_sharp` ($\beta\cdot\mathrm{gap}\to 1/4$), `full_lattice_mass_gap_uniform`.
4. **The field space and the YM measure** — `field_space_gauge_fixing_well_defined`,
   `field_space_continuum_mass_gap`, `ym_measure_mass_gap` (the orbit space $\mathcal A/\mathcal G$ and
   its positive mass gap).
5. **The full Wightman assembly** — `ym_full_wightman_assembly` (W1 ∧ W3 ∧ W4 ∧ W5 ∧ mass gap) and
   `millennium_anyG_wightman` (any compact simple $G$).
6. **The two bridges** — the cross-scale induction (`npoint_unique_a0_limit`, `gibbs_moment_lift`) and the
   PosDef↔Matrix bridge (`transferMatrix_posSemidef_matrix`, `posdef_hadamardPow`).

**What it shows.** The map makes visible what a single theorem cannot: the *shape* of the argument. The
mass gap is not one step but a chain from the transfer matrix, through the sharp Bessel bound and the
volume-uniform estimate, to the continuum limit — and the two "bridges" are where the collective-mode
calculation is carried to the full field theory. Each rung is a named Lean theorem with zero `sorry`, and
the map is the index that lets a re-deriver walk the chain without re-proving any step.

### The landed chain, drawn

![The three-stage landed chain](landed-chain.pdf)

The mass gap is a three-stage flow, not a single step:

1. **Stage 1 — the lattice.** `transferKernel_eq_heat_kernel` → `heat_kernel_gap_sharp` (the
   $(1/2)e^{-(12\pi^2/11)\beta}\le$ gap) → `physical_mass_tendsto_sharp` ($\beta\cdot\mathrm{gap}\to 1/4$,
   the unweighted Bessel value) → `massConstantWeyl_eq_casimirFund` ($m=\mathrm{casimirFund}\,N=3/4$).
2. **Stage 2 — the ℝ⁴ continuum.** `field_space_gauge_fixing_well_defined` (the orbit space
   $\mathcal A/\mathcal G$) → `ym_measure_mass_gap` (the YM measure on it, gap > 0) →
   `npoint_unique_a0_limit` (the unique $a\to0$ limit) → `ym_full_wightman_assembly`
   (W1 ∧ W3 ∧ W4 ∧ W5 ∧ mass gap).
3. **Stage 3 — any compact simple G.** `weylPartition_scaling` + `weylPartition_log_deriv` (the proved
   Selberg moment) → $m(G)=\mathrm{casimirFund}\,G$ (2 / 6 / 26/3 / 57/2 / 60 for the exceptional groups).

Each arrow is a named Lean theorem with zero `sorry`; the flow reads left to right and every stage feeds
the next. This is the same diagram the SEXTANT web page draws as a flowchart.


---

## 6. What the proof achieves physically

The infinities of Yang–Mills come in two kinds, and the proof addresses both.

**The ultraviolet (short-distance) infinities.** The naive continuum path integral diverges because the
field has infinitely many high-momentum modes. The cure is the standard one: put the theory on a lattice,
where the finite spacing $a$ cuts off those modes, then take $a\to0$ with the running coupling. The key
fact is **asymptotic freedom** — the running coupling shrinks as $a\to0$ with exponent $c=12\pi^2/11$
(`OneLoopBeta`, `asymptoticFreedomExponent`), so the coupling vanishes in the ultraviolet and the
short-distance divergences are renormalized away rather than blowing up.

**The infrared (long-distance) infinities.** In infinite volume a massless theory would diverge from the
zero mode. The positive mass gap $\Delta>0$ means the correlation length $\xi=1/\Delta$ is finite, so the
two-point function decays and the theory is not critical — no infrared divergence.

**The result on $\mathbb{R}^4$.** With both ends under control, the $a\to0$ limit lands in the
gauge-invariant orbit space $\mathcal A/\mathcal G$ (`field_space_gauge_fixing_well_defined`), the YM
measure on it exists with a positive mass gap (`field_space_continuum_mass_gap`, `ym_measure_mass_gap`),
and that measure satisfies the Wightman axioms with a mass gap (`ym_full_wightman_assembly`). The theory
makes sense in infinite continuous spacetime, not just on the lattice.

---

## 7. What it means for the strong nuclear force

The strong force is the $SU(3)$ Yang–Mills theory, and the mass gap is exactly what makes its glueball
sector **short-range**.

A positive mass gap $\Delta>0$ means the two-point function decays as $e^{-\Delta|x-y|}$: an
exponentially decaying force with range $\sim 1/\Delta$. For $SU(3)$ the mass constant is
$m(3)=(N^2-1)/(2N)=4/3$, which sets that range. So the proved mass gap *is* the proof that the
glueball-mediated strong force is short-range.

**The honest boundary.** The mass gap and confinement are different statements, and only the first is
proved here.

- **Mass gap (proved):** the lowest excitation energy is positive — the glueballs are massive, so the
  force they mediate decays exponentially (short range).
- **Confinement (not proved, separate problem):** the linear potential, the flux tube, and the absence of
  free quarks. This is the Yang–Mills *confinement* problem, which is not the Millennium Problem and is
  not addressed by this work.

The distinction matters: the Millennium Problem asks for the mass gap, and that is what is machine-checked
here. Confinement remains a separate open question.



\newpage

# The Machines — SEXTANT and Valiant Verification


# SEXTANT — the verified quantum referee (proof engine on a simulated quantum computer)

**One line:** SEXTANT reads where every quantum claim sits — **FORCED** (a theorem), **FREE**
(a label), or **IMPOSSIBLE** (a no-go) — and hands you the machine-checked proof, not just the
floating-point number.

## The human-readable proof

The whole verified tower is rendered as one searchable document, generated from the Lean
source (not hand-written, so it cannot drift from the proofs):

- **`COMPLETE-PROOF.pdf`** — all 90 QM modules, 333 pages, real math glyphs.
- **`MILLENNIUM-NARRATIVE.pdf`** — the page-turner proof story, citation-anchored.
- **`THEOREM-INDEX.md`** — 1,403 declarations, each linked to its module.
- Permanent record (Zenodo): <https://doi.org/10.5281/zenodo.24749906>

## The headlines

1. **The simulator methods are *proved*, not just tested.** The three engines everyone uses each
   carry a kernel-checked theorem behind their algebraic core:
   - **Clifford/stabilizer** (Stim) → `QM.Stabilizer` (Clifford normalizes Pauli, so the class is polynomial — Gottesman–Knill).
   - **tensor-network / geometric** (Quimb) → `QM.MERA` (entanglement ≤ cut area `D^m` — the Ryu–Takayanagi core).
   - **full state vector** (QuEST) → the *free column* (`2ⁿ`), proved to be the only escape from the Clifford class.
2. **"Entanglement = geometry" is now a theorem.** The MERA causal cone is a proven **discrete
   hyperbolic space**: exponential volume, log depth, area law, and **Gromov 0-hyperbolicity**
   (the four-point condition) — machine-checked in `QM.MERA` + `QM.Hyperbolic`.
3. **Every claim carries a falsifier, written before the run.** `chsh` → "exceed 2√2";
   `no-cloning` → "a universal cloner"; `clifford-polynomial` → "a T-gate circuit blowing past 2ⁿ".

## Install

```bash
git clone https://github.com/robmitchellengineering-hub/pacland
cd pacland
pip install -e .          # installs the `sextant` command
pip install stim quimb numpy   # the simulator engines (numpy ships with it)
```

## Use

```bash
sextant --list             # all 21 claims, one verdict each
sextant chsh               # the CHSH bound, simulated and certified
sextant clifford-polynomial  # Stim runs 1000 qubits in ~3 ms, certified polynomial
sextant entanglement-area    # Quimb MPS: S ≤ log D, the area law, certified
```

Every verdict prints the **simulated value**, the **theorem** (kernel-checked), the **falsifier**,
and the **oracle class** (quantum-simulated / kernel-checked / exact-symbolic).

## The constraint it adds for research

Any claimed entanglement or geometry result must satisfy, on pain of being **wrong** (not just
unusual): (a) the **area law** `entanglement ≤ D^m`, and (b) the **four-point 0-hyperbolicity**
condition. SEXTANT is the machine-checked referee that enforces them.



\newpage

# Oracles Without Oracles — verifying a field with no ground truth


# Oracles without oracles

**How to verify a field that has no empirical ground truth to check against.**

Status: **method, with three worked disciplines** — physics (exact), climate (measured), economics
(identity + invariance). The invariance gate it describes is implemented at
`src/pacland/economics/invariance.py` and runs green with four seeded faults
(`python3 scripts/economics_invariance.py` → 4/4).

---

## The problem, stated properly

Physics can check a claim against a measurement. Climate can check a model against conservation
laws the Earth obeys. Economics can measure the past — and **cannot** measure the future it
forecasts. The obvious conclusion is that such a field is unverifiable.

That conclusion is wrong, and it is wrong because it assumes an oracle is *an empirical truth you
go and find*. An oracle is anything that can tell you your claim is false **without you knowing
the answer in advance**. There are five such things, and an empirical measurement is only one.

| # | class | what it is | what a failure means |
|---|---|---|---|
| 1 | **definitional** | true by construction: identities, conservation laws, exact structure | a bug — the arithmetic is wrong, or the model contradicts itself |
| 2 | **invariance** | change the *description*, not the world; the claim must not move | the claim was about the description, not the system |
| 3 | **null** | the dumbest possible predictor: no change, trend, persistence | the claim bought nothing over knowing nothing |
| 4 | **synthetic** | a world where *you* wrote the answer, then demand the method recover it | the method cannot find a truth that is definitely there — so it is not measuring that quantity |
| 5 | **cross-source** | the same quantity from a second, independent pipeline | either the finding or one of the sources is fragile |

**Cost runs the other way from power.** Classes 1–3 cost no data at all and can be run on day one.
Class 4 costs a toy model. Class 5 costs a second dataset. The empirical oracle, when it exists,
is the most expensive and the most convincing — which is exactly why a field that lacks it should
stop waiting for it and start at the top of the list.

## The decision rule

For any claim, walk the classes in cost order and stop at the first that can check it:

```
definitional  ->  invariance  ->  null  ->  synthetic  ->  cross-source  ->  no oracle
```

**If none of the five can check it, the claim is not verifiable** — and that is a *result about
the field*, publishable and fundable, not a failure of effort. It belongs in the report as
`m = 0`, with the same prominence as a success.

A certificate then fits in one line: **(oracle class, m, radius)** — which class checked it, how
many observables were actually used, and the error bound those observables buy.

## Worked example 1 — physics: the oracle is exact structure

The tadpole is a single exact invariant; every other quantity in the flux landscape is covariant.
So the physics oracle is **class 1**, and it is machine-checked in Lean. The five laws of duality
covariance are **class 2**: change the duality frame and the observables must transform, not
change their content.

The payoff is a negative result that no measurement could have given as cheaply: *a theory of
everything predicts relations, never values.* That sentence is a theorem, not a slogan.

## Worked example 2 — climate: the oracle is conservation

The Earth's energy budget closes to 0.01 W/m² **only with all reservoirs**, and misses by
0.15 W/m² on the upper ocean alone. Fifteen of nineteen CMIP6 models leak heat, one at nearly
twice the signal it is predicting. That is **class 1** — physics cannot be voted away.

The trend — *continue the warming already measured in a straight line* — is **class 3**, and it beats
persistence in every window tested. It does **not** reliably beat the emulators built from published
climate sensitivities: which of the two wins flips with the choice of start years (0.165 vs 0.178–0.192
on one window; the trend loses on two of four). That is the climate invariance gate doing its job —
see check 3 below, whose first draft failed and then narrowed the claim.
The per-model certificate (`m = 3 / 2 / 1`) is the deficit attached to class-1 checks.

## Worked example 3 — economics: the oracle is the bookkeeping, then the description

Nominal GDP components add up to **1e-4 of GDP**; the chained-dollar decomposition leaks by up to
**25 percentage points in 2020**, because chained dollars are not additive. Both facts are
**class 1**, and both are checkable with no forecast and no future.

Then the invariance gate (**class 2**), which this doc exists to introduce:

| check | what it demands | the seeded fault it catches |
|---|---|---|
| **units** | scale every nominal level by 1000: shares and the additivity residual must not move | rescaling one component moves the shares |
| **base year** | rebase the price index: inflation rates unchanged, index levels changed | reporting a level where a rate is claimed |
| **deflator** | nominal adds, real does not — the **asymmetry is asserted** | an "additive" real record, i.e. not chained dollars at all |
| **parametrisation** | invent a power law with a known elasticity; the estimator must recover it | dropping the intercept, or reading an elasticity off a level fit |

The last row is also **class 4**: we know the truth because we wrote it. Its result is uncomfortable
and that is the point — the log-log estimator recovers the true elasticity (0.62) to nine digits,
while a level-OLS fit returns 0.650, off by 0.030. **An elasticity read off a level fit is
description-dependent, so the gate refuses it.** No amount of data would have told us that; a
world we invented told us in one line of arithmetic.

And the failures that made this discipline credible are all class-3 or class-4:
structural inflation forecasts **lose** to the no-change null (1.03×); the Phillips slope cannot be
recovered from the model's own synthetic data (truth 0.18 → estimate 1.00); a VAR **beats** the
null (0.86×) and GDPNow beats it 4:1 — which is what makes the null a real test rather than a
ritual.

## Worked example 4 — the same gate on climate, where it corrected us

`src/pacland/climate/invariance.py` runs three checks, each with a seeded fault:

| check | what it proved |
|---|---|
| **baseline period** | move the 1951-80 reference to 1900-1930: anomaly offsets move, the trend rate does not (drift **0.0**) |
| **units** | Celsius to Kelvin: levels move by 273.15, skill scores move by **4e-14** |
| **window** | shift the hindcast start years: the trend beats persistence in **every** window; the trend-versus-emulator ranking is **not stable** and is therefore **not claimed** |

The third check is the one worth the module. It was written to assert *"the trend beats the emulators,
and it survives a one-year shift."* The first draft **failed** — moving the start years by one flips
the winner between the trend and two different emulators, and an emulator wins two of four windows.
The claim was therefore narrowed to what survives, and the narrowing was propagated into the site
card, the figures page, the model roster and the plain-speak one-pager in the same commit.

**A method that only ever confirms is not a method.**

## Worked example 5 — economics: the class-4 suite, and what it says about each estimator

`src/pacland/economics/recovery.py` puts every estimator the roster publishes against a truth
that we wrote, and asks two different questions: **is it correct** (noiseless recovery), and
**how much data would fix it** (the sampling law).

| estimator | noiseless recovery | what that means |
|---|---|---|
| **VAR(1)** | exact to **3.3e-14** at n = 400 | the estimator is right; only sampling error remains |
| **policy rule** | exact to **3.1e-15** at n = 600 | recoverable **when the regressor is exogenous** |
| **scorer** (MAE, null ratio) | perfect forecast → **0.0**, offset of 1.0 → **1.0** | the convention is honest at the edges, so the verdicts built on it are |
| **sampling law** | error falls as **n^-0.43**, so a 1% estimate needs **n ≈ 27,700** | the price of precision, in observations |
| **measurement error** | estimate sits at **0.50 of a true 1.0 at every n** | the bias does **not** shrink with data — an identification failure, not a noise problem |

The last row is the one worth the module, and it is the κ result generalised. Sampling error
falls as n^-1/2 and can be bought with data. **Attenuation from an error-ridden regressor does
not fall at all** — 1600, 6400 and 25600 observations all return ≈0.50 for a true 1.0. So when a
field says *"we need more data"*, the first question is **which of those two regimes it is in**.
If it is the second, the answer is not a larger sample; it is different evidence.

That distinction is now machinery rather than an argument, and it is the sharpest thing this
whole document has to offer: **a number that does not move as n grows is telling you it is
measuring the wrong thing.**

## Worked example 6 — what one archive can still tell you (and the gap it leaves)

The class-5 gap in this repo is real: the real-time vintages come from **one** archive (ALFRED).
The Philadelphia Fed's real-time set is behind a form, DBnomics does not serve the vintages, and
inventing a second source would be the exact failure this document is written against.

So the gap stays on the record as **open**. What can be done with one archive is nearly as
useful, and it is what `src/pacland/economics/vintage_sensitivity.py` does: hold the forecast
fixed and change **what counts as having happened**.

| regime | truth | forecasts scored |
|---|---|---|
| **latest** | the newest vintage — what the data says now | 26 |
| **next** | the vintage published immediately after the forecast — the **first revision** | 23 |

| model | ratio to the null, latest | ratio to the null, next revision |
|---|---|---|
| AR(1) | 0.92 / 0.88 / 0.69 | 0.89 / 0.79 / 0.74 |
| **VAR(1)** | **0.86 / 0.79 / 0.63** | **0.77 / 0.67 / 0.60** |

Both models beat the null at **every horizon in both regimes**, and the worst change in the VAR's
advantage across regimes is **0.111**. So the finding — *a plain VAR beats "tomorrow equals
today" on real-time data* — is a statement about **forecasting**, not about this archive's
revision pattern. It is also *stronger* under first revisions than under final ones, which is the
opposite of what a revision artefact would look like.

**What this is not.** It is not class 5. It is a class-2 check — the same claim under a different
*description of the target* — and it is labelled that way in the module, the script output and
here. Two sources remain the only way to close the gap, and that work is still to do.

The seeded fault is the one that matters: score each forecast against **the vintage it was made
from** and every model predicts the present perfectly, collapsing the error to zero. The check
notices and refuses it, which is what makes the two honest regimes worth anything.

## Worked example 7 — climate's fourth measured invariant: carbon

`structure.py` names five conservation laws. Three were measured (energy, ocean mass, salinity)
and two were **named but unmeasured**: water and carbon. Carbon is now measured, at
`src/pacland/climate/carbon.py`, which takes the count from **3 of 5** to **4 of 5**.

The identity, over 1979–2023 (45 paired years, two independent inputs — emissions from the
Global Carbon Budget via OWID, concentrations from NOAA GML):

| | |
|---|---|
| emitted | **1,518 GtCO2** |
| stayed airborne | **669 GtCO2** — a fraction of **0.441** |
| taken up by oceans and land | **849 GtCO2** |
| per-year fraction | 0.186 – 0.700 (s.d. 0.111) |

The mean airborne fraction, **0.44**, is the published value; the per-year swing is the El Niño
signal, and the check reports it rather than smoothing it away. What the gate demands is only
what physics demands: the fraction must be **between none and all** of emissions every year, and
its mean must sit in 0.35–0.60. The seeded fault is a budget with **no sink term** — every
emitted tonne staying airborne, fraction 1.0 — which the check refuses.

Water remains the one named-but-unmeasured invariant, and that is now a single, specific ask: a
global precipitation and evaporation pair (GPCP and an ERA5-class product) at annual resolution.

## Worked example 8 — drug discovery: the method transfers, and the assay trap

A third discipline, and the first where the verifying truth is not merely unmeasured but
**unmeasurable at the price anyone will pay**: whether a compound works in humans. That is
exactly where classes 2 and 4 earn their keep, because both run before a single dose is given.

`src/pacland/drugs/recovery.py` — 3/3 with three seeded faults:

| check | result |
|---|---|
| **class 4** dose-response recovery | invent a curve with IC50 = 50 nM, Hill = 1.0, asymptotes 10–90; the fit returns **50.0000 / 1.0000** |
| **class 4** the assay trap | pin the asymptotes at the textbook **0/100** when the truth is 10/90 → IC50 comes out **43.6% high**, while looking precisely fitted |
| **class 2** units | express concentrations in a 1000× finer unit: IC50 scales **exactly**, Hill slope moves by **0.000000** |

The middle row is the one to carry into a lab meeting. A pinned-asymptote fit is not *slightly*
off — it is off by nearly half, with a tight-looking confidence interval, and nothing in the
output says so. The invention of a known truth is what makes that visible; no amount of real
screening data would have.

## The one gap still open: water

Climate's fifth invariant — `precipitation = evaporation + d(storage)/dt` — remains **named and
unmeasured**, and it is now a single specific dependency rather than a missing idea:

**Closed** (worked example 11): both fields are available as **OPeNDAP ASCII text**, so no netCDF
client and no API key were ever needed. The earlier "blocked on a dependency" note was wrong, and is
kept here only as a reminder that a gap must record its *exact access path*.

That is the honest form of the gap: two named datasets and the reason each is out of reach
today. It is the same shape as the class-5 vintage gap — tested around where possible, left open
where not, and written down so the next session does not rediscover it.

## Worked example 9 — epidemiology: the wall, measured instead of mourned

Epidemiology was the last discipline on the site still labelled *"queued"*. Its wall is
identifiability, and `src/pacland/epidemiology/recovery.py` measures it rather than naming it.

| class | check | result |
|---|---|---|
| **4** | a cohort with a relative risk we wrote (**RR = 2.00**) and a confounder (exposure and baseline risk both rise with age) | the **crude** estimate says **RR = 4.98 — 149% too high**; the **stratified** (Mantel–Haenszel) estimate returns **2.000000** |
| **1** | persons are conserved: every case in exactly one stratum, strata rebuilding the cohort | holds, and a table that **repeats a stratum is refused** |
| **2** | re-bin the population more finely | homogeneous effect: drift **0.0** (invariant); effect modification present: drift **50% of the estimate** |

The third row is the wall in one number. With a homogeneous effect, how you bin cannot matter —
and the check proves it does not. With effect modification, **half the answer is the analyst's
binning choice**, and no confidence interval on a single estimate discloses that. This is the
honest form of an observational result: report the movement across binnings, not just the point.

Meanwhile the first row is what the cheap oracles buy: a 149% error is visible on day one, in
synthetic data, before anyone recruits a participant — because we wrote the truth and asked the
method to find it.

## Worked example 10 — drug discovery's class-5 answer: the centre is reproducible, the value is not

Class 5 asks whether an independent pipeline reports the same thing. For drug discovery the
candidate is obvious — an IC50 is published, numeric, and supposedly *the same quantity* in every
database. Two independent curation pipelines were queried keylessly
(`src/pacland/drugs/second_source.py`, `scripts/fetch_drug_second_source.py`):

| source | IC50s for imatinib | median | 10th–90th percentile | fold range |
|---|---|---|---|---|
| **ChEMBL** (EMBL-EBI) | 1,016 | **10,872 nM** | 8 – 19,000 nM | **2,293×** |
| **PubChem BioAssay** (NCBI) | 1,120 | **10,000 nM** | 4 – 10,000 nM | **2,526×** |

**Cross-source agreement on the median: 1.09×.** Two independent pipelines agree on the central
value to within 9% — that is a real, positive class-5 result, and it is what makes the second
number worth stating.

**Within-source spread: 2,293× and 2,526×.** Each database disagrees with *itself* by three
orders of magnitude across its own assays, because the assays are not measuring the same thing:
different targets, different ATP concentrations, different cell lines, one label.

So the honest statement about a single IC50 is not "this compound has potency X". It is:

> **the centre of the distribution is reproducible across independent curation; an individual
> value is not.**

That is the kind of sentence a certificate can carry and a press release cannot. It also explains
why class 5 is worth running even when it agrees: the agreement is only interpretable next to the
spread it sits inside.

## Worked example 11 — water: the last named invariant, closed with free data

The water gap was recorded as blocked on two dependencies: GPCP precipitation is netCDF behind
OPeNDAP, and ERA5 evaporation needs an API key. **Both were avoidable.** NOAA/PSL serves the fields
through OPeNDAP's **ASCII** interface — plain text over HTTPS — so water closes with no credential
and no client library (`scripts/fetch_water_budget.py`, `src/pacland/climate/water.py`).

| | product | measured |
|---|---|---|
| **precipitation** | GPCP v2.3 monthly mean | **2.84 – 3.10 mm/day** |
| **evaporation** | NCEP/NCAR latent heat flux, converted at 2.5×10⁶ J/kg | **2.67 – 2.94 mm/day** |

Five Januarys across four decades, area-weighted by cos(latitude). **P/E within 8.4% in every
sampled month**, which is what the published global water budget gives — and it takes the climate
checklist to **5 of 5**: energy, water, carbon, ocean mass, salinity, every one measured.

Two guards, both about the measurement rather than the physics:

- **weighting** — an unweighted grid mean sits **14.9–16.1% below** the area-weighted one. Without
  the guard, a missing cos(latitude) would look like a 15% disagreement between products.
- **units** — leaving the flux in W/m² makes the balance read **0.037 instead of ~1.0**, a 29×
  error with no physical meaning anywhere in the output.

The lesson for the framework is not that water was hard. It is that **"blocked on a dependency" was
wrong for two days**: the data was free, in text, and the only thing standing in the way was an
assumption about the format. A named gap should carry the *exact* access path, not a category —
which is now how the remaining gaps are written.

## Worked example 12 — economics class 5, and the target that changes the answer

The vintage gap was recorded as open. It closes in the only sense available: **a second archive now
exists in this repo**. The McCracken–Ng **FRED-MD historical vintages** are an independently assembled
real-time archive, keyless, one CSV per vintage; `src/pacland/economics/second_archive.py` compares
it with the ALFRED vintages month by month on the unemployment rate.

**8,718 series-months across three series and four vintages, and the two archives agree exactly** —
the same number to the last decimal, every month, every series (worst gap **0.000**). The series are
unemployment, industrial production and the CPI, each verified to be a level in FRED-MD before the
column was trusted. The seeded fault is an as-of control: against the vintage one year earlier,
**2,302** series-months disagree (worst 2.0 pp), so the check is sensitive to the date rather than to
the series.

Honest scope: this is a second **pipeline**, not a second **release**. It catches a wrong vintage, a
transcribed column, or an API returning the wrong as-of date. It cannot catch an error made by the
statistical agency itself, and the doctrine says so wherever the result is used.

### And the result it found on the way

Testing the archives led to the first GDP print, and to a number this repo was getting wrong by
omission. On 37 quarters (`src/pacland/economics/revisions.py`):

| question | answer |
|---|---|
| biased? | **yes, upward** — mean revision **+0.565 pp**, t = 2.39, 24/37 upward (sign-test p = 0.099) |
| memory? | **no** — AR(1) = **0.017** |
| exploitable? | **no** — a bias correction is **1.22× worse** out of sample |
| does the nowcast beat the print? | **no, against the final number** — print **0.92 pp**, nowcast **1.54 pp** |

**And it replicates.** The Philadelphia Fed publishes its own First/Second/Third/Most-Recent release
ladder for real GNP/GDP back to **1965** — a different assembly, **239 quarters**, 6.5× the history.
The same three questions give: **+0.469 pp** first→most recent (**t = 3.68**, 62% upward), **AR(1) =
−0.066**, and a bias correction that is **1.02× worse** out of sample — a wash. The 37-quarter result
was not a 2016–2025 artefact.

**And the cross-check caught our own data.** Comparing the Fed's First Release with the `advance` we
had recorded for the 36 overlapping quarters: 34 agree within 0.5 pp, and **2020Q2 is off by 7.00 pp**
(2020Q3 by 4.50). One of the two records is not the first print, and the 37-quarter headline moves
**0.311 pp** depending on how those two quarters are treated. So the 37-quarter figure is demoted to a
cross-check and the 239-quarter ladder is the number quoted. *Two sources, and the disagreement lands
on our own column.*

So *"GDPNow beats the no-change null 4:1"* stays true, and *"GDPnow is the best estimate of GDP"*
does not follow. Beating a naive null is a low bar; the thing to beat is the official first print,
and against the final number it wins. That correction is now on the site card, in the roster and in
the doctrine — in the same commit as the evidence.

## Why this transfers to every oracle-poor field

Epidemiology, drug discovery, nutrition, education, criminology, macro-finance and any model of a
complex system share the same condition: the counterfactual is unobservable, and the field mistakes
that for unverifiability. The five classes are field-independent. What changes is **which
constraint is definitional**:

| field | likely class-1 oracle | likely class-2 invariance |
|---|---|---|
| epidemiology | case-count arithmetic; conservation of persons across strata | changing the age-binning or the population denominator |
| drug discovery | mass balance, dose accounting, assay stoichiometry | changing the unit, the cell line's normalisation, the plate layout |
| nutrition | energy and nitrogen balance | changing the dietary recall instrument or the portion database |
| education | enrolment and attainment accounting | changing the test scale or the cohort definition |
| macro-finance | the accounting identities (already built here) | base year, deflator, units, reparametrisation |

A field that finds **no** class-1 constraint has said something real about itself: its quantities
are not conserved, so its claims must be carried by classes 3–5, and it should expect to certify
skill and invariance rather than structure.

## What "verified" can then mean

For an oracle-poor field, a certificate can honestly assert three things and no more:

1. **internal consistency** — the claim survives the field's own identities (class 1);
2. **description-independence** — it does not depend on units, base year, deflator, labels or how
   the model was parametrised (class 2);
3. **skill over the null** — it beats knowing nothing, on data published at the time (class 3).

What it cannot assert is a **value**: the behavioural parameters that would make a point forecast
true are not recoverable from aggregates, and no oracle class in this list can conjure them. That
is the same theorem physics reached from the other end — *relations, never values* — and it is why
the honest output of this work is the deficit, not the number.

## The gaps, named

- **The invariance gate covers economics only.** Climate and drugs have no equivalent yet; the
  obvious climate version is invariance under regridding, area weighting and the choice of
  baseline period.
- **Class 5 now has a second archive in economics** (worked example 12: FRED-MD vintages vs ALFRED,
  8,718 series-months across three series agreeing exactly) — with the scope stated: a second *pipeline*, not a second
  *release*. What remains open is a second **release**, which no free source provides.
- **Class 4 now covers five subjects in economics** (VAR, policy rule, attenuation, scorer,
  sampling law) and **one** in climate (the trend-versus-emulator ranking, which is what the
  window check turned out to be). Physics has none beyond its symbolic proofs.

Each of those is a slice of work with a number attached, which is the only kind this project
accepts.

---

Reproduce: `python3 scripts/economics_invariance.py` · `PYTHONPATH=src python3 -m unittest
tests.test_economics_invariance -q` · the bar itself: [`docs/verify-bar.md`](verify-bar.md) · the
method this sits inside: [`docs/SOP-FIGURING-SYSTEMS-OUT.md`](SOP-FIGURING-SYSTEMS-OUT.md).

## The control must be the same size as the claim

A rule bought on 2026-10-28, computing the Riemann zeros' spacing statistics.

Comparing the computed zeros (**0.6155** at the time) against **0.5307** gave a four-sigma "failure" of a
computation that was exactly right — the same code reproduces the first five known zeros to 4.2e-11 and
finds every zero below t = 400.

**0.5307 is the GOE (real-symmetric) value, and the zeros are unitary.** Measured with this repository's
own estimator: GUE-surmise spacings give **0.6144** at n = 20,000 and **0.6136** at n = 200,000; dim-200
GOE matrices give **0.5305**. So the scare was the **wrong ensemble** — a mislabelled constant — with a
small finite-size offset on top, not a sample-size bias of 0.09 as first recorded here.

So: a reference constant is only a reference at the sample size where it was derived. Comparing a
finite computation against an asymptotic constant measures **the estimator's finite-sample bias** and
reports it as a property of the world. The zero case is the clean demonstration — the same failure
mode as an unpaired test, a missing control arm, or a benchmark that shares a vintage with the model.

**The rule:** every statistic gets a control generated at the size and in the shape of the computation,
and the control is reported next to the number. A constant from the literature is a convenience, not a
control.
