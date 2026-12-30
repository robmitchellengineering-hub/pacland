"""Finite real rational cyclic operator reconstruction with explicit evidence scope."""
import sympy as s
from .h_word_reconstruction import reconstruct
from .h_algebra_closure import build

def recover_operator_system(names, depth, training, heldout):
    if not heldout or set(training)&set(heldout):
        raise ValueError("disjoint heldout words required")
    K,ops,seed=reconstruct(tuple(names),depth,training.__getitem__)
    def predict(w):
        M=s.eye(K.rows)
        for a in w: M=M*ops[a]
        return (seed.T*K*M*seed)[0]
    failures=[w for w,m in {**training,**heldout}.items() if predict(w)!=s.Rational(m)]
    if failures:
        return dict(status="inconsistent",failures=failures)
    basis,words,table,center=build(ops)
    return dict(status="finite_candidate",gram=K,generators=ops,seed=seed,
                basis=basis,basis_words=words,multiplication=table,center=center,
                training_count=len(training),heldout_count=len(heldout),
                universal_certified=False)
