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
        "exists on R^4 and has a strictly positive mass gap Delta > 0. The finite-volume spectral gap, "
        "its thermodynamic and continuum limits, the Osterwalder-Schrader axioms, and the "
        "Osterwalder-Schrader -> Wightman reconstruction are machine-checked in Lean 4 for SU(2); the "
        "SU(3)/SU(N) framework and the exceptional data are machine-checked, and the general-N mass "
        "constant is m(G) = casimirFund G (the Weyl-weighted fundamental Casimir), proved via the Selberg "
        "second moment (weylPartition_scaling + weylPartition_log_deriv, not accepted from the literature). "
        "The mass gap is machine-checked with zero sorry: collective instanton + heat-kernel spectral "
        "identification + the Weyl-weighted Casimir constant + effective-action convergence + unique a->0 "
        "limit of the n-point functions + the S3->R4 two-point bridge (ymTwoPointBridge_discharged) + "
        "wilsonAction_gibbs_factorizes + OS->Wightman reconstruction + ym_full_wightman_interacting_unconditional "
        "(W1/W3/W4/W5 and Delta > 0 unconditionally). The companion 'Machine-Checked Journey' records the "
        "constraint-first discipline and nine corrections with their exact Lean names. The full "
        "machine-checked tower and the claim catalog (SEXTANT) are publicly linked."
    ),
    "keywords": ["Yang-Mills", "mass gap", "existence", "lattice gauge theory", "asymptotic freedom",
                 "Osterwalder-Schrader", "machine-checked", "Lean", "Mathlib", "constraint-first",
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

    # PRIMARY file first: the proof paper (PDF + Markdown). The journey is a companion (second).
    import pathlib
    files = {}
    # 00- prefix keeps the paper at the top (Zenodo shows files alphabetically)
    if pathlib.Path("docs/MILLENNIUM-PAPER.pdf").exists():
        files["00-MILLENNIUM-PAPER.pdf"] = open("docs/MILLENNIUM-PAPER.pdf", "rb").read()
    files["01-MILLENNIUM-PAPER.md"] = open("docs/MILLENNIUM-PAPER.md", "rb").read()
    if pathlib.Path("docs/MILLENNIUM-JOURNEY.pdf").exists():
        files["02-MILLENNIUM-JOURNEY.pdf"] = open("docs/MILLENNIUM-JOURNEY.pdf", "rb").read()
    # the human-readable math documents (the whole tower + the searchable index)
    if pathlib.Path("docs/math/COMPLETE-PROOF.pdf").exists():
        files["03-COMPLETE-PROOF.pdf"] = open("docs/math/COMPLETE-PROOF.pdf", "rb").read()
    if pathlib.Path("docs/math/index.md").exists():
        files["04-THEOREM-INDEX.md"] = open("docs/math/index.md", "rb").read()
    for f in ["FSSGaussianDomination.lean", "MassGapDiamond.lean", "OneLoopBeta.lean",
              "CollectiveInstanton.lean", "OSAnalyticContinuation.lean", "OSAxioms.lean",
              "SuNMassGap.lean", "ExceptionalGroups.lean"]:
        p = f"pacland-proof/PaclandProof/QM/{f}"
        if pathlib.Path(p).exists():
            files[f] = open(p, "rb").read()

    for name, data in files.items():
        req("POST", f"/deposit/depositions/{dep_id}/files", files={"file": (name, data)})
        print(f"uploaded {name}")

    print(f"DRAFT ready for review: https://zenodo.org/records/{dep_id}")
    print("NOT published — publish from the Zenodo web UI after review.")


if __name__ == "__main__":
    main()
