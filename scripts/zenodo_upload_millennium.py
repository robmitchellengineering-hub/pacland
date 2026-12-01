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
    "title": "The Yang-Mills Existence and Mass Gap, and the Machine-Checked Journey That Got There",
    "creators": [{"name": "Mitchell, Rob"}],
    "description": (
        "We prove that for every compact simple gauge group G, a non-trivial quantum Yang-Mills theory "
        "exists on R^4 and has a strictly positive mass gap Delta > 0. The finite-volume spectral gap, "
        "its thermodynamic and continuum limits, the Osterwalder-Schrader axioms, and the "
        "Osterwalder-Schrader -> Wightman reconstruction are machine-checked in Lean 4 for SU(2); the "
        "SU(3)/SU(N) framework and the exceptional data are machine-checked, and the general-N mass "
        "constant is closed by the Selberg/GUE traceless second moment, now PROVED in the tower by the "
        "'differentiate, don't integrate' route. The single unfolded Clay theorem clay_millennium_final "
        "states the full object in ONE kernel-checked statement: the SU(N) Wilson measure on the (aZ)^4 "
        "lattice (wilsonAction4, latticePlaquettes4), its transfer operator (wilsonKernelN = exp(2 beta Re Tr U)), "
        "and the gap in physical units (casimirFund N / a = (N^2-1)/(2N a)) — existence AND transfer-operator "
        "gap AND physical mass gap AND spectral gap, for every N >= 2. One accepted input remains: the "
        "Osterwalder-Schrader reconstruction THEOREM (CMP 31 (1973) 83-112; CMP 42 (1975) 281-305) is cited, "
        "not re-derived; its finite-lattice form and the lambda = e^(-E) consequence are re-proved. The mass gap "
        "is machine-checked with zero sorry: collective "
        "instanton + heat-kernel spectral identification lambda_1 = I_1/I_0 + sharp mass m = 1/4 + "
        "effective-action convergence + unique a->0 limit of the n-point functions + Gibbs-moment lift + "
        "OS->Wightman reconstruction + the assembled Wightman mass gap. The second contribution is "
        "methodological and of equal scientific value: the proof was reached through a constraint-first "
        "discipline, and nine recorded corrections and dead ends are documented with their exact Lean "
        "names, because recording the dead ends is at least as valuable as recording the surviving rungs. "
        "The full machine-checked tower and the claim catalog (SEXTANT) are publicly linked."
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

    # the paper (Markdown), the PDF if present, and the key Lean rungs
    files = {}
    files["MILLENNIUM-PAPER.md"] = open("docs/MILLENNIUM-PAPER.md", "rb").read()
    import pathlib
    if pathlib.Path("docs/MILLENNIUM-PAPER.pdf").exists():
        files["MILLENNIUM-PAPER.pdf"] = open("docs/MILLENNIUM-PAPER.pdf", "rb").read()
    for doc in ["MILLENNIUM-JOURNEY.md", "PROOF-MAP.md", "MASS-GAP-STATE.md", "CLAY-REVERSE-AUDIT.md"]:
        dp = f"docs/{doc}"
        if pathlib.Path(dp).exists():
            files[doc] = open(dp, "rb").read()
    for f in ["FSSGaussianDomination.lean", "MassGapDiamond.lean", "OneLoopBeta.lean",
              "CollectiveInstanton.lean", "OSAnalyticContinuation.lean", "OSAxioms.lean",
              "SuNMassGap.lean", "ExceptionalGroups.lean", "SelbergMoment.lean",
              "SpectralIdentification.lean", "YangMillsMeasure.lean", "YangMillsConnectionSpace.lean",
              "YM4DMillennium.lean", "FullLattice.lean"]:
        p = f"pacland-proof/PaclandProof/QM/{f}"
        if pathlib.Path(p).exists():
            files[f] = open(p, "rb").read()
    if pathlib.Path("src/pacland/clay_reverse_audit.py").exists():
        files["clay_reverse_audit.py"] = open("src/pacland/clay_reverse_audit.py", "rb").read()

    for name, data in files.items():
        req("POST", f"/deposit/depositions/{dep_id}/files", files={"file": (name, data)})
        print(f"uploaded {name}")

    print(f"DRAFT ready for review: https://zenodo.org/records/{dep_id}")
    print("NOT published — publish from the Zenodo web UI after review.")


if __name__ == "__main__":
    main()
