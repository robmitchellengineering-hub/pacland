"""Golden gate arithmetic, squared paths and inverse reconstruction."""
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))
from pacland.h_tools import run
from pacland.sextant import verify


class GateTests(unittest.TestCase):
    def test_eight_classes(self):
        expected = {41:"1", 3:"-i", 7:"i", 29:"-1", 11:"-1", 13:"-i", 17:"i", 19:"1"}
        for p,s in expected.items():
            r = run("gate", {"p":p})
            self.assertEqual(r["prediction"]["quartic_symbol"], s)
            self.assertEqual(r["computed"]["defect"]%2==0, s=="1")

    def test_order_limits(self):
        for p,k,d in [(13,12,1),(17,16,1),(29,14,1),(41,10,2),(73,24,3),
                      (241,30,4),(401,25,8)]:
            c = run("gate", {"p":p})["computed"]
            self.assertEqual((c["order"],c["defect"]),(k,d))
            self.assertEqual(c["squared_gate_order"], k if k%2 else k//2)

    def test_invalid_domains(self):
        for p in (True,0,2,5,9,25,121,3.0,1000001):
            with self.assertRaises(ValueError):
                run("gate", {"p":p})
        for data in ({"word":[0]}, {"word":[True]}, {"quaternion":[0]*4},
                     {"word":[], "quaternion":[1,0,0,0]}):
            with self.assertRaises(ValueError):
                run("gates",data)

    def test_word_round_trip(self):
        r = run("gates", {"word":[3,-3,1,2,-1,-2],"degree":2})
        self.assertEqual(r["slope_2"],[113,-384,384,288])
        self.assertEqual(r["free_exp_minus_one"]["XY"],"2")
        u = run("gates", {"quaternion":[-3*x for x in r["slope_2"]],"degree":2})
        self.assertEqual(u["reduced_word"],[1,2,-1,-2])
        self.assertEqual(u["status"],"projective_only")
        self.assertEqual(u["central_sign"],-1)
        self.assertEqual(r["presentation_0"],u["presentation_0"])

    def test_membership(self):
        self.assertEqual(run("gates", {"quaternion":[1,2,0,0]})["status"],
                         "outside_projective_subgroup")
        self.assertEqual(run("gates", {"quaternion":[0,1,0,0]})["status"],
                         "outside_projective_subgroup")
        self.assertEqual(run("gates", {"quaternion":[1,0,0,0]})["reduced_word"],[])
        self.assertEqual(run("gates", {"quaternion":[-3,0,0,4]})["presentation_0"],[11,15])

    def test_certificates(self):
        for name in ("h-gate-mod20", "h-gate-paths","h-golden-gate"):
            self.assertIn("[REPLAYED]",verify(name))
