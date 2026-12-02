#!/usr/bin/env python3
"""Lean statement -> LaTeX math. Unicode symbols (via the shared table) + lambda/sum.
Applications stay readable (K i j). Trusted: re-typesets only, never re-states."""
import re, pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from math_symbols import translate

def lean_to_latex(s: str) -> str:
    # Type* / Type u -> \mathrm{Type}
    s = re.sub(r"Type\s*\*", r"\\mathrm{Type}", s)
    s = re.sub(r"Type\s+u", r"\\mathrm{Type}", s)
    # lambda: fun a b => E  ->  \lambda a\,b.\ E
    s = re.sub(r"fun\s+([^=]+?)\s*=>", lambda m: r"\lambda " + "\\,".join(m.group(1).split()) + r".\ ", s)
    # sum/product binders: ∑ i, E -> \sum_i E
    s = re.sub(r"∑\s*([a-zA-Zα-ω0-9_']+)\s*,", r"\\sum_{\1} ", s)
    s = re.sub(r"∏\s*([a-zA-Zα-ω0-9_']+)\s*,", r"\\prod_{\1} ", s)
    # standard operators + Bessel function
    s = s.replace("Real.cos", r"\cos").replace("Real.sin", r"\sin").replace("Real.exp", r"\exp")
    s = s.replace("Real.log", r"\log").replace("Real.sqrt", r"\sqrt").replace("Real.pi", r"\pi")
    s = s.replace("besselI", "I")  # besselI n x -> I n x (then application cleanup below)
    # multiplication
    s = s.replace("*", r" \cdot ")
    # unicode -> latex (the glyphs)
    s = translate(s)
    # Lean's cardinality `#` -> LaTeX \#
    s = s.replace("#", r"\#")
    s = re.sub(r"\s+", " ", s).strip()
    return s

def div_to_frac(s: str) -> str:
    """Convert the top-level `/` to \frac{...}{...}, recursively (academic division)."""
    depth = 0
    for i, ch in enumerate(s):
        if ch in "({[":
            depth += 1
        elif ch in ")}]":
            depth -= 1
        elif ch == "/" and depth == 0:
            left = div_to_frac(s[:i].strip())
            right = div_to_frac(s[i+1:].strip())
            return r"\frac{" + left + r"}{" + right + r"}"
    return s

if __name__ == "__main__":
    for line in sys.stdin:
        print(lean_to_latex(line.strip()))
