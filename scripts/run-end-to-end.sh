#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 3 ]]; then
  echo "Usage: $0 <target-dir> <app-name> <android-package>" >&2
  exit 1
fi

TARGET_DIR="$1"
APP_NAME="$2"
ANDROID_PACKAGE="$3"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SLUG="$(printf '%s' "$APP_NAME" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g')"

"$ROOT/scripts/scaffold-basic-native-android.sh" "$TARGET_DIR" "$APP_NAME" "$ANDROID_PACKAGE"
APK_PATH="$("$ROOT/scripts/build-debug-apk.sh" "$TARGET_DIR" | tail -n1)"
DEST_APK="$("$ROOT/scripts/stage-and-install-s24.sh" "$APK_PATH" "${SLUG}-debug.apk" | tail -n1)"

if "$ROOT/scripts/verify-package-install.sh" "$ANDROID_PACKAGE" >/tmp/skill-verify.log 2>&1; then
  VERIFY_STATUS="installed"
else
  VERIFY_STATUS="pending_user_confirmation"
fi

echo "project=$TARGET_DIR"
echo "apk=$APK_PATH"
echo "staged=$DEST_APK"
echo "package=$ANDROID_PACKAGE"
echo "status=$VERIFY_STATUS"
