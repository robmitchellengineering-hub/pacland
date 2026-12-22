# PACLAND — Quaternion nilpotence probes (22 December 2026)

Supplement to the existing Dickson and nonabelian obstruction notes; not a replacement for Tower Index or Proof Map.

## Exact construction
Let E=C2^n, R=F2[x1,...,xn], n>=1. Use G=Q8 × C2^(n-1), mapping Q8 onto C2 by a nonzero character x and the remaining factors identically. The standard mod-two cohomology presentation of Q8 is F2[x,y,z]/(x²+xy+y²,x²y+xy²), with degrees 1,1,4. In degree two x² is nonzero (the sole quadratic relation is not x²). Multiplying the quadratic relation by x and using the cubic relation gives x³=0. Thus the character inflation has kernel (x³). By Künneth the full probe has kernel (x1³). It is noninjective, yet preserves D_n², where D_n is the product of all nonzero linear forms: x1 occurs exactly once in D_n, and x1³ does not divide D_n². This resolves the previous survival target in finite-group cohomology. It differs from the earlier Q8 -> C2² probe, which kills D2.

Rotate the quotient marking by GL(n,F2). The kernels become (ell³) for every nonzero linear form ell. Their intersection is (D_n³) by unique factorization. Hence these probes jointly reconstruct every homogeneous degree d<3(2^n-1); for d>=3(2^n-1) the residual dimension is binomial(d-3(2^n-1)+n-1,n-1). The prior abelian probes and real probes do not reduce this residual since D_n³ belongs to their kernels. For n=2 the first invisible degree rises from 6 to 9; n=3 from 14 to 21; n=4 from 30 to 45.

## Generalization and next task
Any finite group with a degree-one character of exact nilpotence height h (x^(h-1) nonzero, x^h=0) gives, after product with C2^(n-1) and rotations, joint kernel (D_n^h). Search for higher heights and certify the actual accessible family. A nonzero character lifting to C4 has square zero by the Bockstein exact sequence, so cannot preserve D_n². The Q8 character avoids this barrier.

## Scope and integration
Use standard Q8 cohomology presentation and Künneth as cited mathematical inputs; no Lean build or independent computational test performed. This is finite-group inflation, not absolute Galois detection or universal H identification. No GitHub changes. Sextant should register the marked quotient, exact kernel, height, degree threshold, and proof dependencies, distinguish Q8 -> C2 from Q8 -> C2², and require independent accessibility before using the probe for an unknown class. Preserve all previous notes.