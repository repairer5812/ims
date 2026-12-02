#!/bin/sh
# SPDX-License-Identifier: GPL-2.0
set -eu

cd "$(dirname "$0")/.."
version=$(sed -n 's/^version=//p' magisk/module.prop)
[ -n "$version" ]
output_dir="$PWD/out"
mkdir -p "$output_dir"
stage=$(mktemp -d "$output_dir/.magisk.XXXXXX")
trap 'rm -rf "$stage"' EXIT
trap 'exit 1' HUP INT TERM

./gradlew :app:assembleMagisk "$@"
mkdir -p "$stage/module"
cp -R magisk/. "$stage/module/"
apk_dir="$stage/module/system/priv-app/PhhIms"
mkdir -p "$apk_dir"
cp app/build/outputs/apk/magisk/app-magisk.apk "$apk_dir/PhhIms.apk"

archive="phh-ims-volte-$version.zip"
(cd "$stage/module" && zip -qr "$stage/$archive" .)
mv -f "$stage/$archive" "$output_dir/$archive"
printf '%s\n' "$output_dir/$archive"
