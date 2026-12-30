# H-infinity operational handover — Dec 28 research branch

## Read first
This is a handover for the deck-relative completion of the marked group, not a proof of a universal object behind all mathematical structures. Do not overwrite existing Sextant H implementations. Reconcile against H-SHARED-RECONCILIATION-DEC28.md and current integration branch. All paths below relative to docs/research unless specified.

## Authoritative proof route
H-INFINITY-DECK-LOGICAL-AUDIT-HANDOVER.md is the dependency map. H-INFINITY-DECK-FILTERED-DIAMOND-THEOREM.md is the filtered confluence argument. H-INFINITY-DECK-MINIMAL-RELATION-THEOREM.md supplies the minimal pro-p presentation. H-INFINITY-DECK-FILTERED-GEOMETRIC-LIFT.md supplies the exact syzygy. Formalize these rather than repeating discovery. Main target for every prime p: augmentation graded completed group algebra of K^pro-p is T(F_p^35)/(contractions Omega). Hilbert series 1/(1-35t+35t²-t³). Do not identify filtered algebra with homogeneous algebra. Do not identify augmentation filtration with lower p-central filtration.

## Independent certificates
- H-INFINITY-DECK-SNF-INDEPENDENT-AUDIT.json: 21978 operations, zero errors.
- H-INFINITY-DECK-MAGNUS-REPLAY.json: exact quadratic coefficient replay.
- H-INFINITY-DECK-GEOMETRIC-INDEPENDENT-AUDIT.json: 20825 tensor entries, zero mismatches.
- H-INFINITY-DECK-REWRITE-SPAN-AUDIT.json: rational localized and characteristic 3 span checks.
- H-INFINITY-DECK-OVERLAP-INDEPENDENT-AUDIT.json: 33638 memoized cubic normal forms, zero residual.
- H-INFINITY-DECK-PRIME-RELATOR-SELECTION.json: explicit original relator selections at 2,3,5,7,11,13,17,19.
- H-INFINITY-DECK-FILTERED-DEGREE2-REPLAY.json: full coordinate degree2 elimination at 2,3.
- H-INFINITY-DECK-FILTERED-CUBIC-PROJECTION.json and H-INFINITY-DECK-FILTERED-DEGREE6-PROJECTION.json: restricted coordinate substitution tests.
- H-INFINITY-DECK-FILTERED-RESIDUAL-PROJECTION.json: actual residual series through degree4 on axes 16,26,34.
- H-INFINITY-DECK-COEFFICIENT-ORACLE-AUDIT.json: 9240 selected comparisons, zero errors.

## Proposed operational API (not yet integrated)
selectPresentation(p): original marked relator indices, pivot coordinates, prime, source hash. Use deck_prime_relator_selection.js.
coefficient(p, word): 35 residual coefficients and elimination checks; use deck_filtered_coefficient_oracle.js, whose current return is 350 selected elimination coefficients followed by 35 residual coefficients. Cache by prime, marked presentation hash, coordinate basis hash and word. Reject nonprime, invalid axis, empty word unless explicitly implemented; JS Number arithmetic needs safe modular bounds or BigInt.
normalForm(p, precision, expression, rules): use filtered_normal_form_reference.js; precision excludes words of length >= precision. Require order validation and certificate of confluence for canonical equality claims.
gradedDimension(n): exact BigInt recurrence, a0=1, a_n=35a_(n-1)-35a_(n-2)+a_(n-3), negative indices zero.
filteredRules(p, precision): still to integrate; extract full residual quadratic basis, apply constant row transform to entire series, verify against prime-local leading order. Do not substitute projected basis or homogeneous rules for actual filtered rules.
verifyOverlap(p, precision): still to execute on actual full-coordinate filtered rules at precision >=5. Exact geometric lift plus formal Diamond lemma is the stronger theorem route; numerical replay is engineering regression, not necessary for all-order proof once formalized.

## Formalization priorities
1. General completed coefficient algebra and filtered single-overlap lemma.
2. Exact geometric syzygy transport, including vanishing coefficient augmentations.
3. Minimal pro-p presentation and coordinate invariance.
4. Instantiate all-prime theorem from checked concrete certificates.
5. Keep binary mixed Lie and odd-prime semidirect tracks separate; audit H-INFINITY-LEAN-PROOF-SPINE.md and H-INFINITY-ODD-PRIME-REVERSE-MAP.md before claiming completion.
No sorry, new axioms, or FORCED status without checked hypotheses and kernel build.

## Engineering acceptance
Full-coordinate degree-four overlap regression, reproducible tests for oracle, safe modular arithmetic, stable source hashes, API integration, independent clean checkout replay. Current oracle tests are selected projected words, not exhaustive. Current reference reducer tests are synthetic. No Lean build has been performed in this branch. This handover is ready for coordinated formalization and integration, not a claim that only Lean remains. 
