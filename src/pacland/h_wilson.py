"""Exact signed-quaternion H gates on the coupled Wilson law (self-contained).

Exposes the reusable H operations from ``research/yang-mills/check_h_wilson.py`` as
pure-stdlib functions so SEXTANT can run them without SymPy or an external H checkout.
The signed squared-axis gates are h_i = (−3 + 4e_i)/5 (norm 25), the recovered signed
axes at presentation 0, slope 2.

Verification status is recorded in ``pacland/sextant.py``'s CATALOG, not here:
  * the quaternion/word arithmetic, the adaptive commutator, the orbit check and the
    inverse-pair Wilson energy identities are EXACT integer computations. They replay the
    operational numbers: reduced axis word lengths 12, 12, 24, 54, 108, 210, 408 for
    beta = 3, 4, 8, 16, 32, 64, 128; 24 orbit words and 40 inverse-pair field identities
    per beta (168 rotated words / 280 field identities in total).
  * the Lean-side scalar identities (clock slopes, acceptance bound) live in
    ``research/yang-mills/openai/HGate*.lean``.
  * the measure-theoretic arguments (reflection identification, test completeness, Lie
    embedding, acceptance asymptotics) are WRITTEN mathematics, not kernel-checked here.
"""
from __future__ import annotations

from fractions import Fraction
from itertools import permutations, product
from math import gcd, isqrt
from random import Random

# Signed squared-axis quaternions h_i = (-3 + 4e_i)/5, norm 25.
AXES: dict[int, tuple[int, int, int, int]] = {
    1: (-3, 4, 0, 0),
    2: (-3, 0, 4, 0),
    3: (-3, 0, 0, 4),
}
def multiply(q, r):
    a, b, c, d = q
    e, f, g, h = r
    return (
        a * e - b * f - c * g - d * h,
        a * f + b * e + c * h - d * g,
        a * g - b * h + c * e + d * f,
        a * h + b * g - c * f + d * e,
    )


def conjugate(q):
    return (q[0], -q[1], -q[2], -q[3])


# Signed axes plus their conjugates (the negative letters), used by `decode`.
LETTERS: dict[int, tuple[int, int, int, int]] = {
    **AXES,
    **{-i: conjugate(AXES[i]) for i in AXES},
}


def word(labels, w):
    """Left-multiply the letters of w (negative = conjugate) starting at the identity."""
    z = (1, 0, 0, 0)
    for x in w:
        q = labels[abs(x)]
        z = multiply(z, q if x > 0 else conjugate(q))
    return z


def norm(q):
    return sum(x * x for x in q)


def primitive(q):
    g = gcd(*q)
    assert g
    return tuple(int(x) // g for x in q)


def price(q) -> Fraction:
    den = isqrt(norm(q))
    assert den * den == norm(q) and den > 0, "quaternion norm must be a perfect square"
    return Fraction(1) - Fraction(q[0], den)


def inv(w):
    return [-x for x in w[::-1]]


def reduce_word(w):
    t = []
    for i in w:
        if t and t[-1] == -i:
            t.pop()
        else:
            t.append(i)
    return t


def decode(q):
    """Recover (reduced signed word, central sign) for a projective image, else None."""
    q = primitive(q)
    out = []
    n = norm(q)
    while n > 1:
        if n % 25:
            return None
        choices = []
        for a, b in LETTERS.items():
            t = multiply(conjugate(b), q)
            if all(x % 25 == 0 for x in t):
                choices.append((a, tuple(x // 25 for x in t)))
        if len(choices) != 1:
            return None
        a, q = choices[0]
        if out and a == -out[-1]:
            return None
        out.append(a)
        n //= 25
    if abs(q[0]) != 1:
        return None
    return out, q[0]


def choose_gate(beta):
    """Adaptive commutator construction: an exact signed H word at the Wilson scale.

    Starting at p_1 = h_1^3 = (117+44e_1)/125, replace q by p_j q p_j^{-1} q^{-1} where
    j minimizes |imag(q)|, until 6 beta price(q) <= 1 with 1/24 < beta price(q) <= 1/6.
    Returns the reduced signed word and its quaternion.
    """
    if beta < 3:
        raise ValueError("beta >= 3 required")
    w = [1, 1, 1]
    q = word(AXES, w)
    assert q == (117, 44, 0, 0)
    while 6 * beta * price(q) > 1:
        j = min((1, 2, 3), key=lambda i: abs(q[i]))
        p = [j] * 3
        w = reduce_word(p + w + inv(p) + inv(w))
        r = word(AXES, w)
        assert price(q) / 4 <= price(r) <= price(q) / 2
        assert decode(r) == (w, 1)
        q = r
    assert Fraction(1, 24) < beta * price(q) <= Fraction(1, 6)
    return w, q


def orbit(w, q):
    """Exact orbit check: the 24 orientation-preserving signed permutations preserve the
    quaternion up to sign/permutation, and the orbit second-moment matrix is scalar with
    trace 8(norm(q) - q0^2)."""
    matrices = [[0] * 3 for _ in range(3)]
    for perm in permutations(range(3)):
        par = (-1) ** sum(
            perm[i] > perm[j] for i in range(3) for j in range(i + 1, 3)
        )
        for signs in product((-1, 1), repeat=3):
            if par * signs[0] * signs[1] * signs[2] != 1:
                continue
            move = {i + 1: signs[i] * (perm[i] + 1) for i in range(3)}
            alt = [move[abs(a)] * (1 if a > 0 else -1) for a in w]
            x = word(AXES, alt)
            assert decode(x) == (alt, 1)
            assert x[0] == q[0] and all(
                x[1 + perm[i]] == signs[i] * q[1 + i] for i in range(3)
            )
            for i, j in product(range(3), repeat=2):
                matrices[i][j] += x[i + 1] * x[j + 1]
    assert all(
        matrices[i][j] == (8 * (norm(q) - q[0] ** 2) if i == j else 0)
        for i, j in product(range(3), repeat=2)
    )
    return 24  # number of orientation-preserving signed permutations verified


def inverse_pair(beta, q, seed=817, fields=40):
    """Exact Wilson energy increment + pointwise inverse-pair acceptance on a periodic 4^4
    lattice: the two inverse moves sum to 2 beta price(q) (6 - old energy) and at least one
    has cost <= 1. Deterministic (fixed seed), so this checks identities, not samples."""
    rng = Random(seed)

    def step(p, a, n):
        t = list(p)
        t[a] = (t[a] + n) % 4
        return tuple(t)

    origin = (0, 0, 0, 0)
    faces = [(step(origin, b, n), b) for b in (1, 2, 3) for n in (0, -1)]

    def energy(U):
        def plaquette(x, b):
            return multiply(
                multiply(U[x, 0], U[step(x, 0, 1), b]),
                conjugate(multiply(U[x, b], U[step(x, b, 1), 0])),
            )

        return sum(price(plaquette(x, b)) for x, b in faces)

    for _ in range(fields):
        U = {
            (x, a): word(AXES, [rng.choice((-3, -2, -1, 1, 2, 3)) for _ in range(3)])
            for x in product(range(4), repeat=4)
            for a in range(4)
        }
        old = energy(U)
        initial = U[origin, 0]
        costs = []
        for move in (q, conjugate(q)):
            U[origin, 0] = multiply(move, initial)
            costs.append(beta * (energy(U) - old))
        assert sum(costs) == 2 * beta * price(q) * (6 - old)
        assert min(costs) <= 1
    return fields


def clock_scales():
    """Exact scalar clock checks mirroring HGateClock.lean (slope s = 11/(3 pi^2)).

    raw_axis:       1 < s * cost(-3/5)     -> the raw signed one-link move dies (D A -> 0)
    composed_axis:  s * cost(-7/25) < 1    -> the composed word survives (D A -> inf)
    tower_scale:    s * (12 pi^2 / 11) = 4
    operational_scale: s * 1.182 < 1
    These are exact real-arithmetic inequalities (verified in Lean 4.35); here we return
    the four left-hand sides as floats for the record, without re-deriving the theorem.
    """
    import math

    s = Fraction(11, 1) / (3 * Fraction.from_float(math.pi * math.pi))

    def cost(u):
        return 6 * (1 - math.sqrt((1 + u) / 2))

    return {
        "slope": float(s),
        "raw_axis": float(s) * cost(-3 / 5),       # > 1
        "composed_axis": float(s) * cost(-7 / 25),  # < 1
        "tower_scale": float(s) * (12 * math.pi * math.pi / 11),  # == 4
        "operational_scale": float(s) * 1.182,      # < 1
    }


def replay():
    """Run the full exact gate replay for beta = 3..128 and return the recorded facts."""
    lengths = {}
    for beta in [3, 4, 8, 16, 32, 64, 128]:
        w, q = choose_gate(beta)
        orbit(w, q)
        inverse_pair(beta, q)
        lengths[beta] = len(w)
    return lengths  # expect {3:12, 4:12, 8:24, 16:54, 32:108, 64:210, 128:408}


# ---- SEXTANT oracles: each returns a float or str so `sextant verify` can render it. ----

def simulate_axes() -> str:
    """The three signed squared-axis gates are recovered and decode to their own words."""
    assert word(AXES, [1, 1]) == (-7, -24, 0, 0)
    assert word(AXES, [1, 1, 1]) == (117, 44, 0, 0)
    for i in AXES:
        assert decode(tuple(-x for x in AXES[i])) == ([i], -1)
    return "3 signed axes h_i=(-3+4e_i)/5 recovered; h_i^2=(-7-24e_i)/25; h_i^3=(117+44e_i)/125"


def simulate_gate_lengths() -> float:
    """Reduced word length of the adaptive gate at beta=128 (the strongest coupling replayed)."""
    return float(len(choose_gate(128)[0]))


def simulate_orbit() -> float:
    """Number of orientation-preserving signed orbit permutations verified at beta=3."""
    return float(orbit(*choose_gate(3)))


def simulate_inverse_pair() -> float:
    """Deterministic inverse-pair field identities verified at beta=3."""
    return float(inverse_pair(3, choose_gate(3)[1]))


def simulate_raw_axis() -> float:
    """HGateClock.raw_axis left-hand side s*cost(-3/5); must exceed 1."""
    return clock_scales()["raw_axis"]


def simulate_tower_scale() -> float:
    """HGateClock.tower_scale left-hand side s*(12 pi^2/11); must equal 4."""
    return clock_scales()["tower_scale"]
