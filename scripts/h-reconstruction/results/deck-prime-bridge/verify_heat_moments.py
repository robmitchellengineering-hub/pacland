"""Independent exact controls for h heat-moments. Works with python -O."""
import random
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[4]/"src"))
import sympy as s
from pacland.h_heat_moments import audit, _psd
from pacland.h_spectral_ambiguity import ambiguity

Q = s.Rational
def check(b, msg):
    if not b:
        raise ArithmeticError(msg)

def encode(mats):
    def entry(x):
        x = s.expand_complex(x)
        r, i = x.as_real_imag()
        return [str(r),str(i)] if i else str(r)
    return [[[entry(v) for v in row] for row in m.tolist()] for m in mats]

def scalar_spectrum(atoms, n):
    # Input weights are drops. Return weights divide by 1-s.
    return [s.Matrix([[sum(Q(w)*Q(x)**j/(1-Q(x)) for x,w in atoms)]]) for j in range(n)]

def verify_witness(result, mats, key):
    z = result["checks"][key]
    check(z["status"] == "negative", "expected negative form")
    cs = [s.Matrix([Q(x[0])+s.I*Q(x[1]) if isinstance(x,list) else Q(x) for x in row])
          for row in z["witness"]]
    D = [a-b for a,b in zip(mats,mats[1:])]
    q = Q(result["q"])
    forms={"gram":lambda k:D[k], "positive":lambda k:D[k+1],
           "contraction":lambda k:D[k]-D[k+1],
           "requested_rate":lambda k:q*D[k]-D[k+1]}
    y = s.simplify(sum((u.H*forms[key](i+j)*v)[0] for i,u in enumerate(cs) for j,v in enumerate(cs)))
    check(y == Q(z["center_form"]) < 0 and Q(z["upper_form"]) < 0, "certificate replay")

def run():
    # Cross-preparation slow mode: separate diagonal tests pass, their sum fails.
    A = s.Matrix([[Q(1,2),Q(1,4)],[Q(1,4),Q(1,2)]])
    mats = [(s.eye(2)-A).inv()*A**j for j in range(5)]
    q = "2/3"
    check(all(a <= Q(q) for a in A.diagonal()), "individual pass")
    r = audit(encode(mats), q, depth=0)
    check(r["status"] == "rate_violation_on_test_bank", "cross mode")
    verify_witness(r,mats,"requested_rate")

    # Imaginary offdiagonal: same test in a complex frame (c is complex).
    U = s.diag(1,s.I)
    cm = [U.H*M*U for M in mats]
    r = audit(encode(cm),q,depth=0)
    check(r["complex_entries"] and r["status"]=="rate_violation_on_test_bank", "complex mode")
    verify_witness(r,cm,"requested_rate")

    # A tiny slow component slips past the first three returns.
    hidden = scalar_spectrum([(Q(1,4),Q(99,100)),(Q(7,8),Q(1,100))],7)
    check(audit(encode(hidden),"1/2",depth=0)["status"] == "finite_bank_pass","first triple")
    r = audit(encode(hidden),"1/2",depth=1)
    check(r["status"] == "rate_violation_on_test_bank", "hidden slow mode")
    verify_witness(r,hidden,"requested_rate")
    check(audit(encode(hidden),"9/10",depth=1)["status"]=="finite_bank_pass", "not flat")
    r = audit(encode(hidden),"9/10",depth=2)
    check(r["status"]=="flat_bank_rate_certificate" and r["rank_pair"]==[2,2], "flat certificate")

    # Exact ambiguity data from the existing H routine. Identical observed
    # moments through order k may support different maxima; do not infer rank.
    for k in (3,5,7):
        amb = ambiguity(k)
        q = (amb["max_a"]+amb["max_b"])/2
        a = scalar_spectrum(amb["a"],k+2)
        b = scalar_spectrum(amb["b"],k+2)
        # Incorporate arbitrary vacuum constants to align R_0. Vacuum disappears
        # in differences and both original spectra are positive.
        shift = a[0][0]-b[0][0]
        if shift>=0:
            b = [x+s.Matrix([[shift]]) for x in b]
        else:
            a = [x+s.Matrix([[-shift]]) for x in a]
        check(a==b,"finite ambiguity return equality")
        r = audit(encode(a),str(q))
        check(not r["flat"] and not r["universal_certified"],"ambiguity guarded")

    # Positive and negative margins survive bounded errors; exact flatness
    # cannot be inferred under nonzero uncertainty.
    check(audit(encode(mats),q="9/10",depth=0,error="1/1000")["status"]=="finite_bank_pass","robust pass")
    r = audit(encode(mats),"2/3",depth=0,error="1/1000")
    check(r["status"]=="rate_violation_on_test_bank", "robust negative")
    verify_witness(r,mats,"requested_rate")
    zero = [s.zeros(1)]*5
    check(audit(encode(zero),"1/2",error="1/1000")["status"]=="uncertainty_prevents_decision","guard interval")
    check(audit(encode(zero),"1/2")["status"]=="flat_bank_rate_certificate","vacuum only")

    # Actual rational coupled ring transfer from PRIME-GATE-CANCELLATION-JAN01,
    # using its documented exact eigenvalues/matrix insertion for f=1+x0.
    # This is a finite SU(2) polynomial ring diagnostic, not 4D YM.
    T=s.diag(2,*([Q(1,4)]*4))
    B=s.zeros(5); B[0,1]=Q(1,2); B[1,0]=Q(1,4)
    Z=s.trace(T**8)
    ring=[s.Matrix([[s.trace(B*T**(n-1)*B*T**(7-n))/Z]]) for n in range(1,8)]
    # The original report's B off-diagonal entries are T-row times a Haar
    # second moment: B[0,1]=1/2 and B[1,0]=1/4.
    for n,R in enumerate(ring,1):
        check(R[0]==(2**(8-n)*Q(1,4)**n+2**n*Q(1,4)**(8-n))/(4*Z),"gate ring replay")
    check(audit(encode(ring[:3]),"1/10",depth=0)["status"]=="rate_violation_on_test_bank","finite ring violation")
    check(audit(encode(ring[:3]),"1/8",depth=0)["status"]=="finite_bank_pass","finite ring pass")
    r=audit(encode(ring),"1/8",depth=2)
    check(r["status"]=="incompatible_heat_moments","periodic data not diagonal heat")
    key=next(k for k in ("gram","positive","contraction") if r["checks"][k]["status"]=="negative")
    verify_witness(r,ring,key)
    # Exact constant plus forward vacuum limit of the same ring; closure
    # identifies max s=1/8, without symbolic roots or atomic rank assumption.
    fwd=[s.Matrix([[Q(1,4)*Q(1,8)**n]]) for n in range(1,6)]
    check(audit(encode(fwd),"1/8",depth=1)["status"]=="flat_bank_rate_certificate","ring forward limit")

    # Rational congruence against independent exact principal-minor criterion.
    rng=random.Random(283)
    from itertools import combinations
    for _ in range(80):
        M=s.Matrix(4,4,lambda i,j:rng.randint(-4,4)); M=M+M.T
        if _%3==0: M=M.T*M
        if _%5==0: M[3,:]=M[2,:]; M[:,3]=M[:,2]
        ok=all(M.extract(i,i).det()>=0 for k in range(1,5) for i in combinations(range(4),k))
        rank,v=_psd(M)
        check((v is None)==ok,"PSD/minors")
        check(rank==M.rank() if ok else (v.T*M*v)[0]<0,"congruence witness")
    print("PASS heat moments: cross-bank, complex, hidden slow mode, flatness, 3 ambiguities, intervals, prime-gate ring, 80 exact PSD controls")

if __name__=="__main__":
    run()
