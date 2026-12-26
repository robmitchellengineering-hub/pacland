"""Regression checks for the S4 and deck-marked group replay."""
import pathlib
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "src"))

from pacland import h_reconstruction as h, sextant
from pacland.operational_reconstruction import class2_quotient


class DeckBridgeTest(unittest.TestCase):
    def test_words_and_deck(self):
        report = sextant.verify("h-deck-isomorphism")
        self.assertIn("[REPLAYED]", report)
        self.assertIn("576 products", report)
        self.assertNotIn("kernel-checked", report)

    def test_quotient_semantics(self):
        self.assertEqual(sextant.CATALOG["bridge-object"]["verdict"], "IMPOSSIBLE")
        self.assertEqual(sextant.CATALOG["mod2-lcs"]["verdict"], "IRREDUCIBLE")
        self.assertTrue(class2_quotient().data["deck_word_isomorphisms_all_five"])
        self.assertNotIn("kernel-checked", sextant.classify("mod2-lcs"))

    def test_universal_and_missing_inputs(self):
        self.assertIn("[UNVERIFIED]", sextant.verify("universal-h"))
        with patch.object(h, "REPLAY_DIR", pathlib.Path(__file__)):
            self.assertIn("[UNVERIFIED]", sextant.verify("h-prime-exchange"))

    def test_empty_replay_is_not_evidence(self):
        with patch.object(h.subprocess, "run") as call:
            call.return_value.returncode = 0
            call.return_value.stdout = "PASS partial output"
            call.return_value.stderr = ""
            self.assertEqual(h.replay("h-deck-isomorphism")[0], "UNVERIFIED")

    @unittest.skipIf(sys.version_info < (3,10), "SymPy 1.14 replay requires Python 3.10+")
    def test_exchange_and_subquotient(self):
        report = sextant.verify("h-linear-deck")
        self.assertIn("[REPLAYED]", report)
        self.assertIn("3276 two-step transports", report)
        self.assertIn("444 engine rows", report)
        self.assertIn("Frames 91 stabilizer 24", report)
        self.assertIn("29 root 12 PGL 24360", report)
        self.assertIn("29 root 12 PSL 12180", report)
        geometry = sextant.verify("h-cross-prime-kernel")
        self.assertIn("[REPLAYED]", geometry)
        self.assertIn("4095 intersection checks", geometry)
        self.assertIn("24 closed paths agree", geometry)
        self.assertIn("kernel at 13 of size 29816640", geometry)
        conic = sextant.verify("h-conic-lift")
        self.assertIn("[REPLAYED]", conic)
        self.assertIn("264 rotations checked", conic)
        self.assertIn("5127 -2564 32860225", conic)
        self.assertIn("conic matches all 91 exchange frames", conic)

    @unittest.skipIf(sys.version_info < (3,10), "Requires Python 3.10+ and SymPy 1.14")
    def test_intrinsic_and_path_deck(self):
        for key, markers in (
            ("h-intrinsic-deck", ("640 exact twisted ranks", "125 deck labels")),
            ("h-path-deck", ("characteristic 32-sheet cover", "eight distinct outputs", "optimal three extra bits")),
        ):
            with self.subTest(key=key):
                report = sextant.verify(key)
                self.assertIn("[REPLAYED]", report)
                for marker in markers:
                    self.assertIn(marker, report)

    @unittest.skipIf(sys.version_info < (3,10), "Requires Python 3.10+ and SymPy 1.14")
    def test_three_row_selection(self):
        report = sextant.verify("h-three-row")
        self.assertIn("[REPLAYED]", report)
        self.assertIn("two full completions", report)
        self.assertIn("40 two-row equality patterns", report)
        self.assertIn("three unsigned exchange rows select t=2", report)
        self.assertIn("[UNVERIFIED]", sextant.verify("universal-h"))

    @unittest.skipIf(sys.version_info < (3,10), "Requires Python 3.10+ and SymPy 1.14")
    def test_holonomy_and_marking(self):
        for key, expected in (
            ("h-orbit-selection", "25 orbit pairs, five rational solutions"),
            ("h-flat-holonomy", "four S4-equivariant lifts"),
            ("h-holonomy-kernel", "all eight even masks"),
            ("h-simultaneous-marking", "each high-count coordinate"),
            ("h-prime-dynamics", "determinant classes and ambient bounds"),
            ("h-height-bound", "Conditional minimal prime norm"),
        ):
            with self.subTest(key=key):
                report = sextant.verify(key)
                self.assertIn("[REPLAYED]", report)
                self.assertIn(expected, report)
                self.assertNotIn("kernel-checked", report)
        self.assertIn("[UNVERIFIED]", sextant.verify("universal-h"))
