"""Regression tests for the H reconstruction's fail-CLOSED certificate verification.

Each test pairs an honest case with the dishonest case that must fail, per
CERTIFICATE-TRUST-AUDIT-DEC24.md: unknown kind / missing obstruction evidence / fabricated dim-4
commutant must not verify; inconsistent Mc=b must report an empty fibre; observation selection must
respond to the actual candidate set; operational_knowledge must distinguish unique / ambiguous /
disproved.
"""

import pathlib
import sys
import sympy as sp

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "src"))

from pacland.operational_reconstruction import (  # noqa: E402
    Operational,
    certificate_ingest,
    operational_knowledge,
    reconstruct,
    verify_certificate,
    verify_certificate_typed,
)


def _op(kind, data, verification="unchecked", witnesses=None):
    return Operational("t", kind, data, "Z", "cal", "provenance", True,
                       verification, "scope", witnesses=witnesses)


def test_unknown_certificate_kind_is_unverified():
    op = _op("made-up-kind", {}, verification="exact-numeric", witnesses="x")
    assert verify_certificate_typed(op) == "unverified"
    assert verify_certificate(op) is False


def test_missing_obstruction_evidence_is_unverified():
    op = _op("obstruction", {"obstructed": True}, verification="exact-numeric", witnesses=None)
    assert verify_certificate_typed(op) == "unverified"
    assert verify_certificate(op) is False


def test_fabricated_commutant_dim4_is_refuted():
    op = _op("commutant", {"dimension": 4}, verification="unchecked", witnesses=None)
    assert verify_certificate_typed(op) == "refuted"
    assert verify_certificate(op) is False


def test_verified_requires_real_tier_and_witnesses():
    # a real tier + witnesses verifies
    good = _op("reconstruction", {}, verification="kernel-checked", witnesses="w")
    assert verify_certificate_typed(good) == "verified"
    # unchecked tier with witnesses does not
    bad = _op("reconstruction", {}, verification="unchecked", witnesses="w")
    assert verify_certificate_typed(bad) == "unverified"


def test_inconsistent_system_reports_disproved():
    # M = [[1,1],[1,1]], b = [1,0]: inconsistent -> no solution -> disproved
    M = sp.Matrix([[1, 1], [1, 1]])
    d = operational_knowledge(M.tolist(), [1, 0]).data
    assert d["has_solution"] is False
    assert d["status"] == "disproved"


def test_operational_knowledge_distinguishes_unique_vs_ambiguous():
    # unique: full-rank square system
    M = sp.Matrix([[1, 0], [0, 1]])
    d = operational_knowledge(M.tolist(), [1, 2]).data
    assert d["status"] == "unique"
    assert d["nullspace_dim"] == 0
    # ambiguous: rank-deficient with a solution
    M2 = sp.Matrix([[1, 0, 0], [0, 1, 0]])
    d2 = operational_knowledge(M2.tolist(), [1, 2]).data
    assert d2["status"] == "ambiguous"
    assert d2["nullspace_dim"] == 1


def test_observation_selection_responds_to_candidate_count():
    assert reconstruct("observation-selection", candidates=1).data["candidate_count"] == 1
    assert reconstruct("observation-selection", candidates=5).data["candidate_count"] == 5
    one = reconstruct("observation-selection", candidates=1).data
    assert one["next_observation"] is None  # counts alone give no observation choice
    assert one["status"] == "prediction_table_required"
    five = reconstruct("observation-selection", candidates=5).data
    assert five["next_observation"] is None
    assert five["status"] == "prediction_table_required"


def test_certificate_ingest_missing_is_unverified():
    op = certificate_ingest("DOES-NOT-EXIST.json")
    assert op.data["status"] == "unverified"
    assert verify_certificate(op) is False


def test_certificate_ingest_real_certificate_is_replayed():
    op = certificate_ingest("CLASS2-EXP4-QUOTIENT-DEC24.json")
    assert op.data["status"] == "replayed-certificate"
    assert op.data["input_hash"] is not None
    assert verify_certificate(op) is True
