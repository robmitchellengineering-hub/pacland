#!/usr/bin/env bash
# Assemble the PACLAND Yang–Mills mass-gap Zenodo deposit from the worktree.
# Run from the repo root:  bash zenodo/gather.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/zenodo/pacland-ym-mass-gap"
SHA="$(cd "$ROOT" && git rev-parse HEAD)"
BRANCH="$(cd "$ROOT" && git rev-parse --abbrev-ref HEAD)"

rm -rf "$OUT"
mkdir -p "$OUT"

# 1. the paper
mkdir -p "$OUT/docs"
cp "$ROOT/docs/YM-MASS-GAP-PAPER.md" "$OUT/docs/"

# 2. the Lean proof chain (and its lattice/tower dependencies)
mkdir -p "$OUT/pacland-proof/PaclandProof/QM"
LEAN_FILES=(
  SunReplicaGap SunReplicaActual SunReplicaTransport
  PeriodicSource PeriodicTail PeriodicGap
  FullLattice SuNMassGapGroup UnitaryGroupCompact YMCoupledTwoPoint
)
for f in "${LEAN_FILES[@]}"; do
  cp "$ROOT/pacland-proof/PaclandProof/QM/$f.lean" "$OUT/pacland-proof/PaclandProof/QM/"
done
cp "$ROOT/pacland-proof/PaclandProof.lean" "$OUT/pacland-proof/"
cp "$ROOT/pacland-proof/lakefile.lean" "$OUT/pacland-proof/" 2>/dev/null || true
cp "$ROOT/pacland-proof/lean-toolchain" "$OUT/pacland-proof/" 2>/dev/null || true

# 3. the research notes
mkdir -p "$OUT/research/yang-mills"
for f in YM-START-HERE-DEC27 SUN-REPLICA-GAP PERIODIC-SOURCE PERIODIC-GAP PERIODIC-TAIL \
         ALL-G-RECONCILIATION POST-RECOVERY-STATUS-DEC27; do
  cp "$ROOT/research/yang-mills/$f.md" "$OUT/research/yang-mills/" 2>/dev/null || true
done
cp "$ROOT/research/yang-mills/sun_replica_check.py" "$OUT/research/yang-mills/" 2>/dev/null || true
cp "$ROOT/research/yang-mills/check_periodic_source.py" "$OUT/research/yang-mills/" 2>/dev/null || true

# 4. the Zenodo README
cp "$ROOT/zenodo/README.md" "$OUT/"

# 5. manifest with provenance
cat > "$OUT/MANIFEST.md" <<EOF
# PACLAND Yang–Mills mass-gap — Zenodo manifest

Branch: \`$BRANCH\`
Commit: \`$SHA\`
Generated: $(date -u +"%Y-%m-%dT%H:%M:%SZ")

## Files

EOF
(cd "$OUT" && find . -type f | sort) | while read -r f; do
  echo "- \`$f\`" >> "$OUT/MANIFEST.md"
done

echo "Assembled $OUT"
echo "Manifest: $OUT/MANIFEST.md"
echo "To package:  (cd $OUT && zip -r ../pacland-ym-mass-gap-$SHA.zip .)"
