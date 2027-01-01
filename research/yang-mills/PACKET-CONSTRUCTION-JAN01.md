# A2.2 packets for the selected actor

1 January 2027. The estimate proved here is the relative approximation in `PacketBudget`. The separate `SampleSmall` bound remains open.

## Construction on the same witness

Fix C,p,S,F,L,Q from upstream `constructed`, g arbitrary, and fix w,n,j. Write X for F.α.space.X, μ for its probability law, a for the selected point, d for `phaseDrop F L w n`, W for the squared j-th tent and D=∫W dμ. We have D>0 by full support and `tent_mass`. Put ε=1/(j+1).

1. At each phase i let y be the image under L.J i of the actor word vector. By the definition of bHeat and the adjoint identity, d(i) is the difference of the two real chamber heat returns on y. The GNS map from finitely supported future words has dense range (`GNS.whole`). Both heat forms are continuous. Hence some finite preparation b=(u,c) has
   |Re H_b(i)−d(i)|<ε/2, where H_b is the difference, at n and n+1, of the same complex quadratic return on ∑ c_a plant(u_a). This is a pointwise existence statement. It makes no continuity assumption about the choice of vectors across phases.

2. For any fixed b expand that return at lag k as
   ∑_{a,l} conj(c_a)c_l χ_{P(a,l,k)}, where P is the **single** word reflect(u_a) ++ travel(u_l,tick k). This follows from `plantPair_word`, `Cluster.track` and `pairWord_distinct`. Here χ_u(i)=character_i(Ground.M u). Every such function is continuous by decomposition.weak, including at lag zero. By `phaseDrop_cont` the sets where the strict inequality in step 1 holds form an open cover. Take a finite subcover and a subordinate nonnegative partition of unity r_b. Thus |∑ r_b Re H_b−d|≤ε/2 everywhere. This replaces a rate requirement for any single preparation near the selected phase.

3. These whole-word characters separate X. Equality on them implies equality on every generating slot by `Ground.spots`, on the generated star algebra by induction and on its closure by continuity. Injectivity in `decomposition.onto` gives equality of the phases. Adjoints of generators are again generators by `Ground.star_mem`. The operator Ground.M is itself a slot by `Spread.Resolution.place_exists`. The constant polynomial is the empty list of letters. Complex Stone–Weierstrass now gives density of the list polynomials. These steps need neither a finite set of all phases nor a character basis for individual plaquettes.

4. Approximate **only the weights** √(W r_b) by complex list polynomials p_b, simultaneously over the finite subcover. The map from the tuple p to ∑ star(p_b)p_b H_b is continuous in uniform norm. Choose the tuple so the latter function differs from ∑ W r_b H_b by less than εD/2 in uniform norm. This costs εD/2 after integration since μ is probability. The partition step costs at most (ε/2)∫W dμ. Thus
   |∫ Re(∑ |p_b|² H_b) dμ − ∫ W d dμ| ≤ εD.
   The choices of cover and required precision can depend on the word, lag and tolerance. No target mean, drop or answer is inserted as a train coefficient.

5. Expand the square before appending the reflected pair. For p_b=∑ z_r χ_{l_r}, each train has the letters of the adjoint monomial r, then those of monomial s, then P(a,l,n+e), e=0,1. The coefficient is
   (−1)^e conj(z_r)z_s conj(c_a)c_l / D.
   Adjoint letters can stay in forward order since the evaluated characters are scalar. Give successive cars velocities 0,1,2,… along the time axis. `ride_line` proves all pairwise relative time displacements tend to +∞, and `ride_fst` preserves the original word list. Multiplicativity identifies the character of Ground.starU with the product of the χ values. No claim of finite-separation independence is made. The list of trains therefore satisfies
   |sum(trainValue) D − numerator| ≤ D/(j+1)
   for **every** j. Choice over w,n,j gives the required function. The existing `native_samples` transfers the estimate to separated Wilson tests, preserving `trainOrigin`. It adds another D/(j+1) of error, so the relative rate still tends to zero.

## What was checked

The following original files passed Lean 4.35.0 on Linux, mathlib 56a005855ea17e0b0958f73ec801ae140b0a1679. Each printed result below reported exactly [propext, Classical.choice, Quot.sound]. A second import of the objects checked the principal declarations together.

| File | Checked results |
| --- | --- |
| [PacketCore.lean](openai/PacketCore.lean) | poly_dense, patch_near, weighted_budget |
| [PacketCompiler.lean](openai/PacketCompiler.lean) | ev_diff, ev_compile, issued_integral, packet_budget |
| [PacketGround.lean](openai/PacketGround.lean) | sep_slots, ride_fst, ride_line, hit_dense |
| [PacketHeat.lean](openai/PacketHeat.lean) | heat_spectrum |
| [WilsonIncidence.lean](openai/WilsonIncidence.lean) | product_local, product_invariant, beta_uniform, forest_base_small on unmodified PublicTheory, PublicWilson, ChallengeSpec from 319ecd52 |

The checked `Packet.packet_budget` takes character separation, conjugation, the train integral identity, continuity, positive mass and the pointwise preparation property. The last property is supplied by `hit_dense` with the GNS and pair identities. [PacketNative.lean](openai/PacketNative.lean) specializes the interfaces and states `native_packets`, `native_packet_samples`, `plant_hd` and `plant_hs`. **That specialization has not been compiled.** No native axiom report for it exists in this round. The Mac version of [PlantBarycenter.lean](openai/PlantBarycenter.lean) is copied from 306b856688f31ffca898f4247c315ba1ddd56d16. The same A22Native and A2Phase sources are on both branches. Keep the previous CommonPlant draft on 6499ee3a separate.

For native replay run `bash research/yang-mills/openai/run_packets_cached.sh "$HOME/Documents/ym-openai/submissions/openai-20261028/submission"` in a clean checkout of the assigned SHA. The runner checks the earlier source hashes, uses the native cache and writes into fresh scratch. Syntax and check-only mode passed here. Full execution needs Lean 4.32.0 and the native submission objects. Report the first error verbatim or the actual axiom lines. Preserve the statements.

## What remains

For the plant version of WordDecay choose v_i(u)=plant_i(u) and T_i=E_i(1). Density is the Gram field `dense`. The semigroup identity gives T_i=E_i(1/2)* E_i(1/2) with the first factor adjointed, so the spectrum is nonnegative, and `shrinks` bounds it by one. This does not exclude spectrum approaching one. Continuity of individual returns follows from `plantPair_cont` and integer iteration of the semigroup. Ordered smeared limits followed by bump limits must still be respected.

In the packet route the remaining estimate is `SampleSmall (hierarchy F Q) xs order M` for the **same** samples, one M>0, every word and every δ>0, some n chosen before arbitrarily late j, then volume index, then mesh index. The uniform approximation controls the signed result, not the absolute coefficient sum, radius costs or normalized polymer weights. No exponential rate follows. See [the finite Wilson analysis](WILSON-FOREST-JAN01.md). A positive physical rate, final single-witness assembly and the physical coverage audit are still necessary for a Millennium claim.
