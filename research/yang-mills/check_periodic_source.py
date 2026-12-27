"""Reflected Wilson source tests. Python 3 + NumPy, no external data.

The S3 control has one spatial edge on a periodic 1+1 dimensional lattice.
Trace powers are computed independently of the half-path trial implementation.
"""
from fractions import Fraction as Q
from itertools import permutations, product
from collections import Counter
import numpy as np


def rational():
    # An interacting binary half with two fixed endpoints and three interior sites.
    # Test the exact inequalities, including zero and trials with poor predictions.
    paths = list(product(range(2), repeat=5))
    def wt(x):
        return 3**sum(i==j for i,j in zip(x,x[1:])) * 2**sum(x[1:-1])
    def key(x):
        return x[0],x[-1]
    mass = {k:sum(wt(x) for x in paths if key(x)==k) for k in set(map(key,paths))}
    weights = {x:wt(x)*mass[key(x)] for x in paths}
    def proj(w):
        return {x:sum(Q(wt(y),mass[key(x)])*w[y] for y in paths if key(x)==key(y))
                for x in paths}
    def sweep(w):
        for j in (1,2,3):
            def step(x):
                a,b = [x[:j]+(z,)+x[j+1:] for z in (0,1)]
                return (wt(a)*w[a]+wt(b)*w[b])/Q(wt(a)+wt(b))
            w = {x:step(x) for x in paths}
        return w
    def ip(a,b):
        return sum(weights[x]*a[x]*b[x] for x in paths)
    def sub(a,b):
        return {x:a[x]-b[x] for x in paths}
    def sq(a):
        return ip(a,a)
    def predict(a):
        return {x:a[x[0],0,0,0,x[-1]] for x in paths}
    cases = Counter()
    for q,j in product((Q(1,5),Q(1,2),Q(4,5)), range(8)):
        u = {x:Q(j%3)*(x[1]-x[2])+Q(j//3)*(x[1]*x[2]-x[2]*x[3]) for x in paths}
        v = {x:Q(j%3)*(x[2]-x[3])+Q(j//3)*(x[2]*x[3]-x[3]*x[4]) for x in paths}
        d = {x:2*q*u[x]-v[x] for x in paths}
        f,g,z = proj(u),proj(v),proj(d)
        value = 4*q*(q*sq(f)-ip(f,g))
        assert value == sq(z)-sq(g)
        assert 2*(q*sq(f)-ip(f,g)) == sq(f)-sq(g)+sq(sub(f,g))-2*(1-q)*sq(f)
        r,t = d,v
        for _ in range(6):
            b,a = predict(r),predict(t)
            lo,hi = 2*ip(d,b)-sq(b)-sq(t), sq(r)-2*ip(v,a)+sq(a)
            assert lo <= value <= hi
            assert value-lo == sq(sub(z,b))+sq(sub(t,g))
            assert hi-value == sq(sub(g,a))+sq(sub(r,z))
            assert hi-lo == sq(sub(r,b))+sq(sub(t,a))
            cases[(value>0)-(value<0)] += 1
            r,t = sweep(r),sweep(t)
    assert set(cases)=={-1,0,1}
    print("Rational bounds by sign",dict(sorted(cases.items())))


def gauge(base):
    # exp(beta * tr / 3), beta=3 log(base). Integrate the temporal site gauge.
    group = list(permutations(range(3)))
    def mul(a,b):
        return tuple(a[i] for i in b)
    def inv(a):
        return tuple(a.index(i) for i in range(3))
    def tr(a):
        return sum(i==j for i,j in enumerate(a))
    reps = [group[0],(1,0,2),(1,2,0)]
    size = np.array([1.,3.,2.])/6
    def k(x,y):
        return sum(base**tr(mul(inv(x),mul(mul(z,y),inv(z)))) for z in group)/6
    K = np.array([[k(x,y) for y in reps] for x in reps])
    K /= K.max()
    assert np.allclose(K,K.T)
    return K,size


def periodic(base,M,s,q):
    K,mu = gauge(base)
    odd = M%2
    stop = M//2
    assert s+3 < M/2
    # Class observables, including a complex mixed preparation.
    O = np.array([[3,1,0],[1,-1,1],[3+1j,1-1j,1j]]) / np.sqrt([[2],[4],[8]])
    T = K*mu[None,:]
    power = lambda n: np.linalg.matrix_power(T,n)
    Z = np.trace(power(M))
    def R(n):
        lag = n+2
        return np.einsum("ij,ji,ki,kj->",power(lag),power(M-lag),O.conj(),O).real/Z
    def F(n):
        return R(n)-2*R(n+1)+R(n+2)
    true = 4*q*(q*F(2*s)-F(2*s+1))
    # Half-path on sites 0,...,stop. For odd M split the opposite temporal
    # kernel through an auxiliary boundary using a nonnegative Gram factor.
    H = np.linalg.cholesky(K)
    assert H.min()>=0 and np.allclose(H@H.T,K)
    n = stop+1+odd
    grid = np.indices((3,)*n,sparse=True)
    w = np.ones((3,)*n)
    for i in range(1,stop+1):
        w *= K[grid[i-1],grid[i]]
        if i < n-1:
            w *= mu[grid[i]]
    if odd:
        w *= H[grid[stop],grid[-1]]
    axes = tuple(range(1,n-1))
    tot = w.sum(axis=axes,keepdims=True)
    law = w*tot*mu[grid[0]]
    if not odd:
        law *= mu[grid[-1]]
    assert np.isclose(law.sum()/Z,1,atol=1e-12,rtol=0)
    law = law[...,None]/Z
    def field(i):
        return O.T[grid[i]]-O.T[grid[i+1]]
    u,v = field(s+1),field(s+2)
    d = 2*q*u-v
    def project(z):
        return (w[...,None]*z).sum(axis=axes,keepdims=True)/tot[...,None]
    def ip(x,y):
        return np.sum(law*(x.conj()*y).real)
    def sq(x):
        return ip(x,x)
    f,g = project(u),project(v)
    assert abs(sq(f)-F(2*s)) < 2e-12
    assert abs(ip(f,g)-F(2*s+1)) < 2e-12
    assert abs(sq(g)-F(2*s+2)) < 2e-12
    # Update one interior site at a time. Unreachable exterior states (zero
    # Cholesky entries) can be assigned any normalised conditional law.
    probs = []
    for i in axes:
        den = w.sum(axis=i,keepdims=True)
        probs.append(np.divide(w,den,where=den>0,out=np.full_like(w,1./3))[...,None])
    def sweep(z):
        for i,p in zip(axes,probs):
            z = (p*z).sum(axis=i,keepdims=True)
        return z
    def predict(z):
        return z[(slice(None),)+(slice(0,1),)*(n-2)]
    t,r = v,d
    initial = None
    first = None
    for step in range(101):
        b,a = predict(r),predict(t)
        lo = 2*ip(d,b)-sq(b)-sq(t)
        hi = sq(r)-2*ip(v,a)+sq(a)
        if initial is None:
            initial = hi-lo
        assert lo-3e-12 <= true <= hi+3e-12
        assert abs(hi-lo-sq(r-b)-sq(t-a)) < 3e-12
        assert abs(true-lo-sq(project(d)-b)-sq(t-g)) < 3e-12
        if first is None and (lo>1e-10 or hi < -1e-10):
            first = step
            assert (lo>0)==(true>0)
        if hi-lo<1e-11:
            break
        r,t = sweep(r),sweep(t)
    assert hi-lo<1e-9 and first is not None
    print(f"S3 base {base} M {M} h {2*s} q {q:.2f} value {true:+.7g} "
          f"first {first} steps {step} width {initial:.3g} -> {hi-lo:.2g}")
    return int(np.sign(true)),odd


def four_d(base,M,s,*,diagnostics=False):
    """4D S3, a single site in each spatial direction, with all spatial faces.
    Sum site gauge on each step. Compress by simultaneous conjugacy only after
    forming the 216-state transfer. Alternately keep one of two interior slices.
    """
    group = list(permutations(range(3)))
    mul = np.array([[group.index(tuple(a[b[i]] for i in range(3))) for b in group]
                    for a in group])
    inv = (mul==0).argmax(axis=1)
    tr = np.array([sum(i==x for i,x in enumerate(g)) for g in group])
    configs = np.array(list(product(range(6),repeat=3)))
    a,b,c = configs.T
    def face(i,j):
        return tr[mul[mul[i,j],inv[mul[j,i]]]]
    faces = face(a,b)+face(b,c)+face(c,a)
    w = np.power(float(base),(faces-9)/2)
    k = np.zeros((216,216))
    orbit = []
    for g in range(6):
        y = mul[mul[g,configs],inv[g]]
        orbit.append(y @ [36,6,1])
        k += np.power(float(base),tr[mul[inv[configs[:,None,:]],y[None,:,:]]].sum(axis=2)-9)/6
    raw = w[:,None]*k*w[None,:]
    raw /= np.linalg.eigvalsh(raw)[-1]
    O = (faces-6)+.7*(tr[a]-1)+.3*(face(a,b)-1)
    reps,ind,size = np.unique(np.min(orbit,axis=0),return_inverse=True,return_counts=True)
    assert len(reps)==49
    J = np.eye(len(reps))[ind] / np.sqrt(size)
    S = J.T @ raw @ J
    assert np.max(abs(raw-J@S@J.T)) < 1e-13
    assert np.all(O==O[reps][ind])
    H = M//2
    assert M==2*H and 1<s+1 and s+3<H-1
    p = [np.linalg.matrix_power(S,n) for n in range(H+1)]
    Z = np.sum(p[H]**2)
    assert abs(Z-np.trace(np.linalg.matrix_power(raw,M))) < 1e-12*Z
    # Independent return from the uncompressed circle, measured at lag n+2.
    def R(n):
        lag = n+2
        return np.sum(np.linalg.matrix_power(raw,lag)*np.linalg.matrix_power(raw,M-lag).T*
                      O[:,None]*O[None,:])/Z
    def F(n):
        return R(n)-2*R(n+1)+R(n+2)
    diag,cross,other = [F(2*s+j) for j in range(3)]
    # Independent integer transfer on conjugacy orbits. Spatial weights are
    # attached at the arrival slice. Clear the common scalar from each step.
    base_q = Q(str(base))
    num,den = base_q.numerator,base_q.denominator
    powers = np.array([num**j*den**(18-j) for j in range(19)],dtype=object)
    T = np.zeros((49,49),dtype=object)
    for g in range(6):
        y = mul[mul[g,configs[reps]],inv[g]]
        total = tr[mul[inv[configs[reps,None,:]],y[None,:,:]]].sum(axis=2) + faces[reps][None,:]
        T += powers[total]
    T *= size.astype(object)[None,:]
    assert all(type(x) is int for x in T.flat)
    obs = np.rint(10*O[reps]).astype(int).astype(object)
    exact_z = int(np.trace(np.linalg.matrix_power(T,M)))
    def exact_R(n):
        lag = n+2
        A = np.linalg.matrix_power(T,lag)
        B = np.linalg.matrix_power(T,M-lag)
        return Q(int(np.sum(A*B.T*obs[:,None]*obs[None,:])),100*exact_z)
    values = [exact_R(2*s+j) for j in range(4)]
    ex_diag,ex_cross = [values[j]-2*values[j+1]+values[j+2] for j in range(2)]
    assert abs(float(ex_diag)-diag)<4e-12 and abs(float(ex_cross)-cross)<4e-12
    # Conditional on site 1 and endpoints x,y. All insertions lie to its right.
    def at(lag):
        return ((p[lag-1]*O[reps][None,:]) @ p[H-lag])/p[H-1]
    A,B,C = map(at,[s+1,s+2,s+3])
    # Store u and v in the last axis. Shape (x, active slice, y, field).
    z = np.broadcast_to(np.stack((A-B,B-C),axis=-1),(49,49,49,2)).copy()
    law = p[H]**2/Z
    first = p[1][:,:,None]*p[H-2][None,:,:]/p[H-1][:,None,:]
    last = p[H-2][:,:,None]*p[1][None,:,:]/p[H-1][:,None,:]
    left = p[1][:,:,None]*p[H-1][None,:,:]/p[H][:,None,:]
    right = p[H-1][:,:,None]*p[1][None,:,:]/p[H][:,None,:]
    f,g = np.moveaxis(np.sum(z*left[...,None],axis=1),-1,0)
    assert max(abs(np.sum(law*x)-v) for x,v in
               ((f*f,diag),(f*g,cross),(g*g,other))) < 4e-12
    qs = (.2,.8)
    seen = {}
    for step in range(36):
        prob = left if step%2==0 else right
        avg = np.sum(z * prob[...,None],axis=1)
        assert np.max(abs(avg-np.stack((f,g),axis=-1))) < 1e-10
        if diagnostics and step in (0, 1, 2, 4):
            # Boundary projection is unchanged at each step. Split the
            # difference between the exact ratio and the measured trial.
            w, t = z[..., 0], z[..., 1]
            b = 2*w[:, 0, :] - t[:, 0, :]
            weight = law[:, None, :]*prob
            W = np.sum(weight*w*w)
            assert W > 0 and ex_diag > 0
            exact_ratio = float(1-ex_cross/ex_diag)
            trial = np.sum(weight*(2*(2*w-t)*b[:, None, :] - b[:, None, :]**2-t*t))/(4*W)
            t_cost = np.sum(weight*(t-g[:, None, :])**2)/(4*W)
            b_cost = np.sum(law*(b-2*f+g)**2)/(4*W)
            w_term = exact_ratio*np.sum(weight*(w-f[:, None, :])**2)/W
            assert abs(exact_ratio-trial-t_cost-b_cost-w_term) < 1e-9
            print(f"costs {base} {M} {step} {trial:.10g} {exact_ratio:.10g} "
                  f"{t_cost:.10g} {b_cost:.10g} {w_term:.10g}")
        if step==1:
            # Measured unit-source lower bound. No input threshold is used.
            w,t = z[...,0],z[...,1]
            b = 2*w[:,0,:]-t[:,0,:]
            den = 4*np.sum(law[:,None,:]*prob*w*w)
            unit_lo = np.sum(law[:,None,:]*prob*
                             (2*(2*w-t)*b[:,None,:]-b[:,None,:]**2-t*t))
            estimate = unit_lo/den
            exact = float(1-ex_cross/ex_diag)
            assert estimate <= exact+1e-10
            print(f"relative base {base} M {M} trial {estimate:+.7g} exact {exact:+.7g}")
        for q in qs:
            if q in seen:
                continue
            t = z[...,1]
            r = 2*q*z[...,0]-t
            d = 2*q*avg[...,0]-avg[...,1]
            a,b = t[:,0,:],r[:,0,:]
            # Boundary pairings can use any current residual.
            lo = np.sum(law*(2*d*b-b*b-np.sum(prob*t*t,axis=1)))
            hi = np.sum(law*(np.sum(prob*r*r,axis=1)-2*avg[...,1]*a+a*a))
            q_exact = Q(str(q))
            value = 4*q_exact*(q_exact*ex_diag-ex_cross)
            true = float(value)
            assert abs(true-4*q*(q*diag-cross))<4e-12
            width = np.sum(law[:,None,:]*prob*((t-a[:,None,:])**2+(r-b[:,None,:])**2))
            assert abs(hi-lo-width)<1e-11
            assert lo-2e-11 <= true <= hi+2e-11
            if lo>1e-10 or hi< -1e-10:
                assert (lo>0)==(true>0)
                seen[q] = int(np.sign(true))
                print(f"4D base {base} M {M} h {2*s} q {q} value {true:+.7g} "
                      f"updates {step} bracket [{lo:+.7g}, {hi:+.7g}]")
        if len(seen)==len(qs) and (not diagnostics or step >= 4):
            return list(seen.values())
        if step%2==0:   # keep H-1 instead of 1
            z = np.einsum("xbc,xbyj->xcyj",first,z,optimize=True)
        else:
            z = np.einsum("bcy,xcyj->xbyj",last,z,optimize=True)
    raise AssertionError("trial still undecided")


if __name__=="__main__":
    rational()
    counts = Counter(periodic(base,M,s,q) for base,(M,s),q in product(
        [2,3,4], [(10,1),(11,1),(12,1),(13,1),(13,2),(14,2)], [.3,.9]))
    assert set(counts)=={(-1,0),(1,0),(-1,1),(1,1)}
    print("Periodic cases by (sign, odd)",dict(sorted(counts.items())))
    signs = Counter()
    for base,M in product((1.5,2.,3.), (14,18)):
        signs.update(four_d(base,M,1))
    assert set(signs)=={-1,1}
    print("4D finite cases by sign",dict(sorted(signs.items())))

