# Targeted full-coordinate filtered overlap verification

The existing homogeneous overlap audit already verifies degree three in all 35 coordinates. A new full cubic expansion alone does not independently verify the filtered overlap: for quadratic-leading f, the ambiguity f_ab c - a f_bc has degree-three part determined by q, and cubic corrections first enter at degree four.

## Exact coefficient oracle
For a word w of length d, compute coefficients of each original generator series recursively using only contiguous subwords of w (including empty). Product coefficient is sum over cuts w=uv. Inverse of 1+X has empty coefficient 1 and coefficient at nonempty w equal to -sum over nonempty prefixes u of X[u] times inverse[v]. For original relator evaluate by repeated cut convolution. At degree d>=2, set unknown generator coefficients of w to zero, evaluate selected 350 relators at w, then solve E_pivot delta=-error with the same inverse matrix used in degree2 and recursive projection scripts. Store the 385 resulting coefficients for w. This is exact for arbitrary word and does not require dense 35^d arrays. Cache all subwords. Extract each selected residual relator coefficient after correction. Use constant row operations on entire series to normalize quadratic leading terms; compute the row transform from the actual selected residual quadratic initials, not by assuming their ordering matches the stored Omega contractions.

## Filtered overlap
Use the stored prime-local monomial orders. For each truncation N, reduce the two branches of the unique critical word using actual filtered rules, truncating at degree >=N. Compare sparse normal forms. At N=4 the existing homogeneous certificate suffices. N=5 is the first new filtered check. A coefficient oracle alone does not guarantee efficient sparse enumeration: to generate all nonzero cubic terms may still require 35^3 queries. An alternative is to compute a single requested output coefficient by reverse dependency traversal of the finite rewrite graph. This may also grow exponentially. Do not claim polynomial complexity.

## Acceptance and handover
1. Verify oracle against existing degree2 full and degree6 projected substitution.
2. Verify full quadratic row transform and rule ordering.
3. Replay N=5 actual filtered overlap or use the exact geometric syzygy certificate and formal filtered Diamond theorem as the proof route.
4. Keep the latter separate from executable overlap tests. The all-order theorem does not require numerical N=5 replay if the exact lift is formally proved.
5. Prioritize Lean formalization of the exact syzygy and filtered Diamond over indefinite dense experiments. No new full-coordinate filtered overlap was executed in this round.
