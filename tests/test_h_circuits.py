"""Sparse real-valued discovery and exact interval diagnosis."""
from fractions import Fraction
from pathlib import Path
import json
import subprocess
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"src"))
from pacland import sextant
from pacland.h_balance import balance
from pacland.h_circuits import circuits, reading
from pacland.h_tools import run


def examples():
    return [{"a":f"{i}(0)","b":f"{j}(0)","c":f"{i+j}(1)","d":f"{2*i+j}(1)"}
            for i,j in [(13,30),(45,19),(22,51),(12,37)]]


class AdditiveTests(unittest.TestCase):
    def test_parse(self):
        self.assertEqual(reading("-0.003(15)"),(Fraction(-3,1000),Fraction(15,1000)))
        for v in ("1(2)0","3.0","-3(-1)",0,True,None):
            with self.assertRaises(ValueError):
                reading(v)

    def test_sparse_and_latent(self):
        rows = examples()
        r = circuits(rows,available=["a","b","d","distractor"],observed={"a":"10(1)","b":"50(1)"})
        self.assertEqual(r["measure"],["a","b"])
        self.assertEqual(r["excluded"],["distractor"])
        self.assertEqual(r["predictions"]["d"],{"value":"70","radius":"3"})
        self.assertEqual(r["minimum_readings"],2)
        self.assertEqual(r["dimension"],2)
        self.assertEqual(circuits(rows,available=["a"])["minimum_readings"],1)

    def test_isolation(self):
        data = dict(examples=examples(),observed={"a":"10(1)","b":"50(1)"})
        a = run("circuits",dict(data,validation={"d":"70(0)"}))
        b = run("circuits",dict(data,validation={"d":"80(0)"}))
        self.assertEqual(a.pop("validation")["failed"],[])
        self.assertEqual(b.pop("validation")["failed"],["d"])
        self.assertEqual(a,b)
        with self.assertRaises(ValueError):
            run("circuits",dict(data,validation={"b":"20(1)"}))

    def test_ineligible(self):
        for kwargs in ({"multiple":True},{"min_support":5},{"available":["a","a"]},
                       {"observed":{"unknown":"-2(1)"}},{"available":["other"]}):
            with self.assertRaises(ValueError):
                circuits(examples(),**kwargs)
        with self.assertRaises(ValueError):
            circuits([{"a":"1(0)","b":"3(0)","c":"9(0)"}]*4)

    def test_bounds_and_ambiguity(self):
        edges = {"x":["a","b"],"y":["b","c"],"z":["a","c"],"u":["a","d"]}
        values = {"x":"5(1)","y":"3(1)"}
        r = balance(edges,values,multiple=1,query="z")
        self.assertEqual(r["range"],["6","10"])
        self.assertIsNone(balance(edges,values,query="u")["range"])
        values["z"] = "12(0)"
        failed = balance(edges,values,multiple=1)
        self.assertEqual(set(failed["single_deletions"]),{"x","y","z"})
        self.assertEqual(failed["shortfall"],"2")
        self.assertEqual(balance(edges,values,multiple=2)["status"],"compatible")

    def test_two_conflicts(self):
        edges = {"a":["x","y"],"b":["x","y"],"c":["v","w"],"d":["v","w"]}
        values = dict(a="1(0)",b="2(0)",c="3(0)",d="4(0)")
        r = balance(edges,values)
        self.assertFalse(r["single_deletions"])
        self.assertEqual(r["pair_deletions"],[("a","c"),("a","d"),("b","c"),("b","d")])

    def test_demo_and_replay(self):
        for name in ("circuits","balance"):
            p = subprocess.run([sys.executable,"-m","pacland.sextant","h","demo",name],
                               cwd=ROOT/"src",capture_output=True,text=True)
            self.assertEqual(p.returncode,0,p.stderr)
            r = json.loads(p.stdout)["result"]
            if name=="circuits":
                self.assertEqual(r["validation"]["failed"],["L2M5"])
            else:
                self.assertEqual(len(r["pair_deletions"]),7)
        self.assertIn("[REPLAYED]",sextant.verify("h-xray"))
