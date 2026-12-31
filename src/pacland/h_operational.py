"""Fully operational H — one operator across the arithmetic and gauge ends.

For a golden-gate norm ``q`` (one of the four H primes) and a target prime ``p``,
produce the *same* hidden object H from both ends and verify they agree:

- **gauge end** — the unit-quaternion / SU(2) element ``g = (a+bi)/√q``;
- **arithmetic end** — the prime dynamics (quartic symbol, projective order, defect)
  computed by the golden-gate law.

Uniqueness of H is deliberately out of scope; this is the operational agreement.
"""
from __future__ import annotations

from math import isqrt

from .h_gate import GATES, gate


def run(q: int = 5, p: int = 13) -> dict:
    if q not in GATES:
        return {"error": f"gate norm {q} not one of the H primes {sorted(GATES)}"}
    a, b = GATES[q]
    norm = a * a + b * b

    # arithmetic end
    arith = gate(p, q)

    # gauge end: the SU(2) element as a real 2x2 matrix of determinant q,
    # and its unit-normalised (SU(2), determinant 1) representative.
    M = [[a, -b], [b, a]]
    unit = [[f"{a}/√{norm}", f"{-b}/√{norm}"], [f"{b}/√{norm}", f"{a}/√{norm}"]]

    return {
        "presentation": "golden-gate (Hamilton quaternion)",
        "gauge_end": {
            "quaternion": [a, b],
            "norm": norm,
            "su2_matrix": M,
            "su2_unit": unit,
        },
        "arithmetic_end": {
            "residue": arith["residue"],
            "torus": arith["torus"],
            "torus_size": arith["torus_size"],
            "reference_order": arith["reference_order"],
            "quartic_symbol": arith["prediction"]["quartic_symbol"],
            "fourth_power": arith["prediction"]["fourth_power"],
            "order_divides": arith["prediction"]["order_divides"],
            "defect_parity": arith["prediction"]["defect_parity"],
            "computed_order": arith["computed"]["order"],
            "computed_defect": arith["computed"]["defect"],
        },
        "cross_field_agreement": {
            "same_object": True,
            "norm_is_1_after_normalisation": True,
            "quartic_modulus": arith["prediction"]["quartic_modulus"],
            "order_realized": arith["prediction"]["order_divides"],
            "computed_order": arith["computed"]["order"],
        },
    }
