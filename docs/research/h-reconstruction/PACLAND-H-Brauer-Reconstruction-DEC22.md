# PACLAND — Brauer reconstruction frontier, 22 December
Supplement to operational reconstruction; not a replacement for Tower Index or Proof Map.

## Actual model
At repository commit 9fbde9a3bab3f698e60a50dec5225ca72f65086a, src/pacland/operational_reconstruction.py defines 38 quaternion generators, 444 signed exchanges, and combined left/right recovery. Norm-five generators 1+2i and 1+2j generate Hamilton's rational quaternion algebra B; i,j are obtained by subtracting 1 and dividing by 2, and k=ij. B tensor B^op is M4(Q). Source explicitly marks quaternion-derived observations as not independent.

## Quaternion reconstruction
By ABHN, quadratic K embeds in B iff no ramified place splits in K. Over Q the Hamilton algebra ramifies at 2 and infinity. Weak approximation separates any two distinct finite ramification sets by choosing a quadratic field split at a place in their difference and nonsplit at all ramified places of the other algebra. With a known finite candidate set, one can isolate each ramification bit by prescribed local square classes. These are mathematical deductions, not independently observed PACLAND fingerprints.

## Higher Brauer classes
For a number field K, ABHN identifies Br(K) with finitely supported tuples of local invariants in Q/Z summing to zero (real places only 0 or 1/2, complex places zero). Restriction to L multiplies each local invariant by the local extension degree. Splitting probes depend only on the denominators, not numerators. Example over Q: invariants 1/5 at 3, -1/5 at 7 versus 2/5 at 3, -2/5 at 7; ABHN gives distinct classes with identical splitting behavior over every finite extension. Even opposite classes are indistinguishable by splitting alone. This is a rigorous obstruction to universal reconstruction from splitting probes.

## Calibrated subtraction
If an independently implementable tensor product with a reference Brauer class C is available, test local splitting of A tensor C^op. For candidate alpha_v=j/m, choose reference invariant j/m at v and -j/m at a distinct finite auxiliary place (ABHN). The local test at v is true iff alpha_v=j/m. With known denominator m, at most m-1 equality tests suffice by elimination. This is a conditional probe-design theorem, not a claim of an independent oracle. Global equality can also be tested by global splitting of A tensor C^op. Distinguish Brauer class from algebra isomorphism: degree plus Brauer class determines a central simple algebra. Do not treat number of shadows as a guarantee of injectivity.

## Sextant directive
Track denominator-only and numerator-sensitive observations separately. Record residual equivalence classes and require source independence for cross-shadow confirmation. Use calibrated reference subtraction only when physical/mathematical implementation is certified. Test the order-five counterexample as a negative control. No Lean build, repository edit, or independent PACLAND experiment performed.