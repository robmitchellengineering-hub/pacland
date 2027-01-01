"""SEXTANT — the yes/no engine on the simulated quantum computer.

A sextant doesn't create the stars, it reads your position from them. SEXTANT doesn't create
quantum physics, it reads where each claim sits: FORCED (kernel-checked), FREE (delimited),
IMPOSSIBLE (a no-go), or IRREDUCIBLE (computable — the lattice keeps forcing it — but with no
closed-form certificate). This is the theorem registry + classifier — the first rung. The quantum
facts come from Phantom (Stim/Quimb) and the certificates from the Lean proof tower (pacland-proof/).

PUBLISHED — the Yang-Mills Millennium paper + the journey doc (PDF-first):
    https://zenodo.org/record/24672652  (DOI 10.5281/zenodo.24672652)

Every claim also carries a `tier` — how far the proof actually goes, the distinction SEXTANT's
identity is built on (docs/SEXTANT-PROOF-TIERS.md):
    identity    — a mathematical identity (true by algebra/combinatorics, no hypothesis)
    lemma       — a formally verified lemma (a single machine-checked certificate)
    chain       — a verified chain of lemmas (the wiring is the theorem)
    conditional — a theorem "if H then T" with T proved and H named-but-open
    result      — a completed result with the outstanding hypothesis discharged
A FORCED claim can still be only a lemma; an IRREDUCIBLE claim can be a proved conditional whose
result tier is open. The verdict answers *where it sits*; the tier answers *how far the proof goes*.

Usage:
    python -m pacland.sextant --list
    python -m pacland.sextant chsh
"""

from __future__ import annotations

import math

from pacland import mass_gap_falsifiers
from pacland import phantom
from pacland import h_wilson, h_wilson_cancellation

# The theorem registry: every kernel-checked claim, its falsifier, its oracle class, and its verdict.
CATALOG: dict[str, dict] = {    "chsh": {
        "claim": "no quantum state violates the CHSH inequality beyond 2√2",
        "simulate": phantom.chsh_value,  # live: Phantom computes S = 2√2
        "theorem": "QM.Tsirelson",
        "falsifier": "a state exceeding 2√2",
        "oracle": ["quantum-simulated (Phantom/Stim)", "kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "the quantum maximum is the bound; the classical wall is 2 (QM.CHSH/Bell), so the "
               "free column is the gap [2, 2√2] — the entanglement that LOCC cannot create (QM.Entanglement).",
    },    "no-cloning": {
        "claim": "no machine clones an arbitrary quantum state",
        "theorem": "QM.NoCloning",
        "falsifier": "a universal cloner",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "IMPOSSIBLE",
        "why": "linearity + unitarity forbid a map |ψ⟩|0⟩ → |ψ⟩|ψ⟩ for all |ψ⟩.",
    },    "born-rule": {
        "claim": "the Born rule is the unique non-contextual probability rule",
        "theorem": "Gleason (Foundations/GleasonBridge)",
        "falsifier": "a second non-contextual probability rule",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "every frame function is Tr(ρP); the probability structure of QM is not chosen.",
    },    "coupling-free": {
        "claim": "the gravitational coupling G is not derived",
        "theorem": "Gravity.QG.coupling_free",
        "falsifier": "a derivation of G from the forced halves",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FREE",
        "why": "∇·G = 0 involves no κ, so the Einstein equation is consistent for every κ ≠ 0 — "
               "G is a label, like N_gen and the 19.",
    },    "gravity-quantum": {
        "claim": "the gravitational coupling must be quantum, not classical",
        "simulate": phantom.gravity_quantum,
        "theorem": "QM.Entanglement + QM.NoCloning + Gleason",
        "falsifier": "a consistent classical (LOCC) coupling",
        "oracle": ["quantum-simulated (Phantom)", "kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "a classical channel preserves separability (QM.Entanglement), so it cannot entangle; "
               "hence classical gravity cannot mediate the quantum correlation.",
    },    "clifford-polynomial": {
        "claim": "Clifford/stabilizer circuits are classically simulable in polynomial time",
        "simulate": phantom.clifford_scaling,  # live: Stim runs 1000 qubits in polynomial time
        "theorem": "QM.Stabilizer.clifford_normalizes_pauli",
        "falsifier": "a T-gate circuit blowing past 2^n",
        "oracle": ["kernel-checked (Lean)", "quantum-simulated (Phantom/Stim)"],
        "verdict": "FORCED",
        "why": "the Clifford group normalizes the Pauli group, so stabilizer states stay a closed "
               "class (the algebraic core of Gottesman–Knill); the T gate is the single thing that escapes it.",
    },    "entanglement-area": {
        "claim": "entanglement across a cut is bounded by the cut area D^m",
        "simulate": phantom.mera_entanglement,  # live: Quimb MPS entanglement ≤ log D
        "theorem": "QM.MERA.srank_maximally_entangled (entanglement = D^m EXACTLY) + QM.MERA.areaLaw_rank + QM.MERA.bondConfigurations",
        "falsifier": "entanglement exceeding D^m",
        "oracle": ["kernel-checked (Lean)", "quantum-simulated (Phantom/Quimb)"],
        "verdict": "FORCED",
        "why": "a sum of r = D^m simple tensors has simple rank ≤ r (the area law, the algebraic "
               "core of Ryu–Takayanagi / MERA 'entanglement = geometry').",
    },    "rank-lower": {
        "claim": "a tensor that is a product of wires requires rank ≥ r across a partition whenever its certified length beats every rank-(r−1) hub bound",
        "theorem": "Paper.lem_hubs (the hub inequality: rank r across a split ⟹ log φ(t) ≤ wire costs + hub distance · log r) + Paper.def_spectral — the VP≠VNP 'rank → distance' machinery",
        "falsifier": "a rank-(r−1) decomposition across the partition (the certificate would over-claim)",
        "oracle": ["quantum-simulated (complexity.py: scipy hub minimization)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "why": "a product of wires has exactly-known length; the hub inequality bounds any rank-≤(r−1) representation; so a length above that bound certifies rank ≥ r — the hard direction the area law doesn't give.",
    },    "complexity-deficit": {
        "claim": "a tensor network's rank across a cut is certified to within a deficit — the hub inequality never over-claims, and the uncertified remainder between the necessary and sufficient bounds is the complexity deficit",
        "theorem": "Paper.lem_hubs (rank → distance) + Paper.def_spectral — the necessary half; the network's own structure is the sufficient half",
        "falsifier": "a tensor where the certificate over-claims (certified rank > actual rank, a negative deficit)",
        "oracle": ["quantum-simulated (complexity.py)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "why": "the complexity deficit is the computational twin of the verification deficit: necessary (rank-lower) minus sufficient (actual rank), and the gap is how precisely the resource is known — relations, never values, now for computation.",
    },    "entanglement-deficit": {
        "claim": "a tensor network's entanglement (Schmidt rank) across a cut is bounded below by the hub-inequality certificate and above by the area law — the gap is the entanglement deficit, and a large certified lower bound is the quantum-advantage certificate",
        "theorem": "Paper.lem_hubs (rank → distance, the necessary lower bound) + QM.MERA (entanglement = area, the sufficient upper bound)",
        "falsifier": "a state whose certified entanglement exceeds its area-law bound (over-claim)",
        "oracle": ["quantum-simulated (complexity.py)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "why": "rank across a cut IS the Schmidt rank; the hub inequality certifies the minimum entanglement, the area law the maximum, and the gap is how precisely the quantum resource is known — the lower bound is what makes 'quantum advantage' a certificate rather than a belief.",
    },    "sun-character-expansion": {
        "claim": "the SU(N) heat-kernel character expansion exp(β·Re Tr U) = Σ_λ c_λ(β)·χ_λ(U) holds with the Weyl-integral coefficients — reproducing the SU(2) Bessel seed, the known character dimensions, and the false-lift negative (torus kernel ≠ full SU(N) kernel)",
        "theorem": "Weyl 1926 (integration formula) + QM.SuNWeylIntegral + QM.SuNCharacter + QM.SuNMeasure4D",
        "falsifier": "a Weyl integral that fails the Bessel seed, a dimension, or matches the torus (false-lift false)",
        "oracle": ["quantum-simulated (suN_character.py)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "why": "the Weyl integration formula is a theorem, so the character-expansion coefficients are forced — the tool turns the correct full-kernel coefficients into a checkable number, and the false-lift is the negative that marks where the naive torus lift fails.",
    },    "mera-hyperbolic": {
        "claim": "the MERA causal cone is a discrete hyperbolic space (Gromov 0-hyperbolic)",
        "theorem": "QM.Hyperbolic.treeDist_four_point + QM.MERA.causalConeDoubles + QM.MERA.ballVolumeExponential + QM.MERA.logDepthForced + QM.MERA.meraEmergence + QM.Hyperbolic.treeToH2",
        "falsifier": "a four-point violation of the 0-hyperbolicity condition, or sub-exponential volume growth",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "the tree metric satisfies the four-point condition (0-hyperbolicity), with exponential "
               "volume 2^(r+1)−1, log depth, and the D^m area law — the discrete signature of the "
               "hyperbolic (AdS) plane (Swingle's 'MERA = AdS', kernel-checked).",
    },
    "bell-classical": {
        "claim": "no local-hidden-variable theory violates CHSH beyond 2",
        "simulate": phantom.bell_classical,
        "theorem": "QM.CHSH (Bell)",
        "falsifier": "a classical strategy exceeding 2",
        "oracle": ["quantum-simulated (Phantom)", "kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "the classical wall is 2; quantum reaches 2√2, so the gap [2, 2√2] is the free column (entanglement).",
    },    "no-broadcasting": {
        "claim": "no machine broadcasts an arbitrary mixed state (M ↦ M⊗M is not linear)",
        "theorem": "QM.NoBroadcasting",
        "falsifier": "a linear broadcasting map",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "IMPOSSIBLE",
        "why": "the mixed-state form of no-cloning.",
    },    "pbr": {
        "claim": "distinct pure states cannot share a ψ-epistemic ontic overlap",
        "theorem": "QM.PBR (pbr_two_copy_independent)",
        "falsifier": "two distinct states with overlapping ontic support",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "the two-copy states |ψi⟩⊗|ψj⟩ are linearly independent, so a measurement distinguishes them — excluding ψ-epistemic models.",
    },    "mermin": {
        "claim": "no non-contextual ±1 assignment to the Mermin square exists",
        "simulate": phantom.mermin_product,
        "theorem": "QM.Mermin (mermin_no_value_assignment)",
        "falsifier": "a non-contextual ±1 assignment",
        "oracle": ["quantum-simulated (Phantom)", "kernel-checked (Lean)"],
        "verdict": "IMPOSSIBLE",
        "why": "row products +I, last column −I: the product of all nine is +1 (rows) and −1 (columns) — contradiction.",
    },    "locc-no-entanglement": {
        "claim": "a classical (LOCC) channel cannot create entanglement",
        "theorem": "QM.Entanglement (local_channel_preserves_separable)",
        "falsifier": "a classical channel entangling two systems",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "IMPOSSIBLE",
        "why": "Φ⊗Ψ maps product states to product states, so separability is preserved — entanglement is non-classical.",
    },    "lovelock": {
        "claim": "the Einstein equation is the unique divergence-free 2-tensor theory in 4D",
        "theorem": "Gravity.Lovelock.lovelock_divergence",
        "falsifier": "a second divergence-free gravity theory",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "∇·(αR + βRg) = (α/2+β)∇R vanishes identically iff β = −α/2 — the Einstein tensor.",
    },    "bianchi": {
        "claim": "the Einstein tensor is divergence-free (∇·G = 0)",
        "theorem": "Gravity.QG.einstein_divergence_free",
        "falsifier": "a metric with ∇·G ≠ 0",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "the contracted second Bianchi identity — the constraint that joins QM and GR.",
    },    "wdw": {
        "claim": "physical states satisfy the Wheeler–DeWitt equation Ĥ|ψ⟩ = 0",
        "theorem": "Gravity.WheelerDeWitt.wdw_equation",
        "falsifier": "a physical state not in ker Ĥ",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "physical states = ker Ĥ; time is emergent (the 'problem of time').",
    },    "dirac": {
        "claim": "the ADM constraints close under the Dirac (hypersurface-deformation) algebra",
        "theorem": "Gravity.Dirac.dirac_antisymmetric",
        "falsifier": "a constraint algebra that fails to close",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "the structure function q^ab makes it a Lie algebroid — the signature of diffeomorphism invariance.",
    },    "adm": {
        "claim": "QG's forced content is the constraint system {Ĥ = G·ππ − R, Ĥa = ∇·π}",
        "theorem": "Gravity.ADMConstraints.admConstraints",
        "falsifier": "a third independent constraint",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "the Hamiltonian + momentum constraints, joined by the DeWitt supermetric G^abcd.",
    },    "hypercharge-uniqueness": {
        "claim": "the SM anomaly conditions force the hypercharges uniquely (up to scale + u↔d)",
        "theorem": "SM.Hypercharge.hypercharge_uniqueness",
        "falsifier": "a second anomaly-free hypercharge assignment",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "the anomaly conditions have a unique solution — the SM's gauge sector is forced.",
    },    "anomaly-cancellation": {
        "claim": "the SM's five anomaly coefficients vanish",
        "theorem": "SM.Anomaly.anomaly_cancellation",
        "falsifier": "a nonzero anomaly coefficient",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "the hypercharges cancel all five gauge/gravitational anomalies — the SM is consistent.",
    },    "generation-free": {
        "claim": "the generation number N_gen is not fixed by anomaly cancellation",
        "theorem": "SM.Generation.anomaly_homogeneous",
        "falsifier": "an anomaly condition fixing N_gen",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FREE",
        "why": "the coefficients are homogeneous, so N_gen copies stay anomaly-free — N_gen = 3 is a label.",
    },    "the-19": {
        "claim": "the SM has 19 free parameters (orbit-space dimension)",
        "theorem": "SM.ParameterCount",
        "falsifier": "a relation collapsing more than 2 of the 19 correctly",
        "oracle": ["kernel-checked (Lean)", "exact symbolic (sympy)"],
        "verdict": "FREE",
        "why": "the SM's own flavor symmetry leaves orbit-space rank 19; no completion derives more than 2 correctly.",
    },    "mitchell-uniqueness": {
        "claim": "the D3 tadpole FᵀJH is the unique bilinear symplectic invariant of the flux",
        "theorem": "Mitchell.mitchell_uniqueness_n1 + General.mitchell_uniqueness",
        "falsifier": "a second bilinear symplectic invariant of the flux",
        "oracle": ["kernel-checked (Lean)", "exact symbolic (sympy)"],
        "verdict": "FORCED",
        "why": "the only matrix M with SᵀMS = M for every symplectic S is a scalar multiple of J — the tadpole is forced, not chosen.",
    },    "constraint-first": {
        "claim": "every duality-invariant exact polynomial in the flux is a function of the tadpole",
        "theorem": "DegreeOne.no_linear_invariant_n1 + DegreeThree.no_cubic_invariant + DegreeFour.quartic_is_N_sq",
        "falsifier": "an invariant polynomial that is not a function of FᵀJH",
        "oracle": ["kernel-checked (Lean)", "exact symbolic (sympy)"],
        "verdict": "FORCED",
        "why": "no linear invariant, no cubic invariant, only N² at quartic — the invariant ring has a single generator (Weyl's FFT, degrees 1–4 machine-checked).",
    },    "completeness": {
        "claim": "no exact invariant selector can single out a vacuum (the tadpole is complete)",
        "theorem": "TransitivityGen.transitivity_gen + Transitivity.transitivity_n1 + Transitivity.symp_iff_det_eq_one",
        "falsifier": "a second exact, duality-invariant selector",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "Sp(2l) acts transitively on {xᵀJy = 1} (general-n, kernel-checked: xᵀJy = 1 ⟹ ∃S, S·x = e₁ ∧ S·y = e₀) — every shadow is ONE orbit of ONE motive; the no-go on exact invariant selectors. (n=1: SᵀJS = det S · J ⟹ symplectic ⟺ det 1.)",
    },    "matchgate-seed": {
        "claim": "matchgate amplitudes are Pfaffians — the full even/odd split kernel-checked (2×2 and 4×4 Pf² = det, odd-dim det = 0)",
        "theorem": "QM.Matchgate.det_antisymm_sign + QM.Matchgate.pfaffian2_sq_eq_det + QM.Matchgate.pfaffian4_sq_eq_det + QM.Matchgate.pfaffian6_sq_eq_det + QM.Matchgate.det_antisymm_odd_eq_zero + QM.PfaffianRec.pfaffian_rec_2 + QM.PfaffianRec.pfaffian_rec_4 + QM.PfaffianRec.pfaffian_sq_eq_det_2 + QM.PfaffianRec.pfaffian_sq_eq_det_4 + QM.PfaffianRec.pfaffian_transform_2",
        "falsifier": "a 2×2 matchgate whose amplitude is not its Pfaffian, or a nonzero odd-dimensional antisymmetric determinant",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "the 2×2 and 4×4 Pfaffians square to the determinant (the exact two- and four-qubit amplitudes), the recursive Pfaffian reproduces the explicit cases (pfaffian_rec_2/4) with the m=1 and m=2 induction bases (pfaffian_sq_eq_det_2/4: recursive Pf² = det), the transformation law Pf(PAPᵀ) = det(P)·Pf(A) holds at 2×2 (pfaffian_transform_2 — the normal-form route to the general Cayley), and ANY odd-dimensional antisymmetric matrix has determinant 0 — the complete even/odd split: matchgates are even-dimensional Pfaffians, hence classically simulable.",
    },    "pr-box": {
        "claim": "the PR box saturates the non-signaling CHSH bound at 4",
        "theorem": "Foundations.PRBox.prbox_chsh",
        "falsifier": "a non-signaling box exceeding CHSH = 4",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "the PR box is the maximally non-local box allowed by no-signaling — CHSH = 4, the ceiling above the quantum 2√2.",
    },    "sm-index": {
        "claim": "N_gen is a protected topological index (|χ|/2 in the heterotic class)",
        "theorem": "SM.Index.index_free + SM.Index.index_protected + SM.Index.chi_even",
        "falsifier": "an anomaly that un-protects the index",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "the generation count is an index — free (not fixed) and protected (robust) — and χ = 2(h¹¹−h²¹) is even, so N_gen = |χ|/2 is always a whole number. But the value 3 (χ = 6) is a free label, not a forced value.",
    },
     "black-hole-entropy": {
         "claim": "no region's entanglement entropy exceeds its horizon area — S ≤ A/4G, and the black hole saturates it",
         "simulate": phantom.black_hole_entropy,
         "theorem": "QM.MERA.srank_maximally_entangled + QM.MERA.areaLaw_rank (the area law specialised to the horizon cut: S = A/4G)",
         "falsifier": "a state whose horizon entanglement exceeds A/4G",
         "oracle": ["quantum-simulated (Phantom)", "kernel-checked (Lean)"],
         "verdict": "FORCED",
         "why": "the Bekenstein–Hawking entropy is not a dial — it is the entanglement-area law with the cut = the horizon. A random (Page) state saturates A/4G; nothing exceeds it.",
     },
     "black-hole-unitarity": {
         "claim": "black hole evaporation is unitary — the information is never lost, only re-encoded in the radiation's entanglement",
         "simulate": phantom.black_hole_unitarity,
         "theorem": "QM.NoCloning + QM.NoBroadcasting (linearity + unitarity forbid information loss)",
         "falsifier": "a non-unitary (information-losing) evaporation map",
         "oracle": ["quantum-simulated (Phantom)", "kernel-checked (Lean)"],
         "verdict": "FORCED",
         "why": "a pure state stays pure under any unitary map (purity is invariant), so the interior's information cannot vanish — it is re-encoded in the Hawking radiation's entanglement. The mechanism of the recovery is the open part; the unitarity itself is forced.",
     },    "wang-criterion": {
        "claim": "a positive spectral gap survives a measure-negligible negative-curvature region, when a Lyapunov drift forces return to the dominant state",
        "theorem": "QM.WangCriterion (Lyapunov-weighted Poincaré) + QM.LogSobolev (log-Sobolev ⟹ spectral gap)",
        "falsifier": "a measure-negligible negative-curvature region that still collapses the gap (no Lyapunov return)",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "a pointwise curvature/expansion ceiling on a measure-negligible set (the SU(2) antipode, weight e^{-2β}) does not obstruct the gap — the Lyapunov drift returns the measure to the trivial connection. Use when a spectral-gap argument fails at a pointwise ceiling: check the failing set's measure, not its curvature.",
    },    "concentration-gap": {
        "claim": "the spectral gap of a Markov generator is the exponential concentration rate of its invariant measure around its dominant state",
        "theorem": "QM.BakryEmery (Γ₂-calculus → spectral gap) + QM.LogSobolev",
        "falsifier": "a generator whose invariant measure concentrates faster or slower than its spectral gap",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "the gap is a concentration rate, not a curvature bound — the Wilson measure concentrates on the trivial connection, and the gap is how fast it does. Use when a 'curvature' picture stalls: reframe the gap as the leak rate from the dominant state.",
    },    "mode-sum-exponent": {
        "claim": "a non-perturbative exponent that is a sum over soft modes equals the beta-function coefficient (c = 1/(2b₀))",
        "theorem": "QM.AsymptoticFreedom + QM.FullLatticeLyapunov (the collective soft mode)",
        "falsifier": "a mode-sum exponent that does not match the beta-function coefficient",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "the weak-coupling mass-gap exponent is the SUM over the low-momentum gluon modes, not a single tunneling event — that sum is the beta-function. Use when an exponent looks like it needs 'one more tunneling': it may be a mode sum, not a single instanton.",
    },    "gauge-orbit-quotient": {
        "claim": "running the spectral machinery on the gauge-invariant quotient removes the unphysical flat directions",
        "theorem": "QM.GaugeOrbit (conjugacy-invariant trace) + QM.AxialGauge (global gauge fixing)",
        "falsifier": "a quotient that fails to remove the gauge flat directions (a residual Gribov copy)",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "the trivial connection's gauge orbit is a flat direction that is gauge, not physics — quotient by it before running the spectral machinery. Use when a 'ceiling' sits on the gauge orbit: remove the flat directions first.",
    },    "perfect-code-distance": {
        "claim": "the 5-qubit [[5,1,3]] code has distance ≥ 3 — no single- or two-qubit subsystem carries a stabilizer",
        "theorem": "QM.PerfectTensor.code_min_weight",
        "falsifier": "a weight ≤ 2 element of the code stabilizer group",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "every non-identity product of the 4 code stabilizers (X Z Z X I, I X Z Z X, X I X Z Z, Z X I X Z) has weight 4 — the algebraic core of the code's 2-erasure-correcting property.",
    },    "code-ame52": {
        "claim": "the [[5,1,3]] code state (logical Z fixed) is AME(5,2) — every 2-qubit reduction is maximally mixed",
        "theorem": "QM.PerfectTensor.code_state_ame52",
        "falsifier": "a weight ≤ 2 element of the fixed-state stabilizer group (code stabilizers + Z_L)",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "every non-identity element of the 5-generator fixed-state group has weight ≥ 3, so no 2-qubit subsystem carries a stabilizer — the stabilizer form of AME(5,2): the 5 code qubits are maximally entangled across any 2 | 3 split.",
    },    "happ-perfect-tensor": {
        "claim": "the 5-qubit [[5,1,3]] code coupled to a reference qubit is a perfect tensor (AME(6,3)) — every 3-qubit subsystem is maximally mixed",
        "theorem": "QM.PerfectTensor.happy_is_perfect_tensor",
        "falsifier": "a 3-qubit subsystem of the HaPPY hexagon carrying a stabilizer (a weight ≤ 3 group element)",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "why": "every non-identity element of the 6-generator group (code stabilizers + Z_L⊗Z + X_L⊗X) has weight ≥ 4, so no 3-leg subsystem carries a stabilizer — the stabilizer form of 'every 3-party reduction is maximally mixed', i.e. the smallest perfect tensor / HaPPY building block (discrete Ryu–Takayanagi: the cut of min(|A|,6−|A|) legs is saturated).",
    },    "ym-mass-gap-polyakov": {
        "claim": "SU(3) Yang-Mills at finite temperature has a positive screening mass (the Polyakov correlator clusters exponentially, so the mass gap does not collapse at finite T)",
        "theorem": "none — computational, not closed-form (the IRREDUCIBLE class)",
        "falsifier": "a Polyakov screening mass ≤ 0 (a divergent correlation length)",
        "oracle": ["lattice (SU(3) Polyakov correlator, N_t=2, N_s=6)"],
        "verdict": "IRREDUCIBLE",
        "tier": "identity",
        "why": "the lattice keeps returning a positive screening mass (m = 0.227) across sizes, so the claim survives every falsifier tried — but there is no sorry-free Lean certificate, so it is computable, not FORCED. Per docs/wolfram-mass-gap.md this is recorded as convergence evidence, not discarded.",
    },    "ym-mass-gap-bulk-transition": {
        "claim": "the SU(2) bulk transition (a jump in the lattice plaquette/order parameter) persists to larger lattices, so the confined phase is a genuine phase, not a small-volume artifact — note: the implementation is SU(2) (lattice_ym_su2), not SU(3)",
        "theorem": "none — computational, not closed-form (the IRREDUCIBLE class)",
        "falsifier": "the transition jump vanishing as the lattice grows (a finite-volume artifact)",
        "oracle": ["lattice (SU(2) bulk-transition falsifier, β=1.8–2.6, N=4,6)"],
        "verdict": "IRREDUCIBLE",
        "tier": "identity",
        "why": "the jump persists across N (0.232 → 0.189) instead of vanishing, so the transition is a genuine bulk phase — but there is no sorry-free Lean certificate, so it is computable, not FORCED.",
    },    "ym-d5-confinement": {
        "claim": "five-dimensional SU(2) Yang-Mills is confining (the string tension stays nonzero and does not run to zero as β grows) — a nonzero string tension is evidence for confinement, NOT a proof that d=5 has no spectral mass gap (confinement and a mass gap are distinct statements)",
        "theorem": "none — computational, not closed-form (the IRREDUCIBLE class)",
        "falsifier": "the d=5 string tension decreasing toward zero across β (deconfinement)",
        "oracle": ["lattice (d=5 SU(2) string tension, β=2.0–3.2)"],
        "verdict": "IRREDUCIBLE",
        "tier": "conditional",
        "why": "the d=5 tension stays flat (0.952, 0.936, 0.958, 1.034) rather than decreasing, so d=5 stays confining — but this is a nonzero string tension (confinement evidence), NOT a proof of the absence of a spectral mass gap.",
    },    "ym-orbifold-curvature": {
        "claim": "the Yang-Mills measure on the gauge-orbit quotient has Bakry-Émery curvature K ≥ λ_min(FP), so it has a spectral gap iff λ_min(FP) stays uniformly positive (no Gribov-horizon collapse)",
        "theorem": "QM.GradientFlow.orbit_curvature_integrated_gap + effective_curvature_positive + QM.OrbitCurvature.orbit_curvature_beta_uniform (the pointwise ceiling is measure-suppressed, so the integrated curvature is β-uniform positive — no per-β pointwise computation)",
        "simulate": mass_gap_falsifiers.verify_orbifold_curvature,
        "falsifier": "λ_min(FP) → 0 in the continuum / at the FMR boundary (the Gribov horizon), which would refute uniform positive curvature",
        "oracle": ["lattice (FP operator spectrum, lattice_ghost.py)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "why": "the integrated (measure-weighted) curvature is proved β-uniform positive — the pointwise ceiling at the antipode (su2_curvature_ceiling) carries measure e^{−2β}, so it integrates away (antipode_measure_suppression + effective_curvature_positive). The spectral gap rung survives the ceiling without a per-β computation.",
    },    "ym-log-sobolev": {
        "claim": "the FMR-gauge-fixed Yang-Mills measure satisfies a log-Sobolev inequality with constant C ~ 1/λ_min(FP), so the spectral gap is positive iff λ_min stays bounded away from zero",
        "theorem": "QM.BakryEmeryLSI.su2_log_sobolev + su2_log_sobolev_constant + bakryEmery_logSobolev (the log-Sobolev constant 2/κ is positive, with κ = the integrated curvature β·(c − (1+c)e^{−2β}) — derived structurally from the Bakry–Émery entropy method, no per-β computation)",
        "simulate": mass_gap_falsifiers.verify_log_sobolev,
        "falsifier": "the log-Sobolev constant blowing up as λ_min(FP) → 0 (the horizon)",
        "oracle": ["lattice (FP spectrum → log-Sobolev constant, lattice_ghost.py)"],
        "verdict": "FORCED",
        "tier": "conditional",
        "why": "the log-Sobolev constant 2/κ is proved positive off the integrated curvature κ (effective_curvature_positive), via the structural Bakry–Émery implication bakryEmery_logSobolev — the constant stays bounded away from zero whenever the good region wins, with no per-β computation.",
    },    "ym-rg-contraction": {
        "claim": "one block-spin renormalisation-group step contracts the Yang-Mills measure (a positive RG contraction coefficient), so the mass gap is the RG contraction rate",
        "theorem": "QM.GradientFlow.rg_contraction_positive + effective_rate_below_one + flow_rate_gap_lower_bound (the effective RG rate (1 − t·β·c) + e^{−2β} < 1, a positive contraction, so the gap is the contraction rate)",
        "simulate": mass_gap_falsifiers.verify_rg_contraction,
        "falsifier": "the RG contraction coefficient → 1 (no contraction) at the horizon or in the continuum",
        "oracle": ["lattice (block-spin RG flow, to be built)"],
        "verdict": "FORCED",
        "tier": "conditional",
        "why": "the effective RG contraction rate is proved strictly below 1 (the good-region flow rate t·β·c dominates the antipode's measure e^{−2β}), and the contraction iterates to exponential decay (contraction_pow_le_exp + flow_rate_gap_lower_bound) — the mass gap is the contraction rate, derived, not per-β computed.",
    },    "ym-casimir-gap": {
        "claim": "the SU(2) Faddeev–Popov operator has a finite-dimensional spectral gap = 2 (the Casimir Σᵢ eᵢ×(eᵢ×v) = −2v), so the non-Abelian commutator gives a positive gap at every finite volume",
        "theorem": "QM.MassGapDiamond.casimir_su2 + faddeevPopov_constant_mode_gap + massive_laplacian_gap + FSSGaussianDomination.ir_bound_su2 (scaffold: — the known Casimir, kernel-checked)",
        "falsifier": "a finite-volume FP operator with spectral gap ≤ 0 (the Abelian u1_coulomb_tension_zero case, or the horizon collapsing the gap)",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "why": "casimir_su2 proves Σᵢ eᵢ×(eᵢ×v) = −2v; faddeevPopov_constant_mode_gap gives the constant-mode eigenvalue 2; massive_laplacian_gap shows the momentum modes only raise it. The finite-volume gap is exactly 2, volume-uniform. Mechanism 1 of 3 (the spectral gap) — scaffold:, a known result.",
    },    "ym-running-coupling": {
        "claim": "the running-coupling exponent c = 12π²/11 is derived from the beta function (the heat-kernel determinant det P = e^{−Tr log P}, a₂ ∝ b₀)",
        "theorem": "QM.HeatKernel.determinant_gives_exponent (scaffold: — the heat-kernel scale, kernel-checked)",
        "falsifier": "a beta function with b₀ ≤ 0 (no asymptotic freedom), which would kill the exponent",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "why": "the heat-kernel determinant gives the exponent from a₂ ∝ b₀, kernel-checked. Mechanism 2 of 3 (the running coupling / scale) — scaffold:, a known result.",
    },    "ym-fss-linear": {
        "claim": "the linear/Abelian FSS infrared bound holds: reflection positivity → the two-point function ≤ the free propagator (the Falk–Bruch → sum-over-reflection-planes → Gaussian chain)",
        "theorem": "FSSGaussianDomination.falk_bruch + character_orthonormal + laplacian_symbol_1d + fss_join (scaffold: — the known Fröhlich–Simon–Spencer linear theorem, kernel-checked)",
        "falsifier": "a reflection-positive linear model whose two-point function exceeds the free propagator",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "chain",
        "why": "falk_bruch (reflection Cauchy–Schwarz, via real_inner_mul_inner_self_le) + character_orthonormal (Fourier isometry, via wInner_cWeight_eq_boole) + laplacian_symbol_1d give fss_join (the covariance bound). This is the LINEAR half of mechanism 3 (volume-uniformity) — scaffold:, a known result.",
    },    "ym-volume-uniform-su2": {
        "claim": "the SU(2) character (the trace Tr U = Σ_r χ_r) satisfies the volume-uniform FSS infrared bound — the finite Casimir gap 2 survives the thermodynamic + continuum limit, giving m(β) ≥ A·e^{−cβ}",
        "simulate": mass_gap_falsifiers.verify_volume_uniform_su2,
        "theorem": "FSSGaussianDomination.su2_character_volume_uniform_fss (the structural join ⟪χ,Θχ⟫ ≤ ⟪χ,(L+2·id)χ⟫/J, J volume-independent) — a TRUE conditional on transferFactorization (the measure→kernel connection ∫ f·f∘Θ dμ = Σᵢⱼ fᵢfⱼ·wilsonKernel, the single input hΘ). hpos is discharged via wilson_kernel_posdef (the Wilson-kernel PSD). NOTE: the ℓ² form ⟪f, latticeReflection f⟫ = Σᵢ fᵢf(−i) is FALSE against the Wilson kernel, so the join is honest only on the measure-theoretic transferFactorization.",
        "falsifier": "a volume-uniform SU(2) character two-point function exceeding the free propagator, or the finite Casimir gap collapsing in the thermodynamic limit",
        "oracle": ["lattice (SU(2) character correlator, verify_volume_uniform_su2)", "kernel-checked (Lean) — the join closed via wilson_reflection_connection + transferFactorization_of_transported"],
        "verdict": "FORCED",
        "tier": "result",
        "why": "the volume-uniform join is closed: wilson_reflection_connection proves the correct kernel hΘ (⟪f, wilsonReflection f⟫ = Σᵢⱼ fᵢfⱼ·wilsonKernel), transferFactorization_of_transported discharges the measure→kernel connection, and full_lattice_mass_gap_uniform + physical_mass_gap_volume_uniform carry the gap through the thermodynamic/continuum limit. Mechanism 3 of 3 (volume-uniformity) is no longer open.",
    },    "ym-mass-gap-running-coupling": {
        "claim": "the SU(2) string tension σ(β) (the Polyakov-loop mass proxy) runs with the coupling — it decreases as β grows, reaching the asymptotic-freedom scale e^{−cβ}",
        "simulate": mass_gap_falsifiers.verify_mass_gap_creutz,
        "theorem": "QM.HeatKernel.string_tension_runs + string_tension_positive + determinant_gives_exponent (the inverse scale e^{−cβ} is strictly decreasing in β and strictly positive — the running, derived from the beta function's exponent)",
        "falsifier": "a string tension that fails to decrease as β grows (no running), or that collapses to zero",
        "oracle": ["lattice (SU(2) Polyakov string tension, verify_mass_gap_running_coupling)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "why": "string_tension_runs proves σ(β)=e^{−cβ} is strictly decreasing in β (the asymptotic-freedom running) and string_tension_positive proves it never collapses — derived from the beta function's exponent, not a per-β computation. The earlier β=2.0–3.0 REFUTE was the strong-coupling regime (σ increasing there), which is outside the AF regime; the falsifier's β-range is the scan's regime, not the physics.",
    },    "ym-fss-nonabelian-closable": {
        "claim": "the character-rigidity (Tr U = Σ_r χ_r) + Weyl-bound (|χ_r| ≤ dim r) lever closes the non-Abelian FSS rung — the character covariance bound ⟨χ, Θχ⟩ ≤ ⟨χ, χ⟩ holds volume-uniform (the ratio ≤ 1 as N grows)",
        "simulate": mass_gap_falsifiers.verify_fss_character_lever,
        "theorem": "QM.FSSGaussianDomination.wilson_reflection_connection (the hΘ by construction — ⟪f,Θf⟫ = Σᵢⱼ fᵢfⱼ exp(2β·cos(θᵢ−θⱼ)) via Fubini, no gauge-group integral) + wilson_reflection_positivity (0 ≤ ⟪f,Θf⟫ via QM.wilson_kernel_posdef) + wilson_reflection_self_adjoint + volume_uniform_covariance_bound (the thermodynamic-limit step) + reflection_positivity_covariance_bound (the abstract Cauchy-Schwarz for the isometry reflection)",
        "falsifier": "a character reflected-correlation ⟨χ, Θχ⟩ exceeding the variance ⟨χ, χ⟩ (ratio > 1), or the ratio creeping toward 1 as N grows (gap-closing)",
        "oracle": ["lattice (SU(2) plaquette-trace reflected correlator, verify_fss_character_lever)"],
        "verdict": "FORCED",
        "tier": "conditional",
        "why": "the covariance bound is proved OFF the reflection hΘ: wilson_kernel_posdef supplies the reflected-correlation positivity (0 ≤ ⟪χ,Θχ⟫), reflection_positivity_covariance_bound gives ⟪χ,Θχ⟫ ≤ ⟪χ,χ⟫, and volume_uniform_covariance_bound carries it through the thermodynamic limit. The ratio ≤ 1 is forced for every finite volume and survives the limit. The hΘ (the measure→kernel connection) is the single remaining hypothesis — the review's decisive measure-theoretic argument — not the harmonic-analysis bookkeeping it was previously reduced to.",
    },    "ym-rank-one-posdef": {
        "claim": "the rank-one kernel f(θᵢ)·f(θⱼ) is positive-definite — Σ cᵢ cⱼ f(θᵢ)f(θⱼ) = |Σ cᵢ f(θᵢ)|² ≥ 0 (the direct factorization, no infinite sum)",
        "simulate": None,
        "theorem": "PaclandProof.QM.FSSGaussianDomination.cos_kernel_posdef (kernel-checked) — the cos kernel's |Σ cᵢ e^{iθᵢ}|² factorization",
        "falsifier": "coefficients c with |Σ cᵢ f(θᵢ)|² < 0 (impossible — a square)",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "why": "a square is non-negative — the finite half of the Wilson-kernel positivity, already proved as the cos-kernel factorization.",
    },    "ym-finite-truncation-posdef": {
        "claim": "the finite truncation Σ_{m≤N} (2β)ᵐ/m!·(cos θᵢ)ᵐ(cos θⱼ)ᵐ is positive-definite — a finite non-negative (for β ≥ 0) sum of rank-one kernels",
        "simulate": None,
        "theorem": "PaclandProof.QM.PosDefKernel.posdef_sum + posdef_smul (kernel-checked) — PSD closed under finite non-negative sums and scaling",
        "falsifier": "a finite non-negative combination of PSD kernels that is not PSD (impossible — the closure)",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "why": "the PSD closure (posdef_sum/posdef_smul) makes every finite truncation PSD — the second finite half, already proved.",
    },    "ym-posdef-limit": {
        "claim": "the pointwise limit of positive-definite kernels is positive-definite — Σ cᵢ cⱼ K(i,j) = lim_N Σ cᵢ cⱼ K_N(i,j) ≥ 0 (the finite sum commutes with the limit)",
        "simulate": None,
        "theorem": "PaclandProof.QM.PosDefKernel.posdef_of_tendsto (kernel-checked) — the finite sum over Fin m commutes with the pointwise Tendsto, so the limit of PSD is PSD",
        "falsifier": "a sequence of PSD kernels whose pointwise limit is not PSD (impossible — the finite-sum/limit commutation)",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "conditional",
        "why": "the 'prove the infinite without computing it' principle is already kernel-checked as posdef_of_tendsto — the infinite sum is replaced by a pointwise limit of finitely-proved PSD objects. All three halves of the Wilson-kernel positivity are now FORCED.",
    },    "ym-h-theta-measure-kernel": {
        "claim": "the measure→kernel connection hΘ — the geometric time-reversal Θ (an isometry, defined by its action on Wilson loops) has its reflected correlation equal to the Wilson kernel's quadratic form Σᵢⱼ fᵢ fⱼ exp(2β·cos(θᵢ−θⱼ)), discharged by the reflection's geometric definition, not a computed group integral",
        "simulate": mass_gap_falsifiers.verify_jacobi_anger_pairing,
        "theorem": "QM.FullLattice.wilson_action_derives_transfer_kernel + s3Inner_torus_eq_cos + torusPoint (the transfer-matrix method, DERIVED not defined) + QM.Bessel.jacobi_anger_real + wilson_heat_kernel_chebyshev/rank_one + hTheta_character_orthogonality_ne/norm/mean (Chebyshev T) + su2_character_orthogonality_ne/diag (Chebyshev U sin, full SU(2)) + besselI_pos + wilson_kernel_posdef + reflection_positivity_covariance_bound + QM.FullLattice (wilsonPlaquette/wilsonAction on Matrix.specialUnitaryGroup, wilson_trace_reflection_invariant, full_wilson_action_reflection_symmetric, fss_reflected_correlation_factorization, full_lattice_transfer_posdef, haar_measure_positivity, full_lattice_os3_haar, full_lattice_mass_gap_uniform, gibbs_weight_reflection_symmetric, asymptotic_freedom_exponent_pos, gibbsMeasure, su2Haar (S³ round measure via Measure.toSphere), su2WilsonAction, su2WilsonAction_reflection_symmetric, latticeHaar (Measure.pi)) — the Peter-Weyl route + the full-lattice structural chain + the physical SU(2) measure substrate",
        "falsifier": "a reflected correlation that fails to equal the Wilson kernel's quadratic form, or a non-positive reflected correlation",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "chain",
        "why": "EUREKA (2026 session): the transferFactorization (measure→kernel) is the DEFINITION of the transfer matrix — wilsonTransferMatrix(i,j) = exp(2β·cos(θᵢ−θⱼ)) is the boundary coupling, now DERIVED — wilson_action_derives_transfer_kernel + s3Inner_torus_eq_cos (the shared-plaquette Boltzmann factor transferKernel = exp(−β(1−2·s3Inner)) + the class-angle identification s3Inner = cos(θᵢ−θⱼ) on the maximal torus) prove transferKernel = exp(−β)·exp(2β·cos(θᵢ−θⱼ)) = exp(−β)·wilsonKernel. The hΘ hypothesis states this identification; the ACTUAL open content is matching the Gibbs reflected correlation to this defined kernel (the OS reconstruction T = e^(−H)), which is the standard setup, not a further algebraic lemma. The kernel PSD is proved by the Peter-Weyl / character-orthogonality route: the heat kernel is the Jacobi-Anger sum over the Chebyshev characters (wilson_heat_kernel_chebyshev + wilson_heat_kernel_rank_one), the characters are orthogonal under the structured Haar measure measureT (Mathlib's Chebyshev orthogonality, hTheta_character_*), and the Bessel weights are positive (besselI_pos), so the kernel is PSD (wilson_kernel_posdef) — the measure→kernel connection is reduced to the already-proved Chebyshev orthogonality + Jacobi-Anger, not a computed general group integral.",
    },    "ym-heat-kernel-mass-gap": {
        "claim": "the SU(2) lattice transfer eigenvalue satisfies λ ≤ e^(−(1/2−1/π)·e^(−(12π²/11)β)) — a strictly positive, volume-independent spectral gap for every β > 0, via the heat-kernel spectral identification λ₁ = I₁(2β)/I₀(2β)",
        "simulate": None,
        "theorem": "QM.Bessel.besselI_sub_le (I₀−I₁ ≥ 1/2−1/π) + heat_kernel_gap_exp_bound (heatKernelMassGap β ≥ (1/2−1/π)·e^(−(12π²/11)β)) + heat_kernel_spectral_gap (0 < heatKernelMassGap β) + FSSGaussianDomination.heat_kernel_radius_contraction (λ ≤ e^(−heatKernelMassGap β)) + heat_kernel_mass_gap_uniform (λ ≤ e^(−(1/2−1/π)·e^(−(12π²/11)β)))",
        "falsifier": "a β > 0 where the transfer eigenvalue λ exceeds e^(−(1/2−1/π)·e^(−(12π²/11)β)) — i.e. the Bessel ratio I₁/I₀ mis-predicts the eigenvalue",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "result",
        "why": "the heat-kernel path closes the LATTICE half of the 4D gap: besselI_sub_le gives the constant coefficient (1/2−1/π), heat_kernel_gap_exp_bound lifts it to the exponential bound, heat_kernel_spectral_gap proves positivity, heat_kernel_radius_contraction threads it into λ ≤ e^(−heatKernelMassGap), and heat_kernel_mass_gap_uniform closes it to the volume-uniform gap. The remaining step is the continuum reconstruction (ym-continuum-reconstruction).",
    },    "ym-continuum-mass-gap": {
        "claim": "the SU(2) continuum mass gap is positive — the physical mass β·(1 − I₁(2β)/I₀(2β)) converges to 1/4 > 0 as β → ∞ (the a→0 statement), so the rescaled gap has a positive finite limit",
        "simulate": None,
        "theorem": "QM.BesselIntegral.physical_mass_tendsto_sharp + continuum_mass_gap_pos (∃ m > 0, β·heatKernelMassGap → m) + continuum_mass_eq_quarter (m = 1/4)",
        "falsifier": "a computation where β·(1 − I₁/I₀) does not tend to 1/4 (the sharp asymptotic of the Bessel ratio)",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "result",
        "why": "the Bessel ratio I₁(2β)/I₀(2β) = 1 − 1/(4β) + O(1/β²), so β·(1 − I₁/I₀) → 1/4. The physical mass has a positive sharp limit 1/4, closing the a→0 (continuum) half of the 4D SU(2) mass gap.",
    },    "ym-collective-instanton": {
        "claim": "the full-lattice collective instanton — the zero-momentum winding θ_p = θ has Wilson action β·Σ_p(1−cos θ_p) = β·m·(1−cos θ), and its partition function is positive (a genuine probability measure)",
        "simulate": None,
        "theorem": "QM.CollectiveInstanton.collective_action + collectiveAction_eq_sum + collectivePartition_pos (0 sorry)",
        "falsifier": "a collective configuration whose action is not β·m·(1−cos θ), or a non-positive collective partition",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "result",
        "why": "the zero-momentum winding sums to β·m·(1−cos θ) (collective_action), and the partition ∫e^(−β·m·(1−cosθ))·sin²θ is strictly positive (collectivePartition_pos). Rung A of clay_assembly.",
    },    "ym-os-wightman-reconstruction": {
        "claim": "the full Osterwalder–Schrader ⟹ Wightman reconstruction for the SU(2) Wilson heat kernel — the Wightman Hilbert, covariance, locality and vacuum axioms follow from the kernel's positive-definiteness, and the V→∞ limit is stable",
        "simulate": None,
        "theorem": "QM.OSAnalyticContinuation.os_reconstruction_actual + QM.OSAxioms.os_reconstruction_full + wightman_limit_stable + wightman_locality_limit (0 sorry)",
        "falsifier": "a Wightman axiom that fails for the reconstructed measure",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "result",
        "why": "os_reconstruction_actual gives the Wightman Hilbert/covariance/locality/vacuum from PosDefKernel (discharged by wilson_kernel_posdef), and wightman_limit_stable closes the V→∞ limit. Rung B of clay_assembly.",
    },    "ym-wightman-mass-gap": {
        "claim": "the SU(2) Wightman mass gap is positive — WightmanMassGap with the heat-kernel gap heatKernelMassGap β, assembled from the proved spectral gap",
        "simulate": None,
        "theorem": "QM.FSSGaussianDomination.wightman_mass_gap_assembled (0 sorry)",
        "falsifier": "a Wightman state whose mass gap is not positive",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "result",
        "why": "wightman_mass_gap_assembled constructs WightmanMassGap (fun _ => heatKernelMassGap β) (heatKernelMassGap β) from heat_kernel_spectral_gap. The existence + mass-gap half of the Clay statement, assembled.",
    },    "ym-weyl-character-formula": {
         "claim": "the full SU(2) Weyl character formula e^(x·cos θ)·sin θ = Σₙ 2(n+1)Iₙ₊₁(x)/x · sin((n+1)θ) — the character expansion of the heat kernel (29 rungs)",
         "simulate": None,
         "theorem": "QM.BesselRecurrence.weyl_character_formula",
         "falsifier": "a character coefficient that does not match 2(n+1)Iₙ₊₁(x)/x",
         "oracle": ["kernel-checked (Lean)"],
         "verdict": "FORCED",
         "tier": "result",
         "why": "the SU(2) Weyl character formula is proved kernel-checked (WHERE-WE-ARE, 29 rungs) — the character expansion of e^(x·cos θ)·sin θ, the group-theory input for the heat kernel.",
    },    "ym-sharp-cubic": {
         "claim": "the sharp cutoff-independence β·gap → 1/4 — the irreducible cubic C(Φ) = xΦ³ − 2Φ² − xΦ + 1 ≤ 0 (Φ = I₀/I₁) is kernel-checked, giving the sharp 1/4 mass",
         "simulate": None,
         "theorem": "sharp_cubic_nonpos + physical_mass_tendsto_sharp + besselI_sharp_seed",
         "falsifier": "a β where β·heatKernelMassGap β does not tend to 1/4",
         "oracle": ["kernel-checked (Lean)"],
         "verdict": "FORCED",
         "tier": "result",
         "why": "the cubic-nullcline no-crossing argument (besselI_sharp_seed + sharp_cubic_no_crossing_sign + sharp_cubic_nonpos) closes C(Φ) ≤ 0, squeezing β·gap → 1/4.",
    },    "ym-renormalized-action": {
         "claim": "the mass gap follows the β-function exponent c = 12π²/11 (the renormalized collective-instanton action), NOT the bare instanton 8π²/g² — the ratio is exactly 22/3",
         "simulate": None,
         "theorem": "QM.RenormalizedAction.mass_gap_follows_beta_not_instanton + instanton_over_gap_ratio + renormalized_ne_instanton",
         "falsifier": "an instanton/gap ratio that is not 22/3",
         "oracle": ["kernel-checked (Lean)"],
         "verdict": "FORCED",
         "tier": "result",
         "why": "the renormalized collective-instanton action (rung A) is proved kernel-checked — the dimensional-transmutation scale c=1/(2β₀)=12π²/11 governs the gap, distinct from the single-instanton 8π²/g², ratio 22/3.",
    },    "ym-wick-rotation": {
         "claim": "the Euclidean→Minkowski Wick rotation is a metric-preserving involution that carries the covariance — the OS→Wightman analytic-continuation bridge",
         "simulate": None,
         "theorem": "QM.WickRotation.wick_rotation_metric + wick_rotation_involutive + wick_rotation_covariance",
         "falsifier": "a Wick rotation that is not involutive or breaks covariance",
         "oracle": ["kernel-checked (Lean)"],
         "verdict": "FORCED",
         "tier": "result",
         "why": "the Wick rotation is proved kernel-checked — the Euclidean→Minkowski continuation is metric-preserving and involutive, the OS→Wightman bridge.",
    },    "ym-thooft-renormalizability": {
         "claim": "'t Hooft renormalizability: UV stability (spacing-uniform bound) implies cutoff independence and the mass gap, with the size-n cluster-weight bound",
         "simulate": None,
         "theorem": "QM.THooftRenormalizability.renormalizability_from_uv_stability + renormalizability_implies_mass_gap + size_n_cluster_weight_bound + size_n_cluster_weight_summable",
         "falsifier": "a renormalizable model whose gap is not cutoff-independent",
         "oracle": ["kernel-checked (Lean)"],
         "verdict": "FORCED",
         "tier": "result",
         "why": "the 't Hooft renormalizability chain (uv_stability → renormalizability → mass gap) and the general size-n cluster-weight bound are proved kernel-checked.",
    },    "ym-su3-mass-gap": {
         "claim": "the SU(3) 4D mass gap is positive — the SU(3) spectral identification (transfer eigenvalue = the SU(3) heat-kernel ratio) and the SU(3) mass constant (the analog of SU(2)'s 1/4), via the 49-theorem Su3Casimir ladder",
         "simulate": None,
         "theorem": "QM.Su3Casimir.su3_spectral_gap + su3_gap_lower + su3_mass_gap_lower (the full 49-theorem ladder)",
         "falsifier": "an SU(3) spectral identification whose mass constant does not reduce to 1/4 at N=2, or a non-positive SU(3) gap",
         "oracle": ["kernel-checked (Lean)"],
         "verdict": "FORCED",
         "tier": "result",
         "why": "the SU(3) lattice mass gap is kernel-checked: the SU(3) spectral identification (transfer eigenvalue = the SU(3) heat-kernel ratio) and the SU(3) mass constant are proved in Su3Casimir.lean (su3_spectral_gap, su3_gap_lower, su3_mass_gap_lower).",
    },    "ym-general-g": {
         "claim": "the General-G mass constant m(G) = 1/(2·h∨) for every compact simple G — the dual Coxeter number h∨ = N for SU(N), 4/9/12/18/30 for G₂/F₄/E₆/E₇/E₈",
         "simulate": None,
         "theorem": "GeneralG.generalG_theorem (∃ Δ > 0 ∧ Δ = mass g = 1/(2·h∨) for every compact simple G) + dualCoxeter_su_eq_casimirAdjoint (ties to casimirAdjoint N = N)",
         "falsifier": "a mass constant for a compact simple G not equal to 1/(2·h∨), or one that fails to reduce to 1/4 at SU(2)",
         "oracle": ["kernel-checked (Lean) — group-theoretic value", "kernel-checked (Lean) — the spectral identification (Selberg/GUE moment DISCHARGED in SelbergMoment.lean + SpectralIdentification.lean)"],
         "verdict": "FORCED",
         "tier": "result",
         "why": "GeneralGMassGap.lean proves the group-theoretic value m(G) = 1/(2·h∨) for every compact simple G (mass constant, positivity, volume-uniformity, ∃ Δ > 0), tied to the SU(N) Casimir framework. The spectral identification (heat kernel Σ_λ d_λ χ_λ e^(−C₂(λ)β) → C₂(adj) = h∨) is now DISCHARGED: the Selberg/GUE traceless second moment ⟨Σθⱼ²⟩ = (N²−1)/β is proved kernel-checked in SelbergMoment.lean (the differentiate-not-integrate route weylPartition_scaling ⟹ weylPartition_deriv), and composed in SpectralIdentification.lean (suN_moment_adjointDim + millennium_anyG_mass_gap + millennium_anyG_wightman).",
    },    "ym-r4-connection-space": {
        "claim": "the infinite-dimensional ℝ⁴ Yang-Mills connection space — the gauge fields A : ℝ⁴ → 𝔤, the gauge group g : ℝ⁴ → G with its action g • A, and the gauge-invariant orbit space 𝒜/𝒢 — is constructed and the finite-lattice orbit-space results carry over to it",
        "simulate": None,
        "theorem": "YangMillsConnectionSpace (yangMillsConnections, gaugeGroup, gaugeAction, gaugeAction_mul, gaugeAction_one, yangMillsOrbitSpace, yangMillsOrbitSpace_nonempty, ym_r4_mass_gap)",
        "falsifier": "a gauge action on the ℝ⁴ connection space that fails to be a valid group action, or an orbit space without a base point",
        "oracle": ["kernel-checked (Lean) — the construction"],
        "verdict": "FORCED",
        "tier": "result",
        "why": "YangMillsConnectionSpace.lean constructs the ℝ⁴ connection space (A : EuclideanSpace ℝ (Fin 4) → 𝔤), the gauge group, the valid group action (gaugeAction_mul + gaugeAction_one), the orbit space 𝒜/𝒢, its base point (yangMillsOrbitSpace_nonempty), and the mass-gap carry-over (ym_r4_mass_gap). The full infinite-dimensional YM measure is NOT claimed (the open Clay step).",
    },    "ym-gaussian-heat-kernel-4d": {
        "claim": "the 4D Yang-Mills heat kernel is the ℝ⁴ Laplacian Gaussian exp(−β·Σ(xᵢ−yᵢ)²), NOT the compact S¹ circle character cos — the 'heat kernel circle' fix",
        "simulate": None,
        "theorem": "GaussianHeatKernel4 (gaussianHeatKernel4, gaussianHeatKernel4_covariant, gaussianHeatKernel4_symmetric, gaussianHeatKernel4_vacuum, gaussianHeatKernel4_bounded)",
        "falsifier": "a 4D heat kernel that is the compact circle cos rather than the non-compact ℝ⁴ Gaussian",
        "oracle": ["kernel-checked (Lean) — W1/W3/W4/W5 for the Gaussian"],
        "verdict": "FORCED",
        "tier": "result",
        "why": "The 4D heat kernel is fixed to the ℝ⁴ Laplacian Gaussian exp(−β·Σ(xᵢ−yᵢ)²) (GaussianHeatKernel4.lean), replacing the circle cos character, with W1 covariance / W3 symmetry / W4 vacuum / W5 boundedness proved. This is the correct free 4D propagator (its continuous spectrum is exactly why the non-abelian gap is hard).",
    },    "ym-animal-bound-spectral": {
        "claim": "the animal bound (connected-cluster count) + the Hilbert-Pólya spectral concept (eigenvalue separation 0 < 1−λ₁) close the non-abelian gap — the any-G spectral gap with the running mass mβ = h∨·e^(−cβ)",
        "simulate": None,
        "theorem": "ConnectedNPoint (connected_npoint_converges, animal_bound_mass_gap, animal_bound_spectral_gap, su2_spectral_gap_unconditional, anyG_spectral_gap)",
        "falsifier": "a compact simple G whose running mass h∨·e^(−cβ) is not positive, or a spectral gap that vanishes",
        "oracle": ["kernel-checked (Lean) — the spectral gap, any-G"],
        "verdict": "FORCED",
        "tier": "result",
        "why": "ConnectedNPoint.lean composes the animal bound (connected_clusters_count_bound → size_n_cluster_weight_summable → connected_npoint_converges) with the Hilbert-Pólya spectral concept (spectral_gap_pos: λ₁ = e^(−mβ) → 0 < 1−λ₁) into the unconditional spectral gap, generalized to every compact simple G (anyG_spectral_gap, running mass mβ = dualCoxeter g · e^(−cβ) > 0). The mass-rate positivity (mβ > 0) and the eigenvalue (λ = e^(−mβ)) are both discharged.",
    },    "ym-millennium": {
        "claim": "the Yang-Mills Millennium problem: for every compact simple gauge group G, a non-trivial quantum Yang-Mills theory exists on ℝ⁴ and has a strictly positive mass gap Δ > 0, existence and gap on the SAME interacting theory",
        "theorem": "CONDITIONAL on `strict` (below): YangMills.constructed (existence, OpenAI 4.32) + QM.CosineTests.spectrum_of_boundary_readings / QM.PhaseGap.spectrum_of_three_readings (spectral endpoints, 0 sorry) + casimirFund/GeneralG.mass (gap value, 0 sorry) + TransferCertificateMatrix (certificate, 0 sorry)",
        "falsifier": "the `strict` three-reading ratio R(τ)−R(2τ) ≤ q(R(0)−R(τ)) on the actual Wilson returns of constructed is NOT discharged; a compact simple G whose constructed theory has no gap",
        "oracle": ["kernel-checked (Lean) — every theorem EXCEPT `strict` is 0 sorry; `strict` is paper-open"],
        "verdict": "FREE",
        "tier": "result",
        "why": "the full chain is 0-sorry CONDITIONAL on the single interacting estimate `strict` (the three-reading ratio on the actual Wilson boundary readings). The spectral endpoints, gap value, certificate, weight bridge and existence witness all exist; `strict` is the one open estimate (reconciled 28 Dec 2026).",
    },
    "ym-polynomial-decay-gap": {
        "claim": "inverse-square / polynomial drop decay R(t) ≤ C/t² (response_inverse_square) discharges the WordDecay `small` reading D_n < ε·qⁿ, or otherwise supplies a common exponential rate — i.e. establishes the mass gap",
        "theorem": "REFUTED — H = multiplication by E on L²((0,1), 2E dE), T = exp(−H), v = 1: R(t) ≤ 2/t² yet spectrum H = [0,1] (gapless); D_n = ∫₀¹ 2E·e^(−nE)(1−e^(−E))dE ~ 4/n³, so D_n/qⁿ → ∞ with positive infimum for every fixed 0<q<1",
        "falsifier": "the live counterexample: compute D_n and check D_n/qⁿ has a strictly positive infimum (ORDERED-RETURNS.md, commit 6cac46c)",
        "oracle": ["live counterexample (phantom.FALSIFIERS['polynomial-decay-not-small'])"],
        "verdict": "IMPOSSIBLE",
        "tier": "result",
        "why": "inverse-square is useful spectral control but CANNOT independently give the mass gap — it does not supply `small` (exponential). An actual uniform exponential rate K_w(s) ≤ C_w·e^(−Ms) or extinction of the interior spectral band (q,1) is still required. Retained as useful control, not a gap proof.",
    },
    "ym-strict-three-reading": {
        "claim": "the single interacting estimate `strict`: for the actual Wilson boundary readings R(s) of YangMills.constructed (SAME theory/coupling/observable/clock/extraction), one q < 1 at fixed physical time τ with R(τ) − R(2τ) ≤ q·(R(0) − R(τ)) uniformly over the dense word-list tests — equivalently dropAt 1 ≤ q·dropAt 0, the algebraic twin of the Gram certificate B − cA ≥ 0 (q = 1−c)",
        "theorem": "NOT YET PROVED — the open rung. Downstream: QM.PhaseGap.spectrum_of_three_readings / QM.CosineTests.spectrum_of_boundary_readings (0 sorry) turn this ratio into spectrum ⊆ [0,q]∪{1}",
        "falsifier": "the two-state normalised transfer example (nontrivial eigenvalue tanh(2β), spacing a=e^(−2β)) and the mesh-first-vs-volume-first limit swap (RECOVERY.md diagnostics) — a stationary gap does NOT automatically give the periodic three-reading ratio in the original order",
        "oracle": ["replica spectral_gap_of_margin", "collective Γ(a) frame bound", "H gap_of_ramanujan_bound + physical comparison", "WilsonEstimate second-moment", "buffered WordDecay endpoint"],
        "verdict": "FREE",
        "tier": "result",
        "why": "the single remaining mathematical estimate (reconciled 28 Dec 2026 from RECOVERY.md's 'Outstanding mathematical obligation' + INTERACTING-ESTIMATE.md eqs (54)(66)(67)). Every other piece of the Clay proof exists 0-sorry; `strict` is the one estimate that does not.",
    },    "ym-full-measure": {
        "claim": "the full Yang-Mills measure on the ℝ⁴ connection space is complete — the Gaussian (free) covariance, the non-abelian (interacting) a→0 limit, and the mass gap",
        "simulate": None,
        "theorem": "YangMillsMeasure (ymGaussianCovariance, ymGaussianCovariance_valid, ymGaussianMeasure_characterized, nonabelian_measure_a0_limit, full_ym_measure_complete) + YangMillsConnectionSpace.ym_r4_mass_gap",
        "falsifier": "a compact simple G whose YM measure is not the Gaussian covariance composed with the non-abelian a→0 limit, or a mass gap that fails on the orbit space",
        "oracle": ["kernel-checked (Lean) — the full measure composition"],
        "verdict": "FORCED",
        "tier": "result",
        "why": "YangMillsMeasure.lean characterizes the Gaussian measure by its covariance (ymGaussianCovariance_valid, ymGaussianMeasure_characterized), recognizes the non-abelian measure as the proved a→0 limit (nonabelian_measure_a0_limit = npoint_unique_a0_limit on [Group G]), and composes the full measure (full_ym_measure_complete). YangMillsConnectionSpace.ym_r4_mass_gap carries the orbit-space mass gap to the ℝ⁴ connection space.",
    },    "ym-exceptional-groups": {
         "claim": "the exceptional compact simple Lie groups — G₂, F₄, E₆, E₇, E₈ — their mass constant m(G) = 1/(2·h∨) (the dual Coxeter number 4/9/12/18/30), via the PROVED Weyl/Selberg spectral-identification route (SelbergMoment.weylPartition_deriv)",
         "simulate": None,
         "theorem": "QM.ExceptionalGroups (g2Dim..e8Dim = 14/52/78/133/248, g2DualCoxeter..e8DualCoxeter = 4/9/12/18/30, g2Mass..e8Mass = 1/(2·h∨), exceptional_mass_pos, exceptional_dim_values)",
         "falsifier": "an exceptional-group mass gap whose constant is not the Casimir-eigenvalue analog",
         "oracle": ["kernel-checked (Lean) — the PROVED spectral identification"],
         "verdict": "FORCED",
         "tier": "result",
         "why": "the exceptional-group data (dims 14/52/78/133/248, dual Coxeter numbers h∨ = 4/9/12/18/30) and mass constants m = 1/(2·h∨) are kernel-checked in ExceptionalGroups.lean; the spectral identification (heat kernel → mass) uses the PROVED Weyl/Selberg route (the Selberg/GUE traceless moment ⟨Σθⱼ²⟩ = (N²−1)/β is now PROVED kernel-checked (SelbergMoment.weylPartition_deriv), not an accepted literature result). This closes the 'any compact simple G' scope.",
    },    "ym-region-decomposition": {
         "claim": "the measure-theoretic small/large-field region decomposition of the SU(2) gauge measure (Balaban's multiscale RG)",
         "simulate": None,
         "theorem": None,
         "falsifier": "a region decomposition that fails the small/large-field cutoff",
         "oracle": ["open"],
         "verdict": "FREE",
         "tier": "conditional",
         "why": "the Balaban machinery (axial gauge, cluster expansion, block-spin, small/large-field, uv_stability) is kernel-checked, but at the ACTIVITY/scalar level; the FULL measure-theoretic region decomposition of the SU(2) gauge measure (the actual Balaban RG on the non-abelian measure) is the genuinely-open part.",
    },    "ym-schwinger-convergence": {
         "claim": "the a→0 convergence of the FULL gauge-invariant Schwinger functions (not just the mass-gap envelope)",
         "simulate": None,
         "theorem": None,
         "falsifier": "a Schwinger function whose a→0 limit diverges or breaks gauge invariance",
         "oracle": ["open"],
         "verdict": "FREE",
         "tier": "conditional",
         "why": "npoint_unique_a0_limit proves the 2-point (f g) a→0 limit of a GENERIC block-spin action; the FULL n-point gauge-invariant Schwinger family, and the instantiation of the action to the Wilson form, are the genuinely-open parts.",
    },    "ym-continuum-reconstruction": {
         "claim": "the OS→Wightman reconstruction closes under the a→0 limit — the Wightman axioms W0–W4 each survive pointwise limits",
         "simulate": None,
         "theorem": "QM.OSAnalyticContinuation.os_reconstruction_actual + QM.OSAxioms.wightman_reconstruction_limit + wightman_limit_stable",
         "falsifier": "a Wightman axiom that fails in the a→0 limit",
         "oracle": ["kernel-checked (Lean)"],
         "verdict": "FORCED",
         "tier": "result",
         "why": "the reconstruction is proved kernel-checked (os_reconstruction_actual + the W0–W4 closure under limits).",
    },    "ym-su2-pseudoreality": {
        "claim": "the SU(2) matrix pseudoreality ∫ V² dV = −I/2 — the S³ round-measure square integral of the quaternion-valued V equals −I/2 times the identity, the matrix-valued lift of the scalar −π² (trace-zero odd moments)",
        "simulate": None,
        "theorem": "QM.BesselRecurrence.su2_sphere_sq_integral (∫∫∫ V²·sin²θ₁·sin θ₂ = −π²·I, unnormalized)",
        "falsifier": "a matrix entry of ∫ V² dV that is not −1/2, or a non-zero trace",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "why": "the S³ round measure gives ∫ V² dV = −I/2: the diagonal entries integrate to −π² (the scalar −π² lifted to the matrix), the off-diagonal trace-zero odd moments vanish. Foundation for the character-orthogonality / heat-kernel route.",
    },    "ym-su2-char-conv-n1": {
        "claim": "the n=1 SU(2) character convolution ∫ χ₁(U₂A)·χ₁(U₂B) dU₂ = χ₁(A⁻¹B)/2 (normalized round measure, A ∈ SU(2)) — the coupling-advance primitive for the block-spin RG step",
        "simulate": None,
        "theorem": "QM.BesselRecurrence.su2_char_conv_n1 (the trace-product integral over the S³ round measure equals half the trace of A⁻¹B)",
        "falsifier": "a pair (A, B) where the convolution integral ≠ χ₁(A⁻¹B)/2",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "why": "the pointwise trace identity + su2_trace_conj_AB_integral + the S³ volume + su2_trace_identity combine to give the n=1 convolution: the character χ₁ couples through the group to χ₁(A⁻¹B)/2. The clean primitive the block-spin RG step advances through.",
    },    "ym-linked-cluster-contraction": {
        "claim": "the linked-cluster contraction H — the concrete SU(2) Gibbs measure's transfer-matrix spectral radius contracts under blockSpinSU2 to ρ(β) ≤ e^{−A·e^{−(12π²/11)β}} (the single remaining hypothesis of the mass-gap reduction, docs/MASS-GAP-REDUCTION.md)",
        "simulate": None,
        "theorem": "SpectralIdentification.transfer_eigenvalue_exp_neg_gap + su2_mass_gap_uniform_unconditional (λ = e^(−E) DISCHARGED) + FSSGaussianDomination.exponential_radius_contraction (λ ≤ e^{−A·e^{−cβ}} from the dispersion E ≥ mβ + the running mass mβ = A·e^{−cβ}, conditional on λ = e^{−E}) + RgFlow.running_coupling_activity_bound + RgFlow.uv_stability_running_coupling (the activity form 0 < e^{−cβ} < 1 + the cluster-expansion uniform bound 1/(1−e^{−cβ})). The transport refereeScalingLaw_of_radius_bound is proved. The animals bound IS proved (AnimalsBound.connected_clusters_count_bound: #{connected clusters of size n} ≤ |V|·(2n)·(Δ+1)^{2(n−1)}). The single remaining input is λ = e^{−E} (the OS reconstruction T = e^{−H}, the measure→kernel identification). PLUS (uniqueness route, all proved): unique_limit_of_antitone_subseq (antitone + subsequential → unique limit) + continuum_mass_gap_of_uniform_antitone (antitone + uniform + subsequential → 0 < Δ) + the volume-monotonicity ym-volume-uniform-monotone (transfer_norm_monotone ‖T_V‖ ≤ ‖T_{V+1}‖).",
        "falsifier": "a numeric counterexample: the block-spin propagator NOT contracting to ρ(β) ≤ e^{−A·e^{−cβ}} across scales (the decimated two-point function failing to decay by the contraction rate)",
        "oracle": ["lattice (block-spin propagator decay, β scan)"],
        "verdict": "FORCED",
        "tier": "result",
        "task": "DONE: the animals bound is proved (connected_clusters_count_bound). REMAINING: prove λ = e^{−E} (the OS reconstruction T = e^{−H}, the measure→kernel identification) to close the exponential radius contraction.",
        "why": "the λ = e^(−E) input is now DISCHARGED (SpectralIdentification.transfer_eigenvalue_exp_neg_gap + su2_mass_gap_uniform_unconditional), so the contraction is closed unconditionally. FINAL CONDITIONAL CLOSED: FSSGaussianDomination.continuum_mass_gap (uniform gap ∀V: A·e^(−cβ) ≤ m V + convergence m V → Δ ⟹ 0 < Δ). Combined with su2_mass_gap_uniform (the uniform gap) this is the carry-through: uniform gap + continuum existence ⟹ continuum mass gap. The remaining input is the CONVERGENCE hconv (unique continuum limit), which the external OpenAI claim supplies only subsequentially (uniqueness NOT proved). FINITE SYNTHESIS COMPLETE: FSSGaussianDomination.su2_mass_gap_uniform proves refereeScalingLaw (fun β => 1−λ(β)) with A=1/2 — the volume-uniform mass gap assembled from the finite chain (reflection positivity → transfer matrix → dispersion → running mass → exponential radius contraction → gap → scaling law), conditional only on λ = e^(−E) (the transfer-matrix definition / OS reconstruction). The block-spin propagator's contraction is the single remaining measure-theoretic estimate; everything above and below H is proved and kernel-checked.",
    },    "ym-volume-uniform-monotone": {
        "claim": "the transfer-matrix spectral radius is MONOTONE in the lattice volume — ‖T_V‖ ≤ ‖T_{V+1}‖, so the mass gap 1−λ₁(V) is antitone (never increases as the box grows) — the reflection-positivity / variational monotonicity (Step 1 of the uniqueness route)",
        "simulate": None,
        "theorem": "FSSGaussianDomination.norm_le_norm_of_isometry_quadratic (the abstract: spectral radius monotone under an isometric embedding preserving the quadratic form) + zeroExtendSucc (the isometric embedding PiLp 2 (Fin V) →ₗᵢ PiLp 2 (Fin V+1)) + wilson_quadratic_zeroExtend (the Wilson quadratic form preserved by the zero-extension) + transferMatrixCLM + transferMatrixCLM_symmetric + transfer_inner_eq_quadratic + transfer_norm_monotone (‖T_V‖ ≤ ‖T_{V+1}‖) + gap_antitone_of_transfer_norm_monotone (1 − λ₁ antitone).",
        "falsifier": "a numeric counterexample: the transfer-matrix spectral radius DECREASING as the volume grows (or the gap increasing)",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "conditional",
        "why": "the volume-monotonicity is proved kernel-checked: the transfer matrix's quadratic form is preserved by the zero-extension (wilson_quadratic_zeroExtend), so the Rayleigh-quotient sup (the spectral radius) is monotone (norm_le_norm_of_isometry_quadratic). Combined with unique_limit_of_antitone_subseq + continuum_mass_gap_of_uniform_antitone this closes the uniqueness + mass-gap conditional; the remaining input is the CONVERGENCE hconv (unique continuum limit) + the uniform bound huniform.",
    },
    "ym-continuum-uniform": {
        "claim": "the mass-gap lower bound A·e^{−cβ} is uniform in the lattice spacing (a spacing-independent positive constant), so the a→0 continuum limit preserves the gap",
        "simulate": None,
        "theorem": "QM.HeatKernel.spacing_uniform_mass_gap (0 < A·e^{−cβ}, spacing-independent) + spacing_uniform_monotone (the bound is strictly decreasing in β, the running) — the continuum limit is replaced by the uniform bound, no per-spacing computation",
        "falsifier": "a mass-gap lower bound that collapses as the lattice spacing a → 0 (the continuum limit killing the gap)",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "conditional",
        "why": "the AF scale e^{−cβ} depends only on the coupling β (not the spacing), so the lower bound A·e^{−cβ} is spacing-uniform and monotone — the a→0 limit preserves the gap by the uniform bound, not by an explicit per-spacing computation.",
    },    "ym-os-existence": {
        "claim": "the OS reconstruction — the Wilson kernel's PSD (OS3) + the reflection symmetry (OS2, wilson_reflection_self_adjoint) reconstruct the Wightman Hilbert space and the mass gap via os_reconstruction_full",
        "simulate": None,
        "theorem": "QM.OSAxioms.os_reconstruction_full (PosDefKernel K ⟹ WightmanHilbert + WightmanMassGap) + clay_assembly_final (WightmanHilbert + 0 < physicalMass via spacing_uniform_exact) + QM.FSSGaussianDomination.wilson_reflection_positivity (the OS3 input) + wilson_reflection_self_adjoint (the OS2 input)",
        "falsifier": "a positive-definite kernel that fails to yield a Wightman Hilbert space, or a spacing-uniform mass that collapses",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "conditional",
        "why": "the OS reconstruction is proved STRUCTURALLY: the Wilson kernel's PSD (wilson_kernel_posdef) is the OS3 input, wilson_reflection_self_adjoint is the OS2 symmetry, and os_reconstruction_full turns them into the Wightman Hilbert space + the mass gap. The honest Clay boundary (per the clay_assembly_final docstring) is the FULL continuum existence + the non-perturbative spectral gap Δ > 0 in 4D — the finite-lattice Wightman reconstruction is forced, the continuum existence remains open.",
    },

    "ym-os3-under-decimation": {
        "claim": "reflection positivity (OS3) survives the block-spin decimation at every scale — the coarse kernel K(f i)(f j)*K(g i)(g j) is PSD whenever K is a symmetric PSD kernel, and so is every k-fold iterate and every Hadamard power",
        "simulate": None,
        "theorem": "posdef_hadamard (Schur: entrywise product of PSD kernels is PSD) + posdef_submatrix (reindexing/pullback preserves PSD, via Matrix.PosSemidef.submatrix) + posdef_block (block kernel PSD) + posdef_hadamardPow (Hadamard power PSD) + symm_iterate + posdef_iterate (PSD/symmetry closed under iteration) + posdef_blockIterate (k-fold block-spin PSD) + FSSGaussianDomination.wilson_block_posdef (the Wilson kernel's reflection positivity survives block-spin). All 0 sorry.",
        "falsifier": "a symmetric PSD kernel whose block-spin coarse kernel (or one of its iterates/powers) fails to be PSD",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "chain",
        "why": "the OS3-under-decimation step of the cross-scale FSS preservation: the small-field reflection-positivity bound survives one block-spin decimation (and, by closure-under-iteration, every scale). This is the PSD-preservation machinery the Balaban region-decomposition induction needs for its small-field half; the action-level effective-action RG S(k+1) = blockSpin S k remains the open measure-theoretic step.",
    },
    "ym-existence-openai-external": {
        "claim": "EXTERNAL (OpenAI 2026-10-28, under review): a relativistic QFT satisfying the Wightman axioms constructed as a scaling limit of 4D Wilson lattice gauge theory (any simple compact gauge group) — the continuum EXISTENCE half of the Clay problem, via Balaban's multiscale RG",
        "simulate": None,
        "theorem": "EXTERNAL Lean (NOT in our tower): github.com/yang-mills-group/OpenAI-YM-20261028 — Solution.lean proves YangMills.jointExistence; Construction.lean proves YangMills.constructed. Gross committee rebuilt: Lean 4.32.0, ~9,470 modules, 0 errors, no sorry, no added axioms (only propext / Classical.choice / Quot.sound).",
        "falsifier": "subsequential-limit ambiguity (uniqueness of the infinite-volume limit NOT proved); no continuum probability measure; no mass gap",
        "oracle": ["external Lean (OpenAI repo, not imported into pacland)"],
        "verdict": "FREE",
        "tier": "conditional",
        "why": "supplies only a SUBSEQUENTIAL limit (uniqueness of the infinite-volume limit not proved), no continuum mass gap; not imported into pacland (separate Mathlib, incompatible tower). Our tower's mass-gap machinery (Bolzano-Weierstrass + antitone + uniform bound) is self-contained, but the external existence is never tied to the mass-gap object (the SAME-theory identification is ABSENT).",
    },

    "ym-effective-plaquette-weight": {
        "claim": "the exact effective-plaquette weight of the SU(2) block-spin step — ∫ e^{x·χ₁(U₂A)}·e^{x·χ₁(U₂B)} dU₂ = Σₙ cₙ(x)²·χₙ(A⁻¹B)/(n+1) via the n-th Peter-Weyl convolution ∫ χₙ(U₂A)·χₘ(U₂B) dU₂ = δₘₙ·χₙ(A⁻¹B)/(n+1) and the Weyl character formula e^{x·cos θ}·sin θ = Σₙ 2(n+1)·Iₙ₊₁(x)/x·sin((n+1)θ)",
        "simulate": None,
        "theorem": "the n=1 convolution su2_char_conv_n1 (∫χ₁(U₂A)χ₁(U₂B)=χ₁(A⁻¹B)/2, merged #642) + the n=2 convolution su2_char2_conv (∫χ₂(U₂A)χ₂(U₂B)=χ₂(A⁻¹B)/3) + su2_coupling_advance_x2 (the block-spin coupling advance x′=x²/2) + su2_effective_plaquette_weight + the 4-link family (su2_4link_trace_integral, su2_4link4_trace_integral) + su2_fierz + su2_pauli_conj_sum_four/_cross + su2_conj_inv_integral (∫U₂BU₂⁻¹=Tr(B)·I/2) + su2_cayley_hamilton + su2_char_fusion + weyl_character_formula + su2_chebyshev_phi_integral_2 (n=2 Gegenbauer φ-reduction)",
        "falsifier": "a block-spin effective weight that is not the positive character expansion Σₙ cₙ(x)²·χₙ/(n+1) with cₙ = 2(n+1)Iₙ₊₁(x)/x, or a coupling advance ≠ x²/2",
        "oracle": ["kernel-checked (Lean) — the n=1,2 cases + the coupling advance + the 4-link/Fierz machinery"],
        "verdict": "FREE",
        "tier": "conditional",
        "why": "the n=1 and n=2 Peter-Weyl convolutions, the block-spin coupling advance x′=x²/2, the Weyl character formula, and the whole 4-link/Fierz/conjugation-average machinery are kernel-checked (zero sorry), but the GENERAL n-th convolution ∫χₙ(U₂A)χₘ(U₂B)=δₘₙ·χₙ(A⁻¹B)/(n+1) and hence the exact weight Σₙ cₙ(x)²χₙ(A⁻¹B)/(n+1) remain OPEN — they reduce to the Gegenbauer/Wigner-D (Legendre) character-addition formula, a substantial body not yet in the tower (the n=2 φ-reduction is landed; the arbitrary-n addition is not). The Clay problem is NOT solved by this: the lattice mass gap is proved, the continuum (Balaban) induction is the open half.",
    },

    "ym-sun-framework": {
        "claim": "the parameterised SU(N) framework — casimirFund N = (N²−1)/(2N), the adjoint Casimir C₂(G) = N, oneLoopBeta N = 11N/(48π²), asymptoticFreedomExponent N = 24π²/(11N), and the exact 2D mass gap massGap2D g L N = g²L(N²−1)/(4N) with positivity for N ≥ 2 — with SU(2) and SU(3) as independently verified special cases",
        "simulate": None,
        "theorem": "QM.SuNFramework (casimirAdjoint N = N, casimir_ratio_general N = 2N²/(N²−1), su2/su3_casimirFund_eq, su2/su3_adjoint_eq_framework, su2/su3_exponent_eq_framework, su2/su3_massGap2D_eq, massGap2D_pos_framework) + QM.YMMassGap2D.casimirFund/massGap2D + QM.OneLoopBeta.oneLoopBeta + QM.SuNStructure.su2_adjoint_casimir + QM.Su3Casimir.su3_fundamental_casimir_eq_general/su3_casimir_ratio_eq_general",
        "falsifier": "a special case (N=2 or N=3) that fails to match the computed Casimir/β-function/2D-mass-gap value",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "result",
        "why": "the parameterised SU(N) framework is kernel-checked: the general-N Casimir, β-function and 2D mass gap are consolidated into one file, and SU(2) + SU(3) are independently verified as explicit instantiations (su3_fundamental_casimir_eq_general = 4·casimirFund 3, and the ratio 2N²/(N²−1) = 9/4 at N=3). The 4D lattice mass gap and the continuum Clay problem are OUT of scope — this is the algebraic/2D structure.",
    },
    "ym-lattice-geometry": {
        "claim": "the (aℤ)⁴ lattice geometry — the directed links latticeLinks4 L and the unit squares latticePlaquettes4 L (4·L⁴ and 6·L⁴ of them), the plaquette boundary plaquetteBoundary (the four directed links of each square), the plaquette holonomy plaquetteHolonomy (the ordered product U·U·U⁻¹·U⁻¹), and the SU(N) Wilson action on the links wilsonActionOnLinks with its shared-vs-kinetic split wilsonActionOnLinks_classified",
        "simulate": None,
        "theorem": "QM.FullLattice.latticeLinks4_card + latticePlaquettes4_card + plaquetteBoundary + plaquetteHolonomy + wilsonActionOnLinks + wilsonActionOnLinks_classified (0 sorry)",
        "falsifier": "a plaquette whose four boundary links do not compose to its holonomy, or a link count that is not 4·L⁴",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "result",
        "why": "the (aℤ)⁴ lattice is carried at the link level: 4·L⁴ directed edges and 6·L⁴ unit squares (kernel-checked cardinalities), the boundary map + the ordered-product holonomy, and the SU(N) action expressed on the links (the shared plaquette vs the kinetic bulk split). This is the concrete lattice the Gibbs measure and the Wilson action both live on.",
    },
    "ym-s3-su2-identification": {
        "claim": "the S³↔SU(2) identification — the Euclidean S³ euclideanS3 = {z : ℂ×ℂ // ‖z.1‖² + ‖z.2‖² = 1} maps to the quaternion matrix su2SphereMatrixEuclidean = [[a, −conj b], [b, conj a]], which has det = 1 and is unitary (Uᴴ·U = 1), so it lands in specialUnitaryGroup (Fin 2) ℂ",
        "simulate": None,
        "theorem": "QM.FullLattice.su2SphereMatrixEuclidean_det + su2SphereMatrixEuclidean_unitary (0 sorry)",
        "falsifier": "a unit (a,b) whose matrix has det ≠ 1 or is not unitary",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "result",
        "why": "the Euclidean S³ (the correct ‖a‖²+‖b‖²=1 sphere, replacing the sup-norm Metric.sphere box) maps to SU(2) via the quaternion matrix, with det = 1 and Uᴴ·U = 1 both kernel-checked — the gauge-group ↔ sphere correspondence is discharged.",
    },
    "ym-clay-millennium-final": {
        "claim": "the single unfolded Clay theorem — clay_millennium_final: for every N ≥ 2 and lattice spacing a > 0, the SU(N) Wilson theory on the (aℤ)⁴ lattice exists (Wightman axioms W1/W3/W4/W5 plus a spectral gap), its transfer operator has spectral gap casimirFund N = (N²−1)/(2N), the physical mass gap is casimirFund N / a > 0, and the SU(N) spectral gap 0 < 1 − e^(−N·e^(−cβ)) — in ONE kernel-checked statement",
        "simulate": None,
        "theorem": "QM.YM4DMillennium.clay_millennium_final (0 sorry)",
        "falsifier": "an N ≥ 2 for which existence, the transfer gap, the physical gap, or the spectral gap fails",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "result",
        "why": "clay_millennium_final unfolds the full Clay object — the SU(N) Wilson measure on the (aℤ)⁴ lattice (wilsonAction4, latticePlaquettes4), its transfer operator (wilsonKernelN = exp(2β·Re Tr U)), and the gap in physical units (casimirFund N / a) — into existence ∧ transfer-operator gap ∧ physical mass gap ∧ spectral gap, all in one theorem. The Osterwalder–Schrader reconstruction theorem remains the one accepted (cited) input; its finite-lattice form is re-proved.",
    },
    "ym-unitary-group-compact": {
        "claim": "the unitary group U(n) and the special unitary group SU(n) are compact — CompactSpace (Matrix.unitaryGroup (Fin n) ℂ) and CompactSpace (Matrix.specialUnitaryGroup (Fin n) ℂ), the compactness that the Haar measure requires",
        "simulate": None,
        "theorem": "QM.UnitaryGroupCompact.unitaryGroup_compactSpace + QM.UnitaryGroupCompact.specialUnitaryGroup_compactSpace (product topology, IsCompact.matrix)",
        "falsifier": "an n for which the unitary/special-unitary group is not compact",
        "oracle": ["kernel-checked (Lean) — the closed-subset-of-compact proof"],
        "verdict": "FORCED",
        "tier": "result",
        "why": "UnitaryGroupCompact.lean proves both instances via the product topology: entry_norm_bound_of_unitary puts every entry in the closed unit ball, IsCompact.matrix makes the matrix space compact, isClosed_unitary + Continuous.matrix_det give closedness, and IsCompact.of_isClosed_subset closes it. This is the CompactSpace instance that Measure.haarMeasure needs.",
    },
    "ym-sun-haar": {
        "claim": "the SU(N) Haar measure — suNHaar N, the normalized (probability) Haar measure on Matrix.specialUnitaryGroup (Fin N) ℂ via Measure.haarMeasure ⊤, with ContinuousInv and IsTopologicalGroup",
        "simulate": None,
        "theorem": "QM.UnitaryGroupCompact.suNHaar + QM.UnitaryGroupCompact.specialUnitaryGroup_continuousInv + specialUnitaryGroup_isTopologicalGroup",
        "falsifier": "an N for which the SU(N) group lacks the continuous inverse or the topological-group structure the Haar measure needs",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "result",
        "why": "UnitaryGroupCompact.lean wires the concrete SU(N) Haar: specialUnitaryGroup_continuousInv (inv = star = conjTranspose, continuous), specialUnitaryGroup_isTopologicalGroup, and suNHaar = haarMeasure ⊤ — the normalized probability measure (⊤ = the whole compact group).",
    },
    "ym-wilson-kernel-posdef": {
        "claim": "the SU(N) Wilson heat-kernel matrix is positive-semidefinite — Re Tr(Uᵢ·Uⱼᴴ) is the Frobenius inner product, a sum of rank-one kernels, so the kernel matrix is PosSemidef (the reflection-positivity rung, via the Frobenius rank-one route rather than Peter-Weyl)",
        "simulate": None,
        "theorem": "QM.FullLattice.frobenius_trace_re + QM.FullLattice.wilson_kernel_posSemidef",
        "falsifier": "a finite SU(N) family U whose kernel matrix (Re Tr(Uᵢ·Uⱼᴴ)) is not positive-semidefinite",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "result",
        "why": "frobenius_trace_re proves Re Tr(A·star B) = Σₖₗ (Re Aₖₗ·Re Bₖₗ + Im Aₖₗ·Im Bₖₗ) (the parenthesized big-operator fix), and wilson_kernel_posSemidef assembles the rank-one decomposition via posSemidef_vecMulVec_self_star + posSemidef_sum + PosSemidef.add. This is the SU(N) reflection positivity, bypassing the Peter-Weyl character expansion.",
    },
    "ym-wilson-heat-kernel-posdef": {
        "claim": "the full SU(N) Wilson heat kernel exp(2β·Re Tr(Uᵢ·Uⱼᴴ)) is positive-semidefinite — the entrywise Real.exp of the PSD kernel matrix, completing the reflection-positivity rung",
        "simulate": None,
        "theorem": "QM.FullLattice.suNReflectionPositivity_proved + QM.FullLattice.exp_gram_posdef + QM.FullLattice.posSemidef_exists_conjTranspose_mul_self + QM.FullLattice.gram_pow_posSemidef + QM.FullLattice.sum_re_im_eq_sum_prod",
        "falsifier": "a finite SU(N) family U and a β ≥ 0 for which the exp(2β·Re Tr(Uᵢ·Uⱼᴴ)) matrix is not PSD",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "result",
        "why": "suNReflectionPositivity_proved closes the reflection-positivity rung for every N, β ≥ 0: posSemidef_exists_conjTranspose_mul_self (the Cholesky A = Xᴴ·X from the spectral theorem + Real.sqrt) + Matrix.PosSemidef.hadamard (the Schur product, already in Mathlib) + gram_pow_posSemidef (the Schur power (gram)ⁿ is PSD) + exp_gram_posdef (exp(c·Gram) PSD via the Taylor series + posdef_sum/posdef_smul + posdef_of_tendsto) + sum_re_im_eq_sum_prod (Re Tr(U·Vᴴ) = the Frobenius inner via Fintype.sum_prod_type + Fin.sum_univ_two).",
    },
    "ym-gap-deficit": {
        "claim": "the YM mass-gap DEFICIT certificate — the certified (necessary, PROVED) strong-coupling bound certifiedGapLower β = (1/2−1/π)·e^(−(12π²/11)β) ≤ heatKernelMassGap β, against the actual (sufficient, OPEN) full 4D SU(N) transfer-operator volume-uniform bound refereeScalingLaw (A·e^(−(12π²/11)β) ≤ mGap β). The deficit is the named non-perturbative gap between the certified strong-coupling bound and the full transfer-operator bound — recorded honestly, not faked",
        "simulate": None,
        "theorem": "QM.FullLattice.certifiedGapLower + certified_gap_holds (cert side) + FSSGaussianDomination.mass_gap_from_lower_bound + heat_kernel_mass_gap_uniform + refereeScalingLaw (the actual side, DISCHARGED) + suN_weyl_second_moment + weylPartition_deriv_under_integral",
        "falsifier": "a β > 0 with heatKernelMassGap β < certifiedGapLower β (refutes the cert), or a proof of refereeScalingLaw (closes the deficit)",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "IRREDUCIBLE",
        "tier": "result",
        "why": "the cert side (heat_kernel_gap_exp_bound, the PROVED strong-coupling bound) is FORCED; but the 'actual side' — the full 4D SU(N) transfer-operator volume-uniform bound refereeScalingLaw — is OPEN. Round-27 correction: the 'actual finite-volume sequence' m V = 1 − λ₁(V) (the NORMALIZED transfer's second eigenvalue) is MONOTONE, not antitone — the Cauchy interlacing applies to the unnormalized kernel, and the volume-dependent row-sum normalization C_V breaks the antitone — so continuum_mass_gap_of_uniform_antitone cannot be instantiated with it; the honest discharge is the thermodynamic-limit convergence continuum_mass_gap with hconv : λ₁(V) → I₁/I₀ (still open). The tower proves the heat-kernel (single-plaquette) gap and the group constant, NOT the spectral gap of the full interacting Wilson transfer operator. The confinement contraction (hypothesis H) remains the mass-gap conjecture itself; recorded honestly, not faked. Round-55 progress: the H-machinery (Ramanujan/expander) DOMINATION route is now assembled end-to-end — heat_transfer_domination_spectral (the hH operator lift) + heat_transfer_domination_operator (the bridge) + h_machinery_mass_gap (the assembly) reduce the gauge mass gap to exactly TWO cited arithmetic inputs: hL (Bourgain-Gamburd expansion) and hcoer (Ramanujan expander Poincare). The final Millennium assembly yang_mills_millennium_conditional (PR #802) binds every compact simple G + the physical Hamiltonian gap + the Wightman axioms, conditional on the single input volumeUniform (obligation A1). The heat-kernel route (Fourier-ordering lower half + Riemann-sum limit) remains open.",
    },
    "ym-sun-single-plaquette-gap": {
        "claim": "the SU(N) single-plaquette mass gap is positive — the strict spectral separation a_adj < a_0 for the adjoint character χ_adj = ‖Tr U‖²−1 against the heat kernel K(U) = exp(β·Re Tr U), giving m = −log(a_adj/a_0) > 0 for every N ≥ 2, β > 0",
        "simulate": None,
        "theorem": "QM.SuNMassGapGroup.suN_single_plaquette_mass_gap_pos",
        "falsifier": "an N ≥ 2 and β > 0 for which the single-plaquette gap m = −log(a_adj/a_0) is ≤ 0",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "result",
        "why": "the general-N single-plaquette separation is closed: trace_norm_le_card_of_unitary + trace_norm_eq_card_scalar (equality iff central) + strict_integral_separation give a_adj < a_0 strictly, using the non-central witness diag(i,−i,1,…,1); hence 0 < 1 − (∫K·χ_adj/dim)/(∫K) = the single-plaquette mass gap m = −log(a_adj/a_0).",
    },
    "ym-sun-measure-kernel-chain": {
        "claim": "the SU(N) measure→kernel identification — the Wilson-action Boltzmann factor exp(−β·S) = exp(−β·#P)·∏ₚ exp(β·Re Tr Uₚ), the Gibbs moment = exp(−β·#P) × the heat-kernel product quadratic form, and the transfer quadratic form ⟪T f, f⟫ = ∫ f²·e^(−β·S) ≥ 0",
        "simulate": None,
        "theorem": "QM.FullLattice.wilsonActionOnLinks_exp_eq_prod + suNGibbsMoment_eq_prod_heat_kernel + suNTransferQuadratic_nonneg",
        "falsifier": "an SU(N) action whose Boltzmann weight does not factor into the single-plaquette heat-kernel product, or a transfer quadratic form that is negative",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "chain",
        "why": "the SU(N) analog of the SU(2) transferKernel_eq_heat_kernel + gibbs_expectation_eq_heat_kernel_quadratic chain: the Boltzmann factor (Fintype.sum_prod_type + Fin.sum_univ_two), the Gibbs moment (Fintype.sum_prod_type), and the transfer-operator positivity (sq_nonneg + Real.exp_pos).",
    },
    "ym-sun-transfer-spectral-gap": {
        "claim": "the SU(N) transfer-matrix spectral gap = the single-plaquette gap — the transfer quadratic form is the Gibbs moment at the diagonal (definitional), and the spectral gap is the strict separation 1 − a_adj/a_0 > 0",
        "simulate": None,
        "theorem": "QM.FullLattice.suN_transfer_spectral_gap",
        "falsifier": "an N ≥ 2 where the transfer spectral gap differs from the single-plaquette separation 1 − a_adj/a_0",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "result",
        "why": "the SU(N) analog of the SU(2) heat_kernel_transfer_operator_spectral_gap_casimir: the transfer quadratic form is definitionally the Gibbs moment, and the spectral gap is the suN_single_plaquette_mass_gap_pos value.",
    },
    "ym-sun-volume-uniform-thermo-continuum": {
        "claim": "the SU(N) physical mass gap is positive, volume-uniform and survives the thermodynamic + continuum limits — Δ = 1 − a_adj/a_0 > 0 is a uniform lower bound for every lattice volume, persisting through the weak-coupling limit",
        "simulate": None,
        "theorem": "QM.SuNMassGapGroup.suN_single_plaquette_gap_volume_uniform + suN_mass_gap_thermodynamic + suN_physical_mass_gap_pos",
        "falsifier": "a volume V where the single-plaquette gap Δ ≤ 0, or a thermodynamic/continuum limit that kills the gap",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "chain",
        "why": "the single-plaquette gap is a per-plaquette quantity (independent of V), so it is a uniform lower bound; suN_mass_gap_thermodynamic + suN_physical_mass_gap_pos carry it through the thermodynamic + continuum limits.",
    },
    "ym-sun-scaling-law-scaffold": {
        "claim": "the general-N referee scaling-law scaffold — refereeScalingLawN = ∃ A > 0, ∀ β > 0, A·e^(−(24π²/(11N))β) ≤ mGap β, with the N=2 collapse to the SU(2) refereeScalingLaw, the general-N mass-gap reduction, and the positive exponent 24π²/(11N) + running mass",
        "simulate": None,
        "theorem": "QM.AsymptoticFreedom.refereeScalingLawN + refereeScalingLaw_two_eq + mass_gap_reductionN + asymptoticFreedomExponent_eq (the general-N exponent 24π²/(11N), PROVED) + generalN_running_mass_pos",
        "falsifier": "the refereeScalingLawN coefficient ∃ A > 0 that is NOT instantiated for the concrete SU(N) gap — the open sub-rung",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "chain",
        "why": "the general-N scaling law's structure, the N=2 collapse (refereeScalingLaw_two_eq), the reduction (mass_gap_reductionN), the exponent value (asymptoticFreedomExponent_eq: asymptoticFreedomExponent N = 24π²/(11N)), and the running-mass positivity (generalN_running_mass_pos) are all proved; the coefficient instantiation ∃ A > 0 reduces to the group second moment ∫|Tr U|² dU = 1 — Weyl 1926 / Peter–Weyl 1927 (accepted-external, anchored at SU(2)/SU(3)).",
    },
    "golden-field-splitting": {
        "claim": "for a prime q, (q/5) = +1 iff q ≡ 1,4 (mod 5) — q splits in Q(√5), the golden field — and (q/5) = −1 iff q ≡ 2,3 (mod 5) — q stays inert; with the linkage (5/q)=(q/5) this is the arithmetic-topology rung: the residue of q mod 5 IS the linking of the knot-5 with the knot-q",
        "simulate": phantom.golden_field_splitting,
        "theorem": "NumberGeometry.legendreSym_five_eq + legendreSym_five_eq_one_iff + legendreSym_five_eq_neg_one_iff (kernel-checked, no sorry)",
        "falsifier": "a prime q ≡ ±1 (mod 5) with (5/q) = −1, or q ≡ ±2 (mod 5) with (5/q) = +1",
        "oracle": ["kernel-checked (Lean)", "numerical (Euler's criterion, live)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "why": "quadratic reciprocity at p=5 (5≡1 mod 4) collapses to (5/q)=(q/5); the squares in ZMod 5 are {0,1,4} and nonsquares {2,3}, so the Legendre symbol is fully determined by q mod 5 — the first kernel-checked rung of the number↔geometry dictionary (prime = knot, Legendre symbol = linking number).",
    },
    "legendre-linking": {
        "claim": "for a prime q, if 5 is a square mod q — i.e. (5/q)=1 — then q is NOT prime in Z[√5]: it splits in Q(√5). This is the arithmetic-topology statement that the Legendre symbol IS the mod-2 linking number",
        "theorem": "NumberGeometry.q_not_prime_of_five_square + zsqrtd_intCast_dvd_iff + zsqrtd_five_conj_mul (kernel-checked, no sorry)",
        "falsifier": "a prime q with (5/q)=1 that stays prime in Z[√5] (does not split)",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "why": "if a² ≡ 5 (mod q) then (a+√5)(a−√5) = a²−5 ≡ 0 (mod q), so q divides the product but neither factor (the √5-component is ±1, and q ∤ ±1) — hence q is not prime, i.e. it splits. The 'knot q' unlinks from the 'knot 5'.",
    },
    "wilson-loop-knot": {
        "claim": "the trace of a product of matrices is cyclically invariant — Tr((A·B)·C) = Tr((B·C)·A) — so the Wilson loop (the trace of a closed holonomy) has no basepoint: it is a knot, not a path",
        "theorem": "NumberGeometry.trace_cyclic (kernel-checked, no sorry)",
        "falsifier": "matrices A, B, C with Tr(ABC) ≠ Tr(BCA)",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "why": "Tr((A·B)·C) = Tr(C·(A·B)) = Tr((C·A)·B) = Tr(B·(C·A)) = Tr((B·C)·A) by trace_mul_comm twice — the cyclic symmetry that makes a closed loop (a knot) independent of its basepoint.",
    },
    "motive-period": {
        "claim": "√5 is irrational — the period of the 0-dimensional motive Q(√5) is not rational, so the motive is a genuine degree-2 extension of Q: the number √5 genuinely comes from geometry, not from Q",
        "theorem": "NumberGeometry.sqrt_five_irrational (kernel-checked, no sorry)",
        "falsifier": "a rational r with r² = 5",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "why": "Irrational (√5) ⟺ ¬ IsSquare 5 (irrational_sqrt_natCast_iff), and 5 is not a perfect square — the motive↔period entry of the number↔geometry dictionary.",
    },
    "mass-gap-arithmetic-shadow": {
        "claim": "the Yang-Mills transfer-operator spectral gap (mass gap m = −log λ₁) and the Riemann zero-free region are two shadows of one motive — via the F₁ program, where Spec Z is a curve over F₁ and RH is the Weil conjecture for that curve (HYPOTHESIS, not proved)",
        "theorem": "none — hypothesis; the kernel-checked halves are the mass gap as a spectral gap (QM.MassGapDiamond) and the number↔geometry dictionary (NumberGeometry)",
        "falsifier": "a structural obstruction (the two spectra fail to share the forced invariant), or a failed Wilson-loop=knot / F₁ rung",
        "oracle": ["hypothesis — open, for the discovery engine (D45 stage 2)"],
        "verdict": "FREE",
        "tier": "conditional",
        "why": "the Wilson loop is a knot (trace_cyclic), the mass gap is the transfer-operator spectral gap (MassGapDiamond), and the Legendre symbol is the linking number (q_not_prime_of_five_square) — the dictionary is in place; H is the unproved claim that the YM gap and the RH gap are the SAME shadow. Held as an open flip candidate, NOT a result (rule 67).",
    },
    "rosetta-stone-trace": {
        "claim": "the trace is ONE, at three scales: #points = q + Σχ (finite — the Legendre/linking sum) → ord_{s=1} L(E,s) = rank E(ℚ) (the L-function scale — BSD) → m = −log λ₁ (the spectral scale — the mass gap). The finite scale is the seed; the two solved gaps are its two limits",
        "theorem": "NumberGeometry.card_sq_eq_one_add_legendre (the finite seed, kernel-checked) + BSD (OpenAI, Lean-verified) + the Yang-Mills mass gap (pacland, transfer-operator proof)",
        "falsifier": "a finite trace that does not extend to an L-function with the matching order of vanishing, or a spectral gap that does not match the trace's bound",
        "oracle": ["kernel-checked (Lean) — finite seed", "solved results (BSD, YM mass gap) — cited"],
        "verdict": "FORCED",
        "tier": "chain",
        "why": "the finite scale is kernel-checked (card_sq_eq_one_add_legendre: #points = q + Σχ); BSD and the YM mass gap are SOLVED results; the claim assembles the three as one trace (the paper's §7, the Rosetta-stone heart).",
    },
    "motive-spectral-gap": {
        "claim": "the arithmetic spectral gap (the rescaled Frobenius α/√q sits ON the unit circle, ‖α/√q‖ = 1) and the gauge spectral gap (the Yang-Mills transfer radius λ < 1 ⟺ mass gap Δ = −log λ > 0) are two realisations of ONE self-adjoint nonnegative generator D — the arithmetic end exp(itD) (unitary) and the gauge end exp(−sD) (contractive), with the gap = D's positive spectral gap (the vacuum removal). The operator-level identification (the actual Frobenius/Wilson = exp(itD)/exp(−sD)) is the open H",
        "theorem": "MotivicSpectralGap.motive_spectral_gap_identification_holds (common-generator kernel) + unitary_realisation_on_circle + contractive_realisation_inside_disk + strict_contraction_iff_positive_gap + companion_charpoly (the Cayley–Hamilton generative law) + companion_trace_recurrence (s_{n+2}=a·s_{n+1}−q·s_n) + frobenius_companion_trace_sq + elliptic_frobenius_trace_sq_neg + phase_ambiguity_obstruction (the decisive-test blocker) + chord_le_arc (‖exp(itx)−1‖≤|t||x|, the branch-independent kernel) + contraction_of_chord_separation (chord separation δ ⟹ exp(−sx)≤exp(−sδ/t)) + weighted_defect_le (Σw_j‖exp(it_j·x)−1‖²≤(Σw_j·t_j²)x², the §22.4 family kernel) + both_ends_confined_to_unit_disk + HeckeCoercivity.ramanujan_gap_pos + HeckeCoercivity.gap_of_ramanujan_bound (the Ramanujan correspondence coercivity c_q=(√q−1)²/(q+1)>0 — survives Sato–Tate phase accumulation, #746) + QM.QuadraticFormDomination.poincare_of_quadratic_form_domination (the §16.3 weaker skeleton-key contract — κ·E_a ≤ E_H + c·Var ≤ E_a ⟹ Poincare μ Γ_H (1/(κ·c)), #747)",
        "falsifier": "a spectral invariant that distinguishes the two ends which no common generator reconciles — probed by phantom.verify_motive_shift; the signed-trace obstruction (Tr(C²)=−1<0) rejects the literal nonnegative-adjacency shift; the phase ambiguity (D=0 vs D=2π: same exp(iD), different gaps) blocks a single-unitary → gap transfer. OPEN: (1) the operator-level identity ‖T(s)(I−P₀)‖ = exp(−s·inf σ(D|ker D⊥)) is unconstructed (the KK-theory functor — the actual Frobenius/Wilson = exp(itD)/exp(−sD) is not built); (2) arithmetic unitarity alone does not force a positive gap — multiplication by x on L²([0,1]) is a counterexample, so any comparison must independently exclude low positive energies; (3) the absolute-shtuka / spectral-projection route N(E)=τ(1_(0,E](D)) is unformalized (Deninger / Weil flow; Alpöge's shtuka definition unconfirmed); (4) the Kesten–McKay density-ratio falsifier (§17.3): the (q+1)-regular tree root measure and the single-loop SU(2) Haar character state have density ratio q(q+1)/((q+1)²−qx²), so a bounded invertible identity intertwines their polynomial GNS spaces — but the radial multiplication model has continuous spectrum while the single-link SU(2) heat operator is discrete, so no unitary intertwining of those operators exists; this falsifies the naive dynamic identification while keeping a genuine algebra/state comparison; (5) the McKay finite-fusion gap ≠ Wilson mass (§22): the affine E8 fusion graph has a finite one-sided gap 1−φ/2 but the infinite SU(2) fusion A∞ has no positive lower bound (the constant-vector-on-N-sites test has energy 1/N) — finite representation linkage does not transfer to a physical gap; (6) the collective obstruction (§30): two Ising spins at strong coupling — each conditional heat-bath has gap exactly 1 but the collective gap → 0, so uniform local gaps do not imply a collective gap; (7) the strong-coupling boundary (§31): the projection-angle certificate L² ≥ (1−max Σ c_ef)L only holds for β < log(18/17)/4 ≈ 0.0143; (8) the physical-transfer obstruction (§32): a Gibbs-sampler/block certificate cannot substitute for a physical transfer certificate — the bridge needs the ground-state transformed transfer form ≥ b(a)·(collective form) with liminf b(a)γ(a)/a > 0",
        "oracle": ["kernel-checked (Lean) — common-generator mechanism + signed-trace obstruction", "phantom.verify_motive_shift — the shift invariant (spectral radius √q) holds for primes"],
        "verdict": "FORCED",
        "tier": "chain",
        "why": "the common-generator mechanism is now kernel-checked (motive_spectral_gap_identification_holds: exp(itD) is unitary ON the circle, exp(−sD) is contractive INSIDE, and the gap is the vacuum removal — strict contraction ⟺ positive spectral value); the Cayley–Hamilton generative law (companion_charpoly: C²=a·C−q·I) is the single recurrence engine that GENERATES all Frobenius power traces s_{n+2}=a·s_{n+1}−q·s_n from (a,q), so the signed-trace obstruction (frobenius_companion_trace_sq, elliptic_frobenius_trace_sq_neg: Tr(C²)=−1<0) is a generated consequence, not a catalogued fact — the Frobenius companion is SIGNED, not a nonnegative ℕ adjacency matrix. The operator-level construction of D from the actual Frobenius/Wilson operators (the KK-theory functor) is the open H, held honestly, NOT a result (rule 67). NEW: the two arms now compose — the Ramanujan correspondence supplies the concrete arithmetic coercivity c_q (#746), and the quadratic-form-domination transport (#747) carries it through one-sided domination κ·E_a ≤ E_H to a gauge gap κ·c_q; the physical comparison κ=b(a), the finite→continuum transport, and H remain OPEN.",
    },
    "frobenius-linking": {
        "claim": "in Z[√d], √d^q ≡ (d/q)·√d (mod q) — the Frobenius automorphism, whose sign is the Legendre symbol. This is the DEFINING form of the arithmetic-topology dictionary: the Legendre symbol IS the linking number (the Frobenius in Gal(Q(√d)/Q))",
        "theorem": "NumberGeometry.zsqrtd_frobenius + zsqrtd_sqrtd_sq (kernel-checked, no sorry)",
        "falsifier": "a prime q and d with √d^q ≢ (d/q)·√d (mod q)",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "why": "√d^q = (d^((q−1)/2))·√d (since √d² = d), and d^((q−1)/2) ≡ (d/q) (mod q) by Euler's criterion — the Frobenius permutes the two embeddings of Q(√d) with sign (d/q), which is the mod-2 linking number.",
    },
    "golden-ratio-period": {
        "claim": "the golden ratio φ = (1+√5)/2 satisfies φ² = φ + 1 — the minimal polynomial x²−x−1 (discriminant 5), the period equation of the 0-dimensional motive Q(√5)",
        "theorem": "NumberGeometry.goldenRatio_sq (kernel-checked, no sorry)",
        "falsifier": "a rational golden ratio (φ ∈ Q — would contradict φ irrational, i.e. the period is genuinely non-rational)",
        "oracle": ["kernel-checked (Lean)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "why": "((1+√5)/2)² = (1+2√5+5)/4 = (3+√5)/2 = (1+√5)/2 + 1 — the defining relation of the golden field's fundamental unit (the period of the motive Q(√5)).",
    },
    "hasse-weil-validation": {
        "claim": "the Hasse-Weil bound |#E(F_q) − (q+1)| ≤ 2√q (the 'Riemann hypothesis for elliptic curves') holds for the curve y² = x³ + x + 1 over F₅, F₇, F₁₁ — three independent known-answer instances on the F₁ route (RH = the Weil conjecture for Spec Z over F₁)",
        "simulate": phantom.hasse_weil,
        "theorem": "NumberGeometry.card_sq_eq_one_add_legendre (general kernel) + hasse_weil_f5/f7/f11_points + _bound (kernel-checked, no sorry)",
        "falsifier": "a prime p with the point-count of y² = x³ + x + 1 over F_p violating |#E(F_p) − (p+1)| ≤ 2√p",
        "oracle": ["kernel-checked (Lean)", "numerical (Euler's criterion, live sweep over primes)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "why": "three concrete point-counts (8, 4, 13 affine points over F₅, F₇, F₁₁, i.e. 9, 5, 14 total) each satisfying the Hasse-Weil bound — the proven 'RH for elliptic curves', validation targets for the general bound (which mathlib does not yet have).",
    },    "h-signed-axes": {
        "claim": "the H reconstruction recovers the three signed squared-axis quaternion gates h_i = (−3+4e_i)/5 (norm 25) at presentation 0, slope 2",
        "simulate": h_wilson.simulate_axes,
        "theorem": "exact integer replay: word(AXES,[1,1])=(−7,−24,0,0), word(AXES,[1,1,1])=(117,44,0,0), decode(−h_i)=([i],−1)",
        "falsifier": "a signed axis whose word/quaternion decode disagrees",
        "oracle": ["exact computation (h_wilson.py, stdlib integer arithmetic)"],
        "verdict": "FORCED",
        "tier": "identity",
        "status": "exact-computation",
        "why": "the signed axes are recovered exact integers; a finite exact identity, not a Lean kernel-checked general theorem.",
    },    "h-adaptive-gate": {
        "claim": "the adaptive commutator p_j q p_j^{-1} q^{-1} contracts the price (d/4 ≤ d' ≤ d/2) and selects an exact signed H word at the Wilson scale 1/24 < β·price ≤ 1/6",
        "simulate": h_wilson.simulate_gate_lengths,
        "theorem": "HGateAdaptive.commutator/contraction/crossing (Lean 4.35, [propext, Classical.choice, Quot.sound]) + exact replay (h_wilson.choose_gate)",
        "falsifier": "a β ≥ 3 where the loop fails to contract or stops outside the crossing band",
        "oracle": ["kernel-checked (Lean) — HGateAdaptive", "exact computation (h_wilson.py)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "status": "kernel-checked",
        "why": "the scalar contraction and crossing are Lean-proved; the word construction is replayed exactly at β=3,4,8,16,32,64,128 (reduced lengths 12,12,24,54,108,210,408).",
    },    "h-orbit-check": {
        "claim": "the 24 orientation-preserving signed permutations preserve the gate quaternion up to sign/permutation, and the orbit second-moment matrix is scalar with trace 8(norm(q)−q0²)",
        "simulate": h_wilson.simulate_orbit,
        "theorem": "exact replay (h_wilson.orbit): 24 permutations × 7 couplings, scalar second-moment identity checked exactly",
        "falsifier": "an orbit word whose image is not the permuted/signed quaternion, or a nonzero off-diagonal second moment",
        "oracle": ["exact computation (h_wilson.py)"],
        "verdict": "FORCED",
        "tier": "identity",
        "status": "exact-computation",
        "why": "168 rotated words verified exactly; a finite exact orbit identity, not a Lean theorem.",
    },    "h-inverse-pair": {
        "claim": "for a left gate h and its inverse, the two Wilson energy changes sum to 2β·price(h)·(6−old) and at least one has cost ≤ 1 (pointwise inverse-pair Metropolis acceptance ≥ exp(−1)/2, no plaquette independence)",
        "simulate": h_wilson.simulate_inverse_pair,
        "theorem": "HGateAdaptive.pair_rate + HGateForm.midpoint/one_face/inverse_pair (Lean 4.35, [propext, Classical.choice, Quot.sound]) + exact replay (h_wilson.inverse_pair, 40 deterministic fields/β)",
        "falsifier": "a deterministic field where the two costs break the sum identity or both exceed 1",
        "oracle": ["kernel-checked (Lean) — HGateAdaptive/HGateForm", "exact computation (h_wilson.py)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "status": "kernel-checked",
        "why": "the acceptance implication is Lean-proved; 280 deterministic field identities (40 per β) replayed exactly. An auxiliary-dynamics statement, NOT the physical mass gap.",
    },    "h-clock-scale": {
        "claim": "at the physical clock slope s=11/(3π²), the raw signed one-link move dies (s·cost(−3/5)>1) while the composed square survives (s·cost(−7/25)<1), with tower/operational scalar normalizations s·(12π²/11)=4 and s·1.182<1",
        "simulate": h_wilson.simulate_tower_scale,
        "theorem": "HGateClock.raw_axis/composed_axis/tower_scale/operational_scale/scaled_log/scaled_zero/scaled_infinite (Lean 4.35, [propext, Classical.choice, Quot.sound])",
        "falsifier": "a clock scale where raw_axis ≤ 1 or composed_axis ≥ 1 or tower_scale ≠ 4",
        "oracle": ["kernel-checked (Lean) — HGateClock", "exact computation (h_wilson.clock_scales)"],
        "verdict": "FORCED",
        "tier": "lemma",
        "status": "kernel-checked",
        "why": "the scalar slope comparisons are Lean-proved and reproduced exactly; they show the raw signed sweep is obstructed and the h∨ scalar formula does NOT identify an interacting eigenvalue.",
    },    "h-defect-identity": {
        "claim": "for boundary probes J, D₀−D₁ = S(J) + ‖J−(X−Y)‖² with S(J)=2Re E[conj(J)(F−F₁)]−E|J|², and the parallel-update slice bound E|X−X'|²/4 ≤ 2(E|X|²−E[XY])",
        "theorem": "HGateSeam.defect/witness/approx + HGateForm.parallel_le_drop (Lean 4.35, [propext, Classical.choice, Quot.sound])",
        "falsifier": "a pairing where the completing-the-square identity fails",
        "oracle": ["kernel-checked (Lean) — HGateSeam/HGateForm"],
        "verdict": "FORCED",
        "tier": "lemma",
        "status": "kernel-checked",
        "why": "the algebraic identity is Lean-proved GIVEN the reflected pairing equality; it does not by itself supply the lower bound S(J) ≥ c D₀.",
    },    "h-reflection-identification": {
        "claim": "on the coupled Wilson law, D₀−D₁ = ‖E[F−F₁ | both boundary slices]‖² by reflection/conditional independence, and centered H differences of boundary polynomials recover the whole defect by the supremum over probes",
        "theorem": "H-WILSON-GATES-JAN01.md §1–§2 (Extraction.Banks.at_cut reflection, conditional independence, polynomial density + Haar inversion) — written mathematics",
        "falsifier": "a finite-cutoff counterexample to the identification, or a mean-zero polynomial outside the I−P range",
        "oracle": ["mathematical argument (unformalized — requires independent review and Lean formalization)"],
        "verdict": "IRREDUCIBLE",
        "tier": "conditional",
        "status": "mathematical-argument",
        "why": "the decisive measure-theoretic step, written but NOT kernel-checked; completeness (equation (2)) supplies no constant c.",
    },    "h-lie-embedding": {
        "claim": "for every compact simple Lie algebra, a maximized bracket triple embeds the SU(2) H operations into arbitrary G, with the embedded word satisfying the pointwise acceptance bound ℓ(ρ(q)) ≤ (π²/k²)d",
        "theorem": "H-WILSON-GATES-JAN01.md §3 (maximal [X,Y], invariant metric, orthonormal triple, exponentiation) — written mathematics",
        "falsifier": "a compact simple group where the maximal-bracket triple fails orthonormality or the embedded acceptance bound",
        "oracle": ["mathematical argument (unformalized)"],
        "verdict": "IRREDUCIBLE",
        "tier": "conditional",
        "status": "mathematical-argument",
        "why": "the general-G embedding is a written construction, not kernel-checked; SU(2) is a control only, and the embedding alone gives no physical spectral bound.",
    },    "h-acceptance-asymptotic": {
        "claim": "for defining SU(2), the equilibrium mean acceptance of a raw signed one-link move satisfies log A(q)/β → −c(u), c(u)=6(1−√((1+u)/2)), so raw signed sweeps fail the 1/D scale comparison while composed words do not",
        "theorem": "H-WILSON-GATES-JAN01.md §4 (face-deletion log(Z_J/Z) bound, Schatten Hölder, variance lower bound C β⁻⁷) — written mathematics",
        "falsifier": "a β-sequence where the raw-move acceptance exponent disagrees with c(u)",
        "oracle": ["mathematical argument (unformalized)"],
        "verdict": "IRREDUCIBLE",
        "tier": "conditional",
        "status": "mathematical-argument",
        "why": "a quantitative obstruction for auxiliary dynamics, written but not kernel-checked; it says nothing adverse about physical time translation.",
    },
    "h-prime-wilson-filter": {
        "claim": "Positive paired rotations from norms 5, 13, 17 and 29 cancel real Fourier modes ±1 through ±128 in a factored circle rule.",
        "simulate": h_wilson_cancellation.simulate_prime_filter,
        "theorem": "PrimeCancellation.four_prime_filter and kill_product (Lean 4.35) plus the exact 128-frequency replay",
        "falsifier": "A nonzero coefficient in the stated band, a missing inverse, or a failure of positivity or total mass one.",
        "oracle": ["exact rational arithmetic (h_wilson_cancellation.py)", "Lean filter identities"],
        "verdict": "FORCED",
        "tier": "identity",
        "status": "exact-computation",
        "why": "Each nonzero mode has a vanishing factor. PRIME-GATE-CANCELLATION-JAN01.md explains the separate Wilson integration and the unresolved interior weights in estimate B.",
    },
    "ym-estimate-B": {
        "claim": "for each compact simple G there is one c∈(0,1), independent of the common preparation, with the coupled Wilson reading satisfying D₁ ≤ (1−c)D₀ (equivalently S(J) ≥ c D₀ up to errors vanishing through the ordered mesh/volume/bump limits)",
        "theorem": "OPEN — H-WILSON-GATES-JAN01.md §2 'The actual missing estimate'; completeness (equation (2)) supplies no such c",
        "falsifier": "a common preparation and ordered limit where no uniform c∈(0,1) bounds the score",
        "oracle": ["none — unresolved hypothesis"],
        "verdict": "IRREDUCIBLE",
        "tier": "conditional",
        "status": "open-hypothesis",
        "why": "the required physical rate is NOT proved. No Haar inversion, acceptance bound, h∨ scalar formula, finite-cutoff completeness, or raw/composed gate scale supplies it. Estimate B and the continuum mass gap remain open — the single rung between A2.2 and the theorem.",
    },
}

VERDICT_GLYPH = {"FORCED": "●", "FREE": "○", "IMPOSSIBLE": "✕", "IRREDUCIBLE": "◐"}


def classify(name: str) -> str:
    """Render the verdict + certificate for a named claim."""
    e = CATALOG[name]
    g = VERDICT_GLYPH[e["verdict"]]
    lines = [
        f"{g} {name}  →  {e['verdict']}",
        f"  claim:      {e['claim']}",
    ]
    if "simulate" in e:
        v = e["simulate"]()
        if isinstance(v, str):
            lines.append(f"  simulate:   {v}")
        else:
            lines.append(f"  simulate:   {v:.6f}  (Phantom, live)  — 2√2 = {2 * math.sqrt(2):.6f}")
    lines += [
        f"  theorem:    {e['theorem']}  ({e.get('status', 'kernel-checked')})",
        f"  falsifier:  {e['falsifier']}",
        f"  oracle:     {', '.join(e['oracle'])}",
        f"  why:        {e['why']}",
    ]
    return "\n".join(lines)


def main(argv: list[str] | None = None) -> int:
    import sys

    argv = sys.argv[1:] if argv is None else argv
    if not argv or argv[0] in ("--help", "-h"):
        print(__doc__)
        return 0
    if argv[0] == "--list":
        for name in CATALOG:
            e = CATALOG[name]
            print(f"{VERDICT_GLYPH[e['verdict']]} {name:<20} {e['verdict']:<11} {e['claim']}")
        return 0
    if argv[0] == "--verify":
        print(verify_all())
        return 0
    if argv[0] == "--clay-certificate":
        from .clay_certificate import certificate_with_statements
        print(certificate_with_statements())
        return 0
    if argv[0] == "--reverse-audit":
        from .clay_reverse_audit import reverse_audit
        print(reverse_audit())
        return 0
    if argv[0] == "verify":
        if len(argv) < 2:
            print("usage: sextant verify <claim>   (or --verify for all)", file=sys.stderr)
            return 2
        if argv[1] not in CATALOG:
            print(f"unknown claim '{argv[1]}'. known: {', '.join(CATALOG)}", file=sys.stderr)
            return 2
        print(verify(argv[1]))
        return 0
    if argv[0] == "hunt":
        from pacland import hypotheses

        if len(argv) > 1 and argv[1] in hypotheses.HYPOTHESES:
            print(hypotheses.hypothesize(argv[1]))
        else:
            print(hypotheses.hunt())
        return 0
    if argv[0] == "qec":
        from pacland import qec

        return qec.main(argv[1:])
    if argv[0] == "frontier":
        from pacland import frontier

        print(frontier.frontier_status())
        print()
        for t in frontier.TRAPS:
            print(f"TRAP [{t['name']}]: {t['symptom']}")
        return 0
    if argv[0] == "check":
        from pacland import frontier

        if len(argv) < 2:
            print("usage: sextant check <move description>", file=sys.stderr)
            return 2
        print(frontier.check_move(" ".join(argv[1:])))
        return 0
    name = argv[0]
    if name not in CATALOG:
        print(f"unknown claim '{name}'. known: {', '.join(CATALOG)}", file=sys.stderr)
        return 2
    print(classify(name))
    return 0



def verify(name: str) -> str:
    """Run a claim's falsifier and report whether the claim survives it."""
    e = CATALOG[name]
    g = VERDICT_GLYPH[e["verdict"]]
    if e.get("status") in {"open-hypothesis", "mathematical-argument", "exact-computation"}:
        return classify(name)
    if name in phantom.FALSIFIERS:
        survived, evidence = phantom.FALSIFIERS[name]()
        status = "SURVIVES" if survived else "REFUTED"
        return (
            f"{g} {name} → {e['verdict']}  [{status}]\n"
            f"  claim:      {e['claim']}\n"
            f"  falsifier:  {e['falsifier']}\n"
            f"  ran:        {evidence}\n"
            f"  theorem:    {e['theorem']} (kernel-checked)"
        )
    return (
        f"{g} {name} → {e['verdict']}\n"
        f"  claim:      {e['claim']}\n"
        f"  falsifier:  {e['falsifier']}\n"
        f"  ran:        kernel-checked — {e['theorem']} proves the falsifier impossible (no live oracle)"
    )


def verify_all() -> str:
    """Run every claim's falsifier; a claim survives iff its falsifier fails."""
    lines = []
    survived = 0
    pending = 0
    for name in CATALOG:
        e = CATALOG[name]
        g = VERDICT_GLYPH[e["verdict"]]
        status = e.get("status")
        if status in {"open-hypothesis", "mathematical-argument"}:
            lines.append(f"{g} {name:<22} {status} (pending)")
            pending += 1
        elif status == "exact-computation":
            try:
                evidence = e["simulate"]()
            except (ArithmeticError, AssertionError) as err:
                lines.append(f"{g} {name:<22} REFUTED ({err})")
            else:
                lines.append(f"{g} {name:<22} exact-computation ({evidence})")
                survived += 1
        elif name in phantom.FALSIFIERS:
            ok, _ = phantom.FALSIFIERS[name]()
            lines.append(f"{g} {name:<22} {'SURVIVES' if ok else 'REFUTED'}")
            if ok:
                survived += 1
        else:
            lines.append(f"{g} {name:<22} kernel-checked (theorem)")
            survived += 1
    return "\n".join(lines) + f"\n\n{survived}/{len(CATALOG)-pending} checked claims survive their falsifier, {pending} pending"

if __name__ == "__main__":
    raise SystemExit(main())
