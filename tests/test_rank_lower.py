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

    def test_certificate_is_nontrivial(self):
        cert = complexity.certified_log_rank(self.points, self.sizes, self.wires, self.I1, self.I2)
        self.assertGreater(cert, 2.0, "certified log-rank should be non-trivial (> 2 bits)")

    def test_certificate_does_not_overclaim(self):
        cert = complexity.certified_log_rank(self.points, self.sizes, self.wires, self.I1, self.I2)
        actual = complexity.actual_log_rank_crossing(self.wires, self.I1, self.I2)
        self.assertLessEqual(cert, actual + 1e-6, "certificate must not over-claim (certified ≤ actual)")


if __name__ == "__main__":
    unittest.main()
