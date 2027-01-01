# Operational H — capability registry (Sextant integration)

[Prime observations and joint reconstruction](prime-observations/README.md) · 29 December 2026. Run `PYTHONPATH=src python3 -m pacland.sextant h demo prime-triple` for the 17, 19, 23 obstruction and `h demo prime-tags` for its minimum shape labelling. The finite replays cover special primes, the graph at 23, twin pairs and triple consistency.

28 December 2026 · integration branch `research/h-sextant-integration-dec28` · merge of
`research/h-interval-validation-dec28` (accumulated H research) + golden-gate/discovery work.

Status key: **implemented** (module + API) · **tested** (regression script) · **replay-backed**
(Sextant claim, green) · **formally-verified** (Lean) · **outstanding** (not yet done).

## Capability → module → status

| # | capability | module(s) | status |
|---|---|---|---|
| 1 | exact + interval constraint discovery | `h_constraint_compiler`, `h_uncertain_measurement` | implemented, tested |
| 2 | nonlinear relationship discovery | `h_discovery_pipeline`, `h_circuits.transform_search` | **replay-backed** (`h-transform-search`, `h-xray`) |
| 3 | spectral + moment reconstruction | `h_spectral_reconstruction`, `h_spectral_ambiguity` | implemented, tested |
| 4 | mixed-word operator reconstruction | `h_word_reconstruction`, `h_operator_pipeline` | implemented, tested (`verify_h_word_reconstruction`) |
| 5 | algebra closure + multiplication | `h_algebra_closure`, `h_algebra_relations` | implemented |
| 6 | marked transports + rep alignment | `h_marked_transport`, `h_cyclic_transport` | implemented |
| 7 | distinguishing-word discovery | `h_distinguishing_word` | implemented |
| 8 | active measurement under uncertainty | `h_active_measurement`, `h_uncertain_measurement` | implemented |
| 9 | Golden Gates + arithmetic reciprocity | `h_gate` (general `gate(q,p)`) | **replay-backed** (`h-gate-mod20`, `h-multi-prime-gates`) |
| 10 | CM arithmetic + joint order certificates | `h_cm_joint_certificate`, `h_cm_active_constraints` | tested (`verify_h_cm_*`, 10 scripts) |
| 11 | ERH-dependent primality | `h_erh_miller`, `h_erh_miller_reconstruct`, `h_erh_miller_subgroup` | implemented, tested |
| 12 | exact cyclic coordinate reconstruction | `h_cyclic_coordinates` | implemented |
| 13 | joint modular coordinate reconstruction | `h_joint_coordinates` | implemented |
| 14 | automatic cyclic shadow alignment | `h_cyclic_alignment`, `h_cyclic_active` | implemented (89,439 controls) |
| 15 | symbolic ambiguity resolution | `h_cyclic_symbolic`, `h_spectral_ambiguity` | implemented |
| 16 | integral lattice / cohomology / multi-shadow | `operational_reconstruction`, `h_reconstruction` | **replay-backed** (`h-central-lift`, `h-free-corank`, `h-graded-free`, `h-deck-isomorphism`, …) |

## Unified workflow (the 12 steps)

`h_discovery_pipeline.discover_reconstruct` + `h_operator_pipeline.recover_operator_system` implement
the discovery half; the Sextant `h` dispatcher routes the rest. The 12 required steps map as:

```text
1  accept observations      → h_tools.run ("identify"/"solve"/"circuits"/"gates"/"order")
2  identify algorithms       → h_active_measurement.recommend / h_uncertain_measurement.rank_measurements
3  discover relations        → h_circuits (linear) + transform_search (nonlinear) + h_algebra_relations
4  reconstruct objects       → h_spectral_reconstruction / h_word_reconstruction / h_cyclic_coordinates
5  align markings            → h_cyclic_alignment / h_marked_transport / h_cyclic_transport
6  combine evidence          → h_joint_coordinates / h_cm_joint_certificate
7  quantify ambiguity        → h_spectral_ambiguity / h_cyclic_symbolic
8  most informative next     → h_active_measurement.recommend
9  predict unseen            → h_circuits.predict / h_curve.evaluate / gate(q,p)
10 verifiable certificates   → proof_evidence / verify_h_* replays / Sextant verify
11 route to Lean             → proof_bridge.compare_towers (YM) / Su2QuaternionBridge (quaternions)
12 registry + dependencies   → h_reconstruction claims + this registry
```

## Universal H boundary (kept separate)

The registry documents *operational* capabilities (levels A/B). **Universal H identification
(level C) remains OPEN** — no claim here asserts the uniqueness of the hidden object; the two
`IMPOSSIBLE` claims (`bridge-object`, `h-linear-deck`) record that boundary. External measurements
remain outstanding.

## External results (preserve exact assumptions)

- OpenAI YM existence (`YangMills.jointExistence`): **existence only**, mass gap out of scope.
  See `OPENAI-YM-EXISTENCE-RECONCILIATION.md`.
- Alpöge–Anonymous–Claude 41 statements: **Lean-verified, semantic gap pending** (MIT Sutherland
  independent check). See `ALPOGE-LEDGER.md` / `RH-STATUS.md`. Any ERH-dependent result
  (`h_erh_miller`) is **conditional on ERH** with that caveat, not unconditional.

## H∞ reconciliation (multidimensional branch, bf4f70fc)

Merged `research/h-multidimensional-dec28` (the H∞ research handover) into this branch. New
interface `src/pacland/h_infinity.py` + dispatcher operations `hinfinity`, `presentation`,
`finite-reduction`, `simple-factors`, `hinfinity-compare`.

**Replayed this session (node, exact):**
- `marked_finite_reduction_audit.js` — 10 primes; singular `{5,13,17}`, clean `{3,7,11,19,23,29,31}`.
- `deck_two_loop_finite_images.js` — full PSL₂/PGL₂ images at clean primes.

**Verified finite simple-group layer (kept separate from strong approximation):**
six admissible nonsolvable primes `{7,11,19,23,29,31}`; derived deck kernel surjects onto
`∏ PSL₂` of order `417312415575982080000`. Strong approximation = external cofinite route,
exceptional set unknown — not deployed.

**Open (exact obstructions, per handover):** binary mixed-Lie/all-order reconstruction (no Lean build);
odd-prime pro-p semidirect (correction matrix det −64 not Lean-checked); deck filtered normal forms
(no explicit seven-relator series); discrete faithfulness; unrestricted uniqueness. No `sorry`/custom
axioms introduced; equality across incomplete observations returns `unknown`.

## Kernel-checked H∞ binary Lean theorems (this session)

Registered claim `h-infinity-binary-lean` (FORCED, `verify_h_infinity_binary_lean.py`):

| theorem | file | content |
|---|---|---|
| `symmetric_power_int` | BinaryMixedLie.lean | `αⁿ+βⁿ ∈ ℤ` for all `n`, `α,β = 3±2√2` (Lucas recurrence) |
| `seven_leading_terms_distinct` | BinaryQuadraticBasis.lean | seven relators, distinct leading pairs `{xa,xb,xc,xd,xy,xz,zy}` |
| `sole_critical_pair` | BinaryOverlap.lean | the only Diamond overlap is `xzy` (`xz` ends in z, `zy` starts in z) |

Build `lake build` of the three files: 632 jobs, green; no `sorry`/`axiom`/`admit`. These are the
arithmetic + basis + Diamond-lemma foundation of the binary mixed-Lie reconstruction (proof-spine
targets 4 and 10). The two-sided syzygy, geometric lift, filtered normal forms, odd-prime pro-p and
deck targets remain open.

## Tensor stabiliser reconstruction (universality branch merged, this session)

Merged `research/h-universality-dec28` (the cubic-tensor stabiliser Lie algebra). New module
`src/pacland/h_stabilizer.py` (general-purpose tensor-stabiliser engine, certificate-driven) +
dispatcher ops `stabilizer` / `stabilizer-lcs` + claim `h-stabilizer-lie` (FORCED).

Verified (exact rational certificate replay):
- 198-dim unrestricted cubic stabiliser, 0 errors.
- derived nilpotent ideal n₁₉₃, nilpotency class 4, LCS 193→107→38→6→0, graded 86,69,32,6.
- nilpotent centre 14, full centre 0.
- decomposition n₁₉₃ ⋊ Q⁵, complement trace Gram det 5,905,580,032.

Boundary preserved: this is the stabiliser of the cubic *observation*, not an identification of H;
Lie-algebra splitting is not the full algebraic group. The earlier perfectness result is withdrawn
(the grading bug is recorded in the derived-rank certificate).

## Binary (prime-2) Bockstein obstruction (latest universality merge, commit 17d1fb6e)

Merged the latest `research/h-universality-dec28` (binary obstruction corrections). New capability
`binary_obstruction()` in `h_stabilizer.py` + dispatcher op `binary-obstruction` + claim
`h-binary-obstruction` (FORCED, 51 claims).

Verified (exact certificate replay):
- binary stabiliser 210 = 198 rational free kernel + 12-dim Bockstein obstruction.
- 16/16 deck actions verified (0 errors), filtration 12→8→0, common fixed space 9.
- 24 S4 permutation lifts, order-384 hyperoctahedral subgroup.
- binary lattice filtration 35→25→9→0, graded 10,16,9.
- 2-adic elementary divisors: 1015 units + 12 factors of 2 (rational rank 1027).

**Superseded:** the earlier binary obstruction deck-action calculation was invalid; the corrected
quotient + deck-verified certificates are used, and the supersession is recorded in the capability
so Sextant cannot consume the stale result.

## Integration fixes (29 Dec 2026)

1. `compareObservations` — no shared probes now returns `incomparable` (never `differ`); agreement
   on incomplete probes never establishes identity.
2. `verify_binary_obstruction.py` — the Q assertion was silently skipped (Q is a list, the old
   `if isinstance(Q, dict) else True` short-circuited to True). Now computes the 12×210 array's
   rank (=12) and kernel (=198) independently via sympy.

## Prime observations integration (PR #816 merged, this session)

Merged `research/h-prime-observations-dec29` (PR #816, commit cc3ba02b) into the integration branch
(commit 48c97985). Resolved one dispatcher conflict (the JSON-safe Eisenstein serialisation from the
branch + the distinctiveness/observe ops from this branch, both kept).

Verified (independent replay):
- Three-prime (17,19,23): 672 pairwise candidates -> 240 genuine common-origin, 432 false;
  pairwise compatibility is NOT sufficient (explicit counterexample retained).
- The complementary-component rank formula r(S) = 2|S| - c(K4-S) + 1 explains ALL 64 binary
  subset ranks (closes the previously-open size-4 matroid model).
- New claims (63 total): h-prime-orbits, h-prime23, h-prime-pairs, h-prime-triples,
  h-conic-lift, h-cross-prime-kernel, h-prime-exchange, h-prime-dynamics, h-multi-prime-gates.

Remaining (the directive's open items): the two counterexample windows (29,31,37) and (67,71,73)
that auxiliary directions mod 3/5 do not eliminate; the general global-compatibility engine
(four-prime and higher-order systems); the infinite extension. These are next, not done.

## Pell arithmetic model (relational-geometry branch, commit 12b2ad91)

Verified (exact enumeration, verify_pell_arithmetic.py, claim h-pell-arithmetic FORCED, 64 claims):
- Hilbert recurrence a_n = 7a_{n-1} - 7a_{n-2} + a_{n-3} -> [1,7,42,246,1435,8365,48756,284172,…];
  corrects the archived arithmetic errors 48762 / 284144.
- lambda = 3+2sqrt2 is the root of x^2 - 6x + 1 (the quadratic factor of the Hilbert denominator
  (1-t)(1-6t+t^2)); Pell a_n = [1,3,17,99,577,…] = M_n/2 where M_n = alpha^n + beta^n is the
  kernel-checked Lucas sequence in BinaryMixedLie.lean (alpha,beta = 3 +/- 2sqrt2).
- T=[[3,4],[2,3]], U=[[3,2],[4,3]] generate the full SL2(Fp) at p=5,17,19,23 (order p(p^2-1)),
  and a subgroup of order 2^(3r-4) mod 2^r for r=2..6.

Lean target: the all-scale theorem |<T,U>| mod 2^r = 2^(3r-4) (the §90 three-direction repeated
squaring proof) + the SL2(Fp) generation at the four primes — connected to the existing
BinaryMixedLie.lean alpha/beta. This is a concrete arithmetic-geometric model, NOT an established
representation of the actual H presentation.

## Determinantal compatibility discovery (29 Dec 2026)

New executable capability: `h demo prime-compatibility` or
`h prime-compatibility input.json` with `{"primes":[67,71,73],"base_modulus":15}` in the file.
Claim `h-prime-compatibility`, replay `verify_prime_compatibility.py`.
See [proof and scope](prime-observations/COMPATIBILITY.md).

- All 23 consecutive odd-prime windows through 101 close with projective
  labels mod 45. This is a finite transfer result, not a universal law.
- Mod 15 leaves 96, 48, 120 false tuples at (29,31,37), (67,71,73), (89,97,101).
  The exact second determinantal divisors at the surviving witness triangles are
  respectively {30,60}, {15}, {15}. Minimal repairs among multiples of 15 are
  respectively 45, 30, 30. No genuine tuple is lost.
- Automatic measurement discovery: enumerate all competing lift witnesses, take
  gcds of integral minors, select the least modulus extending current precision
  that divides no surviving obstruction. A CRT label, not a Golden Gate order test.
- This resolves the two earlier counterexample windows inside their specified
  shell and adds a third held-out failure of the previous fixed rule.
  Higher-order engine implementation and the universal object H remain open.

## Higher-order compatibility and adaptive precision (29 Dec 2026)

New operations `h demo prime-higher` and `h demo prime-hierarchy`.
Claim `h-prime-higher`; replay `verify_prime_higher.py`.
[Technical proof, controls and scope](prime-observations/HIGHER-COMPATIBILITY.md).

- Four-prime (5,7,11,13): 24 false tuples even after every triple projection.
  Five-prime (11,13,17,19,23): 48 false even after every four-prime projection.
  Proper maximal projections are insufficient in these explicit finite models.
- Mod 45 is not universal: three measured four/six-prime pairwise joins leave
  24 / 624 / 720 false tuples; the least multiple-modulus repairs are all 135.
- All-subset projection joins (3–6 primes) plus primitive-anchor divisibility
  antichain dynamic programming and exact minimal-extension selection.
- A maximum-bottleneck scope overlap tree gives a sufficient global gluing
  guarantee from norm bounds and modulus; no enumeration of false tuples
  is needed for the guarantee.

Independent finite replay only; no general bound on necessary arity, no
universal tag, no Lean theorem and no universal H identification.

## General finite-fibre gluing and active measurement (29 Dec 2026)

[Proof, API and actual integral deck-action control](prime-observations/FINITE-FIBRE-GLUING.md).
Claim `h-fibre-gluing`, replay `verify_fibre_gluing.py`. Operations
`h demo fibre-gluing`, `h demo deck-gluing`, typed `observe` route `finite_fibres`.

- New general finite-fibre constraint compiler and exact positive-integer-cost
  measurement selector, with arbitrary covering scopes and strict labelled
  gluing (not just dropping labels after a join).
- On the 16 stored 35×35 integral deck matrices (all 256 products verified),
  five rank observations give 12 genuine profiles. Pairs/triples give 10
  false profiles, and every quadruple projection still admits one false profile.
- Two binary entries minimally close the pair join (all 1225 single-entry
  probes tested). Three minimally close it and identify all 16 actions
  **given the full five-rank row**, within that probe bank.
- Replays the prior 17/19/23 conic problem via the same compiler, plus arbitrary
  mixed scopes, nonuniform costs, false-labelled-row, insufficiency and budget controls.

Exact finite-source result, not universal H, arbitrary solver completeness,
or a Lean/cohomology identification theorem.

## Prime-2 integral augmentation tower and quotient decoder (29 Dec 2026)

[Exact recurrence, source controls and APIs](prime-observations/PRIME2-LATTICE.md).
Claim `h-prime2-lattice`, replay `verify_prime2_lattice.py`.
Operations `prime2-lattice`, `prime2-augmentation`, `prime2-decode`.

- On the actual 35-dimensional integral deck module, **J³L = 2J²L**, hence
  J^kL=2^(k-2)J²L for k>=2. Smith: J has 25 units+6 twos, J² has
  9 units+16 twos+6 fours. Modulo 2^m the augmentation nilpotence index
  is m+2. The exact integral quotient at depth >=2 is (Z/2)^31.
- Five difference-Smith observations have 12 profiles modulo 2, 13 modulo
  4; higher precision cannot split the remaining four masks under those
  fixed invariant-factor measurements.
- Independently replays all 3360 conjugations of the actual 210 binary
  basis matrices and their descent through corrected Q. First coordinate
  vector in the 12-dimensional quotient has a 16-element orbit. Four bits
  in coordinates (2,3,5,6) uniquely decode every deck mask, without a rank
  side channel. Four bits are necessary; 117 coordinate choices suffice.

Linear deck module and corrected quotient only. The exact all-depth tail is
not an all-order group reconstruction, and no new Lean proof is asserted.

## Prime-2 full binary marking and integral deck gluing (29 Dec 2026)

[Exact marking code, transport construction and boundary](prime-observations/PRIME2-MARKING-GLUE.md).
Claim `h-prime2-marking`, replay `verify_marking_glue.py`.
Operations `prime2-marking`, `prime2-marking-decode`, `prime2-integral-marking`.

- All 384 binary subgroup elements are distinguishable by nine fixed
  parity readings on two vector images, optimal by counting; largest
  single-vector orbit 192. Exhaustive codebook and invalid codes.
- Rank-35 integral character splitting has gluing group
  (Z/2)^16 + (Z/4)^9, index 2^34, exponent four.
- Exact mod-4 block gluing yields 24/24 unimodular integral deck
  intertwiners. Each permutation has eight invertible reductions among
  64 liftable mod-2 block patterns.
- Negative controls: selected lifts fail 529/576 composition
  comparisons, and every selected nonidentity lift fails preservation
  of the stored binary cubic stabiliser. This is not a nonexistence
  result for other lifts. Next solve the constrained tensor lift.

Finite source certificates only; no universal reconstruction or Lean
promotion.

## 1 January 2027 — H heat and differential extension (isolated Dot branch)
See [H-HEAT-DIFFERENTIAL-JAN01.md](H-HEAT-DIFFERENTIAL-JAN01.md).
New callable operations are heat-moments, normalized-jets, surface-weights.
Exact scoped replay: h-heat-moments, h-normalized-jets, h-wilson-cube-jets,
h-surface-weights. These combine H's spectral/ambiguity machinery, exact
prime-H weighted Haar tensors, differential normalization and oriented
surface gluing. Closed SU(2) cube coefficient 1/1024; opposite-face
response 61440/4295098369 at β=1 for degree-one polynomial Wilson weights.
All tested; no Lean or continuum gap claim. The next missing analytic
capability is a higher-valence intertwiner contraction with boundary
weights and uniform animal-tail estimates, not another finite rank fit.

## 1 January — higher-valence intertwiner and spin-network continuation
[Report and interface](H-INTERTWINER-WILSON-JAN01.md). Added actual CLI
intertwiner and spin-network. Exact differentiated Lie/component kernel,
Cartan filtering, invariant metrics, inverse indices, sparse Schur core
contraction. h-intertwiners, h-spin-network and h-coupled-wilson-jets replayed
under python -O; all four earlier heat/differential claims reran. 416 SU2
entry controls, SO3 epsilon and nonorthogonal exact metrics, defining SU3-5
determinant channels, five cube stacks, valence 4/6 source labels. Two
adjacent SU2 cubes with shared degree-two Taylor term: 3072 occupations to
6 exact terms, denominator-preserving mixed derivatives. No universal
group-model or physical B claim. Extend occupation/character compiler
and analytic normalized connected tail instead of repeating rank tests.

## 1 January — weighted occupation and centered derivative extension
[H-WILSON-OCCUPATIONS-JAN01.md](H-WILSON-OCCUPATIONS-JAN01.md).
New actual CLI character-channel, wilson-occupations, occupation-tail;
FinitePairOracle Python callback for Mac r4. The exact center/composite
screen and factorial coefficients retain higher-valence signed contractions.
High-order Schur-Weyl determinant shifts avoid dense repeated-character
tensors. Poissonize total positive Wilson occupations for rigorous
finite-cutoff and centered mixed derivative bounds; conditional rooted
occupation animal bound uses the actual Wilson action moment, not
independent plaquettes. Two-cube automatic 3072 to six channels and
common normalization replay; 36 independent rank controls; Mac callback
tested against unchanged r4 source. Nine scoped exact replays passed.
Public continuum source calibration and B still open; next boundary
conditioned compressed block contraction, not global exhaustive sums.

## 1 January — boundary-conditioned block reconstruction
[H-BOUNDARY-BLOCKS-JAN01.md](H-BOUNDARY-BLOCKS-JAN01.md). New boundary-block
CLI: exact shared-metric Gram and replica norms, residual PSD compression,
quadratic same-interface signed glue, whole-bank heat-glue form, verified
product-interface partial composition. Two adjacent SU2 cubes rank 2
exactly, constant-only certified signed intervals and cancellation; three
cube column local ranks 2,4,2, exact recursive Z/source and external
coefficients. Eleven scoped exact replays passed. Mac r5 complex bridge
and written action-moment premise acknowledged; no source lowering,
Lean replay, or continuum B claim. Next adaptive conditional interface
selection and scale-uniform relative signed estimate.

## 1 January — adaptive relative and conditional interface continuation
[H-ADAPTIVE-INTERFACE-JAN01.md](H-ADAPTIVE-INTERFACE-JAN01.md).
New adaptive-boundary and conditional-interface CLI. Exact monotone
signed Loewner feature gains with fixed balance, vacuum kernel/cross
obstruction, relative slack and full-law cutoff-penalized finite bank.
Conditional interface measurement duplicates interior AND interface,
not exterior; exact correlated replica Gram and signed outward L2
residual nuclear bound. Actual 3-cube conditional outward squared error
225/549755813888 equals its certified bound; selecting trace closes it.
Thirteen scoped exact replays passed. No scale-uniform actual Wilson
residual estimate, native Lean proof or B closure.

## 1 January — actual reflection-cut physical-band error control
[H-REFLECTION-PHYSICAL-BAND-JAN01.md](H-REFLECTION-PHYSICAL-BAND-JAN01.md).
Complete local polynomial band of degree O(log D) per boundary link for
each fixed calibrated source, pointwise half Taylor loss and conditional
L2 error on the SAME Wilson reflection measure. Signed vacuum-centered
one-sided projected score loses only a squared residual, vanishes through
ordered limits for fixed tests (relative if D0 limit positive; zero-D0
trivial). Conditional centered RAW derivative projection norms summable
over rooted marked animals under uniform joint action moment. Fourteen
scoped exact Sextant replays; no native Lean or uniform sign B claim.
Focus next on actual projected interacting sign rather than more finite
rank or approximation criteria.

## 1 January — actual exponential Wilson fixed-patch weak limit
[H-WEAK-PATCH-JAN01.md](H-WEAK-PATCH-JAN01.md). Exact weak-patch CLI:
cycle Hessian, covariance, flatness peeling, rational stiffness brackets.
Written fixed-graph Gaussian HS limit with gauge-invariant singlet ratio
exp(-4 asinh(sqrt(h_min)/2)). This supplies a true local exponential
Wilson transfer contraction for fixed simply connected spatial patches,
not an independent plaquette replacement. Exact open-box Gaussian
Rayleigh h_min<=20/((N+1)^2+1), so its physical mass vanishes as P
increases: simple uniform extrapolation cannot solve B. Fifteen scoped
exact replays plus separate numerical SU2 cylinder diagnostic. No
uniform growing-graph comparison or native Lean proof. Focus on actual
non-Gaussian coarse stiffness/signed channel contribution.

## 2 January — GLN-inspired polynomial and integral envelopes
[Report](H-GLN-MINING-JAN02.md). New `polynomial-envelope` operation with field/integral modes, exact bounded-degree synchronous word closure and integer evaluation-lattice HNF/Smith. Actual index-0 A/B joint image index two with dyadic parity; independent rational, finite-field, dyadic and Newton-grid controls passed under python -O. Scoped claim `h-polynomial-envelope`; field/integral dispatcher and registered replay passed from fetched source; Mac/Lean and full package build pending. No GLN headline or universal H claim.

GLN round 2: `finite-coordinate-ring`, `h-gln-deck-ring`. Actual rank-35 deck action: linear index 128 → quadratic index 1, 24 retained monomials, explicit sixteen integral selectors, max coefficient six after exact LLL. All 256 group products and all indicator evaluations pass with independent HNF and duplicate guard. [Certificate](H-GLN-DECK-SELECTORS-JAN02.json). No universal H or tensor transporter claim.
