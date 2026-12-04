# Navier–Stokes → VVS/SEXTANT mapping

**What this is:** a write-up of how the Alpöge–Buckmaster Navier–Stokes proof
(`github.com/tristanbuckmaster/navier-stokes`, preprint 20 Nov 2026) maps onto the
estate's verification machinery — VVS gates/guards, the five-oracle doctrine, and
SEXTANT's falsifier-before-run.

**Status of the source (honest, as of the fetch):** preprint, not peer-reviewed.
The numerical certificate is **not released** (hash only); the interval-arithmetic
computation is **not released**; the Lean package "was not rebuilt when this
repository was assembled"; there are 13 read-by-hand differences between the
paper's certificate and the formal one. Treat the *method* as a template, not the
*result* as a theorem — until the certificate drops and the Lean builds independently.

---

## 1. The structure

A Lean 4 package (v4.33.1 + Mathlib, ~2,270 files, ~600k lines). The logical chain
is fully machine-checked:

```
certificate  →  weak self-similar profile  →  profile  →  finite-time blow-up
```

- `CertificateChallenge.lean` / `ExtendedCertificateChallenge.lean` — `certificate_orbit`
  / `extended_certificate_orbit`: a certificate gives a weak profile.
- `Challenge.lean` — `breakdown_on_space` / `breakdown_on_torus`: a profile gives blow-up.
- `CellLayerChallenge.lean` — `breakdownOnSpace_of_cell_system_condition`: data
  satisfying `CellSystemCondition` (15 conditions on 7 kinds of data) gives blow-up.

The **bridge** between the formal top end and the numerical bottom end is the
**certificate**: a numerical profile (Newton's method) that is proven to satisfy
explicit inequalities, verified by **128-bit interval arithmetic** (Arb through FLINT).

---

## 2. The VVS mapping — exact

| Navier–Stokes repo | VVS |
|---|---|
| `*Challenge.lean` (theorems stated with `sorry`) | the **claim** (the named gate) |
| `Solution.lean` (proves them from `Breakdown/`) | the **evidence** (exit 0 + proof) |
| `comparator*.json` (names the theorems whose statements must **agree**) | the **guard** — the seeded fault that must go red |
| `permitted_axioms: [propext, Quot.sound, Classical.choice]` | the **allowed-trust boundary** (the "no oracle") |
| the 13 read-by-hand differences (paper vs formal certificate) | the **human-checked drift boundary** |

The `comparator*.json` is a ship-able, reusable verification gate:

```json
{
  "challenge_module": "Challenge",
  "solution_module": "Solution",
  "theorem_names": ["Breakdown.breakdown_on_space", "Breakdown.breakdown_on_torus"],
  "permitted_axioms": ["propext", "Quot.sound", "Classical.choice"],
  "enable_nanoda": false
}
```

This is a VVS ledger entry in JSON: the claim, the proof, what must match, and what
is allowed to be trusted.

---

## 3. The five-oracle mapping — exact

The certificate is the oracle, and it is **honestly not in the repo**:

- the paper gives the certificate's **hash only**;
- the interval-arithmetic check of `CellSystemCondition` is **not in the repo**.

So the trust chain has one named gap: *"IF the certificate satisfies the conditions,
THEN blow-up" is proved; "the actual certificate DOES satisfy them" is not yet
released.* That is the `(oracle class, m, radius)` tuple — the interval arithmetic is
the `m` (precision) and `radius` (error bound), the hash is the promise, and "no
oracle" is enforced by refusing to ship the data until it is independently reproduced.

| five-oracle doctrine | Navier–Stokes |
|---|---|
| null oracle (explicit inequalities must hold) | `CellSystemCondition` (15 conditions) |
| synthetic oracle (computation with a rigorous bound) | 128-bit interval arithmetic (Arb/FLINT) |
| no oracle (trust nothing un-reproduced) | hash-only certificate, data withheld |

---

## 4. What transfers to the estate

**The mathematics (mostly does NOT transfer).** The NS theorem is a *blow-up*
(negative); the Yang–Mills mass gap is *existence + positive gap* (positive). The
self-similar blow-up machinery is the opposite direction and specific to parabolic
PDEs.

**The methods (do transfer — and are already ours).**

1. **The certificate layer closes the honest boundary.** The estate's
   lattice-to-continuum step is "a physical argument." The NS proof shows how to turn
   a step like that into a checked one: formal top end + numerical bottom end +
   certificate in the middle.
2. **The `comparator*.json` gate** ports into VVS as a new guard, zero physics risk.
3. **The "both ends" template** is the chiral-gauge "work backwards" idea, worked out
   in full.
4. **"Formalization came first"** — the paper was generated from the Lean, then
   rewritten. That is the "catalog can't drift, prose can" principle, done by the
   frontier.

---

## 5. Assessment still needed (do not bank the result yet)

- try `lake build` on the repo (route to the mesh — huge memory job);
- watch for the certificate + interval-arithmetic release;
- do **not** cite NS as "solved" or claim its math transfers to Yang–Mills.

Sources:
- https://maddmaths.simai.eu/news-2/news-news-2/navier-stokes-20nov2026/
- https://github.com/tristanbuckmaster/navier-stokes
- https://www.nature.com/articles/s42005-026-02930-y.pdf
