#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail

if [[ $# -ne 2 || ( "$1" != standard && "$1" != roaming ) ]]; then
    printf 'Usage: bash scripts/build.sh {standard|roaming} NEW_WORK_TREE\n' >&2
    exit 2
fi
variant=$1
worktree=$2
jobs=${JOBS:-4}
[[ $jobs =~ ^[1-9][0-9]*$ ]]
repo=$(cd -- "$(dirname -- "$0")/.." && pwd -P)
metadata="$repo/configs/$variant"
base=64900e756efa667774214f9c6b17c113222e01f7
expected_tree=b77a5a5854786fdd9685ea60dfaccaa851face31
if [[ -e "$worktree" || -L "$worktree" ]]; then
    printf 'Choose a new build directory.\n' >&2
    exit 1
fi

git clone --depth 1 --branch v25.12.6 https://github.com/openwrt/openwrt.git "$worktree"
cd -- "$worktree"
test "$(git rev-parse HEAD)" = "$base"
git -c user.name='RP324-C builder' -c user.email=builder@example.invalid -c commit.gpgSign=false am "$repo"/patches/*.patch
test "$(git rev-parse 'HEAD^{tree}')" = "$expected_tree"

cp -- "$metadata/feeds.buildinfo" feeds.conf
./scripts/feeds update -a
while read -r kind feed uri; do
    test "$kind" = src-git
    test "$(git -C "feeds/$feed" rev-parse HEAD)" = "${uri##*^}"
done < feeds.conf
./scripts/feeds install -a

cp -- "$metadata/config.buildinfo" .config
make defconfig
test "$(grep -Ec '^CONFIG_PACKAGE_wpad[^=]*=y$' .config)" = 1
case "$variant" in
    standard) grep -Fx 'CONFIG_PACKAGE_wpad-basic-mbedtls=y' .config ;;
    roaming)
        grep -Fx 'CONFIG_PACKAGE_wpad-mbedtls=y' .config
        grep -Fx '# CONFIG_PACKAGE_wpad-basic-mbedtls is not set' .config
        grep -Fx 'CONFIG_PACKAGE_usteer=y' .config
        grep -Fx 'CONFIG_PACKAGE_luci-app-usteer=y' .config
        ;;
esac
./scripts/diffconfig.sh | cmp - "$metadata/config.buildinfo"
make -j"$jobs" download
make -j"$jobs" world

output=bin/targets/ramips/mt7621
manifest=openwrt-ramips-mt7621-sercomm_rp324c.manifest
for file in config.buildinfo feeds.buildinfo version.buildinfo "$manifest"; do
    cmp "$output/$file" "$metadata/$file"
done
(cd "$output" && sha256sum -c sha256sums)
printf 'Artifacts: %s/%s\n' "$PWD" "$output"
