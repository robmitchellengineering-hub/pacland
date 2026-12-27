"""Binary lift discrimination for the fixed presentation-0, slope-2 marking."""
import json
from pathlib import Path

from sympy import Matrix, ZZ
from sympy.matrices.normalforms import smith_normal_form

from cube_action import GEN, WORDS, E, coordinates
from flat_holonomy import norm, primitive
from gate_paths import PATHS

HERE = Path(__file__).resolve().parent
BITS = {g:1<<i for i,g in enumerate(GEN)}
ANCHORS = [[19], *PATHS.values()]


def mask(word):
    value = 0
    for g in word:
        value ^= BITS[abs(g)]
    return value


def lifts(equivariant):
    """Enumerate the binary kernel of the relators and optional word symmetries."""
    rows = [mask(w) for w in WORDS]
    if equivariant:
        perms = json.loads((HERE/"certificate.json").read_text())["permutations"]
        if len(perms)!=24:
            raise ArithmeticError("incomplete symmetry certificate")
        for p in perms:
            rows.extend(mask([g]+w) for g,w in zip(GEN,p["forward"],strict=True))
    pivots = {}
    for r in rows:
        while r:
            b = r & -r
            if b not in pivots:
                pivots[b] = r
                break
            r ^= pivots[b]
    kernel = [0]
    for b in BITS.values():
        if b not in pivots:
            x = b
            for i in sorted(pivots,reverse=True):
                if (x & pivots[i]).bit_count()%2:
                    x |= i
            kernel += [v^x for v in kernel]
    if len(kernel)!=(4 if equivariant else 128) or any(
            (v&r).bit_count()%2 for r in rows for v in kernel):
        raise ArithmeticError("wrong lift space")
    return kernel


def parity(value,p):
    if value<=0:
        raise ValueError("positive norm required")
    bit = 0
    while value%p==0:
        bit ^= 1
        value //= p
    return bit


def characters(vector):
    coords = coordinates()
    c,x = (sum(BITS[g] for g,v in coords.items() if v[j]%2) for j in (0,1))
    norms = {g:norm(vector([g])["slope_2"]) for g in GEN}
    a,b,d = (sum(BITS[g] for g,n in norms.items() if parity(n,p)) for p in (5,13,17))
    if (a,b,d)!=(c,c^x,c) or set(lifts(True))!={0,c,x,c^x}:
        raise ArithmeticError("norm and lattice characters disagree")
    return {0:"base", c:"chi5", c^x:"chi13", x:"chi5+chi13"}


def predicted(twist, word, base):
    sign = -1 if (twist & mask(word)).bit_count()%2 else 1
    return [sign*x for x in base]


def trace_sign(q):
    return (q[0]>0)-(q[0]<0)


def signs(observations=None, equivariant=True, probe=None):
    """Resolve sign twists from signed traces or quaternions in a fixed frame."""
    from h_words import representations, validate_words
    if observations is None:
        observations = []
    if type(equivariant) is not bool or not isinstance(observations,list):
        raise ValueError("expected boolean equivariant and array observations")
    vector = representations()
    names = characters(vector)
    if any(not vector([g])["slope_2"][0] for g in GEN):
        raise ArithmeticError("zero generator trace breaks signed-trace plan")
    live = lifts(equivariant)
    history = []
    for reading in observations:
        if not isinstance(reading,dict) or set(reading) not in (
                {"word","quaternion"},{"word","trace_sign"}):
            raise ValueError("each observation needs word and exactly one of quaternion or trace_sign")
        w = reading["word"]
        validate_words([w])
        base = vector(w)["slope_2"]
        if "trace_sign" in reading:
            value = reading["trace_sign"]
            if type(value) is not int or value not in (-1,0,1):
                raise ValueError("trace_sign must be -1, 0 or 1")
            live = [t for t in live if trace_sign(predicted(t,w,base))==value]
        else:
            q = reading["quaternion"]
            if (not isinstance(q,list) or len(q)!=4 or any(type(x)!=int for x in q)
                    or not any(q)):
                raise ValueError("use a nonzero signed quaternion with four integer entries")
            q = list(primitive(q))
            live = [t for t in live if predicted(t,w,base)==q]
        history.append(len(live))

    # The survivors form an affine binary space. A splitting coordinate
    # halves its size. Conditioning on either sign gives the same directions.
    plan = []
    subset = live
    for g,b in BITS.items():
        parts = [t for t in subset if t&b]
        if 0<len(parts)<len(subset):
            if len(parts)*2!=len(subset):
                raise ArithmeticError("sign partition not balanced")
            plan.append([g])
            subset = parts

    def label(t):
        return names.get(t, "mask:"+hex(t))

    def outcomes(w):
        validate_words([w])
        base = vector(w)["slope_2"]
        values = {label(t):predicted(t,w,base) for t in live}
        return dict(word=w, predictions=values,
                    trace_signs={name:trace_sign(q) for name,q in values.items()})

    result = dict(scope="slope 2, signed presentation-0 frame", equivariant=equivariant,
                  status="inconsistent" if not live else "unique" if len(live)==1 else "ambiguous",
                  survivors=[label(t) for t in live], counts_after_readings=history,
                  minimum_additional_signs=len(plan) if live else None,
                  plan=plan, next_observation=outcomes(plan[0]) if plan else None)
    if not equivariant:
        result["mask_bit_order"] = GEN
    if probe is not None:
        result["probe"] = outcomes(probe)
    return result


def verify():
    from h_words import representations
    vector = representations()
    named = characters(vector)
    if vector([1])["deck"]!=0:
        raise ArithmeticError("expected a deck-trivial sign discriminator")
    rows = Matrix([[w.count(g)-w.count(-g) for g in GEN] for w in ANCHORS])
    smith = smith_normal_form(E.col_join(rows),domain=ZZ)
    if list(map(abs,smith.diagonal())) != [1]*21+[2]*4:
        raise ArithmeticError("full abelianization quotient mismatch")
    linear = rows*Matrix([coordinates()[g] for g in GEN])
    if linear.det()!=2 or list(map(abs,smith_normal_form(linear,domain=ZZ).diagonal()))!=[1,1,1,2]:
        raise ArithmeticError("free lattice quotient mismatch")
    for eq,counts in ((False,[128,16,8]),(True,[4,2,1])):
        candidates = lifts(eq)
        found = [len(candidates)]
        for words in (ANCHORS,[[1]]):
            candidates = [t for t in candidates if all((t&mask(w)).bit_count()%2==0 for w in words)]
            found.append(len(candidates))
            if eq and words is ANCHORS and {named[t] for t in candidates}!={"base","chi5+chi13"}:
                raise ArithmeticError("wrong residual sign")
        if found!=counts:
            raise ArithmeticError("wrong survivor count")
    print("PASS gate index 2, full quotient (Z/2)^4, 25 norm checks, lift counts 4/2/1 and 128/16/8")


if __name__=="__main__":
    verify()
