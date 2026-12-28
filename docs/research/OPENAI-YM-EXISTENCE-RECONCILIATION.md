# OpenAI YM existence source — inventory, replay, and reconciliation (PR #812)

28 December 2026 · continuation of research/h-external-proof-integration-dec28 · source located and pinned

## 1. Source inventory (the local OpenAI existence checkout)

| field | value |
|---|---|
| path | `/Users/mac/Documents/ym-openai/submissions/openai-20261028/submission/` |
| git | commit `319ecd5` (repo present, clean-tree tarball extraction) |
| project | `ym_core` (lakefile.toml `name`) |
| Lean | `leanprover/lean4:v4.32.0` (installed via elan, preserved) |
| Mathlib | `81a5d257c8e410db227a6665ed08f64fea08e997` |
| license | Apache-2.0 (`LICENSE`), attributions in `NOTICE` / `THIRD_PARTY.md` |
| checksums | `SOURCES.sha256` (996 KB) |
| upstream | `github.com/yang-mills-group/OpenAI-YM-20261028` |
| other deps | Cli, LeanSearchClient, Qq, aesop, batteries, importGraph, mathlib, plausible, proofwidgets |

Build targets (from lakefile.toml): `WilsonReference` (root `Challenge`), `WilsonConstruction`
(roots `PublicView, WilsonBridge, HierarchyBridge, TraceBridge, ContactSpec, ContactBridge,
Construction, Solution, ConcreteSU2`).

## 2. The exact theorems (extracted from source, not paraphrased)

**`Solution.lean`** — the public target:
```lean
theorem YangMills.jointExistence : YangMills.JointExistence := by
  intro g hg
  obtain ⟨C,_,_,reg,orders⟩ := YangMills.constructed.{0,0} g hg 1 zero_lt_one
  refine ⟨YangMills.wilsonFamily C,reg,fun p hp => ?_⟩
  ...
```

**`ChallengeSpec.lean:186`** — the target type:
```lean
def JointExistence : Prop := ∀ g : GaugeGroup, g.IsSimple → ∃ C : WilsonFamily g,
  WilsonRegularity C ∧ ∀ p : ℕ → ℕ, StrictMono p → ∃ q : ℕ → ℕ, StrictMono q ∧
    ∃ T : Hierarchy C, T.Properties (p ∘ q)
```

**`Construction.lean`** — the construction witness `YangMills.constructed`:
```lean
theorem constructed (g : GaugeGroup) (hg : g.IsSimple) (b : ℝ) (hb : 0 < b) :
    ∃ C : YM.Family g.core, C.path.levels.clock.kernel.penalty = b ∧ C.Makes ∧
      WilsonRegularity (wilsonFamily C) ∧
      ∀ p : Extraction.Order, ∃ (q : Extraction.Order) (S : Table C.book)
        (F : Final C (p.refine q) S) (L : EveryPhase.Almanac F)
        (Q : Reader F.sector.derivatives F.sector.turns F.room.kernel.spin)
        (M : Contacts.Devices F.sector.derivatives) (X : Climb.Scaling S),
        (hierarchy F Q).Properties (p.refine q).per ∧ (hierarchy F Q).Contacts ∧ ...
        Headline.Reconstruction F L ∧ Headline.SeparatedOPE F Q ∧
        Headline.NestedOPE F Q ∧ Headline.TraceExclusions.{u,v} F ∧ ...
```

The `JointExistence` package is: **Wilson regularity + subsequential Wightman hierarchy with
W0/W1/W3/W4/W5, all-orders separated OPE, and the non-freeness trace test.** The README states
verbatim: *"A positive mass gap, general exclusion of continuous-mass generalized free fields and
all-orders MS-bar matching are outside its scope."*

## 3. The reconciliation — existence (OpenAI) vs mass gap (PACLAND)

The two towers prove **different halves** of the Clay problem, and the honest state is that the
**same interacting continuum theory is not yet identified by proved correspondence** (gate D open).

```text
OpenAI  YangMills.jointExistence  →  EXISTENCE: Wightman reconstruction W0/W1/W3/W4/W5, OPE,
                                     non-freeness.  NO mass gap (W2) — explicitly out of scope.
PACLAND tower (PR #811)           →  MASS-GAP MECHANISM: finite-dim spectral gap, running
                                     coupling, a→0 limit.  Wightman reconstruction is the S³
                                     collective-mode two-point — a DIFFERENT theory.
```

The five PACLAND mass-gap routes, reconciled against the actual existence witnesses:

| route (Lean) | proves (finite-dim) | reconciled against the OpenAI witness? |
|---|---|---|
| transfer-matrix diamond `MassGapDiamond.lean` | gap ⟺ clustering ⟺ contraction ⟺ tension | no — operates on a transfer operator, not the OpenAI `Hierarchy T` |
| gradient flow `GradientFlow.lean` | `m = C·Λ`, `m>0 ⟺ m/Λ>0`, beta-function exponent | no — asymptotic-freedom input, not the OpenAI family |
| Coulomb/Gribov `MassGapDiamond.lean` | non-commutativity → IR suppression → σ_Coul>0 | no — Faddeev–Popov horizon, not the OpenAI measure |
| heat-kernel/Bessel `Bessel.lean` `BesselIntegral.lean` | SU(2) heat-kernel gap `(1/2−1/π)e^{−cβ}` | no — S³ collective-mode, the OpenAI `g` is a general simple group |
| FSS Gaussian domination `FSSGaussianDomination.lean` | reflection positivity → FSS → volume-uniform bound | no — SU(2) character FSS, not the OpenAI Wightman fields |

**The reconciliation result: none of the five routes is a proved bridge to the OpenAI existence
witnesses.** Each is a finite-dimensional mechanism on its own model; the OpenAI theorem supplies a
different (general-group, Wightman) object. The mass-gap accounting (MASS-GAP-ACCOUNTING.md) already
collapses the PACLAND transports to one open root — the radius bound `ρ ≤ e^{−A·e^{−(12π²/11)β}}` —
and that root is *not* discharged by `YangMills.jointExistence` (which has no mass-gap content).

## 4. What is actually discharged by this session (gates A–F)

- **A (source located + replayed):** located and pinned (§1); independent `lake build` of the YM
  targets + `VerifyJoint.lean` replay is the running/recorded step.
- **B (exact declarations + closure):** `jointExistence` and `constructed` statements extracted
  verbatim (§2); axiom/dependency closure requires the Lean exporter (next step, not yet run).
- **C (five routes reconciled):** done above — all five fail to bridge to the existence witnesses.
- **D (same interacting theory by proved correspondence):** **OPEN** — no proved bridge exists.
- **E (final unconditional theorem vs Clay):** **OPEN** — mass gap (W2) is outside the OpenAI scope
  and reduced-but-open in PACLAND.
- **F (proof map / certificates / paper agree):** **NOT DONE** — the towers are not yet joined.

This is the honest ledger, not a claim that the Clay problem is solved by either tower.

## 5. Reproducible commands (for the next session / completion of gate B)

```sh
# 1. independent replay (running; ~9,484 files)
cd /Users/mac/Documents/ym-openai/submissions/openai-20261028/submission
export PATH="$HOME/.elan/bin:$PATH"
lake build WilsonReference WilsonConstruction

# 2. kernel audit + axiom closure (after build reaches Construction)
lake env lean -j1 -DmaxHeartbeats=0 -DmaxRecDepth=4096 VerifyJoint.lean

# 3. declaration export → manifest → import (the Lean exporter, gate B)
cd /Users/mac/Documents/DeepSeek/wt-h-external-proof
PYTHONPATH=src python3 examples/external_lean/ym/export_ym.py \
    /Users/mac/Documents/ym-openai/submissions/openai-20261028/submission --out ym_manifest.json

# 4. import the manifest into Sextant
PYTHONPATH=src python3 -c 'from pacland.proof_import import import_manifest; import json; print(import_manifest(json.load(open("ym_manifest.json"))))'
```

The exporter (`examples/external_lean/ym/ExportDecl.lean`) is the actual Lean 4.32 environment
exporter — `Expr.foldConsts` for direct type/value constant dependencies and `collectAxioms` for the
transitive axiom closure, no regex. Its metaprogram is syntax-checked (`Nat.add_comm` → type + 5 deps
+ empty axiom set). The full run awaits `lake build` reaching `Construction`.
