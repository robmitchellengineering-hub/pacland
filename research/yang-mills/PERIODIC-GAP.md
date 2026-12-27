# PACLAND Yang–Mills integration, 27 December 2026

> **Status 2026-12-27 (later).** The physical inequality this note left open is now **landed in Lean at
> strong coupling for SU(N)**: the periodic-source criterion closes in
> [`SunReplicaTransport.lean`](../../pacland-proof/PaclandProof/QM/SunReplicaTransport.lean)
> (`spectral_gap_of_margin`), with the honest split in
> [`docs/YM-MASS-GAP-PAPER.md`](../../docs/YM-MASS-GAP-PAPER.md) §5. "The implication is checked" below
> is now joined by a checked transport from the covariance bound to `spectrum ⊆ [0,q]∪{1}`; the full
> continuum inequality remains open.

Read [the eight-page paper source](../../docs/YM-Periodic-Gap.tex) with [the new Lean module](../../pacland-proof/PaclandProof/QM/PeriodicGap.lean). The implication is checked. The physical inequality is open.

## Source order for the next session

1. The [65-page selected-phase manuscript](https://github.com/robmitchellengineering-hub/pacland/blob/a46922f4e12c5f1dd30d227b6fdb65dee105d6a4/docs/YANG-MILLS-INTEGRATED.pdf), [source guide](https://github.com/robmitchellengineering-hub/pacland/blob/a46922f4e12c5f1dd30d227b6fdb65dee105d6a4/docs/INTEGRATED-PAPER-SOURCES.md) and [recovery record](https://github.com/robmitchellengineering-hub/pacland/blob/a46922f4e12c5f1dd30d227b6fdb65dee105d6a4/research/yang-mills/RECOVERY.md) include work absent from the main branch. Read (16)–(27), (40)–(44) and the limit-order counterexample after (71). Preserve mesh, volume, then preparation limits. Keep a single external construction witness. Extend placement to mixed terms before taking differences. The phase attachment is a paper argument in this project.
2. [Main at 78587a3b](https://github.com/robmitchellengineering-hub/pacland/tree/78587a3b5538936df78e90ef7b62ae543cb7f62a) includes PRs 799–803. PR 799 withdraws the antitone argument of the earlier final draft. The external [JointExistence](https://github.com/yang-mills-group/OpenAI-YM-20261028/blob/main/ChallengeSpec.lean) provides a hierarchy and a phase mixture. It does not assert convergence of spectral gaps. Use returns instead. The angular limit is treated separately in Proposition 6.
3. [R36 on ymm-statement](https://github.com/robmitchellengineering-hub/pacland/blob/a02914eb3e285bbd2030d7385c92ef2efcb699af/pacland-proof/PaclandProof/QM/RgPushforward.lean) separates a symbolic lift from Gibbs integration. [PR 784](https://github.com/robmitchellengineering-hub/pacland/pull/784) predates the later lifts. In PR 802 the conclusion of heat_transfer_domination_spectral puts min inside the sum, while h_machinery_mass_gap assumes a minimum of the sums. Use Proposition 7 and split_domination. The thermodynamic object at WightmanAxiomsFull.lean lines 182–184 stores a sequence and its bound. It does not instantiate the selected time generator.

## What would close this route

Fix the same mixed Wilson insertion A for all five readings. On the exact periodic law use the operators C and D of Proposition 2. Prove equation (2) with one common q below one and arbitrarily small additive error eventually for each preparation. Equivalently, on the continuum space it suffices to derive (9) with a fixed compact remainder. An estimate restricted to finitely many isolated vectors does not suffice.

A concrete next test is to derive an estimate for the quadratic forms on an increasing dense sequence of finite word spans. Keep all mixed entries. Write X and Y as Gram matrices of C and D after the ordered limits. For fixed q, a negative direction of (1+q)^2 Y − (1−q)^2 X refutes that q. For a positive proof, control the Schur complement after adding each new word, with q independent of span size. If the previous block P is singular, the cross column b must be in its range and the new diagonal must be at least b* P⁺ b. Retain the null space. Alternatively bound the defect of (9) by a fixed compact form approximable in operator norm by finite-rank forms. The word-specific constant in (8) has no such control yet. No finite collection of numerical successes implies either estimate.

## Replay from the repository root

```sh
(cd pacland-proof && lake env lean PaclandProof/QM/PeriodicGap.lean)
OPENBLAS_NUM_THREADS=1 python3 research/yang-mills/check_periodic_gap.py
(cd docs && pdflatex -halt-on-error YM-Periodic-Gap.tex && pdflatex -halt-on-error YM-Periodic-Gap.tex)
```

The standalone Lean check used Lean 4.35.0 with the cached Mathlib revision 56a00585. The five axiom reports list propext, Classical.choice and Quot.sound. The new file imports Mathlib directly and is not added to the main aggregate import. No full tower or external build is claimed. Exact matrix checks, floating point checks and negative controls are described on page 8. The compact-error theorem is analytical.
