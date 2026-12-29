#!/usr/bin/env bash
# Run from any directory. Uses the submission's own pinned Lake environment.
# Default is A1. With "all" also run the A2 phase selection after A1 passes.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "${1:?pass the external submission directory}" && pwd)"
mode="${2:-a1}"
case "$mode" in a1|all|check) ;; *) echo 'mode must be a1, all or check' >&2; exit 2;; esac
cd "$root"
echo "STAGE source check"
python3 - <<'PY'
from pathlib import Path
from hashlib import sha256
assert Path("lean-toolchain").read_text().strip() == "leanprover/lean4:v4.32.0", "unexpected toolchain"
for line in """
94111ad258b4218a263fcc0a7136446d5a6eff0e090809b72036fb3a7aecfff8  PublicTheory.lean
c1542c816cd42d23448b66b4cb021c7f3bdad64b64f1c643dde27147ce0c3233  PublicWilson.lean
e48b0be2b72d16b9b87c6c1923b3ae814270387bf9312b5cb0661dfa3e243749  ChallengeSpec.lean
82c27a4ecb393c65566a09addd97d70aea7cc62b990d383293adde53d0fc423a  HierarchyBridge.lean
60a64851daa541558e1c05997b19488dff27eab44f4f0ef17072e388b1e8530b  PublicView.lean
750716277b118b3cbddb3da52a7afaeda7416bfd6b2bc7ee2991ed9445999029  YM/EveryPhase/Projection.lean
9c3cc5fc708f4c144c05d2f720659190cd8bd60c0ae461ec5b9ca42c0a21a275  YM/EveryPhase/Pack.lean
51d2205b300d3727dbfa44a9cc450682ce83cbe35e5438ec4e182a9751b89c94  YM/EveryPhase/Decay.lean
ebe20053122ab974ff779cea297d029c642068667682bda40f9469aad6d75164  YM/EveryPhase/Light.lean
8634e0b8f723ab686ab8a58817bb1a5426066dbbd7466890147f1bfa6703347a  YM/EveryPhase/Polynomials.lean
6f0f1e1465f5365231fe7f7749df7ae7c8c7357dfa971c554cf43794fd379c5e  YM/Phase/Mixture.lean
059b094901a965a455f46956a99f2f860aecf99b1d3e86d3eb51b8ed858bfe26  lakefile.toml
389c72d12e69c19b8a699df76405b2b1538f8f46ae77837fd2e972dda52724c3  lake-manifest.json
""".strip().splitlines():
    expected, name = line.split()
    actual = sha256(Path(name).read_bytes()).hexdigest()
    if actual != expected:
        raise SystemExit(f"source mismatch {name} expected {expected} got {actual}")
print("PASS key source and Lake file hashes")
PY
if [[ "$mode" = check ]]; then exit 0; fi
# Avoid inherited PACLAND library paths. Resolve Lake paths before moving to scratch.
unset LEAN_PATH LEAN_SRC_PATH LEAN_SYSROOT
version="$(lean --version)"
echo "$version"
[[ "$version" == *"version 4.32.0,"* ]] || { echo 'wrong native compiler'; exit 1; }
scratch="$(mktemp -d)"
scratch="$(cd "$scratch" && pwd)"
trap 'rm -rf "$scratch"' EXIT
prepare() {
  echo "STAGE native dependencies $*"
  (cd "$root" && lake build "$@")
  lean_bin="$(cd "$root" && lake env sh -c 'command -v lean')"
  paths="$(cd "$root" && lake env python3 -c 'import os; print(os.pathsep.join(os.path.abspath(p) for p in os.environ["LEAN_PATH"].split(os.pathsep) if p))')"
}
compile() {
  local name="$1"
  echo "STAGE $name"
  cp "$here/$name.lean" "$scratch/"
  (cd "$scratch" && LEAN_PATH="$scratch:$paths" "$lean_bin" -j 3 -DmaxRecDepth=4096 \
    -DmaxHeartbeats=0 -o "$name.olean" "$name.lean") 2>&1 | tee "$scratch/$name.log"
  if grep -Eq "sorryAx|uses 'sorry'" "$scratch/$name.log"; then
    echo "Unresolved proof in $name"; exit 1
  fi
  echo "PASS $name"
}
prepare +HierarchyBridge:olean +YM.EveryPhase.Projection:olean
compile A1Native
compile PublicGap
compile PublicReading
compile A1Public
echo 'PASS A1 native and public'
if [[ "$mode" = all ]]; then
  compile PhaseSelector
  prepare +YM.EveryPhase.Decay:olean
  compile A2Phase
  echo 'PASS A2 continuum selector and conditional error reduction'
fi
