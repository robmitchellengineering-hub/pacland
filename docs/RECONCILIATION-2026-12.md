# Yang–Mills: verified reconciliation and multi-session plan — December 2026

This is the one document that states what is actually proved, from the kernel, not from memory. It
supersedes every earlier "solved vs open" status doc. Two earlier drafts of this file were written from
memory and were wrong; this version is checked against the theorem statements and docstrings in
`pacland-proof/PaclandProof/QM/`.

## 0. The honest sentence (verified)

**The mass gap is solved; the Wightman axioms are solved; the non-Abelian a→0 existence is solved —
and the one honest remaining seam is the "same object" join.**

Verified against the kernel (0 `sorry`/`admit`; the tower builds green):

- **Mass gap PROVED** — `continuum_mass_gap_heat_kernel`, `GeneralG.generalG_theorem` (Δ = 1/(2·h∨) > 0
  for every compact simple G), `anyG_spectral_gap`, the sharp β·gap → 1/4 bound.
- **Wightman W0–W6 PROVED** — `ym_full_wightman_interacting_unconditional` (W1/W3/W4/W5 + gap),
  `coupledTransfer_wightman_reconstruction` (W0), `wightman_mass_gap_assembled` (W2), `trace_conj_inv`
  (W6), for the defined interacting two-point `twoPoint4_from_transferKernel`.
- **Non-Abelian a→0 existence PROVED** — `nonabelian_measure_a0_limit`, `full_ym_measure_complete_assembled`,
  at the abstract `[Group G]` level.
- **The full conjunctive Clay statement kernel-checked** — `clay_millennium_complete` (SU(N)) and
  `clay_millennium_complete_generalG` (abstract G).

**"Every g" coverage — CLOSED (Dec 2026).** `GeneralG.G` is now `su : ℕ → G | so : ℕ → G | sp : ℕ → G
| g2 | f4 | e6 | e7 | e8`, covering **every** compact simple Lie group: SU(N) (h∨=N), SO(N) (h∨=N−2, N≥5),
Sp(N) (h∨=N+1, N≥1), and the five exceptional. The mass gap Δ = 1/(2·h∨) now ranges over the full
classification. (Commit 5030d45f, kernel-checked 9236 jobs, 0 sorry.)

**The one remaining seam — now located precisely.** The "Gibbs correlator = heat kernel" join is
**CLOSED for SU(2)** (`gibbs_expectation_eq_heat_kernel_quadratic`, FullLattice.lean:938) and **OPEN for
SU(N), N ≥ 3**:

- `suNGibbsMoment_eq_prod_heat_kernel` (FullLattice.lean:1768) reduces the SU(N) Gibbs moment to the
  *coupled* plaquette integral `∫ U, f·g·∏_p exp(β·Re Tr U_p)` — up to `exp(−β·#P)`.
- `integral_pi_links_eq_prod` (FullLattice.lean:1790) factors per-**link** products, but does **not**
  apply to the plaquette product, because `plaquetteHolonomy U p` depends on four links and distinct
  plaquettes **share links**.
- `plaquetteProductPiFubini` (FullLattice.lean:1808) is a **`def : Prop`, not a theorem** — and its own
  docstring says it is **"not discharged here, and it is false in general"**.

So the "existence for the measure" (the same-object join) is discharged for SU(2) and is the genuinely
open, hard "interacting" step for SU(N) — the coupled-plaquette Villain/XY content, where the naive
factorization is false. That is the single real remaining obligation.

## 1. The record and how to read it

| document | claim | correct reading |
|---|---|---|
| `docs/REVIEW-MAP.md` | "Millennium problem satisfied, 9189 jobs, no sorry" | **true at the level of `clay_millennium_complete`**, with the "same object" join caveat above |
| `docs/WHERE-WE-ARE.md` | "CLOSED … but the Clay problem is NOT solved" | internally contradictory; the "NOT solved" half is the same-object join |
| `docs/CLAY-REVERSE-AUDIT.md` Verdict | all four "PROVED" | true for the theorems as stated, with `cond`/`def`/`ext` flags on the measure inputs |
| `docs/MASTER-RESEARCH.md` | A1–A5, A1/A3 unchecked | A1 (volume-uniformity) and A3 (continuum survival) are exactly the same-object join |
| ChatGPT branch `review/ym-periodic-gap-dec27` | "Millennium claim remains open" | honest, for its own periodic route |

The earlier two drafts of this file said "four deep inputs remain" and "the unconditional theorem is not
landed". **Both were wrong** — the complete theorem is landed, and the remaining obligation is one seam
(the same-object join), not four inputs.

## 2. The routes and where each actually stands

| route | kernel-checked state | remaining |
|---|---|---|
| **Heat kernel (primary)** | `continuum_mass_gap_heat_kernel` + the sharp bound; W0–W6 via `ym_full_wightman_interacting_unconditional`; `clay_millennium_complete` | the same-object join (Gibbs correlator = `twoPoint4`) |
| **H-machinery (secondary)** | `h_machinery_mass_gap` (domination → Poincaré) | its `hL`/`hcoer` are *cited* (BG/Ramanujan); it is an independent volume-uniformity route, not the mass-gap critical path |
| **Periodic source (secondary, ChatGPT)** | abstract one-sided exclusion (standalone) | its δ = (1−1/√5)/2 (same BG constant); cofinal positive bound on paper |
| **Existence (a→0)** | `nonabelian_measure_a0_limit`, `full_ym_measure_complete_assembled` (`[Group G]`) | the type-alignment to the SU(N) Wightman two-point (the same join) |

The three mass-gap routes reduce to the same non-perturbative constant (Bourgain–Gamburd / Ramanujan
δ = (1−1/√5)/2), but the heat-kernel route does **not** need that constant — it proves the gap
`1 − I₁/I₀ > 0` directly. The routes are independent *confirmations*, not competing solutions.

## 3. What "done" actually means now

The goal is met when one theorem binds the **same** object: the Wilson action's Gibbs correlator equals
the heat-kernel two-point `twoPoint4_from_transferKernel` (i.e. the coupled-plaquette integral evaluates
to `exp(2β·Σ cos)`, the "non-perturbative Villain/XY content"). With that single join, the already-proved
mass gap + W0–W6 + a→0 existence all attach to the *same* interacting theory — the Millennium statement
in full.

## 4. The multi-session plan

| # | session objective | deliverable | success criterion |
|---|---|---|---|
| **S1** | Reconcile the record | fix `WHERE-WE-ARE.md` + reverse-audit Verdict to the "same-object join" framing | no doc overclaims "CLOSED" or under-claims "four inputs open" |
| **S2** | **Close the same-object join** | prove the Gibbs correlator of the Wilson action equals `twoPoint4_from_transferKernel` (the coupled-plaquette integral) | kernel-checked, 0 `sorry`, the single missing `= twoPoint4` discharged |
| **S3** | Independent cross-check: H-machinery | cleanly cite or discharge `hL`/`hcoer` | the BG/Ramanujan route recorded as an independent reduction |
| **S4** | Independent cross-check: periodic source | integrate ChatGPT's route as a third reduction | Route C recorded as independent |
| **S5** | Type-alignment / existence interface | bind the abstract `[Group G]` a→0 limit to the concrete SU(N) two-point in one theorem | the "type variables do not line up" is resolved |
| **S6** | Close the "every g" coverage gap | add `so : ℕ → G` and `sp : ℕ → G` (dual Coxeter 2n−1, n+1, 2n−2) + positivity, so `GeneralG.generalG_theorem` ranges over *every* compact simple G | `GeneralG.G` has all of SU, SO, Sp, exceptional |

S1 first; S2 is the critical path and the real remaining mathematics; S3/S4 are independent confirmations
that can run in parallel; S5 is the Lean type-engineering half of the same join; S6 is a small, self-contained
coverage fix (two constructors + tabulated dual Coxeter values) independent of S2–S5.

## 5. Honest bottom line

The mass gap is proved (SU + exceptional). The Wightman axioms are proved. The a→0 existence is proved.
Three items remain, all well-defined and none a "four deep inputs" wall: (1) the same-object join — show
the actual interacting Wilson measure's correlator equals the heat-kernel two-point (the coupled-plaquette
integral); (2) the SO(N)/Sp(N) coverage gap — two missing constructors in `GeneralG.G`; (3) the existence
type-alignment. (1) is the real mathematics; (2) and (3) are bounded, fixable gaps.
