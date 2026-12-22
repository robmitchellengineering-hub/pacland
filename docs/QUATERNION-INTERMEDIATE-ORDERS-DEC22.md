# Exact intermediate quaternion orders
Scope: O0=Z+2Zi+2Zj+2Zk inside Lipschitz OL=Z+Zi+Zj+Zk. H OPEN. Elementary proof, not Lean checked.
Additive intermediate lattices correspond to subspaces W of F2^3 by imaginary-coordinate reduction. Although O0 is not a two-sided ideal of OL, this additive correspondence is valid. Multiplication closure is equivalent to cross-product closure of W because the scalar term -u dot v is integral and imaginary part of (a,u)(b,v) is av+bu+u cross v.
Zero and full space are closed. Every line is closed since alternating cross product vanishes on dependent pairs. Seven lines.
Every plane is n-perp for a unique nonzero n in F2^3. For independent u,v in the plane, u cross v is nonzero and orthogonal to both, hence equals n. Thus plane closed iff n dot n=0, i.e. n has even Hamming weight. Exactly three normals (1,1,0),(1,0,1),(0,1,1). Hence exactly 12 intermediate unital orders (1+7+3+1), out of 16 additive intermediate lattices. Index in OL respectively 8,4,2,1.
Two independent calibrated imaginary residues u,v force full OL iff n=u cross v has odd weight, equivalently det[u v n]=n dot n=1 mod2. If even, they generate the corresponding index-two order. A third residue outside that plane closes the deficit.
A single residue cannot generate full OL as a unital algebra over O0: its line is already closed.
Suggested Lean targets: intermediate_quaternion_order_iff_cross_closed; binary_plane_cross_closed_iff_isotropic_normal; intermediate_lipschitz_orders_count; two_calibrated_residues_generate_iff_odd_normal.
Caution: classification only inside Lipschitz order, not all rational quaternion overorders or Hurwitz order. O0 not an ideal; do not use quotient ring OL/O0. No universal identification.

## Hurwitz extension
Let t=i+j+k, h=(1+t)/2, OH=OL+Zh. h^2-h+1=0, h^3=-1, N(h)=1. [OH:O0]=16.
An intermediate order A not contained in OL has intersection C with OL and A=C+Zq where q=h+v, v an integral imaginary vector (scalar absorbed). Since 2q=1+t+2v, C contains t. Thus its binary subspace W contains t. By the preceding classification W is the line <t>, one of three closed planes, or full.
Every such q has odd integral trace and integral norm, so q^2=tr(q)q-N(q) lies in C+Zq. To test closure it suffices to test qC and Cq. For x=2i,2j,2k, qx and xq are integral with imaginary residue t, hence in C. For an imaginary integral lift w of W, qw has half-integral coordinates iff the coordinate sum of w is odd. Subtract epsilon q, epsilon=sum(w) mod2, to obtain an integral quaternion. Its imaginary residue is
((w+t cross w-epsilon t)/2) + v cross w - epsilon v modulo 2 (use integer lifts in the half term).
For W=<t>, take w=t; h t=h-2, and v cross t-v reduces to (sum v)t, so both qt-q and tq-q lie in C. Hence all four cosets v modulo <t> give orders.
For a closed plane W, it contains an even-weight nonzero w distinct from t. Take w=(1,1,0) after cyclic permutation. Then h w has imaginary part (0,1,0) and scalar -1. Its dot with normal w is 1. The term v cross w has dot with w zero. Thus qw is outside C, excluding every plane. For full W there is exactly one extension OH.
Consequently there are exactly 17 orders in the interval [O0,OH]: the 12 inside OL, four with intersection C=Z+2Zi+2Zj+2Zk+Zt, and OH itself. This does not classify orders outside OH.
A calibrated trace-one norm-one element is impossible in OL (trace=2a even); in OH it has coordinates (1,±1,±1,±1)/2. Such an element distinguishes OL from OH but alone does not force OH, since four proper intermediate orders also contain half-integral elements. Adding i to any such element forces OH: intersection W contains t and e1, whose cross product (0,1,1) lies in their plane, but that plane is excluded for half-integral extensions. Therefore W must be full.
Suggested Lean targets: intermediate_hurwitz_orders_count, half_integral_order_excludes_plane, trace_one_unit_excludes_lipschitz, half_integral_and_axis_generate_hurwitz.
Elementary derivations, not yet Lean checked. H OPEN.
