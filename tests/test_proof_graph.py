import unittest
from pacland.proof_graph import declaration_id, dependency_closure


class TestProofGraph(unittest.TestCase):
    def test_environment_identity(self):
        self.assertNotEqual(declaration_id("old", "YM.exists"),
                            declaration_id("new", "YM.exists"))
        self.assertNotEqual(declaration_id("old", "A.exists"),
                            declaration_id("old", "B.exists"))

    def test_closure(self):
        nodes = {"a": {"dependencies": ["b", "missing"], "axioms": []},
                 "b": {"dependencies": ["a", "c"], "axioms": ["sorryAx"]},
                 "c": {"dependencies": []}}
        result = dependency_closure(nodes, ["a"])
        self.assertEqual(result["reachable"], ["a", "b", "c"])
        self.assertEqual(result["missing"], ["missing"])
        self.assertEqual(result["reported_axioms"], ["sorryAx"])
        self.assertEqual(result["unknown_axioms"], ["c"])
        self.assertFalse(result["verified"])

    def test_malformed_dependencies(self):
        with self.assertRaises(ValueError):
            dependency_closure({"a": {"dependencies": "b"}}, ["a"])
