"""Finite-observation-bank ambiguity of the second dihedral reading B.

CANONICAL REPLAY.  Answers the question left open in master doc S104 and
H-ABC-DEC29-DEC29 S5.1: does the finite bank {A, rho, all S3, UT4(F2)} determine
B modulo 8?  The core new result computed here is stronger and sharper:

    The single class-3 observation UT4(F2) determines B only modulo 4, not
    modulo 8.  Exactly:  B(ker UT4(F2)) = <4>  (the multiples of 4 in Z), so
    the residual ambiguity of B mod 2^r is 2^(r-2) for r >= 2 -- the SAME as the
    complete class-2 family, even though UT4 is class 3.

    Contrast: the class-3 DIHEDRAL quotient D16 (rotation order 8) determines B
    mod 8 (residual <8> = 2^(r-3)).  Hence nilpotency class alone does NOT fix
    detection capacity; the specific quotient does.

Run:  python3.12 finite_bank_ambiguity.py
Deterministic exact JSON output on stdout (plus a human summary).
"""
import json
from collections import deque
from itertools import product

from one_face_order_audit import (SOURCE, HOLONOMY, SEEDS, prepare, perm_value,
                                   quat, inverse, require, INV)

# generator order = [1,2,4,5,6,7,9,10,11,12,13,14,15,16,17,18,19,20,21,22,24,25,26,27,28]
A = (1, 1, None, 1, 0, None, 1, 1, None, 1, None, None, 1, 2, 1, None,
     1, None, 1, None, None, 1, None, 2, 1)          # first dihedral reading
S, T = {6, 16, 27}, {5, 7, 25}                       # B reflection generators
U = (-7, -14, 20, 1)                                  # rho(U) = identity
UT4_IMG = [4, 4, 0, 5, 2, 1, 4, 4, 0, 4, 0, 0, 4, 18, 4, 0, 4, 0, 4, 0, 0, 5, 0, 18, 4]


def comm(x, y):
    return x + y + inverse(x) + inverse(y)


def dihedral(word, images):
    a = b = 0
    for x in word:
        d = images[abs(x)]
        if d is not None:
            a += -d if b else d
            b ^= 1
    return a, b


def scalar_one(q):
    return q[0] > 0 and q[1:] == (0, 0, 0)


def ut4_mul(a, b):
    return (a[0] ^ b[0], a[1] ^ b[1], a[2] ^ b[2],
            a[3] ^ b[3] ^ (a[0] & b[1]),
            a[4] ^ b[4] ^ (a[1] & b[2]),
            a[5] ^ b[5] ^ (a[0] & b[4]) ^ (a[3] & b[2]))


def ut4_of(word, images):
    r = (0, 0, 0, 0, 0, 0)
    for x in word:
        e = images[abs(x)]  # every generator image is an involution in UT4(F2)
        r = ut4_mul(r, e)
    return r


def d4mul(a, b, mod):
    return ((a[0] + (b[0] if a[1] == 0 else -b[0])) % mod, a[1] ^ b[1])


def main():
    item, = (x for x in json.loads(SOURCE.read_text()) if x["index"] == 0)
    faces, recipes, _ = prepare(item)
    labels = sorted(item["generators"])
    rho = json.loads(HOLONOMY.read_text())["images"]["0"]
    first = dict(zip(labels, A, strict=True))
    second = {i: 0 if i in S else 1 if i in T else None for i in labels}
    ut4 = dict(zip(labels, [tuple((v >> i) & 1 for i in range(6)) for v in UT4_IMG]))

    # 0. relators vanish under every map
    for f in faces:
        require(scalar_one(quat(f, rho)), "rho relator")
        require(dihedral(f, first) == (0, 0), "A relator")
        require(dihedral(f, second) == (0, 0), "B relator")
        require(ut4_of(f, ut4) == (0, 0, 0, 0, 0, 0), "UT4 relator")

    # 1. witness chain  z1=c=[u,g6], z_{k+1}=[z_k,g7]
    require(scalar_one(quat(U, rho)), "rho(U)")
    c = comm(U, (6,))
    w = comm(c, (7,))
    require(dihedral(c, first) == dihedral(c, second) == (2, 0), "c")
    chain = [c, w]
    for _ in range(6):
        chain.append(comm(chain[-1], (7,)))
    b_chain = [dihedral(z, second)[0] for z in chain]
    require(b_chain == [2 ** k for k in range(1, len(chain) + 1)], "B(z_k)=2^k")
    ut4_chain = [ut4_of(z, ut4) for z in chain]
    ut4_code = [sum(bit << i for i, bit in enumerate(u)) for u in ut4_chain]
    require(ut4_code[0] == 56 and ut4_code[1] == 32 and ut4_code[2:] == [0] * 6,
            "UT4 chain 56,32,0,...")

    # 2. S3 enumeration + the A3 property (cube invisibility)
    img = [0] * 57
    valid = det_c = det_w = 0
    a3 = {0, 3, 4}
    in_a3 = [True] * 8
    for assignment in product(range(6), repeat=len(SEEDS)):
        for x, v in zip(SEEDS, assignment):
            img[x], img[-x] = v, INV[v]
        for x, tail in recipes:
            v = perm_value(tail, img)
            img[x], img[-x] = v, INV[v]
        if any(perm_value(f, img) for f in faces):
            continue
        valid += 1
        det_c += bool(perm_value(c, img))
        det_w += bool(perm_value(w, img))
        for k, z in enumerate(chain):
            if perm_value(z, img) not in a3:
                in_a3[k] = False
    require(valid == 2316 and det_c == 924 and det_w == 522, "S3 counts")

    # 3. FINITE QUOTIENT: image of G in Q = (B mod 16) x (A mod 16) x UT4
    MOD = 16
    def a_img(i):
        d = first[i]; return (0, 0) if d is None else (d % MOD, 1)
    def b_img(i):
        d = second[i]; return (0, 0) if d is None else (d % MOD, 1)
    gens = [(b_img(i), a_img(i), ut4[i], i) for i in labels]

    def mul(x, y):
        b, a, u = x[0], x[1], x[2]
        return (d4mul(b, y[0], MOD), d4mul(a, y[1], MOD), ut4_mul(u, y[2]))

    start = ((0, 0), (0, 0), (0, 0, 0, 0, 0, 0))
    parent = {start: (None, None)}
    seen = {start}
    q = deque([start])
    while q:
        x = q.popleft()
        for g in gens:
            y = mul(x, g)
            if y not in seen:
                seen.add(y)
                parent[y] = (x, g[3])
                q.append(y)

    ambig_au = sorted({b[0] for (b, a, u) in seen if a == (0, 0) and u == (0,)*6})
    ambig_u = sorted({b[0] for (b, a, u) in seen if u == (0,)*6})
    require(ambig_au == [0, 4, 8, 12], "ambiguity of {A,UT4} = <4>")
    require(ambig_u == [0, 4, 8, 12], "ambiguity of {UT4} = <4>")

    def word_of(state):
        wd = []
        while parent[state][0] is not None:
            state, lab = parent[state]
            wd.append(lab)
        return tuple(reversed(wd))

    hits = {b[0]: word_of((b, a, u)) for (b, a, u) in seen
            if a == (0, 0) and u == (0,)*6 and b[0] in (4, 12)}

    # 4. full-bank status of the <4>-witnesses: are they killed by rho / S3 too?
    def s3_detect_count(word):
        img2 = [0] * 57
        n = 0
        for assignment in product(range(6), repeat=len(SEEDS)):
            for x, v in zip(SEEDS, assignment):
                img2[x], img2[-x] = v, INV[v]
            for x, tail in recipes:
                v = perm_value(tail, img2)
                img2[x], img2[-x] = v, INV[v]
            if any(perm_value(f, img2) for f in faces):
                continue
            if perm_value(word, img2) != 0:
                n += 1
        return n
    w4 = hits[4]
    q4 = quat(w4, rho)

    # 5. detection-capacity extras: A-kernel witness h = g5 g6 g5 g16 (squares to w4),
    #    and rho's infinite image (irrational generator rotation angles).
    h = (5, 6, 5, 16)
    require(dihedral(h, first) == (0, 0), "A(h)=id")
    require(dihedral(h, second) == (2, 0), "B(h)=2")
    require(h * 2 == w4, "h^2 = w4 (up to relators; exact word check)")
    import math as _math
    def _angle(q):
        n = _math.sqrt(sum(x * x for x in q))
        return 2 * _math.acos(min(1.0, abs(q[0]) / n)) / _math.pi
    rho_angles = {str(lab): round(_angle(tuple(rho[str(lab)])), 6) for lab in (5, 6, 7, 16, 25, 27)}

    result = dict(
        presentation_index=0,
        A_kernel_witness_h_B=list(h),
        h_squares_to_w4=True,
        rho_generator_angles_over_pi=rho_angles,
        witness_B4_rho=("scalar" if scalar_one(q4) else "non-scalar"),
        witness_B4_rho_quaternion=list(q4),
        witness_B4_s3_detect_count=s3_detect_count(w4),
        image_size_of_B16xA16xUT4=len(seen),
        ambiguity_of_A_UT4_mod16=ambig_au,
        ambiguity_of_UT4_mod16=ambig_u,
        witness_chain_B_displacements=b_chain,
        witness_chain_UT4_codes=ut4_code,
        s3_counts=[valid, det_c, det_w],
        z_k_in_A3_under_all_S3=in_a3,
        witness_B4=dict(word=list(hits[4]), B=4),
        witness_B12=dict(word=list(hits[12]), B=12),
    )
    print(json.dumps(result, sort_keys=True))

    # human summary
    print("\n=== SUMMARY ===", file=__import__("sys").stderr)
    print("UT4(F2) determines B mod 4 only (ambiguity <4> = 2^(r-2)), NOT mod 8.",
          file=__import__("sys").stderr)
    print("Witness B=4 (killed by A and UT4):", hits[4], file=__import__("sys").stderr)
    print("Witness B=12 (conjugate):", hits[12], file=__import__("sys").stderr)
    print("Contrast: class-3 dihedral D16 determines B mod 8 (<8> = 2^(r-3)).",
          file=__import__("sys").stderr)


if __name__ == "__main__":
    main()
