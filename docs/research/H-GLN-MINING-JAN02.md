# H × GLN — source-pinned mining and first operational result (2027-01-02)

Parent: dc81440ae4f1819ce300bf7cb64501d353ec7525 (H weak-patch checkpoint).
External source: https://github.com/constantterm/gln/tree/2e2c0bfdd88e
Independent audit: https://math.mit.edu/~drew/gln/ (6/8, 2 no verdict).
Semantic bridges: https://math.mit.edu/~drew/gln/bridges/index.html
Reading map (later source, not identical commit): https://hexagonmath.org/2701.00220v1
Do not treat source names or machine verification as semantic equivalence.
No GLN dependency imported; no new Lean build. Apache-2.0 external source.

## Round 1 — joint bounded-degree envelope, not sample interpolation

Source inspiration: Reciprocity/FontaineMazur/SatoTate/Statement.lean:
algebraicGroup uses all polynomial relations on a representation with a
cyclotomic coordinate. We instantiate a finite-degree exact counterpart on
synchronously marked matrices over Q or F_p, WITHOUT requiring the source's
arithmetic claims. Do not identify the bounded envelope with the group.
Existing h_algebra_closure.build saturates degree-one matrix spans; the new
operation extends this to every monomial through degree d on MULTIPLE
simultaneous shadows (mixed cross-relations, not independent group closures).

Let v_d(g) be the vector of all monomials in the entries of all shadow matrices,
including 1, degree <= d. Right multiplication by a fixed tuple of generators
acts linearly on v_d because substitution is linear in the entries.
Start with identity; retain an evaluation row only if independent. Expand each
retained word once by every generator. At termination W is invariant under
each right action, contains identity, and every retained row is an actual word.
Thus W is exactly the span of ALL positive-word evaluation rows. Invertibility
on the finite-dimensional ambient polynomial representation implies restriction
to invariant W is bijective, hence inverse words are included too. The
annihilator W^perp is exactly the degree<=d part of the vanishing ideal of the
given marked group. At most binomial(n+d,d) rows are retained, where n is the
total number of matrix entries. This is a rank bound, not polynomial runtime in
n,d jointly. The output includes row-producing words, monomial indices,
relations and closure count. No inference from finite held-out success.

## Actual H result — rational closure loses an integral cross-shadow relation

Use the archived index-0 presentation and A,B maps from
scripts/h-reconstruction/finite_bank_ambiguity.py (all 36 relators replayed).
Write each affine shadow as (s,a), action x -> s*x+a, s=+/-1; write second
as (t,b). Then the exact joint image is the index-two subgroup

    a+b = [s=-1]+[t=-1] (mod 2).

Necessity: parity is additive under multiplication, and all 25 generator
images satisfy it. Sufficiency: words (1,6,1,6), (5,6,5,16), (1,6,7) give
translations (2,0), (0,2), (1,-1), spanning the index-two lattice a+b even.
Generators 1 and 7 give independent reflection signs, hence a representative
of each of the four sign cosets. Every admissible pair is therefore realised.
No assertion about the kernel of this map on the original group.

Over Q the parity condition vanishes from the Zariski envelope: for each
sign pair the translation coset contains a translate of 2Z^2, Zariski dense
in A^2 (successive univariate root argument). Thus the exact joint rational
vanishing ideal is just the two affine matrix form ideals plus s^2=t^2=1.
Its bounded Hilbert ranks are 1,5,13,25 for d=0,1,2,3, or 2d^2+2d+1
for all d>=0. Proof: use basis s^i t^j a^k b^l with i,j<=1 and total degree
<=d; no cancellations across the independent sign evaluations. This is
not a reconstruction of the full H.

Odd p: 2 is invertible, so the reductions of the two independent translations
generate both full axes; four signs give 4p^2 elements. For 2^r, r>=2,
signs still distinct and parity survives, giving 2*(2^r)^2 elements. At mod2
the 2x2 affine matrix realization loses the sign entirely: 4 elements.
The rational closure and every odd-prime image miss a genuine joint integral
constraint; the dyadic compatible data preserves it. Do not confuse the
mod2 matrix image with the abstract dihedral quotient retaining sign.

Independent checks: actual relators and explicit words; rational Hilbert
formula and 100 held-out sign/translation points; explicit finite image
enumeration with independent column-first modular rank; negative missing
channel and singular input; dyadic enumeration. Degree-3 Q rank 25/165,
F3 rank 23/165 (finite-field polynomial identity), F5 rank 25/165, F2
rank 4/165. This directly connects the algebraic-group envelope to the
existing prime/dyadic H work. It is not merely a finite sample fit.

Replay:
    PYTHONPATH=src python -O scripts/h-reconstruction/results/deck-prime-bridge/verify_polynomial_envelope.py

## Mining queue — import by dependency, not the whole 100 GB export

External paths below are relative to the pinned GLN commit. Observed means
source read, not ported or accepted as a H theorem.

| Priority | Source | H connection / acceptance boundary |
|---|---|---|
| 1 | Reciprocity/FontaineMazur/SatoTate/Statement.lean; Results/Clauses/GaloisRepresentations/SatoTateLaw/Statement.lean | Polynomial envelope implemented above. Next retain integral saturated evaluation lattices, not only fields; extract Smith invariants and compatible prime-power constraints; test on actual joint A/B and then deck rank-35 data. Sato-Tate statements are about geometric Galois representations, not arbitrary PACLAND primes. |
| 2 | AutomorphicForms/GeneralLinear/NumberFields/Statements/LanglandsGroup/Uniqueness.lean; CharacterComparison.lean; Shape.lean | Observed sameQ/isogenousQ/isomorphic/lifts (requires model, Footing and Flat=bottom for full isomorphism). Trace Unique.t_same, Unique.t_isog, Unique.t_lifts, Unique.Image.t_canon dependencies. Extract finite compact-group character/center gluing analogues; compare to actual H rank-35 gluing and tensor transport; negative controls differing central extensions. Never identify character equivalence with a marked tensor isomorphism. |
| 3 | GaussianModel/Foundations/PlanarCrossing/{Defs,Main,Compression/Diagonal}.lean | Observed Claim is negation of asymptotic CrossingBuilt with thin Boolean networks, nearSpan over Q. Need exact translation of H cut geometry, coefficient domain and approximation norm. Start from two-cut rank controls, then audit compression, universal evaluator, sorting, packing, narrowing. A single cut rank bound does NOT prove mixed-cut approximate-sum theorem. Re-evaluate downgraded complexity-deficit only with actual matching hypotheses. |
| 4 | GaussianModel/Foundations/Curve/Defs.lean | Observed Curve uses World/Sheaves/Places, injective A, rank translation and genericity. Trace existence constructors and finite approximations; compare H relational rank functions and shell data, enforce independent holdouts. Do not assume arithmetic curve equals H geometry. |
| 5 | AnabelianGeometry/, section conjecture; MIT bridge statements | Locate punctured group, local section realizability, descent, exact field/curve hypotheses; use for candidate reconstruction and counterexample detection, not universal H. |
| 6 | PCurvature/; MIT BridgesPCurvature (8/8) | Inspect affine-line bridge hypotheses and finite-field differential conditions; potential differential closure tools, not evidence every H p-adic lift exists. |
| 7 | PadicHodgeTheory/, Reciprocity/, Motives/, ForMathlib/ | Locate reusable module filtrations, integral descent, Frobenius compatibility, finite generation, cohomology, deformation. Start with standalone Mathlib-only dependencies. H rank-35 tensor-lift and dyadic saturation are target acceptance tests, not names to match. |
| 8 | AutomorphicForms/, Functoriality/, GaussianModel/Ramanujan/ | Trace operator, tensor product, Hecke and expansion bounds. Golden Gates and operator spectra first; Yang–Mills B only if same interacting Wilson projected channels and physical clock are proved compatible. No generic Selberg-to-YM inference. |
| 9 | comparator.json, Challenge.lean, Results/All.lean, MIT bridge exports | VVS/Sextant: independent statement comparator, theorem dependency slicing, source/claim hash, three-axiom allowlist, independently derived Mathlib-only statements. Separate existing tower, don't upgrade globally; check actual local toolchains first. |

Next executable: integral/lattice envelope (including torsion and divided
congruence constraints); benchmark the index-two A/B obstruction against field
envelopes, then test rank-35 deck/cubic data with degree and memory budgets.
In parallel research sessions may trace the source dependencies independently,
but this round made no mesh dispatch or Mac native run. Integration session
should replay and reconcile with its newest branch before merging.

## Round 1b — integer evaluation lattice (implemented, same branch)

The rational vector-space closure skips divisibility constraints. Extend
the exact algorithm to the Z-module spanned by evaluation columns, retaining
an actual word if and only if it enlarges the column Hermite normal form.
Use the generators AND their inverses (unimodular integer matrices).
The induced integer linear maps are closed on the terminal lattice, so
the terminal lattice is the exact integer span of every word evaluation.
Termination follows from the ascending chain condition for submodules of
Z^N, not the rational rank bound. No general small runtime is asserted.
Smith invariants give index in the saturated rational lattice, not number
of missing group elements or a finite group order.

Actual joint H (two dihedral shadows):
* d=1, rank 5, Smith [1,1,1,2,4], saturation index 8.
* d=2, rank 13, Smith [1,1,1,1,2,2,2,2,2,4,4,8,16],
  saturation index 65536 = 2^16.

Independent exact check: each sign coset is a translate of the lattice
generated by (1,-1),(0,2). In two integer coordinates the monomial evaluations
are polynomials of degree at most d in each. Multivariate forward-difference
Newton interpolation expresses every integer-coordinate evaluation as an
integer combination of the (d+1)^2 grid evaluations per sign coset (binomial
coefficients are integers even at negative integers). Direct HNF of the
4*(d+1)^2 grid columns matches the word-saturation HNF, and the Smith factors
match. Thus the integral index is certified independently of orbit expansion.
In degree one an explicit joint congruence is 2(a+b)+s+t-2 = 0 mod 4.
This is invisible to the rational ideal and expresses the dyadic coupling.

The new dispatcher operation supports mode field (default) and integral.
The latter requires SymPy and unimodular input. Next use the HNF and Smith
data to compute congruence-separating probes on the actual rank-35 marked
deck/cubic system; keep explicit feature budget because degree 2 on 35x35
entries is far too large for naive dense enumeration.

## Round 2 — actual rank-35 deck coordinate ring, integral quadratic selectors

The 35x35 degree-two feature count is binomial(1227,2)=752151 including
constant and linear terms. Avoid the dense feature space entirely: transpose
to the 16 known deck states. On a finite integer point bank P, let E_d be
the Z-module of evaluations of all monomials of degree <=d, as functions on P.
E_1 is generated by constant 1 and all coordinates. E_(d+1) is generated by
componentwise products E_d * E_1 (bilinearity, and every monomial factors).
Keep actual monomials when they enlarge HNF, not dense tensors. This compresses
the feature algebra exactly and yields minimal-degree saturation tests.

Actual H data H-INFINITY-DECK-INTEGRAL-ACTIONS.json: all 256 products satisfy
A_i A_j = A_(i xor j). Degree 1 evaluation lattice rank 16, Smith
1^11,2^3,4^2, index 128. Degree 2 has Smith 1^16, index 1. Only 19 retained
degree-1 monomials and 24 retained degree-2 monomials required on this ordered
bank. Thus EVERY integer-valued function of the 16 deck states is the
restriction of an integral polynomial of total degree <=2 on matrix entries.
The least degree for ALL integer functions is exactly 2 (degree 1 index 128).
Not a minimal coordinate count claim. Not a lift of the cubic transport.

Constructed all 16 explicit integral quadratic indicator polynomials, checked
all 256 evaluations. Certificate H-GLN-DECK-SELECTORS-JAN02.json. Smith
decomposition (SymPy 1.14) produces a right inverse over Z; the verifier
also checks direct HNF of linear columns and products of its 16 basis vectors,
independent of greedy monomial selection. Duplicate-state negative control
has rank 15, correctly refuses selectors. No reliance on a GLN headline.

Replay:
    PYTHONPATH=src python -O scripts/h-reconstruction/results/deck-prime-bridge/verify_gln_deck_ring.py

Generic finite-coordinate-ring mode accepts integer point rows, degree and
optional selectors. Finite bank must be explicitly supplied and complete for
any group-wide conclusion. Next apply finite feature ring to 384 candidate
markings (increase max_points deliberately, restrict coordinate banks) and
the exact deck/cubic transporter search; use selectors to isolate obstruction
fibres, not to assume an arbitrary integral transport exists.

Smith-decomposition selectors initially had coefficients above 10^20.
Exact LLL on the integer relation kernel and nearest-plane shortening reduces
the stored maximum absolute coefficient to 6, with 6–21 nonzero terms per
selector. All 256 stored selector evaluations are checked again. LLL is
a compression heuristic, not a minimal coefficient/term-count claim.

Committed dispatcher field/integral modes were separately exercised via
h_tools.run from fetched dependencies, and h_reconstruction.replay returned
REPLAYED under PYTHONOPTIMIZE=1. This is not a full package or native Lean build.


## Yang–Mills-first GLN extraction — sharp paired fusion

2 January 2027: [research branch and written proof](https://github.com/robmitchellengineering-hub/pacland/blob/b6cc9a39d9efdba5276b04445f25de8ffdddb34f/research/yang-mills/GLN-SHARP-WALSH-JAN02.md), [exact H-style replay](https://github.com/robmitchellengineering-hub/pacland/blob/b6cc9a39d9efdba5276b04445f25de8ffdddb34f/research/yang-mills/check_gln_sharp_walsh.py), [canonical YM checkpoint](https://github.com/robmitchellengineering-hub/pacland/blob/fc61009f8f5324159f4af35a1c620c2562cc2abf/research/yang-mills/START-HERE.md). Same audited GLN pin 2e2c0bfdd88ec0fd0bc137d3b503558aeb2d7474; specific compact-group, Gram isometry, quadratic squares, positive adjoint, tensor-power, rank-condition and finite-fibre definitions inspected and blob-pinned in the report. Direct transferable H capability: exact Schur overlap of two invariant spaces differing by one swapped slot, zero for inequivalent irreps or d^-2 triple-projection scalar for equal dimension d, independent of multiplicities. Universal complete Walsh bank contraction 3/4 (all-positive Gram), 13/16 (mixed orientations; 5/8 for inequivalent pairs), with equal one-dimensional slot pairs retaining only empty label. Disjoint transpositions allow multiplicative attenuation over replica pairs; this is the correct type of input for GLN tensor-power estimates IF same normalized exterior overhead is subexponential. Exact continuous SU2×C₂, six-valent and four-replica checks pass. Covers the disconnected scope omitted by the earlier Lie simplicity assumption at operator-bank level. Applied to actual ordered periodic unnormalized Wilson local-source bank; B/global denominator/coherent sum still open. Not merged or registered as native Lean; Mac should integrate and replay. YM first; after actual normalized exterior comparison revisit the deck/cubic integral transporter queue. No claim GLN solves YM or H.


## Yang–Mills-first GLN extraction — genuine normalized component resummation

2 January 2027: [proof and exact source pins](https://github.com/robmitchellengineering-hub/pacland/blob/98a31adc31ba0220c7e8f883a32cc9ea2fe7ee16/research/yang-mills/GLN-NORMALIZED-DELETION-JAN02.md), [exact replay](https://github.com/robmitchellengineering-hub/pacland/blob/98a31adc31ba0220c7e8f883a32cc9ea2fe7ee16/research/yang-mills/check_normalized_replica_components.py), [canonical checkpoint](https://github.com/robmitchellengineering-hub/pacland/blob/5426969c76cc9da600dee599634734b5d92572da/research/yang-mills/START-HERE.md). GLN pinned automorphic TensorPowerTrick (actual product closure required), ProductsInHull.trans/of_nsmul, IntersectionPositivity positive cone monotonicity, SitePartition declarations inspected. New H/YM operation: exact product-Haar centered active-component decomposition with exterior vacuum summed into the actual retained-face partition. Best of four slab directions and actual site-reflection dissemination give I^(|S|/2) Z_deleted/Z≤C_G^|S|, bare doubled normalized deletion factor ≤(C_G² I)^|S|. This supplies true full-law normalization for each connected component with local face marks. Best translated partial slab and patch compression further give summable normalized geometric bounds on shell-rich and surface-rich components at running β, suppressing even all their absolute count. Controls use exact continuous SU2 book polynomials (two signed component contributions), S3 subset slab and orientation counts; no GLN import/Lean. Remaining dense bulk shell-poor and patch-poor cores need actual signed resummation, pairWord lowering and B still open. This narrows the actual normalization problem, not a new equivalent gap criterion. Preserve separate research branch for Mac integration.


## Yang–Mills-first GLN extraction — mixed tilts, non-Abelian repair and actual dense bulk bound

[Proof and source pins](https://github.com/robmitchellengineering-hub/pacland/blob/1f9e0133c6f649f7f45f63cba524a978bd466059/research/yang-mills/GLN-BULK-BIANCHI-JAN02.md), [exact replay](https://github.com/robmitchellengineering-hub/pacland/blob/1f9e0133c6f649f7f45f63cba524a978bd466059/research/yang-mills/check_bulk_bianchi_repair.py), [canonical checkpoint](https://github.com/robmitchellengineering-hub/pacland/blob/b1e9194ebec88ff7bcf51309bef31da7003b13ac/research/yang-mills/START-HERE.md). Parent 98a31adc. GLN audited pin additional PlaneNet word splicing/Set.CardLE/SitePartition declarations inspected; no import. Actual colored deletion/partial-tilt site fold gives uniform mixed moment with normalized I^|D| saving in doubled law. Non-Abelian gauge cube repair bounds f by 5 times other five faces, four disjoint witness shells; any bad cluster size≤4 can be repaired, six-face link star blocks this. Supercritical sparse tilt and bad cluster resummation prove normalized individual dense bound |Cγ|≤4M(K'I)^b e^(−I²(f−2)/2). Exact injective BFS boundary code gives binomial count and actual normalized summation for b/f≤I²/(16log(1/I)) or ≥2HI; intermediate hole density remains. 4096 S3 cube checks, 72954 periodic witness checks, six-star obstruction, 1041 boundary codes, 96 mixed masks PASS. H operational candidate: noncommutative local replacement witnesses and injective shell enumeration, scoped to actual cube incidence. No native Lean/B; next signed intermediate hole resummation, YM first.

## Jan 2 · Linux integration of the three 1f9e0133 controls

Registered h-gln-walsh, h-gln-deletion and h-gln-bianchi. The H replay function returned REPLAYED for all three under Python 3.12 -O with NumPy and SymPy. Scripts and three import dependencies use the original Git blobs. The verdict covers the finite controls only. No standalone run of any earlier checker. See the integration branch's research/yang-mills/openai/{ColoredMoment,PublicColored,BestSlab,CubeTransport}.lean for separate Lean results. The colored bound requires cuts and both partition bounds. B remains open.

## 2 January 2027 · Sparse physical cuts

[Proof and physical proposal](https://github.com/robmitchellengineering-hub/pacland/blob/1be4c0003ef71eee536f090a7bf1c8a73863537d/research/yang-mills/SPARSE-PHYSICAL-CUTS-JAN02.md) at 1be4c000. Seven scalar Lean 4.35 reports use only propext, Classical.choice and Quot.sound. Sparse.sparse_ordered transports one late signed test per source through mesh then volume using reflection positivity inequalities. Choose common good periods before invoking constructed. The new input is a net loss of conditional variance across a physical slab, including the opposite boundary gain. A raw disjoint local score vanishes by integration by parts. Use the projected score of the boundary marginal. Missing are the actual uniform loss estimate, finite Wilson RP and smearing adapters, dense probe and spectral bridge to CommonPlant. B remains open, reg and h explicit. H control h-sparse-return is synthetic only.

## 2 January 2027 · Periodic reverse bound and slow-band search

[Proof and verification](https://github.com/robmitchellengineering-hub/pacland/blob/4bc74832f86702fa188cdb813d181f89a0547800/research/yang-mills/WILSON-REVERSE-BAND-JAN02.md) at 4bc74832. Lean 4.35 checked seven scalar and finite-sum results including Wrap.filtered, only propext, Classical.choice and Quot.sound. Written Gram compression of the two shifted RP matrices bounds the reverse part of the signed defect by R_(2H)/(H−n−1)². This does not estimate the far-plane conditional gain separately. Two squared reflected polynomial residuals now suffice to test the slow band with an additive 1/s schedule for the first s probes and lags. Step is two physical units, Q=q^4. Banks.at_cut is in YM/Extraction/Pairs.lean. Wilson adapters, dense probe passage and especially vanishing of those residuals on the same four-dimensional family remain open. Preserve reg and h. No gap claim. H replay h-wilson-wrap is a 1+1 dimensional S3 control only.

## 2 January 2027 · Signed Wilson filter response

[Proof and controls](https://github.com/robmitchellengineering-hub/pacland/blob/89f0de51cd1a7e4ebe0de8f288599f3193446d48/research/yang-mills/WILSON-FILTER-RESPONSE-JAN02.md) at 89f0de51. FilterCost.lean (Linux 4.35, propext, Classical.choice, Quot.sound only) proves charge, entry_floor and projected. Written normalized half-slab derivative subtracts the full-law mean score. Project out coefficient tangents before estimating connected responses. Entrywise absolute costs with a fixed floor cannot close the filter. A finite S3 Wilson cylinder also shows total variation >1 at order 48 despite small optimized endpoint costs. These are obstructions to general methods only. Actual four-dimensional signed endpoint control, Wilson adapters and B remain open. Preserve reg and h.
