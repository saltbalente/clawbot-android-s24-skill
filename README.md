# Clawbot Android S24 Skill

Skill + scripts to reliably do this workflow on this Codex Android host:

1. Scaffold a minimal native Android app.
2. Build `assembleDebug` with AGP + Kotlin.
3. Handle ARM64 host limitations with `box64` wrappers for SDK tools.
4. Stage APK to `/sdcard/Download`.
5. Attempt install and fallback to installer intent.

## Skill Name
`android-s24-basic-app-build-install`

## Main Command
```bash
scripts/run-end-to-end.sh /root/s24-basic-app "S24 Basic App" com.codex.s24basic
```

## Install Skill for Codex
```bash
mkdir -p /root/.agents/skills
ln -sfn /root/clawbot-android-s24-skill /root/.agents/skills/android-s24-basic-app-build-install
```
