import json, itertools, sympy as s
from pathlib import Path
P = Path('/tmp/h-recon-inputs')
data = json.loads((P/'PACLAND-recovered-presentations.json').read_text())
fox = json.loads((P/'PACLAND-group-ring-filter.json').read_text())

def sign(c, t): return (-1)**(bin(c & t).count('1') % 2)

def extract(d, f):
    a = d['deck_images']; gs = d['generators']
    W = [[(gs.index(abs(x)), 1 if x > 0 else -1) for x in w if abs(x) in gs] for w in d['words']]
    B = []; Q = []
    for c in range(16):
        A = s.Matrix([[sum(v*sign(c,t) for t,v in enumerate(z)) for z in row] for row in f['fox']])
        cob = s.Matrix([sign(c,t)-1 for t in a])
        ns = A.nullspace(); basis = [] if c == 0 else [cob]; keep = []
        for v in ns:
            if s.Matrix.hstack(*(basis+[v])).rank() > len(basis): basis.append(v); keep.append(v)
        B.append(keep); Q.append(s.Matrix.hstack(*A.T.nullspace()).T)
    # tensors: for each pair (c,e), the map V_c ⊗ V_e -> W_{c^e}
    # represent as a list of (vec) indexed by (i,j)
    tensors = {}  # (c,e) -> matrix whose columns are the images of basis pairs (i,j)
    for c in range(16):
        for e in range(c, 16):
            cols_ = []
            for i in range(len(B[c])):
                for j in range(len(B[e])):
                    if c == e and i >= j: continue
                    u = B[c][i]; v = B[e][j]
                    vals = []
                    for w in W:
                        t = 0; p = 0; q = 0; area = 0
                        for g, sg in w:
                            z = t ^ a[g]; base = t if sg == 1 else z
                            x = sg*sign(c, base)*u[g]; y = sg*sign(e, base)*v[g]
                            area += p*y - q*x; p += x; q += y; t = z
                        vals.append(area/2)
                    cols_.append(Q[c^e] * s.Matrix(vals))
            tensors[(c, e)] = s.Matrix.hstack(*cols_) if cols_ else s.Matrix([])
    return B, Q, tensors

def elementary_D(mult):
    # the 81 elementary endomorphisms, each a dict block -> matrix
    elems = []
    for c in range(16):
        m = mult[c]
        for i in range(m):
            for j in range(m):
                D = s.zeros(sum(mult), sum(mult))
                off = sum(mult[:c])
                D[off+i, off+j] = 1
                elems.append((c, i, j, D))
    return elems

def block_basis_vectors(B):
    # a list of (c, i) -> the global basis index in V
    idx = {}
    k = 0
    for c in range(16):
        for i in range(len(B[c])):
            idx[(c, i)] = k; k += 1
    return idx

print("=== 81-variable stabilizer (infinitesimal rigidity) ===")
for d, f in zip(data, fox):
    B, Q, tensors = extract(d, f)
    idx = d['index']
    mult = [len(B[c]) for c in range(16)]
    gidx = block_basis_vectors(B)
    elems = elementary_D(mult)
    assert len(elems) == 81
    # build the constraint: for each elementary D, and each pair (c,e), and each kernel vector k of the
    # tensor T_{ce}, compute T_{ce} L_D k. Concatenate -> a column. Assemble 81 columns.
    # L_D on V_c⊗V_e: (D⊗1 + 1⊗D) = D_c ⊗ I_e + I_c ⊗ D_e.
    # Kernel of T_{ce} = nullspace of tensors[(c,e)].
    constraint_cols = []
    for (c0, i0, j0, D) in elems:
        col_parts = []
        for (c, e), T in tensors.items():
            if T.shape == (0, 0) or T.shape[1] == 0: continue
            # does D act on block c or e?
            if c0 not in (c, e): continue
            # kernel of T
            ker = T.nullspace()
            if not ker: continue
            # L_D on the basis pairs: relabel. Build the L_D matrix on V_c⊗V_e.
            # basis pairs (i,j) for i in mult[c], j in mult[e], excluding (c==e and i>=j)
            pair_idx = {}
            k = 0
            for i in range(mult[c]):
                for j in range(mult[e]):
                    if c == e and i >= j: continue
                    pair_idx[(i, j)] = k; k += 1
            n_pairs = k
            LD = s.zeros(n_pairs, n_pairs)
            for i in range(mult[c]):
                for j in range(mult[e]):
                    if c == e and i >= j: continue
                    # D⊗1: D maps (i0?) ... D is E_{i0,j0} in block c0.
                    # if c == c0: D u_i = u_{i0} if i==j0 else 0
                    if c == c0:
                        if i == j0:  # D u_{j0} = u_{i0}
                            target = (i0, j)
                            if target in pair_idx:
                                LD[pair_idx[target], pair_idx[(i, j)]] += 1
                    # 1⊗D: D v_j = v_{i0} if j==j0
                    if e == c0:
                        if j == j0:
                            target = (i, i0)
                            if target in pair_idx:
                                LD[pair_idx[target], pair_idx[(i, j)]] += 1
            # constraint: T · LD · k = 0 for all k in ker
            for kvec in ker:
                part = T * LD * kvec
                col_parts.append(part)
        if col_parts:
            col = s.Matrix.vstack(*col_parts)
            constraint_cols.append(col)
        else:
            constraint_cols.append(s.Matrix([0]))
    # assemble: align all columns to the same height
    maxh = max(c.rows for c in constraint_cols)
    M = s.Matrix.hstack(*[s.Matrix.vstack(c, s.zeros(maxh - c.rows, 1)) if c.rows < maxh else c for c in constraint_cols])
    rank = M.rank(); nullity = 81 - rank
    print(f"  index {idx}: constraint rank {rank}, nullity {nullity} (Lie algebra dim), scalar survives (>=1)")
