# RELEASE: building the signed APK (Dev 1)

## Why
Until now the release APK was signed with the **debug** key, which is fine for testing but not for handing to beta testers: updates must be signed with the same key every time, and a lost or leaked key cannot be replaced. This page sets up a real key. **The key and its passwords are secrets: never commit them, never paste them in chat, and back them up somewhere safe.**

## Current state (2026-11-21)
A release key was generated on Dev 1's machine with a random password: keystore `%USERPROFILE%\wijit-release.jks`, settings in `android/key.properties` (git-ignored). The release APK `build/app/outputs/flutter-apk/app-release.apk` is signed with it (`CN=WIJIT Beta`). **Back up both files somewhere safe outside the repo; if they are lost, installed beta copies can never be updated, only reinstalled.** A phone that has a debug-signed WIJIT must uninstall it first.

## One-time setup (only the person who owns the release does this; already done above)
1. Create the key (pick your own strong passwords; remember them):
   ```bash
   keytool -genkey -v -keystore %USERPROFILE%\wijit-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias wijit
   ```
   Keep the `.jks` file **outside the repo** (for example in your user folder) and back it up.
2. Create `android/key.properties` (already git-ignored by `android/.gitignore`):
   ```properties
   storePassword=<the keystore password>
   keyPassword=<the key password>
   keyAlias=wijit
   storeFile=C:/Users/<you>/wijit-release.jks
   ```
3. Build:
   ```bash
   flutter build apk --release
   ```
   With `android/key.properties` present the APK is signed with your key. Without it (everyone else) the build falls back to the debug key, so nobody is blocked.

## Things to know
- **Switching keys needs an uninstall.** A phone that has the debug-signed WIJIT must uninstall it before the release-signed one installs.
- **Do not share the keystore.** Beta testers receive only the APK.
- **This APK is for the closed campus beta**, not the Play Store (the background service uses a "special use" foreground type that needs a Play declaration).
- Check what you are shipping: `build/app/outputs/flutter-apk/app-release.apk`, install it on a clean phone, and run through `docs/SETUP.md` "Verify" and the spec verification lists.
