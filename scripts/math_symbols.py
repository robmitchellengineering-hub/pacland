import re

"""Comprehensive unicode -> LaTeX table (the glyphs mathematicians write with a pencil)."""

# (unicode, latex) — ordered so multi-char substitutions happen first where relevant
SYMBOLS = [
    # Greek lowercase
    ("α", r"\alpha"), ("β", r"\beta"), ("γ", r"\gamma"), ("δ", r"\delta"), ("ε", r"\varepsilon"),
    ("ζ", r"\zeta"), ("η", r"\eta"), ("θ", r"\theta"), ("ι", r"\iota"), ("κ", r"\kappa"),
    ("λ", r"\lambda"), ("μ", r"\mu"), ("ν", r"\nu"), ("ξ", r"\xi"), ("π", r"\pi"),
    ("ρ", r"\rho"), ("σ", r"\sigma"), ("τ", r"\tau"), ("υ", r"\upsilon"), ("φ", r"\varphi"),
    ("χ", r"\chi"), ("ψ", r"\psi"), ("ω", r"\omega"),
    # Greek uppercase
    ("Γ", r"\Gamma"), ("Δ", r"\Delta"), ("Θ", r"\Theta"), ("Λ", r"\Lambda"), ("Ξ", r"\Xi"),
    ("Π", r"\Pi"), ("Σ", r"\Sigma"), ("Φ", r"\Phi"), ("Ψ", r"\Psi"), ("Ω", r"\Omega"),
    # operators + quantifiers
    ("∀", r"\forall"), ("∃", r"\exists"), ("∑", r"\sum"), ("∏", r"\prod"), ("∫", r"\int"),
    ("∂", r"\partial"), ("∇", r"\nabla"), ("±", r"\pm"), ("∓", r"\mp"), ("×", r"\times"),
    ("÷", r"\div"), ("·", r"\cdot"), ("−", r"-"), ("∘", r"\circ"), ("≈", r"\approx"), ("∼", r"\sim"),
    ("≠", r"\ne"), ("≤", r"\le"), ("≥", r"\ge"), ("∈", r"\in"), ("∉", r"\notin"),
    ("⊆", r"\subseteq"), ("⊂", r"\subset"), ("∪", r"\cup"), ("∩", r"\cap"), ("∞", r"\infty"),
    # arrows
    ("→", r"\to"), ("⟹", r"\Longrightarrow"), ("⇒", r"\Rightarrow"), ("↔", r"\leftrightarrow"),
    ("⟶", r"\longrightarrow"), ("↑", r"\uparrow"), ("↓", r"\downarrow"), ("↦", r"\mapsto"),
    # logic + algebra
    ("∧", r"\land"), ("∨", r"\lor"), ("¬", r"\neg"), ("⊕", r"\oplus"), ("⊗", r"\otimes"),
    ("⟨", r"\langle"), ("⟩", r"\rangle"), ("⟪", r"\langle"), ("⟫", r"\rangle"), ("‖", r"\|"), ("⊥", r"\bot"), ("⊢", r"\vdash"),
    ("≡", r"\equiv"), ("∠", r"\angle"), ("⌈", r"\lceil"), ("⌉", r"\rceil"),
    ("⌊", r"\lfloor"), ("⌋", r"\rfloor"),
    # number sets + calligraphic
    ("ℝ", r"\mathbb{R}"), ("픤", r"\mathfrak{g}"), ("ℂ", r"\mathbb{C}"), ("ℕ", r"\mathbb{N}"), ("ℤ", r"\mathbb{Z}"), ("ℓ", r"\ell"),
    ("ℚ", r"\mathbb{Q}"), ("ℍ", r"\mathbb{H}"), ("𝒜", r"\mathcal{A}"), ("𝒢", r"\mathcal{G}"),
    # subscripts (order after the letters they attach to is fine; these are standalone)
    ("₀", r"_0"), ("₁", r"_1"), ("₂", r"_2"), ("₃", r"_3"), ("₄", r"_4"),
    ("ₙ", r"_n"), ("ᵢ", r"_i"), ("ⱼ", r"_j"), ("ₘ", r"_m"), ("ₚ", r"_p"), ("ₖ", r"_k"), ("ₗ", r"_l"),
    # superscripts
    ("⁰", r"^0"), ("¹", r"^1"), ("²", r"^2"), ("³", r"^3"), ("⁴", r"^4"), ("ⁿ", r"^n"),
]

def translate(s: str) -> str:
    for u, lx in SYMBOLS:
        s = s.replace(u, lx + (" " if not lx.endswith("}") else ""))
    return s

def newunicodechar_lines() -> str:
    """LaTeX `\\newunicodechar` lines for the prose glyphs, wrapped in `\\ensuremath` so they
    work in both text and math mode. Sub/superscript markers use a dummy base ({}_i) so they
    work in text; the raw _i/^n forms are for the statement math only."""
    extra = {"₀":"{}_0","₁":"{}_1","₂":"{}_2","₃":"{}_3","₄":"{}_4","₅":"{}_5","₆":"{}_6","₇":"{}_7","₈":"{}_8","₉":"{}_9",
             "ₙ":"{}_n","ᵢ":"{}_i","ⱼ":"{}_j","ₘ":"{}_m","ₚ":"{}_p","ₖ":"{}_k","ₗ":"{}_l",
             "⁰":"{}^0","¹":"{}^1","²":"{}^2","³":"{}^3","⁴":"{}^4","⁵":"{}^5","⁶":"{}^6","⁷":"{}^7","⁸":"{}^8","⁹":"{}^9","ⁿ":"{}^n"}
    subsup = set(extra)
    return "\n".join(r"\newunicodechar{%s}{\ensuremath{%s}}" % (u, lx)
                     for u, lx in [(u, lx) for u, lx in SYMBOLS if u not in subsup] + list(extra.items()))
