"""Inspect declaration types and dependencies. Scope judgements are explicit.

The default loads the full PACLAND library. Use --paper for the independently
buildable modules behind the current draft. Neither mode infers a solution
from a name, a definition, a successful build or a list of ordinary axioms.
"""
from __future__ import annotations

import argparse
import os
from pathlib import Path
import re
import subprocess

PAPER = {
    "QM.normalizedWilsonLaw_eq": "Same prior and trace functions, with a rescaled coupling.",
    "QM.compact_dirichlet_identity": "Dirichlet identity for a symmetric normalised density.",
    "QM.compact_dirichlet_gap": "Form bound under a uniform positive lower bound.",
    "QM.group_transfer_form_gap": "Arbitrary compact group under the listed hypotheses. One convolution kernel at fixed coupling.",
    "QM.PhaseGap.dropAt_eq": "A spectral multiplier equals a difference of two returns.",
    "QM.PhaseGap.spectrum_of_mean_decay": "Conditional on dense tests and averaged decay.",
    "QM.PhaseGap.spectrum_of_lattice_steps": "Conditional on two limits and a common rate.",
    "QM.PhaseGap.spectrum_of_three_readings": "Conditional on the limits, test shifts and a strict estimate.",
    "QM.BoundaryReturns.weight_cos": "Exact Cauchy cosine transform at every real energy by Fourier inversion.",
    "QM.BoundaryReturns.heat_of_cosine": "Arbitrary finite positive-energy spectral measure, including atoms.",
    "QM.BoundaryReturns.average_weight": "Fubini for phase-continuous, uniformly bounded returns at a fixed word.",
    "QM.BoundaryReturns.heat_of_boundary": "Equation (5) from the real boundary identification at each time.",
    "QM.BoundaryReturns.word_pairing": "The left coefficients are conjugated. Both finite lists can be different.",
    "QM.BoundaryReturns.pairSum_mean": "Averaging commutes with the finite complex pairing.",
    "QM.BoundaryReturns.word_heat": "Equation (5) and time zero from single-word pairings and the common energy law.",
    "QM.CosineTests.reading_certificate": "If all length-N tests pass with N positive then Q(1) + (2N−1) Q(h) is nonnegative.",
    "QM.CosineTests.reading_witness": "For a heat violation of size δ, every positive length N with (2N−1)δ > Q(1) admits a failing cosine list.",
    "QM.CosineTests.finite_certificate": "N cosine terms bound the heat-test deficit by twice the absolute integral divided by N.",
    "QM.CosineTests.finite_witness": "A strict heat-test violation has a finite cosine witness at each sufficiently large length.",
    "QM.CosineTests.heat_test": "Nonnegativity on all finite cosine sums implies nonnegativity after a heat shift.",
    "QM.CosineTests.all_separations": "A one-step scalar inequality for cosine sums propagates to every integer separation.",
    "QM.CosineTests.spectrum_of_real_translates": "Conditional on common moments, translated tests and the strict rate. No exact heat-shifted test is required.",
    "QM.CosineTests.spectrum_of_boundary_readings": "From the three unselected boundary readings to every phase spectrum, given the representation, moment and translation identities and one common strict inequality.",
    "QM.StrictScaling.physical_mass_tendsto_sharp": "The first cosine loss on the bare clock.",
    "QM.StrictScaling.single_mode_strict": "A strict contraction for this mode on a specified running clock.",
    "QM.WilsonReturns.paired_nonneg": "For a self-adjoint insertion and the prescribed periodic separations.",
    "QM.WilsonReturns.response_bounds": "The two bounds in (29) for nonnegative ratios.",
    "QM.WordDecay.spectrum_of_word_readings": "The separation can depend on the word and tolerance. The common rate is an input.",
    "QM.WilsonReturns.spectrum_iff_ordered_bands": "Theorem 14 permits reverse ratios and stationary mass. The physical identification is on paper. Equation (27) remains open.",
    "QM.WilsonReturns.response_wide": "The differences cancel stationary weight. The test allows complex insertions and needs no large-volume limit.",
    "QM.WilsonReturns.response_inverse_square": "The external heat estimate is applied on paper to compactly supported field words. Polynomial suppression allows positive energies arbitrarily near zero.",
    "QM.WilsonReturns.coupled_form": "The common spatial factor cancels. The Wilson application in (35) is local in the total link displacement. It supplies no global Poincaré constant.",
    "QM.WilsonReturns.band_wide": "The finite three-moment inequality (43) handles ratios above one.",
    "QM.WilsonReturns.ordered_band_heat": "Every strict upper bound from a limiting heat return holds eventually for the finite band. No sharp projection limit is assumed.",
    "QM.WilsonReturns.ordered_band_quadratic": "The three moments in (43) control the actual band even with reverse ratios. The external hypotheses are supplied on paper. A quadratic upper bound permits positive weight in every band.",
    "QM.WilsonReturns.large_support": "Under an absolutely summable exponential budget with exponent at least three, the support cutoff at twice log d has size at most 1/(64 d⁶).",
    "QM.WilsonReturns.vacuum_step": "The exact reset recurrence becomes a difference of extensive scalars after multiplication by the fourth power of the denominator.",
    "QM.WilsonReturns.relative_large_support": "Geometric growth and the two per-step bounds sum to at most 9/256 in physical units.",
    "QM.WilsonReturns.vacuum_truncate": "The corrected scalar difference and the sum with the long terms removed differ by at most 9/256. The hypotheses keep all other terms along their given histories.",
    "QM.WilsonReturns.descent_same_coupling": "A starter and a relay that can extend each admissible history give a finite descent under the stated drift and width bounds. The upstream application is on paper.",
    "QM.WilsonReturns.flat_kernel_error": "For an integrable nonnegative input of positive mass, two-sided kernel bounds and a flat value control the error in log mass. The Wilson kernel bounds are applied on paper.",
    "QM.WilsonReturns.reset_summation": "With one top coupling, the full difference of the explicit payments is an exact sum of reset differences weighted by the accumulated divided differences.",
    "QM.WilsonReturns.payment_prefix": "Fourth-power geometric growth keeps that weight below 81/80 times the derivative constant times the current fourth power.",
    "QM.WilsonReturns.weighted_reset_tail": "For weights bounded by C times the physical volume and two per-step tails bounded by 1/(64 d⁶), the total is at most 9 C/(256 D²) starting at denominator D. The short terms and all implicit effects on the histories remain.",
    "QM.WilsonReturns.cover_row_product": "A nonnegative submultiplicative weight gives a bound a b on every weighted absolute row sum of a product when the factors have bounds a and b.",
    "QM.WilsonReturns.cover_diagonal": "If a downstairs diagonal entry is the sum of one row over a lifted fibre, the weighted row budget bounds its discrepancy from the distinguished diagonal independently of the covering degree.",
    "QM.WilsonReturns.cover_rate": "An exponential remainder below one with prefactor at least three yields the last inequality of (57). The actual matrix and the trace-log argument are on paper.",
    "QM.WilsonReturns.flat_reset_balance": "Equality of flat exponentials with the same volume and kinetic terms gives the exact difference between the two unnormalised flat sums after division by volume.",
    "QM.WilsonReturns.early_flat_tail": "An anchored exponential budget bounded by d/64 gives a flat tail of size at most 1/(64 d⁵) at cover number at least twice log d. This is summable after the four-volume factor.",
    "QM.WilsonReturns.torus_moment": "For a finite matrix whose rows and columns sum to zero, minus half its pairing with squared displacement equals its quadratic form on the chart coordinates if the displacement agrees on every nonzero entry. The displacement may be fixed across different anchors. Application to the upstream gauge Hessian is proved on paper.",
    "QM.WilsonReturns.reset_projection": "For two pairs of absolutely summable real series with equal reference sums, the discrepancy of their primary sums is at most the two summed absolute errors. The two index sets may differ. Equality of the reference sums must be proved independently.",
    "QM.WilsonReturns.flat_cluster": "For a finite product of functions differentiable near zero with vanishing first derivatives there and given second derivatives at zero, the second derivative at zero is the sum with one twice differentiated factor at each position. The formula allows repeated factors and zero values. The external cluster expansion and gauge criticality are separate inputs.",
    "QM.WilsonReturns.cluster_price": "Given absolute value bounds g and response bounds R times g at each position, the product and all absolute single-position responses together cost at most (1 + R times the number of positions) times the product of g. The finite estimate is independent of any uniformity in the periods.",
    "QM.WilsonReturns.neighbour_predictor": "The two-neighbour prediction error quadratic equals its value at x/(1+x²) plus a nonnegative square. A stationary eigenfunction supplies the required covariances on paper.",
    "QM.WilsonReturns.cylinder_deficit": "For 0 ≤ x < 1, a per-time variance (1+x)/(1−x) and energy between γ times that variance and h(1−x²)/(1+x²) imply γ(1+x²) ≤ h(1−x)². The lower sampler estimate is an input. The cylinder calculation is in INTERACTING-ESTIMATE.",
    "QM.WilsonReturns.cylinder_clock": "The squared deficit and γ ≥ h(aM)² with h positive and x ≤ 1 imply x ≤ exp(−aM). This is the rate conversion only. It supplies no lower bound on γ.",
    "QM.WilsonReturns.thermal_input": "If both physical transfer levels are at most q or equal one, a ratio in (r,s] with q < r and s < 1 must have input at most q. Each extra tick then costs a factor q. Summing over a periodic insertion also requires a bound on the shorter trace.",
}
# Preserve the previous inventory for the full check. These are search
# anchors for reviewing the types, never evidence of an implicit composition.
LEGACY = {
    "Group data and model constants": [
        "GeneralG.G", "GeneralG.general_mass_gap", "GeneralG.generalG_theorem",
        "weylPartition_deriv", "suN_moment_eq_twoN_casimirFund"],
    "Fields, moments and measure predicates": [
        "QM.yangMillsConnections", "QM.nonabelian_measure_a0_limit",
        "QM.full_ym_measure_complete", "QM.full_ym_measure_complete_assembled"],
    "Reconstruction and covariance predicates": [
        "QM.os_reconstruction_full", "QM.ym_full_wightman_assembly",
        "QM.spectralCondition_transfer", "QM.gaugeInvariant_holds", "QM.tempered_holds",
        "QM.wilsonTwoPoint_translationCovariant", "QM.continuumSpectralGap_heatKernel",
        "QM.clay_millennium_final", "QM.fullRotationInvariant_eq_norm", "QM.vacuumSimple_of_mixing",
        "QM.clay_millennium_complete"],
    "Rates and transport implications": [
        "QM.anyG_spectral_gap", "QM.heat_kernel_spectral_gap",
        "QM.tHooftRenormalizable_running_mass", "QM.spectral_gap_implies_transfer_decay"],
}
PAPER_IMPORTS = ["PaclandProof.QM.WilsonEstimate", "PaclandProof.QM.StrictScaling",
                 "PaclandProof.QM.CosineTests",
                 "PaclandProof.QM.BoundaryReturns", "PaclandProof.QM.PhaseGap", "PaclandProof.QM.KernelDirichlet",
                 "PaclandProof.QM.WilsonOscillation"]
_STD_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}


def _classify(name: str, axioms: str, check: str = "") -> tuple[str, str]:
    """Classify the dependency report only, never the mathematical claim."""
    if not re.match(re.escape(name) + r"(?=\.\{|\s|:)", check.strip()):
        return "MISSING", "Missing or mismatched type."
    prefix = re.escape("'" + name + "'")
    if re.fullmatch(prefix + r" does not depend on any axioms", axioms.strip()):
        return "inspected", "No axioms."
    match = re.fullmatch(prefix + r" depends on axioms:\s*\[([^\[\]]+)\]", axioms.strip())
    if not match:
        return "MISSING", "Absent or malformed axiom report."
    deps = [x.strip() for x in match[1].split(",")]
    if not all(deps):
        return "MISSING", "Malformed list."
    extra = set(deps) - _STD_AXIOMS
    if extra:
        return "BLOCKED", "Additional dependencies including " + ", ".join(sorted(extra))
    return "inspected", ", ".join(deps)


def _read_blocks(names: list[str], output: str) -> dict[str, tuple[str, str]]:
    blocks = re.split(r"^@@PACLAND-(\d+)@@\s*$", output, flags=re.M)
    if blocks[0].strip() or blocks[1::2] != list(map(str, range(len(names)))):
        raise RuntimeError("Unexpected Lean output or incomplete set of declarations")
    rows = {}
    for name, block in zip(names, blocks[2::2]):
        check, delim, ax = block.strip().partition("\n'" + name + "' ")
        report = (delim + ax).strip()
        status, note = _classify(name, report, check)
        if status != "inspected":
            raise RuntimeError(f"{name} {status} — {note}")
        rows[name] = (check, report)
    return rows


def inspect_declarations(names: list[str], imports: list[str]) -> dict[str, tuple[str, str]]:
    lines = [f"import {mod}" for mod in imports]
    for i, name in enumerate(names):
        lines += [f'#eval IO.println "@@PACLAND-{i}@@"', f"#check {name}", f"#print axioms {name}"]
    env = os.environ.copy()
    env["PATH"] = env.get("PATH", "") + os.pathsep + str(Path.home() / ".elan/bin")
    out = subprocess.run(["lake", "env", "lean", "--stdin"], input="\n".join(lines) + "\n",
                         text=True, capture_output=True, timeout=900, env=env,
                         cwd=Path(__file__).resolve().parents[2] / "pacland-proof")
    if out.returncode:
        raise RuntimeError(f"Lean exited with {out.returncode}\n{out.stdout}\n{out.stderr}")
    return _read_blocks(names, out.stdout)


def reverse_audit(*, paper: bool = False) -> str:
    names = dict(PAPER)
    if not paper:
        names.update({name: scope for scope, group in LEGACY.items() for name in group})
    rows = inspect_declarations(list(names), PAPER_IMPORTS if paper else ["PaclandProof"])
    mode = "paper modules" if paper else "paper and historical inventory"
    out = [
        "# Yang–Mills reverse audit", "",
        f"**Open.** This run inspects {len(names)} declarations ({mode}). "
        "A type and an axiom list cannot establish that two constructions use the same theory.",
        "", "Read [the connected argument](PROOF-MAP.md) and [the proposed test](RECONSTRUCTION-SINGLE-THEOREM.md).",
        "", "| Question | Status and remaining evidence |", "|---|---|",
        "| Every compact simple gauge group | [General group scope](PROOF-MAP.md#which-results-cover-every-g) is present in the external Wilson construction. Prove the spectral estimate for each chosen theory. |",
        "| Nontrivial continuum theory | External construction. Attach the same phase, fields and translations. |",
        "| Wilson returns | The paper identifies the selected phase using mesh, volume and preparation limits. The local Lean statements take matching data as input. |",
        "| Strict bound | Open. The inverse-square estimate and the local form comparison leave (27) unresolved. |",
        "| Positive Hamiltonian gap | Conditional. Apply the spectral result to the identified semigroup and exhibit positive spectral weight. |",
        "", "## Lean declarations", "",
        "Scope notes are editorial. The code blocks reproduce Lean output. The full inventory also includes definitions.",
        "", "Regenerate from the repository root after building the corresponding modules.", "",
        "`PYTHONPATH=src python3 -m pacland.clay_reverse_audit" + (" --paper" if paper else "") + "`", ""]
    for name, note in names.items():
        check, axioms = rows[name]
        out += [f"### `{name}`", "", note, "", "```lean", check, axioms, "```", ""]
    return "\n".join(out).rstrip()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--paper", action="store_true")
    print(reverse_audit(paper=parser.parse_args().paper))
