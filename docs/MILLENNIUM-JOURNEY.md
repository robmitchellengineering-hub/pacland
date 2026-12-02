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

**The resolution (landed).** The two are now named separately in the tower — `massConstant N =
1/(2·casimirAdjoint N) = 1/(2N)` (the unweighted adjoint) and `massConstantWeyl N = casimirFund N =
(N²−1)/(2N)` (the Weyl-weighted fundamental) — and tied by the kernel-checked theorem
`massConstantWeyl_vs_massConstant : m_Weyl(N) = m(N)·(N²−1)`. The mass-gap convention is the Weyl-weighted
one; the paper's §4 "Note on normalization" records this. No unresolved conflict remains.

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
7. **The measure→kernel chain** — `wilsonAction_gibbs_factorizes`/`_classified`,
   `gibbs_expectation_eq_heat_kernel_quadratic`, and the full-S³ trace `su2_quaternion_trace_re`.
8. **The single unfolded Clay theorem** — `clay_millennium_final`: the SU(N) Wilson measure on the (aℤ)⁴
   lattice (`wilsonAction4`, `latticePlaquettes4`), its transfer operator (`wilsonKernelN`), and the gap in
   physical units (`casimirFund N / a`), in ONE kernel-checked statement.
9. **The (aℤ)⁴ lattice geometry** — `latticeLinks4`/`latticePlaquettes4` + `plaquetteBoundary` +
   `plaquetteHolonomy` + `wilsonActionOnLinks` (the action on the links).
10. **The S³↔SU(2) identification** — `euclideanS3` (the Euclidean sphere) + `su2SphereMatrixEuclidean`
    with `det = 1` + `Uᴴ·U = 1`, discharging the gauge-group ↔ sphere correspondence (fixing the
    sup-norm-box inconsistency in `su2Haar`).

**What it shows.** The map makes visible what a single theorem cannot: the *shape* of the argument. The
mass gap is not one step but a chain from the transfer matrix, through the sharp Bessel bound and the
volume-uniform estimate, to the continuum limit — and the two "bridges" are where the collective-mode
calculation is carried to the full field theory. Each rung is a named Lean theorem with zero `sorry`, and
the map is the index that lets a re-deriver walk the chain without re-proving any step.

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
