# H reconstruction handoff · 27 December 2026

The [central-lift request](https://github.com/robmitchellengineering-hub/pacland/blob/5f205f451801164f8c4a5e97a24919b5b4eabb94/scripts/h-reconstruction/results/deck-prime-bridge/CENTRAL-LIFT-STATUS.md) is resolved on `research/h-family-kernel-dec27`. All calculations below use presentation 0. The two independent results concern the original marked group G and the rational filtered structure. Neither identifies G with a compact observable completion.

## What the other session needs

* [Full R and radical](central_lift_exact.json) · [replay](central_lift_exact.py) · [solution and proof](CENTRAL-LIFT-RESULT.md). Use the left kernel of the exponent matrix on the second Fox coefficients, or solve the pivot images through each order. The raw rank 16 becomes relation rank 3. The dimension 13 is the quadratic **quotient**. In order (24,26,27,28) the radical is (1,1,0,1).
* [Independent 36-relator check](direct_cubic_witness.py). Generator 19 represents the radical. Its commutator with 27 survives every quadratic correction. The two rank jumps are 12 → 13 and 3 → 4. No rational central lift exists. A rank-three map to the free rational prounipotent target is impossible.
* [Free corank proof](FREE-CORANK-ONE.md) · [parity verifier](free_corank_certificate.py). Every discrete free image of G is cyclic or trivial. The order-64 unitriangular group over ℤ/4 is excluded already by six parity constraints. No free pro-2 quotient of rank two exists either. This does not preclude free subgroups or free quotients of finite-index subgroups.
* [Exact graded computation](graded_rank_exact.py). The free three-generator graded model with one additional central direction still agrees through degree five. The existence of a graded central line does not imply a central element in the filtered algebra.

## Rational graded calculation

| Degree | Tensor monomials | Cumulative relation rank from degree 2 | Homogeneous quotient | Independent brackets |
| ---: | ---: | ---: | ---: | ---: |
| 1 | 4 | 0 | 4 | 4 |
| 2 | 16 | 3 | 13 | 3 |
| 3 | 64 | 27 | 40 | 8 |
| 4 | 256 | 162 | 121 | 18 |
| 5 | 1,024 | 822 | 364 | 48 |

After the same pivot elimination as in the cubic calculation, include each product u r v of a residual with monomials on both sides of total length at most d−2. This gives 36 times the sum of (k+1)4^k over k from 0 to d−2. At d=4 this is 2,052 rows, with each placement counted once, and at d=5 it is 11,268 rows. The earlier modular computation counted redundant placements. The full degree-five matrix has 1,360 columns and is processed one sparse row at a time.

Use least-degree pivots, then lexicographic order within each degree. Truncating the echelon basis at n preserves precisely the pivots of degree at most n. Subtract the new pivots from 4^n to obtain the homogeneous quotient dimension. Adjoin the right-nested length-n brackets of the three complementary variables to this truncated basis and count independent additions. These brackets are leading terms of iterated group commutators. Independent images give a lower bound for the rational lower central ranks.

For the matching upper bound, combinations of relators with zero exponent sum give degree-two Lie relations. Their tensors are the projected Fox rows, since products add their quadratic parts after projecting away the linear relators. They span exactly the three brackets with the radical. Thus Jacobi eliminates the radical from every bracket of length at least two. The remaining brackets are spanned by those of the free Lie algebra on three letters. Their dimensions through degree five are 3, 8, 18 and 48, as can also be checked by expanding the same brackets in the unrestricted tensor algebra. The bounds agree.

Run in this directory with Python and SymPy, keeping assertions enabled.

~~~sh
python central_lift_exact.py > /tmp/central-lift-replay.json
cmp central_lift_exact.json /tmp/central-lift-replay.json
python direct_cubic_witness.py
python free_corank_certificate.py
python graded_rank_exact.py
~~~

The graded script checks degrees through four in three coordinate systems and degree five in (19,26,27,28). These are exact Python calculations and paper deductions. No Lean replay is claimed.

## Next structural question

Stop searching for a discrete free quotient of rank at least two. To test the all-order graded model, use C,X,Y,Z in order (19,26,27,28) and orient the three quadratic leads CX, CY, CZ to move C to the right, retaining the higher-order tails. There is no overlap between those three leading words. Check the remaining residuals in normal form and seek a proof they vanish at every order, or the first nonzero relation. If the free graded model survives, the filtered action of C still has a non-inner cubic term. A direct product with a central lift would discard that information.
