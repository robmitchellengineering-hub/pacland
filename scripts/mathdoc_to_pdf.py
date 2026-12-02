#!/usr/bin/env python3
"""Markdown (with $$...$$ math) -> LaTeX -> tectonic PDF. Generic, for the math docs."""
import subprocess, pathlib, sys, re

def esc(t):
    out = []
    for ch in t:
        if ch in '&#%_~':
            out.append('\\' + ch)
        else:
            out.append(ch)
    return ''.join(out)

def render_inline(t):
    """Convert backticked `...` inline math to $...$ (via the Lean->LaTeX renderer),
    and drop the backticks. The rest of the prose is left as-is (glyphs handled by newunicodechar)."""
    import pathlib, sys
    sys.path.insert(0, str(pathlib.Path(__file__).parent))
    from lean_to_latex import lean_to_latex
    def rep(m):
        return '$' + lean_to_latex(m.group(1)) + '$'
    return re.sub(r'`([^`]+)`', rep, t)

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
            out.append('\\subsection*{' + esc(s[4:]) + '}')
        elif s.startswith('## '):
            out.append('\\section*{' + esc(s[3:]) + '}')
        elif s.startswith('# '):
            out.append('\\title{' + esc(s[2:]) + '}'); out.append(r'\maketitle')
        elif s.startswith('$$'):
            body = s[2:].rstrip('$$')
            out.append(r'\begin{center}\resizebox{\linewidth}{!}{$' + body + r'$}\end{center}')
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
