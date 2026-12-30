"""External data, model shift, decimal intervals and independent feasibility checks."""
from decimal import Decimal
from fractions import Fraction
from itertools import permutations, product
import json
from pathlib import Path
import subprocess
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"src"))
from pacland import sextant
from pacland.h_network import feasible, fit, interval
from pacland.h_network_audit import analyze, audit, demo, diagnose


def four():
    return {str(i):format(Decimal(v)/u,".15f") for i,(u,v) in
            enumerate(permutations([2,3,5,7],2),1)}


class NetworkTests(unittest.TestCase):
    def test_decimal_semantics(self):
        self.assertEqual(interval("1.20e2"),(Fraction(239,2),Fraction(241,2)))
        self.assertEqual(interval("1.20...e2"),(120,121))
        self.assertEqual(interval("=1.20e2"),(120,120))
        for item in (None,1.0,True,"0","-1","=1...","NaN","inf","1e1001"):
            with self.assertRaises(ValueError):
                interval(item)

    def test_unrelated_four_nodes(self):
        row = four()
        result = analyze([row])
        self.assertEqual(result["measure"],[1,2,3])
        self.assertEqual(result["extra"],[])
        seen = {str(i):row[str(i)] for i in result["measure"]}
        r = analyze([row],observed=seen,validation={k:v for k,v in row.items() if k not in seen})
        self.assertEqual(r["validation"]["tested"],9)
        self.assertEqual(r["validation"]["status"],"compatible")
        with self.assertRaises(ValueError):
            fit([row],True)

    def test_joint_contradiction_despite_marginal_overlap(self):
        r = analyze([four()],observed={"1":"1","2":"=1","3":"=1"},
                    validation={"4":"=1","5":"=2"})
        self.assertEqual(r["validation"]["failed"],[])
        self.assertFalse(r["validation"]["jointly_feasible"])
        self.assertEqual(r["validation"]["status"],"contradicted")

    def test_validation_isolation(self):
        d = demo()
        a = analyze(**d)
        self.assertEqual(a["candidate_powers"],[dict(label=46,base=28,exponent=2)])
        self.assertEqual(a["validation"]["tested"],50)
        self.assertLess(Fraction(a["relative_width_max"]),Fraction(3,10**9))
        d["validation"]["28"] = "=1"
        b = analyze(**d)
        self.assertEqual(b.pop("validation")["failed"],[28])
        self.assertEqual(a.pop("validation")["status"],"compatible")
        self.assertEqual(a,b)

    def test_transfer_fails_under_unit_rescaling(self):
        # Rescale all kg interactions together. This keeps every ordinary
        # conversion consistent but breaks the special power identity.
        doc = json.loads((ROOT/"docs/examples/h-codata-test.json").read_text())
        row = dict(doc["targets"]["2022"])
        for k,(u,v) in doc["key"].items():
            if "kilogram" in (u,v):
                mant,_,e = row[k].partition("e")
                row[k] = mant+"e"+str(int(e or 0)+(1 if u=="kilogram" else -1))
        d = demo()
        self.assertEqual(audit(d["examples"],row)["status"],"compatible")
        r = audit(d["examples"],row,True)
        self.assertEqual(r["status"],"inconsistent")
        self.assertTrue(r["structural_model_compatible"])
        self.assertEqual(r["single_deletions"],[])

    def test_fault_diagnosis(self):
        r = audit(**demo(True))
        self.assertEqual(r["single_deletions"],[28])
        model = fit([four()])
        row = {"1":"=2","4":"=1"}
        self.assertEqual(diagnose(model,row)["single_deletions"],[1,4])
        row.update({"2":"=3","7":"=1"})
        self.assertEqual(diagnose(model,row)["single_deletions"],[])

    def test_exact_transport_dual(self):
        # With log2 node values a,b,c in [0,2], the extra word requires
        # c=2a. Check the ratio b/a in log coordinates by full enumeration.
        arcs = {1:(0,1),2:(0,2),3:(0,3),4:(1,2),5:(1,3)}
        extra = [(1,-5)]
        for lo,hi,d in product(range(3),range(3),range(-2,3)):
            if lo>hi:
                continue
            box = {1:(Fraction(1),Fraction(4)),2:(Fraction(1),Fraction(4)),
                   3:(Fraction(2)**lo,Fraction(2)**hi),4:(Fraction(2)**d,)*2}
            expected = any(lo<=a2<=hi and 0<=a2+2*d<=4 for a2 in range(5))
            self.assertEqual(feasible(4,arcs,box,extra),expected)

    def test_bad_inputs(self):
        with self.assertRaises(ValueError):
            analyze([{str(i):"=1" for i in range(1,13)}])
        for kw in ({"observed":{"4":"=1"}},{"observed":{"1":"=1"},"validation":{"1":"=1"}},
                   {"use_extra":1},{"validation":{"42":"=1"}}):
            with self.assertRaises(ValueError):
                analyze([four()],**kw)

    def test_cli_and_replay(self):
        for cmd in ("network","network-audit"):
            p = subprocess.run([sys.executable,"-m","pacland.sextant","h","demo",cmd],
                               cwd=ROOT/"src",text=True,capture_output=True)
            self.assertEqual(p.returncode,0,p.stderr)
            r = json.loads(p.stdout)["result"]
            self.assertEqual(r["status"],"complete" if cmd=="network" else "inconsistent")
        self.assertIn("[REPLAYED]",sextant.verify("h-network"))
