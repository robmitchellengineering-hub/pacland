#!/usr/bin/env bash
# Round 2 only. Run AFTER the original build and round 1 watcher have exited.
# No build invocation here. Check cached imports and compile only extension files.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "${1:?pass the submission directory}" && pwd)"
cd "$root"
bash "$here/run_a1.sh" "$root" check
python3 - <<'PY'
from pathlib import Path
from hashlib import sha256
for line in """
5b2e7d4acb849b46ac79145f8e0e9a1bb3107399c39347441a89eb2538d55033  YM/Ground/Compress.lean
336d2392b85d439b0f0f7a87ad49302e9a0feec539bb869cee2f7cde67a49f1f  YM/Ground/Moments.lean
91d0f6b00a2a5272da45c204376e6a830916a58f57f138ec4aa5b3fcd7fd9bd9  YM/Euclid/Words.lean
64eaa79b9e7b4b0180384f9af8504916a822b6bae0998eab35f5eef008c2a1de  YM/Euclid/Lift.lean
4aa0a8c1b530b627c005ee629ff0a40c96d0169e27102bffc2dc14378fc6bc3e  YM/Euclid/Table.lean
e927fd2762c57175faa74f26bbf6cbc9999c20f2bbe4e7bce326b17092814298  WilsonBridge.lean
""".strip().splitlines():
    expected, name = line.split()
    if sha256(Path(name).read_bytes()).hexdigest() != expected:
        raise SystemExit("Additional source mismatch " + name)
print("PASS additional native source hashes")
PY
if [[ "${2:-}" == check ]]; then exit 0; fi
unset LEAN_PATH LEAN_SRC_PATH LEAN_SYSROOT
lean_bin="$(lean --print-prefix)/bin/lean"
version="$("$lean_bin" --version)"
echo "$version"
[[ "$version" == *"version 4.32.0,"* ]] || { echo 'wrong native compiler'; exit 1; }
for name in HierarchyBridge ChallengeSpec YM/EveryPhase/Projection YM/EveryPhase/Decay YM/Ground/Moments; do
  if [[ ! -s ".lake/build/lib/lean/$name.olean" ]]; then
    echo "Missing cached import $name. Report this dependency and reuse the native build."
    exit 2
  fi
done
paths="$(lake env python3 -c 'import os; print(os.pathsep.join(os.path.abspath(p) for p in os.environ["LEAN_PATH"].split(os.pathsep) if p))')"
scratch="$(mktemp -d)"
scratch="$(cd "$scratch" && pwd)"
trap 'rm -rf "$scratch"' EXIT
cd "$scratch"
for name in PublicGap PhaseSelector A22Target A22Bump A22Packets A22Diagonal PublicReading A1Native A1Public A2Phase A22Native; do
  echo "STAGE $name"
  cp "$here/$name.lean" .
  LEAN_PATH="$scratch:$paths" "$lean_bin" -j 1 -DmaxRecDepth=4096 -DmaxHeartbeats=0 \
    -o "$name.olean" "$name.lean" 2>&1 | tee "$name.log"
  if grep -Eq "sorryAx|uses 'sorry'" "$name.log"; then
    echo "Unresolved proof in $name"; exit 1
  fi
  echo "PASS $name"
done
echo 'PASS A2.2 reductions only. Packet construction and B require separate evidence.'
