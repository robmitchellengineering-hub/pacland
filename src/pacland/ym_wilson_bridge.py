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

SCOPE — this is the plumbing and the contract, not the physics. The interacting Wilson
expectation ``wilson_pair_expect`` is INJECTED: on the actual interacting law those values
are exactly estimate B (open). Feeding finite exact model data (Haar/cube, or an explicit
heat semigroup) exercises the pipeline end to end; it does NOT prove a continuum gap.
"""
from __future__ import annotations

from fractions import Fraction as Q

# A preparation is a finite set of (word, coefficient). "word" is opaque to the bridge:
# it is whatever the YM side's ``Future C.book timeAxis`` words are; only the injected
# ``wilson_pair_expect(a_word, b_word, lag)`` interprets them.
Preparation = tuple[list, list]


def _rat(x):
    if isinstance(x, Q):
        return x
    if isinstance(x, int):
        return Q(x)
    if isinstance(x, str):
        return Q(x)
    raise ValueError(f"expected int / rational string, got {x!r}")


def _entry(x):
    """H operations accept exact integers or quoted rational strings, not Fraction objects."""
    x = Q(x)
    return x.numerator if x.denominator == 1 else str(x)


def cross_return(pa: Preparation, pb: Preparation, n: int, wilson_pair_expect) -> Q:
    """Re sum_i sum_j conj(c_i^a) c_j^b · S.expect(pairWord(u_i^a, u_j^b, tick n))."""
    ua, ca = pa
    ub, cb = pb
    out = Q(0)
    for i, wi in enumerate(ua):
        for j, wj in enumerate(ub):
            out += _rat(ca[i]) * _rat(cb[j]) * _rat(wilson_pair_expect(wi, wj, n))
    return out


def return_bank(preparations: list[Preparation], wilson_pair_expect, num_lags: int) -> list:
    """R_n[a,b] for n = 0 .. num_lags-1, as a list of square rational matrices.

    The number of lags required by heat-moments at depth k is 2k+3, so a caller that
    wants depth k passes ``num_lags = 2*k+3``. A depth-0 check needs R_0,R_1,R_2.
    """
    m = len(preparations)
    if m == 0:
        raise ValueError("empty preparation bank")
    R = []
    for n in range(num_lags):
        row = []
        for a in range(m):
            row.append([cross_return(preparations[a], preparations[b], n, wilson_pair_expect)
                        for b in range(m)])
        R.append(row)
    return R


def heat_moments_input(preparations, wilson_pair_expect, q, depth=None, error=0):
    """The exact dict accepted by h_heat_moments.audit (returns, q, depth, error)."""
    num_lags = (2 * depth + 3) if depth is not None else 3
    bank = return_bank(preparations, wilson_pair_expect, num_lags)
    entries = [[_entry(x) for x in row] for mat in bank for row in mat]
    # reassemble into matrices (num_lags x m x m)
    m = len(preparations)
    R = [entries[n * m:(n + 1) * m] for n in range(num_lags)]
    return {
        "returns": R,
        "q": _entry(q),
        **({} if depth is None else {"depth": depth}),
        "error": error,
    }


def three_return_defect(pa: Preparation, pb: Preparation, wilson_pair_expect, q) -> Q:
    """The signed defect q·(R0−R1) − (R1−R2) between two preparations.

    With X = preparation column map and T the heat step, D_n = R_n−R_(n+1), and
    q·D_0 − D_1 = <X, (q(I−T)−(T−T²)) X> = <X, (I−T)(q−T) X> — the heat-moment
    localizer that h_heat_moments tests for positive semidefiniteness block-wise.
    """
    r0 = cross_return(pa, pb, 0, wilson_pair_expect)
    r1 = cross_return(pa, pb, 1, wilson_pair_expect)
    r2 = cross_return(pa, pb, 2, wilson_pair_expect)
    return q * (r0 - r1) - (r1 - r2)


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
    """Reproducible finite check against an EXPLICIT heat semigroup.

    Take T = diag(1/2, 1/4) (a positive contraction; slowest mode 1/2). Two preparations
    x_a=(1,0) (word "a") and x_b=(0,1) (word "b"). Then R_n[p,q] = <x_p, T^n x_q> is exactly
    known: R_n[a,a]=(1/2)^n, R_n[b,b]=(1/4)^n, off-diagonal 0. The heat-moment localizer
    qH-S >= 0 certifies q >= lambda_max, so q=9/10 (>=1/2) passes and q=1/4 (<1/2) is a
    rate violation. This checks the bridge plumbing, not the interacting Wilson law.
    """
    lam = [Q(1, 2), Q(1, 4)]
    vec = {"a": (1, 0), "b": (0, 1)}

    def expect(wi, wj, n):
        # <x_{wi}, T^n x_{wj}> = sum_k vec[wi][k] * lam[k]^n * vec[wj][k]
        return sum(Q(vec[wi][k]) * vec[wj][k] * (lam[k] ** n) for k in (0, 1))

    preps = [(["a"], [1]), (["b"], [1])]
    bank = return_bank(preps, expect, 5)
    assert bank[0][0][0] == Q(1), f"R_0[a,a]={bank[0][0][0]}"
    assert bank[1][0][0] == Q(1, 2), f"R_1[a,a]={bank[1][0][0]}"
    assert bank[1][1][1] == Q(1, 4), f"R_1[b,b]={bank[1][1][1]}"
    assert bank[2][0][1] == Q(0), f"R_2[a,b]={bank[2][0][1]}"

    good = run_heat_moments(preps, expect, Q(9, 10), depth=1)
    assert good["status"] in ("finite_bank_pass", "flat_bank_rate_certificate"), good

    bad = run_heat_moments(preps, expect, Q(1, 4), depth=0)
    assert bad["status"] == "rate_violation_on_test_bank", bad

    return ("bridge self-test PASS: bank spot-checks exact; q=9/10 certified (>= slowest mode 1/2); "
            "q=1/4 correctly violated (< 1/2)")


if __name__ == "__main__":
    print(self_test())
