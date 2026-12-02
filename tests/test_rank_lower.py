import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

import unittest

from pacland import complexity


class TestRankLower(unittest.TestCase):
    def setUp(self):
        self.points, self.sizes, self.wires, self.I1, self.I2 = complexity.triangle_demo(ell=5)

    def test_certificate_is_nontrivial(self):
        cert = complexity.certified_rank(self.points, self.sizes, self.wires, self.I1, self.I2, max_r=16)
        self.assertGreaterEqual(cert, 2, "certificate should be non-trivial (≥ 2)")

    def test_certificate_does_not_overclaim(self):
        cert = complexity.certified_rank(self.points, self.sizes, self.wires, self.I1, self.I2, max_r=16)
        actual = complexity.actual_rank_crossing(self.wires, self.I1, self.I2)
        self.assertLessEqual(cert, actual, "certificate must not over-claim (certified ≤ actual)")


if __name__ == "__main__":
    unittest.main()
