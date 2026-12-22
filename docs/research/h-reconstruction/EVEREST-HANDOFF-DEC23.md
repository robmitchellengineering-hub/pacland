# Everest handoff — H integral reconstruction

Read PACLAND-H-Deck-Algebra-DEC23.md, PACLAND-H-Integral-Gluing-DEC23.md and PACLAND-H-Gluing-Embedding-DEC23.md in this directory. Raw certificate archive is PACLAND-integral-gluing-DEC23.zip.b64, a lossless base64 encoding of the original ZIP.

Decode with Python: `python -c "import base64,pathlib; p=pathlib.Path('PACLAND-integral-gluing-DEC23.zip.b64'); pathlib.Path('PACLAND-integral-gluing-DEC23.zip').write_bytes(base64.b64decode(p.read_text()))"` then unzip. Includes gluing.py, five JSON certificates and checkpoint. Replay HNF comparison from the embedding document using SymPy. Original Fox input PACLAND-group-ring-filter.json and binary data PACLAND-deck-algebra.json and PACLAND-deck-intertwiners.json are still in ChatGPT Library, not included in this archive.

Next: compute blockwise GL(Z/4) orbit equivalence of the three HNF forms, preserving labelled character blocks. Any witness must map the full embedded subgroup, and lift to integral block automorphisms (determinants ±1 modulo 4). Verify inverse and equality by exact HNF. For negative results seek invariant projection/intersection profiles or a certified exhaustive orbit exclusion. Equal Smith factors are insufficient. Do not claim identification of H or Lean verification from these certificates. Preserve concurrent branches; no main edits.
