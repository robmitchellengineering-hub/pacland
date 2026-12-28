"""From the checkout, run PYTHONPATH=src python3 -m unittest discover -s tests -p test_h_prime_observations.py"""
import json
import random
from itertools import permutations
from pathlib import Path
import unittest

from pacland import h_tools
from pacland.h_primes import DEMOS, joint, prime23 as study
from pacland.h_primes.conics import binary
from pacland.h_primes.solve import automorphisms
from pacland.h_incidence import recover_tetrahedral_incidence

ARCHIVE = Path(__file__).resolve().parents[1] / "docs/research/prime-observations"


class TestObservations(unittest.TestCase):
    def test_demo_protocol(self):
        for name,payload in DEMOS.items():
            with self.subTest(task=name):
                json.dumps(h_tools.run(name,payload), allow_nan=False)

    def test_pair_controls(self):
        for p,q,n in [(3,5,0),(17,19,24),(41,43,0),(109,127,24),(65537,65539,24)]:
            r = h_tools.run("prime-pair",dict(p=p,q=q))
            self.assertEqual(r["cube_edges"],n)
        a = h_tools.run("prime-pair",dict(p=17,q=19))
        self.assertEqual(len(set(a["incidence"]) | set(a["shared_edge_pairs"])),48)
        self.assertEqual(a["minimum_shell"]["distinct_pairs"],48)

    def test_wrong_inputs(self):
        for name,kwargs in [("prime-orbits",dict(p=25)),("prime-pair",dict(p=5,q=11)),
                            ("prime-triple",dict(primes=[5,5,7])),("prime23",dict(pairs=[[[0]*3]*2]))]:
            with self.assertRaises(ValueError):
                h_tools.run(name,kwargs)

    def test_triple(self):
        study17 = joint.compare([17,19,23])
        self.assertEqual((study17["common_tuples"],study17["extra_tuples"]),(240,432))
        self.assertEqual(joint.compare([5,7,11])["extra_tuples"],24)
        t = joint.tag_experiment()
        self.assertEqual(t["minimum_shape_labels"],3)
        self.assertEqual(t["best_two_label_extra"],48)

    def test_extra_directions(self):
        for ps,tags,extra in [([17,19,23],[5],0),([17,19,23],[2],120),
                              ([29,31,37],[3,5],96),([11,13,17],[5],384)]:
            d = h_tools.run("prime-triple",dict(primes=ps,tags=tags))
            self.assertEqual(d["retained_directions"]["extra"],extra)
        with self.assertRaises(ValueError):
            h_tools.run("prime-triple",dict(primes=[17,19,23],tags=[4]))

    def test_blind_incidence(self):
        ranks,_ = binary()
        for perm in permutations(range(6)):
            shifted = [ranks[sum(1<<perm[i] for i in range(6) if m>>i&1)] for m in range(64)]
            r = recover_tetrahedral_incidence(shifted)
            self.assertEqual(len(set(r["edges"])),6)
            self.assertTrue(r["cut_rank_matches"])
        altered=ranks.copy()
        altered[15] += 1
        self.assertFalse(recover_tetrahedral_incidence(altered)["cut_rank_matches"])
        with self.assertRaises(ValueError):
            recover_tetrahedral_incidence([2*m.bit_count() for m in range(64)])

    def test_unlabelled(self):
        g=list(map(set,json.loads((ARCHIVE/"prime23/unlabelled.json").read_text())))
        A,_,_=study.graph_only(g)
        for seed in range(8):
            f=list(range(len(g)))
            random.Random(seed).shuffle(f)
            h=[set() for _ in g]
            for i,j in study.edges(g):
                h[f[i]].add(f[j])
                h[f[j]].add(f[i])
            B,_,_=study.graph_only(h)
            self.assertEqual(B,{study.compose(study.compose(f,a),study.inv(f)) for a in A})
        a,b=min(study.edges(g))
        g[a].remove(b)
        g[b].remove(a)
        self.assertLess(len(list(automorphisms(g,25))),24)
        for k in (1,2):
            weaker = study.neighbors(study.source(),k)
            self.assertEqual(len(list(automorphisms(weaker,25))),25)

    def test_path(self):
        pairs=DEMOS["prime23"]["pairs"]
        for i,n in enumerate([506,66,6,1]):
            r=h_tools.run("prime23",dict(pairs=pairs[:i]))
            self.assertEqual(r["placements"],n)
        v=study.source()
        x=list(map(study.proj,v))
        actual={tuple(sorted([x[i],x[j]])) for i,j in study.edges(study.neighbors(v,3))}
        observed={tuple(sorted(map(tuple,e))) for e in pairs}
        self.assertEqual(set(map(tuple,r["forced_additional_edges"])),actual-observed)
        impossible=[[list(x[0]),list(t)] for t in x[1:5]]
        self.assertEqual(h_tools.run("prime23",dict(pairs=impossible))["status"],"inconsistent")


if __name__=="__main__":
    unittest.main()
