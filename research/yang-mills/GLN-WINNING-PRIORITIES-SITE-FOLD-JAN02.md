# Winning priorities and site-fold realization — 2 January 2027

Base: integration/ym-public-witness-dec29 after Round 8 Mac replay. Read START-HERE first. Keep one unconditional theorem on the same nontrivial continuum Wilson construction for every compact simple G.

## Priorities

1. Estimate B: obtain the signed interacting quadratic form bound for every actual common preparation and lag, uniformly through the physical scaling/thermodynamic limit. H's complete boundary polynomial projection has a quantified residual, but the projected signed score still needs a lower bound. GLN HodgeSign/GramIntersectionMatrix does not apply directly: its primitive cycles, positivity, Hecke eigen-equation and normalization must be proved for our object before importing the conclusion. Do not substitute the independent literal tower/OZ kernel for the actual Wilson actor.
2. Discharge the three concrete hypotheses of PublicMoment.public_moment: cuts (below), spanning-tree lower partition bound, slab upper partition bound. This closes the moment input of WilsonAnimals, not B itself. Formalize the written bounds of SITE-MOMENT-JAN02.md on the original law; no fresh model.
3. Complete actual pairWord exporter (PlantBarycenter.pairWord -> labelled Wilson network terms -> finite pair oracle -> complex common-preparation bank). Preserve lag, source label, denominators and errors. An injected expectation is not proof of B.
4. Use GLN's finite Gram/eigenform architecture only where we can derive the necessary identity on that bank. Prioritize exact reusable identities over full-repo import. Independently compare all final dependencies and axiom reports.

## Site-fold realization (mathematical argument for cuts; not native Lean checked)

Source pinned to upstream yang-mills-group/YM@319ecd5274241200b27bb5b143a59133fd670ea6, submissions/openai-20261028/submission/PublicWilson.lean: Configuration = (Site × Axis) -> g.image; plaquette is U(x,a) U(x+e_a,b) U(x+e_b,a)^(-1) U(x,b)^(-1). PACLAND WilsonFold.axisMirror uses stride 1 if j occurs in the two face directions, 2 otherwise, with shift 2-stride. This matches the following exact realization.

Let L=4n>0, j an axis and p a plane. On vertices set r(x)_j=2p-x_j mod L, preserving all other coordinates. For a positively oriented link (x,a), send it to (r(x),a) if a != j; otherwise (r(x)-e_j,j) and invert the group element. This map is an involution. Product probability Haar is invariant under the coordinate permutation and independent inversion (compact group Haar is inversion invariant). Put d=(p-x_j) mod L in 0,...,L-1. Tangential links at d=0 or L/2 are boundary links E0, individually fixed. All remaining links belong to E+ when 0<d<=L/2, and E- otherwise. Reflection exchanges E+ and E- bijectively.

For a face f=(x,a,b), write its cyclic ordered signed edge word w. If j not in {a,b}, reflecting the word gives the same oriented word at r(x). If j=a or b, the reflected word is a cyclic permutation of the inverse word at r(x)-e_j. For example j=a gives the reflected word based at r(x), with steps (-a,+b,+a,-b), which is the inverse-oriented face based at r(x)-e_a up to cyclic permutation; j=b gives (+a,-b,-a,+b), likewise. Hence the real normalized trace price is unchanged under the simultaneous field/face reflection, since trace is cyclic and real trace of inverse equals real trace for unitary matrices. This is exactly axisMirror, not a new reflection.

Each face is either wholly supported on E0 (boundary tangential) or supported in E0 union just one private half. In the normal case its normal links have the same d and its transverse links lie at d and d-1; if 0<d<=L/2 these are in plus or boundary, otherwise minus or boundary. In the tangential case all edges have the same d. For every nonboundary face, membership in E+ is exactly WilsonFold.keep and toggles under axisMirror. Boundary faces are fixed pointwise, including their marks, regardless of keep. This is the only subtlety at the two cut planes. Thus copied true and false are precisely the two full reflected patterns, with original marks on boundary faces.

For any mark set s define c_s(f)=1-1_s(f)/2, N_s=∫prod_f exp(-β c_s(f) price_f) dHaar. PublicMoment.reweight and the product-of-exponentials identity give mgf(law, action)(s)=N_s/Z, with Z>0. Condition on the Haar boundary variables z in E0. Let D(z)=prod_boundary exp(-β c_s(f) price_f(z)). Set
A(z,u)=sqrt(D(z)) prod_{f private+} exp(-β c_s(f) price_f(z,u)),
B(z,v)=sqrt(D(z)) prod_{f private-} exp(-β c_s(f) price_f(z,v)).
Using the coordinate reflection, regard both u and v as variables in the same private-half product Haar space. Let a(z)=∫A(z,u)du and b(z)=∫B(z,v)dv. Fubini yields N_s=∫a b dz. For copied true the minus factors are reflected plus factors with the same mark, and for copied false the plus factors are reflected minus factors. Boundary marks are identical and sqrt(D)^2=D. Consequently N_copied_true=∫a² dz and N_copied_false=∫b² dz. Cauchy-Schwarz proves N_s²<=N_copied_true*N_copied_false. Divide by Z² to get exactly FoldGram of normalized mgf (all values positive). The weights are continuous on finite compact products, so the integrals and squared functions are finite; no gap, asymptotic or Lie-chart assumption is used. This argument works for the upstream compact matrix GaugeGroup image, including arbitrary compact simple G in its representation.

### Native implementation contract

Use WilsonFold.axisMirror, keep, copied; do not change definitions.
- Define oriented link reflection and the three ownership types on (Site × Axis). Prove involution, boundary fixedness, plus/minus swap, and face support lemma by modular arithmetic.
- Prove price_reflect using the actual PublicWilson.plaquette expression and cyclic/inverse real trace. Handle both j=a and j=b explicitly.
- Build coordinate equivalence Configuration ≃ boundary × plus × minus, and minus ≃ plus via reflected link inversion; prove product-Haar transport using finite pi MeasurePreserving and Haar inversion. Existing YM/Slice/Independent.lean and Gate.lean are candidates; check their exact declarations.
- Define marked face products and prove the three pullback identities (mixed, plus copied, minus copied), keeping the boundary sqrt in both sides. Apply SiteMoment.product_gram then divide by PublicMoment.Z_pos; discharge cuts in PublicMoment.public_moment.
- Acceptance: actual theorem with no cuts argument, no added axioms or sorryAx, replay at pinned upstream; lower and upper still explicit until separately discharged. Do not report full moment theorem yet.

### Independent executable check

`python3 -O research/yang-mills/check_site_fold.py`
PASS: L=4 6144; L=8 98304; L=12 497664 face checks, total 602112, all axes and all plane locations by translation. Explicit exceptions (not Python assert) are active with -O. Checks reflected cyclic/inverse edge words and face ownership, link swap, fixed boundary and keep toggling. Finite test supports incidence only; all-volume argument above uses modular coordinate cases. No Lean executable was available here. Re-run on Mac and close the typed Fubini/measure-preserving glue before claiming verified cuts.
