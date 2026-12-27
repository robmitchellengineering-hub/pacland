# A machine-checked strong-coupling spectral gap for the coupled SU(N) Wilson transfer operator

**Zenodo deposit — PACLAND Yang–Mills mass-gap proof arm**

This deposit contains the working paper, the Lean 4 (Mathlib) formalization, and the supporting
research notes for the result described in the paper `docs/YM-MASS-GAP-PAPER.md`.

## What is claimed

On a finite periodic lattice at strong coupling `0 < |β| < log(15/14)/(4N)`, the normalized coupled
SU(N) Wilson transfer operator has an **absolute spectral gap** `δ_G = 1 − q ∈ (0,1)`, where
`q = 15(1 − e^(−4N|β|))`. The proof is a two-copy replica cancellation bound on the covariance of
bounded slice observables, assembled end-to-end in Lean:

```
covariance bound  →  strict margin  →  periodic-source score-pass  →  spectrum ℝ T ⊆ [0,q] ∪ {1}
```

Every link of this transport chain is a closed Lean theorem with **no `sorry`/`admit`/`axiom`** beyond
`propext`, `Classical.choice` and `Quot.sound` (verified by `#print axioms`).

## What is NOT claimed

This is **not** a solution of the full Clay Yang–Mills existence-and-mass-gap Millennium Problem. The
honest accounting is in the paper §5:

- **Kernel-checked:** the entire transport chain from the covariance bound to `spectrum ⊆ [0,q] ∪ {1}`.
- **Paper argument (next formalization targets):** the swap-support on the *actual* coupled SU(N) law,
  the marked-chain connection probability, and the transfer-mode extraction `(λ/λ₀)^d`.
- **Open / external:** the continuum limit, the weak-coupling trajectory (`q → 15`), the
  Osterwalder–Schrader reconstruction, and the general compact simple group.

## Reproduction

```bash
git clone https://github.com/robmitchellengineering-hub/pacland
cd pacland && git checkout research/ym-sun-replica-dec27
cd pacland-proof
export PATH="$HOME/.elan/bin:$PATH"
lake build PaclandProof.QM.SunReplicaTransport   # 9069 jobs, 0 sorry
lake env lean PaclandProof/QM/SunReplicaTransport.lean   # prints #print axioms for the endpoint
```

The endpoint theorem is `QM.SunReplica.spectral_gap_of_margin : spectrum ℝ T ⊆ Set.Icc 0 q ∪ {1}`.

## Contents

- `docs/YM-MASS-GAP-PAPER.md` — the paper (main text).
- `pacland-proof/PaclandProof/QM/SunReplicaGap.lean` — δ_G, the replica constants, the transport.
- `pacland-proof/PaclandProof/QM/SunReplicaActual.lean` — the measure-theoretic covariance assembly.
- `pacland-proof/PaclandProof/QM/SunReplicaTransport.lean` — the replica → periodic-source hookup + the spectral-gap endpoint.
- `pacland-proof/PaclandProof/QM/PeriodicSource.lean` — the score identity, `eventual_pass`, `spectrum_of_trials`, the concrete reduction (equation 22).
- `pacland-proof/PaclandProof/QM/PeriodicTail.lean`, `PeriodicGap.lean` — `Steps`, `curvature`, `reading`, the aggregate spectral theorem.
- `pacland-proof/PaclandProof/QM/FullLattice.lean`, `SuNMassGapGroup.lean`, `UnitaryGroupCompact.lean`, `YMCoupledTwoPoint.lean` — the lattice definitions, the trace bound, the normalized Haar measure.
- `research/yang-mills/*.md` — the research notes (the strong-coupling argument, the periodic-source instructions, the reconciliation and status audits).
- `research/yang-mills/sun_replica_check.py`, `check_periodic_source.py` — the exact finite checks.

See `MANIFEST.md` for the complete file list and provenance (branch `research/ym-sun-replica-dec27`).
