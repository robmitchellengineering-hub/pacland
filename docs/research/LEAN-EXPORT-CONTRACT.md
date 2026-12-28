# Lean export contract v1

Use src/pacland/proof_import.py import_manifest(manifest). This is a candidate graph importer, not a kernel verifier.

Example JSON (synthetic fixture, not Yang–Mills evidence):

```json
{
  "schema": 1,
  "environment": {
    "repository": "https://example.org/fixture",
    "commit": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    "mathlib_commit": "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    "lean_version": "fixture",
    "toolchain": "fixture"
  },
  "roots": ["Example.result"],
  "declarations": [
    {"name": "Example.result", "statement": "True", "dependencies": ["True.intro"], "axioms": []},
    {"name": "True.intro", "statement": "True", "dependencies": [], "axioms": []}
  ]
}
```

Export fully qualified declaration names, elaborated types, and direct constants referenced by both type and value. Include definitions, inductives, constructors and recursors where relevant, not just theorem names. Use actual environment APIs in the pinned Lean version; do not parse theorem source with regex. Report unsupported declaration kinds and unresolved constants. Axioms should be independently collected transitively by Lean, not inferred from this JSON. Preserve exact raw exports and replay logs. The example is intentionally synthetic and does not establish any substantive result.

Mac acceptance: export actual YangMills.jointExistence and YangMills.constructed, plus corresponding PACLAND target roots in their own environment. Run importer separately on each. Compare exact statements and definitions through explicit reviewed bridges; do not identify types by string equality across versions. No promotion from metadata or graph closure alone. Current importer requires a Mathlib commit; if the actual project has no Mathlib dependency, revise the schema explicitly rather than fabricate a pin.
