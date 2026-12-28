# H-machinery bridge inventory — where H constructs both halves into one proof — 28 Dec

The "H machinery" work that bridges the arithmetic/heat gap to the physical Wilson transfer, and the
external existence to the gap. This is the complete map of the "construct both parts together" work.

## 1. The domination route (the H-machinery mass gap) — Lean

Branch `feat/ym-hdom-bridge` (5 ahead / 2 behind main); `origin/main` has #802 (`e3bc14e8`).

- `QM.HeatTransferDomination.heat_transfer_domination_scalar` — scalar core:
  `1 − e^(−t c) ≥ ((1 − e^(−2t/k))/2)·min(k c, 2)` (per-eigenvalue).
- `QM.HeatTransferDomination.heat_transfer_domination_operator` — operator lift: given
  `hH : b·min(k E_C, 2·norm²) ≤ E_H` and `hL : E_L ≤ min(k E_C, 2·norm²)`, conclude `b·E_L ≤ E_H`
  (gauge form dominates arithmetic form by `κ = b(t)`).
- `QM.HeatTransferDomination.heat_transfer_domination_spectral` — the `hH` DISCHARGE: the heat semigroup
  `I − e^(−tC)` dominates `b(t)·min(kC, 2)` via the Casimir eigenbasis (modewise).
- `QM.HMachineryAssembly.h_machinery_mass_gap` — the ASSEMBLY: `hH` (proved) + `hL` (Bourgain–Gamburd,
  CITED) + `hcoer` (Ramanujan Poincaré, CITED) ⟹ `Poincare μ Γ_H (1/(κ·c_q))`, `c_q=(√q−1)²/(q+1)`.
  This is the single statement that the gauge Dirichlet form Γ_H has a positive physical gap.

**Open inputs of the domination route:** `hL` (Bourgain–Gamburd expansion, cited not proved) and `hcoer`
(Ramanujan arithmetic Poincaré, cited not proved). `hH` is discharged by `heat_transfer_domination_spectral`.

## 2. The common-space lift (the Doob-transform bridge) — paper, continuation branch

`research/ym-relative-replica-dec28` → `H-COMMON-SPACE-DEC28.md` (rounds 34–35):

- For a compact slice with normalized symmetric positive transfer kernel `S(x,y)`, top eigenfunction
  `ψ > 0` (normalized in L²(Haar), eigenvalue 1), set `π = ψ² Haar` and `P(x,dy) = S(x,y)ψ(y)/ψ(x) Haar(dy)`.
- Multiplication `U : f ↦ ψ f` is unitary `L²(π) → L²(Haar)`, with `U P = S U`, and
  `<f, (I−P)f>_π = ½ ∫ ψ(x)S(x,y)ψ(y)|f(x)−f(y)|² dx dy`.
- Hence an arithmetic reversible proposal `Q` on `π` with gap `c` and edge measure `J_Q` dominated by
  `J_P/b` yields the actual transfer gap `b·c`.

**Open input:** the EDGE MEASURE DOMINATION `J_Q ≤ J_P/b` (or a form/path comparison — a single-link
proposal on a continuous product slice has singular edge measure, so pointwise domination cannot work).
This is the "physical comparison `D_W ≥ r(a)·U* D_heat U`" from the dependency graph.

## 3. The two-step conditional comparison — paper, continuation branch

`H-TWO-STEP-COMPARISON-DEC28.md` (round 36):

- Stationary reversible Doob chain `P` with invariant `π`; `Q = P²`; `E_P ≤ E_Q ≤ 2E_P`
  (`1−x ≤ 1−x² ≤ 2(1−x)` on `[0,1]`).
- For `R_y` a reversible update on the actual conditional law `ν_y = P(y,·)`, the averaged form
  `D(f) = E_y E_{R_y}(f)` satisfies `D ≤ E_Q ≤ 2E_P`; if `D ≥ γ·Var_π` on the vacuum-orthogonal
  functions, physical gap ≥ γ/2. For a sum of `r` conditional forms, `E_P ≥ D/(2r)`.
- AVOIDS edge-measure domination; permits singular proposals.

**Open input:** the COLLECTIVE COERCIVITY `D ≥ γ·Var_π` (the uniform frame bound on the actual blocked
conditional updates), with physical scaling `γ ≥ 2(1−e^(−aM))`.

## 4. The external-proof integration — the existence half via H

`wt-h-external-proof` worktree → `docs/research/H-EXTERNAL-PROOF-INTEGRATION-DEC28.md` (PR #812); plus
`examples/external_lean/ym/ExportDecl.lean` + `export_ym.py`, `VerifyJoint.lean`. The existence witness
`YangMills.constructed` is the external half; the H integration is the ingestion/registry machinery
(formalpedia dependency edges, typed adapters to H's constraint/observation operations), NOT yet a
proved bridge to the gap.

## 5. The broader H-reconstruction branches (cross-field, NOT the mass-gap bridge)

`feat/h-reconstruction-viz`, `feat/joint-reconstruction`, `feat/mixed-word-reconstruction`,
`feat/operational-reconstruction`, `feat/relational-reconstruction`, `feat/trace-reconstruction`,
`proof/ym-reconstruction`, `feat/rh-reduction-proof`, `feat/heat-transfer-domination`,
`proof/ym-heat-full`, `proof/ym-heat-general`, `proof/ym-heat-kernel-posdef`, plus the H∞/deck work in
`wt-h-sextant`. These are the OPERATOR-level H / motive reconstruction, separate from the mass-gap route.

## How the two halves join (the complete-proof shape)

```
EXISTENCE half:  YangMills.constructed (OpenAI 4.32, 0 sorry) — the SAME actor/Hilbert/vacuum/energy.
GAP half:        h_machinery_mass_gap (hH proved + hL/hcoer cited)  OR  the WordDecay/PhaseGap route.
BRIDGE:          (a) common-space Doob transform U (edge domination J_Q ≤ J_P/b)   [H-COMMON-SPACE]
                 (b) two-step conditional form comparison (collective coercivity D ≥ γ Var)  [H-TWO-STEP]
```

The single remaining mathematical estimate is the same across all routes: the actual interacting
coercivity/edge-domination/collective bound on the physical Wilson measure (the "blocked Wilson
estimate"), now correctly scoped to uniform exponential rate / interior-band extinction — NOT
inverse-square (falsified) and NOT the transport/swap (off the critical path).
