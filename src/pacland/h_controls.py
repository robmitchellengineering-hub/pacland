"""Matched-object distinctiveness controls (blinded experiment F).

Does the stabiliser dimension genuinely distinguish a structured tensor from matched perturbations
and unrelated objects? The Levi-Civita tensor's sl(3) symmetry is sharp (a single-entry
perturbation collapses it) and scale-invariant (rescaling leaves it unchanged), while an unrelated
symmetric tensor has a different stabiliser. These are matched negative controls, not H-specific.
"""
from __future__ import annotations
import copy, itertools
from .h_tensor_stabilizer import stabilizer_of_cubic_tensor


def _levi_civita(n=3):
    def sign(p):
        inv = sum(1 for i in range(n) for j in range(i+1, n) if p[i] > p[j])
        return 1 if inv % 2 == 0 else -1
    eps = [[[0]*n for _ in range(n)] for _ in range(n)]
    for p in itertools.permutations(range(n)):
        eps[p[0]][p[1]][p[2]] = sign(p)
    return eps


def distinctiveness_controls(n=3):
    eps = _levi_civita(n)
    base = stabilizer_of_cubic_tensor(eps)["dimension"]
    pert = copy.deepcopy(eps); pert[0][1][2] += 1
    d_pert = stabilizer_of_cubic_tensor(pert)["dimension"]
    scaled = [[[3*x for x in row] for row in sl] for sl in eps]
    d_scale = stabilizer_of_cubic_tensor(scaled)["dimension"]
    symm = [[[1]*n for _ in range(n)] for _ in range(n)]
    d_symm = stabilizer_of_cubic_tensor(symm)["dimension"]
    return {
        "levi_civita_stabiliser": base,
        "perturbed_one_entry": d_pert,
        "rescaled_by_3": d_scale,
        "unrelated_symmetric_tensor": d_symm,
        "distinctive": (base > d_pert) and (d_scale == base) and (d_symm != base),
        "interpretation": "stabiliser dimension is a sharp, scale-invariant invariant that separates the structured tensor from perturbations and unrelated objects",
        "scope": "matched negative controls; shows the stabiliser is a genuine distinguisher, NOT an identification of H",
    }
