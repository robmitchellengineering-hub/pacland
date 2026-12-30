# H reconstruction · 27 December 2026

## Recovered interrupted session

The prior session completed three commits of exact reconstruction work (1ebc16dc, 3a2fa34e and f0c76da0). Its final compact-completion proof and checker were recovered after the interruption, replayed against the current branch inputs and saved in [OBSERVABLE-COMPLETION.md](OBSERVABLE-COMPLETION.md) and [observable_completion.py](observable_completion.py). No claim is made to have restored the original executor's temporary files.

* [Observable completion](OBSERVABLE-COMPLETION.md) determines the compact object separated by all finite 2-group quotients and all regular loop representations. Every distinct regular real slope gives an independent SU(2) factor. The reversal selects t=2, leaving the pro-2 completion times SU(2). This is a determination under explicit observation and compactness hypotheses.
* [Loop forcing](LOOP-FORCING.md) classifies every regular signed representation satisfying the specified trace symmetries up to conjugation and sign character. The reversal selects t=2 without imposing numerical angle or edge equivariance. [Six directions](SIX-DIRECTIONS.md) independently checks the fixed-angle model and stores all 36 liftable completions.
* [Arithmetic forcing](ARITHMETIC-FORCING.md) checks all 192 allowed colourings through norm 29 with independent choices on each of the four triples. All succeed only at A=5, C=13 and each triple=17, in one rotation orbit. Minimal prime height is 17, conditional on the stated parity and face rules. That note also gives local rigidity with two path comparisons.

The historical deck order is recovered. A separate distinct-prime marking still requires a labelled path and an anchor. The common kernel of the pro-2 and all-slope representations remains undetermined. The parallel [central-lift rank test](https://github.com/robmitchellengineering-hub/pacland/blob/5ff8100eded696d8125f8fb87f38cf3a4375e7a1/scripts/h-reconstruction/results/deck-prime-bridge/CENTRAL-LIFT-AUGMENTATION-TEST.md) on research/h-family-kernel-dec27 is a separate executable specification, with no computed rank result in that commit. Do not redo existing certificates.

Replay the new work in this directory:

```sh
python3 verify.py
python3 six_directions.py --export | cmp - six_directions.json
python3 loop_forcing.py
python3 palette_forcing.py
python3 local_rigidity.py
python3 observable_completion.py
```

The recovered arguments are paper proofs supported by exact Python and SymPy. No new Lean certification or implication for the four-dimensional Yang–Mills spectral gap is claimed.

## Earlier results

27 December 2026 · [Deck recovery and splitting](DECK-ORIGIN-AND-KERNEL.md) · [Residual kernel theorem](RESIDUAL-KERNEL.md) · [Short-word verifier](short_kernel.py) · [All twelve pairs](short_kernel.json)

## New decision test

In the based presentation 0, request a projective comparison of the following two products, in the same frame and with the same fixed generator numbering.

    g₁₀ g₁₂ g₁₄     versus     g₁₄ g₁₂ g₁₀

**Within the specified real family ρₜ and assuming dense image, equality holds exactly at t = 2.** This takes one comparison of two based paths. It is not a measurement obtained independently of the model. Do not confuse the generator number 14 with an arithmetic order or the generator number 10 with a raw exchange label.

At t = 2 both products have signed primitive numerator (3,6,6,2). The relative word

    s = [10,12,14,−10,−12,−14]

has raw path [10,−3,12,14,−10,−12,3,−14]. It has π(s) = 1 and ρ₂(s) = +1. The degree-one coefficient in [the residual calculation](RESIDUAL-KERNEL.md) is

    D(s) = (−720,144,1728) / 1105.

In particular s is nontrivial and has infinite order in G, since a nonzero rational additive character cannot detect torsion. This distinguishes an equality in a representation from a relation of the group.

### Why the test works

Form the polynomial numerator of the relative word before normalization. It is nonzero for every real parameter. The three imaginary components vanish together exactly when the two paths have the same projective direction. Their monic gcd is t²(t−2)(t+1)². The script also verifies that the signed image has size one at 0 and exactly 24 at −1 by exhaustive closure under all generators and inverses. These exclude both alternatives under the density hypothesis. The test applies in the real parameter chart, with no claim about extra components of the representation variety.

The competing dense lift in §4 of [the earlier note](DECK-ORIGIN-AND-KERNEL.md) sends g₁₀ and g₁₄ to central elements. It passes this reversal test automatically. Thus density alone outside the family is insufficient. A response also does not break the prime reflection. The archived bit order is known, while an independent arithmetic marking is still missing.

## Shortest length in the specified generators

**Proposition.** Six is the minimum word length for a nonidentity element of K = ker(π,ρ₂) in the 25 based generators and their inverses. Even replacing signed identity by projective identity gives the same minimum with π fixed. Every nonidentity witness through length six is detected at first derivative order. Consequently no nonidentity word of length at most six in ker π is projectively invisible at every real slope.

**Finite proof.** Orient free cancellation and all cuts of cyclic conjugates of the relators and their inverses by decreasing shortlex order. Add a bounded number of consequences. When two replacements apply to the same word, their outputs represent the same group element. This proves validity of each derived rule by induction, including contained replacements. All steps decrease shortlex. Neither confluence nor a complete word problem algorithm is assumed.

Split any word of length at most six as u v⁻¹ with each side of length at most three. Reduce the two sides separately. There are 127,551 input strings of length at most three, including the empty string. The 1,246 rules leave 70,155 irreducible strings, distributed as 1, 44, 1,740 and 68,370. Using the pair (π, projective ρ₂) gives 70,131 singleton buckets and 12 doubletons. Every doubleton has lengths 3 and 3. Equal reduced strings represent the same group element. For a word shorter than six, at least one side has length below three even before reduction. It cannot hit a doubleton with a different string.

The 12 doubletons give 12 relative words. Each has signed identity at 2 and a nonzero derivative. In six cases the monic imaginary gcd is the polynomial above. In the other six it has the extra factor (3t²+2t+1)²/9, which is everywhere positive on the real line. The same real-root test therefore works for each pair. The twelve pairs are counts for this reduction procedure, without a claim of twelve distinct conjugacy classes. ∎

## Stronger finite separation through length eight

The [radius-four replay](radius_four.py) uses the same reduction with width four, deriving 4,273 sound rules. The key is now the triple (π, projective ρ₂, projective ρ₃). The numbers of irreducible words for lengths 0 through 4 are respectively 1, 44, 1,740, 68,370 and 2,685,262. To enumerate length four it suffices to require an irreducible length-three prefix, an irreducible length-three suffix and no four-letter rule for the word itself. This covers all possible left-hand sides of the rules. All comparisons are exact. Hashes are used only to collect candidates and every collision is retained.

Across the 2,755,417 surviving words, the first two components of the key have 36 colliding pairs of total length six, 96 of total length seven and 1,316 of total length eight. These counts include contexts such as a common prefix, so they are not counts of inequivalent kernel elements. The 36 pairs at length six include the earlier 3+3 pairs as well as 2+4 splits. **All 1,448 pairs separate under the third component.** Thus the triple is injective on this finite word ball. This argument also proves that all the survivors represent distinct elements of G, since the three maps respect its defining relations.

For any word of length at most eight giving joint identity, split it as u v⁻¹ with each side of length at most four. Their reduced forms must agree by the verified injectivity, so the word was trivial in G. In particular the intersection of ker π with the projective kernels at *every* real slope has no nonidentity element of length at most eight. This is a finite bound and does not establish global faithfulness. Slopes 2 and 3 are evaluations of the model, not independent observations of a preferred slope.

## State and next operation

* The four bit labels, all 24 archived rotations and the distinction between the labels and a prime marking are in [the deck note](DECK-ORIGIN-AND-KERNEL.md).
* The joint kernel splits as K ⋊ F₁₇. The abelianization of K and every successive lower central factor admit additive ℤ[1/1105]³ quotients. This proves failure of finite generation of K. The standalone [Lean file](../../../../pacland-proof/PaclandProof/ResidualKernel.lean) checks the abstract section and rational-coordinate reductions. The concrete word certificates are exact Python and the general group arguments are on paper.
* K has dense simultaneous image at every finite list of distinct integer slopes ≥ 3. Adding extra slope data may separate elements hidden at slope 2. It does not by itself select the physical representation.
* For the search across **all** slopes, any new nontrivial word in ker π invisible throughout the family must have length at least nine. For a 4+5 search use a streamed fifth letter against the radius-four table, test the first derivative and then all three polynomial coordinates. An all-slope survivor needs a separate nontriviality proof in G. A freely reduced word alone is insufficient.
* For the arithmetic problem, seek an operation on the archived covers with a specified provenance independent of the quaternion table. A path on the four labels reduces 24 possible prime labelings to two. An independent vertex anchor then selects one. No assertion about the four-dimensional Yang–Mills gap follows from these H calculations.

Run the commands in [the residual note](RESIDUAL-KERNEL.md), then from this directory run

```sh
python3 short_kernel.py
python3 short_kernel.py --export | cmp - short_kernel.json
python3 radius_four.py
```
