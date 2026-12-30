"""End-to-end checks for the Sextant H JSON interface."""
import json
from pathlib import Path
import subprocess
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))
from pacland import sextant
from pacland.h_tools import DEMOS, run
from pacland.operational_reconstruction import observation_selection


class HOperations(unittest.TestCase):
    def test_path_identification(self):
        payload = DEMOS["identify"]
        result = run("identify", payload)
        self.assertEqual(result["survivors"], ["forward", "reverse"])
        self.assertEqual(result["next_observation"], "slope_3")
        self.assertEqual(result["ranking"][0]["worst_remaining"], 1)
        data = dict(payload, observed={"deck":8, "slope_3":[98,-18,54,39]})
        self.assertEqual(run("identify", data)["survivors"], ["forward"])
        data["observed"]["deck"] = 0
        self.assertEqual(run("identify", data)["status"], "inconsistent")

    def test_separation(self):
        r = run("compare", DEMOS["compare"])
        self.assertEqual(r["status"], "different")
        self.assertEqual(r["distinguished_by"], ["slope_3","filtered"])
        self.assertEqual(r["leading_difference"]["degree"], 2)
        self.assertEqual(r["leading_difference"]["tensor"]["XZ"], "-2")

    def test_word_certificates(self):
        for w in ([-10,-7,5], [26,-26], [17,19,-17,-19]):
            self.assertEqual(run("compare", {"left":w,"right":[]})["status"], "equal")
        # This equality needs more than the short local moves implemented here.
        r = run("compare", {"left":[19,19,17,17],"right":[17,17,19,19]})
        self.assertEqual(r["status"], "undetermined")
        self.assertEqual(r["distinguished_by"], [])
        with self.assertRaises(ValueError):
            run("compare", {"left":[3],"right":[]})

    def test_action_projection(self):
        small = run("action", DEMOS["action"])["coefficients"]
        self.assertEqual(small["Y"]["XXZ"], "1")
        high = run("action", {"degree":5})
        self.assertEqual(high["relators_checked"], 36)
        terms = high["coefficients"]["Y"]
        self.assertEqual({k:v for k,v in terms.items() if len(k)<=3}, small["Y"])
        self.assertTrue(any(len(k)==5 for k in terms))
        with self.assertRaises(ValueError):
            run("action", {"degree":8})

    def test_replays(self):
        for name in ("h-mobius-inversion","h-selective-nilpotence","h-non-inner-derivation"):
            self.assertIn("[REPLAYED]", sextant.verify(name))

    def test_linear_property(self):
        result = run("solve", DEMOS["solve"])
        self.assertEqual(result["targets"]["total"]["value"], "13")
        self.assertEqual(result["targets"]["total"]["row_weights"], ["1","1"])
        self.assertEqual(result["targets"]["difference"]["possible_values"], ["10","8"])
        self.assertEqual(result["plan"][0]["probe"], "first")
        self.assertEqual(result["unresolved_after_plan"], [])
        r = run("solve", {"M":[[2]],"b":["1/3"]})
        self.assertEqual(r["particular"], ["1/6"])
        self.assertEqual(r["status"], "unique")

    def test_inconsistent_linear(self):
        r = run("solve", {"M":[[1],[2]],"b":[2,5]})
        self.assertEqual(r["status"], "inconsistent")
        a,b = map(int,r["row_weights"])
        self.assertEqual(a+2*b, 0)
        self.assertNotEqual(2*a+5*b, 0)
        with self.assertRaises(ValueError):
            run("solve", {"M":[[0.5]],"b":[2]})

    def test_partitions(self):
        table = {str(i):{"weak":int(i==0),"balanced":i%2} for i in range(4)}
        self.assertEqual(observation_selection(table).data["next_observation"], "balanced")
        self.assertEqual(run("choose", {"candidates":table,"observed":{"balanced":1}})["status"],
                         "indistinguishable")
        for n,status in [(1,"unique"),(2,"inconsistent")]:
            self.assertEqual(run("choose", {"candidates":table,"observed":{"weak":n}})["status"], status)
        self.assertIsNone(observation_selection(4).data["next_observation"])

    def test_boolean_recovery(self):
        data = DEMOS["boolean"]
        r = run("boolean",data)
        self.assertEqual(set(r["nonzero_monomials"]), {"001","110"})
        self.assertEqual(r["predictions"]["111"], 0)
        partial = dict(data,samples={"000":0})
        self.assertEqual(len(run("boolean",partial)["missing"]), 6)
        for bit,status in [(0,"unique_under_degree_bound"),(1,"inconsistent")]:
            extra = dict(data,samples={**data["samples"],"111":bit})
            self.assertEqual(run("boolean",extra)["status"],status)

    def test_order_observation(self):
        r = run("order", DEMOS["order"])
        self.assertEqual(r["order"], 12)
        self.assertEqual(r["power_orders"], {"112":3,"84":1,"48":1})
        self.assertEqual(run("order", {"permutation":list(range(1,14))+[0]})["matches"], [14])
        self.assertEqual(run("order", {"permutation":[0]})["matches"], [])
        with self.assertRaises(ValueError):
            run("order", {"permutation":[1,1]})

    def test_observations(self):
        self.assertTrue(run("scan",DEMOS["scan"])["pattern_present"])
        r = run("scan",{"rows":[[0,10,11,1],[1,11,10,0]]})
        self.assertFalse(r["pattern_present"])
        self.assertEqual(len(r["swap_rows_requiring_full_completion"]), 2)
        with self.assertRaises(ValueError):
            run("scan",{"rows":[[0,10,11,1],[0,10,12,1]]})

    def test_cli(self):
        command = [sys.executable,"-m","pacland.sextant","h","solve","-"]
        def invoke(text):
            return subprocess.run(command, cwd=ROOT/"src", input=text, text=True, capture_output=True)
        ok = invoke(json.dumps(DEMOS["solve"]))
        self.assertEqual(ok.returncode,0,ok.stderr)
        self.assertFalse(json.loads(ok.stdout)["example"])
        bad = invoke("{")
        self.assertEqual(bad.returncode,2)
        self.assertNotIn("Traceback",bad.stderr)


if __name__=="__main__":
    unittest.main()
