#!/usr/bin/env python3
"""Lean statement -> LaTeX math. Unicode symbols + standard operators + division->fraction
(operator-precedence aware). Applications stay readable. Trusted: re-typesets only."""
import re, pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from math_symbols import translate

def _top_level(s: str, op: str, last: bool = False) -> int:
    depth = 0
    found = -1
    for i, ch in enumerate(s):
        if ch in "({[":
            depth += 1
        elif ch in ")}]":
            depth -= 1
        elif depth == 0 and s.startswith(op, i):
            if not last:
                return i
            found = i
    return found

def div_to_frac(s: str) -> str:
    """Relations split first (A/B = C/D -> (A/B)=(C/D)), then each side's top-level
    / -> \frac. Operator-precedence aware."""
    s = s.strip()
    for op in ["=", r"\le", r"\ge", "<", ">", r"\land", r"\lor", r"\to", r"\leftrightarrow"]:
        i = _top_level(s, op)
        if i != -1:
            return div_to_frac(s[:i]) + " " + op + " " + div_to_frac(s[i+len(op):])
    i = _top_level(s, "/")
    if i != -1:
        return r"\frac{" + div_to_frac(s[:i]).strip() + r"}{" + div_to_frac(s[i+1:]).strip() + r"}"
    return s

def lean_to_latex(s: str) -> str:
    # Type* -> \mathrm{Type}
    s = re.sub(r"Type\s*\*", r"\\mathrm{Type}", s)
    s = re.sub(r"Type\s+u", r"\\mathrm{Type}", s)
    # lambda: fun a b => E -> \lambda a\,b.\ E
    s = re.sub(r"fun\s+([^=]+?)\s*=>", lambda m: r"\lambda " + "\\,".join(x.replace("_", r"\_") for x in m.group(1).split()) + r".\ ", s)
    # sum/product binders
    s = re.sub(r"∑\s*([a-zA-Zα-ω0-9_']+)\s*,", r"\\sum_{\1} ", s)
    s = re.sub(r"∏\s*([a-zA-Zα-ω0-9_']+)\s*,", r"\\prod_{\1} ", s)
    # standard operators + Bessel
    s = s.replace("Real.cos", r"\cos").replace("Real.sin", r"\sin").replace("Real.exp", r"\exp")
    s = s.replace("Real.log", r"\log").replace("Real.sqrt", r"\sqrt").replace("Real.pi", r"\pi")
    s = s.replace("besselI", "I")
    # I n -> I_n (the Bessel order subscript)
    s = re.sub(r"I\s+([0-9]+)", r"I_{\1}", s)
    s = re.sub(r"([a-zA-Z0-9_]+) choose ([a-zA-Z0-9_]+)", r"\\binom{\1}{\2}", s)
    s = s.replace("*", r" \cdot ")
    # unicode -> latex glyphs
    s = translate(s)
    s = s.replace("#", r"\#")
    s = s.replace("%", r"\%")  # the modulo / comment char
    s = s.replace("&", r"\&")  # Lean And / alignment char -> text
    s = s.replace("𝔤", r"\mathfrak{g}")
    s = re.sub(r"√\(([^)]*)\)", r"\\sqrt{\1}", s)  # √(...) -> \sqrt{...}
    s = s.replace("Type _", r"Type \_")  # the fraktur Lie algebra
    s = re.sub(r"\^\(([^)]*)\)", r"^{\1}", s)  # ^(...) -> ^{...}
    # merge adjacent sub/superscripts: ₀₀ -> _{00}, ℓᵢ -> \ell_i (not _l _i)
    s = re.sub(r"(?<![\\])(_([0-9a-zA-Z]|\\[a-zA-Z]+))(?=_([0-9a-zA-Z]))", r"", s)
    s = re.sub(r"_([0-9a-zA-Z])\s+_([0-9a-zA-Z])", r"_{\1\2}", s)  # _0 _0 -> _{00}
    s = re.sub(r"_([0-9a-zA-Z]) _", r"_\1", s)  # _n _ -> _n (drop the stray _)
    s = s.replace("=>", r"\Rightarrow")  # Lean pattern-match / lambda arrow
    s = s.replace("_ \Rightarrow", r"\_ \Rightarrow")  # restore the wildcard
    s = re.sub(r"\s+", " ", s).strip()
    # division -> fraction, on the TYPE only (after the LAST top-level ':')
    i = _top_level(s, ":", last=True)
    if i != -1:
        s = s[:i+1] + " " + div_to_frac(s[i+1:].strip())
    # no ':' means it is inline backtick math — leave the / as-is, do not make a fraction
    return s

if __name__ == "__main__":
    for line in sys.stdin:
        print(lean_to_latex(line.strip()))
