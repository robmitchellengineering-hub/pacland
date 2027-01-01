"""Sextant H operations on explicit inputs. No generated observation is a measurement."""
from __future__ import annotations

import argparse
from fractions import Fraction
from itertools import combinations
import json
from math import comb, gcd, lcm
from pathlib import Path
import subprocess
import sys

from .h_primes import DEMOS as PRIME_DEMOS


def rational(x):
    if type(x) not in (int, str):
        raise ValueError("use integers or quoted fractions for exact arithmetic")
    import sympy as sp
    q = Fraction(x)
    return sp.Rational(q.numerator,q.denominator)


def solve(M, b, targets=None, probes=None):
    """Recover exact linear properties or produce a pair of counterexamples."""
    import sympy as sp
    from .operational_reconstruction import operational_knowledge

    if not isinstance(M,list) or not M or not isinstance(M[0],list) or not M[0]:
        raise ValueError("M must be a nonempty array of rows")
    def row(v):
        if not isinstance(v,list) or len(v)!=len(M[0]):
            raise ValueError("row width must match M")
        return [rational(x) for x in v]
    if not isinstance(b,list) or len(b)!=len(M):
        raise ValueError("b needs one value per row")
    A = sp.Matrix([row(v) for v in M])
    rhs = sp.Matrix([rational(x) for x in b])
    targets = {k:sp.Matrix(row(v)) for k,v in named(targets).items()}
    probes = {k:sp.Matrix(row(v)) for k,v in named(probes).items()}
    d = operational_knowledge(A,rhs).data
    if not d["has_solution"]:
        z = next(v for v in A.T.nullspace() if v.dot(rhs))
        return dict(status="inconsistent", row_weights=list(map(str,z)),
                    weighted_rhs=str(z.dot(rhs)), weighted_lhs="zero")
    c = sp.Matrix(d["particular_solution"])
    N = A.nullspace()
    def witness(matrix,ell):
        w,params = matrix.T.gauss_jordan_solve(ell)
        return w.subs({p:0 for p in params})
    out = {}
    for name,ell in targets.items():
        u = next((v for v in N if ell.dot(v)),None)
        if u is None:
            out[name] = dict(status="determined",value=str(ell.dot(c)),
                             row_weights=list(map(str,witness(A,ell))))
        else:
            out[name] = dict(status="undetermined",alternative=list(map(str,c+u)),
                             possible_values=[str(ell.dot(s)) for s in (c,c+u)])
    # Greedily prefer measurements resolving the most pending properties,
    # then the largest gain in the joint target space. No global cost claim.
    plan = []
    matrix = A
    pending = {k:v for k,v in targets.items() if out[k]["status"]=="undetermined"}
    while probes and (pending or not targets):
        choices = []
        r = matrix.rank()
        joint = matrix.col_join(sp.Matrix.vstack(*(v.T for v in pending.values()))) if pending else matrix
        for k,v in probes.items():
            enlarged = matrix.col_join(v.T)
            if enlarged.rank()==r:
                continue
            resolves = sorted(t for t,e in pending.items() if enlarged.col_join(e.T).rank()==r+1)
            gain = 1+joint.rank()-joint.col_join(v.T).rank()
            choices.append((-len(resolves),-gain,k,resolves))
        if not choices:
            break
        _,_,k,resolves = min(choices)
        matrix = matrix.col_join(probes.pop(k).T)
        plan.append(dict(probe=k,resolves=resolves,ambiguity_after=A.cols-matrix.rank()))
        for t in resolves:
            pending.pop(t)
    return dict(status=d["status"],particular=list(map(str,c)),rank=A.rank(),
                nullspace=[list(map(str,v)) for v in N],targets=out,plan=plan,
                unresolved_after_plan=sorted(pending))


def named(mapping):
    if mapping is None:
        return {}
    if not isinstance(mapping,dict) or any(type(k)!=str or not k for k in mapping):
        raise ValueError("expected an object with named entries")
    return mapping


def choose(candidates, observed=None):
    """Rank probes by the largest surviving block, then expected size under a uniform prior."""
    rows = named(candidates)
    if not rows:
        raise ValueError("provide named candidates with prediction tables")
    if not all(isinstance(v,dict) for v in rows.values()):
        raise ValueError("each candidate needs a prediction table")
    names = set(next(iter(rows.values())))
    known = named(observed)
    if not names or not set(known)<=names or any(set(v)!=names for v in rows.values()):
        raise ValueError("probe names must agree across all prediction tables and observations")
    def key(v):
        if type(v) not in (int,str,bool):
            raise ValueError("predictions and readings must be integers, strings or booleans")
        return json.dumps(v)
    encoded = {c:{p:key(x) for p,x in r.items()} for c,r in rows.items()}
    live = sorted(c for c,r in encoded.items() if all(r[p]==key(x) for p,x in known.items()))
    ranking = []
    for p in sorted(names-set(known)):
        parts = {}
        for c in live:
            parts.setdefault(encoded[c][p],[]).append(c)
        if len(parts)<2:
            continue
        sizes = [len(v) for v in parts.values()]
        ranking.append(dict(probe=p,worst_remaining=max(sizes),
                            sum_squared_sizes=sum(s*s for s in sizes),
                            outcomes=[dict(reading=json.loads(k),survivors=v) for k,v in parts.items()]))
    ranking.sort(key=lambda r:(r["worst_remaining"],r["sum_squared_sizes"],r["probe"]))
    status = ("inconsistent" if not live else "unique" if len(live)==1 else
              "ambiguous" if ranking else "indistinguishable")
    return dict(status=status,survivors=live,next_observation=ranking[0]["probe"] if ranking else None,
                ranking=ranking)


def boolean(n,degree,samples,queries=None):
    """Exact algebraic normal form from a downward closed design over F2."""
    if type(n)!=int or type(degree)!=int or not 0<=degree<=n<=128:
        raise ValueError("require 0 <= degree <= n <= 128")
    budget = sum(comb(n,k) for k in range(degree+1))
    if budget>16384:
        raise ValueError("design exceeds 16384 coefficients")
    if not isinstance(samples,dict) or any(type(v)!=int or v not in (0,1) for v in samples.values()):
        raise ValueError("samples must map bit strings to 0 or 1")
    if queries is None:
        queries = []
    if not isinstance(queries,list):
        raise ValueError("queries must be an array")
    def mask(s):
        if type(s)!=str or len(s)!=n or set(s)-set("01"):
            raise ValueError("expected a bit string of length n")
        return int(s or "0",2)
    def bits(i):
        return format(i,f"0{n}b") if n else ""
    data = {mask(k):v for k,v in samples.items()}
    for k in queries:
        mask(k)
    terms = [sum(1<<i for i in idx) for j in range(degree+1)
             for idx in combinations(range(n),j)]
    missing = [bits(i) for i in terms if i not in data]
    if missing:
        return dict(status="incomplete_design",probes=budget,missing=missing)
    coeff = {i:data[i] for i in terms}
    for j in range(n):
        for i in terms:
            if i>>j&1:
                coeff[i] ^= coeff[i^(1<<j)]
    ones = [i for i in terms if coeff[i]]
    def predict(x):
        return sum(x&i==i for i in ones)%2
    bad = [bits(i) for i,v in data.items() if i.bit_count()>degree and predict(i)!=v]
    if bad:
        return dict(status="inconsistent",failed_samples=bad)
    return dict(status="unique_under_degree_bound",degree=degree,probes=budget,
                nonzero_monomials=[bits(i) for i in ones],
                predictions={k:predict(mask(k)) for k in queries})


def order(permutation):
    """Measure an explicitly supplied action, independent of the prime predictor."""
    if (not isinstance(permutation,list) or not permutation
            or not all(type(x)==int for x in permutation)
            or sorted(permutation)!=list(range(len(permutation)))):
        raise ValueError("permutation must contain each zero-based image exactly once")
    seen,cycles = set(),[]
    for i in range(len(permutation)):
        if i in seen:
            continue
        cycle = []
        while i not in seen:
            seen.add(i)
            cycle.append(i)
            i = permutation[i]
        cycles.append(cycle)
    n = lcm(*(len(c) for c in cycles))
    return dict(order=n,cycles=cycles,
                power_orders={str(k):n//gcd(n,k) for k in (112,84,48)},
                matches=[p for p in (12,14) if n==p],
                scope="supplied permutation only, marking and provenance unchecked")


def identify(words, observed=None):
    """Rank the actual quotient observations of named presentation-0 paths."""
    named(words)
    predictions = worker("paths", {"words":words})
    def encode(probe, value):
        if probe=="deck" and type(value)==int and 0<=value<16:
            return value
        if isinstance(value,list) and all(type(x)==int for x in value):
            if probe=="free_product" and all(0<=x<=3 for x in value) and all(
                    a!=b for a,b in zip(value,value[1:])):
                return json.dumps(value)
            if probe in ("slope_2","slope_3") and len(value)==4 and gcd(*value)==1:
                return json.dumps(value)
        raise ValueError(f"invalid observation for {probe}")
    def table(row):
        return {k:encode(k,v) for k,v in row.items()}
    result = choose({k:table(v) for k,v in predictions.items()},table(named(observed)))
    for probe in result["ranking"]:
        if probe["probe"]!="deck":
            for part in probe["outcomes"]:
                part["reading"] = json.loads(part["reading"])
    return dict(result,predictions=predictions,scope="only the supplied candidates and four projections")


def recover(payload):
    """Keep validation values out of the worker that produces predictions."""
    request = dict(payload)
    validation = named(request.pop("validation",None))
    if not set(validation) <= set(named(request.get("queries"))):
        raise ValueError("validation keys must name requested predictions")
    expected = {}
    for key,q in validation.items():
        if not isinstance(q,list) or len(q)!=4 or any(type(x)!=int for x in q) or not any(q):
            raise ValueError("validation requires nonzero signed integer quaternion numerators")
        expected[key] = [x//gcd(*q) for x in q]
    result = worker("recover",request)
    if expected:
        if "predictions" not in result:
            result["validation"] = dict(status="not_scored",tested=0)
        else:
            failed = [k for k,v in expected.items() if v!=result["predictions"][k]]
            result["validation"] = dict(status="contradicted" if failed else "matched",
                                        tested=len(expected),failed=failed)
    return result


def run(task, payload):
    """The same JSON protocol is available from Python, files and stdin."""
    if not isinstance(payload,dict):
        raise ValueError("expected a JSON object")
    if task == "finite-coordinate-ring":
        from .h_polynomial_envelope import finite_coordinate_ring
        return finite_coordinate_ring(**payload)
    if task == "polynomial-envelope":
        from .h_polynomial_envelope import envelope, integral_envelope
        args = dict(payload)
        mode = args.pop("mode", "field")
        if mode not in ("field", "integral"):
            raise ValueError("expected field or integral mode")
        return (envelope if mode == "field" else integral_envelope)(**args)
    if task == "certificates":
        from .h_certificates import list_certificates
        return {"certificates": list_certificates()}
    if task == "certificate":
        from .h_certificates import load
        return load(payload.get("name", ""))
    if task == "permutation-model":
        from .h_permutation_model import run as permutation_model
        return permutation_model()
    if task == "frontier":
        from .h_frontier import frontier
        return frontier()
    if task == "cubic-normalizer-bridge":
        from .h_cubic_bridge import run as cubic_bridge
        return cubic_bridge(bool(payload.get("direct", False)))
    if task == "deck31":
        from .h_deck31 import stages, run_stage
        name = payload.get("stage")
        if name:
            return run_stage(name)
        return {"stages": stages()}
    if task == "integral-lift-cut":
        from .h_deck.integral_lift_cut import run as deck_run
        return deck_run(tuple(payload.get("permutation", [1, 0, 2, 3])))
    if task == "normalizer-exhaust":
        from .h_deck.involution_normalizer_exhaust import run as normalizer_run
        return normalizer_run(tuple(payload.get("permutation", [1, 0, 2, 3])))
    if task == "actual-quotient":
        from .h_deck import discover_actual_quotient  # noqa: F401  (monkey-patches E.exhaust)
        from .h_deck import involution_normalizer_exhaust as E
        return E.run(tuple(payload.get("permutation", [1, 0, 2, 3])))
    if task == "operational":
        from .h_operational import run as operational
        return operational(int(payload.get("q", 5)), int(payload.get("p", 13)))
    if task in PRIME_DEMOS:
        from .h_primes import run as prime_run
        return prime_run(task, payload)
    if task=="prime2-marking":
        from .h_marking_glue import quotient_report
        return quotient_report(**payload)
    if task=="prime2-marking-decode":
        from .h_marking_glue import decode_marking
        return decode_marking(**payload)
    if task=="prime2-integral-marking":
        from .h_marking_glue import integral_report
        return integral_report(**payload)
    if task=="prime2-lattice":
        from .h_two_adic_lattice import deck_report
        return deck_report(**payload)
    if task=="prime2-augmentation":
        from .h_two_adic_lattice import augmentation_tower
        return augmentation_tower(**payload)
    if task=="prime2-decode":
        from .h_two_adic_lattice import decode_quotient
        return decode_quotient(**payload)
    if task=="fibre-gluing":
        from .h_fibre_gluing import observe_fibres
        return observe_fibres(**payload)
    if task=="deck-gluing":
        from .h_fibre_gluing import observe_fibres, deck_demo_payload
        if set(payload)-{"arity","identify"}:
            raise ValueError("deck-gluing demo accepts arity and identify")
        return observe_fibres(**deck_demo_payload(**payload))
    if task=="weak-patch":
        from .h_weak_patch import run
        return run(**payload)
    if task=="reflection-band":
        from .h_reflection_band import run
        return run(**payload)
    if task=="adaptive-boundary":
        from .h_adaptive_boundary import run
        return run(**payload)
    if task=="conditional-interface":
        from .h_conditional_interface import run
        return run(**payload)
    if task=="boundary-block":
        from .h_boundary_blocks import run
        return run(**payload)
    if task=="character-channel":
        from .h_character_channels import moment
        return moment(**payload)
    if task=="wilson-occupations":
        from .h_wilson_occupations import compile
        return compile(**payload)
    if task=="occupation-tail":
        from .h_wilson_occupations import occupation_tail
        return occupation_tail(**payload)
    if task=="intertwiner":
        from .h_intertwiners import run
        return run(**payload)
    if task=="spin-network":
        from .h_spin_network import contract
        return contract(**payload)
    if task=="normalized-jets":
        from .h_normalized_jets import normalize
        return normalize(**payload)
    if task=="surface-weights":
        from .h_surface_weights import surface
        return surface(**payload)
    if task=="heat-moments":
        from .h_heat_moments import audit
        return audit(**payload)
    if task=="spectral":
        from .h_spectral_reconstruction import recover as spectral_recover
        return {"spectrum":[[str(x),str(w)] for x,w in spectral_recover([rational(x) for x in payload["moments"]],payload["rank"])],"scope":"finite atomic measure under rank assumption"}
    if task=="measurement":
        from .h_uncertain_measurement import rank_measurements
        return [{k:str(v) if isinstance(v,Fraction) else v for k,v in row.items()} for row in rank_measurements(payload["experiments"])]
    if task=="operator":
        from .h_operator_pipeline import recover_operator_system
        def readings(rows):
            return {tuple(w):rational(v) for w,v in rows}
        result = recover_operator_system(payload["names"],payload["depth"],readings(payload["training"]),readings(payload["heldout"]))
        def encode(x):
            import sympy as sp
            if isinstance(x,sp.MatrixBase): return [[str(v) for v in row] for row in x.tolist()]
            if isinstance(x,dict): return {k:encode(v) for k,v in x.items()}
            if isinstance(x,(list,tuple)): return [encode(v) for v in x]
            return x
        return encode(result)
    if task=="circuits":
        from .h_circuits import circuits
        return circuits(**payload)
    if task=="balance":
        from .h_balance import balance
        return balance(**payload)
    if task in ("network","network-audit"):
        from .h_network_audit import analyze, audit
        return (analyze if task=="network" else audit)(**payload)
    if task=="discover":
        from .h_discovery import discover
        return discover(**payload)
    if task=="recover":
        return recover(payload)
    # --- additional operational-H machinery (interval-validation modules), unified dispatcher ---
    if task=="erh":
        from .h_erh_miller import test
        return {"n":payload["n"],"probably_prime":test(payload["n"]),
                "scope":"ERH-dependent Miller primality (conditional on ERH, ALPOGE-LEDGER)"}
    if task=="cyclic":
        from .h_cyclic_coordinates import coordinates
        return coordinates(**payload)
    if task=="align":
        from .h_cyclic_alignment import align
        return align(payload["m"],payload["pairs"])
    if task=="symbolic":
        from .h_cyclic_symbolic import score as cyc_score, choose as cyc_choose
        if "allowed" in payload:
            return {"choice":cyc_choose(payload["m"],payload["L"],payload["allowed"])}
        return {"score":cyc_score(payload["m"],payload["L"],payload["x"])}
    if task=="cm-certificate":
        from .h_cm_joint_certificate import verify
        return {"verified":verify(payload["n"],payload["witnesses"],payload.get("cap",65536))}
    if task=="joint":
        from .h_joint_coordinates import reconstruct
        return reconstruct(payload["rows"])
    if task=="distinguish":
        from .h_distinguishing_word import distinguish
        return distinguish(**payload)
    if task=="transport":
        from .h_marked_transport import transport
        return {"map":transport(payload["A"],payload["B"])}
    if task=="closure":
        from .h_algebra_closure import build
        return build(payload["ops"])
    if task=="ambiguity":
        from .h_spectral_ambiguity import ambiguity
        return {"ambiguity":ambiguity(payload["k"])}
    if task=="active":
        from .h_active_measurement import recommend
        return recommend(payload["models"])
    if task=="hinfinity":
        from .h_infinity import certificateStatus
        return certificateStatus()
    if task=="presentation":
        from .h_infinity import selectPresentation
        return selectPresentation(payload.get("index",0))
    if task=="finite-reduction":
        from .h_infinity import finiteReduction
        return finiteReduction(payload["p"])
    if task=="simple-factors":
        from .h_infinity import finiteSimpleFactors
        return finiteSimpleFactors()
    if task=="hinfinity-compare":
        from .h_infinity import compareObservations
        return compareObservations(payload["a"],payload["b"])
    if task=="stabilizer":
        from .h_stabilizer import summary
        return summary()
    if task=="stabilizer-lcs":
        from .h_stabilizer import lower_central_series
        return lower_central_series()
    if task=="binary-obstruction":
        from .h_stabilizer import binary_obstruction
        return binary_obstruction()
    if task=="incidence":
        from .h_incidence import recover_tetrahedral_incidence
        return recover_tetrahedral_incidence(payload["subset_ranks"], payload.get("edges"))
    if task=="tensor-stabilizer":
        from .h_tensor_stabilizer import stabilizer_of_cubic_tensor
        return stabilizer_of_cubic_tensor(payload["tensor"])
    if task=="cross-align":
        from .h_cross_align import verify_s4_transport
        return verify_s4_transport(payload["subset_ranks"])
    if task=="eisenstein":
        from .h_quadratic import recover_quadratic_structure
        result = recover_quadratic_structure(payload["matrix"], payload.get("denominator"))
        for key in ("trace","determinant","discriminant"):
            value = result[key]
            result[key] = int(value) if value.is_Integer else str(value)
        return result
    if task=="distinctiveness":
        from .h_controls import distinctiveness_controls
        return distinctiveness_controls(payload.get("n", 3))
    if task=="observe":
        from .h_observe import discover_structure
        return discover_structure(payload)
    if task=="observation-plan":
        from .h_observation_partition import plan
        return plan(payload["candidates"], payload["channels"])
    if task=="star-reconstruction":
        from .h_star_reconstruction import reconstruct
        return reconstruct(payload["adjoint"], payload["depth"], payload["moment"])
    if task=="reconstruct-pipeline":
        from .h_pipeline import reconstruct_pipeline
        return reconstruct_pipeline(payload["observations"])
    if task=="finite-bank":
        from .h_finite_bank import readings, residual_ambiguity
        if "word" in payload:
            return readings(payload["word"])
        return {"residual_m_over_gcd12": residual_ambiguity(payload.get("modulus", 8))}
    if task=="observation-capacity":
        from .h_observation_capacity import h_joint_kernel_b_image
        return h_joint_kernel_b_image()
    if task=="discover-target":
        from .h_discovery_unified import discover_target
        return discover_target(payload.get("kind", "group"), payload)
    if task=="detector":
        from .h_detector import detector_evaluation
        return detector_evaluation(payload["word"])
    if task=="compensating-witness":
        from .h_detector import compensating_witness
        return compensating_witness()
    if task=="joint-capacity":
        from .h_detector import joint_target_capacity
        return joint_target_capacity(payload.get("modulus", 8))
    if task=="marking-signature":
        from .h_marking import marking_signature
        return marking_signature(payload.get("index", 0))
    if task=="s4-quotient":
        from .h_s4_quotient import eval_word
        return {"code": eval_word(payload["word"])}
    if task=="iterative-discover":
        from .h_discovery_engine import iterative_discovery
        return iterative_discovery(payload["initial_observations"], payload.get("extra_measurements", ()), payload.get("max_rounds", 8))
    if task=="transport-coherence":
        from .h_transport import coherence_defects, is_coherent
        import sympy as sp
        P = {int(k): sp.Matrix([[int(x) for x in row] for row in v]) for k, v in payload["transports"].items()}
        elements = [int(e) for e in payload["elements"]]
        mul = lambda a, b: (a + b) % len(elements) if payload.get("group") == "cyclic" else payload["multiply"](a, b)
        return is_coherent(coherence_defects(P, mul, elements), sp.eye(len(next(iter(P.values())))))
    from .h_gate import gate
    handlers = {"gate":gate,"order":order,"identify":identify,"solve":solve,"choose":choose,"boolean":boolean}
    if task in handlers:
        return handlers[task](**payload)
    if task not in ("compare","action","scan","gates","signs","gate-action","six"):
        raise ValueError("unknown H operation")
    return worker(task,payload)


def worker(task,payload):
    from .h_reconstruction import REPLAY_DIR
    p = subprocess.run([sys.executable,str(REPLAY_DIR/"h_words.py"),task],
                       input=json.dumps(payload),capture_output=True,text=True,timeout=180)
    if p.returncode:
        raise ValueError(p.stderr.strip().splitlines()[-1] if p.stderr else "H calculation failed")
    return json.loads(p.stdout)


def spectrum_demo(task):
    data = Path(__file__).resolve().parents[2]/"docs/examples"
    table = json.loads((data/"h-xray-targets.json").read_text())["Dy"]["values"]
    if task=="balance":
        import re
        edges = {x:list(re.fullmatch(r"(K|L[1-3])([LMN][1-7])",x).groups()) for x in table}
        return dict(endpoints=edges,table=table)
    train = json.loads((data/"h-xray-train.json").read_text())
    # Same data as the trial, with readable labels in this demonstration.
    from .h_circuits import learn,schedule
    examples = [d["values"] for d in train.values()]
    layout = schedule(learn(examples),list(table))
    return dict(examples=examples,available=list(table),
                observed={k:table[k] for k in layout["measure"]},
                validation={k:table[k] for k in layout["recipes"]})


DEMOS = {
    **PRIME_DEMOS,
    "finite-coordinate-ring": {"points":[[0,0],[0,1],[1,0],[1,1]],"degree":2,"selectors":True},
    "polynomial-envelope": {"mode":"integral","degree":2,"generators":{"r":[[[1,1],[0,1]]],"s":[[[-1,0],[0,1]]]}},
    "certificates": {},
    "certificate": {"name": "nilpotent-envelope"},
    "permutation-model": {},
    "frontier": {},
    "cubic-normalizer-bridge": {},
    "deck31": {},
    "integral-lift-cut": {"permutation": [1, 0, 2, 3]},
    "normalizer-exhaust": {"permutation": [1, 0, 2, 3]},
    "actual-quotient": {"permutation": [1, 0, 2, 3]},
    "operational": {"q": 5, "p": 13},
    "prime2-marking":{},
    "prime2-marking-decode":{"bits":[0,0,0,0,0,0,0,0,0]},
    "prime2-integral-marking":{"permutation":[1,0,2,3]},
    "prime2-lattice":{"precision":8},
    "prime2-augmentation":{"generators":[[[-1,0],[0,1]],[[1,0],[0,-1]]],"precision":4},
    "prime2-decode":{"bits":[1,0,1,0]},
    "deck-gluing":{"arity":2,"identify":True},
    "fibre-gluing":{"variables":["a","b","c"],"scopes":[["a","b"],["b","c"],["a","c"]],
        "candidates":{
            "w0":{"observations":{"a":0,"b":0,"c":0},"probes":{"tag":0}},
            "w1":{"observations":{"a":0,"b":1,"c":1},"probes":{"tag":0}},
            "w2":{"observations":{"a":1,"b":0,"c":1},"probes":{"tag":1}},
            "w3":{"observations":{"a":1,"b":1,"c":0},"probes":{"tag":1}}}},
    "hinfinity":{}, "hinfinity-compare":{"a":{"probes":{"a":1}},"b":{"probes":{"b":2}}},
    "tensor-stabilizer":{"tensor":[[[1,0],[0,0]],[[0,0],[0,1]]]},
    "binary-obstruction":{},
    "incidence":None, "cross-align":None,
    "eisenstein":{"matrix":[[-1,-1],[1,0]]},
    "weak-patch":{"mode":"cubical","shape":[2,1],"steps":24},
    "reflection-band":{"mode":"band","beta":"20","D":1000,"period":3,"source_degree":8,"source_power":6,"accuracy_power":2},
    "adaptive-boundary":{"mode":"relative-slack","reference":[[1,0],[0,0]],"lower":[[-1,1],[1,2]],"cap":2},
    "conditional-interface":{"mode":"conditional","gram":[[1,0],[0,1]],"coefficient_gram":[[1,0],[0,4]],"norm":[[5]],"labels":["unit","trace"],"channels":["Z"],"selected":["unit"]},
    "boundary-block":{"mode":"project","n":2,"boundary_edges":[1],"faces":[{"id":"p","edges":[1],"beta":"1","cutoff":1}],"basis":{"unit":[{"coefficient":1,"words":[]}],"trace":[{"coefficient":1,"words":[{"edges":[1],"closed":True}]}]}},
    "character-channel":{"n":3,"p":50,"q":50},
    "wilson-occupations":{"n":2,"faces":[{"id":"p","edges":[1],"beta":"2","cutoff":12}],"observables":{"trace":[{"coefficient":1,"words":[{"edges":[1],"closed":True}]}]},"marks":["p"]},
    "occupation-tail":{"beta":"20","cutoff":80,"faces":100,"action_moment_C":"2"},
    "intertwiner":{"mode":"su","n":3,"orientations":[1,1,1],"queries":[{"left":[0,1,2],"right":[1,0,2]}],"certificate":True},
    "spin-network":{"n":3,"words":[{"edges":[1],"closed":True},{"edges":[1],"closed":True},{"edges":[-1],"closed":True},{"edges":[-1],"closed":True}]},
    "surface-weights":{"faces":[[1,4,-2],[3,-5,-1],[2,6,-3],[5,-6,-4]],"dimension":2,"character":"real-selfdual"},
    "normalized-jets":{"marks":["x","spectator"],"denominator":[2,1,6,3],"numerators":{"R0":[6,5,18,15],"R1":[4,2,12,6],"R2":[2,1,6,3]},"q":"1/2","returns":["R0","R1","R2"]},
    "heat-moments":{"q":"1/2","depth":1,"returns":[[["7/5"]],[["2/5"]],[["23/160"]],[["19/256"]],[["533/10240"]]]},
    "spectral":{"rank":2,"moments":[1,"1/2","5/16","7/32","41/256"]},
    "measurement":{"experiments":[["precise",[0,1,2,3,4],"0.4",2],["cheap",[0,1,2,3,4],"0.6",1]]},
    "operator":{"names":["A"],"depth":1,"training":[[[],1],[["A"],0],[["A","A"],1],[["A","A","A"],0],[["A","A","A","A"],1]],"heldout":[[["A","A","A","A","A"],0]]},
    "circuits":None, "balance":None,
    "network":None, "network-audit":None,  # Load the archive only for an explicit demo.
    "six":{"presentation":0,
           "readings":{"1":[-1,2,-2,2],"15":[17,-4,28,4],"4":[595,354,174,-354],
                       "10":[-1,-2,-2,2],"2":[-1,-14,14,58],"6":[31,50,10,14]},
           "trace":{"word":[5],"sign":-1}},
    "discover":{"kind":"affine","labels":[1,2,3,4,5,6],
                "examples":[
                    {"1":[2,3],"2":[3,-2],"3":[5,1],"4":[6,-1],"5":[15,1],"6":[30,5]},
                    {"1":[3,4],"2":[4,1],"3":[2,-3],"4":[12,7],"5":[8,-11],"6":[24,-29]},
                    {"1":[5,1],"2":[2,4],"3":[3,7],"4":[10,21],"5":[6,18],"6":[30,91]}],
                "observed":{"1":[4,3],"2":[2,-1],"3":[5,6]},
                "validation":{"4":[8,-1],"5":[10,11],"6":[40,47]}},
    "recover":{"presentation":0,
               "readings":{"1":[-1,2,-2,2],"4":[595,354,174,-354],
                           "6":[31,50,10,14],"7":[9,0,-8,-12],"11":[-7,20,20,16],
                           "20":[9,12,-8,0],"26":[47,-38,-10,-2]},
               "queries":{"anchor":{"presentation":0,"word":[19]},
                          "gate":{"presentation":0,"word":[21,-19]},
                          "other":{"presentation":10,"word":[19]}},
               "validation":{"anchor":[17,-4,28,4],"other":[25,-4,-8,20]},
               "analyze":True},
    "solve":{"M":[[1,1,0],[0,0,1]],"b":[10,3],
             "targets":{"total":[1,1,1],"difference":[1,-1,0]},
             "probes":{"repeat":[1,1,0],"first":[1,0,0]}},
    "choose":{"candidates":{"slope_2":{"complete":True,"three_rows":True},
                            "slope_3":{"complete":True,"three_rows":False}},
              "observed":{"complete":True}},
    "boolean":{"n":3,"degree":2,"samples":{"000":0,"001":1,"010":0,"100":0,
                                           "011":1,"101":1,"110":1},"queries":["111"]},
    "identify":{"words":{"forward":[10,12,14],"reverse":[14,12,10],"empty":[]},
                "observed":{"deck":8}},
    "compare":{"left":[10,12,14],"right":[14,12,10],"degree":3},
    "action":{"degree":3,"axis":"Y"},
    "gate":{"p":41},
    "signs":{"observations":[{"word":[19],"trace_sign":1}],"probe":[21,-19]},
    "gate-action":{"degree":3,"axis":"I","word":[-12,24]},
    "gates":{"word":[1,2,-1,-2],"degree":2},
    "order":{"permutation":[1,2,3,0,5,6,4]},
    "scan":{"rows":[[2,10,18,1],[0,18,14,1],[0,14,10,2]]}
}


def main(argv):
    parser = argparse.ArgumentParser(prog="sextant h",description=__doc__,
        epilog="Start with 'h demo discover' to learn relations or 'h demo recover' "
               "for a five-presentation reconstruction. Every demo includes a reusable input object. "
               "See docs/H-OPERATIONS.md.")
    parser.add_argument("task",choices=["demo",*DEMOS])
    parser.add_argument("source",nargs="?",help="JSON file or - for stdin. For demo, name an operation.")
    args = parser.parse_args(argv or ["--help"])
    try:
        demo = args.task=="demo"
        task = (args.source or "compare") if demo else args.task
        if task not in DEMOS:
            raise ValueError("unknown demo")
        if demo:
            data = DEMOS[task]
            if task in ("circuits","balance"):
                data = spectrum_demo(task)
            elif task in ("incidence","cross-align"):
                from .h_primes.conics import binary
                data = {"subset_ranks": binary()[0]}
            elif data is None:
                from .h_network_audit import demo as network_demo
                data = network_demo(task=="network-audit")
        elif args.source in (None,"-"):
            data = json.load(sys.stdin)
        else:
            data = json.loads(Path(args.source).read_text(encoding="utf-8"))
        result = run(task,data)
        print(json.dumps(dict(task=task,example=demo,**({"input":data} if demo else {}),
                              result=result),indent=2,allow_nan=False))
        return 0
    except (KeyError,ValueError,TypeError,OSError,ZeroDivisionError,subprocess.TimeoutExpired) as exc:
        print(f"H input or execution error: {exc}",file=sys.stderr)
        return 2

