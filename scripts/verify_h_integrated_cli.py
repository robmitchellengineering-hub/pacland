"""Run from installed PACLAND checkout; no network required."""
from pacland.h_tools import run, DEMOS
from copy import deepcopy

def main():
    r=run("spectral",DEMOS["spectral"])
    assert r["spectrum"]==[["1/4","1/2"],["3/4","1/2"]]
    bad=deepcopy(DEMOS["spectral"]);bad["moments"][-1]="1/2"
    try: run("spectral",bad)
    except ValueError: pass
    else: raise AssertionError("corrupt spectral holdout accepted")
    r=run("operator",DEMOS["operator"])
    assert r["status"]=="finite_candidate" and len(r["gram"])==2
    assert len(r["basis"])==2 and not r["universal_certified"]
    bad=deepcopy(DEMOS["operator"]);bad["heldout"][0][1]=1
    assert run("operator",bad)["status"]=="inconsistent"
    r=run("measurement",DEMOS["measurement"])
    assert r[0]["name"]=="cheap" and r[0]["separated_pairs"]==6
    print("PASS integrated H dispatcher: 5 controls")

if __name__=="__main__": main()
