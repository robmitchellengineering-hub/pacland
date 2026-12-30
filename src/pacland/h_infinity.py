"""Operational H∞ interface — reconciles the multidimensional research with Sextant.

Every result records {presentation, marking, prime, depth, category, certificate, proof_status}.
Equality across incomplete observations is NEVER inferred; unsupported equality returns "unknown".
Finite simple-group observations stay separate from the strong-approximation route.
"""
from __future__ import annotations

import json
from pathlib import Path

_ROOT = Path(__file__).resolve().parents[2]
_PRESENTATIONS = _ROOT / "scripts/h-reconstruction/results/class2-quotient/PACLAND-recovered-presentations.json"
_HANDOVER = "docs/research/H-INFINITY-AUTHORITATIVE-HANDOVER-DEC28.md"
_CERT_COMMIT = "bf4f70fc"  # multidimensional research head

# The verified finite simple-group data (replayed 28 Dec 2026, node deck_two_loop_finite_images.js)
_FINITE_IMAGES = {
    3:  dict(order=12,   psl=12,   pgl=24),
    7:  dict(order=336,  psl=168,  pgl=336),
    11: dict(order=1320, psl=660,  pgl=1320),
    19: dict(order=6840, psl=3420, pgl=6840),
    23: dict(order=6072, psl=6072, pgl=12144),
    29: dict(order=12180, psl=12180, pgl=24360),
    31: dict(order=29760, psl=14880, pgl=29760),
}
_SINGULAR = {5, 13, 17}  # singular for the full calibrated representation
_NONSOLVABLE_ADMISSIBLE = {7, 11, 19, 23, 29, 31}


def _ctx(presentation=0, marking=None, prime=None, depth=None, category=None, proof_status="unknown"):
    return dict(presentation=presentation, marking=marking, prime=prime, depth=depth,
                category=category, certificate=_HANDOVER, certificate_commit=_CERT_COMMIT,
                proof_status=proof_status)


def selectPresentation(index=0):
    if not _PRESENTATIONS.exists():
        return dict(_ctx(proof_status="missing-source"), error="presentations file absent")
    data = json.loads(_PRESENTATIONS.read_text())
    pres = data[index]
    return dict(_ctx(presentation=index, proof_status="replayed"),
                generators=pres["generators"], words=pres["words"])


def selectObservationCategory(category):
    cats = {
        "finite-simple": "cofinite simple factor layer (norm-one strong approximation, external route)",
        "prime-local": "pro-p local completions (enumerated marked quotients, P_n=1)",
        "continuous": "continuous quaternionic SU(2) observations over R minus {-1,0,1}",
        "deck": "deck-relative 35-generator Schreier structure (D=C2^4)",
    }
    return dict(_ctx(category=category, proof_status="specified"),
                description=cats.get(category, "unknown category"))


def finiteReduction(p):
    """Componentwise finite group evaluation via projective quaternion multiplication mod p."""
    if p in _SINGULAR:
        return dict(_ctx(prime=p, category="finite-simple", proof_status="singular"),
                    singular=True, note="singular for the full calibrated representation")
    if p in _FINITE_IMAGES:
        return dict(_ctx(prime=p, category="finite-simple", proof_status="replayed"),
                    **_FINITE_IMAGES[p], full_image=True)
    return dict(_ctx(prime=p, category="finite-simple", proof_status="unknown"), order=None)


def finiteSimpleFactors():
    """The six verified admissible nonsolvable primes and their PSL2 images (kept separate from
    the strong-approximation cofinite route, whose exceptional set is unknown)."""
    return dict(_ctx(category="finite-simple", proof_status="replayed"),
                admissible_primes=sorted(_NONSOLVABLE_ADMISSIBLE),
                singular_primes=sorted(_SINGULAR),
                derived_deck_kernel_surjects_onto="product PSL2 of order 417312415575982080000",
                strong_approximation="cofinite route, exceptional set unknown — NOT deployed")


def compareObservations(a, b):
    """Compare two observations; never infer group equality from agreement of incomplete probes."""
    if not isinstance(a, dict) or not isinstance(b, dict):
        return dict(_ctx(proof_status="unknown"), equal="unknown")
    shared = set(a.get("probes", {})) & set(b.get("probes", {}))
    if not shared:
        return dict(_ctx(proof_status="unknown"), equal="incomparable", shared_probes=[],
                    note="no shared probes — observations are incomparable, never reported as different")
    agree = all(a["probes"][k] == b["probes"][k] for k in shared)
    return dict(_ctx(proof_status="observed"), equal=("agree-on-shared" if agree else "differ"),
                shared_probes=sorted(shared),
                note="agreement on incomplete probes does not imply equality in H")


def certificateStatus():
    """Honest proof status of the H∞ handover: what is replayed, what remains open."""
    return dict(
        _ctx(proof_status="partial"),
        replayed=[
            "marked_finite_reduction_audit.js (10 primes, singular {5,13,17})",
            "deck_two_loop_finite_images.js (full PSL2/PGL2 images, 7 clean primes)",
            "PACLAND-recovered-presentations.json (presentation 0: 25 generators, 36 relators)",
        ],
        open=[
            "binary mixed-Lie and all-order reconstruction — no Lean build this round",
            "odd-prime free pro-p semidirect product — correction matrix det -64 not Lean-checked",
            "deck filtered normal forms — no explicit seven-relator series exported",
            "discrete faithfulness and unrestricted uniqueness (remain research questions)",
            "strong-approximation exceptional set (external route, unknown)",
        ],
        no_sorry_or_custom_axioms="maintained — no proof is closed by assumption",
    )


def evaluateWord(word, presentation=0):
    return dict(_ctx(presentation=presentation, depth=None, category="word",
                     proof_status="unknown"), word=word,
                note="exact marked word evaluation requires the reference engine; not yet wired")


def coefficient(*args, **kwargs):
    return dict(_ctx(category="coefficient", proof_status="unknown"),
                note="filtered coefficient oracle not yet wired into Python")


def normalForm(*args, **kwargs):
    return dict(_ctx(category="normal-form", proof_status="unknown"),
                note="filtered normal form reference is scripts/h-reconstruction/filtered_normal_form_reference.js")


def gradedDimension(*args, **kwargs):
    return dict(_ctx(category="graded-dimension", proof_status="unknown"),
                note="deck Hilbert denominator 1-35t+35t^2-t^3; not full homogeneous algebra")


def filteredRules(*args, **kwargs):
    return dict(_ctx(category="filtered-rules", proof_status="unknown"),
                note="coefficient oracle and filtered samples are not exhaustive confluence verification")


def verifyOverlap(*args, **kwargs):
    return dict(_ctx(category="overlap", proof_status="unknown"),
                note="overlap verification requires the deck_* node certificates; not yet wired")
