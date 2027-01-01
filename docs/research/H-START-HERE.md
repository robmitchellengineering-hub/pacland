# H — authoritative integration ledger (START HERE)

## 1 January 2027 — Mac independent replay of the two Round-7 results (commit-pinned)

Integrated tip `research/h-weak-patch-jan01` @ `dc81440a` (descends from
`research/h-reflection-physical-band-jan01` @ `04393b55`, parent `a768e75e`;
ancestry verified with `merge-base --is-ancestor`). Independent Mac replay —
a second machine from the cloud run — both exit 0, verdict FORCED:

```sh
PYTHONPATH=src python3 -O -m pacland.sextant verify h-reflection-band   # PASS
PYTHONPATH=src python3 -O -m pacland.sextant verify h-weak-patch        # PASS
```

`h-weak-patch` open-box curl Rayleigh quotients reproduce the stated bound
h_min ≤ 20/((N+1)²+1) exactly — N=1,2,3,4,6,10 → 4, 2, 20/17, 10/13, 2/5,
10/61. Python 3.9.6, sympy 1.14.0, `python -O`. The nested half relative
projection residual also replays exactly.

Native side is a separate tree, NOT on this h-branch tip: `pairWord` and
`pairWord_distinct` are in `research/yang-mills/openai/PlantBarycenter.lean`
on `research/ym-native-verify-jan01` @ `f145b297`, where `WilsonAnimals.Moment`
(`research/yang-mills/openai/WilsonAnimals.lean`, the joint exponential
moment `E exp(½ΣX_f) ≤ C^|S|`) is still a premise, and the `pairWord →
labelled network source` exporter gap is documented in that branch's
`research/yang-mills/START-HERE.md`. B remains OPEN: the reflection band
closes the approximation seam (the projected SIGN is still open); the weak
patch proves the Gaussian gap is NOT volume-uniform (mass ≤ 2√20/P → 0), so
it cannot be the B proof.

## 1 January 2027 — actual Wilson fixed-patch weak coupling

[H-WEAK-PATCH-JAN01.md](H-WEAK-PATCH-JAN01.md), parent 04393b55.
Written fixed spatial graph exponential Wilson transfer HS limit,
all compact simple matrix-image G: singlet oscillator ratio
exp(-4 asinh(sqrt(h_min)/2)). Exact weak-patch CLI derives h_min
from curl incidence and verifies sufficient flat uniqueness.
Growing open-box Gaussian stiffness <=20/((N+1)^2+1); physical
Gaussian gap <=2 sqrt(20)/P. This proves fixed patch contraction
but rules out extending it merely by uniform quadratic approximation
on growing physical boxes. NOT a bound on actual growing Wilson gap.
Fifteen scoped exact replays, separate SU2 numerical diagnostic.
No native Lean or B claim. Next actual non-Gaussian coarse transfer
contribution and uniform signed relative margin, not more local
Gaussian gap fits.


## 1 January 2027 — physical Wilson reflection band (approximation seam)

[H-REFLECTION-PHYSICAL-BAND-JAN01.md](H-REFLECTION-PHYSICAL-BAND-JAN01.md),
parent a768e75e. Actual reflected site-cut complete polynomial degree
O(log D) per boundary link for fixed calibrated source cost; normalized
one-sided signed projection residual O(D^(-2p-2)) at fixed period.
Joint action moment and rooted count additionally give summable raw
centered marked-derivative projection residual over connected animals.
No uniform moving-word finite-rank assumption needed; D0=0 limit trivial
by cut shape. Fourteen exact scoped replays, no native Lean. This closes
the complete-band approximation seam only; physical B is the SIGN on the
surviving projected channels, still open. Work on that sign rather than
another approximation reformulation.


## 1 January 2027 — adaptive relative and conditional interface H

[H-ADAPTIVE-INTERFACE-JAN01.md](H-ADAPTIVE-INTERFACE-JAN01.md), parent
9dbdb4a9. Added adaptive-boundary and conditional-interface operations:
signed Loewner gains, vacuum-aware relative pencil with exact kernel/cross
obstruction, fixed full exponential cutoff penalties, and conditional
replica projection keeping exterior functions intact. Exact conditional
outward error of three-cube column 225/549755813888 squared, adaptive
trace choice closes. Thirteen scoped exact cloud checks passed.
No native Lean, public source calibration, scale-uniform bound or B.
Next use conditional signed residual/drop bounds in an actual physical
scale recurrence. Do not repeat finite rank fits or infer uniform slack
from finite checks.


## 1 January 2027 — H boundary-conditioned compression and recursive glue

[H-BOUNDARY-BLOCKS-JAN01.md](H-BOUNDARY-BLOCKS-JAN01.md), parent ce68ade0.
Mac r5 @0cde6483 complex bridge, all prior nine replays passed; actual
action-moment proof written but formalization outstanding. New boundary-block
modes project/compress/glue/heat-glue/compose: common positive boundary
metric, replica Gram residual, signed quadratic error and whole-bank PSD
enclosure; verified partial product-interface composition. Two weighted cubes
rank2 exact, three adjacent cubes ranks2/4/2 with retained boundary coefficients.
Eleven exact scoped cloud replays. No public pairWord lowering or B proof.
Next adaptive conditional interface projection targeting the signed residual
and uniform physical relative estimate; do not assume local ranks remain
bounded at continuum scale.


## 1 January 2027 — weighted Wilson occupations and Mac finite bridge

[H-WILSON-OCCUPATIONS-JAN01.md](H-WILSON-OCCUPATIONS-JAN01.md).
Parent de88a456. Mac r4 f586e1f supplied injected pair bridge; native
84eb4efe cross-reference. New callable character-channel, wilson-occupations,
occupation-tail and FinitePairOracle. Exact high-order determinant-shift
channels, composite center pruning, signed weighted networks and same-Z
centered derivatives; positive Poisson total occupation tails with exact
finite full-law derivative errors and conditional rooted animal control.
Automatic two-cube control 3072 to 6; nine scoped Sextant claims passed.
Mac r4 source unchanged, callback and coefficient error bank interoperability
tested. No public pairWord mapping, Lean replay or physical mass-gap proof.
Next: boundary-conditioned weighted block compression and signed comparison
on typical occupations; do not redo finite solver or expect rare occupancy
at beta~log D.


## 1 January 2027 — higher-valence H Wilson contractor (new isolated branch)

[H-INTERTWINER-WILSON-JAN01.md](H-INTERTWINER-WILSON-JAN01.md).
Parent af52dcf4 (heat/differential extension). Mac lane stays on public source
export/integration; Dot lane adds intertwiner and spin-network operations.
Exact differentiated tensor Lie/component kernel with weighted Gram
projection and labelled forward/dual entries. Sparse Schur/core network
contraction for defining SU(n), including repeated edges and source
boundaries. Three new Sextant claims replayed; all four previous ones
reran. SO3 nonorthogonal exact controls and determinant channels verified.
Overlapping SU2 cube weights multiply by invariant ranks 2,5 at stack
sizes 2,3 rather than independent sheets. Two-cube degree-two shared
Wilson term survives exact parity pruning and common-normalizer derivative
replay. No B, native Lean, public-source or main-merge claim.
Next: weighted Taylor/character occupation and normalized connected
animal-tail machinery, with factorial weights and actual physical clock.
Haar repeated traces alone cannot have a uniform exponential penalty.
Do not reconstruct the completed projector/cube work.


## 1 January 2027 — H heat/differential capability extension (isolated branch)

[Implementation 3befc87f](https://github.com/robmitchellengineering-hub/pacland/commit/3befc87f6338845026f1440160612f712d5d4df7), [proof and replay](H-HEAT-DIFFERENTIAL-JAN01.md). New actual callable Sextant ops: heat-moments (exact block Krylov signed witness, conditional rank closure, interval errors), normalized-jets (common-denominator mixed derivatives, signed defect), surface-weights (oriented irreducible trace channels). Four exact replay claims passed via Sextant under python -O; closed SU(2) cube coefficient 1/1024, opposite-face normalized derivative 61440/4295098369, 32 independent ring derivative checks. This is the H → Yang–Mills bridge capability, not proof of B or universal H. Next extend higher-valence representation intertwiners with boundary data and combine with actual Wilson animal tails. Do not redo the exact closed surfaces or infer physical decay from finite tests. No native Lean replay or main integration merge.


Branch `research/h-sextant-integration-dec28` · 29 December 2026 · 72 Sextant claims.

This is the single entry point for continuing H work. Read it, the capability registry
(`H-CAPABILITY-REGISTRY.md`), and the master research document (`H-RELATIONAL-RENORMALISATION-MASTER.md`)
before doing anything. Later results correct earlier ones; do not register superseded claims.

## 1. Verified mathematical results (status key below)

| result | status | claim / file |
|---|---|---|
| joint-kernel separation: `ker(delta,rho,mu2) ⊊ ker(delta,rho)` — degree-2 Magnus ideal rank 601 / quotient 49, witness residual nonzero | replayed (Python exact) | `replay_joint_kernel_separation.py` |
| finite-bank 12Z: `B(∩ker(A,rho,UT4,S3)) = 12Z`, residual `m/gcd(m,12)` = `2^(r-2)` | replayed | `h-finite-bank-12Z`, `verify_finite_bank_12Z.py` |
| determinantal compatibility: `m \| D` (D = gcd of 2×2 minors) ⟺ equal projective labels; repairs (29,31,37)→45, (67,71,73)→30, (89,97,101)→30 | replayed | `h-prime-compatibility`, `verify_prime_compatibility.py` |
| higher-order compatibility: 4/5/6-prime joins need modulus 135 | replayed | `h-prime-higher`, `verify_prime_higher.py` |
| Pell arithmetic: T,U generate SL₂(Fp) at 5/17/19/23, order 2^(3r−4) mod 2ʳ; λ=3+2√2 root of x²−6x+1 | replayed | `h-pell-arithmetic`, `verify_pell_arithmetic.py` |
| Pell recurrence + norm-1 + corrected Hilbert dims [1,7,42,246,1435,8365,48756,284172] | **kernel-checked (Lean, 9047 jobs)** | `PaclandProof/PellArithmetic.lean` |
| prime 2/5/17/19/23 obstruction: 672→240, shape labels, 2^(r−k) ambiguity | replayed | `h-prime-triples`, `h-infinite-dihedral-ambiguity` |

**Status key:** *replayed* = exact Python certificate, independently executed · *kernel-checked* = Lean, no sorry/axiom · *conjectural* = explicitly open.

## 2. Callable Sextant operations

```sh
PYTHONPATH=src python3 -m pacland.sextant h demo prime-triple      # 672->240 obstruction
PYTHONPATH=src python3 -m pacland.sextant h demo prime-compatibility
PYTHONPATH=src python3 -m pacland.sextant h demo prime-higher
PYTHONPATH=src python3 -m pacland.sextant verify <claim>           # any of the 72 claims
```

Dispatcher ops (`h_tools.run`): `finite-bank`, `observation-capacity`, `discover-target`,
`prime-compatibility`, `prime-higher`, `prime-hierarchy`, `reconstruct-pipeline`, `observe`,
`tensor-stabilizer`, `incidence`, `cross-align`, `eisenstein`, `binary-obstruction`,
`stabilizer`, `hinfinity`, `gate`, and the earlier operator/spectral/measurement stack.

## 3. Deeper H questions — PRESERVED (Phase 6, open)

These are the research frontier, not integration work. Do not close them by assumption:

1. **Coherent S4 deck transports.** **Deck-module coherence resolved in research PR #824**, independently replayed; integration pending. Tensor-preserving coherent corrections, prescribed Bockstein quotient action and higher tensors remain open. The particular coherent section has normalizer intersection exactly the 16 deck elements. Individual transport existence, coherent composition and tensor preservation remain distinct.
2. **Prime-2 augmentation tail.** Whether the prime-2 augmentation filtration (35→25→9→0, graded 10,16,9) extends to stronger structures than the established integral module is **open**.
3. **Marking ambiguities.** Which additional observations distinguish the remaining marking ambiguities is **open**.
4. **Class-3 detection capacity.** UT4(F₂) determines B mod 4 (not 8); the class-3 *dihedral* D₁₆ determines B mod 8 — so nilpotency class is not the measure; the specific quotient is. Which class-≥3 quotients detect the third-order witness (beyond UT4) is **open**.
5. **Universal H (level C) — OPEN by design.** No claim here identifies H; the stabiliser is of the cubic *observation*, not H itself.

## 4. Known counterexamples / corrected errors

- Archived Hilbert recurrence errors 48762/284144 → corrected to 48756/284172.
- The earlier binary-obstruction deck-action was invalid (superseded by the corrected quotient + deck-verified certificates).
- The `rank-lower`/`complexity-deficit`/`entanglement-deficit` claims were downgraded FORCED→FREE (the cited `Paper.lem_hubs` theorem does not exist in the repo).

## 5. Ordered next actions

1. **Sextant integration lane:** reconcile stacked PRs #819–824 with this branch; #821–822 already implement the 16/384-state decoder and rank-35 integral deck transport APIs. Keep the distinct 1024-element class-two quotient as a separate dispatcher task.
2. **H research lane:** PR #824 resolves deck-module coherence. Next solve or obstruct centralizer corrections preserving the binary cubic stabilizer and prescribed quotient Q. Check current research heads before computing.
3. **Detector lane:** D16 via B detects the third-order witness. Q16/SD16 and expanded-bank compensating witness were independently computed in the research conversation; source-pinned repository replay and independent integration still required. Do not repeat unconstrained existence searches.

## Dispatcher-tail locations (next session, item 1)

The remaining ops to expose as callable dispatcher entries (scripts exist, not yet wired):
- 1024-element S4 quotient + ten-bit normal form: relational-geometry master §69–71; logic in
  `scripts/h-reconstruction/results/deck-prime-bridge/` (the multiplication tensor / commutator
  Fourier tensors).
- 384-state marking decoder: `scripts/h-reconstruction/results/deck-prime-bridge/marking_obstruction.py`
  (`operational(g, d)` computes the S4-invariant square/commutator signature over the deck fibres).
- integral deck gluing: `scripts/h-reconstruction/audit-dec23/gluing/gluing.py`,
  `scripts/h-reconstruction/audit-dec23/lift_gluing.py` (`load(i)`).
Each needs a thin module wrapper that accepts new inputs (a presentation + deck images), not a
canned demo, plus an independent replay and a negative control.

## Prime-2 filtration + Hilbert recurrence (item 4, preserved distinct)

Two separate results, deliberately kept distinct:

1. **Integral module identity `J³L = 2J²L`** (established by the research session, master doc §S104 /
   line 477): the rank-35 deck-action augmentation filtration, with "all subsequent dyadic layers".
   Status: **documented, not independently replayed here** — do not treat as kernel-checked until a
   replay exists.
2. **Hilbert recurrence `a_n = 7a_{n-1} − 7a_{n-2} + a_{n-3}`** → `[1,7,42,246,1435,8365,48756,284172]`,
   denominator `(1−t)(1−6t+t²)`, growth unit λ = 3+2√2. Status: **kernel-checked** (`PaclandProof/
   PellArithmetic.lean`, 9047 jobs) **and** independently replayed (`verify_pell_arithmetic.py`).

The distinction: the recurrence is *verified arithmetic*; its identification with the **actual group
algebra at every order is a separate open obligation** (the graded dimensions through degree 4 match;
degree ≥5 association is unproved). The integral identity `J³L = 2J²L` is a *module* result that does
**not** automatically extend to exterior squares / multiplication kernels / cubic tensors / higher
Magnus quotients (each needs a separate descent + filtration check).

Also preserved (PR #822 negative control): **529 of 576 selected integral transport composition
comparisons fail**, and the nonidentity selected representatives fail binary cubic-stabiliser
preservation — a *failure of the selected representatives*, **not** proof that no coherent corrected
action exists.

## Dispatcher-tail blocker (item 1, concrete condition)

The integral deck gluing script and its data have **drifted**:
- `scripts/h-reconstruction/audit-dec23/lift_gluing.py::load(i)` reads `gluing-{i}.json` with keys
  `M`, `B`, `sizes`, and calls `load(-1)` at import (so it is not importable as-is).
- The actual files are `gluing-witness-{0,8}.json` with keys `target`, `U` (no `M`/`B`/`sizes`).

Exposing "integral deck gluing" as a callable op requires the research session to reconcile the
script with the current data (what is the integral gluing *result* — the HNF transport, the Smith
factors, or the deck-action compatibility?) before a wrapper is meaningful. The 1024-element S4
quotient (relational-geometry §69–71) is likewise in the master doc, not a standalone script.

## 29 December — cross-session research reconciliation (authoritative update)

The 72 claims above describe the integration branch, not all open research branches. Keep these evidence levels separate. Latest open stack, reviewed against its PR heads:

| PR | Result and evidence | Next owner |
|---|---|---|
| [#819](https://github.com/robmitchellengineering-hub/pacland/pull/819) | Higher-order compatibility / adaptive precision; already represented in the integration ledger; reconcile ancestry before merge | Sextant |
| [#820](https://github.com/robmitchellengineering-hub/pacland/pull/820) | General finite-fibre compiler; rank-35 deck data, two binary entries minimally repair pair gluing, three distinguish all 16 given all five ranks; local exact replay reported | Sextant |
| [#821](https://github.com/robmitchellengineering-hub/pacland/pull/821) | J^3 L=2 J^2 L, exact all-order module tail; four-bit quotient deck decoder; source replay reported; operations prime2-lattice, prime2-augmentation, prime2-decode | Sextant integration and independent replay |
| [#822](https://github.com/robmitchellengineering-hub/pacland/pull/822) | Optimal nine-bit decoder for 384 binary markings; 35-dimensional character gluing index 2^34, exponent 4; 24 integral transporters; exact source replay reported; operations prime2-marking, prime2-marking-decode, prime2-integral-marking | Sextant integration and independent replay |
| [#824](https://github.com/robmitchellengineering-hub/pacland/pull/824) | 65fb02f5409ef6ecfaa6bb5bdf55eb415553ec83: coherent integral S4 section; 576 composition checks, 384 deck intertwining checks, 24 centralizer corrections; faithful order-384 integral group; normalizer intersection exactly 16 deck elements. Research session reran certificate under python -O, PASS | Sextant register scoped claim; research solve tensor-constrained section |

**Supersedes the dispatcher-tail blocker for rank-35 deck-module transport and binary marking decoding.** Use the actual modern `src/pacland/h_marking_glue.py`, `src/pacland/h_two_adic_lattice.py` and `src/pacland/h_tools.py` on #822/#824, rather than rebuilding obsolete gluing loaders. The old HNF witness reconstruction is a different archival operation and the 1024-element class-two quotient is a separate target. On the integration branch these new dispatcher names are not yet present; do not mark them integrated until reconciled and replayed.

**Research next calculation:** read [COHERENT-DECK-SECTION.md](https://github.com/robmitchellengineering-hub/pacland/blob/research/h-coherent-s4-section-dec29/docs/research/prime-observations/COHERENT-DECK-SECTION.md) and its three-generator certificate. For a fixed coherent P, search corrections C in the integral deck centralizer satisfying C_p(P_p C_q P_p^-1)=C_pq, binary stabilizer preservation, then prescribed Q action. Use mod-2 necessary conditions and exact witness/obstruction certificates; afterwards actual cubic and higher tensors. Do not redo the deck-only section or claim the existing failure excludes all sections. Prime-2 extension beyond the module and universal H remain separate open obligations.

**Detector reconciliation:** the integrated exact full-bank theorem B(K)=12Z supersedes the residual full-bank question in master §104/#823. Index-0 S3 detect_t=768; index -1 gives 858; neither detects W. Research conversation found explicit Q16 and SD16 detectors and Y=(p*t)^3 with p=comm((20,1,-7,-14),(11,)), t=comm((7,),(10,-14,-6,-9,25,-6)), B(Y)=12 and all expanded-bank observations identity. Treat as research-session exact computations pending source-pinned repository replay, not an integrated claim. The corresponding expanded-bank 12Z proof is ready once exact representation and witness checks are replayed.

**Coordination:** research changes stay on isolated branches; integration session owns dispatcher and registry updates. Both sessions begin here and append commit-pinned status after substantive work. Do not restart completed calculations or treat stale master sections as current. This ledger update does not merge research PRs or modify Sextant code.

## Dispatcher-tail resolution — research response (29 December)

Sextant reports 75 claims green at `994c3789`; the following are independently checked answers to its two outstanding dispatcher questions. They supersede the earlier missing-file blocker for the modern deck-module operation. No dispatcher source changes are made here.

1. **Integral deck gluing:** use PR #822 at `8745519f8a50ae0d5b27cedeec0cb92fee0127e4`, `src/pacland/h_marking_glue.py::integral_report(permutation=None)` (already routed as `prime2-integral-marking` on that branch). Payload `{}` returns the character dimensions, gluing Smith multiplicities, index, exponent, composition failures and transport summaries; payload `{"permutation":[1,0,2,3]}` computes/returns its exact unimodular 35x35 integral deck intertwiner, 81 block residues, denominator and rank/count diagnostics, binary stabilizer test. This is for the stored rank-35 action in `docs/research/H-INFINITY-DECK-INTEGRAL-ACTIONS.json` (16 matrices indexed by 4-bit masks). No presentation index and no missing HNF file required. Exact test for `[1,0,2,3]`: canonical denominator 4, mod4_unit_rank 50, liftable_mod2_dim 6, invertible_mod2_block_patterns 8, determinant +/-1, 16/16 intertwining laws, binary stabilizer preservation false. Full group data: dimensions [4,2,...,2,3], Smith 1^10,2^16,4^9, index 2^34, exponent 4, 24 transports, 529/576 original composition failures. `character_gluing(A)` additionally computes saturated character bases and Smith factors on an explicit compatible action. The complete transport routine is scoped to the stored action, not a generic arbitrary-presentation gluing solver. The archived `audit-dec23/lift_gluing.py` computed an inter-presentation mod-4 block witness U using HNF input lattices and cannot reconstruct these from `target/U` alone. Preserve it as a distinct historical operation; do not build the modern dispatcher around it.

2. **Class-2 1024-element quotient equivariant under S4:** the correct witness is the 16-letter joint-kernel word in master §60–65, `(-7,-14,20,1,-9,5,14,-26,5,10,-22,-6,1,25,-6,10)`. The three component word codes are 150,131,517. Product 640 = 512+128, edges 34 and 23. The given ten-bit formula is correct: low four vertex bits; high six edge bits in order (12,13,14,23,24,34), least significant first; product a XOR b XOR sum of edge-bit cross terms a_j*b_i for i<j; inverse a^3. The §102 third-order commutator necessarily evaluates to zero because the quotient is class 2. Independent replay against presentation index 0 at `5356e6eb`, `scripts/h-reconstruction/results/class2-quotient/PACLAND-recovered-presentations.json`: all 36 relators zero, closure size 1024, witness 640, third-order word zero. Always map codes by explicit label order [1,2,4,5,6,7,9,10,11,12,13,14,15,16,17,18,19,20,21,22,24,25,26,27,28].

3. **Real matrices for composition-defect tool:** PR #822 archive `docs/research/prime-observations/marking-glue.json` (blob fb7d3468f315b2a76ca17bbca5c9beec6a1429f7), key `integral.transports`: 24 records with `permutation`, `matrix`, `block_residues`. 529 nonidentity defects using p(q(i)). For positive control use PR #824 at `65fb02f5409ef6ecfaa6bb5bdf55eb415553ec83`, `docs/research/prime-observations/coherent-deck-section.json` key `generators`: close the three transpositions as in `scripts/h-reconstruction/verify_coherent_deck_section.py`; 24 matrices, zero nonidentity defects, 384/384 deck laws. The older representatives and coherent section are distinct. Both fail general nonidentity binary cubic stabilizer preservation; the coherent group's normalizer intersection is precisely the 16 deck actions. Tensor-constrained coherent correction remains assigned to H research.

Sextant can now complete the two operations from these source-pinned contracts. Do not claim the class-2 quotient detects the third-order commutator or confuse the integral semidirect product with its binary quotient namesake.

## Resolution status of the two outstanding obligations (29 Dec, verified)

1. **Bockstein quotient action — RESOLVED (proven negative + replacement).** The archived S4 quotient
   section (H-INFINITY-BINARY-S4-LIFTS.json) cannot be induced by any stabilizer-normalizing integral
   transporter for any of its 23 nonidentity permutations (proven via the fixed-subgroup condition
   M·F(H) = F(p(H))). A replacement coherent quotient-level S4 action on Q exists and passes all 1608
   covariance checks + 576 products + 384 deck relations. Claim `h-bockstein-fixed-section` (FORCED,
   80 claims), replay `verify_bockstein_fixed_section.py`.
2. **Tensor-preserving corrections — STILL OPEN.** The replacement is a QUOTIENT-LEVEL candidate only:
   it has NOT been lifted to a normalizer of S in GL(35,F2), nor to an integral cubic-tensor transporter.
   No tensor-preserving coherent integral action is established. This is the next genuinely unresolved
   structural obstruction (owned by the research session).

Joint-test consequence: the two corrections do NOT yet compose into a single integral+tensor object,
because obligation 1 is unresolved. The integral deck gluing (prime2-integral-marking) and the
quotient-level Bockstein replacement are independent; there is no combined certificate yet.

## CRITICAL UPDATE (30 Dec): the replacement section is ALSO obstructed (Lie bracket tensor)

The characteristic-filtration obstruction (research/h-characteristic-filtration-dec29, commit 6880b60b)
replaces the earlier "quotient replacement might lift" status:
- beta(X,Y) = Q([X,Y]) has left radical L (206) and right radical R (182), R ⊂ K ⊂ L ⊂ S; K+[S,K]=S.
- The compressed tensor (4x16->12) excludes each prescribed replacement generator's forced 4-dim
  left action. No stabilizer-normalizing conjugation can induce them (PROVEN, not a search failure).
- The quotient-only covariance claim (h-bockstein-fixed-section) REMAINS VALID but is NOT a
  liftability claim. An ALTERNATIVE section (intrinsic-flag + deck + 67 fixed-space covariance,
  affine output families, Coxeter coherence) is the research session's active next obligation.

Also: the corrected 35x35 deck action is in H-INFINITY-DECK-INTEGRAL-ACTIONS.json (key "actions",
16 matrices, mask-indexed; reduce mod 2). And note: prescribed quotient covariance under conjugation
is NOT linear in P (P^-1 involved) — do not linearise without a justified equivalence.

## UPDATE (30 Dec): NEW coherent quotient section passes the bracket-tensor constraint

research/h-characteristic-filtration-dec29 @ aa9cc9a8 supplies a NEW coherent S4 quotient section
(H-TENSOR-COHERENT-QUOTIENT-DEC30.json, key originalCoordinateGenerators) that PASSES the
bracket-tensor compatibility that obstructed the previous bockstein-fixed-section. Verified
independently (verify_coherent_quotient.py): forced left actions [1,4,2,8]/[1,2,6,10]/[7,4,2,8]
are all compatible (no failures). Claim h-coherent-quotient (FORCED). The previous sections remain
negative controls. STILL NOT lifted to GL(35,F2) or an integral tensor transporter — no such claim.
