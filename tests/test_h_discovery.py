"""Regression tests for learning, transfer, exact planning and failed hypotheses."""
from copy import deepcopy
from itertools import combinations
import json
from pathlib import Path
import subprocess
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"src"))
from pacland import sextant
from pacland.h_discovery import canonical, discover, inverse_word
from pacland.h_tools import DEMOS, run


class DiscoveryTests(unittest.TestCase):
    def test_unknown_affine_network(self):
        data = deepcopy(DEMOS["discover"])
        known = data.pop("observed")
        expected = data.pop("validation")
        r = run("discover",data)
        self.assertEqual(r["plan"]["measure"],[1,2,3])
        self.assertEqual(r["plan"]["binary_lower_bound"],3)
        self.assertEqual(r["inferred_count"],7)
        data["observed"] = known
        data["validation"] = expected
        r = run("discover",data)
        self.assertEqual(r["validation"]["tested"],3)
        self.assertEqual(r["validation"]["status"],"matched")
        self.assertEqual(r["predictions"]["6"],["40","47"])

    def test_frozen_holdout(self):
        data = deepcopy(DEMOS["discover"])
        clean = run("discover",data)
        data["validation"]["6"] = [40,-47]
        poisoned = run("discover",data)
        self.assertEqual(poisoned.pop("validation")["failed"],[6])
        clean.pop("validation")
        self.assertEqual(clean,poisoned)
        data["validation"]["1"] = [4,3]
        with self.assertRaises(ValueError):
            run("discover",data)

    def test_affine_to_permutation(self):
        data = dict(DEMOS["discover"],training_kind="affine",kind="permutation",size=4,
                    observed={"1":[1,0,2,3],"2":[0,2,1,3],"3":[0,1,3,2]},
                    validation={"4":[1,2,0,3],"5":[0,2,3,1],"6":[1,2,3,0]})
        r = run("discover",data)
        self.assertEqual(r["validation"]["status"],"matched")
        data["observed"]["4"] = [2,0,1,3]
        del data["validation"]["4"]
        r = run("discover",data)
        self.assertEqual(r["status"],"inconsistent")
        self.assertEqual(r["predictions"],{})
        self.assertTrue(r["failed_relations"])
        self.assertIsNone(r["plan"])

    def test_detects_noncommuting_quaternion(self):
        r = discover("quaternion",[2,5,100],relations=[[2,5,-100]],
                     observed={"2":[0,1,0,0],"5":[0,0,2,0]})
        self.assertEqual(r["predictions"],{"100":[0,0,0,1]})
        r = discover("quaternion",[2,5,100],relations=[[2,5,-100]],
                     observed={"2":[0,1,0,0],"100":[0,0,0,-1]})
        self.assertEqual(r["predictions"],{"5":[0,0,-1,0]})

    def test_accidental_coincidence(self):
        data = dict(kind="affine",labels=[1,2],examples=[{"1":[3,4],"2":[3,4]}],
                    observed={"1":[2,7]},validation={"2":[5,1]})
        self.assertEqual(discover(**data)["validation"]["status"],"contradicted")
        r = discover(**data,binary_characters=[{"1":1,"2":0}])
        self.assertEqual(len(r["excluded"]),1)
        self.assertEqual(r["plan"]["measure"],[2])
        self.assertEqual(r["validation"]["untested"],[2])
        self.assertEqual(r["predictions"],{})

    def test_planner_budget(self):
        args = dict(kind="affine",labels=[1,2,3,4,5],
                    relations=[[1,2,3],[2,4,5],[3,4,5]])
        greedy = discover(**args,search_budget=0)["plan"]
        self.assertFalse(greedy["minimum_for_elimination"])
        self.assertEqual(greedy["sufficient_count"],3)
        exact = discover(**args)["plan"]
        self.assertTrue(exact["minimum_for_elimination"])
        self.assertEqual(exact["sufficient_count"],2)

    def test_planner_against_brute_force(self):
        labels = [1,2,3,4,5]
        pool = list(combinations(labels,3))
        for relations in combinations(pool,4):
            def done(seed):
                known = set(seed)
                for _ in labels:
                    for eq in relations:
                        if len(set(eq)-known)==1:
                            known.update(eq)
                return known==set(labels)
            minimum = next(n for n in range(6) if any(done(c) for c in combinations(labels,n)))
            plan = discover("affine",labels,relations=list(map(list,relations)))["plan"]
            self.assertTrue(done(plan["measure"]))
            self.assertEqual(plan["sufficient_count"],minimum)

    def test_signed_rotations(self):
        w = (-1,2,-3,4)
        for v in (w,inverse_word(w)):
            for j in range(len(v)):
                self.assertEqual(canonical(v[j:]+v[:j]),canonical(w))

    def test_input_errors(self):
        for patch in ({"labels":[1,1]}, {"labels":[True,2]}, {"examples":[{}]},
                      {"max_length":5}, {"relations":[[1,-1]]},
                      {"binary_characters":[{"1":True,"2":1}]},
                      {"binary_characters":[{"1":1,"2":0}]},
                      {"observed":{"1":[0,1]}}, {"observed":{"1":[1,1.2]}},
                      {"observed":{"1":[1,1]},"examples":[{"1":[1,0],"2":[1,1]}]}):
            data = dict(kind="affine",labels=[1,2],relations=[[1,-2]])
            with self.assertRaises(ValueError):
                discover(**{**data,**patch})

    def test_cli_and_replay(self):
        p = subprocess.run([sys.executable,"-m","pacland.sextant","h","demo","discover"],
                           cwd=ROOT/"src",capture_output=True,text=True)
        self.assertEqual(p.returncode,0,p.stderr)
        self.assertEqual(json.loads(p.stdout)["result"]["validation"]["status"],"matched")
        self.assertIn("[REPLAYED]",sextant.verify("h-discovery"))

    def test_transfer_file_and_negative_control(self):
        path = ROOT/"docs/examples/h-transfer.json"
        data = json.loads(path.read_text())
        result = run("discover",data)
        self.assertEqual(result["predictions"],data["validation"])
        self.assertEqual(result["validation"]["tested"],18)
        self.assertEqual(len(result["excluded"]),4)
        del data["binary_characters"]
        result = run("discover",data)
        self.assertEqual(result["status"],"inconsistent")
        self.assertEqual(result["predictions"],{})
        self.assertEqual(result["validation"]["status"],"not_scored")

    def test_binary_ambiguity(self):
        data = json.loads((ROOT/"docs/examples/h-transfer.json").read_text())
        del data["observed"]["5"]
        del data["validation"]
        r = run("discover",data)
        self.assertEqual(r["plan"]["binary_ambiguity_basis"],[[5,7,25]])
        self.assertEqual(r["plan"]["measure"],[5])

    def test_six_sign(self):
        data = deepcopy(DEMOS["six"])
        trace = data.pop("trace")
        r = run("six",data)
        self.assertEqual(r["status"],"ambiguous")
        self.assertEqual(r["trace_word"],[5])
        self.assertEqual(r["linear_rank"],11)
        self.assertEqual(len(r["alternatives"]),2)
        r = run("six",dict(data,trace=trace,all_images=True))
        self.assertEqual(r["images"]["0"]["5"],[-1,-58,14,14])
        self.assertEqual(len(r["images"]),5)
        wrong = run("six",dict(data,trace={"word":[5],"sign":0}))
        self.assertEqual(wrong["status"],"inconsistent")
        self.assertIn("[REPLAYED]",sextant.verify("h-six-sign"))

    def test_six_degenerate_and_zero_traces(self):
        one,minus,i = [1,0,0,0],[-1,0,0,0],[0,1,0,0]
        def case(row):
            return {"readings":dict(zip(("1","15","4","10","2","6"),row))}
        data = case([minus,i,minus,one,one,minus])
        r = run("six",data)
        self.assertEqual(r["status"],"more_data_needed")
        self.assertEqual(r["kernel_dimension"],3)
        self.assertEqual(r["full_reading_label"],5)
        self.assertEqual(run("six",dict(data,seventh=one))["status"],"recovered")
        data = case([minus,minus,i,minus,minus,minus])
        r = run("six",dict(data,trace={"word":[5],"sign":0}))
        self.assertEqual(r["status"],"ambiguous")
        self.assertEqual(r["trace_word"],[5,4])
        self.assertEqual(run("six",dict(data,trace={"word":[5,4],"sign":-1}))["images"]["0"]["5"],i)
        self.assertEqual(run("six",dict(data,seventh=one))["status"],"inconsistent")

    def test_six_invalid_and_missing(self):
        self.assertEqual(len(run("six",{})["missing"]),6)
        for patch in ({"presentation":False},{"readings":{"5":[1,0,0,0]}},
                      {"seventh":[1,0,0,0]}, {"trace":{"word":[6],"sign":1}},
                      {"trace":{"word":[5,7],"sign":1}},{"trace":{"word":[5],"sign":True}}):
            with self.assertRaises(ValueError):
                run("six",{**DEMOS["six"],**patch})
