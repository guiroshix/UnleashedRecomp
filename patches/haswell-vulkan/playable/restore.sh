#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.." && pwd)"
git -C "$root" submodule update --init --recursive
for item in 'tools/XenosRecomp:xenos.patch' 'thirdparty/plume:plume.patch'; do
  sub=${item%%:*}; patch="$root/patches/haswell-vulkan/playable/${item#*:}"
  git -C "$root/$sub" apply --check "$patch"
done
for item in 'tools/XenosRecomp:xenos.patch' 'thirdparty/plume:plume.patch'; do
  sub=${item%%:*}; patch="$root/patches/haswell-vulkan/playable/${item#*:}"
  git -C "$root/$sub" apply "$patch"
done
