#!/usr/bin/env python3
"""Replay: the general cubic-tensor stabiliser engine on three known-answer tensors."""
import itertools, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "src"))
from pacland.h_tensor_stabilizer import stabilizer_of_cubic_tensor

# 1. zero tensor -> full gl(n), dim n^2
z = [[[0,0],[0,0]], [[0,0],[0,0]]]
assert stabilizer_of_cubic_tensor(z)["dimension"] == 4
# 2. delta tensor (T[i,j,k]=1 iff i=j=k) -> {0}, dim 0
d = [[[1,0],[0,0]], [[0,0],[0,1]]]
assert stabilizer_of_cubic_tensor(d)["dimension"] == 0
# 3. Levi-Civita epsilon in 3 dims -> sl(3), dim 8
def sign(p):
    inv = sum(1 for i in range(3) for j in range(i+1,3) if p[i] > p[j])
    return 1 if inv % 2 == 0 else -1
eps = [[[0,0,0],[0,0,0],[0,0,0]] for _ in range(3)]
for p in itertools.permutations(range(3)):
    eps[p[0]][p[1]][p[2]] = sign(p)
assert stabilizer_of_cubic_tensor(eps)["dimension"] == 8
print("PASS tensor stabiliser: zero->gl(2)=4, delta->{0}=0, Levi-Civita->sl(3)=8 (general-purpose, not hardcoded)")
