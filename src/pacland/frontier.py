"""The proof frontier + the trap registry — SEXTANT's single source of truth that gates the next move.

This exists to stop the loop that has burned this session: re-deriving the same wall, conflating the
geometric reflection with the transfer matrix, marking the kernel PSD as the measure→kernel connection,
and the tautology traps. Every move gets checked against TRAPS before it is attempted; the FRONTIER is
the machine-readable record of what is proved vs open.
"""

# ── The KNOWN traps (each: name, the symptom to detect, the reality, the correct move) ──
TRAPS = [
    {
        "name": "geometric-vs-kernel",
        "symptom": "claiming the ℓ² geometric reflection's correlation equals the Wilson kernel: "
                   "⟪f, latticeReflection f⟫ = Σᵢⱼ fᵢfⱼ·wilsonKernel.",
        "reality": "the geometric reflection has the DELTA kernel Σᵢ fᵢ·f(−i); the transfer matrix "
                   "(boundary coupling) has the Wilson kernel exp(2β·cos(θᵢ−θⱼ)). Different operators.",
        "correct_move": "the hΘ is the MEASURE's reflected correlation ∫ f·f∘Θ d(gibbsMeasure), NOT the "
                        "ℓ² geometric reflection. Prove the reflection-plane split of the Gibbs measure.",
    },
    {
        "name": "trace-observable",
        "symptom": "using W = Tr U = 2cos θ as the observable and expecting its reflected correlation = "
                   "exp(2β·cos).",
        "reality": "the trace's reflected correlation is the Bessel I₁(2β)/I₀(2β)·cos(θᵢ−θⱼ), NOT the "
                   "heat kernel.",
        "correct_move": "the pairing is the CHARACTER (Fourier mode cos(nθ)) — Bochner — or the boundary "
                        "coupling Re Tr(U₊·U₋⁻¹) = 2·⟨z₊,z₋⟩ whose Boltzmann factor IS the heat kernel.",
    },
    {
        "name": "label-inflation",
        "symptom": "marking ym-h-theta-measure-kernel FORCED when its theorem is wilson_kernel_posdef "
                   "(the kernel PSD via Jacobi-Anger).",
        "reality": "kernel PSD ≠ measure→kernel connection. PSD is proved; the measure's reflected "
                   "correlation = the kernel is NOT.",
        "correct_move": "split the rung: kernel-PSD FORCED; measure→kernel FREE. Never let a PSD proof "
                        "carry the measure→kernel verdict.",
    },
    {
        "name": "tautology",
        "symptom": "defining m(β) = 2·e^(−cβ) then proving refereeScalingLaw via rfl (su2_mass_gap_join), "
                   "or 'pinning' λ = e^(−E) via E := −log λ (the exp/log inverse).",
        "reality": "that proves the scaling law for a function DEFINED to satisfy it, and the λ = e^(−E) "
                   "is the exp/log identity — neither connects to the physical transfer matrix's eigenvalue.",
        "correct_move": "the mass gap is 1 − λ₁(V) where λ₁ is the ACTUAL transfer matrix's first excited "
                        "eigenvalue; the bound A·e^(−cβ) must be proved from the measure, not defined.",
    },
    {
        "name": "reduce-to-one-step",
        "symptom": "claiming 'reduced to one lemma / one remaining step' when that step is the measure-"
                   "theoretic estimate itself.",
        "reality": "the 'one step' is the Clay rung (the physical SU(2) Gibbs measure's reflected "
                   "correlation = the heat kernel).",
        "correct_move": "state the open rung honestly as the measure-theoretic hΘ; do not call it 'one more lemma'.",
    },
    {
        "name": "dropped-commit",
        "symptom": "committing a proof NAME to JSON while the .lean file is not staged (afd9c76e/9304319e "
                   "claimed transfer_norm_monotone but dropped the file).",
        "reality": "git add silently omitted the .lean path; the commit only recorded JSON names.",
        "correct_move": "git status --short MUST show 'M pacland-proof/...FSSGaussianDomination.lean' before "
                        "committing any proof claim.",
    },
]

# ── The FRONTIER — the single source of truth for what is proved vs open ──
FRONTIER = {
    "open_rung": "For each group, bound the averaged first return difference at one physical time step by q times the initial difference for every finite word combination, with a common q below one. Use the same Wilson phase and time translations.",
    "proved": [
        "QM.normalizedWilsonLaw_eq for the same prior and trace functions",
        "QM.group_transfer_form_gap for one compact group at fixed coupling",
        "QM.PhaseGap.spectrum_of_three_readings under the listed hypotheses",
    ],
    "in_flight": ["The boundary formula and its application to the external phase family are on paper."],
    "correct_next_move": (
        "Use the word matrices of equation (6) in docs/MILLENNIUM-PAPER.pdf. "
        "Test all complex combinations and prove a strict bound uniform in the list."
    ),
}


def check_move(description: str) -> str:
    """Gate a proposed move against the trap registry. Returns 'ok' or the trap names it hits."""
    d = description.lower()
    hit = []
    if "latticereflection" in d or ("geometric reflection" in d and "measure" not in d):
        hit.append("geometric-vs-kernel")
    if ("trace" in d or "tr u" in d or "2cos" in d) and "product" not in d and "character" not in d and "inner product" not in d:
        hit.append("trace-observable")
    if "one more lemma" in d or "reduced to one" in d or "last step" in d:
        hit.append("reduce-to-one-step")
    if "pin" in d and ("= e^" in d or "definition" in d):
        hit.append("tautology")
    if "commit" in d and "proof" in d:
        hit.append("dropped-commit")
    return "; ".join(dict.fromkeys(hit)) if hit else "ok — no known trap"

def frontier_status() -> str:
    """One-line status: the open rung + the correct next move."""
    return f"OPEN: {FRONTIER['open_rung']}\nNEXT: {FRONTIER['correct_next_move']}"

if __name__ == "__main__":
    print(frontier_status())
    for t in TRAPS:
        print(f"TRAP [{t['name']}]: {t['symptom']}")
