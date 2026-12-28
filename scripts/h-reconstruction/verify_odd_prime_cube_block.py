#!/usr/bin/env python3
"""Replay: the odd-prime cube block determinant is 16 (exact sympy)."""
import sympy as sp
rows = [
[-1,0,0,0,0,0,1,0,0,0,0,0],
[0,0,0,0,0,-1,0,0,0,0,0,1],
[0,1,0,0,0,0,0,1,0,0,0,0],
[0,0,0,0,-1,0,0,0,0,0,-1,0],
[0,0,1,0,-1,0,0,0,0,0,0,0],
[0,0,0,0,0,0,0,1,0,-1,0,0],
[0,0,0,1,0,1,0,0,0,0,0,0],
[0,0,0,0,0,0,-1,0,-1,0,0,0],
[-1,0,0,0,0,0,0,0,1,0,0,0],
[0,1,0,0,0,0,0,0,0,-1,0,0],
[0,0,-1,0,0,0,0,0,0,0,1,0],
[0,0,0,1,0,0,0,0,0,0,0,-1],
]
M = sp.Matrix(rows)
det = int(M.det())
assert abs(det) == 16, det
print(f"PASS cube block det = {det} (invertible modulo every odd prime)")
