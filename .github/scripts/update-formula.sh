#!/usr/bin/env bash
# Point the formulae at a published Hew release.
#
#   update-formula.sh VERSION DIR
#
# DIR holds the release's archives. A candidate (a version with a "-") updates
# hew-next. A final release updates every formula, so that hew-next is never
# older than hew.
set -euo pipefail

version=$1
archives=$2
formulae=(hew-next)
case "$version" in
  *-*) ;;
  *) formulae+=(hew hew-stable) ;;
esac

edits=(-e "s/^  version \".*\"/  version \"$version\"/")
for target in darwin-aarch64 linux-x86_64 linux-aarch64; do
  archive="$archives/hew-v$version-$target.tar.gz"
  if [ ! -f "$archive" ]; then
    echo "::error::$archive is missing; no formula was changed" >&2
    exit 1
  fi
  checksum=$(sha256sum "$archive" | cut -d' ' -f1)
  edits+=(-e "/-$target\\.tar\\.gz/,/sha256/s/sha256 \".*\"/sha256 \"$checksum\"/")
done

cd "$(dirname "$0")/../../Formula"
for formula in "${formulae[@]}"; do
  sed -i "${edits[@]}" "$formula.rb"
  echo "Updated $formula to $version"
done
