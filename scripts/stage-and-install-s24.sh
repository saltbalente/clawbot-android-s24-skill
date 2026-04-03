#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <apk-path> [output-name.apk]" >&2
  exit 1
fi

APK_PATH="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
OUT_NAME="${2:-$(basename "$APK_PATH")}"
DEST="/sdcard/Download/$OUT_NAME"

if [[ ! -f "$APK_PATH" ]]; then
  echo "APK not found: $APK_PATH" >&2
  exit 1
fi

cp -f "$APK_PATH" "$DEST"
echo "Staged APK: $DEST"

if command -v shizuku >/dev/null 2>&1; then
  if shizuku pm install -r "$DEST" >/tmp/shizuku-install.log 2>&1; then
    echo "Installed via shizuku"
    echo "$DEST"
    exit 0
  fi
  echo "shizuku install failed, falling back to installer intent"
fi

if command -v am >/dev/null 2>&1; then
  am start -a android.intent.action.VIEW -d "file://$DEST" -t application/vnd.android.package-archive >/tmp/apk-intent.log 2>&1 || true
  echo "Installer intent launched"
  echo "$DEST"
  exit 0
fi

echo "No installer mechanism available. APK staged only: $DEST"
echo "$DEST"
