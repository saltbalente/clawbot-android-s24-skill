#!/usr/bin/env bash
set -euo pipefail

export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-/opt/android-sdk}"
export ANDROID_HOME="${ANDROID_HOME:-$ANDROID_SDK_ROOT}"
export BOX64_PATH="${BOX64_PATH:-/usr/local/bin/box64}"

if [[ ! -x "$BOX64_PATH" ]]; then
  echo "box64 is not available at $BOX64_PATH" >&2
  exit 1
fi

find_latest_build_tools() {
  local dir="$ANDROID_SDK_ROOT/build-tools"
  if [[ ! -d "$dir" ]]; then
    return 1
  fi
  ls -1 "$dir" | sort -V | tail -n1
}

run_x64_tool() {
  local tool_path="$1"
  shift
  if [[ ! -x "$tool_path" ]]; then
    echo "Android SDK tool not found: $tool_path" >&2
    exit 1
  fi
  "$BOX64_PATH" "$tool_path" "$@"
}

BT_VER="${ANDROID_BUILD_TOOLS_VERSION:-}"
if [[ -z "$BT_VER" ]]; then
  BT_VER="$(find_latest_build_tools || true)"
fi
if [[ -z "$BT_VER" ]]; then
  echo "No Android build-tools version found under $ANDROID_SDK_ROOT/build-tools" >&2
  exit 1
fi

case "${1:-}" in
  adb)
    shift
    run_x64_tool "$ANDROID_SDK_ROOT/platform-tools/adb" "$@"
    ;;
  aapt2)
    shift
    run_x64_tool "$ANDROID_SDK_ROOT/build-tools/$BT_VER/aapt2" "$@"
    ;;
  zipalign)
    shift
    run_x64_tool "$ANDROID_SDK_ROOT/build-tools/$BT_VER/zipalign" "$@"
    ;;
  apksigner)
    shift
    run_x64_tool "$ANDROID_SDK_ROOT/build-tools/$BT_VER/apksigner" "$@"
    ;;
  *)
    echo "Usage: $0 <adb|aapt2|zipalign|apksigner> [args...]" >&2
    exit 1
    ;;
esac
