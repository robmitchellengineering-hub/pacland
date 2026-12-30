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

_DECK_DIR = _ROOT / "docs/research"
_DECK_DATA = {
    "schreier": _DECK_DIR / "H-INFINITY-DECK-SCHREIER-PRESENTATION.json",
    "quadratic_snf": _DECK_DIR / "H-INFINITY-DECK-QUADRATIC-SNF.json",
    "selection": _DECK_DIR / "H-INFINITY-DECK-PRIME-RELATOR-SELECTION.json",
    "rational_diamond": _DECK_DIR / "H-INFINITY-DECK-RATIONAL-DIAMOND.json",
    "char3_diamond": _DECK_DIR / "H-INFINITY-DECK-CHAR3-DIAMOND.json",
}
_DECK_SCRIPTS = _ROOT / "scripts/h-reconstruction"


def _run_node(script, *args, timeout=180):
    """Run a deck node reference script with string args (file paths or scalars).

    Returns (parsed_json_or_None, error_or_None). Never infers success from absence
    of output; a missing certificate, nonzero exit or unparsable stdout is an error.
    """
    import subprocess
    strargs = [str(a) for a in args]
    missing = [a for a in strargs if a.endswith(".json") and not Path(a).exists()]
    if missing:
        return None, f"missing certificate file(s): {', '.join(missing)}"
    cmd = ["node", str(_DECK_SCRIPTS / script), *strargs]
    try:
        run = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout,
                             cwd=str(_ROOT))
    except (OSError, subprocess.TimeoutExpired) as exc:
        return None, str(exc)
    if run.returncode:
        return None, (run.stderr or "node script failed").strip()[-500:]
    try:
        return json.loads(run.stdout), None
    except json.JSONDecodeError as exc:
        return None, f"invalid JSON from node script: {exc}"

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
                note="exact marked word evaluation requires the reference engine; "
                     "coefficient() returns the deck filtered vector for a word")


def _hilbert_dim(n):
    """Deck filtered graded dimension d_n: coefficients of 1/(1-35t+35t^2-t^3)."""
    if n == 0:
        return 1
    if n == 1:
        return 35
    d0, d1, d2 = 1, 35, 1190
    if n == 2:
        return d2
    for _ in range(3, n + 1):
        d0, d1, d2 = d1, d2, 35 * d2 - 35 * d1 + d0
    return d2


def gradedDimension(n=None):
    """Deck filtered graded dimensions of the Hilbert denominator 1-35t+35t^2-t^3.

    d_0=1, d_1=35, d_2=1190, d_n = 35 d_{n-1} - 35 d_{n-2} + d_{n-3}.
    Deck filtered component only — not the full homogeneous algebra.
    """
    if n is None:
        return dict(_ctx(category="graded-dimension", proof_status="replayed"),
                    denominator="1-35t+35t^2-t^3",
                    recurrence="d_n = 35 d_{n-1} - 35 d_{n-2} + d_{n-3}",
                    terms=[_hilbert_dim(i) for i in range(8)],
                    note="deck filtered component, not full homogeneous algebra")
    if not isinstance(n, int) or n < 0:
        return dict(_ctx(category="graded-dimension", proof_status="unknown"),
                    error="n must be a nonnegative integer")
    return dict(_ctx(category="graded-dimension", proof_status="replayed"), n=n,
                dimension=_hilbert_dim(n), denominator="1-35t+35t^2-t^3",
                note="deck filtered component, not full homogeneous algebra")


def _nf(input_words, rules, depth, p, order, rightmost=False):
    """Python port of filtered_normal_form_reference.js (nf): a filtered rewrite.

    Returns a list of [word, coefficient] pairs modulo p, sorted by word key.
    """
    def m(x):
        return x % p
    pos = {x: i for i, x in enumerate(order)}
    def cmp_(a, b):
        if len(a) != len(b):
            return len(a) - len(b)
        for i in range(len(a)):
            d = pos[a[i]] - pos[b[i]]
            if d:
                return d
        return 0
    def key(w):
        return ",".join(str(x) for x in w)
    R = {key(w): t for w, t in rules}
    for w, t in rules:
        for v, x in t:
            if m(x) and cmp_(w, v) >= 0:
                raise ValueError("nondecreasing rule")
    memo = {}
    def rec(w):
        k = key(w)
        if k in memo:
            return memo[k]
        A = {}
        if len(w) >= depth:
            memo[k] = A
            return A
        hits = [i for i in range(len(w) - 1) if key(w[i:i + 2]) in R]
        if not hits:
            A[k] = 1
        else:
            i = hits[-1] if rightmost else hits[0]
            for v, x in R[key(w[i:i + 2])]:
                for j, y in rec(w[:i] + v + w[i + 2:]).items():
                    z = (A.get(j, 0) + x * y) % p
                    if z:
                        A[j] = z
                    else:
                        A.pop(j, None)
        memo[k] = A
        return A
    A = {}
    for w, x in input_words:
        for j, y in rec(w).items():
            z = (A.get(j, 0) + x * y) % p
            if z:
                A[j] = z
            else:
                A.pop(j, None)
    return [[[] if k == "" else [int(t) for t in k.split(",")], A[k]]
            for k in sorted(A.keys())]


def normalForm(input_words=None, rules=None, depth=10, p=3, order=None, rightmost=False):
    """Filtered normal form via the filtered_normal_form_reference.js rewrite engine.

    ``rules`` is a list of ``[word, [(word, coeff), ...]]`` reductions and ``order``
    is the generator term order; both are caller-supplied word-encoded rules (the
    diamond certificates use a different 35x35 basis and are NOT word rules).
    """
    if input_words is None or rules is None or order is None:
        return dict(_ctx(category="normal-form", prime=p, depth=depth, proof_status="specified"),
                    usage="normalForm(input_words, rules, depth, p, order, rightmost=False) "
                          "— word-encoded rules only; the diamond basis is served by "
                          "verifyOverlap()")
    try:
        nf = _nf(input_words, rules, depth, p, order, rightmost)
    except ValueError as exc:
        return dict(_ctx(category="normal-form", prime=p, depth=depth, proof_status="invalid"),
                    error=str(exc), certificate="caller-supplied rules")
    return dict(_ctx(category="normal-form", prime=p, depth=depth, proof_status="replayed"),
                certificate="caller-supplied rules", normal_form=nf)


def coefficient(word, p=3):
    """Deck filtered coefficient vector of a word (mod p) via the coefficient oracle."""
    if not isinstance(word, (list, tuple)) or not all(isinstance(a, int) for a in word):
        return dict(_ctx(category="coefficient", prime=p, proof_status="unknown"),
                    error="word must be a list of signed generator indices")
    result, err = _run_node(
        "h_infinity_coefficient_bridge.js",
        _DECK_DATA["schreier"], _DECK_DATA["quadratic_snf"], _DECK_DATA["selection"],
        str(p), json.dumps(list(word)),
    )
    if err:
        return dict(_ctx(category="coefficient", prime=p, proof_status="unknown"), error=err)
    return dict(_ctx(category="coefficient", prime=p, proof_status="replayed"),
                word=list(word), coefficients=result,
                certificate="H-INFINITY-DECK-SCHREIER-PRESENTATION.json + "
                            "H-INFINITY-DECK-QUADRATIC-SNF.json + "
                            "H-INFINITY-DECK-PRIME-RELATOR-SELECTION.json")


def filteredRules(prime=3):
    """Transformed deck filtered rules at a prime (2, 3 or 5) via
    deck_filtered_rule_transform.js against the committed diamond certificates."""
    if prime not in (2, 3, 5):
        return dict(_ctx(category="filtered-rules", prime=prime, proof_status="unknown"),
                    error="prime must be 2, 3 or 5")
    result, err = _run_node(
        "deck_filtered_rule_transform.js",
        _DECK_DATA["schreier"], _DECK_DATA["quadratic_snf"], _DECK_DATA["selection"],
        _DECK_DATA["rational_diamond"], _DECK_DATA["char3_diamond"],
    )
    if err:
        return dict(_ctx(category="filtered-rules", prime=prime, proof_status="unknown"),
                    error=err)
    row = next((r for r in result if r.get("p") == prime), None)
    if row is None:
        return dict(_ctx(category="filtered-rules", prime=prime, proof_status="unknown"),
                    error="prime absent from node output")
    return dict(_ctx(category="filtered-rules", prime=prime, proof_status="replayed"),
                eliminated_errors=row.get("errors"), residual_indices=row.get("indices"),
                matrix=row.get("matrix"),
                certificate="H-INFINITY-DECK-RATIONAL-DIAMOND.json / "
                            "H-INFINITY-DECK-CHAR3-DIAMOND.json")


def verifyOverlap(mod=0):
    """Independent overlap audit of the deck diamond rules via
    deck_overlap_independent_audit.js (mod 0 = rational, mod 3 = char-3)."""
    if mod not in (0, 3):
        return dict(_ctx(category="overlap", proof_status="unknown"),
                    error="mod must be 0 (rational) or 3 (char-3)")
    result, err = _run_node(
        "deck_overlap_independent_audit.js",
        _DECK_DATA["rational_diamond"], _DECK_DATA["char3_diamond"],
    )
    if err:
        return dict(_ctx(category="overlap", proof_status="unknown"), error=err)
    row = next((r for r in result if r.get("mod") == mod), None)
    if row is None:
        return dict(_ctx(category="overlap", proof_status="unknown"),
                    error="modulus absent from node output")
    return dict(_ctx(category="overlap", proof_status="replayed"), modulus=mod,
                order_errors=row.get("orderErrors"), overlaps=row.get("overlaps"),
                normal_forms=row.get("normalForms"),
                certificate="H-INFINITY-DECK-RATIONAL-DIAMOND.json / "
                            "H-INFINITY-DECK-CHAR3-DIAMOND.json")
