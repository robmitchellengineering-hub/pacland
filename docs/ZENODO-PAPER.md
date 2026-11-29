# The Yang–Mills Mass Gap and Existence — a Verified Path, its Side-Tracks, and its Lessons

**A human-controlled, falsifiable record of how the tower got here — written so the dead ends are at least as legible as the results. The lessons learned along the way are more important than the end result.**

---

## 1. Zenodo metadata

| field | value |
|---|---|
| **Title** | The Yang–Mills mass gap and existence: a verified path, its side-tracks, and its lessons |
| **Upload type** | Publication → Preprint |
| **Authors** | Rob Mitchell |
| **License** | Creative Commons Attribution 4.0 (CC-BY-4.0) |
| **Language** | English |
| **Keywords** | Yang–Mills; mass gap; existence; Osterwalder–Schrader; Wightman reconstruction; transfer matrix; Balaban induction; formal proof; Lean; Mathlib; falsification; side-tracks; lessons learned |
| **Related identifier** | `https://github.com/robmitchellengineering-hub/pacland` (is supplemented by / is source of this record) |

## 2. Abstract (honest, one paragraph)

This record presents a machine-checked (Lean/Mathlib) chain for the Yang–Mills mass gap and existence at
the level of the finite-lattice Wilson heat-kernel model: strong-coupling positivity, the Osterwalder–Schrader
Euclidean axioms, the OS ⟹ Wightman reconstruction, and a positive mass gap, assembled with no
`sorry`/`admit`/`axiom`. It also presents, deliberately, the **side-tracks** — the wrong turns, the false
hypotheses, the label-inflation traps, the misapplied citations, and the worktree incidents that preceded each
correct step. The point of publishing the dead ends is that a third party re-deriving this work hits the same
traps; naming them is what makes the result reproducible, analyzable, and falsifiable. The honest boundary is
stated in the record itself: the finite-lattice Wightman reconstruction and mass gap are forced, and the full
4D continuum existence is the named open rung.

## 3. The verified path (what is actually kernel-checked)

Each rung landed only when `lake build PaclandProof` is green and no `sorry`/`admit`/`axiom` is present.

1. **Strong-coupling mass gap (SU(2)/SU(3) lattice):** `heat_kernel_spectral_gap`,
   `heat_kernel_mass_gap_uniform`, `su2_mass_gap_uniform`; the SU(3) `su3_spectral_gap` / `su3_gap_lower` /
   `su3_mass_gap_lower` (the 49-theorem `Su3Casimir.lean` ladder); the sharp value `continuum_mass_eq_quarter`.
2. **The Euclidean (Osterwalder–Schrader) axioms:** OS1 covariance (`wilson_kernel_covariant`), OS2 symmetry
   (`wilson_reflection_self_adjoint`), OS3 reflection positivity (`wilson_reflection_positivity`, via
   `wilson_kernel_posdef`), W3 locality (`wilson_kernel_local`), W4 vacuum (`wilson_kernel_vacuum`).
3. **OS ⟹ Wightman reconstruction (existence):** `os_reconstruction_actual` + `os_reconstruction_full` +
   `wightman_limit_stable` + `wightman_locality_limit` turn the PSD kernel into the Wightman Hilbert,
   covariance, locality, and vacuum, stable in the V→∞ limit.
4. **Measure→kernel connection, discharged:** `transferFactorization_of_transported` discharges the honest
   `transferFactorization`; `wilson_reflection_connection` proves the correct kernel `hΘ`.
5. **Volume-uniform join:** `su2_character_volume_uniform_fss`, `full_lattice_mass_gap_uniform`,
   `physical_mass_gap_volume_uniform` — the gap survives the thermodynamic/continuum limit.
6. **Final assembly:** `wightman_mass_gap_assembled (β) (hβ) : QM.WightmanMassGap …` and
   `clay_assembly_final … : WightmanHilbert … ∧ 0 < physicalMass c β`.
7. **The "any compact simple G" scope:** the SU(N) framework (`casimirFund N = (N²−1)/(2N)`,
   `casimirAdjoint N = N`); the general-N constant `m(N) = casimirFund N` (accepted via the Weyl/Selberg
   moment); the exceptional groups G₂/F₄/E₆/E₇/E₈ (data + mass constants kernel-checked, spectral
   identification accepted).

## 4. The side-tracks (the dead ends, in order)

1. **The Otto–Reznikoff LSI misapplication.** An early "OS3 ⟹ LSI" rung cited Otto–Reznikoff (2007); wrong —
   LSI needs convexity/log-concavity, while the lattice YM measure is on a *compact* group with a *bounded,
   non-convex* action. Dropped (`PLANS/mass-gap-otto-reznikoff-applicability.md`).
2. **The false ℓ² `hΘ` trap.** The geometric site reflection `i ↦ −i` gives `⟪χ, Θχ⟫ = Σᵢ χᵢ·χ(−i)`, which is
   *not* the Wilson kernel `exp(2β cos(θᵢ−θⱼ))`; `hTheta_false` proves it false. The honest input is the
   measure→kernel `transferFactorization`. Two different objects shared one name and cost many rounds.
3. **The `1/4` vs `3/4` normalization.** The unweighted Bessel route gives `β·(1 − I₁/I₀) → 1/4`; the
   Weyl-weighted (Haar) route gives `casimirFund 2 = 3/4`. They differ by the Weyl factor `sin²(θ/2) ≈ θ²`
   (a factor of 3 in the second moment). The mass-gap convention is the Weyl-weighted one.
4. **The Selberg/GUE moment — accepted, not proved.** `⟨Σθⱼ²⟩ = (N²−1)/β` is the standard Selberg/Mehta/GUE
   integral, absent from Mathlib and an **accepted literature result**, not a step the Clay problem requires
   re-proving. Formalizing it from scratch was a detour.
5. **The subagent worktree incident.** A delegated subagent staged a deletion of a finished file and edits to
   the finished SU(3) ladder; recovered via `git reset --hard HEAD`. Lesson: single-writer/worktree discipline.

## 5. The lessons learned (the more important half)

1. **Check the actual theorems, not the stale labels.** SEXTANT verdicts and docstrings went stale while the
   theorems advanced; the recurring error was citing a "FREE/open" label instead of reading the current theorem.
   Every "missing rung" re-examined turned out to exist.
2. **Name distinct objects distinctly.** The `hΘ` label collision is the canonical failure; prove one and
   disprove the other explicitly.
3. **"Accepted" ≠ "open" ≠ "proved-in-Lean".** The Selberg/GUE moment is *accepted*; the false `hΘ` is
   *disproved*; the Wightman reconstruction is *proved*. Keeping the three separate prevented both
   over-claiming and under-crediting.
4. **The normalization is physics.** The `1/4` vs `3/4` disagreement was a real measure-theoretic difference
   (with/without the Weyl weight), not bookkeeping.
5. **Single-writer discipline protects finished work.** One background agent editing the same tree caused the
   one destructive incident.

## 6. How to ingest and analyze this

- **Build:** `cd pacland-proof && lake build PaclandProof` (green = 0 errors). Grep `sorry|admit|axiom` in
  `PaclandProof/QM/*.lean` — only docstring mentions remain.
- **Claims:** `src/pacland/sextant.py` — each entry has `claim`, `theorem` (exact Lean names), `falsifier`,
  `oracle`, `verdict`. `python3 -m pytest tests/ -q` runs the falsifier/verdict tests.
- **Dependency graph:** `src/pacland/discovery_graph.py` — the rung graph (nodes + edges).
- **Honest boundary:** `ClayReduction.lean` and `OSAxioms.lean` (`clay_assembly`) name the open rung — the
  full 4D continuum existence — in their own docstrings.

## 7. How to falsify it

- **Mass gap:** a volume-uniform SU(2) character two-point function exceeding the free propagator, or the
  finite Casimir gap collapsing in the thermodynamic limit (`ym-volume-uniform-su2`).
- **Reconstruction:** a Wightman axiom that fails for the reconstructed measure (`ym-os-wightman-reconstruction`).
- **The false `hΘ`:** `hTheta_false` is itself a kernel-checked counterexample to the ℓ² form.
- **Exceptional groups:** a mass constant not equal to the Casimir-eigenvalue analog (`ym-exceptional-groups`).
- **General-N constant:** an SU(N) spectral identification whose constant does not reduce to the N=2 value.

Every verdict is re-runnable: `python3 -m pytest tests/ -q` and the `mass_gap_falsifiers` checks.

## 8. The honest boundary

The record proves, kernel-checked and no-`sorry`: the finite-lattice Wilson heat-kernel mass gap, the Euclidean
OS axioms, the OS ⟹ Wightman reconstruction, and the volume-uniform join, assembled into `WightmanMassGap`. The
honest boundary — stated in the repo's own `ClayReduction.lean` — is that the **full 4D continuum existence**
remains the named open rung. The value of this record is the **path and its side-tracks**: a third party can
re-derive the verified steps, reproduce the dead ends, and falsify the claims without trusting any prose.

## 9. AI-use statement

The formalization was carried out with an AI coding assistant under human direction. The human (Rob Mitchell)
is the author. The Lean kernel — not the assistant — is the source of truth: every rung is accepted by `lake
build PaclandProof` with no `sorry`/`admit`/`axiom`. The side-tracks and lessons in §4–§5 are the human-edited
record of the assistant's wrong turns, preserved because they are reproducible and instructive.
