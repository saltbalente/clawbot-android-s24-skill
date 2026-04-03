---
name: android-s24-basic-app-build-install
description: Use when asked to create a basic native Android app, build a debug APK on this ARM64 Codex host, and stage or install it on a Samsung S24.
---

# Android S24 Basic App Build + Install

## Overview
This skill creates a minimal native Android app, compiles a debug APK in this ARM64 environment using `box64` for Android SDK x86_64 binaries, and leaves installation ready on-device.

## When to Use
- User asks for "crear app Android básica" + "compilar" + "instalar en S24".
- Environment is Android-hosted Codex where `adb` may fail natively but `/sdcard/Download` and `am` are available.
- A fast debug APK is enough (no release signing requested).

## Quick Start
```bash
# 1) Scaffold app
scripts/scaffold-basic-native-android.sh /root/s24-basic-app "S24 Basic App" com.codex.s24basic

# 2) Build debug APK
scripts/build-debug-apk.sh /root/s24-basic-app

# 3) Stage/install for phone
scripts/stage-and-install-s24.sh /root/s24-basic-app/app/build/outputs/apk/debug/app-debug.apk
```

## One-Command Flow
```bash
scripts/run-end-to-end.sh /root/s24-basic-app "S24 Basic App" com.codex.s24basic
```

## Expected Output
- Project directory created and buildable.
- APK at `<project>/app/build/outputs/apk/debug/app-debug.apk`.
- Copy staged at `/sdcard/Download/<slug>-debug.apk`.
- Install attempted with `shizuku`; if unavailable/fails, Android installer intent is launched.

## Notes
- This flow targets debug APK only.
- If install is not silent, user must confirm installation in the Android UI.
- Use `scripts/verify-package-install.sh <package>` to check installation state.
