# Yang–Mills review map

Start with [The quietest excitation](YANG-MILLS-INTEGRATED.pdf) and its [source guide](INTEGRATED-PAPER-SOURCES.md). Pages 13–17 connect smooth Wilson tests to the selected phase. Theorem 14 on pages 19–20 and Corollary 16 on page 23 are conditional. The exact outstanding estimate is (27). Pages 40–45 compare both cubes at the larger period’s coupling. Follow (51) through (54) on the same two finite paths. Pages 46–50 compare the blank matrix on a common cover and isolate the period-independent reference. Check (56) at the adjoint, (57) against glides and (59) with original coupling projections and reevaluated flat terms. On pages 51–52 verify both atlas identities, the common input and bookings, the anchored early budget and (62). Equation (47) still leaves the collective contribution. The earlier [One Wilson Weight](ONE-WILSON-WEIGHT.pdf) and seven-page technical companion remain available. References below to their equation numbers keep their original meaning.

For pages 53–58, compare both atlas identities on an open set, check the factor −1/2 in (64) and the temporary cutoff in (65), then track the sign of Song.sequence into (66). The length in (67) counts repeated positions. Inspect torus_moment, reset_projection, flat_cluster and cluster_price in the audit. Their Lean hypotheses do not include the external construction. The paper gives that application. The remaining period comparison and collective estimate are open.

PACLAND now proves a conditional spectral criterion in Lean. The common strict bound on the reconstructed Wilson theory is open. This review follows the connected construction from the gauge group and the finite law to the generator of time translations.

## Start here

1. Read [The gap between two ticks](MILLENNIUM-PAPER.pdf). Page 1 tests the original finite-gap inference. Pages 3–4 prove the criterion. Page 5 identifies the proposed use of the external fields. Page 6 proves a finite witness theorem for real-time translates. Equation (6) on page 7 is the open bound.
2. Read [the connected proof map](PROOF-MAP.md) for the actual objects at each transition, including the earlier Selberg, FSS, transfer, RG, OS and Wightman work. Use [the reverse audit](CLAY-REVERSE-AUDIT.md) for 49 exact declarations and dependencies.
3. Read [the application specification](RECONSTRUCTION-SINGLE-THEOREM.md) and the latest [recovery entry](../research/yang-mills/RECOVERY.md). Follow the [checkpoint procedure](../research/yang-mills/README.md) when resuming work.

## How to check the claim

Start with [an arbitrary compact simple gauge group](PROOF-MAP.md#which-results-cover-every-g). Fix one extraction, phase family, family of words and physical time for this group. At each transition ask which probability measure, observable, time evolution and limiting procedure the theorem uses. Follow any equality or comparison to the next theorem. A valid chain can span many files and even a published external argument. Each change of object needs a mathematical justification.

The [external assessment](https://github.com/yang-mills-group/YM/blob/319ecd5274241200b27bb5b143a59133fd670ea6/docs/assessment-1.pdf) supports an existence construction. Its scope excludes a mass gap and uniqueness across extractions. The paper takes this as external evidence. The older local capstones use different model predicates. The new phase result concerns the spectrum of the operators supplied to it.

## Start with the combined theorem

Read the type of `QM.CosineTests.spectrum_of_boundary_readings` in the [audit](CLAY-REVERSE-AUDIT.md). It takes the unselected boundary data, spectral representations, translated tests, moment and continuity identities, and a strict inequality. It returns an inclusion for every supplied phase. The type makes it possible to check each proposed external input separately. The Lean 4.35 PACLAND check does not import the separate Lean 4.32 Wilson project.

Read the final rows of the audit for the ordered band theorem, the direct three-time estimate (32), the inverse-square estimate (33), the integrated row comparison and the direct band estimate (43)–(44). The [source guide](INTEGRATED-PAPER-SOURCES.md) separates the use of the external construction and the operator arguments from the checked implications. Pages 30–31 specify the fixed choice of faithful representation and the scope of the local variance estimate.

## Reproduction

Use the pinned Lean toolchain in `pacland-proof/lean-toolchain`. Run from the repository root.

```bash
cd pacland-proof
lake exe cache get
lake build PaclandProof.QM.CosineTests PaclandProof.QM.KernelDirichlet PaclandProof.QM.StrictScaling PaclandProof.QM.WilsonEstimate
lake env lean CheckPaper.lean
lake env lean CheckWilsonReturns.lean
lake env lean CheckWilsonEstimate.lean
cd ..
PYTHONPATH=src python3 -m pacland.clay_reverse_audit --paper > /tmp/pacland-ym-audit.md
diff -u docs/CLAY-REVERSE-AUDIT.md /tmp/pacland-ym-audit.md
PYTHONPATH=src python3 -m pacland.sextant ym-millennium
python3 scripts/build_sextant_claims.py
PYTHONPATH=src python3 -m pytest -q tests/test_yang_mills_audit.py tests/test_yang_mills_checkpoint.py tests/test_research_frontier.py tests/test_site_index.py
python3 scripts/build_paper_pdf.py
```

The PDF build uses Tectonic. For the wider inventory, build the entire library with `lake build PaclandProof` inside `pacland-proof`, then run `PYTHONPATH=src python3 -m pacland.sextant --reverse-audit` from the root. An incomplete build or missing declaration must be investigated. Never label an incomplete run green.

[Pre-review map and historic theorem index](https://github.com/robmitchellengineering-hub/pacland/blob/53f0753d6a7848ffb4e9f5fe20fe5a397ccc7dfb/docs/REVIEW-MAP.md) · [current research log](../research/yang-mills/RECOVERY.md)

## What the automated checks cover

The recovery tests exercise explicit file selection, branch protection, timed copies, overdue status and verification of an authorised remote ref in a disposable Git repository. The audit tests exercise missing declarations, unexpected axioms, failed Lean runs and the open Sextant verdict. Neither test suite supplies a hypothesis of the phase theorem. See the latest recovery entry for the actual runs and their scope.
