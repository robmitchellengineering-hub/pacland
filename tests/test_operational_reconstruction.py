"""Computational tests for the H operational reconstruction engine.

Covers the H-reconstruction directive's items 2–5 and 8:
- operational-knowledge criterion (Mc = b, ambiguity N = ker M, candidates c0 + N),
- information-gain I(L) = dim N − dim(N ∩ ker L),
- Boolean Möbius inversion probe counts (matching commit ebd9187's data),
- selective nilpotence tomography (C₂×C₄ cohomology distinguishes x₁²x₂ from x₁x₂²),
- property classification (RECONSTRUCTED / OBSTRUCTED).
"""

import pathlib
import sys
import sympy as sp

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "src"))

from pacland.operational_reconstruction import reconstruct


def test_mobius_inversion_probe_counts_match_commit():
    # commit ebd9187: [{"n":5,"probes":26},{"n":6,"probes":42},{"n":7,"probes":64}] for degree 3
    assert reconstruct("mobius-inversion", n=5, r=3).data["probes"] == 26
    assert reconstruct("mobius-inversion", n=6, r=3).data["probes"] == 42
    assert reconstruct("mobius-inversion", n=7, r=3).data["probes"] == 64


def test_mobius_inversion_observation_rank_and_missing_dimension():
    # degree 3, n=3: rank = C(3,1)+C(3,2)+C(3,3) = 3+3+1 = 7; total monomials C(5,3)=10; missing 3
    d = reconstruct("mobius-inversion", n=3, r=3).data
    assert d["observation_rank"] == 7
    assert d["missing_dimension"] == 3


def test_operational_knowledge_ambiguity():
    # M = [[1,0,0],[0,1,0]]: Mc = b fixes c0,c1; c2 is free (ambiguity dim 1, rowspace dim 2)
    M = sp.Matrix([[1, 0, 0], [0, 1, 0]])
    d = reconstruct("operational-knowledge", M=M.tolist(), b=[1, 2]).data
    assert d["ambiguity_dim"] == 1
    assert d["rowspace_dim"] == 2
    assert d["has_solution"] is True


def test_information_gain_is_rank_of_restriction():
    # M fixes two coords (N = span{e2}); adding L = [0,0,1] (the free coord) has gain 1
    M = sp.Matrix([[1, 0, 0], [0, 1, 0]])
    L = sp.Matrix([[0, 0, 1]])
    d = reconstruct("information-gain", M=M.tolist(), L=L.tolist()).data
    assert d["gain"] == 1
    # adding L = [0,0,0] (already zero on N) has gain 0
    d2 = reconstruct("information-gain", M=M.tolist(), L=[[0, 0, 0]]).data
    assert d2["gain"] == 0


def test_selective_nilpotence_distinguishes():
    d = reconstruct("selective-nilpotence").data
    assert d["real_place_indistinguishable"] is True
    assert d["distinguished"] is True


def test_classify_property():
    # M fixes c0,c1; the property ℓ = [1,0,0] (row-space) is RECONSTRUCTED; ℓ = [0,0,1] is OBSTRUCTED
    M = sp.Matrix([[1, 0, 0], [0, 1, 0]])
    assert reconstruct("classify-property", prop=[1, 0, 0], M=M.tolist()).data["tier"] == "RECONSTRUCTED"
    assert reconstruct("classify-property", prop=[0, 0, 1], M=M.tolist()).data["tier"] == "OBSTRUCTED"
