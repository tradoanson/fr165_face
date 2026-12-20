#!/usr/bin/env bash
set -euo pipefail
if [[ $# != 2 ]]; then
  echo "Usage: bash scripts/build.sh SDK_DIRECTORY DEVELOPER_KEY" >&2
  exit 2
fi
sdk="$(cd "$1" && pwd -P)"
key="$(cd "$(dirname "$2")" && pwd -P)/$(basename "$2")"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
compiler="$sdk/bin/monkeyc"
[[ -x "$compiler" && -f "$key" ]] || { echo "SDK compiler or signing key unavailable" >&2; exit 1; }
cd "$root"
mkdir -p build
prg="$root/build/TraSon_FR165.prg"
rm -f "$prg"
"$compiler" -f monkey.jungle -d fr165 -y "$key" -o "$prg"
test -s "$prg"
if command -v sha256sum >/dev/null; then sha256sum "$prg"; else shasum -a 256 "$prg"; fi
