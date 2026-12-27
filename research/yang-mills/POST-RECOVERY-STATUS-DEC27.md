# Post-recovery Yang–Mills status · 27 December 2026

Repository reconciliation after recovery of the interrupted H session. This is a read-only source audit of the Yang–Mills mathematics with an added handoff, without a new Lean build.

> **Status 2026-12-27 (later).** The "one remaining physical target" named below — *a cutoff-independent
> δ_G ∈ (0,1) at arbitrarily late admissible horizons* — is now **landed in Lean at strong coupling for
> SU(N)**: see [`SunReplicaTransport.lean`](../../pacland-proof/PaclandProof/QM/SunReplicaTransport.lean)
> (`spectral_gap_of_margin : spectrum ℝ T ⊆ [0,q] ∪ {1}`) and the working paper
> [`docs/YM-MASS-GAP-PAPER.md`](../../docs/YM-MASS-GAP-PAPER.md). The honest split (kernel-checked vs
> paper-argument vs open) is in that paper §5: the transfer-mode extraction, the actual-law
> swap-support, the continuum limit, the weak-coupling trajectory and the general compact group remain
> open or external. Nothing below is superseded by that landing; the caveats about
> `HMachineryAssembly`'s `hH`/`hL`/`hcoer` assumptions and the un-identified reconstructed Hamiltonian
> still hold verbatim.

## Current pins

* Main: [78587a3b](https://github.com/robmitchellengineering-hub/pacland/commit/78587a3b5538936df78e90ef7b62ae543cb7f62a), merged PR #803. GitHub push workflows for tests and Lean report success. The commit reports 9236 green jobs and no sorry.
* This branch before this handoff: [d8805dc5](https://github.com/robmitchellengineering-hub/pacland/commit/d8805dc544dcc7b392cca95d56729ea0b7990860). The 19-page [periodic-source paper](../../docs/YM-Periodic-Source.pdf) and [exact all-G reconciliation](ALL-G-RECONCILIATION.md) remain the current combined research. The 8-page and intermediate PDFs are preserved.
* Selected-phase bridge: a46922f4 on review/ym-selected-wilson-49dbaf96-dec21.
* Parallel Wilson obstruction work: a02914eb on ymm-statement, R36.
* H recovery: [5f205f45](https://github.com/robmitchellengineering-hub/pacland/commit/5f205f451801164f8c4a5e97a24919b5b4eabb94) on research/h-deck-isomorphism-prime-bridge-dec26. The recovered compact-completion proof and verifier are stored there, along with the regular-loop classification and arithmetic forcing. This is a separate representation-theoretic result. The parallel H-family-kernel branch at 5ff8100e specifies a central-lift rank test, still awaiting computation at that pin.

The updated PR list and relevant branch-head checks supplied no newer Yang–Mills proof commit. Work that has not been pushed or otherwise recorded cannot be assessed from this review.

## What changed in main and what the types establish

| PR | Result | Scope |
|---|---|---|
| #800 | Courant–Fischer, Perron–Frobenius, monotone framework, discrete cosine eigenvector | Normalized finite angular transfer and conditional numerical-gap limit |
| #801 | besselI_one_lt_zero | Strict I₀>I₁ for positive argument |
| #802 | heat_transfer_domination_spectral, h_machinery_mass_gap, yang_mills_millennium_conditional | Composable conditional operator comparison and assembly |
| #803 | bessel_tail_tendsto_zero, cos_sum_zero_of_ne | Aliasing tail and discrete orthogonality for the angular limit |

The [PR 784 reverse-audit branch](https://github.com/robmitchellengineering-hub/pacland/blob/cd373640967104ef5912040258862916ab25167a/docs/REVERSE-AUDIT-FINDINGS.md) and PR #783 explicitly corrected the earlier FORCED status. Some main documentation still states completion from before that correction. Read the actual types.

In particular QM/HeatTransferDomination.lean proves the sum of modewise minima. QM/HMachineryAssembly.lean assumes a minimum of total forms as hH, and also assumes hL and hcoer. These statements differ. The minimum of two totals can strictly exceed the sum of the minima. The split-domination repair is already stated in Proposition 7 of the periodic-gap draft. It still needs a common form domain and a comparison for the actual interacting Wilson transfer. The final assembly in QM/YMMillenniumAssembly.lean accepts volumeUniform m_lattice and separately quantifies a finite kernel. Its result contains the thermodynamic numerical gap and Wightman predicates as separate conjuncts. The type does not identify the reconstructed Hamiltonian of the external selected theory with that numerical object.

## One remaining physical target for the selected-phase route

Use the all-G construction and the full word preparations. Keep G, the chosen Wilson hierarchy, phase, physical clock and mixed insertion fixed across the paired readings. The group-dependent bound is enough. The next quantitative task is to produce a cutoff-independent δ_G in (0,1) at arbitrarily late admissible horizons, with the preparation-cover and convergence hypotheses in the periodic-source criterion. See [PERIODIC-SOURCE.md](PERIODIC-SOURCE.md), equation (22), and theorem QM.PeriodicSource.relative. The existing source gives the comparison machinery, including two-sided trial errors and the supremum formula. It does not supply that strictly positive lower bound for the actual four-dimensional interacting measure.

Do not promote the H compact-group independence, the angular Bessel limit, scalar positivity or finite control-group tests to the physical estimate. All-G existence input, interaction-specific decay and the same-actor attachment should appear as separate typed premises and conclusions in the final paper. No requirement for a common positive mass over all simple groups is imposed.
