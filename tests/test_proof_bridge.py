import unittest
from unittest.mock import patch
from pacland.proof_bridge import compare_towers, discriminate_bridges, solve_bridge_constraints


class TestProofBridge(unittest.TestCase):
    def test_inventory(self):
        a = {"nodes": {"old": {}}}
        b = {"nodes": {"new": {}}}
        result = compare_towers(a, b, {"gauge_group": {
            "source": "old", "target": "new", "bridge_declaration": "candidate"}})
        self.assertEqual(result["incomplete"], 9)
        self.assertEqual(result["obligations"][0]["status"], "awaiting_bridge_review")
        self.assertFalse(result["verified"])

    @patch("pacland.h_tools.run")
    def test_choose_adapter(self, run):
        candidates = {"a": {"probe": True}, "b": {"probe": False}}
        result = discriminate_bridges(candidates, {})
        run.assert_called_once_with("choose", {"candidates": candidates, "observed": {}})
        self.assertFalse(result["verified"])

    @patch("pacland.h_tools.run")
    def test_solve_adapter(self, run):
        result = solve_bridge_constraints([[1, 1]], [10], {"sum": [1, 1]})
        run.assert_called_once_with("solve", {"M": [[1, 1]], "b": [10],
                                             "targets": {"sum": [1, 1]}, "probes": {}})
        self.assertFalse(result["verified"])
