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
