#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <project-dir>" >&2
  exit 1
fi

PROJECT_DIR="$(cd "$1" && pwd)"
APK_PATH="$PROJECT_DIR/app/build/outputs/apk/debug/app-debug.apk"

if [[ ! -x "$PROJECT_DIR/gradlew" ]]; then
  echo "gradlew not found in $PROJECT_DIR" >&2
  exit 1
fi

PATH="$PROJECT_DIR/.android-box64-bin:$PATH" "$PROJECT_DIR/gradlew" -p "$PROJECT_DIR" clean assembleDebug

if [[ ! -f "$APK_PATH" ]]; then
  echo "APK not found after build: $APK_PATH" >&2
  exit 1
fi

echo "$APK_PATH"
