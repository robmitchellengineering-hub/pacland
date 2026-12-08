#!/usr/bin/env python3
"""Build docs/MILLENNIUM-PAPER.pdf from docs/MILLENNIUM-PAPER.md (Markdown -> LaTeX -> tectonic).

Run: python3 scripts/build_paper_pdf.py
"""
import re, subprocess, pathlib

md = pathlib.Path('docs/MILLENNIUM-PAPER.md').read_text()
md = md.replace('\x08', 'b')  # repair any stray backspace from a \b escape
lines = md.split('\n')

def esc(t):
    out = []; i = 0
    while i < len(t):
        c = t[i]
        if c == '$':
            j = t.find('$', i + 1)
            if j == -1:
                out.append(c); i += 1
            else:
                out.append(t[i:j + 1]); i = j + 1
        elif c in '&#%_~^':
            out.append('\\' + c); i += 1
        else:
            out.append(c); i += 1
    return ''.join(out)

def inline(t):
    t = re.sub(r'`([^`]+)`', lambda m: '\\texttt{' + m.group(1) + '}', t)
    t = re.sub(r'\*\*(.+?)\*\*', lambda m: '\\textbf{' + m.group(1) + '}', t)
    t = re.sub(r'\[([^\]]+)\]\(([^)]+)\)', lambda m: '\\href{' + m.group(2) + '}{' + m.group(1) + '}', t)
    t = re.sub(r'<([^>]+)>', lambda m: '\\url{' + m.group(1) + '}', t)
    t = re.sub(r'(?<!\$)\*([^*]+)\*(?!\$)', lambda m: '\\textit{' + m.group(1) + '}', t)
    return esc(t)

out = []
out.append(r"\documentclass[11pt]{article}")
out.append(r"\usepackage[margin=1in]{geometry}")
out.append(r"\usepackage{amsmath,amssymb}")
out.append(r"\usepackage{newunicodechar}")
for u, lx in [("→", r"$\to$"), ("⟹", r"$\Longrightarrow$"), ("−", r"$-$"), ("√", r"$\sqrt{}$"),
              ("θ", r"$\theta$"), ("λ", r"$\lambda$"), ("Δ", r"$\Delta$"), ("β", r"$\beta$"),
              ("⟨", r"$\langle$"), ("⟩", r"$\rangle$"), ("≤", r"$\le$"), ("≥", r"$\ge$"),
              ("≠", r"$\ne$"), ("ℝ", r"$\mathbb{R}$"), ("ℂ", r"$\mathbb{C}$"), ("ℕ", r"$\mathbb{N}$"),
              ("π", r"$\pi$"), ("μ", r"$\mu$"), ("Σ", r"$\Sigma$"), ("Θ", r"$\Theta$"), ("χ", r"$\chi$"),
              ("∈", r"$\in$"), ("⁴", r"$^4$"), ("×", r"$\times$"), ("·", r"$\cdot$"),
              ("≈", r"$\approx$"), ("∘", r"$\circ$"), ("∞", r"$\infty$"), ("∑", r"$\sum$"),
              ("∏", r"$\prod$"), ("⊢", r"$\vdash$"), ("φ", r"$\varphi$"),
              ("₂", r"$_2$"), ("₁", r"$_1$"), ("₀", r"$_0$"),
              ("ℤ", r"$\mathbb{Z}$"), ("∧", r"$\wedge$"), ("∃", r"$\exists$"), ("∀", r"$\forall$"),
              ("𝒜", r"$\mathcal{A}$"), ("𝒢", r"$\mathcal{G}$")]:
    out.append(r"\newunicodechar{%s}{%s}" % (u, lx))
out.append(r"\usepackage{hyperref}")
out.append(r"\hypersetup{colorlinks=true,urlcolor=blue}")
out.append(r"\title{The Yang--Mills Existence and Mass Gap, and the Machine-Checked Journey That Got There}")
out.append(r"\author{Rob Mitchell}")
out.append(r"\date{2026-11-30}")
out.append(r"\begin{document}")
out.append(r"\maketitle")
out.append(r"\begin{abstract}")
in_abs = False; in_item = None; in_code = False
for ln in lines:
    if ln.strip().startswith('```'):
        if in_code:
            out.append(r"\end{verbatim}"); in_code = False
        else:
            out.append(r"\begin{verbatim}\footnotesize"); in_code = True
        continue
    if in_code:
        out.append(ln); continue
    if ln.strip().startswith('# The Yang'):
        continue
    if ln.startswith('## Abstract'):
        in_abs = True; continue
    if in_abs:
        if ln.strip() == '---':
            in_abs = False; out.append(r"\end{abstract}"); continue
        s = ln.strip()
        if s.startswith('>'):
            s = s[1:].strip()
        out.append(inline(s) if s else ""); continue
    if ln.strip() == '---':
        if in_item:
            out.append({'itemize': '\\end{itemize}', 'enumerate': '\\end{enumerate}'}[in_item]); in_item = None
        continue
    if ln.startswith('## '):
        if in_item:
            out.append({'itemize': '\\end{itemize}', 'enumerate': '\\end{enumerate}'}[in_item]); in_item = None
        out.append('\\section*{' + inline(ln[3:].strip()) + '}'); continue
    if ln.startswith('### '):
        if in_item:
            out.append({'itemize': '\\end{itemize}', 'enumerate': '\\end{enumerate}'}[in_item]); in_item = None
        out.append('\\subsection*{' + inline(ln[4:].strip()) + '}'); continue
    if ln.strip().startswith('- '):
        if in_item != 'itemize':
            if in_item:
                out.append({'itemize': '\\end{itemize}', 'enumerate': '\\end{enumerate}'}[in_item])
            out.append('\\begin{itemize}'); in_item = 'itemize'
        out.append('\\item ' + inline(ln.strip()[2:])); continue
    if re.match(r'^\s*\d+\.\s', ln):
        if in_item != 'enumerate':
            if in_item:
                out.append({'itemize': '\\end{itemize}', 'enumerate': '\\end{enumerate}'}[in_item])
            out.append('\\begin{enumerate}'); in_item = 'enumerate'
        out.append('\\item ' + inline(re.sub(r'^\s*\d+\.\s', '', ln))); continue
    if ln.strip().startswith('>'):
        out.append('\\begin{quote}' + inline(ln.strip()[1:].strip()) + '\\end{quote}'); continue
    out.append(inline(ln))
if in_item:
    out.append({'itemize': '\\end{itemize}', 'enumerate': '\\end{enumerate}'}[in_item])
out.append(r"\end{document}")

tex = pathlib.Path('/tmp/millennium_paper.tex')
tex.write_text('\n'.join(out))
subprocess.run(['tectonic', 'millennium_paper.tex'], cwd='/tmp', check=True)
pathlib.Path('docs/MILLENNIUM-PAPER.pdf').write_bytes(pathlib.Path('/tmp/millennium_paper.pdf').read_bytes())
print("built docs/MILLENNIUM-PAPER.pdf")
