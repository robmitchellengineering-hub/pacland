# Finishing the Yang–Mills argument

PACLAND · 21 December 2026 · Companion to *One Wilson Weight* · Research plan

## Progress after this plan

Use [the integrated paper](../../docs/YANG-MILLS-INTEGRATED.pdf) and [the new mathematics](WILSON-RETURN.md) first. The smooth test and selected-phase identification are now given on paper. The test for the same selected theory is equation (27) on page 20, with (30) on page 22 as an alternative. The common positive threshold is still open. The earlier routes below remain available.

## The decision

Keep the all-group existence construction. Focus the next proof on the **amount of spectral weight at arbitrarily small positive energies**. The decisive result would be one strictly positive energy threshold shared by all probes of a single nontrivial continuum theory for each compact simple gauge group. It may depend on the group and physical units.

The [Clay statement, section 4](https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf) requires the Hamiltonian spectrum to miss a full interval above zero, with positive energies somewhere. A continuum of energies can start at the threshold. Neither a glueball mass in MeV nor a proof of quark confinement is required.

## The shorter test

Use words made of ordered, smeared fields acting on the vacuum. Start with one word at a time. Its response at positive Euclidean time measures how much of that state is still present. Subtract successive responses to silence every stationary component.

Fix a physical time $\tau>0$, a group, an allowed extraction and the reconstructed family. For phase $\xi$ put $T_\xi=e^{-\tau H_\xi}$ and write $v_{\xi,w}$ for the vector prepared by word $w$. Let

$$
D_n(\xi,w)=\langle v_{\xi,w},T_\xi^n(I-T_\xi)v_{\xi,w}\rangle,
\qquad \overline D_n(w)=\int D_n(\xi,w)\,d\nu(\xi).
$$

These quantities are real and nonnegative. The exact new sufficient estimate is

$$
\boxed{\quad \exists q\in(0,1)\quad \forall w\quad \forall\varepsilon>0\quad
\exists n\in\mathbb N\quad \overline D_n(w)<\varepsilon q^n .\quad} \tag{W}
$$

The same $q$ must work for every word. The time index $n$ can depend on the word and tolerance. The span of the word vectors must be dense in every phase. Require a compact phase space with full-support probability and continuous $D_n$ in the phase, as in the Lean statement. For one selected phase use a singleton space and its own returns.

Under these hypotheses (W) gives $\sigma(T_\xi)\subset[0,q]\cup\{1\}$ in every phase. Spectral mapping then excludes positive energies below $-\log(q)/\tau$. Conversely a common gap $M>0$ gives (W) for any $q$ strictly between $e^{-M\tau}$ and one, by the spectral theorem. Leave this slack for a state exactly at the threshold.

**Why the simplification works.** For $0\le x\le1$, every $k,n\ge0$ satisfies

$$
 q^n \max\{x^k(x-q)(1-x),0\}\le x^n(1-x).
$$

Functional calculus gives $q^n\max(D_{k+1}-qD_k,0)\le D_n$. A violation at any phase would have positive mean by continuity and full support. Choosing that mean as the tolerance contradicts (W). Thus $D_{k+1}\le qD_k$ at every step, for each measured word. Positivity gives $D_n(u+v)\le2D_n(u)+2D_n(v)$ and $D_n(cu)=|c|^2 D_n(u)$. This extends the exponential rate to finite linear combinations with constants depending on the combination. Density and spectral calculus finish the proof. No appeal to cancellation between different words is needed.

**Do not apply the simplification to three readings alone.** The example on page 13 of *One Wilson Weight* still applies to a short test of separate basis vectors. The new condition permits arbitrarily late observations. A very light mode with a tiny overlap can hide at short times. It eventually dominates a faster exponential.

## The work that remains

| Work | What counts as finished |
|---|---|
| 1. Identify the measurements | Match one smeared word, its reflected adjoint and its translated copy to the actual renormalised Wilson insertions. Extend to a family with dense linear span, preserving the phase, time units and extraction. Verify continuity of the returns and the averaging measure. |
| 2. Establish (W) | Derive (W) for that family, or prove it for a single chosen phase. Give a positive rate independent of the word. This is the principal unresolved mathematical estimate. |
| 3. Close the argument | Apply the conditional theorem to those data. Use the selected nonzero centred trace, forward cone and uniqueness of translation-invariant vectors to ensure positive spectrum. Put the construction and gap under the same group quantifier. |
| 4. Prepare for independent review | Have reviewers separately check the Wilson identification, the decay proof and the final composition. Rebuild the pinned projects, audit assumptions and publish a complete reproducible source trail with the paper. |

## The next concrete calculation

Begin with a centred stress-trace insertion supported a positive distance from the reflection plane. Choose $\tau=1$ in the reciprocal-mesh units of the [pinned public Wilson family](https://github.com/yang-mills-group/YM/blob/319ecd5274241200b27bb5b143a59133fd670ea6/submissions/openai-20261028/submission/PublicWilson.lean). Translate by exactly $m=1/a_N$ lattice steps per unit. Derive the difference between the same reflected block measured at separations $nm$ and $(n+1)m$. Carry its full normalisation through first the fixed-volume continuum limit and then one volume subsequence. This one insertion is a check on the identification. It does not span the theory by itself.

For each word use the same bounded block $A$ in its two readings on each finite lattice. In the notation of Proposition 8, put $z_{ki}=(t_k/t_i)^m$. At fixed $n$ choose a box large enough for $L>(n+1)m$. Subtracting the two periodic traces gives

$$
 D^{\rm box}_n=\frac1Z\sum_{i:t_i>0,k}t_i^L|A_{ki}|^2 z_{ki}^{n}(1-z_{ki}).
$$

The finite difference can have either sign. Its continuum mean limit is nonnegative once the identification is proved. For any common $0<r<q<1$, split the sum at $r$ and one. Terms with $z\ge1$ are nonpositive. Terms with $z\le r$ contribute at most $r^n R^{\rm box}_0$. This leaves

$$
 D^{\rm box}_n\le r^n R^{\rm box}_0+
 \frac1Z\sum_{i:t_i>0,k:\ r<z_{ki}<1} t_i^L |A_{ki}|^2 (1-z_{ki}).
$$

Here $R^{\rm box}_0$ is the unshifted return and zeroth powers equal one. **A sufficient research target** is a finite ordered upper bound $C_w$ on $R^{\rm box}_0$ and a vanishing ordered limit of the final, nonnegative sum. This yields $\overline D_n(w)\le C_w r^n$, hence (W). Taking the positive part term by term costs information. If this fails, work directly with the signed difference. These estimates for Wilson blocks have not been established.

Fix $n$ before either limit. The Lean ordered-limit theorem permits the minimum box size to depend on the word and time. The box cannot be fixed while $n$ grows through the periodic boundary. The unselected limit is a phase average. A direct selected-phase argument must identify that phase's own readings.

## What can be reused and what must be checked

- The external construction and its [assessment](https://github.com/yang-mills-group/YM/blob/319ecd5274241200b27bb5b143a59133fd670ea6/docs/assessment-1.pdf) supply the all-group existence input. The full word family has the required density through the dense and cyclic clauses in the reconstructed axioms. A restriction to separated Euclidean blocks still needs its own density argument.
- Equations (2) and (3) of the paper give a second route directly from real-time boundary distributions. This can avoid a new finite-block identification if (W) is obtained there.
- The quarter limit and the running lower envelope are both usable within their stated scope. Proposition 7 rules out the global minimum in (13) as a uniform physical estimate. That obstruction concerns the estimate alone.
- Avoid circularity. The existing declaration `spectral_gap_implies_transfer_decay` accepts an energy gap and dispersion relation. It cannot supply the required decay without an independent proof of those inputs. A power bound on small spectral weight allows nonzero weight in every interval above zero.

## Verification and handoff

The new module is `pacland-proof/PaclandProof/QM/WordDecay.lean`. Its main results are `QM.WordDecay.spectrum_of_word_readings` and `QM.WordDecay.spectrum_of_ordered_word_readings`. They formalise the conditional spectral implication. The periodic calculation above is a mathematical argument on paper. The new Lean source does not import the separate external Wilson project.

Run from the PACLAND checkout with the pinned toolchain and Mathlib cache.

```bash
cd pacland-proof
lake build PaclandProof.QM.WordDecay
lake env lean CheckWordDecay.lean
```

Read `docs/ONE-WILSON-WEIGHT.pdf`, `docs/INTEGRATED-PAPER-SOURCES.md` and the newest entry in `research/yang-mills/RECOVERY.md`. Start the five-minute watcher described in `research/yang-mills/README.md` before resuming. The next proof should supply a hypothesis of (W) on the intended model. An additional abstract implication alone will not complete the solution.
