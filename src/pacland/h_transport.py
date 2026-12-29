"""Coherent-S4 transport tooling (Phase 7 / item 2).

Given integral transport matrices P_sigma (one per group element sigma), compute the composition
defect D(sigma,tau) = P_sigma P_tau P_(sigma*tau)^-1 and check coherence. A coherent action has all
defects equal to the identity; individual unimodular transports need NOT compose (the PR #822
negative control). General: accepts any transport family + group multiplication, not canned H data.
"""
from __future__ import annotations
import sympy as sp


def composition_defect(P, sigma, tau, sigma_tau):
    """D(sigma,tau) = P_sigma P_tau P_(sigma*tau)^-1 (exact). P: dict sigma -> sympy Matrix."""
    return sp.simplify(P[sigma] * P[tau] * P[sigma_tau].inv())


def coherence_defects(P, multiply, elements):
    """All composition defects for a transport family P over `elements` (a set of group elements)."""
    defects = {}
    for s in elements:
        for t in elements:
            st = multiply(s, t)
            d = composition_defect(P, s, t, st)
            defects[(s, t)] = d
    return defects


def is_coherent(defects, identity):
    """A transport family coheres iff every composition defect is the identity."""
    bad = {k: v for k, v in defects.items() if sp.simplify(v - identity) != sp.zeros(*identity.shape)}
    return {"coherent": len(bad) == 0, "defect_count": len(bad), "defects": bad,
            "scope": "transport coherence is distinct from individual transport existence and from tensor preservation"}
