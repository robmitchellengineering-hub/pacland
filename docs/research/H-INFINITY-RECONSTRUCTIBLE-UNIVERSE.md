# H∞ and the reconstructible universe

**PACLAND research notebook · 28 December 2026**

*Can an observer inside a world discover the rules of that world from the relationships among its observations?*

This document preserves the discussion about the meaning of H∞ and turns its central questions into research proposals. Part I develops the conjectures. Part II compares them with laboratory and simulated universes. Part III gives a small exact calculation and a protocol for testing the ideas in Sextant. Part IV sets the revised priorities. Part V reports the first controlled comparison on all five archived presentations.

**Current direction.** Investigate what can be reconstructed and what makes H distinctive before investing in a new simulated universe. The first comparison found that four maps to the six-element permutation group suffice in each marking to recognise every order change in the specified family that alters the marked group. This result depends on the allowed changes and the supplied representation.

The [H∞ integration handover at bf4f70fc](https://github.com/robmitchellengineering-hub/pacland/blob/bf4f70fc7b0ab4017a6a32b781037812a0129f10/docs/research/H-INFINITY-AUTHORITATIVE-HANDOVER-DEC28.md) remains the technical reference. The engineering session can proceed independently. Treat the conjectures as a research agenda. Part V is an executable result with a restricted scope. No new Lean declaration, registry promotion or physical identification follows from it.

## Part I. What would it mean to discover the rules beneath the rules?

### 1. Would another civilisation discover the same mathematics?

Take an ideal guitar string. Keep tension and mass per unit length fixed. Halving the vibrating length raises the fundamental by an octave. Reducing the length to two thirds raises it by a perfect fifth. Now try to arrive at the same pitch by stacking twelve perfect fifths or seven octaves.

$$
\frac{(3/2)^{12}}{2^7}=\frac{531441}{524288}\ne 1.
$$

That small discrepancy is the Pythagorean comma. People devised frets, tuning systems and musical notation. Nobody could choose to make those two rational numbers equal. Even an intelligence with no ears would encounter the discrepancy if it investigated those ratios. The obstruction follows from unique prime factorisation. No positive power of three equals a positive power of two.

One defensible answer is that we invent languages, select assumptions and discover what those assumptions force. The further claim that mathematical structures exist independently of any minds is a philosophical commitment. The guitar argument helps explain the intuition behind it without settling the question.

| Perspective | Question it brings to H∞ |
| --- | --- |
| Platonism | Was the structure there to be discovered independently of our descriptions? |
| Formalism | Which conclusions follow from the rules we chose, and how can we check them? |
| Mathematical structuralism | Could a thing be identified by its position in a network of relations? |
| Structural realism | Which relationships in our models survive changes in our account of physical reality? |

These views have several variants. See the Stanford Encyclopedia of Philosophy on [mathematical structuralism](https://plato.stanford.edu/entries/structuralism-mathematics/), [philosophy of mathematics](https://plato.stanford.edu/entries/philosophy-mathematics/) and [structural realism](https://plato.stanford.edu/entries/structural-realism/).

### 2. How the question changed in PACLAND

We began by asking how to solve hard problems. Recurring patterns suggested looking for invariants. Different observations of apparently related structures suggested reconstructing their possible common source. Reconstructing the source required learning its operations, its relations, the transformations between descriptions and the information each observation discards.

| Stage | What became possible to ask |
| --- | --- |
| Patterns and invariants | What survives when the coordinates change? |
| Shadows or projections | Can two observations be explained by the same source? |
| Reconstruction | Which sources remain possible, and which observation separates them? |
| Algebra | How do the operations compose, and what equations must they obey? |
| Completion | What survives when we admit observations at arbitrarily fine resolution? |
| Operational H | Which missing readings can be recovered and checked? |
| H∞ | How does the answer change when the family of allowable observations changes? |

The original question has grown into two others. **Why is some mathematical knowledge recoverable from other mathematical knowledge? Why is any part of the physical world knowable from incomplete observations?**

### 3. What we have in hand

The marked source group G in the [handover](H-INFINITY-AUTHORITATIVE-HANDOVER-DEC28.md) uses presentation 0, with 25 generators and 36 relations after deleting the spanning tree. Fix a family of observations of G. Map each element simultaneously into every target and take the closure of that image with the specified topologies. Keep the maps from the marked generators. This is the sense of H∞ used here.

- In the [seven-reading result](https://github.com/robmitchellengineering-hub/pacland/blob/741e9c3b3626b81b4ca7432b82eadb09ad1b6907/scripts/h-reconstruction/results/deck-prime-bridge/SEVEN-READING-RECOVERY.md), labels 1, 4, 6, 7, 11, 20 and 26 generate each of five archived presentations. Exact signed images in a common frame determine the remaining 18 through the relations. The source and labelling are supplied. [PR 813](https://github.com/robmitchellengineering-hub/pacland/pull/813) reports cases where six readings leave two possibilities and a trace sign separates them. Degeneracy can require the seventh reading.
- The binary, odd-prime and deck-relative investigations give different kinds of resolution. Over the common deck group, compatibility must be enforced. A finite observation that fails to factor continuously through a chosen completion need not distinguish two discrete words that every previous observation agreed on.
- For the family of regular continuous observations and a profinite completion A of G, the [compact product argument](H-INFINITY-COMPACT-FINITE-RECONCILIATION.md) gives the following, conditional on the [historical density argument](https://github.com/robmitchellengineering-hub/pacland/blob/research/h-interval-validation-dec28/scripts/h-reconstruction/results/deck-prime-bridge/OBSERVABLE-COMPLETION.md).

$$
H_{\mathrm{obs}} \cong A \times
\prod_{t\in\mathbb R\setminus\{-1,0,1\}} SU(2).
$$

The product topology tests finitely many coordinates at a time. Density permits simultaneous approximation in those coordinates. It does not imply that every infinite tuple is the image of one finite word. In fact, the finite words are countable. Even a single SU(2) factor has uncountably many elements. A completion adds limits. Whether the chosen observations separate every pair of distinct elements of G is a separate question.

The [six finite simple factors](H-INFINITY-INDEPENDENT-SIMPLE-FACTORS.md) illustrate a much more concrete scale. The project argument uses the marked reduction certificates at 7, 11, 19, 23, 29 and 31, together with the simple-group argument for the commutator subgroup of the deck kernel. The product of the six orders is

$$
168\cdot660\cdot3420\cdot6072\cdot12180\cdot14880
=417{,}312{,}415{,}575{,}982{,}080{,}000.
$$

The arithmetic is exact. Surjectivity relies on the cited certificates and group argument. The product counts joint values in that finite quotient. It is neither the size of H∞ nor a count of physical states. Formalisation and independent replay have their own acceptance tests in the handover.

### 4. Conjecture one — relationships might precede objects

Imagine a universe with a single entity, no internal distinctions, no change and no external reference. What could an observer mean by its size, duration, position or motion? Even identifying it again presupposes a way to compare observations.

One possibility is that persistent objects arise as stable collections of relations. In this picture, a number occupies a position in a structure. A particle might be a stable pattern of interactions. Spatial geometry might arise from relations of separation, and temporal order from changes that leave records. A law restricts the transformations a system can undergo.

A possible sequence is **relations → consistency conditions → stable structures → identifiable objects → interactions → observations**. It is a philosophical proposal. A successful reconstruction can also arise if ordinary physical objects produce the relations. To distinguish those accounts we need different observable predictions, or we must acknowledge that they remain empirically equivalent.

### 5. Conjecture two — discovery identifies what is forced

Given two of the quantities in a + b = c, the third is determined. Across millions of linked statements the same phenomenon could be difficult to see. A theorem obscure in one description may follow quickly in another.

For a fixed model family and a body of observations, ask whether any compatible model exists. If none exists, investigate the assumptions and measurements. Otherwise ask whether every compatible model gives the same result. Two explicit compatible models that disagree are a certificate of ambiguity. An unsuccessful search leaves the question open. Logical independence from an axiom system requires its own proof.

This matters for Sextant. A system that can show why it cannot choose between two answers, and name the least costly measurement that separates them, has already produced useful knowledge. A general guarantee of settling every statement in arithmetic is ruled out for consistent, effectively axiomatised theories strong enough for the incompleteness theorems. See [Gödel’s incompleteness theorems](https://plato.stanford.edu/entries/goedel-incompleteness/).

### 6. Conjecture three — a geometry of mathematical knowledge

Imagine mapping mathematical theories by the translations between them. Number theory and spectra, algebra and geometry, symmetry and particle physics, topology and field theory, and probability and harmonic analysis offer starting points. The Langlands programme, motives and category theory provide precedents for asking precise questions about such connections.

A practical distance could measure the cost of transporting a specific conclusion. Fix a language, a library of permitted translations and a cost per verified step. Record what each map preserves, what it discards and whether another observation recovers the loss. Two theories can then be close for one question and far apart for another. A directed cost may be asymmetric and may fail the axioms of a metric.

The demanding test is to derive a previously withheld conclusion in one field through another, then verify the returned statement in the original definitions. A familiar name or a matching numerical sequence is insufficient.

### 7. What the external tests actually show

Two retrospective PACLAND experiments begin to separate a general method from the particular marked group.

**Unit conversions.** [PR 814](https://github.com/robmitchellengineering-hub/pacland/pull/814) and its [report](https://github.com/robmitchellengineering-hub/pacland/blob/c484d5ba0f2249b0e82d4b66edb18083324cf6f8/scripts/h-reconstruction/results/deck-prime-bridge/NETWORK-RESULT.md) describe 56 anonymised conversion columns from earlier CODATA editions. In each of two later editions, seven supplied readings were compatible with all 49 held-out intervals. An extra relation permitted six readings and 50 holdouts. The audit located 56 separately injected single faults. A coherent change of units evaded the ordinary network constraints while breaking the extra relation. Shared definitions explain much of the recoverability.

**Atomic spectra.** [PR 815](https://github.com/robmitchellengineering-hub/pacland/pull/815) and its [report](https://github.com/robmitchellengineering-hub/pacland/blob/2796d3322a37fdfc8c4b54074852f705038d987c/scripts/h-reconstruction/results/deck-prime-bridge/XRAY-RESULT.md) describe 15 learned relations on 19 lines from six training spectra. The columns were aligned before anonymisation. Restoring the labels revealed that the relations span the cycle equations of ten energy levels. Of 191 eligible readings across eight additional elements, 125 were covered. There were 68 inputs and 57 withheld values. Median absolute error was 1.002 eV. Forty-seven were within one combined uncertainty radius and 56 within three. Dy L2M5 missed the wider band. The 66 uncovered readings and the miss belong in every assessment. The bands are descriptive, without a confidence-level interpretation.

There is a useful commonality here. Ratios around a closed cycle multiply to one. Energy differences around a closed cycle sum to zero. Taking logarithms of positive ratios turns the first problem into an additive one. Both have a choice of reference that the differences alone cannot fix. In one case it is a common scale, in the other an additive zero. A concrete project would recover that equivalence and its ambiguity automatically. The standard explanation through ratios and level differences is a strong baseline. A case for the specific H∞ group needs a prediction beyond that baseline.

### 8. Conjecture four — finite necessity can generate infinity

A starting point and a successor rule describe an unbounded sequence. The equation x² + y² = 1 describes a continuum. The marked presentation gives a finite description whose completed observations can be infinite.

Could physical complexity likewise emerge from a compact collection of relations? A possible hierarchy runs from generators and consistency conditions through symmetries, compatible observations, stable configurations and finally physical phenomena. The description length of the rules, the information in the initial state and the computation needed to predict an outcome are three different quantities. A short law can coexist with expensive prediction and extensive independent data.

### 9. Conjecture five — a world may acquire a description of itself

If a physical world supports persistent records, a subsystem may use them to model other parts of the world. A human brain can contemplate atomic physics. Machines built from atoms can infer relations among atomic energy levels. That is a modest, literal sense in which a world can contain a partial description of itself.

The stronger proposal is to build a model world containing its own observer, memory, measurement apparatus and experimental costs. Let the observer discover regularities using only interactions available to it. Which rules become recoverable? Which remain invisible even to a perfect reasoner? An external analyst handed a simulator's logs has a different information budget. No assumption about a conscious universe or a complete self-description is needed.

### 10. A common source can still permit freedom

A single marked source can have independently variable observations. In the certified finite product every target tuple is attainable under the cited hypotheses. In the continuous product a finite set of targets can be approximated simultaneously. Neither statement supplies a probability distribution or statistical independence in a short sample.

One possible interpretation is that mathematics delineates possibilities, physical laws constrain a family of histories, and preparation and initial conditions select particular histories. Knowing the source need not provide enough information to predict which history occurs.

**What does it cost to realise independent values?** For r named generators with formal inverses, the number of freely reduced words of length at most L, including the empty word, is

$$
B_r(L)=1+2r\sum_{j=0}^{L-1}(2r-1)^j.
$$

| Generators | Length bound | Upper bound on distinct words |
| --- | ---: | ---: |
| 25 | 12 | 199,563,782,688,090,015,001 |
| 7 | 18 | 131,197,974,777,283,625,317 |

Both counts fall short of the six-factor product. Thus some tuples require at least 13 letters in the first alphabet and some require at least 19 in the second, using ambient words representing the required subgroup elements. This counting argument gives lower bounds. It makes no claim that either length suffices. Relations can identify further words. Comparisons of length depend on the named alphabet.

A direct experiment would enumerate short words at manageable depths, measure which combinations of coordinates occur, compare them with the unrestricted image and repeat under changed generating sets. A relation that vanishes as the length budget grows may reflect the observer's resources.

### 11. How strong is the universality hypothesis?

| Proposition | Present footing | Evidence that would change it |
| --- | --- | --- |
| H has rich, useful representations | Concrete constructions and finite certificates | Independent replay and exact formal statements |
| The reconstruction method transfers | Selected archive, conversion and spectral tests | Blinded external replications against strong baselines |
| It supports general discovery | Promising research hypothesis | A prospective prediction with an independent check |
| The same marked H recurs across fields | Open | Independently derived maps that preserve specific relations and make new predictions |
| H has a universal property | Open beyond specified observation categories | Define objects, maps and a factorisation theorem with uniqueness |
| H underlies fundamental physical laws | Speculative | A distinct quantitative prediction that survives physical measurement |
| H explains why reality is mathematical | Philosophical | State what observation could possibly distinguish this view from alternatives |

A universal property is always relative to a class of objects and maps. The ability to encode almost anything can make a theory less informative. The valuable result is a restriction that rules out something a competitor allows.

**Could H∞ itself be another shadow?** Repeat reconstruction on independently obtained theories. Compare the maps among them, the information that survives and the ambiguities. There could be a stable description, an endless hierarchy or several irreducible families. For a proposed reconstruction operation R, test whether R(R(X)) is equivalent to R(X) by maps preserving the observations. Check first whether idempotence follows trivially from having defined R as a closure. A genuine result would survive new observations and independently derived descriptions.

### 12. What generality would we test?

Start with arithmetic, algebraic geometry, quantum field theory, spectroscopy, dynamical systems, topology, information theory, combinatorics and statistical mechanics. Work one comparison at a time. Retain a record of everything supplied to the learner, including alignments and choices of representation.

1. **Independent emergence.** Hide domain labels where possible. Does the same specific structure recur without having been imposed?
2. **Necessity.** Exhibit every remaining ambiguity or prove uniqueness in a stated model class.
3. **Transfer.** Return a conclusion to another field with a checkable derivation.
4. **Prediction.** Freeze an answer before obtaining the target measurement.
5. **Uniqueness.** Give rival models the same data and resources.
6. **Minimality.** Remove one proposed ingredient at a time and record what breaks.
7. **Universality.** Specify the class, morphisms and universal property in statements that can fail.

### 13. The strongest working hypothesis

Mathematical reality might consist of possible relationships constrained by consistency. Stable patterns of relationships might give mathematical objects their identity. Physical reality might realise particular patterns. Intelligence might learn them through partial observations.

H∞ could be a rich example, a useful way to organise observations, a shared source for a limited family of theories, or a step towards another structure. Each interpretation deserves its own predictions. No evidence here establishes that a single object governs all mathematics or existence.

### 14. Why does mathematics work at all?

Why do observations in one place support predictions elsewhere? Why can laws compress experience? Why do independently developed mathematical ideas find applications in physics? Why are there symmetries, stable identities and repeatable experiments? Persistent observers may themselves require enough regularity to form memories and compare outcomes. That leaves open why the available regularity extends as far as it does.

The most productive form of the conjecture is **partial reconstructibility**. For a stated observer, a stated family of possible worlds and a stated target, determine exactly what the observations force. The next question is what we could recover by applying that method to relationships between whole theories.

## Part II. Three ways to build a small universe

### A. The closest match to the remembered laboratory story

Giovanni Barontini, [*Testing the problem of time with cold atoms*](https://doi.org/10.1103/1h9j-df4k), Physical Review Research 8, L022047 (11 June 2026). See also the [full text, especially Eq. 3 and Figs. 2–3](https://arxiv.org/html/2509.07745v3), [Birmingham account](https://www.birmingham.ac.uk/news/2026/scientist-creates-miniuniverse-to-measure-time-without-a-clock) and [open data](https://doi.org/10.5281/zenodo.19651064).

An optical barrier divided a trapped condensate of about 24,000 ultracold atoms into an observed bright region and an unobserved dark region. Atoms could pass between them. The bright region expanded and contracted repeatedly. The system was effectively isolated on the experimental timescale. The word *universe* denotes that approximation and the chosen boundary around the system. The apparatus remained in an ordinary laboratory.

The bright region's centre of mass $\phi$ can return to the same value during different parts of a cycle. It is therefore ambiguous as a clock. The paper instead uses a trajectory $\lambda$ and the coarse-grained entropy $S$ of that region. In the paper's notation,

$$
\tau(\lambda)=\frac{\sigma}{k_B}\int_\lambda
\frac{dS}{d\phi}\lvert d\phi\rvert.
$$

Here $\sigma$ fixes the time unit. When the two changes have the same sign, both legs of a cycle increase the accumulated reading. The experiment sampled every 2 ms over 120 ms at different barrier heights. Ordering by this internal quantity broadly agreed with laboratory time, with small deviations near sign changes. The author also studied an effective evolution equation in this parameter. The paper reports that entropy per atom stayed of order unity, making atom number an important comparison.

**The opportunity for H.** A single observation can lose track of where a system is in a cycle. Accumulated changes can retain information about the history. Ask which extra observations or records distinguish the repeated states. The paper uses a path to construct the internal parameter and lab time to check it. Recovering an unknown path from shuffled records is a further inverse problem. An experiment in a laboratory with time does not establish that time in the cosmos emerges in the same way.

The Zenodo record lists five experimental tables named Fig2Fig3V0.dat, Fig2Fig3V03.dat, Fig2Fig3V06.dat, Fig2Fig3V09.dat and Fig2Fig3V1.dat, plus Fig3numerics.dat and Fig4.dat. I checked the inventory and paper. The data download was unavailable through the research interface, so the columns and any experimental scores remain unverified here. Do not assume that a table of plotted points contains raw entropy measurements.

### B. The closest match to the proposed discovery experiment

M. L. Wiemann, L. M. Smith and colleagues, [*DiscoverPhysics* v3](https://arxiv.org/abs/2605.26087v3), 10 December 2026. See the [methods and Appendix D](https://arxiv.org/html/2605.26087v3), [simulator and evaluation code](https://github.com/SampsonML/DiscoverPhysics) and [Simons Foundation account](https://www.simonsfoundation.org/news/can-ai-models-think-creatively-scientists-fed-them-fake-universes-to-find-out/).

The authors built 22 simulated worlds. An agent chooses experiments, receives particle trajectories and proposes both an explanation and executable dynamics. The evaluation distinguishes trajectory prediction from an explanation score. Worlds include an invisible halo, hidden particle classes, time-varying coupling and a force-law crossover associated with an extra dimension. The paper reports particular difficulty with hidden structure. Use a pinned paper and code version for any comparison because the press account and manuscript report different benchmark summaries.

**The opportunity for Sextant.** Add an explicit test of whether the available experiments identify the mechanism. For instance, a halo explanation and an effective force law can give the same trajectories for visible test particles. If the agent can only observe those trajectories, good prediction may be all that is identifiable. Seek a permitted experiment on which two fitted explanations disagree. If no allowed experiment separates them, report the equivalence and the missing capability. Public worlds are development material once their answers have been read. An independent evaluator should create private variants for the decisive test.

### C. A complementary laboratory test of space

C. Viermann and colleagues, [*Quantum field simulator for dynamics in curved spacetime*](https://doi.org/10.1038/s41586-022-05313-9), Nature (2022), [open manuscript](https://arxiv.org/abs/2202.10399).

The Heidelberg team used a two-dimensional condensate to simulate a scalar field in configurable effective geometries. They examined wave propagation for different signs of curvature and particle-pair production under controlled expansion. Their platform engineers a metric for excitations. It does not create a separate gravitational cosmos.

**The opportunity for H.** Hide the apparatus settings. Infer the effective geometry from a subset of propagation measurements and predict independent propagation or correlation measurements. Calibrate against an ordinary wave model with spatially varying propagation speed. If both descriptions agree for every available observation, identify their common predictions and retain the ambiguity about physical implementation.

### Why these three belong together

| World | Known to the experimenter | Hidden from the proposed observer | Target of reconstruction |
| --- | --- | --- | --- |
| Birmingham | Sampling times and barrier setting | Elapsed time, then separately the order | A clock, an order or an unresolved reversal |
| DiscoverPhysics | Simulator equations and initial conditions | Mechanism and any latent variables | Predictive law and distinguishable mechanisms |
| Heidelberg | Engineered trap and interactions | Effective metric settings | Geometry accessible to waves |

The first asks what an observer can know about **when**. The second asks what it can know about **why**. The third asks what it can know about **where**. None supplies a direct observation of the marked PACLAND group.

## Part III. A small result and the next tests

### A clock for a known path need not reveal the path

Here is an exact toy calculation motivated by Eq. 3. It uses synthetic points, with no assumption that they reproduce the condensate dynamics. Set the positive unit factor to one. Join successive samples by straight segments in the $(\phi,S)$ plane with distinct $\phi$ at each end. Integrating along one segment gives

$$
\Delta\tau_{ij} = (S_j-S_i)\operatorname{sgn}(\phi_j-\phi_i).
$$

Interchanging i and j changes both signs. The increment is **identical in either direction**. Thus the edge weights and their sum cannot distinguish a proposed open path from its reversal. The sequence of increments reverses. A separately recorded starting event, a directed record or another asymmetric condition could supply orientation. This is a statement about this observation rule with no such record.

Take five distinct readings with $\phi = 0,1,2,3,4$ and $S = 1,2,3,4,5$ respectively. In this model every segment contributes the absolute distance in $\phi$. Suppose every point is visited exactly once.

| Supplied evidence in addition to the five readings | Admissible orders |
| --- | ---: |
| Require positive increments | 120 |
| Also identify the start as 0 | 24 |
| Instead require all successive points to be neighbours, one unit apart | 2 |
| Require neighbours and identify the start as 0 | 1 |
| Supply only the extra fact that the total equals 4 | 2 |
| Change S to (1, 2, 4, 3, 5) and require only positive increments | 72 |
| Use the changed S and require positive increments and neighbour steps | 0 |

Three checks explain the numbers. First, all five factorial permutations initially work. Second, travelling between both endpoints costs at least four units, and equality forces monotone traversal. Third, swapping the middle entropy values excludes precisely the orders containing the bad adjacent pair in either orientation. There are $2\cdot4! = 48$ of those. Any neighbour-only traversal must use that pair.

**Replay** with standard Python 3. The following block was executed with Python 3.12.16.

```python
from itertools import permutations

def compatible(S, *, neighbour=False, start=None, total=None):
    result = []
    for p in permutations(range(len(S))):
        if start is not None and p[0] != start:
            continue
        steps = list(zip(p, p[1:]))
        if neighbour and any(abs(b-a) != 1 for a, b in steps):
            continue
        increments = [(S[b]-S[a]) * (1 if b>a else -1) for a, b in steps]
        if min(increments) <= 0:
            continue
        if total is None or sum(increments) == total:
            result.append(p)
    return result

s = (1, 2, 3, 4, 5)
a = compatible(s)
b = compatible(s, start=0)
c = compatible(s, neighbour=True)
d = compatible(s, neighbour=True, start=0)
e = compatible(s, total=4)
f = compatible((1, 2, 4, 3, 5))
g = compatible((1, 2, 4, 3, 5), neighbour=True)
assert [len(v) for v in (a, b, c, d, e, f, g)] == [120, 24, 2, 1, 2, 72, 0]
assert c == e and d == [(0, 1, 2, 3, 4)]
assert all(p[::-1] in f for p in f)
print([len(v) for v in (a, b, c, d, e, f, g)])
```

The zero is as informative as the one. It signals conflict among assumptions in the deliberately changed example. It does not tell us which observation or assumption to discard. The direction bit is sufficient only after other constraints have reduced the possibilities to a reversed pair. This resembles the role of the sign in some marked reconstruction examples. Proving that the same mathematical action is involved would require an explicit map.

### An operational definition of the question

Let W be a stated family of worlds, O the available observations, and T the target. For observed data y define the set of answers

$$
\mathcal A(y)=\{T(w) \mid w\in W,\ O(w)=y\}.
$$

An empty set indicates conflict. A singleton identifies the target. Several elements mean that extra information is needed to select one, even if they all agree on another useful prediction. Exact recovery everywhere is equivalent to T being constant on every nonempty fibre of O. The proof is simple. If a decoder exists then equal observations give equal answers. Conversely a constant value on each fibre defines a decoder on the image. This is a criterion for existence. It need not produce an efficient algorithm.

For noisy data specify the acceptable error model before fitting. For active experiments, compare possible worlds by their responses to permitted interventions. A claim of permanent indistinguishability needs an argument covering all permitted interventions. A finite unsuccessful search only shows that no separator was found within that budget.

### Proposed sequence for the physical and simulation tests

1. **Replay Birmingham using ordered samples.** Inspect the actual columns, units and correspondence to figures. Separate measured inputs, derived quantities and numerical simulations. If raw S and $\phi$ are available, implement the published clock with explicit handling of turning points and ties. If only derived $\tau$ is present, limit the claim to validation of supplied clock values. Never feed a published answer into a blind reconstruction. Compare against cumulative absolute changes in atom number and in $\phi$, and against the sample index for equally spaced data. Withhold entire barrier settings. Record order inversions, stalls, uncertainty sensitivity and error predicting an independently withheld observable such as width. Any prediction test needs a law fitted without the withheld run's target.
2. **Remove the ordering.** Shuffle intact sample records and remove timestamps, file order, derived time and identifiers that encode sequence. Distinguish recovery up to reversal from absolute orientation. Score pairwise order agreement in both directions, ambiguity and coverage. Compare nearest-neighbour and smooth-trajectory baselines. Repeat with one physically available anchor and then with memory of a previous state. A successful answer can be a verified set of alternatives.
3. **Run a blind dynamics test.** Pin a DiscoverPhysics code revision. Start with public worlds for development. Use private rule variants and seeds for scoring. Match experiment counts, available inputs and compute across a standard model-fitting baseline, a generic Sextant reconstruction method and a version using a predeclared H-specific constraint. Record held-out trajectory error, mechanism recovery up to observational equivalence, experiment cost and confidently wrong conclusions. Track misses and unsupported cases.
4. **Test an embedded observer.** Give a subsystem limited memory and local sensors. Deny access to simulator time, source code and global state. Charge for each measurement and intervention. Compare worlds with and without persistent records. Determine the minimum record that breaks a demonstrated ambiguity. This is the closest test of a world acquiring an internal description of itself.
5. **Compare entire theories.** Given two independently reconstructed models, construct maps that preserve observables, composition and the interventions. Test new consequences in both directions. For a claim specific to H∞, define the marking and observation category, derive a distinctive relation before seeing target data and show what predictions are lost when it is removed. If ordinary cycle equations or a generic symmetry model do equally well, report that result.

Keep three checks independent wherever possible. Use an analytic example with known answer, an untouched external case and a deliberately altered input that should break the proposed invariant. Keep the experiment design, all failed cases and the exact scoring procedure with every result.

**The first decision for these external tests** is whether the general reconstruction algorithm adds predictive value under hidden structure. The stronger decision is whether the particular H∞ relations add anything beyond that algorithm. A successful first result would be useful even if the second answer were negative.

The question for an embedded observer is precise. *What is the smallest physical record an observer inside a world needs in order to distinguish two histories that would otherwise look identical?*

## Part IV. Research direction after reconsidering the universe proposal

**Decision.** Lead with the mathematics of reconstruction. Keep the physical experiments as independent tests. Defer building a new simulated universe while a simpler comparison can answer a more basic question. What survives if the investigator removes H from the discovery procedure?

The central conjecture is that a system has a useful division between independent inputs, consequences forced by those inputs and distinctions inaccessible to the observer. The division depends on the allowed worlds, observations, target and experimental budget. The first research objective is to compute these boundaries and find ways to transport knowledge across them. This remains useful if H proves to be one example among many.

### Competing accounts of the evidence

| Account | Result that would support it | What would count against it |
| --- | --- | --- |
| A specific universal object | Independent reconstructions force the same marked structure and genuinely new predictions | Incompatible sources explain the same observations equally well |
| A common mechanism | The same recovery algorithm works on unrelated objects with little domain-specific information | Gains vanish when domain labels or supplied equations are removed |
| A hierarchy | Higher reconstructions produce new testable constraints at several levels | Repetition is just the idempotence of the chosen closure |
| Selection effects | H appears preferentially where familiar coordinates or relations were supplied | Blind tests recover its distinctive predictions and reject planted negative cases |

The selected data so far give the most direct support to reuse of a method. The observer's access is a separate variable in every account. A different observation family may give a different completion even for exactly the same source.

### Treat the ambiguity as a result

For homomorphisms on a fixed group define $K_0=G$ and $K_{j+1}=K_j\cap\ker O_{j+1}$. Two elements have identical readings through step j exactly when their quotient lies in $K_j$. A new observation splits an existing ambiguity precisely when it is nontrivial on the current kernel. A target homomorphism T can be recovered on the observed image exactly when $K_j\subseteq\ker T$. Indeed the proposed decoder sends the reading of g to T(g). The inclusion makes this independent of the representative, and applying any valid decoder to the identity fibre proves necessity.

Outside groups use the fibres in Part III. A symmetry preserving every observation can explain an ambiguity, but additional work is needed to prove that the symmetries account for the entire fibre. A finite failure to separate two cases is evidence about the probes already tried. To prove permanent ambiguity, specify the full allowed class.

This suggests a sequence of capabilities for Sextant. Calculate a value, predict it, prove why it follows, reconstruct a compatible source, describe the consequences accessible within a specified domain, then explain when such recovery works across domains. In practice every answer should record the supplied model, free parameters, constraints, unresolved alternatives, cost of recovery and a proposed separating observation. Include the cost of specifying the labels, alignment and model. Otherwise a measurement saved by supplying an equation can be mistaken for information discovered.

### Reconstructing the reconstruction

For each step $X_{j+1}=R(O_j(X_j))$, specify which observations are made of the current model and how to compare the next one with it. Check for stabilisation up to an observation-preserving equivalence, continued growth, several stable families, or changes induced entirely by the observer. A fixed point of a closure operation can follow from its definition. An interesting fixed point must predict something outside the data used to construct it.

A useful order of inquiry runs from what is mathematically possible to what a world realises, what an observer can measure, what those measurements determine, what a finite computation can extract and what is actually known. For each transition, identify the lost distinctions and the least additional information required to restore them. When several mechanisms explain the same data, report the shared consequences before selecting a mechanism.

### What would make H exceptional?

1. **Rediscovery.** Remove H-specific recipes. Include decoys and systems known to lack the proposed relations. Blind the source and normalise the information budget.
2. **Uniqueness.** Determine whether the same object is forced, up to a specified equivalence, or merely admits a convenient representation.
3. **Unexpected prediction.** Freeze a distinctive consequence before examining a new source or measurement.
4. **Transport of necessity.** Prove a result using a second field and verify the return map on the original statement, including hypotheses and lost information.
5. **Universality.** Specify a natural class independently of the desired answer. Prove existence and uniqueness of the required maps.
6. **Explanation.** Derive why these generators, dimensions, relations and observation families arise. Separate consequences of a chosen presentation from invariants of its group.

Compare with free groups for unconstrained generation, surface groups for geometry, nilpotent groups for controlled complexity, arithmetic groups for finite and continuous observations, and other presentations matched on size and abelianisation. Use equivalent descriptions of the same group as positive controls. Change a relation while preserving some known information as a negative control. Independently reconstructed physical models should test the final predictions.

For the Millennium work, retain the exact target as the standard of success. Inventory what each existing result proves, identify the maps between its objects, state what those maps lose, recover the missing information if possible and verify the composite statement in the original definitions. In Yang–Mills a useful application is testing whether the existence and gap arguments refer to the same continuum theory. This document supplies no new proof of that identification.

### Provisional research allocation

These percentages preserve the discussion as a planning suggestion. They are neither measured probabilities nor a commitment of computing resources.

| Work | Suggested share |
| --- | ---: |
| Intrinsic properties of H, comparison and uniqueness | 30% |
| General reconstruction and loss of information | 25% |
| New independently checked mathematics | 20% |
| Sextant discovery and verification tools | 15% |
| Independent laboratory and simulation tests | 7% |
| Foundational interpretation | 3% |

The first three decisions are whether H has properties that survive fair comparisons, which general principles explain recovery, and whether those principles discover an answer the investigator did not supply. Part V takes the first step with a deliberately narrow comparison.

## Part V. Which changes can an observer actually detect?

**First exact comparison, 28 December 2026.** Take the five archived presentations. In each equation keep the same signed letters and vary their order. All abelian observations see exactly the same equations. The seven-label recovery procedure still finds the same sequence of unknown labels because the incidence pattern is unchanged. Its formulas can change. Can a small noncommutative observation distinguish the orders that matter?

**Result.** Four suitably chosen maps to the permutations of three objects suffice in each presentation to detect every reordering in this family that changes the group with its original generator labels fixed. No three such maps suffice. A single richer, previously archived signed quaternion representation per presentation gives the same pass or fail classification. These are different measurement costs. Each map supplies generator images, rather than one scalar reading. Passing the test means retaining the original marked group. The test does not identify which of the rejected candidates generated an observation.

[Replay program](../../scripts/h-reconstruction/one_face_order_audit.py) · [Results and four-map witnesses](H-INFINITY-ONE-FACE-ORDER.json) · [Presentations](../../scripts/h-reconstruction/results/class2-quotient/PACLAND-recovered-presentations.json) · [Archived quaternion images](../../scripts/h-reconstruction/results/deck-prime-bridge/flat_holonomy.json)

### Controlled changes

Delete tree labels 3, 8 and 23. A face is one of the 36 resulting equations. In each face the remaining generator labels are distinct. Keep the first signed letter in place and permute the rest. This removes cyclic duplicates because rotating a product equal to the identity gives an equivalent equation. The signs travel with their letters. No letter is added or removed. A face of length L therefore has (L−1)! orders, including the original.

| Marking | One-face alternatives | Strictly fewer maps to S₃ | Equivalent replacements | Faces with an equivalent replacement | Minimum S₃ maps |
| --- | ---: | ---: | ---: | --- | ---: |
| −1 | 138 | 135 | 3 | 5, 17, 33 | 4 |
| 0 | 138 | 135 | 3 | 26, 27, 28 | 4 |
| 2 | 138 | 135 | 3 | 26, 27, 28 | 4 |
| 8 | 132 | 132 | 0 | none | 4 |
| 10 | 132 | 132 | 0 | none | 4 |
| Total across markings | 678 | 669 | 9 | | |

Each original group has 2,316 homomorphisms to S₃, counting all maps, including those with smaller image. The 669 decreases distinguish the modified abstract group from its original because isomorphic groups have equal Hom counts by precomposition. The nine equal counts alone would be inconclusive. Explicit word derivations settle them. These 678 edits are labelled cases in related presentations. They are neither 678 independent trials nor necessarily 678 distinct groups.

### Why this is a complete test for this family

1. **Delete just one equation.** For each of the 180 original faces the program derives it using five substitutions from the other 35. Each step rotates or inverts a relation uv = 1, replaces an occurrence of u by the inverse of v, and freely and cyclically reduces. A path to the empty word proves the equation. Hence replacing a single equation can only remove old maps. Deleting many equations at once generally requires a separate proof.
2. **Enumerate maps.** Each assignment of S₃ elements to labels 1, 4, 6, 7, 11, 20 and 26 forces the remaining labels successively. Test all 279,936 assignments per presentation and check every original face. For each valid map record the list of alternative words with nonidentity value. The original count minus the maps failing an alternative gives its exact one-face count.
3. **Explain every survivor.** For each of the nine alternative words with no rejecting map, a substitution proof uses only faces outside the entire set of potentially equivalent changes for that marking. The original versions of those faces also have proofs from that fixed complement. Thus all combinations of the surviving alternatives preserve the same normal closure of relations.
4. **Minimise observations.** There are 187 distinct rejection patterns in each of the first three presentations and 193 in each of the other two. Search for a cover by branching on an uncovered alternative and trying every map that rejects it. The program finds a cover of size four and separately checks every triple of distinct patterns. Repeating a pattern never enlarges coverage. The four maps may differ between markings.
5. **Check the scope.** Any candidate containing a rejected word fails at least one of the four original maps. No further change elsewhere can make that particular assignment satisfy the failed equation. This proves a difference for the fixed labelling even when many equations change at once. Multiple replacements could also introduce new maps, so the abstract non-isomorphism conclusion from the one-face counts does not automatically extend to them.

| Markings, each counted separately | Orders of all faces combined | Preserve the original marked group |
| --- | ---: | ---: |
| −1, 0, 2 | 6²⁶ × 2⁸ = 43,668,922,413,972,021,313,536 | 8 |
| 8, 10 | 6²⁴ × 2¹² = 19,408,409,961,765,342,806,016 | 1 |

These are counts of ordered presentations. The calculation multiplies the available choices. The proof above avoids enumerating the full products. For the first three markings there is one extra acceptable order on each of three different faces, giving 2³ choices. For the other two the original order is forced in every face.

### Checks and interpretation

The script independently multiplies archived quaternion numerators using conjugation for inverse letters. After normalisation, identity requires zero imaginary part and positive real part. This test agreed on every order. As a separate development check, I also counted maps by writing S₃ as affine maps of the three-element field, choosing the 128 possible sign characters and solving the translation equations by elimination modulo three. The original, single-deletion and all replacement counts agreed. The replay program uses direct permutation enumeration, word proofs, quaternion evaluation and exhaustive triple checks.

For an example of the scope, in marking 0 the original face 26 has signed word (−19, 14, 11, 17). Replacing it by (−19, 17, 14, 11) changes nothing. Faces 10, 6, 4, 33 and 30 supply a five-step derivation in the replay. Most changes elsewhere destroy at least one original map despite preserving every abelian equation.

The transferable principle is simple. If a family of probes rejects every local alternative except ones derivable from a common fixed set of relations, and those relations also imply the original versions of the surviving faces, the probes recognise the original marked presentation under any combination of the edits. This is a sufficient criterion for a particular editing model.

**What survives the comparison?** The count of maps to a fixed target is a group invariant. The number of editable faces, the number of harmless replacements and the cost of covering the selected alternatives depend on how we described the problem. For example, append four new generators defined as powers of one old generator with exponents 1, 2, 3 and −6. Adding their product as a redundant face allows all six cyclic orders, since powers of a common element commute. Eliminating the four new names recovers the same group. A presentation can therefore be made to look less rigid without changing the underlying group.

The immediate follow-up should compare the minimum probe cost with unrelated presentations matched on information available to the observer, including the same abelianisation. Separate H-specific advantages from what any supplied noncommutative representation can already detect. No universe simulator is required for that test.

### Reproduction

From the research branch root with Python 3.10 or later, run

```sh
python3 scripts/h-reconstruction/one_face_order_audit.py
python3 scripts/h-reconstruction/one_face_order_audit.py --full > /tmp/h-order-full.json
```

The first command reproduces the summary. The second adds one-based face numbers, modified words, exact counts and word derivations. Each proof step gives the supporting face and the next cyclically reduced representative. The panel entries use lexicographically numbered permutations of (0, 1, 2) in the seed order above. Large product counts are decimal strings so readers using floating-point JSON parsers retain all digits.

The input files were read on the parent snapshot [a2695ff3](https://github.com/robmitchellengineering-hub/pacland/commit/a2695ff38edc6fde480ce827fc32e682eb3b40d0). This is a finite, executable mathematical argument. Lean formalisation, blinded comparisons on unrelated groups and a claim of exceptional or universal H all remain separate.

## 29 December strategic addendum: the geometry of knowability
The central question is which relationships force other relationships, and which minimum additional observations resolve the remaining ambiguity. See [master §§98–99](H-RELATIONAL-RENORMALISATION-MASTER.md). Distinguish object identification, observation reconstruction and geometry forced by constraints. The actual commutator c in §98 is invisible to abelian and quaternion observations; S3 and D4 reveal independent order-three and order-two information. Section 99 now gives an explicit order-16 dihedral map detecting c^6, which both smaller families miss. This is a concrete refinement of relational knowledge, not a claim of universal H. The next test is whether the dyadic sequence lifts to an infinite dihedral representation, then compare actual observation hierarchies with Poincare/MERA geometry under matched budgets. The unrestricted Gaussian product model is a negative control: shared source alone does not force cross-prime predictability. Preserve prime 2, 5, 17, 19, 23 and the H2/H3 direction, but demand recovered withheld relations and independent falsification. Parallel finite-fibre and integral deck results are reconciled in §98.

## 29 December 2026 — Does a new law reveal a new distinction?

A useful question for each proposed connection is whether it distinguishes two possibilities that the current observer cannot separate. A powerful theorem may tell us much more about a reading while leaving exactly the same possibilities for its source.

The [abc assessment and observation proof](H-ABC-DECISION-DEC29.md) gives both sides of that distinction. Integer abc controls the growth of the product of distinct prime factors in one family of quaternion observations. A scalar recurrence already has the same growth law. Any two words with the same quaternion image give identical data in this experiment. This makes the growth law a useful arithmetic consequence and weak evidence for an exceptional H.

The two different actions on the integer line make the point sharper. Even a complete view through the first action, the quaternion reading, every S₃ map and every nilpotent map through class three still permits 32 answers for the second action modulo 256, when word length is unrestricted. We can exhibit words for every answer. With a smaller selection of those readings there can be more ambiguity. This is a concrete answer to the question of what an observer can know.

The next experiment should reward an observer for showing when a conclusion is forced, producing alternatives when it is open and identifying a low-cost reading that separates them. Test unfamiliar systems and equivalent changes of description. Keep the Poincaré and MERA ideas as competing explanations until they improve a prediction fixed in advance. See [master §104](H-RELATIONAL-RENORMALISATION-MASTER.md) at 8551f57b101536300a24b0f03a841fdfd5cb65b2.
