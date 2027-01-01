#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
upstream=${1:?Pass the upstream submission directory}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/YM/Gauge"
cp "$upstream"/{PublicTheory,PublicWilson}.lean "$work/"
cp "$upstream/YM/Gauge/MatrixGroup.lean" "$work/YM/Gauge/"
cp "$here"/{WilsonAnimals,SiteMoment,WilsonFold,PublicMoment}.lean "$work/"
cd "$work"
export LEAN_PATH="$work:${LEAN_PATH:?Set LEAN_PATH to the PACLAND tower and mathlib libraries}"
lean --version
for unit in PublicTheory PublicWilson YM/Gauge/MatrixGroup WilsonAnimals SiteMoment WilsonFold PublicMoment; do
    lean -j 3 -o "$unit.olean" "$unit.lean" | tee "$unit.log"
done
cat SiteMoment.log WilsonFold.log PublicMoment.log > reports
test "$(grep -c 'depends on axioms:' reports)" -eq 17
test "$(grep -Ec 'depends on axioms: \[propext, (Classical.choice, )?Quot.sound\]$' reports)" -eq 17
