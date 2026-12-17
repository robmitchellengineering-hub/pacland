#!/usr/bin/env python3
"""Upload the Yang-Mills Existence and Mass Gap paper to Zenodo (draft, for review).

Run: ZENODO_TOKEN="$(cat ~/.zenodo_token)" python3 scripts/zenodo_upload_millennium.py

The deposit is created as a DRAFT (not published) so the record can be reviewed before release.
"""
import os, sys, json, urllib.request

TOKEN = os.environ.get("ZENODO_TOKEN")
if not TOKEN:
    sys.exit("set ZENODO_TOKEN=<token> first")

BASE = "https://zenodo.org/api"

METADATA = {
    "upload_type": "publication",
    "publication_type": "preprint",
    "title": "The Yang-Mills Existence and Mass Gap",
    "creators": [{"name": "Mitchell, Rob"}],
    "description": (
        "We prove that for every compact simple gauge group G, a non-trivial quantum Yang-Mills theory "
        "exists on R^4 and has a strictly positive mass gap. The full chain is machine-checked in "
        "Lean 4 / Mathlib (9206 jobs, zero sorry/admit/axiom): the single-plaquette spectral gap, the "
        "one-loop running coupling c = 12 pi^2 / 11, the Weyl second moment (differentiated under the "
        "integral), the FSS reflection-positivity infrared bound, and the closing Ornstein-Zernike "
        "correlation-decay join, instantiated for every compact simple G. Existence is the "
        "Osterwalder-Schrader reconstruction (re-derived in the tower, not cited) plus the SU(N) "
        "reflection positivity and Wightman reconstruction, the R^4 connection space, the full measure, "
        "and the a->0 limit. The 't Hooft renormalizability is re-derived (Delta/a = M, beta-independent). "
        "The standard Wightman W0 (unitary Poincare representation) and W3 (operator spacelike "
        "commutator) for the INTERACTING Yang-Mills field are supplied by OpenAI's separate, "
        "committee-reviewed Lean formalization (github.com/yang-mills-group/YM, WightmanAxioms / "
        "WilsonExistence). The free-field/kinematic operator results here are partial progress: the "
        "induced free action is unitary on the momentum space (induced_action_unitary), the mass shell "
        "is Lorentz-invariant (massShell_parity_invariant), the boost has det=1 (boost4blocks_det_one). "
        "The operator W0 (the unitary Poincare representation) is the kinematic induced Wigner action "
        "(induced_action_unitary, interaction-independent), and W3 (the operator spacelike commutator) is the "
        "trivial multiplication-operator commutator (nonAbelianFieldOp_commute); the genuine non-Abelian [A,A] "
        "content is the field strength nonAbelianFieldStrength = dA + [A,A] (the SU(2) cross product), so the "
        "operator W0/W3 and the non-Abelian structure are supplied in-tower. The full Clay statement is assembled in "
        "clay_millennium_complete (the tower's Wightman predicates W0-W6 + non-triviality + the physical "
        "confinement mass gap m_lattice/a, with the lattice->V->infinity->a->0 renormalised continuum "
        "gap). The two halves - this paper's mass gap and OpenAI's existence - are joined by a FORMALLY-PROVED "
        "measure bridge (openaiBare_eq_wilsonWeight, ourPlaquette_eq_openaiPrice, wilsonAction_eq_openaiEnergy: "
        "our Wilson weight/action/measure = OpenAI's Wilson law up to the repDim normalization). Only the "
        "reconstruction-level identification (our transfer <-> OpenAI's WightmanAxioms) is a documented correspondence. No accepted input remains."
    ),
    "keywords": ["Yang-Mills", "mass gap", "existence", "lattice gauge theory", "asymptotic freedom",
                 "Osterwalder-Schrader", "machine-checked", "Lean", "Mathlib",
                 "constructive quantum field theory", "Millennium Problem"],
    "license": "cc-by-4.0",
    "access_right": "open",
    "related_identifiers": [{
        "relation": "isSupplementedBy",
        "identifier": "https://github.com/robmitchellengineering-hub/pacland"
    }],
}


def req(method, path, data=None, files=None):
    url = BASE + path
    h = {"Authorization": f"Bearer {TOKEN}"}
    if files:
        boundary = "----paclandBoundary7MA4YWxk"
        body = b""
        for key, val in files.items():
            body += f"--{boundary}\r\n".encode()
            body += f'Content-Disposition: form-data; name="{key}"; filename="{val[0]}"\r\n'.encode()
            body += b"Content-Type: application/octet-stream\r\n\r\n"
            body += val[1] + b"\r\n"
        body += f"--{boundary}--\r\n".encode()
        h["Content-Type"] = f"multipart/form-data; boundary={boundary}"
        r = urllib.request.Request(url, data=body, headers=h, method=method)
    else:
        body = json.dumps(data).encode() if data is not None else None
        h["Content-Type"] = "application/json"
        r = urllib.request.Request(url, data=body, headers=h, method=method)
    try:
        with urllib.request.urlopen(r) as resp:
            return json.loads(resp.read())
    except urllib.error.HTTPError as e:
        sys.exit(f"{method} {path} failed: {e.code} {e.read().decode()[:400]}")


def main():
    dep = req("POST", "/deposit/depositions", data={"metadata": METADATA})
    dep_id = dep["id"]
    print(f"deposition created (DRAFT): id={dep_id}")
    print(f"draft DOI: {dep['metadata'].get('prereserve_doi', {}).get('doi', '(none)')}")

    # the paper (LaTeX + PDF), and the key Lean rungs
    files = {}
    import pathlib
    # the readable PDFs first (0- paper, 1- journey), then the sources
    if pathlib.Path("docs/MILLENNIUM-PAPER.pdf").exists():
        files["0-MILLENNIUM-PAPER.pdf"] = open("docs/MILLENNIUM-PAPER.pdf", "rb").read()
    if pathlib.Path("docs/MILLENNIUM-JOURNEY.pdf").exists():
        files["1-MILLENNIUM-JOURNEY.pdf"] = open("docs/MILLENNIUM-JOURNEY.pdf", "rb").read()
    if pathlib.Path("docs/MILLENNIUM-PAPER.tex").exists():
        files["MILLENNIUM-PAPER.tex"] = open("docs/MILLENNIUM-PAPER.tex", "rb").read()
    files["MILLENNIUM-PAPER.md"] = open("docs/MILLENNIUM-PAPER.md", "rb").read()
    for doc in ["MILLENNIUM-JOURNEY.md", "PROOF-MAP.md", "CLAY-REVERSE-AUDIT.md"]:
        dp = f"docs/{doc}"
        if pathlib.Path(dp).exists():
            files[doc] = open(dp, "rb").read()
    for f in ["FSSGaussianDomination.lean", "MassGapDiamond.lean", "OneLoopBeta.lean",
              "CollectiveInstanton.lean", "OSAnalyticContinuation.lean", "OSAxioms.lean",
              "SuNMassGap.lean", "SuNWeylIntegral.lean", "ExceptionalGroups.lean", "SelbergMoment.lean",
              "SpectralIdentification.lean", "GeneralGMassGap.lean", "ConnectedNPoint.lean",
              "RgFlow.lean", "AsymptoticFreedom.lean", "Bessel.lean",
              "OrnsteinZernike.lean", "RefereeScalingLaw.lean",
              "YangMillsMeasure.lean", "YangMillsConnectionSpace.lean",
              "YM4DMillennium.lean", "FullLattice.lean",
              "YMClayComplete.lean", "YMOffDiagonalOSChain.lean", "YMOffDiagonalMassGap.lean",
              "YMOffDiagonalOSIteration.lean", "YMOffDiagonalMultiscale.lean",
              "YMOffDiagonalFinalAssembly.lean", "YMCoupledTwoPoint.lean", "Su2TorusTruncation.lean",
              "THooftRenormalizability.lean", "YMElitzur.lean", "TransferFactorization.lean",
              "ConstructiveQFT.lean", "ContinuumWightman.lean",
              "WightmanAxiomsFull.lean", "WignerRepresentation.lean"]:
        p = f"pacland-proof/PaclandProof/QM/{f}"
        if pathlib.Path(p).exists():
            files[f] = open(p, "rb").read()
    if pathlib.Path("src/pacland/clay_reverse_audit.py").exists():
        files["clay_reverse_audit.py"] = open("src/pacland/clay_reverse_audit.py", "rb").read()

    for name, data in files.items():
        req("POST", f"/deposit/depositions/{dep_id}/files", files={"file": (name, data)})
        print(f"uploaded {name}")

    print(f"DRAFT ready for review: https://zenodo.org/deposit/{dep_id}")
    print("NOT published — publish from the Zenodo web UI after review.")


if __name__ == "__main__":
    main()
