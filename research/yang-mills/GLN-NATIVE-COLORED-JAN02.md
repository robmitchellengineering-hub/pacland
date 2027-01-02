# GLN integration on the public Wilson law · 2 January 2027

Based on integration e70402f5 and research 1f9e0133. The research branch diverged from the integration branch. This is a targeted port. No full branch merge, no GLN import and no change of existence witness.

## Native Lean 4.35.0 on Linux

Use bash openai/run_gln_colored.sh with the upstream submission directory as first argument and PACLAND plus Mathlib libraries on LEAN_PATH. The module builds ran individually locally. PublicTheory, PublicWilson and YM/Gauge/MatrixGroup were byte-compared with the local OpenAI submission. The prior 17 SiteMoment, WilsonFold and PublicMoment axiom reports are clean. The new reports follow below.

* ColoredMoment.lean proves colored_spread. For an occupied support s maximize r^|d| Z(s,d) over d ⊆ s. Copy monotonicity preserves inclusion. The two copies conserve each count by sum_sizes. Thus the squared middle value is bounded by the product of the two support maxima. two_atom realizes that inequality as a numerical Gram certificate on Bool, allowing the original binary site_from_fold and spread to be reused. This numerical realization is used only AFTER a cut inequality, never to prove a physical cut from nothing.
* PublicColored.lean proves partial_pos and public_colored for s = D ∪ T, d = D, with s minus d receiving coefficient α. Reweighting is on wilsonLaw with probHaar. For L=4n, I>0, A,B≥0, b≤BL, the existing tree lower, log((√I)^|D| partialZ) ≤ 3(L⁴−L³)(A−b) for every pattern, and Gram for copied unscaled ratios partialZ/Z, the conclusion is (√I)^|D| E exp(Σ_D X + α Σ_T X) ≤ exp(256(96+3A+4B))^|s|. Take d=s for full deletion. α is unrestricted in the implication, while the proposed analytic upper uses α<1. I must be instantiated as the single-link integral. This reuses total_cost. public_moment and its own half-temperature hypotheses are unchanged.
* BestSlab.lean proves best_slab for arbitrary deletion sets, minimizing hits over every axis and every translated missing layer with twice the minimum at most |D|. This discharges selection only. The retained Haar change of variables, tree estimate and physical color cut remain.
* CubeTransport.lean and PublicCube.lean give the noncommutative transport and five-term inequality directly for PublicWilson.plaquette. Multiply by β≥0 for actions. FourShells.lean proves separate for distinct transverse axis/sign pairs on the periodic lattice with L≥4, using unordered axis pairs. Identifying these tile sets with canonical ordered public faces and packaging the repair choice still require glue.
* ShellCode.lean proves encode and count for an arbitrary relation, a root, the external neighbor shell and the connected cut property. A deterministic fresh frontier choice suffices. The decoder stores the rejected positions among f+b−1 tests, giving choose(f+b−1,b). No degree hypothesis. This uses a choice of frontier, without requiring FIFO order.
* SignedHoles.lean proves pair_energy from projection energy identities and cross angle c. Dividing by two gives 3/4 for c=1/2 and 1/2 for c=0. Haar compression, orientation comparison and the complete operator bank still require proofs.

## Signed hole grouping and the exact limit of the shortcut

For a connected fixed backbone K containing both sources and a set U of optional faces in its external shell, suppose every neighbor of U lies in K ∪ U ∪ ∂K. For any H ⊆ U, γ = K ∪ (U minus H) is connected. Its shell is exactly (∂K minus U) ∪ H. Every rejected face touches K and no accepted face can create a new exterior neighbor. In the normalized component identity of 1f9e0133 the common F is ΔPΔQ times active factors on unmarked K and shell factors on ∂K minus U. All toggles use the SAME μ².

free_holes gives the marked sum over H as F ∏_{i∈U}(1+(z−1)a_i), a_i = I² exp(Y_i). resummed proves the integrated cancellation at z=1 given integrability of each term. This eliminates arbitrary interacting optional holes in such a family, with no independence assumption. The geometric application here is written. The finite sum and integral interchange are Lean checked.

For a window restriction the coefficient of z^h is needed. Written differentiation at z=1 gives, for exactly h holes, Σ_{j≥h} (−1)^(j−h) choose(j,h) Σ_{|J|=j} E[F ∏_J a_i]. This follows by expanding the displayed product in z−1. For an interval [m,n], j>0, the coefficient multiplying the j-th sum is the lower endpoint (−1)^(j−m) choose(j−1,m−1) minus the upper endpoint (−1)^(j−n−1) choose(j−1,n), with out-of-range terms zero. The j=0 term survives iff m=0. Use f=|K|+|U|−h and b=|∂K|−|U|+h. This leaves signed endpoint terms even for free holes. Setting z=1 within that window is invalid. No nonoverlapping covering with summable endpoint control has been established. The generic pairWord exporter, normalized source comparison and B remain open, with reg and h explicit.

## Exact finite controls

Linux Python 3.12 -O via uv, NumPy and SymPy. Only the three new entry points ran. Their H registry and script blobs are on research/h-gln-mining-jan02 at dc7f74be73cca906bfd5905a50abcffec70a369b. All three H replay calls returned REPLAYED. Sharp Walsh includes the 9/16 four-replica check. Normalized deletion includes 2048 exact partitions and 128 masks. Bulk includes 4096 S3 cubes, 72954 repair checks, 1041 component codes and 96 mixed masks. These checks do not prove the general analytical hypotheses.

## New axiom reports

```
'YangMills.Pacland.WilsonAnimals.SiteMoment.two_atom' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.WilsonAnimals.SiteMoment.copy_mono' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.WilsonAnimals.SiteMoment.colored_spread' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.WilsonAnimals.PublicMoment.partial_pos' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.WilsonAnimals.PublicMoment.public_colored' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.WilsonAnimals.SiteMoment.best_slab' depends on axioms: [propext, Classical.choice, Quot.sound]
'YM.Gauge.step_chord' depends on axioms: [propext, Classical.choice, Quot.sound]
'YM.Gauge.cube_price' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.WilsonAnimals.PublicMoment.plaquette_cube' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.Shell.encode' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.Shell.count' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.Replica.free_holes' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.Replica.resummed' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.Replica.pair_energy' depends on axioms: [propext, Classical.choice, Quot.sound]
'YangMills.Pacland.Cube.separate' depends on axioms: [propext, Classical.choice, Quot.sound]
```
