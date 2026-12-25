"""Verify the cocycle-transport R (35x35) preserves the cup kernel: Λ²(R) K_{-1} = K_0."""
import json, sympy as s
from pathlib import Path
import cocycle_transport2 as ct  # reuse its R? No—recompute here cleanly.
