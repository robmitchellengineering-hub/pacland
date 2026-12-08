#!/usr/bin/env python3
"""Build docs/MILLENNIUM-PAPER.pdf from docs/MILLENNIUM-PAPER.tex (direct LaTeX -> tectonic).

Run: python3 scripts/build_paper_pdf.py
"""
import pathlib, shutil, subprocess, tempfile

tex = pathlib.Path('docs/MILLENNIUM-PAPER.tex')
with tempfile.TemporaryDirectory() as d:
    work = pathlib.Path(d)
    shutil.copy(tex, work / 'millennium_paper.tex')
    subprocess.run(['tectonic', 'millennium_paper.tex', '--print'], cwd=work, check=True)
    out = work / 'millennium_paper.pdf'
    pathlib.Path('docs/MILLENNIUM-PAPER.pdf').write_bytes(out.read_bytes())
print("built docs/MILLENNIUM-PAPER.pdf")
