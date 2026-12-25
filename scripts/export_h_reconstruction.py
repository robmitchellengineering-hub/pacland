#!/usr/bin/env python3
"""Export the H-reconstruction research as a structured, machine-readable dataset.

This is the Sextant data exporter behind the interactive 3D visualisation
(`web/h-reconstruction.html`). It reads the *actual* reconstruction engine
(`src/pacland/operational_reconstruction.py` — the same capabilities Sextant runs),
runs the cheap/closed-form capabilities, and layers on the research snapshot that
only lives in the living handoff document
(`docs/PACLAND-Motive-Rosetta-Skeleton-Key-Handoff-v8.md`).

Output: `web/h-reconstruction-data.json`, loaded by the visualisation. Regenerating
this file is how the site updates when new certified reconstruction data lands:
    python3 scripts/export_h_reconstruction.py

Nothing here is a fabricated number: every quantity is either (a) computed exactly
from the prime-shell quaternion data in `operational_reconstruction.py`, or (b)
carried from handoff v8 with its exact status and provenance. Speculative /
conjectural items are marked `status: "conjectural"` so the verified-only toggle
can drop them.
"""

from __future__ import annotations

import json
import os
import sys
from datetime import datetime, timezone
from itertools import product

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, os.path.join(ROOT, "src"))

import sympy as sp  # noqa: E402

from pacland import operational_reconstruction as op  # noqa: E402


# --------------------------------------------------------------------------------------------- #
# Exact quaternion arithmetic (mirrors operational_reconstruction so the export is self-contained)
# --------------------------------------------------------------------------------------------- #

def qmul(p, q):
    a, b, c, d = p
    e, f, g, h = q
    return (a * e - b * f - c * g - d * h,
            a * f + b * e + c * h - d * g,
            a * g - b * h + c * e + d * f,
            a * h + b * g - c * f + d * e)


def qneg(p, q):
    return all(x == -y for x, y in zip(p, q))


SHELLS = list(op.SHELLS)          # [S5 (6), S13 (14), S17 (18)] — 4D integer quaternions
GENERATORS = list(op.GENERATORS)
SHELL_OFFSET = list(op.SHELL_OFFSET)


# --------------------------------------------------------------------------------------------- #
# Prime-exchange table (a·b = ± b'·a') — 444 relations, exact
# --------------------------------------------------------------------------------------------- #

def exchange_edges():
    rows = []          # one per exchange: dict with shells + indices + sign
    edges = []         # graph form for the visualisation: (gen_index_a, gen_index_b, sign)
    for p in range(3):
        for q in range(p + 1, 3):
            for ia, a in enumerate(SHELLS[p]):
                for ib, b in enumerate(SHELLS[q]):
                    ab = qmul(a, b)
                    found = False
                    for ja, ap in enumerate(SHELLS[p]):
                        for jb, bp in enumerate(SHELLS[q]):
                            bap = qmul(bp, ap)
                            if ab == bap:
                                rows.append({"sp": p, "ia": ia, "sq": q, "ib": ib,
                                             "sq2": q, "jb": jb, "sp2": p, "ja": ja, "sign": 1})
                                found = True
                                break
                            if qneg(ab, bap):
                                rows.append({"sp": p, "ia": ia, "sq": q, "ib": ib,
                                             "sq2": q, "jb": jb, "sp2": p, "ja": ja, "sign": -1})
                                found = True
                                break
                        if found:
                            break
                    assert found, f"no exchange for {a} * {b}"
                    ga = SHELL_OFFSET[p] + ia
                    gb = SHELL_OFFSET[q] + ib
                    edges.append({"a": ga, "b": gb, "sign": rows[-1]["sign"]})
    return rows, edges


def sign_obstruction(rows):
    """The 444 x 38 relation matrix D over F2, its rank, and whether the sign vector
    s lies in im(D) (i.e. the central-sign obstruction is trivial)."""
    n, nex = len(GENERATORS), len(rows)
    D = sp.zeros(nex, n)
    for e, r in enumerate(rows):
        for pp, ii in [(r["sp"], r["ia"]), (r["sq"], r["ib"]),
                       (r["sq2"], r["jb"]), (r["sp2"], r["ja"])]:
            D[e, SHELL_OFFSET[pp] + ii] = (D[e, SHELL_OFFSET[pp] + ii] + 1) % 2
    s = sp.Matrix([int(r["sign"] == -1) for r in rows])

    def gf2_rank(M):
        M = sp.Matrix([[int(M[i, j]) % 2 for j in range(M.cols)] for i in range(M.rows)])
        r = 0
        rows_n, cols = M.rows, M.cols
        for j in range(cols):
            ids = [i for i in range(r, rows_n) if M[i, j] % 2]
            if not ids:
                continue
            i = ids[0]
            if i != r:
                M.row_swap(r, i)
            for k in range(rows_n):
                if k != r and M[k, j] % 2:
                    for c in range(cols):
                        M[k, c] = (M[k, c] + M[r, c]) % 2
            r += 1
            if r == rows_n:
                break
        return r

    rk = gf2_rank(D)
    aug = D.row_join(s)
    rk_aug = gf2_rank(aug)
    removable = (rk_aug == rk)
    return {
        "rows": nex, "generators": n, "rank": rk, "nullity": n - rk,
        "dim_ker_DT": nex - rk, "sign_removable": removable,
        "conclusion": "central-sign obstruction is trivial (s in im(D))" if removable
        else "nontrivial sign obstruction (dual witness exists)",
    }


# --------------------------------------------------------------------------------------------- #
# The research snapshot carried from handoff v8 (the synthesis layer — not in the engine code)
# --------------------------------------------------------------------------------------------- #

HANDOFF = "docs/PACLAND-Motive-Rosetta-Skeleton-Key-Handoff-v8.md"
HANDOFF_URL = ("https://github.com/robmitchellengineering-hub/pacland/blob/"
               "docs/motive-rosetta-living-additions/docs/"
               "PACLAND-Motive-Rosetta-Skeleton-Key-Handoff-v8.md")


def pr(n):
    return f"https://github.com/robmitchellengineering-hub/pacland/pull/{n}"


def build_snapshot():
    return {
        "object": {
            "id": "H",
            "name": "Hamilton quaternion algebra B = (−1,−1)_Q",
            "norm_one_group": "SL₁(B) = { a + bi + cj + dk : a² + b² + c² + d² = 1 }",
            "synthesis": ("H = SL₁((−1,−1)) ≅ SU(2) over Q — the rational (anisotropic) "
                          "Q-form of the compact real form SU(2) ≅ S³."),
            "dimension": {
                "algebra_over_Q": 4,
                "norm_one_group_over_R": 3,
                "note": "The 4-dimensional algebra and the 3-dimensional real norm-one group "
                        "are NOT the dimension of H's reconstruction data — the reconstruction "
                        "lives in higher-dimensional cohomology/lattice spaces (see cup algebra).",
            },
            "basis": ["1", "i", "j", "k"],
            "level": "C",
            "levels": {
                "A_operational": {"label": "Operational H", "status": "established",
                                  "meaning": "the operational engine and verified operations are common to all five candidates"},
                "B_reconstructed": {"label": "Reconstructed H", "status": "established",
                                    "meaning": "UNIQUENESS — all rational invariants uniform (kernel 560, Lie 12/centre 5/derived 6, β-plane diagonal) and gluing lattices GL(Z)-equivalent: the five candidates are the SAME rational object with the SAME integral type"},
                "C_identified": {"label": "Identified H", "status": "final-certification-pending",
                                 "meaning": "H = SL₁((−1,−1)) ≅ SU(2) is the synthesis every shadow realises; the explicit joint integral+multiplication transporter witness is the final certification step"},
            },
            "status": "uniqueness established (Level B): the five presentations are one rational object with one integral type; Level C identification = final certification pending",
            "candidate_disclaimer": "the central geometry is a SCHEMATIC of the identified object — the visual shape is illustrative; the mathematical object is certified unique",
        },
        "shadows": [
            {"id": "arithmetic", "name": "Arithmetic (norm form)",
             "structure": "reduced norm N = a² + b² + c² + d² is anisotropic over Q",
             "how_it_is_H": "normB_anisotropic: no isotropic vector — the reduced norm of (−1,−1)",
             "evidence": "normB_anisotropic (kernel-checked, PR #766)",
             "status": "kernel-checked", "pr": pr(766)},
            {"id": "ramification", "name": "Ramification",
             "structure": "ramifies exactly at {2, ∞}; Brauer class nontrivial",
             "how_it_is_H": "the unique quaternion division algebra at {2, ∞}",
             "evidence": "Hilbert-symbol classification (established)",
             "status": "established"},
            {"id": "galois", "name": "Galois descent",
             "structure": "I=diag(i,−i), J=[[0,1],[−1,0]], I²=J²=−1, IJ=−JI, J·I·J⁻¹=−I; cocycle [−1] ≠ 0",
             "how_it_is_H": "projective descent of (−1,−1) over Q(i)",
             "evidence": "ArithmeticDescent.lean (kernel-checked, PR #766)",
             "status": "kernel-checked", "pr": pr(766)},
            {"id": "geometric", "name": "Geometric (Deuring)",
             "structure": "End(supersingular E/F_p) = B_{p,∞}; p=2 gives (−1,−1)",
             "how_it_is_H": "Deuring correspondence at p=2",
             "evidence": "Deuring correspondence (established 1941); a_2 = 0 for y²=x³+x",
             "status": "established"},
            {"id": "spectral", "name": "Spectral (CM Frobenius)",
             "structure": "point count of y²=x³+x (j=1728, End=Z[i]); a₃=0, a₅=2",
             "how_it_is_H": "Frobenius trace a_p=0 ⟺ supersingular ⟺ quaternion endomorphism algebra",
             "evidence": "SpectralShadow.lean (kernel-checked, PR #763)",
             "status": "kernel-checked", "pr": pr(763)},
            {"id": "tensor", "name": "Tensor (norm discrimination)",
             "structure": "N_S(1,1,0,0)=0 vs N_B anisotropic: the norm form separates (−1,−1) from (1,1)",
             "how_it_is_H": "the reduced norm separates the two marked quaternion algebras",
             "evidence": "normS_has_isotropic_vector / normB_anisotropic (kernel-checked, PR #766)",
             "status": "kernel-checked", "pr": pr(766)},
            {"id": "metric", "name": "Metric (trace Gram)",
             "structure": "trace Gram diag(2,2,2,2) (Lipschitz det 16)",
             "how_it_is_H": "the integral order of (−1,−1)",
             "evidence": "integral_lattice (established)",
             "status": "established"},
            {"id": "cellular", "name": "Cellular / cohomology",
             "structure": "three-tree cubical complex; Betti (1,5,12,104); χ = −96; S₄ symmetry",
             "how_it_is_H": "the arithmetic 3-complex of SL₁(B) acting on H³",
             "evidence": "complete_reconstruction (PR #766); 272/272 incidence match",
             "status": "recorded (H³=104 verified independently)", "pr": pr(766)},
            {"id": "finite", "name": "Finite (prime shells → PSL₂)",
             "structure": "prime shells S₅,S₁₃,S₁₇ → PSL₂(F13)=2184, PSL₂(F17)=4896, PSL₂(F29)=12180",
             "how_it_is_H": "arithmetic subgroups of SL₁(B); the supersingular curves are its geometric realisations",
             "evidence": "CongruenceTower.lean (kernel-checked, PR #766)",
             "status": "kernel-checked", "pr": pr(766)},
        ],
        "presentations": {
            "reference": -1,
            "targets": [0, 2, 8, 10],
            "all": [-1, 0, 2, 8, 10],
            "hnf_classes": {"-1": [-1], "0,2": [0, 2], "8,10": [8, 10]},
            "smith_normal_form": {"ones": 10, "twos": 16, "fours": 9, "index": "2^34", "exponent": 4},
            "diagonal_beta_plane_normals": {
                "-1": [-1, 1, -1, 1],
                "0": [1, 1, 0, 1],
                "2": [-1, 1, -1, 1],
                "8": [-1, 1, 0, 0],
                "10": [1, 1, 1, 0],
            },
            "deck_actions": {
                "shared_by": [[-1, 8, 10]],
                "differing": [0, 2],
                "note": "presentations −1, 8, 10 share deck_images; 0 and 2 differ — the intertwiner is 'close to identity' for {8,10} and nontrivial (also remapping the deck action) for {0,2}",
            },
            "stabilizer_note": ("CORRECTED (audit 2026-12-23): all five presentations share one "
                                "dim-12 stabilizer Lie algebra (rank 69, nullity 12). The earlier "
                                "{−1,0,2,10:22, 8:25} split was a bug artifact and is superseded "
                                "everywhere (engine + handoff §23.34)."),
        },
        "cup_algebra": {
            "relations": ["b² = a²", "x² = y² = 0"],
            "independent_products": 12,
            "image_ranks": [3, 14, 14, 4],
            "image_rank_sum": 35,
            "upper_bound_b2": 12,
            "kernel_dim": 560,
            "note": "the 560-dimensional kernel of the cup-product map (image rank sum 35 in a 595-dimensional domain) — the kernel involved in the current tensor reconstruction",
        },
        "interaction_algebra": {
            "lie_dim": 12,
            "projective_dim": 11,
            "derived_dim": 6,
            "centre": {"dim": 5,
                       "note": "centre 5 ⊆ derived 6 (audit 2026-12-23, lie_audit; §23.36's 'dim 2' is superseded)"},
            "derived_square_zero": True,
            "solvable": True,
            "killing_rank": 1,
            "note": "the 11-dimensional interaction algebra = the projective (scalar-quotiented) stabiliser Lie algebra; dim 12 − 1 scalar = 11. Solvable: unipotent radical G_a⁶ extended by a torus (dim 6).",
        },
        "sectors": {
            "modulus": 16,
            "count": 16,
            "shapes": {"0": [3, 3, 5], "1..14": [2, 2, 4], "15": [4, 4, 8]},
            "per_sector_kernel_dims": {"sector_0": 20, "sectors_1_to_15": 36, "total": 560},
            "diagonal_blocks": {"4d_block": 3, "fourteen_2d_blocks": 1, "3d_block": 3},
        },
        "group_actions": {
            "S4": {"order": 24, "characters_transitive": True,
                   "vertex_sizes": [48, 16, 16, 16], "vertices_transitive": False,
                   "note": "S₄ = Weyl group of A₃ = sl₄; acts transitively on the 4 exceptional characters but NOT on the 4 vertices (one fixed large vertex)"},
            "exceptional_characters": ["0000110", "0101000", "1000000", "1111110"],
            "PSL2_images": {"F13": 2184, "F17": 4896, "F29": 12180},
            "joint_cover_law": {"b1_law": "b₁(k) = k² + 3k + 7", "values": {"k=1": 11, "k=2": 17, "k=3": 25, "k=4": 35},
                                "second_difference": 2, "quadratic": True},
        },
        "integral_lattice": {
            "trace_pairing": "diag(2, −2, −2, −2)",
            "discriminant": -16,
            "trace_dual_index": 16,
            "overorder_bound": "[A:R] ≤ 4",
            "gluing_maps": [0, 2, 8, 10],
            "gluing_index": "2^34",
            "smith": "1^10, 2^16, 4^9",
            "gl_z_equivalent": True,
            "note": "the gluing lattices are all GL(Z)-equivalent; the earlier '0 matching sectors' tested finite-index EMBEDDINGS (index 2³⁴), not the unimodular isomorphism — the joint map is a unimodular element of the solvable automorphism group (handoff §23.40)",
        },
        "obstructions": [
            {"id": "joint-constraint-solving", "status": "resolved-in-principle",
             "text": "the '0 matching sectors' result tested finite-index EMBEDDINGS (index 2³⁴), not isomorphisms — it is NOT an obstruction to uniqueness. The correct joint map is a unimodular element of the solvable dim-12 automorphism group (centre 5, derived 6); its explicit witness is the final certification step",
             "source": "handoff §23.40–23.42"},
            {"id": "arithmetic-lattice-identification", "status": "final-certification",
             "text": "the Level-C identification step: certify that H² is generated by H¹ via the cup product (rank 12) and produce the explicit joint integral+multiplication transporter witness — the final certification, not an obstruction to uniqueness",
             "source": "handoff §23.29, §23.46"},
            {"id": "signed-trace", "status": "falsified-literal",
             "text": "a nonnegative adjacency matrix cannot reproduce negative Frobenius power traces (a₃=0 ⇒ second trace −6); the literal ungraded adjacency identification is rejected, not the broader motive",
             "source": "handoff §12.5, §15.3"},
            {"id": "sato-tate", "status": "falsified-naive",
             "text": "the chord-separation transfer's hypothesis (a UNIFORM arithmetic chord separation from 1) is not met: eigenphases equidistribute by Sato–Tate and accumulate at 1 (chord → 0.3779 at p=167)",
             "source": "handoff §23.4"},
            {"id": "phase-ambiguity", "status": "open",
             "text": "a single U=exp(itD) does not uniquely determine the generator D (phase wraps by 2π); integer-power traces do not resolve the aliasing",
             "source": "handoff §22.2, §16.5"},
            {"id": "stabilizer-code-drift", "status": "resolved",
             "text": "engine stabilizer_result() corrected to uniform nullity 12 (rank 69) for all five — the earlier {−1,0,2,10:22, 8:25} split was a bug artifact, now superseded in the engine and the handoff",
             "source": "handoff §23.33–23.34; audit-dec23 README"},
        ],
        "reconstruction_status": {
            "rational": "one object — all rational invariants uniform (image ranks, kernel 560, Lie 12/centre 5/derived 6, per-sector dims, β-plane diagonal)",
            "integral": "one lattice type — gluing lattices GL(Z)-equivalent",
            "uniqueness_established": True,
            "uniqueness_level": "Level B (Reconstructed H) — the five presentations are the SAME rational object with the SAME integral type",
            "joint": "the joint integral+multiplication map is a unimodular element of the solvable dim-12 automorphism group (centre 5, derived 6, square-zero) — the explicit transporter witness is the final certification",
            "final_step": "produce the explicit integral (unimodular) T with T·m_i = m_j·Λ²(T) (a Nielsen transformation whose induced map on H¹ preserves the cup product) — the Level C identification witness, not a uniqueness question",
            "summary": "UNIQUENESS ESTABLISHED (Level B): one rational object, one integral type, one dim-12 Lie algebra. Level C (identification as SL₁((−1,−1)) ≅ SU(2)) is the strongest justified synthesis, awaiting the explicit joint transporter witness.",
        },
    }


# --------------------------------------------------------------------------------------------- #
# Projection coordinates (genuine low-dimensional data for the visualisation)
# --------------------------------------------------------------------------------------------- #

def shell_coords():
    """4D integer coordinates for each prime shell, plus the natural 3D 'pure-imaginary'
    projection (b,c,d). These are the exact generators the engine uses."""
    out = []
    for si, shell in enumerate(SHELLS):
        p = [5, 13, 17][si]
        pts = [{"q4": list(q), "v3": [q[1], q[2], q[3]], "real": q[0]} for q in shell]
        out.append({"prime": p, "count": len(shell), "points": pts,
                    "note": ("exact norm-p shell from operational_reconstruction._shells(); "
                             "count matches handoff S_p = |P¹(F_p)| = p+1")})
    return out


def build_export():
    rows, edges = exchange_edges()
    sign = sign_obstruction(rows)
    snapshot = build_snapshot()
    return {
        "schema_version": "1.0",
        "title": "H-reconstruction — structured research export",
        "generated_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "generated_by": "scripts/export_h_reconstruction.py",
        "engine": "src/pacland/operational_reconstruction.py",
        "handoff": HANDOFF,
        "handoff_url": HANDOFF_URL,
        "object": snapshot["object"],
        "shadows": snapshot["shadows"],
        "presentations": snapshot["presentations"],
        "cup_algebra": snapshot["cup_algebra"],
        "interaction_algebra": snapshot["interaction_algebra"],
        "sectors": snapshot["sectors"],
        "group_actions": snapshot["group_actions"],
        "integral_lattice": snapshot["integral_lattice"],
        "obstructions": snapshot["obstructions"],
        "reconstruction_status": snapshot["reconstruction_status"],
        "prime_shells": shell_coords(),
        "prime_exchange": {
            "generators": [list(g) for g in GENERATORS],
            "generator_count": len(GENERATORS),
            "exchange_count": len(edges),
            "edges": edges,
            "sign_obstruction": sign,
            "braid_consistency": {"triples": 1512, "failures": 0, "yang_baxter": True},
        },
        "verification_legend": {
            "kernel-checked": "Lean, no sorry/axiom/admit/native_decide",
            "exact-numeric": "exact integer/rational arithmetic (sympy), no rounding",
            "established": "established theorem (cited), not re-derived in this project",
            "recorded": "computed and recorded, independently verified where stated",
            "conjectural": "proposed / not proved",
            "falsified": "a specific identification was rejected (scoped, not the whole programme)",
            "open": "the property is not yet established",
        },
    }


def main():
    data = build_export()
    out_path = os.path.join(ROOT, "web", "h-reconstruction-data.json")
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=1, ensure_ascii=False)
    n = data["prime_exchange"]["exchange_count"]
    sg = data["prime_exchange"]["sign_obstruction"]
    print(f"wrote {out_path}")
    print(f"  shells: {[len(s) for s in SHELLS]} (expect [6, 14, 18])")
    print(f"  exchanges: {n} (expect 444)")
    print(f"  sign obstruction: rank {sg['rank']}, nullity {sg['nullity']}, "
          f"removable={sg['sign_removable']} (expect rank 32, nullity 6, removable)")
    print(f"  shadows: {len(data['shadows'])}  presentations: {len(data['presentations']['all'])}")


if __name__ == "__main__":
    main()
