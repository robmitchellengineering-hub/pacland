# Centralizer constraints
In the reduced presentation, write a=g4,b=g6,c=g7,d=g11,e=g17,f=g19,h=g20.
The short relators [-19,17,19,-17], [-19,-17,19,17],
[19,-17,-19,17] all express [e,f]=1.
For any map to a free group, either f=1 or e and f belong to the
same cyclic centralizer. If f is nontrivial, e=u^m,f=u^n for a
common root u, n nonzero. If f=1, e is unrestricted.
The two short relators [-4,-11,-7,4,-19,11,7,19] and
[19,-4,7,11,4,-19,-7,-11] imply respectively
a^-1 (cd)^-1 a = f^-1 (dc)^-1 f
and f a^-1 cd a f^-1 = dc (check order by direct expansion).
Rather than rely on these rearrangements, use original words in
any solver. Both give conjugacy constraints between products of c,d.
Next solve f=1 branch separately, then common-root branch. This
is a structural reduction, not a proof of existence or nonexistence.
No new computational search or Lean replay in this round.
