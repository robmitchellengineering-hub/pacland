"""Explain extra products and localize incompatible decimal observations."""
from fractions import Fraction

from .h_network import boundary, feasible, fit, network, parse


def power_laws(model):
    """Translate a surplus relation with coefficients +1,-1,+k,-k into x=y^k."""
    arcs = model["arcs"]
    by_pair = {pair:x for x,pair in arcs.items()}
    laws = []
    for w in model["extra"]:
        coeff = boundary(arcs,w)
        if len(coeff)!=4:
            continue
        k = max(coeff.values())
        if k<=1 or sorted(coeff.values())!=[-k,-1,1,k]:
            continue
        node = {c:i for i,c in coeff.items()}
        x = by_pair[node[-1],node[1]]
        y = by_pair[node[k],node[-k]]
        laws.append(dict(label=x,base=y,exponent=k))
    return laws


def diagnose(model,table):
    """List every single deletion restoring joint feasibility without changing any data."""
    values = parse(table,model["arcs"])
    if not values:
        raise ValueError("supply at least one observation to audit")
    active = model["extra"] if model["use_extra"] else []

    def ok(row,extra=active):
        return feasible(model["nodes"],model["arcs"],row,extra)

    if ok(values):
        return dict(status="compatible",tested=len(values))
    # A deletion outside any inconsistent subset cannot fix the full table.
    witness = dict(values)
    for x in sorted(values):
        trial = {i:v for i,v in witness.items() if i!=x}
        if not ok(trial):
            witness = trial
    candidates = [x for x in sorted(witness)
                  if ok({i:v for i,v in values.items() if i!=x})]
    return dict(status="inconsistent",tested=len(values),conflict=sorted(witness),
                structural_model_compatible=ok(values,[]),single_deletions=candidates,
                scope="each listed deletion restores compatibility if the model is correct")


def analyze(examples,use_extra=False,observed=None,validation=None):
    result = network(examples,observed,validation,use_extra)
    result["candidate_powers"] = power_laws(result)
    result["relative_width_max"] = str(max(
        (Fraction(b)/Fraction(a)-1 for a,b in result["predictions"].values()),
        default=Fraction(0)))
    return result


def audit(examples,table,use_extra=False):
    return diagnose(fit(examples,use_extra),table)


def demo(auditing=False):
    import json
    from pathlib import Path
    data = Path(__file__).resolve().parents[2]/"docs/examples"
    train = json.loads((data/"h-codata-train.json").read_text())
    table = json.loads((data/"h-codata-test.json").read_text())["targets"]["2022"]
    if auditing:
        # Synthetic transcription fault in a copy, one digit off the exact value.
        table["28"] = "=299792459"
        return dict(**train,table=table,use_extra=True)
    observed = {str(i):table.pop(str(i)) for i in (1,2,4,3,17,5)}
    return dict(**train,observed=observed,validation=table,use_extra=True)
