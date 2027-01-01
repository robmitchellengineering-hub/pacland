"""Exact closed degree-two replica-surface contraction and independent Haar check.

Every input face has a cyclic vertex list, with consistent opposite edge
orientations; each link belongs to exactly two distinct faces.  The local
source-replaced weight is A=w*F, a central character polynomial.  Coefficients
are exact rationals.  This is not a solver for higher-valence 4D supports.
"""
from fractions import Fraction as Q
from itertools import product
from collections import defaultdict
import numpy as np


def need(condition, message):
    if not condition:
        raise ArithmeticError(message)


class Surface:
    def __init__(self, faces):
        self.faces = tuple(tuple(f) for f in faces)
        incidence = defaultdict(list)
        for i, f in enumerate(self.faces):
            need(len(f) >= 3 and len(set(f)) == len(f), "simple face required")
            for u, v in zip(f, f[1:] + f[:1]):
                incidence[tuple(sorted((u, v)))].append((i, u, v))
        self.edges = tuple(sorted(incidence))
        self.dual = []
        for e in self.edges:
            r = incidence[e]
            need(len(r) == 2 and r[0][0] != r[1][0], "closed degree two required")
            need(r[0][1:] == r[1][1:][::-1], "consistent orientation required")
            self.dual.append((r[0][0], r[1][0]))
        self.vertices = tuple(sorted(set(v for e in self.edges for v in e)))
        self.vertex_edges = [[j for j, e in enumerate(self.edges) if v in e]
                             for v in self.vertices]
        self.F, self.E, self.V = len(self.faces), len(self.edges), len(self.vertices)
        # Each vertex link must be a single cycle (not a singular pseudomanifold).
        for v in self.vertices:
            adj = defaultdict(list)
            for j in self.vertex_edges[self.vertices.index(v)]:
                a,b = self.dual[j]
                adj[a].append(b); adj[b].append(a)
            need(all(len(xs)==2 for xs in adj.values()), "closed vertex link")
            seen=set(); todo=[next(iter(adj))]
            while todo:
                a=todo.pop()
                if a in seen: continue
                seen.add(a); todo.extend(adj[a])
            need(len(seen)==len(adj), "singular vertex link")
        need(self.face_potentials(0) == [0]*self.F, "connected dual required")

    def face_potentials(self, twist):
        """Return h with h_f xor h_g=t_e, or None for a connected double cover."""
        adj=[[] for _ in self.faces]
        for j,(a,b) in enumerate(self.dual):
            x=(twist>>j)&1
            adj[a].append((b,x)); adj[b].append((a,x))
        h=[None]*self.F; h[0]=0; todo=[0]
        while todo:
            a=todo.pop()
            for b,x in adj[a]:
                value=h[a]^x
                if h[b] is None:
                    h[b]=value; todo.append(b)
                elif h[b]!=value:
                    return None
        need(None not in h, "disconnected dual")
        return h

    def boundary(self, labels):
        b=0
        for j,(a,c) in enumerate(self.dual):
            if (labels>>j)&1: b^=(1<<a)|(1<<c)
        return b

    def branches(self, twist):
        return sum(sum((twist>>j)&1 for j in js)%2 for js in self.vertex_edges)

    def z(self, dims, coeffs):
        return sum(Q(d)**(self.V-self.E)*prod(c[k] for c in coeffs)
                   for k,d in enumerate(dims))

    def vacuum_twist(self, dims, w, twist):
        if self.face_potentials(twist) is not None:
            return self.z(dims,w)**2
        b=self.branches(twist)
        return sum(Q(d)**(2*(self.V-self.E)-b)*prod(c[k]**2 for c in w)
                   for k,d in enumerate(dims))

    def source_twist(self, dims, w, source_a, source_b, twist):
        """Two odd same-face insertions; connected covers vanish exactly."""
        fa,A=source_a; fb,B=source_b
        need(fa!=fb,"distinct source faces required")
        h=self.face_potentials(twist)
        if h is None: return Q(0)
        wa=list(w); wb=list(w); wab=list(w)
        wa[fa]=A; wb[fb]=B; wab[fa]=A; wab[fb]=B
        v=2*(self.z(dims,w)*self.z(dims,wab)-self.z(dims,wa)*self.z(dims,wb))
        return (-1)**(h[fa]^h[fb])*v

    def source_channels(self,dims,w,source_a,source_b):
        """Exact full Walsh bank (arbitrary rational group character data)."""
        vals=[self.source_twist(dims,w,source_a,source_b,t) for t in range(1<<self.E)]
        transform=walsh(vals)
        fa,_=source_a; fb,_=source_b
        c=vals[0]/(1<<(self.E-self.F+1))
        for s,v in enumerate(transform):
            need(v==(c if self.boundary(s)==((1<<fa)|(1<<fb)) else 0),
                 "source-channel uniformity")
        need(sum(transform)==vals[0],"source sum")
        return transform


def prod(xs):
    ans=Q(1)
    for x in xs: ans*=x
    return ans


def walsh(xs):
    a=list(xs); m=1
    while m<len(a):
        for j in range(0,len(a),2*m):
            for k in range(j,j+m):
                x,y=a[k],a[k+m]; a[k],a[k+m]=x+y,x-y
        m*=2
    return [v/len(a) for v in a]


def cube():
    # Vertices are 0/1 triples, outward orientation on each square.
    return Surface([(0,2,3,1),(4,5,7,6),(0,1,5,4),
                    (2,6,7,3),(0,4,6,2),(1,3,7,5)])


def torus(n):
    def v(i,j): return (i%n)*n+j%n
    return Surface([(v(i,j),v(i+1,j),v(i+1,j+1),v(i,j+1))
                    for i in range(n) for j in range(n)])


def exact_pillow():
    # Two faces on opposite sides of the same square. Use central symmetric
    # w=2+u and A=u=w F (F=u/(2+u)), u=Re quaternion.
    # Each Haar variable has degree at most two, so Q8 spherical cubature
    # integrates the ACTUAL continuous SU2 polynomial exactly.
    from check_replica_haar import G,M,hol
    coords=[tuple((1 if a>0 else -1) if i==abs(a)-1 else 0 for i in range(4))
            for a in G]
    for j in range(4):
        need(sum(x[j] for x in coords)==0,"first moment")
        for k in range(4):
            need(Q(sum(x[j]*x[k] for x in coords),8)==(Q(1,4) if j==k else 0),"second moment")
    surf=Surface([(0,1,2,3),(3,2,1,0)])
    dims=[1,2]; w=[(Q(2),Q(1,2))]*2; A=(Q(0),Q(1,2))
    vals=[]; vac=[]
    U=np.array(list(product(range(8),repeat=4)),dtype=np.int8)
    trace=np.array([1,-1,0,0,0,0,0,0],dtype=np.int64)
    h=trace[hol(U)]
    # Order of graph edges in Surface is not cyclic. Reorder bit pattern
    # from graph index to cyclic physical order.
    phys=[surf.edges.index(tuple(sorted(e))) for e in [(0,1),(1,2),(2,3),(3,0)]]
    for t in range(16):
        total=0; plain=0
        mask=sum(((t>>e)&1)<<j for j,e in enumerate(phys))
        for lo in range(0,len(U),128):
            a=U[lo:lo+128,None,:]; b=U[None,:,:]
            x=[b[...,j] if mask>>j&1 else a[...,j] for j in range(4)]
            y=[a[...,j] if mask>>j&1 else b[...,j] for j in range(4)]
            hx=trace[M[M[M[x[0],x[1]],x[2]],x[3]]]
            hy=trace[M[M[M[y[0],y[1]],y[2]],y[3]]]
            # u(U)w(V)-w(U)u(V)=2(u(U)-u(V)).
            total+=int(np.sum(4*(h[lo:lo+128,None]-h[None,:])*(hx-hy),dtype=np.int64))
            plain+=int(np.sum((2+h[lo:lo+128,None])*(2+h[None,:])*(2+hx)*(2+hy),dtype=np.int64))
        q=Q(total,8**8); p=Q(plain,8**8)
        need(q==surf.source_twist(dims,w,(0,A),(1,A),t),"direct source cubature")
        need(p==surf.vacuum_twist(dims,w,t),"direct vacuum cubature")
        vals.append(q); vac.append(p)
    channels=walsh(vals)
    need(vals[0]==2 and sum(v!=0 for v in channels)==8,"pillow amplitude")
    need(set(channels)=={Q(0),Q(1,4)},"pillow channels")
    print("Continuous SU2 exact pillow: 16 source + 16 vacuum overlaps, 8 channels of 1/4 PASS")


def odd_source_killed(face_count, degree_two_dual, twist, marks):
    """Schur matching skeleton inside a higher-valence support.
    Only edges with exactly two face incidences and no other link factors
    may be supplied. Other edges are deliberately not assumed to match.
    """
    adj=[[] for _ in range(2*face_count)]
    for j,(a,b) in enumerate(degree_two_dual):
        x=(twist>>j)&1
        for lane in (0,1):
            u=2*a+lane; v=2*b+(lane^x)
            adj[u].append(v); adj[v].append(u)
    for f in marks:
        seen=set(); todo=[2*f]
        while todo:
            a=todo.pop()
            if a in seen: continue
            if a==2*f+1: return True
            seen.add(a); todo.extend(adj[a])
    return False


def skeleton_checks():
    # Two degree-two regions with an unspecified higher-valence connector:
    # only a frustrated cycle in a marked region is enough to kill.
    graph=[(0,1),(1,2),(2,0),(3,4),(4,5),(5,3)]
    c1=c2=0
    for t in range(64):
        left=(t&7).bit_count()%2
        right=((t>>3)&7).bit_count()%2
        x=odd_source_killed(6,graph,t,[0])
        y=odd_source_killed(6,graph,t,[0,4])
        need(x==bool(left) and y==bool(left or right),"partial skeleton pruning")
        c1+=x; c2+=y
    need((c1,c2)==(32,48),"partial skeleton counts")
    s=cube()
    killed=0
    for t in range(1<<s.E):
        x=odd_source_killed(s.F,s.dual,t,[0,1])
        need(x==(s.face_potentials(t) is None),"cube skeleton pruning")
        killed+=x
    need(killed==4064,"cube killed twists")
    print("Partial higher-valence skeleton: 32/64 and 48/64 killed; cube 4064/4096 PASS")


def surface_area_bound_checks():
    """Independent rational regression of area-tail arithmetic, not Lie-gap proof."""
    from random import Random
    rng=Random(20270102)
    count=0
    for _ in range(180):
        dims=[1,2,3,5]
        ratios=[Q(1)]+[Q(rng.randrange(1,10),10) for _ in dims[1:]]
        # |b_pi|/(d I) <= S with S=1, independently signed sources.
        a=[Q(rng.randrange(-8,9),8) for _ in dims]
        b=[Q(rng.randrange(-8,9),8) for _ in dims]
        f=rng.randrange(4,35)
        chi=rng.choice([2,0,-2,-4])
        z=sum(Q(d)**chi*r**f for d,r in zip(dims,ratios))
        za=sum(Q(d)**chi*r**(f-1)*x for d,r,x in zip(dims,ratios,a))
        zb=sum(Q(d)**chi*r**(f-1)*x for d,r,x in zip(dims,ratios,b))
        zab=sum(Q(d)**chi*r**(f-2)*x*y for d,r,x,y in zip(dims,ratios,a,b))
        eps=max(ratios[1:])**(f-4)*sum(Q(d)**2*r*r for d,r in zip(dims,ratios))
        # Only valid source data yield true expectations in [-1,1].
        # Test the algebraic estimate before invoking that expectation fact:
        need(abs(za/z-a[0])<=2*eps and abs(zb/z-b[0])<=2*eps,
             "one source area estimate")
        need(abs(zab/z-a[0]*b[0])<=2*eps,"two source area estimate")
        # Universally valid bound without assuming the sequence comes from a bounded function.
        need(abs(zab/z-(za/z)*(zb/z))<=6*eps+4*eps*eps,"area covariance")
        count+=1
    print(f"{count} exact rational signed area-tail arithmetic checks PASS")


def main():
    dims=[1,2]; A=(Q(0),Q(1,2))
    s=cube(); w=[(Q(2),Q(1,2))]*s.F
    vals=s.source_channels(dims,w,(0,A),(1,A))
    need(s.z(dims,w)==Q(65537,1024),"cube Z")
    need(sum(vals)==Q(1,8),"cube doubled covariance numerator")
    need(sum(v!=0 for v in vals)==128 and set(vals)=={Q(0),Q(1,1024)},"cube labels")
    print("Cube: 4096 twists, 128 allowed parity networks, contribution 1/1024 each, sum 1/8 PASS")
    # 3x3 torus includes nontrivial flat (unbranched connected) sheet twists.
    s=torus(3)
    t=0
    # Find one flat nontrivial twist by testing coordinate seam dual edges.
    # The primal horizontal cycle of edges is a cocycle on dual faces.
    for j,(a,b) in enumerate(s.edges):
        if a%3==0 and b%3==0: t|=1<<j
    need(s.branches(t)==0 and s.face_potentials(t) is None,"unbranched connected cover")
    w=[(Q(2),Q(1,2))]*s.F
    need(s.source_twist(dims,w,(0,A),(4,A),t)==0,"nontrivial flat source cancellation")
    need(s.vacuum_twist(dims,w,t)>0,"nontrivial flat vacuum survives")
    # Smaller 2x2 torus would have parallel primal edges; use full 3x3
    # only for geometric/source checks without exponential Walsh storage.
    print("3x3 torus: unbranched connected cover vacuum survives, odd source cancels PASS")
    skeleton_checks()
    surface_area_bound_checks()
    exact_pillow()


if __name__=="__main__":
    main()
