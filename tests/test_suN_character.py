import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

import unittest

from pacland import suN_character as sun


class TestSuNCharacter(unittest.TestCase):
    """Four independent checks on the Weyl-ladder rung 1 (the character expansion)."""

    def test_haar_normalization(self):
        # ∫_{SU(N)} 1 dU = 1 : the trivial character at β=0 is the normalised Haar mass
        for N in [2, 3]:
            self.assertAlmostEqual(sun.heat_kernel_coeff([0] * (N - 1), beta=0.0, n=32), 1.0, places=6)

    def test_su2_seed_matches_bessel(self):
        # the Weyl integral must reproduce (2j+1)·I_{2j+1}(2β)/β to machine precision
        self.assertLess(sun.verify_su2_seed(beta=1.0, n=48), 1e-9)

    def test_weyl_dimensions(self):
        cases = [
            (2, [1], 2),
            (2, [2], 3),
            (3, [1, 0], 3),
            (3, [1, 1], 3),
            (3, [2, 1], 8),
            (3, [2, 0], 6),
        ]
        for N, lam, known in cases:
            self.assertAlmostEqual(sun.weyl_dimension(lam), known, places=9,
                                   msg=f"SU({N}) λ={lam}")

    def test_false_lift(self):
        # the naive torus kernel is NOT the full SU(N) kernel (the false-lift negative)
        res = sun.verify_false_lift(beta=1.0, n=40)
        for N, (full, torus) in res.items():
            self.assertGreater(abs(full - torus), 1e-3,
                               msg=f"SU({N}) torus {torus:.4f} vs full {full:.4f}")

    def test_su3_orthogonality(self):
        # ∫ χ_λ χ̄_μ dU = δ_{λμ} for SU(3) — the Peter–Weyl seed at N=3 (machine precision)
        self.assertLess(sun.verify_su3_orthogonality(n=48), 1e-9)


if __name__ == "__main__":
    unittest.main()
