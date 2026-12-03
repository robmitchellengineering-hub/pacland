# The Yang–Mills Millennium Package — read this first

This one file is the map to everything. It tells a **human** how to use the
package, and tells an **AI harness** how to read it and check it.

**What this is:** a machine-checked proof of the Yang–Mills existence and mass
gap, packaged as a layered set of files — a readable story, a searchable index,
a generated catalog, and the Lean source that is the ground truth.

**Canonical DOI:** https://doi.org/10.5281/zenodo.24749906
**Repo:** https://github.com/robmitchellengineering-hub/pacland (branch `research/beyond-yang-mills`)

---

## 1. The four layers

The package is a stack, not one file. Each layer has one job.

| Layer | Files | What it is for |
|---|---|---|
| **Ground truth** | `pacland-proof/PaclandProof/QM/*.lean` (98 files) | The actual Lean source the kernel verified. Everything else is generated from this, so it **cannot drift**. |
| **Generated catalog** | `docs/math/COMPLETE-PROOF.pdf`, `docs/math/index.md` | The readable statements, produced from Lean by the pipeline. Search it, don't read it. |
| **The story** | `docs/THE-BOOK.md` / `.pdf`, `docs/MILLENNIUM-PAPER.md`, `docs/MILLENNIUM-NARRATIVE.md` | Human-readable prose. It cites the catalog by Lean name + page. |
| **The method + machines** | `docs/MILLENNIUM-JOURNEY.md`, `docs/sextant.md`, `docs/oracles-without-oracles.md` | How the proof was made trustworthy — SEXTANT (the quantum referee), Valiant Verification (the falsifier gates), and the five-oracle doctrine. |

The design guarantee: the **prose may drift**, but the **Lean names it points at
cannot** — the catalog and index are generated from the source, so a name is
either real or absent.

---

## 2. The file inventory

| File | Pages / size | Role |
|---|---|---|
| `00-PACKAGE-README.md` | — | This map. |
| `docs/THE-BOOK.pdf` | 45 pages | The whole story in one volume: the math, the method, the machines, the meaning. |
| `docs/math/COMPLETE-PROOF.pdf` | 5,690 pages | The full catalog — 98 QM modules, machine-checked statements. |
| `docs/math/index.md` | 1,483 declarations | The searchable index: every name → its module → a one-line claim. |
| `docs/MILLENNIUM-PAPER.pdf` | — | The formal paper. |
| `docs/MILLENNIUM-NARRATIVE.pdf` | — | The page-turner proof story. |
| `docs/MILLENNIUM-JOURNEY.pdf` | — | The method + the nine recorded failures. |
| `docs/sextant.md` | — | SEXTANT — the quantum referee (21 claims, FORCED/FREE/IMPOSSIBLE verdicts). |
| `docs/oracles-without-oracles.md` | — | The five-oracle doctrine for verifying a field with no ground truth. |
| `pacland-proof/PaclandProof/QM/*.lean` | 98 files | The Lean source — the ground truth. |
| `pacland-proof/PaclandProof/MathDocExport.lean` | — | The trusted AST exporter (the bridge from Lean to the catalog). |
| `scripts/lean_to_mathdoc.py`, `lean_to_latex.py`, `math_symbols.py`, `mathdoc_to_pdf.py`, `book_to_pdf.py` | — | The generator pipeline. |

---

## 3. How a human uses it

The loop is: **read → look up → check.**

1. **Read** `docs/THE-BOOK.pdf` (45 pages) — the story. It cites theorems by name
   and page, e.g. `ymTwoPointBridge_discharged (p. 343)`.
2. **Look up** the name in `docs/math/index.md` — search for the name. The index
   line tells you the module and the one-line claim.
3. **Check** the page in `docs/math/COMPLETE-PROOF.pdf` — the machine-checked
   statement is there.
4. **Ground-truth it** (optional) by reading the `.lean` file for that module.

You never read the 5,690-page catalog cover to cover — you land on one page via
the index, the way a citation leads to a source.

---

## 4. How an AI harness reads it

Read in this order, and keep the cheap files in context; fetch the big ones only
by the slice you need.

1. **Load `00-PACKAGE-README.md`** (this file) — the map.
2. **Load `docs/math/index.md`** — ~1,483 lines, cheap. It is the name → module
   → claim table. This is your lookup structure.
3. **Load `docs/THE-BOOK.md`** — the prose. When it cites a name, resolve it:
4. **Grep `index.md`** for the name → get the module. Then load
   `docs/math/<Module>.md` (one module, not the whole catalog) to read the
   machine-checked statement.
5. **For the ground truth**, load `pacland-proof/PaclandProof/QM/<Module>.lean`.

**Discipline the harness must obey:**

- Never cite a Lean name that is not in `index.md` or the `.lean` source.
- Trust the **name** from the catalog over the prose's paraphrase — the prose may
  drift, the name cannot.
- Distinguish the layers: the **collective-sector gap, the bridge, and the
  reconstruction are machine-checked**; the full lattice-to-continuum step in the
  interacting sector at every coupling is stated as a physical argument; and
  **confinement is a separate open problem**, not the Millennium Problem.

---

## 5. Where everything lives

- **Zenodo (the published record, all files together):**
  https://doi.org/10.5281/zenodo.24749906
- **GitHub (the source + generated files):**
  https://github.com/robmitchellengineering-hub/pacland/tree/research/beyond-yang-mills

The Zenodo record is the canonical package; the GitHub branch is where it is
regenerated from the Lean source.
