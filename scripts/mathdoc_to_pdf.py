#!/usr/bin/env python3
"""Markdown (with $$...$$ math) -> LaTeX -> tectonic PDF. Generic, for the math docs."""
import subprocess, pathlib, sys, re

def esc(t):
    t = re.sub(r'(?<!\\)([#&%_~])', r'\\\1', t)
    return t.replace('^', r'\\textasciicircum{}')

def render_inline(t):
    """Backticked `...` -> $...$ (placeholder-protected), then escape the surrounding text
    (the _ in identifiers, #, etc.) without touching the math."""
    import pathlib, sys
    sys.path.insert(0, str(pathlib.Path(__file__).parent))
    from lean_to_latex import lean_to_latex
    def rep(m):
        c = m.group(1)
        if re.search(r'[α-ωΑ-Ω∑∫∏≤≥≠→∧∨∀∃∈⊆∪∩∞·×÷^=<>+\-₀₁₂₃₄₅₆₇₈₉ⁿ⁰¹²³⁴⁵⁶⁷⁸⁹ℝℂℕℤℓ𝔤]', c):
            return '\x00' + lean_to_latex(c) + '\x00'
        return r'\texttt{' + c.replace('_', r'\_') + r'}'
    t = re.sub(r'`([^`]+)`', rep, t)
    parts = t.split('\x00')
    for i in range(0, len(parts), 2):
        parts[i] = esc(parts[i])
    return '\x00'.join(parts).replace('\x00', '$')

def convert(md_path, tex_path):
    lines = pathlib.Path(md_path).read_text().split('\n')
    import sys
    sys.path.insert(0, str(pathlib.Path(__file__).parent))
    from math_symbols import newunicodechar_lines
    out = [r"\documentclass[11pt]{article}", r"\usepackage[margin=1.25in]{geometry}",
           r"\usepackage{amsmath,amssymb}", r"\usepackage{graphicx}", r"\usepackage{newunicodechar}",
           r"\usepackage{hyperref}", r"\emergencystretch=3em", r"\sloppy",
           r"\hypersetup{colorlinks=true,urlcolor=blue}"]
    out.append(newunicodechar_lines())
    out.append(r"\begin{document}")
    for ln in lines:
        s = ln.rstrip()
        if s.startswith('### '):
            out.append('\\subsection*{' + render_inline(s[4:]) + '}')
        elif s.startswith('## '):
            out.append('\\section*{' + render_inline(s[3:]) + '}')
        elif s.startswith('# '):
            out.append('\\title{' + render_inline(s[2:]) + '}'); out.append(r'\maketitle')
        elif s.startswith('$$'):
            body = s[2:].rstrip('$$').replace('`', '').replace(chr(0x1D524), r'\mathfrak{g}').replace(' _', r' \_')  # strip backticks + raw fraktur
            out.append(r'\begin{center}\small $' + body + r'$\end{center}')
        elif s.startswith('**Statement.**') or s.startswith('**Why'):
            pass
        elif s.strip() == '':
            out.append('')
        else:
            out.append(render_inline(s) if '`' in s else esc(s))
    out.append(r"\end{document}")
    pathlib.Path(tex_path).write_text('\n'.join(out))

md = sys.argv[1]
tex = '/tmp/mathdoc.tex'
convert(md, tex)
subprocess.run(['tectonic', 'mathdoc.tex'], cwd='/tmp', check=True)
out_pdf = sys.argv[2] if len(sys.argv) > 2 else '/tmp/mathdoc.pdf'
pathlib.Path(out_pdf).write_bytes(pathlib.Path('/tmp/mathdoc.pdf').read_bytes())
print("built", out_pdf)
