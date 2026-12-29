#!/usr/bin/env bash
# From an already built PACLAND pacland-proof directory run
# bash /path/to/replay_public_gap.sh /path/to/submission
# Or pass a working Lean 4.35 binary and absolute mathlib paths via LEAN_BIN and LEAN_PATH.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
source_dir="$(cd "${1:?supply the pinned submission directory}" && pwd)"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
if [[ -z "${LEAN_BIN:-}" ]]; then
    LEAN_BIN="$(lake env sh -c 'command -v lean')"
    LEAN_PATH="$(lake env printenv LEAN_PATH)"
fi
export LEAN_PATH="$scratch:$(python3 -c 'import os,sys; print(os.pathsep.join(os.path.abspath(p) for p in sys.argv[1].split(os.pathsep) if p))' "${LEAN_PATH:?mathlib path required}")"
cp "$source_dir"/{PublicTheory,PublicWilson,ChallengeSpec}.lean "$scratch/"
cp "$here/PublicGap.lean" "$here/PublicReading.lean" "$scratch/"
cd "$scratch"
python3 - <<'PY'
from hashlib import sha256
from pathlib import Path
for name, digest in {
    "PublicTheory": "94111ad258b4218a263fcc0a7136446d5a6eff0e090809b72036fb3a7aecfff8",
    "PublicWilson": "c1542c816cd42d23448b66b4cb021c7f3bdad64b64f1c643dde27147ce0c3233",
    "ChallengeSpec": "e48b0be2b72d16b9b87c6c1923b3ae814270387bf9312b5cb0661dfa3e243749",
}.items():
    path = Path(name + ".lean")
    if sha256(path.read_bytes()).hexdigest() != digest:
        raise SystemExit(f"Source revision mismatch for {path}")
PY
"$LEAN_BIN" --version
for name in PublicTheory PublicWilson ChallengeSpec PublicGap PublicReading; do
    "$LEAN_BIN" -j 3 -o "$name.olean" "$name.lean"
done
