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
