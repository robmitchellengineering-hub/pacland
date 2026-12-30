"""Regression checks for the two gate charts and the residual sign character."""
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))
from pacland.h_tools import run
from pacland.sextant import verify


def sign(g, value):
    return {"word":[g], "trace_sign":value}


class GateChartTests(unittest.TestCase):
    def test_equivariant_plan(self):
        r = run("signs", {})
        self.assertEqual(len(r["survivors"]),4)
        self.assertEqual(r["minimum_additional_signs"],2)
        self.assertEqual(len(r["plan"]),2)
        r = run("signs", {"observations":[sign(19,1)], "probe":[21,-19]})
        self.assertEqual(set(r["survivors"]),{"base","chi5+chi13"})
        self.assertEqual(r["plan"],[[1]])
        self.assertEqual(r["next_observation"]["trace_signs"],{"base":-1,"chi5+chi13":1})
        self.assertEqual(set(r["probe"]["trace_signs"].values()),{-1})

    def test_two_trace_readings(self):
        for c,x,name in [(1,-1,"base"),(1,1,"chi5+chi13"),(-1,-1,"chi5"),(-1,1,"chi13")]:
            result = run("signs", {"observations":[sign(19,c),sign(1,x)]})
            self.assertEqual(result["survivors"],[name])
            self.assertEqual(result["counts_after_readings"],[2,1])
            self.assertIsNone(result["next_observation"])

    def test_full_lifts(self):
        obs = [{"word":w,"quaternion":q} for w,q in [
            ([19],[34,-8,56,8]),([21,-19],[-3,4,0,0]),
            ([-12,24],[-3,0,4,0]),([11,15],[-3,0,0,4])]]
        for eq,n in [(False,16),(True,2)]:
            r = run("signs", {"equivariant":eq,"observations":obs})
            self.assertEqual(len(r["survivors"]),n)
            self.assertEqual(r["minimum_additional_signs"],n.bit_length()-1)

    def test_inconsistent_and_invalid(self):
        r = run("signs", {"observations":[sign(1,1),sign(1,-1)]})
        self.assertEqual(r["status"],"inconsistent")
        self.assertIsNone(r["minimum_additional_signs"])
        for data in ({"probe":[3]}, {"equivariant":1}, {"observations":[sign(19,True)]},
                     {"observations":[{"word":[],"quaternion":[0,0,0,0]}]}):
            with self.assertRaises(ValueError):
                run("signs",data)

    def test_gate_coordinates(self):
        r = run("gate-action", {"degree":4, "axis":"I", "word":[-12,24]})
        self.assertEqual(r["C_power"],0)
        self.assertEqual(r["free_exp_minus_one"],{"J":"1","JJ":"1/2","JJJ":"1/6","JJJJ":"1/24"})
        self.assertEqual(r["coefficients"]["I"]["IIJ"],"-1/8")
        self.assertTrue(any(len(w)==4 for w in r["coefficients"]["I"]))
        r = run("gate-action", {"degree":1,"word":[26]})
        self.assertEqual(r["free_exp_minus_one"],{"I":"1/2","J":"-1/2","K":"-1/2"})
        self.assertEqual(r["C_power"],1)

    def test_conjugation(self):
        # Through degree three the flow on exp(I) differs by D₂(I).
        r = run("gate-action", {"degree":3,"axis":"I","word":[19,21,-19,-19]})
        self.assertEqual(r["C_power"],0)
        d = r["coefficients"]["I"]
        self.assertEqual(r["free_exp_minus_one"],dict(d,I="1",II="1/2",III="1/6"))

    def test_bad_chart(self):
        for data in ({"axis":"X"},{"degree":0},{"degree":8},{"word":[23]}):
            with self.assertRaises(ValueError):
                run("gate-action",data)

    def test_verifiers(self):
        for name in ("h-gate-action","h-gate-signs"):
            self.assertIn("[REPLAYED]",verify(name))
