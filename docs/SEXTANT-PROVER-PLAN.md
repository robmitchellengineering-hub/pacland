# SEXTANT Prover Plan — the Curry–Howard theorem-proving loop

> **The one core concept.** Every AI proof system that has actually solved mathematics in the last
> few years — AlphaProof, FunSearch, LeanDojo, the Liquid Tensor experiment, the PFR project — is the
> same machine wearing different clothes. They all rest on a single truth: **a proposition is a type,
> and a proof of it is a program of that type** (the Curry–Howard correspondence). Its operational
> consequence is what does the work: *checking a proof is mechanical type-checking*, done by a tiny
> trusted kernel, independent of how the proof was found. So "solving mathematics" decomposes into
> **generate candidate proof-terms → kernel-check → keep only the survivors → search**.
>
> This plan is how SEXTANT becomes that machine, complete — not as a greenfield build, but as the
> finishing of a loop the repo already half-runs.

---

## 1. SEXTANT is already this system (the honest map)

The repo already implements the core concept in five places. The plan does not redo these; it
*completes* them. The mapping from the Curry–Howard component to the code that already exists:

| Curry–Howard component | what it is | where it lives today |
|---|---|---|
| **proposition = type** | the claim to inhabit | `sextant.py` CATALOG (claim + `theorem` name) and the `PaclandProof.*` Lean files |
| **proof = program (term)** | the `.lean` that inhabits the type | `pacland-proof/PaclandProof/**/*.lean` (no `sorry`/`axiom`) |
| **generator** | writes candidate proof terms | `lean_churn.generate_lean` (LLM, `proof_models` two tiers) |
| **verifier (kernel)** | decides accept/reject, for free | `lean_churn.kernel_check` → `lake env lean` |
| **feedback** | error → next attempt | the `{failure}` slot in `lean_churn`'s prompt |
| **oracles** (the IRREDUCIBLE class) | simulate / lattice / exact | `phantom` (Stim/Quimb), `kernel` (Numba lattice), sympy validators |
| **verdict + tier** | where the claim sits, how far the proof goes | FORCED/FREE/IMPOSSIBLE/IRREDUCIBLE; identity/lemma/chain/conditional/result |
| **knowledge store** | the single schema the kernel writes into | node-schema in `docs/SEXTANT-KNOWLEDGE-ARCHITECTURE.md` |

**The honest gap:** `lean_churn.py` is a *linear retry loop* — one candidate at a time, greedy on
the kernel error, local model then a single frontier fallback. That is generate→verify, but it is
**not search**. The gains in AlphaProof come from the layer between "verify" and "solved": a
**search over the proof tree** whose reward is kernel-acceptance, plus **type-directed generation**.
This plan closes exactly that gap, and nothing more.

---

## 2. The architecture to build

### 2.1 A first-class `Goal` (the type to inhabit)

Today the goal lives as free text in the CATALOG and as a `theorem` name. Make it a type:

```python
# src/pacland/goal.py  (new)
@dataclass(frozen=True)
class Goal:
    name: str                 # e.g. "ym-heat-kernel-mass-gap"
    statement: str            # the math statement, plain text
    lean_type: str            # the exact Prop/statement to #check
    namespace: str            # PaclandProof.QM.* etc.
    tier: str                 # identity|lemma|chain|conditional|result
    verdict: str              # FORCED|FREE|IMPOSSIBLE|IRREDUCIBLE
    hypotheses: tuple[str, ...]  # the open X for conditional tiers
    falsifier: str            # what would refute it
    proof: str | None         # the kernel-checked theorem name once inhabited
```

The CATALOG becomes a *view over* `Goal` records (same rule as the knowledge schema: **one writer
per field** — the kernel writes `proof`; the falsifiers write the IRREDUCIBLE evidence; the engine
writes the `hypotheses`). No field is typed by hand twice.

**Acceptance:** `python -m pacland.sextant --list` emits `Goal` records; `sextant.py` CATALOG is
generated from them with a drift test (`tests/test_goal_drift.py`), so the two can never disagree.

### 2.2 Type-directed generation (the generator reads the type)

`generate_lean` currently receives a prose `theorem` and an optional error tail. Change it so the
model is handed, verbatim, what it must inhabit:

- the **exact statement** (`#check`-ed, so no ambiguity about the goal type), and
- the **available lemmas** — a retrieval set over `pacland-proof` + mathlib + physlib + StatsMLlib +
  TauCeti (import-first, per AGENTS.md), ordered by closeness to the current error.

This is the single highest-leverage change: the model's job stops being "write a proof from prose"
and becomes "compose the inhabitants it is already given", which is what the churn loop's existing
wins (`cauchySeq_tendsto_of_complete` → ε-N) already do by hand.

- `src/pacland/retrieval.py` (new): index lemma names + statements (reuse the `lean_scrape.py`
  output as the source corpus), return the top-k by embedding or by name/type overlap.
- `generate_lean` gains `goal: Goal, lemmas: list[str]` and emits **N samples per node**, not one.

### 2.3 The kernel as a service (the verifier is the writer of truth)

`kernel_check` already writes a temp `.lean` and runs `lake env lean`. Promote it to a `Kernel`
with three properties the search layer needs:

1. **Structured diagnostics, not a 2500-char tail.** Parse the error into `(position, missingLemma,
   tactic)`. The missing-lemma name is the retrieval query for the next attempt — this turns every
   rejection into a *directed* next move instead of a raw error string.
2. **Batch + cache.** Run `lake env lean` over many candidates in one process; memoize
   `(hash(lean)) → verdict` so the search never re-checks the same term twice.
3. **The invariant stays absolute:** the kernel is the *only* writer of `proof`/`state=proved`.
   A `Goal.proof` is never set by the model, the search, or a human — only by a green `lake build`.

**Acceptance:** `kernel_check` returns a typed `Verdict(ok, position, missing, tactic)`; a mutation
test proves the kernel rejects `sorry`/`axiom`/`native_decide` (it already does — lock it with a
test so it can never regress).

### 2.4 Search over the proof tree (the missing layer)

This is the center of the plan. Nodes = partial proofs (goal + tactic state); edges = one proof step
(one lemma application, one `rw`, one tactic); the leaf reward is kernel-acceptance (1) or rejection
(0), and the *goal state* (remaining subgoals) is the value signal. Build in three rungs, each a
working, testable unit before the next:

- **Rung 1 — best-first beam search** (`src/pacland/proof_search.py`). Deterministic, no learned
  components, easy to reason about. Expand the beam with the top-k generator samples; score a node
  by "kernel progress" (fewer open subgoals / the kernel's own `remainingGoals`), tie-break by
  kernel-acceptance. This already beats the linear loop because a stuck branch is abandoned for a
  sibling instead of being retried five times in place.
- **Rung 2 — MCTS with kernel reward** (the AlphaProof shape). The value of a node is the
  fraction of kernel-valid descendants found by rollouts; `proof_models` local tier is the rollout
  policy. The paid frontier model stays the *last-resort* sampler, exactly as today, so cost is
  bounded.
- **Rung 3 — learned value/policy** (optional, only if Rung 2's wall is *provably* the policy
  quality). A small value head trained on `(goal state, error vector) → did-it-terminate-in-kernel`.
  This is gated: no RL model is allowed to write a `proof`; it only *ranks candidates* — the kernel
  stays the sole truth-writer.

The "error as signal" rule threads all three: a rejection naming `matrix.det` should retrieve the
AGENTS.md known fix (`rw [Matrix.det_succ_row_zero]`, `Fin.succAbove`, `norm_num`, `ring`) and feed
it as the next candidate's context. Walls become moves, per the repo's four-wall discipline.

### 2.5 The self-improvement ratchet (proofs teach the next proof)

Every search run must write back two things into the node-schema:

- a **proved sub-lemma** (now importable by later goals), and
- a **rejection record** (the missing-lemma / `simp`-gap that blocked it).

This is the existing SOP ratchet (`open question → hit a wall → classify → fix → kernel-check →
persist the gotcha → repeat`) made automatic. The rejection records become the retrieval corpus for
2.2, so the prover gets *faster on the next goal the way it got faster by hand this session* — the
`Fin.succAbove` and `Measure.toSphere` lessons are the prototype of what this layer persists.

### 2.6 The prover's own claims go through the same bar

The engine must apply the repo's verification discipline to itself:

- A `Goal.proof` is a claim only if `lake build` is green and there is **no `sorry`/`axiom`** (the
  invariant, enforced by a test, not by convention).
- An IRREDUCIBLE verdict still requires the **falsifier to have run and survived**, and the tier
  must be `identity`/`lemma`/`chain`/`conditional`/`result` *derived* from `proof`+`state` (never
  asserted) — the knowledge-schema rule.
- "Sextant proved X" is subject to the **Rule of Three** where the statement is computational: the
  kernel check is one arm; the falsifier and the sympy/lattice oracle are the others.

---

## 3. Phased roadmap

| phase | deliverable | acceptance (a command that can fail) |
|---|---|---|
| **P0** | `Goal` type + CATALOG-as-view + drift test | `python -m pacland.sextant --list` emits Goal records; `python -m unittest tests.test_goal_drift` green |
| **P1** | `Kernel` with structured `Verdict` + batching/caching + the no-`sorry` mutation test | `kernel_check` returns typed diagnostics; the mutation test catches an injected `sorry` |
| **P2** | `retrieval.py` + type-directed `generate_lean` (N samples, lemma context) | a held-out lemma in `pacland-proof` is rediscovered from a blank goal more often with retrieval than without (the recall gate, ≥ 3 seeds) |
| **P3** | Rung 1 beam search | on the *already-proved* goals (regression suite), beam search reaches a green `lake build` in fewer kernel calls than the linear churn loop |
| **P4** | Rung 2 MCTS + ratchet write-back (sub-lemmas + rejection records) | MCTS solves a goal the linear loop cannot within the same kernel budget; the run emits nodes, not just prose |
| **P5** | Rung 3 learned value head (gated) | enabled only if P4 shows the *policy* — not the kernel budget — is the wall |
| **M3** | the north star: a *new* uniform analytic bound, proposed by the search and kernel-checked | a `Goal` with `tier=result`, `proof` set by the kernel, and a falsifier that survived — the bound-discovery loop from `SEXTANT-ROADMAP.md` running on this engine |

Each phase is one PR (the repo's one-discipline rule): this is all **core spine** work (`src/pacland/`
prover + `pacland-proof/`), on `main` via PR — not an expansion discipline.

---

## 4. The four-wall map of the prover itself

| wall | the prover's version | the move (use it, don't report it) |
|---|---|---|
| **intractable** | proof search explodes | type-directed generation + retrieval + curriculum shrink the branch factor; beam/MCTS bound the search |
| **unmeasurable** | no ground truth for "is the conjecture even true" | the **deficit** — record the open hypotheses, leave the tier `conditional`; the honest answer is the outstanding-obligation list |
| **underdetermined** | many proofs inhabit one type | **proof irrelevance**: any kernel-valid term wins; the search returns one witness, not "the" proof |
| **undecidable** | the statement is beyond Lean's logic | the tier says it: `conditional` (H open) or `IRREDUCIBLE` (computable, no closed form) — a verdict, not a wall |

---

## 5. The one-liner

SEXTANT already *reads* the truth (the kernel, the catalog, the tiers). This plan makes it
**search for the proof** — and the whole thing is the same sentence that connects every Lean
breakthrough of the last few years:

> **A proposition is a type, a proof is a program, and a proof-checker is a compiler — so hard
> mathematics becomes search with a perfect, free oracle.**

The repo already has the compiler (`pacland-proof`). This plan is the search.
