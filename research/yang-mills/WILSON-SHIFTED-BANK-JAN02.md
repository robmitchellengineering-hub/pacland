# Exact shifted Wilson bank: connect Astra's filter to the actual extraction

2 January 2027. Parent 89f0de51 (WILSON-FILTER-RESPONSE-JAN02). Written source adapter and exact finite controls, no new Lean replay. The purpose is to remove the need for a separately hypothesized finite shifted RP/ordered-smearing adapter in the mathematical argument. B still requires a physical estimate on the filter endpoints.

## 1. Source-pinned declarations

Upstream yang-mills-group/YM @ 319ecd5274241200b27bb5b143a59133fd670ea6, under submissions/openai-20261028/submission/:

- YM/Lattice/Scale.lean (4efad799c5afc57f59cda001d6708a6f88de80df): Schedule.a = 1/denominator, side = period * denominator; period_four, span_side, places_period, radius_diverges, shrinks.
- YM/Work/D03.lean (477261b724dcea85559977a9a60a42edc96671): cells_lift, cells_tag_inside, physical (the last is one-edge only; general simultaneous shift below is a new written lemma).
- YM/Extraction/LatticeFamily.lean (371977b5d05db4408d7b6ec66952ac169da143dd): Family.seen, integrableR, num, oriented, anchored, sufficient. Family.anchored is an equality for simultaneous toroidal translation of all token positions on the actual normalized law, not a bound.
- YM/Extraction/Banks.lean (417ba08adad280873243fcf11d679fe8f96f2bea): plane, stem, hair, kept. YM/Extraction/Pairs.lean (03c2b6bc2585ccfe3955dc94272c3be5ed334530): reflectedK, tester, at_cut. Note form linear in first argument, at_cut Q V returns form(V,Q).
- YM/Cells/Polar.lean (4b04b398c6a7a3ad7a7e9caaa9c60b3a56022e50): form, exchange, plusF, scaleF, cauchy.
- YM/Slice/Reflection.lean (48b993eb978cbdea12559ad12ca31488a3ab1805): reflected_positive. YM/Cells/Certificate.lean (0f74468ffb87716812ffbbda8430cbbd65be7319): laws for beta >=0.
- YM/Extraction/Limits.lean: Order.cells, smears, Ordered.reads (one fixed C,S, mesh then volume), upon.
- YM/Euclid/Pairing.lean (2261a8535862c3ca8235cf162dec30168aa06457): withOther, forward, stays, spans, at_integral.
- YM/Work/B08.lean (2f8aa7f224ce330ea5223b8b78a93de865968e86): private ket_inner, ket_integrable, test_gram are the existing proof pattern for the smeared vector construction; public smear is the positivity theorem, not an identification of all selected and unselected vectors.
- Construction.lean (bc1efd87404a5157687cf1a639ef436071c93fdd): constructed chooses C before extraction; Ordered for full mesh on refined period. Keep the same witnesses.

## 2. Exact simultaneous shift, no seam approximation

Fix N,p and time axis a. D=(C.S.denominator N).val is a positive integer, spacing h=1/D, period P=(C.S.period p).val, side L=PD. For any integer physical t define b=wrap(L,t D e_a); for tuples let B be the constant tuple b. Use Q_t with unchanged token list and test f_t(x)=f(x-t e_a) (translate every point). Translation preserves compact smoothness, distinctness and, for t>=0, strict positive times. Assume K=tsupport f and K+t both lie in the strict fundamental comparison cell. Claim for EVERY torus tuple r:

    f_t(Order.cells C N p r) = f(Order.cells C N p (r-B)).

Proof: if the left side is nonzero, x=cell(r)-t lies in K. The cover u=lift(r)-t D e_a (slotwise) has tag(h,u)=x, wraps to r-B and lies strictly in the cell. D03.cells_tag_inside gives cell(r-B)=x. If the right side is nonzero, y=cell(r-B) lies in K. The cover lift(r-B)+t D e_a has tag y+t in K+t and wraps to r, so cell(r)=y+t. The identity follows; if both zero it is trivial. This handles either nonzero branch, including the right-closed tie case. No approximate Riemann translation, no rounding tD, no condition on large-field weights. Works for all fixed integer t, negative as well when the shifted test stays positive.

Reindex r=z+B in Banks.stem. The calibrated source Q_t at a translated site equals the original token read on translated links by C.translation (as used in YM/Work/B15.lean cuts_translate and LatticeFamily.seen). Thus

    stem(Q_t)(U)=stem(Q)(translate(b,U)).

The common factor h^(4 Q.n) and every label survive unchanged. For a finite linear combination F=sum_a c_a stem(Q_a), apply this to EACH term, including different arities and complex coefficients. This is a mathematical equality using the actual lattice definitions.

For finite moving H only require this identity for the inputs to the Gram matrices that fit strictly. Do not insist that the far single translated probe representing R_(2H) itself fits the half-cell: the equivalent centered pair of probes can be used. For each fixed bank all required translates and their reflected supports fit at sufficiently large P; hair makes every nonzero summand strictly interior eventually in N at that P. This is precisely mesh after choosing period, not a simultaneous limit.

## 3. Two actual positive Hankel banks and generic smeared pair lowering

Let T_t be the observable translation by tD links and Theta the reflection pull on the site seam. They satisfy Theta T_t = T_{-t} Theta from the affine reflections; normalized law is invariant under T_t by permutation of Haar factors and plaquettes (also C.anchored for token products). For F as above define R_j=Re E[conj(Theta F) T_(2j) F] on the same cutoff. For integers u,v >=0 whose probes fit, translate the whole integrand by u to obtain

    form(T_v F,T_u F)= E[conj(Theta F) T_(u+v) F].

Hence the unshifted Gram on inputs Q_(2i) has entries Re form(T_(2j)F,T_(2i)F)=R_(i+j). The one-unit shifted Gram on Q_(2i+1) gives R_(i+j+1). Both are PSD for the actual normalized law by reflected_positive and closure of Interior under sums/scales; for complex coefficients use the Hermitian forms, or realify for Astra's filter. No finite-temperature transfer spectrum or stochastic sampler is invoked. These are precisely the hypotheses of the finite compression in WILSON-REVERSE-BAND-JAN02.

Explicit lowering for mixed arities and arbitrary complex finite preparation coefficients:
    entry(u,v)=sum_(a,b) conj(c_a)c_b
       Order.smears C N p (Pairing.tied Q_a.v Q_b.v timeAxis)
          (Pairing.withOther (Q_a)_u (Q_b)_v).
Here (Q_a)_u denotes the translated test with the same labels. This is Banks.at_cut term by term; C.sufficient at N is automatic eventually for a finite token bank, including reflected tokens (degree unchanged). The source is the entire tied word, not a product of expectations. The normalization is exactly the original C.numeric via its num equality. This supplies a concrete finite smeared source API for the filter; it is NOT yet the boundary spin-network pairWord exporter or an efficient oracle for the interacting expectations.

## 4. Ordered passage on these banks and density

For any FIXED u,v, the tied withOther is a fixed compact smooth separated test: Pairing.forward keeps reflected and positive points on opposite sides and stays/spans establish distinctness. At a sufficiently large p the supports fit, then for all sufficiently fine N the exact entry equality above holds. Ordered.reads from constructed gives the full mesh limit then refined volume limit to its integral on the SAME unselected table S. Pairing.at_integral turns this into the smeared Gram integral for S. Finite coefficient sums and real parts commute with both limits. Thus fixed-degree polynomial residual norms and signed differences are actual ordered Wilson readings, not additional assumptions about test convergence. If degree, lag or coefficients vary with cutoff, use the earlier sparse schedule (or explicit error bounds); do NOT pass moving polynomial sums through this fixed-entry result.

Written density argument in the unselected chamber: for a strictly positive separated point word, write v(x) for its plant, with fixed token list. Its Hilbert inner products are the reflected pair Gram of S. On a compact neighborhood in the strict separated region all reflected pairs are distinct, so continuity of S.read implies norm continuity of v(x) by expanding ||v(y)-v(x)||² into four Gram entries. For a nonnegative normalized smooth bump f_e supported in that neighborhood shrinking to x, the Bochner integral v_e=integral f_e(y)v(y)dy exists and satisfies ||v_e-v(x)|| <= sup_support ||v(y)-v(x)|| ->0. Inner products of such vectors are exactly the smeared Gram by two integrations (same argument as B08 private test_gram). Take rational separated tuples, rational radii sufficiently small, and token bases in each finite-dimensional reference frame; point continuity and multilinearity approximate arbitrary fixed tokens/positions. Include arity zero and finite linear combinations of the resulting countable collection. Their span is dense whenever the chamber is the completion of the positive-time plants, as in the existing unselected GNS route. Native adapter still needs to name that chamber and the exact full-span theorem, not identify it with a separately reconstructed model. This is not cyclicity of the trace field alone.

## 5. Scope of the advance and next obstruction

Written actual-cutoff source/translation, Gram and ordered smear compatibility are no longer a black-box analytic assumption: they follow from the upstream source declarations and the simultaneous shift lemma above. Mac/Lean work: formalize the arbitrary cover-shift lemma using D03.cells_tag_inside, package the two finite Gram matrices with Banks.at_cut, and transport through Ordered.reads/Pairing.at_integral. No native replay or source changes to the submission in this round.

The remaining physical step is to show the filter's residuals small for the actual four-dimensional normalized family, with common q and the selection schedule. The exact bank construction does not provide such a bound. The reg/h and selected-actor identification still need their existing hypotheses. In particular the S3 filter crossing obstruction in the parent is unchanged. No Millennium claim.

## 6. Exact controls

check_shifted_wilson_bank.mjs: 570440 strict-cell/negative-or-positive-shift checks (P=4,8,12,16; D=1,3,9). Independent explicit tied token sums on a 1+1 periodic Z2 Wilson cylinder with one spatial link and temporal extent 12, weights 2 for aligned and 1 otherwise. 4096 configurations, 131072 mixed arity complex source terms, two 2x2 Hankel banks including shifted bank checked equal to returns and PSD. Exact integer partition 531442; unnormalized return numerators R_0..R_5: 413406,308574,298206,308574,413406,1358174 (imaginary parts zero). Divide each by SAME partition. Passed in JS runtime; script uses BigInt and throws on failure. These are finite controls only. Run node research/yang-mills/check_shifted_wilson_bank.mjs on integration machine.
