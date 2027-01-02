#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
upstream=${1:?Pass the upstream submission directory}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/YM/Gauge"
cp "$upstream"/{PublicTheory,PublicWilson}.lean "$work/"
cp "$upstream/YM/Gauge/MatrixGroup.lean" "$work/YM/Gauge/"
new=(ColoredMoment PublicColored BestSlab CubeTransport PublicCube ShellCode SignedHoles FourShells)
for unit in WilsonAnimals SiteMoment WilsonFold PublicMoment "${new[@]}"; do
    cp "$here/$unit.lean" "$work/"
done
cd "$work"
export LEAN_PATH="$work:${LEAN_PATH:?Set LEAN_PATH to PACLAND and mathlib libraries}"
lean --version
for unit in PublicTheory PublicWilson YM/Gauge/MatrixGroup WilsonAnimals SiteMoment WilsonFold PublicMoment "${new[@]}"; do
    lean -j 3 -o "$unit.olean" "$unit.lean" | tee "$unit.log"
done
for unit in "${new[@]}"; do cat "$unit.log"; done > reports
test "$(grep -c 'depends on axioms:' reports)" -eq 15
test "$(grep -Ec 'depends on axioms: \[propext, (Classical.choice, )?Quot.sound\]$' reports)" -eq 15
