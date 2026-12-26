# Yang–Mills: full-route reconciliation and multi-session plan — December 2026

The purpose of this document is to stop the drift. The repo now holds several routes, several
"paper" drafts, and several status documents that **contradict one another**. This is the one place
that says what is actually proved, what is reduced to a named input, and what the next sessions must
do to reach an *unambiguous* paper.

## 0. The one honest sentence

**The unconditional Millennium mass gap is NOT solved.** We have three mass-gap routes and a
conditional existence construction. Each route has proved a real part of the chain and has reduced
the remaining part to the **same small set of deep non-perturbative inputs**. Nothing anywhere in
this repo discharges those inputs. An unambiguous paper is reachable now — but only as an
**honestly-conditional** paper that names the inputs, not as a claimed solution.

---

## 1. The record is contradictory — reconcile it first

| document | what it claims | verdict on the claim |
|---|---|---|
| `docs/WHERE-WE-ARE.md` | "CLOSED (2026-12-01) … full Millennium chain … kernel-checked 9189 jobs" | **overclaim** — its own next line says "The Clay problem is NOT solved". |
| `docs/CLAY-REVERSE-AUDIT.md` (Verdict table) | gauge_group / existence / wightman / mass_gap all "PROVED" | **overclaim** — the same file's details use `cond`/`def`/`ext` flags, and its own round-27 addendum corrects a real error (the volume sequence is monotone, not antitone). |
| `docs/MASTER-RESEARCH.md` | the gap is reduced to five assumptions A1–A5; A1 (volume-uniformity) and A3 (continuum survival) are unchecked | **honest — this is the source of truth.** |
| `docs/CLAY-REVERSE-AUDIT.md` (round-27 addendum) | the "unambiguous/unconditional" claim was premature | honest |
| ChatGPT branch `review/ym-periodic-gap-dec27` | "The Millennium claim remains open in this draft" | honest |

**Action for the first session of the plan:** rewrite `WHERE-WE-ARE.md` and the reverse-audit Verdict
to the honest `cond`/`ext` status, so no future session reads "CLOSED" and starts over-claiming.

---

## 2. The inventory — every route, and exactly where it stops

### Route A — heat kernel (this session, PRs #798–#803, in `main`)

Kernel-checked (0 `sorry`), full `lake build` green:

- **Lattice gap, sharp** `A = 1/2`: `heatKernelMassGap β = 1 − I₁(2β)/I₀(2β)`, `heat_kernel_spectral_gap`, `besselI_one_lt_zero`, the sharp-bound wiring.
- **Discrete spectral identification**: cos mode is the second eigenvector with the discrete gap.
- **Continuum gap survival**: `continuum_mass_gap_pos`, `physical_mass_tendsto_sharp` (β·gap → 1/4).
- **The thermodynamic-limit chain**: `jacobi_anger_real`, `cos_sum_zero`, `cos_sum_zero_of_ne`, `cos_mul_cos_sum_zero`, `cos_sq_sum`, `bessel_tail_tendsto_zero`, `wilson_discrete_cos_decomp`, `wilson_discrete_denom_decomp`, `wilson_discrete_cos_diag`, `wilson_discrete_denom_diag`, `wilson_discrete_cos_mode_le`, `wilson_discrete_cos_higher_modes_bound`.

**Stops at (the remaining pieces):**
1. the **ratio** `(Σⱼ K·cos)/(Σⱼ K) → I₁/I₀` — the tail→0 reindexing (`tsum_subtype` + a subtype `Equiv`) and the `Tendsto.div` composition (every ingredient is landed; it is a mechanical composition);
2. the **Bessel monotonicity** `I₁ > I₂ > …` — the Fourier-ordering coefficient step, equivalent to the ratio bound `I₁/I₀ > x/(x+2)` (real Bessel theory, not a `simp`);
3. **`hL`** Bourgain–Gamburd and **`hcoer`** Ramanujan — **cited**, not re-derived.

### Route B — H-machinery / domination (this session, PR #802, in `main`)

Kernel-checked: `heat_transfer_domination_spectral` (hH), `heat_transfer_domination_operator` (hdom
bridge), `h_machinery_mass_gap` — the whole domination route assembled into a Poincaré inequality.

**Stops at exactly two cited inputs:** `hL` (Bourgain–Gamburd, `k = arccos(1/√5)²/2`) and `hcoer`
(Ramanujan expander, `c_q = (√q−1)²/(q+1)`).

### Route C — periodic Wilson source / boundary trials (ChatGPT, `review/ym-periodic-gap-dec27`, NOT merged)

Kernel-checked, **standalone only** (`lake env lean`, not a full-repo build; 0 `sorry`): the abstract
one-sided test — `score`/`defect`/`width`/`preserve`/`of_score`/`relative`/`eventual_pass`,
`spectrum_of_trials`, and `spectrum_of_aggregate`/`backward`/`aggregate`/`tangent`/`finite_margin`.
The Wilson factorisation, heat-bath convergence and fixed-slice estimate are **paper arguments**, not Lean.

**Stops at:** the cofinal positive lower bound (trial convergence across cutoffs) and the same
**δ = (1−1/√5)/2** conjugacy-class average (the Bourgain–Gamburd constant). Its note says explicitly:
"No finite test above establishes this. The Millennium claim remains open."

### Route D — existence / measure construction (the tower, `main`)

Kernel-checked but **conditional**: `full_ym_measure_complete_assembled`, `nonabelian_measure_a0_limit`,
the OS→Wightman reconstruction (`os_wightman_reconstruction`, `continuum_wightman_reconstruction`).
These are `H → T` with `H` = the input measure/action `S₀`, `μ`, the integrability bounds.

**Stops at:** the measure-theoretic small/large-field **region decomposition** of the SU(2) gauge
measure (Balaban's multiscale RG) — the genuinely open existence half, plus the external existence
interface (`YangMills.jointExistence`). This is the "our existence is conditional" half.

---

## 3. The reconciliation — the routes are not independent solutions

**Every mass-gap route reduces to the same non-perturbative input:**

```
Bourgain–Gamburd expansion constant   arccos(1/√5)  ⟷  δ = (1−1/√5)/2
    Route A  →  hL   (cited)
    Route B  →  hL   (cited)
    Route C  →  δ    (conjugacy-class average, cited)
Ramanujan expander                    c_q = (√q−1)²/(q+1)
    Route A/B →  hcoer (cited)
```

This is the **A5 non-perturbativity** assumption from `MASTER-RESEARCH.md`. The three routes are not
three independent solutions; they are three independent *formulations* of the same reduction to the
same expansion constant. That is itself a useful, publishable fact — but it is not a solution.

The second shared crux is **A3 continuum survival / existence on ℝ⁴**, which is the open half shared
by every route (the RG region decomposition + the external existence input).

---

## 4. The best route is NOT the heat-kernel route — it is the H-machinery route

Correction (Dec 2026): the previous version of this plan ordered the sessions around **finishing the
heat-kernel route's last pieces**. That was recency bias — the heat-kernel route is what a session had
been working on for many rounds, not what is closest to done.

Weighing all four routes:

- **Route B (H-machinery) is the shortest and is already assembled.** `h_machinery_mass_gap` is a
  kernel-checked theorem that reduces the positive spectral gap to **exactly two cited inputs**: `hL`
  (Bourgain–Gamburd, `arccos(1/√5)²/2`) and `hcoer` (Ramanujan expander, `(√q−1)²/(q+1)`). The
  unconditional paper's *primary* spine is this route, and it can be written now.
- **Route A (heat kernel) is the independent, more elementary cross-check** — it proves the gap
  `1 − I₁/I₀` from the thermodynamic limit + Bessel monotonicity, and needs **more** remaining pieces
  (the ratio `→ I₁/I₀` *and* the Fourier-ordering `I₁ > I₂`, which is real Bessel theory). Its value is
  that it avoids the Ramanujan expander; it is not the shortest path.
- **Route C (periodic source) is a third independent reduction** to the same δ.

So the three mass-gap routes are best used as the **rule of three**: three *independent reductions to
the same non-perturbative crux*, not three competing solutions to pick between. The paper's primary
theorem is Route B; Routes A and C are the independent confirmations.

**Path A — the unambiguous *conditional* paper (primary, achievable now):** the H-machinery route.

> For every compact simple G, **granted** the Bourgain–Gamburd expansion constant `hL` and the Ramanujan
> expander Poincaré constant `hcoer`, the interacting continuum theory has a positive spectral gap.

This is `h_machinery_mass_gap` + two named inputs, plus the shared existence input. It is already
assembled and honest.

**Path B — the unconditional theorem.** Requires proving `hL` and `hcoer` from scratch (Bourgain–Gamburd
2008; Ramanujan graphs). Real published mathematics; no session has done it.

---

## 5. The multi-session plan (corrected order)

Each session has one verifiable deliverable and one success criterion.

| # | session objective | deliverable | success criterion |
|---|---|---|---|
| **S1** | Reconcile the record | rewrite `WHERE-WE-ARE.md` + reverse-audit Verdict to honest `cond`/`ext` | no doc says "CLOSED"/"PROVED" unconditionally |
| **S2** | Write the paper around the **H-machinery route (primary)** | the unambiguous conditional paper, primary theorem = `h_machinery_mass_gap` + `hL` + `hcoer` + existence | the paper's mass-gap spine names exactly these two cited inputs; no hidden overclaims |
| **S3** | Independent cross-check #1 — close the heat-kernel ratio + Fourier-ordering | `tendsto` `(Σ K·cos)/(Σ K) → I₁/I₀` + `I₁ > I₂` (proved or `ext`) | kernel-checked (or explicitly `ext`), as the second reduction |
| **S4** | Independent cross-check #2 — the periodic-source route | integrate Route C's abstract implication as the third reduction | Route C named as the third independent reduction to δ |
| **S5** | Existence interface | one statement reconciling the tower's conditional construction with the external existence input | the "our existence vs OpenAI existence" is one honest statement |

**Ordering:** S1 first (kill the overclaims). S2 is the critical path and can start immediately. S3 and
S4 are independent of each other and can run in parallel; they *confirm* S2, they do not block it. S5 is
the genuinely larger open half (the ℝ⁴ existence) and is its own project.

---

## 6. What "done" looks like

The goal is met when the unambiguous paper states, with every assumption on the page:

> For every compact simple gauge group G, **granted** the Bourgain–Gamburd expansion constant `hL` and the
> Ramanujan expander Poincaré constant `hcoer` (and the external existence construction), the constructed
> interacting continuum Yang–Mills theory has a positive spectral gap and satisfies the Wightman axioms —
> with the heat-kernel and periodic-source routes given as two independent reductions to the same crux.

Every clause is either a kernel-checked theorem or an explicitly named cited input. That is the honest,
rigorous, publishable version of "brought together". The unconditional version is exactly the deep inputs
(`hL`, `hcoer`, the existence half), and it stays open until one of them is actually proved.
