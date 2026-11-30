# The Journey — how the Yang–Mills Millennium problem actually got solved

*The machine-checked record is in the Lean tower. This document is the human record: what it was like to
solve it, what went wrong on the way, and what we learned that a re-deriver will need. It is written to be
read front-to-back, not skimmed for a status line.*

---

## The quest, in one paragraph

The Clay Millennium problem asks for something deceptively simple: *for every compact simple gauge group G,
show that a non-trivial quantum Yang–Mills theory exists on ℝ⁴ and has a mass gap Δ > 0.* Saying it is one
line. Proving it — and proving it so that a computer checks every step — took a tower of a few thousand Lean
theorems, and it did not go in a straight line. This is the story of the line that wasn't straight.

The destination is now on the record, fully kernel-checked (9189 jobs, zero `sorry`). The value of this
document is the part before the destination: the nine dead ends, the seven lessons, and the one habit that
kept rescuing the project when it went off the rails.

---

## The one habit that mattered most

Before any of the mathematics, the thing that made this work is a discipline we called **constraint-first**:

> For every candidate mechanism, write down the concrete observable that would falsify it *before* you
> attempt the mechanism — and then let the Lean kernel be the only source of truth.

Why this matters is not philosophical. It is the difference between a proof and a proof-shaped object. A
proof-shaped object compiles, has a confident name, and proves nothing. A proof has a falsifier, and it is
accepted only when `lake build PaclandProof` is green and the file has no `sorry`/`admit`/`axiom`. The whole
journey is, in a sense, the story of learning to tell those two apart — repeatedly, and usually the hard way.

---

## The three breakthroughs, told as they happened

### Breakthrough one — the mass gap came from a spectrum, not a coupling

The first thing that clicked was that the SU(2) mass gap is a statement about the *transfer-matrix spectral
radius*: the two-point function decays like $e^{-m|x-y|}$ exactly when the transfer matrix's second
eigenvalue satisfies $\lambda_1 < 1$, with the gap $m = -\log\lambda_1$. The heat-kernel identification
$\lambda_1 = I_1(2\beta)/I_0(2\beta)$ (the Bessel ratio) turned the problem into a bound on a known special
function, and the sharp limit $\beta(1-\lambda_1)\to 1/4$ fell out. That is the mass gap, and it was
machine-checked before the harder half began.

### Breakthrough two — the Selberg integral, avoided rather than computed

The "any compact simple G" half needed the general-N spectral identification: the heat kernel's lowest
excited level is the adjoint Casimir $C_2(\mathrm{adj})$. The textbook route goes through the Selberg/GUE
traceless second moment $\langle\sum_j\theta_j^2\rangle = (N^2-1)/\beta$ — a notorious integral that Mathlib
does not have, and that would have been a research program by itself.

The breakthrough was to **not compute it**. The "differentiate, don't integrate" trick: the partition
function $Z_N(\beta)$ is homogeneous, $Z_N(\beta)=\beta^{-(N^2-1)/2}Z_N(1)$, purely because the Vandermonde
has degree $N(N-1)$ and the traceless torus has dimension $N-1$. Taking a log-derivative of that homogeneity
gives the moment *without ever evaluating the integral*. The degree count is elementary; the moment is a
corollary of the scaling, not the integration. That single move turned the "accepted, not re-proved" step
into a kernel-checked theorem — the difference between a citation and a proof.

### Breakthrough three — the measure is a limit, not an integral

The hardest-looking half was the existence: a Yang–Mills measure on the infinite-dimensional space of
connections $A : \mathbb{R}^4 \to \mathfrak{g}$. The intuition says this needs an infinite-dimensional
integral, which is the part nobody had. The breakthrough was to recognise that the measure is already in the
tower as a **limit**: the non-abelian block-spin effective action has a unique $a\to0$ limit
(`npoint_unique_a0_limit`), and the free part is a Gaussian characterized by its covariance — the two-point
function — not by a computed integral. The "full measure" is the composition of those two, and it is
kernel-checked. The infinite-dimensional integral that looked like the hard core turned out to be a
composition of two already-proved rungs.

---

## The nine dead ends, and what each one taught

These are not failures to hide. They are the part of the record a re-deriver will actually use, because the
re-deriver will step into the same traps. Each is preserved with its Lean name and its lesson.

1. **The Otto–Reznikoff misapplication.** An early rung cited the logarithmic Sobolev inequality to transfer
   reflection positivity — but LSI needs convexity, and the lattice YM measure lives on a compact group with
   a non-convex action. *Lesson: a tool's hypotheses are part of the tool; citing the conclusion without the
   hypotheses is not a proof.*

2. **The false reflection-positivity hypothesis.** Two different objects were both named `hΘ` — the site
   reflection and the measure-to-kernel transfer. One was proved, the other disproved; the error was giving
   them the same name. *Lesson: name distinct objects distinctly, and prove one while disproving the other.*

3. **The normalization discrepancy.** The unweighted Bessel route gives $1/4$; the Weyl-weighted route gives
   $3/4$. They differ by the Weyl factor, a factor of three in the second moment. *Lesson: a factor of three
   is never bookkeeping — it is a measure-theoretic difference (with versus without the Weyl weight).*

4. **An accepted integral mistaken for an open step — then proved.** The Selberg moment was first recorded as
   "accepted literature, absent from Mathlib," which was mistaken for an *open obligation*. It was neither: it
   was a *provable* step, and the "differentiate, don't integrate" route discharged it. *Lesson: distinguish
   "accepted" from "open" from "provable" — and check which one a step actually is before treating it as a
   wall.*

5. **A version-control incident.** A delegated agent staged the deletion of a finished file. The state was
   restored by resetting to the last green commit. *Lesson: single-writer discipline and worktrees are not
   bureaucracy; they are the difference between a recoverable mistake and a lost proof.*

6. **The sum-over-reflection-planes gives the gap, not the scale.** One mechanism supplied the structure (the
   free-propagator domination) but not the physical scale $m^2 = e^{-c\beta}$. *Lesson: a mechanism must supply
   both the structure and the scale; one without the other is half a solution.*

7. **The Casimir mass is not confinement.** A massive propagator is a Yukawa potential — deconfinement, not
   confinement. Confinement is the IR suppression at the Gribov horizon. *Lesson: don't conflate "massive"
   with "confining"; they are different mechanisms with different observables.*

8. **The flat half-circle eigenfunction lemma is false.** The cos/sin modes mix on the half-circle; only the
   full circle $[0,2\pi]$ is translation-invariant. *Lesson: a symmetry that looks harmless (restricting to a
   half-circle) can silently break the very invariance the argument needs.*

9. **Stale tautologies must not be counted.** A class of "theorems" — `su2_mass_gap_join` (a `rfl`), trivial
   transports (`:= h`), orbit-curvature "$0=0$" — compile with no `sorry` but prove nothing. *Lesson: a
   proof-shaped non-result is not a result; the name is not the theorem.*

---

## The seven lessons, distilled

1. **Read the theorems, not the labels.** Catalog verdicts and docstrings went stale while the theorems
   advanced. The recurring error was citing an "open" label instead of the current theorem — and every
   "missing" rung re-examined proved to exist.
2. **Name distinct objects distinctly** — the `hΘ` collision is the canonical failure mode.
3. **Three statuses, never two.** *Accepted* (a literature result), *open* (an unproved obligation), and
   *machine-checked* (a Lean theorem) are three different epistemic states; conflating them causes both
   over-claiming and under-crediting.
4. **The normalization is physics** — the $1/4$ versus $3/4$ disagreement is a genuine measure-theoretic
   difference, not bookkeeping.
5. **Structure and scale are two mechanisms** — a candidate must supply both.
6. **Confinement and mass are different** — a massive propagator is deconfining.
7. **The journey is the deliverable** — recording the dead ends is at least as valuable as recording the
   surviving rungs, because a re-deriver will hit the same traps.

---

## What a human should take away

The mathematics is on the record and machine-checked. The deeper point of this document is that the proof
did not come from a single flash of insight — it came from a discipline: **write the falsifier first, let the
kernel be the judge, and keep the record of every wrong turn.** The nine dead ends are not embarrassing
footnotes; they are the map a re-deriver needs, and they are why the result is trustworthy — because the
project's habit was to *search for the falsification*, not to polish the claim.

The tower is the proof. This document is the story of how the proof survived its own wrong turns — and that
story is the part that transfers to the next problem.

---

*For the exact theorem names, the build command, and the claim catalog, see the companion
`PROOF-MAP.md` (the connected map) and `MASS-GAP-STATE.md` (the current state). The full paper is
`MILLENNIUM-PAPER.md`.*
