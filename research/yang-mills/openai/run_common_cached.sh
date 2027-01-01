#!/usr/bin/env bash
# Isolated native replay against a prebuilt 319ecd52 submission.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "${1:?pass the submission directory}" && pwd)"
cd "$root"
unset LEAN_PATH LEAN_SRC_PATH LEAN_SYSROOT
bash "$here/run_a22_cached.sh" "$root" check
if [[ "${2:-}" == check ]]; then exit 0; fi
lean_bin="$(lean --print-prefix)/bin/lean"
version="$("$lean_bin" --version)"
echo "$version"
[[ "$version" == *"version 4.32.0,"* ]] || exit 1
for name in Construction HierarchyBridge ChallengeSpec YM/EveryPhase/Projection YM/EveryPhase/Decay YM/Ground/Moments YM/EveryPhase/Extension; do
  [[ -s ".lake/build/lib/lean/$name.olean" ]] || { echo "Missing cache $name"; exit 2; }
done
paths="$(lake env python3 -c 'import os; print(os.pathsep.join(os.path.abspath(p) for p in os.environ["LEAN_PATH"].split(os.pathsep) if p))')"
scratch="$(mktemp -d)"
cd "$scratch"
echo "Isolated log and object directory $PWD"
export LEAN_PATH="$PWD:$paths"
for name in PublicGap PhaseSelector A22Target A22Bump A22Packets PublicReading A1Native A1Public A2Phase A22Native PlantBarycenter ConstructedReadings OrderedDefect PhaseConvex HeatShape MeanPhase PlantAlgebra CommonPlant; do
  echo "STAGE $name"
  cp "$here/$name.lean" .
  "$lean_bin" -j 1 -DmaxRecDepth=4096 -DmaxHeartbeats=0 -o "$name.olean" "$name.lean" 2>&1 | tee "$name.log"
  if grep -Eq "sorryAx|uses 'sorry'|error:" "$name.log"; then exit 1; fi
done
verify_reports() {
  local file="$1" t
  shift
  for t in "$@"; do
    grep -F "YangMills.Pacland.$t' depends on axioms: [propext, Classical.choice, Quot.sound]" "$file.log" >/dev/null || {
      echo "Missing clean axiom report for $t"
      exit 1
    }
  done
}
verify_reports MeanPhase actor_drop_shape mean_phase_target
verify_reports PlantAlgebra plant_time_add plant_shift plant_expand
verify_reports CommonPlant chamber_shape shift_return chamber_all_lags table_eq prepared_cont prepared_mean common_plant_target
echo "PASS conditional endpoints only. No physical estimate B claimed."
