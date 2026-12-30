# H — sample normalizer audit (30 December)

Baseline: 43246dd43ba2150ecee829acd988d07d3ccced15 (characteristic-filtration research); integration head observed c1695aa2395cb5b9ed6ff3d67462ec7c7ac47aa6. This isolated lane does not modify either active branch.

## Exact result
The three stored full-rank samples in H-NILPOTENT-ENVELOPE-INTERTWINER-DEC30.json obey all 16 deck intertwining equations each, but fail binary stabilizer normalization. The corrected basis has identity restrictions on its 210 free coordinates. For each sample P compute residual r_i = P s_i P^-1 minus its unique free-coordinate reconstruction in S. Over F2, the rank of the residual map is 210 minus dim(S intersect P S P^-1).

| Transposition | Failed basis tests | Residual rank | Intersection dimension |
|---|---:|---:|---:|
| 1023 | 207 | 102 | 108 |
| 0213 | 207 | 96 | 114 |
| 0132 | 207 | 89 | 121 |

All 16 deck matrices passed all 210 basis tests. Each sample passed all 16 deck equations. Invertibility checked by binary Gauss-Jordan, all bit arithmetic exact BigInt. Negative orientation control: transposed samples fail all 210 membership tests. First nonzero residuals (zero-based basis indices, packed row-major hex):

- 1023: index 1, 80020000000000000000000004001406c0000000d80000000002000a0000440050000000000010120041b000000000410a1106c0000000010428440020020000245040506c00000000000000000000000036000000000040c201090028402a01a3080000000000848014000010120042a200300000410a11
- 0213: index 1, 80020d80000001b0000000000000000000000000d800000000000000000040a0400000882200001104400000000000020e0000000000000008380000002008802034e0006c000000000000000000000000360000000050600021401110542a42270a8360000000890480220000110450101e000036020e00
- 0132: index 1, 800080d80000001b0000000000400140000000000d8000000000020008000400040000000000010000401b000000000044c0506c0000000001130140102800a8104302110000000000000000001b0000000000000000258a1c2a10211385402600008000000000201801a000010000412341e208036044c05

Replay: node scripts/h-reconstruction/audit_sample_normalizers.mjs. Computation executed in ChatGPT JS tool against the fetched pinned JSONs; this file is a replay implementation, not a native Mac or Lean receipt. No claim of nonexistence of lifts across the entire 113-dimensional spaces; quotient descent is not meaningful for failed normalizers. Next: solve the remaining nonlinear membership equations on the constrained spaces and only then test Q and Coxeter relations. Preserve distinction between normalizing the cubic stabilizer and preserving the actual cubic tensor.

## Sextant live access
Request 8217341105, nonce 2527af0266c8c406, [receipt 8217374573](https://github.com/robmitchellengineering-hub/rob-mesh-enhancement/issues/1#issuecomment-8217374573): sextant-catalog, Mac/Darwin, exit 0, source 65c5e730220dcfcd7155a4474543adc799a67ba9, stdout SHA-256 81e94675ff7c10c9cc09f76a4694e2cf20aa1367d2922ccd92f29324ba9a942c. The older deployed catalogue has no dedicated h-* claims; its verdicts must not supersede the current H research registry. No claim of native H calculation. Native bridge upgrade to reviewed new H pin is a separate integration obligation.
