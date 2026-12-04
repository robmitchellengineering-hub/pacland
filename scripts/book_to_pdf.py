#!/usr/bin/env python3
"""Full-ish Markdown -> LaTeX -> tectonic PDF. Handles headings, tables, blockquotes,
bold/italic, code, lists, and $$...$$ math, with the prose-math rendering."""
import subprocess, pathlib, sys, re

def esc(t):
    t = re.sub(r'(?<!\\)([#&%_~])', r'\\\1', t)
    return t.replace('^', r'\\textasciicircum{}')

def inline(t):
    """Backtick math -> $...$; bold ** -> \\textbf; italic * -> \\emph; the rest escaped."""
    import pathlib, sys
    sys.path.insert(0, str(pathlib.Path(__file__).parent))
    from lean_to_latex import lean_to_latex
    # protect the backtick math; pure identifiers -> \texttt
    def mrep(m):
        c = m.group(1)
        if re.search(r'[α-ωΑ-Ω∑∫∏≤≥≠→∧∨∀∃∈⊆∪∩∞·×÷^=<>+\-₀₁₂₃₄₅₆₇₈₉ⁿ⁰¹²³⁴⁵⁶⁷⁸⁹]', c):
            return '\x00' + lean_to_latex(c) + '\x00'
        return r'\texttt{' + c.replace('_', r'\_') + r'}'
    t = re.sub(r'`([^`]+)`', mrep, t)
    # protect the source's own $...$ inline math (so its _ isn't escaped)
    t = re.sub(r'(?<!\$)\$([^$\n]+)\$(?!\$)', lambda m: '\x00' + m.group(1) + '\x00', t)
    # bold + italic
    t = re.sub(r'\*\*([^*]+)\*\*', r'\\textbf{\1}', t)
    t = re.sub(r'(?<!\*)\*([^*]+)\*(?!\*)', r'\\emph{\1}', t)
    # escape the text only (the \x00 math stays intact)
    parts = t.split('\x00')
    for i in range(0, len(parts), 2):
        parts[i] = esc(parts[i])
    return '\x00'.join(parts).replace('\x00', '$')

def table_to_latex(rows):
    """| a | b | -> a tabular."""
    ncol = max(len(r) for r in rows)
    spec = 'l' * ncol
    out = [r'\begin{center}', r'\small', r'\begin{tabular}{' + spec + '}', r'\hline']
    for ri, row in enumerate(rows):
        cells = (row + [''] * ncol)[:ncol]
        out.append(' & '.join(inline(c.strip()) for c in cells) + r' \\')
        if ri == 0:
            out.append(r'\hline')
    out += [r'\hline', r'\end{tabular}', r'\end{center}']
    return out

def convert(md_path, tex_path):
    lines = pathlib.Path(md_path).read_text().split('\n')
    sys.path.insert(0, str(pathlib.Path(__file__).parent))
    from math_symbols import newunicodechar_lines
    out = [r"\documentclass[11pt]{article}", r"\usepackage[margin=1.1in]{geometry}",
           r"\usepackage{amsmath,amssymb,graphicx,newunicodechar,booktabs}",
           r"\usepackage{hyperref}", r"\hypersetup{colorlinks=true,urlcolor=blue}",
           r"\emergencystretch=3em", r"\sloppy"]
    out.append(newunicodechar_lines())
    out.append(r"\begin{document}")
    out.append(r"\title{The Kernel and the Gap}")
    out.append(r"\author{Rob Mitchell}")
    out.append(r"\date{}")
    out.append(r"\maketitle")
    out.append(r"\tableofcontents")
    out.append(r"\newpage")

    i = 0
    in_quote = False
    while i < len(lines):
        s = lines[i].rstrip()
        # tables
        if s.strip().startswith('|') and i + 1 < len(lines) and lines[i+1].strip().startswith('|') and set(lines[i+1].strip()) <= set('|-: '):
            rows = [s.strip()]
            j = i + 2
            while j < len(lines) and lines[j].strip().startswith('|'):
                rows.append(lines[j].strip()); j += 1
            cells = [r.strip('|').split('|') for r in rows]
            out += table_to_latex(cells)
            i = j
            continue
        if s.startswith('### '):
            out.append(r'\subsection{' + inline(s[4:]) + '}')
        elif s.startswith('## '):
            out.append(r'\section{' + inline(s[3:]) + '}')
        elif s.startswith('# '):
            out.append(r'\section{' + inline(s[2:]) + '}')
        elif s.startswith('$$'):
            # collect a multi-line $$...$$ block until the closing $$
            body = s[2:]
            if '$$' not in body:
                i += 1
                while i < len(lines) and '$$' not in lines[i]:
                    body += '\n' + lines[i]; i += 1
                body += lines[i].rstrip('$$'); i += 1
                out.append(r'\begin{center}\small $' + body.replace('`', '') + r'$\end{center}')
                continue
            body = body.rstrip('$$')
            out.append(r'\begin{center}\small $' + body.replace('`', '') + r'$\end{center}')
        elif s.strip() == '---':
            out.append(r'\bigskip\hrule\bigskip')
        elif s.strip().startswith('> '):
            # blockquote: collect consecutive lines
            q = []
            while i < len(lines) and lines[i].strip().startswith('> '):
                q.append(inline(lines[i].strip()[2:])); i += 1
            out.append(r'\begin{quote}')
            for ln in q:
                out.append(ln + r'\\')
            out.append(r'\end{quote}')
            continue
        elif re.match(r'^\s*[-*]\s', s):
            out.append(r'\begin{itemize}')
            while i < len(lines) and re.match(r'^\s*[-*]\s', lines[i]):
                out.append(r'\item ' + inline(re.sub(r'^\s*[-*]\s', '', lines[i]).rstrip()))
                i += 1
            out.append(r'\end{itemize}')
            continue
        elif re.match(r'^\s*\d+\.\s', s):
            out.append(r'\begin{enumerate}')
            while i < len(lines):
                line = lines[i]
                if re.match(r'^\s*\d+\.\s', line):
                    out.append(r'\item ' + inline(re.sub(r'^\s*\d+\.\s', '', line).rstrip()))
                    i += 1
                elif line.strip() == '':
                    i += 1; break
                elif line.startswith('   ') or line.startswith('\t'):
                    out[-1] = out[-1] + ' ' + inline(line.strip())
                    i += 1
                else:
                    break
            out.append(r'\end{enumerate}')
            continue
        elif s.strip() == '':
            out.append('')
        else:
            out.append(inline(s))
        i += 1
    out.append(r"\end{document}")
    pathlib.Path(tex_path).write_text('\n'.join(out))

md = sys.argv[1]
tex = '/tmp/book.tex'
convert(md, tex)
subprocess.run(['tectonic', 'book.tex'], cwd='/tmp', check=True)
out_pdf = sys.argv[2] if len(sys.argv) > 2 else '/tmp/book.pdf'
pathlib.Path(out_pdf).write_bytes(pathlib.Path('/tmp/book.pdf').read_bytes())
print("built", out_pdf)
