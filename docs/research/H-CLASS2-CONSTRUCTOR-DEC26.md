# H class-two candidate — Dec 26

Constructor: scripts/h_class2_candidate.py, commit 0810e7dc8fb07d9e459976340c932af4d8c52724.

Independent JavaScript translation executed 1000 triples per integral/binary model, using LCG seed 26 (1664525,1013904223 mod 2^32), coordinates seed mod 41 minus 20. All 8000 assertions passed: associativity, right inverse, centrality of commutators, reduction homomorphism. Python source itself has not been executed.

Exact proof: f(a,b)_ij=a_j b_i is bilinear in the indicated cyclic coefficient modules. Hence f(a,b)+f(a+b,c)=f(b,c)+f(a,b+c), proving associativity. The inverse is (-a,-c+f(a,a)). Commutators have zero generator component, hence are central. Generator commutators span the entire exterior-square module. The radical of the wedge pairing is zero, by testing each coordinate against distinct basis vectors, so the center equals the commutator module.

Integral normal form: Z^10 x (Z/2)^18 as a set, Hirsch length 10. Binary reduction: 2^28 elements, center and derived subgroup of order 2^21. Squares are (0,f(a,a)); precisely the 8 generator vectors of weight <=1 square to zero, giving 2^24 elements of order dividing 2 and 15*2^24 of order 4. Thus the binary model has exponent 4, not 2. The genuine exponent-2 quotient is elementary abelian of rank 7. If B(7,2,2) denotes another convention, reconcile its defining relators before identifying it with this model.

Scope: this is the class-two coproduct of four infinite cyclic and three order-two cyclic groups in the class-at-most-two variety, with chosen generators. Abelianization alone does not determine the group or the squares of lifts. A shadow identification needs explicit generator images, relator checks, and a normal-form injectivity certificate (or a measured kernel). No such comparison is claimed here.

Next: recover latest unmerged marked transports and Magnus relation spaces, compare actual generator powers and commutator coordinates; lift only the surviving relations to degree 3 and above. Do not infer a unique full H from a class-two quotient.
