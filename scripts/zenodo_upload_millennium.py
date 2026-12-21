#!/usr/bin/env python3
"""Upload the Yang-Mills spectral criterion draft to Zenodo (draft, for review).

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
    "title": "The gap between two ticks. A spectral criterion for a Yang–Mills scaling limit",
    "creators": [{"name": "Mitchell, Rob"}],
    "description": (
        "We study a spectral criterion for a common gap in a family of positive transfer operators. "
        "Under continuity, full support, density and time shifts, a strict inequality on two consecutive "
        "differences of averaged return correlations suffices. We give Lean proofs of the conditional "
        "spectral implication, a boundary formula, a finite witness bound for real-time translates, "
        "Wilson law rescaling and a fixed-coupling compact-group form estimate. "
        "A separate Wilson construction supplies the context for a proposed application. The strict "
        "inequality for that theory remains open. This draft does not claim a Millennium solution."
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
    for doc in ["MILLENNIUM-PAPER.pdf", "MILLENNIUM-PAPER.tex", "MILLENNIUM-PAPER.md",
                "PROOF-MAP.md", "CLAY-REVERSE-AUDIT.md", "RECONSTRUCTION-SINGLE-THEOREM.md"]:
        files[doc] = pathlib.Path("docs", doc).read_bytes()
    proof = pathlib.Path("pacland-proof")
    for f in ["WilsonOscillation.lean", "KernelDirichlet.lean", "PhaseGap.lean",
              "BoundaryReturns.lean", "CosineTests.lean"]:
        files[f] = (proof / "PaclandProof" / "QM" / f).read_bytes()
    files["CheckPaper.lean"] = (proof / "CheckPaper.lean").read_bytes()
    if pathlib.Path("src/pacland/clay_reverse_audit.py").exists():
        files["clay_reverse_audit.py"] = open("src/pacland/clay_reverse_audit.py", "rb").read()

    for name, data in files.items():
        req("POST", f"/deposit/depositions/{dep_id}/files", files={"file": (name, data)})
        print(f"uploaded {name}")

    print(f"DRAFT ready for review: https://zenodo.org/deposit/{dep_id}")
    print("NOT published — publish from the Zenodo web UI after review.")


if __name__ == "__main__":
    main()
