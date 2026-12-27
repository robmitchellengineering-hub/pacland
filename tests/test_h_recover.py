"""End-to-end checks for the H recovery and validation boundary."""
import copy
from pathlib import Path
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))
from pacland import h_tools, sextant


class RecoveryTest(unittest.TestCase):
    def setUp(self):
        self.payload = copy.deepcopy(h_tools.DEMOS["recover"])

    def test_measurement_plan(self):
        r = h_tools.run("recover", {"mode":"guarded"})
        self.assertEqual(r["status"],"incomplete")
        self.assertEqual(len(r["missing"]),12)
        self.assertEqual(r["measurement_words"]["check1"],[7,4,1,11])
        del self.payload["readings"]["4"]
        r = h_tools.run("recover",self.payload)
        self.assertEqual(r["missing"],["4"])
        self.assertEqual(r["validation"]["status"],"not_scored")
        self.assertNotIn("predictions",r)

    def test_seven_inputs(self):
        r = h_tools.run("recover",self.payload)
        self.assertEqual(r["relators_checked"],180)
        self.assertEqual(len(r["derivation"]),18)
        self.assertEqual(r["validation"]["status"],"matched")
        self.assertEqual(r["predictions"]["gate"],[-3,4,0,0])
        self.assertEqual(r["analysis"]["squared_axis_quaternions"]["gate"]["word"],[1])
        self.assertEqual(r["analysis"]["slope_2_equivariant_lifts"],["base"])

    def test_validation_cannot_change_prediction(self):
        self.payload["validation"]["other"] = [1,0,0,0]
        self.payload["analyze"] = False
        self.payload["all_images"] = True
        with patch.object(h_tools,"worker",wraps=h_tools.worker) as worker:
            r = h_tools.run("recover",self.payload)
        self.assertNotIn("validation",worker.call_args.args[1])
        self.assertEqual(r["predictions"]["other"],[25,-4,-8,20])
        self.assertEqual(r["validation"]["failed"],["other"])
        self.assertEqual(r["validation"]["status"],"contradicted")
        self.assertEqual(len(r["images"]),5)
        self.assertNotIn("analysis",r)

    def test_guarded_repair_and_rejection(self):
        p = self.payload
        p.update(mode="guarded",analyze=False)
        p["readings"].update(check1=[1186345,-824656,580112,-460340],
                             check2=[-1467,-1800,672,2876],
                             check3=[34439,32878,50198,-161938],
                             check4=[327,946,378,1734],
                             check5=[-27366651,-304485768,13379216,-187353132])
        p["readings"]["11"] = [1,0,0,0]
        r = h_tools.run("recover",p)
        self.assertEqual(r["status"],"corrected")
        self.assertEqual(r["correction"]["key"],"11")
        self.assertEqual(r["correction"]["replacement"],[-7,20,20,16])
        self.assertEqual(r["validation"]["status"],"matched")
        p["readings"]["check3"] = [1,0,0,0]
        r = h_tools.run("recover",p)
        self.assertEqual(r["status"],"inconsistent")
        self.assertNotIn("images",r)

    def test_exact_mode_limit(self):
        # A single sign error can be another perfectly valid representation.
        self.payload["readings"]["1"] = [1,-2,2,-2]
        r = h_tools.run("recover",self.payload)
        self.assertEqual(r["status"],"recovered")
        self.assertEqual(r["images"]["0"]["1"],[1,-2,2,-2])
        self.assertIsNone(r["correction"])
        self.assertEqual(r["analysis"]["slope_2_equivariant_lifts"],[])

    def test_bad_input(self):
        for payload in ({"mode":"blind"},{"presentation":1},{"readings":{"3":[1,0,0,0]}},
                        {"readings":{"1":[0,0,0,0]}},{"validation":{"x":[1,0,0,0]}},
                        {"queries":{"bad":{"word":[True],"presentation":0}}}):
            with self.assertRaises(ValueError):
                h_tools.run("recover",payload)

    def test_replay(self):
        self.assertIn("[REPLAYED]",sextant.verify("h-seven-readings"))
