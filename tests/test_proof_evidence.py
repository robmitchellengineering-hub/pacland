import unittest
from pacland.proof_evidence import assess_receipt, statement_hash


class TestProofEvidence(unittest.TestCase):
    def setUp(self):
        self.receipt = dict(repository="https://example.org/source", module="Example",
                            declaration="Example.result", lean_version="v4.29.0",
                            statement="True", license="Apache-2.0",
                            commit="a"*40, mathlib_commit="b"*40,
                            axioms=["propext"], dependency_manifest_sha256="c"*64,
                            replay_log_sha256="d"*64,
                            statement_sha256=statement_hash("True"))

    def test_complete_metadata_is_not_verification(self):
        result = assess_receipt(self.receipt)
        self.assertEqual(result["status"], "awaiting_replay")
        self.assertFalse(result["verified"])
        self.assertEqual(result["tier"], 3)

    def test_mutations(self):
        for key, value, deficit in [
            ("statement", "False", "statement_sha256"),
            ("commit", "main", "commit"),
            ("axioms", ["sorryAx"], "axioms"),
            ("axioms", ["customAxiom"], "axioms"),
            ("axioms", None, "axioms"),
            ("replay_log_sha256", "", "replay_log_sha256"),
        ]:
            with self.subTest(key=key, value=value):
                result = assess_receipt(dict(self.receipt, **{key: value}))
                self.assertIn(deficit, result["deficits"])
                self.assertFalse(result["verified"])

    def test_missing_metadata(self):
        self.assertEqual(assess_receipt({})["status"], "metadata_incomplete")


    def test_registry_identity_and_no_self_promotion(self):
        import tempfile
        from pathlib import Path
        from pacland import registry
        from pacland.proof_evidence import record_receipt
        old = registry.REGISTRY_DIR
        with tempfile.TemporaryDirectory() as tmp:
            try:
                registry.REGISTRY_DIR = Path(tmp)
                a = record_receipt(self.receipt)
                b = record_receipt(dict(reversed(list(self.receipt.items()))))
                c = record_receipt(dict(self.receipt, commit="e"*40, verified=True, tier=1))
                self.assertEqual(a["id"], b["id"])
                self.assertNotEqual(a["id"], c["id"])
                self.assertFalse(c["verified"])
                self.assertEqual(c["tier"], 3)
                self.assertEqual(len(registry.query("evidence", lambda _: True)), 2)
                self.assertEqual(registry.query("property", lambda _: True), [])
            finally:
                registry.REGISTRY_DIR = old
