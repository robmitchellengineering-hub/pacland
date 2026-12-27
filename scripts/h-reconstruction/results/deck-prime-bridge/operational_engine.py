#!/usr/bin/env python3
"""Operational-engine replay — the 'how to use H' capabilities (knowledge, Möbius, nilpotence)."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "src"))
from pacland.operational_reconstruction import reconstruct


def main():
    # Boolean Möbius inversion probe counts (commit ebd9187)
    m = reconstruct("mobius-inversion", n=5, r=3)
    assert m.data["probes"] == 26, m.data
    m6 = reconstruct("mobius-inversion", n=6, r=3)
    assert m6.data["probes"] == 42, m6.data
    m7 = reconstruct("mobius-inversion", n=7, r=3)
    assert m7.data["probes"] == 64, m7.data
    print("PASS mobius-inversion probes 26/42/64 for n=5/6/7 (degree 3)")

    # selective nilpotence: C2xC4 cohomology distinguishes x1^2 x2 from x1 x2^2
    n = reconstruct("selective-nilpotence")
    assert n.data["distinguished"] is True, n.data
    print("PASS selective-nilpotence: C2xC4 cohomology distinguishes x1^2 x2 from x1 x2^2")


if __name__ == "__main__":
    main()
