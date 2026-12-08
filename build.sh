#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
cd "$root"
step=${1:-all}
src=build/dxvk-source

if [[ ! -e dxvk/.git ]]; then
  git submodule update --init --quiet --filter=tree:0 dxvk >&2
fi
tag=$(git -C dxvk describe --tags --exact-match HEAD)
derived=dxvk-lumoria-${tag#v}.$(cat REVISION)
if [[ -n ${NAME:-} && $NAME != "$derived" ]]; then
  echo "$NAME doesn't match dxvk at $tag with REVISION $(cat REVISION), expected $derived" >&2
  exit 1
fi
name=$derived
mkdir -p logs out build

prepare() {
  git -C dxvk submodule update --init --recursive --filter=tree:0 --jobs 8
  rm -rf -- "$src"
  git -C dxvk worktree prune
  git -C dxvk submodule foreach --quiet --recursive 'git worktree prune'
  git -C dxvk worktree add -q --detach "$root/$src" HEAD
  git -C dxvk submodule foreach --quiet --recursive \
    "git worktree add -q --detach \"$root/$src/\$displaypath\" \$sha1"
  : > logs/prepare.log
  for p in patches/*.patch; do
    if ! patch -d "$src" -Np1 -F0 --no-backup-if-mismatch -i "$root/$p" >> logs/prepare.log 2>&1; then
      echo "$p doesn't apply to dxvk $tag, see logs/prepare.log" >&2
      exit 1
    fi
  done
  echo "Prepared $tag in $src with: $(cd patches && echo *.patch)"
}

build() {
  [[ -f $src/package-release.sh ]] || { echo "No prepared source in $src, run build.sh prepare" >&2; exit 1; }
  rm -rf -- "build/$name" "build/$name.tar.gz"
  "$src/package-release.sh" "${name#dxvk-}" build 2>&1 | tee logs/build.log
  (cd build && sha512sum "$name.tar.gz" > "$name.sha512sum")
  cp "build/$name.tar.gz" "build/$name.sha512sum" out/
  echo "Built out/$name.tar.gz"
}

case $step in
  name) echo "$name" ;;
  prepare) prepare ;;
  build) build ;;
  all) prepare; build ;;
  *) echo "Usage: build.sh [name|prepare|build|all]" >&2; exit 2 ;;
esac
