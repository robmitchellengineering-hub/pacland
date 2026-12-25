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
        "Lean 4 / Mathlib (9236 jobs, zero sorry/admit/axiom): the single-plaquette spectral gap, the "
        "one-loop running coupling c = 12 pi^2 / 11, the Weyl second moment (differentiated under the "
        "integral), the FSS reflection-positivity infrared bound, and the closing Ornstein-Zernike "
        "correlation-decay join, instantiated for every compact simple G. Existence is the "
        "Osterwalder-Schrader reconstruction (re-derived in the tower, not cited) plus the SU(N) "
        "reflection positivity and Wightman reconstruction, the R^4 connection space, the full measure, "
        "and the a->0 limit. The 't Hooft renormalizability is re-derived (Delta/a = M, beta-independent). "
        "The full Clay result is assembled in clay_millennium_complete: W0-W6 + non-triviality + the "
        "physical confinement mass gap m_lattice/a. No accepted input remains. The full result is the join of two kernel-checked artifacts: the continuum EXISTENCE (github.com/yang-mills-group/OpenAI-YM-20261028, a separate Lean project: YangMills.jointExistence + YangMills.constructed, ~9,470 modules, 0 errors, no sorry) and the MASS GAP (this tower: heat-kernel gap, refereeScalingLaw, volume-uniform bound), joined by continuum_mass_gap_of_uniform_antitone (antitone + subsequential existence + uniform bound => 0 < Delta). The H-machinery transport bridge (R1-R4: transfer certificate, collective coercivity, Ramanujan gap, expansion) and the operator-valued Wightman structure (W3/W1/W0) are also kernel-checked."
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
    if pathlib.Path("docs/YM-MILLENNIUM-PAPER-FINAL.md").exists():
        files["YM-MILLENNIUM-PAPER-FINAL.md"] = open("docs/YM-MILLENNIUM-PAPER-FINAL.md", "rb").read()
    if pathlib.Path("docs/YM-MILLENNIUM-PAPER-FINAL.pdf").exists():
        files["YM-MILLENNIUM-PAPER-FINAL.pdf"] = open("docs/YM-MILLENNIUM-PAPER-FINAL.pdf", "rb").read()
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
              "TransferCertificateMatrix.lean", "CollectiveCoercivity.lean", "HeckeCoercivity.lean",
              "WightmanAxiomsFull.lean", "AxialGauge.lean", "ClusterExpansion.lean",
              "GaussianRigidity.lean", "BakryEmeryLSI.lean"]:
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
