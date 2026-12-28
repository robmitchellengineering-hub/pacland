# Which relations transfer, and what does the seventh reading tell us?

28 December 2026 · [CLI and JSON guide](../../../../docs/H-OPERATIONS.md) ·
[Seven-reading theorem](SEVEN-READING-RECOVERY.md)

**Result.** For each of the five archived markings, the slope-2 table and
the low deck character suffice to rediscover a presentation on the original
labels. Using slope 2 alone imposes one extra equation per marking. The
resulting six-label schedule determines only 22 of 25 signed values by
elimination in the original presentation. In each archived case the
remaining three values have exactly two joint solutions. One independently
measured trace sign selects between them. Other inputs can require more
information.

## Recover the relations before consulting the faces

[Discovery](../../../../src/pacland/h_discovery.py) enumerates identity words
of length 2 to 4 on distinct absolute labels, modulo cyclic rotation and
inversion. It matches equal one- and two-letter products across the complete
training tables. Every word in scope can be split into such products by
inverting its suffix. A separate exhaustive checker fixes the least label
first with positive orientation and enumerates the remaining orders and signs.

For each marking first use only the 25 signed slope-2 values. Then filter by
the low bit of each label's deck mask. This is **one complete binary
character** with a bit for each label. A relation must have even character
sum. The original faces verify that this assignment really is a character.
The search receives no faces or prescribed measurement order.

| Marking | Slope 2 | Kept | Removed | Extra equation after aliases | Six labels in order | Unresolved |
| ---: | ---: | ---: | ---: | --- | --- | --- |
| −1 | 117 | 113 | 4 | −20,−1,7,5 | 1,11,5,4,6,25 | 16,20,22 |
| 0 | 117 | 113 | 4 | −20,14,7,−1 | 1,15,4,10,2,6 | 5,7,25 |
| 2 | 117 | 113 | 4 | −20,14,7,−1 | 1,11,4,10,2,6 | 5,7,25 |
| 8 | 55 | 54 | 1 | −20,1,7,−14 | 1,2,12,10,6,25 | 16,20,22 |
| 10 | 55 | 54 | 1 | −20,1,7,−14 | 1,2,19,10,6,25 | 16,20,22 |

The extra equation sets the displayed ordered word to 1. Negative labels
mean inverses. Counts sum over markings and need not count distinct
abstract relations across markings.

### Certificate of equality on the same generators

1. Each of the 36 original faces occurs among the retained words.
2. Starting with the faces, rotate or invert known relations and freely reduce.
   From AB = AD = 1 infer B = D and hence BD⁻¹ = 1. The exported proof
   records A, B, D and the resulting word for each step, including auxiliary
   steps. [The replay](verify_discovery.py) checks both premises and each
   conclusion. Every retained word is reached.
3. The two inclusions prove equality of normal closures. All excluded
   words are odd under the character, so none is a consequence. Substitution
   using the original length-two faces reduces all of them in each marking
   to the single displayed word up to rotation and inversion. Thus the
   unfiltered presentation is a proper quotient by one extra normal relation.

For an independent check of the filter within the model, intersect the
slope-2 and slope-3 searches without supplying a character. This returns
exactly the same words. This coincidence alone would not prove equality of
normal closures.

### How much to measure

Treat every relation as a parity row over the binary field. The nullity is
seven after filtering and six before. Each word evaluation gives at most one
binary constraint on the family of central sign twists of any fixed signed
representation. Thus six word readings cannot distinguish all such twists
in the original presentation, even adaptively. The filtered planner finds
seven labels that suffice by successive elimination, so the bound is tight.
The unfiltered planner finds the six labels above. Fix those six in the
filtered system. The binary kernel now has dimension one with support exactly
the three unresolved labels. Negating them together preserves every original
face, leaves the six readings unchanged, and makes **every** excluded word
evaluate to −1 on the archived table.

For arbitrary new groups the binary bound applies to one-unknown elimination.
A parity vector need not define a sign twist in every target group. Given a
plan, check that every remaining label follows by iterating the one-unknown
rule. The planner compares a greedy plan with the parity bound, then searches
sets closed under the rule in breadth-first order when necessary. An
unresolved budget limit leaves the minimum flag false.

## Solve the remaining quaternion equations

[The solver](six_readings.py) uses only the six supplied signed directions,
the original 36 faces and, after completion, the stored transport maps. A
nonzero integer quaternion denotes its normalization by positive Euclidean
length. Opposite signs denote different group elements.

After elimination 30 faces are fully known. The other six each involve
two unknowns, forming a connected graph on three vertices. Rotate a face to
X A Y B = 1 for signed unknown letters X,Y and known products A,B. Then
X = B⁻¹ Y⁻¹ A⁻¹. Conjugation handles inverses of unit quaternions. The
corresponding real-linear equation on unit values is

~~~math
z_x = T z_y / \sqrt{m}, \qquad T^\mathsf{T} T = m I_4.
~~~

The integer matrix T acts by conjugations and left and right products by
known numerators. The code checks its scaled orthogonality. Choose a tree
root u. Tree substitution expresses every unknown as
$z_i=P_i u/\sqrt{d_i}$ and eliminates eight coordinates. Each edge imposes

~~~math
\sqrt{d_x m d_y}\,P_xu = d_x T P_yu.
~~~

A nonsquare radicand precludes a nonzero rational root direction since
$P_x$ is invertible and all matrices on the right are rational. This
rejection is restricted to the integer-numerator input model. Otherwise
the stacked system has rational coefficients. If its kernel dimension
is k, the original 12-coordinate system has rank 12−k. Conversely any
nonzero rational vector in the kernel, normalized, gives a completion
because every tree map preserves unit length after scaling.

* For k = 0 the readings are inconsistent.
* For k = 1 the normalized root has two possible values ±u. All three
  unresolved values change sign together. The code checks both choices
  against every face. The five archived systems all have k = 1. A single
  trace sign at label 5 (markings 0 and 2) or 16 (the others) suffices.
* For k > 1 there are infinitely many rational directions. The solver
  requests the full value at the root, propagates it along the tree, and
  checks every face. This fallback works for k = 1 too.

### Why a short trace probe exists when k = 1

If all three individual traces vanish, take the real quaternion subalgebra
K generated by the six known readings. It is real, complex along one axis,
or all quaternions. In the last case two readings with nonparallel vector
parts, their product and 1 span K. In the other cases products of length
at most one suffice. All 22 known values belong to K.

Conjugation by unit quaternions commuting with K preserves the residual
equations. When K is real or complex this commuting group is connected
and acts trivially on a one-dimensional real solution line. Its fixed
quaternions are precisely K. Thus in every case the nonzero root lies in
K. The pairing $(u,v)\mapsto\operatorname{Re}(uv)$ on K is nondegenerate
(take $v=\bar u$). Some product v of at most two measured values therefore
gives nonzero trace for uv. The solver asks for the sign of this ordered
word, which flips between solutions. A trace sign obtained by choosing
one of the predictions is circular.

Two regression cases in marking 0 use the six labels in table order, with
i the first quaternion unit.

| Inputs | Kernel dimension | Required response |
| --- | ---: | --- |
| −1,−1,i,−1,−1,−1 | 1 | All three single traces vanish. Use the word [5,4]. |
| −1,i,−1,1,1,−1 | 3 | Request a full value for label 5. The value 1 works. |

## Replay and limits

From the checkout root with the project dependencies installed, run

~~~sh
export PYTHONPATH=src
python3 -m pacland.sextant h demo discover
python3 -m pacland.sextant h discover docs/examples/h-transfer.json
python3 -m pacland.sextant h demo six
python3 -m pacland.sextant verify h-discovery
python3 -m pacland.sextant verify h-six-sign
python3 scripts/h-reconstruction/results/deck-prime-bridge/verify_discovery.py --export > proofs.json
~~~

For each marking, seven target observations predict the other 18 values
in a slope-3 quaternion table and in a permutation representation built
from four involutions acting by adjacent swaps on five points. All 90
quaternion and 90 permutation comparisons match. Target validation values
are reserved for scoring. The [example](../../../../docs/examples/h-transfer.json)
also works as a negative control. Removing the character makes the
unfiltered equations inconsistent on that target.

The six-reading replay tries both signs and compares all 125 transported
values from each of five starting markings (625 comparisons of reused
archive data). These are executable exact calculations and a mathematical
argument. They provide no independent physical measurements, Lean kernel
check, or uniqueness claim for a universal object behind the representations.
