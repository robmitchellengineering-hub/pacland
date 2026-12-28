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
        "name": "polynomial-not-exponential",
        "symptom": "claiming inverse-square / polynomial drop decay R(t) ≤ C/t² (response_inverse_square) "
                   "discharges the WordDecay `small` condition D_n < ε·qⁿ, or supplies a common exponential rate.",
        "reality": "H = multiplication by E on L²((0,1), 2E dE), T = exp(−H), v = 1: R(t) ≤ 2/t² yet "
                   "spectrum H = [0,1] (gapless). D_n = ∫₀¹ 2E·e^(−nE)(1−e^(−E)) dE ~ 4/n³, and D_n/qⁿ → ∞ "
                   "with strictly positive infimum for every fixed 0<q<1 — so NO n satisfies `small` for some ε.",
        "correct_move": "inverse-square is useful spectral control but CANNOT independently give the mass gap. "
                        "Require an actual UNIFORM exponential rate K_w(s) ≤ C_w·e^(−Ms), or extinction of the "
                        "interior spectral band (q,1) (the integral of zⁿ(1−z)(z−q) over (q,1) → 0).",
    },
    {
        "name": "rebuild-spectral-machinery",
        "symptom": "re-proving a spectral-exclusion lemma (AAV converse, projection Pythagoras, transfer "
                   "deficit certificate, dropAt/three-reading ratio) when QM.PhaseGap.spectrum_of_three_readings "
                   "and QM.CosineTests.spectrum_of_boundary_readings ALREADY prove it, 0 sorry.",
        "reality": "the three-reading ratio dropAt 1 ≤ q·dropAt 0 ⟹ spectrum ⊆ [0,q]∪{1} is already kernel-checked "
                   "(a46922f4); the Gram certificate B−cA ≥ 0 is algebraically the SAME residual (q = 1−c).",
        "correct_move": "do NOT rebuild it. Reuse PhaseGap/CosineTests as the spectral endpoints; the ONLY open "
                        "work is discharging their `strict` hypothesis on the actual Wilson returns.",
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
# RECONCILED 28 Dec 2026 against the selected-Wilson architecture (a46922f4) and the OpenAI witness.
FRONTIER = {
    # THE HONEST STATE (28 Dec 2026): the mass gap is ONE estimate from done. Do not re-derive the
    # spectral machinery — it is ALREADY the three-reading inequality, 0 sorry.
    "open_rung": (
        "The SINGLE INTERACTING ESTIMATE `strict`: for the actual Wilson boundary readings R(s) supplied by "
        "YangMills.constructed (the SAME theory, coupling, observable, physical clock and continuum "
        "extraction), prove ONE q < 1 at fixed physical time τ with  R(τ) − R(2τ) ≤ q·(R(0) − R(τ))  as "
        "Hermitian forms, uniformly over the dense word-list tests. This is verbatim RECOVERY.md's "
        "'Outstanding mathematical obligation' and the algebraic twin of the return Gram certificate "
        "B − cA ≥ 0 (q = 1−c). Everything downstream (spectral exclusion) is 0-sorry."
    ),
    "proved": [
        "EXISTENCE half: YangMills.constructed (OpenAI, general G) — WilsonRegularity + Reconstruction + OPE + trace exclusions (external Lean 4.32, separate tower)",
        "SPECTRAL ENDPOINTS (0 sorry, a46922f4): QM.PhaseGap.spectrum_of_three_readings / spectrum_of_lattice_steps / spectrum_of_mean_decay; QM.CosineTests.spectrum_of_boundary_readings / spectrum_of_real_translates — the three-reading ratio `dropAt 1 ≤ q·dropAt 0` ⟹ spectrum ⊆ [0,q]∪{1}",
        "SCALAR MACHINERY (0 sorry, a46922f4): QM.WilsonEstimate (43 theorems: fold_double, coeff_second, response_second, middle_power, wide_scalar, choose_window, flat_cluster, cluster_price, neighbour_predictor, cylinder_deficit, cylinder_clock, thermal_input)",
        "GAP VALUE: casimirFund N = (N²−1)/(2N) (SU(N)); GeneralG.mass g = 1/(2·dualCoxeter g) (all G) — 0 sorry",
        "CERTIFICATE: TransferCertificateMatrix.transfer_certificate_eigenvalue_gap (L² ≥ cL ⟹ spectrum ⊆ {0}∪[c,∞)) — 0 sorry",
        "WEIGHT BRIDGE (OpenAI, 0 sorry): YM.Wilson.Bridge.bare_weight_eq_wilsonWeight + ourPlaquette_eq_price (exp(−β·price) = wilsonWeight β (Re Tr/repDim)·exp(−β))",
    ],
    "in_flight": [
        "`strict` — the three-reading ratio on the actual Wilson returns: the ONE open estimate. Candidate discharge routes: replica spectral_gap_of_margin (marked-set/weighted-row-sum), collective Γ(a) frame bound, H gap_of_ramanujan_bound + physical comparison, WilsonEstimate second-moment → first-order ratio, or the buffered Euclidean WordDecay endpoint (WordDecay.lean).",
        "The non-`strict` hypotheses of spectrum_of_boundary_readings (phase/Hilbert/transfer/test/energy identification from constructed) — transport lemmas, not estimates.",
    ],
    "correct_next_move": (
        "Do NOT rebuild the spectral exclusion machinery (it exists: PhaseGap/CosineTests, 0 sorry). Do NOT "
        "chase suN_transport/map_mul'. Discharge `strict` on the actual interacting Wilson measure: map "
        "constructed's actor/Hilbert/vacuum/energy into spectrum_of_boundary_readings, then prove "
        "R(τ) − R(2τ) ≤ q(R(0) − R(τ)) via the buffered WordDecay route (WordDecay.lean spectral endpoint) "
        "or the replica/collective/H machinery. This is the single remaining mathematical estimate."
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
    if ("aav" in d or "pythagoras" in d or "proj" in d or "re-prove" in d or "reprove" in d
            or "rebuild" in d) and ("spectral" in d or "gap" in d or "dropat" in d or "three-reading" in d):
        hit.append("rebuild-spectral-machinery")
    if ("inverse" in d and "square" in d and ("small" in d or "gap" in d or "mass" in d or "decay" in d)) \
            or ("polynomial" in d and "decay" in d and ("exponential" in d or "gap" in d or "mass" in d or "small" in d)):
        hit.append("polynomial-not-exponential")
    return "; ".join(dict.fromkeys(hit)) if hit else "ok — no known trap"

def frontier_status() -> str:
    """One-line status: the open rung + the correct next move."""
    return f"OPEN: {FRONTIER['open_rung']}\nNEXT: {FRONTIER['correct_next_move']}"

if __name__ == "__main__":
    print(frontier_status())
    for t in TRAPS:
        print(f"TRAP [{t['name']}]: {t['symptom']}")
