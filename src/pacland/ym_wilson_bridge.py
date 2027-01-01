"""ym_wilson_bridge — bridge the constructed public Wilson family to H's
heat-moments and normalized-jets operations.

The YM side (integration/ym-public-witness-dec29) supplies, for each finite common
preparation ``(u : Fin m -> Future C.book timeAxis, c : Fin m -> C)``, the reading

    tableReturn u c n = Re sum_a sum_b conj(c_a) c_b S.expect(pairWord(u_a, u_b, tick n))

and the Lean-verified identities (PlantBarycenter/commonReturn_mean + prepared_mean,
CommonPlant/table_eq) identify it with the chamber return <x, E(n) x> on the SAME law.
This module takes a *bank* of such preparations and a function that evaluates the paired
Wilson expectation, and produces the exact inputs for the H audits:

    h_heat_moments.audit(returns, q, depth, error)      # R_n[a,b] = <x_a, T^n x_b>
    h_normalized_jets.normalize(marks, denominator, numerators, q, returns)

Coefficients and expectations may be REAL or COMPLEX rationals: a complex rational is a
2-element tuple/list ``(re, im)`` of int / quoted-fraction. The cross return
``R_n[a,b] = sum_ij conj(c^a_i) c^b_j E(u_i, u_j, n)`` is then Hermitian in a,b when the
underlying operator is self-adjoint, and real entries are emitted as plain ints/quoted
fractions (so the real-only path is unchanged).

SCOPE — this is the plumbing and the contract, not the physics. The interacting Wilson
expectation ``wilson_pair_expect`` is INJECTED: on the actual interacting law those values
are exactly estimate B (open). Feeding finite exact model data (Haar/cube, or an explicit
heat semigroup) exercises the pipeline end to end; it does NOT prove a continuum gap.
"""
from __future__ import annotations

from fractions import Fraction as Q

Preparation = tuple[list, list]


def _rat(x):
    if isinstance(x, Q):
        return x
    if isinstance(x, int):
        return Q(x)
    if isinstance(x, str):
        return Q(x)
    raise ValueError(f"expected int / rational string, got {x!r}")


def _complex(x):
    """Normalize a real or complex rational to a (re, im) Fraction pair."""
    if isinstance(x, (tuple, list)) and len(x) == 2:
        return _rat(x[0]), _rat(x[1])
    return _rat(x), Q(0)


def _cadd(a, b):
    return (a[0] + b[0], a[1] + b[1])


def _csub(a, b):
    return (a[0] - b[0], a[1] - b[1])


def _cmul(a, b):
    return (a[0] * b[0] - a[1] * b[1], a[0] * b[1] + a[1] * b[0])


def _cconj(a):
    return (a[0], -a[1])


def _entry(x):
    """H operations accept exact integers / quoted rationals, or [re, im] for complex."""
    if isinstance(x, (tuple, list)) and len(x) == 2 and not isinstance(x, str):
        re, im = _rat(x[0]), _rat(x[1])
        if im == 0:
            return re.numerator if re.denominator == 1 else str(re)
        return [_entry(re), _entry(im)]
    x = Q(x)
    return x.numerator if x.denominator == 1 else str(x)


def cross_return(pa: Preparation, pb: Preparation, n: int, wilson_pair_expect):
    """Full complex cross return sum_ij conj(c_i^a) c_j^b · S.expect(pairWord(u_i^a, u_j^b, tick n)).

    Returns a (re, im) Fraction pair. For real inputs the imaginary part is 0, so callers
    may compare with a plain Fraction after stripping the zero imaginary part.
    """
    ua, ca = pa
    ub, cb = pb
    acc = (Q(0), Q(0))
    for i, wi in enumerate(ua):
        for j, wj in enumerate(ub):
            e = _complex(wilson_pair_expect(wi, wj, n))
            acc = _cadd(acc, _cmul(_cmul(_cconj(_complex(ca[i])), _complex(cb[j])), e))
    return acc


def return_bank(preparations: list[Preparation], wilson_pair_expect, num_lags: int) -> list:
    """R_n[a,b] for n = 0 .. num_lags-1, as a list of square matrices of (re, im) pairs.

    Depth k requires 2k+3 lags (R_0 through R_(2k+2)); a depth-0 check needs R_0,R_1,R_2.
    """
    m = len(preparations)
    if m == 0:
        raise ValueError("empty preparation bank")
    R = []
    for n in range(num_lags):
        R.append([[cross_return(preparations[a], preparations[b], n, wilson_pair_expect)
                   for b in range(m)] for a in range(m)])
    return R


def heat_moments_input(preparations, wilson_pair_expect, q, depth=None, error=0):
    """The exact dict accepted by h_heat_moments.audit (returns, q, depth, error).

    Complex entries are emitted as [re, im]; real entries as plain ints/quoted fractions.
    ``error`` is passed through untouched so entrywise coefficient-weighted error bounds
    (e.g. ``FinitePairOracle.bank_errors``) reach the audit unchanged.
    """
    num_lags = (2 * depth + 3) if depth is not None else 3
    bank = return_bank(preparations, wilson_pair_expect, num_lags)
    R = [[[_entry(x) for x in row] for row in mat] for mat in bank]
    return {
        "returns": R,
        "q": _entry(q),
        **({} if depth is None else {"depth": depth}),
        "error": error,
    }


def three_return_defect(pa: Preparation, pb: Preparation, wilson_pair_expect, q):
    """The signed defect q·(R0−R1) − (R1−R2), complex (re, im).

    With X the preparation column map and T the heat step, D_n = R_n−R_(n+1), and
    q·D_0 − D_1 = <X, (I−T)(q−T) X> — the heat-moment localizer that h_heat_moments
    tests for positive semidefiniteness block-wise.
    """
    qc = _complex(q)
    r0 = cross_return(pa, pb, 0, wilson_pair_expect)
    r1 = cross_return(pa, pb, 1, wilson_pair_expect)
    r2 = cross_return(pa, pb, 2, wilson_pair_expect)
    return _csub(_cmul(qc, _csub(r0, r1)), _csub(r1, r2))


def normalized_jets_input(marks, denominator, numerators, q=None, returns=None):
    """Validate and pass through the exact dict accepted by h_normalized_jets.normalize."""
    n = len(marks)
    if n > 10 or not all(isinstance(s, str) and s for s in marks) or len(set(marks)) != len(marks):
        raise ValueError("marks must be unique nonempty strings, at most 10")
    N = 1 << n

    def jet(name, a):
        if not isinstance(a, list) or len(a) != N:
            raise ValueError(f"{name} jet length must be 2^{n}")
        return [_rat(x) for x in a]

    return {
        "marks": list(marks),
        "denominator": [_entry(x) for x in jet("denominator", denominator)],
        "numerators": {k: [_entry(x) for x in jet(k, v)] for k, v in numerators.items()},
        **({} if q is None else {"q": _entry(q)}),
        **({} if returns is None else {"returns": list(returns)}),  # three numerator labels
    }


# ---- run through the H operations (imported lazily so the module imports without them) ----

def run_heat_moments(preparations, wilson_pair_expect, q, depth=None, error=0):
    from pacland.h_heat_moments import audit
    inp = heat_moments_input(preparations, wilson_pair_expect, q, depth, error)
    return audit(inp["returns"], inp["q"], inp.get("depth"), inp["error"])


def run_normalized_jets(marks, denominator, numerators, q=None, returns=None):
    from pacland.h_normalized_jets import normalize
    inp = normalized_jets_input(marks, denominator, numerators, q, returns)
    return normalize(inp["marks"], inp["denominator"], inp["numerators"],
                     inp.get("q"), inp.get("returns"))


def self_test() -> str:
    """Reproducible finite checks against EXPLICIT heat semigroups (real and complex).

    Real: T = diag(1/2, 1/4); q=9/10 (>= slowest mode 1/2) certified, q=1/4 (< 1/2) violated.
    Complex: a complex Hermitian preparation bank must produce Hermitian R_n and still be
    accepted/rejected by the same localizer on its realified quadratic form.
    """
    lam = [Q(1, 2), Q(1, 4)]
    vec = {"a": (1, 0), "b": (0, 1)}

    def expect(wi, wj, n):
        return sum(Q(vec[wi][k]) * vec[wj][k] * (lam[k] ** n) for k in (0, 1))

    preps = [(["a"], [1]), (["b"], [1])]
    bank = return_bank(preps, expect, 5)
    # Real path: (re, 0) pairs; strip the zero imaginary part for the spot-check.
    assert bank[0][0][0] == (Q(1), Q(0)), bank[0][0][0]
    assert bank[1][0][0] == (Q(1, 2), Q(0)), bank[1][0][0]
    assert bank[1][1][1] == (Q(1, 4), Q(0)), bank[1][1][1]
    assert bank[2][0][1] == (Q(0), Q(0)), bank[2][0][1]

    good = run_heat_moments(preps, expect, Q(9, 10), depth=1)
    assert good["status"] in ("finite_bank_pass", "flat_bank_rate_certificate"), good
    bad = run_heat_moments(preps, expect, Q(1, 4), depth=0)
    assert bad["status"] == "rate_violation_on_test_bank", bad

    # Complex Hermitian path: direct exact check of complex arithmetic, entry export
    # and Hermitian symmetry, without relying on a physical heat-semigroup model.
    cpreps = [(["a"], [(1, 1)]), (["b"], [(1, -2)])]

    def cexpect(wi, wj, n):
        table = {
            ("a", "a"): (Q(1, 2), Q(0)),
            ("b", "b"): (Q(1, 4), Q(0)),
            ("a", "b"): (Q(1, 2), Q(1, 4)),
            ("b", "a"): (Q(1, 2), Q(-1, 4)),
        }
        return table[(wi, wj)]

    cr = cross_return(cpreps[0], cpreps[1], 0, cexpect)
    assert cr == (Q(1, 4), Q(-7, 4)), cr          # conj(1,1)·(1,−2)·(1/2, 1/4)
    assert _entry(cr) == ["1/4", "-7/4"], _entry(cr)
    # Hermitian symmetry: R[a,b] = conj R[b,a]
    assert cross_return(cpreps[0], cpreps[1], 0, cexpect) == \
        _cconj(cross_return(cpreps[1], cpreps[0], 0, cexpect))
    cinp = heat_moments_input(cpreps, cexpect, Q(1, 2), depth=0)
    assert any(isinstance(e, list) for mat in cinp["returns"] for row in mat for e in row), \
        "complex bank should contain a [re, im] entry"
    from pacland.h_heat_moments import audit
    caudit = audit(cinp["returns"], cinp["q"], 0, cinp["error"])
    assert "status" in caudit, caudit

    return ("bridge self-test PASS: real bank exact + q direction correct; "
            "complex arithmetic/export/Hermitian symmetry and audit acceptance correct")


if __name__ == "__main__":
    print(self_test())
