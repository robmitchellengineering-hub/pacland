"""Regression tests for the public Yang–Mills verdict and its audit trail."""
from pathlib import Path
from types import SimpleNamespace

import pytest

from pacland import clay_certificate, clay_reverse_audit as audit, sextant


def test_inspection_never_disposes_of_mathematical_hypotheses(monkeypatch):
    def inspect(names, imports):
        return {n: (f"{n} (open_input : Prop) : open_input → open_input",
                    f"'{n}' does not depend on any axioms") for n in names}
    monkeypatch.setattr(audit, "inspect_declarations", inspect)
    report = audit.reverse_audit(paper=True)
    assert "**Open.**" in report and "Conditional." in report
    assert "PROVED" not in report
    assert "**Open.**" in clay_certificate.certificate()
    assert "GeneralG.G" in clay_certificate.certificate_with_statements()


def test_exact_declaration_boundaries_and_missing_report():
    one = "@@PACLAND-0@@\na : True\n'a' does not depend on any axioms\n"
    two = "@@PACLAND-1@@\nab : True\n'ab' depends on axioms: [propext, Classical.choice, Quot.sound]\n"
    assert set(audit._read_blocks(["a", "ab"], one + two)) == {"a", "ab"}
    for broken in (one, two + one, one + two.replace("ab :", "abc :"),
                   one + two.replace("Quot.sound", "sorryAx"),
                   one + two.replace("'ab' depends", "'a' depends"),
                   one + two.replace("]", ""), one + two.split("'ab'")[0]):
        with pytest.raises(RuntimeError):
            audit._read_blocks(["a", "ab"], broken)


def test_no_partial_report_after_a_lean_error(monkeypatch):
    monkeypatch.setattr(audit.subprocess, "run", lambda *args, **kwargs:
                        SimpleNamespace(returncode=1, stdout="a : True", stderr="bad import"))
    with pytest.raises(RuntimeError, match="bad import"):
        audit.reverse_audit()


def test_sextant_keeps_the_problem_open(monkeypatch):
    name = "ym-millennium"
    assert sextant.CATALOG[name]["tier"] == "conditional"
    assert "IRREDUCIBLE" in sextant.classify(name)
    assert "SKIPPED" in sextant.verify(name)
    monkeypatch.setattr(sextant.phantom, "FALSIFIERS", {})
    assert "0/0 checks survived" in sextant.verify_all()
    html = (Path(__file__).resolve().parents[1] / "web/sextant.html").read_text()
    assert "id:'ym-millennium', v:'IRREDUCIBLE'" in html
    assert "ran, and the claim survived it" not in html


def test_paper_inventory_matches_lean_check():
    root = Path(__file__).resolve().parents[1]
    checks = (root / "pacland-proof/CheckPaper.lean").read_text().splitlines()
    assert [line.split()[-1] for line in checks if line.startswith("#print axioms ")] == list(audit.PAPER)
    doc = (root / "docs/CLAY-REVERSE-AUDIT.md").read_text()
    assert all(f"### `{n}`" in doc for n in audit.PAPER)

def test_integrated_wilson_results_are_scoped_and_registered():
    root = Path(__file__).resolve().parents[1]
    html = (root / "web/sextant.html").read_text()
    for key in ("ym-word-decay", "ym-wilson-bands", "ym-wilson-three-times",
                "ym-wilson-power-bound", "ym-wilson-band-weight", "ym-wilson-vacuum-tail",
                "ym-wilson-bare-descent",
                "ym-wilson-flat-kernel",
                "ym-wilson-reset-payment",
                "ym-wilson-reset-tail",
                "ym-wilson-cover-product",
                "ym-wilson-cover-diagonal",
                "ym-wilson-cover-rate",
                "ym-wilson-flat-balance",
                "ym-wilson-torus-moment",
                "ym-wilson-reset-projection",
                "ym-wilson-flat-cluster",
                "ym-wilson-neighbour-predictor",
                "ym-wilson-cylinder-deficit",
                "ym-wilson-cylinder-clock",
                "ym-wilson-thermal-input",
                "ym-wilson-cluster-price",
                "ym-wilson-early-tail",
                "ym-wilson-row-comparison"):
        row = sextant.CATALOG[key]
        assert row["tier"] == "lemma"
        assert row["theorem"] in audit.PAPER
        assert f"id:'{key}', v:'FORCED', th:\"{row['theorem']}\"" in html
        assert row["why"] in html
    assert "Equation (27) remains open" in sextant.CATALOG["ym-wilson-bands"]["why"]
    assert sextant.CATALOG["ym-millennium"]["verdict"] == "IRREDUCIBLE"
    assert sextant.CATALOG["ym-millennium"]["theorem"] == sextant.CATALOG["ym-wilson-bands"]["theorem"]


@pytest.mark.parametrize("passed,label", [(True, "passed"), (False, "failed or inconclusive")])
def test_lattice_diagnostics_are_not_formatted_as_chsh(monkeypatch, passed, label):
    name = "ym-orbifold-curvature"
    monkeypatch.setitem(sextant.CATALOG[name], "simulate", lambda: (passed, "finite sample"))
    message = sextant.classify(name)
    assert f"finite test {label} — finite sample" in message
    assert "2√2" not in message
