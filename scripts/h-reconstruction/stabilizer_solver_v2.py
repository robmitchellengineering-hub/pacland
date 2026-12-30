import json, sympy as s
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
    return B, Q, W, a, gs

def cup_value(W, a, u, v, c, e, Q):
    vals = []
    for w in W:
        t = 0; p = 0; q = 0; area = 0
        for g, sg in w:
            z = t ^ a[g]; base = t if sg == 1 else z
            x = sg*sign(c, base)*u[g]; y = sg*sign(e, base)*v[g]
            area += p*y - q*x; p += x; q += y; t = z
        vals.append(area/2)
    return Q[c^e] * s.Matrix(vals)

def solve(d, f):
    B, Q, W, a, gs = extract(d, f)
    mult = [len(B[c]) for c in range(16)]
    total = sum(mult)
    # global basis index of (c, i)
    gidx = {}; k = 0
    for c in range(16):
        for i in range(mult[c]):
            gidx[(c, i)] = k; k += 1
    # --- build the domain for each XOR sector s: pairs (c,e,i,j) with c<=e, c^e=s, (c==e -> i<j) ---
    domain = {}  # s -> list of (global pair index, (c,e,i,j), cup vector)
    for c in range(16):
        for e in range(c, 16):
            s_ = c ^ e
            for i in range(mult[c]):
                for j in range(mult[e]):
                    if c == e and i >= j: continue
                    # cup vector for this pair
                    vec = cup_value(W, a, B[c][i], B[e][j], c, e, Q)
                    domain.setdefault(s_, []).append((c, e, i, j, vec))
    # --- for each XOR sector, build the full tensor T_s (hstack of cup vectors) and kernel K_s ---
    Ts = {}; Ks = {}
    for s_ in range(16):
        entries = domain.get(s_, [])
        if not entries:
            Ts[s_] = s.Matrix([]); Ks[s_] = []; continue
        T = s.Matrix.hstack(*[e[4] for e in entries])
        Ts[s_] = T
        Ks[s_] = T.nullspace()
    # total domain dim check
    total_domain = sum(len(domain.get(s_, [])) for s_ in range(16))
    assert total_domain == 595, f"domain dim {total_domain}"
    total_kernel = sum(len(Ks[s_]) for s_ in range(16))
    assert total_kernel == 560, f"kernel dim {total_kernel}"
    # --- 81 elementary endomorphisms (full 35x35) ---
    elems = []
    for c0 in range(16):
        m = mult[c0]
        for i0 in range(m):
            for j0 in range(m):
                D = s.zeros(total, total)
                D[gidx[(c0,i0)], gidx[(c0,j0)]] = 1
                elems.append((c0, i0, j0, D))
    assert len(elems) == 81
    # --- build the constraint matrix with FIXED global row coordinates ---
    # global row coordinate: for each XOR sector s, each kernel vector k, the value (T_s L_D k) in W_s
    # assemble the constraint columns for each elementary D
    constraint_cols = []
    for (c0, i0, j0, D) in elems:
        col_parts = []
        for s_ in range(16):
            entries = domain.get(s_, [])
            if not entries: continue
            K = Ks[s_]
            if not K: continue
            T = Ts[s_]
            # build L_D on this sector's domain (size n_pairs)
            n_pairs = len(entries)
            LD = s.zeros(n_pairs, n_pairs)
            # map each basis pair to its image under L_D = D∧1 + 1∧D
            for idx1, (c, e, i, j, vec) in enumerate(entries):
                # term 1: (D u_i) ∧ u_j  = u_{i0} ∧ u_j if c==c0 and i==j0
                if c == c0 and i == j0:
                    # u_{i0} ∧ u_j: find its basis index
                    tgt = (c0, e, i0, j)
                    # antisymmetry: if c0==e, the basis is i<j; if i0>j need sign
                    if c0 == e and i0 > j:
                        # u_{i0}∧u_j = -u_j∧u_{i0}
                        tt = (e, c0, j, i0)
                        for idx2, (c2, e2, i2, j2, _) in enumerate(entries):
                            if (c2, e2, i2, j2) == tt:
                                LD[idx2, idx1] += -1
                    else:
                        for idx2, (c2, e2, i2, j2, _) in enumerate(entries):
                            if (c2, e2, i2, j2) == (c0, e, i0, j):
                                LD[idx2, idx1] += 1
                # term 2: u_i ∧ (D u_j) = u_i ∧ u_{i0} if e==c0 and j==j0
                if e == c0 and j == j0:
                    tgt = (c, c0, i, i0)
                    if c == c0 and i > i0:
                        tt = (c0, c, i0, i)
                        for idx2, (c2, e2, i2, j2, _) in enumerate(entries):
                            if (c2, e2, i2, j2) == tt:
                                LD[idx2, idx1] += -1
                    else:
                        for idx2, (c2, e2, i2, j2, _) in enumerate(entries):
                            if (c2, e2, i2, j2) == (c, c0, i, i0):
                                LD[idx2, idx1] += 1
            # constraint: T_s LD K_s
            for kvec in K:
                col_parts.append(T * LD * kvec)
        if col_parts:
            constraint_cols.append(s.Matrix.vstack(*col_parts))
        else:
            constraint_cols.append(s.zeros(1, 1))
    maxh = max(c.rows for c in constraint_cols)
    M = s.Matrix.hstack(*[s.Matrix.vstack(c, s.zeros(maxh - c.rows, 1)) if c.rows < maxh else c for c in constraint_cols])
    rank = M.rank()
    nullity = 81 - rank
    return dict(index=d['index'], rank=rank, nullity=nullity, domain_dim=total_domain, kernel_dim=total_kernel)

print("=== corrected stabilizer (v2) ===")
results = []
for d, f in zip(data, fox):
    r = solve(d, f)
    results.append(r)
    print(f"  index {r['index']}: domain {r['domain_dim']}, kernel {r['kernel_dim']}, rank {r['rank']}, nullity {r['nullity']}")
json.dump(results, open(P/'stabilizer-result-v2.json','w'), indent=1)
