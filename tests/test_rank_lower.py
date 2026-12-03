import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

import unittest

from pacland import complexity


class TestRankLower(unittest.TestCase):
    def setUp(self):
        # flat-case complete network f_{6,3}, balanced partition S = {0,1,2}
        self.points, self.sizes, self.wires, self.labels = complexity.complete_network(6, 3)
        self.I1, self.I2 = complexity.partition_by_nodes(self.labels, {0, 1, 2})
        # the certificate is the slow part — compute it once and reuse across the assertions
        self.cert = complexity.certified_log_rank(self.points, self.sizes, self.wires, self.I1, self.I2)
        self.actual = complexity.actual_log_rank_crossing(self.wires, self.I1, self.I2)

    def test_certificate_is_nontrivial(self):
        self.assertGreater(self.cert, 2.0, "certified log-rank should be non-trivial (> 2 bits)")

    def test_certificate_does_not_overclaim(self):
        self.assertLessEqual(self.cert, self.actual + 1e-6, "certificate must not over-claim (certified ≤ actual)")

    def test_complexity_deficit_is_nonnegative(self):
        deficit = self.actual - self.cert
        self.assertGreaterEqual(deficit, -1e-6, "deficit must be non-negative (never over-claim)")


if __name__ == "__main__":
    unittest.main()
