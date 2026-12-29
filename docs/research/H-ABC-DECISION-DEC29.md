# What abc buys the H programme

29 December 2026 · Research decision for the index-zero presentation G

**Keep the reconstruction programme. Use abc for one quantitative corollary. Pause the search for a universal prime list or a preferred geometry.** The immediate question is whether a specified reading follows from the others and what it costs to resolve the remaining choices. The experiment below separates an arithmetic consequence that many systems share from a precise limit on recovering one reading of G.

This revises the priorities in [master §98](H-RELATIONAL-RENORMALISATION-MASTER.md) and applies the tests in [the philosophy notebook](H-INFINITY-RECONSTRUCTIBLE-UNIVERSE.md). It makes no universality, novelty, physics or local Lean claim.

## 1. Source check and decision

For positive coprime a + b = c and any ε > 0, use **c ≤ Kε rad(abc)^(1+ε)**, where rad multiplies distinct prime factors once.

- [OpenAI manuscript, introduction and integral probes](https://github.com/openai/math/blob/main/preprints/The-abc-conjecture-December-11-2026/build/main.tex) and [Lean endpoint](https://github.com/openai/math/blob/d8a83e95f278/lean/OAI/NumberTheory/ABC/Main.lean). The endpoint invokes a rational reduction and a finite obstruction. The manuscript uses simultaneous congruence and size constraints on common probes. Its explicit threshold involves six iterated powers of two. The [independent check](https://math.mit.edu/~drew/abc/index.html) reports success on the formal statements at d8a83e95f278.
- [Alpöge–Anonymous–Claude rational statement](https://math.mit.edu/~drew/alpoge-anon-claude/projects/11-abc-roth-subspace-class-groups/logs/AbcInequalityRationals.lean), [proof endpoint](https://github.com/AndrewVSutherland/alpoge-anon-claude/blob/main/projects/11-abc-roth-subspace-class-groups/src/P/AbcPolynomialMethod/AbcOverRationals/RationalAbcTheorem.lean) and [independent check](https://math.mit.edu/~drew/alpoge-anon-claude/projects/11-abc-roth-subspace-class-groups/). This version gives ε = 1/(n+1) and K = tower₃(12n+90). Smaller ε imply the intervening exponents. Even this bound swamps our finite examples.
- [Earlier work on primitive prime divisors in dynamics](https://arxiv.org/abs/1208.2989) is relevant context. The argument below is self-contained apart from the indicated use of integer abc. Neither the broader Vojta statement nor the full arithmetic tensor machinery is required. I inspected the sources and verification reports, without rebuilding either Lean library.

**Why this matters.** A fixed complete prime support gives a height bound. A few observed primes give no upper bound on the missing support. In §11 the displayed 323/460 already reveals 137 by subtraction. Recovering 137 from that fraction cannot count as blind prediction.

## 2. A genuine arithmetic application

Take the archived signed quaternion representation ρ of G. For a word with integer quaternion numerator q = (s,x,y,z), take the reduced fraction

    u/v = s² / (s²+x²+y²+z²).

This is the squared real part after normalisation. It loses sign and axis information. Exclude coordinates 0 and 1. All generator norms have prime support inside {5,13,17}. Quaternion norms multiply and inverse letters use conjugates up to positive scale, so the same restriction holds for v for every word. This is a different set of primes from the shell experiment.

Let uⱼ/vⱼ be the coordinate of the word raised to 2ʲ, starting at j = 0. Squaring a unit quaternion takes its real part h to 2h²−1. Put tⱼ = |2uⱼ−vⱼ|. Then

    uⱼ₊₁ = tⱼ²,   vⱼ₊₁ = vⱼ²,   vⱼ₊₁ − uⱼ₊₁ = 4uⱼ(vⱼ−uⱼ).

The denominator is odd. Coprimality gives gcd(tⱼ, 2uⱼ(vⱼ−uⱼ)vⱼ) = 1, so the next fraction is reduced. Each prior t enters the numerator and subsequently the complementary numerator. All t values are therefore pairwise coprime and coprime to the original triple.

**Without abc.** For any p dividing v₀, put yⱼ = 4uⱼ modulo p. Then yⱼ₊₁ = yⱼ². From j = 2 it is a fourth power. Neither 2 nor −2 is a fourth power at 5, 13 or 17, by direct residue enumeration. Thus tⱼ = 1 is impossible from j = 2, since it would give yⱼ = ±2. Each such step introduces at least one prime unseen earlier in this particular orbit. For generator 1 the first three factors are 11, 73 and 17903. These are factors, with no assertion that each is prime.

**With integer abc.** Fix the starting coordinate. Write R = 2 rad(u₀(v₀−u₀)v₀). The product of all distinct prime factors of the next triple is bounded by

    R · (∏ᵢ<ⱼ tᵢ) · rad(tⱼ) ≤ (R/v₀) vⱼ rad(tⱼ).

Indeed tᵢ ≤ vᵢ and the product of earlier denominators equals vⱼ/v₀. Apply abc to the next triple, whose largest term is vⱼ². Rearranging gives

    rad(tⱼ) ≥ (v₀/R) Kε^(−1/(1+ε)) vⱼ^((1−ε)/(1+ε)).

Since rad(tⱼ) ≤ tⱼ ≤ vⱼ, taking logs and then letting ε decrease to zero gives **log rad(tⱼ) / log vⱼ → 1**. Removing any fixed finite set of primes preserves the limit. This estimates the combined size of distinct new factors. It gives neither their identities nor their count. The entire argument works for any reduced coordinate in (0,1) with this denominator support. Hence it cannot distinguish H from an elementary rational recurrence. No implication about reconstructing a word follows.

## 3. What the existing observations can never recover

Use the labels and conventions in §§62, 64 and 98–103. A is the infinite dihedral reading of §100. A second reading B lifts the six labels in §64 to reflections of the integer line. Send {6,16,27} to s(x) = −x, {5,7,25} to t(x) = 1−x, and all other labels to the identity. In the 36 filtered relators, 24 give the empty word and 12 give two equal reflections. Thus B respects every relation. Both s and t occur and ts translates by one.

Take U = (−7,−14,20,1), c = [U,g₆], with [a,b] = aba⁻¹b⁻¹. Both A(c) and B(c) translate by 2. The archived ρ(U) is identity. Set z₁ = c and zₖ₊₁ = [zₖ,g₇]. Thus z₂ is the witness w in §102. For k ≥ 2,

- A(zₖ) is identity since A(g₇) is identity. Also ρ(zₖ) is identity.
- B(zₖ) translates by 2ᵏ since conjugation by t reverses a translation. In particular w has infinite order in G.
- zₖ belongs to the (k+1)st lower central subgroup. Every homomorphism to a nilpotent group of class at most k kills it.
- Every S₃ image of zₖ lies in A₃, so zₖ³ is invisible to every S₃ map as well.

**Exact count.** Fix any feasible readings of A, ρ, all S₃ maps and all nilpotent maps of class at most k, where 2 ≤ k ≤ r. Allow arbitrary words in G. How many B readings modulo 2ʳ remain?

The dihedral quotient with rotation order 2ᵏ has class k. Its commutator subgroup consists of even translations and each further commutator step doubles the translation step. The given observations therefore fix the reflection bit and translation modulo 2ᵏ. This leaves at most **2^(r−k)** choices. For any representative word g, every g zₖ^(3m) has identical given readings. Its B translation changes by ±3m·2ᵏ. Since 3 is odd this realises all the choices. This proves equality, at every depth and on every feasible fibre.

For example, knowing every class-three reading still leaves **32** B outputs modulo 256. Even the full quaternion reading cannot reduce this ambiguity. No statistic of that reading, including all its abc triples, can do better. Five unrestricted yes/no readings are necessary in the worst case and reading those five translation bits suffices if permitted. A restricted measurement bank may cost more. A word-length bound can reduce the fibre. The count gives no probability law. The proof uses the complete class-k family for the upper bound. For a smaller bank such as the single UT₄ map at k = 3, only the lower bound follows unless the bank also determines B modulo 8.

## 4. Reproduction and limits

Source snapshot [19c61732](https://github.com/robmitchellengineering-hub/pacland/commit/19c61732be81858815d2b0377bfa0a2ae2c683cd). [Replay commit 015a7844](https://github.com/robmitchellengineering-hub/pacland/commit/015a784428271e2610435a7cc68bed0f9e7f336f) uses scripts/h-reconstruction/results/class2-quotient/PACLAND-recovered-presentations.json and results/deck-prime-bridge/flat_holonomy.json under the same script directory. Run from the repository root.

    python3 scripts/h-reconstruction/abc_observation_audit.py
    python3 scripts/h-reconstruction/one_face_order_audit.py
    python3 scripts/h-reconstruction/replay_relational_refinement.py

Executed with the fetched Python sources and archived inputs. The first checks all relators, rejects a broken B assignment, enumerates 2,316 S₃ maps (924 detect c, 522 detect w), checks the lift construction for 2 ≤ k ≤ 5 and k ≤ r ≤ 8, and compares 2,667 recurrence steps to direct quaternion multiplication. Of 25 single letters and 625 ordered positive pairs, 648 are nondegenerate. The finite replay does not prove the limit or check the external Lean proofs.

The second exactly matched the archived five-marking JSON. These are related presentations and local edits, not five independent discoveries. The third reproduced 240 genuine triples out of 672 pair-compatible choices on (17,19,23). Adding mod 8 leaves zero false choices there, 480 on (73,79,83) and 144 on (83,89,97). Even mod 16 leaves 48 on the last shell. The original result is useful as a bounded compatibility test. A general fixed-prime decoder is unsupported.

## 5. Proposed decision plan

1. **One integration check.** Ask Sextant for the admissible B readings at k = 2, 3, 4, 5 and r = 8 using the exact certificate above. Expect 64, 32, 16, 8 choices. Require a pair of witness words for every ambiguity and reject an attempted false uniqueness claim. Keep the distinction between a full family and a finite bank. Reuse the finite-fibre work in PRs #818–822. These PRs were open at review and their full integration was not tested here.
2. **One blinded comparison.** Freeze the available readings, candidate bound and cost before revealing targets. Use unseen multi-face edits, unrelated presentations matched on abelian data, and equivalent presentations obtained by changing generators. Compare the existing planner against exact enumeration on small instances and greedy partition refinement at the same cost. Count false certainty, worst-case paid bits, unresolved cases and computation separately. Zero false certainty is required. If the planner gains nothing over the simple baseline on held-out families, retain it as a verifier and stop claims of a discovery advantage.
3. **Only then test geometry.** Freeze the same tasks and compare a plain tree, a graph and the proposed Poincaré or MERA construction with equal input and cost. Require a reproducible improvement on unseen relations that survives relabelling and disappears under the relevant ablation. Otherwise archive the geometric interpretation. Even success establishes predictive value only. Necessity requires a separate uniqueness argument.

Defer further prime catalogues, deeper detector searches that only repeat this lift, wholesale proof imports and physical extrapolation. The unresolved integral transport compatibility in #822 is a separate testable question. These results do not resolve it or establish any Yang–Mills conclusion.
