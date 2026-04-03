#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <android-package>" >&2
  exit 1
fi

PACKAGE="$1"

if ! command -v bsh >/dev/null 2>&1; then
  echo "bsh not available for package verification" >&2
  exit 2
fi

OUT=$(bsh -c "try { pm.getPackageInfo(\"$PACKAGE\",0); print(\"installed\\n\"); } catch(Exception e) { print(\"not_installed\\n\"); }" 2>/dev/null || true)

if printf '%s' "$OUT" | grep -q 'not_installed'; then
  echo "not_installed"
  exit 1
fi

if printf '%s' "$OUT" | grep -q 'installed'; then
  echo "installed"
  exit 0
fi

echo "unknown"
exit 2
