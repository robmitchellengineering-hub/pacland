#!/usr/bin/env bash
# Run in a Lean 4.35 mathlib environment with LEAN_PATH set to absolute paths.
set -euo pipefail
src="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
bin="$(lean --print-prefix)/bin/lean"
"$bin" --version
export LEAN_PATH="$tmp:${LEAN_PATH:?set an absolute mathlib LEAN_PATH}"
cd "$tmp"
for unit in PulsePacking PulseMeasure PulseMean PulseRate; do
  cp "$src/$unit.lean" .
  "$bin" -o "$unit.olean" "$unit.lean" 2>&1 | tee "$unit.log"
  if grep -Eq "sorryAx|uses 'sorry'|error:" "$unit.log"; then exit 1; fi
done
for t in grid_pos grid_low drop_nonneg pulse_cap weighted_point grid_charge integrate_grid restricted_contraction packed packed_contraction mean_packed budget_exhausted decay_step choose_size gain advance cubic; do
  grep -F "'YangMills.Pacland.Packing.$t' depends on axioms: [propext, Classical.choice, Quot.sound]" ./*.log >/dev/null || { echo "Missing clean report for $t"; exit 1; }
done
python3 "$src/PulseCheck.py"
