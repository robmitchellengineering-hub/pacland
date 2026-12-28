# H∞ and the reconstructible universe

**PACLAND research notebook · 28 December 2026**

*Can an observer inside a world discover the rules of that world from the relationships among its observations?*

This document preserves the discussion about the meaning of H∞ and turns its central questions into research proposals. Part I develops the conjectures. Part II compares them with laboratory and simulated universes. Part III gives a small exact calculation and a protocol for testing the ideas in Sextant.

The [H∞ integration handover at bf4f70fc](https://github.com/robmitchellengineering-hub/pacland/blob/bf4f70fc7b0ab4017a6a32b781037812a0129f10/docs/research/H-INFINITY-AUTHORITATIVE-HANDOVER-DEC28.md) remains the technical reference. The engineering session can proceed independently. Treat this note as a research agenda. No new Lean declaration, registry promotion or physical identification follows from it.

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

### Proposed experiments, in order

1. **Replay Birmingham using ordered samples.** Inspect the actual columns, units and correspondence to figures. Separate measured inputs, derived quantities and numerical simulations. If raw S and $\phi$ are available, implement the published clock with explicit handling of turning points and ties. If only derived $\tau$ is present, limit the claim to validation of supplied clock values. Never feed a published answer into a blind reconstruction. Compare against cumulative absolute changes in atom number and in $\phi$, and against the sample index for equally spaced data. Withhold entire barrier settings. Record order inversions, stalls, uncertainty sensitivity and error predicting an independently withheld observable such as width. Any prediction test needs a law fitted without the withheld run's target.
2. **Remove the ordering.** Shuffle intact sample records and remove timestamps, file order, derived time and identifiers that encode sequence. Distinguish recovery up to reversal from absolute orientation. Score pairwise order agreement in both directions, ambiguity and coverage. Compare nearest-neighbour and smooth-trajectory baselines. Repeat with one physically available anchor and then with memory of a previous state. A successful answer can be a verified set of alternatives.
3. **Run a blind dynamics test.** Pin a DiscoverPhysics code revision. Start with public worlds for development. Use private rule variants and seeds for scoring. Match experiment counts, available inputs and compute across a standard model-fitting baseline, a generic Sextant reconstruction method and a version using a predeclared H-specific constraint. Record held-out trajectory error, mechanism recovery up to observational equivalence, experiment cost and confidently wrong conclusions. Track misses and unsupported cases.
4. **Test an embedded observer.** Give a subsystem limited memory and local sensors. Deny access to simulator time, source code and global state. Charge for each measurement and intervention. Compare worlds with and without persistent records. Determine the minimum record that breaks a demonstrated ambiguity. This is the closest test of a world acquiring an internal description of itself.
5. **Compare entire theories.** Given two independently reconstructed models, construct maps that preserve observables, composition and the interventions. Test new consequences in both directions. For a claim specific to H∞, define the marking and observation category, derive a distinctive relation before seeing target data and show what predictions are lost when it is removed. If ordinary cycle equations or a generic symmetry model do equally well, report that result.

Keep three checks independent wherever possible. Use an analytic example with known answer, an untouched external case and a deliberately altered input that should break the proposed invariant. Keep the experiment design, all failed cases and the exact scoring procedure with every result.

**The first decision for the research programme** is whether the general reconstruction algorithm adds predictive value under hidden structure. The stronger decision is whether the particular H∞ relations add anything beyond that algorithm. A successful first result would be useful even if the second answer were negative.

The question worth carrying forward is precise. *What is the smallest physical record an observer inside a world needs in order to distinguish two histories that would otherwise look identical?*
