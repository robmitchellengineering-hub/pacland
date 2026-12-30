# Sextant — H · complexity · arithmetic-cohomology handoff

29 December 2026 · branch `research/h-sextant-integration-dec28` · 175 Sextant claims (152 FORCED, 9 FREE, 6 IMPOSSIBLE, 8 IRREDUCIBLE).

> **How to use this file.** It is the *current, single* technical handoff for a research session
> without local execution access. Every statement points at an exact file/function/claim. "Real" means
> code/theorem/certificate exists and (where claimed) is replayed or kernel-checked; "referenced" means
> it is named in a doc but not implemented. Do not promote a reference to an implementation.

---

## 1. Executive summary

PACLAND/Sextant now holds three *separately-verified* bodies of machinery that have not yet been
combined:

1. **H reconstruction** — an operational reconstruction/discovery stack (`src/pacland/h_*.py`) that
   recovers hidden structure from incomplete observations, plus a prime-2/odd-prime tensor stabiliser
   and a tetrahedral-incidence / Eisenstein / S4 cross-shadow geometry.
2. **Golden Gates + arithmetic reciprocity** — the norm-5 gate `1+2i`, the mod-20 quartic law, the
   multi-prime 4q/8q law, and the prime-observation reconstruction (`src/pacland/h_primes/`).
3. **Algebraic complexity** — the VP≠VNP "rank → distance" hub-inequality lower-bound certificate
   (`src/pacland/complexity.py`), **algebraic** complexity only (never asserted as P≠NP).

The cross-cutting theme is a **compatibility/reconstruction obstruction**: pairwise-consistent
observations can still fail to have a common underlying object (the three-prime `672 → 240` result).
Whether the existing Golden-Gate / H machinery can *discover* the missing compatibility condition —
rather than having it supplied — is the central open question this handoff is meant to tee up.

**Honest boundaries (do not collapse):**

- Universal H identification (level C) is **OPEN**. The two `IMPOSSIBLE` claims (`bridge-object`,
  `h-linear-deck`) record that boundary.
- The 198-dim algebra is the stabiliser of H's *cubic observation*, **not** an identification of H.
- **VP≠VNP (algebraic) does not imply P≠NP (Boolean).** Kept separate.
- OpenAI YM existence (`YangMills.jointExistence`): **existence only**, mass gap out of scope.
- OpenAI **weak BSD**: the rank statement `ord_{s=1} L = rank` only, **not** full BSD (the leading
  coefficient / regulator / Tamagawa / Sha formula).
- Finite simple-group results are kept separate from strong approximation.

---

## 2. Capability inventory (machine-readable graph alongside)

The full graph is `docs/research/SEXTANT-CAPABILITY-DEPENDENCY-GRAPH.json` (27 nodes, 20 edges).

The 16 registry capabilities (`docs/research/H-CAPABILITY-REGISTRY.md`) plus the newer engines:

| # | capability | module | status |
|---|---|---|---|
| 1 | constraint discovery | `h_constraint_compiler`, `h_uncertain_measurement` | implemented, tested |
| 2 | nonlinear discovery | `h_discovery_pipeline`, `h_circuits` | replay-backed |
| 3 | spectral + moment reconstruction | `h_spectral_reconstruction`, `h_spectral_ambiguity` | implemented, tested |
| 4 | mixed-word operator reconstruction | `h_word_reconstruction`, `h_operator_pipeline` | implemented, tested |
| 5 | algebra closure + multiplication | `h_algebra_closure`, `h_algebra_relations` | implemented |
| 6 | marked transports + rep alignment | `h_marked_transport`, `h_cyclic_transport` | implemented |
| 7 | distinguishing-word discovery | `h_distinguishing_word` | implemented |
| 8 | active measurement | `h_active_measurement`, `h_uncertain_measurement` | implemented |
| 9 | Golden Gates + arithmetic reciprocity | `h_gate` | replay-backed (`h-gate-mod20`, `h-multi-prime-gates`) |
| 10 | CM arithmetic + joint order certificates | `h_cm_joint_certificate` | tested (10 scripts) |
| 11 | ERH-dependent primality | `h_erh_miller*` | conditional-on-ERH |
| 12 | cyclic coordinate reconstruction | `h_cyclic_coordinates` | implemented |
| 13 | joint modular coordinates | `h_joint_coordinates` | implemented |
| 14 | cyclic shadow alignment | `h_cyclic_alignment`, `h_cyclic_active` | implemented (89,439 controls) |
| 15 | symbolic ambiguity | `h_cyclic_symbolic` | implemented |
| 16 | integral lattice / cohomology / multi-shadow | `operational_reconstruction`, `h_reconstruction` | replay-backed |
| 17 | H∞ interface | `h_infinity` | replay-backed |
| 18 | tensor stabiliser | `h_tensor_stabilizer`, `h_stabilizer` | replay-backed (`h-tensor-stabilizer`, `h-stabilizer-lie`) |
| 19 | binary (prime-2) obstruction | `h_stabilizer.binary_obstruction` | replay-backed (`h-binary-obstruction`, `h-binary-dependency`) |
| 20 | tetrahedral incidence recovery | `h_incidence` | replay-backed (`h-incidence-recovery`, `h-rank-function`) |
| 21 | cross-shadow S4 transport | `h_cross_align` | replay-backed (`h-cross-align-s4`) |
| 22 | Eisenstein / quadratic-ring recovery | `h_quadratic` | replay-backed (`h-eisenstein-recovery`) |
| 23 | matched-object distinctiveness | `h_controls` | replay-backed (`h-distinctiveness`) |
| 24 | unified discovery router | `h_observe` | replay-backed (`h-unified-router`) |
| 25 | prime observations (compatibility) | `h_primes` | replay-backed (9 claims) |
| 26 | complexity VP≠VNP | `complexity` | replay-backed (`rank-lower`) |
| 27 | Yang–Mills tower | `pacland-proof/PaclandProof/QM` | kernel-checked Lean (60 `ym-*` claims) |

**Status key** (same as the registry): *implemented* = module + API · *tested* = regression script ·
*replay-backed* = Sextant claim green · *formally-verified* = Lean · *outstanding* = not done.

---

## 3. Golden Gates (complete technical extract)

**Definition of a gate.** A golden gate is an element `g = a + bi` of norm `q = a² + b²` in the
Gaussian-integer / quaternionic projective group. The four H primes and their gates
(`src/pacland/h_gate.py::GATES`):

```python
GATES = {5: (1, 2), 13: (3, 2), 17: (4, 1), 29: (5, 2)}   # g = a+bi, norm q
```

**Projective order.** `h_gate.gate(p, q=5)` computes the projective order of `g` mod a prime `p`:
eigenvalue ratio `r = (a+bi)²/q`, exponent `n = p−1` (split, `p≡1 mod 4`) or `p+1` (inert), modulus
`(8 if a even else 4)·q`. See `GOLDEN-GATE-MOD20.md`, `MULTI-PRIME-GATES.md`.

**Proof status (precise, from audit):**
- **mod-20 law (q=5, norm-5): PROVED** (fifth roots of unity), Gröbner-replayed + 1227 primes.
  Complete for the *quartic symbol only*, NOT the full projective order.
- **4q/8q multi-prime law: computational only, NOT Lean-verified.** q=5→20, 13→52, 29→116 (odd a);
  17→136 (even a, "2-adically exceptional"). Framed as biquadratic reciprocity (conductor 4q/8q,
  π≡±1 mod (1+i)³); verified through p≤800 (and holdout ≤1500, 0 conflicts). **No in-repo proof for
  13/17/29** — the mechanism is "classical and cited, not novel", and the Lean/cyclotomic instance is
  an outstanding formalisation step.
- **Lucas–Artin density ~59.25%: EMPIRICAL, conditional on GRH** (Stephens 1969). Reproduced
  62.03%/62.8%/60.5% at 10³/5·10³/2·10⁴. (Note: the "GRH Lean-verified" citation is itself hedged —
  the ALPOGE-LEDGER marks its 41 statements "Lean-verified, **semantic gap pending**".)
- **Primality certificates:** single-gate = sound + incomplete (1034/1228 primes <10⁴); 4-gate joint
  (lcm order bound) = sound + complete over <10⁴ (1228/1228, 0 composites); as a filter it has
  pseudoprimes <10⁶ ({5:112, 13:11, 17:3, 29:0}).

**Disambiguation.** `sextant.py` has **no** golden-gate claim; its `golden-*` claims
(`golden-field-splitting`, `golden-ratio-period`, `frobenius-linking`, `legendre-linking`) are the
golden **field/ratio** Q(√5) quadratic-reciprocity theorems (kernel-checked, `NumberGeometry`) — a
different object. The golden-gate claims live in `h_reconstruction.py` (`h-gate-mod20`,
`h-multi-prime-gates`, …).

**What Golden Gates can and cannot do (the key question, confirmed by audit).** `h_gate` is a
**fixed arithmetic law**, not a discovery/optimisation engine. It has **no** construction algorithm
(gates hardcoded), **no** selection/optimisation, **no** composition (in the A subsystem), and **no**
information/entropy measurement. Its only "search" is one brute-force scan (`verify_h_gate_blind.py`
m∈2..800) that finds *which modulus* works, not *what kind* of condition. `gate()` self-labels
`scope="fixed move a+bi, model calculation only"` — it is a **check**, and **cannot discover a missing
compatibility condition**: the condition must be **supplied** (postulated) and then verified within
the fixed law. This is the direct answer to the prime-obstruction question: gates will not
automatically resolve (29,31,37)/(67,71,73); a new condition must be hypothesised first.

---

## 4. VP≠VNP / algebraic complexity — CORRECTED (audit finding)

**Critical correction.** There is **no proof of VP≠VNP, no Lean formalisation of it, and no cited
source** in this repository. "VP≠VNP" appears only as a *label* on `src/pacland/complexity.py`, which
points at theorem names — `Paper.lem_hubs`, `Paper.def_spectral`, `Paper.lem_balanced`,
`Paper.lem_fkl_perm`, `Paper.thm_alt` — that **do not exist anywhere in the repo** (no `Paper`
namespace, no definitions, no source paper, no arXiv id; repo-wide grep for `lem_hubs`/`def_spectral`
returns only the Python references, zero definitions).

**What actually exists** (`src/pacland/complexity.py`, 281 lines, read in full) is a **numerical
geometric tensor-rank lower-bound certificate**, not a proof:
- `L = Σ dist(u,v)·log2(dim)` — exact length of a product-of-wires tensor (`wire_length`).
- "Hub inequality": rank ≤ r across partition `(I1,I2)` ⟹ `L ≤ wire-to-hub cost + dist(hubs)·log2(r)`
  for every hub placement (`hub_cost`, `min_hub_bound` — scipy BFGS multi-start).
- Contrapositive → certified lower bound on `log2(rank)`, binary-searched (`certified_log_rank`).
- `complexity_deficit = actual − cert` (how much the certificate doesn't pin down).
- Sufficient side: `tn_backend` MPS (`mps_bond_dimension`).

It is **valid only in the "flat" (Euclidean) case** and **never reaches the permanent** — the bridge
`certified_rank ≤ circuit_size(PERM)` is a comment only (`:206-222`), resting on the unimplemented
`lem_balanced`/`lem_fkl_perm`.

**No P≠NP / SAT / Boolean-complexity content exists** (one incidental "NP-hard" in an unrelated doc).
"Valiant" in this repo = Leslie Valiant's **PAC learning/evolvability** (and the VVS product name),
**not** algebraic complexity. No permanent, determinant-vs-permanent, padded matrices, GCT, or border
rank anywhere.

**Registry defect to fix.** The claims `rank-lower`, `complexity-deficit`, `entanglement-deficit`
(`src/pacland/sextant.py:95-118`) carry verdict **"FORCED"** (= "kernel-checked" per `sextant.py:4`)
but their only oracle is the scipy simulation — there is no Lean/kernel oracle, and the cited theorem
does not exist. **The verdict is misapplied** and should be downgraded (e.g. to FREE/numerical) until
a real `lem_hubs` theorem exists. (This is flagged, not silently changed here.)

**Bottom line for the research session:** do **not** build on a "VP≠VNP result" — there is none in
this repo. The only real, honest content is the flat-metric wire-product rank certificate, which is a
*non-over-claiming* numerical bound (the tests verify `cert ≤ actual`), not a lower-bound proof of the
permanent's rank.

---

## 5. Prime observations — the three-prime compatibility obstruction

Implementation: `src/pacland/h_primes/`; replay `scripts/h-reconstruction/verify_prime_observations.py`.
Full prose: `docs/research/prime-observations/README.md`.

**The obstruction (17, 19, 23).** Product `7429`; first admissible squared length `29716`. Reducing
all vectors of that length at the three primes gives **240** genuine triples. Dropping one coordinate
gives three pair tables (144, 240, 144). Recombining on equal points yields **672** candidate triples,
of which **432 have no common vector** on the shell. Example false triple `(0,1,4),(1,1,6),(1,19,11)`
with its three pair-witnesses is materialised in `prime-triple`'s `counterexample` field.

**Shape labels.** A "shape" is the sorted triple of absolute coordinates of the generating lift (ten
shapes). Joining only identical labels then forgetting the label: **three labels (A, B, C) eliminate
all 432 false triples; two labels are provably insufficient** within that labelling class.
- 3-label partition: A={(12,94,144),(36,112,126),(66,68,144),(94,96,108)},
  B={(14,36,168),(30,96,140),(32,66,156)}, C={(14,72,156),(60,96,130),(68,96,126)} → 0 extra.
- Best 2-label split → **48** extra (min over 512 binary splits). Obstruction: centre `(14,72,156)`
  cannot share a label with any leaf `(12,94,144),(14,36,168),(32,66,156)`; with only two labels the
  three leaves must share the opposite label and still produce 24 false triples.
- Scope (verbatim): "Fixed shell only … Minimality applies only to tags constant on absolute sorted
  shapes" — so "3 is minimal" is only for *shape-constant* tags.

**Auxiliary projective directions.** A per-pair tag = the projective direction of the primitive
generating vector halved, reduced mod `r ∈ {2,3,5,7,11,13}`. Tags are retained at observation time
and **cannot be deduced from the unlabelled pair tables alone** — this is the crux of the "must it be
supplied vs discovered" question. Exact counts (`labels/extra`): `2→3/120, 3→3/120, 5→15/0, 7→21/0,
11→52/0, 13→54/0`.

Across **18 consecutive three-prime windows through 73**, the mod-3/5 auxiliary tag eliminates all
false reconstructions in **16** windows. Per-modulus pass counts (windows with zero spurious triples):
`mod2 0/18, mod3 3/18, mod5 7/18, (2,3) 5/18, (2,5) 8/18, (3,5) 16/18`. Two counterexamples remain:
**`(29,31,37)`** (96 false) and **`(67,71,73)`** (48 false). *What distinguishes them is unresolved* —
this is the named open target. (README: "These are descriptive finite counts. They do not estimate a
universal success probability.")

**Tetrahedral cut-space rank formula** (this closes a previously-open item). For the six pairwise
image spaces (edges of K4) the subset-rank function is

```
r(S) = 2·|S| − c(K4 − S) + 1        (c = connected components of the complement graph)
```

and it explains **all 64** binary subset ranks (verified under all 720 edge relabellings).

**Integral reconstruction.** Two-adic elementary divisors: **1015 units + 12 valuations-1** (rational
rank 1027, rational kernel 198, binary kernel 210); 12-dim Bockstein obstruction, filtration
`12 → 8 → 0`, common fixed space 9; lattice filtration `35 → 25 → 9 → 0` (graded 10, 16, 9).

---

## 6. Cohomology / motive / shtuka / OpenAI releases

**Real (implemented / kernel-checked / claim):**

- `motive-spectral-gap` claim (`src/pacland/sextant.py`): the arithmetic spectral gap (Frobenius
  `‖α/√q‖=1`) and the gauge gap (`λ<1 ⟺ mass gap`) are two realisations of one generator `D`, with
  `exp(itD)` unitary and `exp(−sD)` contractive. The **operator-level identity** (actual Frobenius/
  Wilson `=` `exp(itD)`/`exp(−sD)`) is the **open H**, with 8 named obstructions (signed-trace
  `Tr(C²)=−1<0`, phase ambiguity, Kesten–McKay density-ratio falsifier, McKay finite-fusion vs Wilson
  mass, collective/strong-coupling/physical-transfer obstructions). Kernel-checked halves: the
  common-generator mechanism, Cayley–Hamilton recurrence, Ramanujan coercivity, quadratic-form
  domination.
- `rosetta-stone-trace` claim: the three-scale trace `#points = q+Σχ → ord L = rank (WEAK BSD) →
  m = −log λ₁ (mass gap)`.
- `ym-existence-openai-external` (FREE/conditional): OpenAI YM **existence**, mass gap out of scope.
- `bsd-weak-openai-external` (FREE/conditional): OpenAI **weak BSD** (rank statement only), external
  Lean, MIT independent re-export (`math.mit.edu/~drew/openai-bsd`).

**Referenced (NOT present anywhere in the repo — 0 grep matches).** "Synthetic Arithmetic
Cohomology", "Construction and Riemann–Roch", "Galois-cohomology comparison", arithmetic
"periods/heights/regulators", "L-functions of abelian varieties", "strong/generalised BSD",
"absolute shtuka", "Deninger/Weil flow", "infinite/coherent extension". These are *aspirational
items from the research directive*, not names that appear in any repo doc outside this handoff
(repo-wide grep for "Riemann-Roch" / "strong BSD" / "Synthetic Arithmetic Cohomology" returns zero
matches). **Do not treat them as established, and do not assume they exist to build on.**

**Clarifications on near-miss terms:** `src/pacland/periods/` is Calabi–Yau mirror-symmetry periods
(Picard–Fuchs, quintic, conifold) — unrelated to arithmetic motive periods. "Galois cohomology"
appears only as a caveat that finite-quotient cohomology ≠ absolute Galois cohomology.

**Kernel-checked motive code (real, but scalar/finite/quaternion-SU(2) — NOT shtukas/cohomology):**
`MotivicSpectralGap.lean`, `RelationalReconstruction.lean`, `NumberGeometry.lean`,
`HeckeCoercivity.lean` (Ramanujan coercivity), `ExcursionComparison.lean`, `PrimeNormQuaternion.lean`,
`SignedQuaternion.lean`, `MixedWordReconstruction.lean`, `JointStabilizerQuaternion.lean`
(joint stabiliser = SL₁(B) ≅ SU(2)), `HilbertSymbolReciprocity.lean`, `SpectralShadow.lean`,
`ShadowUniqueness.lean`, `OperationalReconstruction.lean`.

**External Ledger:** `docs/research/ALPOGE-LEDGER.md` records 41 external Lean-verified statements
(ERH/GRH, abc, Vojta, Mordell, Serre uniformity) as "Lean-verified, **semantic gap pending**"; the
one relevant to Golden Gates is the Extended Riemann Hypothesis, which stays **conditional on ERH**.

---

## 7. Repro / verification

```sh
export PYTHONPATH=src
python3 -m pacland.sextant h demo prime-triple       # 17,19,23 obstruction
python3 -m pacland.sextant h demo prime-tags         # shape-label sufficiency
python3 -m pacland.sextant verify <claim>            # any of the 175 claims
# Lean (separate checkout): cd pacland-proof && lake build PaclandProof   # YM + H binary tower
```

Replay scripts: `scripts/h-reconstruction/verify_*.py` (each is an independent re-computation, not a
re-read of saved output). Raw certificates: `docs/research/H-INFINITY-*.json`,
`docs/research/prime-observations/**/results.json`.

---

## 8. Open items + status of this audit

**Open (named, actionable):**

1. **Why (29,31,37) and (67,71,73) resist mod-3/5 auxiliary-direction elimination** — the concrete
   next experiment is to compute *what extra information* (a fourth auxiliary modulus? a shape-label
   extension? a higher-order H invariant?) separates their false reconstructions.
2. **Can Golden Gates / H *discover* the missing compatibility condition**, or must it be supplied?
   (Currently the conditions are supplied; no search mechanism exists.)
3. **Four-prime and higher-order compatibility** — pairwise ⇒ triple ⇒ quadruple? bounded order?
   coherent inverse limit? (Referenced, not done.)
4. **Universal H identification** (level C) — OPEN by design.
5. **Full BSD** (leading coefficient) — not claimed; only weak BSD is imported.

**Failed approaches recorded:** the earlier binary-obstruction deck-action was invalid and is
superseded (corrected quotient + deck-verified certificates); the earlier "size-4 matroid model" was
resolved by the complementary-component formula (§5).

> **Audit note:** four parallel sub-agent audits (Golden Gates, VP≠VNP, prime research, cohomology/
> motive/OpenAI) were launched; their deep findings should be merged into §3–§6 when they return.
> Until then the statements above reflect the committed files read directly this session.
