"""Exact fixed-patch curl geometry and optional full exponential SU2 diagnostic."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parents[4]/"src"))
from fractions import Fraction as Q
from itertools import product
import sympy as s
from pacland.h_weak_patch import patch,cubical,box_upper

def check(x,msg):
    if not x:raise ArithmeticError(msg)

def exact_box(N):
    # Independent rational test of d1^T d1 Rayleigh quotient on range d1^T,
    # using a face streamfunction that itself lies in range d1.
    model=cubical([N,N,N])
    vs=list(product(range(N+1),repeat=3))
    f=lambda i:(i+1)*(N-i)
    psi=[];orient=[]
    for word in model['faces']:
        a,b=model["edges"][abs(word[0])-1]
        x=vs[a];y=vs[b]
        e=next(j for j in range(3) if x[j]!=y[j])
        a,b=model["edges"][abs(word[1])-1]
        xx=vs[a];yy=vs[b]
        g=next(j for j in range(3) if xx[j]!=yy[j])
        psi.append(f(x[0])*f(x[1]) if (e,g)==(0,1) else 0)
        orient.append((e,g))
    # Construct A_y whose curl is exactly psi: proof this test is orthogonal
    # to all face-kernel components, not citing a lost zero eigenvalue.
    edgeA=[]
    for a,b in model["edges"]:
        x=vs[a];y=vs[b]
        j=next(j for j in range(3) if x[j]!=y[j])
        edgeA.append(sum(f(i)*f(x[1]) for i in range(x[0])) if j==1 else 0)
    check([sum((1 if e>0 else -1)*edgeA[abs(e)-1] for e in w) for w in model["faces"]]==psi,"range curl")
    DTpsi=[0]*len(model["edges"])
    for val,w in zip(psi,model["faces"]):
        for e in w:DTpsi[abs(e)-1]+=(1 if e>0 else -1)*val
    ratio=Q(sum(v*v for v in DTpsi),sum(v*v for v in psi))
    check(ratio==Q(box_upper(N)["stiffness_upper"]),"exact polynomial streamfunction ratio")
    return ratio

def main(numeric=False):
    for shape,expected in (([1,1],Q(4)),([2,1],Q(3)),([1,1,1],Q(4)),([2,2,2],Q(2))):
        r=patch(**cubical(shape),steps=16,matrices=True)
        check(r["flat_unique_by_peeling"] and r["hessian_rank"]==r["cycle_dimension"],"fixed flat patch")
        check(Q(r["stiffness_lower"])<=expected<=Q(r["stiffness_upper"]),"known stiffness")
        D=s.Matrix(r["curl"]);C=s.Matrix(r["face_map"]);Qm=s.Matrix(r["cycle_map"])
        check(D==C*Qm,"factorization")
        check((D*D.T).charpoly().as_poly().degree()==len(D.tolist()),"face-space dimensions")
    # Full real Hessian rank is NOT flat uniqueness. The square holonomy
    # squared can be identity with nontrivial holonomy in SU2.
    a=cubical([1,1]);a["faces"]=[a["faces"][0]*2]
    r=patch(**a)
    check(r["hessian_rank"]==1 and not r["flat_unique_by_peeling"],"nonabelian flat guard")
    for N in (1,2,3,4,6,10):
        print("box",N,"exact curl Rayleigh",exact_box(N))
    print("PASS weak patch: exact cycle/curl Hessians, flat relator certificates, nonabelian flatness guard, six open-box Rayleigh controls")
    if numeric:
        import numpy as np
        from scipy.special import ive
        # Exact character expansion of full exponential SU2 cylinder,
        # with numerical Bessel values and finite spectral truncation.
        # w=exp(beta(cos theta-1)); c_j=I_j-I_(j+2) after common exp(-beta).
        # Normalized crossing convolution coefficient a_j=I_(j+1)/I_1.
        lim=(3-2*np.sqrt(2))**2
        for beta in (4,16,64,256):
            nmax=16+int(8*np.sqrt(beta))
            a=ive(np.arange(1,nmax+1),beta)/ive(1,beta)
            j=np.arange(2*nmax+1)
            c=ive(j,beta)-ive(j+2,beta)
            W=np.array([[np.sum(c[abs(m-n):m+n+1:2]) for n in range(nmax)] for m in range(nmax)])
            T=(a*a)[:,None]*W*(a*a)[None,:]
            eig=np.linalg.eigvalsh(T)
            ratio=eig[-2]/eig[-1]
            print("NUMERICAL full Wilson tube beta",beta,"ratio",ratio,"Gaussian limit",lim)
        check(abs(ratio-lim)<0.001,"numerical tube limit diagnostic")
if __name__=="__main__":main("--numeric" in sys.argv)
