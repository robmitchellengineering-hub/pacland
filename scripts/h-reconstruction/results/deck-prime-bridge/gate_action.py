"""Filtered action of C in the squared-axis logarithms I,J,K."""
from functools import lru_cache

from sympy import Matrix, Rational

from cube_action import GEN, WORDS, certify, coordinates
from gate_paths import PATHS
from h_action import Action, Series, ZERO, check_lie, linear, plus

AXES = "IJK"
UNKNOWN = [g for g in GEN if g != 19]
GATES = list(PATHS.values())
EQUATIONS = WORDS[:24] + GATES


def chart():
    # Each row stores the new C coefficient and TWICE the three free coefficients.
    return {g: (c+x, 2*y+x, -x, 2*y+2*z-x)
            for g,(c,x,y,z) in coordinates().items()}


def jacobian(rows):
    equations = []
    for w in EQUATIONS:
        k = 0
        prefix = [0,0,0]
        for a in w:
            m,*v = rows[abs(a)]
            if a < 0:
                k -= m
            for j,x in enumerate(v):
                prefix[j] += (1 if a>0 else -1)*k*x
            if a > 0:
                k += m
        if k:
            raise ArithmeticError("unexpected C power")
        equations.append([w.count(g)-w.count(-g) for g in UNKNOWN] +
                         [Rational(x,2) for x in prefix])
    result = Matrix(equations)
    if result.det() != 64:
        raise ArithmeticError("gate chart Jacobian mismatch")
    return result


class GateAction(Action):
    """Same right-C normal form as Action, with three extra anchoring equations."""

    def __init__(self, degree):
        if not __debug__:
            raise RuntimeError("assertions required")
        if type(degree) is not int or degree < 1:
            raise ValueError("expected positive degree")
        self.certificate = certify()
        rows = chart()
        self.powers = {g:v[0] for g,v in rows.items()}
        self.logs = {g:Series(dict(zip(AXES,v[1:])),2) for g,v in rows.items()}
        self.D = dict.fromkeys(AXES,ZERO)
        self.axes = [Series({x:1}).exp(degree) for x in AXES]
        solve = -jacobian(rows).inv()
        for n in range(2,degree+1):
            self.prepare(n)
            residual = [self.evaluate(w)[0].part(n) for w in EQUATIONS]
            for j,exp_axis in enumerate(self.axes):
                residual[24+j] = linear([(residual[24+j],1,1),(exp_axis.part(n),-1,1)])
            for i,key in enumerate(UNKNOWN+list(AXES)):
                p = linear((e,solve[i,j].p,solve[i,j].q) for j,e in enumerate(residual))
                if not p:
                    continue
                check_lie(p,n)
                if isinstance(key,int):
                    self.logs[key] = plus(self.logs[key],p)
                else:
                    if n<3:
                        raise ArithmeticError("unexpected quadratic gate action")
                    self.D[key] = plus(self.D[key],p)
        self.prepare(degree)
        for i,w in enumerate(WORDS,1):
            if self.evaluate(w)!=(ZERO,0):
                raise ArithmeticError(f"gate chart relator {i} failed")
        for w,v in zip(GATES,self.axes,strict=True):
            if self.evaluate(w)!=(v,0):
                raise ArithmeticError("gate anchor mismatch")


def gate_action(degree=3,axis=None,word=None):
    if type(degree) is not int or not 1<=degree<=7:
        raise ValueError("choose degree 1 through 7")
    if axis not in (None,*AXES):
        raise ValueError("gate axis must be I, J or K")
    if word is not None and (not isinstance(word,list) or
            any(type(x) is not int or abs(x) not in GEN for x in word)):
        raise ValueError("word must use signed presentation-0 labels")
    m = GateAction(degree)
    result = dict(degree=degree, axes=dict(zip(AXES,GATES)), C=19,
                  relators_checked=len(WORDS), anchors_checked=3,
                  coefficients={x:p.rational() for x,p in m.D.items() if axis in (None,x)})
    if word is not None:
        u,k = m.evaluate(word)
        result.update(C_power=k,free_exp_minus_one=u.rational())
    return result


def verify_transport(degree=5):
    """Evaluate new tensor words as operators in the old chart, without the Jacobian."""
    old = Action(degree)
    new = GateAction(degree)
    images = dict(zip(AXES,map(old.evaluate,GATES)))

    def log_operator(x, v, on_unit):
        # G=(1+u) exp(kD) acts by left multiplication after the flow.
        # Evaluate log G = sum (-1)^(j-1) (G-1)^j/j, applied to v or 1.
        u,k = images[x]
        terms = []
        for j in range(1,degree+1):
            if on_unit:
                v = u
                on_unit = False
            else:
                t = v.flow(k,old.D,degree)
                v = linear([(t,1,1),(u.mul(t,degree),1,1),(v,-1,1)])
            if not v:
                break
            terms.append((v,1 if j%2 else -1,j))
        return linear(terms)

    @lru_cache(None)
    def tensor_on_unit(w):
        return log_operator(w[0],tensor_on_unit(w[1:]) if len(w)>1 else ZERO,len(w)==1)

    def substitute(p):
        return linear((tensor_on_unit(w),a,p.den) for w,a in p.terms.items())

    for x in AXES:
        if substitute(new.D[x]) != tensor_on_unit(x).derive(old.D,degree):
            raise ArithmeticError(f"transport of D({x}) failed")
    for g in GEN:
        p = new.logs[g]
        if new.powers[g]+2*Rational(p.terms.get("J",0),p.den) != old.powers[g]:
            raise ArithmeticError("power mismatch")
        if substitute(new.image[g]) != old.image[g]:
            raise ArithmeticError(f"chart substitution failed on generator {g}")


if __name__=="__main__":
    verify_transport()
    print("PASS gate action through degree 5, 36 relations, 3 anchors, 25 generator substitutions and 3 derivation images")
