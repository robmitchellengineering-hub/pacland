import unittest
from pacland.proof_import import import_manifest


class TestProofImport(unittest.TestCase):
    def fixture(self):
        return {"schema": 1, "environment": {
            "repository": "https://example.org/fixture", "commit": "a"*40,
            "mathlib_commit": "b"*40, "lean_version": "fixture",
            "toolchain": "fixture"}, "roots": ["A.result"],
            "declarations": [{"name": "A.result", "statement": "True",
                              "dependencies": ["True.intro"], "axioms": []}]}

    def test_import(self):
        a = import_manifest(self.fixture())
        self.assertEqual(len(a["closure"]["missing"]), 1)
        self.assertFalse(a["verified"])
        b = self.fixture()
        b["environment"]["commit"] = "c"*40
        self.assertNotEqual(a["roots"], import_manifest(b)["roots"])

    def test_duplicate(self):
        a = self.fixture()
        a["declarations"] *= 2
        with self.assertRaises(ValueError):
            import_manifest(a)

    def test_unpinned(self):
        a = self.fixture()
        a["environment"]["commit"] = "main"
        with self.assertRaises(ValueError):
            import_manifest(a)
