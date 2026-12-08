#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
cd "$root"
if [[ ! -e dxvk/.git ]]; then
  git submodule update --init --quiet --filter=tree:0 dxvk >&2
fi
git -C dxvk fetch --quiet --tags origin
latest=$(curl -fsSL https://api.github.com/repos/doitsujin/dxvk/releases/latest \
  | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -1 || true)
if [[ -z $latest ]]; then
  latest=$(git -C dxvk tag -l 'v*' | grep -E '^v[0-9]+\.[0-9]+(\.[0-9]+)?$' | sort -V | tail -1)
  echo "Couldn't read DXVK's latest release from GitHub, using the newest tag $latest" >&2
fi
tag=${1:-$latest}
current=$(git -C dxvk describe --tags --exact-match HEAD 2>/dev/null || true)
git -C dxvk checkout -q "$tag"
git add dxvk
if [[ $tag != "$current" ]]; then
  echo 1 > REVISION
fi
git add REVISION
./build.sh prepare
echo "dxvk is at $tag. Commit, then tag $(./build.sh name) to release."
