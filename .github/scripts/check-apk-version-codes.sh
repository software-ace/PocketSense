#!/usr/bin/env bash
# Checks the versionCode inside each split APK before a release ships.
#
#   .github/scripts/check-apk-version-codes.sh [--above-release TAG] APK...
#
# 1. Each APK must carry build number × 10 + ABI (armeabi-v7a 1, arm64-v8a 2,
#    x86_64 3), the scheme in android/app/build.gradle.kts that F-Droid's
#    recipe expects. Flutter 3.50 silently added 1000 to the build number and
#    shipped 2.8.0 as 15211–15213 instead of 5211–5213 (issue #42).
# 2. With --above-release, each must also be higher than every APK of that
#    GitHub release: Android won't install a lower versionCode over a higher
#    one, so people who installed that release could never update.
#
# Needs aapt2 (Android build-tools) and, for --above-release, gh.
set -euo pipefail

previous=""
if [ "${1:-}" = "--above-release" ]; then previous=$2; shift 2; fi
if [ $# -eq 0 ]; then echo "usage: $0 [--above-release TAG] APK..." >&2; exit 2; fi

root=$(cd "$(dirname "$0")/../.." && pwd)
build=$(sed -n 's/^version: *[^+]*+\([0-9]*\).*/\1/p' "$root/pubspec.yaml")
aapt2=$(ls -d "${ANDROID_HOME:-$HOME/Android/Sdk}"/build-tools/*/ | sort -V | tail -1)aapt2

code_of() { "$aapt2" dump badging "$1" | sed -n "s/.*versionCode='\([0-9]*\)'.*/\1/p" | head -1; }

floor=0
if [ -n "$previous" ]; then
  old=$(mktemp -d)
  trap 'rm -rf "$old"' EXIT
  gh release download "$previous" --pattern '*.apk' --dir "$old"
  for f in "$old"/*.apk; do
    c=$(code_of "$f")
    if [ "$c" -gt "$floor" ]; then floor=$c; fi
  done
  echo "Highest versionCode in $previous: $floor"
fi

failed=0
for f in "$@"; do
  case "$f" in
    *armeabi-v7a*) abi=1 ;;
    *arm64-v8a*) abi=2 ;;
    *x86_64*) abi=3 ;;
    *) echo "::error::$f: can't tell its ABI from the file name"; failed=1; continue ;;
  esac
  want=$((build * 10 + abi))
  got=$(code_of "$f")
  if [ "$got" != "$want" ]; then
    echo "::error::$f has versionCode $got, expected $want (build $build × 10 + $abi)"
    failed=1
  elif [ "$got" -le "$floor" ]; then
    echo "::error::$f has versionCode $got, not above $previous's $floor: its users couldn't update"
    failed=1
  else
    echo "OK  $f  versionCode $got"
  fi
done
exit $failed
