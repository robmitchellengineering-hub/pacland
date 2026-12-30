# H relational literature — 2026-12-29
Companion to H-RELATIONAL-GEOMETRY-DEC29.md. User explicitly identifies prior MERA work as inspiration. Literature triage based on abstracts and accessible excerpts, not full proof audit.

## Sources and transferable machinery
- Heydeman, Marcolli, Saberi, Stoica, Tensor networks, p-adic fields, and algebraic curves (arXiv:1605.07639): Bruhat–Tits tree for PGL2(Q_p), boundary P1(Q_p), scale as depth, p-adic holographic geodesics and entanglement. https://arxiv.org/abs/1605.07639
- Marcolli, Holographic codes on Bruhat–Tits buildings and Drinfeld symmetric spaces (2020): higher rank buildings, arithmetic physics and holographic codes. https://intlpress.com/site/pub/files/_fulltext/journals/pamq/2020/0016/0001/PAMQ-2020-0016-0001-a001.pdf
- Czech et al., Integral geometry and holography (2015), DOI 10.1007/JHEP10(2015)175: conditional mutual information and kinematic space; Tensor networks from kinematic space (2016), DOI 10.1007/JHEP07(2016)100: MERA may model geodesic space rather than bulk directly.
- Hung, Li, Melby-Thompson, p-adic CFT is a holographic tensor network, DOI 10.1007/JHEP04(2019)170: correlation-function reproduction in specified p-adic CFT model. Wilson line networks in p-adic AdS/CFT, DOI 10.1007/JHEP05(2019)118: Wilson network representation of boundary correlations. Not a proof of PACLAND YM or H.
- Abramsky and Brandenburger, The sheaf-theoretic structure of non-locality and contextuality, arXiv:1102.0264: global-section obstruction; Abramsky, Mansfield, Barbosa, The Cohomology of Non-Locality and Contextuality, arXiv:1111.3620: nonzero cohomology obstruction sufficient, not necessary. Use for local-global prime compatibility, not claim of quantum contextuality.

## Concrete import targets
1. Build finite rooted residue trees (p children per vertex; full Bruhat–Tits tree has p+1 valence), cross-prime marked transport. Hamilton algebra is division at 2, so its own local norm-one group does not have the split PGL2 tree; distinguish residue hierarchy from group building.
2. Construct a presheaf of admissible shell lifts on prime subsets. Distinguish true ternary relation from natural join of pair projections; pair projections alone cannot recover it universally. For each false join compute obstruction to lifting with the known shell constraint. Cohomology is a candidate certificate, not guaranteed complete.
3. Define empirical entropy on explicitly specified uniform shell distribution, compute conditional mutual information I(X;Z|Y), compare true relation and false join, and assess held-out windows. Classical entropy is not quantum entanglement. Do not infer a hyperbolic metric from arbitrary CMI without metric and distortion checks.
4. Compare tree, hyperbolic 2D and 3D representations using held-out distances, four-point hyperbolicity, boundary topology and matched null controls. A regular tree alone is not quasi-isometric to H2 (boundary Cantor vs circle). Existing PACLAND MERA QI claims require exact domain and metric audit before reuse.
5. Test mixed-prime transport and tensor contractions with existing h_observe, h_constraint_compiler, h_active_measurement and h_primes; use existing 240/672 shell and unresolved windows. Separate supplied tags from learned features. No new verdicts until replay.

Status: source triage and research plan, no experiments or Lean verification executed. No identification of universal H.
