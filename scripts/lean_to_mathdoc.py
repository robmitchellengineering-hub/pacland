#!/usr/bin/env python3
"""Lean -> human-readable math Markdown (proof of concept, v2).

Extracts the module overview (/-! # ... -/), each /-- docstring -/, and its declaration
(theorem/lemma/def) with the full statement (the type between `:` and `:=`), and emits a
Markdown document. The Lean unicode IS the math, kept verbatim for trust.
"""
import re, sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from lean_to_latex import lean_to_latex

def extract_module_doc(text):
    # prefer the /-! # Title ... -/ overview (the one with a # title)
    m = re.search(r"/-!\s*(#.*?)-/", text, re.DOTALL)
    if m:
        return m.group(1).strip()
    m = re.search(r"/-!\s*(.*?)-/", text, re.DOTALL)
    return m.group(1).strip() if m else ""

def parse(text):
    """Return [(kind, name, docstring, statement)]."""
    out = []
    # iterate: a /-- doc -/ is followed (possibly by params) by a declaration
    for dm in re.finditer(r"/--\s*(.*?)-/", text, re.DOTALL):
        doc = re.sub(r"\s+", " ", dm.group(1)).strip()
        # from the end of the docstring, find the next declaration line
        after = text[dm.end():]
        # skip attribute/parameter lines until the declaration
        mm = re.search(r"(?m)^\s*(theorem|lemma|def|noncomputable def|instance|structure|inductive)\s+([^\s:{]+)", after)
        if not mm:
            continue
        kind = mm.group(1)
        name = mm.group(2)
        # capture the FULL declaration (params + type) up to `:=` — the complete statement
        body = after[mm.end():]
        eq = re.search(r":=", body)
        stmt = body[:eq.start()] if eq else body[:600]
        stmt = re.sub(r"\s+", " ", stmt).strip()
        # strip a trailing stray colon
        stmt = stmt.rstrip(" :")
        out.append((kind, name, doc, stmt))
    return out

def render(path):
    text = pathlib.Path(path).read_text()
    moddoc = extract_module_doc(text)
    decls = parse(text)
    lines = []
    title = pathlib.Path(path).stem
    lines.append(f"# {title}")
    if moddoc:
        first = moddoc.split("\n")[0].lstrip("# ").strip()
        rest = "\n".join(moddoc.split("\n")[1:]).strip()
        lines.append(f"## Overview: {first}" if first else "## Overview")
        if rest:
            lines.append("")
            lines.append(rest)
    lines.append("")
    for kind, name, doc, stmt in decls:
        lines.append(f"### `{name}`  [{kind}]")
        lines.append("")
        lines.append("**Statement.**")
        lines.append("")
        lines.append(r"\texttt{" + name.replace("_", r"\_") + r"}")
        if stmt:
            lines.append("")
            lines.append("$$" + lean_to_latex(stmt) + "$$")
        if doc:
            lines.append("")
            lines.append(doc)
        lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    for p in sys.argv[1:]:
        print(render(p))
