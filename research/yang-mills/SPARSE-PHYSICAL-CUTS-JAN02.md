# Sparse physical cuts on one Wilson family · 2 January 2027

## Decision

Change the main search from absolute estimates on replica components to a loss of conditional variance over a physical time slab. Keep the earlier moment work for errors. B is open. This is a different finite-volume sufficient input. It does not make the infinite-volume spectral difficulty disappear.

## Source contracts inspected

Construction.lean, YangMills.constructed fixes C before the requested extraction p and then produces q,S,F,L,Q and the same hierarchy on p.refine q. Use the existing positive penalty 1. YM/Extraction/Orders.lean and Limits.lean specify full mesh first at each suitable period, then the refined period sequence. Final.onward alone cannot change a table. Choose p BEFORE obtaining Final. No change to the selected character, fields or Wilson law. CommonPlant.tableReturn and table_eq use the unselected room. common_plant_target still needs reg, inc and h on the same hierarchy.

Use a countable list of individual strict positive-time probes. Take rational separated positive tuples, basis tokens in the pre-quotient reference frames, and a shrinking sequence of normalized smooth bumps around each tuple, supported strictly inside that open set. Include all lengths. Multilinearity expands arbitrary token lists, including the anti-linear first slot. In the limiting room these vectors have dense linear span: use continuity of the two-sided Gram kernel on separated half-space tuples to approximate a point plant in squared norm by integrating the two bump variables, then approximate its coordinates by rational ones. Use YM/Euclid/RPPeak.nearGram, Bulb.available and Pairing.withOther and the GNS span. The mixed bump/point limit and density adapter are written obligations. No assertion of cyclicity of a single trace field.

## Finite test

Fix q = exp(−M)^2, Q = q² with M>0 common to this G. For a fixed smeared probe F use X=F−τ₁F. Translations are physical units, D lattice steps each. Set a(n)=RP(τ_n X,τ_n X) on the actual normalized periodic Wilson law, with a site seam and all supports (including stencils) strictly in the open half. Require enough room for every translated probe used. For R(t)=Re RP(F,τ_t F) the combination is R(2n)−2R(2n+1)+R(2n+2). This removes the invariant sector even in a phase mixture.

For i+2≤L+1, RP applied to τ_(i+2)X−Q τ_i X gives

    a(i+2)−2Q a(i+1)+Q² a(i) ≥ 0.

Use translation invariance to center the mixed term at i+1. YM/Slice/Reflection.reflected_positive and YM/Cells/Certificate.laws supply the upstream seam theorem. Check Interior, time reflection of the calibrated insertions, even side and exact translation in the adapter. Fixed-lag mesh and volume convergence should be obtained by the separated pair tests above, without assuming any convergence at moving lags.

For each integer r≥1 ask for arbitrarily large periods p where arbitrarily fine meshes N pass the following joint test. For each of the first r probes find its own admissible L≥r with

    a(L+1)−Q a(L) ≤ Q^L/r.                                     (S)

Zero norms need no division. One common period and mesh per finite list suffice. Pick increasing p_r, then invoke constructed on that order. Every refinement keeps eventual coverage. The mesh witnesses need only be cofinal since constructed gives full mesh convergence for each fixed test. No diagonal joint limit.

## Checked scalar theorem and written spectral step

Set d(i)=a(i+1)−Q a(i). The RP square gives d(i+1)≥Q d(i), so (S) implies d(n)≤Q^n/r for every n≤L. SparseReturn.lean checks this including the two ordered limits in sparse_ordered. The conclusion is A(n+1)≤Q A(n) on limiting readings. Local is just the displayed three-term inequality and contains no assumed gap. Lean does not yet instantiate the Wilson adapters.

For the limiting probe vector v in the unselected room write s=exp(−E). Then A(n)=∫ s^(2n)(1−s)² dν_v. Any positive weighted mass with s²≥Q+δ would beat Q^n A(0) for large n. By a countable union the projection onto q<s<1 kills each probe. Its kernel is closed and linear, hence contains the full room by density. This is why no cross-probe matrix bound is needed. The original signed form follows by integrating (s−q)(1−s) on each prepared vector, which supplies CommonPlant on the same table. Keep reg and h. This is the unselected sufficient route and could still be stronger than the selected gap alone.

Conversely, a good unselected refinement gives these tests for each fixed r by taking L=r and using positive tolerance and ordered convergence, provided the RP and geometry adapters hold. Thus this is a search over available extractions, not a cheap proof of the interacting estimate. Failure for fixed Q forces one finite r such that at every sufficiently large period, eventually in mesh some member of the first r fails at every admissible L≥r. The offending index may vary. A stronger diagnostic follows by using L=r alone: failure of the test with L fixed to r gives the same obstruction at r, which propagates forward by RP. This is a finite list with a uniform normalized margin 1/r, not a computable upper bound on r.

## Physical attack using differentiated conditional expectations

For site reflection condition on spatial seam links at both bounding planes. If the two open halves factor and are mirror copies, a(n)=‖E[X | B_n]‖², where B_n consists of both planes shifted back by n physical units. This follows by conditional independence and translation of the entire configuration. B_n and B_(n+1) are not nested. Put J=B_n∨B_(n+1). By orthogonal projection,

    a(n)−a(n+1) = ‖E[X|J]−E[X|B_(n+1)]‖² − ‖E[X|J]−E[X|B_n]‖².

For support in the common interior, Wilson locality reduces E[X|J] to the two inner planes. The first term measures information lost on retreating the near plane, the second information gained by advancing the distant plane. Dropping the second gives the WRONG direction for a lower bound.

A concrete lower bound for the first term uses any J-measurable probe Y centered conditionally on B_(n+1). Its square correlation |E[conj(Y)X]|² divided by E|Y|² is a lower bound. Generate Y by a gauge-link derivative on the discarded near plane using a smooth vector field V and the Wilson score Y=div V−V·∇S. To ensure J-measurability use the marginal action on J, equivalently project the full score onto J. Warning: the raw local score is orthogonal to X for disjoint support by integration by parts. Projecting it changes that correlation and requires an actual conditional response calculation. For field V depending only on J the projected score is still centered on the retained planes. The exact identity E[conj(Y) X]=−E[conj(V)·∇ E[X|J]] uses the marginal derivative. Differentiate normalized slab readings by the connected covariance with the boundary action derivative. The research target is a lower bound for these near responses, with a smaller upper bound on the far response, on some late cut for the finite list. No lower bound is inferred from an upper animal count. This attack has not established (S).

## Controls

Python -O check_sparse_return.py uses exact fractions. Tiny soft weight 10^(−10) first violates at n=21. A uniform [0,1] moment measure passes the RP squares and has no gap. Finite early success and RP alone cannot close B.

Linux Lean 4.35.0, individual file, standard axioms only:

```
'YangMills.Pacland.Sparse.back' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.Sparse.moving' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.Sparse.strip' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.Sparse.one_cut' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.Sparse.ordered' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.Sparse.error_back' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.Sparse.sparse_ordered' depends on axioms: [propext, Classical.choice, Quot.sound]
```
