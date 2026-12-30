"""The integral deck-intertwiner frontier — module-ized Dec-30 computations.

Submodules (import on demand — each performs its exact GF(2)/integral computation
and reads the pinned certificates from ``docs/research``):

- ``integral_lift_cut``: exact 2-saturation of the integral deck-intertwiner lattice.
- ``involution_normalizer_exhaust``: affine quadratic reduction of involution fibers.
- ``discover_actual_quotient``: actual Q actions from the surviving normalizers.

These are the working tools that advance the frontier; they are not Lean-proved
claims. Requires Python >= 3.10 (``int.bit_count``) and sympy + numpy.
"""
