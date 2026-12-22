# Higher Pfister discriminator — 22 December 2026

Status: mathematical deduction using established quadratic-form theory; not Lean checked or tested on prime-exchange data.

Over Q compare q=<<-1,-1,-1>>=<1,1,1,1,1,1,1,1> and h=<<1,-1,-1>>, a hyperbolic eight-dimensional form. Both belong to I^3 in the Witt ring, so their dimension parity, signed discriminant and Clifford invariant agree (trivial). Their e3 invariants differ: e3(q)={-1,-1,-1} restricts to the nonzero cube of the generator in H*(Gal(C/R),F2)=F2[t], whereas e3(h)=0. Thus the lower cohomological invariants do not determine the higher form, even at fixed dimension. Real signatures 8 and 0 distinguish them. These are not examples of identical full quaternion multiplication data; they are examples of identical lower Witt invariants.

General construction: q_n=<<-1,...,-1>> and h_n=<<1,-1,...,-1>> have equal dimension 2^n, both in I^n, and zero images in all lower associated graded quotients in the sense of successive obstruction vanishing. e_n(q_n) restricts to t^n, nonzero; h_n is hyperbolic. No fixed truncation of this hierarchy determines arbitrary higher symbols. One real signature observation distinguishes this particular family, so it is not a lower bound on the number of arbitrary probes.

For actual prime-exchange data, ask whether there is an independently observable degree-three class with a justified map from the data, not merely a constructed octonion or Pfister form. The norm of the reconstructed quaternion supplies e2 but does not canonically specify an arbitrary e3. A candidate extension by a third square class c gives {a,b,c}; compare c=1 and c=-1 for a=b=-1. Both retain the same first two slots, but yield zero and nonzero e3. This is an explicit ambiguity of extensions, not evidence that either is the actual H.

Next: search existing prime records for independent triple relations and establish their invariance and cohomological interpretation before claiming a degree-three observation. Preserve existing architecture and proof ledger.
