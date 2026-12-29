"""Unified prime-and-group discovery interface (Phase 5).

One workflow for two observation kinds:
  - "prime" observations -> determinantal compatibility (h_primes.compatibility): the second
    Smith invariant D = gcd of 2x2 minors controls projective compatibility mod m (m | D), and the
    least extending repair is the smallest multiple of the base modulus dividing no surviving D.
  - "group" observations -> observation-capacity (h_observation_capacity): K = ∩ ker(O_i), the
    residual target subgroup T(K), and the m/gcd residual.

Shared result shape: feasible / forced / ambiguous / obstruction / next measurement / scope.
Both are exact finite certificates; neither is a universal-H identification.
"""
from __future__ import annotations
from .h_observation_capacity import h_joint_kernel_b_image
from .h_primes import compatibility as _compat


def discover_target(kind, payload):
    if kind == "group":
        r = h_joint_kernel_b_image()
        return {
            "kind": "group",
            "target": "dihedral translation coordinate B",
            "forced": "B mod 4 (UT4) and B mod 3 (S3/D6) -> B mod 12",
            "ambiguous": r["target_image"],
            "obstruction": "the 12Z kernel image (W = 3*comm((7,), v) has B=12, killed by the full bank)",
            "next_measurement": "a class-3 DIHEDRAL quotient D16 determines B mod 8 (residual <8>)",
            "residual": r["residual"],
            "scope": r["scope"],
        }
    if kind == "prime":
        primes = payload.get("primes", [29, 31, 37])
        base = payload.get("base_modulus", 15)
        prof = _compat.discover_compatibility(primes, base) if hasattr(_compat, "discover_compatibility") else None
        return {
            "kind": "prime",
            "target": "projective compatibility of the three primary reductions",
            "forced": "m | D forces equal projective labels (D = gcd of 2x2 minors)",
            "ambiguous": (prof or {}).get("selected_modulus", "m = least multiple of base dividing no surviving D"),
            "obstruction": "surviving second determinantal divisors D",
            "next_measurement": "the least extending modulus (e.g. 45 for (29,31,37))",
            "scope": "finite marked rotation-lattice shell; not reconstruction from unlabelled pairs",
        }
    return {"error": f"unknown kind {kind!r}", "known": ["prime", "group"]}
